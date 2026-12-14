//! Fractional-pixel mapping used only to condition the entropy coder.
//! All geometry decisions are transmitted. Decoder operations are integer only.
use super::*;

pub(crate) fn plan_mesh(
    target: &[u8],
    base: &[u8],
    geometry: &[u8],
    f: &EnabledFeatures,
) -> Result<Vec<u8>> {
    let layout = |input: &[u8]| {
        let (lp, p) = read_jpeg(&mut Cursor::new(input), &limited(f), |_, _| {})?;
        Layout::read(&lp.jpeg_header, &p)
    };
    let t = layout(target)?;
    let b = layout(base)?;
    if t.width != b.width || t.height != b.height || t.scale != b.scale {
        return Err(unsupported("mesh requires equal dimensions and sampling"));
    }
    let mut bytes = vec![0];
    for (i, table) in t.quant.iter().enumerate() {
        if table != &b.quant[i] {
            bytes[0] |= 1 << i;
            for q in table {
                bytes.extend_from_slice(&q.to_le_bytes());
            }
        }
    }
    bytes.extend_from_slice(geometry);
    if bytes.len() > 1_000_000 {
        return Err(unsupported("mesh too large"));
    }
    Ok(bytes)
}
struct Grid {
    cols: usize,
    step: usize,
    nodes: Vec<[i32; 2]>,
}
impl Grid {
    fn read(layout: &mut Layout, side: &[u8]) -> Result<Grid> {
        if side.len() < 9 || side[0] >> layout.quant.len() != 0 {
            return Err(invalid("mesh header"));
        }
        let mut raw = &side[1..];
        for (i, table) in layout.quant.iter_mut().enumerate() {
            if side[0] & (1 << i) != 0 {
                if raw.len() < 128 + 8 {
                    return Err(invalid("truncated mesh quantization steps"));
                }
                for q in table {
                    *q = u16::from_le_bytes([raw[0], raw[1]]);
                    if *q == 0 {
                        return Err(invalid("zero mesh quantization step"));
                    }
                    raw = &raw[2..];
                }
            }
        }
        let step = usize::from(raw[7]);
        if &raw[..3] != b"MS2"
            || u16::from_le_bytes([raw[3], raw[4]]) as usize != layout.width
            || u16::from_le_bytes([raw[5], raw[6]]) as usize != layout.height
            || !(16..=224).contains(&step)
        {
            return Err(invalid("mesh geometry mismatch"));
        }
        let cols = layout.width.div_ceil(step) + 1;
        let rows = layout.height.div_ceil(step) + 1;
        let n = cols * rows;
        let mut buf = buffers::<u8>(n * 4 + 1)?;
        let mut z = Decompress::new(true);
        let status = z
            .decompress(&raw[8..], &mut buf, FlushDecompress::Finish)
            .map_err(|_| invalid("mesh zlib failed"))?;
        if status != Status::StreamEnd
            || z.total_out() != 4 * n as u64
            || z.total_in() != raw.len() as u64 - 8
        {
            return Err(invalid("mesh data length"));
        }
        let mut nodes = buffers::<[i32; 2]>(n)?;
        for (i, a) in (0..n).enumerate() {
            for j in 0..2 {
                let k = a + j * n;
                let v = u16::from_le_bytes([buf[k], buf[k + 2 * n]]);
                let dx = i32::from(v >> 1) ^ -i32::from(v & 1);
                let left = if i % cols == 0 { 0 } else { nodes[i - 1][j] };
                let above = if i < cols { 0 } else { nodes[i - cols][j] };
                let diagonal = if i < cols || i % cols == 0 {
                    0
                } else {
                    nodes[i - cols - 1][j]
                };
                nodes[i][j] = i32::from((dx + left + above - diagonal) as i16);
            }
        }
        Ok(Self { nodes, step, cols })
    }

    // Half-luma input coordinates, 1/16 component-sample output shifts.
    #[inline(always)]
    fn offset(&self, x: usize, y: usize, sx: usize, sy: usize) -> [i32; 2] {
        let unit = self.step * 2;
        let x = x.min((self.cols - 1) * unit - 1);
        let y = y.min((self.nodes.len() / self.cols - 1) * unit - 1);
        let pos = (y / unit) * self.cols + x / unit;
        let (u, v) = ((x % unit) as i64, (y % unit) as i64);
        let d = unit as i64;
        let mut out = [0; 2];
        for (k, scale) in [sx, sy].into_iter().enumerate() {
            let mix = |i: usize| {
                i64::from(self.nodes[i][k]) * (d - u) + i64::from(self.nodes[i + 1][k]) * u
            };
            let z = mix(pos) * (d - v) + mix(pos + self.cols) * v;
            let den = d * d * (scale as i64);
            out[k] = ((2 * z + den / 2).div_euclid(den)) as i32;
        }
        out
    }
}
// Catmull-Rom interpolator. Four integer weights sum to 8192 at every phase.
const fn basis() -> [[i32; 4]; 16] {
    let mut table = [[0; 4]; 16];
    let mut i = 0;
    while i < 16 {
        let t = i as i32;
        let s = 16 - t;
        table[i] = [
            -t * s * s,
            8192 - 80 * t * t + 3 * t * t * t,
            8192 - 80 * s * s + 3 * s * s * s,
            -s * t * t,
        ];
        i += 1;
    }
    table
}
const CUBIC: [[i32; 4]; 16] = basis();
#[inline(always)]
fn sample(data: &[i16], w: usize, h: usize, x: i32, y: i32) -> i16 {
    let a = CUBIC[(x & 15) as usize];
    let b = CUBIC[(y & 15) as usize];
    let x = (x >> 4) - 1;
    let y = (y >> 4) - 1;
    let mut z = 0i32;
    let xi: [usize; 4] = std::array::from_fn(|i| (x + i as i32).clamp(0, w as i32 - 1) as usize);
    for j in 0..4 {
        let p = (y + j as i32).clamp(0, h as i32 - 1) as usize * w;
        let mut row = 0;
        for i in 0..4 {
            row += i32::from(data[p + xi[i]]) * a[i];
        }
        z += b[j] * ((row + 256) >> 9);
    }
    ((z + 65536) >> 17).clamp(-1024, 1016) as i16
}
pub(crate) fn apply_mesh(
    base: &[u8],
    side: &[u8],
    f: &EnabledFeatures,
    fractional: u32,
) -> Result<Vec<BlockBasedImage>> {
    let (lp, mut planes) = read_jpeg(&mut Cursor::new(base), &limited(f), |_, _| {})?;
    let head = &lp.jpeg_header;
    let mut layout = Layout::read(head, &planes)?;
    let original = layout.quant.clone();
    let grid = Grid::read(&mut layout, side)?;
    for (c, plane) in planes.iter_mut().enumerate() {
        let (sx, sy) = layout.scale[c];
        let (w, h) = (layout.width.div_ceil(sx), layout.height.div_ceil(sy));
        let data = raster(plane, &original[c], w, h, |x| x)?;
        let mut projected = BlockBasedImage::new(head, c, 0, head.cmp_info[0].bcv)?;
        for by in 0..plane.get_original_height() as usize {
            for bx in 0..plane.get_block_width() as usize {
                let mut p = [0i16; 64];
                for i in 0..64 {
                    let x = bx * 8 + (i & 7);
                    let y = by * 8 + (i >> 3);
                    let [dx, dy] = grid.offset((x * 2 + 1) * sx - 1, (y * 2 + 1) * sy - 1, sx, sy);
                    p[i] = sample(&data, w, h, (x as i32) * 16 + dx, (y as i32) * 16 + dy);
                }
                projected.append_block(AlignedBlock::new(forward_scale(
                    &p,
                    &layout.quant[c],
                    fractional,
                )));
            }
        }
        *plane = projected;
    }
    Ok(planes)
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn mesh_weights() {
        for a in CUBIC {
            assert_eq!(a.iter().sum::<i32>(), 8192);
        }
        let pixels = [45, -78, 13, 24];
        assert_eq!(sample(&pixels, 2, 2, 0, 16), 13);
        assert_eq!(sample(&pixels, 2, 2, 16, 0), -78);
        assert_eq!(sample(&pixels, 2, 2, 128, -300), -78);
        let grid = Grid {
            cols: 2,
            step: 16,
            nodes: vec![[0, 0], [8, 0], [0, -8], [8, -8]],
        };
        assert_eq!(grid.offset(16, 8, 1, 2), [8, -2]);
    }
}

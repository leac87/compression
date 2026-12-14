//! Motion-aligned predictors for the collection experiment. Only the encoder
//! searches. Both sides construct the same reference using integer arithmetic.

pub(crate) mod mesh;
use std::io::{Cursor, Write};

use flate2::{Compression, Decompress, FlushDecompress, Status, write::ZlibEncoder};

use crate::consts::ZIGZAG_TO_TRANSPOSED;
use crate::jpeg::block_based_image::{AlignedBlock, BlockBasedImage};
use crate::jpeg::jpeg_header::JpegHeader;
use crate::structs::lepton_file_writer::read_jpeg;
use crate::{EnabledFeatures, ExitCode, LeptonError, Result};

const TILE: usize = 64;
const LIMIT: i32 = 120;
const SIDE_HEADER: usize = 9;
const MAX_PIXELS: u64 = 48 * 1024 * 1024;
type Quant = [u16; 64];
type Shift = (i32, i32);

fn invalid(message: &str) -> LeptonError {
    LeptonError::new(ExitCode::BadLeptonFile, message)
}

fn unsupported(message: &str) -> LeptonError {
    LeptonError::new(ExitCode::UnsupportedJpeg, message)
}

fn buffers<T: Default + Clone>(len: usize) -> Result<Vec<T>> {
    let mut v = Vec::new();
    v.try_reserve_exact(len)
        .map_err(|_| LeptonError::new(ExitCode::OutOfMemory, "motion scratch buffer"))?;
    v.resize(len, T::default());
    Ok(v)
}

// Cap Lepton's allocations before parsing. The pyramid retains only one
// 8-bit luma plane and its 3 smaller levels for each image.
fn limited(f: &EnabledFeatures) -> EnabledFeatures {
    let mut f = f.clone();
    f.max_jpeg_pixels = f.max_jpeg_pixels.min(MAX_PIXELS);
    f.max_jpeg_coefficient_bytes = f.max_jpeg_coefficient_bytes.min(192 * 1024 * 1024);
    f.reject_dqts_with_zeros = true;
    f
}

struct Layout {
    width: usize,
    height: usize,
    // Number of luma pixels per component sample in each direction.
    scale: Vec<(usize, usize)>,
    quant: Vec<Quant>,
}

impl Layout {
    fn read(h: &JpegHeader, planes: &[BlockBasedImage]) -> Result<Self> {
        if !matches!(h.cmpc, 1 | 3) || h.cmpc != planes.len() {
            return Err(unsupported("motion requires one or three components"));
        }
        let (width, height) = (h.img_width as usize, h.img_height as usize);
        let bw = planes[0].get_block_width() as usize;
        let bh = planes[0].get_original_height() as usize;
        if width == 0
            || height == 0
            || bw * 8 < width
            || bh * 8 < height
            || bw * 8 >= width + 16
            || bh * 8 >= height + 16
        {
            return Err(unsupported(
                "motion requires the first component at full resolution",
            ));
        }
        let mut scale = Vec::new();
        let mut quant = Vec::new();
        for (c, p) in planes.iter().enumerate() {
            let (w, y) = (
                p.get_block_width() as usize,
                p.get_original_height() as usize,
            );
            if w == 0 || y == 0 || !(w == bw || 2 * w == bw) || !(y == bh || 2 * y == bh) {
                return Err(unsupported("unsupported motion component sampling"));
            }
            scale.push((bw / w, bh / y));
            let mut q = [0; 64];
            let zig = h
                .q_tables
                .get(usize::from(h.cmp_info[c].q_table_index))
                .ok_or_else(|| unsupported("missing motion quantization table"))?;
            for (&value, &index) in zig.iter().zip(&ZIGZAG_TO_TRANSPOSED) {
                if value == 0 {
                    return Err(unsupported("zero quantization step in motion reference"));
                }
                q[usize::from(index)] = value;
            }
            quant.push(q);
        }
        Ok(Self {
            width,
            height,
            scale,
            quant,
        })
    }

    fn tiles(&self) -> usize {
        self.width.div_ceil(TILE) * self.height.div_ceil(TILE)
    }
}

// Orthonormal JPEG transform basis rounded to Q12. Lepton indexes coefficient
// (horizontal frequency u, vertical frequency v) by u*8+v. Pixels use y*8+x.
const BASIS: [[i32; 8]; 8] = [
    [1448, 1448, 1448, 1448, 1448, 1448, 1448, 1448],
    [2009, 1703, 1138, 400, -400, -1138, -1703, -2009],
    [1892, 784, -784, -1892, -1892, -784, 784, 1892],
    [1703, -400, -2009, -1138, 1138, 2009, 400, -1703],
    [1448, -1448, -1448, 1448, 1448, -1448, -1448, 1448],
    [1138, -2009, 400, 1703, -1703, -400, 2009, -1138],
    [784, -1892, 1892, -784, -784, 1892, -1892, 784],
    [400, -1138, 1703, -2009, 2009, -1703, 1138, -400],
];

// Pixel values have three fractional bits. Bound extreme coefficients in this
// predictor only, so each pass fits i32 even on unusual input tables.
fn inverse(block: &[i16; 64], q: &Quant) -> [i16; 64] {
    let mut middle = [[0i32; 8]; 8];
    for u in 0..8 {
        for v in 0..8 {
            let i = u * 8 + v;
            if block[i] != 0 {
                let a = (i32::from(block[i]) * i32::from(q[i])).clamp(-2048, 2047);
                for y in 0..8 {
                    middle[u][y] += a * BASIS[v][y];
                }
            }
        }
    }
    let mut out = [0i16; 64];
    for y in 0..8 {
        let mut row = [0i32; 8];
        for u in 0..8 {
            let a = (middle[u][y] + 256) >> 9;
            for x in 0..8 {
                row[x] += a * BASIS[u][x];
            }
        }
        for x in 0..8 {
            out[8 * y + x] = ((row[x] + 2048) >> 12).clamp(-1024, 1016) as i16;
        }
    }
    out
}

fn forward(pixels: &[i16; 64], q: &Quant) -> [i16; 64] {
    forward_scale(pixels,q,0)
}

fn forward_scale(pixels: &[i16; 64], q: &Quant, fractional:u32) -> [i16; 64] {
    let mut middle = [[0i32; 8]; 8];
    for y in 0..8 {
        for u in 0..8 {
            let mut s = 0;
            for x in 0..8 {
                s += i32::from(pixels[8 * y + x]) * BASIS[u][x];
            }
            middle[u][y] = (s + 2048) >> 12;
        }
    }
    let mut out = [0i16; 64];
    for u in 0..8 {
        for v in 0..8 {
            let i = u * 8 + v;
            let mut s = 0i32;
            for y in 0..8 {
                s += middle[u][y] * BASIS[v][y];
            }
            // Remove Q12 and Q3, then quantize. Use a wide denominator for
            // 16-bit tables and symmetric nearest-integer rounding.
            let step = i64::from(q[i]) << (15-fractional);
            let value = (i64::from(s.abs()) + step / 2) / step;
            out[i] = (i64::from(s.signum()) * value) as i16;
        }
    }
    out
}

fn raster<T: Default + Clone>(
    p: &BlockBasedImage,
    q: &Quant,
    width: usize,
    height: usize,
    convert: impl Fn(i16) -> T,
) -> Result<Vec<T>> {
    let mut out = buffers(width * height)?;
    let bw = p.get_block_width() as usize;
    for by in 0..height.div_ceil(8) {
        for bx in 0..width.div_ceil(8) {
            let b = p.get_block((by * bw + bx) as u32);
            let pixels = inverse(b.get_block(), q);
            for y in 0..8.min(height - by * 8) {
                let offset = (8 * by + y) * width + bx * 8;
                for x in 0..8.min(width - bx * 8) {
                    out[offset + x] = convert(pixels[8 * y + x]);
                }
            }
        }
    }
    Ok(out)
}

struct Level {
    w: usize,
    h: usize,
    data: Vec<u8>,
}

impl Level {
    fn half(&self) -> Result<Self> {
        let (w, h) = (self.w.div_ceil(2), self.h.div_ceil(2));
        let mut data = buffers(w * h)?;
        for y in 0..h {
            let a = 2 * y * self.w;
            let b = (2 * y + 1).min(self.h - 1) * self.w;
            for x in 0..w {
                let i = 2 * x;
                let j = (i + 1).min(self.w - 1);
                let d = &self.data;
                data[y * w + x] = ((u16::from(d[a + i])
                    + u16::from(d[a + j])
                    + u16::from(d[b + i])
                    + u16::from(d[b + j])
                    + 2)
                    >> 2) as u8;
            }
        }
        Ok(Self { w, h, data })
    }
}

fn pyramid(image: &[u8], f: &EnabledFeatures) -> Result<(Layout, Vec<Level>)> {
    let (lp, planes) = read_jpeg(&mut Cursor::new(image), f, |_, _| {})?;
    let layout = Layout::read(&lp.jpeg_header, &planes)?;
    let (w, h) = (layout.width, layout.height);
    let data = raster(&planes[0], &layout.quant[0], w, h, |v| {
        ((v + 1028) >> 3) as u8
    })?;
    drop(planes);
    let mut levels = vec![Level { w, h, data }];
    for i in 0..3 {
        levels.push(levels[i].half()?);
    }
    Ok((layout, levels))
}

// A fixed grid makes each candidate cost independent of the image size.
// Remove a patch's mean offset to tolerate exposure changes. The clipped
// intensity term reduces ambiguity in flat areas with different brightness.
struct Patch<const N: usize> {
    x: [i32; N],
    y: [i32; N],
    values: [[u8; N]; N],
}

impl<const N: usize> Patch<N> {
    fn new(t: &Level, x: usize, y: usize, w: usize, h: usize) -> Self {
        let xx = std::array::from_fn(|i| (x + (2 * i + 1) * w / (2 * N)) as i32);
        let yy = std::array::from_fn(|i| (y + (2 * i + 1) * h / (2 * N)) as i32);
        let values = std::array::from_fn(|j| {
            std::array::from_fn(|i| t.data[yy[j] as usize * t.w + xx[i] as usize])
        });
        Self {
            x: xx,
            y: yy,
            values,
        }
    }

    fn cost(&self, b: &Level, (dx, dy): Shift) -> i32 {
        let columns = self.x.map(|x| (x + dx).clamp(0, b.w as i32 - 1) as usize);
        let mut diff = [[0i32; N]; N];
        let mut sum = 0;
        for j in 0..N {
            let row = (self.y[j] + dy).clamp(0, b.h as i32 - 1) as usize * b.w;
            for i in 0..N {
                let d = i32::from(self.values[j][i]) - i32::from(b.data[row + columns[i]]);
                diff[j][i] = d;
                sum += d;
            }
        }
        let mean = sum / (N * N) as i32;
        diff.iter()
            .flatten()
            .map(|d| 4 * (d - mean).abs().min(36) + d.abs().min(32))
            .sum()
    }

    fn search(&self, b: &Level, center: Shift, prior: Shift, radius: i32, limit: i32) -> Shift {
        let score = |s: Shift| {
            let dist = (s.0 - prior.0).abs() + (s.1 - prior.1).abs();
            (self.cost(b, s) + 6 * dist, dist)
        };
        let mut best = prior;
        let mut value = score(best);
        for dy in (center.1 - radius).max(-limit)..=(center.1 + radius).min(limit) {
            for dx in (center.0 - radius).max(-limit)..=(center.0 + radius).min(limit) {
                let s = (dx, dy);
                let candidate = score(s);
                if candidate < value {
                    best = s;
                    value = candidate;
                }
            }
        }
        if score((0, 0)) < value { (0, 0) } else { best }
    }
}

fn estimate(t: &[Level], b: &[Level]) -> Vec<Shift> {
    // Refine the camera-wide shift first. Independent local searches can
    // return to this estimate at each scale even after a bad coarse match.
    let mut global = [(0, 0); 4];
    let mut shift = (0, 0);
    for l in (0..4).rev() {
        let (mx, my) = (t[l].w / 8, t[l].h / 8);
        let p = Patch::<24>::new(&t[l], mx, my, t[l].w - 2 * mx, t[l].h - 2 * my);
        let center = (shift.0 * 2, shift.1 * 2);
        shift = p.search(
            &b[l],
            center,
            center,
            if l == 3 { 15 } else { 2 },
            LIMIT >> l,
        );
        global[l] = shift;
    }
    let mut field = Vec::new();
    for top in (0..t[0].h).step_by(TILE) {
        for left in (0..t[0].w).step_by(TILE) {
            let mut s = global[3];
            for l in (0..4).rev() {
                let (x, y) = (left >> l, top >> l);
                let (w, h) = ((TILE >> l).min(t[l].w - x), (TILE >> l).min(t[l].h - y));
                let p = Patch::<8>::new(&t[l], x, y, w, h);
                let center = if l == 3 { s } else { (s.0 * 2, s.1 * 2) };
                s = p.search(
                    &b[l],
                    center,
                    global[l],
                    if l == 3 { 5 } else { 2 },
                    LIMIT >> l,
                );
            }
            field.push(s);
        }
    }
    field
}

fn pack(t: &Layout, b: &Layout, field: &[Shift]) -> Result<Vec<u8>> {
    let mut bytes = Vec::new();
    let mut mask = 0u8;
    for (i, table) in t.quant.iter().enumerate() {
        if table != &b.quant[i] {
            mask |= 1 << i;
            for q in table {
                bytes.extend_from_slice(&q.to_le_bytes());
            }
        }
    }
    for &(x, y) in field {
        bytes.extend_from_slice(&[x as i8 as u8, y as i8 as u8]);
    }
    let mut z = ZlibEncoder::new(Vec::new(), Compression::fast());
    z.write_all(&bytes)
        .map_err(|_| invalid("motion compression failed"))?;
    let compressed = z
        .finish()
        .map_err(|_| invalid("motion compression failed"))?;
    let use_z = compressed.len() < bytes.len();
    let mut out = Vec::from(*b"MV1");
    out.extend_from_slice(&(t.width as u16).to_le_bytes());
    out.extend_from_slice(&(t.height as u16).to_le_bytes());
    out.extend_from_slice(&[mask, u8::from(use_z)]);
    out.extend_from_slice(if use_z { &compressed } else { &bytes });
    Ok(out)
}

fn unpack(b: &Layout, side: &[u8]) -> Result<(Vec<Quant>, Vec<Shift>)> {
    if side.len() < SIDE_HEADER || &side[..3] != b"MV1" {
        return Err(invalid("invalid motion header"));
    }
    let mask = side[7];
    if usize::from(u16::from_le_bytes([side[3], side[4]])) != b.width
        || usize::from(u16::from_le_bytes([side[5], side[6]])) != b.height
        || mask >> b.quant.len() != 0
    {
        return Err(invalid("motion reference geometry mismatch"));
    }
    let expected = b.tiles() * 2 + mask.count_ones() as usize * 128;
    let payload = &side[SIDE_HEADER..];
    let mut decoded;
    let mut raw = match side[8] {
        0 if payload.len() == expected => payload,
        1 if payload.len() < expected => {
            decoded = buffers::<u8>(expected + 1)?;
            let mut z = Decompress::new(true);
            let status = z
                .decompress(payload, &mut decoded, FlushDecompress::Finish)
                .map_err(|_| invalid("corrupt compressed motion field"))?;
            if status != Status::StreamEnd
                || z.total_out() != expected as u64
                || z.total_in() != payload.len() as u64
            {
                return Err(invalid("truncated or oversized motion field"));
            }
            &decoded[..expected]
        }
        _ => return Err(invalid("invalid motion field length or coding")),
    };
    let mut quant = b.quant.clone();
    for (i, table) in quant.iter_mut().enumerate() {
        if mask & (1 << i) != 0 {
            for q in table {
                *q = u16::from_le_bytes([raw[0], raw[1]]);
                raw = &raw[2..];
                if *q == 0 {
                    return Err(invalid("zero motion quantization step"));
                }
            }
        }
    }
    let mut field = Vec::with_capacity(b.tiles());
    for d in raw.chunks_exact(2) {
        let (x, y) = (i32::from(d[0] as i8), i32::from(d[1] as i8));
        if x.abs() > LIMIT || y.abs() > LIMIT {
            return Err(invalid("motion vector out of range"));
        }
        field.push((x, y));
    }
    Ok((quant, field))
}

/// Find integer translations from target coordinates to the base image.
/// All side information needed to reproduce the predictor is in the return value.
pub(crate) fn plan(target: &[u8], base: &[u8], f: &EnabledFeatures) -> Result<Vec<u8>> {
    let f = limited(f);
    let (t, ta) = pyramid(target, &f)?;
    let (b, ba) = pyramid(base, &f)?;
    if t.width != b.width || t.height != b.height || t.scale != b.scale {
        return Err(unsupported("motion requires equal dimensions and sampling"));
    }
    pack(&t, &b, &estimate(&ta, &ba))
}

// Half-sample offsets occur on subsampled chroma. Round a bilinear midpoint
// only once. Pixels outside the reference extent replicate the nearest edge.
fn shifted(data: &[i16], w: usize, h: usize, x2: i32, y2: i32) -> [i16; 64] {
    let mut out = [0i16; 64];
    let (x, y) = (x2 >> 1, y2 >> 1);
    let (fx, fy) = (x2 & 1, y2 & 1);
    for j in 0..8 {
        let y0 = (y + j).clamp(0, h as i32 - 1) as usize * w;
        let y1 = (y + j + fy).clamp(0, h as i32 - 1) as usize * w;
        for i in 0..8 {
            let x0 = (x + i).clamp(0, w as i32 - 1) as usize;
            let x1 = (x + i + fx).clamp(0, w as i32 - 1) as usize;
            out[(j * 8 + i) as usize] =
                (data[y0 + x0] + data[y0 + x1] + data[y1 + x0] + data[y1 + x1] + 2) >> 2;
        }
    }
    out
}

/// Rebuild aligned reference coefficients using the base JPEG and the stored
/// motion field. Target JPEG values are never required during this operation.
pub(crate) fn apply(base: &[u8], side: &[u8], f: &EnabledFeatures) -> Result<Vec<BlockBasedImage>> {
    let (lp, mut planes) = read_jpeg(&mut Cursor::new(base), &limited(f), |_, _| {})?;
    let h = &lp.jpeg_header;
    let b = Layout::read(h, &planes)?;
    let (tables, field) = unpack(&b, side)?;
    let stationary = field.iter().all(|s| *s == (0, 0));
    for (c, plane) in planes.iter_mut().enumerate() {
        let same_q = b.quant[c] == tables[c];
        if stationary && same_q {
            continue;
        }
        let (sx, sy) = b.scale[c];
        let (w, height) = (b.width.div_ceil(sx), b.height.div_ceil(sy));
        let pixels = raster(plane, &b.quant[c], w, height, |v| v)?;
        let mut out = BlockBasedImage::new(h, c, 0, h.cmp_info[0].bcv)?;
        let bw = plane.get_block_width() as usize;
        let bh = plane.get_original_height() as usize;
        for y in 0..bh {
            let tile_y = (y * 8 * sy / TILE).min(b.height.div_ceil(TILE) - 1);
            for x in 0..bw {
                let tile_x = (x * 8 * sx / TILE).min(b.width.div_ceil(TILE) - 1);
                let (dx, dy) = field[tile_y * b.width.div_ceil(TILE) + tile_x];
                let x2 = (x as i32) * 16 + dx * 2 / sx as i32;
                let y2 = (y as i32) * 16 + dy * 2 / sy as i32;
                // Aligned blocks can retain the original coefficients exactly.
                let block = if same_q
                    && x2 % 16 == 0
                    && y2 % 16 == 0
                    && (0..bw as i32 * 16).contains(&x2)
                    && (0..bh as i32 * 16).contains(&y2)
                {
                    let src = (y2 as usize / 16) * bw + x2 as usize / 16;
                    *plane.get_block(src as u32).get_block()
                } else {
                    forward(&shifted(&pixels, w, height, x2, y2), &tables[c])
                };
                out.append_block(AlignedBlock::new(block));
            }
        }
        *plane = out;
    }
    Ok(planes)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn motion_basis_and_rounding() {
        let mut a = [0i16; 64];
        a[0] = 29;
        a[8] = 53; // horizontal cosine, invariant vertically
        let q = [3; 64];
        let pixels = inverse(&a, &q);
        assert_eq!(pixels[..8], pixels[56..]);
        assert!(pixels[0] > pixels[7]);
        assert_eq!(forward(&pixels, &q), a);
        a[1] = -11;
        a[28] = 7;
        a[61] = -5;
        assert_eq!(forward(&inverse(&a, &q), &q), a);
        for input in [i16::MIN, i16::MAX] {
            let projected = inverse(&[input; 64], &[u16::MAX; 64]);
            assert!(projected.iter().all(|v| (-1024..=1016).contains(v)));
            let _ = forward(&projected, &[u16::MAX; 64]);
        }
    }

    #[test]
    fn motion_chroma_midpoints_and_borders() {
        let samples = [-24, 8, 0, 32];
        let view = shifted(&samples, 2, 2, -1, -1);
        assert_eq!(view[0], -24);
        assert_eq!(view[1], -8);
        assert_eq!(view[8], -12);
        assert_eq!(view[9], 4);
        assert_eq!(view[63], 32);
    }

    #[test]
    fn motion_side_boundaries() {
        let layout = |n, q| Layout {
            width: n,
            height: n,
            scale: vec![(1, 1)],
            quant: vec![[q; 64]],
        };
        let small = layout(61, 1);
        let mut raw = pack(&small, &small, &[(-120, 119)]).unwrap();
        assert_eq!(raw[8], 0);
        assert_eq!(unpack(&small, &raw).unwrap().1, [(-120, 119)]);
        raw[9] = 128;
        assert!(unpack(&small, &raw).is_err());
        let a = layout(513, 4);
        let b = layout(513, 3);
        let field = vec![(-7, 3); a.tiles()];
        let mut stream = pack(&a, &b, &field).unwrap();
        assert_eq!(stream[8], 1);
        let decoded = unpack(&b, &stream).unwrap();
        assert_eq!(decoded.0, a.quant);
        assert_eq!(decoded.1, field);
        for n in 0..stream.len() {
            assert!(unpack(&b, &stream[..n]).is_err());
        }
        assert!(unpack(&small, &stream).is_err());
        stream.push(0);
        assert!(unpack(&b, &stream).is_err());
    }

    #[test]
    fn motion_synthetic_translation() {
        let (w, h) = (389usize, 317usize);
        let levels = |data| {
            let mut v = vec![Level { w, h, data }];
            for i in 0..3 {
                v.push(v[i].half().unwrap());
            }
            v
        };
        let mut seed = 73u32;
        let base = levels(
            (0..w * h)
                .map(|_| {
                    seed = seed.wrapping_mul(1664525).wrapping_add(1013904223);
                    (seed >> 24) as u8
                })
                .collect(),
        );
        assert!(estimate(&base, &base).iter().all(|&s| s == (0, 0)));
        for (dx, dy) in [(-7, 13), (37, -26), (1, 0)] {
            let mut d = vec![0; w * h];
            for y in 0..h {
                for x in 0..w {
                    let sx = (x as i32 + dx).clamp(0, w as i32 - 1) as usize;
                    let sy = (y as i32 + dy).clamp(0, h as i32 - 1) as usize;
                    d[y * w + x] = base[0].data[sy * w + sx].saturating_add(10);
                }
            }
            let field = estimate(&levels(d), &base);
            let matched = field.iter().filter(|&&v| v == (dx, dy)).count();
            assert!(
                matched * 2 > field.len(),
                "expected ({dx},{dy}), got {field:?}"
            );
        }
    }
}

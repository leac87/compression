//! Adaptive additive log-odds corrections learned online, separately per JPEG.
//! Each context models what is still surprising under the other contexts.
//! Both sides see the identical rounded probabilities, events and order.
use super::*;
use std::sync::OnceLock;

// Rounded 1024 * ln(p/(256-p)); zero maps to one. No floats at runtime.
const LOGIT: [i16; 256] = [
    -5674, -5674, -4960, -4541, -4243, -4010, -3819, -3657, -3516, -3392, -3280, -3178, -3085,
    -2998, -2918, -2843, -2773, -2707, -2644, -2584, -2527, -2473, -2421, -2371, -2323, -2277,
    -2232, -2189, -2147, -2107, -2068, -2030, -1993, -1957, -1921, -1887, -1854, -1821, -1789,
    -1758, -1727, -1697, -1667, -1638, -1610, -1582, -1555, -1528, -1502, -1475, -1450, -1425,
    -1400, -1375, -1351, -1327, -1304, -1280, -1257, -1235, -1212, -1190, -1168, -1146, -1125,
    -1104, -1083, -1062, -1041, -1021, -1001, -981, -961, -941, -922, -902, -883, -864, -845, -826,
    -807, -789, -770, -752, -734, -716, -698, -680, -662, -644, -627, -609, -592, -575, -557, -540,
    -523, -506, -489, -472, -455, -439, -422, -405, -389, -372, -356, -339, -323, -306, -290, -274,
    -257, -241, -225, -209, -193, -176, -160, -144, -128, -112, -96, -80, -64, -48, -32, -16, 0,
    16, 32, 48, 64, 80, 96, 112, 128, 144, 160, 176, 193, 209, 225, 241, 257, 274, 290, 306, 323,
    339, 356, 372, 389, 405, 422, 439, 455, 472, 489, 506, 523, 540, 557, 575, 592, 609, 627, 644,
    662, 680, 698, 716, 734, 752, 770, 789, 807, 826, 845, 864, 883, 902, 922, 941, 961, 981, 1001,
    1021, 1041, 1062, 1083, 1104, 1125, 1146, 1168, 1190, 1212, 1235, 1257, 1280, 1304, 1327, 1351,
    1375, 1400, 1425, 1450, 1475, 1502, 1528, 1555, 1582, 1610, 1638, 1667, 1697, 1727, 1758, 1789,
    1821, 1854, 1887, 1921, 1957, 1993, 2030, 2068, 2107, 2147, 2189, 2232, 2277, 2323, 2371, 2421,
    2473, 2527, 2584, 2644, 2707, 2773, 2843, 2918, 2998, 3085, 3178, 3280, 3392, 3516, 3657, 3819,
    4010, 4243, 4541, 4960, 5674,
];
fn inverse() -> &'static [u8; 12289] {
    static TABLE: OnceLock<[u8; 12289]> = OnceLock::new();
    TABLE.get_or_init(|| {
        let mut p = 1;
        std::array::from_fn(|i| {
            let z = (i as i32 - 6144) * 2;
            while p < 255 && i32::from(LOGIT[p]) + i32::from(LOGIT[p + 1]) < z {
                p += 1;
            }
            p as u8
        })
    })
}
#[derive(Clone, Copy, Default)]
struct Correction {
    offset: i32,
    variance: u32,
}
#[derive(Default)]
pub(super) struct Mix {
    weights: Vec<Correction>,
    activation: [usize; 12],
    n: usize,
    p: u32,
    prev: [Vec<u8>; 4],
    above: u32,
    agree: u32,
    energy: u32,
    history: AlignedBlock,
    left: AlignedBlock,
    up: AlignedBlock,
    nz: u32,
    remaining: u32,
    pos: u32,
    idx: usize,
    local: i32,
    scan: u32,
    run: u32,
    last: u32,
}
impl Mix {
    #[inline(always)]
    fn start(&mut self, p: u32) {
        self.n = 0;
        self.p = p;
    }
    #[inline(always)]
    fn key(&mut self, id: u32, ctx: u32) {
        let index = Predictor::key(ctx.wrapping_mul(43).wrapping_add(id), 20);
        self.activation[self.n] = index;
        self.n += 1;
    }
    #[inline(always)]
    fn estimate(&mut self) -> u32 {
        let mut log = i32::from(LOGIT[self.p as usize]);
        for &i in &self.activation[..self.n] {
            log += (self.weights[i].offset + 128) >> 8;
        }
        self.p = u32::from(inverse()[(log + 6144).clamp(0, 12288) as usize]);
        self.p
    }
    #[inline(always)]
    pub(super) fn update(&mut self, bit: bool) {
        let delta = (i32::from(!bit) * 256 - self.p as i32) * 100000;
        let curvature = ((self.p * (256 - self.p) + 128) >> 8).max(1);
        for &i in &self.activation[..self.n] {
            let node = &mut self.weights[i];
            node.variance = (node.variance + curvature).min(65536);
            node.offset =
                (node.offset + delta / (1900 + node.variance as i32)).clamp(-1400000, 1400000);
        }
    }
}
#[inline(always)]
fn depth(x: i32) -> u32 {
    (1 + x.unsigned_abs()).ilog2().min(7)
}
#[inline(always)]
fn bucket(p: u32) -> u32 {
    ((i32::from(LOGIT[p as usize]) + 6144) / 640) as u32
}

impl Predictor {
    #[inline(always)]
    pub(super) fn tuned(&self) -> bool {
        matches!(self.mode, Mode::Strong | Mode::Aligned | Mode::Shuffle)
    }
    pub(super) fn begin_patch(&mut self, image: &BlockBasedImage, x: u32) {
        let s = &mut self.mix;
        if s.weights.is_empty() {
            s.weights = vec![Correction::default(); 1 << 20];
        }
        let prev = &mut s.prev[self.comp];
        if prev.is_empty() {
            prev.resize(self.width as usize, 2);
        }
        self.x = x as usize;
        let a = u32::from(prev[self.x]);
        let l = if x > 0 {
            u32::from(prev[self.x - 1])
        } else {
            a
        };
        s.above = (a + l + 1) / 2;
        s.energy = 0;
        s.agree = 0;
        s.history = AlignedBlock::default();
        let pos = self.row_start + x;
        s.left = if x > 0 {
            AlignedBlock::new(*image.get_block(pos - 1).get_block())
        } else {
            AlignedBlock::default()
        };
        s.up = if self.row_start > 0 {
            AlignedBlock::new(*image.get_block(pos - self.width).get_block())
        } else {
            AlignedBlock::default()
        };
        s.nz = 0;
        s.remaining = 0;
        s.scan = 0;
        s.run = 0;
        s.last = 0;
    }
    #[inline(always)]
    pub fn side_prior(&mut self, p: i32, remaining: u8, position: usize) {
        if self.tuned() {
            self.mix.local = p;
            self.mix.remaining = u32::from(remaining);
            self.mix.pos = position as u32;
        }
    }
    #[inline(always)]
    pub fn record(&mut self, v: i16) {
        if !self.tuned() {
            return;
        }
        let s = &mut self.mix;
        s.history.set_coefficient(s.idx, v);
        let u = i32::from(v);
        s.run = if v == 0 { s.run + 1 } else { 0 };
        s.last = depth(u);
        s.scan += 1;
        if self.mode != Mode::Strong {
            let a = self.r.clamp(-24, 24);
            let b = u.clamp(-24, 24);
            let energy = a.unsigned_abs() + b.unsigned_abs();
            s.energy += energy;
            s.agree += energy - (a - b).unsigned_abs();
            s.prev[self.comp][self.x] =
                ((8 * s.agree + 2 * s.above + s.energy / 2) / (s.energy + 2)).min(8) as u8;
        }
    }
    pub(super) fn set_index(&mut self, idx: usize) {
        self.mix.idx = idx;
    }
    pub(super) fn reset_edge(&mut self) {
        self.mix.scan = 0;
        self.mix.run = 0;
        self.mix.last = 0;
    }
    pub(super) fn patch_count(&mut self) {
        if self.mix.scan == 0 {
            self.mix.nz = self.prefix;
        }
    }
    #[inline(always)]
    pub(super) fn predict_mix(&mut self, c: C, p: u32) -> u32 {
        let s = &mut self.mix;
        let p = p.clamp(1, 255);
        s.start(p);
        let tag = match c {
            C::Coef(_) => 0,
            C::Edge(_) => 1,
            C::DC(_) => 2,
            C::NonZero7x7Count => 3,
            C::NonZeroEdgeCount => 4,
            _ => return p,
        };
        let r = self.r.abs();
        let (class, refkey, stage) = match c {
            C::NonZero7x7Count | C::NonZeroEdgeCount => {
                self.kind = 1;
                let threshold = ((self.prefix << 1) | 1) << (self.tail - 1);
                (0, Self::distance(r - threshold as i32), self.tail)
            }
            C::Coef(S::Exp) | C::Edge(S::Exp) | C::DC(S::Exp) => {
                self.kind = 2;
                if self.len == 0 {
                    (1, depth(r), self.band)
                } else {
                    (2, Self::distance(r - (1 << self.len)), self.len.min(7))
                }
            }
            C::Coef(S::Sign) | C::Edge(S::Sign) | C::DC(S::Sign) => {
                self.kind = 3;
                (3, depth(r) * 2 + u32::from(self.r < 0), self.len.min(7))
            }
            _ => {
                self.kind = 4;
                let threshold = ((self.prefix << 1) | 1) << (self.tail - 1);
                (4, Self::distance(r - threshold as i32), self.tail.min(7))
            }
        };
        let a = (tag * 5 + class) * 2 + u32::from(self.comp != 0);
        let b = bucket(p);
        let group = a * 20 + b;
        let size = (s.nz + 2) / 4;
        let idx = s.idx;
        s.key(0, group);
        s.key(1, group * 8 + stage);
        if tag <= 1 && class == 1 {
            let avail = if tag == 0 { 49 - s.scan } else { 7 - s.scan };
            if s.remaining == avail {
                s.p = 1;
                s.n = 0;
                return 1;
            }
            let fullness = (s.remaining * 20 + avail / 2) / avail;
            let proximity = if s.remaining < 4 {
                s.remaining
            } else {
                (s.remaining + 8) / 3
            };
            let ac = if idx >= 8 && idx % 8 != 0 {
                let v = i32::from(s.history.get_coefficient(idx - 1));
                let u = i32::from(s.history.get_coefficient(idx - 8));
                depth(v.abs() + u.abs())
            } else {
                s.last
            };
            s.key(2, (group * 21 + fullness) * 6 + self.band);
            s.key(3, (a * 65 + idx as u32) * 50 + s.remaining);
            s.key(4, (group * 16 + size) * 8 + stage);
            s.key(5, (group * 8 + ac) * 8 + stage);
            s.key(6, (group * 8 + s.run.min(7)) * 20 + proximity);
            s.key(
                7,
                (group * 21 + fullness) * 8 + s.local.unsigned_abs().min(7),
            );
        } else if tag == 0 && class == 3 {
            // Phase of an aligned DCT in the preceding block.
            let l = i32::from(s.left.get_coefficient(idx)) * if idx & 8 == 0 { 1 } else { -1 };
            let t = i32::from(s.up.get_coefficient(idx)) * if idx & 1 == 0 { 1 } else { -1 };
            let dir = |x: i32| depth(x) * 2 + u32::from(x < 0);
            s.key(8, (a * 8 + self.band) * 16 + dir(l));
            s.key(9, (a * 8 + self.band) * 16 + dir(t));
            s.key(10, ((a * 8 + stage) * 8 + self.band) * 16 + dir(l + t));
        } else if tag == 1 && (class == 2 || class == 3 || class == 4) {
            s.key(11, (group * 16 + size) * 8 + stage);
            s.key(
                12,
                (group * 8 + stage) * 20 + Self::distance(s.local.abs() - (1 << self.len)),
            );
        } else if tag == 0 && class == 2 {
            let low = depth(
                i32::from(s.history.get_coefficient(idx - 8)).abs()
                    + i32::from(s.history.get_coefficient(idx - 1)).abs(),
            );
            s.key(13, (group * 16 + size) * 8 + stage);
            s.key(14, ((group * 8 + self.band) * 8 + stage) * 8 + low);
            s.key(15, (group * 8 + s.last) * 8 + self.band);
            s.key(16, ((a * 8 + stage) * 64 + idx as u32) * 16 + size);
        } else if tag == 3 {
            let l = u32::from(s.left.get_count_of_non_zeros_7x7());
            let t = u32::from(s.up.get_count_of_non_zeros_7x7());
            s.key(17, (group * 8 + stage) * 16 + (l.abs_diff(t) / 4));
            s.key(18, (group * 16 + l / 4) * 16 + t / 4);
        } else {
            s.key(19, (group * 16 + size) * 8 + stage);
        }
        if self.mode != Mode::Strong {
            // Empirical match quality from past blocks and the already decoded
            // portion of this one. Never consult a future coefficient.
            let quality = ((s.agree * 8 + s.above * 15 + s.energy / 2) / (s.energy + 15)).min(8);
            let ctx = a * 20 + refkey;
            let detail = (quality + 1) / 2;
            s.key(20, ctx * 20 + b);
            s.key(21, (ctx * 8 + stage) * 10 + b / 2);
            s.key(22, (ctx * 8 + stage) * 5 + detail);
            s.key(23, (ctx * 5 + detail) * 10 + b / 2);
            if class == 3 {
                s.key(24, ((ctx * 8 + stage) * 8 + self.band) * 5 + detail);
                s.key(25, (ctx * 9 + quality) * 8 + self.band);
            }
        }
        s.estimate()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn mixer_round_trip() {
        for i in 1..256 {
            assert_eq!(inverse()[(6144 + i32::from(LOGIT[i])) as usize] as usize, i);
        }
    }
}

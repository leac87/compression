//! Experimental conditional probability model, separate from stock Lepton.
//! Encoder and decoder receive the same previously restored JPEG. The current
//! photograph contributes only through decisions both sides have already made.
mod mix;
use crate::jpeg::block_based_image::{AlignedBlock, BlockBasedImage};
use crate::metrics::{ModelComponent as C, ModelSubComponent as S};
use crate::structs::lepton_file_writer::read_jpeg;
use crate::{EnabledFeatures, Result};
use std::{io::Cursor, sync::Arc};

/// Conditional model to use inside a single-partition Lepton stream.
/// Conditional payloads are private to this experiment, never standard .lep files.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Default)]
pub enum Mode {
    /// Unmodified Lepton probabilities.
    #[default]
    Stock,
    /// Model just the AC signs in the 7x7 interior.
    Sign,
    /// Condition the full binary decision sequence on a reference.
    Cross,
    /// Run the same probability estimator without a reference.
    Blind,
    /// Use the reference with block order reversed.
    Reverse,
    /// Use just the corresponding reference significance bit for AC occupancy.
    Coordinate,
    /// Use the majority of three reference significance bits for AC occupancy.
    Majority,
    /// Adaptive mixture of spatial and cross-photo estimates.
    Adaptive,
    /// Same mixture, with the reference block order reversed.
    ReverseAdaptive,
    /// Fisher-Yates permutation of the reference blocks, for a negative control.
    Permute,
    /// Causal log-odds adjustments within one image only.
    Strong,
    /// Add reference contexts to the same single-image learner.
    Aligned,
    /// Run that learner after permuting projected reference blocks.
    Shuffle,
}

pub(crate) struct Reference {
    mode: Mode,
    planes: Vec<BlockBasedImage>,
}

impl std::fmt::Debug for Reference {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_tuple("Reference").field(&self.mode).finish()
    }
}

impl EnabledFeatures {
    /// Store geometry and any changed quantization tables.
    pub fn mesh_field(&self, target: &[u8], base: &[u8], geometry: &[u8]) -> Result<Vec<u8>> {
        crate::motion::mesh::plan_mesh(target, base, geometry, self)
    }
    /// Rebuild the subpixel projection without access to the target JPEG.
    pub fn condition_mesh(&mut self, base: &[u8], side: &[u8], mode: Mode) -> Result<()> {
        self.collection = None;
        let planes = crate::motion::mesh::apply_mesh(base, side, self, 0)?;
        self.collection = Some(Arc::new(Reference { mode, planes }));
        Ok(())
    }
    /// Emit a local, reproducible, temporary projection. This is never sent.
    /// Raster order of 8x8 blocks and zigzag order within a block, Q3 units.
    pub fn forecast(&self, base: &[u8], side: &[u8], shuffle: bool) -> Result<Vec<u8>> {
        let planes = crate::motion::mesh::apply_mesh(base, side, self, 3)?;
        let mut buf = vec![0u8; 32];
        buf[..4].copy_from_slice(b"CPJ2");
        for (c, p) in planes.iter().enumerate() {
            let w = p.get_block_width();
            let h = p.get_original_height();
            let k = 8 + c * 8;
            buf[k..k + 2].copy_from_slice(&(w as u16).to_le_bytes());
            buf[k + 2..k + 4].copy_from_slice(&(h as u16).to_le_bytes());
            let offset = buf.len() as u32;
            buf[k + 4..k + 8].copy_from_slice(&offset.to_le_bytes());
            let mut order: Vec<u32> = (0..w * h).collect();
            if shuffle {
                let mut seed = 0xa24d_7bc5u32 ^ c as u32;
                for i in (1..order.len()).rev() {
                    seed ^= seed << 13;
                    seed ^= seed >> 17;
                    seed ^= seed << 5;
                    let j = ((u64::from(seed) * (i as u64 + 1)) >> 32) as usize;
                    order.swap(i, j);
                }
            }
            for i in order {
                let b = p.get_block(i);
                for idx in crate::consts::ZIGZAG_TO_TRANSPOSED {
                    buf.extend_from_slice(&b.get_coefficient(usize::from(idx)).to_le_bytes());
                }
            }
        }
        Ok(buf)
    }

    /// Independent diagnostic stream of the two lowest AC signs. No use by a codec.
    pub fn sign_profile(&self, target: &[u8], base: &[u8], side: &[u8]) -> Result<Vec<u8>> {
        let reference = crate::motion::mesh::apply_mesh(base, side, self, 0)?;
        let actual = read_jpeg(&mut Cursor::new(target), self, |_, _| {})?.1;
        let a = &actual[0];
        let b = &reference[0];
        let w = a.get_block_width();
        let h = a.get_original_height();
        if w != b.get_block_width() || h != b.get_original_height() {
            return Err(crate::LeptonError::new(
                crate::ExitCode::UnsupportedJpeg,
                "profile dimensions mismatch",
            ));
        }
        let mut out = Vec::new();
        out.extend_from_slice(&w.to_le_bytes());
        out.extend_from_slice(&h.to_le_bytes());
        for i in 0..w * h {
            for j in [8usize, 1] {
                for block in [b.get_block(i), a.get_block(i)] {
                    out.push((1 + block.get_coefficient(j).signum()) as u8);
                }
            }
        }
        Ok(out)
    }

    /// Estimate an alignment at encode time. Only the returned bytes are required for replay.
    pub fn motion_field(&self, target: &[u8], base: &[u8]) -> Result<Vec<u8>> {
        crate::motion::plan(target, base, self)
    }

    /// Reproject reference blocks from the transmitted motion field.
    pub fn condition_motion(&mut self, base: &[u8], side: &[u8]) -> Result<()> {
        self.collection = None;
        let planes = crate::motion::apply(base, side, self)?;
        self.collection = Some(Arc::new(Reference {
            mode: Mode::Cross,
            planes,
        }));
        Ok(())
    }

    /// Average the previous two restored coefficient arrays. Half-integers
    /// round away from zero. No fitted parameter or mask is sent.
    pub fn condition_pair(&mut self, later: &[u8], earlier: &[u8]) -> Result<()> {
        self.collection = None;
        let mut planes = read_jpeg(&mut Cursor::new(later), self, |_, _| {})?.1;
        let other = read_jpeg(&mut Cursor::new(earlier), self, |_, _| {})?.1;
        for (a, b) in planes.iter_mut().zip(&other) {
            if a.get_block_width() != b.get_block_width()
                || a.get_original_height() != b.get_original_height()
            {
                continue;
            }
            for i in 0..a.get_block_width() * a.get_original_height() {
                let mut avg = [0i16; 64];
                for ((target, &v), &w) in avg
                    .iter_mut()
                    .zip(a.get_block(i).get_block())
                    .zip(b.get_block(i).get_block())
                {
                    let s = i32::from(v) + i32::from(w);
                    *target = ((s + s.signum()) / 2) as i16;
                }
                a.set_block_data(i, AlignedBlock::new(avg));
            }
        }
        self.collection = Some(Arc::new(Reference {
            mode: Mode::Cross,
            planes,
        }));
        Ok(())
    }

    /// Set the decoder-visible reference before starting the next image.
    pub fn condition(&mut self, mode: Mode, jpeg: Option<&[u8]>) -> Result<()> {
        self.collection = None;
        if mode == Mode::Stock {
            return Ok(());
        }
        let planes = if matches!(mode, Mode::Blind | Mode::Strong) {
            Vec::new()
        } else {
            read_jpeg(&mut Cursor::new(jpeg.unwrap_or_default()), self, |_, _| {})?.1
        };
        self.collection = Some(Arc::new(Reference { mode, planes }));
        Ok(())
    }
}

#[derive(Clone, Copy, Default)]
struct Count {
    zero: u16,
    total: u16,
}

impl Count {
    #[inline(always)]
    fn update(&mut self, bit: bool) {
        if self.total >= 1024 {
            self.total = (self.total + 1) >> 1;
            self.zero = (self.zero + 1) >> 1;
        }
        self.total += 1;
        self.zero += u16::from(!bit);
    }
    #[inline(always)]
    fn estimate(self, p: u32, weight: u32) -> u32 {
        let den = u32::from(self.total) + weight;
        (p * weight + u32::from(self.zero) * 256 + den / 2) / den
    }
}

#[derive(Default)]
pub(crate) struct Predictor {
    mix: mix::Mix,
    count7: bool,
    mode: Mode,
    reference: Option<Arc<Reference>>,
    comp: usize,
    row_start: u32,
    width: u32,
    height: u32,
    source: AlignedBlock,
    band: u32,
    r: i32,
    len: u32,
    tail: u32,
    prefix: u32,
    kind: u8,
    flip: bool,
    coarse: Vec<Count>,
    fine: Vec<Count>,
    keys: [usize; 2],
    // Online posterior for the reference expert. One tile of state per block column.
    trust: [Vec<u16>; 4],
    x: usize,
    weight: u32,
    expert: u32,
    prior: u32,
    order: [Vec<u32>; 4],
}

impl Predictor {
    #[inline(always)]
    pub fn active(&self) -> bool {
        self.mode != Mode::Stock
    }

    pub fn row(&mut self, f: &EnabledFeatures, comp: usize, y: u32, image: &BlockBasedImage) {
        if let Some(r) = &f.collection {
            if !self.active() {
                self.mode = r.mode;
                self.reference = Some(r.clone());
                self.coarse = vec![Count::default(); 1 << 16];
                self.fine = vec![Count::default(); 1 << 19];
            }
            self.comp = comp;
            self.width = image.get_block_width();
            self.height = image.get_original_height();
            self.row_start = y * self.width;
            if matches!(self.mode, Mode::Permute | Mode::Shuffle) && self.order[comp].is_empty() {
                let mut seed = 0xa24d_7bc5u32 ^ (comp as u32);
                let a = &mut self.order[comp];
                a.extend(0..self.width * self.height);
                for i in (1..a.len()).rev() {
                    seed ^= seed << 13;
                    seed ^= seed >> 17;
                    seed ^= seed << 5;
                    let j = ((u64::from(seed) * (i as u64 + 1)) >> 32) as usize;
                    a.swap(i, j);
                }
            }
            if self.gated() && self.trust[comp].is_empty() {
                self.trust[comp] = vec![32768; self.width as usize];
            }
        }
    }

    #[inline(always)]
    fn gated(&self) -> bool {
        matches!(self.mode, Mode::Adaptive | Mode::ReverseAdaptive)
    }

    pub fn block(&mut self, x: u32, image: &BlockBasedImage) {
        if !self.active() {
            return;
        }
        if self.gated() {
            self.x = x as usize;
            let previous = &self.trust[self.comp];
            let above = u32::from(previous[self.x]);
            let left = if x > 0 {
                u32::from(previous[self.x - 1])
            } else {
                above
            };
            // The 1/16 restart keeps either explanation reachable after an occlusion.
            self.weight = 4096 + ((left + above) * 7 >> 4);
        }
        let plane = self
            .reference
            .as_ref()
            .and_then(|r| r.planes.get(self.comp))
            .filter(|p| {
                p.get_block_width() == self.width && p.get_original_height() == self.height
            });
        self.r = 0;
        if let Some(p) = plane {
            let pos = self.row_start + x;
            let idx = match self.mode {
                Mode::Reverse | Mode::ReverseAdaptive => self.width * self.height - 1 - pos,
                Mode::Permute | Mode::Shuffle => self.order[self.comp][pos as usize],
                _ => pos,
            };
            let b = p.get_block(idx);
            self.source = AlignedBlock::new(*b.get_block());
            self.r = i32::from(b.get_count_of_non_zeros_7x7());
        } else {
            self.source = AlignedBlock::default();
        }
        self.tail = 6;
        self.prefix = 0;
        if self.tuned() {
            self.count7 = true;
            self.begin_patch(image, x);
        }
    }

    #[inline(always)]
    fn coeff(&self, idx: usize) -> i32 {
        i32::from(self.source.get_coefficient(idx))
    }

    pub fn edge_count(&mut self, horizontal: bool) {
        if !self.active() {
            return;
        }
        let step = if horizontal { 8 } else { 1 };
        self.r = (1..=7).map(|i| i32::from(self.coeff(i * step) != 0)).sum();
        self.tail = 3;
        self.prefix = 0;
        if self.tuned() {
            self.count7 = false;
            self.reset_edge();
        }
    }

    pub fn select(&mut self, idx: usize) {
        if !self.active() {
            return;
        }
        self.len = 0;
        self.r = self.coeff(idx);
        if self.tuned() {
            self.set_index(idx);
        }
        let diag = idx % 8 + idx / 8;
        self.band = (diag / 2).min(5) as u32;
        if self.mode == Mode::Majority {
            // Two adjacent frequencies on the anti-diagonal, with a boundary
            // replicate. The coordinate ablation uses the center alone.
            let u = idx / 8;
            let v = idx % 8;
            let a = if u > 0 && v < 7 { idx - 7 } else { idx };
            let b = if u < 7 && v > 0 { idx + 7 } else { idx };
            self.r = i32::from([idx, a, b].iter().filter(|i| self.coeff(**i) != 0).count() >= 2);
        }
    }

    pub fn dc(&mut self, spatial: i32) {
        if !self.active() {
            return;
        }
        self.len = 0;
        self.band = 6;
        self.r = if matches!(self.mode, Mode::Blind | Mode::Strong) {
            0
        } else {
            self.coeff(0) - spatial
        };
    }

    // Distances from the next binary split. Values near the boundary receive
    // separate contexts, including an exact equality bin.
    #[inline(always)]
    fn distance(d: i32) -> u32 {
        let n = d.unsigned_abs();
        if n == 0 {
            0
        } else {
            1 + 2 * n.ilog2().min(8) + u32::from(d > 0)
        }
    }

    #[inline(always)]
    fn key(id: u32, bits: u32) -> usize {
        (id.wrapping_mul(0x9e37_79b1) >> (32 - bits)) as usize
    }

    pub fn predict(&mut self, c: C, p: u32) -> u32 {
        self.kind = 0;
        if self.tuned() {
            return self.predict_mix(c, p);
        }
        let short = matches!(self.mode, Mode::Coordinate | Mode::Majority);
        if self.mode == Mode::Sign && !matches!(c, C::Coef(S::Sign) | C::Coef(S::Exp)) {
            return p;
        }
        if short && !matches!(c, C::Coef(S::Exp) | C::Edge(S::Exp)) {
            return p;
        }
        self.flip = false;
        let tag = match c {
            C::Coef(_) => 0,
            C::Edge(_) => 1,
            C::DC(_) => 2,
            C::NonZero7x7Count => 3,
            C::NonZeroEdgeCount => 4,
            _ => return p,
        };
        let r = self.r.abs();
        let (class, feature, detail) = match c {
            C::NonZero7x7Count | C::NonZeroEdgeCount => {
                self.kind = 1;
                let threshold = ((self.prefix << 1) | 1) << (self.tail - 1);
                (0, Self::distance(r - threshold as i32), self.tail)
            }
            C::Coef(S::Exp) | C::Edge(S::Exp) | C::DC(S::Exp) => {
                self.kind = 2;
                if self.mode == Mode::Sign || (short && self.len != 0) {
                    return p;
                }
                if self.len == 0 {
                    (
                        1,
                        if short {
                            u32::from(r != 0)
                        } else {
                            (r as u32 + 1).ilog2().min(7)
                        },
                        self.band,
                    )
                } else {
                    (2, Self::distance(r - (1_i32 << self.len)), self.len.min(6))
                }
            }
            C::Coef(S::Sign) | C::Edge(S::Sign) | C::DC(S::Sign) => {
                self.kind = 3;
                if self.r == 0 {
                    return p;
                }
                self.flip = self.r < 0;
                (
                    3,
                    (r as u32).ilog2().min(6),
                    self.len.min(6) * 8 + self.band,
                )
            }
            _ => {
                self.kind = 4;
                let threshold = ((self.prefix << 1) | 1) << (self.tail - 1);
                (4, Self::distance(r - threshold as i32), self.tail.min(6))
            }
        };
        // Work in the reference orientation for sign predictions.
        let p = if self.flip { 256 - p } else { p };
        let bucket = if p < 16 {
            p / 4
        } else if p >= 240 {
            19 + (p - 240) / 4
        } else {
            4 + (p - 16) / 15
        };
        let ctx =
            (((class * 5 + tag) * 2 + u32::from(self.comp != 0)) * 24 + feature) * 24 + bucket;
        // Direct addresses for the coarse context. Fine contexts share a bounded table.
        let a = ctx as usize;
        let b = Self::key(ctx * 64 + detail, 19);
        self.keys = [a, b];
        self.kind |= 128;
        let back = self.coarse[a].estimate(p, 24);
        let adj = self.fine[b].estimate(back, 40).clamp(1, 255);
        let q = if self.flip { 256 - adj } else { adj };
        if !self.gated() {
            return q;
        }
        self.prior = if self.flip { 256 - p } else { p };
        self.expert = q;
        (self.weight * q + (65536 - self.weight) * self.prior + 32768) >> 16
    }

    #[inline(always)]
    pub fn observe(&mut self, bit: bool) {
        if self.tuned() {
            self.mix.update(bit);
        }
        if self.kind >= 128 {
            let z = bit ^ self.flip;
            self.coarse[self.keys[0]].update(z);
            self.fine[self.keys[1]].update(z);
            if self.gated() {
                // Bayes update with the observed outcome, before seeing the next one.
                let event = |p: u32| if bit { 256 - p } else { p };
                let a = self.weight * event(self.expert);
                let b = (65536 - self.weight) * event(self.prior);
                let den = u64::from(a + b);
                self.weight = (((u64::from(a) << 16) + den / 2) / den).clamp(1, 65535) as u32;
                self.trust[self.comp][self.x] = self.weight as u16;
            }
        }
        match self.kind & 127 {
            1 | 4 => {
                self.prefix = (self.prefix << 1) | u32::from(bit);
                self.tail -= 1;
                if self.tuned() && self.kind == 1 && self.tail == 0 && self.count7 {
                    self.patch_count();
                }
            }
            2 => self.len += u32::from(bit),
            3 => {
                self.prefix = 1;
                self.tail = self.len.saturating_sub(1);
            }
            _ => (),
        }
    }
}

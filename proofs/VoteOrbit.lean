import VoteSpatial

/- Orbit sums of integer absolute-cost contrasts. -/
namespace SignBridge.Spatial
open Finset

def orbit (f : ℤ → ℤ → ℤ) (a b c d : ℤ) :=
  f (a+b+c) d + f (a-b-c) d - f (a+b-c) d - f (a-b+c) d

def band (x c d : ℤ) := max 0 (min (2*min c d) (c+d-|x|))
def smallest (a b c d : ℤ) := min (min a b) (min c d)
def largest (a b c d : ℤ) := max (max a b) (max c d)
def room (a b c d : ℤ) :=
  max 0 (min (2*smallest a b c d) (a+b+c+d-2*largest a b c d))

theorem band_formula (x c d : ℤ) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    delta (x+c) d - delta (x-c) d = band x c d := by
  have h := delta_even (x+c) d
  have k := delta_even (x-c) d
  simp only [band,abs_eq_max_neg] at *
  omega

set_option maxHeartbeats 1500000 in
theorem room_identity (a b c d : ℤ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    band (a-b) c d - band (a+b) c d = room a b c d := by
  simp only [band,room,smallest,largest,abs_eq_max_neg]
  omega

theorem delta_room (a b c d : ℤ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    orbit delta a b c d = -room a b c d := by
  rw [← room_identity a b c d ha hb hc hd, ← band_formula _ _ _ hc hd,
    ← band_formula _ _ _ hc hd]
  unfold orbit
  ring

lemma slope_unit (a d : ℤ) : slope a d = d * delta a 1 := by
  have h : delta a 1 = sgn a := by
    unfold delta sgn
    split_ifs <;> simp only [abs_eq_max_neg] <;> omega
  rw [slope,h]

theorem slope_room (a b c d : ℤ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    orbit slope a b c d = -(d * room a b c 1) := by
  have h : orbit slope a b c d = d * orbit delta a b c 1 := by
    simp only [orbit,slope_unit]
    ring
  rw [h,delta_room a b c 1 ha hb hc (by decide),mul_neg]

lemma sgn_product (x y : ℤ) : sgn (x*y) = sgn x * sgn y := by
  rcases lt_trichotomy x 0 with hx|hx|hx <;> rcases lt_trichotomy y 0 with hy|hy|hy
  · have h := mul_pos_of_neg_of_neg hx hy
    simp [sgn,h,not_lt.mpr hx.le,not_lt.mpr hy.le,hx,hy]
  · simp [sgn,hy]
  · have h := mul_neg_of_neg_of_pos hx hy
    simp [sgn,h,not_lt.mpr h.le,hx,not_lt.mpr hx.le,hy]
  · simp [sgn,hx]
  · simp [sgn,hx]
  · simp [sgn,hx]
  · have h := mul_neg_of_pos_of_neg hx hy
    simp [sgn,h,not_lt.mpr h.le,hx,hy,not_lt.mpr hy.le]
  · simp [sgn,hy]
  · simp [sgn,mul_pos hx hy,hx,hy]

lemma strip (f : ℤ → ℤ) (h : ∀ x, f (-x) = -f x) (x : ℤ) :
    f x = sgn x * f |x| := by
  rcases lt_trichotomy x 0 with hx|hx|hx
  · rw [abs_of_neg hx,h]
    simp [sgn,hx,not_lt.mpr hx.le]
  · have hh := h 0
    rw [neg_zero] at hh
    have he : f 0 = 0 := by omega
    simp [hx,he]
  · simp [sgn,hx,abs_of_pos hx]

variable {f : ℤ → ℤ → ℤ}

lemma orbit_a (hf : Contrast f) (a b c d : ℤ) :
    orbit f (-a) b c d = -orbit f a b c d := by
  unfold orbit
  rw [show -a+b+c = -(a-b-c) by ring, show -a-b-c = -(a+b+c) by ring,
    show -a+b-c = -(a-b+c) by ring, show -a-b+c = -(a+b-c) by ring]
  simp only [hf.odd]
  ring

lemma orbit_b (f : ℤ → ℤ → ℤ) (a b c d : ℤ) :
    orbit f a (-b) c d = -orbit f a b c d := by
  simp only [orbit,← sub_eq_add_neg,sub_neg_eq_add]
  ring

lemma orbit_c (f : ℤ → ℤ → ℤ) (a b c d : ℤ) :
    orbit f a b (-c) d = -orbit f a b c d := by
  simp only [orbit,← sub_eq_add_neg,sub_neg_eq_add]
  ring

lemma orbit_d (hf : Contrast f) (a b c d : ℤ) :
    orbit f a b c (-d) = -orbit f a b c d := by
  have he (x : ℤ) : f x (-d) = -f x d := by
    have h := hf.joint x d
    rw [hf.odd] at h
    omega
  simp only [orbit,he]
  ring

lemma orbit_sign (hf : Contrast f) (a b c d : ℤ) :
    orbit f a b c d = sgn (a*b*c*d) * orbit f |a| |b| |c| |d| := by
  have ha := strip (fun t => orbit f t b c d) (fun t => orbit_a hf t b c d) a
  have hb := strip (fun t => orbit f |a| t c d) (fun t => orbit_b f |a| t c d) b
  have hc := strip (fun t => orbit f |a| |b| t d) (fun t => orbit_c f |a| |b| t d) c
  have hd := strip (fun t => orbit f |a| |b| |c| t) (fun t => orbit_d hf |a| |b| |c| t) d
  rw [ha,hb,hc,hd]
  simp only [sgn_product,mul_assoc]

theorem orbit_abs (hf : Contrast f) {a b c d : ℤ} (h : 0 ≤ a*b*c*d) :
    orbit f a b c d = orbit f |a| |b| |c| |d| := by
  rcases h.eq_or_lt with he|hp
  · have hz (x y z t : ℤ) (h0 : x*y*z*t = 0) : orbit f x y z t = 0 := by
      rw [orbit_sign hf,h0,(sgn_eq_zero 0).mpr rfl,zero_mul]
    rw [hz _ _ _ _ he.symm,hz _ _ _ _ (by rw [← abs_mul,← abs_mul,← abs_mul,← he,abs_zero])]
  · rw [orbit_sign hf,show sgn (a*b*c*d) = 1 by simp [sgn,hp],one_mul]

end SignBridge.Spatial

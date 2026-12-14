import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/- Integer spatial votes. The input signs here are physical coefficient
   signs, positive for positive AC. phase_set stores their opposites. -/
namespace SignBridge.Spatial
open Finset

def sgn (x : ℤ) : ℤ := if 0 < x then 1 else if x < 0 then -1 else 0
def delta (a z : ℤ) := (|a+z| - |a-z|) / 2
def slope (a g : ℤ) := g * sgn a

lemma sgn_neg (x : ℤ) : sgn (-x) = -sgn x := by
  unfold sgn
  split_ifs <;> omega

theorem delta_formula (a z : ℤ) :
    delta a z = sgn a * sgn z * min |a| |z| := by
  unfold delta sgn
  simp only [abs_eq_max_neg]
  split_ifs <;> simp only [one_mul,neg_mul,zero_mul,mul_zero,neg_neg] <;> omega

lemma delta_even (a z : ℤ) : 2 * delta a z = |a+z| - |a-z| := by
  simp only [delta,abs_eq_max_neg]
  omega

lemma delta_bound (a z : ℤ) : |delta a z| ≤ |z| := by
  simp only [delta,abs_eq_max_neg]
  omega

structure Contrast (f : ℤ → ℤ → ℤ) : Prop where
  odd : ∀ a z, f (-a) z = - f a z
  joint : ∀ a z, f (-a) (-z) = f a z

lemma delta_contrast : Contrast delta := by
  constructor <;> intro a z <;> simp [delta_formula,sgn_neg]

lemma slope_contrast : Contrast slope := by
  constructor <;> intro a z <;> simp [slope,sgn_neg]

variable {ι : Type} [Fintype ι]

/-- The difference accumulator is even before the final division. -/
theorem plane_even (a z : ι → ℤ) :
    (∑ i, (|a i + z i| - |a i - z i|)) = 2 * ∑ i, delta (a i) (z i) := by
  rw [mul_sum]
  exact sum_congr rfl fun i _ => (delta_even _ _).symm

theorem plane_exact (a z : ι → ℤ) :
    (∑ i, (|a i + z i| - |a i - z i|)) / 2 = ∑ i, delta (a i) (z i) := by
  rw [plane_even]
  omega

theorem cheaper_negative (a z : ι → ℤ) :
    (∑ i, |a i - z i|) < (∑ i, |a i + z i|) ↔ 0 < ∑ i, delta (a i) (z i) := by
  have h := plane_even a z
  rw [sum_sub_distrib] at h
  omega

theorem plane_bound (a z : ι → ℤ) :
    |∑ i, delta (a i) (z i)| ≤ ∑ i, |z i| := by
  apply abs_le.mpr
  constructor
  · rw [← sum_neg_distrib]
    exact sum_le_sum fun i _ => (abs_le.mp (delta_bound (a i) (z i))).1
  · exact sum_le_sum fun i _ => (abs_le.mp (delta_bound (a i) (z i))).2

/-- Three prior basis columns and the candidate basis column, at one cell. -/
structure Row where
  a : ℤ
  b : ℤ
  c : ℤ
  d : ℤ
deriving DecidableEq, Inhabited

def Row.flip (r : Row) : Row := ⟨-r.a,-r.b,-r.c,-r.d⟩
def Row.horizontal (r : Row) : Row := ⟨-r.a,r.b,-r.c,r.d⟩
def Row.vertical (r : Row) : Row := ⟨-r.a,-r.b,r.c,r.d⟩
def Row.field (r : Row) (x y z : ℤ) := r.a*x + r.b*y + r.c*z
def Row.cost (r : Row) (f : ℤ → ℤ → ℤ) (x y z d : ℤ) :=
  f (r.field x y z) (r.d * d)

/-- The common sign permits either parity of the target, including derivative
    planes whose reflection signs are reversed at all frequencies. -/
def mir (g : ι → Row) (e : ι → ι) (act : Row → Row) :=
  ∀ i, g (e i) = act (g i) ∨ g (e i) = (act (g i)).flip

structure Reflections (g : ι → Row) : Prop where
  horizontal : ∃ e : Equiv.Perm ι, mir g e Row.horizontal
  vertical : ∃ e : Equiv.Perm ι, mir g e Row.vertical

def score (g : ι → Row) (f : ℤ → ℤ → ℤ) (x y z d : ℤ) :=
  ∑ i, (g i).cost f x y z d

variable {g : ι → Row} {f : ℤ → ℤ → ℤ}

lemma joint_row (hf : Contrast f) (r : Row) (x y z d : ℤ) :
    r.flip.cost f x y z d = r.cost f x y z d := by
  have h : r.flip.field x y z = -r.field x y z := by
    simp only [Row.flip,Row.field]
    ring
  rw [Row.cost,h,Row.cost]
  simp only [Row.flip,neg_mul,hf.joint]

lemma score_odd (hf : Contrast f) (g : ι → Row) (x y z d : ℤ) :
    score g f (-x) (-y) (-z) d = -score g f x y z d := by
  unfold score
  rw [← sum_neg_distrib]
  apply sum_congr rfl
  intro i _
  have h : (g i).field (-x) (-y) (-z) = -(g i).field x y z := by
    unfold Row.field
    ring
  rw [Row.cost,Row.cost,h,hf.odd]

lemma reflect_sum (hf : Contrast f) (e : Equiv.Perm ι) (act : Row → Row)
    (he : mir g e act) (x y z d : ℤ) :
    (∑ i, (act (g i)).cost f x y z d) = score g f x y z d := by
  apply Fintype.sum_equiv e
  intro i
  rcases he i with h|h
  · rw [h]
  · rw [h,joint_row hf]

lemma hscore (hf : Contrast f) (hg : Reflections g) (x y z d : ℤ) :
    score g f (-x) y (-z) d = score g f x y z d := by
  obtain ⟨e,he⟩ := hg.horizontal
  rw [← reflect_sum hf e Row.horizontal he x y z d]
  apply sum_congr rfl
  intro i _
  simp [Row.cost,Row.field,Row.horizontal]

lemma vscore (hf : Contrast f) (hg : Reflections g) (x y z d : ℤ) :
    score g f (-x) (-y) z d = score g f x y z d := by
  obtain ⟨e,he⟩ := hg.vertical
  rw [← reflect_sum hf e Row.vertical he x y z d]
  apply sum_congr rfl
  intro i _
  simp [Row.cost,Row.field,Row.vertical]

/-- The two reflections and global reversal generate all three individual
    sign changes. No linearity of the score or sign independence is used. -/
theorem pure_cubic (hf : Contrast f) (hg : Reflections g)
    (x y z d u v w : ℤ) (hu : u=1 ∨ u= -1) (hv : v=1 ∨ v= -1) (hw : w=1 ∨ w= -1) :
    score g f (u*x) (v*y) (w*z) d = (u*v*w) * score g f x y z d := by
  have fy (i j k : ℤ) : score g f i (-j) k d = -score g f i j k d :=
    (hscore hf hg i (-j) k d).symm.trans (score_odd hf g i j k d)
  have fz (i j k : ℤ) : score g f i j (-k) d = -score g f i j k d :=
    (vscore hf hg i j (-k) d).symm.trans (score_odd hf g i j k d)
  have fx (i j k : ℤ) : score g f (-i) j k d = -score g f i j k d := by
    have h := vscore hf hg i (-j) k d
    rw [neg_neg,fy] at h
    exact h
  rcases hu with rfl|rfl <;> rcases hv with rfl|rfl <;> rcases hw with rfl|rfl <;>
    simp [fx,fy,fz]

def trip (a b c : ℤ) := sgn a * sgn b * sgn c
def control (a b c : ℤ) := if a ≠ 0 ∧ b ≠ 0 ∧ c ≠ 0 then sgn a else 0

lemma sgn_eq_zero (x : ℤ) : sgn x = 0 ↔ x = 0 := by
  by_cases hp : 0 < x
  · simp [sgn,hp,hp.ne']
  by_cases hn : x < 0
  · simp [sgn,hp,hn,hn.ne]
  have hz : x = 0 := by omega
  simp [sgn,hz]

theorem matched_support (a b c : ℤ) :
    trip a b c = 0 ↔ control a b c = 0 := by
  by_cases ha : a = 0
  · simp [control,trip,sgn_eq_zero,ha]
  by_cases hb : b = 0
  · simp [control,trip,sgn_eq_zero,hb]
  by_cases hc : c = 0
  · simp [control,trip,sgn_eq_zero,hc]
  simp [control,trip,sgn_eq_zero,ha,hb,hc]

theorem trip_odd (a b c : ℤ) : trip (-a) (-b) (-c) = -trip a b c := by
  simp [trip,sgn_neg]

def pooled (a : ℤ) (x y : ι → ℤ) :=
  sgn a * sgn (∑ i, sgn (x i) * sgn (y i))

theorem pooled_odd (a : ℤ) (x y : ι → ℤ) :
    pooled (-a) (fun i => -x i) (fun i => -y i) = -pooled a x y := by
  simp [pooled,sgn_neg]

/-- On each plane any fixed amplitudes give a sign-independent absolute
    contrast, hence a sign-independent bin once the denominator is fixed. -/
theorem constant_strength (hf : Contrast f) (hg : Reflections g)
    (x y z d u v w : ℤ) (hu : u=1 ∨ u= -1) (hv : v=1 ∨ v= -1) (hw : w=1 ∨ w= -1) :
    |score g f (u*x) (v*y) (w*z) d| = |score g f x y z d| := by
  rw [pure_cubic hf hg x y z d u v w hu hv hw]
  rcases hu with rfl|rfl <;> rcases hv with rfl|rfl <;> rcases hw with rfl|rfl <;> simp

/-- The arithmetic right shift in the source rounds ties up. -/
def adj (c : ℤ) := (c + 128) / 256

theorem round_defect (c : ℤ) :
    adj c + adj (-c) = if c % 256 = 128 then 1 else 0 := by
  unfold adj
  split <;> omega

end SignBridge.Spatial

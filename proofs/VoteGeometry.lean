import VoteOrbit

/- A signed rectangle is forced to abstain or to point in the cubic
   direction. The two tests for abstention are exact, even at ties. -/
namespace SignBridge.Spatial
open Finset
variable {ι : Type} [Fintype ι] {g : ι → Row} {f : ℤ → ℤ → ℤ}

def Coherent (g : ι → Row) := ∀ i, 0 ≤ (g i).a * (g i).b * (g i).c * (g i).d

def Row.four (r : Row) (x y z d : ℤ) :=
  room |r.a*x| |r.b*y| |r.c*z| |r.d*d|

def Row.three (r : Row) (x y z : ℤ) :=
  |r.d| * room |r.a*x| |r.b*y| |r.c*z| 1

def Quad (a b c d : ℤ) :=
  0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d ∧
  a < b+c+d ∧ b < a+c+d ∧ c < a+b+d ∧ d < a+b+c

def Triangle (a b c : ℤ) :=
  0 < a ∧ 0 < b ∧ 0 < c ∧ a ≤ b+c ∧ b ≤ a+c ∧ c ≤ a+b

lemma room_positive (a b c d : ℤ) : 0 < room a b c d ↔ Quad a b c d := by
  unfold room smallest largest Quad
  omega

lemma room_unit (a b c : ℤ) : 0 < room a b c 1 ↔ Triangle a b c := by
  rw [room_positive]
  unfold Quad Triangle
  omega

lemma room_nonnegative (a b c d : ℤ) : 0 ≤ room a b c d := le_max_left _ _

lemma four_nonnegative (r : Row) (x y z d : ℤ) : 0 ≤ r.four x y z d :=
  room_nonnegative _ _ _ _

lemma three_nonnegative (r : Row) (x y z : ℤ) : 0 ≤ r.three x y z :=
  mul_nonneg (abs_nonneg _) (room_nonnegative _ _ _ _)

lemma three_positive (r : Row) (x y z : ℤ) :
    0 < r.three x y z ↔ r.d ≠ 0 ∧ Triangle |r.a*x| |r.b*y| |r.c*z| := by
  unfold Row.three
  rw [← room_unit]
  constructor
  · intro h
    constructor
    · intro hz
      rw [hz,abs_zero,zero_mul] at h
      exact lt_irrefl _ h
    · exact pos_of_mul_pos_right h (abs_nonneg _)
  · rintro ⟨hd,hr⟩
    exact mul_pos (abs_pos.mpr hd) hr

/-- The four terms are summed with multiplicity, including fixed cells. -/
theorem orbit_sum (hf : Contrast f) (hg : Reflections g) (x y z d : ℤ) :
    4 * score g f x y z d =
      ∑ i, orbit f ((g i).a*x) ((g i).b*y) ((g i).c*z) ((g i).d*d) := by
  have hy : score g f x (-y) z d = -score g f x y z d :=
    (hscore hf hg x (-y) z d).symm.trans (score_odd hf g x y z d)
  have hz : score g f x y (-z) d = -score g f x y z d :=
    (vscore hf hg x y (-z) d).symm.trans (score_odd hf g x y z d)
  have h2 : score g f x (-y) (-z) d = score g f x y z d := by
    simpa using pure_cubic hf hg x y z d 1 (-1) (-1)
      (by decide) (by decide) (by decide)
  have h : 4 * score g f x y z d = score g f x y z d + score g f x (-y) (-z) d -
      score g f x y (-z) d - score g f x (-y) z d := by
    rw [hy,hz,h2]
    ring
  rw [h]
  simp only [orbit,score,Row.cost,Row.field,mul_neg,sub_eq_add_neg,
    sum_add_distrib,sum_neg_distrib]

omit [Fintype ι] in
lemma coherent_scale (hc : Coherent g) (i : ι) {x y z d : ℤ}
    (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z) (hd : 0 ≤ d) :
    0 ≤ ((g i).a*x)*((g i).b*y)*((g i).c*z)*((g i).d*d) := by
  convert mul_nonneg (hc i) (mul_nonneg (mul_nonneg (mul_nonneg hx hy) hz) hd) using 1
  ring

theorem margin_formula (hg : Reflections g) (hc : Coherent g) {x y z d : ℤ}
    (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z) (hd : 0 ≤ d) :
    4 * score g delta x y z d = - ∑ i, (g i).four x y z d := by
  rw [orbit_sum delta_contrast hg,← sum_neg_distrib]
  apply sum_congr rfl
  intro i _
  rw [orbit_abs delta_contrast (coherent_scale hc i hx hy hz hd)]
  exact delta_room _ _ _ _ (abs_nonneg _) (abs_nonneg _) (abs_nonneg _) (abs_nonneg _)

theorem soft_formula (hg : Reflections g) (hc : Coherent g) {x y z : ℤ}
    (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z) :
    4 * score g slope x y z 1 = - ∑ i, (g i).three x y z := by
  rw [orbit_sum slope_contrast hg,← sum_neg_distrib]
  apply sum_congr rfl
  intro i _
  rw [orbit_abs slope_contrast (coherent_scale hc i hx hy hz (by decide : (0:ℤ) ≤ 1)),
    mul_one]
  exact slope_room _ _ _ _ (abs_nonneg _) (abs_nonneg _) (abs_nonneg _)

lemma signed_test {v : ℤ} {u : ι → ℤ} (h : 4 * v = - ∑ i, u i) (hn : ∀ i, 0 ≤ u i) :
    v ≤ 0 ∧ (v < 0 ↔ ∃ i, 0 < u i) := by
  have ht : 0 ≤ ∑ i, u i := sum_nonneg fun i _ => hn i
  refine ⟨by omega,?_⟩
  constructor
  · intro hv
    by_contra! he
    have h0 : (∑ i, u i) ≤ 0 := sum_nonpos fun i _ => he i
    omega
  · rintro ⟨i,hi⟩
    have h0 : 0 < ∑ j, u j := sum_pos' (fun j _ => hn j) ⟨i,mem_univ _,hi⟩
    omega

theorem quadrilateral (hg : Reflections g) (hc : Coherent g) {x y z d : ℤ}
    (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z) (hd : 0 ≤ d) :
    score g delta x y z d ≤ 0 ∧
    (score g delta x y z d < 0 ↔
      ∃ i, Quad |(g i).a*x| |(g i).b*y| |(g i).c*z| |(g i).d*d|) := by
  simpa only [Row.four,room_positive] using
    signed_test (margin_formula hg hc hx hy hz hd) (fun i => four_nonnegative (g i) x y z d)

theorem triangle (hg : Reflections g) (hc : Coherent g) {x y z : ℤ}
    (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z) :
    score g slope x y z 1 ≤ 0 ∧
    (score g slope x y z 1 < 0 ↔
      ∃ i, (g i).d ≠ 0 ∧ Triangle |(g i).a*x| |(g i).b*y| |(g i).c*z|) := by
  simpa only [three_positive] using
    signed_test (soft_formula hg hc hx hy hz) (fun i => three_nonnegative (g i) x y z)

end SignBridge.Spatial

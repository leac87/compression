import VotePool

/- Ternary votes are calculated before the target sign is known.
   Zero is an abstention. The weights of active rows are left unchanged. -/
noncomputable section
namespace SignBridge
open Real Finset

def Vote (v : ℝ) := v = 1 ∨ v = -1 ∨ v = 0
def face (v p : ℝ) := if v < 0 then 1 - p else p

variable {ι κ : Type} [Fintype ι] [Fintype κ]
def align (s p : ι → ℝ) := fun i => face (s i) (p i)
def active (w s : ι → ℝ) := fun i => w i * |s i|
def moment (w p q s : ι → ℝ) := ∑ i, w i * (q i - p i) * s i
def benefit (w p q h : ι → ℝ) := ∑ i, w i * gain (p i) (q i) (h i)
def earned (w p q s : ι → ℝ) (t : ℝ) := benefit w p q (fun i => t * s i)

variable {w p q s : ι → ℝ}

omit [Fintype ι] in
lemma active_nn (hw : ∀ i, 0 ≤ w i) (s : ι → ℝ) :
    ∀ i, 0 ≤ active w s i := fun i => mul_nonneg (hw i) (abs_nonneg _)

omit [Fintype ι] in
lemma align_inside (hp : ∀ i, Inside (p i)) (s : ι → ℝ) :
    ∀ i, Inside (align s p i) := by
  intro i
  unfold align face
  split
  · exact (hp i).flip
  · exact hp i

omit [Fintype ι] in
lemma align_bounds (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 1) (s : ι → ℝ) :
    ∀ i, 0 ≤ align s q i ∧ align s q i ≤ 1 := by
  intro i
  unfold align face
  split
  · constructor <;> linarith [(hq i).1,(hq i).2]
  · exact hq i

lemma gain_flip {x : ℝ} (hx : Inside x) (y t : ℝ) :
    gain x y (-t) = gain (1-x) (1-y) t := by
  have h : den (1-x) t = exp t * den x (-t) := by
    have e := (exp_pos t).ne'
    rw [den, den, exp_neg]
    field_simp
    ring
  rw [gain,gain,h,log_mul (exp_pos _).ne' (den_pos hx _).ne',log_exp]
  ring

theorem aligned_gain (hp : ∀ i, Inside (p i)) (hs : ∀ i, Vote (s i))
    (w q : ι → ℝ) (t : ℝ) :
    earned w p q s t = payoff (active w s) (align s p) (align s q) t := by
  apply sum_congr rfl
  intro i _
  simp only [active,align,face]
  rcases hs i with h|h|h
  · norm_num [h]
  · simp [h,gain_flip (hp i)]
  · simp [h,gain,den]

theorem aligned_edge (hs : ∀ i, Vote (s i)) (w p q : ι → ℝ) :
    moment w p q s = edge (active w s) (align s p) (align s q) := by
  apply sum_congr rfl
  intro i _
  simp only [active,align,face]
  rcases hs i with h|h|h
  · norm_num [h]
  · simp [h]
    ring
  · simp [h]

/-- An exact test for the existence of a beneficial frozen scalar correction. -/
theorem vote_improves_iff (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 1) (hs : ∀ i, Vote (s i)) :
    (∃ t, 0 < earned w p q s t) ↔ moment w p q s ≠ 0 := by
  simp only [aligned_gain hp hs,aligned_edge hs]
  exact improves_iff (active_nn hw s) (align_inside hp s) (align_bounds hq s)

/-- The active-set certificate. A forecast facing the other way is complemented. -/
theorem vote_certificate (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (hs : ∀ i, Vote (s i)) (hD : 0 < mass (active w s))
    (hQ : Inside (avg (active w s) (align s q))) :
    let D := mass (active w s)
    let P := avg (active w s) (align s p)
    let Q := avg (active w s) (align s q)
    D * divLoss Q P ≤ earned w p q s (step P Q) := by
  dsimp only
  rw [aligned_gain hp hs]
  exact kl_certificate (active_nn hw s) (align_inside hp s) hD hQ

def mixShift (v : κ → ι → ℝ) (a : κ → ℝ) (i : ι) := ∑ j, a j * v j i

/-- A zero residual against every included direction prevents any joint refit
    from improving log loss. This half holds for arbitrary real features. -/
theorem frozen_upper (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i)) (q : ι → ℝ)
    (v : κ → ι → ℝ) (a : κ → ℝ) :
    benefit w p q (mixShift v a) ≤ ∑ j, a j * moment w p q (v j) := by
  calc
    _ ≤ ∑ i, w i * ((q i-p i)*mixShift v a i) := sum_le_sum fun i _ =>
      mul_le_mul_of_nonneg_left (gain_le (hp i) _ _) (hw i)
    _ = _ := by
      simp only [mixShift,moment,mul_sum]
      rw [sum_comm]
      apply sum_congr rfl
      intro i _
      apply sum_congr rfl
      intro j _
      ring

theorem refit_iff (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 1) (v : κ → ι → ℝ) (hv : ∀ j i, Vote (v j i)) :
    (∃ a, 0 < benefit w p q (mixShift v a)) ↔ ∃ j, moment w p q (v j) ≠ 0 := by
  constructor
  · rintro ⟨a,ha⟩
    by_contra! h
    have hu := frozen_upper hw hp q v a
    simp only [h,mul_zero,sum_const_zero] at hu
    exact ha.not_ge hu
  · classical
    rintro ⟨j,hj⟩
    obtain ⟨t,ht⟩ := (vote_improves_iff hw hp hq (hv j)).mpr hj
    refine ⟨fun k => if k = j then t else 0,?_⟩
    have eqShift : mixShift v (fun k => if k = j then t else 0) = fun i => t * v j i := by
      funext i
      simp [mixShift,ite_mul]
    rw [eqShift]
    exact ht

lemma gain_chain {x : ℝ} (hx : Inside x) (y a b : ℝ) :
    gain x y a - gain x y b = gain (tilt x b) y (a-b) := by
  have h : den (tilt x b) (a-b) = den x a / den x b := by
    have hb := (den_pos hx b).ne'
    have he := (exp_pos b).ne'
    rw [den,tilt_comp hx b,tilt,exp_sub]
    field_simp
    unfold den
    ring
  simp only [gain,h,log_div (den_pos hx a).ne' (den_pos hx b).ne']
  ring

lemma gain_lipschitz {x y : ℝ} (hx : Inside x) (hy : 0 ≤ y ∧ y ≤ 1) (a b : ℝ) :
    gain x y a - gain x y b ≤ |a-b| := by
  rw [gain_chain hx]
  apply (gain_le (tilt_inside hx b) y (a-b)).trans
  have hb := tilt_inside hx b
  have he : |y - tilt x b| ≤ 1 := abs_le.mpr
    ⟨by linarith [hy.1,hb.2],by linarith [hy.2,hb.1]⟩
  exact (le_abs_self _).trans ((abs_mul _ _).trans_le
    (mul_le_of_le_one_left (abs_nonneg _) he))

/-- This penalty applies to any actual shift, including a rounded one.
    It requires no assumption that the shift equals the intended correction. -/
theorem perturbed_certificate (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 1) (hs : ∀ i, Vote (s i))
    (hD : 0 < mass (active w s)) (hQ : Inside (avg (active w s) (align s q)))
    (h : ι → ℝ) :
    let D := mass (active w s)
    let P := avg (active w s) (align s p)
    let Q := avg (active w s) (align s q)
    D * divLoss Q P - (∑ i, w i * |step P Q * s i - h i|) ≤ benefit w p q h := by
  dsimp only
  apply sub_le_iff_le_add.mpr
  refine (vote_certificate hw hp hs hD hQ).trans ?_
  unfold earned benefit
  rw [← sum_add_distrib]
  apply sum_le_sum
  intro i _
  rw [← mul_add]
  apply mul_le_mul_of_nonneg_left _ (hw i)
  rw [add_comm]
  exact sub_le_iff_le_add.mp (gain_lipschitz (hp i) (hq i) _ _)

end SignBridge

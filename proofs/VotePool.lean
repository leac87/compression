import VoteLoss

/- An exact distribution-free certificate for one shared log-odds shift.
   The unnormalized weights are allowed to vanish. -/
noncomputable section
namespace SignBridge
open Real Finset
variable {ι : Type} [Fintype ι]

def mass (w : ι → ℝ) := ∑ i, w i
def weighted (w u : ι → ℝ) := ∑ i, w i * u i
def avg (w u : ι → ℝ) := weighted w u / mass w
def payoff (w p q : ι → ℝ) (t : ℝ) := ∑ i, w i * gain (p i) (q i) t
def edge (w p q : ι → ℝ) := ∑ i, w i * (q i - p i)

variable {w p q : ι → ℝ}

lemma term_le_mass (hw : ∀ i, 0 ≤ w i) (i : ι) : w i ≤ mass w :=
  single_le_sum (f := w) (fun j _ => hw j) (mem_univ i)

lemma mass_zero (hw : ∀ i, 0 ≤ w i) (hi : mass w = 0) (i : ι) : w i = 0 :=
  le_antisymm ((term_le_mass hw i).trans_eq hi) (hw i)

lemma avg_mul (hD : 0 < mass w) (u : ι → ℝ) : mass w * avg w u = weighted w u := by
  unfold avg
  field_simp

lemma avg_inside (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i)) (hD : 0 < mass w) :
    Inside (avg w p) := by
  have hx : ∃ i, 0 < w i := by
    by_contra! h
    have h0 : ∀ i, w i = 0 := fun i => le_antisymm (h i) (hw i)
    exact hD.ne' (by simp [mass,h0])
  obtain ⟨j,hj⟩ := hx
  constructor
  · apply div_pos _ hD
    exact sum_pos' (fun i _ => mul_nonneg (hw i) (hp i).1.le)
      ⟨j,mem_univ _,mul_pos hj (hp j).1⟩
  · apply (div_lt_one hD).mpr
    exact sum_lt_sum (fun i _ => mul_le_of_le_one_right (hw i) (hp i).2.le)
      ⟨j,mem_univ _, mul_lt_of_lt_one_right hj (hp j).2⟩

lemma avg_bounds (hw : ∀ i, 0 ≤ w i) (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 1) (hD : 0 < mass w) :
    0 ≤ avg w q ∧ avg w q ≤ 1 :=
  ⟨div_nonneg (sum_nonneg fun i _ => mul_nonneg (hw i) (hq i).1) hD.le,
    (div_le_one hD).mpr (sum_le_sum fun i _ => mul_le_of_le_one_right (hw i) (hq i).2)⟩

lemma edge_avg (hD : 0 < mass w) (p q : ι → ℝ) :
    edge w p q = mass w * (avg w q - avg w p) := by
  rw [mul_sub,avg_mul hD,avg_mul hD]
  simp only [edge,weighted,mul_sub,sum_sub_distrib]

lemma centered (hD : 0 < mass w) (u : ι → ℝ) :
    ∑ i, w i * (u i - avg w u) = 0 := by
  simp only [mul_sub,sum_sub_distrib,← sum_mul]
  exact sub_eq_zero.mpr (avg_mul hD u).symm

private lemma row_identity {a b : ℝ} (ha : Inside a) (hb : Inside b)
    (x y t : ℝ) :
    gain a x t - gain b y t =
      gap (den a t / den b t) + (x-y)*t - (a-b)*((exp t - 1)/den b t) := by
  unfold gain gap
  rw [log_div (den_pos ha t).ne' (den_pos hb t).ne']
  have aux : den a t / den b t - 1 = (a-b)*((exp t - 1)/den b t) := by
    have h := (den_pos hb t).ne'
    field_simp
    unfold den
    ring
  rw [aux]
  ring

/-- The slack in the pooled lower bound is a sum of nonnegative terms. -/
theorem pooling_identity (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (hD : 0 < mass w) (q : ι → ℝ) (t : ℝ) :
    payoff w p q t - mass w * gain (avg w p) (avg w q) t =
      ∑ i, w i * gap (den (p i) t / den (avg w p) t) := by
  let b := avg w p
  let y := avg w q
  have hb : Inside b := avg_inside hw hp hD
  have row (i : ι) :
      w i * gain (p i) (q i) t - w i * gain b y t =
        w i * gap (den (p i) t / den b t)
          + w i * (q i - y) * t - w i * (p i - b) * ((exp t - 1)/den b t) := by
    rw [← mul_sub, row_identity (hp i) hb]
    ring
  unfold payoff mass
  rw [sum_mul,← sum_sub_distrib]
  change (∑ i, (w i * gain (p i) (q i) t - w i * gain b y t)) = _
  simp only [row,sum_sub_distrib,sum_add_distrib,← sum_mul]
  have hy : ∑ i, w i * (q i-y) = 0 := centered hD q
  have hz : ∑ i, w i * (p i-b) = 0 := centered hD p
  rw [hy,hz]
  simp [b]

theorem pooling_lower (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (hD : 0 < mass w) (q : ι → ℝ) (t : ℝ) :
    mass w * gain (avg w p) (avg w q) t ≤ payoff w p q t := by
  apply sub_nonneg.mp
  rw [pooling_identity hw hp hD]
  exact sum_nonneg fun i _ => mul_nonneg (hw i)
    (gap_nn (div_pos (den_pos (hp i) t) (den_pos (avg_inside hw hp hD) t)))

private lemma den_same {x y t : ℝ} (ht : t ≠ 0) (h : den x t = den y t) : x = y := by
  have hh : exp t - 1 ≠ 0 := by
    intro hz
    apply ht
    apply Real.exp_injective
    rw [exp_zero]
    exact sub_eq_zero.mp hz
  apply mul_right_cancel₀ hh
  unfold den at h
  linarith

theorem pooling_equality (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (hD : 0 < mass w) (q : ι → ℝ) (t : ℝ) :
    payoff w p q t = mass w * gain (avg w p) (avg w q) t ↔
    t = 0 ∨ ∀ i, 0 < w i → p i = avg w p := by
  rw [← sub_eq_zero, pooling_identity hw hp hD]
  have hb := den_pos (avg_inside hw hp hD) t
  have nn (i : ι) := gap_nn (div_pos (den_pos (hp i) t) hb)
  constructor
  · intro h
    by_cases ht : t = 0
    · exact Or.inl ht
    right
    intro i hi
    have le : w i * gap (den (p i) t / den (avg w p) t) ≤ 0 := by
      rw [← h]
      exact single_le_sum (f := fun j => w j * gap (den (p j) t / den (avg w p) t))
        (fun j _ => mul_nonneg (hw j) (nn j)) (mem_univ i)
    have he := le_antisymm le (mul_nonneg (hw i) (nn i))
    have z := (mul_eq_zero.mp he).resolve_left hi.ne'
    exact den_same ht ((div_eq_one_iff_eq hb.ne').mp
      ((gap_zero (div_pos (den_pos (hp i) t) hb)).mp z))
  · rintro (rfl | h)
    · simp [gap,den]
    · apply sum_eq_zero
      intro i _
      rcases (hw i).eq_or_lt with hi|hi
      · rw [←hi,zero_mul]
      · rw [h i hi,div_self hb.ne']
        simp [gap]

/-- No coefficient beats zero when the weighted residual vanishes. -/
theorem payoff_upper (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (q : ι → ℝ) (t : ℝ) : payoff w p q t ≤ edge w p q * t := by
  unfold payoff edge
  rw [sum_mul]
  apply sum_le_sum
  intro i _
  rw [mul_assoc]
  exact mul_le_mul_of_nonneg_left (gain_le (hp i) _ _) (hw i)

theorem improves_iff (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 1) :
    (∃ t, 0 < payoff w p q t) ↔ edge w p q ≠ 0 := by
  constructor
  · rintro ⟨t,ht⟩ he
    have hu := payoff_upper hw hp q t
    rw [he,zero_mul] at hu
    exact ht.not_ge hu
  · intro he
    have hD : 0 < mass w := by
      have nn : 0 ≤ mass w := sum_nonneg (fun i _ => hw i)
      by_contra! h
      have hz := mass_zero hw (le_antisymm h nn)
      exact he (by simp [edge,hz])
    rw [edge_avg hD] at he
    have h : avg w q ≠ avg w p := fun hx => he (by rw [hx,sub_self,mul_zero])
    obtain ⟨t,ht⟩ := positive_step (avg_inside hw hp hD) (avg_bounds hw hq hD) h
    exact ⟨t,(mul_pos hD ht).trans_le (pooling_lower hw hp hD q t)⟩

/-- The sharp lower bound at the odds-ratio step for nondegenerate rates. -/
theorem kl_certificate (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Inside (p i))
    (hD : 0 < mass w) (hq : Inside (avg w q)) :
    mass w * divLoss (avg w q) (avg w p) ≤
      payoff w p q (step (avg w p) (avg w q)) := by
  rw [← gain_step (avg_inside hw hp hD) hq]
  exact pooling_lower hw hp hD q _

end SignBridge

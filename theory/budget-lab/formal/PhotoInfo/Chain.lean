import PhotoInfo.Comparison

noncomputable section
namespace PhotoInfo
open Real

variable {Ω : Type}

/-- Repeated observations of a single hidden sign, ending with
    the information contributed by one more sensor. -/
def step : List (Sensor Ω) → Sensor Ω → ℝ → ℝ
  | [], t => gain t.r
  | s::l,t => T s.r (step l t)

lemma step_conc (l : List (Sensor Ω)) (t : Sensor Ω) : Conc (step l t) := by
  induction l with
  | nil => exact conc_psi _ t.hr
  | cons s l ih => exact conc_T s.hr ih

lemma step_even (l : List (Sensor Ω)) (t : Sensor Ω) (x : ℝ) :
    step l t (-x) = step l t x := by
  induction l generalizing x with
  | nil => simp only [step,gain,mul_neg,psi_neg]
  | cons s l ih =>
    have j (a : ℝ) : postMean a (-x) = -postMean (-a) x := by
      unfold postMean
      rw [← neg_div]
      congr 1 <;> ring
    have k (a : ℝ) : w a (-x) = w (-a) x := by unfold w; ring
    simp only [step,T,j,k,neg_neg,ih]
    ring

lemma step_aux (l : List (Sensor Ω)) (t : Sensor Ω) (m x : ℝ)
    (hm : |m| ≤ 1) (hx : |x| ≤ 1) :
    (1-m^2)*step l t x ≤ T m (step l t) x := by
  induction l generalizing x with
  | nil => exact T_gain hm t.hr hx
  | cons s l ih =>
    rw [step,T_comm (step l t) hm s.hr hx]
    have hu := mul_le_mul_of_nonneg_left (ih _ (post_ok s.hr hx)) (w_nn s.hr hx)
    have hv := mul_le_mul_of_nonneg_left (ih _ (post_ok (neg_ok s.hr) hx)) (w_nn (neg_ok s.hr) hx)
    rw [T,T]
    linarith only [hu,hv]

/-- For the repeated-sign experiment a prior bias m retains at
    least the fraction 1 - m² of every fair-prior increment. -/
theorem bias_lower (l : List (Sensor Ω)) (t : Sensor Ω) (m : ℝ) (hm : |m| ≤ 1) :
    (1-m^2)*step l t 0 ≤ step l t m := by
  have h := step_aux l t m 0 hm (by norm_num)
  simp only [T,w,postMean,mul_zero,add_zero,zero_add,div_one,step_even] at h
  linarith only [h]

variable [Fintype Ω]

/-- Twice output entropy minus twice the sum of the known binary noise
    entropies. For sign-valued inputs this is twice mutual information. -/
def J (p : Law Ω) (l : List (Sensor Ω)) := capacity l - D p l

lemma J_cons (p : Law Ω) (s : Sensor Ω) (l : List (Sensor Ω)) :
    J p (s::l) = 2*gain s.r (p.E s.x) +
    p.plus s * J (p.after s true) l + (1-p.plus s)*J (p.after s false) l := by
  simp only [J,D_cons,capacity,gain]
  ring

@[simp] lemma J_nil (p : Law Ω) : J p [] = 0 := by simp [J,capacity]

/-- Arbitrary correlated observations are weaker predictors of a new
    bit than a history of direct observations of its own hidden signal. -/
theorem comparison (p : Law Ω) (l : List (Sensor Ω)) (t : Sensor Ω) :
    2*step l t (p.E t.x) ≤ J p (l++[t]) - J p l := by
  induction l generalizing p with
  | nil => simp [J_cons,step]
  | cons s l ih =>
    have ha := mul_le_mul_of_nonneg_left (ih (p.after s true)) (p.plus_range s).1
    have hb := mul_le_mul_of_nonneg_left (ih (p.after s false)) (sub_nonneg.mpr (p.plus_range s).2)
    have hc := garbling p s t.x t.bound (step_conc l t)
    rw [List.cons_append,J_cons,J_cons p s l,step]
    linarith only [ha,hb,hc]

def varAt (p : Law Ω) (t : Sensor Ω) : ℝ := 1-(p.E t.x)^2

lemma varAt_range (p : Law Ω) (t : Sensor Ω) : 0 ≤ varAt p t ∧ varAt p t ≤ 1 :=
  ⟨sub_nonneg.mpr (sq_bound (p.bounded t.bound)),sub_le_self _ (sq_nonneg _)⟩

/-- Inequality (1) of the exact note, one term at a time.
    Sum over an arbitrary ordering to get the full chain. -/
theorem marginal_bound (p : Law Ω) (l : List (Sensor Ω)) (t : Sensor Ω) :
    2*varAt p t * step l t 0 ≤ J p (l++[t]) - J p l := by
  unfold varAt
  linarith only [bias_lower l t _ (p.bounded t.bound),comparison p l t]

end PhotoInfo

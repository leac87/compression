import PhotoInfo.Bounds

/- A finite joint law is represented as a label distribution q and
   conditional hidden-state laws p(k). This includes randomized summaries.
   No injectivity of the sensor vector is required. -/
noncomputable section
namespace PhotoInfo
open Real

variable {Ω K : Type} [Fintype Ω] [Fintype K]

def bits (q : Law K) (p : K → Law Ω) (l : List (Sensor Ω)) : ℝ :=
  (entropy (q.mix p) l - q.E (fun k => entropy (p k) l)) / log 2

def variance (q : Law K) (g : K → ℝ) : ℝ := q.E (fun i => (g i-q.E g)^2)

def explained (q : Law K) (p : K → Law Ω) : List (Sensor Ω) → ℝ
  | [] => 0
  | s::l => s.r^2 * variance q (fun k => (p k).E s.x) + explained q p l

def error (q : Law K) (p : K → Law Ω) (l : List (Sensor Ω)) : ℝ :=
  2*log 2 * bits q p l - explained q p l

theorem output_marginal (q : Law K) (p : K → Law Ω) (l : List (Sensor Ω)) (y : List Bool) :
    prob (q.mix p) l y = q.E (fun k => prob (p k) l y) := q.mix_E p _

lemma variance_eq (q : Law K) (f : K → ℝ) :
    variance q f = q.E (fun i => (f i)^2) - (q.E f)^2 := by
  have h : (fun i => (f i-q.E f)^2) =
      (fun i => (f i)^2 - (2*q.E f) * f i + (q.E f)^2) := by funext; ring
  rw [variance,h,q.add,q.sub,q.scale,q.const]
  ring

theorem explained_eq (q : Law K) (p : K → Law Ω) (l : List (Sensor Ω)) :
    explained q p l = q.E (fun k => score (p k) l) - score (q.mix p) l := by
  induction l with
  | nil => simp only [explained,score,q.const,sub_zero]
  | cons s l ih =>
    simp only [explained,variance_eq,score,ih,q.add,q.scale,q.mix_E]
    ring

def remD (p : Law Ω) (l : List (Sensor Ω)) := D p l - score p l

theorem error_eq (q : Law K) (p : K → Law Ω) (l : List (Sensor Ω)) :
    error q p l = q.E (fun k => remD (p k) l) - remD (q.mix p) l := by
  have hlog : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
  simp only [error,bits,explained_eq,remD,D,q.sub,q.scale,q.const]
  field_simp
  ring

/-- An all-noise, finite, heterogeneous upper bound using the exact
    scalar channel capacities and a product of contraction factors. -/
theorem product_bound (q : Law K) (p : K → Law Ω) (l : List (Sensor Ω)) :
    |error q p l| ≤ envelope l := by
  rw [error_eq,abs_le]
  obtain ⟨h₁,h₂⟩ := q.avg_bounds (g := fun k => remD (p k) l)
    (a := 0) (b := envelope l) (fun k => D_gap _ _)
  have hm : 0 ≤ remD (q.mix p) l ∧ remD (q.mix p) l ≤ envelope l := D_gap _ _
  constructor <;> linarith only [h₁,h₂,hm.1,hm.2]

/-- The refined quartic inequality from the iteration 2 manuscript. -/
theorem refined_bound (q : Law K) (p : K → Law Ω) (l : List (Sensor Ω)) :
    |2 * log 2 * bits q p l - explained q p l| ≤
      (energy l)^2/2 - (3/2-2*log 2)*fourth l :=
  (product_bound q p l).trans (envelope_le l)

/-- The dimension-uniform absolute error for arbitrary finite laws. -/
theorem uniform_bound (q : Law K) (p : K → Law Ω) (l : List (Sensor Ω)) :
    |2 * log 2 * bits q p l - explained q p l| ≤ (energy l)^2/2 := by
  apply (refined_bound q p l).trans
  apply sub_le_self
  apply mul_nonneg (by linarith only [Real.log_two_lt_d9])
  induction l with
  | nil => exact le_rfl
  | cons s l ih => exact add_nonneg (by positivity) ih

/-- A gap larger than two error budgets certifies the exact information
    ordering of two candidate summaries of the same observation model.
    The hypotheses even allow distinct state populations. -/
theorem ranking {J : Type} [Fintype J] (q : Law K) (p : K → Law Ω)
    (v : Law J) (u : J → Law Ω) (l : List (Sensor Ω))
    (h : explained v u l + 2*envelope l < explained q p l) :
    bits v u l < bits q p l := by
  have ha := (abs_le.mp (product_bound q p l)).1
  have hb := (abs_le.mp (product_bound v u l)).2
  unfold error at ha hb
  apply lt_of_mul_lt_mul_left _ (show 0 ≤ 2*log 2 by positivity)
  linarith only [ha,hb,h]
end PhotoInfo

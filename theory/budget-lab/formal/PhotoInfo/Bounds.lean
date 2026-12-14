import PhotoInfo.Entropy

noncomputable section
namespace PhotoInfo
open Real
variable {Ω : Type} [Fintype Ω]

/-- Linear approximation to twice the divergence. -/
def score (p : Law Ω) : List (Sensor Ω) → ℝ
  | [] => 0
  | s::l => s.r^2*(p.E s.x)^2 + score p l

/-- Contribution of residual variance after preceding squared-reliability contractions. -/
def retained (p : Law Ω) : List (Sensor Ω) → ℝ
  | [] => 0
  | s::l => s.r^2*(1-(p.E s.x)^2) + (1-s.r^2)*retained p l

def capacity : List (Sensor Ω) → ℝ
  | [] => 0
  | s::l => 2*psi s.r + capacity l

def survival : List (Sensor Ω) → ℝ
  | [] => 1
  | s::l => (1-s.r^2)*survival l

def energy : List (Sensor Ω) → ℝ
  | [] => 0
  | s::l => s.r^2 + energy l

def fourth : List (Sensor Ω) → ℝ
  | [] => 0
  | s::l => s.r^4 + fourth l

def envelope (l : List (Sensor Ω)) := capacity l - 1 + survival l

lemma score_nn (p : Law Ω) (l : List (Sensor Ω)) : 0 ≤ score p l := by
  induction l with
  | nil => exact le_rfl
  | cons s l ih => exact add_nonneg (mul_nonneg (sq_nonneg _) (sq_nonneg _)) ih

lemma score_update (p : Law Ω) (s : Sensor Ω) (l : List (Sensor Ω)) :
    score p l ≤ p.plus s * score (p.after s true) l +
        (1-p.plus s)*score (p.after s false) l := by
  induction l with
  | nil => simp [score]
  | cons t l ih =>
    simp only [score]
    linarith only [ih,mul_le_mul_of_nonneg_left (p.update_sq s t.x t.bound).1 (sq_nonneg t.r)]

lemma retained_update (p : Law Ω) (s : Sensor Ω) (l : List (Sensor Ω)) :
    (1-s.r^2)*retained p l ≤ p.plus s * retained (p.after s true) l +
        (1-p.plus s)*retained (p.after s false) l := by
  induction l with
  | nil => simp [retained]
  | cons t l ih =>
    simp only [retained]
    linarith only [mul_le_mul_of_nonneg_left ih (sub_nonneg.mpr (sq_bound t.hr)),
      mul_le_mul_of_nonneg_left (p.update_sq s t.x t.bound).2 (sq_nonneg t.r)]

lemma score_retained (p : Law Ω) (l : List (Sensor Ω)) :
    1-survival l ≤ score p l + retained p l := by
  induction l with
  | nil => simp [survival,score,retained]
  | cons s l ih =>
    simp only [survival,score,retained]
    linarith only [mul_le_mul_of_nonneg_left ih (sub_nonneg.mpr (sq_bound s.hr)),
      mul_nonneg (sq_nonneg s.r) (score_nn p l)]

/-- One-sided lower and upper bounds. The upper bound retains a term
    depending on the actual prior, even for completely noiseless rows. -/
theorem D_sandwich (p : Law Ω) (l : List (Sensor Ω)) :
    score p l ≤ D p l ∧ D p l ≤ capacity l - retained p l := by
  induction l generalizing p with
  | nil => simp [score,capacity,retained]
  | cons s l ih =>
    obtain ⟨ha,hb⟩ := ih (p.after s true)
    obtain ⟨hc,hd⟩ := ih (p.after s false)
    obtain ⟨hu,hv⟩ := p.plus_range s
    have hw := sub_nonneg.mpr hv
    rw [D_cons,score,capacity,retained]
    constructor
    · linarith only [mul_le_mul_of_nonneg_left ha hu, mul_le_mul_of_nonneg_left hc hw,
        score_update p s l,(psi_quartic _ (prod_bound s.hr (p.bounded s.bound))).1]
    · linarith only [mul_le_mul_of_nonneg_left hb hu,mul_le_mul_of_nonneg_left hd hw,
        retained_update p s l, psi_shrink _ _ (p.bounded s.bound) s.hr]

theorem D_gap (p : Law Ω) (l : List (Sensor Ω)) :
    0 ≤ D p l - score p l ∧ D p l - score p l ≤ envelope l := by
  unfold envelope
  exact ⟨sub_nonneg.mpr (D_sandwich p l).1,
    by linarith only [(D_sandwich p l).2,score_retained p l]⟩

omit [Fintype Ω] in
lemma capacity_bound (l : List (Sensor Ω)) :
    capacity l ≤ energy l + (2*log 2-1)*fourth l := by
  induction l with
  | nil => simp [capacity,energy,fourth]
  | cons s l ih =>
    simp only [capacity,energy,fourth]
    linarith only [ih,(psi_quartic _ s.hr).2]

omit [Fintype Ω] in
lemma product_bounds (l : List (Sensor Ω)) :
    1-energy l ≤ survival l ∧ survival l ≤ 1-energy l + ((energy l)^2-fourth l)/2 ∧
      survival l ≤ 1 := by
  induction l with
  | nil => simp [survival,energy,fourth]
  | cons s l ih =>
    simp only [survival,energy,fourth]
    refine ⟨?_,?_,?_⟩
    · linarith only [ih.1,mul_le_mul_of_nonneg_left ih.2.2 (sq_nonneg s.r)]
    · linarith only [ih.2.1,mul_le_mul_of_nonneg_left ih.1 (sq_nonneg s.r)]
    · linarith only [mul_le_mul_of_nonneg_left ih.2.2 (sub_nonneg.mpr (sq_bound s.hr)),sq_nonneg s.r]

omit [Fintype Ω] in
theorem envelope_le (l : List (Sensor Ω)) :
    envelope l ≤ (energy l)^2/2 - (3/2 - 2*log 2)*fourth l := by
  unfold envelope
  linarith only [capacity_bound l,(product_bounds l).2.1]

end PhotoInfo

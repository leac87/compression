import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/- A vote multiplies the odds of the sign it favors by exp(t).
   All payoffs use natural logs. A weighted row may be an event or a cell. -/
noncomputable section
namespace SignBridge
open Real Finset

def Inside (p : ℝ) := 0 < p ∧ p < 1
def loss (q p : ℝ) : ℝ := -q * log p - (1-q)*log (1-p)
def divLoss (q p : ℝ) : ℝ := loss q p - loss q q
def den (p t : ℝ) : ℝ := 1-p+p*exp t
def tilt (p t : ℝ) : ℝ := p*exp t / den p t
def gain (p q t : ℝ) : ℝ := q*t - log (den p t)
def step (p q : ℝ) : ℝ := log (q*(1-p)/(p*(1-q)))
def gap (x : ℝ) := x - 1 - log x

lemma gap_nn {x : ℝ} (h : 0 < x) : 0 ≤ gap x :=
  sub_nonneg.mpr (log_le_sub_one_of_pos h)

lemma gap_zero {x : ℝ} (h : 0 < x) : gap x = 0 ↔ x = 1 := by
  constructor
  · intro hz
    by_contra hn
    exact (sub_pos.mpr (log_lt_sub_one_of_pos h hn)).ne' hz
  · rintro rfl
    simp [gap]

variable {p q : ℝ}

lemma Inside.flip (hp : Inside p) : Inside (1-p) :=
  ⟨sub_pos.mpr hp.2, sub_lt_self _ hp.1⟩

lemma den_pos (hp : Inside p) (t : ℝ) : 0 < den p t :=
  add_pos (sub_pos.mpr hp.2) (mul_pos hp.1 (exp_pos _))

lemma tilt_comp (hp : Inside p) (t : ℝ) : 1-tilt p t = (1-p)/den p t := by
  have h := (den_pos hp t).ne'
  unfold tilt
  field_simp
  unfold den
  ring

lemma tilt_inside (hp : Inside p) (t : ℝ) : Inside (tilt p t) := by
  refine ⟨div_pos (mul_pos hp.1 (exp_pos _)) (den_pos hp _), ?_⟩
  exact (div_lt_one (den_pos hp _)).mpr (by unfold den; linarith [hp.2])

theorem gain_eq (hp : Inside p) (q t : ℝ) :
    gain p q t = loss q p - loss q (tilt p t) := by
  have h := (den_pos hp t).ne'
  unfold gain loss
  rw [tilt_comp hp t, tilt, log_div (mul_pos hp.1 (exp_pos _)).ne' h,
    log_mul hp.1.ne' (exp_pos _).ne', log_exp, log_div hp.flip.1.ne' h]
  ring

lemma tilt_fixed (hp : Inside p) (t : ℝ) : tilt p t = p ↔ t = 0 := by
  unfold tilt
  rw [div_eq_iff (den_pos hp t).ne']
  constructor
  · intro h
    apply Real.exp_injective
    rw [exp_zero]
    apply (mul_left_cancel₀ (mul_pos hp.1 hp.flip.1).ne')
    unfold den at h
    linarith
  · rintro rfl
    simp [den]

lemma step_tilt (hp : Inside p) (hq : Inside q) : tilt p (step p q) = q := by
  have e := div_pos (mul_pos hq.1 hp.flip.1) (mul_pos hp.1 hq.flip.1)
  unfold tilt
  rw [div_eq_iff (den_pos hp _).ne', den, step, exp_log e]
  have h := hq.flip.1.ne'
  have k := hp.1.ne'
  field_simp
  ring

lemma divLoss_split (hp : Inside p) (hq : Inside q) :
    divLoss q p = q * gap (p/q) + (1-q) * gap ((1-p)/(1-q)) := by
  unfold divLoss loss gap
  rw [log_div hp.1.ne' hq.1.ne',log_div hp.flip.1.ne' hq.flip.1.ne']
  have h := hq.flip.1.ne'
  have k := hq.1.ne'
  field_simp
  ring

lemma divLoss_pos (hp : Inside p) (hq : Inside q) (hn : q ≠ p) : 0 < divLoss q p := by
  rw [divLoss_split hp hq]
  have he : p/q ≠ 1 := fun e => hn ((div_eq_one_iff_eq hq.1.ne').mp e).symm
  exact add_pos_of_pos_of_nonneg
    (mul_pos hq.1 (sub_pos.mpr (log_lt_sub_one_of_pos (div_pos hp.1 hq.1) he)))
    (mul_nonneg hq.flip.1.le (gap_nn (div_pos hp.flip.1 hq.flip.1)))

lemma divLoss_nn (hp : Inside p) (hq : Inside q) : 0 ≤ divLoss q p := by
  by_cases h : q = p
  · simp [divLoss,h]
  · exact (divLoss_pos hp hq h).le

lemma gain_step (hp : Inside p) (hq : Inside q) :
    gain p q (step p q) = divLoss q p := by
  rw [gain_eq hp, step_tilt hp hq]
  rfl

lemma gain_le (hp : Inside p) (q t : ℝ) : gain p q t ≤ (q-p)*t := by
  have h := divLoss_nn (tilt_inside hp t) hp
  rw [divLoss, ← neg_sub, ← gain_eq hp] at h
  unfold gain at *
  linarith

lemma gain_lt (hp : Inside p) (q t : ℝ) (hn : t ≠ 0) : gain p q t < (q-p)*t := by
  have h := divLoss_pos (tilt_inside hp t) hp
    (Ne.symm (mt (tilt_fixed hp t).mp hn))
  rw [divLoss, ← neg_sub, ← gain_eq hp] at h
  unfold gain at *
  linarith

/-- Choosing an interior target between p and q handles all-win and all-loss cells. -/
lemma positive_step (hp : Inside p) (hq : 0 ≤ q ∧ q ≤ 1) (hn : q ≠ p) :
    ∃ t, 0 < gain p q t := by
  let u := (p+q)/2
  have hu : Inside u := by
    unfold Inside u
    constructor <;> linarith [hp.1,hp.2,hq.1,hq.2]
  have h : u ≠ p := fun e => hn (by unfold u at e; linarith)
  refine ⟨step p u, ?_⟩
  have a := gain_step hp hu
  have b := divLoss_pos hp hu h
  have c := gain_le hp p (step p u)
  have d : gain p q (step p u) = 2 * gain p u (step p u) - gain p p (step p u) := by
    simp only [gain,step,u]
    ring
  linarith

end SignBridge

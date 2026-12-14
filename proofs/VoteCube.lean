import VoteSigns
import Mathlib.Data.Fintype.BigOperators

/- Three active, distinct operands of a fixed predictor key. The eight
   cells can have unequal mass, including zero. No independence is used. -/
noncomputable section
namespace SignBridge.Cube
open Finset Real

abbrev Word := Bool × Bool × Bool
def rev (x : Word) : Word := (!x.1, !x.2.1, !x.2.2)
def bit (a : Bool) : ℝ := if a then 1 else -1
def A (x : Word) := bit x.1
def B (x : Word) := bit x.2.1
def C (x : Word) := bit x.2.2
def cubic (x : Word) := A x * B x * C x
def coeff (u f : Word → ℝ) := ∑ x, u x * f x
def OddPart (u : Word → ℝ) := ∀ x, u (rev x) = -u x
def residual (w p q : Word → ℝ) := fun x => w x * (q x-p x)

lemma cubic_abs (x : Word) : |cubic x| = 1 := by
  rcases x with ⟨a,b,c⟩
  cases a <;> cases b <;> cases c <;> norm_num [cubic,A,B,C,bit]

lemma cubic_vote (x : Word) : Vote (cubic x) := by
  rcases x with ⟨a,b,c⟩
  cases a <;> cases b <;> cases c <;> norm_num [cubic,A,B,C,bit,Vote]

lemma A_vote (x : Word) : Vote (A x) := by
  unfold A bit
  split <;> simp [Vote]

/-- Unnormalized projection, valid even when reversal symmetry fails. -/
theorem projection (u : Word → ℝ) (x : Word) :
    coeff u A * A x + coeff u B * B x + coeff u C * C x + coeff u cubic * cubic x =
      4 * (u x - u (rev x)) := by
  rcases x with ⟨a,b,c⟩
  cases a <;> cases b <;> cases c <;>
    simp [coeff,Word,Fintype.sum_prod_type,cubic,A,B,C,bit,rev] <;> ring

/-- Every odd real-valued function on a triple admits an exact expansion. -/
theorem expansion {u : Word → ℝ} (ho : OddPart u) (x : Word) :
    u x = (coeff u A * A x + coeff u B * B x + coeff u C * C x +
      coeff u cubic * cubic x) / 8 := by
  rw [projection,ho]
  ring

variable {w p q : Word → ℝ}

lemma residual_odd (wr : ∀ x, w (rev x) = w x)
    (pr : ∀ x, p (rev x) = 1-p x) (qr : ∀ x, q (rev x) = 1-q x) :
    OddPart (residual w p q) := by
  intro x
  simp only [residual,wr,pr,qr]
  ring

def Fitted (w p q : Word → ℝ) :=
  moment w p q A = 0 ∧ moment w p q B = 0 ∧ moment w p q C = 0

/-- The cubic score detects exactly the antisymmetric residual left over
    after the three singleton moments have all been fitted. -/
theorem contrast (hf : Fitted w p q) (x : Word) :
    4 * (residual w p q x - residual w p q (rev x)) =
      moment w p q cubic * cubic x := by
  rw [← projection]
  change moment w p q A * A x + moment w p q B * B x +
    moment w p q C * C x + moment w p q cubic * cubic x = _
  simp [hf.1,hf.2.1,hf.2.2]

/-- Each of the eight cell errors has the same absolute weighted mass.
    In particular a missing cell forces exact calibration on the support. -/
theorem cell_identity (hf : Fitted w p q) (ho : OddPart (residual w p q)) (x : Word) :
    8 * w x * (q x-p x) = moment w p q cubic * cubic x := by
  have h := contrast hf x
  rw [ho] at h
  unfold residual at h
  linarith

theorem absolute_cell (hw : ∀ x, 0 ≤ w x) (hf : Fitted w p q)
    (ho : OddPart (residual w p q)) (x : Word) :
    8 * w x * |q x-p x| = |moment w p q cubic| := by
  have h := congrArg (fun z : ℝ => |z|) (cell_identity hf ho x)
  simpa only [abs_mul,abs_of_nonneg (hw x),abs_of_pos (by norm_num : (0:ℝ)<8),
    cubic_abs,mul_one] using h

theorem total_calibration (hw : ∀ x, 0 ≤ w x) (hf : Fitted w p q)
    (ho : OddPart (residual w p q)) :
    (∑ x, w x * |q x-p x|) = |moment w p q cubic| := by
  have he : ∀ x, w x * |q x-p x| = |moment w p q cubic| / 8 := by
    intro x
    linarith [absolute_cell hw hf ho x]
  simp only [he,sum_const,card_univ,Fintype.card_prod,Fintype.card_bool,nsmul_eq_mul,Word]
  norm_num
  ring

theorem missing_cell (hf : Fitted w p q) (ho : OddPart (residual w p q))
    {x : Word} (hx : w x = 0) : ∀ y, 0 < w y → q y = p y := by
  have h := cell_identity hf ho x
  rw [hx,mul_zero,zero_mul] at h
  have hn : cubic x ≠ 0 := fun he => by simpa [he] using cubic_abs x
  have hz := (mul_eq_zero.mp h.symm).resolve_right hn
  intro y hy
  have hc := cell_identity hf ho y
  rw [hz,zero_mul] at hc
  exact sub_eq_zero.mp ((mul_eq_zero.mp hc).resolve_left (by positivity))

/-- In a fitted triple, the matched first-sign control cannot improve.
    A cubic shift improves exactly when an antisymmetric residual remains. -/
theorem matched_odd (hw : ∀ x, 0 ≤ w x) (hp : ∀ x, Inside (p x))
    (hq : ∀ x, 0 ≤ q x ∧ q x ≤ 1) (hf : Fitted w p q) :
    (∀ t, earned w p q A t ≤ 0) ∧
    ((∃ t, 0 < earned w p q cubic t) ↔
      ∃ x, residual w p q x ≠ residual w p q (rev x)) := by
  constructor
  · intro t
    by_contra! h
    exact ((vote_improves_iff hw hp hq A_vote).mp ⟨t,h⟩) hf.1
  · rw [vote_improves_iff hw hp hq cubic_vote]
    constructor
    · intro hn
      let x : Word := (true,true,true)
      refine ⟨x,fun he => ?_⟩
      have h := contrast hf x
      rw [he,sub_self,mul_zero] at h
      exact hn (by simpa [x,cubic,A,B,C,bit] using h.symm)
    · rintro ⟨x,hx⟩ h
      have hc := contrast hf x
      rw [h,zero_mul] at hc
      exact hx (by linarith)

/-- Under polarity symmetry, any remaining calibration error is correctable
    by the one additional cubic direction in a frozen real-valued refit. -/
theorem matched_calibration (hw : ∀ x, 0 ≤ w x) (hp : ∀ x, Inside (p x))
    (hq : ∀ x, 0 ≤ q x ∧ q x ≤ 1) (hf : Fitted w p q)
    (ho : OddPart (residual w p q)) :
    (∃ t, 0 < earned w p q cubic t) ↔ ∃ x, 0 < w x ∧ q x ≠ p x := by
  rw [(matched_odd hw hp hq hf).2]
  constructor
  · rintro ⟨x,hx⟩
    rw [ho] at hx
    unfold residual at hx
    refine ⟨x,?_,?_⟩
    · exact (hw x).lt_of_ne (fun he => hx (by rw [←he]; ring))
    · exact fun he => hx (by rw [he]; ring)
  · rintro ⟨x,hx,hne⟩
    refine ⟨x,?_⟩
    rw [ho]
    have hn : residual w p q x ≠ 0 := mul_ne_zero hx.ne' (sub_ne_zero.mpr hne)
    exact fun he => hn (by linarith)

lemma step_flip {x y : ℝ} (hx : Inside x) (hy : Inside y) :
    step (1-x) (1-y) = -step x y := by
  rw [step,step,sub_sub_cancel,sub_sub_cancel,
      log_div (mul_pos hy.flip.1 hx.1).ne' (mul_pos hx.flip.1 hy.1).ne',
      log_div (mul_pos hy.1 hx.flip.1).ne' (mul_pos hx.1 hy.flip.1).ne',
      mul_comm (1-y) x, mul_comm (1-x) y]
  ring

def ideal (p q : Word → ℝ) (x : Word) := step (p x) (q x)
def model (a b c d : ℝ) (x : Word) := a*A x + b*B x + c*C x + d*cubic x

/-- Odd log-odds corrections on a triple saturate with just four weights. -/
theorem exact_model (hp : ∀ x, Inside (p x)) (hq : ∀ x, Inside (q x))
    (pr : ∀ x, p (rev x) = 1-p x) (qr : ∀ x, q (rev x) = 1-q x) :
    ∃ a b c d, ∀ x, tilt (p x) (model a b c d x) = q x := by
  have h : OddPart (ideal p q) := by
    intro x
    rw [ideal,ideal,pr,qr,step_flip (hp x) (hq x)]
  refine ⟨coeff (ideal p q) A / 8,coeff (ideal p q) B / 8,coeff (ideal p q) C / 8,
    coeff (ideal p q) cubic / 8,fun x => ?_⟩
  unfold model
  convert step_tilt (hp x) (hq x) using 2
  change _ = ideal p q x
  linarith only [expansion h x]

lemma best_shift (hw : ∀ x, 0 ≤ w x) (hp : ∀ x, Inside (p x))
    (hq : ∀ x, Inside (q x)) (h : Word → ℝ) :
    benefit w p q h ≤ benefit w p q (ideal p q) := by
  apply sum_le_sum
  intro x _
  apply mul_le_mul_of_nonneg_left _ (hw x)
  rw [ideal,gain_step (hp x) (hq x),divLoss,gain_eq (hp x)]
  have hq' := divLoss_nn (tilt_inside (hp x) (h x)) (hq x)
  unfold divLoss at hq'
  linarith

/-- A nonzero cubic residual and the cubic coefficient of the exact
    log-odds correction have the same sign after fitting the singletons. -/
theorem direction (hw : ∀ x, 0 ≤ w x) (hp : ∀ x, Inside (p x))
    (hq : ∀ x, Inside (q x)) (hf : Fitted w p q)
    (ho : OddPart (residual w p q)) (hn : moment w p q cubic ≠ 0) :
    0 < moment w p q cubic * coeff (ideal p q) cubic := by
  obtain ⟨t,ht⟩ := (vote_improves_iff hw hp
    (fun x => ⟨(hq x).1.le,(hq x).2.le⟩) cubic_vote).mpr hn
  have hb := ht.trans_le (best_shift hw hp hq (fun x => t*cubic x))
  apply (mul_pos (by norm_num : (0:ℝ)<8) hb).trans_le
  unfold coeff benefit
  rw [mul_sum,mul_sum]
  apply sum_le_sum
  intro x _
  have h := mul_le_mul_of_nonneg_left (gain_le (hp x) (q x) (ideal p q x))
    (show 0 ≤ 8*w x by have := hw x; positivity)
  have j := congrArg (fun z : ℝ => z * ideal p q x) (cell_identity hf ho x)
  linarith

end SignBridge.Cube

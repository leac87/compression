import Mathlib.Analysis.SpecialFunctions.BinaryEntropy
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FunProp
import Mathlib.Tactic.NormNum

noncomputable section
namespace PhotoInfo
open Real Filter Topology

def psi (x : ℝ) : ℝ := log 2 - binEntropy ((1+x)/2)

lemma psi_cont : Continuous psi :=
  continuous_const.sub (binEntropy_continuous.comp (by fun_prop : Continuous fun x : ℝ => (1+x)/2))

lemma psi_one : psi 1 = log 2 := by norm_num [psi]

private lemma psi_form (x : ℝ) (h : |x| < 1) :
    psi x = (x * (log (1+x) - log (1-x)) + log (1-x^2)) / 2 := by
  obtain ⟨h₁,h₂⟩ := abs_lt.mp h
  have h₃ : 0 < 1+x := by linarith
  have h₄ : 0 < 1-x := by linarith
  rw [psi, binEntropy_eq_negMulLog_add_negMulLog_one_sub, negMulLog, negMulLog,
      show 1-(1+x)/2 = (1-x)/2 by ring, log_div h₃.ne' (by norm_num),
      log_div h₄.ne' (by norm_num), show 1-x^2=(1+x)*(1-x) by ring, log_mul h₃.ne' h₄.ne']
  ring

def term (x : ℝ) (n : ℕ) : ℝ := (x^2)^(n+1) / ((2*(n:ℝ)+1)*(2*n+2))

lemma psi_series (x : ℝ) (h : |x| < 1) : HasSum (term x) (psi x) := by
  have hs : |x^2| < 1 := by
    rw [abs_of_nonneg (sq_nonneg x)]
    nlinarith [abs_lt.mp h, (abs_lt.mp h).1, (abs_lt.mp h).2]
  have hs₁ := (hasSum_log_sub_log_of_abs_lt_one h).mul_left x
  have hs₂ := hasSum_pow_div_log_of_abs_lt_one hs
  have ht := (hs₁.sub hs₂).mul_left (1/2)
  rw [psi_form x h, show (x * (log (1+x)-log (1-x)) + log (1-x^2)) / 2 =
      1/2 * (x * (log (1+x)-log (1-x)) - -log (1-x^2)) by ring]
  apply ht.congr_fun
  intro n
  simp only [term, pow_succ, pow_mul]
  field_simp
  ring

lemma psi_tail (x : ℝ) (h : |x| < 1) :
    HasSum (fun n => term x (n+1)) (psi x - x^2/2) := by
  apply (hasSum_nat_add_iff (f := term x) 1).mpr
  rw [Finset.sum_range_one, show term x 0=x^2/2 by norm_num [term], sub_add_cancel]
  exact psi_series x h

lemma psi_contract (u v : ℝ) (hu : |u| ≤ 1) (hv : |v| < 1) :
    0 ≤ psi (u*v) - (u*v)^2/2 ∧ psi (u*v) - (u*v)^2/2 ≤
        u^4 * (psi v - v^2/2) := by
  have huv : |u*v| < 1 := by
    rw [abs_mul]
    exact lt_of_le_of_lt (mul_le_of_le_one_left (abs_nonneg v) hu) hv
  have ha := psi_tail _ huv
  constructor
  · apply HasSum.nonneg _ ha
    intro i
    simp only [term]
    positivity
  · refine hasSum_le ?_ ha ((psi_tail _ hv).mul_left _)
    intro n
    simp only [term, mul_pow, ← mul_div_assoc]
    have hp : (u^2)^(n+1+1) ≤ u^4 := by
      rw [show u^4=(u^2)^2 by ring]
      exact pow_le_pow_of_le_one (sq_nonneg u) ((sq_le_one_iff_abs_le_one _).mpr hu) (by omega)
    gcongr

lemma psi_quartic (u : ℝ) (hu : |u| ≤ 1) :
    0 ≤ psi u - u^2/2 ∧ psi u - u^2/2 ≤ (log 2 - 1/2)*u^4 := by
  have hv : ∀ᶠ v : ℝ in 𝓝[<] 1, |v| < 1 := by
    filter_upwards [Ioo_mem_nhdsLT (show (0:ℝ)<1 by norm_num)] with v h
    exact (abs_of_pos h.1).trans_lt h.2
  have hc : Continuous (fun v : ℝ => psi (u*v) - (u*v)^2/2) := by
    have := psi_cont
    fun_prop
  have hd : Continuous (fun v : ℝ => u^4 * (psi v - v^2/2)) := by
    have := psi_cont
    fun_prop
  have ha := ge_of_tendsto (hc.continuousWithinAt (s := Set.Iio 1) (x := 1))
    (hv.mono fun v h => (psi_contract u v hu h).1)
  have hb := le_of_tendsto_of_tendsto (hc.continuousWithinAt (s := Set.Iio 1) (x := 1))
    (hd.continuousWithinAt (s := Set.Iio 1) (x := 1))
    (hv.mono fun v h => (psi_contract u v hu h).2)
  simp only [mul_one,psi_one,one_pow] at ha hb
  exact ⟨ha,by linarith⟩

lemma psi_neg (u : ℝ) : psi (-u) = psi u := by
  rw [psi,psi,show (1 + -u)/2 = 1 - (1+u)/2 by ring,binEntropy_one_sub]

lemma psi_shrink (u v : ℝ) (hu : |u| ≤ 1) (hv : |v| ≤ 1) :
    2*psi (v*u) ≤ 2*psi v - v^2*(1-u^2) := by
  have hp : psi (u*v) - (u*v)^2/2 ≤ u^4 * (psi v - v^2/2) := by
    rcases hv.eq_or_lt with he|hl
    · rcases (abs_eq (by norm_num : (0:ℝ) ≤ 1)).mp he with h|h
      · subst v
        rw [mul_one,psi_one,one_pow,mul_comm (u^4)]
        exact (psi_quartic u hu).2
      · subst v
        rw [mul_neg_one,psi_neg,psi_neg,psi_one]
        linarith [(psi_quartic u hu).2]
    · exact (psi_contract _ _ hu hl).2
  have hq := (psi_quartic v hv).1
  have ht : u^4 ≤ 1 := by
    rw [show u^4=(u^2)^2 by ring]
    exact (sq_le_one_iff_abs_le_one _).mpr (by rw [abs_of_nonneg (sq_nonneg _)]; exact (sq_le_one_iff_abs_le_one _).mpr hu)
  rw [mul_comm v u]
  linarith only [hp,mul_le_of_le_one_left hq ht]

end PhotoInfo

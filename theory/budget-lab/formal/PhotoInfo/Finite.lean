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

/- Finite laws, mixtures, and conditioning. Zero-probability branches are
   assigned the original law and always occur with weight zero. -/
noncomputable section
namespace PhotoInfo
open Finset

structure Law (Ω : Type) [Fintype Ω] where
  w : Ω → ℝ
  nonneg : ∀ x, 0 ≤ w x
  total : ∑ x, w x = 1

structure Sensor (Ω : Type) where
  x : Ω → ℝ
  bound : ∀ i, |x i| ≤ 1
  r : ℝ
  hr : |r| ≤ 1

variable {Ω K : Type} [Fintype Ω] [Fintype K]

def Law.E (p : Law Ω) (g : Ω → ℝ) : ℝ := ∑ i, p.w i * g i

theorem Law.const (p : Law Ω) (c : ℝ) : p.E (fun _ => c) = c := by
  rw [E, ← Finset.sum_mul, p.total, one_mul]

theorem Law.mono (p : Law Ω) {g h : Ω → ℝ} (hgh : ∀ i, g i ≤ h i) :
    p.E g ≤ p.E h :=
  Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hgh i) (p.nonneg i)

theorem Law.avg_bounds (p : Law Ω) {g : Ω → ℝ} {a b : ℝ}
    (h : ∀ i, a ≤ g i ∧ g i ≤ b) : a ≤ p.E g ∧ p.E g ≤ b := by
  constructor
  · simpa only [p.const] using p.mono (g := fun _ => a) (h := g) fun i => (h i).1
  · simpa only [p.const] using p.mono (g := g) (h := fun _ => b) fun i => (h i).2

theorem Law.bounded (p : Law Ω) {g : Ω → ℝ} (h : ∀ i, |g i| ≤ 1) : |p.E g| ≤ 1 :=
  abs_le.mpr (p.avg_bounds fun i => abs_le.mp (h i))

theorem sq_bound {a : ℝ} (h : |a| ≤ 1) : a^2 ≤ 1 := by
  simpa using (sq_le_sq.mpr (show |a| ≤ |(1 : ℝ)| by simpa using h))

theorem Law.add (p : Law Ω) (g h : Ω → ℝ) :
    p.E (fun i => g i + h i) = p.E g + p.E h := by
  simp only [E, mul_add, Finset.sum_add_distrib]

theorem Law.sub (p : Law Ω) (g h : Ω → ℝ) :
    p.E (fun i => g i - h i) = p.E g - p.E h := by
  simp only [E, mul_sub, Finset.sum_sub_distrib]

theorem Law.scale (p : Law Ω) (c : ℝ) (g : Ω → ℝ) :
    p.E (fun i => c * g i) = c * p.E g := by
  simp only [E, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  ring

def Law.mix (q : Law K) (p : K → Law Ω) : Law Ω where
  w i := q.E fun k => (p k).w i
  nonneg i := Finset.sum_nonneg fun k _ => mul_nonneg (q.nonneg k) ((p k).nonneg i)
  total := by
    simp only [E]
    rw [Finset.sum_comm]
    simp only [← Finset.mul_sum, Law.total, mul_one]

theorem Law.mix_E (q : Law K) (p : K → Law Ω) (g : Ω → ℝ) :
    (q.mix p).E g = q.E (fun k => (p k).E g) := by
  simp only [mix, E, Finset.sum_mul, Finset.mul_sum, mul_assoc]
  rw [Finset.sum_comm]

def Law.post (p : Law Ω) (u : Ω → ℝ) (hu : ∀ i, 0 ≤ u i) : Law Ω :=
  if ht : 0 < p.E u then
    { w := fun i => (p.w i * u i) / p.E u
      nonneg := fun i => div_nonneg (mul_nonneg (p.nonneg i) (hu i)) ht.le
      total := by simp only [div_eq_mul_inv, ← Finset.sum_mul]; exact mul_inv_cancel₀ ht.ne' }
  else p

theorem Law.post_E (p : Law Ω) (u : Ω → ℝ) (hu : ∀ i, 0 ≤ u i) (g : Ω → ℝ) :
    p.E u * (p.post u hu).E g = p.E (fun i => u i * g i) := by
  unfold post
  split
  next ht =>
    simp only [E, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    have ht' : (∑ i, p.w i * u i) ≠ 0 := ht.ne'
    field_simp
  next ht =>
    have hp : ∀ i, 0 ≤ p.w i * u i := fun i => mul_nonneg (p.nonneg i) (hu i)
    have hz : p.E u = 0 := le_antisymm (not_lt.mp ht) (Finset.sum_nonneg fun i _ => hp i)
    rw [hz, zero_mul, E]
    symm
    apply Finset.sum_eq_zero
    intro i hi
    have h : p.w i * u i ≤ p.E u := Finset.single_le_sum (f := fun j => p.w j * u j)
      (fun j _ => hp j) hi
    rw [← mul_assoc, le_antisymm (h.trans_eq hz) (hp i), zero_mul]

end PhotoInfo

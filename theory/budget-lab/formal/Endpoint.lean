import Budget

/- Ingredients of the equality analysis. The support classification, the
   certificate tree, and its connection to these lemmas are on paper. -/
noncomputable section
namespace PhotoInfo
open Real
variable {A Ω : Type} [Fintype A] [Fintype Ω]

theorem support_budget (q : Law A) (p : A → Law Ω) (s : A → Finset Ω) (d : ℕ)
    (hs : ∀ i, (s i).card ≤ d)
    (support : ∀ i x, (p i).w x ≠ 0 → x ∈ s i)
    (full : ∀ x, (q.mix p).w x ≠ 0) :
    Fintype.card Ω ≤ Fintype.card A * d := by
  classical
  have hu : (Finset.univ.biUnion s) = Finset.univ := by
    apply Finset.eq_univ_iff_forall.mpr
    intro x
    by_contra hh
    apply full x
    simp only [Law.mix, Law.E]
    apply Finset.sum_eq_zero
    intro i hi
    have h : (p i).w x = 0 := by
      by_contra hn
      exact hh (Finset.mem_biUnion.mpr ⟨i, hi, support i x hn⟩)
    rw [h,mul_zero]
  calc
    Fintype.card Ω = (Finset.univ.biUnion s).card := by rw [hu,Finset.card_univ]
    _ ≤ ∑ i, (s i).card := Finset.card_biUnion_le
    _ ≤ ∑ _ : A, d := Finset.sum_le_sum fun i _ => hs i
    _ = _ := by simp

/-- An inequality for a repeated input observed through a symmetric channel
    whose posterior absolute mean is strictly less than one. -/
theorem psi_square_chord (x u : ℝ) (hx : |x| < 1) (hu : |u| ≤ 1) :
    psi (x*u) ≤ u^2 * psi x := by
  have h4 : u^4 ≤ u^2 := by nlinarith [sq_bound hu, sq_nonneg u]
  have hn := (psi_quartic x hx.le).1
  have hp := (psi_contract u x hu hx).2
  rw [mul_comm x u]
  linarith only [hp, mul_le_mul_of_nonneg_right h4 hn]

def poleCost (x : ℝ) : ℝ :=
  2*((7/16)*psi ((13/14)*x)+(9/16)*psi ((1/2)*x))-(3/4)*x^2

theorem pole_chord (x : ℝ) (hx : |x| ≤ 1) :
    poleCost x ≤ x^2 * poleCost 1 := by
  simp only [poleCost, mul_one, one_pow]
  linarith only [psi_square_chord (13/14) x (by norm_num) hx,
                 psi_square_chord (1/2) x (by norm_num) hx]

theorem pole_bound (q : Law A) (x : A → ℝ) (hx : ∀ i, |x i| ≤ 1) (m : ℝ)
    (hm : ∀ i, m ≤ poleCost (x i)) (h1 : poleCost 1 ≤ 0) :
    poleCost (q.E x) - q.E (fun i => poleCost (x i)) ≤ -m := by
  have h := q.mono (g := fun _ => m) (h := fun i => poleCost (x i)) hm
  rw [q.const] at h
  have hi := (pole_chord (q.E x) (q.bounded hx)).trans
    (mul_nonpos_of_nonneg_of_nonpos (sq_nonneg _) h1)
  linarith only [hi,h]

theorem pole_deterministic (q : Law A) (x : A → ℝ) (hx : ∀ i, |x i| = 1)
    (h1 : poleCost 1 ≤ 0) :
    poleCost (q.E x) - q.E (fun i => poleCost (x i)) ≤ -poleCost 1 := by
  apply pole_bound q x (fun i => (hx i).le) _ _ h1
  intro i
  rcases (abs_eq (by norm_num : (0:ℝ) ≤ 1)).mp (hx i) with h|h
  · rw [h]
  · simp only [h,poleCost,mul_neg_one,psi_neg,neg_sq,mul_one,le_refl]

/-- Error of interpolating the prior factor p(1-p) when the multiplier
    is at most 3. The information term is handled by concavity on paper. -/
theorem prior_interpolate (l h t c : ℝ) (hc : c ≤ 3) (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    let p := (1-t)*l+t*h
    p*(1-p)*c ≤ (1-t)*l*(1-l)*c+t*h*(1-h)*c+3*(h-l)^2/4 := by
  dsimp
  have ht := mul_nonneg ht0 (sub_nonneg.mpr ht1)
  have hu : t*(1-t)*c ≤ 3/4 := by
    nlinarith [mul_le_mul_of_nonneg_left hc ht, sq_nonneg (t-1/2)]
  linarith only [mul_le_mul_of_nonneg_right hu (sq_nonneg (h-l))]

end PhotoInfo

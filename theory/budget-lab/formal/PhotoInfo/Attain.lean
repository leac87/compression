import PhotoInfo.Masks

noncomputable section
namespace PhotoInfo
open Real
variable {Ω K : Type} [Fintype Ω] [Fintype K]

theorem fair_output (n : ℕ) :
    words n (flat n) = 1 ∧
    words n (fun y => negMulLog (flat n y)) = n * log 2 := by
  induction n with
  | zero => simp [words,flat]
  | succ n ih =>
    have t : negMulLog (1/2) = log 2/2 := by rw [negMulLog,one_div,log_inv]; ring
    simp only [words,flat,words_scale,words_mul_log,ih.1,ih.2,t,Nat.cast_add,Nat.cast_one]
    constructor <;> ring

theorem marginal_flat {l : List (Sensor Ω)} {q : Law K} {u : List (Sensor (K × Ω))}
    (h : Masks l q u) (p : Law Ω) (y : List Bool) :
    prob (q.mix (fun k => p.push (Prod.mk k))) u y = flat u.length y := by
  rw [output_marginal]
  simp only [prob,Law.push_E]
  have he : q.E (fun k => p.E (fun i => kernel u y (k,i))) =
      p.E (fun i => q.E (fun k => kernel u y (k,i))) := by
    simp only [Law.E,Finset.mul_sum]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
  rw [he]
  simp only [h.flatness,Law.const]

theorem masks_exact {l : List (Sensor Ω)} {q : Law K} {u : List (Sensor (K × Ω))}
    (h : Masks l q u) (p : Law Ω) :
    error q (fun k => p.push (Prod.mk k)) u = remD p l := by
  let z := q.mix (fun k => p.push (Prod.mk k))
  have hz : D z u = 0 := by
    simp only [D,entropy,z,marginal_flat h p,(fair_output u.length).2,sub_self,mul_zero]
  have h0 : remD z u = 0 := by
    unfold remD
    linarith only [hz,score_nn z u,(D_gap z u).1]
  have hc (k : K) : remD (p.push (Prod.mk k)) u = remD p l := by
    rw [rem_push]
    change remD p (atLabel k u) = _
    simp only [remD,(h.preserve k p).1,(h.preserve k p).2]
  rw [error_eq,h0]
  simp only [hc,Law.const,sub_zero]

/-- For each candidate subset, a finite label alphabet and a sign-valued
    observation problem realize its value as a positive-side error. -/
theorem attain (p : Law Ω) (a b : List (Sensor Ω)) :
    ∃ (A : Type) (_ : Fintype A) (q : Law A) (u : List (Sensor (A × Bool))),
      rates u = rates (a++b) ∧ binaryRows u ∧
      error q (fun k => fair.push (Prod.mk k)) u =
        capacity (a++b) - energy (a++b) + bonus a := by
  obtain ⟨A,inst,q,u,h⟩ := make_masks (pattern a b) (binary_pattern _ _)
  exact ⟨A,inst,q,u,h.same.trans (pattern_rates a b),h.rows,
    (masks_exact h fair).trans (pattern_gap p a b)⟩

end PhotoInfo

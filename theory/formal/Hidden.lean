import Budget

/- Perfect individual privacy for unbiased signs on active binary symmetric
   channels. Zero score says every conditional mean is zero on such channels.
   On the attainment side the labels may include identical rows. -/
noncomputable section
namespace PhotoInfo
open Real
variable {Ω K : Type} [Fintype Ω] [Fintype K]

lemma hidden_increments (p : Law Ω) (u : List (Sensor Ω))
    (act : ∀ s ∈ u, s.r ≠ 0) (hs : score p u = 0) :
    increments p u = 2*repeatInfo u.reverse 0 := by
  induction u with
  | nil => simp [increments,repeatInfo]
  | cons s u ih =>
    rw [score] at hs
    have h : s.r^2*(p.E s.x)^2 = 0 := by
      linarith only [hs,score_nn p u, mul_nonneg (sq_nonneg s.r) (sq_nonneg (p.E s.x))]
    have hz : p.E s.x = 0 := by
      have h2 := (mul_eq_zero.mp h).resolve_left (pow_ne_zero 2 (act s (by simp)))
      exact sq_eq_zero_iff.mp h2
    have hi := ih (fun t ht => act t (by simp [ht])) (by linarith only [hs,h])
    rw [increments,hi,hz,List.reverse_cons,repeat_inc]
    ring

theorem hidden_upper (q : Law K) (p : K → Law Ω) (l : List (Sensor Ω))
    (act : ∀ s ∈ l, s.r ≠ 0) (hs : ∀ k, score (p k) l = 0) :
    2*log 2 * bits q p l ≤ capacity l - 2*repeatInfo l 0 := by
  have per (k : K) : D (p k) l ≤ capacity l - 2*repeatInfo l 0 := by
    have h := (cell_interval (p k) l l (List.Perm.refl l)).2
    have ht := hidden_increments (p k) l.reverse
      (fun s h => act s (List.mem_reverse.mp h))
      ((invariants (p k) l.reverse_perm).2.2.1.trans (hs k))
    rw [List.reverse_reverse] at ht
    rwa [ht] at h
  have hb := q.mono (g := fun k => D (p k) l) (h := fun _ => capacity l - 2*repeatInfo l 0) per
  rw [q.const] at hb
  rw [value_formula]
  linarith only [hb,(D_gap (q.mix p) l).1, score_nn (q.mix p) l]

omit [Fintype Ω] in
theorem hidden_attain (l : List (Sensor Ω)) :
    ∃ (A : Type) (_ : Fintype A) (q : Law A) (u : List (Sensor (A × Bool))),
      rates u = rates l ∧ binaryRows u ∧ (∀ k, score (fair.push (Prod.mk k)) u = 0) ∧
      2*log 2 * bits q (fun k => fair.push (Prod.mk k)) u =
        capacity l - 2*repeatInfo l 0 := by
  obtain ⟨A,inst,q,u,h⟩ := make_masks (pattern l []) (binary_pattern _ _)
  refine ⟨A,inst,q,u,by simpa using h.same.trans (pattern_rates l []),h.rows,?_,?_⟩
  · intro k
    have hp (v : List (Sensor (A × Bool))) :
        score (fair.push (Prod.mk k)) v = score fair (atLabel k v) := by
      induction v with
      | nil => rfl
      | cons s v ih =>
        unfold atLabel at *
        rw [List.map_cons,score,score,ih,fair.push_E]
        rfl
    rw [hp,(h.preserve k fair).2,score_pattern]
    rfl
  · have zero : D (q.mix (fun k => fair.push (Prod.mk k))) u = 0 := by
      simp only [D,entropy,marginal_flat h fair,(fair_output u.length).2,sub_self,mul_zero]
    have eq : D fair (pattern l []) = capacity l - 2*repeatInfo l 0 := by
      have h0 := J_pattern fair l []
      rw [J,center,(stats_rates _ _ (pattern_rates l [])).2.1,List.append_nil] at h0
      linarith only [h0]
    have cell (k : A) : D (fair.push (Prod.mk k)) u = D fair (pattern l []) := by
      rw [←(h.preserve k fair).1]
      simp only [D,entropy,prob_push,atLabel,List.length_map]
    rw [value_formula,zero]
    simp only [cell,eq,q.const,sub_zero]
#print axioms hidden_upper
#print axioms hidden_attain
end PhotoInfo

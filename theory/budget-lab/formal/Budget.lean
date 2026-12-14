import PhotoInfo.Ranking

/- Conditional score intervals for arbitrary finite feature alphabets.
   All scales are twice nats, as in PhotoInfo.Exact. -/
noncomputable section
namespace PhotoInfo
open Real
variable {Ω A B : Type} [Fintype Ω] [Fintype A] [Fintype B]

def marg (p : Law Ω) : List (Sensor Ω) → ℝ
  | [] => 0
  | t::l => 2*psi (t.r*p.E t.x)+marg p l

lemma marg_update (p : Law Ω) (s : Sensor Ω) (l : List (Sensor Ω)) :
    marg p l ≤ p.plus s * marg (p.after s true) l + (1-p.plus s)*marg (p.after s false) l := by
  induction l with
  | nil => simp [marg]
  | cons t l ih =>
    have h := conc_psi t.r t.hr _ _ _ _
      ((p.after s true).bounded t.bound) ((p.after s false).bounded t.bound)
      (p.plus_range s).1 (sub_nonneg.mpr (p.plus_range s).2) (by ring)
    rw [p.total_E s t.x] at h
    simp only [marg]
    linarith only [h,ih]

theorem marg_lower (p : Law Ω) (l : List (Sensor Ω)) : marg p l ≤ D p l := by
  induction l generalizing p with
  | nil => simp [marg]
  | cons s l ih =>
    rw [D_cons,marg]
    linarith only [marg_update p s l, mul_le_mul_of_nonneg_left (ih (p.after s true)) (p.plus_range s).1,
      mul_le_mul_of_nonneg_left (ih (p.after s false)) (sub_nonneg.mpr (p.plus_range s).2)]

/-- Evaluate the repeated-input increments in a particular order.
    The order is the reverse of the input list. -/
def increments (p : Law Ω) : List (Sensor Ω) → ℝ
  | [] => 0
  | t::l => increments p l + 2*step l.reverse t (p.E t.x)

lemma chain_bound (p : Law Ω) (l : List (Sensor Ω)) :
    increments p l ≤ J p l.reverse := by
  induction l with
  | nil => simp [increments]
  | cons t l ih =>
    rw [increments,List.reverse_cons]
    linarith only [ih,comparison p l.reverse t]

theorem cell_interval (p : Law Ω) (l u : List (Sensor Ω)) (h : u.Perm l) :
    marg p l ≤ D p l ∧ D p l ≤ capacity l - increments p u.reverse := by
  have e := chain_bound p u.reverse
  obtain ⟨_,hc,_,hd⟩ := invariants p h
  rw [List.reverse_reverse,J,hc,hd] at e
  exact ⟨marg_lower p l,by linarith only [e]⟩

lemma value_formula (q : Law A) (p : A → Law Ω) (l : List (Sensor Ω)) :
    2*log 2 * bits q p l = q.E (fun k => D (p k) l) - D (q.mix p) l := by
  have e := error_eq q p l
  rw [error,explained_eq] at e
  simp only [remD,q.sub] at e
  linarith only [e]

/-- The incumbent q and rival v may use different label counts.
    The order may be chosen separately in each cell of the rival. -/
theorem screen_rule (q : Law A) (p : A → Law Ω) (v : Law B) (u : B → Law Ω)
    (l : List (Sensor Ω)) (same : q.mix p = v.mix u)
    (order : B → List (Sensor Ω)) (ho : ∀ b, (order b).Perm l)
    (skip : v.E (fun b => capacity l - increments (u b) (order b).reverse)
            < q.E (fun a => marg (p a) l)) :
    bits v u l < bits q p l := by
  have hq := q.mono (g := fun a => marg (p a) l) (h := fun a => D (p a) l)
    fun a => marg_lower _ _
  have hv := v.mono (g := fun b => D (u b) l)
    (h := fun b => capacity l - increments (u b) (order b).reverse)
    fun b => (cell_interval _ _ _ (ho b)).2
  apply lt_of_mul_lt_mul_left _ (show 0 ≤ 2 * Real.log 2 by positivity)
  rw [value_formula,value_formula,same]
  linarith only [hq,hv,skip]

end PhotoInfo

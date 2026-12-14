import PhotoInfo.Exact

noncomputable section
namespace PhotoInfo
variable {Ω K A : Type} [Fintype Ω] [Fintype K] [Fintype A]

lemma rem_le_answer (p : Law Ω) (l : List (Sensor Ω)) : remD p l ≤ answer l := by
  have hc : Covers l (maxBonus ((rates l).map canonical)) := by
    intro a b hp
    rw [← same_bonus]
    apply covers_max _ _ ((rates b).map canonical)
    simpa only [rates,List.map_append] using ((hp.map Sensor.r).map canonical)
  have h := rem_bound p l _ hc
  obtain ⟨he,hd,_⟩ := stats_rates _ _ (canonical_rates l)
  unfold answer optimum
  rw [he,hd]
  exact h

/-- When ranking two features of the same source the common unconditional
    error cancels. The budget is one sharp envelope rather than two. -/
theorem same_source (q : Law K) (p : K → Law Ω) (v : Law A) (u : A → Law Ω)
    (l : List (Sensor Ω)) (hs : q.mix p = v.mix u) :
    |2*Real.log 2 * (bits q p l - bits v u l) - (explained q p l - explained v u l)| ≤
      answer l := by
  have e : 2*Real.log 2 * (bits q p l - bits v u l) - (explained q p l - explained v u l)
      = error q p l - error v u l := by unfold error;ring
  rw [e,error_eq,error_eq,hs,abs_le]
  have h := q.avg_bounds (g := fun k => remD (p k) l) (a := 0) (b := answer l)
    (fun k => ⟨(D_gap _ _).1,rem_le_answer _ _⟩)
  have j := v.avg_bounds (g := fun k => remD (u k) l) (a := 0) (b := answer l)
    (fun k => ⟨(D_gap _ _).1,rem_le_answer _ _⟩)
  constructor <;> linarith only [h.1,h.2,j.1,j.2]

theorem same_source_rank (q : Law K) (p : K → Law Ω) (v : Law A) (u : A → Law Ω)
    (l : List (Sensor Ω)) (hs : q.mix p = v.mix u)
    (h : explained v u l + answer l < explained q p l) :
    bits v u l < bits q p l := by
  apply lt_of_mul_lt_mul_left _ (show 0 ≤ 2 * Real.log 2 by positivity)
  linarith only [h,(abs_le.mp (same_source q p v u l hs)).1]

/-- A label independent of the hidden state leaves its law unchanged and has zero error. -/
lemma baseline (p : Law Ω) (l : List (Sensor Ω)) :
    fair.mix (fun _ => p) = p ∧ error fair (fun _ => p) l = 0 := by
  have he : fair.mix (fun _ => p) = p := by
    have h : (fair.mix (fun _ => p)).w = p.w := by
      funext x
      exact fair.const (p.w x)
    cases p
    simp only [Law.mix,Law.const]
  rw [error_eq,he,Law.const,sub_self]
  exact ⟨rfl,rfl⟩

end PhotoInfo

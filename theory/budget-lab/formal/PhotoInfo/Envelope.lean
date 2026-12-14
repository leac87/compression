import PhotoInfo.Chain

noncomputable section
namespace PhotoInfo
open Real

variable {Ω : Type}

/-- Information of a single repeated sign at arbitrary prior mean, in nats.
    The first observation contributes its own information plus the posterior
    average of the remaining experiment. -/
def repeatInfo : List (Sensor Ω) → ℝ → ℝ
  | [], _ => 0
  | s::l,x => gain s.r x + T s.r (repeatInfo l) x

lemma repeat_inc (l : List (Sensor Ω)) (t : Sensor Ω) (x : ℝ) :
    repeatInfo (l++[t]) x = repeatInfo l x + step l t x := by
  induction l generalizing x with
  | nil => simp [repeatInfo,step,T]
  | cons s l ih =>
    simp only [List.cons_append,repeatInfo,step,T,ih]
    ring

def bonus (l : List (Sensor Ω)) := energy l - 2*repeatInfo l 0

variable [Fintype Ω]

lemma append_sums (p : Law Ω) (l : List (Sensor Ω)) (t : Sensor Ω) :
    energy (l++[t]) = energy l + t.r^2 ∧
    score p (l++[t]) = score p l + t.r^2*(p.E t.x)^2 := by
  induction l with
  | nil => simp [energy,score]
  | cons s l ih =>
    simp only [List.cons_append,energy,score,ih.1,ih.2,add_assoc,and_self]

lemma entropy_swap (p : Law Ω) (s t : Sensor Ω) (l : List (Sensor Ω)) :
    entropy p (s::t::l) = entropy p (t::s::l) := by
  have hs (a b : Bool) (y : List Bool) :
      prob p (s::t::l) (a::b::y) = prob p (t::s::l) (b::a::y) := by
    unfold prob
    congr 1
    funext i
    simp only [kernel]
    ring
  simp only [entropy,List.length_cons,words,hs]
  ring

lemma invariants (p : Law Ω) {l u : List (Sensor Ω)} (h : l.Perm u) :
    energy l = energy u ∧ capacity l = capacity u ∧ score p l = score p u ∧
      D p l = D p u := by
  induction h generalizing p with
  | nil => exact ⟨rfl,rfl,rfl,rfl⟩
  | cons s h ih =>
    obtain ⟨a,b,c,_⟩ := ih p
    simp only [energy,capacity,score,D_cons,a,b,c,
      (ih (p.after s true)).2.2.2,(ih (p.after s false)).2.2.2,and_self]
  | swap x y l =>
    simp only [energy,capacity,score,D,List.length_cons,entropy_swap p y x l]
    exact ⟨by ring,by ring,by ring,trivial⟩
  | trans h k ih jh =>
    obtain ⟨a,b,c,d⟩ := ih p
    obtain ⟨e,f,g,i⟩ := jh p
    exact ⟨a.trans e,b.trans f,c.trans g,d.trans i⟩

/-- Threshold decomposition with an arbitrary floor on the marginal variances. -/
lemma ordered (p : Law Ω) (l : List (Sensor Ω)) (M : ℝ)
    (hm : 0 ≤ M)
    (hb : ∀ a b, a ++ b = l → bonus a ≤ M)
    (hs : l.Pairwise (fun a b => varAt p b ≤ varAt p a))
    (d : ℝ) (hd : 0 ≤ d) (h1 : d ≤ 1) (hl : ∀ s ∈ l, d ≤ varAt p s) :
    energy l - score p l - J p l ≤ (1-d)*M + d * bonus l := by
  induction l using List.reverseRecOn generalizing d with
  | nil =>
    simp only [bonus,energy,score,J_nil,repeatInfo]
    linarith only [mul_nonneg (sub_nonneg.mpr h1) hm]
  | append_singleton l t ih =>
    obtain ⟨ho,_,hv⟩ := List.pairwise_append.mp hs
    have ht := varAt_range p t
    have H := ih (fun a b he => hb a (b++[t]) (by rw [← List.append_assoc,he])) ho
      (varAt p t) ht.1 ht.2 (fun s h => hv s h t (by simp))
    have HH : energy (l++[t]) - score p (l++[t]) - J p (l++[t]) ≤
        (1-varAt p t)*M + varAt p t * bonus (l++[t]) := by
      rw [(append_sums p l t).1,(append_sums p l t).2,bonus,(append_sums p l t).1,repeat_inc]
      have hc := marginal_bound p l t
      unfold bonus at H
      unfold varAt at H hc ⊢
      linarith only [hc,H]
    have hdt := hl t (by simp)
    linarith only [HH,mul_nonneg (sub_nonneg.mpr hdt)
      (sub_nonneg.mpr (hb (l++[t]) [] (by simp)))]

/-- The set candidates are identified by a prefix of any permutation.
    k is interpreted as the subset of observations that repeat one sign. -/
def Covers (l : List (Sensor Ω)) (M : ℝ) : Prop :=
  ∀ k u : List (Sensor Ω), (k++u).Perm l → bonus k ≤ M

theorem rem_bound (p : Law Ω) (l : List (Sensor Ω)) (M : ℝ) (h : Covers l M) :
    remD p l ≤ capacity l - energy l + M := by
  classical
  let le := fun a b => decide (varAt p b ≤ varAt p a)
  let u := l.mergeSort le
  have hp : u.Perm l := List.mergeSort_perm l le
  have hs : u.Pairwise (fun a b => varAt p b ≤ varAt p a) := by
    have ht : ∀ a b c, le a b = true → le b c = true → le a c = true := by
      simp only [le,decide_eq_true_eq]
      exact fun _ _ _ ha hb => hb.trans ha
    have ho : ∀ a b, (le a b || le b a) = true := by
      simp only [le,Bool.or_eq_true,decide_eq_true_eq]
      exact fun _ _ => le_total _ _
    simpa only [u,le,decide_eq_true_eq] using List.pairwise_mergeSort ht ho l
  have hz : 0 ≤ M := by simpa [bonus,energy,repeatInfo] using h [] l (.refl l)
  have H := ordered p u M hz (fun a b he => h a b (he.symm ▸ hp)) hs 0 le_rfl
    (by norm_num) (fun s _ => (varAt_range p s).1)
  obtain ⟨a,b,c,d⟩ := invariants p hp
  rw [J,a,b,c,d] at H
  unfold remD
  linarith only [H]

/-- Fixed-noise upper bound including noiseless sensors and arbitrary
    finite prior, label count, and hidden scores between -1 and 1. -/
theorem fixed_noise_bound {K : Type} [Fintype K] (q : Law K) (p : K → Law Ω)
    (l : List (Sensor Ω)) (M : ℝ) (h : Covers l M) :
    |error q p l| ≤ capacity l - energy l + M := by
  rw [error_eq,abs_le]
  obtain ⟨ha,hb⟩ := q.avg_bounds (g := fun k => remD (p k) l)
    (a := 0) (b := capacity l - energy l + M)
    (fun k => ⟨(D_gap _ _).1,rem_bound _ _ _ h⟩)
  have hc : 0 ≤ remD (q.mix p) l := (D_gap _ _).1
  have hd := rem_bound (q.mix p) l M h
  constructor <;> linarith only [ha,hb,hc,hd]
end PhotoInfo

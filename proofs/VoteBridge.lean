import VoteCube
import VoteTable

/- A literal bridge between the two sign conventions. The bits of Word
   are negative flags, so true corresponds to physical sign minus one.
   In the concrete slice these flags are in order of positions 9, 10, 17. -/
noncomputable section
namespace SignBridge.Spatial
open SignBridge.Cube Table Finset

abbrev Plane := Fin 64 → Row
def stored (x : Bool) : ℤ := if x then 1 else -1
def physical (x : Bool) : ℤ := -stored x
def member (g : Plane) := g = g0 ∨ g = g1 ∨ g = g2 ∨ g = g3

theorem stored_trip (x : Word) :
    (trip (stored x.2.2) (stored x.2.1) (stored x.1) : ℝ) = cubic x := by
  rcases x with ⟨a,b,c⟩
  cases a <;> cases b <;> cases c <;> norm_num [stored,trip,sgn,cubic,A,B,C,bit]

lemma physical_sign (x : Bool) : physical x = 1 ∨ physical x = -1 := by
  cases x <;> norm_num [physical,stored]

def response (g : Plane) (f : ℤ → ℤ → ℤ) (a b c d : ℤ) (x : Word) : ℝ :=
  sgn (score g f (physical x.1*a) (physical x.2.1*b) (physical x.2.2*c) d)

def orientation (g : Plane) (f : ℤ → ℤ → ℤ) (a b c d : ℤ) : ℝ :=
  -(sgn (score g f a b c d) : ℝ)

variable {g : Plane} {f : ℤ → ℤ → ℤ}

/-- At fixed amplitudes, the vote is the cubic, its negative or identically zero. -/
theorem response_factor (hf : Contrast f) (hg : Reflections g)
    (a b c d : ℤ) (x : Word) :
    response g f a b c d x = orientation g f a b c d * cubic x := by
  unfold response orientation
  rw [pure_cubic hf hg _ _ _ _ _ _ _ (physical_sign _) (physical_sign _) (physical_sign _)]
  rcases x with ⟨u,v,w⟩
  cases u <;> cases v <;> cases w <;>
    simp [physical,stored,cubic,A,B,C,bit,sgn_neg]

theorem unit_data (hg : member g) :
    Reflections g ∧ score g delta 1 1 1 1 < 0 ∧ score g slope 1 1 1 1 < 0 ∧
      0 < (∑ i, |(g i).d|) := by
  rcases hg with h|h|h|h
  · subst g
    refine ⟨reflections0,?_⟩
    rw [values0.1,values0.2.1,values0.2.2]
    decide
  · subst g
    refine ⟨reflections1,?_⟩
    rw [values1.1,values1.2.1,values1.2.2]
    decide
  · subst g
    refine ⟨reflections2,?_⟩
    rw [values2.1,values2.2.1,values2.2.2]
    decide
  · subst g
    refine ⟨reflections3,?_⟩
    rw [values3.1,values3.2.1,values3.2.2]
    decide

theorem concrete_match (hg : member g) :
    response g delta 1 1 1 1 = cubic ∧ response g slope 1 1 1 1 = cubic := by
  obtain ⟨hr,hm,hs,_⟩ := unit_data hg
  constructor
  · funext x
    rw [response_factor delta_contrast hr]
    simp [orientation,sgn,hm,not_lt_of_ge hm.le]
  · funext x
    rw [response_factor slope_contrast hr]
    simp [orientation,sgn,hs,not_lt_of_ge hs.le]

/-- Multiple such terms cannot increase the dimension of the score space
    at fixed positions, fixed amplitudes and sign-independent addresses. -/
theorem collapse {κ : Type} [Fintype κ] (planes : κ → Plane)
    (rules : κ → ℤ → ℤ → ℤ) (signed : ∀ j, Contrast (rules j))
    (symmetric : ∀ j, Reflections (planes j)) (a b c : ℤ) (d : κ → ℤ) (weight : κ → ℝ) :
    mixShift (fun j => response (planes j) (rules j) a b c (d j)) weight =
      fun x => (∑ j, weight j * orientation (planes j) (rules j) a b c (d j)) * cubic x := by
  funext x
  rw [mixShift,sum_mul]
  apply sum_congr rfl
  intro j _
  rw [response_factor (signed j) (symmetric j),mul_assoc]

lemma response_vote (g : Plane) (f : ℤ → ℤ → ℤ) (a b c d : ℤ) (x : Word) :
    Vote (response g f a b c d x) := by
  unfold response sgn
  split_ifs <;> simp [Vote]

/-- Nonvanishing of the all-positive score is the exact availability test
    for a useful detector when an antisymmetric residual is still present. -/
theorem spatial_improves_iff {w p q : Word → ℝ}
    (hw : ∀ x, 0 ≤ w x) (hp : ∀ x, Inside (p x))
    (hq : ∀ x, 0 ≤ q x ∧ q x ≤ 1) (fit : Fitted w p q)
    (hf : Contrast f) (hg : Reflections g) (a b c d : ℤ) :
    (∃ t, 0 < earned w p q (response g f a b c d) t) ↔
      score g f a b c d ≠ 0 ∧ ∃ x, residual w p q x ≠ residual w p q (rev x) := by
  rw [← (matched_odd hw hp hq fit).2, vote_improves_iff hw hp hq cubic_vote,
    vote_improves_iff hw hp hq (response_vote g f a b c d)]
  have hm : moment w p q (response g f a b c d) =
      orientation g f a b c d * moment w p q cubic := by
    unfold moment
    rw [mul_sum]
    apply sum_congr rfl
    intro i _
    rw [response_factor hf hg]
    ring
  rw [hm,mul_ne_zero_iff]
  simp [orientation,sgn_eq_zero]

end SignBridge.Spatial

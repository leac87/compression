import VoteBridge
import VoteGeometry

/- The spatial features on reflected, sign-coherent rectangles. -/
noncomputable section
namespace SignBridge.Spatial
open SignBridge.Cube Table

variable {g : Plane} {f : ℤ → ℤ → ℤ}

def QuadAt (g : Plane) (a b c d : ℤ) :=
  ∃ i, Quad |(g i).a*a| |(g i).b*b| |(g i).c*c| |(g i).d*d|
def TriangleAt (g : Plane) (a b c : ℤ) :=
  ∃ i, (g i).d ≠ 0 ∧ Triangle |(g i).a*a| |(g i).b*b| |(g i).c*c|

def Gate (h : Word → ℝ) (P : Prop) :=
  (P → h = cubic) ∧ (¬P → h = fun _ => 0)

lemma as_gate (hf : Contrast f) (hg : Reflections g) {a b c d : ℤ} {P : Prop}
    (ht : score g f a b c d ≤ 0 ∧ (score g f a b c d < 0 ↔ P)) :
    Gate (response g f a b c d) P := by
  constructor
  · intro h
    have hs := ht.2.mpr h
    funext x
    rw [response_factor hf hg]
    simp [orientation,sgn,hs,not_lt.mpr ht.1]
  · intro h
    have hz := le_antisymm ht.1 (not_lt.mp (mt ht.2.mp h))
    funext x
    rw [response_factor hf hg]
    simp [orientation,hz,sgn]

/-- Any 64-cell slice satisfying the two signed reflection permutations
    and the nonnegative product condition. Coefficients may have any size. -/
theorem rectangle (hg : Reflections g) (hc : Coherent g) {a b c d : ℤ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc' : 0 ≤ c) (hd : 0 ≤ d) :
    Gate (response g delta a b c d) (QuadAt g a b c d) ∧
    Gate (response g slope a b c 1) (TriangleAt g a b c) :=
  ⟨as_gate delta_contrast hg (quadrilateral hg hc ha hb hc' hd),
   as_gate slope_contrast hg (triangle hg hc ha hb hc')⟩

set_option maxHeartbeats 4000000
set_option maxRecDepth 16000

theorem slice_coherent (h : member g) : Coherent g := by
  rcases h with rfl|rfl|rfl|rfl <;> unfold Coherent <;> decide +kernel

/-- All four exact basis slices, physical ACs at 9,10,17 predicting 18.
    The target derivative field uses g, without its amplitude multiplier. -/
theorem slice (hg : member g) {a b c d : ℤ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    Gate (response g delta a b c d) (QuadAt g a b c d) ∧
    Gate (response g slope a b c 1) (TriangleAt g a b c) :=
  rectangle (unit_data hg).1 (slice_coherent hg) ha hb hc hd

lemma gate_test {h w p q : Word → ℝ} {P : Prop} (hh : Gate h P)
    (hw : ∀ x, 0 ≤ w x) (hp : ∀ x, Inside (p x))
    (hq : ∀ x, 0 ≤ q x ∧ q x ≤ 1) (hf : Fitted w p q) :
    (∃ t, 0 < earned w p q h t) ↔ P ∧
      ∃ x, residual w p q x ≠ residual w p q (rev x) := by
  by_cases hP : P
  · rw [hh.1 hP,(matched_odd hw hp hq hf).2]
    exact (and_iff_right hP).symm
  · rw [hh.2 hP]
    simp [earned,benefit,gain,den,hP]

/-- The geometry and statistical residual are jointly necessary and sufficient
    for an improvement by a single frozen margin feature in this model. -/
theorem slice_certificate {w p q : Word → ℝ}
    (hw : ∀ x, 0 ≤ w x) (hp : ∀ x, Inside (p x))
    (hq : ∀ x, 0 ≤ q x ∧ q x ≤ 1) (hf : Fitted w p q)
    (hg : member g) {a b c d : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    (∃ t, 0 < earned w p q (response g delta a b c d) t) ↔
      QuadAt g a b c d ∧ ∃ x, residual w p q x ≠ residual w p q (rev x) :=
  gate_test (slice hg ha hb hc hd).1 hw hp hq hf

theorem soft_certificate {w p q : Word → ℝ}
    (hw : ∀ x, 0 ≤ w x) (hp : ∀ x, Inside (p x))
    (hq : ∀ x, 0 ≤ q x ∧ q x ≤ 1) (hf : Fitted w p q)
    (hg : member g) {a b c : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    (∃ t, 0 < earned w p q (response g slope a b c 1) t) ↔
      TriangleAt g a b c ∧ ∃ x, residual w p q x ≠ residual w p q (rev x) :=
  gate_test (slice hg ha hb hc (by decide : (0:ℤ) ≤ 1)).2 hw hp hq hf

/-- Sharpness of the distinction. Plane zero with three unit inputs and
    target two has only the soft vote. Inputs 1,1,4 and target one have
    only the margin. Thus the activity sets do not contain each other. -/
theorem distinct_activity :
    score g0 delta 1 1 1 2 = 0 ∧ score g0 slope 1 1 1 1 = -510 ∧
    score g0 delta 1 1 4 1 = -59 ∧ score g0 slope 1 1 4 1 = 0 := by
  decide +kernel

end SignBridge.Spatial

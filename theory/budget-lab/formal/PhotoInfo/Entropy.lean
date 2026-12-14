import PhotoInfo.Update
import PhotoInfo.Scalar
noncomputable section
namespace PhotoInfo
open Real
variable {Ω : Type} [Fintype Ω]

/-- Sum over each Boolean string of length n once. -/
def words : ℕ → (List Bool → ℝ) → ℝ
  | 0, f => f []
  | n+1, f => words n (fun y => f (true :: y)) + words n (fun y => f (false :: y))

/-- Per-state likelihood. Observations are independent given the hidden state.
    Lists of unmatched lengths are assigned zero. -/
def kernel : List (Sensor Ω) → List Bool → Ω → ℝ
  | [], [], _ => 1
  | s::l, b::y, i => s.lik b i * kernel l y i
  | _, _, _ => 0

omit [Fintype Ω] in
lemma kernel_nonneg (l : List (Sensor Ω)) (y : List Bool) (i : Ω) : 0 ≤ kernel l y i := by
  induction l generalizing y with
  | nil => cases y <;> simp [kernel]
  | cons s l ih =>
    cases y with
    | nil => simp [kernel]
    | cons b y => exact mul_nonneg (s.likNN b i) (ih y)

/-- Probability of a particular output, averaged over the prior. -/
def prob (p : Law Ω) (l : List (Sensor Ω)) (y : List Bool) := p.E (kernel l y)

lemma prob_nonneg (p : Law Ω) (l : List (Sensor Ω)) (y : List Bool) : 0 ≤ prob p l y :=
  Finset.sum_nonneg fun i _ => mul_nonneg (p.nonneg i) (kernel_nonneg l y i)

lemma prob_nil (p : Law Ω) : prob p [] [] = 1 := p.const 1

lemma prob_cons (p : Law Ω) (s : Sensor Ω) (l : List (Sensor Ω)) (b : Bool) (y : List Bool) :
    prob p (s::l) (b::y) = p.E (s.lik b) * prob (p.after s b) l y :=
  (p.after_E s b (kernel l y)).symm

lemma words_scale (n : ℕ) (a : ℝ) (f : List Bool → ℝ) :
    words n (fun y => a * f y) = a * words n f := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih => simp only [words,ih,mul_add]

lemma words_mul_log (n : ℕ) (a : ℝ) (f : List Bool → ℝ) :
    words n (fun y => negMulLog (a * f y)) =
      negMulLog a * words n f + a * words n (fun y => negMulLog (f y)) := by
  induction n generalizing f with
  | zero => simp only [words,negMulLog_mul]; ring
  | succ n ih => simp only [words,ih]; ring

theorem prob_total (p : Law Ω) (l : List (Sensor Ω)) : words l.length (prob p l) = 1 := by
  induction l generalizing p with
  | nil => exact prob_nil p
  | cons s l ih =>
    simp only [List.length_cons, words,prob_cons,words_scale,ih,Law.plus_eq,Law.minus_eq]
    ring

/-- Shannon entropy in nats, with the zero-mass convention from mathlib. -/
def entropy (p : Law Ω) (l : List (Sensor Ω)) :=
  words l.length (fun y => negMulLog (prob p l y))

lemma entropy_cons (p : Law Ω) (s : Sensor Ω) (l : List (Sensor Ω)) :
    entropy p (s::l) = binEntropy (p.plus s) + p.plus s * entropy (p.after s true) l +
      (1-p.plus s)*entropy (p.after s false) l := by
  simp only [entropy, List.length_cons, words,prob_cons, words_mul_log,prob_total,
    Law.plus_eq,Law.minus_eq,binEntropy_eq_negMulLog_add_negMulLog_one_sub]
  ring

/-- Twice the divergence from independent fair signs. -/
def D (p : Law Ω) (l : List (Sensor Ω)) := 2 * (l.length * log 2 - entropy p l)

@[simp] theorem D_nil (p : Law Ω) : D p [] = 0 := by
  simp [D,entropy,words,prob_nil]

theorem D_cons (p : Law Ω) (s : Sensor Ω) (l : List (Sensor Ω)) :
    D p (s::l) = 2*psi (s.r*p.E s.x) +
      p.plus s * D (p.after s true) l + (1-p.plus s)*D (p.after s false) l := by
  simp only [D,entropy_cons,psi,Law.plus,List.length_cons,Nat.cast_add,Nat.cast_one]
  ring
end PhotoInfo

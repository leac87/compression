import Std

/- An exact length calculation for an eight-symbol KT arithmetic coder
   restricted to streams containing symbols 0 and 1. Integer half-open ranges.
   A 32-step fuel limit signals failure rather than silently truncating.
   A sample is the first 22 targets with reference 0, followed by 25 targets
   with reference 1. The two candidate packets either pool or split them. -/
namespace PacketAudit

structure Window where
  l : Nat
  h : Nat
  shifts : Nat
  failed : Bool

def rescale (w : Window) (offset : Nat) : Window :=
  ⟨2 * (w.l-offset), 2 * (w.h-offset), w.shifts+1, w.failed⟩

def norm : Nat → Window → Window
  | 0, w => { w with failed := true }
  | fuel+1, w =>
    if w.h ≤ 2147483648 then norm fuel (rescale w 0)
    else if 2147483648 ≤ w.l then norm fuel (rescale w 2147483648)
    else if 1073741824 ≤ w.l ∧ w.h ≤ 3221225472 then norm fuel (rescale w 1073741824)
    else w

def encode : List Bool → Nat → Nat → Window → Window
  | [], _, _, w => w
  | y::ys, a, b, w =>
    let total := 6+a+b
    let width := w.h-w.l
    let low := if y then a else 0
    let high := if y then a+b else a
    let l := w.l + width*low/total
    let h := w.l + width*high/total
    let next := norm 32 ⟨l,h,w.shifts,w.failed || decide (h ≤ l)⟩
    if y then encode ys a (b+2) next else encode ys (a+2) b next

def bits (s : List Bool) : Nat :=
  let w := encode s 1 1 ⟨0,4294967296,0,false⟩
  if w.failed then 0 else 2+w.shifts

def bytes (n : Nat) := (n+7)/8
def tail : List Bool := List.replicate 25 true
def left : List Bool :=
  [false,true,false,false,false,false,true] ++ List.replicate 15 false
def right : List Bool :=
  List.replicate 6 false ++ [true,true] ++ List.replicate 14 false
abbrev Sample := List Bool × List Bool
abbrev Hist := Nat × Nat × Nat × Nat
def counts (s : Sample) : Hist :=
  (s.1.count false, s.1.count true, s.2.count false, s.2.count true)
def A : Sample := (left,tail)
def B : Sample := (right,tail)
def good (s : Sample) : Prop :=
  bits (s.1 ++ s.2) ≠ 0 ∧ bits s.1 ≠ 0 ∧ bits s.2 ≠ 0
def price (s : Sample) (split : Bool) : Nat :=
  if split then 45 + bytes (bits s.1) + bytes (bits s.2)
  else 42 + bytes (bits (s.1 ++ s.2))

set_option maxRecDepth 12000
set_option maxHeartbeats 2000000
theorem equal_counts : counts A = counts B ∧ counts A = (20,2,0,25) := by decide +kernel
theorem first : bits (left ++ tail) = 64 ∧ bits left = 25 := by decide +kernel
theorem second : bits (right ++ tail) = 65 ∧ bits right = 24 := by decide +kernel
theorem last : bits tail = 15 := by decide +kernel

theorem reversal :
    good A ∧ good B ∧ price A false = 50 ∧ price A true = 51 ∧
    price B false = 51 ∧ price B true = 50 := by
  simp only [good, price, A, B, first.1, first.2, second.1, second.2, last]
  decide

/-- No histogram-only deterministic rule is optimal on every valid sample. -/
theorem no_selector (f : Hist → Bool) :
    ∃ s : Sample, good s ∧ counts s = (20,2,0,25) ∧
      ∃ other : Bool, price s other < price s (f (counts s)) := by
  obtain ⟨a,b,c,d,e,g⟩ := reversal
  cases h : f (counts A) with
  | false =>
    refine ⟨B,b,equal_counts.1.symm.trans equal_counts.2,true,?_⟩
    rw [←equal_counts.1,h,e,g]
    decide
  | true =>
    refine ⟨A,a,equal_counts.2,false,?_⟩
    rw [h,c,d]
    decide

#print axioms no_selector
end PacketAudit

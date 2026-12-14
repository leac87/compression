import PhotoInfo.Envelope
noncomputable section
namespace PhotoInfo
open Real
variable {Ω Ω' K : Type}

def rates (l : List (Sensor Ω)) := l.map Sensor.r
def binaryRows (l : List (Sensor Ω)) := ∀ s ∈ l, ∀ i, (s.x i)^2 = 1

def fair : Law Bool where
  w _ := 1/2
  nonneg _ := by norm_num
  total := by simp

def signBit (b : Bool) : ℝ := if b then 1 else -1

lemma fair_E (f : Bool → ℝ) : fair.E f = 1/2*f true + 1/2*f false := by
  simp [Law.E,fair,add_comm]

lemma center : fair.E signBit = 0 := by rw [fair_E];norm_num [signBit]

def tied (s : Sensor Ω) : Sensor Bool where
  x := signBit
  bound b := by cases b <;> norm_num [signBit]
  r := s.r
  hr := s.hr

def fixed (s : Sensor Ω) : Sensor Bool where
  x _ := 1
  bound b := by simp
  r := s.r
  hr := s.hr

def pattern (a b : List (Sensor Ω)) := a.map tied ++ b.map fixed

lemma pattern_rates (a b : List (Sensor Ω)) : rates (pattern a b) = rates (a++b) := by
  simp only [pattern,rates,List.map_append,List.map_map]
  rfl

lemma binary_pattern (a b : List (Sensor Ω)) : binaryRows (pattern a b) := by
  intro s hs i
  simp only [pattern,List.mem_append,List.mem_map] at hs
  rcases hs with ⟨t,_,rfl⟩|⟨t,_,rfl⟩ <;> cases i <;> norm_num [tied,fixed,signBit]

lemma plus_tied (p : Law Bool) (s : Sensor Ω) :
    p.plus (tied s) * (p.after (tied s) true).E signBit = (p.E signBit + s.r)/2 := by
  rw [← p.plus_eq, p.after_E]
  have h : (fun i => (tied s).lik true i*signBit i) =
      (fun i => 1/2*signBit i + s.r/2) := by
    funext i
    cases i <;> simp [Sensor.lik,tied,signBit] <;> ring
  rw [h,p.add,p.scale,p.const]
  ring

lemma J_fixed (p : Law Bool) (b : List (Sensor Ω)) : J p (b.map fixed) = 0 := by
  induction b generalizing p with
  | nil => simp
  | cons t b ih =>
    rw [List.map_cons,J_cons,ih,ih]
    simp [gain,fixed,Law.const]

/-- Verification of the operational meaning of repeatInfo, with arbitrary
    prior on one sign and any additional fixed coordinates. -/
theorem J_pattern (p : Law Bool) (a b : List (Sensor Ω)) :
    J p (pattern a b) = 2 * repeatInfo a (p.E signBit) := by
  induction a generalizing p with
  | nil => simpa [pattern,repeatInfo] using J_fixed p b
  | cons s a ih =>
    have hx : |p.E signBit| ≤ 1 := p.bounded (tied s).bound
    have ht : p.plus (tied s) = w s.r (p.E signBit) := rfl
    have hf : 1-p.plus (tied s) = w (-s.r) (p.E signBit) := by
      linarith only [ht,w_sum s.r (p.E signBit)]
    have he := same_mass (repeatInfo a) _ _ ((p.after (tied s) true).E signBit)
      (postMean s.r (p.E signBit)) ht ((plus_tied p s).trans (w_post s.hr hx).symm)
    have hneg := same_mass (repeatInfo a) _ _ ((p.after (tied s) false).E signBit)
      (postMean (-s.r) (p.E signBit)) hf (by
        rw [w_post (neg_ok s.hr) hx]
        linarith only [p.total_E (tied s) signBit,plus_tied p s])
    change J p (tied s :: pattern a b) = _
    rw [J_cons,ih,ih,repeatInfo,T]
    change 2*gain s.r (p.E signBit) + _ + _ = _
    linarith only [he,hneg]

lemma stats_append [Fintype Ω] (p : Law Ω) (l u : List (Sensor Ω)) :
    energy (l++u) = energy l + energy u ∧ capacity (l++u) = capacity l + capacity u ∧
    score p (l++u) = score p l + score p u := by
  induction l with
  | nil => simp [energy,capacity,score]
  | cons s l ih =>
    simp only [List.cons_append,energy,score,capacity,ih.1,ih.2.1,ih.2.2,add_assoc,and_self]

lemma score_pattern (a b : List (Sensor Ω)) : score fair (pattern a b) = energy b := by
  induction a with
  | nil =>
    simp only [pattern,List.map_nil,List.nil_append]
    induction b with
    | nil => rfl
    | cons t b ih => simp [score,fixed,energy,Law.const,ih]
  | cons s a ih =>
    change score fair (tied s :: pattern a b) = _
    rw [score,ih]
    simp [tied,center]

lemma stats_rates (l : List (Sensor Ω)) (u : List (Sensor Ω')) (h : rates l = rates u) :
    energy l = energy u ∧ capacity l = capacity u ∧ repeatInfo l = repeatInfo u := by
  induction l generalizing u with
  | nil =>
    cases u with
    | nil => exact ⟨rfl,rfl,by funext x;rfl⟩
    | cons t u => simp [rates] at h
  | cons s l ih =>
    cases u with
    | nil => simp [rates] at h
    | cons t u =>
      obtain ⟨he,hu⟩ := List.cons.inj h
      obtain ⟨a,b,c⟩ := ih u hu
      refine ⟨?_,?_,?_⟩
      · rw [energy,energy,he,a]
      · rw [capacity,capacity,he,b]
      · funext x;rw [repeatInfo,repeatInfo,he,c]

theorem pattern_gap [Fintype Ω] (p : Law Ω) (a b : List (Sensor Ω)) :
    remD fair (pattern a b) = capacity (a++b) - energy (a++b) + bonus a := by
  have t := J_pattern fair a b
  rw [J,center,(stats_rates _ _ (pattern_rates a b)).2.1] at t
  rw [remD,score_pattern,bonus,(stats_append p a b).1]
  linarith only [t]
end PhotoInfo

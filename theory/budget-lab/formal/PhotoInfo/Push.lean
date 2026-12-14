import PhotoInfo.Envelope
noncomputable section
namespace PhotoInfo
variable {Ω A K : Type}

open Classical in
def Law.push [Fintype Ω] [Fintype A] (p : Law Ω) (f : Ω → A) : Law A where
  w j := p.E fun i => if f i = j then 1 else 0
  nonneg j := Finset.sum_nonneg fun i _ => mul_nonneg (p.nonneg _) (by dsimp only; split <;> norm_num)
  total := by
    simp only [E]
    rw [Finset.sum_comm]
    simp [p.total]

theorem Law.push_E [Fintype Ω] [Fintype A] (p : Law Ω) (f : Ω → A) (g : A → ℝ) :
    (p.push f).E g = p.E (fun i => g (f i)) := by
  classical
  simp only [push,E,Finset.sum_mul]
  rw [Finset.sum_comm]
  simp

def pull (f : Ω → A) (s : Sensor A) : Sensor Ω where
  x i := s.x (f i)
  bound i := s.bound (f i)
  r := s.r
  hr := s.hr

def atLabel (k : K) (l : List (Sensor (K × Ω))) := l.map (pull (Prod.mk k))

lemma kernel_pull (f : Ω → A) (l : List (Sensor A)) (y : List Bool) (i : Ω) :
    kernel (l.map (pull f)) y i = kernel l y (f i) := by
  induction l generalizing y with
  | nil => cases y <;> rfl
  | cons s l ih =>
    cases y with
    | nil => rfl
    | cons b y =>
      rw [List.map_cons,kernel,kernel,ih]
      rfl

lemma prob_push [Fintype Ω] [Fintype A] (p : Law Ω) (f : Ω → A)
    (l : List (Sensor A)) (y : List Bool) :
    prob (p.push f) l y = prob p (l.map (pull f)) y := by
  simp only [prob,p.push_E,show kernel (l.map (pull f)) y = fun i => kernel l y (f i)
    from funext (kernel_pull f l y)]

lemma rem_push [Fintype Ω] [Fintype A] (p : Law Ω) (f : Ω → A) (l : List (Sensor A)) :
    remD (p.push f) l = remD p (l.map (pull f)) := by
  have h : score (p.push f) l = score p (l.map (pull f)) := by
    induction l with
    | nil => rfl
    | cons s l ih => rw [List.map_cons,score,score,ih,p.push_E];rfl
  simp only [remD,D,entropy,prob_push,List.length_map,h]

def negRow (s : Sensor Ω) : Sensor Ω :=
  ⟨fun i => -s.x i,fun i => neg_ok (s.bound i),s.r,s.hr⟩

lemma flip_lik (s : Sensor Ω) (b : Bool) : (negRow s).lik b = s.lik (!b) := by
  funext i
  cases b <;> simp [negRow,Sensor.lik] <;> ring

lemma neg_after [Fintype Ω] (p : Law Ω) (s : Sensor Ω) (b : Bool) :
    p.after (negRow s) b = p.after s (!b) := by
  unfold Law.after
  simp only [flip_lik]

theorem flip_stats [Fintype Ω] (p : Law Ω) (s : Sensor Ω) (l : List (Sensor Ω)) :
    D p (negRow s::l) = D p (s::l) ∧ score p (negRow s::l) = score p (s::l) := by
  have he : p.E (negRow s).x = -p.E s.x := by
    simpa [negRow] using p.scale (-1) s.x
  have hp : p.plus (negRow s) = 1 - p.plus s := by
    rw [Law.plus,he,Law.plus]
    change (1 + s.r * -p.E s.x)/2 = _
    ring
  have hr : (negRow s).r = s.r := rfl
  simp only [D_cons,score,hp,neg_after,he,Bool.not_true,Bool.not_false,hr,mul_neg,psi_neg,neg_sq]
  exact ⟨by ring,trivial⟩
end PhotoInfo

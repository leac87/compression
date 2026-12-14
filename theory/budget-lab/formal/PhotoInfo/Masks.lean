import PhotoInfo.Patterns
import PhotoInfo.Push

noncomputable section
namespace PhotoInfo
variable {Ω K : Type}

def flat : ℕ → List Bool → ℝ
  | 0,[] => 1
  | n+1,_::y => (1/2) * flat n y
  | _,_ => 0

def withBit [Fintype K] (q : Law K) : Law (Bool × K) :=
  fair.mix (fun b => q.push (Prod.mk b))

lemma withBit_E [Fintype K] (q : Law K) (f : Bool × K → ℝ) :
    (withBit q).E f = (1/2)*q.E (fun k => f (true,k)) + (1/2)*q.E (fun k => f (false,k)) := by
  simp only [withBit,Law.mix_E,Law.push_E,fair_E]

def headRow (s : Sensor Ω) : Sensor ((Bool × K) × Ω) where
  x j := if j.1.1 then s.x j.2 else -s.x j.2
  bound j := by split <;> simp [s.bound j.2]
  r := s.r
  hr := s.hr

def project (j : (Bool × K) × Ω) := (j.1.2, j.2)

def extendMask (s : Sensor Ω) (u : List (Sensor (K × Ω))) :=
  (headRow s :: u.map (pull project) : List (Sensor ((Bool × K) × Ω)))

lemma label_true (s : Sensor Ω) (u : List (Sensor (K × Ω))) (k : K) :
    atLabel (true,k) (extendMask s u) = s :: atLabel k u := by
  simp only [atLabel,extendMask,List.map_cons,List.map_map]
  rfl

lemma label_false (s : Sensor Ω) (u : List (Sensor (K × Ω))) (k : K) :
    atLabel (false,k) (extendMask s u) = negRow s :: atLabel k u := by
  simp only [atLabel,extendMask,List.map_cons,List.map_map]
  rfl

lemma kernel_step [Fintype K] (q : Law K) (s : Sensor Ω) (u : List (Sensor (K × Ω)))
    (i : Ω) (b : Bool) (y : List Bool) :
    (withBit q).E (fun k => kernel (extendMask s u) (b::y) (k,i)) =
      (1/2)*q.E (fun k => kernel u y (k,i)) := by
  rw [withBit_E]
  simp only [extendMask,kernel,kernel_pull]
  change 1/2*q.E (fun k => s.lik b i * kernel u y (k,i)) +
    1/2*q.E (fun k => (negRow s).lik b i * kernel u y (k,i)) = _
  rw [q.scale,q.scale,flip_lik]
  cases b <;> simp only [Sensor.lik,Bool.not_true,Bool.not_false,Bool.false_eq_true,↓reduceIte] <;> ring

variable [Fintype Ω] [Fintype K]

structure Masks (l : List (Sensor Ω)) (q : Law K) (u : List (Sensor (K × Ω))) : Prop where
  rows : binaryRows u
  same : rates u = rates l
  flatness : ∀ i y, q.E (fun k => kernel u y (k,i)) = flat u.length y
  preserve : ∀ (k : K) (p : Law Ω), D p (atLabel k u) = D p l ∧ score p (atLabel k u) = score p l

lemma masks_extend (s : Sensor Ω) (l : List (Sensor Ω)) (h : ∀ i, (s.x i)^2=1)
    (q : Law K) (u : List (Sensor (K × Ω))) (old : Masks l q u) :
    Masks (s::l) (withBit q) (extendMask s u) := by
  constructor
  · intro t ht i
    simp only [extendMask,List.mem_cons,List.mem_map] at ht
    rcases ht with rfl | ⟨z,hz,rfl⟩
    · dsimp only [headRow]
      split <;> simp [h]
    · exact old.rows z hz (project i)
  · change s.r :: rates (u.map (pull project)) = s.r :: rates l
    rw [← old.same]
    simp only [rates,List.map_map]
    rfl
  · intro i y
    cases y with
    | nil =>
      change (withBit q).E (fun _ => 0) = 0
      exact Law.const _ _
    | cons b y =>
      rw [kernel_step,old.flatness]
      simp only [extendMask,List.length_cons,List.length_map,flat]
  · rintro ⟨b,k⟩ p
    have step' : D p (s::atLabel k u) = D p (s::l) ∧
        score p (s::atLabel k u) = score p (s::l) := by
      rw [D_cons,D_cons p s l,score,score,
        (old.preserve k (p.after s true)).1,(old.preserve k (p.after s false)).1,
        (old.preserve k p).2]
      exact ⟨rfl,rfl⟩
    cases b with
    | true => rw [label_true];exact step'
    | false =>
      rw [label_false]
      exact ⟨(flip_stats p s _).1.trans step'.1,(flip_stats p s _).2.trans step'.2⟩

/-- A finite mask family exists for any list of sign-valued sensors. -/
theorem make_masks (l : List (Sensor Ω)) (h : binaryRows l) :
    ∃ (A : Type) (_ : Fintype A) (q : Law A) (u : List (Sensor (A × Ω))), Masks l q u := by
  induction l with
  | nil =>
    refine ⟨Bool,inferInstance,fair,[],?_⟩
    constructor
    · simp [binaryRows]
    · rfl
    · intro i y;cases y <;> simp [kernel,flat,Law.const]
    · intro k p; exact ⟨rfl,rfl⟩
  | cons s l ih =>
    obtain ⟨A,inst,q,u,m⟩ := ih (fun t ht => h t (List.mem_cons_of_mem _ ht))
    exact ⟨Bool × A,inferInstance,withBit q,extendMask s u,
      masks_extend s l (h s (List.mem_cons_self ..)) q u m⟩

end PhotoInfo

import PhotoInfo.Attain

noncomputable section
namespace PhotoInfo

variable {Ω K : Type}

def canonical (r : ℝ) : Sensor Bool where
  x _ := 1
  bound _ := by simp
  r := if |r| ≤ 1 then r else 0
  hr := by split <;> simp_all

lemma canonical_rates (l : List (Sensor Ω)) :
    rates ((rates l).map canonical) = rates l := by
  induction l with
  | nil => rfl
  | cons s l ih =>
    change (canonical s.r).r :: rates ((rates l).map canonical) = s.r :: rates l
    rw [ih]
    simp [canonical,s.hr]

/-- A finite set of subset scores. Taking prefixes of permutations includes
    every subset, with repetitions removed by conversion to a finite set. -/
def candidates (l : List (Sensor Bool)) : Finset ℝ :=
  ((l.permutations.flatMap List.inits).map bonus).toFinset

lemma candidate (l : List (Sensor Bool)) (x : ℝ) :
    x ∈ candidates l ↔ ∃ a b, (a++b).Perm l ∧ bonus a = x := by
  simp only [candidates,List.mem_toFinset,List.mem_map,List.mem_flatMap,List.mem_permutations,
    List.mem_inits,List.prefix_iff_exists_append_eq]
  constructor
  · rintro ⟨a,⟨t,h,b,rfl⟩,ha⟩;exact ⟨a,b,h,ha⟩
  · rintro ⟨a,b,h,ha⟩;exact ⟨a,⟨a++b,h,b,rfl⟩,ha⟩

lemma has_candidate (l : List (Sensor Bool)) : (candidates l).Nonempty :=
  ⟨bonus [], (candidate l _).2 ⟨[],l,List.Perm.refl _,rfl⟩⟩

def maxBonus (l : List (Sensor Bool)) := (candidates l).max' (has_candidate l)

lemma covers_max (l : List (Sensor Bool)) : Covers l (maxBonus l) := by
  intro a b h
  exact Finset.le_max' _ _ ((candidate l _).2 ⟨a,b,h,rfl⟩)

def optimum (l : List (Sensor Bool)) := capacity l - energy l + maxBonus l

/-- The input profile is specified only by a list of valid reliabilities.
    Sensor scores on the profile itself are ignored. -/
def answer (l : List (Sensor Ω)) := optimum ((rates l).map canonical)

lemma same_bonus (u : List (Sensor Ω)) : bonus (List.map canonical (rates u)) = bonus u := by
  obtain ⟨a,_,b⟩ := stats_rates _ _ (canonical_rates u)
  rw [bonus,bonus,a,b]

theorem upper_profile {A : Type} [Fintype A] [Fintype K] (l : List (Sensor Ω))
    (u : List (Sensor A)) (q : Law K) (p : K → Law A)
    (h : (rates u).Perm (rates l)) : |error q p u| ≤ answer l := by
  let t := (rates l).map canonical
  have hc : Covers u (maxBonus t) := by
    intro a b hp
    rw [← same_bonus]
    apply covers_max t _ ((rates b).map canonical)
    have ht := ((hp.map Sensor.r).trans h).map canonical
    simpa only [List.map_append,rates,t] using ht
  have he : (List.map canonical (rates u)).Perm t := h.map canonical
  obtain ⟨h1,h2,_,_⟩ := invariants fair he
  obtain ⟨h3,h4,_⟩ := stats_rates _ _ (canonical_rates u)
  have hu := fixed_noise_bound q p u _ hc
  rw [← h3,← h4,h1,h2] at hu
  exact hu

theorem realize_profile (l : List (Sensor Ω)) :
    ∃ (A : Type) (_ : Fintype A) (q : Law A) (u : List (Sensor (A × Bool))),
      (rates u).Perm (rates l) ∧ binaryRows u ∧
      error q (fun k => fair.push (Prod.mk k)) u = answer l := by
  let t := (rates l).map canonical
  have hm : maxBonus t ∈ candidates t := Finset.max'_mem _ _
  obtain ⟨a,b,hp,hb⟩ := (candidate t _).mp hm
  obtain ⟨A,inst,q,u,h1,h2,h3⟩ := attain fair a b
  refine ⟨A,inst,q,u,?_,h2,?_⟩
  · rw [h1,← canonical_rates l]
    exact hp.map Sensor.r
  · obtain ⟨he,hc,_,_⟩ := invariants fair hp
    rw [h3,hc,he,hb]
    rfl

/-- Sharp fixed-noise theorem. Every finite model with the prescribed
    profile satisfies the absolute bound. A finite binary model with the
    very same profile realizes the bound on the positive side. -/
theorem exact_fixed_noise (l : List (Sensor Ω)) :
    (∀ (A B : Type) [Fintype A] [Fintype B] (q : Law B) (p : B → Law A)
       (u : List (Sensor A)), (rates u).Perm (rates l) →
       |2*Real.log 2*bits q p u - explained q p u| ≤ answer l) ∧
    (∃ (K : Type) (_ : Fintype K) (q : Law K) (u : List (Sensor (K × Bool))),
      (rates u).Perm (rates l) ∧ binaryRows u ∧
      2*Real.log 2*bits q (fun k => fair.push (Prod.mk k)) u -
        explained q (fun k => fair.push (Prod.mk k)) u = answer l) := by
  constructor
  · intro A B i j q p u hp
    exact upper_profile l u q p hp
  · exact realize_profile l
end PhotoInfo

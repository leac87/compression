import PhotoInfo.Finite

/- Every observation is binary. The row mean can be any value in
   [-1,1], which includes hidden signs with independent flip noise. -/
noncomputable section
namespace PhotoInfo
open Finset
variable {Ω : Type} [Fintype Ω]

def Sensor.lik (s : Sensor Ω) (b : Bool) (i : Ω) : ℝ :=
  if b then (1+s.r*s.x i)/2 else 1-(1+s.r*s.x i)/2

theorem prod_bound {x y : ℝ} (hx : |x| ≤ 1) (hy : |y| ≤ 1) : |x*y| ≤ 1 := by
  rw [abs_mul]
  exact (mul_le_of_le_one_left (abs_nonneg _) hx).trans hy

omit [Fintype Ω] in
theorem Sensor.likNN (s : Sensor Ω) (b : Bool) (i : Ω) : 0 ≤ s.lik b i := by
  obtain ⟨h,k⟩ := abs_le.mp (prod_bound s.hr (s.bound i))
  cases b <;> simp only [lik, Bool.false_eq_true, ↓reduceIte] <;> linarith

def Law.after (p : Law Ω) (s : Sensor Ω) (b : Bool) : Law Ω :=
  p.post (s.lik b) (s.likNN b)

def Law.plus (p : Law Ω) (s : Sensor Ω) : ℝ := (1 + s.r * p.E s.x)/2

lemma Law.plus_range (p : Law Ω) (s : Sensor Ω) : 0 ≤ p.plus s ∧ p.plus s ≤ 1 := by
  obtain ⟨h,k⟩ := abs_le.mp (prod_bound s.hr (p.bounded s.bound))
  unfold plus
  constructor <;> linarith

lemma Law.plus_eq (p : Law Ω) (s : Sensor Ω) : p.E (s.lik true) = p.plus s := by
  have h : s.lik true = fun i => 1/2 + (s.r/2)*s.x i := by
    funext i
    simp [Sensor.lik]
    ring
  rw [h,p.add,p.const,p.scale,plus]
  ring

lemma Law.minus_eq (p : Law Ω) (s : Sensor Ω) : p.E (s.lik false) = 1-p.plus s := by
  change p.E (fun i => 1 - s.lik true i) = _
  rw [p.sub,p.const,p.plus_eq]

lemma Law.after_E (p : Law Ω) (s : Sensor Ω) (b : Bool) (g : Ω → ℝ) :
    p.E (s.lik b) * (p.after s b).E g = p.E (fun i => s.lik b i * g i) :=
  p.post_E _ _ _

lemma Law.total_E (p : Law Ω) (s : Sensor Ω) (g : Ω → ℝ) :
    p.plus s * (p.after s true).E g + (1-p.plus s)*(p.after s false).E g = p.E g := by
  rw [← p.minus_eq,← p.plus_eq,p.after_E,p.after_E,← p.add]
  congr 1
  funext i
  simp [Sensor.lik]
  ring

def Law.cov (p : Law Ω) (f g : Ω → ℝ) := p.E (fun i => f i*g i) - p.E f * p.E g

private lemma quad (p : Law Ω) (f g : Ω → ℝ)
    (hf : ∀ i, |f i| ≤ 1) (hg : ∀ i, |g i| ≤ 1) (a b : ℝ) :
    0 ≤ a^2*(1-(p.E f)^2) + b^2*(1-(p.E g)^2) - 2*a*b*p.cov f g := by
  let c := a*p.E f - b*p.E g
  have h : p.E (fun _ => 0) ≤ p.E (fun i =>
      (a^2+b^2+c^2) - (2*a*b)*(f i*g i) - (2*a*c)*f i + (2*b*c)*g i) := by
    apply p.mono
    intro i
    linarith only [sq_nonneg (a*f i-b*g i-c),
      mul_nonneg (sq_nonneg a) (sub_nonneg.mpr (sq_bound (hf i))),
      mul_nonneg (sq_nonneg b) (sub_nonneg.mpr (sq_bound (hg i)))]
  rw [p.const,p.add,p.sub,p.sub,p.const,p.scale,p.scale,p.scale] at h
  dsimp only [c] at h
  unfold Law.cov
  linarith only [h]

theorem Law.cov_le (p : Law Ω) (f g : Ω → ℝ)
    (hf : ∀ i, |f i| ≤ 1) (hg : ∀ i, |g i| ≤ 1) :
    (p.cov f g)^2 ≤ (1-(p.E f)^2)*(1-(p.E g)^2) := by
  have h : 0 ≤ 1-(p.E g)^2 := sub_nonneg.mpr (sq_bound (p.bounded hg))
  rcases h.eq_or_lt with he|hl
  · have hv := quad p f g hf hg (p.cov f g) 1
    rw [← he] at hv ⊢
    linarith only [hv,sq_nonneg ((p.cov f g)*p.E f)]
  · apply le_of_mul_le_mul_left _ hl
    linarith only [quad p f g hf hg (1-(p.E g)^2) (p.cov f g)]

lemma Law.delta (p : Law Ω) (s : Sensor Ω) (g : Ω → ℝ) :
    p.plus s * (1-p.plus s) * ((p.after s true).E g - (p.after s false).E g) =
      s.r * p.cov s.x g / 2 := by
  have hj : p.plus s * (p.after s true).E g =
      (p.E g + s.r*p.E (fun i => s.x i*g i))/2 := by
    rw [← p.plus_eq,p.after_E]
    have h : (fun i => s.lik true i * g i) = fun i => (1/2)*g i + (s.r/2)*(s.x i*g i) := by
      funext i
      simp [Sensor.lik]
      ring
    rw [h,p.add,p.scale,p.scale]
    ring
  calc
    _ = p.plus s * (p.after s true).E g - p.plus s * p.E g := by
      linear_combination -(p.plus s) * (p.total_E s g)
    _ = _ := by rw [hj,cov,plus]; ring

private lemma bound_aux (z a d r x c : ℝ)
    (hz : 0 ≤ z) (ha : 0 ≤ 1-a^2) (hr : 0 ≤ 1-r^2)
    (hx : 4*z = 1-r^2*x^2) (hxy : 2*z*d = r*c)
    (hc : c^2 ≤ (1-x^2)*(1-a^2)) :
    z*d^2 ≤ r^2*(1-a^2) := by
  rcases hz.eq_or_lt with he|hl
  · rw [← he,zero_mul]
    exact mul_nonneg (sq_nonneg _) ha
  · apply le_of_mul_le_mul_left _ (show 0 < 4*z by positivity)
    have h1 : (2*z*d)^2 ≤ r^2*((1-x^2)*(1-a^2)) := by
      rw [hxy,mul_pow]
      exact mul_le_mul_of_nonneg_left hc (sq_nonneg _)
    have h2 : 1-x^2 ≤ 4*z := by linarith only [hx,mul_nonneg hr (sq_nonneg x)]
    linarith only [h1,mul_le_mul_of_nonneg_left h2 (mul_nonneg (sq_nonneg r) ha)]

/-- Mean squared prediction after a binary observation. -/
theorem Law.update_sq (p : Law Ω) (s : Sensor Ω) (g : Ω → ℝ) (hg : ∀ i, |g i| ≤ 1) :
    let b := p.plus s
    let m := p.E g
    let v := b*((p.after s true).E g)^2 + (1-b)*((p.after s false).E g)^2
    m^2 ≤ v ∧ v ≤ m^2 + s.r^2*(1-m^2) := by
  dsimp only
  let z := p.plus s * (1-p.plus s)
  let d := (p.after s true).E g - (p.after s false).E g
  have hz : 0 ≤ z := mul_nonneg (p.plus_range s).1 (sub_nonneg.mpr (p.plus_range s).2)
  have he : p.plus s*((p.after s true).E g)^2 + (1-p.plus s)*((p.after s false).E g)^2 =
      (p.E g)^2 + z*d^2 := by
    rw [← p.total_E s g]
    unfold z d
    ring
  rw [he]
  refine ⟨le_add_of_nonneg_right (mul_nonneg hz (sq_nonneg _)),add_le_add_right ?_ _⟩
  exact bound_aux z (p.E g) d s.r (p.E s.x) (p.cov s.x g) hz
    (sub_nonneg.mpr (sq_bound (p.bounded hg))) (sub_nonneg.mpr (sq_bound s.hr))
    (by unfold z plus; ring) (by unfold d z; linarith only [p.delta s g])
    (p.cov_le _ _ s.bound hg)
end PhotoInfo

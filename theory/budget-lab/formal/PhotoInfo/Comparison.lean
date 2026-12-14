import PhotoInfo.Bayes

noncomputable section
namespace PhotoInfo
variable {Ω : Type} [Fintype Ω]

theorem perspective {f : ℝ → ℝ} (hf : Conc f) {x y z a b c : ℝ}
    (hx : |x| ≤ 1) (hy : |y| ≤ 1) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hc : a+b=c) (hz : a*x+b*y=c*z) : a*f x + b*f y ≤ c*f z := by
  have h : 0 ≤ c := hc ▸ add_nonneg ha hb
  rcases h.eq_or_lt with he|hl
  · have a0 : a = 0 := by linarith
    have b0 : b = 0 := by linarith
    simp [a0,b0,← he]
  have e : a/c+b/c=1 := by rw [← add_div,hc,div_self hl.ne']
  have v : a/c*x+b/c*y=z := by
    rw [div_mul_eq_mul_div,div_mul_eq_mul_div,← add_div,hz,mul_div_cancel_left₀ _ hl.ne']
  have hv := hf x y _ _ hx hy (div_nonneg ha hl.le) (div_nonneg hb hl.le) e
  rw [v,div_mul_eq_mul_div,div_mul_eq_mul_div,← add_div,div_le_iff₀ hl,mul_comm (f z)] at hv
  exact hv

lemma perspective_T {f : ℝ → ℝ} (hf : Conc f) {r x y a b : ℝ} (hr : |r| ≤ 1)
    (hx : |x| ≤ 1) (hy : |y| ≤ 1) (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a+b=1) :
    (a*w r x)*f (postMean r x)+(b*w r y)*f (postMean r y) ≤
      w r (a*x+b*y)*f (postMean r (a*x+b*y)) := by
  refine perspective hf (post_ok hr hx) (post_ok hr hy)
    (mul_nonneg ha (w_nn hr hx)) (mul_nonneg hb (w_nn hr hy)) ?_ ?_
  · unfold w
    linear_combination h/2
  · rw [mul_assoc,mul_assoc b,w_post hr hx,w_post hr hy,w_post hr (combo x y a b hx hy ha hb h)]
    linear_combination (r/2)*h

lemma conc_T {r : ℝ} {f : ℝ → ℝ} (hr : |r| ≤ 1) (hf : Conc f) : Conc (T r f) := by
  intro x y a b hx hy ha hb h
  unfold T
  linarith only [perspective_T hf hr hx hy ha hb h,perspective_T hf (neg_ok hr) hx hy ha hb h]

private lemma ratio {a b : ℝ} (h : |a| ≤ b) : ∃ u : ℝ, |u| ≤ 1 ∧ b*u=a := by
  rcases ((abs_nonneg _).trans h).eq_or_lt with he|hl
  · exact ⟨0,by norm_num,by rw [← he,zero_mul,abs_nonpos_iff.mp (h.trans_eq he.symm)]⟩
  exact ⟨a/b,by rw [abs_div,abs_of_pos hl];exact div_le_one_of_le₀ h hl.le,
    mul_div_cancel₀ _ hl.ne'⟩

private lemma factors (p : Law Ω) (s : Sensor Ω) (g : Ω → ℝ) (hg : ∀ i, |g i| ≤ 1) :
    ∃ A B : ℝ, |A| ≤ 1 ∧ |B| ≤ 1 ∧
      (1+p.E g)*A=p.E s.x+p.E (fun i => s.x i*g i) ∧
      (1-p.E g)*B=p.E s.x-p.E (fun i => s.x i*g i) := by
  have H (q : ℝ) (hq : |q| ≤ 1) :
      |p.E s.x + q*p.E (fun i => s.x i*g i)| ≤ 1+q*p.E g := by
    have hi (i : Ω) : |s.x i + q*(s.x i*g i)| ≤ 1+q*g i := by
      have hnon := (abs_le.mp (prod_bound hq (hg i))).1
      rw [show s.x i + q*(s.x i*g i)=s.x i*(1+q*g i) by ring,abs_mul,
          abs_of_nonneg (show 0 ≤ 1+q*g i by linarith)]
      exact mul_le_of_le_one_left (by linarith) (s.bound i)
    have hu := p.mono (g := fun i => s.x i + q*(s.x i*g i)) (h := fun i => 1+q*g i)
      fun i => (abs_le.mp (hi i)).2
    have hv := p.mono (g := fun i => (-1)*(1+q*g i)) (h := fun i => s.x i + q*(s.x i*g i))
      fun i => by simpa only [neg_one_mul] using (abs_le.mp (hi i)).1
    simp only [Law.add,Law.scale,Law.const] at hu hv
    rw [neg_one_mul] at hv
    exact abs_le.mpr ⟨hv,hu⟩
  have ht := H 1 (by norm_num)
  have hf := H (-1) (by norm_num)
  simp only [one_mul,neg_one_mul,← sub_eq_add_neg] at ht hf
  obtain ⟨u,hu,he⟩ := ratio ht
  obtain ⟨v,hv,hf'⟩ := ratio hf
  exact ⟨u,v,hu,hv,he,hf'⟩

private lemma coeff {A B r : ℝ} (ha : |A| ≤ 1) (hb : |B| ≤ 1) (hr : |r| ≤ 1) :
    0 ≤ (2+(1+r)*A-(1-r)*B)/4 ∧ (2+(1+r)*A-(1-r)*B)/4 ≤ 1 := by
  have h := combo A (-B) ((1+r)/2) ((1-r)/2) ha (neg_ok hb)
    (by linarith [(abs_le.mp hr).1]) (by linarith [(abs_le.mp hr).2]) (by ring)
  constructor <;> linarith only [(abs_le.mp h).1,(abs_le.mp h).2]

/-- An arbitrary binary history observation is no more informative about
    a bounded hidden score than a direct observation of that score. -/
theorem garbling (p : Law Ω) (s : Sensor Ω) (g : Ω → ℝ) (hg : ∀ i, |g i| ≤ 1)
    {f : ℝ → ℝ} (hf : Conc f) :
    T s.r f (p.E g) ≤ p.plus s*f ((p.after s true).E g) +
        (1-p.plus s)*f ((p.after s false).E g) := by
  obtain ⟨A,B,hA,hB,H,J⟩ := factors p s g hg
  let a := (2+(1+s.r)*A-(1-s.r)*B)/4
  let b := (2+(1+s.r)*B-(1-s.r)*A)/4
  have ha : 0 ≤ a ∧ a ≤ 1 := coeff hA hB s.hr
  have hb : 0 ≤ b ∧ b ≤ 1 := coeff hB hA s.hr
  have hx := p.bounded hg
  have u := w_nn s.hr hx
  have v := w_nn (neg_ok s.hr) hx
  have hmass : a*w s.r (p.E g)+b*w (-s.r) (p.E g) = p.plus s := by
    unfold a b w Law.plus
    linear_combination s.r/4 * H + s.r/4 * J
  have hmean : a*w s.r (p.E g)*postMean s.r (p.E g) +
      b*w (-s.r) (p.E g)*postMean (-s.r) (p.E g) = p.plus s * (p.after s true).E g := by
    rw [mul_assoc,mul_assoc b,w_post s.hr hx,w_post (neg_ok s.hr) hx,
      ← p.plus_eq,p.after_E]
    have h : (fun i => s.lik true i*g i) = fun i => (1/2)*g i + (s.r/2)*(s.x i*g i) := by
      funext i; simp [Sensor.lik]; ring
    rw [h,p.add,p.scale,p.scale]
    unfold a b
    linear_combination s.r/4 * H - s.r/4 * J
  have hmass' : (1-a)*w s.r (p.E g)+(1-b)*w (-s.r) (p.E g) = 1-p.plus s := by
    linarith only [hmass,w_sum s.r (p.E g)]
  have hmean' : (1-a)*w s.r (p.E g)*postMean s.r (p.E g) +
      (1-b)*w (-s.r) (p.E g)*postMean (-s.r) (p.E g) = (1-p.plus s) * (p.after s false).E g := by
    linarith only [hmean,w_center s.hr hx,p.total_E s g]
  have hm := perspective hf (post_ok s.hr hx) (post_ok (neg_ok s.hr) hx)
    (mul_nonneg ha.1 u) (mul_nonneg hb.1 v) hmass hmean
  have hn := perspective hf (post_ok s.hr hx) (post_ok (neg_ok s.hr) hx)
    (mul_nonneg (sub_nonneg.mpr ha.2) u) (mul_nonneg (sub_nonneg.mpr hb.2) v) hmass' hmean'
  unfold T
  linarith only [hm,hn]

end PhotoInfo

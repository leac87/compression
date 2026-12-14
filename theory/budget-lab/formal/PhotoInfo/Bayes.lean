import PhotoInfo.Contraction

noncomputable section
namespace PhotoInfo
open Real

def w (r x : ℝ) := (1+r*x)/2
def postMean (r x : ℝ) := (x+r)/(1+r*x)
def T (r : ℝ) (f : ℝ → ℝ) (x : ℝ) :=
  w r x * f (postMean r x) + w (-r) x * f (postMean (-r) x)
def gain (r x : ℝ) := psi r - psi (r*x)

lemma neg_ok {x : ℝ} (h : |x| ≤ 1) : |-x| ≤ 1 := by simpa using h

lemma w_nn {r x : ℝ} (hr : |r| ≤ 1) (hx : |x| ≤ 1) : 0 ≤ w r x := by
  unfold w
  linarith only [(abs_le.mp (prod_bound hr hx)).1]

lemma w_sum (r x : ℝ) : w r x + w (-r) x = 1 := by unfold w; ring
lemma post_aux {r x : ℝ} (hr : |r| ≤ 1) (hx : |x| ≤ 1) :
    |x+r| ≤ 1+r*x := by
  obtain ⟨h,k⟩ := abs_le.mp hr
  obtain ⟨u,v⟩ := abs_le.mp hx
  apply abs_le.mpr
  constructor <;> nlinarith

lemma post_ok {r x : ℝ} (hr : |r| ≤ 1) (hx : |x| ≤ 1) :
    |postMean r x| ≤ 1 := by
  have h := post_aux hr hx
  have ht := (abs_nonneg _).trans h
  rcases ht.eq_or_lt with he|hl
  · simp [postMean,← he]
  · rw [postMean,abs_div,abs_of_pos hl]
    exact div_le_one_of_le₀ h hl.le

lemma w_post {r x : ℝ} (hr : |r| ≤ 1) (hx : |x| ≤ 1) :
    w r x * postMean r x = (x+r)/2 := by
  have h := post_aux hr hx
  by_cases he : 1+r*x=0
  · have he' : x+r=0 := abs_nonpos_iff.mp (h.trans_eq he)
    simp [w,he,he']
  unfold w postMean
  field_simp

lemma w_center {r x : ℝ} (hr : |r| ≤ 1) (hx : |x| ≤ 1) :
    w r x * postMean r x + w (-r) x * postMean (-r) x = x := by
  rw [w_post hr hx,w_post (neg_ok hr) hx]
  ring

lemma same_mass (f : ℝ → ℝ) (a b x y : ℝ) (h : a = b) (hxy : a*x=b*y) :
    a*f x = b*f y := by
  subst b
  by_cases ha : a=0
  · simp [ha]
  rw [mul_left_cancel₀ ha hxy]

lemma joint {r s x : ℝ} (hr : |r| ≤ 1) (hs : |s| ≤ 1) (hx : |x| ≤ 1) :
    w r x * w s (postMean r x) = w s x * w r (postMean s x) := by
  have a := w_post hr hx
  have b := w_post hs hx
  unfold w at a b ⊢
  linear_combination (s/2)*a - (r/2)*b

lemma joint_pay {r s x : ℝ} (f : ℝ → ℝ) (hr : |r| ≤ 1) (hs : |s| ≤ 1) (hx : |x| ≤ 1) :
    w r x * w s (postMean r x) * f (postMean s (postMean r x)) =
      w s x * w r (postMean s x) * f (postMean r (postMean s x)) := by
  apply same_mass _ _ _ _ _ (joint hr hs hx)
  rw [mul_assoc,mul_assoc (w s x),w_post hs (post_ok hr hx),w_post hr (post_ok hs hx)]
  have a := w_post hr hx
  have b := w_post hs hx
  unfold w at a b ⊢
  linear_combination a/2 - b/2

lemma T_comm {r s x : ℝ} (f : ℝ → ℝ) (hr : |r| ≤ 1) (hs : |s| ≤ 1) (hx : |x| ≤ 1) :
    T r (T s f) x = T s (T r f) x := by
  simp only [T,mul_add,← mul_assoc]
  rw [joint_pay f hr hs hx,joint_pay f hr (neg_ok hs) hx,
    joint_pay f (neg_ok hr) hs hx,joint_pay f (neg_ok hr) (neg_ok hs) hx]
  ring

lemma hjoint (r x : ℝ) : negMulLog (w r x) + negMulLog (w (-r) x) =
    log 2 - psi (r*x) := by
  rw [psi,sub_sub_cancel,binEntropy_eq_negMulLog_add_negMulLog_one_sub,
    show w (-r) x = 1 - (1+r*x)/2 by unfold w;ring]
  rfl

private lemma hpair (r s x : ℝ) :
    negMulLog (w r x * w s (postMean r x)) + negMulLog (w r x * w (-s) (postMean r x)) =
      negMulLog (w r x) + w r x * (log 2 - psi (s*postMean r x)) := by
  rw [negMulLog_mul,negMulLog_mul,← hjoint s (postMean r x)]
  linear_combination negMulLog (w r x) * (w_sum s (postMean r x))

lemma hswap {r s x : ℝ} (hr : |r| ≤ 1) (hs : |s| ≤ 1) (hx : |x| ≤ 1) :
    T r (fun u => psi (s*u)) x - psi (s*x) =
      T s (fun u => psi (r*u)) x - psi (r*x) := by
  have h1 := hpair r s x
  have h2 := hpair (-r) s x
  rw [joint hr hs hx,joint hr (neg_ok hs) hx] at h1
  rw [joint (neg_ok hr) hs hx,joint (neg_ok hr) (neg_ok hs) hx] at h2
  unfold T
  have h3 : (w r x+w (-r) x)*log 2=log 2 := by rw [w_sum,one_mul]
  have h4 : (w s x+w (-s) x)*log 2=log 2 := by rw [w_sum,one_mul]
  linarith only [h1,h2,hpair s r x,hpair (-s) r x,hjoint r x,hjoint s x,h3,h4]

lemma T_gain {m r x : ℝ} (hm : |m| ≤ 1) (hr : |r| ≤ 1) (hx : |x| ≤ 1) :
    (1-m^2) * gain r x ≤ T m (gain r) x := by
  have h := penalty_jensen m _ _ _ _ hm (post_ok hr hx) (post_ok (neg_ok hr) hx)
    (w_nn hr hx) (w_nn (neg_ok hr) hx) (w_sum r x)
  rw [w_center hr hx] at h
  unfold penalty at h
  have a := hswap hr hm hx
  have b := hswap hr (show |(1:ℝ)| ≤ 1 by norm_num) hx
  simp only [T,one_mul] at a b
  have e : (w m x+w (-m) x)*psi r=psi r := by rw [w_sum,one_mul]
  have t : T 1 (fun u => psi (r*u)) x = psi r := by
    have ht (y : ℝ) : w 1 y * psi (r*postMean 1 y) = w 1 y * psi r := by
      by_cases hh : 1+y=0
      · simp [w,hh]
      · rw [postMean,one_mul,add_comm y,div_self hh,mul_one]
    have hu : w (-1) x * psi (r*postMean (-1) x) = w (-1) x * psi r := by
      have hd := ht (-x)
      rw [show postMean 1 (-x) = -postMean (-1) x by
            unfold postMean; rw [← neg_div];congr 1 <;> ring,
          mul_neg,psi_neg,show w 1 (-x)=w (-1) x by unfold w;ring] at hd
      exact hd
    rw [T,ht x,hu,← add_mul,w_sum,one_mul]
  unfold T at t
  unfold T gain
  linarith only [a,congrArg (fun z => m^2*z) b,h,t,congrArg (fun z => m^2*z) t,e]

end PhotoInfo

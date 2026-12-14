import PhotoInfo.Information
import Mathlib.Analysis.Convex.Mul
noncomputable section
namespace PhotoInfo
open Real Filter Topology

def penalty (m x : ℝ) := m^2 * psi x - psi (m*x)

def Conc (f : ℝ → ℝ) : Prop :=
  ∀ x y a b : ℝ, |x| ≤ 1 → |y| ≤ 1 → 0 ≤ a → 0 ≤ b → a+b = 1 →
    a*f x + b*f y ≤ f (a*x+b*y)

lemma conc_psi (r : ℝ) (hr : |r| ≤ 1) : Conc (fun x => psi r - psi (r*x)) := by
  intro x y a b hx hy ha hb h
  have mem (w : ℝ) (hw : |w| ≤ 1) : (1+r*w)/2 ∈ Set.Icc (0:ℝ) 1 := by
    obtain ⟨hp,hq⟩ := abs_le.mp (prod_bound hr hw)
    constructor <;> linarith
  have t := strictConcave_binEntropy.concaveOn.2 (mem x hx) (mem y hy) ha hb h
  simp only [smul_eq_mul] at t
  rw [show a*((1+r*x)/2)+b*((1+r*y)/2)=(1+r*(a*x+b*y))/2 by linear_combination h/2] at t
  dsimp only [psi]
  have e : (a+b)*binEntropy ((1+r)/2) = binEntropy ((1+r)/2) := by rw [h, one_mul]
  linarith only [t,e]

private def coef (m : ℝ) (n : ℕ) :=
  (m^2-(m^2)^(n+1))/((2*(n:ℝ)+1)*(2*n+2))

private theorem has_penalty (m x : ℝ) (hm : |m| ≤ 1) (hx : |x| < 1) :
    HasSum (fun n : ℕ => coef m n * x^(2*(n+1))) (penalty m x) := by
  have h : |m*x| < 1 := by
    rw [abs_mul]
    exact lt_of_le_of_lt (mul_le_of_le_one_left (abs_nonneg x) hm) hx
  refine (((psi_series x hx).mul_left (m^2)).sub (psi_series _ h)).congr_fun ?_
  intro n
  simp only [term,coef,pow_mul,mul_pow]
  ring

lemma combo (x y a b : ℝ) (hx : |x| ≤ 1) (hy : |y| ≤ 1) (ha : 0 ≤ a)
    (hb : 0 ≤ b) (h : a+b=1) : |a*x+b*y| ≤ 1 := by
  calc
    _ ≤ |a*x|+|b*y| := abs_add_le _ _
    _ ≤ 1 := by rw [abs_mul,abs_mul,abs_of_nonneg ha,abs_of_nonneg hb]; nlinarith

theorem penalty_jensen (m x y a b : ℝ) (hm : |m| ≤ 1)
    (hx : |x| ≤ 1) (hy : |y| ≤ 1) (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a+b=1) :
    penalty m (a*x+b*y) ≤ a*penalty m x + b*penalty m y := by
  let f := fun z t => penalty m (t*z)
  have hc (z : ℝ) : Continuous (f z) := by
    unfold f penalty
    have := psi_cont
    fun_prop
  have ht : Continuous (fun t => a*f x t+b*f y t) :=
    (continuous_const.mul (hc x)).add (continuous_const.mul (hc y))
  suffices hf : f (a*x+b*y) 1 ≤ a*f x 1 + b*f y 1 by simpa [f] using hf
  apply le_of_tendsto_of_tendsto ((hc _).continuousWithinAt (s := Set.Iio 1) (x := 1))
    (ht.continuousWithinAt (s := Set.Iio 1) (x := 1))
  filter_upwards [Ioo_mem_nhdsLT (show (0:ℝ)<1 by norm_num)] with t ht0
  have ht1 (z : ℝ) (hz : |z| ≤ 1) : |t*z| < 1 := by
    rw [abs_mul,abs_of_pos ht0.1]
    exact lt_of_le_of_lt (mul_le_of_le_one_right ht0.1.le hz) ht0.2
  refine hasSum_le ?_ (has_penalty _ _ hm (ht1 _ (combo _ _ _ _ hx hy ha hb h)))
    (((has_penalty _ _ hm (ht1 _ hx)).mul_left a).add
    ((has_penalty _ _ hm (ht1 _ hy)).mul_left b))
  intro n
  have hc0 : 0 ≤ coef m n := by
    have he : (m^2)^(n+1) ≤ m^2 := by
      simpa using pow_le_pow_of_le_one (sq_nonneg m) (sq_bound hm) (show 1 ≤ n+1 by omega)
    exact div_nonneg (sub_nonneg.mpr he) (by positivity)
  have he : Even (2*(n+1)) := ⟨n+1,by omega⟩
  have hi := (he.convexOn_pow (𝕜 := ℝ)).2 (Set.mem_univ (t*x)) (Set.mem_univ (t*y)) ha hb h
  simp only [smul_eq_mul] at hi
  rw [show t*(a*x+b*y)=a*(t*x)+b*(t*y) by ring]
  linarith only [mul_le_mul_of_nonneg_left hi hc0]
end PhotoInfo

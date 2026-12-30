import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

/-!
Two-channel quadrature coefficients use z = cosine + i sine.
The relative transfer is response divided by a nonzero reference.
-/
noncomputable section
namespace Separator

def transfer (k ω : ℝ) : ℂ :=
  ⟨k^2 / (k^2+ω^2), k*ω / (k^2+ω^2)⟩

def wedge (p y : ℂ) : ℝ := p.re*y.im-p.im*y.re

variable {p y h g f u v : ℂ} {ω k a b : ℝ}

theorem components (p y : ℂ) :
    (y/p).re = (p.re*y.re+p.im*y.im)/‖p‖^2 ∧
    (y/p).im = wedge p y / ‖p‖^2 := by
  rw [Complex.div_re, Complex.div_im, Complex.sq_norm]
  unfold wedge
  constructor <;> ring

/-- Twice the signed areal velocity of the centered two-channel curve. -/
theorem signed_density (p y : ℂ) (ω c s : ℝ) (unit : c^2+s^2=1) :
    (p.re*c+p.im*s)*(y.re*(-ω*s)+y.im*(ω*c)) -
    (y.re*c+y.im*s)*(p.re*(-ω*s)+p.im*(ω*c)) = ω*wedge p y := by
  unfold wedge
  linear_combination ω*(p.re*y.im-p.im*y.re)*unit

/-- Any common complex transfer with any harmonic amplitude and phase. -/
theorem common_filter (hf : f ≠ 0) (hu : u ≠ 0) (h : ℂ) :
    (f*(h*u))/(f*u) = h := by
  rw [div_eq_iff (mul_ne_zero hf hu)]
  ring

theorem area_cancels_phase (p h : ℂ) :
    wedge p (h*p) = ‖p‖^2*h.im := by
  unfold wedge
  rw [Complex.sq_norm, Complex.normSq_apply, Complex.mul_re, Complex.mul_im]
  ring

theorem channel_signs (hp : p ≠ 0) (hk : 0 < k) (hw : 0 < ω) :
    0 < wedge p (transfer k ω * p) ∧ wedge p p = 0 ∧ wedge p 0 = 0 ∧
    0 < ‖p‖ ∧ ‖(0:ℂ)‖ = 0 := by
  rw [area_cancels_phase]
  have hp' := norm_pos_iff.mpr hp
  refine ⟨mul_pos (sq_pos_of_pos hp') ?_, ?_, ?_, hp', norm_zero⟩
  · change 0 < k*ω/(k^2+ω^2)
    positivity
  · unfold wedge
    ring
  · simp [wedge]

/-- Unknown positive scalar gain does not change A's sine/cosine ratio. -/
theorem speed_ratio (hk : 0 < k) (ω gain : ℝ) (hg : 0 < gain) :
    (gain*(transfer k ω).im)/(gain*(transfer k ω).re) = ω/k := by
  change (gain*(k*ω/(k^2+ω^2)))/(gain*(k^2/(k^2+ω^2))) = ω/k
  have hd : 0 < k^2 + ω^2 := by positivity
  field_simp [hd.ne']

/-- If the control and response see distinct filters, their ratio multiplies h. -/
theorem mismatched (hf : f ≠ 0) (hu : u ≠ 0) (g h : ℂ) :
    (g*(h*u))/(f*u) = (g/f)*h := by
  field_simp

/-- Direct biology with an extra filter on the response is an exact alias. -/
theorem unmatched_alias (f u h : ℂ) :
    ((f*h)*(1*u), f*u) = (f*(h*u), f*u) := by
  simp [mul_assoc]

/-- A known common calibration passed through the same two unequal filters. -/
theorem calibration (hf : f ≠ 0) (hg : g ≠ 0) (hu : u ≠ 0) (hv : v ≠ 0) (h : ℂ) :
    ((g*(h*u))/(f*u)) / ((g*v)/(f*v)) = h := by
  field_simp

/-- Exchanging the filters across repeats provides a second exact cancellation. -/
theorem swap (hf : f ≠ 0) (hg : g ≠ 0) (hu : u ≠ 0) (hv : v ≠ 0) (h : ℂ) :
    ((g*(h*u))/(f*u)) * ((f*(h*v))/(g*v)) = h^2 := by
  field_simp

theorem swap_lag_positive (hk : 0 < k) (hw : 0 < ω) :
    0 < ((transfer k ω)^2).im := by
  rw [sq, Complex.mul_im]
  unfold transfer
  dsimp only
  positivity

theorem transfer_geometry (hk : 0 < k) (ω : ℝ) :
    ‖transfer k ω‖^2 = k^2 / (k^2+ω^2) ∧
    ‖transfer k ω - 1‖^2 = ω^2 / (k^2+ω^2) := by
  have hd : 0 < k^2+ω^2 := by positivity
  simp only [Complex.sq_norm, Complex.normSq_apply, Complex.sub_re, Complex.sub_im,
    Complex.one_re, Complex.one_im, transfer]
  constructor <;> field_simp [hd.ne']
  all_goals ring

theorem transfer_bounded (hk : 0 < k) (ω : ℝ) :
    ‖transfer k ω‖ ≤ 1 := by
  have h : ‖transfer k ω‖^2 ≤ 1 := by
    rw [(transfer_geometry hk ω).1]
    exact (div_le_iff₀ (by positivity)).mpr (by nlinarith [sq_nonneg ω])
  nlinarith

/-- The worst squared distance to B and C is maximized at ω² = a b
for an unknown speed in [a,b]. -/
def worstSquared (a b ω : ℝ) : ℝ :=
  min (a^2/(a^2+ω^2)) (ω^2/(b^2+ω^2))

theorem endpoints_worst (ha : 0 < a) (hak : a ≤ k) (hkb : k ≤ b) (hw : 0 < ω) :
    worstSquared a b ω ≤ min (‖transfer k ω‖^2) (‖transfer k ω - 1‖^2) := by
  have hk := ha.trans_le hak
  rw [(transfer_geometry hk ω).1, (transfer_geometry hk ω).2]
  unfold worstSquared
  apply min_le_min
  · rw [div_le_div_iff₀ (by positivity) (by positivity)]
    nlinarith only [mul_nonneg (show 0 ≤ k^2-a^2 by nlinarith) (sq_nonneg ω)]
  · rw [div_le_div_iff₀ (by positivity) (by positivity)]
    nlinarith only [mul_nonneg (show 0 ≤ b^2-k^2 by nlinarith) (sq_nonneg ω)]

theorem band_optimum (ha : 0 < a) (hb : 0 < b) (ω : ℝ) :
    worstSquared a b ω ≤ a/(a+b) := by
  unfold worstSquared
  rcases le_total (a*b) (ω^2) with h | h
  · apply min_le_of_left_le
    rw [div_le_div_iff₀ (by positivity) (by positivity)]
    nlinarith only [mul_le_mul_of_nonneg_left h ha.le]
  · apply min_le_of_right_le
    rw [div_le_div_iff₀ (by positivity) (by positivity)]
    nlinarith only [mul_le_mul_of_nonneg_left h hb.le]

theorem band_attained (ha : 0 < a) (hb : 0 < b) :
    worstSquared a b (Real.sqrt (a*b)) = a/(a+b) := by
  apply le_antisymm (band_optimum ha hb _)
  unfold worstSquared
  rw [Real.sq_sqrt (mul_pos ha hb).le]
  apply le_min
  · rw [div_le_div_iff₀ (by positivity) (by positivity)]
    exact le_of_eq (by ring)
  · rw [div_le_div_iff₀ (by positivity) (by positivity)]
    exact le_of_eq (by ring)



/-- Worst relative-vector error, conditional on nonzero reference amplitude.
α and β are coefficient-error bounds in units of true reference amplitude. -/
theorem noise_bound {α β : ℝ} {e d : ℂ}
    (hp : p ≠ 0) (ha : 0 ≤ α) (ha' : α < 1) (hb : 0 ≤ β)
    (he : ‖e‖ ≤ α*‖p‖) (hd : ‖d‖ ≤ β*‖p‖) (h : ℂ) :
    p + e ≠ 0 ∧
    ‖(h*p+d)/(p+e)-h‖ ≤ (β+‖h‖*α)/(1-α) := by
  have hp' := norm_pos_iff.mpr hp
  have den : (1-α)*‖p‖ ≤ ‖p+e‖ := by
    have hor := norm_sub_norm_le p (-e)
    rw [norm_neg, sub_neg_eq_add] at hor
    linarith
  have hpos := (mul_pos (sub_pos.mpr ha') hp').trans_le den
  have hne := norm_pos_iff.mp hpos
  refine ⟨hne, ?_⟩
  have e0 : (h*p+d)/(p+e)-h = (d-h*e)/(p+e) := by
    field_simp [hne]
    ring
  have top : ‖d-h*e‖ ≤ (β+‖h‖*α)*‖p‖ := by
    apply (norm_sub_le _ _).trans
    rw [norm_mul, add_mul, mul_assoc]
    exact add_le_add hd (mul_le_mul_of_nonneg_left he (norm_nonneg _))
  rw [e0, norm_div, div_le_div_iff₀ hpos (sub_pos.mpr ha')]
  apply (mul_le_mul_of_nonneg_right top (sub_pos.mpr ha').le).trans
  rw [mul_assoc, mul_comm ‖p‖]
  exact mul_le_mul_of_nonneg_left den (by positivity)

/-- The upper error bound can be attained even for a direct response. -/
theorem sharp_noise {α β : ℝ} (ha : α < 1) :
    ((1+β)/(1-α)-1) = (β+α)/(1-α) := by
  field_simp [(sub_pos.mpr ha).ne']
  ring

theorem closer {τ : ℝ} (e : ‖p-h‖ ≤ τ) (gap : 2*τ < ‖h-g‖) :
    ‖p-h‖ < ‖p-g‖ := by
  have tri := norm_sub_le (p-g) (p-h)
  rw [show p-g-(p-h) = h-g by ring] at tri
  linarith

theorem midpoint_tie (h g : ℂ) :
    ‖(h+g)/2-h‖ = ‖h-g‖/2 ∧ ‖(h+g)/2-g‖ = ‖h-g‖/2 := by
  rw [show (h+g)/2-h = (g-h)/2 by ring, show (h+g)/2-g = (h-g)/2 by ring,
      norm_div, norm_div, norm_sub_rev g h]
  simp

/-- Two possible response-to-reference transfer ratios m and n, both near 1,
cannot make A and C identical below this radius. -/
theorem mismatch_separation {δ : ℝ} {m n h : ℂ}
    (hm : ‖m-1‖ ≤ δ) (hn : ‖n-1‖ ≤ δ)
    (small : δ*(1+‖h‖) < ‖h-1‖) : m*h ≠ n := by
  intro e
  have tri := norm_sub_le (n-1) ((m-1)*h)
  rw [show n-1-(m-1)*h=h-1 by rw [← e]; ring, norm_mul] at tri
  linarith [mul_le_mul_of_nonneg_right hm (norm_nonneg h)]

/-- Conversely the two error disks touch at precisely that radius. -/
theorem mismatch_alias (hh : h ≠ 0) :
    ∃ m n : ℂ, m*h=n ∧ ‖m-1‖=‖h-1‖/(1+‖h‖) ∧ ‖n-1‖=‖h-1‖/(1+‖h‖) := by
  let c : ℂ := ↑(1+‖h‖ : ℝ)
  let n : ℂ := 1 + (h-1)/c
  have hc : ‖c‖ = 1+‖h‖ := by
    unfold c
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_pos (by positivity)]
  have hc' : c ≠ 0 := norm_pos_iff.mp (by rw [hc]; positivity)
  have he : c - 1 = (‖h‖ : ℂ) := by simp [c]
  refine ⟨n/h,n,div_mul_cancel₀ _ hh,?_,?_⟩
  · have e : n/h-1 = ((1-h)*(c-1)/c)/h := by
      unfold n
      field_simp [hh, hc']
      ring
    rw [e, norm_div, norm_div, norm_mul, norm_sub_rev 1 h, he,
      Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (norm_nonneg _), hc]
    have hp := norm_pos_iff.mpr hh
    field_simp
  · unfold n
    rw [add_sub_cancel_left, norm_div, hc]


/-- Exact error-in-both-channels feasibility. p and y are observed coefficients,
x is the unknown true reference. No division by the observed reference. -/
theorem compatible_iff (p y h : ℂ) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    (∃ x : ℂ, ‖x-p‖ ≤ a ∧ ‖y-h*x‖ ≤ b) ↔
      ‖y-h*p‖ ≤ b+‖h‖*a := by
  constructor
  · rintro ⟨x,hx,hy⟩
    have e : y-h*p = y-h*x + h*(x-p) := by ring
    rw [e]
    apply (norm_add_le _ _).trans
    rw [norm_mul]
    exact add_le_add hy (mul_le_mul_of_nonneg_left hx (norm_nonneg _))
  · intro bound
    by_cases hz : h = 0
    · refine ⟨p, by simpa using ha, ?_⟩
      simpa [hz] using bound
    let T := b+‖h‖*a
    by_cases ht : T = 0
    · refine ⟨p, by simpa using ha, ?_⟩
      exact bound.trans (ht.le.trans hb)
    have ht' : 0 < T := lt_of_le_of_ne (by unfold T; positivity) (Ne.symm ht)
    have hh := norm_pos_iff.mpr hz
    let t := ‖h‖*a/T
    have ht₀ : 0 ≤ t := by unfold t; positivity
    have he : 1-t=b/T := by
      unfold t
      rw [← div_self ht, ← sub_div]
      congr 1
      unfold T
      ring
    refine ⟨p + (t : ℂ)*(y-h*p)/h, ?_, ?_⟩
    · rw [add_sub_cancel_left, norm_div, norm_mul, Complex.norm_real,
        Real.norm_eq_abs, abs_of_nonneg ht₀]
      apply (div_le_iff₀ hh).mpr
      apply (mul_le_mul_of_nonneg_left bound ht₀).trans
      change t*T ≤ a*‖h‖
      unfold t
      rw [div_mul_cancel₀ _ ht, mul_comm]
    · have eq : y - h*(p+(t : ℂ)*(y-h*p)/h) = ((1-t : ℝ) : ℂ)*(y-h*p) := by
        rw [Complex.ofReal_sub, Complex.ofReal_one]
        field_simp
        ring
      rw [eq, norm_mul, Complex.norm_real, Real.norm_eq_abs, he, abs_of_nonneg (by positivity)]
      apply (mul_le_mul_of_nonneg_left bound (show 0 ≤ b/T by positivity)).trans
      change b/T*T ≤ b
      exact (div_mul_cancel₀ _ ht).le

theorem measured_radius {p y : ℂ} (hp : p ≠ 0) (h : ℂ) (bound : ℝ)
    (hr : ‖y-h*p‖ ≤ bound) : ‖y/p-h‖ ≤ bound/‖p‖ := by
  rw [show y/p-h=(y-h*p)/p by field_simp, norm_div]
  exact div_le_div_of_nonneg_right hr (norm_nonneg _)

end Separator

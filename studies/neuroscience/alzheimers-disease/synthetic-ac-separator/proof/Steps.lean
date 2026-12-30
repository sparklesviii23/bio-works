import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Analytic solutions and exact discrete diagnostics for a true effective-input step. -/
noncomputable section
namespace Separator
open Set MeasureTheory Real

variable {k d t r z w : ℝ}

/-- Response from initial state 1, with a constant post-switch target r. -/
def lag (k r t : ℝ) : ℝ := r + (1-r) * exp (-k*t)

theorem lag_solves (k r t : ℝ) :
    HasDerivAt (lag k r) (k * (r - lag k r t)) t := by
  have he : HasDerivAt (fun s : ℝ => exp (-k*s)) (exp (-k*t) * -k) t := by
    simpa using (((hasDerivAt_id' t).const_mul (-k)).exp)
  apply ((he.const_mul (1-r)).const_add r).congr_deriv
  unfold lag
  ring

theorem retained_solves (k t : ℝ) (hr : r ≤ 1) :
    HasDerivAt (fun _ : ℝ => (1 : ℝ)) (k * max (r-1) 0) t := by
  rw [max_eq_right (sub_nonpos.mpr hr), mul_zero]
  exact hasDerivAt_const _ _

theorem decay (hk : 0 < k) (ht : 0 < t) :
    0 < exp (-k*t) ∧ exp (-k*t) < 1 :=
  ⟨exp_pos _, exp_lt_one_iff.mpr (mul_neg_of_neg_of_pos (neg_neg_of_pos hk) ht)⟩

theorem stop_signs (hk : 0 < k) (hr : r < 1) (ht : 0 < t) :
    lag k r 0 = 1 ∧ r < lag k r t ∧ lag k r t < 1 ∧
    k * (r - lag k r t) < 0 ∧ 0 < k * (1 - lag k r t) := by
  obtain ⟨lo,hi⟩ := decay hk ht
  have p : r < lag k r t := lt_add_of_pos_right _ (mul_pos (sub_pos.mpr hr) lo)
  have q : lag k r t < 1 := by
    unfold lag
    nlinarith
  exact ⟨by simp [lag], p, q, mul_neg_of_pos_of_neg hk (sub_neg.mpr p),
    mul_pos hk (sub_pos.mpr q)⟩

def phi (k d : ℝ) : ℝ := (1 - exp (-k*d)) / (k*d)

theorem phi_range (hk : 0 < k) (hd : 0 < d) :
    0 < phi k d ∧ phi k d < 1 := by
  have h := mul_pos hk hd
  have hn : -k*d ≠ 0 := (mul_neg_of_neg_of_pos (neg_neg_of_pos hk) hd).ne
  refine ⟨div_pos (sub_pos.mpr (decay hk hd).2) h, (div_lt_iff₀ h).mpr ?_⟩
  linarith [Real.add_one_lt_exp hn]

/-- Averages are slopes of cumulative benefit over a full window. -/
theorem lag_window (hk : 0 < k) (hd : 0 < d) (s r : ℝ) :
    (∫ t in s..s+d, lag k r t) / d =
    r + (1-r)*exp (-k*s)*phi k d := by
  have hder : ∀ t ∈ uIcc s (s+d),
      HasDerivAt (fun t => r*t - (1-r)*exp (-k*t)/k) (lag k r t) t := by
    intro t _
    have he : HasDerivAt (fun t : ℝ => exp (-k*t)) (exp (-k*t) * -k) t := by
      simpa using (((hasDerivAt_id' t).const_mul (-k)).exp)
    apply (((hasDerivAt_id' t).const_mul r).fun_sub
      ((he.const_mul (1-r)).div_const k)).congr_deriv
    unfold lag
    field_simp
    ring
  have hcont : Continuous (lag k r) :=
    continuous_iff_continuousAt.mpr (fun t => (lag_solves k r t).continuousAt)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hder
    (hcont.intervalIntegrable s (s+d)), mul_add (-k), exp_add]
  unfold phi
  field_simp
  ring

/-- Two consecutive low windows strictly decay in A, even with partial input. -/
theorem successive_windows (hk : 0 < k) (hd : 0 < d) (hr : r < 1) :
    let a := (∫ t in (0 : ℝ)..0+d, lag k r t) / d
    let b := (∫ t in d..d+d, lag k r t) / d
    r < b ∧ b < a ∧ a < 1 := by
  dsimp only
  rw [lag_window hk hd, lag_window hk hd, mul_zero, exp_zero]
  obtain ⟨hz,hz'⟩ := decay hk hd
  obtain ⟨hp,hp'⟩ := phi_range hk hd
  have h := sub_pos.mpr hr
  constructor
  · exact lt_add_of_pos_right _ (mul_pos (mul_pos h hz) hp)
  constructor
  · exact add_lt_add_right (mul_lt_mul_of_pos_right (mul_lt_mul_of_pos_left hz' h) hp) _
  · nlinarith

/-- Signed area under a high-to-low-to-high input with instantaneous switches.
States move only at fixed input between switches. -/
def jumpArea (hi lo before after : ℝ) : ℝ :=
  -(before*(lo-hi) + after*(hi-lo))

theorem pause_area {hi lo : ℝ} (h : lo < hi)
    (hk : 0 < k) (hd : 0 < d) (hr : r < 1) :
    jumpArea hi lo 1 (lag k r d) = (hi-lo)*(1-r)*(1-exp (-k*d)) ∧
    0 < jumpArea hi lo 1 (lag k r d) := by
  have e : jumpArea hi lo 1 (lag k r d) = (hi-lo)*(1-r)*(1-exp (-k*d)) := by
    unfold jumpArea lag
    ring
  exact ⟨e, e ▸ mul_pos (mul_pos (sub_pos.mpr h) (sub_pos.mpr hr))
    (sub_pos.mpr (decay hk hd).2)⟩

theorem retained_area (hi lo c : ℝ) : jumpArea hi lo c c = 0 := by
  unfold jumpArea
  ring

/-- Both low and high plateaus have finite, strictly positive duration.
z and w denote their attenuation factors. -/
theorem periodic_square {hi lo H L : ℝ} (hu : lo < hi) (hx : L < H)
    (hz : 0 < z) (hz' : z < 1) (_hw : 0 < w) (hw' : w < 1) :
    let p := L + (H-L)*(1-w)/(1-z*w)
    let q := L + z*(p-L)
    H + w*(q-H) = p ∧
    jumpArea hi lo p q = (hi-lo)*(H-L)*(1-w)*(1-z)/(1-z*w) ∧
    0 < jumpArea hi lo p q := by
  dsimp only
  have hzw : 0 < 1-z*w := sub_pos.mpr (by nlinarith)
  constructor
  · linarith only [div_mul_cancel₀ ((H-L)*(1-w)) hzw.ne']
  have e : ∀ p : ℝ, jumpArea hi lo p (L + z*(p-L)) = (hi-lo)*(p-L)*(1-z) := by
    intro p
    unfold jumpArea
    ring
  rw [e, add_sub_cancel_left]
  constructor
  · ring
  · exact mul_pos (mul_pos (sub_pos.mpr hu) (div_pos (mul_pos
      (sub_pos.mpr hx) (sub_pos.mpr hw')) hzw)) (sub_pos.mpr hz')

/-- For a fixed pause, the area grows strictly with k for an ideal step. -/
theorem pause_monotone {k₁ k₂ : ℝ} (h : k₁ < k₂) (hd : 0 < d) (hr : r < 1) :
    lag k₂ r d < lag k₁ r d := by
  unfold lag
  exact add_lt_add_right (mul_lt_mul_of_pos_left
    (exp_lt_exp.mpr (mul_lt_mul_of_pos_right (neg_lt_neg h) hd)) (sub_pos.mpr hr)) _


/- Three consecutive low windows plus one previous window. -/
def contrast (x y z : ℝ) : ℝ := x - 2*y + z

theorem affine_cancels (a b x y z : ℝ) :
    contrast (x+a) (y+a+b) (z+a+2*b) = contrast x y z := by
  unfold contrast
  ring

theorem post_curvature (c m A z : ℝ) :
    contrast (c+A) (c+m+A*z) (c+2*m+A*z^2) = A*(1-z)^2 := by
  unfold contrast
  ring

theorem kink_signatures {gain : ℝ} (hgain : 0 < gain) (hr : r < 1)
    (hk : 0 < k) (hd : 0 < d) (c m : ℝ) :
    let a := gain*(1-r)*phi k d
    let q := exp (-k*d)
    let low := c+gain*r
    let high := c+gain
    0 < contrast (low+a) (low+m+a*q) (low+2*m+a*q^2) ∧
    contrast low (low+m) (low+2*m) = 0 ∧
    contrast high (high+m) (high+2*m) = 0 ∧
    contrast (high-m) low (low+m) = gain*(1-r) ∧
    0 < gain*(1-r) ∧ contrast (high-m) high (high+m) = 0 := by
  dsimp only
  constructor
  · rw [post_curvature]
    exact mul_pos (mul_pos (mul_pos hgain (sub_pos.mpr hr)) (phi_range hk hd).1)
      (sq_pos_of_ne_zero (sub_pos.mpr (decay hk hd).2).ne')
  unfold contrast
  refine ⟨?_, ?_, ?_, mul_pos hgain (sub_pos.mpr hr), ?_⟩ <;> ring

/-- Two adjacent curvatures on four low windows have exact ratio z. -/
theorem geometric_post (c m a z : ℝ) :
    contrast (c+m+a*z) (c+2*m+a*z^2) (c+3*m+a*z^3) =
      z * contrast (c+a) (c+m+a*z) (c+2*m+a*z^2) := by
  unfold contrast
  ring

/-- Contrast of three slopes is a scaled third difference of four scores. -/
theorem score_contrast (x y z w d : ℝ) :
    contrast ((y-x)/d) ((z-y)/d) ((w-z)/d) = (w-3*z+3*y-x)/d := by
  unfold contrast
  ring

theorem score_error {e₀ e₁ e₂ e₃ δ : ℝ} (hd : 0 < d)
    (h₀ : |e₀| ≤ δ) (h₁ : |e₁| ≤ δ) (h₂ : |e₂| ≤ δ) (h₃ : |e₃| ≤ δ) :
    |contrast ((e₁-e₀)/d) ((e₂-e₁)/d) ((e₃-e₂)/d)| ≤ 8*δ/d := by
  rw [score_contrast, abs_div, abs_of_pos hd]
  apply div_le_div_of_nonneg_right _ hd.le
  rw [abs_le]
  rw [abs_le] at h₀ h₁ h₂ h₃
  constructor <;> linarith

inductive Mechanism where
  | lagged
  | retained
  | direct
  deriving DecidableEq

def classify (bound post boundary : ℝ) : Mechanism :=
  if bound < post then .lagged
  else if bound < boundary then .direct
  else .retained

theorem robust_decoder {τ e f A C : ℝ} (he : |e| ≤ τ) (hf : |f| ≤ τ)
    (ha : 2*τ < A) (hc : 2*τ < C) (y : ℝ) :
    classify τ (A+e) y = .lagged ∧
    classify τ e (C+f) = .direct ∧
    classify τ e f = .retained := by
  rw [abs_le] at he hf
  have ha' : τ < A+e := by linarith
  have hc' : τ < C+f := by linarith
  simp [classify, ha', hc', not_lt.mpr he.2, not_lt.mpr hf.2]

/-- A time-dependent multiplier can produce nonzero signed area even if
the current response is algebraic. The input rises from 0 to 1 at s
and returns to 0 at t. Integrate along both jumps using the primitive. -/
theorem calendar_false_loop (hk : 0 < k) {s t : ℝ} (hst : s < t) :
    0 < -((1-exp (-k*s))/2 - (1-exp (-k*t))/2) := by
  have h := exp_lt_exp.mpr (mul_lt_mul_of_neg_left hst (neg_neg_of_pos hk))
  linarith


/-- The area of the polygon from sampled endpoints can be nonzero even
for x = u². Forward samples 0, 1/2, 1 and reverse samples 1, 0. -/
def chord (a b : ℝ) : ℝ := -(a^2+b^2)*(b-a)/2

theorem unequal_grid_false_loop :
    chord 0 (1/2) + chord (1/2) 1 + chord 1 0 = 1/8 := by
  unfold chord
  norm_num

/-- Uniform slope measurement error times the total variation of known input
bounds the error in a finite quadrature sum. -/
theorem quadrature_error {ι : Type} (s : Finset ι) (du err : ι → ℝ)
    (δ : ℝ) (he : ∀ i ∈ s, |err i| ≤ δ) :
    |∑ i ∈ s, err i * du i| ≤ δ * ∑ i ∈ s, |du i| := by
  rw [Finset.mul_sum]
  apply le_trans (Finset.abs_sum_le_sum_abs _ _)
  apply Finset.sum_le_sum
  intro i hi
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_right (he i hi) (abs_nonneg _)

end Separator

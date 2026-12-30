import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
Exposure versus local slope. Use ∫(u - u(a)) dx on an excursion returning
to u(a). A vertical closing edge has zero integral in these coordinates.
This orientation is positive for the first-order lag.
-/
noncomputable section
namespace Separator
open Set MeasureTheory Real

def area (u v : ℝ → ℝ) (a b : ℝ) : ℝ :=
  ∫ t in a..b, (u t - u a) * v t

def rate (k : ℝ) (u x : ℝ → ℝ) (t : ℝ) : ℝ := k * (u t - x t)

variable {a b k : ℝ} {u x v du : ℝ → ℝ}

theorem state_continuous (hx : ∀ t ∈ Icc a b, HasDerivAt x (v t) t) :
    ContinuousOn x (Icc a b) :=
  fun t ht => (hx t ht).continuousAt.continuousWithinAt

theorem rate_continuous (hu : ContinuousOn u (Icc a b))
    (hx : ∀ t ∈ Icc a b, HasDerivAt x (rate k u x t) t) :
    ContinuousOn (rate k u x) (Icc a b) :=
  (hu.sub (state_continuous hx)).const_mul k

/-- This identity does not require the terminal state to equal the initial state. -/
theorem area_balance (hab : a ≤ b) (hk : 0 < k)
    (hu : ContinuousOn u (Icc a b))
    (hx : ∀ t ∈ Icc a b, HasDerivAt x (rate k u x t) t) :
    area u (rate k u x) a b =
    (∫ t in a..b, (rate k u x t)^2) / k +
      ((x b - u a)^2 - (x a - u a)^2)/2 := by
  have hc := rate_continuous hu hx
  have hf : ContinuousOn (fun t => (u t - u a) * rate k u x t) (Icc a b) :=
    (hu.sub continuousOn_const).mul hc
  have hg : ContinuousOn (fun t => (rate k u x t)^2 / k) (Icc a b) :=
    (hc.pow 2).div_const k
  have hd : ∀ t ∈ uIcc a b,
      HasDerivAt (fun s => (x s - u a)^2 / 2)
        ((u t - u a) * rate k u x t - (rate k u x t)^2 / k) t := by
    rw [uIcc_of_le hab]
    intro t ht
    apply ((((hx t ht).sub_const (u a)).fun_pow 2).div_const 2).congr_deriv
    unfold rate
    field_simp
    ring
  have he := intervalIntegral.integral_eq_sub_of_hasDerivAt hd
    ((hf.sub hg).intervalIntegrable_of_Icc hab)
  rw [intervalIntegral.integral_sub (hf.intervalIntegrable_of_Icc hab)
    (hg.intervalIntegrable_of_Icc hab), intervalIntegral.integral_div] at he
  unfold area
  linarith

/-- On a closed-input path whose input is differentiable, ∫(u-u₀) dx = −∫x du. -/
theorem reverse_integral (hab : a ≤ b) (closed : u b = u a)
    (hu : ∀ t ∈ Icc a b, HasDerivAt u (du t) t)
    (hx : ∀ t ∈ Icc a b, HasDerivAt x (v t) t)
    (hdu : IntervalIntegrable du volume a b) (hv : IntervalIntegrable v volume a b) :
    area u v a b = -(∫ t in a..b, x t * du t) := by
  have cx := state_continuous hx
  have cu := state_continuous hu
  have h1 := hdu.continuousOn_mul (show ContinuousOn x (uIcc a b) by
    rwa [uIcc_of_le hab])
  have h2 := hv.continuousOn_mul (show ContinuousOn (fun t => u t - u a) (uIcc a b) by
    rw [uIcc_of_le hab]
    exact cu.sub continuousOn_const)
  have hd : ∀ t ∈ uIcc a b, HasDerivAt (fun s => (u s - u a) * x s)
      (x t * du t + (u t - u a) * v t) t := by
    rw [uIcc_of_le hab]
    intro t ht
    apply (((hu t ht).sub_const (u a)).fun_mul (hx t ht)).congr_deriv
    ring
  have he := intervalIntegral.integral_eq_sub_of_hasDerivAt hd (h1.add h2)
  rw [intervalIntegral.integral_add h1 h2, closed, sub_self, zero_mul] at he
  unfold area
  linarith

/-- A nonconstant target cannot be tracked by a stationary state. -/
theorem moving (hab : a < b) (hk : 0 < k)
    (hx : ∀ t ∈ Icc a b, HasDerivAt x (rate k u x t) t)
    (excursion : ∃ t ∈ Icc a b, u t ≠ u a) :
    ∃ t ∈ Icc a b, rate k u x t ≠ 0 := by
  by_contra hn
  have hz : ∀ t ∈ Icc a b, rate k u x t = 0 := by
    intro t ht
    by_contra h
    exact hn ⟨t, ht, h⟩
  have hu : ∀ t ∈ Icc a b, u t = x t :=
    fun t ht => sub_eq_zero.mp ((mul_eq_zero.mp (hz t ht)).resolve_left hk.ne')
  obtain ⟨t, ht, ht'⟩ := excursion
  have hd : ∀ s ∈ uIcc a t, HasDerivAt x (0 : ℝ) s := by
    rw [uIcc_of_le ht.1]
    intro s hs
    have hs' : s ∈ Icc a b := ⟨hs.1, hs.2.trans ht.2⟩
    exact (hx s hs').congr_deriv (hz s hs')
  have h := intervalIntegral.integral_eq_sub_of_hasDerivAt hd
    (continuous_const.intervalIntegrable a t)
  rw [intervalIntegral.integral_zero] at h
  exact ht' ((hu t ht).trans ((sub_eq_zero.mp h.symm).trans
    (hu a (left_mem_Icc.mpr hab.le)).symm))

theorem dissipation_pos (hab : a < b) (hk : 0 < k)
    (hu : ContinuousOn u (Icc a b))
    (hx : ∀ t ∈ Icc a b, HasDerivAt x (rate k u x t) t)
    (excursion : ∃ t ∈ Icc a b, u t ≠ u a) :
    0 < (∫ t in a..b, (rate k u x t)^2) / k := by
  obtain ⟨t, ht, hne⟩ := moving hab hk hx excursion
  apply div_pos _ hk
  apply intervalIntegral.integral_pos hab ((rate_continuous hu hx).pow 2)
  · exact fun s _ => sq_nonneg _
  · exact ⟨t, ht, sq_pos_of_ne_zero hne⟩

/-- Applies both to an equilibrium start and to a periodic orbit. -/
theorem lag_positive (hab : a < b) (hk : 0 < k)
    (hu : ContinuousOn u (Icc a b))
    (hx : ∀ t ∈ Icc a b, HasDerivAt x (rate k u x t) t)
    (excursion : ∃ t ∈ Icc a b, u t ≠ u a)
    (initial : x a = u a ∨ x b = x a) :
    0 < area u (rate k u x) a b := by
  rw [area_balance hab.le hk hu hx]
  have h := dissipation_pos hab hk hu hx excursion
  rcases initial with h0 | h0
  · rw [h0, sub_self]
    linarith [sq_nonneg (x b - u a)]
  · rw [h0]
    linarith

/-- A single-valued response integrates to its primitive's endpoint difference. -/
theorem memoryless_zero {f F : ℝ → ℝ}
    (hab : a ≤ b) (closed : u b = u a)
    (hu : ∀ t ∈ Icc a b, HasDerivAt u (du t) t)
    (hF : ∀ s, HasDerivAt F (f s) s)
    (hint : IntervalIntegrable (fun t => f (u t) * du t) volume a b) :
    -(∫ t in a..b, f (u t) * du t) = 0 := by
  have hd : ∀ t ∈ uIcc a b,
      HasDerivAt (F ∘ u) (f (u t) * du t) t := by
    rw [uIcc_of_le hab]
    exact fun t ht => (hF (u t)).comp t (hu t ht)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd hint]
  simp [closed]

theorem area_scale (u v : ℝ → ℝ) (a b g : ℝ) :
    area u (fun t => g * v t) a b = g * area u v a b := by
  unfold area
  rw [← intervalIntegral.integral_const_mul]
  apply intervalIntegral.integral_congr
  intro t _
  ring


/-- The inverse response supplies a convex storage function. -/
theorem inverse_storage {g F : ℝ → ℝ} (hg : Continuous g) (hm : Monotone g)
    (hF : ∀ t, HasDerivAt F (g t - g a) t) : F a ≤ F b := by
  have hc : Continuous (fun t => g t - g a) := hg.sub continuous_const
  have hd : ∀ t ∈ uIcc a b, HasDerivAt F (g t - g a) t := fun t _ => hF t
  have e := intervalIntegral.integral_eq_sub_of_hasDerivAt hd (hc.intervalIntegrable a b)
  rw [← sub_nonneg, ← e]
  rcases le_total a b with h | h
  · exact intervalIntegral.integral_nonneg h (fun _ ht => sub_nonneg.mpr (hm ht.1))
  · rw [intervalIntegral.integral_symm, ← intervalIntegral.integral_neg]
    exact intervalIntegral.integral_nonneg h (fun _ ht => neg_nonneg.mpr (sub_nonpos.mpr (hm ht.2)))

theorem inverse_sign {g : ℝ → ℝ} (hg : StrictMono g) (hk : 0 < k)
    {z w : ℝ} (hne : z ≠ w) : 0 < (g z - g w) * (k * (z - w)) := by
  rcases lt_or_gt_of_ne hne with h | h
  · exact mul_pos_of_neg_of_neg (sub_neg.mpr (hg h))
      (mul_neg_of_pos_of_neg hk (sub_neg.mpr h))
  · exact mul_pos (sub_pos.mpr (hg h)) (mul_pos hk (sub_pos.mpr h))

/-- The raw exposure axis also works for a strictly increasing transformation:
g is its inverse, u is the transformed input, and x' = k(u - x). -/
theorem inverse_area_positive {g F : ℝ → ℝ} (hg : Continuous g) (hm : StrictMono g)
    (hF : ∀ t, HasDerivAt F (g t - g (u a)) t)
    (hab : a < b) (hk : 0 < k) (hu : ContinuousOn u (Icc a b))
    (hx : ∀ t ∈ Icc a b, HasDerivAt x (rate k u x t) t)
    (excursion : ∃ t ∈ Icc a b, u t ≠ u a)
    (initial : x a = u a ∨ x b = x a) :
    0 < area (g ∘ u) (rate k u x) a b := by
  have cv := rate_continuous hu hx
  have cx := hg.comp_continuousOn (state_continuous hx)
  have hc : ContinuousOn (fun t => (g (u t) - g (x t)) * rate k u x t) (Icc a b) :=
    ((hg.comp_continuousOn hu).sub cx).mul cv
  have hs : ContinuousOn (fun t => (g (x t) - g (u a)) * rate k u x t) (Icc a b) :=
    (cx.sub continuousOn_const).mul cv
  have hd : ∀ t ∈ uIcc a b, HasDerivAt (F ∘ x)
      ((g (x t) - g (u a)) * rate k u x t) t := by
    rw [uIcc_of_le hab.le]
    exact fun t ht => (hF (x t)).comp t (hx t ht)
  have energy : 0 < ∫ t in a..b, (g (u t) - g (x t)) * rate k u x t := by
    apply intervalIntegral.integral_pos hab hc
    · intro t _
      by_cases h : u t = x t
      · simp [h]
      · exact (inverse_sign hm hk h).le
    · obtain ⟨t, ht, hne⟩ := moving hab hk hx excursion
      refine ⟨t, ht, inverse_sign hm hk ?_⟩
      intro h
      exact hne (by simp [rate, h])
  have storage : 0 ≤ ∫ t in a..b, (g (x t) - g (u a)) * rate k u x t := by
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd
      (hs.intervalIntegrable_of_Icc hab.le), sub_nonneg]
    change F (x a) ≤ F (x b)
    rcases initial with h0 | h0
    · rw [h0]
      exact inverse_storage hg hm.monotone hF
    · rw [h0]
  have h := add_pos_of_pos_of_nonneg energy storage
  rw [← intervalIntegral.integral_add (hc.intervalIntegrable_of_Icc hab.le)
    (hs.intervalIntegrable_of_Icc hab.le)] at h
  refine lt_of_lt_of_eq h ?_
  unfold area
  apply intervalIntegral.integral_congr
  intro t _
  simp only [Function.comp_apply]
  ring

/-- Positive mixtures of different speeds cannot cancel a common signed area. -/
theorem mixture_positive {ι : Type} (s : Finset ι) (w : ι → ℝ) (v : ι → ℝ → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (someWeight : ∃ i ∈ s, 0 < w i)
    (hv : ∀ i ∈ s, 0 < area u (v i) a b)
    (hi : ∀ i ∈ s, IntervalIntegrable (fun t => (u t - u a) * (w i * v i t)) volume a b) :
    0 < area u (fun t => ∑ i ∈ s, w i * v i t) a b := by
  have e : area u (fun t => ∑ i ∈ s, w i * v i t) a b =
      ∑ i ∈ s, w i * area u (v i) a b := by
    calc
      _ = ∫ t in a..b, ∑ i ∈ s, (u t - u a) * (w i * v i t) := by
        unfold area
        simp_rw [Finset.mul_sum]
      _ = _ := by
        rw [intervalIntegral.integral_finsetSum hi]
        exact Finset.sum_congr rfl (fun i _ => area_scale u (v i) a b (w i))
  rw [e]
  apply Finset.sum_pos'
  · exact fun i hi' => mul_nonneg (hw i hi') (hv i hi').le
  · obtain ⟨i, hi', wi⟩ := someWeight
    exact ⟨i, hi', mul_pos wi (hv i hi')⟩


/-- Identical input and identical first-order dynamics are indistinguishable.
One state can be biological and the other a measurement filter applied to C. -/
theorem observation_alias {y : ℝ → ℝ} (init : x a = y a)
    (hx : ∀ t ∈ Icc a b, HasDerivAt x (rate k u x t) t)
    (hy : ∀ t ∈ Icc a b, HasDerivAt y (rate k u y t) t) :
    ∀ t ∈ Icc a b, x t = y t := by
  intro t ht
  have hd : ∀ s ∈ uIcc a t, HasDerivAt
      (fun z => exp (k*z) * (x z - y z)) (0 : ℝ) s := by
    rw [uIcc_of_le ht.1]
    intro s hs
    have hs' : s ∈ Icc a b := ⟨hs.1, hs.2.trans ht.2⟩
    apply ((((hasDerivAt_id' s).const_mul k).exp).fun_mul
      ((hx s hs').fun_sub (hy s hs'))).congr_deriv
    unfold rate
    ring
  have h := intervalIntegral.integral_eq_sub_of_hasDerivAt hd
    (continuous_const.intervalIntegrable a t)
  rw [intervalIntegral.integral_zero, init, sub_self, mul_zero, sub_zero] at h
  exact sub_eq_zero.mp ((mul_eq_zero.mp h.symm).resolve_left (exp_pos _).ne')


/-- Integrating over a period can erase the entire difference between
the lagged slope x and the direct slope u while the signed area is positive. -/
theorem equal_totals_positive_area (hab : a < b) (hk : 0 < k)
    (hu : ContinuousOn u (Icc a b))
    (hx : ∀ t ∈ Icc a b, HasDerivAt x (rate k u x t) t)
    (excursion : ∃ t ∈ Icc a b, u t ≠ u a)
    (periodic : x b = x a) :
    (∫ t in a..b, x t) = (∫ t in a..b, u t) ∧
    0 < area u (rate k u x) a b := by
  refine ⟨?_, lag_positive hab hk hu hx excursion (Or.inr periodic)⟩
  have hd : ∀ t ∈ uIcc a b, HasDerivAt x (rate k u x t) t := by
    rwa [uIcc_of_le hab.le]
  have h := intervalIntegral.integral_eq_sub_of_hasDerivAt hd
    ((rate_continuous hu hx).intervalIntegrable_of_Icc hab.le)
  unfold rate at h
  rw [periodic, sub_self, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_sub (hu.intervalIntegrable_of_Icc hab.le)
    ((state_continuous hx).intervalIntegrable_of_Icc hab.le)] at h
  exact (sub_eq_zero.mp ((mul_eq_zero.mp h).resolve_left hk.ne')).symm

end Separator

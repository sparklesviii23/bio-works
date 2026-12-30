import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-! Early-gap versus return comparison. Time zero is the exposure restart. -/
noncomputable section
namespace Separator
open Set MeasureTheory Real

variable {k X E U t s d D : ℝ} {u x : ℝ → ℝ}

def upperState (k X U t : ℝ) : ℝ := U-(U-X)*exp (-(k*t))

/-- The ceiling is attained by keeping the input at its upper bound. -/
theorem upper_solution (k X U : ℝ) :
    upperState k X U 0 = X ∧
    ∀ t, HasDerivAt (upperState k X U) (k*(U-upperState k X U t)) t := by
  constructor
  · simp [upperState]
  intro t
  have he : HasDerivAt (fun z : ℝ => exp (-(k*z))) (exp (-(k*t)) * -k) t := by
    simpa using (((hasDerivAt_id' t).const_mul k).fun_neg.exp)
  apply ((he.const_mul (U-X)).const_sub U).congr_deriv
  unfold upperState
  ring

/-- An upper envelope on every instant of the return interval.
No lower bound or monotonicity on the post-restart input is needed. -/
theorem return_comparison (hk : 0 < k) (_ht : 0 ≤ t) (h0 : x 0 ≤ X)
    (hu : ContinuousOn u (Icc 0 t)) (hx : ContinuousOn x (Icc 0 t))
    (hode : ∀ r ∈ Ioo 0 t, HasDerivAt x (k*(u r-x r)) r)
    (cap : ∀ r ∈ Icc 0 t, u r ≤ U) :
    ∀ r ∈ Icc 0 t, x r ≤ upperState k X U r := by
  have ce : Continuous (fun z : ℝ => exp (k*z)) :=
    Real.continuous_exp.comp (continuous_const.mul continuous_id')
  have cs : ContinuousOn (fun z => exp (k*z)*(U-x z)) (Icc 0 t) :=
    ce.continuousOn.mul (continuousOn_const.sub hx)
  have ci : ContinuousOn (fun z => exp (k*z)*(k*(U-u z))) (Icc 0 t) :=
    ce.continuousOn.mul ((continuousOn_const.sub hu).const_mul k)
  intro r hr
  have sub : Icc 0 r ⊆ Icc 0 t := Icc_subset_Icc le_rfl hr.2
  have hd : ∀ z ∈ Ioo 0 r,
      HasDerivAt (fun a => exp (k*a)*(U-x a)) (exp (k*z)*(k*(U-u z))) z := by
    intro z hz
    have ode := hode z ⟨hz.1,hz.2.trans_le hr.2⟩
    apply ((((hasDerivAt_id' z).const_mul k).exp).fun_mul (ode.const_sub U)).congr_deriv
    ring
  have hn : 0 ≤ ∫ z in (0:ℝ)..r, exp (k*z)*(k*(U-u z)) :=
    intervalIntegral.integral_nonneg hr.1 (fun z hz =>
      mul_nonneg (Real.exp_pos _).le (mul_nonneg hk.le (sub_nonneg.mpr (cap z (sub hz)))))
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le hr.1 (cs.mono sub) hd
    ((ci.mono sub).intervalIntegrable_of_Icc hr.1), mul_zero, exp_zero, one_mul] at hn
  unfold upperState
  rw [exp_neg, ← div_eq_mul_inv, le_sub_comm, div_le_iff₀ (exp_pos _)]
  linarith

/-- The exact time criterion, including the reduction in remaining margin
caused by averaging. D is the initial gap or the window-adjusted gap. -/
theorem strict_time (hk : 0 < k) (hD : 0 < D) (hE : E < U) :
    U-D*exp (-(k*t)) < E ↔ t < log (D/(U-E))/k := by
  rw [exp_neg, ← div_eq_mul_inv, sub_lt_comm, lt_div_iff₀ hk, mul_comm t k,
    lt_log_iff_exp_lt (div_pos hD (sub_pos.mpr hE)), lt_div_iff₀ (exp_pos _),
    lt_div_iff₀ (sub_pos.mpr hE), mul_comm (U-E)]

/-- Return minus early-gap rate is negative for A, positive for C, zero for
saturated B. f is the direct sensor map in calibrated benefit units. -/
theorem return_signs {f : ℝ → ℝ} {low high A B : ℝ}
    (hk : 0 < k) (hX : X < E) (hE : E < U)
    (hA : A ≤ upperState k X U t)
    (soon : t < log ((U-X)/(U-E))/k)
    (hf : StrictMono f) (rise : low < high) :
    A-E < 0 ∧ 0 < f high-f low ∧ B-B = 0 := by
  have h := (strict_time hk (sub_pos.mpr (hX.trans hE)) hE).mpr soon
  exact ⟨sub_neg.mpr (hA.trans_lt h), sub_pos.mpr (hf rise), sub_self _⟩

def windowGap (k X U d : ℝ) : ℝ := (U-X)*(1-exp (-(k*d)))/(k*d)

/-- Exact mean of the largest attainable return path over [s,s+d]. -/
theorem mean_upper (hk : 0 < k) (hd : 0 < d) (s X U : ℝ) :
    (∫ t in s..s+d, upperState k X U t)/d =
      U-windowGap k X U d * exp (-(k*s)) := by
  have hder : ∀ z ∈ uIcc s (s+d),
      HasDerivAt (fun t => U*t+(U-X)*exp (-(k*t))/k) (upperState k X U z) z := by
    intro z _
    have he : HasDerivAt (fun t : ℝ => exp (-(k*t))) (exp (-(k*z)) * -k) z := by
      simpa using (((hasDerivAt_id' z).const_mul k).fun_neg.exp)
    apply (((hasDerivAt_id' z).const_mul U).fun_add
      ((he.const_mul (U-X)).div_const k)).congr_deriv
    unfold upperState
    field_simp
    ring
  have hc : Continuous (upperState k X U) := continuous_iff_continuousAt.mpr
    (fun z => ((upper_solution k X U).2 z).continuousAt)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hder
    (hc.intervalIntegrable s (s+d)), mul_add k, neg_add, exp_add]
  unfold windowGap
  field_simp
  ring

theorem return_mean (hk : 0 < k) (hd : 0 < d) (hX : X < E) (hE : E < U)
    (cx : ContinuousOn x (Icc s (s+d)))
    (bound : ∀ t ∈ Icc s (s+d), x t ≤ upperState k X U t)
    (soon : s < log (windowGap k X U d/(U-E))/k) :
    (∫ t in s..s+d, x t)/d < E := by
  have hsd : s ≤ s+d := by linarith
  have hc : Continuous (upperState k X U) := continuous_iff_continuousAt.mpr
    (fun z => ((upper_solution k X U).2 z).continuousAt)
  have h := intervalIntegral.integral_mono_on (μ := volume) hsd
    (cx.intervalIntegrable_of_Icc hsd) (hc.intervalIntegrable s (s+d)) bound
  apply lt_of_le_of_lt (div_le_div_of_nonneg_right h hd.le)
  rw [mean_upper hk hd]
  have hg : 0 < windowGap k X U d := div_pos
    (mul_pos (sub_pos.mpr (hX.trans hE))
      (sub_pos.mpr (exp_lt_one_iff.mpr (neg_neg_of_pos (mul_pos hk hd))))) (mul_pos hk hd)
  exact (strict_time hk hg hE).mpr soon

/-- A dead band makes the three predictions disjoint under bounded
differential errors. The error budget covers both readings together. -/
theorem bounded_pair {δ A C eA eB eC : ℝ}
    (ha : A < -(2*δ)) (hc : 2*δ < C)
    (ea : |eA| ≤ δ) (eb : |eB| ≤ δ) (ec : |eC| ≤ δ) :
    A+eA < -δ ∧ -δ ≤ eB ∧ eB ≤ δ ∧ δ < C+eC := by
  rw [abs_le] at ea eb ec
  exact ⟨by linarith, eb.1, eb.2, by linarith⟩

/-- Correct for carryover from the start of a first-order recording window. -/
def corrected (k t a b : ℝ) : ℝ :=
  (b - exp (-(k*t))*a)/(1-exp (-(k*t)))

theorem corrected_le (hk : 0 < k) (ht : 0 < t)
    (hu : ContinuousOn u (Icc 0 t)) (hx : ContinuousOn x (Icc 0 t))
    (hode : ∀ r ∈ Ioo 0 t, HasDerivAt x (k*(u r-x r)) r)
    (cap : ∀ r ∈ Icc 0 t, u r ≤ U) :
    corrected k t (x 0) (x t) ≤ U := by
  have h := return_comparison hk ht.le (le_refl (x 0)) hu hx hode cap t ⟨ht.le,le_rfl⟩
  have pos := sub_pos.mpr (exp_lt_one_iff.mpr (neg_neg_of_pos (mul_pos hk ht)))
  unfold upperState at h
  unfold corrected
  apply (div_le_iff₀ pos).mpr
  linarith

theorem corrected_ge (hk : 0 < k) (ht : 0 < t)
    (hu : ContinuousOn u (Icc 0 t)) (hx : ContinuousOn x (Icc 0 t))
    (hode : ∀ r ∈ Ioo 0 t, HasDerivAt x (k*(u r-x r)) r)
    (floorU : ∀ r ∈ Icc 0 t, U ≤ u r) :
    U ≤ corrected k t (x 0) (x t) := by
  have ode : ∀ r ∈ Ioo 0 t, HasDerivAt (fun z => -x z) (k*(-u r- -x r)) r := by
    intro r hr
    apply (hode r hr).fun_neg.congr_deriv
    ring
  have h := corrected_le (u:=fun z => -u z) (x:=fun z => -x z) (U:= -U)
    hk ht hu.neg hx.neg ode (fun r hr => neg_le_neg (floorU r hr))
  have neg : corrected k t (-x 0) (-x t) = -corrected k t (x 0) (x t) := by
    unfold corrected
    ring
  rw [neg] at h
  exact neg_le_neg_iff.mp h

/-- Monotonicity suffices. Window lengths, recording speeds, and initial
readings may differ between the two intervals. -/
theorem ordered_direct {f v y : ℝ → ℝ} {a b l c : ℝ}
    (hk : 0 < k) (hl : 0 < l) (ha : 0 < a) (hb : 0 < b)
    (hf : Monotone f) (early : ∀ r ∈ Icc 0 a, u r ≤ c)
    (late : ∀ r ∈ Icc 0 b, c ≤ v r)
    (hu : ContinuousOn (fun r => f (u r)) (Icc 0 a))
    (hv : ContinuousOn (fun r => f (v r)) (Icc 0 b))
    (hx : ContinuousOn x (Icc 0 a)) (hy : ContinuousOn y (Icc 0 b))
    (dx : ∀ r ∈ Ioo 0 a, HasDerivAt x (k*(f (u r)-x r)) r)
    (dy : ∀ r ∈ Ioo 0 b, HasDerivAt y (l*(f (v r)-y r)) r) :
    0 ≤ corrected l b (y 0) (y b) - corrected k a (x 0) (x a) := by
  have low := corrected_le hk ha hu hx dx (fun r hr => hf (early r hr))
  have high := corrected_ge hl hb hv hy dy (fun r hr => hf (late r hr))
  exact sub_nonneg.mpr (low.trans high)

theorem corrected_constant (hk : 0 < k) (ht : 0 < t) (b : ℝ) :
    corrected k t b b = b := by
  have pos := sub_pos.mpr (exp_lt_one_iff.mpr (neg_neg_of_pos (mul_pos hk ht)))
  unfold corrected
  apply (div_eq_iff pos.ne').mpr
  ring

/-- Two reported values with bounded relative errors certify true order. -/
theorem ordered_reports {p q m n e : ℝ} (he : 0 ≤ e) (h1 : e < 1)
    (hp : (1-e)*p ≤ m) (hq : n ≤ (1+e)*q)
    (compare : m*(1+e) ≤ n*(1-e)) : p ≤ q := by
  have one : 0 < 1+e := by linarith
  have two : 0 < 1-e := by linarith
  have left := mul_le_mul_of_nonneg_right hp one.le
  have right := mul_le_mul_of_nonneg_right hq two.le
  apply le_of_mul_le_mul_left _ (mul_pos one two)
  linarith only [left,compare,right]

/-- A one-step filter cannot leave the comparison cone when its
target stays below the bound. Apply successively, or reverse signs. -/
theorem piecewise_cap {p q z b a : ℝ}
    (hq : 0 ≤ q) (hq1 : q ≤ 1) (hz : z ≤ b)
    (start : X ≤ p*a + (1-p)*b) :
    q*X+(1-q)*z ≤ (q*p)*a + (1-q*p)*b := by
  have h := mul_le_mul_of_nonneg_left start hq
  have r := mul_le_mul_of_nonneg_left hz (sub_nonneg.mpr hq1)
  linarith only [h,r]

/-- An interval of admissible carryover factors gives a conservative
upper bound on the signed observed contrast. -/
theorem carryover_ceiling {a b z v l r c d : ℝ}
    (ha : l ≤ a) (hb : a ≤ r) (hc : c ≤ b) (hd : b ≤ d) :
    a*z+b*v ≤ max (l*z) (r*z) + max (c*v) (d*v) := by
  apply add_le_add
  · rcases le_total 0 z with h|h
    · exact (mul_le_mul_of_nonneg_right hb h).trans (le_max_right _ _)
    · exact (mul_le_mul_of_nonpos_right ha h).trans (le_max_left _ _)
  · rcases le_total 0 v with h|h
    · exact (mul_le_mul_of_nonneg_right hd h).trans (le_max_right _ _)
    · exact (mul_le_mul_of_nonpos_right hc h).trans (le_max_left _ _)

/-- The count of negative upper bounds under an ordered direct response
cannot exceed the number of negative measurement errors. -/
theorem negative_count {ι : Type} (s : Finset ι) (truth error bound : ι → ℝ)
    (h0 : ∀ i ∈ s, 0 ≤ truth i)
    (hu : ∀ i ∈ s, truth i + error i ≤ bound i) :
    (s.filter (fun i => bound i < 0)).card ≤
      (s.filter (fun i => error i < 0)).card := by
  apply Finset.card_le_card
  intro i hi
  obtain ⟨hs,hb⟩ := Finset.mem_filter.mp hi
  exact Finset.mem_filter.mpr ⟨hs, by linarith [h0 i hs, hu i hs]⟩

end Separator

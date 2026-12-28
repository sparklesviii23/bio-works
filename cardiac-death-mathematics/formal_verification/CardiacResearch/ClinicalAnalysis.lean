import CardiacResearch.Clinical
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Probability.Moments.Covariance

/-! Integrated burden, population least-squares slope, and two competing exponential exits. -/
namespace CardiacResearch.Clinical
noncomputable section
open MeasureTheory ProbabilityTheory Filter Set Topology

section Population
variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}

/-- A1. Integrate the conditional event kernel over any measurable LVEF set. -/
theorem integrated_majority {r : Ω → ℝ} {S : Set Ω} (hs : MeasurableSet S)
    (hi : Integrable r μ) (he : 0 < ∫ x, r x ∂μ) :
    (1 / 2 < (∫ x in S, r x ∂μ) / ∫ x, r x ∂μ) ↔
      (∫ x in Sᶜ, r x ∂μ) < ∫ x in S, r x ∂μ := by
  rw [lt_div_iff₀ he]
  have h := integral_add_compl hs hi
  constructor <;> intro hx <;> linarith

theorem finite_majority {I : Type*} [Fintype I] [DecidableEq I]
    (p r : I → ℝ) (s : Finset I) (he : 0 < ∑ i, p i * r i) :
    (1 / 2 < (∑ i ∈ s, p i * r i) / ∑ i, p i * r i) ↔
      (∑ i ∈ sᶜ, p i * r i) < ∑ i ∈ s, p i * r i := by
  rw [lt_div_iff₀ he]
  have h := Finset.sum_add_sum_compl s (fun i => p i * r i)
  constructor <;> intro hx <;> linarith

/-- Population slope with intercept. Positivity of predictor variance is required in use. -/
def slope (μ : Measure Ω) (X Y : Ω → ℝ) : ℝ := cov[X, Y; μ] / cov[X, X; μ]

/-- A4. Orthogonality to both regressor and outcome suffices. -/
theorem slope_error [IsProbabilityMeasure μ] {X E Y : Ω → ℝ} (hX : MemLp X 2 μ) (hE : MemLp E 2 μ)
    (hY : MemLp Y 2 μ) (hXE : cov[X, E; μ] = 0) (hEY : cov[E, Y; μ] = 0)
    (hx : 0 < cov[X, X; μ]) (he : 0 < cov[E, E; μ]) :
    slope μ (X + E) Y = (cov[X, X; μ] / (cov[X, X; μ] + cov[E, E; μ])) * slope μ X Y ∧
    (slope μ X Y ≠ 0 → |slope μ (X + E) Y| < |slope μ X Y|) := by
  have eq : slope μ (X + E) Y =
      (cov[X, X; μ] / (cov[X, X; μ] + cov[E, E; μ])) * slope μ X Y := by
    unfold slope
    rw [covariance_add_left hX hE hY, covariance_add_left hX hE (hX.add hE),
        covariance_add_right hX hX hE, covariance_add_right hE hX hE,
        covariance_comm E X, hXE, hEY, add_zero, add_zero, zero_add]
    field_simp
  refine ⟨eq, fun hn => ?_⟩
  have ha := measurement_error_attenuation hx he
  rw [eq, abs_mul, abs_of_pos ha.1]
  exact mul_lt_of_lt_one_left (abs_pos.mpr hn) ha.2

theorem slope_independent [IsProbabilityMeasure μ] {X E Y : Ω → ℝ} (hX : MemLp X 2 μ) (hE : MemLp E 2 μ)
    (hY : MemLp Y 2 μ) (hXE : IndepFun X E μ) (hEY : IndepFun E Y μ)
    (hx : 0 < cov[X, X; μ]) (he : 0 < cov[E, E; μ]) :
    slope μ X Y ≠ 0 → |slope μ (X + E) Y| < |slope μ X Y| :=
  (slope_error hX hE hY (hXE.covariance_eq_zero hX hE) (hEY.covariance_eq_zero hE hY) hx he).2

/-- Systematic rescaling: Y=X and recorded X is half its true value. -/
theorem differential_error {X : Ω → ℝ} (hx : 0 < cov[X, X; μ]) :
    slope μ X X = 1 ∧ slope μ ((1 / 2 : ℝ) • X) X = 2 := by
  unfold slope
  rw [covariance_smul_left, covariance_smul_left, covariance_smul_right]
  constructor <;> field_simp

end Population

/-- A6. Survival of the first of two independent exponential clocks. -/
def survival (a b t : ℝ) := Real.exp (-a*t) * Real.exp (-b*t)
def causeIncidence (a b t : ℝ) := ∫ x in (0 : ℝ)..t, a * survival a b x

theorem survival_eq (a b t : ℝ) : survival a b t = Real.exp (-(a+b)*t) := by
  unfold survival
  rw [← Real.exp_add]
  congr 1
  ring

theorem cif_finite {a b : ℝ} (h : 0 < a+b) (t : ℝ) :
    causeIncidence a b t = a/(a+b) * (1 - Real.exp (-(a+b)*t)) := by
  let F : ℝ → ℝ := fun x => (-a/(a+b)) * Real.exp (-(a+b)*x)
  have hd : ∀ x : ℝ, HasDerivAt F (a * survival a b x) x := by
    intro x
    rw [survival_eq]
    have hD := (((hasDerivAt_id' x).const_mul (-(a+b))).exp).const_mul (-a/(a+b))
    convert hD using 1
    all_goals first | rfl | field_simp
  have hc : Continuous (fun x => a * survival a b x) := by
    unfold survival
    fun_prop
  unfold causeIncidence
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (f := F) (fun x _ => hd x)
      (hc.intervalIntegrable 0 t)]
  simp only [F, mul_zero, Real.exp_zero]
  ring

theorem cif_infinite {a b : ℝ} (h : 0 < a+b) :
    Tendsto (causeIncidence a b) atTop (𝓝 (cifInf a b)) := by
  have h1 : Tendsto (fun t : ℝ => -(a+b)*t) atTop atBot :=
    (tendsto_const_mul_atBot_of_neg (neg_neg_of_pos h)).2 tendsto_id
  have h2 := Real.tendsto_exp_atBot.comp h1
  have h3 := (tendsto_const_nhds (x := a/(a+b))).mul
    ((tendsto_const_nhds (x := (1 : ℝ))).sub h2)
  simp only [sub_zero, mul_one, Function.comp_def] at h3
  rw [show causeIncidence a b = _ from funext (cif_finite h)]
  exact h3

theorem cif_total {a b : ℝ} (h : 0 < a+b) (t : ℝ) :
    causeIncidence a b t + causeIncidence b a t + survival a b t = 1 := by
  rw [cif_finite h, cif_finite (show 0 < b+a by linarith), add_comm b a, survival_eq]
  field_simp
  ring

theorem cif_reversal_finite :
    (1 : ℝ) < 2 ∧ causeIncidence 1 1 (1/10) < causeIncidence 2 8 (1/10) ∧
    causeIncidence 2 8 1 < causeIncidence 1 1 1 := by
  have hsmall : Real.exp (-1) < 1 / 2 := by
    rw [Real.exp_neg, inv_eq_one_div, div_lt_div_iff₀ (Real.exp_pos _) (by norm_num)]
    linarith [Real.add_one_lt_exp (show (1 : ℝ) ≠ 0 by norm_num)]
  have hbig : Real.exp (-2) ≤ 1 / 3 := by
    rw [Real.exp_neg, inv_eq_one_div, div_le_div_iff₀ (Real.exp_pos _) (by norm_num)]
    linarith [Real.add_one_le_exp 2]
  have h1 := Real.add_one_le_exp (-(1+1)*(1/10))
  rw [cif_finite (by norm_num : (0 : ℝ) < 1+1), cif_finite (by norm_num : (0 : ℝ) < 2+8),
      cif_finite (by norm_num : (0 : ℝ) < 2+8), cif_finite (by norm_num : (0 : ℝ) < 1+1)]
  rw [show (-(2+8)*(1/10) : ℝ) = -1 by norm_num, mul_one, mul_one,
      show (1+1 : ℝ) = 2 by norm_num] at *
  refine ⟨by norm_num, ?_, ?_⟩
  · linarith
  · norm_num at *
    linarith [Real.exp_pos (-10)]


/-- The state consists of two nonnegative cause masses and residual survival. -/
theorem cif_nonnegative {a b t : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (ht : 0 ≤ t)
    (h : 0 < a+b) : 0 ≤ causeIncidence a b t ∧ 0 < survival a b t := by
  rw [cif_finite h, survival_eq]
  have hu := Real.exp_le_one_iff.mpr (mul_nonpos_of_nonpos_of_nonneg
    (neg_nonpos.mpr (add_nonneg ha hb)) ht)
  exact ⟨mul_nonneg (div_nonneg ha h.le) (sub_nonneg.mpr hu), Real.exp_pos _⟩

/-- The two densities divided by survival are the stipulated cause-specific hazards. -/
theorem cause_hazards (a b t : ℝ) :
    (a * survival a b t) / survival a b t = a ∧
    (b * survival a b t) / survival a b t = b ∧
    HasDerivAt (survival a b) (-(a+b)*survival a b t) t := by
  have hp : survival a b t ≠ 0 := by rw [survival_eq]; exact (Real.exp_pos _).ne'
  refine ⟨mul_div_cancel_right₀ _ hp, mul_div_cancel_right₀ _ hp, ?_⟩
  rw [show survival a b = _ from funext (survival_eq a b)]
  have hh := ((hasDerivAt_id' t).const_mul (-(a+b))).exp
  convert hh using 1
  all_goals first | rfl | ring

theorem slope_sign {k β : ℝ} (hk : 0 < k) :
    (0 < k*β ↔ 0 < β) ∧ (k*β < 0 ↔ β < 0) ∧ (k*β = 0 ↔ β = 0) := by
  exact ⟨mul_pos_iff_of_pos_left hk, by rw [← mul_zero k, mul_lt_mul_iff_right₀ hk, mul_zero],
    by simp [mul_eq_zero, hk.ne']⟩

end
end CardiacResearch.Clinical

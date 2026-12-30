import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Linear scores under shared day errors and person-specific trends.
Indices below can describe any observed subset, including repeated dates. -/
noncomputable section
namespace Separator
open Finset

variable {ι J : Type} (s : Finset ι) (d : Finset J)

/-- A timing-matched pair discards an arbitrary common additive error. -/
theorem day_pair (y z b : ℝ) : (y+b)-(z+b)=y-z := by ring

/-- Zero total weight on each nuisance column removes any combination
of columns. This applies to joint date indicators and personal trends. -/
theorem simultaneous_balance (w y : ι → ℝ) (X : ι → J → ℝ) (b : J → ℝ)
    (h : ∀ j ∈ d, ∑ i ∈ s, w i * X i j = 0) :
    ∑ i ∈ s, w i * (y i + ∑ j ∈ d, X i j * b j) =
    ∑ i ∈ s, w i * y i := by
  simp_rw [mul_add,mul_sum,← mul_assoc]
  rw [sum_add_distrib, sum_comm (s:=s) (t:=d)]
  have zero : ∑ j ∈ d, ∑ i ∈ s, w i * X i j * b j = 0 := by
    apply sum_eq_zero
    intro j hj
    rw [← sum_mul,h j hj,zero_mul]
  rw [zero,add_zero]

/-- At each date the weighted mean is unchanged, with no bound or
distributional restriction on the sequence of shared additive errors. -/
theorem calendar_balance (w y : J → ι → ℝ) (b : J → ℝ)
    (h : ∀ j ∈ d, ∑ i ∈ s, w j i = 0) :
    ∑ j ∈ d, ∑ i ∈ s, w j i * (y j i+b j) =
    ∑ j ∈ d, ∑ i ∈ s, w j i * y j i := by
  apply sum_congr rfl
  intro j hj
  simp_rw [mul_add]
  rw [sum_add_distrib,← sum_mul,h j hj,zero_mul,add_zero]

/-- If the entire signal is common to the calendar day, removing every
day effect removes this signal too. -/
theorem synchronized_loss (w : J → ι → ℝ) (b : J → ℝ)
    (h : ∀ j ∈ d, ∑ i ∈ s, w j i = 0) :
    ∑ j ∈ d, ∑ i ∈ s, w j i * b j = 0 := by
  apply sum_eq_zero
  intro j hj
  rw [← sum_mul,h j hj,zero_mul]

/-- When the correction is orthogonal to feasible changes, the corrected
vector is nearest in Euclidean distance. -/
theorem nearest_weights (w q z : ι → ℝ)
    (h : ∑ i ∈ s, (w i-q i)*(q i-z i) = 0) :
    ∑ i ∈ s, (w i-q i)^2 ≤ ∑ i ∈ s, (w i-z i)^2 := by
  have point : ∀ i, (w i-z i)^2 = (w i-q i)^2 +
      2*((w i-q i)*(q i-z i))+(q i-z i)^2 := by intro i; ring
  simp_rw [point]
  rw [sum_add_distrib,sum_add_distrib,← mul_sum,h,mul_zero,add_zero]
  exact le_add_of_nonneg_right (sum_nonneg fun i _ => sq_nonneg (q i-z i))

theorem shared_error_cap (w b : ι → ℝ) {a : ℝ} (hb : ∀ i ∈ s, |b i| ≤ a) :
    |∑ i ∈ s, w i * b i| ≤ (∑ i ∈ s, |w i|)*a := by
  apply (abs_sum_le_sum_abs _ _).trans
  rw [sum_mul]
  apply sum_le_sum
  intro i hi
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left (hb i hi) (abs_nonneg _)

/-- The cap is attained by choosing a signed offset at every date. -/
theorem shared_error_attained (w : ι → ℝ) {a : ℝ} (ha : 0 ≤ a) :
    ∃ b : ι → ℝ, (∀ i ∈ s, |b i| ≤ a) ∧
        ∑ i ∈ s, w i * b i = (∑ i ∈ s, |w i|)*a := by
  refine ⟨fun i => if w i < 0 then -a else a, ?_, ?_⟩
  · intro i _
    by_cases h : w i < 0 <;> simp [h,abs_of_nonneg ha]
  · rw [sum_mul]
    apply sum_congr rfl
    intro i _
    by_cases h : w i < 0
    · simp [h,abs_of_neg h]
    · simp [h,abs_of_nonneg (le_of_not_gt h)]

end Separator

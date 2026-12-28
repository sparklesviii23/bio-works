import CardiacResearch.ClinicalAnalysis
namespace CardiacResearch.Clinical.BinaryError
open MeasureTheory ProbabilityTheory
open scoped ENNReal
noncomputable section
abbrev Ω := Bool × Bool
def μ : Measure Ω := (1/8 : ℝ≥0∞) •
  ((3 : ℝ≥0∞) • Measure.dirac (false,false) + Measure.dirac (false,true) +
   Measure.dirac (true,false) + (3 : ℝ≥0∞) • Measure.dirac (true,true))
def X (z : Ω) : ℝ := if z.1 then 1 else 0
def Y (z : Ω) : ℝ := if z.2 then 1 else 0
def err (z : Ω) : ℝ := Y z - (1/4 + X z/2)

theorem tabulate (f : Ω → ℝ) :
    (∫ z, f z ∂μ) = (3*f (false,false) + f (false,true) +
      f (true,false) + 3*f (true,true))/8 := by
  have h (z : Ω) : Integrable f ((3 : ℝ≥0∞) • Measure.dirac z) :=
    (integrable_dirac (by simp) : Integrable f (Measure.dirac z)).smul_measure (by norm_num)
  have d (z : Ω) : Integrable f (Measure.dirac z) := integrable_dirac (by simp)
  unfold μ
  rw [integral_smul_measure, integral_add_measure (((h _).add_measure (d _)).add_measure (d _)) (h _),
    integral_add_measure ((h _).add_measure (d _)) (d _), integral_add_measure (h _) (d _)]
  norm_num [integral_smul_measure, integral_dirac, ENNReal.toReal_div]
  ring

theorem differential_inflation :
    IsProbabilityMeasure μ ∧ (∀ z : Ω, 0 < μ {z}) ∧
    (∀ x : Bool, err (x,true) - err (x,false) = 1) ∧
    cov[X, err; μ] = 0 ∧ cov[err,Y; μ] = 3/16 ∧
    cov[X,X; μ] = 1/4 ∧ cov[X+err,X+err; μ] = 7/16 ∧
    slope μ X Y = 1/2 ∧ slope μ (X+err) Y = 5/7 ∧ slope μ X Y < slope μ (X+err) Y := by
  refine ⟨⟨?_⟩, ?_, ?_, ?_⟩
  · simp only [μ,Measure.smul_apply,Measure.add_apply, smul_eq_mul, measure_univ, mul_one]
    rw [show (3:ℝ≥0∞)+1+1+3 = 8 by norm_num, ENNReal.div_mul_cancel (by norm_num) (by norm_num)]
  · rintro ⟨x,y⟩
    cases x <;> cases y <;> norm_num [μ, Measure.smul_apply,Measure.add_apply,Measure.dirac_apply]
  · intro x
    simp [err,Y,X]
    ring
  · norm_num [slope,covariance,tabulate,X,Y,err]
end
end CardiacResearch.Clinical.BinaryError

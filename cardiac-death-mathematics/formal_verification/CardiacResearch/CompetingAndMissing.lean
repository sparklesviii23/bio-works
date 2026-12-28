import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-! Legacy algebraic lemmas. See the V2 formal verification matrix for their precise scope. -/

namespace CardiacResearch

/-- **Theorem A4 (Classical Measurement Error Attenuation):**
    If true predictor variance `vx > 0` and additive error variance `ve > 0`, the
    reliability ratio `vx / (vx + ve)` lies strictly in `(0, 1)`. -/
theorem measurement_error_attenuation {vx ve : ℝ} (hvx : 0 < vx) (hve : 0 < ve) :
    0 < vx / (vx + ve) ∧ vx / (vx + ve) < 1 := by
  have hden : 0 < vx + ve := by linarith
  constructor
  · exact div_pos hvx hden
  · rw [div_lt_one hden]; linarith

/-- **Theorem A5 (Enclosure for missing outcomes for Missing LVEF):**
    If `q ∈ [0, 1]` is measurement availability, `θ_obs ∈ [0, 1]` is the low-LVEF fraction
    among measured events, and `θ_miss ∈ [0, 1]` is the unobserved low-LVEF fraction among
    unmeasured events, then `θ_total := q * θ_obs + (1 - q) * θ_miss` satisfies
    `q * θ_obs ≤ θ_total ≤ q * θ_obs + (1 - q)`. -/
theorem manski_missing_data_bounds {q θ_obs θ_miss : ℝ}
    (hq1 : q ≤ 1) (hm0 : 0 ≤ θ_miss) (hm1 : θ_miss ≤ 1) :
    q * θ_obs ≤ q * θ_obs + (1 - q) * θ_miss ∧
    q * θ_obs + (1 - q) * θ_miss ≤ q * θ_obs + (1 - q) := by
  have h1q : 0 ≤ 1 - q := by linarith
  constructor
  · nlinarith
  · nlinarith

/-- **Theorem A5b (Monotone Selection Upper Bound):**
    If unmeasured events have low-LVEF prevalence at most the measured prevalence
    (`θ_miss ≤ θ_obs`), then `θ_total ≤ θ_obs`. -/
theorem monotone_selection_upper_bound {q θ_obs θ_miss : ℝ}
    (hq1 : q ≤ 1) (hmono : θ_miss ≤ θ_obs) :
    q * θ_obs + (1 - q) * θ_miss ≤ θ_obs := by
  have h1q : 0 ≤ 1 - q := by linarith
  nlinarith

/-- Infinite-horizon cause-1 cumulative incidence under constant hazards `(λ1, λ2)`. -/
noncomputable def cifInf (l1 l2 : ℝ) : ℝ := l1 / (l1 + l2)

/-- **Theorem A6 (Competing-Risk Ranking Reversal):**
    Patient A has strictly higher arrhythmic hazard (`2 > 1`) yet strictly lower
    arrhythmic cumulative incidence (`2/(2+8) = 1/5 < 1/2 = 1/(1+1)`) than Patient B. -/
theorem competing_risk_ranking_reversal :
    (1 : ℝ) < 2 ∧ cifInf 2 8 < cifInf 1 1 := by
  unfold cifInf
  norm_num

/-- **Theorem A7 (Prediction vs. Treatment Benefit Reversal):**
    Subgroup 1 has strictly higher untreated risk (`0.20 > 0.10`) yet strictly lower
    absolute risk reduction (`0.20 - 0.18 = 0.02 < 0.05 = 0.10 - 0.05`) than Subgroup 2. -/
theorem prediction_vs_benefit_reversal :
    (10 / 100 : ℝ) < (20 / 100 : ℝ) ∧
    ((20 / 100 : ℝ) - (18 / 100 : ℝ)) < ((10 / 100 : ℝ) - (5 / 100 : ℝ)) := by
  norm_num

end CardiacResearch

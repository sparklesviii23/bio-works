import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic

/-!
# Asymptomatic Amyloid Prevalence, Cognitive Reserve, and ARIA Tipping Bounds (AM2, AM3, AM6)

Proves:
- `AM2`: Under competing non-AD mortality rate `μ > 0` and preclinical amyloid-to-symptom lag
  `L > 0`, the probability that an amyloid-positive person dies cognitively normal despite
  100%-causal amyloid is `1 - exp(-μ L) ∈ (0, 1)`, strictly increasing in `μ` and `L`.
- `AM3`: Under cognitive reserve threshold `R > 0`, higher reserve `R₂ > R₁` strictly increases
  the asymptomatic preclinical window `L(R)` and the probability of dying cognitively normal.
- `AM6`: Exact Manski tipping-point threshold for ARIA-E differential unblinding / dropout bias:
  an observed CDR-SB benefit `Δ > 0` can be explained by ARIA-E bias bounded by `B ≥ 0`
  if and only if `B ≥ Δ / (p_T - p_C)`. Includes exact rational certificates for
  CLARITY AD (lecanemab) and TRAILBLAZER-ALZ 2 (donanemab).
-/

namespace AmyloidResearch

noncomputable section

/-- Probability an amyloid-positive individual dies cognitively normal before symptom onset
under competing mortality hazard `μ` and preclinical lag `L`. -/
def asympDeathProb (μ L : ℝ) : ℝ :=
  1 - Real.exp (-(μ * L))

/-- **Theorem AM2a:** For any `μ > 0` and `L > 0`, `asympDeathProb μ L ∈ (0, 1)`. -/
theorem am2_asymp_death_prob_bounds {μ L : ℝ} (hμ : 0 < μ) (hL : 0 < L) :
    0 < asympDeathProb μ L ∧ asympDeathProb μ L < 1 := by
  unfold asympDeathProb
  have hμL : 0 < μ * L := mul_pos hμ hL
  have hexp_pos : 0 < Real.exp (-(μ * L)) := Real.exp_pos _
  have hexp_lt1 : Real.exp (-(μ * L)) < 1 := by
    rw [Real.exp_lt_one_iff]
    linarith
  constructor <;> linarith

/-- **Theorem AM2b:** `asympDeathProb` is strictly increasing in both `μ` and `L`. -/
theorem am2_strictMono_in_lag {μ L1 L2 : ℝ} (hμ : 0 < μ) (hL : L1 < L2) :
    asympDeathProb μ L1 < asympDeathProb μ L2 := by
  unfold asympDeathProb
  have h1 : -(μ * L2) < -(μ * L1) := by nlinarith
  have h2 : Real.exp (-(μ * L2)) < Real.exp (-(μ * L1)) := Real.exp_lt_exp.mpr h1
  linarith

theorem am2_strictMono_in_mortality {μ1 μ2 L : ℝ} (hL : 0 < L) (hμ : μ1 < μ2) :
    asympDeathProb μ1 L < asympDeathProb μ2 L := by
  unfold asympDeathProb
  have h1 : -(μ2 * L) < -(μ1 * L) := by nlinarith
  have h2 : Real.exp (-(μ2 * L)) < Real.exp (-(μ1 * L)) := Real.exp_lt_exp.mpr h1
  linarith

/-- Preclinical lag time `L(R)` required for quadratic cognitive loss `(β α A / 2) t^2`
to cross cognitive reserve threshold `R > 0`. -/
def reserveLag (c R : ℝ) : ℝ :=
  Real.sqrt (2 * R / c)

/-- **Theorem AM3 (Cognitive-Reserve Threshold Extension):**
Higher cognitive reserve `R₂ > R₁ > 0` strictly lengthens the asymptomatic amyloid-positive
window and strictly increases the probability of dying cognitively normal. -/
theorem am3_cognitive_reserve_extends_lag {c μ R1 R2 : ℝ}
    (hc : 0 < c) (hμ : 0 < μ) (hR1 : 0 < R1) (hR : R1 < R2) :
    reserveLag c R1 < reserveLag c R2 ∧
    asympDeathProb μ (reserveLag c R1) < asympDeathProb μ (reserveLag c R2) := by
  have harg : 2 * R1 / c < 2 * R2 / c := by
    apply div_lt_div_of_pos_right _ hc
    linarith
  have hlag : reserveLag c R1 < reserveLag c R2 := by
    unfold reserveLag
    exact Real.sqrt_lt_sqrt (by positivity) harg
  exact ⟨hlag, am2_strictMono_in_lag hμ hlag⟩

/-- **Theorem AM6 (ARIA-E Functional-Unblinding / Differential-Dropout Tipping Point):**
Given treatment ARIA-E rate `pT`, placebo ARIA-E rate `pC < pT`, and observed CDR-SB
advantage `Δ > 0`, a maximum per-patient bias `B ≥ 0` among ARIA-E cases can erase the
entire observed benefit (`(pT - pC) * B ≥ Δ`) if and only if `B ≥ Δ / (pT - pC)`. -/
theorem am6_aria_tipping_iff {pT pC Δ B : ℝ} (hp : pC < pT) :
    (pT - pC) * B ≥ Δ ↔ B ≥ Δ / (pT - pC) := by
  have hpos : 0 < pT - pC := sub_pos.mpr hp
  constructor
  · intro h
    exact (div_le_iff₀ hpos).mpr (by linarith)
  · intro h
    have h1 := (div_le_iff₀ hpos).mp h
    linarith

/-- Exact rational certificate for CLARITY AD (lecanemab):
Δ = 0.45 CDR-SB, p_T = 12.6%, p_C = 1.7% ⇒ tipping point B* = 0.45 / 0.109 = 450/109 > 4.12. -/
theorem am6_clarity_ad_certificate :
    (45 / 100 : ℚ) / ((126 / 1000 : ℚ) - (17 / 1000 : ℚ)) = 450 / 109 ∧
    (412 / 100 : ℚ) < (450 / 109 : ℚ) := by
  norm_num

/-- Exact rational certificate for TRAILBLAZER-ALZ 2 combined (donanemab):
Δ = 0.70 CDR-SB, p_T = 24.0%, p_C = 2.1% ⇒ tipping point B* = 0.70 / 0.219 = 700/219 > 3.19. -/
theorem am6_trailblazer_combined_certificate :
    (70 / 100 : ℚ) / ((240 / 1000 : ℚ) - (21 / 1000 : ℚ)) = 700 / 219 ∧
    (319 / 100 : ℚ) < (700 / 219 : ℚ) := by
  norm_num

/-- Exact rational certificate for TRAILBLAZER-ALZ 2 low/medium tau (donanemab):
Δ = 0.67 CDR-SB, p_T = 24.0%, p_C = 2.1% ⇒ tipping point B* = 0.67 / 0.219 = 670/219 > 3.05. -/
theorem am6_trailblazer_lowmed_certificate :
    (67 / 100 : ℚ) / ((240 / 1000 : ℚ) - (21 / 1000 : ℚ)) = 670 / 219 ∧
    (305 / 100 : ℚ) < (670 / 219 : ℚ) := by
  norm_num

end
end AmyloidResearch

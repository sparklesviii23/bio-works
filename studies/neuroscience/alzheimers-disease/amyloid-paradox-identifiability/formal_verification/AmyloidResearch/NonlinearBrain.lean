import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Tactic

/-!
# Nonlinear Brain Dynamics: Direct Synaptotoxicity, Saturation, Network Relay, and Reserve Cliff
# (Theorems AM9–AM12)

Extends the straight-line two-stage cascade (`AM1–AM8`) to four nonlinear neurobiological mechanisms:
- `AM9`: Direct amyloid synaptotoxicity (`dY/dt = β T + γ A`, `γ > 0`) strictly breaks the
  parameter-free `AM1` slowing ceiling `δ τ / (2 D + τ)`, and any observation exceeding the
  ceiling mathematically forces `γ > 0`.
- `AM10`: Logistic carrying-capacity saturation (`dT/dt = (α A + λ T)(1 - T / K)`) guarantees
  boundedness at `T = K` and causes absolute amyloid-clearance benefit `α A (1 - T / K)` to
  collapse linearly to `0` as `T → K⁻`.
- `AM11`: A two-region anatomical network relay (`A → T₁ → T₂ → Y`, modeling Braak-stage spread)
  yields exact slowing `δ τ² / (3 D² + 3 D τ + τ²)`, which is strictly tighter than the
  1-compartment `AM1` ceiling `δ τ / (2 D + τ)` for all `D > 0, τ > 0, δ > 0`.
- `AM12`: Nonlinear Hill cognitive-reserve response `C(L) = C_max L² / (R² + L²)` has exact
  derivative `2 C_max R² L / (R² + L²)²`, zero slope at `L = 0` (silent compensation plateau),
  and strictly higher sensitivity near the reserve tipping point `L = R` than in either the
  preclinical floor (`L = R / 5`) or late saturation tail (`L = 5 R`).
-/

namespace AmyloidResearch

noncomputable section

/-- **AM9:** Relative clinical slowing under direct amyloid synaptotoxicity `γ ≥ 0`
in the linear-accumulation cascade (`dT/dt = α A`, `dY/dt = β T + γ A`). -/
def rcsDirect (β α γ D δ τ : ℝ) : ℝ :=
  δ * (β * α * τ ^ 2 / 2 + γ * τ) / (β * α * (D * τ + τ ^ 2 / 2) + γ * τ)

/-- **Theorem AM9a:** Any strictly positive direct amyloid synaptotoxicity `γ > 0`
strictly beats the parameter-free `AM1` slowing ceiling `δ τ / (2 D + τ)`. -/
theorem am9_direct_toxicity_beats_am1 {β α γ D δ τ : ℝ}
    (hβ : 0 < β) (hα : 0 < α) (hγ : 0 < γ) (hD : 0 < D) (hδ : 0 < δ) (hτ : 0 < τ) :
    δ * τ / (2 * D + τ) < rcsDirect β α γ D δ τ := by
  unfold rcsDirect
  have hden1 : 0 < 2 * D + τ := by linarith
  have hden2 : 0 < β * α * (D * τ + τ ^ 2 / 2) + γ * τ := by positivity
  rw [div_lt_div_iff₀ hden1 hden2]
  have hextra : 0 < 2 * D * δ * γ * τ := by positivity
  nlinarith

/-- **Theorem AM9b (Converse):** If `γ ≥ 0` and observed slowing strictly exceeds the `AM1`
ceiling `δ τ / (2 D + τ)`, then direct amyloid synaptotoxicity must be strictly positive (`γ > 0`). -/
theorem am9_ceiling_violation_forces_direct_toxicity {β α γ D δ τ : ℝ}
    (hβ : 0 < β) (hα : 0 < α) (hγ0 : 0 ≤ γ) (hD : 0 < D) (hτ : 0 < τ)
    (hbeat : δ * τ / (2 * D + τ) < rcsDirect β α γ D δ τ) :
    0 < γ := by
  by_contra hle
  have hγeq : γ = 0 := le_antisymm (not_lt.mp hle) hγ0
  subst hγeq
  unfold rcsDirect at hbeat
  have hden1 : 0 < 2 * D + τ := by linarith
  have hden2 : 0 < β * α * (D * τ + τ ^ 2 / 2) + 0 * τ := by positivity
  rw [div_lt_div_iff₀ hden1 hden2] at hbeat
  linarith

/-- **AM10:** Logistic carrying-capacity tau growth rate `(α A + λ T)(1 - T / K)`. -/
def tauRateLogistic (α A lam K T : ℝ) : ℝ :=
  (α * A + lam * T) * (1 - T / K)

/-- **Theorem AM10a:** Carrying capacity `T = K` is an exact equilibrium (no unbounded blow-up). -/
theorem am10_equilibrium_at_capacity {α A lam K : ℝ} (hK : K ≠ 0) :
    tauRateLogistic α A lam K K = 0 := by
  unfold tauRateLogistic
  rw [div_self hK, sub_self, mul_zero]

/-- **Theorem AM10b:** Instantaneous absolute tau-rate reduction from clearing `A ↦ 0`
is `α A (1 - T / K)`, strictly decreasing in `T` and vanishing at saturation `T = K`. -/
theorem am10_clearance_rate_drop {α A lam K T : ℝ} :
    tauRateLogistic α A lam K T - tauRateLogistic α 0 lam K T = α * A * (1 - T / K) := by
  unfold tauRateLogistic
  ring

theorem am10_late_stage_collapse {α A K T1 T2 : ℝ}
    (hαA : 0 < α * A) (hK : 0 < K) (hT : T1 < T2) :
    α * A * (1 - T2 / K) < α * A * (1 - T1 / K) := by
  have hdiv : T1 / K < T2 / K := div_lt_div_of_pos_right hT hK
  nlinarith

/-- **AM11:** Exact relative slowing for a 2-region anatomical network relay (`A → T₁ → T₂ → Y`)
after `D` years of silent preclinical amyloid exposure and trial duration `τ`. -/
def rcsNetwork2 (D δ τ : ℝ) : ℝ :=
  δ * τ ^ 2 / (3 * D ^ 2 + 3 * D * τ + τ ^ 2)

/-- **Theorem AM11a:** Exact ratio identity for the 2-region linear relay trajectory. -/
theorem am11_network_exact_ratio {D δ τ : ℝ} (hD : 0 < D) (hτ : 0 < τ) :
    let ΔP := D ^ 2 * τ / 2 + D * τ ^ 2 / 2 + τ ^ 3 / 6
    let ΔT := D ^ 2 * τ / 2 + D * τ ^ 2 / 2 + (1 - δ) * τ ^ 3 / 6
    1 - ΔT / ΔP = rcsNetwork2 D δ τ := by
  dsimp only
  unfold rcsNetwork2
  have hden1 : D ^ 2 * τ / 2 + D * τ ^ 2 / 2 + τ ^ 3 / 6 ≠ 0 := ne_of_gt (by positivity)
  have hden2 : 3 * D ^ 2 + 3 * D * τ + τ ^ 2 ≠ 0 := ne_of_gt (by positivity)
  field_simp [hden1, hden2]
  ring

/-- **Theorem AM11b (Network Relay Tightens the Ceiling):**
For every `D > 0, τ > 0, δ > 0`, adding one anatomical relay hop between amyloid and cognition
strictly lowers the achievable slowing ceiling below `AM1`:
  `δ τ² / (3 D² + 3 D τ + τ²) < δ τ / (2 D + τ)`. -/
theorem am11_network_strictly_tighter_than_am1 {D δ τ : ℝ}
    (hD : 0 < D) (hδ : 0 < δ) (hτ : 0 < τ) :
    rcsNetwork2 D δ τ < δ * τ / (2 * D + τ) := by
  unfold rcsNetwork2
  have hden1 : 0 < 3 * D ^ 2 + 3 * D * τ + τ ^ 2 := by positivity
  have hden2 : 0 < 2 * D + τ := by linarith
  rw [div_lt_div_iff₀ hden1 hden2]
  have hextra : 0 < δ * τ * (3 * D ^ 2 * τ + D * τ ^ 2) := by positivity
  nlinarith

/-- **AM12:** Nonlinear Hill cognitive-reserve impairment function `C(L) = C_max L² / (R² + L²)`. -/
def hillImpairment (Cmax R L : ℝ) : ℝ :=
  Cmax * L ^ 2 / (R ^ 2 + L ^ 2)

/-- Exact derivative `C'(L) = 2 C_max R² L / (R² + L²)²`. -/
def hillSlope (Cmax R L : ℝ) : ℝ :=
  2 * Cmax * R ^ 2 * L / (R ^ 2 + L ^ 2) ^ 2

/-- **Theorem AM12a:** Exact derivative of the Hill cognitive-reserve function. -/
theorem am12_hasDerivAt_hill {Cmax R L : ℝ} (hR : 0 < R) :
    HasDerivAt (hillImpairment Cmax R) (hillSlope Cmax R L) L := by
  unfold hillImpairment hillSlope
  have hden : R ^ 2 + L ^ 2 ≠ 0 := ne_of_gt (by positivity)
  have hnum : HasDerivAt (fun s : ℝ => Cmax * s ^ 2) (Cmax * (2 * L)) L := by
    have hsq : HasDerivAt (fun s : ℝ => s * s) (1 * L + L * 1) L :=
      (hasDerivAt_id L).mul (hasDerivAt_id L)
    have heq : (fun s : ℝ => Cmax * s ^ 2) = (fun s : ℝ => Cmax * (s * s)) := by ext s; ring
    rw [heq]
    have hval : Cmax * (1 * L + L * 1) = Cmax * (2 * L) := by ring
    rw [← hval]
    exact hsq.const_mul Cmax
  have hbot : HasDerivAt (fun s : ℝ => R ^ 2 + s ^ 2) (2 * L) L := by
    have hsq : HasDerivAt (fun s : ℝ => s * s) (1 * L + L * 1) L :=
      (hasDerivAt_id L).mul (hasDerivAt_id L)
    have heq : (fun s : ℝ => R ^ 2 + s ^ 2) = (fun s : ℝ => R ^ 2 + s * s) := by ext s; ring
    rw [heq]
    have hval : 1 * L + L * 1 = 2 * L := by ring
    rw [← hval]
    exact hsq.const_add (R ^ 2)
  have hval : (Cmax * (2 * L) * (R ^ 2 + L ^ 2) - Cmax * L ^ 2 * (2 * L)) / (R ^ 2 + L ^ 2) ^ 2 =
      2 * Cmax * R ^ 2 * L / (R ^ 2 + L ^ 2) ^ 2 := by
    field_simp [hden]
    ring
  rw [← hval]
  exact hnum.div hbot hden

/-- **Theorem AM12b (Silent Compensation Plateau):** At `L = 0`, clinical slope vanishes identically. -/
theorem am12_zero_slope_at_origin (Cmax R : ℝ) :
    hillSlope Cmax R 0 = 0 := by
  unfold hillSlope
  simp

/-- **Theorem AM12c (Inverted-U Tipping-Point Window):**
Clinical sensitivity `C'(L)` at the cognitive-reserve cliff (`L = R`) strictly exceeds
sensitivity both in the early compensation floor (`L = R / 5`) and the late saturation tail (`L = 5 R`). -/
theorem am12_cliff_beats_floor_and_tail {Cmax R : ℝ} (hC : 0 < Cmax) (hR : 0 < R) :
    hillSlope Cmax R (R / 5) < hillSlope Cmax R R ∧
    hillSlope Cmax R (5 * R) < hillSlope Cmax R R := by
  unfold hillSlope
  have hRne : R ≠ 0 := ne_of_gt hR
  have hcliff : 2 * Cmax * R ^ 2 * R / (R ^ 2 + R ^ 2) ^ 2 = (1 / 2) * (Cmax / R) := by
    field_simp [hRne]; ring
  have hfloor : 2 * Cmax * R ^ 2 * (R / 5) / (R ^ 2 + (R / 5) ^ 2) ^ 2 =
      (250 / 676) * (Cmax / R) := by
    field_simp [hRne]; ring
  have htail : 2 * Cmax * R ^ 2 * (5 * R) / (R ^ 2 + (5 * R) ^ 2) ^ 2 =
      (10 / 676) * (Cmax / R) := by
    field_simp [hRne]; ring
  rw [hcliff, hfloor, htail]
  have hCR : 0 < Cmax / R := div_pos hC hR
  constructor <;> linarith

end
end AmyloidResearch

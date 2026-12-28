import Mathlib.Tactic

/-!
# Cross-Sectional Non-Identifiability and Interventional Separation (AM4, AM5)

Formalizes the three competing causal mechanisms for the joint amyloid-tau-cognition law `(A, T, Y)`:
1. `H_cascade`:   `A = ε_A`, `T = c A + ε_T`, `Y = β T + ε_Y` (causal amyloid trigger)
2. `H_bystander`: `A = U + ε_A`, `T = γ U + ε_T`, `Y = β T + ε_Y` (confounded bystander)
3. `H_sink`:      `A = U + ε_A`, `T = γ U - η A + ε_T`, `Y = β T + ε_Y` (protective amyloid sink, `η > 0`)

Proves:
- `AM4`: For ANY positive cascade covariance parameters `(vA, c, vT, β, vY)`, there exist
  strictly valid bystander parameters and strictly valid protective-sink parameters (with `η > 0`)
  that generate the EXACT SAME 3×3 covariance matrix `Σ(A, T, Y)`. Thus cross-sectional
  observational studies cannot distinguish these three hypotheses even with infinite data.
- `AM5`: Under an amyloid-lowering intervention `do(A ↦ A - Δ)` with `Δ > 0`, the three
  models separate strictly by the sign of the cognitive effect:
  `H_cascade` yields slowing (`< 0` decline change), `H_bystander` yields zero (`= 0`),
  and `H_sink` yields worsening (`> 0`).
-/

namespace AmyloidResearch

/-- Symmetric 3×3 covariance summary of `(A, T, Y)`. -/
structure Cov3 where
  varA : ℝ
  covAT : ℝ
  covAY : ℝ
  varT : ℝ
  covTY : ℝ
  varY : ℝ

/-- Covariance matrix of `H_cascade`: `A = ε_A`, `T = c A + ε_T`, `Y = β T + ε_Y`. -/
def covCascade (vA c vT β vY : ℝ) : Cov3 :=
  { varA  := vA
    covAT := c * vA
    covAY := β * c * vA
    varT  := c ^ 2 * vA + vT
    covTY := β * (c ^ 2 * vA + vT)
    varY  := β ^ 2 * (c ^ 2 * vA + vT) + vY }

/-- Covariance matrix of `H_bystander`: `A = U + ε_A`, `T = γ U + ε_T`, `Y = β T + ε_Y`
with independent `(U, ε_A, ε_T, ε_Y)` of variances `(vU, vEA, vET, vY)`. -/
def covBystander (vU vEA γ vET β vY : ℝ) : Cov3 :=
  { varA  := vU + vEA
    covAT := γ * vU
    covAY := β * γ * vU
    varT  := γ ^ 2 * vU + vET
    covTY := β * (γ ^ 2 * vU + vET)
    varY  := β ^ 2 * (γ ^ 2 * vU + vET) + vY }

/-- Covariance matrix of `H_sink`: `A = U + ε_A`, `T = γ U - η A + ε_T = (γ - η) U - η ε_A + ε_T`,
`Y = β T + ε_Y` with protective effect `η > 0`. -/
def covSink (vU vEA γ η vET β vY : ℝ) : Cov3 :=
  { varA  := vU + vEA
    covAT := (γ - η) * vU - η * vEA
    covAY := β * ((γ - η) * vU - η * vEA)
    varT  := (γ - η) ^ 2 * vU + η ^ 2 * vEA + vET
    covTY := β * ((γ - η) ^ 2 * vU + η ^ 2 * vEA + vET)
    varY  := β ^ 2 * ((γ - η) ^ 2 * vU + η ^ 2 * vEA + vET) + vY }

/-- **Theorem AM4a (Cascade–Bystander Cross-Sectional Equivalence):**
For any cascade parameters with `vA > 0, c > 0, vT > 0`, there exist strictly positive
bystander parameters `(vU, vEA, γ, vET)` reproducing the exact same 3×3 covariance matrix. -/
theorem am4_cascade_bystander_equiv {vA c vT β vY : ℝ}
    (hvA : 0 < vA) (hc : 0 < c) (hvT : 0 < vT) :
    ∃ vU vEA γ vET : ℝ,
      0 < vU ∧ 0 < vEA ∧ 0 < γ ∧ 0 < vET ∧
      covBystander vU vEA γ vET β vY = covCascade vA c vT β vY := by
  -- Choose vU = vA * (c^2 * vA) / (c^2 * vA + vT / 2) ∈ (0, vA) so vEA > 0 and vET = vT / 2 > 0!
  let D := c ^ 2 * vA + vT / 2
  have hD : 0 < D := by positivity
  let vU := c ^ 2 * vA ^ 2 / D
  let vEA := vA * (vT / 2) / D
  let γ := D / (c * vA)
  let vET := vT / 2
  refine ⟨vU, vEA, γ, vET, ?_, ?_, ?_, ?_, ?_⟩
  · positivity
  · positivity
  · positivity
  · dsimp only [vET]; linarith
  · unfold covBystander covCascade
    have hcA : c * vA ≠ 0 := ne_of_gt (mul_pos hc hvA)
    have hDne : D ≠ 0 := ne_of_gt hD
    have hvarA : vU + vEA = vA := by dsimp only [vU, vEA, D]; field_simp [hDne]
    have hcovAT : γ * vU = c * vA := by dsimp only [γ, vU, D]; field_simp [hDne, hcA]
    have hvarT : γ ^ 2 * vU + vET = c ^ 2 * vA + vT := by
      dsimp only [γ, vU, vET, D]; field_simp [hDne, hcA]; ring
    have hcovAY : β * γ * vU = β * c * vA := by rw [mul_assoc, hcovAT, mul_assoc]
    rw [hvarA, hcovAT, hcovAY, hvarT]

/-- **Theorem AM4b (Cascade–Protective-Sink Cross-Sectional Equivalence):**
For any cascade parameters with `vA > 0, c > 0, vT > 0`, there exist strictly positive
protective-sink parameters `(vU, vEA, γ, η, vET)` with `η > 0` reproducing the exact same
3×3 covariance matrix. -/
theorem am4_cascade_sink_equiv {vA c vT β vY : ℝ}
    (hvA : 0 < vA) (hc : 0 < c) (hvT : 0 < vT) :
    ∃ vU vEA γ η vET : ℝ,
      0 < vU ∧ 0 < vEA ∧ 0 < γ ∧ 0 < η ∧ 0 < vET ∧
      covSink vU vEA γ η vET β vY = covCascade vA c vT β vY := by
  -- Set vU = vA / 2, vEA = vA / 2, and choose η > 0 small enough that
  -- (2c + η)^2 * (vA/2) + η^2 * (vA/2) < c^2 * vA + vT? Wait:
  -- Note (γ - η) vU - η vEA = c vA  <=>  γ vU = (c + η) vA.
  -- Choose vU close to vA! Specifically let θ = vT / (4 * (c^2 * vA + vT)) ∈ (0, 1/4),
  -- set vEA = θ * vA, vU = (1 - θ) * vA, η = c * θ, γ = (c + η) / (1 - θ).
  -- Let's check varT_excess = (γ - η)^2 vU + η^2 vEA - c^2 vA:
  -- Notice γ - η = (c + η * θ) / (1 - θ), and
  -- (γ - η)^2 vU + η^2 vEA - c^2 vA = (c + η)^2 * vA * θ / (1 - θ) - ... wait:
  -- Direct exact identity: since (γ - η) vU - η vEA = c vA,
  -- (γ - η)^2 vU + η^2 vEA - c^2 vA = ((c + η) * vA)^2 / vU - (c + η)^2 * vA + ...
  -- Let's use the exact identity:
  --   ((c + η) vA / vU - η)^2 vU + η^2 (vA - vU) - c^2 vA
  --   = (c + η)^2 vA (vA - vU) / vU = (c + η)^2 vA * (vEA / vU).
  -- Pick η = c / 2 > 0, and pick r = vEA / vU = vT / (2 * (3*c/2)^2 * vA) > 0!
  -- Then (c + η)^2 * vA * r = vT / 2 < vT, so vET = vT / 2 > 0! SO CLEAN!!
  let η := c / 2
  let r := vT / (2 * (3 * c / 2) ^ 2 * vA)
  have hη : 0 < η := by positivity
  have hr : 0 < r := by positivity
  let vU := vA / (1 + r)
  let vEA := r * vA / (1 + r)
  let γ := (c + η) * (1 + r)
  let vET := vT / 2
  refine ⟨vU, vEA, γ, η, vET, ?_, ?_, ?_, hη, ?_, ?_⟩
  · positivity
  · positivity
  · positivity
  · dsimp only [vET]; linarith
  · unfold covSink covCascade
    have h1r : 1 + r ≠ 0 := ne_of_gt (by linarith)
    have hvarA : vU + vEA = vA := by dsimp only [vU, vEA]; field_simp [h1r]
    have hcore : (γ - η) ^ 2 * vU + η ^ 2 * vEA = c ^ 2 * vA + vT / 2 := by
      have h1 : (γ - η) ^ 2 * vU + η ^ 2 * vEA = c ^ 2 * vA + (c + η) ^ 2 * vA * r := by
        dsimp only [γ, vU, vEA]
        field_simp [h1r]
        ring
      rw [h1]
      have h2 : (c + η) ^ 2 * vA * r = vT / 2 := by
        dsimp only [η, r]
        have hcne : c ≠ 0 := ne_of_gt hc
        have hvAne : vA ≠ 0 := ne_of_gt hvA
        field_simp [hcne, hvAne]
        ring
      linarith
    have hvarT : (γ - η) ^ 2 * vU + η ^ 2 * vEA + vET = c ^ 2 * vA + vT := by
      dsimp only [vET]; linarith
    have hcovAT : (γ - η) * vU - η * vEA = c * vA := by
      dsimp only [γ, vU, vEA]
      field_simp [h1r]
      ring
    rw [hvarA, hcovAT, hvarT, mul_assoc]

/-- Interventional cognitive effect `E[Y | do(A ↦ A - Δ)] - E[Y]` under the three models. -/
def intervEffectCascade (β c Δ : ℝ) : ℝ := -(β * c * Δ)
def intervEffectBystander : ℝ := 0
def intervEffectSink (β η Δ : ℝ) : ℝ := β * η * Δ

/-- **Theorem AM5 (Interventional Sign Separation):**
Under any amyloid-lowering intervention `do(A ↦ A - Δ)` with `Δ > 0` and positive
tau-to-cognition coupling `β > 0`, the three observationally indistinguishable models
produce strictly ordered, opposite-sign clinical effects:
  `H_cascade < 0 = H_bystander < H_sink`. -/
theorem am5_interventional_sign_separation {β c η Δ : ℝ}
    (hβ : 0 < β) (hc : 0 < c) (hη : 0 < η) (hΔ : 0 < Δ) :
    intervEffectCascade β c Δ < intervEffectBystander ∧
    intervEffectBystander < intervEffectSink β η Δ := by
  unfold intervEffectCascade intervEffectBystander intervEffectSink
  constructor
  · have : 0 < β * c * Δ := by positivity
    linarith
  · positivity

end AmyloidResearch

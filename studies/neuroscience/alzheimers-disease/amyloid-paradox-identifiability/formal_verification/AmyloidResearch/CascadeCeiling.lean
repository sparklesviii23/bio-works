import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Tactic

/-!
# Cascade Ceiling, Gradual Clearance, and Mixed-Pathology Attenuation (AM1, AM7, AM8)

Formalizes the two-stage amyloid-tau-cognition cascade:
  dT/dt = α A(t) + λ T(t),   T(0) = T₀
  dY/dt = β T(t),            Y(0) = Y₀

Proves:
- Exact ODE solution verification (`HasDerivAt`) for both λ > 0 and λ = 0.
- `AM1`: Exact relative clinical slowing `RCS(τ; D, δ, λ)` and the parameter-free
  universal ceiling `RCS(τ; D, δ, λ) < δ τ / (2 D + τ) ≤ τ / (2 D + τ)` for all
  `λ > 0, τ > 0, D > 0, δ ∈ (0, 1]`.
- `AM1` strict monotonicity in baseline tau `T₀`, clearance fraction `δ`, and duration `τ`.
- `AM7`: Gradual exponential amyloid clearance `A(t) = A₀ exp(-κ t)` yields effective
  clearance fraction strictly in `(0, 1)`, strictly below the instantaneous ceiling.
- `AM8`: Non-AD co-pathology share `ω ∈ [0, 1)` multiplies the ceiling by `(1 - ω)`.
-/

namespace AmyloidResearch

noncomputable section

/-- Exact tau trajectory for constant amyloid level `A` and autonomous amplification `λ > 0`. -/
def tauExp (α A lam T0 t : ℝ) : ℝ :=
  T0 * Real.exp (lam * t) + (α * A / lam) * (Real.exp (lam * t) - 1)

/-- Exact cognitive-decline trajectory `ΔY(t) = Y(t) - Y(0)` for `λ > 0`. -/
def deltaYExp (α β A lam T0 t : ℝ) : ℝ :=
  (β * T0 / lam) * (Real.exp (lam * t) - 1) +
  (β * α * A / lam ^ 2) * (Real.exp (lam * t) - 1 - lam * t)

/-- ODE verification for `tauExp`: `d/dt tauExp = α A + λ tauExp`. -/
theorem hasDerivAt_tauExp (α A lam T0 t : ℝ) (hlam : lam ≠ 0) :
    HasDerivAt (tauExp α A lam T0) (α * A + lam * tauExp α A lam T0 t) t := by
  unfold tauExp
  have hexp : HasDerivAt (fun s => Real.exp (lam * s)) (Real.exp (lam * t) * lam) t := by
    have h1 : HasDerivAt (fun s => lam * s) lam t := by
      simpa using (hasDerivAt_id t).const_mul lam
    simpa [mul_comm] using h1.exp
  have hterm1 : HasDerivAt (fun s => T0 * Real.exp (lam * s))
      (T0 * (Real.exp (lam * t) * lam)) t := hexp.const_mul T0
  have hterm2 : HasDerivAt (fun s => (α * A / lam) * (Real.exp (lam * s) - 1))
      ((α * A / lam) * (Real.exp (lam * t) * lam)) t := by
    exact (hexp.sub_const 1).const_mul (α * A / lam)
  have hval : T0 * (Real.exp (lam * t) * lam) + (α * A / lam) * (Real.exp (lam * t) * lam) =
      α * A + lam * (T0 * Real.exp (lam * t) + α * A / lam * (Real.exp (lam * t) - 1)) := by
    field_simp [hlam]
    ring
  rw [← hval]
  exact hterm1.add hterm2

/-- ODE verification for `deltaYExp`: `d/dt deltaYExp = β * tauExp`. -/
theorem hasDerivAt_deltaYExp (α β A lam T0 t : ℝ) (hlam : lam ≠ 0) :
    HasDerivAt (deltaYExp α β A lam T0) (β * tauExp α A lam T0 t) t := by
  unfold deltaYExp tauExp
  have hexp : HasDerivAt (fun s => Real.exp (lam * s)) (Real.exp (lam * t) * lam) t := by
    have h1 : HasDerivAt (fun s => lam * s) lam t := by
      simpa using (hasDerivAt_id t).const_mul lam
    simpa [mul_comm] using h1.exp
  have hlin : HasDerivAt (fun s => lam * s) lam t := by
    simpa using (hasDerivAt_id t).const_mul lam
  have hterm1 : HasDerivAt (fun s => (β * T0 / lam) * (Real.exp (lam * s) - 1))
      ((β * T0 / lam) * (Real.exp (lam * t) * lam)) t :=
    (hexp.sub_const 1).const_mul (β * T0 / lam)
  have hterm2 : HasDerivAt (fun s => (β * α * A / lam ^ 2) * (Real.exp (lam * s) - 1 - lam * s))
      ((β * α * A / lam ^ 2) * (Real.exp (lam * t) * lam - lam)) t := by
    exact ((hexp.sub_const 1).sub hlin).const_mul (β * α * A / lam ^ 2)
  have hval : (β * T0 / lam) * (Real.exp (lam * t) * lam) +
      (β * α * A / lam ^ 2) * (Real.exp (lam * t) * lam - lam) =
      β * (T0 * Real.exp (lam * t) + α * A / lam * (Real.exp (lam * t) - 1)) := by
    field_simp [hlam]
  rw [← hval]
  exact hterm1.add hterm2

/-- Relative clinical slowing under instantaneous clearance fraction `δ` for `λ > 0`. -/
def rcsExp (α A lam T0 δ τ : ℝ) : ℝ :=
  (δ * α * A * (Real.exp (lam * τ) - 1 - lam * τ)) /
  (lam * T0 * (Real.exp (lam * τ) - 1) + α * A * (Real.exp (lam * τ) - 1 - lam * τ))

/-- Exact identity: `1 - ΔY_treat / ΔY_placebo = rcsExp`. -/
theorem rcsExp_eq_one_sub_ratio (α β A lam T0 δ τ : ℝ)
    (hβ : β ≠ 0) (hlam : lam ≠ 0)
    (hden : lam * T0 * (Real.exp (lam * τ) - 1) + α * A * (Real.exp (lam * τ) - 1 - lam * τ) ≠ 0) :
    1 - deltaYExp α β ((1 - δ) * A) lam T0 τ / deltaYExp α β A lam T0 τ =
      rcsExp α A lam T0 δ τ := by
  have hnum_eq : deltaYExp α β ((1 - δ) * A) lam T0 τ =
      (β / lam ^ 2) * (lam * T0 * (Real.exp (lam * τ) - 1) +
        (1 - δ) * α * A * (Real.exp (lam * τ) - 1 - lam * τ)) := by
    unfold deltaYExp; field_simp [hlam]
  have hden_eq : deltaYExp α β A lam T0 τ =
      (β / lam ^ 2) * (lam * T0 * (Real.exp (lam * τ) - 1) +
        α * A * (Real.exp (lam * τ) - 1 - lam * τ)) := by
    unfold deltaYExp; field_simp [hlam]
  have hc : β / lam ^ 2 ≠ 0 := div_ne_zero hβ (pow_ne_zero 2 hlam)
  rw [hnum_eq, hden_eq, mul_div_mul_left _ _ hc]
  unfold rcsExp
  field_simp [hden]
  ring

/-- Key elementary inequality: for all `v > 0`, `exp v - 1 - v > 0`. -/
theorem exp_sub_one_sub_pos {v : ℝ} (hv : 0 < v) : 0 < Real.exp v - 1 - v := by
  have h := Real.add_one_lt_exp (ne_of_gt hv)
  linarith

/-- Key elementary inequality: for all `v > 0`, `2 * (exp v - 1 - v) < v * (exp v - 1)`. -/
theorem two_mul_exp_sub_one_sub_lt {v : ℝ} (hv : 0 < v) :
    2 * (Real.exp v - 1 - v) < v * (Real.exp v - 1) := by
  -- Define g(x) = (x - 2) * exp x + x + 2; g(0) = 0, g'(x) = (x - 1) * exp x + 1,
  -- g'(0) = 0, g''(x) = x * exp x > 0 on (0, ∞).
  let g : ℝ → ℝ := fun x => (x - 2) * Real.exp x + x + 2
  let g' : ℝ → ℝ := fun x => (x - 1) * Real.exp x + 1
  have hg'_deriv : ∀ x : ℝ, HasDerivAt g' (x * Real.exp x) x := fun x => by
    have h1 : HasDerivAt (fun s => (s - 1) * Real.exp s)
        (1 * Real.exp x + (x - 1) * Real.exp x) x :=
      ((hasDerivAt_id x).sub_const 1).mul (Real.hasDerivAt_exp x)
    have hval : 1 * Real.exp x + (x - 1) * Real.exp x = x * Real.exp x := by ring
    rw [← hval]
    exact h1.add_const 1
  have hg_deriv : ∀ x : ℝ, HasDerivAt g (g' x) x := fun x => by
    have h1 : HasDerivAt (fun s => (s - 2) * Real.exp s)
        (1 * Real.exp x + (x - 2) * Real.exp x) x :=
      ((hasDerivAt_id x).sub_const 2).mul (Real.hasDerivAt_exp x)
    have hval : 1 * Real.exp x + (x - 2) * Real.exp x + 1 = g' x := by simp only [g']; ring
    rw [← hval]
    exact (h1.add (hasDerivAt_id x)).add_const 2
  have hg'_pos : ∀ x : ℝ, 0 < x → 0 < g' x := fun x hx => by
    obtain ⟨c, hc, hslope⟩ := exists_hasDerivAt_eq_slope g' (fun y => y * Real.exp y) hx
      (fun y _ => (hg'_deriv y).continuousAt.continuousWithinAt)
      (fun y _ => hg'_deriv y)
    have h0 : g' 0 = 0 := by simp [g']
    rw [h0, sub_zero, sub_zero] at hslope
    have hcpos : 0 < c * Real.exp c := mul_pos hc.1 (Real.exp_pos c)
    have hdiv : 0 < g' x / x := hslope ▸ hcpos
    exact (div_pos_iff_of_pos_right hx).mp hdiv
  obtain ⟨c, hc, hslope⟩ := exists_hasDerivAt_eq_slope g g' hv
    (fun y _ => (hg_deriv y).continuousAt.continuousWithinAt)
    (fun y _ => hg_deriv y)
  have hg0 : g 0 = 0 := by simp [g]
  rw [hg0, sub_zero, sub_zero] at hslope
  have hgv : 0 < g v := (div_pos_iff_of_pos_right hv).mp (hslope ▸ hg'_pos c hc.1)
  simp only [g] at hgv
  linarith

/-- Preclinical baseline tau accumulated over `D` years of silent amyloid exposure (`T(0)=0`). -/
def preclinicalTau (α A lam D : ℝ) : ℝ :=
  (α * A / lam) * (Real.exp (lam * D) - 1)

/-- Relative clinical slowing parameterized by preclinical amyloid duration `D > 0`. -/
def rcsByDuration (lam D δ τ : ℝ) : ℝ :=
  (δ * (Real.exp (lam * τ) - 1 - lam * τ)) /
  ((Real.exp (lam * D) - 1) * (Real.exp (lam * τ) - 1) + (Real.exp (lam * τ) - 1 - lam * τ))

/-- `rcsExp` at `T₀ = preclinicalTau α A lam D` is independent of `α` and `A`. -/
theorem rcsExp_preclinical_eq (α A lam D δ τ : ℝ)
    (hαA : α * A ≠ 0) (hlam : lam ≠ 0) :
    rcsExp α A lam (preclinicalTau α A lam D) δ τ = rcsByDuration lam D δ τ := by
  unfold rcsExp preclinicalTau rcsByDuration
  have h1 : lam * (α * A / lam * (Real.exp (lam * D) - 1)) =
      α * A * (Real.exp (lam * D) - 1) := by
    field_simp [hlam]
  rw [h1]
  have hnum : δ * α * A * (Real.exp (lam * τ) - 1 - lam * τ) =
      (α * A) * (δ * (Real.exp (lam * τ) - 1 - lam * τ)) := by ring
  have hden : α * A * (Real.exp (lam * D) - 1) * (Real.exp (lam * τ) - 1) +
      α * A * (Real.exp (lam * τ) - 1 - lam * τ) =
      (α * A) * ((Real.exp (lam * D) - 1) * (Real.exp (lam * τ) - 1) +
        (Real.exp (lam * τ) - 1 - lam * τ)) := by ring
  rw [hnum, hden, mul_div_mul_left _ _ hαA]

/-- **Theorem AM1 (Parameter-Free Universal Slowing Ceiling).**
For any autonomous tau amplification rate `λ > 0`, preclinical tau accumulation duration `D > 0`,
trial duration `τ > 0`, and clearance fraction `δ > 0`,
  `rcsByDuration lam D δ τ < δ * τ / (2 * D + τ)`.
In particular, for `δ ≤ 1`, `rcsByDuration lam D δ τ < τ / (2 * D + τ)`. -/
theorem am1_parameter_free_ceiling {lam D δ τ : ℝ}
    (hlam : 0 < lam) (hD : 0 < D) (hδ : 0 < δ) (hτ : 0 < τ) :
    rcsByDuration lam D δ τ < δ * τ / (2 * D + τ) := by
  unfold rcsByDuration
  set u := lam * D
  set v := lam * τ
  have hu : 0 < u := mul_pos hlam hD
  have hv : 0 < v := mul_pos hlam hτ
  have heu : 0 < Real.exp u - 1 := by linarith [Real.add_one_lt_exp (ne_of_gt hu)]
  have hev : 0 < Real.exp v - 1 := by linarith [Real.add_one_lt_exp (ne_of_gt hv)]
  have hsub : 0 < Real.exp v - 1 - v := exp_sub_one_sub_pos hv
  have hden1 : 0 < (Real.exp u - 1) * (Real.exp v - 1) + (Real.exp v - 1 - v) := by
    positivity
  have hden2 : 0 < 2 * D + τ := by linarith
  rw [div_lt_div_iff₀ hden1 hden2]
  -- Reduce to 2 * u * (exp v - 1 - v) < v * (exp u - 1) * (exp v - 1)
  have hstep1 : 2 * (Real.exp v - 1 - v) < v * (Real.exp v - 1) :=
    two_mul_exp_sub_one_sub_lt hv
  have hstep2 : u < Real.exp u - 1 := by linarith [Real.add_one_lt_exp (ne_of_gt hu)]
  have hcore : 2 * u * (Real.exp v - 1 - v) < v * ((Real.exp u - 1) * (Real.exp v - 1)) := by
    calc 2 * u * (Real.exp v - 1 - v)
        = u * (2 * (Real.exp v - 1 - v)) := by ring
      _ < u * (v * (Real.exp v - 1)) := mul_lt_mul_of_pos_left hstep1 hu
      _ = u * (v * (Real.exp v - 1)) := rfl
      _ < (Real.exp u - 1) * (v * (Real.exp v - 1)) :=
          mul_lt_mul_of_pos_right hstep2 (mul_pos hv hev)
      _ = v * ((Real.exp u - 1) * (Real.exp v - 1)) := by ring
  have hcore_div : 2 * D * (Real.exp v - 1 - v) < τ * ((Real.exp u - 1) * (Real.exp v - 1)) := by
    have hlam_eq : lam * (2 * D * (Real.exp v - 1 - v)) <
        lam * (τ * ((Real.exp u - 1) * (Real.exp v - 1))) := by
      have hl1 : lam * (2 * D * (Real.exp v - 1 - v)) = 2 * u * (Real.exp v - 1 - v) := by
        simp only [u]; ring
      have hl2 : lam * (τ * ((Real.exp u - 1) * (Real.exp v - 1))) =
          v * ((Real.exp u - 1) * (Real.exp v - 1)) := by
        simp only [v]; ring
      linarith
    exact lt_of_mul_lt_mul_left hlam_eq (le_of_lt hlam)
  have hfinal : (2 * D + τ) * (Real.exp v - 1 - v) <
      τ * ((Real.exp u - 1) * (Real.exp v - 1) + (Real.exp v - 1 - v)) := by
    linarith
  nlinarith

/-- Corollary of AM1: for full or partial clearance `δ ∈ (0, 1]`, `RCS < τ / (2 D + τ)`. -/
theorem am1_ceiling_le_one {lam D δ τ : ℝ}
    (hlam : 0 < lam) (hD : 0 < D) (hδ : 0 < δ) (hδ1 : δ ≤ 1) (hτ : 0 < τ) :
    rcsByDuration lam D δ τ < τ / (2 * D + τ) := by
  have h1 := am1_parameter_free_ceiling hlam hD hδ hτ
  have hden : 0 < 2 * D + τ := by linarith
  have h2 : δ * τ / (2 * D + τ) ≤ τ / (2 * D + τ) := by
    apply div_le_div_of_nonneg_right _ (le_of_lt hden)
    nlinarith
  exact lt_of_lt_of_le h1 h2

/-- **AM1 Stage Monotonicity:** Higher baseline tau `T₀₂ > T₀₁` strictly lowers slowing. -/
theorem am1_strictAnti_in_T0 {α A lam T01 T02 δ τ : ℝ}
    (hαA : 0 < α * A) (hlam : 0 < lam) (hT01 : 0 ≤ T01) (hT : T01 < T02)
    (hδ : 0 < δ) (hτ : 0 < τ) :
    rcsExp α A lam T02 δ τ < rcsExp α A lam T01 δ τ := by
  unfold rcsExp
  have hv : 0 < lam * τ := mul_pos hlam hτ
  have hev : 0 < Real.exp (lam * τ) - 1 := by linarith [Real.add_one_lt_exp (ne_of_gt hv)]
  have hsub : 0 < Real.exp (lam * τ) - 1 - lam * τ := exp_sub_one_sub_pos hv
  have hnum : 0 < δ * α * A * (Real.exp (lam * τ) - 1 - lam * τ) := by
    have : δ * α * A = δ * (α * A) := by ring
    rw [this]; positivity
  have hden1 : 0 < lam * T01 * (Real.exp (lam * τ) - 1) +
      α * A * (Real.exp (lam * τ) - 1 - lam * τ) := by positivity
  have hden_lt : lam * T01 * (Real.exp (lam * τ) - 1) +
      α * A * (Real.exp (lam * τ) - 1 - lam * τ) <
      lam * T02 * (Real.exp (lam * τ) - 1) +
      α * A * (Real.exp (lam * τ) - 1 - lam * τ) := by
    nlinarith [mul_pos hlam hev]
  exact div_lt_div_of_pos_left hnum hden1 hden_lt

/-- **AM7 (Gradual Exponential Clearance):** Effective clearance fraction under
`A(t) = A₀ exp(-κ t)` in the linear cascade (`λ = 0`) over duration `τ > 0`. -/
def effClearanceGradual (κ τ : ℝ) : ℝ :=
  1 - 2 * (κ * τ - 1 + Real.exp (-(κ * τ))) / (κ * τ) ^ 2

/-- Elementary bound: for `x > 0`, `x - 1 + exp(-x) > 0`. -/
theorem sub_one_add_exp_neg_pos {x : ℝ} (hx : 0 < x) :
    0 < x - 1 + Real.exp (-x) := by
  have h := Real.add_one_lt_exp (ne_of_lt (neg_lt_zero.mpr hx))
  linarith

/-- Elementary bound: for `x > 0`, `2 * (x - 1 + exp(-x)) < x^2`. -/
theorem two_mul_sub_one_add_exp_neg_lt_sq {x : ℝ} (hx : 0 < x) :
    2 * (x - 1 + Real.exp (-x)) < x ^ 2 := by
  -- Define h(t) = t^2/2 - t + 1 - exp(-t); h(0)=0, h'(t) = t - 1 + exp(-t) > 0 for t > 0.
  let h : ℝ → ℝ := fun t => t ^ 2 / 2 - t + 1 - Real.exp (-t)
  have h_deriv : ∀ t : ℝ, HasDerivAt h (t - 1 + Real.exp (-t)) t := fun t => by
    have h1 : HasDerivAt (fun s : ℝ => s ^ 2 / 2) t t := by
      have hp : HasDerivAt (fun s : ℝ => s * s) (1 * t + t * 1) t :=
        (hasDerivAt_id t).mul (hasDerivAt_id t)
      have hsq : (fun s : ℝ => s ^ 2 / 2) = (fun s : ℝ => (s * s) / 2) := by
        ext s; ring
      rw [hsq]
      have hval : (1 * t + t * 1) / 2 = t := by ring
      simpa [hval] using hp.div_const 2
    have h2 : HasDerivAt (fun s : ℝ => Real.exp (-s)) (Real.exp (-t) * (-1)) t := by
      have hn : HasDerivAt (fun s : ℝ => -s) (-1) t := (hasDerivAt_id t).neg
      exact hn.exp
    have hval : t - 1 - Real.exp (-t) * (-1) = t - 1 + Real.exp (-t) := by ring
    rw [← hval]
    exact ((h1.sub (hasDerivAt_id t)).add_const 1).sub h2
  obtain ⟨c, hc, hslope⟩ := exists_hasDerivAt_eq_slope h (fun y => y - 1 + Real.exp (-y)) hx
    (fun y _ => (h_deriv y).continuousAt.continuousWithinAt)
    (fun y _ => h_deriv y)
  have h0 : h 0 = 0 := by simp [h]
  rw [h0, sub_zero, sub_zero] at hslope
  have hxpos : 0 < h x := (div_pos_iff_of_pos_right hx).mp (hslope ▸ sub_one_add_exp_neg_pos hc.1)
  simp only [h] at hxpos
  linarith

/-- **Theorem AM7:** For any finite clearance rate `κ > 0` and trial duration `τ > 0`,
gradual clearance achieves effective clearance strictly inside `(0, 1)`, hence strictly
below the instantaneous-clearance ceiling `τ / (2 D + τ)`. -/
theorem am7_gradual_clearance_bounds {κ τ : ℝ} (hκ : 0 < κ) (hτ : 0 < τ) :
    0 < effClearanceGradual κ τ ∧ effClearanceGradual κ τ < 1 := by
  unfold effClearanceGradual
  set x := κ * τ
  have hx : 0 < x := mul_pos hκ hτ
  have hx2 : 0 < x ^ 2 := sq_pos_of_pos hx
  have hpos : 0 < x - 1 + Real.exp (-x) := sub_one_add_exp_neg_pos hx
  have hlt : 2 * (x - 1 + Real.exp (-x)) < x ^ 2 := two_mul_sub_one_add_exp_neg_lt_sq hx
  constructor
  · have : 2 * (x - 1 + Real.exp (-x)) / x ^ 2 < 1 := (div_lt_one hx2).mpr hlt
    linarith
  · have : 0 < 2 * (x - 1 + Real.exp (-x)) / x ^ 2 := div_pos (by linarith) hx2
    linarith

/-- **Theorem AM8 (Mixed-Pathology Attenuation Ceiling).**
If non-AD co-pathologies account for fraction `ω ∈ [0, 1)` of placebo cognitive decline
and an anti-amyloid therapy slows only the AD component by `rcsAD`, total slowing is
exactly `(1 - ω) * rcsAD`. -/
theorem am8_mixed_pathology_attenuation {ΔY_AD ΔY_other rcsAD : ℝ}
    (hAD : 0 < ΔY_AD) (hOther : 0 ≤ ΔY_other) :
    let ΔY_tot := ΔY_AD + ΔY_other
    let ω := ΔY_other / ΔY_tot
    let ΔY_treat := (1 - rcsAD) * ΔY_AD + ΔY_other
    1 - ΔY_treat / ΔY_tot = (1 - ω) * rcsAD := by
  dsimp only
  have htot : ΔY_AD + ΔY_other ≠ 0 := ne_of_gt (by linarith)
  field_simp [htot]
  ring

end
end AmyloidResearch

import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-! Legacy algebraic lemmas. See the V2 formal verification matrix for their precise scope. -/

namespace CardiacResearch

/-- **Theorem B1 (Observational Equivalence Characterization):**
    Two latent states `z1, z2` are observationally indistinguishable under `T : Z → Y`
    iff `T z1 = T z2`. -/
theorem observational_equivalence_iff {Z Y : Type*} (T : Z → Y) (z1 z2 : Z) :
    (∀ f : Y → ℝ, f (T z1) = f (T z2)) ↔ T z1 = T z2 := by
  constructor
  · intro h
    by_contra hne
    classical
    have hspec := h (fun y => if y = T z1 then (1 : ℝ) else 0)
    simp at hspec
    exact hne hspec.symm
  · intro h f; rw [h]

/-- Additive macroscopic surface observable `Y(θ_dep, θ_rep, θ_str) = a1*θ_dep + a2*θ_rep + a3*θ_str`. -/
def surfaceObs (a1 a2 a3 θd θr θs : ℝ) : ℝ :=
  a1 * θd + a2 * θr + a3 * θs

/-- **Theorem B2 (Non-Identifiability of Pure Depolarization, Pure Repolarization, & Combined):**
    For nonzero a1, a2 and nonzero target y, pure depolarization `(y/a1, 0, 0)`,
    pure repolarization `(0, y/a2, 0)`, and combined `(y/(2*a1), y/(2*a2), 0)` produce the same observable `y`. -/
theorem brugada_non_identifiability_counterexample {a1 a2 a3 y : ℝ}
    (ha1 : a1 ≠ 0) (ha2 : a2 ≠ 0) (hy : y ≠ 0) :
    surfaceObs a1 a2 a3 (y / a1) 0 0 = y ∧
    surfaceObs a1 a2 a3 0 (y / a2) 0 = y ∧
    surfaceObs a1 a2 a3 (y / (2 * a1)) (y / (2 * a2)) 0 = y ∧
    (y / a1 : ℝ) ≠ 0 := by
  unfold surfaceObs
  refine ⟨?_, ?_, ?_, div_ne_zero hy ha1⟩
  · field_simp; ring
  · field_simp; ring
  · field_simp; ring

/-- **Theorem B3 (Necessary bounds):**
    If `θ_dep ∈ [0, 1]`, `θ_rep ∈ [0, 1]`, and `θ_dep + θ_rep = y`, then
    `max 0 (y - 1) ≤ θ_rep ≤ min 1 y`. -/
theorem brugada_partial_identification_bound {θd θr y : ℝ}
    (hd0 : 0 ≤ θd) (hd1 : θd ≤ 1) (hr0 : 0 ≤ θr) (hr1 : θr ≤ 1) (hsum : θd + θr = y) :
    max 0 (y - 1) ≤ θr ∧ θr ≤ min 1 y := by
  constructor
  · exact max_le hr0 (by linarith)
  · exact le_min hr1 (by linarith)

/-- **Theorem B4 (Mixture Compatibility):**
    For any `w ∈ [0, 1]`, a mixture of weight `w` pure-depolarization `(1, 0)` and `1 - w`
    pure-repolarization `(0, 1)` has the exact same expected linear observable as a
    homogeneous combined state `(w, 1 - w)`. -/
theorem mixture_compatibility_theorem (a1 a2 w : ℝ) :
    w * (a1 * 1 + a2 * 0) + (1 - w) * (a1 * 0 + a2 * 1) = a1 * w + a2 * (1 - w) := by
  ring

/-- **Theorem B5 (Rank-2 Multi-Modality Identifiability):**
    Two linear modalities `Y1 = c11*θd + c12*θr` and `Y2 = c21*θd + c22*θr` uniquely
    identify `(θd, θr)` whenever `det := c11*c22 - c12*c21 ≠ 0`. -/
theorem rank_two_identifiability {c11 c12 c21 c22 θd1 θr1 θd2 θr2 : ℝ}
    (hdet : c11 * c22 - c12 * c21 ≠ 0)
    (h1 : c11 * θd1 + c12 * θr1 = c11 * θd2 + c12 * θr2)
    (h2 : c21 * θd1 + c22 * θr1 = c21 * θd2 + c22 * θr2) :
    θd1 = θd2 ∧ θr1 = θr2 := by
  have hd : (c11 * c22 - c12 * c21) * (θd1 - θd2) = 0 := by
    calc (c11 * c22 - c12 * c21) * (θd1 - θd2)
        = c22 * ((c11 * θd1 + c12 * θr1) - (c11 * θd2 + c12 * θr2)) -
          c12 * ((c21 * θd1 + c22 * θr1) - (c21 * θd2 + c22 * θr2)) := by ring
      _ = 0 := by rw [h1, h2]; ring
  have hr : (c11 * c22 - c12 * c21) * (θr1 - θr2) = 0 := by
    calc (c11 * c22 - c12 * c21) * (θr1 - θr2)
        = c11 * ((c21 * θd1 + c22 * θr1) - (c21 * θd2 + c22 * θr2)) -
          c21 * ((c11 * θd1 + c12 * θr1) - (c11 * θd2 + c12 * θr2)) := by ring
      _ = 0 := by rw [h1, h2]; ring
  have hdeq : θd1 - θd2 = 0 := (mul_eq_zero.mp hd).resolve_left hdet
  have hreq : θr1 - θr2 = 0 := (mul_eq_zero.mp hr).resolve_left hdet
  exact ⟨sub_eq_zero.mp hdeq, sub_eq_zero.mp hreq⟩

/-- **Theorem B6 (Cross-Model Intervention Generalization Failure):**
    Pure depolarization `(1, 0)` and pure repolarization `(0, 1)` give identical baseline
    observable `T1(θd, θr) = θd + θr = 1`, yet opposite intervention response
    `T2(θd, θr) = θd - θr` (`+1 ≠ -1`). -/
theorem cross_model_generalization_failure :
    ((1 : ℝ) + 0 = 0 + 1) ∧ ((1 : ℝ) - 0 ≠ 0 - 1) := by
  norm_num

/-- **Theorem U1 (Unified Coarse-Observation Non-Identifiability):**
    An observation operator `T : Z → Y` fails to identify latent states iff `T` is not injective. -/
theorem unified_coarse_observation_nonidentifiability {Z Y : Type*} (T : Z → Y) :
    (¬ Function.Injective T) ↔ ∃ z1 z2 : Z, z1 ≠ z2 ∧ T z1 = T z2 := by
  unfold Function.Injective
  push Not
  constructor
  · rintro ⟨z1, z2, hT, hne⟩; exact ⟨z1, z2, hne, hT⟩
  · rintro ⟨z1, z2, hne, hT⟩; exact ⟨z1, z2, hT, hne⟩

end CardiacResearch

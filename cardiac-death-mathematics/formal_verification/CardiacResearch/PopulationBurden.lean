import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-! Legacy algebraic lemmas. See the V2 formal verification matrix for their precise scope. -/

namespace CardiacResearch

/-- Low-risk event capture fraction `F_L = (1 - π) r_L / (π r_H + (1 - π) r_L)`. -/
noncomputable def lowRiskEventFraction (pi rH rL : ℝ) : ℝ :=
  ((1 - pi) * rL) / (pi * rH + (1 - pi) * rL)

/-- **Theorem A1 (Population Burden Majority Criterion):**
    For `π ∈ (0, 1)`, `rH > 0`, `rL > 0`, the lower-risk subgroup accounts for strictly
    more than half of all events (`F_L > 1/2`) if and only if `(1 - π) / π > rH / rL`. -/
theorem population_burden_majority_iff {pi rH rL : ℝ}
    (hpi0 : 0 < pi) (hpi1 : pi < 1) (hrH : 0 < rH) (hrL : 0 < rL) :
    (1 / 2 : ℝ) < lowRiskEventFraction pi rH rL ↔ rH / rL < (1 - pi) / pi := by
  unfold lowRiskEventFraction
  have h1pi : 0 < 1 - pi := by linarith
  have hden : 0 < pi * rH + (1 - pi) * rL := by positivity
  rw [lt_div_iff₀ hden, div_lt_div_iff₀ hrL hpi0]
  constructor <;> intro h <;> linarith

/-- Positive predictive value `PPV(p, Se, Sp) = (Se * p) / (Se * p + (1 - Sp) * (1 - p))`. -/
noncomputable def ppv (p se sp : ℝ) : ℝ :=
  (se * p) / (se * p + (1 - sp) * (1 - p))

/-- **Theorem A2 (Rare-Event Base-Rate PPV Ceiling):**
    For `p ∈ (0, 1)`, `se ∈ (0, 1]`, `sp ∈ [0, 1)`, writing `fpr = 1 - sp > 0`,
    `ppv p se sp ≤ p / (p + (1 - sp) * (1 - p))`. -/
theorem rare_event_ppv_ceiling {p se sp : ℝ}
    (hp0 : 0 < p) (hp1 : p < 1) (hse0 : 0 < se) (hse1 : se ≤ 1) (hsp1 : sp < 1) :
    ppv p se sp ≤ p / (p + (1 - sp) * (1 - p)) := by
  unfold ppv
  have h1p : 0 < 1 - p := by linarith
  have hfpr : 0 < 1 - sp := by linarith
  have hden1 : 0 < se * p + (1 - sp) * (1 - p) := by positivity
  have hden2 : 0 < p + (1 - sp) * (1 - p) := by positivity
  rw [div_le_div_iff₀ hden1 hden2]
  have hprod : 0 < p * ((1 - sp) * (1 - p)) := mul_pos hp0 (mul_pos hfpr h1p)
  nlinarith

/-- **Theorem A3 (Discrimination–Calibration Decoupling):**
    Multiplying any risk score `f : α → ℝ` by a constant `c ∈ (0, 1)` preserves every
    strict pairwise ranking (`f a < f b ↔ c * f a < c * f b`) while strictly reducing
    every positive predicted risk (`c * f a < f a`). -/
theorem discrimination_calibration_decoupling {α : Type*} (f : α → ℝ) {c : ℝ}
    (hc0 : 0 < c) (hc1 : c < 1) :
    (∀ a b, f a < f b ↔ c * f a < c * f b) ∧
    (∀ a, 0 < f a → c * f a < f a) := by
  constructor
  · intro a b
    exact ⟨fun h => mul_lt_mul_of_pos_left h hc0,
           fun h => lt_of_mul_lt_mul_left h (le_of_lt hc0)⟩
  · intro a ha
    nlinarith

end CardiacResearch

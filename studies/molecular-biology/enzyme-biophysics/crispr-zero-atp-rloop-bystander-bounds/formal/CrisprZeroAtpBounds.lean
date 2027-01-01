/-!
# Zero-ATP CRISPR R-Loop Zipping Proofreading, Speed-Specificity Ceiling & Base-Editor Bystander Purity Bounds

Pure Lean 4 (v4.36.0) formalization over exact rational numbers (`Rat`), natural numbers (`Nat`),
and normalized finite probability distributions (`FinDist`).
Zero Mathlib imports; compiles directly against Lean 4 core.

Theorems verified:
1. `rloop_splitting_harmonic` — Exact 1D birth-death R-loop harmonic splitting identity
   at the PAM boundary (`m = 0`), every interior R-loop state (`1 <= m <= M`), and the
   irreversible cleavage boundary (`h (M + 1) = 1`).
2. `zero_atp_speed_specificity_ceiling` — Universal zero-ATP speed-specificity Pareto ceiling
   `1 <= S <= 1 + (lam - 1) * (1 - pclv R_on)` and `(S - 1) / (lam - 1) + pclv R_on <= 1`.
3. `positional_specificity_decomposition` & `tailWeight_antitone` — Exact positional specificity
   decomposition into local forward-zipping barrier weight and cumulative downstream tail weight,
   plus monotonic decay of tail weight from PAM-proximal seed to PAM-distal positions.
4. `hnh_checkpoint_unmasking_tradeoff` — Scaling terminal HNH conformational checkpoint resistance
   by `c > 1` strictly increases PAM-distal specificity while strictly decreasing on-target commitment.
5. `dual_mismatch_local_submultiplicative` & `dual_mismatch_tail_epistasis` — Exact rational
   deficiency for dual-mismatch sub-multiplicative epistasis (`S_12 < S_1 * S_2` under local
   step-resistance increments and `S_12 < lam1 * lam2` under pre-mismatch dilution, contrasted
   with exact cooperative tail-resistance cross-term).
6. `bystander_purity_ceiling_poly`, `bystander_purity_ceiling`, & `bystander_purity_attained` —
   Exact single-edit bystander purity ceiling `(1 - u) * u^B <= B^B / (B + 1)^(B + 1)` for
   arbitrary bystander count `B : Nat` and `u in [0, 1]`, attained at `u* = B / (B + 1)`.
7. `pulsing_heterogeneity_invariance` — Distribution-free invariance of the bystander purity
   ceiling across arbitrary normalized finite distributions `FinDist N` of cellular exposures.
8. `narrow_window_ceiling_strict_gain` — Strictly higher maximum achievable pure-edit yield
   whenever active-window bystander load decreases (`B2 < B1 -> ceiling B1 < ceiling B2`).
9. `nickase_ugi_repair_partition` & `selective_excision_bystander_shift` — Post-deamination
   cellular repair partitioning (`BER`/`UNG` & `MMR` nickase): symmetric strand resolution or
   independent symmetric site reversion preserves `<= B^B / (B + 1)^(B + 1)`, whereas selective
   bystander excision (`q_b < q_t`) strictly breaks the symmetric `1 / 4` single-bystander barrier.
10. `atp_chromatin_remodeler_breaks_zero_atp_ceiling` & `passive_nucleosome_breathing_zero_atp_bound` —
    An irreversible ATP-driven chromatin/helicase eviction branch (`r_ev > 0`, `Delta_mu_ATP > 0`)
    strictly exceeds the zero-ATP Pareto ceiling `1 + (lam - 1) * (1 - p_on)` with exact excess
    `lam * (lam - 1) * R1 * r_ev / ((1 + R1) * (1 + r_ev))`, exceeds single-stage `lam` when
    `lam * R1 * r_ev > 1`, and is bounded by quadratic proofreading `lam^2`, whereas passive
    equilibrium nucleosome breathing (`Delta_mu_ATP = 0`) remains strictly below `lam`.
-/

namespace CrisprZeroAtpBounds

-- ============================================================================
-- 0. Core Rational & Finite-Sum Helpers (Pure Lean 4.36 Core)
-- ============================================================================

private theorem rat_lt_trans {a b c : Rat} (h1 : a < b) (h2 : b < c) : a < c := by
  grind

private theorem rat_le_trans {a b c : Rat} (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c := by
  grind

private theorem rat_le_of_lt {a b : Rat} (h : a < b) : a ≤ b := by
  grind

private theorem rat_lt_of_le_of_lt {a b c : Rat} (h1 : a ≤ b) (h2 : b < c) : a < c := by
  grind

private theorem rat_lt_of_lt_of_le {a b c : Rat} (h1 : a < b) (h2 : b ≤ c) : a < c := by
  grind

private theorem rat_add_le_add {a b c d : Rat} (h1 : a ≤ b) (h2 : c ≤ d) : a + c ≤ b + d := by
  grind

private theorem rat_natCast_nonneg (n : Nat) : (0 : Rat) ≤ (n : Rat) := by
  grind

private theorem rat_natCast_add (a b : Nat) : ((a + b : Nat) : Rat) = (a : Rat) + (b : Rat) := by
  grind

private theorem rat_natCast_pos_of_pos {n : Nat} (h : 0 < n) : (0 : Rat) < (n : Rat) := by
  have heq : n = (n - 1) + 1 := by omega
  rw [heq]
  have h1 : (((n - 1) + 1 : Nat) : Rat) = ((n - 1 : Nat) : Rat) + 1 := by grind
  have h0 : (0 : Rat) ≤ ((n - 1 : Nat) : Rat) := by grind
  grind

private theorem rat_sq_nonneg (x : Rat) : 0 ≤ x * x := by
  by_cases h : 0 ≤ x
  · exact Rat.mul_nonneg h h
  · have hneg : 0 ≤ -x := by grind
    have hmul : (-x) * (-x) = x * x := by grind
    rw [← hmul]
    exact Rat.mul_nonneg hneg hneg

private theorem rat_pow_nonneg {x : Rat} (hx : 0 ≤ x) : ∀ n : Nat, 0 ≤ x ^ n
  | 0 => by rw [Rat.pow_zero]; grind
  | n + 1 => by
    rw [Rat.pow_succ]
    exact Rat.mul_nonneg (rat_pow_nonneg hx n) hx

private theorem rat_pow_pos {x : Rat} (hx : 0 < x) : ∀ n : Nat, 0 < x ^ n
  | 0 => by rw [Rat.pow_zero]; grind
  | n + 1 => by
    rw [Rat.pow_succ]
    exact Rat.mul_pos (rat_pow_pos hx n) hx

private theorem rat_mul_pow (a b : Rat) : ∀ n : Nat, (a * b) ^ n = a ^ n * b ^ n
  | 0 => by rw [Rat.pow_zero, Rat.pow_zero, Rat.pow_zero]; grind
  | n + 1 => by
    rw [Rat.pow_succ, Rat.pow_succ, Rat.pow_succ, rat_mul_pow a b n]
    grind

private theorem rat_div_pow (a b : Rat) (hb : b ≠ 0) : ∀ n : Nat, (a / b) ^ n = a ^ n / b ^ n
  | 0 => by
    rw [Rat.pow_zero, Rat.pow_zero, Rat.pow_zero]
    grind
  | n + 1 => by
    have hbn : b ^ n ≠ 0 := by
      induction n with
      | zero => rw [Rat.pow_zero]; grind
      | succ m ihm =>
        rw [Rat.pow_succ]
        intro h0
        have h1 := congrArg (· * b⁻¹) h0
        rw [Rat.mul_assoc, Rat.mul_inv_cancel b hb, Rat.mul_one, Rat.zero_mul] at h1
        exact ihm h1
    have hinv_mul : ∀ x y : Rat, x ≠ 0 → y ≠ 0 → (x * y)⁻¹ = y⁻¹ * x⁻¹ := by
      intro x y hx hy
      have hxy : x * y ≠ 0 := fun h0 => by
        have h1 := congrArg (· * y⁻¹) h0
        rw [Rat.mul_assoc, Rat.mul_inv_cancel y hy, Rat.mul_one, Rat.zero_mul] at h1
        exact hx h1
      have hp : (x * y) * (y⁻¹ * x⁻¹) = 1 := by
        rw [Rat.mul_assoc x y (y⁻¹ * x⁻¹), ← Rat.mul_assoc y y⁻¹ x⁻¹,
            Rat.mul_inv_cancel y hy, Rat.one_mul, Rat.mul_inv_cancel x hx]
      have h2 := congrArg ((x * y)⁻¹ * ·) hp
      rw [← Rat.mul_assoc, Rat.inv_mul_cancel (x * y) hxy, Rat.one_mul, Rat.mul_one] at h2
      exact h2.symm
    rw [Rat.pow_succ, rat_div_pow a b hb n, Rat.pow_succ, Rat.pow_succ]
    rw [Rat.div_def (a ^ n) (b ^ n), Rat.div_def a b, Rat.div_def (a ^ n * a) (b ^ n * b)]
    rw [hinv_mul (b ^ n) b hbn hb]
    grind

private theorem rat_div_pos {a b : Rat} (ha : 0 < a) (hb : 0 < b) : 0 < a / b := by
  rw [Rat.div_def]
  exact Rat.mul_pos ha (Rat.inv_pos.mpr hb)

private theorem rat_div_nonneg {a b : Rat} (ha : 0 ≤ a) (hb : 0 < b) : 0 ≤ a / b := by
  rw [Rat.div_def]
  exact Rat.mul_nonneg ha (rat_le_of_lt (Rat.inv_pos.mpr hb))

private theorem rat_div_self {a : Rat} (ha : a ≠ 0) : a / a = 1 := by
  rw [Rat.div_def, Rat.mul_inv_cancel a ha]

private theorem rat_add_div (a b c : Rat) : (a + b) / c = a / c + b / c := by
  rw [Rat.div_def, Rat.div_def, Rat.div_def, Rat.add_mul]

private theorem rat_sub_div (a b c : Rat) : (a - b) / c = a / c - b / c := by
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, rat_add_div, Rat.div_def (-b) c,
      Rat.div_def b c, Rat.neg_mul]

private theorem rat_div_mul_cancel (a b : Rat) (hb : b ≠ 0) : (a / b) * b = a := by
  rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel b hb, Rat.mul_one]

private theorem rat_div_lt_div_of_pos_left {a b c : Rat}
    (ha : 0 < a) (hb : 0 < b) (hbc : b < c) : a / c < a / b := by
  have hc : 0 < c := rat_lt_trans hb hbc
  have h1 : a * b < a * c := Rat.mul_lt_mul_of_pos_left hbc ha
  have hinv_b : 0 < b⁻¹ := Rat.inv_pos.mpr hb
  have hinv_c : 0 < c⁻¹ := Rat.inv_pos.mpr hc
  have h2 : (a * b) * (b⁻¹ * c⁻¹) < (a * c) * (b⁻¹ * c⁻¹) :=
    Rat.mul_lt_mul_of_pos_right h1 (Rat.mul_pos hinv_b hinv_c)
  have hb0 : b ≠ 0 := Rat.ne_of_gt hb
  have hc0 : c ≠ 0 := Rat.ne_of_gt hc
  have hlhs : (a * b) * (b⁻¹ * c⁻¹) = a / c := by
    rw [Rat.div_def, ← Rat.mul_assoc, Rat.mul_assoc a b b⁻¹, Rat.mul_inv_cancel b hb0, Rat.mul_one]
  have hrhs : (a * c) * (b⁻¹ * c⁻¹) = a / b := by
    rw [Rat.div_def, Rat.mul_comm b⁻¹ c⁻¹, ← Rat.mul_assoc, Rat.mul_assoc a c c⁻¹, Rat.mul_inv_cancel c hc0, Rat.mul_one]
  rw [hlhs, hrhs] at h2
  exact h2

private theorem rat_le_div_iff_mul_le {a b c : Rat} (hc : 0 < c) :
    a ≤ b / c ↔ a * c ≤ b := by
  have hc0 : c ≠ 0 := Rat.ne_of_gt hc
  constructor
  · intro h
    have h1 := Rat.mul_le_mul_of_nonneg_right h (rat_le_of_lt hc)
    rw [rat_div_mul_cancel b c hc0] at h1
    exact h1
  · intro h
    have hinv : 0 ≤ c⁻¹ := rat_le_of_lt (Rat.inv_pos.mpr hc)
    have h1 := Rat.mul_le_mul_of_nonneg_right h hinv
    rw [Rat.mul_assoc, Rat.mul_inv_cancel c hc0, Rat.mul_one, ← Rat.div_def] at h1
    exact h1

private theorem rat_div_le_iff_le_mul {a b c : Rat} (hc : 0 < c) :
    a / c ≤ b ↔ a ≤ b * c := by
  have hc0 : c ≠ 0 := Rat.ne_of_gt hc
  constructor
  · intro h
    have h1 := Rat.mul_le_mul_of_nonneg_right h (rat_le_of_lt hc)
    rw [rat_div_mul_cancel a c hc0] at h1
    exact h1
  · intro h
    have hinv : 0 ≤ c⁻¹ := rat_le_of_lt (Rat.inv_pos.mpr hc)
    have h1 := Rat.mul_le_mul_of_nonneg_right h hinv
    rw [Rat.mul_assoc, Rat.mul_inv_cancel c hc0, Rat.mul_one, ← Rat.div_def] at h1
    exact h1

private theorem rat_div_lt_div_iff {a b c d : Rat} (hb : 0 < b) (hd : 0 < d) :
    a / b < c / d ↔ a * d < c * b := by
  have hb0 : b ≠ 0 := Rat.ne_of_gt hb
  have hd0 : d ≠ 0 := Rat.ne_of_gt hd
  have hbd : 0 < b * d := Rat.mul_pos hb hd
  constructor
  · intro h
    have h1 := Rat.mul_lt_mul_of_pos_right h hbd
    have hl : (a / b) * (b * d) = a * d := by
      rw [← Rat.mul_assoc, rat_div_mul_cancel a b hb0]
    have hr : (c / d) * (b * d) = c * b := by
      rw [Rat.mul_comm b d, ← Rat.mul_assoc, rat_div_mul_cancel c d hd0]
    rw [hl, hr] at h1
    exact h1
  · intro h
    have hinv : 0 < b⁻¹ * d⁻¹ := Rat.mul_pos (Rat.inv_pos.mpr hb) (Rat.inv_pos.mpr hd)
    have h1 := Rat.mul_lt_mul_of_pos_right h hinv
    have hl : (a * d) * (b⁻¹ * d⁻¹) = a / b := by
      rw [Rat.mul_comm b⁻¹ d⁻¹, ← Rat.mul_assoc, Rat.mul_assoc a d d⁻¹,
          Rat.mul_inv_cancel d hd0, Rat.mul_one, ← Rat.div_def]
    have hr : (c * b) * (b⁻¹ * d⁻¹) = c / d := by
      rw [← Rat.mul_assoc, Rat.mul_assoc c b b⁻¹,
          Rat.mul_inv_cancel b hb0, Rat.mul_one, ← Rat.div_def]
    rw [hl, hr] at h1
    exact h1

/-- Finite sum of natural numbers over `{0, ..., n}`. -/
def sumUpToNat (f : Nat → Nat) : Nat → Nat
  | 0 => f 0
  | n + 1 => sumUpToNat f n + f (n + 1)

/-- Finite sum of rationals over `{0, ..., n}`. -/
def sumUpToRat (f : Nat → Rat) : Nat → Rat
  | 0 => f 0
  | n + 1 => sumUpToRat f n + f (n + 1)

theorem sumUpToRat_le (f g : Nat → Rat) (n : Nat)
    (h : ∀ j, j ≤ n → f j ≤ g j) : sumUpToRat f n ≤ sumUpToRat g n := by
  induction n with
  | zero => exact h 0 (Nat.le_refl 0)
  | succ n ih =>
    simp only [sumUpToRat]
    exact rat_add_le_add
      (ih (fun j hj => h j (Nat.le_trans hj (Nat.le_succ n))))
      (h (n + 1) (Nat.le_refl (n + 1)))

theorem sumUpToRat_mul_right (f : Nat → Rat) (c : Rat) (n : Nat) :
    sumUpToRat (fun j => f j * c) n = sumUpToRat f n * c := by
  induction n with
  | zero => simp [sumUpToRat]
  | succ n ih =>
    simp only [sumUpToRat]
    rw [ih, Rat.add_mul]

theorem sumUpToRat_natCast_div (w : Nat → Nat) (denom : Nat) (n : Nat) :
    sumUpToRat (fun j => (w j : Rat) / (denom : Rat)) n =
      (sumUpToNat w n : Rat) / (denom : Rat) := by
  induction n with
  | zero => simp [sumUpToRat, sumUpToNat]
  | succ n ih =>
    simp only [sumUpToRat, sumUpToNat]
    rw [ih, rat_natCast_add, rat_add_div]

-- ============================================================================
-- 1. Exact 1D Birth-Death R-Loop Harmonic Splitting Identity (Theorem 1)
-- ============================================================================

/-- Cumulative step dissociation-to-forward resistance weight along R-loop states:
    `W_0 = kOff / f_0` and `W_{j+1} = W_j * (b_{j+1} / f_{j+1})`. -/
def stepWeight (kOff : Rat) (f b : Nat → Rat) : Nat → Rat
  | 0 => kOff / f 0
  | j + 1 => stepWeight kOff f b j * (b (j + 1) / f (j + 1))

/-- Prefix series resistance strictly prior to R-loop state `m`:
    `prefixRes 0 = 0` and `prefixRes (j + 1) = prefixRes j + W_j`. -/
def prefixRes (kOff : Rat) (f b : Nat → Rat) : Nat → Rat
  | 0 => 0
  | j + 1 => prefixRes kOff f b j + stepWeight kOff f b j

/-- Total series resistance across `{0, ..., M}` separating PAM binding from cleavage at `M + 1`. -/
def rloopRes (kOff : Rat) (f b : Nat → Rat) (M : Nat) : Rat :=
  prefixRes kOff f b (M + 1)

/-- Cleavage commitment probability as a function of total series resistance `R`. -/
def pclv (R : Rat) : Rat :=
  1 / (1 + R)

/-- Harmonic splitting probability `h(m)` of reaching cleaved product state `M + 1`
    before PAM dissociation from any intermediate R-loop state `m in {0, ..., M + 1}`. -/
def rloopSplitProb (kOff : Rat) (f b : Nat → Rat) (M m : Nat) : Rat :=
  (1 + prefixRes kOff f b m) / (1 + rloopRes kOff f b M)

/-- **Theorem 1 (Exact 1D Birth-Death R-Loop Harmonic Splitting Identity):**
    `rloopSplitProb` satisfies:
    (a) `h 0 = pclv (rloopRes kOff f b M)` at PAM-bound state `0`,
    (b) `h (M + 1) = 1` at the cleaved absorbing boundary `M + 1`,
    (c) `(kOff + f 0) * h 0 = f 0 * h 1` (exact PAM boundary generator balance), and
    (d) `(b (j + 1) + f (j + 1)) * h (j + 1) = b (j + 1) * h j + f (j + 1) * h (j + 2)`
        at every interior R-loop state `m = j + 1`. -/
theorem rloop_splitting_harmonic (kOff : Rat) (f b : Nat → Rat) (M : Nat)
    (hf0 : f 0 ≠ 0)
    (hden : 1 + rloopRes kOff f b M ≠ 0) :
    rloopSplitProb kOff f b M 0 = pclv (rloopRes kOff f b M) ∧
    rloopSplitProb kOff f b M (M + 1) = 1 ∧
    (kOff + f 0) * rloopSplitProb kOff f b M 0 = f 0 * rloopSplitProb kOff f b M 1 ∧
    (∀ j : Nat, f (j + 1) ≠ 0 →
      (b (j + 1) + f (j + 1)) * rloopSplitProb kOff f b M (j + 1) =
        b (j + 1) * rloopSplitProb kOff f b M j + f (j + 1) * rloopSplitProb kOff f b M (j + 2)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [rloopSplitProb, prefixRes, pclv]
    rw [Rat.add_zero]
  · simp only [rloopSplitProb, rloopRes]
    exact rat_div_self hden
  · simp only [rloopSplitProb, prefixRes, stepWeight]
    rw [Rat.zero_add, Rat.add_zero]
    rw [Rat.div_def 1 (1 + rloopRes kOff f b M)]
    rw [Rat.div_def (1 + kOff / f 0) (1 + rloopRes kOff f b M)]
    rw [← Rat.mul_assoc (kOff + f 0) 1 _, Rat.mul_one]
    rw [← Rat.mul_assoc (f 0) (1 + kOff / f 0) _]
    have hnum : f 0 * (1 + kOff / f 0) = kOff + f 0 := by
      rw [Rat.mul_add, Rat.mul_one, Rat.mul_comm (f 0) (kOff / f 0),
          rat_div_mul_cancel kOff (f 0) hf0, Rat.add_comm]
    rw [hnum]
  · intro j hfj
    let D := 1 + rloopRes kOff f b M
    let P := 1 + prefixRes kOff f b j
    let W := stepWeight kOff f b j
    have hstep : stepWeight kOff f b (j + 1) = W * (b (j + 1) / f (j + 1)) := rfl
    have hp1 : 1 + prefixRes kOff f b (j + 1) = P + W := by
      simp only [prefixRes, P, W]
      rw [Rat.add_assoc]
    have hp2 : 1 + prefixRes kOff f b (j + 2) = P + W + W * (b (j + 1) / f (j + 1)) := by
      change 1 + (prefixRes kOff f b (j + 1) + stepWeight kOff f b (j + 1)) = _
      rw [← Rat.add_assoc, hp1, hstep]
    change (b (j + 1) + f (j + 1)) * ((1 + prefixRes kOff f b (j + 1)) / D) =
      b (j + 1) * (P / D) + f (j + 1) * ((1 + prefixRes kOff f b (j + 2)) / D)
    rw [hp1, hp2]
    rw [Rat.div_def (P + W) D, Rat.div_def P D, Rat.div_def (P + W + W * (b (j + 1) / f (j + 1))) D]
    rw [← Rat.mul_assoc (b (j + 1) + f (j + 1)) (P + W) D⁻¹]
    rw [← Rat.mul_assoc (b (j + 1)) P D⁻¹]
    rw [← Rat.mul_assoc (f (j + 1)) (P + W + W * (b (j + 1) / f (j + 1))) D⁻¹]
    rw [← Rat.add_mul]
    have hfw : f (j + 1) * (W * (b (j + 1) / f (j + 1))) = b (j + 1) * W := by
      rw [← Rat.mul_assoc (f (j + 1)) W _, Rat.mul_comm (f (j + 1)) W,
          Rat.mul_assoc W (f (j + 1)) (b (j + 1) / f (j + 1))]
      rw [Rat.mul_comm (f (j + 1)) (b (j + 1) / f (j + 1)),
          rat_div_mul_cancel (b (j + 1)) (f (j + 1)) hfj, Rat.mul_comm]
    have hpoly : (b (j + 1) + f (j + 1)) * (P + W) =
        b (j + 1) * P + f (j + 1) * (P + W + W * (b (j + 1) / f (j + 1))) := by
      rw [Rat.mul_add (f (j + 1)) (P + W) _, hfw]
      grind
    rw [hpoly]

-- ============================================================================
-- 2. Universal Zero-ATP Speed-Specificity Ceiling (Theorem 2)
-- ============================================================================

/-- Cleavage specificity ratio between on-target resistance `R_on` and off-target resistance `R_off`. -/
def specRatio (R_on R_off : Rat) : Rat :=
  pclv R_on / pclv R_off

/-- Fundamental series-resistance specificity identity: `pclv R_on / pclv R_off = (1 + R_off) / (1 + R_on)`. -/
theorem specRatio_eq (R_on R_off : Rat)
    (_hon : 1 + R_on ≠ 0) (hoff : 1 + R_off ≠ 0) :
    specRatio R_on R_off = (1 + R_off) / (1 + R_on) := by
  unfold specRatio pclv
  have h1 : (1 / (1 + R_off)) ≠ 0 := by
    intro h0
    have hm := congrArg (· * (1 + R_off)) h0
    rw [rat_div_mul_cancel 1 (1 + R_off) hoff, Rat.zero_mul] at hm
    exact absurd hm (by decide)
  have hmul : ((1 / (1 + R_on)) / (1 / (1 + R_off))) * (1 / (1 + R_off)) = 1 / (1 + R_on) :=
    rat_div_mul_cancel _ _ h1
  have hrhs : ((1 + R_off) / (1 + R_on)) * (1 / (1 + R_off)) = 1 / (1 + R_on) := by
    rw [Rat.div_def (1 + R_off) (1 + R_on), Rat.div_def 1 (1 + R_off), Rat.one_mul]
    rw [Rat.mul_comm (1 + R_off) (1 + R_on)⁻¹, Rat.mul_assoc (1 + R_on)⁻¹ (1 + R_off) (1 + R_off)⁻¹,
        Rat.mul_inv_cancel (1 + R_off) hoff, Rat.mul_one,
        Rat.div_def 1 (1 + R_on), Rat.one_mul]
  have heq : ((1 / (1 + R_on)) / (1 / (1 + R_off))) * (1 / (1 + R_off)) =
      ((1 + R_off) / (1 + R_on)) * (1 / (1 + R_off)) := by
    rw [hmul, hrhs]
  have hcancel := congrArg (· * (1 / (1 + R_off))⁻¹) heq
  rw [Rat.mul_assoc, Rat.mul_inv_cancel _ h1, Rat.mul_one,
      Rat.mul_assoc, Rat.mul_inv_cancel _ h1, Rat.mul_one] at hcancel
  exact hcancel

/-- **Theorem 2 (Universal Zero-ATP Speed-Specificity Ceiling):**
    Whenever `0 < R_on`, `1 < lam`, `R_on <= R_off`, and `R_off <= lam * R_on`,
    (1) `1 <= specRatio R_on R_off`,
    (2) `specRatio R_on R_off <= 1 + (lam - 1) * (1 - pclv R_on)`,
    (3) `(specRatio R_on R_off - 1) / (lam - 1) + pclv R_on <= 1`, and
    (4) `specRatio R_on R_off < lam` (strictly below the intrinsic thermodynamic ceiling). -/
theorem zero_atp_speed_specificity_ceiling (R_on R_off lam : Rat)
    (hRon : 0 < R_on) (hlam : 1 < lam)
    (hge : R_on ≤ R_off) (hle : R_off ≤ lam * R_on) :
    1 ≤ specRatio R_on R_off ∧
    specRatio R_on R_off ≤ 1 + (lam - 1) * (1 - pclv R_on) ∧
    (specRatio R_on R_off - 1) / (lam - 1) + pclv R_on ≤ 1 ∧
    specRatio R_on R_off < lam := by
  have h1on : 0 < 1 + R_on := by grind
  have h1off : 0 < 1 + R_off := by grind
  have h1on_ne : 1 + R_on ≠ 0 := Rat.ne_of_gt h1on
  have h1off_ne : 1 + R_off ≠ 0 := Rat.ne_of_gt h1off
  have hsr : specRatio R_on R_off = (1 + R_off) / (1 + R_on) :=
    specRatio_eq R_on R_off h1on_ne h1off_ne
  have h1mp : 1 - pclv R_on = R_on / (1 + R_on) := by
    unfold pclv
    have hone : (1 : Rat) = (1 + R_on) / (1 + R_on) := (rat_div_self h1on_ne).symm
    calc 1 - 1 / (1 + R_on)
        = (1 + R_on) / (1 + R_on) - 1 / (1 + R_on) := by rw [← hone]
      _ = ((1 + R_on) - 1) / (1 + R_on) := (rat_sub_div _ _ _).symm
      _ = R_on / (1 + R_on) := by
        have hs : (1 + R_on) - 1 = R_on := by grind
        rw [hs]
  have hlow : 1 ≤ specRatio R_on R_off := by
    rw [hsr, rat_le_div_iff_mul_le h1on, Rat.one_mul]
    grind
  have hceil_id : 1 + (lam - 1) * (1 - pclv R_on) = (1 + lam * R_on) / (1 + R_on) := by
    rw [h1mp]
    have hone : (1 : Rat) = (1 + R_on) / (1 + R_on) := (rat_div_self h1on_ne).symm
    have hmul : (lam - 1) * (R_on / (1 + R_on)) = ((lam - 1) * R_on) / (1 + R_on) := by
      rw [Rat.div_def R_on (1 + R_on), ← Rat.mul_assoc, ← Rat.div_def]
    calc 1 + (lam - 1) * (R_on / (1 + R_on))
        = (1 + R_on) / (1 + R_on) + ((lam - 1) * R_on) / (1 + R_on) := by
          rw [hmul, ← hone]
      _ = ((1 + R_on) + (lam - 1) * R_on) / (1 + R_on) := (rat_add_div _ _ _).symm
      _ = (1 + lam * R_on) / (1 + R_on) := by
        have ha : (1 + R_on) + (lam - 1) * R_on = 1 + lam * R_on := by grind
        rw [ha]
  have hup : specRatio R_on R_off ≤ 1 + (lam - 1) * (1 - pclv R_on) := by
    rw [hceil_id, hsr, rat_div_le_iff_le_mul h1on]
    rw [rat_div_mul_cancel (1 + lam * R_on) (1 + R_on) h1on_ne]
    grind
  have hpareto : (specRatio R_on R_off - 1) / (lam - 1) + pclv R_on ≤ 1 := by
    have hlam_pos : 0 < lam - 1 := by grind
    have hsub : specRatio R_on R_off - 1 ≤ (1 - pclv R_on) * (lam - 1) := by grind
    have hdiv : (specRatio R_on R_off - 1) / (lam - 1) ≤ 1 - pclv R_on :=
      (rat_div_le_iff_le_mul hlam_pos).mpr hsub
    grind
  have hstrict : specRatio R_on R_off < lam := by
    have hp_pos : 0 < pclv R_on := by
      unfold pclv
      exact rat_div_pos (by grind) h1on
    have hlam_pos : 0 < lam - 1 := by grind
    have hlt1 : 1 - pclv R_on < 1 := by grind
    have hmul_lt : (lam - 1) * (1 - pclv R_on) < (lam - 1) * 1 :=
      Rat.mul_lt_mul_of_pos_left hlt1 hlam_pos
    have hbound_lt : 1 + (lam - 1) * (1 - pclv R_on) < lam := by grind
    exact rat_lt_of_le_of_lt hup hbound_lt
  exact ⟨hlow, hup, hpareto, hstrict⟩

-- ============================================================================
-- 3. Positional Tail-Weight Masking & Seed vs. PAM-Distal Asymmetry (Theorem 3)
-- ============================================================================

/-- Cumulative downstream resistance tail weight from step `s` through `M`: `sum_{j = s}^M w_j`. -/
def tailWeight (w : Nat → Rat) (s M : Nat) : Rat :=
  sumUpToRat (fun j => if s ≤ j then w j else 0) M

/-- Off-target total resistance for a single mismatch at position `s >= 1` with forward kinetic
    barrier factor `lam_theta` at step `s - 1` and equilibrium destabilization `lam` on `s .. M`. -/
def mismatchRes (w : Nat → Rat) (M s : Nat) (lam_theta lam : Rat) : Rat :=
  sumUpToRat w M + (lam_theta - 1) * w (s - 1) + (lam - 1) * tailWeight w s M

/-- **Theorem 3A (Exact Positional Specificity Decomposition):**
    Normalized by `R_on = sum_{j=0}^M w_j > 0`, positional specificity increase `S(s) - 1`
    factors into `(1 - pclv R_on)` times the weighted sum of local forward barrier `(lam_theta - 1)`
    and cumulative downstream tail weight `(lam - 1) * tailWeight`. -/
theorem positional_specificity_decomposition (w : Nat → Rat) (M s : Nat) (lam_theta lam : Rat)
    (hRon : 0 < sumUpToRat w M)
    (hRoff : 0 < 1 + mismatchRes w M s lam_theta lam) :
    specRatio (sumUpToRat w M) (mismatchRes w M s lam_theta lam) - 1 =
      (1 - pclv (sumUpToRat w M)) *
        (((lam_theta - 1) * w (s - 1) + (lam - 1) * tailWeight w s M) / sumUpToRat w M) := by
  let R_on := sumUpToRat w M
  let delta := (lam_theta - 1) * w (s - 1) + (lam - 1) * tailWeight w s M
  have h1on : 0 < 1 + R_on := by grind
  have h1on_ne : 1 + R_on ≠ 0 := Rat.ne_of_gt h1on
  have hRon_ne : R_on ≠ 0 := Rat.ne_of_gt hRon
  have hsr : specRatio R_on (mismatchRes w M s lam_theta lam) =
      (1 + mismatchRes w M s lam_theta lam) / (1 + R_on) :=
    specRatio_eq R_on _ h1on_ne (Rat.ne_of_gt hRoff)
  rw [hsr]
  have hm : 1 + mismatchRes w M s lam_theta lam = (1 + R_on) + delta := by
    unfold mismatchRes
    change 1 + (R_on + (lam_theta - 1) * w (s - 1) + (lam - 1) * tailWeight w s M) =
      (1 + R_on) + delta
    unfold delta
    grind
  rw [hm, rat_add_div, rat_div_self h1on_ne]
  have hsub : (1 + delta / (1 + R_on)) - 1 = delta / (1 + R_on) := by grind
  rw [hsub]
  have h1mp : 1 - pclv R_on = R_on / (1 + R_on) := by
    unfold pclv
    have hone : (1 : Rat) = (1 + R_on) / (1 + R_on) := (rat_div_self h1on_ne).symm
    calc 1 - 1 / (1 + R_on)
        = (1 + R_on) / (1 + R_on) - 1 / (1 + R_on) := by rw [← hone]
      _ = ((1 + R_on) - 1) / (1 + R_on) := (rat_sub_div _ _ _).symm
      _ = R_on / (1 + R_on) := by
        have hs : (1 + R_on) - 1 = R_on := by grind
        rw [hs]
  change delta / (1 + R_on) = (1 - pclv R_on) * (delta / R_on)
  rw [h1mp, Rat.div_def R_on (1 + R_on), Rat.div_def delta R_on]
  rw [Rat.mul_comm R_on (1 + R_on)⁻¹, Rat.mul_assoc (1 + R_on)⁻¹ R_on (delta * R_on⁻¹)]
  rw [Rat.mul_comm delta R_on⁻¹, ← Rat.mul_assoc R_on R_on⁻¹ delta,
      Rat.mul_inv_cancel R_on hRon_ne, Rat.one_mul, Rat.mul_comm, ← Rat.div_def]

/-- **Theorem 3B (Seed-to-Distal Monotonic Tail-Weight Decay):**
    For nonnegative step resistance weights `w j >= 0`, moving a mismatch from PAM-proximal
    position `s1` to PAM-distal position `s2` (`s1 <= s2`) monotonically decreases `tailWeight`. -/
theorem tailWeight_antitone (w : Nat → Rat) (M s1 s2 : Nat)
    (hw : ∀ j, j ≤ M → 0 ≤ w j) (hs : s1 ≤ s2) :
    tailWeight w s2 M ≤ tailWeight w s1 M := by
  unfold tailWeight
  apply sumUpToRat_le
  intro j hj
  by_cases h2 : s2 ≤ j
  · have h1 : s1 ≤ j := Nat.le_trans hs h2
    simp [h1, h2]
  · by_cases h1 : s1 ≤ j
    · simp [h1, h2]
      exact hw j hj
    · simp [h1, h2]

-- ============================================================================
-- 4. Conformational HNH Checkpoint Unmasking vs. On-Target Cost (Theorem 4)
-- ============================================================================

/-- **Theorem 4 (Conformational HNH Checkpoint Unmasking Trade-Off):**
    Scaling terminal HNH conformational checkpoint resistance `R_term > 0` by `c > 1`
    (modeling high-fidelity engineered variants `SpCas9-HF1`, `eSpCas9(1.1)`, `HypaCas9`, `SuperFi-Cas9`)
    strictly increases PAM-distal specificity (`S(1) < S(c)`) while strictly decreasing
    on-target cleavage commitment (`pclv(c) < pclv(1)`). -/
theorem hnh_checkpoint_unmasking_tradeoff (R_pre R_term lam c : Rat)
    (hpre : 0 ≤ R_pre) (hterm : 0 < R_term) (hlam : 1 < lam) (hc : 1 < c) :
    specRatio (R_pre + R_term) (R_pre + lam * R_term) <
      specRatio (R_pre + c * R_term) (R_pre + lam * (c * R_term)) ∧
    pclv (R_pre + c * R_term) < pclv (R_pre + R_term) := by
  have hc_pos : 0 < c := by grind
  have hlam_pos : 0 < lam := by grind
  have hcterm : 0 < c * R_term := Rat.mul_pos hc_pos hterm
  have hlt_term : R_term < c * R_term := by
    have h1 := Rat.mul_lt_mul_of_pos_right hc hterm
    rw [Rat.one_mul] at h1
    exact h1
  have hd1 : 0 < 1 + (R_pre + R_term) := by grind
  have hd2 : 0 < 1 + (R_pre + c * R_term) := by grind
  have hn1 : 0 < 1 + (R_pre + lam * R_term) := by
    have hl : 0 < lam * R_term := Rat.mul_pos hlam_pos hterm
    grind
  have hn2 : 0 < 1 + (R_pre + lam * (c * R_term)) := by
    have hlc : 0 < lam * (c * R_term) := Rat.mul_pos hlam_pos hcterm
    grind
  refine ⟨?_, ?_⟩
  · rw [specRatio_eq _ _ (Rat.ne_of_gt hd1) (Rat.ne_of_gt hn1)]
    rw [specRatio_eq _ _ (Rat.ne_of_gt hd2) (Rat.ne_of_gt hn2)]
    rw [rat_div_lt_div_iff hd1 hd2]
    have hdiff_pos : 0 < (1 + R_pre) * ((lam - 1) * ((c - 1) * R_term)) := by
      have hA : 0 < 1 + R_pre := by grind
      have hl1 : 0 < lam - 1 := by grind
      have hc1 : 0 < c - 1 := by grind
      exact Rat.mul_pos hA (Rat.mul_pos hl1 (Rat.mul_pos hc1 hterm))
    have hid : (1 + (R_pre + lam * (c * R_term))) * (1 + (R_pre + R_term)) -
        (1 + (R_pre + lam * R_term)) * (1 + (R_pre + c * R_term)) =
        (1 + R_pre) * ((lam - 1) * ((c - 1) * R_term)) := by
      grind
    grind
  · unfold pclv
    exact rat_div_lt_div_of_pos_left (by grind) hd1 (by grind)

-- ============================================================================
-- 5. Dual-Mismatch Sub-Multiplicative Epistasis Wall (Theorem 5)
-- ============================================================================

/-- **Theorem 5A (Dual-Mismatch Sub-Multiplicative Epistasis for Local Step Barriers):**
    For pre-mismatch resistance `R_pre >= 0` and two local step resistances `W1 > 0, W2 > 0`
    scaled by kinetic barrier factors `lam1 > 1, lam2 > 1` (`R_12 = R_pre + lam1 * W1 + lam2 * W2`),
    the combined specificity satisfies the exact rational deficiency identity
    `S_1 * S_2 - S_12 = ((lam1 - 1) * (lam2 - 1) * W1 * W2) / (1 + R_on)^2 > 0`,
    hence `S_12 < S_1 * S_2` strictly. -/
theorem dual_mismatch_local_submultiplicative (R_pre W1 W2 lam1 lam2 : Rat)
    (hpre : 0 ≤ R_pre) (hW1 : 0 < W1) (hW2 : 0 < W2)
    (hlam1 : 1 < lam1) (hlam2 : 1 < lam2) :
    let R_on := R_pre + W1 + W2
    let R_1 := R_pre + lam1 * W1 + W2
    let R_2 := R_pre + W1 + lam2 * W2
    let R_12 := R_pre + lam1 * W1 + lam2 * W2
    specRatio R_on R_1 * specRatio R_on R_2 - specRatio R_on R_12 =
      (((lam1 - 1) * W1) * ((lam2 - 1) * W2)) / ((1 + R_on) * (1 + R_on)) ∧
    specRatio R_on R_12 < specRatio R_on R_1 * specRatio R_on R_2 := by
  dsimp only
  let R_on := R_pre + W1 + W2
  let d1 := (lam1 - 1) * W1
  let d2 := (lam2 - 1) * W2
  have hd1_pos : 0 < d1 := Rat.mul_pos (by grind) hW1
  have hd2_pos : 0 < d2 := Rat.mul_pos (by grind) hW2
  have hD : 0 < 1 + R_on := by unfold R_on; grind
  have hD_ne : 1 + R_on ≠ 0 := Rat.ne_of_gt hD
  have hR1 : 1 + (R_pre + lam1 * W1 + W2) = (1 + R_on) + d1 := by
    unfold R_on d1; grind
  have hR2 : 1 + (R_pre + W1 + lam2 * W2) = (1 + R_on) + d2 := by
    unfold R_on d2; grind
  have hR12 : 1 + (R_pre + lam1 * W1 + lam2 * W2) = (1 + R_on) + d1 + d2 := by
    unfold R_on d1 d2; grind
  have hs1 : specRatio R_on (R_pre + lam1 * W1 + W2) = 1 + d1 / (1 + R_on) := by
    rw [specRatio_eq _ _ hD_ne (by rw [hR1]; exact Rat.ne_of_gt (by grind))]
    rw [hR1, rat_add_div, rat_div_self hD_ne]
  have hs2 : specRatio R_on (R_pre + W1 + lam2 * W2) = 1 + d2 / (1 + R_on) := by
    rw [specRatio_eq _ _ hD_ne (by rw [hR2]; exact Rat.ne_of_gt (by grind))]
    rw [hR2, rat_add_div, rat_div_self hD_ne]
  have hs12 : specRatio R_on (R_pre + lam1 * W1 + lam2 * W2) =
      1 + d1 / (1 + R_on) + d2 / (1 + R_on) := by
    rw [specRatio_eq _ _ hD_ne (by rw [hR12]; exact Rat.ne_of_gt (by grind))]
    rw [hR12, rat_add_div, rat_add_div, rat_div_self hD_ne]
  have hmul_div : (d1 / (1 + R_on)) * (d2 / (1 + R_on)) = (d1 * d2) / ((1 + R_on) * (1 + R_on)) := by
    have hinv_sq : ((1 + R_on) * (1 + R_on))⁻¹ = (1 + R_on)⁻¹ * (1 + R_on)⁻¹ := by
      have hDD : (1 + R_on) * (1 + R_on) ≠ 0 := Rat.ne_of_gt (Rat.mul_pos hD hD)
      have hp : ((1 + R_on) * (1 + R_on)) * ((1 + R_on)⁻¹ * (1 + R_on)⁻¹) = 1 := by
        rw [Rat.mul_assoc (1 + R_on) (1 + R_on) _, ← Rat.mul_assoc (1 + R_on) (1 + R_on)⁻¹ _,
            Rat.mul_inv_cancel (1 + R_on) hD_ne, Rat.one_mul, Rat.mul_inv_cancel (1 + R_on) hD_ne]
      have h2 := congrArg (((1 + R_on) * (1 + R_on))⁻¹ * ·) hp
      rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ hDD, Rat.one_mul, Rat.mul_one] at h2
      exact h2.symm
    rw [Rat.div_def d1 _, Rat.div_def d2 _, Rat.div_def (d1 * d2) _, hinv_sq]
    grind
  have hid : specRatio R_on (R_pre + lam1 * W1 + W2) * specRatio R_on (R_pre + W1 + lam2 * W2) -
      specRatio R_on (R_pre + lam1 * W1 + lam2 * W2) =
      (d1 * d2) / ((1 + R_on) * (1 + R_on)) := by
    rw [hs1, hs2, hs12]
    grind
  have hpos_def : 0 < (d1 * d2) / ((1 + R_on) * (1 + R_on)) :=
    rat_div_pos (Rat.mul_pos hd1_pos hd2_pos) (Rat.mul_pos hD hD)
  exact ⟨hid, by grind⟩

/-- **Theorem 5B (Pre-Mismatch Dilution Ceiling vs. Cooperative Distal Tail Unmasking):**
    Even when two mismatches compound thermodynamically on a shared downstream tail `R_post > 0`
    (`R_12 = R_pre + lam1 * lam2 * R_post`), early resistance `R_pre >= 0` strictly caps
    `S_12 < lam1 * lam2`, while two individually masked PAM-distal mismatches interact positively
    relative to diluted single-mismatch specificities (`S_1 * S_2 < S_12`). -/
theorem dual_mismatch_tail_epistasis (R_pre R_post lam1 lam2 : Rat)
    (hpre : 0 ≤ R_pre) (hpost : 0 < R_post)
    (hlam1 : 1 < lam1) (hlam2 : 1 < lam2) :
    let R_on := R_pre + R_post
    let R_1 := R_pre + lam1 * R_post
    let R_2 := R_pre + lam2 * R_post
    let R_12 := R_pre + (lam1 * lam2) * R_post
    specRatio R_on R_12 < lam1 * lam2 ∧
    specRatio R_on R_1 * specRatio R_on R_2 < specRatio R_on R_12 := by
  dsimp only
  have hl1_pos : 0 < lam1 := by grind
  have hl2_pos : 0 < lam2 := by grind
  have hl12_gt1 : 1 < lam1 * lam2 := by
    have h1 := Rat.mul_lt_mul_of_pos_left hlam2 hl1_pos
    rw [Rat.mul_one] at h1
    exact rat_lt_trans hlam1 h1
  have hRon_pos : 0 < R_pre + R_post := by grind
  have hle12 : R_pre + (lam1 * lam2) * R_post ≤ (lam1 * lam2) * (R_pre + R_post) := by
    have h1 : 1 * R_pre ≤ (lam1 * lam2) * R_pre :=
      Rat.mul_le_mul_of_nonneg_right (rat_le_of_lt hl12_gt1) hpre
    grind
  have hge12 : R_pre + R_post ≤ R_pre + (lam1 * lam2) * R_post := by
    have h1 : 1 * R_post ≤ (lam1 * lam2) * R_post :=
      Rat.mul_le_mul_of_nonneg_right (rat_le_of_lt hl12_gt1) (rat_le_of_lt hpost)
    grind
  have hceil := (zero_atp_speed_specificity_ceiling (R_pre + R_post)
    (R_pre + (lam1 * lam2) * R_post) (lam1 * lam2) hRon_pos hl12_gt1 hge12 hle12).2.2.2
  let D := 1 + (R_pre + R_post)
  have hD : 0 < D := by unfold D; grind
  have hD_ne : D ≠ 0 := Rat.ne_of_gt hD
  have hDD : 0 < D * D := Rat.mul_pos hD hD
  have hn1 : 1 + (R_pre + lam1 * R_post) ≠ 0 :=
    Rat.ne_of_gt (by have := Rat.mul_pos hl1_pos hpost; grind)
  have hn2 : 1 + (R_pre + lam2 * R_post) ≠ 0 :=
    Rat.ne_of_gt (by have := Rat.mul_pos hl2_pos hpost; grind)
  have hn12 : 1 + (R_pre + (lam1 * lam2) * R_post) ≠ 0 :=
    Rat.ne_of_gt (by have := Rat.mul_pos (Rat.mul_pos hl1_pos hl2_pos) hpost; grind)
  refine ⟨hceil, ?_⟩
  rw [specRatio_eq _ _ hD_ne hn1, specRatio_eq _ _ hD_ne hn2, specRatio_eq _ _ hD_ne hn12]
  have hprod_div : ((1 + (R_pre + lam1 * R_post)) / D) * ((1 + (R_pre + lam2 * R_post)) / D) =
      ((1 + (R_pre + lam1 * R_post)) * (1 + (R_pre + lam2 * R_post))) / (D * D) := by
    have hinv_sq : (D * D)⁻¹ = D⁻¹ * D⁻¹ := by
      have hp : (D * D) * (D⁻¹ * D⁻¹) = 1 := by
        rw [Rat.mul_assoc D D _, ← Rat.mul_assoc D D⁻¹ _,
            Rat.mul_inv_cancel D hD_ne, Rat.one_mul, Rat.mul_inv_cancel D hD_ne]
      have h2 := congrArg ((D * D)⁻¹ * ·) hp
      rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ (Rat.ne_of_gt hDD), Rat.one_mul, Rat.mul_one] at h2
      exact h2.symm
    rw [Rat.div_def _ D, Rat.div_def _ D, Rat.div_def _ (D * D), hinv_sq]
    grind
  rw [hprod_div, rat_div_lt_div_iff hDD hD]
  have hcross_pos : 0 < ((1 + R_pre) * ((lam1 - 1) * ((lam2 - 1) * R_post))) * D :=
    Rat.mul_pos (Rat.mul_pos (by grind) (Rat.mul_pos (by grind) (Rat.mul_pos (by grind) hpost))) hD
  have hnum_id : (1 + (R_pre + (lam1 * lam2) * R_post)) * (D * D) -
      ((1 + (R_pre + lam1 * R_post)) * (1 + (R_pre + lam2 * R_post))) * D =
      ((1 + R_pre) * ((lam1 - 1) * ((lam2 - 1) * R_post))) * D := by
    unfold D
    grind
  grind

-- ============================================================================
-- 6. Base-Editor Single-Edit Bystander Purity Ceiling (Theorem 6)
-- ============================================================================

/-- Division-free homogeneous Bernoulli inequality over `Rat`:
    for `0 <= p` and `0 <= p + d`, `p^m * (p + (m + 1) * d) <= (p + d)^(m + 1)`. -/
private theorem homog_bernoulli (m : Nat) (p d : Rat)
    (hp : 0 ≤ p) (hpd : 0 ≤ p + d) :
    p ^ m * (p + ((m + 1 : Nat) : Rat) * d) ≤ (p + d) ^ (m + 1) := by
  induction m with
  | zero =>
    rw [Rat.pow_zero, Rat.pow_succ, Rat.pow_zero]
    grind
  | succ m ih =>
    have hmul : (p ^ m * (p + ((m + 1 : Nat) : Rat) * d)) * (p + d) ≤
        (p + d) ^ (m + 1) * (p + d) :=
      Rat.mul_le_mul_of_nonneg_right ih hpd
    rw [← Rat.pow_succ (p + d) (m + 1)] at hmul
    have hpm : 0 ≤ p ^ m := rat_pow_nonneg hp m
    have hsq : 0 ≤ ((m + 1 : Nat) : Rat) * (d * d) :=
      Rat.mul_nonneg (rat_natCast_nonneg _) (rat_sq_nonneg d)
    have hle_inner : p * (p + ((m + 2 : Nat) : Rat) * d) ≤
        (p + ((m + 1 : Nat) : Rat) * d) * (p + d) := by
      grind
    have hstep : p ^ (m + 1) * (p + ((m + 2 : Nat) : Rat) * d) ≤
        (p ^ m * (p + ((m + 1 : Nat) : Rat) * d)) * (p + d) := by
      rw [Rat.pow_succ p m, Rat.mul_assoc (p ^ m) p _, Rat.mul_assoc (p ^ m) _ (p + d)]
      exact Rat.mul_le_mul_of_nonneg_left hle_inner hpm
    exact rat_le_trans hstep hmul

/-- Exact theoretical maximum pure single-edit fraction `B^B / (B + 1)^(B + 1)`
    for `B` active-window bystanders evolving at equal per-site conversion rate. -/
def bystanderCeiling (B : Nat) : Rat :=
  ((B : Nat) : Rat) ^ B / ((B + 1 : Nat) : Rat) ^ (B + 1)

/-- Optimal target survival fraction `u* = B / (B + 1)` maximizing `(1 - u) * u^B`. -/
def optimalSurvival (B : Nat) : Rat :=
  ((B : Nat) : Rat) / ((B + 1 : Nat) : Rat)

/-- **Theorem 6A (Polynomial Bystander Purity Inequality for Arbitrary `B : Nat`):**
    For ALL `B : Nat` (including `B = 0` and all `B >= 1`) and all `u in [0, 1]`,
    `(B + 1)^(B + 1) * (1 - u) * u^B <= B^B`. -/
theorem bystander_purity_ceiling_poly (B : Nat) (u : Rat)
    (hu0 : 0 ≤ u) (_hu1 : u ≤ 1) :
    ((B + 1 : Nat) : Rat) ^ (B + 1) * ((1 - u) * u ^ B) ≤ ((B : Nat) : Rat) ^ B := by
  cases B with
  | zero =>
    rw [Rat.pow_zero, Rat.pow_zero, Rat.pow_succ, Rat.pow_zero]
    grind
  | succ m =>
    let B_nat := m + 1
    let B_rat := ((B_nat : Nat) : Rat)
    let Bp1_rat := ((B_nat + 1 : Nat) : Rat)
    have hB_pos : 0 < B_rat := by
      unfold B_rat B_nat
      exact rat_natCast_pos_of_pos (by omega)
    have hBp1_nonneg : 0 ≤ Bp1_rat := rat_natCast_nonneg _
    let p := Bp1_rat * u
    let d := B_rat - Bp1_rat * u
    have hp : 0 ≤ p := Rat.mul_nonneg hBp1_nonneg hu0
    have hpd_eq : p + d = B_rat := by unfold p d; grind
    have hpd : 0 ≤ p + d := by rw [hpd_eq]; exact rat_le_of_lt hB_pos
    have hbern := homog_bernoulli B_nat p d hp hpd
    rw [hpd_eq] at hbern
    have hBp1_cast : Bp1_rat = B_rat + 1 := by unfold Bp1_rat B_rat; grind
    have hlin : p + Bp1_rat * d = Bp1_rat * B_rat * (1 - u) := by
      unfold p d
      grind
    change Bp1_rat ^ (B_nat + 1) * ((1 - u) * u ^ B_nat) ≤ B_rat ^ B_nat
    change p ^ B_nat * (p + Bp1_rat * d) ≤ B_rat ^ (B_nat + 1) at hbern
    rw [hlin] at hbern
    have hlhs : p ^ B_nat * (Bp1_rat * B_rat * (1 - u)) =
        (Bp1_rat ^ (B_nat + 1) * ((1 - u) * u ^ B_nat)) * B_rat := by
      unfold p
      rw [rat_mul_pow Bp1_rat u B_nat, Rat.pow_succ Bp1_rat B_nat]
      grind
    rw [hlhs, Rat.pow_succ B_rat B_nat] at hbern
    have hinv : 0 ≤ B_rat⁻¹ := rat_le_of_lt (Rat.inv_pos.mpr hB_pos)
    have hcancel := Rat.mul_le_mul_of_nonneg_right hbern hinv
    have hB_ne : B_rat ≠ 0 := Rat.ne_of_gt hB_pos
    rw [Rat.mul_assoc, Rat.mul_inv_cancel B_rat hB_ne, Rat.mul_one,
        Rat.mul_assoc, Rat.mul_inv_cancel B_rat hB_ne, Rat.mul_one] at hcancel
    exact hcancel

/-- **Theorem 6B (Exact Rational Bystander Purity Ceiling):**
    For all `B : Nat` and `u in [0, 1]`, `(1 - u) * u^B <= B^B / (B + 1)^(B + 1)`. -/
theorem bystander_purity_ceiling (B : Nat) (u : Rat)
    (hu0 : 0 ≤ u) (hu1 : u ≤ 1) :
    (1 - u) * u ^ B ≤ bystanderCeiling B := by
  unfold bystanderCeiling
  have hBp1_pos : (0 : Rat) < ((B + 1 : Nat) : Rat) :=
    rat_natCast_pos_of_pos (by omega)
  have hpow_pos : 0 < ((B + 1 : Nat) : Rat) ^ (B + 1) := rat_pow_pos hBp1_pos (B + 1)
  rw [rat_le_div_iff_mul_le hpow_pos, Rat.mul_comm]
  exact bystander_purity_ceiling_poly B u hu0 hu1

/-- **Theorem 6C (Sharpness & Exact Attainment at `u* = B / (B + 1)`):**
    `optimalSurvival B` lies in `[0, 1]` and attains `bystanderCeiling B` identically,
    yielding `1/4` (`B = 1`), `4/27` (`B = 2`), and `27/256` (`B = 3`). -/
theorem bystander_purity_attained (B : Nat) :
    0 ≤ optimalSurvival B ∧
    optimalSurvival B ≤ 1 ∧
    (1 - optimalSurvival B) * (optimalSurvival B) ^ B = bystanderCeiling B := by
  unfold optimalSurvival bystanderCeiling
  have hB0 : (0 : Rat) ≤ ((B : Nat) : Rat) := rat_natCast_nonneg B
  have hBp1_pos : (0 : Rat) < ((B + 1 : Nat) : Rat) := rat_natCast_pos_of_pos (by omega)
  have hBp1_ne : ((B + 1 : Nat) : Rat) ≠ 0 := Rat.ne_of_gt hBp1_pos
  have h0 : 0 ≤ ((B : Nat) : Rat) / ((B + 1 : Nat) : Rat) := rat_div_nonneg hB0 hBp1_pos
  have h1 : ((B : Nat) : Rat) / ((B + 1 : Nat) : Rat) ≤ 1 := by
    rw [rat_div_le_iff_le_mul hBp1_pos, Rat.one_mul]
    grind
  have hsub : 1 - ((B : Nat) : Rat) / ((B + 1 : Nat) : Rat) = 1 / ((B + 1 : Nat) : Rat) := by
    have hone : (1 : Rat) = ((B + 1 : Nat) : Rat) / ((B + 1 : Nat) : Rat) :=
      (rat_div_self hBp1_ne).symm
    calc 1 - ((B : Nat) : Rat) / ((B + 1 : Nat) : Rat)
        = ((B + 1 : Nat) : Rat) / ((B + 1 : Nat) : Rat) -
            ((B : Nat) : Rat) / ((B + 1 : Nat) : Rat) := by rw [← hone]
      _ = (((B + 1 : Nat) : Rat) - ((B : Nat) : Rat)) / ((B + 1 : Nat) : Rat) :=
          (rat_sub_div _ _ _).symm
      _ = 1 / ((B + 1 : Nat) : Rat) := by
        have hd : ((B + 1 : Nat) : Rat) - ((B : Nat) : Rat) = 1 := by grind
        rw [hd]
  refine ⟨h0, h1, ?_⟩
  rw [hsub, rat_div_pow _ _ hBp1_ne B]
  have hpow_ne : ((B + 1 : Nat) : Rat) ^ B ≠ 0 :=
    Rat.ne_of_gt (rat_pow_pos hBp1_pos B)
  have hinv_step : (((B + 1 : Nat) : Rat) ^ B * ((B + 1 : Nat) : Rat))⁻¹ =
      ((B + 1 : Nat) : Rat)⁻¹ * (((B + 1 : Nat) : Rat) ^ B)⁻¹ := by
    have hprod_pos : 0 < ((B + 1 : Nat) : Rat) ^ B * ((B + 1 : Nat) : Rat) :=
      Rat.mul_pos (rat_pow_pos hBp1_pos B) hBp1_pos
    have hprod_ne : ((B + 1 : Nat) : Rat) ^ B * ((B + 1 : Nat) : Rat) ≠ 0 :=
      Rat.ne_of_gt hprod_pos
    have hp : (((B + 1 : Nat) : Rat) ^ B * ((B + 1 : Nat) : Rat)) *
        (((B + 1 : Nat) : Rat)⁻¹ * (((B + 1 : Nat) : Rat) ^ B)⁻¹) = 1 := by
      rw [Rat.mul_assoc (((B + 1 : Nat) : Rat) ^ B) ((B + 1 : Nat) : Rat) _,
          ← Rat.mul_assoc ((B + 1 : Nat) : Rat) ((B + 1 : Nat) : Rat)⁻¹ _,
          Rat.mul_inv_cancel _ hBp1_ne, Rat.one_mul, Rat.mul_inv_cancel _ hpow_ne]
    have h2 := congrArg ((((B + 1 : Nat) : Rat) ^ B * ((B + 1 : Nat) : Rat))⁻¹ * ·) hp
    rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ hprod_ne, Rat.one_mul, Rat.mul_one] at h2
    exact h2.symm
  rw [Rat.pow_succ ((B + 1 : Nat) : Rat) B]
  rw [Rat.div_def 1 _, Rat.div_def (((B : Nat) : Rat) ^ B) _,
      Rat.div_def (((B : Nat) : Rat) ^ B) _, hinv_step]
  grind

/-- Explicit closed values of `bystanderCeiling` for `B = 1, 2, 3`: `1/4`, `4/27`, `27/256`. -/
theorem bystander_ceiling_small_values :
    bystanderCeiling 1 = (1 : Rat) / 4 ∧
    bystanderCeiling 2 = (4 : Rat) / 27 ∧
    bystanderCeiling 3 = (27 : Rat) / 256 := by
  unfold bystanderCeiling
  simp only [Rat.pow_succ, Rat.pow_zero]
  grind

-- ============================================================================
-- 7. Distribution-Free Pulsing / Cell-Heterogeneity Invariance (Theorem 7)
-- ============================================================================

/-- Normalized finite probability distribution supported on `{0, ..., N}`. -/
structure FinDist (N : Nat) where
  weight : Nat → Nat
  denom : Nat
  denom_pos : 0 < denom
  norm : sumUpToNat weight N = denom

/-- Expected pure single-edit yield across a heterogeneous cell population or pulsing schedule. -/
def expectedPureYield {N : Nat} (d : FinDist N) (B : Nat) (u : Nat → Rat) : Rat :=
  sumUpToRat (fun i => ((d.weight i : Rat) / (d.denom : Rat)) * ((1 - u i) * (u i) ^ B)) N

/-- **Theorem 7 (Distribution-Free Pulsing & Cell-Heterogeneity Invariance):**
    For EVERY normalized finite probability distribution `d : FinDist N` over cellular exposure
    states `u i in [0, 1]`, the population-averaged pure single-edit yield is bounded above by
    `bystanderCeiling B = B^B / (B + 1)^(B + 1)`. -/
theorem pulsing_heterogeneity_invariance {N : Nat} (d : FinDist N) (B : Nat) (u : Nat → Rat)
    (hu : ∀ i, i ≤ N → 0 ≤ u i ∧ u i ≤ 1) :
    expectedPureYield d B u ≤ bystanderCeiling B := by
  unfold expectedPureYield
  have hden_pos : (0 : Rat) < (d.denom : Rat) := rat_natCast_pos_of_pos d.denom_pos
  have hden_ne : (d.denom : Rat) ≠ 0 := Rat.ne_of_gt hden_pos
  have hle_sum : sumUpToRat
      (fun i => ((d.weight i : Rat) / (d.denom : Rat)) * ((1 - u i) * (u i) ^ B)) N ≤
      sumUpToRat (fun i => ((d.weight i : Rat) / (d.denom : Rat)) * bystanderCeiling B) N := by
    apply sumUpToRat_le
    intro i hi
    have hw_nn : 0 ≤ (d.weight i : Rat) / (d.denom : Rat) :=
      rat_div_nonneg (rat_natCast_nonneg _) hden_pos
    have hpt := bystander_purity_ceiling B (u i) (hu i hi).1 (hu i hi).2
    exact Rat.mul_le_mul_of_nonneg_left hpt hw_nn
  rw [sumUpToRat_mul_right, sumUpToRat_natCast_div, d.norm, rat_div_self hden_ne, Rat.one_mul] at hle_sum
  exact hle_sum

-- ============================================================================
-- 8. Kinetic Narrow-Window Deaminase Gain (Theorem 8)
-- ============================================================================

/-- Stepwise strict decay of the bystander purity ceiling: `bystanderCeiling (B + 1) < bystanderCeiling B`. -/
theorem bystanderCeiling_step_lt (B : Nat) :
    bystanderCeiling (B + 1) < bystanderCeiling B := by
  let u_next := optimalSurvival (B + 1)
  have hatt := bystander_purity_attained (B + 1)
  have hu0 : 0 ≤ u_next := hatt.1
  have hu1 : u_next ≤ 1 := hatt.2.1
  have heq : (1 - u_next) * u_next ^ (B + 1) = bystanderCeiling (B + 1) := hatt.2.2
  have hu_pos : 0 < u_next := by
    unfold u_next optimalSurvival
    exact rat_div_pos (rat_natCast_pos_of_pos (by omega)) (rat_natCast_pos_of_pos (by omega))
  have hu_lt1 : u_next < 1 := by
    unfold u_next optimalSurvival
    have h2 : (0 : Rat) < ((B + 1 + 1 : Nat) : Rat) := rat_natCast_pos_of_pos (by omega)
    have hlt_num : ((B + 1 : Nat) : Rat) < ((B + 1 + 1 : Nat) : Rat) := by grind
    have hinv : 0 < ((B + 1 + 1 : Nat) : Rat)⁻¹ := Rat.inv_pos.mpr h2
    have hm := Rat.mul_lt_mul_of_pos_right hlt_num hinv
    rw [Rat.mul_inv_cancel _ (Rat.ne_of_gt h2), ← Rat.div_def] at hm
    exact hm
  have hterm_pos : 0 < (1 - u_next) * u_next ^ B :=
    Rat.mul_pos (by grind) (rat_pow_pos hu_pos B)
  have hfactor : bystanderCeiling (B + 1) = ((1 - u_next) * u_next ^ B) * u_next := by
    rw [← heq, Rat.pow_succ u_next B, ← Rat.mul_assoc]
  have hstrict : ((1 - u_next) * u_next ^ B) * u_next < ((1 - u_next) * u_next ^ B) * 1 :=
    Rat.mul_lt_mul_of_pos_left hu_lt1 hterm_pos
  rw [Rat.mul_one, ← hfactor] at hstrict
  have hceilB : (1 - u_next) * u_next ^ B ≤ bystanderCeiling B :=
    bystander_purity_ceiling B u_next hu0 hu1
  exact rat_lt_of_lt_of_le hstrict hceilB

/-- **Theorem 8 (Kinetic Narrow-Window Deaminase Strict Purity Gain):**
    Reducing active-window bystander load from `B1` to `B2 < B1` strictly increases the
    maximum achievable pure single-edit fraction (`bystanderCeiling B1 < bystanderCeiling B2`). -/
theorem narrow_window_ceiling_strict_gain {B2 B1 : Nat} (hlt : B2 < B1) :
    bystanderCeiling B1 < bystanderCeiling B2 := by
  induction B1 with
  | zero => omega
  | succ m ih =>
    by_cases heq : B2 = m
    · subst heq
      exact bystanderCeiling_step_lt B2
    · have hlt_m : B2 < m := by omega
      exact rat_lt_trans (bystanderCeiling_step_lt m) (ih hlt_m)

-- ============================================================================
-- 9. Cellular BER/MMR Nickase Repair Partitioning & Selective Excision (Theorem 9)
-- ============================================================================

/-- Effective per-site unedited survival after independent `UNG` base-excision reversion,
    where `q in [0, 1]` is the fraction of deaminated lesions retained as C-to-T transitions. -/
def postBerSurvival (u q : Rat) : Rat :=
  1 - q * (1 - u)

/-- **Theorem 9A (Coordinated Nickase/UGI Strand Partition & Symmetric BER Invariance):**
    (1) If nickase + `UGI` resolves a fraction `p_rep in [0, 1]` of deaminated strands into
        desired transition edits (routing `1 - p_rep` to reversion or `C->G/A` transversion/indel
        byproducts), transition pure single-edit yield satisfies
        `p_rep * ((1 - u) * u^B) <= p_rep * bystanderCeiling B <= bystanderCeiling B`.
    (2) Even under independent site-by-site `UNG` reversion with symmetric retention `q in [0, 1]`
        (which can revert bystander uracils back to wild-type cytosines), the post-repair single-edit
        transition yield `(q * (1 - u)) * (1 - q * (1 - u))^B` still cannot exceed `bystanderCeiling B`. -/
theorem nickase_ugi_repair_partition (B : Nat) (u p_rep q : Rat)
    (hu0 : 0 ≤ u) (hu1 : u ≤ 1)
    (hp0 : 0 ≤ p_rep) (hp1 : p_rep ≤ 1)
    (hq0 : 0 ≤ q) (hq1 : q ≤ 1) :
    p_rep * ((1 - u) * u ^ B) ≤ p_rep * bystanderCeiling B ∧
    p_rep * bystanderCeiling B ≤ bystanderCeiling B ∧
    (q * (1 - u)) * (postBerSurvival u q) ^ B ≤ bystanderCeiling B := by
  have hceil : (1 - u) * u ^ B ≤ bystanderCeiling B :=
    bystander_purity_ceiling B u hu0 hu1
  have hceil_nn : 0 ≤ bystanderCeiling B := by
    unfold bystanderCeiling
    exact rat_div_nonneg
      (rat_pow_nonneg (rat_natCast_nonneg B) B)
      (rat_pow_pos (rat_natCast_pos_of_pos (by omega)) (B + 1))
  have hpart1 : p_rep * ((1 - u) * u ^ B) ≤ p_rep * bystanderCeiling B :=
    Rat.mul_le_mul_of_nonneg_left hceil hp0
  have hpart2 : p_rep * bystanderCeiling B ≤ bystanderCeiling B := by
    have hm := Rat.mul_le_mul_of_nonneg_right hp1 hceil_nn
    rw [Rat.one_mul] at hm
    exact hm
  have h1mu_nn : 0 ≤ 1 - u := by grind
  have hq1mu_nn : 0 ≤ q * (1 - u) := Rat.mul_nonneg hq0 h1mu_nn
  have hq1mu_le1 : q * (1 - u) ≤ 1 := by
    have hm1 : q * (1 - u) ≤ 1 * (1 - u) := Rat.mul_le_mul_of_nonneg_right hq1 h1mu_nn
    grind
  have hu_ber0 : 0 ≤ postBerSurvival u q := by
    unfold postBerSurvival; grind
  have hu_ber1 : postBerSurvival u q ≤ 1 := by
    unfold postBerSurvival; grind
  have hber_id : 1 - postBerSurvival u q = q * (1 - u) := by
    unfold postBerSurvival; grind
  have hpart3 : (q * (1 - u)) * (postBerSurvival u q) ^ B ≤ bystanderCeiling B := by
    rw [← hber_id]
    exact bystander_purity_ceiling B (postBerSurvival u q) hu_ber0 hu_ber1
  exact ⟨hpart1, hpart2, hpart3⟩

/-- **Theorem 9B (Motif/Position-Selective Excision Repair Shifts the Bystander Ceiling):**
    When cellular base-excision repair preferentially excises bystander lesions relative to the
    focal target lesion (`0 <= q_b < q_t <= 1` with `1 / 2 <= q_t`), there exists an achievable
    exposure `u_sel = 1 - 1 / (2 * q_t) in [0, 1]` whose post-repair single-edit purity
    `q_t * (1 - u_sel) * (1 - q_b * (1 - u_sel))` strictly exceeds the symmetric `B = 1`
    ceiling `bystanderCeiling 1 = 1 / 4` by exact excess `(q_t - q_b) / (4 * q_t) > 0`. -/
theorem selective_excision_bystander_shift (q_t q_b : Rat)
    (hqt_half : (1 : Rat) / 2 ≤ q_t) (_hqt_le1 : q_t ≤ 1)
    (_hqb0 : 0 ≤ q_b) (hqb_lt : q_b < q_t) :
    let u_sel := 1 - 1 / (2 * q_t)
    0 ≤ u_sel ∧
    u_sel ≤ 1 ∧
    q_t * (1 - u_sel) * (1 - q_b * (1 - u_sel)) - bystanderCeiling 1 =
      (q_t - q_b) / (4 * q_t) ∧
    bystanderCeiling 1 < q_t * (1 - u_sel) * (1 - q_b * (1 - u_sel)) := by
  dsimp only
  have hqt_pos : 0 < q_t := by grind
  have h2qt_pos : 0 < 2 * q_t := by grind
  have h2qt_ne : 2 * q_t ≠ 0 := Rat.ne_of_gt h2qt_pos
  have h2qt_ge1 : (1 : Rat) ≤ 2 * q_t := by grind
  have hdiv_le1 : 1 / (2 * q_t) ≤ 1 := by
    rw [rat_div_le_iff_le_mul h2qt_pos, Rat.one_mul]
    exact h2qt_ge1
  have hdiv_pos : 0 < 1 / (2 * q_t) := rat_div_pos (by grind) h2qt_pos
  have hu0 : 0 ≤ 1 - 1 / (2 * q_t) := by grind
  have hu1 : 1 - 1 / (2 * q_t) ≤ 1 := by grind
  have h1mu : 1 - (1 - 1 / (2 * q_t)) = 1 / (2 * q_t) := by grind
  have hqt_mul : q_t * (1 / (2 * q_t)) = (1 : Rat) / 2 := by
    have h4 : (2 * q_t) * ((1 : Rat) / 2) = q_t := by grind
    have hm : (q_t * (1 / (2 * q_t))) * (2 * q_t) = ((1 : Rat) / 2) * (2 * q_t) := by
      rw [Rat.mul_assoc, rat_div_mul_cancel 1 (2 * q_t) h2qt_ne, Rat.mul_one]
      grind
    have hc := congrArg (· * (2 * q_t)⁻¹) hm
    rw [Rat.mul_assoc, Rat.mul_inv_cancel _ h2qt_ne, Rat.mul_one,
        Rat.mul_assoc, Rat.mul_inv_cancel _ h2qt_ne, Rat.mul_one] at hc
    exact hc
  have hc1 : bystanderCeiling 1 = (1 : Rat) / 4 := bystander_ceiling_small_values.1
  have h4qt_pos : 0 < 4 * q_t := by grind
  have h4qt_ne : 4 * q_t ≠ 0 := Rat.ne_of_gt h4qt_pos
  have hexcess : q_t * (1 - (1 - 1 / (2 * q_t))) * (1 - q_b * (1 - (1 - 1 / (2 * q_t)))) -
      bystanderCeiling 1 = (q_t - q_b) / (4 * q_t) := by
    rw [h1mu, hqt_mul, hc1]
    have hqb_term : q_b * (1 / (2 * q_t)) = q_b / (2 * q_t) := by
      rw [Rat.div_def 1 (2 * q_t), ← Rat.mul_assoc, Rat.mul_one, ← Rat.div_def]
    rw [hqb_term]
    have hm : (((1 : Rat) / 2) * (1 - q_b / (2 * q_t)) - (1 : Rat) / 4) * (4 * q_t) =
        ((q_t - q_b) / (4 * q_t)) * (4 * q_t) := by
      rw [rat_div_mul_cancel (q_t - q_b) (4 * q_t) h4qt_ne]
      have hsplit : (4 : Rat) * q_t = (2 * q_t) * 2 := by grind
      have hq2 : (q_b / (2 * q_t)) * (4 * q_t) = 2 * q_b := by
        rw [hsplit, ← Rat.mul_assoc, rat_div_mul_cancel q_b (2 * q_t) h2qt_ne]
        grind
      have hexp : (((1 : Rat) / 2) * (1 - q_b / (2 * q_t)) - (1 : Rat) / 4) * (4 * q_t) =
          2 * q_t - ((1 : Rat) / 2) * ((q_b / (2 * q_t)) * (4 * q_t)) - q_t := by
        grind
      rw [hexp, hq2]
      grind
    have hc := congrArg (· * (4 * q_t)⁻¹) hm
    rw [Rat.mul_assoc, Rat.mul_inv_cancel _ h4qt_ne, Rat.mul_one,
        Rat.mul_assoc, Rat.mul_inv_cancel _ h4qt_ne, Rat.mul_one] at hc
    exact hc
  have hpos_ex : 0 < (q_t - q_b) / (4 * q_t) := rat_div_pos (by grind) h4qt_pos
  exact ⟨hu0, hu1, hexcess, by grind⟩

-- ============================================================================
-- 10. ATP-Driven Chromatin Remodeling vs. Passive Nucleosome Breathing (Theorem 10)
-- ============================================================================

/-- Net cleavage commitment probability across a 2-stage cascade with thermal R-loop resistance
    `R1` followed by an irreversible ATP-driven chromatin/helicase eviction branch of ratio `r_ev`. -/
def atpCascadePclv (R1 r_ev : Rat) : Rat :=
  1 / ((1 + R1) * (1 + r_ev))

/-- Two-stage cleavage specificity ratio when both R-loop unzipping (`R1`) and ATP-driven
    remodeler eviction (`r_ev`) discriminate against a mismatch by factor `lam > 1`. -/
def atpCascadeSpec (R1 r_ev lam : Rat) : Rat :=
  atpCascadePclv R1 r_ev / atpCascadePclv (lam * R1) (lam * r_ev)

/-- **Theorem 10A (Irreversible ATP-Driven Chromatin Eviction Breaks the Zero-ATP Ceiling):**
    Whenever `0 < R1`, `0 < r_ev` (`Delta_mu_ATP > 0`), and `1 < lam`:
    (1) `atpCascadeSpec R1 r_ev lam = ((1 + lam * R1) * (1 + lam * r_ev)) / ((1 + R1) * (1 + r_ev))`,
    (2) `atpCascadeSpec` strictly exceeds the universal zero-ATP speed-specificity ceiling at the
        exact same on-target commitment `p_on = atpCascadePclv R1 r_ev`, with rational excess
        `atpCascadeSpec - (1 + (lam - 1) * (1 - p_on)) = (lam * (lam - 1) * R1 * r_ev) / ((1 + R1) * (1 + r_ev)) > 0`,
    (3) `atpCascadeSpec` is bounded above by the 2-stage quadratic Hopfield limit `lam^2`, and
    (4) whenever `1 < lam * R1 * r_ev`, `lam < atpCascadeSpec R1 r_ev lam` (exceeding the absolute
        single-stage equilibrium thermodynamic limit `lam`). -/
theorem atp_chromatin_remodeler_breaks_zero_atp_ceiling (R1 r_ev lam : Rat)
    (hR1 : 0 < R1) (hrev : 0 < r_ev) (hlam : 1 < lam) :
    let p_on := atpCascadePclv R1 r_ev
    let S_atp := atpCascadeSpec R1 r_ev lam
    S_atp = ((1 + lam * R1) * (1 + lam * r_ev)) / ((1 + R1) * (1 + r_ev)) ∧
    S_atp - (1 + (lam - 1) * (1 - p_on)) =
      (lam * (lam - 1) * R1 * r_ev) / ((1 + R1) * (1 + r_ev)) ∧
    1 + (lam - 1) * (1 - p_on) < S_atp ∧
    S_atp < lam * lam ∧
    (1 < lam * R1 * r_ev → lam < S_atp) := by
  dsimp only
  have hlam_pos : 0 < lam := by grind
  have hD1 : 0 < 1 + R1 := by grind
  have hD2 : 0 < 1 + r_ev := by grind
  have hD : 0 < (1 + R1) * (1 + r_ev) := Rat.mul_pos hD1 hD2
  have hD_ne : (1 + R1) * (1 + r_ev) ≠ 0 := Rat.ne_of_gt hD
  have hN1 : 0 < 1 + lam * R1 := by have := Rat.mul_pos hlam_pos hR1; grind
  have hN2 : 0 < 1 + lam * r_ev := by have := Rat.mul_pos hlam_pos hrev; grind
  have hN : 0 < (1 + lam * R1) * (1 + lam * r_ev) := Rat.mul_pos hN1 hN2
  have hN_ne : (1 + lam * R1) * (1 + lam * r_ev) ≠ 0 := Rat.ne_of_gt hN
  let Reff_on := R1 + r_ev + R1 * r_ev
  let Reff_off := lam * R1 + lam * r_ev + (lam * R1) * (lam * r_ev)
  have hReff_on : 1 + Reff_on = (1 + R1) * (1 + r_ev) := by unfold Reff_on; grind
  have hReff_off : 1 + Reff_off = (1 + lam * R1) * (1 + lam * r_ev) := by unfold Reff_off; grind
  have hpon_eq : atpCascadePclv R1 r_ev = pclv Reff_on := by
    unfold atpCascadePclv pclv
    rw [hReff_on]
  have hpoff_eq : atpCascadePclv (lam * R1) (lam * r_ev) = pclv Reff_off := by
    unfold atpCascadePclv pclv
    rw [hReff_off]
  have hS_eq : atpCascadeSpec R1 r_ev lam =
      ((1 + lam * R1) * (1 + lam * r_ev)) / ((1 + R1) * (1 + r_ev)) := by
    unfold atpCascadeSpec
    rw [hpon_eq, hpoff_eq]
    change specRatio Reff_on Reff_off = _
    rw [specRatio_eq Reff_on Reff_off (by rw [hReff_on]; exact hD_ne) (by rw [hReff_off]; exact hN_ne)]
    rw [hReff_off, hReff_on]
  have h1mp : 1 - atpCascadePclv R1 r_ev = Reff_on / ((1 + R1) * (1 + r_ev)) := by
    unfold atpCascadePclv
    have hone : (1 : Rat) = ((1 + R1) * (1 + r_ev)) / ((1 + R1) * (1 + r_ev)) :=
      (rat_div_self hD_ne).symm
    calc 1 - 1 / ((1 + R1) * (1 + r_ev))
        = ((1 + R1) * (1 + r_ev)) / ((1 + R1) * (1 + r_ev)) -
            1 / ((1 + R1) * (1 + r_ev)) := by rw [← hone]
      _ = (((1 + R1) * (1 + r_ev)) - 1) / ((1 + R1) * (1 + r_ev)) :=
          (rat_sub_div _ _ _).symm
      _ = Reff_on / ((1 + R1) * (1 + r_ev)) := by
        have hs : ((1 + R1) * (1 + r_ev)) - 1 = Reff_on := by unfold Reff_on; grind
        rw [hs]
  have hzero_ceil : 1 + (lam - 1) * (1 - atpCascadePclv R1 r_ev) =
      (1 + lam * Reff_on) / ((1 + R1) * (1 + r_ev)) := by
    rw [h1mp]
    have hone : (1 : Rat) = ((1 + R1) * (1 + r_ev)) / ((1 + R1) * (1 + r_ev)) :=
      (rat_div_self hD_ne).symm
    have hm : (lam - 1) * (Reff_on / ((1 + R1) * (1 + r_ev))) =
        ((lam - 1) * Reff_on) / ((1 + R1) * (1 + r_ev)) := by
      rw [Rat.div_def Reff_on _, ← Rat.mul_assoc, ← Rat.div_def]
    rw [hm]
    calc 1 + ((lam - 1) * Reff_on) / ((1 + R1) * (1 + r_ev))
        = ((1 + R1) * (1 + r_ev)) / ((1 + R1) * (1 + r_ev)) +
            ((lam - 1) * Reff_on) / ((1 + R1) * (1 + r_ev)) := by rw [← hone]
      _ = (((1 + R1) * (1 + r_ev)) + (lam - 1) * Reff_on) / ((1 + R1) * (1 + r_ev)) :=
          (rat_add_div _ _ _).symm
      _ = (1 + lam * Reff_on) / ((1 + R1) * (1 + r_ev)) := by
        have ha : ((1 + R1) * (1 + r_ev)) + (lam - 1) * Reff_on = 1 + lam * Reff_on := by
          unfold Reff_on; grind
        rw [ha]
  have hexcess : atpCascadeSpec R1 r_ev lam - (1 + (lam - 1) * (1 - atpCascadePclv R1 r_ev)) =
      (lam * (lam - 1) * R1 * r_ev) / ((1 + R1) * (1 + r_ev)) := by
    rw [hS_eq, hzero_ceil, ← rat_sub_div]
    have hnum : ((1 + lam * R1) * (1 + lam * r_ev)) - (1 + lam * Reff_on) =
        lam * (lam - 1) * R1 * r_ev := by
      unfold Reff_on; grind
    rw [hnum]
  have hex_pos : 0 < (lam * (lam - 1) * R1 * r_ev) / ((1 + R1) * (1 + r_ev)) := by
    have hnum_pos : 0 < lam * (lam - 1) * R1 * r_ev :=
      Rat.mul_pos (Rat.mul_pos (Rat.mul_pos hlam_pos (by grind)) hR1) hrev
    exact rat_div_pos hnum_pos hD
  have hlt_quad : atpCascadeSpec R1 r_ev lam < lam * lam := by
    rw [hS_eq]
    have hinv : 0 < ((1 + R1) * (1 + r_ev))⁻¹ := Rat.inv_pos.mpr hD
    have hdiff_q : (lam * lam) * ((1 + R1) * (1 + r_ev)) - ((1 + lam * R1) * (1 + lam * r_ev)) =
        (lam * lam - 1) + (lam * (lam - 1)) * (R1 + r_ev) := by grind
    have hlam2_gt1 : 1 < lam * lam := by
      have h1 := Rat.mul_lt_mul_of_pos_left hlam hlam_pos
      rw [Rat.mul_one] at h1
      exact rat_lt_trans hlam h1
    have hpos_q : 0 < (lam * lam - 1) + (lam * (lam - 1)) * (R1 + r_ev) := by
      have hp2 : 0 < (lam * (lam - 1)) * (R1 + r_ev) :=
        Rat.mul_pos (Rat.mul_pos hlam_pos (by grind)) (by grind)
      grind
    have hnum_lt : (1 + lam * R1) * (1 + lam * r_ev) < (lam * lam) * ((1 + R1) * (1 + r_ev)) := by
      grind
    have hm := Rat.mul_lt_mul_of_pos_right hnum_lt hinv
    rw [Rat.mul_assoc (lam * lam) _ _, Rat.mul_inv_cancel _ hD_ne, Rat.mul_one, ← Rat.div_def] at hm
    exact hm
  have hgt_lam : 1 < lam * R1 * r_ev → lam < atpCascadeSpec R1 r_ev lam := by
    intro hprod
    rw [hS_eq]
    have hinv : 0 < ((1 + R1) * (1 + r_ev))⁻¹ := Rat.inv_pos.mpr hD
    have hdiff_l : ((1 + lam * R1) * (1 + lam * r_ev)) - lam * ((1 + R1) * (1 + r_ev)) =
        (lam - 1) * (lam * R1 * r_ev - 1) := by grind
    have hpos_l : 0 < (lam - 1) * (lam * R1 * r_ev - 1) :=
      Rat.mul_pos (by grind) (by grind)
    have hnum_gt : lam * ((1 + R1) * (1 + r_ev)) < (1 + lam * R1) * (1 + lam * r_ev) := by
      grind
    have hm := Rat.mul_lt_mul_of_pos_right hnum_gt hinv
    rw [Rat.mul_assoc lam _ _, Rat.mul_inv_cancel _ hD_ne, Rat.mul_one, ← Rat.div_def] at hm
    exact hm
  exact ⟨hS_eq, hexcess, by grind, hlt_quad, hgt_lam⟩

/-- **Theorem 10B (Passive Equilibrium Nucleosome Breathing Obeys the Zero-ATP Ceiling):**
    Passive nucleosomal wrapping (`0 < K_unwrap < 1`, `Delta_mu_ATP = 0`) scales thermal R-loop
    access resistance `R -> R / K_unwrap` identically across matched and mismatched targets; this
    conformational gating strictly increases specificity while reducing on-target commitment,
    yet remains strictly confined below the single-stage zero-ATP ceiling `1 + (lam - 1)*(1 - p_nuc) < lam`. -/
theorem passive_nucleosome_breathing_zero_atp_bound (R_on K_unwrap lam : Rat)
    (hRon : 0 < R_on) (hK0 : 0 < K_unwrap) (hK1 : K_unwrap < 1) (hlam : 1 < lam) :
    let R_nuc_on := R_on / K_unwrap
    let R_nuc_off := (lam * R_on) / K_unwrap
    specRatio R_on (lam * R_on) < specRatio R_nuc_on R_nuc_off ∧
    pclv R_nuc_on < pclv R_on ∧
    specRatio R_nuc_on R_nuc_off ≤ 1 + (lam - 1) * (1 - pclv R_nuc_on) ∧
    specRatio R_nuc_on R_nuc_off < lam := by
  dsimp only
  let c := 1 / K_unwrap
  have hc_gt1 : 1 < c := by
    unfold c
    have hinv : 0 < K_unwrap⁻¹ := Rat.inv_pos.mpr hK0
    have hm := Rat.mul_lt_mul_of_pos_right hK1 hinv
    rw [Rat.mul_inv_cancel _ (Rat.ne_of_gt hK0), Rat.one_mul] at hm
    rw [Rat.div_def, Rat.one_mul]
    exact hm
  have hrew_on : R_on / K_unwrap = c * R_on := by
    unfold c
    rw [Rat.div_def 1 K_unwrap, Rat.div_def R_on K_unwrap, Rat.one_mul, Rat.mul_comm]
  have hrew_off : (lam * R_on) / K_unwrap = lam * (c * R_on) := by
    unfold c
    rw [Rat.div_def 1 K_unwrap, Rat.div_def (lam * R_on) K_unwrap, Rat.one_mul]
    grind
  rw [hrew_on, hrew_off]
  have htr := hnh_checkpoint_unmasking_tradeoff 0 R_on lam c (by grind) hRon hlam hc_gt1
  rw [Rat.zero_add, Rat.zero_add, Rat.zero_add, Rat.zero_add] at htr
  have hRon_nuc : 0 < c * R_on := Rat.mul_pos (by grind) hRon
  have hge : c * R_on ≤ lam * (c * R_on) := by
    have h1 := Rat.mul_le_mul_of_nonneg_right (rat_le_of_lt hlam) (rat_le_of_lt hRon_nuc)
    rw [Rat.one_mul] at h1
    exact h1
  have hceil := zero_atp_speed_specificity_ceiling (c * R_on) (lam * (c * R_on)) lam
    hRon_nuc hlam hge (Rat.le_refl)
  exact ⟨htr.1, htr.2, hceil.2.1, hceil.2.2.2⟩

end CrisprZeroAtpBounds

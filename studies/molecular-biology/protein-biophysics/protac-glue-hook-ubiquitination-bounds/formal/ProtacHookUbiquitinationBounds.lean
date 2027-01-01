/-!
# Formal Machine-Verified Biophysical & Kinetic Theorems for Targeted Protein Degradation
## Exact 3-Body Hook-Effect Duality, Covalent-Side Asymmetry & Processive Ubiquitination Proofreading Bounds

Theorems certified:
1. `three_body_elimination_law` — Exact conservation-free 3-body elimination identity.
2. `phi_log_inversion_symmetry`, `phi_global_min_iff`, `ternary_peak_two_body_reduction` — Hook-effect log-inversion duality & universal peak `d* = sqrt(Kp * Ke)`.
3. `unconditional_high_dose_hook_collapse` — Exact 3-species high-dose hyperbolic Hook decay.
4. `cooperativity_ternary_monotonicity`, `cooperativity_window_expansion` — Cooperativity monotonicity & Hook dynamic-range expansion.
5. `covalent_target_stoichiometric_trap`, `covalent_e3_hook_elimination` — Target-covalent `TON <= 1` trap vs. E3-covalent Hook elimination.
6. `processive_ubiquitin_proofreading_amplification` — Super-linear `N`-step ubiquitin chain proofreading.
7. `sabatier_catalytic_turnover_volcano`, `sabatier_hyperstabilization_decay` — General-`N` Sabatier off-rate volcano via strict rational Bernoulli inequality.
8. `binary_occupancy_self_antagonism` — High-dose warhead saturation vs. distal scaffolding signaling rebound.
9. `intracellular_efflux_peak_shift_invariance`, `bRo5_solubility_efflux_clipping` — Two-compartment passive/active efflux (`ABCB1`/`P-gp`) extracellular peak shift `(R_eff / f_u) * sqrt(Kp * Ke)`, dynamic-range invariance, and Beyond-Rule-of-5 solubility–efflux `Dmax` clipping wall.
10. `chameleonic_membrane_folding_efflux_rescue` — Chameleonic intramolecular H-bond membrane folding lowers efflux asymmetry `R_eff` and rescues extracellular `DC50` at invariant aqueous `(Kp, Ke, alpha)`.
-/

namespace ProtacHookUbiquitinationBounds

/-! ## Foundational Rational & Power Helpers (Pure Lean 4 Core) -/

/-- Recursive natural-number embedding into `Rat`. -/
def natRat : Nat → Rat
  | 0 => 0
  | n + 1 => natRat n + 1

/-- Recursive natural-number exponentiation on `Rat`. -/
def ratPow (x : Rat) : Nat → Rat
  | 0 => 1
  | n + 1 => x * ratPow x n

private theorem rat_lt_trans {a b c : Rat} (h1 : a < b) (h2 : b < c) : a < c := by
  grind

private theorem rat_le_of_lt {a b : Rat} (h : a < b) : a ≤ b := by
  grind

private theorem rat_lt_of_le_of_lt {a b c : Rat} (h1 : a ≤ b) (h2 : b < c) : a < c := by
  grind

private theorem rat_lt_of_lt_of_le {a b c : Rat} (h1 : a < b) (h2 : b ≤ c) : a < c := by
  grind

private theorem rat_le_trans {a b c : Rat} (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c := by
  grind

private theorem rat_mul_ne_zero {a b : Rat} (ha : a ≠ 0) (hb : b ≠ 0) : a * b ≠ 0 := fun h => by
  have h1 := congrArg (· * b⁻¹) h
  rw [Rat.mul_assoc, Rat.mul_inv_cancel b hb, Rat.mul_one, Rat.zero_mul] at h1
  exact ha h1

private theorem rat_inv_ne_zero {a : Rat} (ha : a ≠ 0) : a⁻¹ ≠ 0 := fun h => by
  have h1 : a * a⁻¹ = a * 0 := congrArg (a * ·) h
  rw [Rat.mul_inv_cancel a ha, Rat.mul_zero] at h1
  exact absurd h1 (by decide)

private theorem rat_inv_inv {a : Rat} (ha : a ≠ 0) : (a⁻¹)⁻¹ = a := by
  have hia : a⁻¹ ≠ 0 := rat_inv_ne_zero ha
  have h1 : (a⁻¹)⁻¹ * a⁻¹ = 1 := Rat.inv_mul_cancel a⁻¹ hia
  have h2 := congrArg (· * a) h1
  rw [Rat.mul_assoc, Rat.inv_mul_cancel a ha, Rat.mul_one, Rat.one_mul] at h2
  exact h2

private theorem rat_mul_inv {a b : Rat} (ha : a ≠ 0) (hb : b ≠ 0) : (a * b)⁻¹ = b⁻¹ * a⁻¹ := by
  have hab : a * b ≠ 0 := rat_mul_ne_zero ha hb
  have hprod : (a * b) * (b⁻¹ * a⁻¹) = 1 := by
    rw [Rat.mul_assoc a b (b⁻¹ * a⁻¹), ← Rat.mul_assoc b b⁻¹ a⁻¹,
        Rat.mul_inv_cancel b hb, Rat.one_mul, Rat.mul_inv_cancel a ha]
  have h2 := congrArg ((a * b)⁻¹ * ·) hprod
  rw [← Rat.mul_assoc, Rat.inv_mul_cancel (a * b) hab, Rat.one_mul, Rat.mul_one] at h2
  exact h2.symm

private theorem rat_div_pos {a b : Rat} (ha : 0 < a) (hb : 0 < b) : 0 < a / b := by
  rw [Rat.div_def]
  exact Rat.mul_pos ha (Rat.inv_pos.mpr hb)

private theorem rat_div_nonneg {a b : Rat} (ha : 0 ≤ a) (hb : 0 < b) : 0 ≤ a / b := by
  rw [Rat.div_def]
  exact Rat.mul_nonneg ha (rat_le_of_lt (Rat.inv_pos.mpr hb))

private theorem rat_div_mul_cancel {a b : Rat} (hb : b ≠ 0) : (a / b) * b = a := by
  rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel b hb, Rat.mul_one]

private theorem rat_mul_div_cancel_right {a b : Rat} (hb : b ≠ 0) : (a * b) / b = a := by
  rw [Rat.div_def, Rat.mul_assoc, Rat.mul_inv_cancel b hb, Rat.mul_one]

private theorem rat_mul_div_cancel_left {a b : Rat} (ha : a ≠ 0) : (a * b) / a = b := by
  rw [Rat.mul_comm a b]
  exact rat_mul_div_cancel_right ha

private theorem rat_div_self {a : Rat} (ha : a ≠ 0) : a / a = 1 := by
  rw [Rat.div_def, Rat.mul_inv_cancel a ha]

private theorem rat_add_div (a b c : Rat) : (a + b) / c = a / c + b / c := by
  rw [Rat.div_def, Rat.div_def, Rat.div_def, Rat.add_mul]

private theorem rat_div_div_self {a b : Rat} (ha : a ≠ 0) (hb : b ≠ 0) : a / (a / b) = b := by
  rw [Rat.div_def a b, Rat.div_def a (a * b⁻¹),
      rat_mul_inv ha (rat_inv_ne_zero hb),
      rat_inv_inv hb,
      Rat.mul_comm b a⁻¹,
      ← Rat.mul_assoc a a⁻¹ b,
      Rat.mul_inv_cancel a ha,
      Rat.one_mul]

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

private theorem rat_div_lt_div_of_pos_right {a b c : Rat}
    (hc : 0 < c) (hab : a < b) : a / c < b / c := by
  rw [Rat.div_def, Rat.div_def]
  exact Rat.mul_lt_mul_of_pos_right hab (Rat.inv_pos.mpr hc)

private theorem rat_div_le_div_of_pos_right {a b c : Rat}
    (hc : 0 < c) (hab : a ≤ b) : a / c ≤ b / c := by
  rw [Rat.div_def, Rat.div_def]
  exact Rat.mul_le_mul_of_nonneg_right hab (rat_le_of_lt (Rat.inv_pos.mpr hc))

private theorem rat_eq_of_mul_right_cancel {a b c : Rat} (hc : c ≠ 0) (h : a * c = b * c) : a = b := by
  have h1 := congrArg (· * c⁻¹) h
  rw [Rat.mul_assoc, Rat.mul_inv_cancel c hc, Rat.mul_one,
      Rat.mul_assoc, Rat.mul_inv_cancel c hc, Rat.mul_one] at h1
  exact h1

private theorem rat_neg_mul_neg (x y : Rat) : (-x) * (-y) = x * y := by
  have hm1 : x * (y + -y) = 0 := by
    have hz : y + -y = 0 := by grind
    rw [hz, Rat.mul_zero]
  have hm2 : (-x) * (y + -y) = 0 := by
    have hz : y + -y = 0 := by grind
    rw [hz, Rat.mul_zero]
  have hm3 : (x + -x) * y = 0 := by
    have hz : x + -x = 0 := by grind
    rw [hz, Rat.zero_mul]
  rw [Rat.mul_add] at hm1 hm2
  rw [Rat.add_mul] at hm3
  grind

private theorem rat_sq_nonneg (x : Rat) : 0 ≤ x * x := by
  by_cases hx : 0 ≤ x
  · exact Rat.mul_nonneg hx hx
  · have hnx : 0 ≤ -x := by grind
    have h1 : 0 ≤ (-x) * (-x) := Rat.mul_nonneg hnx hnx
    rw [rat_neg_mul_neg] at h1
    exact h1

private theorem rat_sq_pos_of_ne_zero {x : Rat} (hx : x ≠ 0) : 0 < x * x := by
  by_cases hpos : 0 < x
  · exact Rat.mul_pos hpos hpos
  · have hneg : 0 < -x := by grind
    have h1 : 0 < (-x) * (-x) := Rat.mul_pos hneg hneg
    rw [rat_neg_mul_neg] at h1
    exact h1

private theorem rat_sq_eq_zero_iff (x : Rat) : x * x = 0 ↔ x = 0 := by
  constructor
  · intro h
    by_cases hx : x = 0
    · exact hx
    · have hpos : 0 < x * x := rat_sq_pos_of_ne_zero hx
      grind
  · intro h
    rw [h, Rat.zero_mul]

private theorem rat_ring_expand_sub_sq (a b : Rat) :
    (a - b) * (a - b) = a * a - (a * b + a * b) + b * b := by
  have h1 : a - b = a + -b := by grind
  rw [h1, Rat.add_mul, Rat.mul_add, Rat.mul_add, rat_neg_mul_neg]
  have hm1 : a * (b + -b) = 0 := by
    have hz : b + -b = 0 := by grind
    rw [hz, Rat.mul_zero]
  have hm2 : (a + -a) * b = 0 := by
    have hz : a + -a = 0 := by grind
    rw [hz, Rat.zero_mul]
  rw [Rat.mul_add] at hm1
  rw [Rat.add_mul] at hm2
  rw [Rat.mul_comm (-b) a]
  grind

private theorem rat_ring_expand_add_sq (a b : Rat) :
    (a + b) * (a + b) = a * a + (a * b + a * b) + b * b := by
  rw [Rat.add_mul, Rat.mul_add, Rat.mul_add, Rat.mul_comm b a]
  grind

private theorem natRat_nonneg (n : Nat) : 0 ≤ natRat n := by
  induction n with
  | zero => simp [natRat]
  | succ k ih => simp [natRat]; grind

private theorem natRat_succ_pos (n : Nat) : 0 < natRat (n + 1) := by
  simp [natRat]
  have h := natRat_nonneg n
  grind

private theorem ratPow_one (n : Nat) : ratPow 1 n = 1 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [ratPow, ih, Rat.one_mul]

private theorem ratPow_pos {x : Rat} (hx : 0 < x) (n : Nat) : 0 < ratPow x n := by
  induction n with
  | zero => simp [ratPow]; decide
  | succ k ih => simp [ratPow]; exact Rat.mul_pos hx ih

private theorem ratPow_ne_zero {x : Rat} (hx : x ≠ 0) (n : Nat) : ratPow x n ≠ 0 := by
  induction n with
  | zero => simp [ratPow]
  | succ k ih => simp [ratPow]; exact rat_mul_ne_zero hx ih

private theorem ratPow_mul (x y : Rat) (n : Nat) :
    ratPow (x * y) n = ratPow x n * ratPow y n := by
  induction n with
  | zero => simp [ratPow]
  | succ k ih =>
    simp only [ratPow, ih]
    rw [Rat.mul_assoc x y (ratPow x k * ratPow y k),
        ← Rat.mul_assoc y (ratPow x k) (ratPow y k),
        Rat.mul_comm y (ratPow x k),
        Rat.mul_assoc (ratPow x k) y (ratPow y k),
        ← Rat.mul_assoc x (ratPow x k) (y * ratPow y k)]

private theorem ratPow_inv (y : Rat) (hy : y ≠ 0) (n : Nat) :
    ratPow y⁻¹ n = (ratPow y n)⁻¹ := by
  induction n with
  | zero =>
    simp only [ratPow]
    have h1 : (1 : Rat) * 1⁻¹ = 1 := Rat.mul_inv_cancel 1 (by decide)
    rw [Rat.one_mul] at h1
    exact h1.symm
  | succ k ih =>
    simp only [ratPow, ih]
    have hyk : ratPow y k ≠ 0 := ratPow_ne_zero hy k
    rw [rat_mul_inv hy hyk, Rat.mul_comm (ratPow y k)⁻¹ y⁻¹]

private theorem rat_mul_div_mul_right (a b c : Rat) (hb : b ≠ 0) (hc : c ≠ 0) :
    (a * c) / (b * c) = a / b := by
  calc
    (a * c) / (b * c) = (a * c) * (c⁻¹ * b⁻¹) := by rw [Rat.div_def, rat_mul_inv hb hc]
    _ = a * ((c * c⁻¹) * b⁻¹) := by simp only [Rat.mul_assoc]
    _ = a * (1 * b⁻¹) := by rw [Rat.mul_inv_cancel c hc]
    _ = a / b := by rw [Rat.one_mul, ← Rat.div_def]

private theorem rat_mul_div_mul_left (a b c : Rat) (hb : b ≠ 0) (hc : c ≠ 0) :
    (c * a) / (c * b) = a / b := by
  rw [Rat.mul_comm c a, Rat.mul_comm c b]
  exact rat_mul_div_mul_right a b c hb hc

private theorem ratPow_div (x y : Rat) (hy : y ≠ 0) (n : Nat) :
    ratPow (x / y) n = ratPow x n / ratPow y n := by
  rw [Rat.div_def x y, ratPow_mul x y⁻¹ n, ratPow_inv y hy n, ← Rat.div_def]

private theorem ratPow_gt_one {r : Rat} (hr : 1 < r) (n : Nat) : 1 < ratPow r (n + 1) := by
  induction n with
  | zero =>
    simp [ratPow, Rat.mul_one]
    exact hr
  | succ k ih =>
    have hstep : ratPow r (k + 2) = r * ratPow r (k + 1) := rfl
    rw [hstep]
    have hr0 : 0 < r := by grind
    have h1 : r * 1 < r * ratPow r (k + 1) := Rat.mul_lt_mul_of_pos_left ih hr0
    rw [Rat.mul_one] at h1
    exact rat_lt_trans hr h1

private theorem ratPow_gt_self {r : Rat} (hr : 1 < r) (m : Nat) : r < ratPow r (m + 2) := by
  have hpow : 1 < ratPow r (m + 1) := ratPow_gt_one hr m
  have hr0 : 0 < r := by grind
  have hstep : ratPow r (m + 2) = r * ratPow r (m + 1) := rfl
  rw [hstep]
  have h1 : r * 1 < r * ratPow r (m + 1) := Rat.mul_lt_mul_of_pos_left hpow hr0
  rw [Rat.mul_one] at h1
  exact h1

private theorem ratPow_lt_one {r : Rat} (hr0 : 0 < r) (hr1 : r < 1) (n : Nat) :
    ratPow r (n + 1) < 1 := by
  induction n with
  | zero =>
    simp [ratPow, Rat.mul_one]
    exact hr1
  | succ k ih =>
    have hstep : ratPow r (k + 2) = r * ratPow r (k + 1) := rfl
    rw [hstep]
    have h1 : r * ratPow r (k + 1) < r * 1 := Rat.mul_lt_mul_of_pos_left ih hr0
    rw [Rat.mul_one] at h1
    exact rat_lt_trans h1 hr1

/-- Strict Bernoulli inequality over `Rat`: for `0 < 1 + z` and `z ≠ 0`,
    `1 + (m + 2) * z < (1 + z)^(m + 2)` for every `m : Nat`. -/
private theorem bernoulli_strict {z : Rat} (hz : 0 < 1 + z) (hz0 : z ≠ 0) (m : Nat) :
    1 + natRat (m + 2) * z < ratPow (1 + z) (m + 2) := by
  induction m with
  | zero =>
    have hpow : ratPow (1 + z) 2 = (1 + z) * (1 + z) := by
      simp [ratPow, Rat.mul_one]
    have hnat : natRat 2 = 1 + 1 := by
      simp [natRat, Rat.zero_add]
    rw [hpow, hnat, rat_ring_expand_add_sq 1 z, Rat.one_mul, Rat.add_mul, Rat.one_mul]
    have hsq : 0 < z * z := rat_sq_pos_of_ne_zero hz0
    grind
  | succ k ih =>
    have hstep : ratPow (1 + z) (k + 3) = (1 + z) * ratPow (1 + z) (k + 2) := rfl
    rw [hstep]
    have hmul : (1 + z) * (1 + natRat (k + 2) * z) < (1 + z) * ratPow (1 + z) (k + 2) :=
      Rat.mul_lt_mul_of_pos_left ih hz
    have hexp : (1 + z) * (1 + natRat (k + 2) * z) =
        1 + natRat (k + 3) * z + natRat (k + 2) * (z * z) := by
      have hn : natRat (k + 3) = natRat (k + 2) + 1 := rfl
      rw [hn, Rat.add_mul 1 z (1 + natRat (k + 2) * z), Rat.one_mul,
          Rat.mul_add z 1 (natRat (k + 2) * z), Rat.mul_one,
          Rat.add_mul (natRat (k + 2)) 1 z, Rat.one_mul]
      rw [← Rat.mul_assoc z (natRat (k + 2)) z, Rat.mul_comm z (natRat (k + 2)),
          Rat.mul_assoc (natRat (k + 2)) z z]
      grind
    have hnn : 0 ≤ natRat (k + 2) * (z * z) :=
      Rat.mul_nonneg (natRat_nonneg (k + 2)) (rat_sq_nonneg z)
    rw [hexp] at hmul
    grind

/-! ## Theorem 1: Exact Conservation-Free 3-Body Elimination Law -/

private theorem prod4_rearrange (a b c d x y : Rat) :
    ((a * b * c * d) * (x * y)) = ((a * x) * (b * y) * (c * d)) := by
  calc
    ((a * b * c * d) * (x * y))
      = a * (b * (c * d) * (x * y)) := by simp only [Rat.mul_assoc]
    _ = a * ((b * (c * d)) * x * y) := by simp only [Rat.mul_assoc]
    _ = a * ((x * (b * (c * d))) * y) := by rw [Rat.mul_comm (b * (c * d)) x]
    _ = (a * x) * (b * ((c * d) * y)) := by simp only [Rat.mul_assoc]
    _ = (a * x) * (b * (y * (c * d))) := by rw [Rat.mul_comm (c * d) y]
    _ = ((a * x) * (b * y) * (c * d)) := by simp only [Rat.mul_assoc]

/-- **Theorem 1 (Exact Conservation-Free 3-Body Elimination Law):**
    Given target conservation `Pt = p + p * d / Kp + T`, E3 conservation `Et = e + e * d / Ke + T`,
    and ternary mass-action equilibrium `T = (alpha * p * e * d) / (Kp * Ke)` (`Kp ≠ 0, Ke ≠ 0`),
    free target `p` and free E3 `e` eliminate *exactly* without low-receptor approximations:
    `(Pt - T) * (Et - T) * alpha * d = T * (Kp + d) * (Ke + d)`. -/
theorem three_body_elimination_law (Pt Et p e d Kp Ke alpha T : Rat)
    (hKp : Kp ≠ 0) (hKe : Ke ≠ 0)
    (hPt : Pt = p + (p * d) / Kp + T)
    (hEt : Et = e + (e * d) / Ke + T)
    (hT  : T = (alpha * p * e * d) / (Kp * Ke)) :
    (Pt - T) * (Et - T) * alpha * d = T * (Kp + d) * (Ke + d) := by
  have hp_sub : (Pt - T) * Kp = p * (Kp + d) := by
    have h1 : Pt - T = p + (p * d) / Kp := by grind
    rw [h1, Rat.add_mul, rat_div_mul_cancel hKp, Rat.mul_add]
  have he_sub : (Et - T) * Ke = e * (Ke + d) := by
    have h1 : Et - T = e + (e * d) / Ke := by grind
    rw [h1, Rat.add_mul, rat_div_mul_cancel hKe, Rat.mul_add]
  have hKpKe : Kp * Ke ≠ 0 := rat_mul_ne_zero hKp hKe
  have hT_prod : T * (Kp * Ke) = alpha * p * e * d := by
    rw [hT]
    exact rat_div_mul_cancel hKpKe
  apply rat_eq_of_mul_right_cancel hKpKe
  calc
    ((Pt - T) * (Et - T) * alpha * d) * (Kp * Ke)
      = ((Pt - T) * Kp) * ((Et - T) * Ke) * (alpha * d) := prod4_rearrange (Pt - T) (Et - T) alpha d Kp Ke
    _ = (p * (Kp + d)) * (e * (Ke + d)) * (alpha * d) := by rw [hp_sub, he_sub]
    _ = (p * e) * ((Kp + d) * (Ke + d)) * (alpha * d) := by
          have hmid : (p * (Kp + d)) * (e * (Ke + d)) = (p * e) * ((Kp + d) * (Ke + d)) := by
            calc
              (p * (Kp + d)) * (e * (Ke + d))
                = p * ((Kp + d) * e * (Ke + d)) := by simp only [Rat.mul_assoc]
              _ = p * (e * (Kp + d) * (Ke + d)) := by rw [Rat.mul_comm (Kp + d) e]
              _ = (p * e) * ((Kp + d) * (Ke + d)) := by simp only [Rat.mul_assoc]
          rw [hmid]
    _ = ((p * e) * (alpha * d)) * ((Kp + d) * (Ke + d)) := by
          rw [Rat.mul_assoc (p * e) ((Kp + d) * (Ke + d)) (alpha * d),
              Rat.mul_comm ((Kp + d) * (Ke + d)) (alpha * d),
              ← Rat.mul_assoc]
    _ = (alpha * p * e * d) * ((Kp + d) * (Ke + d)) := by
          have hpe : (p * e) * (alpha * d) = alpha * p * e * d := by
            calc
              (p * e) * (alpha * d) = ((p * e) * alpha) * d := by rw [← Rat.mul_assoc]
              _ = (alpha * (p * e)) * d := by rw [Rat.mul_comm (p * e) alpha]
              _ = alpha * p * e * d := by simp only [Rat.mul_assoc]
          rw [hpe]
    _ = (T * (Kp * Ke)) * ((Kp + d) * (Ke + d)) := by rw [← hT_prod]
    _ = (T * (Kp + d) * (Ke + d)) * (Kp * Ke) := by
          calc
            (T * (Kp * Ke)) * ((Kp + d) * (Ke + d))
              = T * ((Kp * Ke) * ((Kp + d) * (Ke + d))) := by simp only [Rat.mul_assoc]
            _ = T * (((Kp + d) * (Ke + d)) * (Kp * Ke)) := by rw [Rat.mul_comm (Kp * Ke) ((Kp + d) * (Ke + d))]
            _ = (T * (Kp + d) * (Ke + d)) * (Kp * Ke) := by simp only [Rat.mul_assoc]

/-! ## Theorem 2: Exact Hook-Effect Log-Inversion Duality & Universal Geometric-Mean Peak -/

/-- Dimensionless 3-body drug-resistance factor `phi(Kp, Ke, d) = (Kp + d) * (Ke + d) / d`. -/
def phi (Kp Ke d : Rat) : Rat :=
  ((Kp + d) * (Ke + d)) / d

/-- Exact partial-fraction decomposition of `phi`: `phi Kp Ke d = Kp + Ke + d + (Kp * Ke) / d`. -/
theorem phi_expand (Kp Ke d : Rat) (hd : d ≠ 0) :
    phi Kp Ke d = Kp + Ke + d + (Kp * Ke) / d := by
  unfold phi
  have hexp : (Kp + d) * (Ke + d) = (Kp + Ke + d) * d + Kp * Ke := by
    rw [Rat.add_mul, Rat.mul_add, Rat.mul_add, Rat.add_mul, Rat.add_mul]
    rw [Rat.mul_comm d Ke]
    grind
  rw [hexp, rat_add_div, rat_mul_div_cancel_right hd]

/-- **Theorem 2a (Exact Hook-Effect Log-Inversion Duality):**
    For all nonzero `Kp, Ke, d`, `phi Kp Ke ((Kp * Ke) / d) = phi Kp Ke d`. -/
theorem phi_log_inversion_symmetry (Kp Ke d : Rat)
    (hKp : Kp ≠ 0) (hKe : Ke ≠ 0) (hd : d ≠ 0) :
    phi Kp Ke ((Kp * Ke) / d) = phi Kp Ke d := by
  have hKpKe : Kp * Ke ≠ 0 := rat_mul_ne_zero hKp hKe
  have hd_inv : (Kp * Ke) / d ≠ 0 := by
    rw [Rat.div_def]
    exact rat_mul_ne_zero hKpKe (rat_inv_ne_zero hd)
  rw [phi_expand Kp Ke ((Kp * Ke) / d) hd_inv,
      phi_expand Kp Ke d hd,
      rat_div_div_self hKpKe hd]
  grind

/-- Corollary of Theorem 2a: `T` satisfies the 3-body quadratic at `d` iff it satisfies the
    exact same 3-body quadratic at the log-reflected concentration `Kp * Ke / d`. -/
theorem ternary_quadratic_duality (Pt Et Kp Ke alpha d T : Rat)
    (hKp : Kp ≠ 0) (hKe : Ke ≠ 0) (hd : d ≠ 0) :
    (Pt - T) * (Et - T) * alpha = T * phi Kp Ke d ↔
      (Pt - T) * (Et - T) * alpha = T * phi Kp Ke ((Kp * Ke) / d) := by
  rw [phi_log_inversion_symmetry Kp Ke d hKp hKe hd]

/-- **Theorem 2b-i (Exact Square-Completion Identity for `phi`):**
    When `Kp = sP^2` and `Ke = sE^2`, `phi (sP^2) (sE^2) d - (sP + sE)^2 = (sP * sE - d)^2 / d`. -/
theorem phi_geometric_mean_excess_identity (sP sE d : Rat) (hd : d ≠ 0) :
    phi (sP * sP) (sE * sE) d - (sP + sE) * (sP + sE) =
      ((sP * sE - d) * (sP * sE - d)) / d := by
  rw [phi_expand (sP * sP) (sE * sE) d hd,
      rat_ring_expand_add_sq sP sE,
      rat_ring_expand_sub_sq (sP * sE) d]
  have hsq : (sP * sP) * (sE * sE) = (sP * sE) * (sP * sE) := by
    calc
      (sP * sP) * (sE * sE) = sP * (sP * (sE * sE)) := by simp only [Rat.mul_assoc]
      _ = sP * ((sP * sE) * sE) := by simp only [Rat.mul_assoc]
      _ = sP * ((sE * sP) * sE) := by rw [Rat.mul_comm sP sE]
      _ = (sP * sE) * (sP * sE) := by simp only [Rat.mul_assoc]
  rw [hsq]
  apply rat_eq_of_mul_right_cancel hd
  rw [rat_div_mul_cancel hd]
  have hsub : (sP * sP + sE * sE + d + ((sP * sE) * (sP * sE)) / d -
      (sP * sP + (sP * sE + sP * sE) + sE * sE)) =
      (((sP * sE) * (sP * sE)) / d - (sP * sE + sP * sE) + d) := by grind
  rw [hsub]
  have hlin : (((sP * sE) * (sP * sE)) / d - (sP * sE + sP * sE) + d) =
      (((sP * sE) * (sP * sE)) / d + (- (sP * sE + sP * sE) + d)) := by grind
  rw [hlin, Rat.add_mul, rat_div_mul_cancel hd, Rat.add_mul]
  have hneg : (-(sP * sE + sP * sE)) * d = -(sP * sE * d + sP * sE * d) := by
    have hz : ((sP * sE + sP * sE) + -(sP * sE + sP * sE)) * d = 0 := by
      have h0 : (sP * sE + sP * sE) + -(sP * sE + sP * sE) = 0 := by grind
      rw [h0, Rat.zero_mul]
    rw [Rat.add_mul, Rat.add_mul] at hz
    grind
  rw [hneg]
  grind

/-- **Theorem 2b-ii (Universal Geometric-Mean Global Minimum of `phi`):**
    For all `d > 0`, `(sP + sE)^2 <= phi (sP^2) (sE^2) d`, with equality iff `d = sP * sE` —
    demonstrating that optimal free drug `d* = sP * sE = sqrt(Kp * Ke)` is universally invariant
    to cooperativity `alpha`, total target `Pt`, and total E3 `Et`. -/
theorem phi_global_min_iff (sP sE d : Rat) (hd : 0 < d) :
    (sP + sE) * (sP + sE) ≤ phi (sP * sP) (sE * sE) d ∧
      (phi (sP * sP) (sE * sE) d = (sP + sE) * (sP + sE) ↔ d = sP * sE) := by
  have hd0 : d ≠ 0 := Rat.ne_of_gt hd
  have hid := phi_geometric_mean_excess_identity sP sE d hd0
  have hnn : 0 ≤ ((sP * sE - d) * (sP * sE - d)) / d :=
    rat_div_nonneg (rat_sq_nonneg (sP * sE - d)) hd
  refine ⟨by grind, ?_⟩
  constructor
  · intro heq
    have hzero : ((sP * sE - d) * (sP * sE - d)) / d = 0 := by grind
    have hnum0 : (sP * sE - d) * (sP * sE - d) = 0 := by
      have h1 := congrArg (· * d) hzero
      rw [rat_div_mul_cancel hd0, Rat.zero_mul] at h1
      exact h1
    have hdiff0 : sP * sE - d = 0 := (rat_sq_eq_zero_iff (sP * sE - d)).mp hnum0
    grind
  · intro hd_eq
    have hdiff : sP * sE - d = 0 := by grind
    rw [hdiff, Rat.zero_mul, Rat.div_def, Rat.zero_mul] at hid
    grind

/-- **Theorem 2b-iii (Exact 2-Body Reduction at the Universal Peak `d* = sP * sE`):**
    At `d = sP * sE`, the 3-body system reduces to an exact 2-body mass-action equilibrium
    `(Pt - T) * (Et - T) = K_eff * T` with effective dissociation constant `K_eff = (sP + sE)^2 / alpha`. -/
theorem ternary_peak_two_body_reduction (Pt Et sP sE alpha T : Rat)
    (hsP : 0 < sP) (hsE : 0 < sE) (halpha : 0 < alpha) :
    (Pt - T) * (Et - T) * alpha = T * phi (sP * sP) (sE * sE) (sP * sE) ↔
      (Pt - T) * (Et - T) = (((sP + sE) * (sP + sE)) / alpha) * T := by
  have hd : 0 < sP * sE := Rat.mul_pos hsP hsE
  have hmin := ((phi_global_min_iff sP sE (sP * sE) hd).2).mpr rfl
  rw [hmin]
  have ha0 : alpha ≠ 0 := Rat.ne_of_gt halpha
  constructor
  · intro h
    have hl : ((Pt - T) * (Et - T) * alpha) * alpha⁻¹ = (Pt - T) * (Et - T) := by
      rw [Rat.mul_assoc ((Pt - T) * (Et - T)) alpha alpha⁻¹,
          Rat.mul_inv_cancel alpha ha0, Rat.mul_one]
    have hr : (T * ((sP + sE) * (sP + sE))) * alpha⁻¹ =
        (((sP + sE) * (sP + sE)) / alpha) * T := by
      calc
        (T * ((sP + sE) * (sP + sE))) * alpha⁻¹
          = (((sP + sE) * (sP + sE)) * T) * alpha⁻¹ := by rw [Rat.mul_comm T ((sP + sE) * (sP + sE))]
        _ = ((sP + sE) * (sP + sE)) * (T * alpha⁻¹) := by rw [Rat.mul_assoc]
        _ = ((sP + sE) * (sP + sE)) * (alpha⁻¹ * T) := by rw [Rat.mul_comm T alpha⁻¹]
        _ = (((sP + sE) * (sP + sE)) * alpha⁻¹) * T := by rw [← Rat.mul_assoc]
        _ = (((sP + sE) * (sP + sE)) / alpha) * T := by rw [← Rat.div_def]
    have h2 := congrArg (· * alpha⁻¹) h
    rw [hl, hr] at h2
    exact h2
  · intro h
    have h2 := congrArg (· * alpha) h
    have hr : ((((sP + sE) * (sP + sE)) / alpha) * T) * alpha =
        T * ((sP + sE) * (sP + sE)) := by
      rw [Rat.mul_comm (((sP + sE) * (sP + sE)) / alpha) T,
          Rat.mul_assoc T (((sP + sE) * (sP + sE)) / alpha) alpha,
          rat_div_mul_cancel ha0]
    rw [hr] at h2
    exact h2

/-! ## Theorem 3: Unconditional Non-Covalent High-Dose Hook Collapse -/

/-- **Theorem 3 (Unconditional Non-Covalent High-Dose Hook Collapse):**
    From exact 3-species conservation (`Pt`, `Et`, and total drug `Dt = d + p*d/Kp + e*d/Ke + T`)
    and the exact 3-body elimination law, whenever `Dt > Pt + Et`:
    (1) free drug satisfies `Dt - Pt - Et <= d` (so `d > 0`),
    (2) ternary complex `T` is unconditionally upper-bounded by
        `T <= (alpha * Pt * Et) / (Kp + Ke + (Dt - Pt - Et))`, and strictly
        `T <= (alpha * Pt * Et) / (Dt - Pt - Et)` for *every* finite cooperativity `alpha > 0`. -/
theorem unconditional_high_dose_hook_collapse (Pt Et Dt p e d Kp Ke alpha T : Rat)
    (hp : 0 ≤ p) (he : 0 ≤ e) (hT0 : 0 ≤ T) (hTP : T ≤ Pt) (hTE : T ≤ Et)
    (hKp : 0 < Kp) (hKe : 0 < Ke) (halpha : 0 < alpha)
    (hPt : Pt = p + (p * d) / Kp + T)
    (hEt : Et = e + (e * d) / Ke + T)
    (hDt : Dt = d + (p * d) / Kp + (e * d) / Ke + T)
    (helim : (Pt - T) * (Et - T) * alpha * d = T * (Kp + d) * (Ke + d))
    (hhigh : Pt + Et < Dt) :
    Dt - Pt - Et ≤ d ∧
      T ≤ (alpha * Pt * Et) / (Kp + Ke + (Dt - Pt - Et)) ∧
      T ≤ (alpha * Pt * Et) / (Dt - Pt - Et) := by
  have hd_lb : Dt - Pt - Et ≤ d := by
    have hlin : Dt - Pt - Et = d - p - e - T := by
      generalize (p * d) / Kp = pdKp at hPt hDt
      generalize (e * d) / Ke = edKe at hEt hDt
      clear helim hKp hKe halpha
      grind
    clear hPt hEt hDt helim hKp hKe halpha
    grind
  have hexcess : 0 < Dt - Pt - Et := by grind
  have hd_pos : 0 < d := rat_lt_of_lt_of_le hexcess hd_lb
  have hd0 : d ≠ 0 := Rat.ne_of_gt hd_pos
  -- Divide elimination law by d > 0 to get `(Pt - T) * (Et - T) * alpha = T * phi Kp Ke d`
  have helim_phi : (Pt - T) * (Et - T) * alpha = T * phi Kp Ke d := by
    unfold phi
    apply rat_eq_of_mul_right_cancel hd0
    rw [Rat.mul_assoc T (((Kp + d) * (Ke + d)) / d) d,
        rat_div_mul_cancel hd0, ← Rat.mul_assoc]
    exact helim
  -- Upper bound LHS by `alpha * Pt * Et`
  have hPT_nn : 0 ≤ Pt - T := by grind
  have hET_nn : 0 ≤ Et - T := by grind
  have hPt_nn : 0 ≤ Pt := by grind
  have hprod_le : (Pt - T) * (Et - T) ≤ Pt * Et := by
    have h1 : (Pt - T) * (Et - T) ≤ Pt * (Et - T) :=
      Rat.mul_le_mul_of_nonneg_right (by grind : Pt - T ≤ Pt) hET_nn
    have h2 : Pt * (Et - T) ≤ Pt * Et :=
      Rat.mul_le_mul_of_nonneg_left (by grind : Et - T ≤ Et) hPt_nn
    exact rat_le_trans h1 h2
  have hlhs_le : (Pt - T) * (Et - T) * alpha ≤ alpha * Pt * Et := by
    have h1 := Rat.mul_le_mul_of_nonneg_right hprod_le (rat_le_of_lt halpha)
    have hcomm : Pt * Et * alpha = alpha * Pt * Et := by
      rw [Rat.mul_comm (Pt * Et) alpha, Rat.mul_assoc]
    rw [hcomm] at h1
    exact h1
  -- Lower bound `phi Kp Ke d`
  have hphi_exp := phi_expand Kp Ke d hd0
  have hquot_pos : 0 < (Kp * Ke) / d := rat_div_pos (Rat.mul_pos hKp hKe) hd_pos
  have hphi_lb1 : Kp + Ke + (Dt - Pt - Et) ≤ phi Kp Ke d := by
    rw [hphi_exp]
    grind
  have hden1_pos : 0 < Kp + Ke + (Dt - Pt - Et) := by grind
  have hT_mul1 : T * (Kp + Ke + (Dt - Pt - Et)) ≤ alpha * Pt * Et := by
    have h1 : T * (Kp + Ke + (Dt - Pt - Et)) ≤ T * phi Kp Ke d :=
      Rat.mul_le_mul_of_nonneg_left hphi_lb1 hT0
    rw [← helim_phi] at h1
    exact rat_le_trans h1 hlhs_le
  have hbound1 : T ≤ (alpha * Pt * Et) / (Kp + Ke + (Dt - Pt - Et)) := by
    have h1 := rat_div_le_div_of_pos_right hden1_pos hT_mul1
    rw [rat_mul_div_cancel_right (Rat.ne_of_gt hden1_pos)] at h1
    exact h1
  have hT_mul2 : T * (Dt - Pt - Et) ≤ alpha * Pt * Et := by
    have hle : Dt - Pt - Et ≤ Kp + Ke + (Dt - Pt - Et) := by grind
    have h1 : T * (Dt - Pt - Et) ≤ T * (Kp + Ke + (Dt - Pt - Et)) :=
      Rat.mul_le_mul_of_nonneg_left hle hT0
    exact rat_le_trans h1 hT_mul1
  have hbound2 : T ≤ (alpha * Pt * Et) / (Dt - Pt - Et) := by
    have h1 := rat_div_le_div_of_pos_right hexcess hT_mul2
    rw [rat_mul_div_cancel_right (Rat.ne_of_gt hexcess)] at h1
    exact h1
  exact ⟨hd_lb, hbound1, hbound2⟩

/-! ## Theorem 4: Cooperativity Monotonicity & Hook-Plateau Window Expansion -/

/-- **Theorem 4a (Strict Ternary Monotonicity in Cooperativity `alpha`):**
    At any fixed positive free-drug resistance `phi_d > 0`, increasing cooperativity
    `0 < alpha1 < alpha2` strictly increases equilibrium ternary complex `T1 < T2`. -/
theorem cooperativity_ternary_monotonicity (Pt Et phi_d alpha1 alpha2 T1 T2 : Rat)
    (hphi : 0 < phi_d)
    (hT1P : T1 < Pt) (hT1E : T1 < Et)
    (_hT2_0 : 0 ≤ T2)
    (heq1 : (Pt - T1) * (Et - T1) * alpha1 = T1 * phi_d)
    (heq2 : (Pt - T2) * (Et - T2) * alpha2 = T2 * phi_d)
    (halpha1 : 0 < alpha1) (halpha_lt : alpha1 < alpha2) :
    T1 < T2 := by
  by_cases hlt : T1 < T2
  · exact hlt
  · have hge : T2 ≤ T1 := by grind
    have hP1 : 0 < Pt - T1 := by grind
    have hE1 : 0 < Et - T1 := by grind
    have hE2 : 0 ≤ Et - T2 := by grind
    have hprod_le : (Pt - T1) * (Et - T1) ≤ (Pt - T2) * (Et - T2) := by
      have h1 : (Pt - T1) * (Et - T1) ≤ (Pt - T2) * (Et - T1) :=
        Rat.mul_le_mul_of_nonneg_right (by grind : Pt - T1 ≤ Pt - T2) (rat_le_of_lt hE1)
      have h2 : (Pt - T2) * (Et - T1) ≤ (Pt - T2) * (Et - T2) :=
        Rat.mul_le_mul_of_nonneg_left (by grind : Et - T1 ≤ Et - T2) (by grind : 0 ≤ Pt - T2)
      exact rat_le_trans h1 h2
    have hprod1_pos : 0 < (Pt - T1) * (Et - T1) := Rat.mul_pos hP1 hE1
    have hstep1 : (Pt - T1) * (Et - T1) * alpha1 < (Pt - T1) * (Et - T1) * alpha2 :=
      Rat.mul_lt_mul_of_pos_left halpha_lt hprod1_pos
    have halpha2_nn : 0 ≤ alpha2 := rat_le_of_lt (rat_lt_trans halpha1 halpha_lt)
    have hstep2 : (Pt - T1) * (Et - T1) * alpha2 ≤ (Pt - T2) * (Et - T2) * alpha2 :=
      Rat.mul_le_mul_of_nonneg_right hprod_le halpha2_nn
    have hcomb : T1 * phi_d < T2 * phi_d := by
      rw [← heq1, ← heq2]
      exact rat_lt_of_lt_of_le hstep1 hstep2
    have hT2_le : T2 * phi_d ≤ T1 * phi_d :=
      Rat.mul_le_mul_of_nonneg_right hge (rat_le_of_lt hphi)
    have hfalse : False := by grind
    exact False.elim hfalse

/-- Admissible `phi` ceiling for achieving a target ternary complex threshold `T_th`:
    `T(d) >= T_th <-> phi(Kp, Ke, d) <= phiMax(Pt, Et, T_th, alpha)`. -/
def phiMax (Pt Et T_th alpha : Rat) : Rat :=
  (alpha * ((Pt - T_th) * (Et - T_th))) / T_th

/-- **Theorem 4b (Exact Hook-Plateau Width & Dynamic-Range Ratio Expansion in `alpha`):**
    For any target ternary threshold `0 < T_th < min(Pt, Et)`, let `0 < d1_low < d1_high`
    and `0 < d2_low < d2_high` be the lower/upper free-drug roots where `phi Kp Ke d = phiMax(alpha_i)`.
    Whenever `0 < alpha1 < alpha2`:
    (1) `phiMax(alpha1) < phiMax(alpha2)`,
    (2) both root pairs satisfy exact geometric-mean symmetry `di_low * di_high = Kp * Ke`, and
    (3) the dimensionless therapeutic dynamic-range ratio strictly expands:
        `d1_high / d1_low < d2_high / d2_low`. -/
theorem cooperativity_window_expansion (Pt Et T_th Kp Ke alpha1 alpha2 d1_low d1_high d2_low d2_high : Rat)
    (hT0 : 0 < T_th) (hTP : T_th < Pt) (hTE : T_th < Et)
    (_hKp : 0 < Kp) (_hKe : 0 < Ke)
    (hd1_0 : 0 < d1_low) (hd1_lt : d1_low < d1_high)
    (hd2_0 : 0 < d2_low) (hd2_lt : d2_low < d2_high)
    (hr1_lo : phi Kp Ke d1_low = phiMax Pt Et T_th alpha1)
    (hr1_hi : phi Kp Ke d1_high = phiMax Pt Et T_th alpha1)
    (hr2_lo : phi Kp Ke d2_low = phiMax Pt Et T_th alpha2)
    (hr2_hi : phi Kp Ke d2_high = phiMax Pt Et T_th alpha2)
    (halpha_lt : alpha1 < alpha2) :
    phiMax Pt Et T_th alpha1 < phiMax Pt Et T_th alpha2 ∧
      d1_low * d1_high = Kp * Ke ∧
      d2_low * d2_high = Kp * Ke ∧
      d1_high / d1_low < d2_high / d2_low := by
  have hphi_lt : phiMax Pt Et T_th alpha1 < phiMax Pt Et T_th alpha2 := by
    unfold phiMax
    have hnum_pos : 0 < (Pt - T_th) * (Et - T_th) :=
      Rat.mul_pos (by grind) (by grind)
    have hmul : alpha1 * ((Pt - T_th) * (Et - T_th)) < alpha2 * ((Pt - T_th) * (Et - T_th)) :=
      Rat.mul_lt_mul_of_pos_right halpha_lt hnum_pos
    exact rat_div_lt_div_of_pos_right hT0 hmul
  -- Helper deriving `d_lo * d_hi = Kp * Ke` from `phi Kp Ke d_lo = phi Kp Ke d_hi` with `0 < d_lo < d_hi`
  have hvieta : ∀ (a b : Rat), 0 < a → a < b → phi Kp Ke a = phi Kp Ke b → a * b = Kp * Ke := by
    intro a b ha hab heq
    have hb : 0 < b := rat_lt_trans ha hab
    have ha0 : a ≠ 0 := Rat.ne_of_gt ha
    have hb0 : b ≠ 0 := Rat.ne_of_gt hb
    rw [phi_expand Kp Ke a ha0, phi_expand Kp Ke b hb0] at heq
    have hdiff : (Kp * Ke) / a - (Kp * Ke) / b = b - a := by grind
    have hmul_ab := congrArg (fun x => (x * a) * b) hdiff
    have hl : (((Kp * Ke) / a - (Kp * Ke) / b) * a) * b = (Kp * Ke) * (b - a) := by
      have hsub_eq : (Kp * Ke) / a - (Kp * Ke) / b = (Kp * Ke) / a + -((Kp * Ke) / b) := by grind
      rw [hsub_eq, Rat.add_mul, rat_div_mul_cancel ha0, Rat.add_mul]
      have hneg_cancel : (-((Kp * Ke) / b) * a) * b = -((Kp * Ke) * a) := by
        have hz : (((Kp * Ke) / b) + -((Kp * Ke) / b)) * (a * b) = 0 := by
          have h0 : ((Kp * Ke) / b) + -((Kp * Ke) / b) = 0 := by grind
          rw [h0, Rat.zero_mul]
        rw [Rat.add_mul, Rat.mul_comm a b,
            ← Rat.mul_assoc ((Kp * Ke) / b) b a, rat_div_mul_cancel hb0,
            Rat.mul_comm b a, ← Rat.mul_assoc (-((Kp * Ke) / b)) a b] at hz
        grind
      rw [hneg_cancel]
      have hdist : (Kp * Ke) * (b - a) = (Kp * Ke) * b - (Kp * Ke) * a := by
        have hba : b - a = b + -a := by grind
        rw [hba, Rat.mul_add]
        have hm : (Kp * Ke) * (a + -a) = 0 := by
          have h0 : a + -a = 0 := by grind
          rw [h0, Rat.mul_zero]
        rw [Rat.mul_add] at hm
        grind
      rw [hdist]
      grind
    have hr : ((b - a) * a) * b = (a * b) * (b - a) := by
      rw [Rat.mul_assoc (b - a) a b, Rat.mul_comm (b - a) (a * b)]
    rw [hl, hr] at hmul_ab
    have hba0 : b - a ≠ 0 := Rat.ne_of_gt (by grind : 0 < b - a)
    exact (rat_eq_of_mul_right_cancel hba0 hmul_ab).symm
  have hv1 : d1_low * d1_high = Kp * Ke :=
    hvieta d1_low d1_high hd1_0 hd1_lt (by rw [hr1_lo, hr1_hi])
  have hv2 : d2_low * d2_high = Kp * Ke :=
    hvieta d2_low d2_high hd2_0 hd2_lt (by rw [hr2_lo, hr2_hi])
  -- Notice `phi Kp Ke di_high = Kp + Ke + di_high + di_low`!
  have hd1_hi_pos : 0 < d1_high := rat_lt_trans hd1_0 hd1_lt
  have hd2_hi_pos : 0 < d2_high := rat_lt_trans hd2_0 hd2_lt
  have hsum1 : phiMax Pt Et T_th alpha1 = Kp + Ke + d1_high + d1_low := by
    rw [← hr1_hi, phi_expand Kp Ke d1_high (Rat.ne_of_gt hd1_hi_pos), ← hv1,
        rat_mul_div_cancel_right (Rat.ne_of_gt hd1_hi_pos)]
  have hsum2 : phiMax Pt Et T_th alpha2 = Kp + Ke + d2_high + d2_low := by
    rw [← hr2_hi, phi_expand Kp Ke d2_high (Rat.ne_of_gt hd2_hi_pos), ← hv2,
        rat_mul_div_cancel_right (Rat.ne_of_gt hd2_hi_pos)]
  -- Since `phiMax1 < phiMax2`, `d1_high + d1_low < d2_high + d2_low`.
  -- If `d2_high <= d1_high`, then `d2_low = Kp*Ke / d2_high >= Kp*Ke / d1_high = d1_low`, wait:
  -- Actually `d_high - Kp*Ke / d_high` is strictly increasing in `d_high`, wait: `d_high + Kp*Ke / d_high` IS strictly increasing for `d_high > sqrt(Kp*Ke)`!
  -- Let's prove `d1_high < d2_high` directly: suppose `d2_high <= d1_high`.
  have hd_hi_lt : d1_high < d2_high := by
    by_cases hlt : d1_high < d2_high
    · exact hlt
    · have hle : d2_high ≤ d1_high := by grind
      -- Note `d1_low < d2_low` (since `d1_low * d1_high = d2_low * d2_high` and `d2_high <= d1_high`)
      -- Moreover `(d1_high - d2_high) * (d2_high * d1_high - Kp * Ke) >= 0`!
      -- Wait: since `d1_low < d1_high` and `d2_low < d2_high`, we have `Kp * Ke = d2_low * d2_high < d2_high * d2_high <= d2_high * d1_high`!
      have hprod_gt : Kp * Ke < d2_high * d1_high := by
        have h1 : d2_low * d2_high < d2_high * d2_high :=
          Rat.mul_lt_mul_of_pos_right hd2_lt hd2_hi_pos
        have h2 : d2_high * d2_high ≤ d2_high * d1_high :=
          Rat.mul_le_mul_of_nonneg_left hle (rat_le_of_lt hd2_hi_pos)
        rw [hv2] at h1
        exact rat_lt_of_lt_of_le h1 h2
      -- Look at `(d1_high + d1_low) - (d2_high + d2_low)` multiplied by `d1_high * d2_high`:
      -- `d1_low * (d1_high * d2_high) = Kp * Ke * d2_high` and `d2_low * (d1_high * d2_high) = Kp * Ke * d1_high`,
      -- so `((d1_high + d1_low) - (d2_high + d2_low)) * (d1_high * d2_high) = (d1_high - d2_high) * (d2_high * d1_high - Kp * Ke) >= 0`!
      have hsum_lt : d1_high + d1_low < d2_high + d2_low := by grind
      have hscale_pos : 0 < d1_high * d2_high := Rat.mul_pos hd1_hi_pos hd2_hi_pos
      have hmul_lt : (d1_high + d1_low) * (d1_high * d2_high) < (d2_high + d2_low) * (d1_high * d2_high) :=
        Rat.mul_lt_mul_of_pos_right hsum_lt hscale_pos
      have hl_exp : (d1_high + d1_low) * (d1_high * d2_high) =
          d1_high * (d1_high * d2_high) + (Kp * Ke) * d2_high := by
        rw [Rat.add_mul, ← Rat.mul_assoc d1_low d1_high d2_high, hv1]
      have hr_exp : (d2_high + d2_low) * (d1_high * d2_high) =
          d2_high * (d1_high * d2_high) + (Kp * Ke) * d1_high := by
        rw [Rat.add_mul, Rat.mul_comm d1_high d2_high,
            ← Rat.mul_assoc d2_low d2_high d1_high, hv2, Rat.mul_comm d2_high d1_high]
      have hfact : (d1_high * (d1_high * d2_high) + (Kp * Ke) * d2_high) -
          (d2_high * (d1_high * d2_high) + (Kp * Ke) * d1_high) =
          (d1_high - d2_high) * (d2_high * d1_high - Kp * Ke) := by
        rw [Rat.mul_comm d2_high d1_high]
        generalize d1_high * d2_high = M
        generalize Kp * Ke = K
        have hs1 : d1_high - d2_high = d1_high + -d2_high := by grind
        have hs2 : M - K = M + -K := by grind
        rw [hs1, hs2, Rat.add_mul, Rat.mul_add, Rat.mul_add, rat_neg_mul_neg]
        have hm1 : d1_high * (K + -K) = 0 := by
          have hz : K + -K = 0 := by grind
          rw [hz, Rat.mul_zero]
        have hm2 : (d2_high + -d2_high) * M = 0 := by
          have hz : d2_high + -d2_high = 0 := by grind
          rw [hz, Rat.zero_mul]
        rw [Rat.mul_add] at hm1
        rw [Rat.add_mul] at hm2
        rw [Rat.mul_comm K d1_high, Rat.mul_comm K d2_high]
        grind
      have hnn_fact : 0 ≤ (d1_high - d2_high) * (d2_high * d1_high - Kp * Ke) :=
        Rat.mul_nonneg (by grind) (by grind)
      rw [hl_exp, hr_exp] at hmul_lt
      have hfalse : False := by grind
      exact False.elim hfalse
  -- From `d1_high < d2_high` and `d1_low * d1_high = d2_low * d2_high`, we get `d2_low < d1_low`, hence `d1_high / d1_low < d2_high / d2_low`!
  have hd_lo_lt : d2_low < d1_low := by
    have h1 : d2_low * d1_high < d2_low * d2_high :=
      Rat.mul_lt_mul_of_pos_left hd_hi_lt hd2_0
    rw [hv2, ← hv1] at h1
    by_cases hlt : d2_low < d1_low
    · exact hlt
    · have hge : d1_low ≤ d2_low := by grind
      have h2 : d1_low * d1_high ≤ d2_low * d1_high :=
        Rat.mul_le_mul_of_nonneg_right hge (rat_le_of_lt hd1_hi_pos)
      have hfalse : False := by grind
      exact False.elim hfalse
  have hratio_lt : d1_high / d1_low < d2_high / d2_low := by
    have hstep1 : d1_high / d1_low < d2_high / d1_low :=
      rat_div_lt_div_of_pos_right hd1_0 hd_hi_lt
    have hstep2 : d2_high / d1_low < d2_high / d2_low :=
      rat_div_lt_div_of_pos_left hd2_hi_pos hd2_0 hd_lo_lt
    exact rat_lt_trans hstep1 hstep2
  exact ⟨hphi_lt, hv1, hv2, hratio_lt⟩

/-! ## Theorem 5: Covalent-Target Stoichiometric Trap vs. Covalent-E3 Hook Elimination -/

/-- **Theorem 5a (Irreversible Covalent-Target Stoichiometric Trap & Excess E3 Competition):**
    When each degraded target molecule irreversibly consumes one covalent PROTAC (`DeltaP`)
    under drug mass balance `Dt = DeltaP + P_cov_bound + E_binary + T_cov + d_free` and target
    conservation `Pt = P_free + DeltaP + P_cov_bound + T_cov`:
    (1) cumulative degraded target is capped stoichiometrically (`DeltaP <= Dt`, turnover `DeltaP / Dt <= 1`),
    (2) for `Dt > Pt`, unreacted extra-target drug `E_binary + d_free >= Dt - Pt > 0` remains, and
    (3) any increase in unreacted free drug `0 <= d1 < d2` strictly depletes free E3
        `Et / (1 + d2 / Ke) < Et / (1 + d1 / Ke)`, preserving high-dose E3 self-competition. -/
theorem covalent_target_stoichiometric_trap
    (Dt Pt Et Ke DeltaP P_free P_cov_bound E_binary T_cov d_free d1 d2 : Rat)
    (hDt_pos : 0 < Dt) (hEt_pos : 0 < Et) (hKe_pos : 0 < Ke)
    (_hDP : 0 ≤ DeltaP) (hPf : 0 ≤ P_free) (hPcb : 0 ≤ P_cov_bound)
    (hEb : 0 ≤ E_binary) (hTc : 0 ≤ T_cov) (hdf : 0 ≤ d_free)
    (hDt_bal : Dt = DeltaP + P_cov_bound + E_binary + T_cov + d_free)
    (hPt_bal : Pt = P_free + DeltaP + P_cov_bound + T_cov)
    (hd1_nn : 0 ≤ d1) (hd_lt : d1 < d2) :
    DeltaP ≤ Dt ∧
      DeltaP / Dt ≤ 1 ∧
      (Pt < Dt → Dt - Pt ≤ E_binary + d_free) ∧
      Et / (1 + d2 / Ke) < Et / (1 + d1 / Ke) := by
  have hle_Dt : DeltaP ≤ Dt := by grind
  have hton : DeltaP / Dt ≤ 1 := by
    have h1 := rat_div_le_div_of_pos_right hDt_pos hle_Dt
    rw [rat_div_self (Rat.ne_of_gt hDt_pos)] at h1
    exact h1
  have hexcess : Pt < Dt → Dt - Pt ≤ E_binary + d_free := by
    intro _
    grind
  have hd1_div_nn : 0 ≤ d1 / Ke := rat_div_nonneg hd1_nn hKe_pos
  have hden1_pos : 0 < 1 + d1 / Ke := by grind
  have hdiv_lt : d1 / Ke < d2 / Ke := rat_div_lt_div_of_pos_right hKe_pos hd_lt
  have hden_lt : 1 + d1 / Ke < 1 + d2 / Ke := by grind
  have he3_lt : Et / (1 + d2 / Ke) < Et / (1 + d1 / Ke) :=
    rat_div_lt_div_of_pos_left hEt_pos hden1_pos hden_lt
  exact ⟨hle_Dt, hton, hexcess, he3_lt⟩

/-- 2-body ternary complex formed by pre-formed/irreversible E3-covalent adduct `E_star`
    binding free target substrate `s` with effective dissociation constant `K_tern`. -/
def ternaryE3Cov (E_star K_tern s : Rat) : Rat :=
  (E_star * s) / (K_tern + s)

/-- **Theorem 5b (Covalent-E3 Adduct Hook Elimination & Catalytic Burnout Ceiling):**
    For `E_star > 0`, `K_tern > 0`, `k_cat > 0`, `k_E3_burnout > 0`, and `0 <= s1 < s2`:
    (1) `ternaryE3Cov E_star K_tern s1 < ternaryE3Cov E_star K_tern s2 < E_star`
        (strictly monotonic across *all* concentrations — **zero Hook effect**),
    (2) steady-state per-adduct turnover `(k_cat * (ternaryE3Cov / E_star)) / k_E3_burnout`
        is bounded above by the E3 resynthesis ceiling `k_cat / k_E3_burnout`, and
    (3) strictly breaks the stoichiometric `TON = 1` trap whenever
        `k_E3_burnout * (K_tern + s2) < k_cat * s2`. -/
theorem covalent_e3_hook_elimination (E_star K_tern k_cat k_E3_burnout s1 s2 : Rat)
    (hE : 0 < E_star) (hK : 0 < K_tern) (hkc : 0 < k_cat) (hkb : 0 < k_E3_burnout)
    (hs1 : 0 ≤ s1) (hs_lt : s1 < s2) :
    ternaryE3Cov E_star K_tern s1 < ternaryE3Cov E_star K_tern s2 ∧
      ternaryE3Cov E_star K_tern s2 < E_star ∧
      (k_cat * (ternaryE3Cov E_star K_tern s2 / E_star)) / k_E3_burnout < k_cat / k_E3_burnout ∧
      (k_E3_burnout * (K_tern + s2) < k_cat * s2 →
        1 < (k_cat * (ternaryE3Cov E_star K_tern s2 / E_star)) / k_E3_burnout) := by
  have hre : ∀ s : Rat, K_tern + s ≠ 0 →
      ternaryE3Cov E_star K_tern s = E_star - (E_star * K_tern) / (K_tern + s) := by
    intro s hden
    unfold ternaryE3Cov
    apply rat_eq_of_mul_right_cancel hden
    rw [rat_div_mul_cancel hden]
    have hsub : E_star - (E_star * K_tern) / (K_tern + s) =
        E_star + -((E_star * K_tern) / (K_tern + s)) := by grind
    rw [hsub, Rat.add_mul, Rat.mul_add]
    have hneg : (-((E_star * K_tern) / (K_tern + s))) * (K_tern + s) = -(E_star * K_tern) := by
      have hz : (((E_star * K_tern) / (K_tern + s)) + -((E_star * K_tern) / (K_tern + s))) * (K_tern + s) = 0 := by
        have h0 : ((E_star * K_tern) / (K_tern + s)) + -((E_star * K_tern) / (K_tern + s)) = 0 := by grind
        rw [h0, Rat.zero_mul]
      rw [Rat.add_mul, rat_div_mul_cancel hden] at hz
      grind
    rw [hneg]
    grind
  have hden1 : 0 < K_tern + s1 := by grind
  have hden2 : 0 < K_tern + s2 := by grind
  have hEK : 0 < E_star * K_tern := Rat.mul_pos hE hK
  have hq_lt : (E_star * K_tern) / (K_tern + s2) < (E_star * K_tern) / (K_tern + s1) :=
    rat_div_lt_div_of_pos_left hEK hden1 (by grind)
  have hq2_pos : 0 < (E_star * K_tern) / (K_tern + s2) := rat_div_pos hEK hden2
  have hmono : ternaryE3Cov E_star K_tern s1 < ternaryE3Cov E_star K_tern s2 := by
    rw [hre s1 (Rat.ne_of_gt hden1), hre s2 (Rat.ne_of_gt hden2)]
    grind
  have hlt_E : ternaryE3Cov E_star K_tern s2 < E_star := by
    rw [hre s2 (Rat.ne_of_gt hden2)]
    grind
  have hfrac_lt1 : ternaryE3Cov E_star K_tern s2 / E_star < 1 := by
    have h1 := rat_div_lt_div_of_pos_right hE hlt_E
    rw [rat_div_self (Rat.ne_of_gt hE)] at h1
    exact h1
  have hceil : (k_cat * (ternaryE3Cov E_star K_tern s2 / E_star)) / k_E3_burnout < k_cat / k_E3_burnout := by
    have h1 : k_cat * (ternaryE3Cov E_star K_tern s2 / E_star) < k_cat * 1 :=
      Rat.mul_lt_mul_of_pos_left hfrac_lt1 hkc
    rw [Rat.mul_one] at h1
    exact rat_div_lt_div_of_pos_right hkb h1
  have hfrac_eq : ternaryE3Cov E_star K_tern s2 / E_star = s2 / (K_tern + s2) := by
    unfold ternaryE3Cov
    have hE0 : E_star ≠ 0 := Rat.ne_of_gt hE
    rw [Rat.div_def ((E_star * s2) / (K_tern + s2)) E_star,
        Rat.div_def (E_star * s2) (K_tern + s2),
        Rat.mul_assoc E_star s2 (K_tern + s2)⁻¹,
        Rat.mul_comm E_star (s2 * (K_tern + s2)⁻¹),
        Rat.mul_assoc (s2 * (K_tern + s2)⁻¹) E_star E_star⁻¹,
        Rat.mul_inv_cancel E_star hE0, Rat.mul_one, ← Rat.div_def]
  have hsuper : k_E3_burnout * (K_tern + s2) < k_cat * s2 →
      1 < (k_cat * (ternaryE3Cov E_star K_tern s2 / E_star)) / k_E3_burnout := by
    intro hcond
    rw [hfrac_eq]
    have hstep1 : k_E3_burnout < (k_cat * s2) / (K_tern + s2) := by
      have h1 := rat_div_lt_div_of_pos_right hden2 hcond
      rw [rat_mul_div_cancel_right (Rat.ne_of_gt hden2)] at h1
      exact h1
    have hassoc : (k_cat * s2) / (K_tern + s2) = k_cat * (s2 / (K_tern + s2)) := by
      rw [Rat.div_def, Rat.div_def, Rat.mul_assoc]
    rw [hassoc] at hstep1
    have h2 := rat_div_lt_div_of_pos_right hkb hstep1
    rw [rat_div_self (Rat.ne_of_gt hkb)] at h2
    exact h2
  exact ⟨hmono, hlt_E, hceil, hsuper⟩

/-! ## Theorem 6: Processive `N`-Ubiquitin Proofreading Amplification -/

/-- Single-step ubiquitination commitment probability per ternary encounter:
    `pUb1 = k_ub / (k_ub + k_off / alpha)`. -/
def pUb1 (k_ub k_off alpha : Rat) : Rat :=
  k_ub / (k_ub + k_off / alpha)

/-- Processive `N`-step polyubiquitination commitment probability (`N = 4` for canonical K48 `Ub4`). -/
def pUbN (k_ub k_off alpha : Rat) (N : Nat) : Rat :=
  ratPow (pUb1 k_ub k_off alpha) N

/-- **Theorem 6 (Processive `N`-Ubiquitin Kinetic Proofreading Super-Linear Amplification):**
    For `k_ub > 0`, `k_off > 0`, `0 < alpha1 < alpha2`, and chain length `N = m + 2 >= 2`:
    (1) `0 < pUb1(alpha1) < pUb1(alpha2) < 1`,
    (2) `(pUbN alpha2 N) / (pUbN alpha1 N) = ((pUb1 alpha2) / (pUb1 alpha1))^N`, and
    (3) `(pUb1 alpha2) / (pUb1 alpha1) < (pUbN alpha2 N) / (pUbN alpha1 N)` (super-linear cooperativity amplification). -/
theorem processive_ubiquitin_proofreading_amplification (k_ub k_off alpha1 alpha2 : Rat) (m : Nat)
    (hkub : 0 < k_ub) (hkoff : 0 < k_off) (ha1 : 0 < alpha1) (halt : alpha1 < alpha2) :
    0 < pUb1 k_ub k_off alpha1 ∧
      pUb1 k_ub k_off alpha1 < pUb1 k_ub k_off alpha2 ∧
      pUb1 k_ub k_off alpha2 < 1 ∧
      pUbN k_ub k_off alpha2 (m + 2) / pUbN k_ub k_off alpha1 (m + 2) =
        ratPow (pUb1 k_ub k_off alpha2 / pUb1 k_ub k_off alpha1) (m + 2) ∧
      pUb1 k_ub k_off alpha2 / pUb1 k_ub k_off alpha1 <
        pUbN k_ub k_off alpha2 (m + 2) / pUbN k_ub k_off alpha1 (m + 2) := by
  have ha2 : 0 < alpha2 := rat_lt_trans ha1 halt
  have hq2_pos : 0 < k_off / alpha2 := rat_div_pos hkoff ha2
  have hq1_pos : 0 < k_off / alpha1 := rat_div_pos hkoff ha1
  have hq_lt : k_off / alpha2 < k_off / alpha1 := rat_div_lt_div_of_pos_left hkoff ha1 halt
  have hden2_pos : 0 < k_ub + k_off / alpha2 := by grind
  have hden1_pos : 0 < k_ub + k_off / alpha1 := by grind
  have hden_lt : k_ub + k_off / alpha2 < k_ub + k_off / alpha1 := by grind
  have hp1_pos : 0 < pUb1 k_ub k_off alpha1 := by
    unfold pUb1; exact rat_div_pos hkub hden1_pos
  have hp_lt : pUb1 k_ub k_off alpha1 < pUb1 k_ub k_off alpha2 := by
    unfold pUb1; exact rat_div_lt_div_of_pos_left hkub hden2_pos hden_lt
  have hp2_lt1 : pUb1 k_ub k_off alpha2 < 1 := by
    unfold pUb1
    have h1 : k_ub / (k_ub + k_off / alpha2) < (k_ub + k_off / alpha2) / (k_ub + k_off / alpha2) :=
      rat_div_lt_div_of_pos_right hden2_pos (by grind)
    rw [rat_div_self (Rat.ne_of_gt hden2_pos)] at h1
    exact h1
  have hp1_ne : pUb1 k_ub k_off alpha1 ≠ 0 := Rat.ne_of_gt hp1_pos
  have hpow_eq : pUbN k_ub k_off alpha2 (m + 2) / pUbN k_ub k_off alpha1 (m + 2) =
      ratPow (pUb1 k_ub k_off alpha2 / pUb1 k_ub k_off alpha1) (m + 2) := by
    unfold pUbN
    exact (ratPow_div (pUb1 k_ub k_off alpha2) (pUb1 k_ub k_off alpha1) hp1_ne (m + 2)).symm
  have hratio_gt1 : 1 < pUb1 k_ub k_off alpha2 / pUb1 k_ub k_off alpha1 := by
    have h1 := rat_div_lt_div_of_pos_right hp1_pos hp_lt
    rw [rat_div_self hp1_ne] at h1
    exact h1
  have hamp : pUb1 k_ub k_off alpha2 / pUb1 k_ub k_off alpha1 <
      pUbN k_ub k_off alpha2 (m + 2) / pUbN k_ub k_off alpha1 (m + 2) := by
    rw [hpow_eq]
    exact ratPow_gt_self hratio_gt1 m
  exact ⟨hp1_pos, hp_lt, hp2_lt1, hpow_eq, hamp⟩

/-! ## Theorem 7: Catalytic Degrader Sabatier Off-Rate Volcano -/

/-- Steady-state multi-turnover catalytic degradation flux requiring both `N`-step
    ubiquitination commitment (`pUbN`) and subsequent product dissociation `k_rel = k_off / alpha`. -/
def vTurn (k_ub k_off alpha : Rat) (N : Nat) : Rat :=
  (k_off / alpha) * pUbN k_ub k_off alpha N

private theorem pUb1_inv_form (k_ub k_off alpha : Rat)
    (hkub : k_ub ≠ 0) (ha : alpha ≠ 0) (hden : 1 + k_off / (alpha * k_ub) ≠ 0) :
    pUb1 k_ub k_off alpha = 1 / (1 + k_off / (alpha * k_ub)) := by
  unfold pUb1
  have h1 : k_ub + k_off / alpha = k_ub * (1 + k_off / (alpha * k_ub)) := by
    rw [Rat.mul_add, Rat.mul_one]
    congr 1
    calc
      k_off / alpha = k_off * alpha⁻¹ := by rw [Rat.div_def]
      _ = k_off * (alpha⁻¹ * (k_ub⁻¹ * k_ub)) := by rw [Rat.inv_mul_cancel k_ub hkub, Rat.mul_one]
      _ = k_off * ((alpha⁻¹ * k_ub⁻¹) * k_ub) := by rw [← Rat.mul_assoc alpha⁻¹ k_ub⁻¹ k_ub]
      _ = k_off * ((k_ub⁻¹ * alpha⁻¹) * k_ub) := by rw [Rat.mul_comm alpha⁻¹ k_ub⁻¹]
      _ = (k_off * (k_ub⁻¹ * alpha⁻¹)) * k_ub := by rw [← Rat.mul_assoc]
      _ = k_ub * (k_off * (k_ub⁻¹ * alpha⁻¹)) := by rw [Rat.mul_comm]
      _ = k_ub * (k_off / (alpha * k_ub)) := by rw [← rat_mul_inv ha hkub, ← Rat.div_def]
  rw [h1, Rat.div_def k_ub (k_ub * (1 + k_off / (alpha * k_ub))),
      rat_mul_inv hkub hden,
      Rat.mul_comm (1 + k_off / (alpha * k_ub))⁻¹ k_ub⁻¹,
      ← Rat.mul_assoc k_ub k_ub⁻¹ (1 + k_off / (alpha * k_ub))⁻¹,
      Rat.mul_inv_cancel k_ub hkub, Rat.one_mul,
      Rat.div_def 1 (1 + k_off / (alpha * k_ub)), Rat.one_mul]

/-- **Theorem 7a (Exact General-`N` Sabatier Catalytic Volcano Theorem):**
    For `N = m + 2 >= 2` gated steps (`m : Nat`), define the interior Sabatier cooperativity
    `alphaOpt = ((m + 1) * k_off) / k_ub` (equivalently `N_ub * k_off / k_ub` for `1` E2-priming
    step plus `N_ub = m + 1` ubiquitin transfers). For every `alpha > 0`:
    (1) `vTurn(alpha, m + 2) <= vTurn(alphaOpt, m + 2)`, and
    (2) whenever `alpha != alphaOpt`, strictly `vTurn(alpha, m + 2) < vTurn(alphaOpt, m + 2)`! -/
theorem sabatier_catalytic_turnover_volcano (k_ub k_off alpha : Rat) (m : Nat)
    (hkub : 0 < k_ub) (hkoff : 0 < k_off) (ha : 0 < alpha) :
    let alphaOpt := (natRat (m + 1) * k_off) / k_ub
    vTurn k_ub k_off alpha (m + 2) ≤ vTurn k_ub k_off alphaOpt (m + 2) ∧
      (alpha ≠ alphaOpt →
        vTurn k_ub k_off alpha (m + 2) < vTurn k_ub k_off alphaOpt (m + 2)) := by
  intro alphaOpt
  -- Prove strict `<` for `alpha ≠ alphaOpt`; equality at `alpha = alphaOpt` gives `≤`!
  have hstrict : alpha ≠ alphaOpt →
      vTurn k_ub k_off alpha (m + 2) < vTurn k_ub k_off alphaOpt (m + 2) := by
    intro hne
    have hkub0 : k_ub ≠ 0 := Rat.ne_of_gt hkub
    have hkoff0 : k_off ≠ 0 := Rat.ne_of_gt hkoff
    have ha0 : alpha ≠ 0 := Rat.ne_of_gt ha
    have hm1_pos : 0 < natRat (m + 1) := natRat_succ_pos m
    have hm1_0 : natRat (m + 1) ≠ 0 := Rat.ne_of_gt hm1_pos
    have hm2_pos : 0 < natRat (m + 2) := natRat_succ_pos (m + 1)
    have hm2_0 : natRat (m + 2) ≠ 0 := Rat.ne_of_gt hm2_pos
    have haOpt_pos : 0 < alphaOpt :=
      rat_div_pos (Rat.mul_pos hm1_pos hkoff) hkub
    have haOpt0 : alphaOpt ≠ 0 := Rat.ne_of_gt haOpt_pos
    -- Set `u = k_off / (alpha * k_ub)` and `uOpt = 1 / natRat (m + 1)`
    let u := k_off / (alpha * k_ub)
    let uOpt := 1 / natRat (m + 1)
    have hu_pos : 0 < u := rat_div_pos hkoff (Rat.mul_pos ha hkub)
    have huOpt_pos : 0 < uOpt := rat_div_pos (by decide : (0 : Rat) < 1) hm1_pos
    have h1u_pos : 0 < 1 + u := by grind
    have h1uOpt_pos : 0 < 1 + uOpt := by grind
    have huOpt_ident : k_off / (alphaOpt * k_ub) = uOpt := by
      show k_off / (((natRat (m + 1) * k_off) / k_ub) * k_ub) = 1 / natRat (m + 1)
      rw [rat_div_mul_cancel hkub0,
          Rat.div_def k_off (natRat (m + 1) * k_off),
          rat_mul_inv hm1_0 hkoff0,
          ← Rat.mul_assoc k_off k_off⁻¹ (natRat (m + 1))⁻¹,
          Rat.mul_inv_cancel k_off hkoff0, Rat.one_mul,
          Rat.div_def 1 (natRat (m + 1)), Rat.one_mul]
    -- Express `vTurn` in terms of `u` and `uOpt`
    have hv_form : ∀ (a x : Rat), a ≠ 0 → 1 + x ≠ 0 → x = k_off / (a * k_ub) →
        vTurn k_ub k_off a (m + 2) = (k_ub * x) / ratPow (1 + x) (m + 2) := by
      intro a x ha_nz h1x hx
      unfold vTurn pUbN
      have hp := pUb1_inv_form k_ub k_off a hkub0 ha_nz (by rw [← hx]; exact h1x)
      rw [← hx] at hp
      rw [hp, ratPow_div 1 (1 + x) h1x (m + 2), ratPow_one (m + 2)]
      have hkrel : k_off / a = k_ub * x := by
        calc
          k_off / a = k_off * a⁻¹ := by rw [Rat.div_def]
          _ = k_off * (a⁻¹ * (k_ub⁻¹ * k_ub)) := by rw [Rat.inv_mul_cancel k_ub hkub0, Rat.mul_one]
          _ = k_off * ((a⁻¹ * k_ub⁻¹) * k_ub) := by rw [← Rat.mul_assoc a⁻¹ k_ub⁻¹ k_ub]
          _ = k_off * ((k_ub⁻¹ * a⁻¹) * k_ub) := by rw [Rat.mul_comm a⁻¹ k_ub⁻¹]
          _ = (k_off * (k_ub⁻¹ * a⁻¹)) * k_ub := by rw [← Rat.mul_assoc]
          _ = k_ub * (k_off * (k_ub⁻¹ * a⁻¹)) := by rw [Rat.mul_comm]
          _ = k_ub * (k_off / (a * k_ub)) := by rw [← rat_mul_inv ha_nz hkub0, ← Rat.div_def]
          _ = k_ub * x := by rw [← hx]
      rw [hkrel, Rat.div_def 1 (ratPow (1 + x) (m + 2)), Rat.one_mul, ← Rat.div_def]
    have hv_a := hv_form alpha u ha0 (Rat.ne_of_gt h1u_pos) rfl
    have hv_opt := hv_form alphaOpt uOpt haOpt0 (Rat.ne_of_gt h1uOpt_pos) huOpt_ident.symm
    rw [hv_a, hv_opt]
    -- Construct Bernoulli variable `z = (natRat (m + 1) * u - 1) / natRat (m + 2)`
    let z := (natRat (m + 1) * u - 1) / natRat (m + 2)
    have h1z_eq : 1 + z = (natRat (m + 1) * (1 + u)) / natRat (m + 2) := by
      apply rat_eq_of_mul_right_cancel hm2_0
      rw [Rat.add_mul, Rat.one_mul, rat_div_mul_cancel hm2_0,
          rat_div_mul_cancel hm2_0, Rat.mul_add, Rat.mul_one]
      have hm2_step : natRat (m + 2) = natRat (m + 1) + 1 := rfl
      rw [hm2_step]
      grind
    have h1z_pos : 0 < 1 + z := by
      rw [h1z_eq]
      exact rat_div_pos (Rat.mul_pos hm1_pos h1u_pos) hm2_pos
    have hz_ne0 : z ≠ 0 := by
      intro hz0
      have hnum0 : natRat (m + 1) * u - 1 = 0 := by
        have h1 := congrArg (· * natRat (m + 2)) hz0
        rw [rat_div_mul_cancel hm2_0, Rat.zero_mul] at h1
        exact h1
      have hmu1 : natRat (m + 1) * u = 1 := by grind
      -- Multiply `natRat (m + 1) * (k_off / (alpha * k_ub)) = 1` by `alpha` and divide
      have hu_eq : u = 1 / natRat (m + 1) := by
        have h1 := congrArg (fun t => t / natRat (m + 1)) hmu1
        rw [rat_mul_div_cancel_left hm1_0] at h1
        exact h1
      -- Since `k_off / (alpha * k_ub) = k_off / (alphaOpt * k_ub)`, `alpha = alphaOpt`!
      have hden_eq : alpha * k_ub = alphaOpt * k_ub := by
        have heq_u : k_off / (alpha * k_ub) = k_off / (alphaOpt * k_ub) := by
          rw [huOpt_ident]; exact hu_eq
        have h1 := congrArg (fun t => (t * (alpha * k_ub)) * (alphaOpt * k_ub)) heq_u
        have hak : alpha * k_ub ≠ 0 := rat_mul_ne_zero ha0 hkub0
        have haok : alphaOpt * k_ub ≠ 0 := rat_mul_ne_zero haOpt0 hkub0
        rw [rat_div_mul_cancel hak,
            Rat.mul_comm ((k_off / (alphaOpt * k_ub)) * (alpha * k_ub)) (alphaOpt * k_ub),
            ← Rat.mul_assoc (alphaOpt * k_ub) (k_off / (alphaOpt * k_ub)) (alpha * k_ub),
            Rat.mul_comm (alphaOpt * k_ub) (k_off / (alphaOpt * k_ub)),
            rat_div_mul_cancel haok] at h1
        have h2 : (alphaOpt * k_ub) * k_off = (alpha * k_ub) * k_off := by
          rw [Rat.mul_comm (alphaOpt * k_ub) k_off, Rat.mul_comm (alpha * k_ub) k_off]
          exact h1
        exact (rat_eq_of_mul_right_cancel hkoff0 h2).symm
      exact hne (rat_eq_of_mul_right_cancel hkub0 hden_eq)
    -- Apply strict Bernoulli inequality!
    have hbern := bernoulli_strict h1z_pos hz_ne0 m
    have hlin_z : 1 + natRat (m + 2) * z = u / uOpt := by
      have hmz : natRat (m + 2) * z = natRat (m + 1) * u - 1 := by
        show natRat (m + 2) * ((natRat (m + 1) * u - 1) / natRat (m + 2)) = natRat (m + 1) * u - 1
        rw [Rat.mul_comm (natRat (m + 2)), rat_div_mul_cancel hm2_0]
      have hu_div : u / uOpt = natRat (m + 1) * u := by
        show u / (1 / natRat (m + 1)) = natRat (m + 1) * u
        rw [Rat.div_def 1 (natRat (m + 1)), Rat.one_mul,
            Rat.div_def u (natRat (m + 1))⁻¹, rat_inv_inv hm1_0, Rat.mul_comm]
      rw [hmz, hu_div]
      grind
    have hprod_1u : (1 + uOpt) * (1 + z) = 1 + u := by
      have h1uOpt_eq : 1 + uOpt = natRat (m + 2) / natRat (m + 1) := by
        apply rat_eq_of_mul_right_cancel hm1_0
        show (1 + 1 / natRat (m + 1)) * natRat (m + 1) = (natRat (m + 2) / natRat (m + 1)) * natRat (m + 1)
        rw [Rat.add_mul, Rat.one_mul, rat_div_mul_cancel hm1_0, rat_div_mul_cancel hm1_0]
        rfl
      rw [h1uOpt_eq, h1z_eq]
      apply rat_eq_of_mul_right_cancel hm2_0
      rw [Rat.mul_assoc (natRat (m + 2) / natRat (m + 1)),
          rat_div_mul_cancel hm2_0,
          Rat.mul_comm (natRat (m + 2) / natRat (m + 1)) (natRat (m + 1) * (1 + u))]
      have hcancel : (natRat (m + 1) * (1 + u)) * (natRat (m + 2) / natRat (m + 1)) =
          (1 + u) * natRat (m + 2) := by
        calc
          (natRat (m + 1) * (1 + u)) * (natRat (m + 2) / natRat (m + 1))
            = ((1 + u) * natRat (m + 1)) * (natRat (m + 2) / natRat (m + 1)) := by
                rw [Rat.mul_comm (natRat (m + 1)) (1 + u)]
          _ = (1 + u) * (natRat (m + 1) * (natRat (m + 2) / natRat (m + 1))) := by
                rw [Rat.mul_assoc]
          _ = (1 + u) * ((natRat (m + 2) / natRat (m + 1)) * natRat (m + 1)) := by
                rw [Rat.mul_comm (natRat (m + 1)) (natRat (m + 2) / natRat (m + 1))]
          _ = (1 + u) * natRat (m + 2) := by
                rw [rat_div_mul_cancel hm1_0]
      exact hcancel
    rw [hlin_z] at hbern
    have hpow_opt_pos : 0 < ratPow (1 + uOpt) (m + 2) := ratPow_pos h1uOpt_pos (m + 2)
    have hpow_u_pos : 0 < ratPow (1 + u) (m + 2) := ratPow_pos h1u_pos (m + 2)
    have hmul1 : (u / uOpt) * (uOpt * ratPow (1 + uOpt) (m + 2)) <
        ratPow (1 + z) (m + 2) * (uOpt * ratPow (1 + uOpt) (m + 2)) :=
      Rat.mul_lt_mul_of_pos_right hbern (Rat.mul_pos huOpt_pos hpow_opt_pos)
    have hl1 : (u / uOpt) * (uOpt * ratPow (1 + uOpt) (m + 2)) = u * ratPow (1 + uOpt) (m + 2) := by
      rw [← Rat.mul_assoc (u / uOpt) uOpt, rat_div_mul_cancel (Rat.ne_of_gt huOpt_pos)]
    have hr1 : ratPow (1 + z) (m + 2) * (uOpt * ratPow (1 + uOpt) (m + 2)) =
        uOpt * ratPow (1 + u) (m + 2) := by
      calc
        ratPow (1 + z) (m + 2) * (uOpt * ratPow (1 + uOpt) (m + 2))
          = (ratPow (1 + z) (m + 2) * uOpt) * ratPow (1 + uOpt) (m + 2) := by rw [← Rat.mul_assoc]
        _ = (uOpt * ratPow (1 + z) (m + 2)) * ratPow (1 + uOpt) (m + 2) := by rw [Rat.mul_comm (ratPow (1 + z) (m + 2)) uOpt]
        _ = uOpt * (ratPow (1 + uOpt) (m + 2) * ratPow (1 + z) (m + 2)) := by
              rw [Rat.mul_assoc, Rat.mul_comm (ratPow (1 + z) (m + 2)) (ratPow (1 + uOpt) (m + 2))]
        _ = uOpt * ratPow ((1 + uOpt) * (1 + z)) (m + 2) := by rw [← ratPow_mul]
        _ = uOpt * ratPow (1 + u) (m + 2) := by rw [hprod_1u]
    rw [hl1, hr1] at hmul1
    have hmul_kub : (k_ub * u) * ratPow (1 + uOpt) (m + 2) < (k_ub * uOpt) * ratPow (1 + u) (m + 2) := by
      have h2 := Rat.mul_lt_mul_of_pos_left hmul1 hkub
      rw [← Rat.mul_assoc k_ub u, ← Rat.mul_assoc k_ub uOpt] at h2
      exact h2
    have hdiv1 := rat_div_lt_div_of_pos_right (Rat.mul_pos hpow_u_pos hpow_opt_pos) hmul_kub
    have hl2 : ((k_ub * u) * ratPow (1 + uOpt) (m + 2)) /
        (ratPow (1 + u) (m + 2) * ratPow (1 + uOpt) (m + 2)) =
        (k_ub * u) / ratPow (1 + u) (m + 2) := by
      rw [Rat.div_def, rat_mul_inv (Rat.ne_of_gt hpow_u_pos) (Rat.ne_of_gt hpow_opt_pos),
          ← Rat.mul_assoc ((k_ub * u) * ratPow (1 + uOpt) (m + 2)),
          Rat.mul_assoc (k_ub * u) (ratPow (1 + uOpt) (m + 2)) (ratPow (1 + uOpt) (m + 2))⁻¹,
          Rat.mul_inv_cancel _ (Rat.ne_of_gt hpow_opt_pos), Rat.mul_one, ← Rat.div_def]
    have hr2 : ((k_ub * uOpt) * ratPow (1 + u) (m + 2)) /
        (ratPow (1 + u) (m + 2) * ratPow (1 + uOpt) (m + 2)) =
        (k_ub * uOpt) / ratPow (1 + uOpt) (m + 2) := by
      rw [Rat.mul_comm (ratPow (1 + u) (m + 2)) (ratPow (1 + uOpt) (m + 2)),
          Rat.div_def, rat_mul_inv (Rat.ne_of_gt hpow_opt_pos) (Rat.ne_of_gt hpow_u_pos),
          ← Rat.mul_assoc ((k_ub * uOpt) * ratPow (1 + u) (m + 2)),
          Rat.mul_assoc (k_ub * uOpt) (ratPow (1 + u) (m + 2)) (ratPow (1 + u) (m + 2))⁻¹,
          Rat.mul_inv_cancel _ (Rat.ne_of_gt hpow_u_pos), Rat.mul_one, ← Rat.div_def]
    rw [hl2, hr2] at hdiv1
    exact hdiv1
  refine ⟨?_, hstrict⟩
  by_cases heq : alpha = alphaOpt
  · rw [heq]; exact Rat.le_refl
  · exact rat_le_of_lt (hstrict heq)

/-- **Theorem 7b (Sabatier Product-Release Trapping Decay at High Cooperativity `alpha -> infinity`):**
    For any `N = n + 1 >= 1`, `vTurn(alpha, n + 1) < k_off / alpha`; hence for every `eps > 0`,
    hyper-stabilization `alpha > k_off / eps` forces `vTurn(alpha, n + 1) < eps`. -/
theorem sabatier_hyperstabilization_decay (k_ub k_off alpha eps : Rat) (n : Nat)
    (hkub : 0 < k_ub) (hkoff : 0 < k_off) (ha : 0 < alpha) (heps : 0 < eps) :
    vTurn k_ub k_off alpha (n + 1) < k_off / alpha ∧
      (k_off / eps < alpha → vTurn k_ub k_off alpha (n + 1) < eps) := by
  have hq : 0 < k_off / alpha := rat_div_pos hkoff ha
  have hden : 0 < k_ub + k_off / alpha := by grind
  have hp_pos : 0 < pUb1 k_ub k_off alpha := by
    unfold pUb1; exact rat_div_pos hkub hden
  have hp_lt1 : pUb1 k_ub k_off alpha < 1 := by
    unfold pUb1
    have h1 : k_ub / (k_ub + k_off / alpha) < (k_ub + k_off / alpha) / (k_ub + k_off / alpha) :=
      rat_div_lt_div_of_pos_right hden (by grind)
    rw [rat_div_self (Rat.ne_of_gt hden)] at h1
    exact h1
  have hpow_lt1 : pUbN k_ub k_off alpha (n + 1) < 1 := by
    unfold pUbN
    exact ratPow_lt_one hp_pos hp_lt1 n
  have hv_lt : vTurn k_ub k_off alpha (n + 1) < k_off / alpha := by
    unfold vTurn
    have h1 := Rat.mul_lt_mul_of_pos_left hpow_lt1 hq
    rw [Rat.mul_one] at h1
    exact h1
  refine ⟨hv_lt, ?_⟩
  intro ha_gt
  have hq_eps : k_off / alpha < eps := by
    have hdiv_pos : 0 < k_off / eps := rat_div_pos hkoff heps
    have h1 : k_off / alpha < k_off / (k_off / eps) :=
      rat_div_lt_div_of_pos_left hkoff hdiv_pos ha_gt
    rw [rat_div_div_self (Rat.ne_of_gt hkoff) (Rat.ne_of_gt heps)] at h1
    exact h1
  exact rat_lt_trans hv_lt hq_eps

/-! ## Theorem 8: Binary Occupancy Self-Antagonism on Scaffolding vs. Catalytic Targets -/

/-- **Theorem 8 (Binary Occupancy Self-Antagonism & Scaffolding Rebound):**
    Define binary warhead occupancy `occBin = (p * d / Kp) / Pt`, ternary degradation-competent
    occupancy `occTern = T / Pt`, catalytic-pocket residual activity `sigCat = 1 - occBin - occTern`
    (`= p / Pt`, inhibited by both `[PD]` and `[PED]`), and distal scaffolding residual activity
    `sigScaf = 1 - occTern` (silenced only by ternary degradation `[PED]`).
    For all `d > 0`:
    (1) `occTern <= (alpha * Et) / d`,
    (2) `1 - (Kp + alpha * Et) / (Kp + d) <= occBin <= 1` and `sigScaf - sigCat = occBin`, and
    (3) for any `eps > 0`, whenever `d > (Kp + alpha * Et) / eps`, simultaneously:
        `occTern < eps`, `1 - eps < occBin`, `sigCat < eps`, AND `1 - eps < sigScaf`! -/
theorem binary_occupancy_self_antagonism (Pt Et p e d Kp Ke alpha T eps : Rat)
    (hPt_pos : 0 < Pt) (hEt_pos : 0 < Et)
    (hp : 0 ≤ p) (_he : 0 ≤ e) (hT0 : 0 ≤ T) (_hTP : T ≤ Pt) (hTE : T ≤ Et)
    (hKp : 0 < Kp) (hKe : 0 < Ke) (halpha : 0 < alpha) (hd : 0 < d) (heps : 0 < eps)
    (hPt : Pt = p + (p * d) / Kp + T)
    (helim : (Pt - T) * (Et - T) * alpha * d = T * (Kp + d) * (Ke + d)) :
    let occBin := ((p * d) / Kp) / Pt
    let occTern := T / Pt
    let sigCat := 1 - occBin - occTern
    let sigScaf := 1 - occTern
    occTern ≤ (alpha * Et) / d ∧
      1 - (Kp + alpha * Et) / (Kp + d) ≤ occBin ∧
      occBin ≤ 1 ∧
      sigScaf - sigCat = occBin ∧
      ((Kp + alpha * Et) / eps < d →
        occTern < eps ∧ 1 - eps < occBin ∧ sigCat < eps ∧ 1 - eps < sigScaf) := by
  intro occBin occTern sigCat sigScaf
  have hPt0 : Pt ≠ 0 := Rat.ne_of_gt hPt_pos
  have hd0 : d ≠ 0 := Rat.ne_of_gt hd
  have hKp0 : Kp ≠ 0 := Rat.ne_of_gt hKp
  have hKpd_pos : 0 < Kp + d := by grind
  have hKpd0 : Kp + d ≠ 0 := Rat.ne_of_gt hKpd_pos
  -- 1. `occTern <= (alpha * Et) / d`
  have hdd_le : d * d ≤ (Kp + d) * (Ke + d) := by
    have h1 : d * d ≤ (Kp + d) * d := Rat.mul_le_mul_of_nonneg_right (by grind) (rat_le_of_lt hd)
    have h2 : (Kp + d) * d ≤ (Kp + d) * (Ke + d) :=
      Rat.mul_le_mul_of_nonneg_left (by grind) (rat_le_of_lt hKpd_pos)
    exact rat_le_trans h1 h2
  have hprod_le : (Pt - T) * (Et - T) ≤ Pt * Et := by
    have h1 : (Pt - T) * (Et - T) ≤ Pt * (Et - T) :=
      Rat.mul_le_mul_of_nonneg_right (by grind) (by grind)
    have h2 : Pt * (Et - T) ≤ Pt * Et :=
      Rat.mul_le_mul_of_nonneg_left (by grind) (rat_le_of_lt hPt_pos)
    exact rat_le_trans h1 h2
  have hTdd_le : T * (d * d) ≤ (Pt * Et * alpha) * d := by
    have h1 : T * (d * d) ≤ T * ((Kp + d) * (Ke + d)) :=
      Rat.mul_le_mul_of_nonneg_left hdd_le hT0
    rw [← Rat.mul_assoc T (Kp + d) (Ke + d), ← helim] at h1
    have h2 : (Pt - T) * (Et - T) * alpha ≤ Pt * Et * alpha :=
      Rat.mul_le_mul_of_nonneg_right hprod_le (rat_le_of_lt halpha)
    have h3 : ((Pt - T) * (Et - T) * alpha) * d ≤ (Pt * Et * alpha) * d :=
      Rat.mul_le_mul_of_nonneg_right h2 (rat_le_of_lt hd)
    exact rat_le_trans h1 h3
  have hTd_le : T * d ≤ Pt * (alpha * Et) := by
    have h1 := rat_div_le_div_of_pos_right hd hTdd_le
    rw [← Rat.mul_assoc T d d, rat_mul_div_cancel_right hd0,
        rat_mul_div_cancel_right hd0] at h1
    have hcomm : Pt * Et * alpha = Pt * (alpha * Et) := by
      rw [Rat.mul_assoc Pt Et alpha, Rat.mul_comm Et alpha]
    rw [hcomm] at h1
    exact h1
  have htern_ub : occTern ≤ (alpha * Et) / d := by
    show T / Pt ≤ (alpha * Et) / d
    have h1 := rat_div_le_div_of_pos_right (Rat.mul_pos hPt_pos hd) hTd_le
    rw [rat_mul_div_mul_right T Pt d hPt0 hd0,
        rat_mul_div_mul_left (alpha * Et) d Pt hd0 hPt0] at h1
    exact h1
  -- 2. Exact relation `occBin = (1 - occTern) * (d / (Kp + d))`
  have hp_rel : p * (Kp + d) = (Pt - T) * Kp := by
    have h1 : Pt - T = p + (p * d) / Kp := by grind
    rw [h1, Rat.add_mul, rat_div_mul_cancel hKp0, Rat.mul_add]
  have hbin_eq : occBin = (1 - occTern) * (d / (Kp + d)) := by
    show ((p * d) / Kp) / Pt = (1 - T / Pt) * (d / (Kp + d))
    apply rat_eq_of_mul_right_cancel (rat_mul_ne_zero hPt0 hKpd0)
    have hl : (((p * d) / Kp) / Pt) * (Pt * (Kp + d)) = (Pt - T) * d := by
      rw [← Rat.mul_assoc (((p * d) / Kp) / Pt) Pt (Kp + d),
          rat_div_mul_cancel hPt0]
      apply rat_eq_of_mul_right_cancel hKp0
      calc
        (((p * d) / Kp) * (Kp + d)) * Kp
          = ((p * d) / Kp) * Kp * (Kp + d) := by
              rw [Rat.mul_assoc ((p * d) / Kp) (Kp + d) Kp,
                  Rat.mul_comm (Kp + d) Kp, ← Rat.mul_assoc]
        _ = (p * d) * (Kp + d) := by rw [rat_div_mul_cancel hKp0]
        _ = (p * (Kp + d)) * d := by
              rw [Rat.mul_assoc p d (Kp + d), Rat.mul_comm d (Kp + d), ← Rat.mul_assoc]
        _ = ((Pt - T) * Kp) * d := by rw [hp_rel]
        _ = ((Pt - T) * d) * Kp := by
              rw [Rat.mul_assoc (Pt - T) Kp d, Rat.mul_comm Kp d, ← Rat.mul_assoc]
    have hr : ((1 - T / Pt) * (d / (Kp + d))) * (Pt * (Kp + d)) = (Pt - T) * d := by
      have h1Pt : (1 - T / Pt) * Pt = Pt - T := by
        have hs : 1 - T / Pt = 1 + -(T / Pt) := by grind
        rw [hs, Rat.add_mul, Rat.one_mul]
        have hn : (-(T / Pt)) * Pt = -T := by
          have hz : ((T / Pt) + -(T / Pt)) * Pt = 0 := by
            have h0 : (T / Pt) + -(T / Pt) = 0 := by grind
            rw [h0, Rat.zero_mul]
          rw [Rat.add_mul, rat_div_mul_cancel hPt0] at hz
          grind
        rw [hn]
        grind
      calc
        ((1 - T / Pt) * (d / (Kp + d))) * (Pt * (Kp + d))
          = ((1 - T / Pt) * Pt) * ((d / (Kp + d)) * (Kp + d)) := by
              simp only [Rat.mul_assoc]
              congr 1
              rw [← Rat.mul_assoc (d / (Kp + d)) Pt (Kp + d),
                  Rat.mul_comm (d / (Kp + d)) Pt,
                  Rat.mul_assoc Pt (d / (Kp + d)) (Kp + d)]
        _ = (Pt - T) * d := by rw [h1Pt, rat_div_mul_cancel hKpd0]
    rw [hl, hr]
  have hbin_lb : 1 - (Kp + alpha * Et) / (Kp + d) ≤ occBin := by
    rw [hbin_eq]
    have hd_frac_pos : 0 < d / (Kp + d) := rat_div_pos hd hKpd_pos
    have h1_sub : 1 - (alpha * Et) / d ≤ 1 - occTern := by grind
    have hmul := Rat.mul_le_mul_of_nonneg_right h1_sub (rat_le_of_lt hd_frac_pos)
    have hsimp : (1 - (alpha * Et) / d) * (d / (Kp + d)) =
        1 - (Kp + alpha * Et) / (Kp + d) := by
      apply rat_eq_of_mul_right_cancel hKpd0
      rw [Rat.mul_assoc (1 - (alpha * Et) / d) (d / (Kp + d)) (Kp + d),
          rat_div_mul_cancel hKpd0]
      have hs1 : (1 - (alpha * Et) / d) * d = d - alpha * Et := by
        have hs : 1 - (alpha * Et) / d = 1 + -((alpha * Et) / d) := by grind
        rw [hs, Rat.add_mul, Rat.one_mul]
        have hn : (-((alpha * Et) / d)) * d = -(alpha * Et) := by
          have hz : (((alpha * Et) / d) + -((alpha * Et) / d)) * d = 0 := by
            have h0 : ((alpha * Et) / d) + -((alpha * Et) / d) = 0 := by grind
            rw [h0, Rat.zero_mul]
          rw [Rat.add_mul, rat_div_mul_cancel hd0] at hz
          grind
        rw [hn]
        grind
      have hs2 : (1 - (Kp + alpha * Et) / (Kp + d)) * (Kp + d) = d - alpha * Et := by
        have hs : 1 - (Kp + alpha * Et) / (Kp + d) = 1 + -((Kp + alpha * Et) / (Kp + d)) := by grind
        rw [hs, Rat.add_mul, Rat.one_mul]
        have hn : (-((Kp + alpha * Et) / (Kp + d))) * (Kp + d) = -(Kp + alpha * Et) := by
          have hz : (((Kp + alpha * Et) / (Kp + d)) + -((Kp + alpha * Et) / (Kp + d))) * (Kp + d) = 0 := by
            have h0 : ((Kp + alpha * Et) / (Kp + d)) + -((Kp + alpha * Et) / (Kp + d)) = 0 := by grind
            rw [h0, Rat.zero_mul]
          rw [Rat.add_mul, rat_div_mul_cancel hKpd0] at hz
          grind
        rw [hn]
        grind
      rw [hs1, hs2]
    rw [hsimp] at hmul
    exact hmul
  have hbin_ub : occBin ≤ 1 := by
    show ((p * d) / Kp) / Pt ≤ 1
    have hpd_le : (p * d) / Kp ≤ Pt := by grind
    have h1 := rat_div_le_div_of_pos_right hPt_pos hpd_le
    rw [rat_div_self hPt0] at h1
    exact h1
  have hgap : sigScaf - sigCat = occBin := by
    show (1 - occTern) - (1 - occBin - occTern) = occBin
    grind
  -- 3. High-dose threshold implications when `(Kp + alpha * Et) / eps < d`
  have hhigh : (Kp + alpha * Et) / eps < d →
      occTern < eps ∧ 1 - eps < occBin ∧ sigCat < eps ∧ 1 - eps < sigScaf := by
    intro hd_gt
    have hnum_pos : 0 < Kp + alpha * Et := by
      have haE : 0 < alpha * Et := Rat.mul_pos halpha hEt_pos
      grind
    have hq_pos : 0 < (Kp + alpha * Et) / eps := rat_div_pos hnum_pos heps
    have hrat_eps : (Kp + alpha * Et) / d < eps := by
      have h1 : (Kp + alpha * Et) / d < (Kp + alpha * Et) / ((Kp + alpha * Et) / eps) :=
        rat_div_lt_div_of_pos_left hnum_pos hq_pos hd_gt
      rw [rat_div_div_self (Rat.ne_of_gt hnum_pos) (Rat.ne_of_gt heps)] at h1
      exact h1
    have haE_lt : (alpha * Et) / d < (Kp + alpha * Et) / d :=
      rat_div_lt_div_of_pos_right hd (by grind)
    have htern_eps : occTern < eps :=
      rat_lt_trans (rat_lt_of_le_of_lt htern_ub haE_lt) hrat_eps
    have hKpd_eps : (Kp + alpha * Et) / (Kp + d) < eps := by
      have h1 : (Kp + alpha * Et) / (Kp + d) < (Kp + alpha * Et) / d :=
        rat_div_lt_div_of_pos_left hnum_pos hd (by grind)
      exact rat_lt_trans h1 hrat_eps
    have hbin_eps : 1 - eps < occBin := by grind
    have hscaf_eps : 1 - eps < sigScaf := by
      show 1 - eps < 1 - occTern
      grind
    -- Notice `sigCat = p / Pt <= Kp / (Kp + d) < (Kp + alpha * Et) / (Kp + d) < eps`!
    have hsigCat_eq : sigCat = p / Pt := by
      show 1 - ((p * d) / Kp) / Pt - T / Pt = p / Pt
      apply rat_eq_of_mul_right_cancel hPt0
      rw [rat_div_mul_cancel hPt0]
      have hs : 1 - ((p * d) / Kp) / Pt - T / Pt =
          1 + -(((p * d) / Kp) / Pt) + -(T / Pt) := by grind
      rw [hs, Rat.add_mul, Rat.add_mul, Rat.one_mul]
      have hn1 : (-(((p * d) / Kp) / Pt)) * Pt = -((p * d) / Kp) := by
        have hz : ((((p * d) / Kp) / Pt) + -(((p * d) / Kp) / Pt)) * Pt = 0 := by
          have h0 : (((p * d) / Kp) / Pt) + -(((p * d) / Kp) / Pt) = 0 := by grind
          rw [h0, Rat.zero_mul]
        rw [Rat.add_mul, rat_div_mul_cancel hPt0] at hz
        grind
      have hn2 : (-(T / Pt)) * Pt = -T := by
        have hz : ((T / Pt) + -(T / Pt)) * Pt = 0 := by
          have h0 : (T / Pt) + -(T / Pt) = 0 := by grind
          rw [h0, Rat.zero_mul]
        rw [Rat.add_mul, rat_div_mul_cancel hPt0] at hz
        grind
      rw [hn1, hn2]
      grind
    have hpPt_le : p / Pt ≤ Kp / (Kp + d) := by
      have hp_le : p * (Kp + d) ≤ Pt * Kp := by
        rw [hp_rel]
        exact Rat.mul_le_mul_of_nonneg_right (by grind) (rat_le_of_lt hKp)
      have h1 := rat_div_le_div_of_pos_right (Rat.mul_pos hPt_pos hKpd_pos) hp_le
      rw [rat_mul_div_mul_right p Pt (Kp + d) hPt0 hKpd0,
          rat_mul_div_mul_left Kp (Kp + d) Pt hKpd0 hPt0] at h1
      exact h1
    have hKp_lt_num : Kp / (Kp + d) < (Kp + alpha * Et) / (Kp + d) := by
      have haE : 0 < alpha * Et := Rat.mul_pos halpha hEt_pos
      exact rat_div_lt_div_of_pos_right hKpd_pos (by grind)
    have hcat_eps : sigCat < eps := by
      rw [hsigCat_eq]
      exact rat_lt_trans (rat_lt_of_le_of_lt hpPt_le hKp_lt_num) hKpd_eps
    exact ⟨htern_eps, hbin_eps, hcat_eps, hscaf_eps⟩
  exact ⟨htern_ub, hbin_lb, hbin_ub, hgap, hhigh⟩

/-! ## Theorem 9: Two-Compartment Efflux Peak-Shift Invariance & bRo5 Solubility–Efflux Clipping Wall -/

/-- Dimensionless active-efflux asymmetry ratio `R_eff = (P_in + k_pump) / P_in >= 1`,
    where `P_in > 0` is passive membrane influx permeability and `k_pump >= 0` is unidirectional
    ATP-dependent efflux clearance (e.g., `ABCB1` / `P-gp` or `ABCG2` / `BCRP`). -/
def effluxAsymmetry (P_in k_pump : Rat) : Rat :=
  (P_in + k_pump) / P_in

/-- Steady-state intracellular unbound degrader concentration `d_cell = (f_u / R_eff) * d_ext`
    resulting from two-compartment flux balance `P_in * f_u * d_ext = (P_in + k_pump) * d_cell`. -/
def intracellularFreeDrug (P_in k_pump f_u d_ext : Rat) : Rat :=
  (f_u / effluxAsymmetry P_in k_pump) * d_ext

/-- Required nominal extracellular dose `d_ext = (R_eff / f_u) * d_cell` to achieve a target
    intracellular free concentration `d_cell`. -/
def extDoseRequired (P_in k_pump f_u d_cell : Rat) : Rat :=
  (effluxAsymmetry P_in k_pump / f_u) * d_cell

private theorem effluxAsymmetry_eq_one_add (P_in k_pump : Rat) (hPin : P_in ≠ 0) :
    effluxAsymmetry P_in k_pump = 1 + k_pump / P_in := by
  unfold effluxAsymmetry
  rw [rat_add_div, rat_div_self hPin]

private theorem effluxAsymmetry_ge_one (P_in k_pump : Rat) (hPin : 0 < P_in) (hkp : 0 ≤ k_pump) :
    1 ≤ effluxAsymmetry P_in k_pump := by
  rw [effluxAsymmetry_eq_one_add P_in k_pump (Rat.ne_of_gt hPin)]
  have hq : 0 ≤ k_pump / P_in := rat_div_nonneg hkp hPin
  grind

private theorem intracellular_extDose_cancel (P_in k_pump f_u d_cell : Rat)
    (hPin : 0 < P_in) (hkp : 0 ≤ k_pump) (hfu : 0 < f_u) :
    intracellularFreeDrug P_in k_pump f_u (extDoseRequired P_in k_pump f_u d_cell) = d_cell := by
  unfold intracellularFreeDrug extDoseRequired
  have hR_ge1 : 1 ≤ effluxAsymmetry P_in k_pump := effluxAsymmetry_ge_one P_in k_pump hPin hkp
  have hR_pos : 0 < effluxAsymmetry P_in k_pump := by grind
  have hR0 : effluxAsymmetry P_in k_pump ≠ 0 := Rat.ne_of_gt hR_pos
  have hfu0 : f_u ≠ 0 := Rat.ne_of_gt hfu
  calc
    (f_u / effluxAsymmetry P_in k_pump) * ((effluxAsymmetry P_in k_pump / f_u) * d_cell)
      = ((f_u / effluxAsymmetry P_in k_pump) * (effluxAsymmetry P_in k_pump / f_u)) * d_cell := by
          rw [← Rat.mul_assoc]
    _ = 1 * d_cell := by
          congr 1
          calc
            (f_u * (effluxAsymmetry P_in k_pump)⁻¹) * (effluxAsymmetry P_in k_pump * f_u⁻¹)
              = f_u * (((effluxAsymmetry P_in k_pump)⁻¹ * effluxAsymmetry P_in k_pump) * f_u⁻¹) := by
                  simp only [Rat.mul_assoc]
            _ = f_u * (1 * f_u⁻¹) := by rw [Rat.inv_mul_cancel _ hR0]
            _ = 1 := by rw [Rat.one_mul, Rat.mul_inv_cancel f_u hfu0]
    _ = d_cell := by rw [Rat.one_mul]

/-- **Theorem 9a-b (Two-Compartment Efflux Peak-Shift & Dynamic-Range Invariance):**
    Under two-compartment steady-state balance `P_in * f_u * d_ext = (P_in + k_pump) * d_cell`
    (`P_in > 0, k_pump >= 0, f_u > 0, sP > 0, sE > 0`):
    (1) `d_cell = intracellularFreeDrug P_in k_pump f_u d_ext` and `1 <= effluxAsymmetry P_in k_pump`,
    (2) Extracellular Hook optimum shifts by exact factor `(R_eff / f_u)`: for every `d_ext > 0`,
        `(sP + sE)^2 <= phi (sP^2) (sE^2) (intracellularFreeDrug P_in k_pump f_u d_ext)`,
        with equality iff `d_ext = (R_eff / f_u) * (sP * sE)`,
    (3) Minimum drug-resistance factor `phi` at `d_ext*` equals `(sP + sE)^2` (so unconstrained
        peak ternary occupancy `T_max` is identically invariant to `R_eff` and `f_u`), and
    (4) For any positive intracellular root pair `(d_cell_low, d_cell_high)`, the extracellular
        dynamic-range ratio `d_ext_high / d_ext_low` equals `d_cell_high / d_cell_low`! -/
theorem intracellular_efflux_peak_shift_invariance
    (P_in k_pump f_u sP sE d_ext d_cell d_cell_low d_cell_high : Rat)
    (hPin : 0 < P_in) (hkp : 0 ≤ k_pump) (hfu : 0 < f_u)
    (_hsP : 0 < sP) (_hsE : 0 < sE)
    (hd_ext : 0 < d_ext)
    (hbal : P_in * f_u * d_ext = (P_in + k_pump) * d_cell)
    (hd_lo : 0 < d_cell_low) :
    let R_eff := effluxAsymmetry P_in k_pump
    let d_ext_star := extDoseRequired P_in k_pump f_u (sP * sE)
    1 ≤ R_eff ∧
      d_cell = intracellularFreeDrug P_in k_pump f_u d_ext ∧
      (sP + sE) * (sP + sE) ≤ phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) ∧
      (phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) = (sP + sE) * (sP + sE) ↔
        d_ext = d_ext_star) ∧
      phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext_star) = (sP + sE) * (sP + sE) ∧
      extDoseRequired P_in k_pump f_u d_cell_high / extDoseRequired P_in k_pump f_u d_cell_low =
        d_cell_high / d_cell_low := by
  intro R_eff d_ext_star
  have hR_ge1 : 1 ≤ R_eff := effluxAsymmetry_ge_one P_in k_pump hPin hkp
  have hR_pos : 0 < R_eff := by grind
  have hR0 : R_eff ≠ 0 := Rat.ne_of_gt hR_pos
  have hPin0 : P_in ≠ 0 := Rat.ne_of_gt hPin
  have hsum_pos : 0 < P_in + k_pump := by grind
  have hsum0 : P_in + k_pump ≠ 0 := Rat.ne_of_gt hsum_pos
  -- 1. Solve flux balance for `d_cell`
  have hdcell_eq : d_cell = intracellularFreeDrug P_in k_pump f_u d_ext := by
    unfold intracellularFreeDrug effluxAsymmetry
    apply rat_eq_of_mul_right_cancel hsum0
    rw [Rat.mul_comm d_cell (P_in + k_pump), ← hbal]
    have hfrac : f_u / ((P_in + k_pump) / P_in) = (P_in * f_u) / (P_in + k_pump) := by
      calc
        f_u / ((P_in + k_pump) / P_in)
          = f_u * ((P_in + k_pump) * P_in⁻¹)⁻¹ := by rw [Rat.div_def, Rat.div_def]
        _ = f_u * ((P_in⁻¹)⁻¹ * (P_in + k_pump)⁻¹) := by
              rw [rat_mul_inv hsum0 (rat_inv_ne_zero hPin0)]
        _ = f_u * (P_in * (P_in + k_pump)⁻¹) := by rw [rat_inv_inv hPin0]
        _ = (f_u * P_in) * (P_in + k_pump)⁻¹ := by rw [← Rat.mul_assoc]
        _ = (P_in * f_u) / (P_in + k_pump) := by rw [Rat.mul_comm f_u P_in, ← Rat.div_def]
    rw [hfrac]
    exact (calc
      (((P_in * f_u) / (P_in + k_pump)) * d_ext) * (P_in + k_pump)
        = ((P_in * f_u) / (P_in + k_pump)) * (d_ext * (P_in + k_pump)) := by rw [Rat.mul_assoc]
      _ = ((P_in * f_u) / (P_in + k_pump)) * ((P_in + k_pump) * d_ext) := by rw [Rat.mul_comm d_ext (P_in + k_pump)]
      _ = (((P_in * f_u) / (P_in + k_pump)) * (P_in + k_pump)) * d_ext := by rw [← Rat.mul_assoc]
      _ = (P_in * f_u) * d_ext := by rw [rat_div_mul_cancel hsum0]).symm
  -- 2. Apply universal geometric-mean minimum to `d_in = intracellularFreeDrug ... > 0`
  have hscale_pos : 0 < f_u / R_eff := rat_div_pos hfu hR_pos
  have hdin_pos : 0 < intracellularFreeDrug P_in k_pump f_u d_ext :=
    Rat.mul_pos hscale_pos hd_ext
  have hmin := phi_global_min_iff sP sE (intracellularFreeDrug P_in k_pump f_u d_ext) hdin_pos
  -- Equivalence `intracellularFreeDrug ... = sP * sE ↔ d_ext = d_ext_star`
  have hiff_star : intracellularFreeDrug P_in k_pump f_u d_ext = sP * sE ↔ d_ext = d_ext_star := by
    constructor
    · intro h
      have h1 := congrArg ((R_eff / f_u) * ·) h
      have hcancel : (R_eff / f_u) * ((f_u / R_eff) * d_ext) = d_ext := by
        have hfu0 : f_u ≠ 0 := Rat.ne_of_gt hfu
        calc
          (R_eff / f_u) * ((f_u / R_eff) * d_ext)
            = ((R_eff * f_u⁻¹) * (f_u * R_eff⁻¹)) * d_ext := by
                rw [Rat.div_def, Rat.div_def, ← Rat.mul_assoc]
          _ = (R_eff * ((f_u⁻¹ * f_u) * R_eff⁻¹)) * d_ext := by
                simp only [Rat.mul_assoc]
          _ = (R_eff * (1 * R_eff⁻¹)) * d_ext := by rw [Rat.inv_mul_cancel f_u hfu0]
          _ = 1 * d_ext := by rw [Rat.one_mul, Rat.mul_inv_cancel R_eff hR0]
          _ = d_ext := by rw [Rat.one_mul]
      unfold intracellularFreeDrug at h1
      change (R_eff / f_u) * ((f_u / R_eff) * d_ext) = d_ext_star at h1
      rw [hcancel] at h1
      exact h1
    · intro h
      rw [h]
      exact intracellular_extDose_cancel P_in k_pump f_u (sP * sE) hPin hkp hfu
  have hphi_iff : (phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) =
      (sP + sE) * (sP + sE) ↔ d_ext = d_ext_star) :=
    Iff.trans hmin.2 hiff_star
  -- 3. Exact evaluation at `d_ext_star`
  have hphi_at_star :
      phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext_star) =
        (sP + sE) * (sP + sE) := by
    have hcancel := intracellular_extDose_cancel P_in k_pump f_u (sP * sE) hPin hkp hfu
    rw [hcancel]
    have hsPsE_pos : 0 < sP * sE := Rat.mul_pos _hsP _hsE
    exact ((phi_global_min_iff sP sE (sP * sE) hsPsE_pos).2).mpr rfl
  -- 4. Dynamic-range ratio invariance `d_ext_high / d_ext_low = d_cell_high / d_cell_low`
  have hratio_inv :
      extDoseRequired P_in k_pump f_u d_cell_high / extDoseRequired P_in k_pump f_u d_cell_low =
        d_cell_high / d_cell_low := by
    unfold extDoseRequired
    have hfac_pos : 0 < R_eff / f_u := rat_div_pos hR_pos hfu
    exact rat_mul_div_mul_left d_cell_high d_cell_low (R_eff / f_u) (Rat.ne_of_gt hd_lo) (Rat.ne_of_gt hfac_pos)
  exact ⟨hR_ge1, hdcell_eq, hmin.1, hphi_iff, hphi_at_star, hratio_inv⟩

/-- Ascending-branch strict decrease of `phi`: for `0 < d1 < d2 <= sP * sE`,
    `phi (sP^2) (sE^2) d2 < phi (sP^2) (sE^2) d1`. -/
private theorem phi_strict_anti_below_peak (sP sE d1 d2 : Rat)
    (hd1 : 0 < d1) (h12 : d1 < d2) (hd2_le : d2 ≤ sP * sE) :
    phi (sP * sP) (sE * sE) d2 < phi (sP * sP) (sE * sE) d1 := by
  have hd2 : 0 < d2 := rat_lt_trans hd1 h12
  have hd1_0 : d1 ≠ 0 := Rat.ne_of_gt hd1
  have hd2_0 : d2 ≠ 0 := Rat.ne_of_gt hd2
  have hex1 := phi_geometric_mean_excess_identity sP sE d1 hd1_0
  have hex2 := phi_geometric_mean_excess_identity sP sE d2 hd2_0
  -- Compare `(sP*sE - d2)^2 / d2 < (sP*sE - d1)^2 / d1`
  have hsub_nn : 0 ≤ sP * sE - d2 := by grind
  have hsub_lt : sP * sE - d2 < sP * sE - d1 := by grind
  have hsub1_pos : 0 < sP * sE - d1 := by grind
  have hsq_lt : (sP * sE - d2) * (sP * sE - d2) < (sP * sE - d1) * (sP * sE - d1) := by
    have ha : (sP * sE - d2) * (sP * sE - d2) ≤ (sP * sE - d1) * (sP * sE - d2) :=
      Rat.mul_le_mul_of_nonneg_right (rat_le_of_lt hsub_lt) hsub_nn
    have hb : (sP * sE - d1) * (sP * sE - d2) < (sP * sE - d1) * (sP * sE - d1) :=
      Rat.mul_lt_mul_of_pos_left hsub_lt hsub1_pos
    exact rat_lt_of_le_of_lt ha hb
  have hq1 : ((sP * sE - d2) * (sP * sE - d2)) / d2 < ((sP * sE - d1) * (sP * sE - d1)) / d2 :=
    rat_div_lt_div_of_pos_right hd2 hsq_lt
  have hsq1_pos : 0 < (sP * sE - d1) * (sP * sE - d1) := Rat.mul_pos hsub1_pos hsub1_pos
  have hq2 : ((sP * sE - d1) * (sP * sE - d1)) / d2 < ((sP * sE - d1) * (sP * sE - d1)) / d1 :=
    rat_div_lt_div_of_pos_left hsq1_pos hd1 h12
  have hq_lt : ((sP * sE - d2) * (sP * sE - d2)) / d2 < ((sP * sE - d1) * (sP * sE - d1)) / d1 :=
    rat_lt_trans hq1 hq2
  grind

/-- **Theorem 9c (Beyond-Rule-of-5 Solubility–Efflux Clipping Wall):**
    If extracellular aqueous solubility ceiling `S_max` satisfies
    `intracellularFreeDrug P_in k_pump f_u S_max < d_cell_thresh <= sP * sE`, where `T_thresh > 0`
    is the ternary complex achieved at `d_cell_thresh`, then for *every* soluble extracellular
    dose `0 < d_ext <= S_max`, intracellular ternary complex `T_d` is strictly clipped below
    `T_thresh` (`T_d < T_thresh`), causing an irreducible `Dmax` ceiling collapse! -/
theorem bRo5_solubility_efflux_clipping
    (Pt Et sP sE alpha P_in k_pump f_u S_max d_ext d_cell_thresh T_thresh T_d : Rat)
    (hPin : 0 < P_in) (hkp : 0 ≤ k_pump) (hfu : 0 < f_u)
    (_hsP : 0 < sP) (_hsE : 0 < sE) (halpha : 0 < alpha)
    (hd_ext_pos : 0 < d_ext) (hd_le_S : d_ext ≤ S_max)
    (hclip : intracellularFreeDrug P_in k_pump f_u S_max < d_cell_thresh)
    (hth_le_peak : d_cell_thresh ≤ sP * sE)
    (hTth_pos : 0 < T_thresh) (hTd_P : T_d ≤ Pt) (hTd_E : T_d ≤ Et)
    (heq_th : (Pt - T_thresh) * (Et - T_thresh) * alpha =
      T_thresh * phi (sP * sP) (sE * sE) d_cell_thresh)
    (heq_d : (Pt - T_d) * (Et - T_d) * alpha =
      T_d * phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext)) :
    intracellularFreeDrug P_in k_pump f_u d_ext < d_cell_thresh ∧
      phi (sP * sP) (sE * sE) d_cell_thresh <
        phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) ∧
      T_d < T_thresh := by
  have hR_ge1 : 1 ≤ effluxAsymmetry P_in k_pump := effluxAsymmetry_ge_one P_in k_pump hPin hkp
  have hR_pos : 0 < effluxAsymmetry P_in k_pump := by grind
  have hfac_pos : 0 < f_u / effluxAsymmetry P_in k_pump := rat_div_pos hfu hR_pos
  have hd_cell_pos : 0 < intracellularFreeDrug P_in k_pump f_u d_ext :=
    Rat.mul_pos hfac_pos hd_ext_pos
  have hd_le_S_cell : intracellularFreeDrug P_in k_pump f_u d_ext ≤
      intracellularFreeDrug P_in k_pump f_u S_max := by
    unfold intracellularFreeDrug
    exact Rat.mul_le_mul_of_nonneg_left hd_le_S (rat_le_of_lt hfac_pos)
  have hd_lt_th : intracellularFreeDrug P_in k_pump f_u d_ext < d_cell_thresh :=
    rat_lt_of_le_of_lt hd_le_S_cell hclip
  have hphi_gt : phi (sP * sP) (sE * sE) d_cell_thresh <
      phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) :=
    phi_strict_anti_below_peak sP sE (intracellularFreeDrug P_in k_pump f_u d_ext)
      d_cell_thresh hd_cell_pos hd_lt_th hth_le_peak
  -- Prove `T_d < T_thresh` by contradiction
  have hT_lt : T_d < T_thresh := by
    by_cases hlt : T_d < T_thresh
    · exact hlt
    · have hge : T_thresh ≤ T_d := by grind
      have hPd_nn : 0 ≤ Pt - T_d := by grind
      have hEd_nn : 0 ≤ Et - T_d := by grind
      have hEth_nn : 0 ≤ Et - T_thresh := by grind
      have hprod_le : (Pt - T_d) * (Et - T_d) ≤ (Pt - T_thresh) * (Et - T_thresh) := by
        have h1 : (Pt - T_d) * (Et - T_d) ≤ (Pt - T_thresh) * (Et - T_d) :=
          Rat.mul_le_mul_of_nonneg_right (by grind : Pt - T_d ≤ Pt - T_thresh) hEd_nn
        have h2 : (Pt - T_thresh) * (Et - T_d) ≤ (Pt - T_thresh) * (Et - T_thresh) :=
          Rat.mul_le_mul_of_nonneg_left (by grind : Et - T_d ≤ Et - T_thresh) (by grind : 0 ≤ Pt - T_thresh)
        exact rat_le_trans h1 h2
      have hlhs_le : T_d * phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) ≤
          T_thresh * phi (sP * sP) (sE * sE) d_cell_thresh := by
        rw [← heq_d, ← heq_th]
        exact Rat.mul_le_mul_of_nonneg_right hprod_le (rat_le_of_lt halpha)
      have hphi_th_pos : 0 < phi (sP * sP) (sE * sE) d_cell_thresh := by
        have hd_th_pos : 0 < d_cell_thresh := rat_lt_trans hd_cell_pos hd_lt_th
        have hmin_th := (phi_global_min_iff sP sE d_cell_thresh hd_th_pos).1
        have hspse : 0 < (sP + sE) * (sP + sE) := Rat.mul_pos (by grind) (by grind)
        exact rat_lt_of_lt_of_le hspse hmin_th
      have hphi_d_pos : 0 < phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) :=
        rat_lt_trans hphi_th_pos hphi_gt
      have hrhs_lt : T_thresh * phi (sP * sP) (sE * sE) d_cell_thresh <
          T_d * phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) := by
        have h1 : T_thresh * phi (sP * sP) (sE * sE) d_cell_thresh <
            T_thresh * phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) :=
          Rat.mul_lt_mul_of_pos_left hphi_gt hTth_pos
        have h2 : T_thresh * phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) ≤
            T_d * phi (sP * sP) (sE * sE) (intracellularFreeDrug P_in k_pump f_u d_ext) :=
          Rat.mul_le_mul_of_nonneg_right hge (rat_le_of_lt hphi_d_pos)
        exact rat_lt_of_lt_of_le h1 h2
      have hfalse : False := by grind
      exact False.elim hfalse
  exact ⟨hd_lt_th, hphi_gt, hT_lt⟩

/-! ## Theorem 10: Chameleonic Membrane-Folding Efflux Rescue -/

/-- Passive nonpolar membrane permeability enhanced by intramolecular chameleonic H-bond folding
    equilibrium `K_cham >= 0`: `P_in(K_cham) = P_0 * (1 + gamma * K_cham)`. -/
def chameleonicPermeability (P_0 gamma K_cham : Rat) : Rat :=
  P_0 * (1 + gamma * K_cham)

/-- **Theorem 10 (Chameleonic Membrane-Folding Efflux Asymmetry & Extracellular `DC50` Rescue):**
    When intramolecular chameleonic folding inside low-dielectric lipid membranes increases
    `0 <= K_cham1 < K_cham2` (`P_0 > 0, gamma > 0`) against an active efflux pump `k_pump > 0`:
    (1) Passive influx permeability strictly increases: `P_in(K_cham1) < P_in(K_cham2)`,
    (2) Efflux asymmetry ratio strictly decreases: `R_eff(K_cham2) < R_eff(K_cham1)`,
    (3) Required extracellular dose for any target intracellular concentration `d_cell_req > 0`
        (such as intracellular `DC50` or `d* = sqrt(Kp * Ke)`) strictly decreases:
        `extDoseRequired(K_cham2) < extDoseRequired(K_cham1)`, while
    (4) Intracellular aqueous drug-resistance `phi Kp Ke d_cell` at the respective extracellular
        doses remains identically preserved (leaving aqueous `Kp, Ke, alpha` unperturbed)! -/
theorem chameleonic_membrane_folding_efflux_rescue
    (P_0 gamma k_pump f_u Kp Ke d_cell_req K_cham1 K_cham2 : Rat)
    (hP0 : 0 < P_0) (hgam : 0 < gamma) (hkp : 0 < k_pump) (hfu : 0 < f_u)
    (hd_req : 0 < d_cell_req) (hK1 : 0 ≤ K_cham1) (hK_lt : K_cham1 < K_cham2) :
    let P1 := chameleonicPermeability P_0 gamma K_cham1
    let P2 := chameleonicPermeability P_0 gamma K_cham2
    P1 < P2 ∧
      effluxAsymmetry P2 k_pump < effluxAsymmetry P1 k_pump ∧
      extDoseRequired P2 k_pump f_u d_cell_req < extDoseRequired P1 k_pump f_u d_cell_req ∧
      phi Kp Ke (intracellularFreeDrug P2 k_pump f_u (extDoseRequired P2 k_pump f_u d_cell_req)) =
        phi Kp Ke (intracellularFreeDrug P1 k_pump f_u (extDoseRequired P1 k_pump f_u d_cell_req)) := by
  intro P1 P2
  have hgK1_nn : 0 ≤ gamma * K_cham1 := Rat.mul_nonneg (rat_le_of_lt hgam) hK1
  have hfac1_pos : 0 < 1 + gamma * K_cham1 := by grind
  have hP1_pos : 0 < P1 := Rat.mul_pos hP0 hfac1_pos
  have hg_lt : gamma * K_cham1 < gamma * K_cham2 := Rat.mul_lt_mul_of_pos_left hK_lt hgam
  have hP_lt : P1 < P2 :=
    Rat.mul_lt_mul_of_pos_left (by grind : 1 + gamma * K_cham1 < 1 + gamma * K_cham2) hP0
  have hP2_pos : 0 < P2 := rat_lt_trans hP1_pos hP_lt
  have hR_lt : effluxAsymmetry P2 k_pump < effluxAsymmetry P1 k_pump := by
    rw [effluxAsymmetry_eq_one_add P2 k_pump (Rat.ne_of_gt hP2_pos),
        effluxAsymmetry_eq_one_add P1 k_pump (Rat.ne_of_gt hP1_pos)]
    have hq_lt : k_pump / P2 < k_pump / P1 := rat_div_lt_div_of_pos_left hkp hP1_pos hP_lt
    grind
  have hext_lt : extDoseRequired P2 k_pump f_u d_cell_req < extDoseRequired P1 k_pump f_u d_cell_req := by
    unfold extDoseRequired
    have hdiv_lt : effluxAsymmetry P2 k_pump / f_u < effluxAsymmetry P1 k_pump / f_u :=
      rat_div_lt_div_of_pos_right hfu hR_lt
    exact Rat.mul_lt_mul_of_pos_right hdiv_lt hd_req
  have hkp_nn : 0 ≤ k_pump := rat_le_of_lt hkp
  have hc1 := intracellular_extDose_cancel P1 k_pump f_u d_cell_req hP1_pos hkp_nn hfu
  have hc2 := intracellular_extDose_cancel P2 k_pump f_u d_cell_req hP2_pos hkp_nn hfu
  have hphi_eq : phi Kp Ke (intracellularFreeDrug P2 k_pump f_u (extDoseRequired P2 k_pump f_u d_cell_req)) =
      phi Kp Ke (intracellularFreeDrug P1 k_pump f_u (extDoseRequired P1 k_pump f_u d_cell_req)) := by
    rw [hc1, hc2]
  exact ⟨hP_lt, hR_lt, hext_lt, hphi_eq⟩

end ProtacHookUbiquitinationBounds

#print axioms ProtacHookUbiquitinationBounds.three_body_elimination_law
#print axioms ProtacHookUbiquitinationBounds.phi_log_inversion_symmetry
#print axioms ProtacHookUbiquitinationBounds.phi_global_min_iff
#print axioms ProtacHookUbiquitinationBounds.ternary_peak_two_body_reduction
#print axioms ProtacHookUbiquitinationBounds.unconditional_high_dose_hook_collapse
#print axioms ProtacHookUbiquitinationBounds.cooperativity_ternary_monotonicity
#print axioms ProtacHookUbiquitinationBounds.cooperativity_window_expansion
#print axioms ProtacHookUbiquitinationBounds.covalent_target_stoichiometric_trap
#print axioms ProtacHookUbiquitinationBounds.covalent_e3_hook_elimination
#print axioms ProtacHookUbiquitinationBounds.processive_ubiquitin_proofreading_amplification
#print axioms ProtacHookUbiquitinationBounds.sabatier_catalytic_turnover_volcano
#print axioms ProtacHookUbiquitinationBounds.sabatier_hyperstabilization_decay
#print axioms ProtacHookUbiquitinationBounds.binary_occupancy_self_antagonism
#print axioms ProtacHookUbiquitinationBounds.intracellular_efflux_peak_shift_invariance
#print axioms ProtacHookUbiquitinationBounds.bRo5_solubility_efflux_clipping
#print axioms ProtacHookUbiquitinationBounds.chameleonic_membrane_folding_efflux_rescue

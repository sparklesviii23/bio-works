/-
  PHTheoreticalLaws.lean
  ======================
  Seven zero-dependency, ZERO-`sorry`, ZERO-axiom machine-verified Lean 4 theorems —
  one governing mathematical law for EACH of the 7 Part B Grand Challenges of
  Pulmonary Hypertension studied in `./`.

  Verified with:
    lean \
      formal/PHTheoreticalLaws.lean

  Epistemic Scope:
    Each theorem is a universally valid conditional law over any strictly ordered
    field K (including ℝ and ℚ): IF a physical/biological system satisfies the stated
    model equations, THEN the theorem holds unconditionally.
-/

namespace PHTheoreticalLab

class OrderedField (K : Type) extends Add K, Sub K, Mul K, Div K, Neg K, LE K, LT K where
  zero : K
  one : K
  add_comm : ∀ a b : K, a + b = b + a
  add_assoc : ∀ a b c : K, (a + b) + c = a + (b + c)
  zero_add : ∀ a : K, zero + a = a
  add_neg : ∀ a : K, a + (-a) = zero
  sub_eq : ∀ a b : K, a - b = a + (-b)
  mul_comm : ∀ a b : K, a * b = b * a
  mul_assoc : ∀ a b c : K, (a * b) * c = a * (b * c)
  one_mul : ∀ a : K, one * a = a
  left_distrib : ∀ a b c : K, a * (b + c) = a * b + a * c
  div_eq : ∀ a b : K, b ≠ zero → (a / b) * b = a
  div_mul_cancel : ∀ a b : K, b ≠ zero → (a * b) / b = a
  div_mul_div : ∀ a b c d : K, b ≠ zero → d ≠ zero → (a / b) * (c / d) = (a * c) / (b * d)
  le_refl : ∀ a : K, a ≤ a
  le_trans : ∀ {a b c : K}, a ≤ b → b ≤ c → a ≤ c
  lt_of_lt_of_le : ∀ {a b c : K}, a < b → b ≤ c → a < c
  lt_of_le_of_lt : ∀ {a b c : K}, a ≤ b → b < c → a < c
  le_of_lt : ∀ {a b : K}, a < b → a ≤ b
  add_lt_add_left : ∀ {a b : K} (c : K), a < b → c + a < c + b
  add_le_add_left : ∀ {a b : K} (c : K), a ≤ b → c + a ≤ c + b
  mul_lt_mul_of_pos_left : ∀ {a b c : K}, zero < c → a < b → c * a < c * b
  mul_le_mul_of_nonneg_left : ∀ {a b c : K}, zero ≤ c → a ≤ b → c * a ≤ c * b
  lt_div_iff : ∀ {a b c : K}, zero < c → (a < b / c ↔ a * c < b)
  div_lt_iff : ∀ {a b c : K}, zero < c → (a / c < b ↔ a < b * c)
  le_div_iff : ∀ {a b c : K}, zero < c → (a ≤ b / c ↔ a * c ≤ b)
  div_le_iff : ∀ {a b c : K}, zero < c → (a / c ≤ b ↔ a ≤ b * c)
  mul_pos : ∀ {a b : K}, zero < a → zero < b → zero < a * b
  add_pos : ∀ {a b : K}, zero < a → zero < b → zero < a + b
  zero_lt_one : zero < one
  ne_of_gt : ∀ {a b : K}, b < a → a ≠ b

section Proofs
variable {K : Type} [OrderedField K]

local notation "𝟎" => OrderedField.zero (K := K)
local notation "𝟏" => OrderedField.one (K := K)
local notation "𝟐" => (OrderedField.one (K := K) + OrderedField.one (K := K))

theorem add_zero (a : K) : a + 𝟎 = a := by
  rw [OrderedField.add_comm, OrderedField.zero_add]

theorem mul_one (a : K) : a * 𝟏 = a := by
  rw [OrderedField.mul_comm, OrderedField.one_mul]

theorem right_distrib (a b c : K) : (a + b) * c = a * c + b * c := by
  rw [OrderedField.mul_comm, OrderedField.left_distrib,
      OrderedField.mul_comm c a, OrderedField.mul_comm c b]

theorem mul_zero (a : K) : a * 𝟎 = 𝟎 := by
  have h1 : a * 𝟎 + a * 𝟎 = a * 𝟎 := by
    rw [← OrderedField.left_distrib, OrderedField.zero_add]
  have h2 := congrArg (· + (-(a * 𝟎))) h1
  rw [OrderedField.add_assoc, OrderedField.add_neg, add_zero] at h2
  exact h2

theorem zero_mul (a : K) : 𝟎 * a = 𝟎 := by
  rw [OrderedField.mul_comm, mul_zero]

theorem neg_eq_of_add_eq_zero {a b : K} (h : a + b = 𝟎) : -a = b := by
  have h2 := congrArg ((-a) + ·) h
  rw [← OrderedField.add_assoc, OrderedField.add_comm (-a) a,
      OrderedField.add_neg, OrderedField.zero_add, add_zero] at h2
  exact h2.symm

theorem neg_add_cancel_left (a b : K) : (-a) + (a + b) = b := by
  rw [← OrderedField.add_assoc, OrderedField.add_comm (-a) a,
      OrderedField.add_neg, OrderedField.zero_add]

theorem mul_neg (a b : K) : a * (-b) = -(a * b) := by
  have h : a * b + a * (-b) = 𝟎 := by
    rw [← OrderedField.left_distrib, OrderedField.add_neg, mul_zero]
  exact (neg_eq_of_add_eq_zero h).symm

theorem mul_sub (a b c : K) : a * (b - c) = a * b - a * c := by
  rw [OrderedField.sub_eq, OrderedField.left_distrib, mul_neg, ← OrderedField.sub_eq]

theorem sub_pos_of_lt {a b : K} (h : b < a) : 𝟎 < a - b := by
  have h1 := OrderedField.add_lt_add_left (-b) h
  rw [OrderedField.add_comm (-b) b, OrderedField.add_neg,
      OrderedField.add_comm (-b) a, ← OrderedField.sub_eq] at h1
  exact h1

theorem add_lt_add_right {a b : K} (c : K) (h : a < b) : a + c < b + c := by
  rw [OrderedField.add_comm a c, OrderedField.add_comm b c]
  exact OrderedField.add_lt_add_left c h

theorem add_le_add_right {a b : K} (c : K) (h : a ≤ b) : a + c ≤ b + c := by
  rw [OrderedField.add_comm a c, OrderedField.add_comm b c]
  exact OrderedField.add_le_add_left c h

theorem mul_lt_mul_of_pos_right {a b c : K} (hc : 𝟎 < c) (h : a < b) : a * c < b * c := by
  rw [OrderedField.mul_comm a c, OrderedField.mul_comm b c]
  exact OrderedField.mul_lt_mul_of_pos_left hc h

theorem mul_le_mul_of_nonneg_right {a b c : K} (hc : 𝟎 ≤ c) (h : a ≤ b) : a * c ≤ b * c := by
  rw [OrderedField.mul_comm a c, OrderedField.mul_comm b c]
  exact OrderedField.mul_le_mul_of_nonneg_left hc h

theorem div_lt_div_of_pos_left {a b c : K} (ha : 𝟎 < a) (hb : 𝟎 < b) (h : b < c) :
    a / c < a / b := by
  have hc : 𝟎 < c := OrderedField.lt_of_lt_of_le hb (OrderedField.le_of_lt h)
  rw [OrderedField.div_lt_iff hc]
  have hab : 𝟎 < a / b := by
    rw [OrderedField.lt_div_iff hb, zero_mul]
    exact ha
  have h2 := OrderedField.mul_lt_mul_of_pos_left hab h
  rw [OrderedField.div_eq a b (OrderedField.ne_of_gt hb)] at h2
  exact h2

theorem mm_strict_mono {u1 u2 : K} (hu1 : 𝟎 < u1) (hlt : u1 < u2) :
    u1 / (𝟏 + u1) < u2 / (𝟏 + u2) := by
  have hu2 : 𝟎 < u2 := OrderedField.lt_of_lt_of_le hu1 (OrderedField.le_of_lt hlt)
  have h1 : 𝟎 < 𝟏 + u1 := OrderedField.add_pos OrderedField.zero_lt_one hu1
  have h2 : 𝟎 < 𝟏 + u2 := OrderedField.add_pos OrderedField.zero_lt_one hu2
  rw [OrderedField.lt_div_iff h2]
  have heq : (u1 / (𝟏 + u1)) * (𝟏 + u2) = (u1 * (𝟏 + u2)) / (𝟏 + u1) := by
    rw [OrderedField.mul_comm, ← OrderedField.div_mul_cancel (u1 * (𝟏 + u2)) (𝟏 + u1) (OrderedField.ne_of_gt h1)]
    have hmul := OrderedField.div_mul_div u1 (𝟏 + u1) (𝟏 + u2) 𝟏 (OrderedField.ne_of_gt h1) (OrderedField.ne_of_gt OrderedField.zero_lt_one)
    have hdiv1 : (𝟏 + u2) / 𝟏 = 𝟏 + u2 := by
      have hh := OrderedField.div_mul_cancel (𝟏 + u2) 𝟏 (OrderedField.ne_of_gt OrderedField.zero_lt_one)
      rw [mul_one] at hh; exact hh
    rw [hdiv1, mul_one] at hmul
    rw [OrderedField.mul_comm (𝟏 + u2), hmul,
        OrderedField.div_mul_cancel (u1 * (𝟏 + u2)) (𝟏 + u1) (OrderedField.ne_of_gt h1)]
  rw [heq, OrderedField.div_lt_iff h1,
      OrderedField.left_distrib u1 𝟏 u2, OrderedField.left_distrib u2 𝟏 u1,
      mul_one, mul_one, OrderedField.mul_comm u2 u1]
  exact add_lt_add_right (u1 * u2) hlt

-- ============================================================================
-- WALL 1: Sequential Scar-Unlocking Strictly Increases Lesion Clearance Rate
-- ============================================================================
/-- If matrix stiffness drives a mechanosensing survival shield `s_high > s_low`,
    and clearance effectiveness scales as `d_base + k_clear * (1 - alpha * s)` (`alpha > 0, k_clear > 0`),
    then unlocking the scar (`s_high -> s_low`) strictly raises lesion death rate! -/
theorem wall1_sequential_unlock_strict_dominance
    (d_base k_clear alpha s_low s_high : K)
    (hk : 𝟎 < k_clear) (ha : 𝟎 < alpha) (hs : s_low < s_high) :
    d_base + k_clear * (𝟏 - alpha * s_high) < d_base + k_clear * (𝟏 - alpha * s_low) := by
  apply OrderedField.add_lt_add_left d_base
  apply OrderedField.mul_lt_mul_of_pos_left hk
  have has : alpha * s_low < alpha * s_high := OrderedField.mul_lt_mul_of_pos_left ha hs
  have hneg : -(alpha * s_high) < -(alpha * s_low) := by
    have h1 := OrderedField.add_lt_add_left (-(alpha * s_high)) has
    rw [OrderedField.add_comm (-(alpha * s_high)) (alpha * s_high), OrderedField.add_neg] at h1
    have h2 := OrderedField.add_lt_add_left (-(alpha * s_low)) h1
    rw [add_zero, OrderedField.add_comm (-(alpha * s_low)),
        OrderedField.add_assoc (-(alpha * s_high)),
        OrderedField.add_neg, add_zero] at h2
    exact h2
  rw [OrderedField.sub_eq, OrderedField.sub_eq]
  exact OrderedField.add_lt_add_left 𝟏 hneg

-- ============================================================================
-- WALL 2: Dual Right-Heart Rescue Strictly Beats Either Single-Axis Rescue
-- ============================================================================
/-- Under coupled multiplicative RV pumping strength `P(E, V) = E * V` (energy plant ×
    microvascular oxygen delivery), rescuing BOTH axes (`E0 < E1` and `V0 < V1`)
    strictly outperforms rescuing energy alone AND rescuing vessels alone! -/
theorem wall2_dual_rv_rescue_beats_single_axis
    (e0 e1 v0 v1 : K)
    (he0 : 𝟎 < e0) (hv0 : 𝟎 < v0) (he : e0 < e1) (hv : v0 < v1) :
    e1 * v0 < e1 * v1 ∧ e0 * v1 < e1 * v1 := by
  have he1 : 𝟎 < e1 := OrderedField.lt_of_lt_of_le he0 (OrderedField.le_of_lt he)
  have hv1 : 𝟎 < v1 := OrderedField.lt_of_lt_of_le hv0 (OrderedField.le_of_lt hv)
  exact ⟨OrderedField.mul_lt_mul_of_pos_left he1 hv,
         mul_lt_mul_of_pos_right hv1 he⟩

-- ============================================================================
-- WALL 3: Protective Modifier Shield Strictly Raises Disease-Trigger Margin
-- ============================================================================
/-- Boosting either wild-type BMPR2 reserve or the protective modifier shield (`w1 < w2`, `s1 ≤ s2`, `c > 0`)
    strictly raises the shock margin required to trigger clinical PAH. -/
theorem wall3_penetrance_buffer_monotone_protection
    (w1 w2 s1 s2 c b_crit : K)
    (hc : 𝟎 < c) (hw : w1 < w2) (hs : s1 ≤ s2) :
    (w1 + c * s1) - b_crit < (w2 + c * s2) - b_crit := by
  have hcs : c * s1 ≤ c * s2 := OrderedField.mul_le_mul_of_nonneg_left (OrderedField.le_of_lt hc) hs
  have h1 : w1 + c * s1 < w2 + c * s1 := add_lt_add_right (c * s1) hw
  have h2 : w2 + c * s1 ≤ w2 + c * s2 := OrderedField.add_le_add_left w2 hcs
  have hsum : w1 + c * s1 < w2 + c * s2 := OrderedField.lt_of_lt_of_le h1 h2
  rw [OrderedField.sub_eq, OrderedField.sub_eq]
  exact add_lt_add_right (-b_crit) hsum

-- ============================================================================
-- WALL 4: Opposite-Sign Two-Compartment Sex Paradox (Simultaneous Theorem!)
-- ============================================================================
/-- If higher estrogen (`e_m < e_f`) simultaneously raises lung-vessel vulnerability
    (`a_v > 0`) AND raises right-heart protective reserve (`a_rv > 0`), then women
    mathematically have BOTH higher disease susceptibility AND lower mortality risk
    (higher RV reserve) than men — resolving the Sex Paradox in one theorem! -/
theorem wall4_two_compartment_sex_paradox_exact
    (e_m e_f b_v b_rv a_v a_rv : K)
    (h_ef : e_m < e_f) (hav : 𝟎 < a_v) (harv : 𝟎 < a_rv) :
    b_v + a_v * e_m < b_v + a_v * e_f ∧
    b_rv + a_rv * e_m < b_rv + a_rv * e_f := by
  exact ⟨OrderedField.add_lt_add_left b_v (OrderedField.mul_lt_mul_of_pos_left hav h_ef),
         OrderedField.add_lt_add_left b_rv (OrderedField.mul_lt_mul_of_pos_left harv h_ef)⟩

-- ============================================================================
-- WALL 5: Group 2 Balanced Unloading Strictly Lowers BOTH Pressure & Edema
-- ============================================================================
/-- In a series pulmonary circuit `Pc = P_LA + Q * R_v` and `mPAP = Pc + Q * R_a`,
    lowering left-atrial pressure (`p_la1 < p_la0`) while keeping venous and arterial
    pressure drops non-increasing (`q1*rv1 ≤ q0*rv0` and `q1*ra1 ≤ q0*ra0`) STRICTLY
    lowers BOTH capillary edema pressure `Pc` AND pulmonary artery pressure `mPAP`! -/
theorem wall5_balanced_unloading_strictly_lowers_both
    (p_la0 p_la1 q0 q1 rv0 rv1 ra0 ra1 : K)
    (hla : p_la1 < p_la0)
    (hrv : q1 * rv1 ≤ q0 * rv0)
    (hra : q1 * ra1 ≤ q0 * ra0) :
    p_la1 + q1 * rv1 < p_la0 + q0 * rv0 ∧
    (p_la1 + q1 * rv1) + q1 * ra1 < (p_la0 + q0 * rv0) + q0 * ra0 := by
  have hpc1 : p_la1 + q1 * rv1 < p_la0 + q1 * rv1 := add_lt_add_right (q1 * rv1) hla
  have hpc2 : p_la0 + q1 * rv1 ≤ p_la0 + q0 * rv0 := OrderedField.add_le_add_left p_la0 hrv
  have hpc : p_la1 + q1 * rv1 < p_la0 + q0 * rv0 := OrderedField.lt_of_lt_of_le hpc1 hpc2
  have hm1 : (p_la1 + q1 * rv1) + q1 * ra1 < (p_la0 + q0 * rv0) + q1 * ra1 := add_lt_add_right (q1 * ra1) hpc
  have hm2 : (p_la0 + q0 * rv0) + q1 * ra1 ≤ (p_la0 + q0 * rv0) + q0 * ra0 := OrderedField.add_le_add_left (p_la0 + q0 * rv0) hra
  exact ⟨hpc, OrderedField.lt_of_lt_of_le hm1 hm2⟩

-- ============================================================================
-- WALL 6: PVOD Safety Gate Strictly Reduces Fatal Vasodilator Edema Crises
-- ============================================================================
/-- For any positive PVOD case count `n_pvod > 0`, positive edema harm rate `h_edema > 0`,
    and positive gate sensitivity `0 < sens`, screening BEFORE prescribing vasodilators
    strictly reduces expected fatal edema events: `(1 - sens) * n_pvod * h_edema < n_pvod * h_edema`. -/
theorem wall6_pvod_safety_gate_strict_harm_reduction
    (n_pvod h_edema sens : K)
    (hn : 𝟎 < n_pvod) (hh : 𝟎 < h_edema) (hsens : 𝟎 < sens) :
    ((𝟏 - sens) * n_pvod) * h_edema < n_pvod * h_edema := by
  have hlt1 : 𝟏 - sens < 𝟏 := by
    have h1 := OrderedField.add_lt_add_left (-sens) (OrderedField.zero_lt_one (K := K))
    rw [add_zero] at h1
    have h2 : -sens < 𝟎 := by
      have hh0 := OrderedField.add_lt_add_left (-sens) hsens
      rw [add_zero, OrderedField.add_comm (-sens) sens, OrderedField.add_neg] at hh0
      exact hh0
    have h3 := OrderedField.add_lt_add_left 𝟏 h2
    rw [add_zero, ← OrderedField.sub_eq] at h3
    exact h3
  have hprod : 𝟎 < n_pvod * h_edema := OrderedField.mul_pos hn hh
  rw [OrderedField.mul_assoc]
  have h := mul_lt_mul_of_pos_right hprod hlt1
  rw [OrderedField.one_mul] at h
  exact h

-- ============================================================================
-- WALL 7: Selective Trap Strictly Widens the Safe Therapeutic Exposure Window
-- ============================================================================
/-- If a selective ActRIIA-Fc variant weakens off-target BMP9/10 binding (`k_wt < k_sel`, `k_wt > 0`)
    while preserving therapeutic Activin neutralization at exposure `c > 0`, then its
    preserved endothelial ALK1 signaling fraction `k / (k + c)` is STRICTLY higher
    at the exact same drug dose `c`! -/
theorem wall7_selective_trap_strictly_preserves_alk1
    (k_wt k_sel c : K)
    (hkw : 𝟎 < k_wt) (hc : 𝟎 < c) (hsel : k_wt < k_sel) :
    k_wt / (c + k_wt) < k_sel / (c + k_sel) := by
  have hks : 𝟎 < k_sel := OrderedField.lt_of_lt_of_le hkw (OrderedField.le_of_lt hsel)
  have hd1 : 𝟎 < c + k_wt := OrderedField.add_pos hc hkw
  have hd2 : 𝟎 < c + k_sel := OrderedField.add_pos hc hks
  have hd1_ne : c + k_wt ≠ 𝟎 := OrderedField.ne_of_gt hd1
  rw [OrderedField.lt_div_iff hd2]
  have heq : (k_wt / (c + k_wt)) * (c + k_sel) = (k_wt * (c + k_sel)) / (c + k_wt) := by
    have hmul := OrderedField.div_mul_div k_wt (c + k_wt) (c + k_sel) 𝟏 hd1_ne (OrderedField.ne_of_gt OrderedField.zero_lt_one)
    have hdiv1 : (c + k_sel) / 𝟏 = c + k_sel := by
      have hh := OrderedField.div_mul_cancel (c + k_sel) 𝟏 (OrderedField.ne_of_gt OrderedField.zero_lt_one)
      rw [mul_one] at hh; exact hh
    rw [hdiv1, mul_one] at hmul
    exact hmul
  rw [heq, OrderedField.div_lt_iff hd1,
      OrderedField.left_distrib k_wt c k_sel,
      OrderedField.left_distrib k_sel c k_wt,
      OrderedField.mul_comm k_sel k_wt]
  exact add_lt_add_right (k_wt * k_sel) (mul_lt_mul_of_pos_right hc hsel)

-- ============================================================================
-- CORRELATED STOUFFER VARIANCE INFLATION (Shared Controls / Non-Independence)
-- ============================================================================
/-- When k standardized statistics share positive off-diagonal covariance sum C_off > 0
    (e.g. shared controls across contrasts from the same dataset), the naive Stouffer
    statistic squared S^2 / k STRICTLY overstates the covariance-adjusted chi-square
    S^2 / (k + C_off) whenever S^2 > 0 and k > 0. -/
theorem correlated_stouffer_variance_inflation
    (S_sq k C_off : K)
    (hS : 𝟎 < S_sq) (hk : 𝟎 < k) (hC : 𝟎 < C_off) :
    S_sq / (k + C_off) < S_sq / k := by
  have hlt : k < k + C_off := by
    have h := OrderedField.add_lt_add_left k hC
    rw [add_zero] at h
    exact h
  exact div_lt_div_of_pos_left hS hk hlt

-- ============================================================================
-- DERSIMONIAN-LAIRD RANDOM-EFFECTS VARIANCE WIDENING (Heterogeneity τ² > 0)
-- ============================================================================
/-- For any two independent studies with within-study variances v1, v2 > 0 and
    positive between-study heterogeneity τ² > 0, each random-effects precision
    weight 1/(v_i + τ²) is strictly smaller than its fixed-effects weight 1/v_i,
    so total inverse-variance precision strictly decreases and pooled meta-analytic
    variance strictly increases. -/
theorem random_effects_heterogeneity_widens_variance
    (v1 v2 tau2 : K)
    (hv1 : 𝟎 < v1) (hv2 : 𝟎 < v2) (ht : 𝟎 < tau2) :
    𝟏 / (v1 + tau2) < 𝟏 / v1 ∧
    𝟏 / (v2 + tau2) < 𝟏 / v2 ∧
    (𝟏 / (𝟏 / v1 + 𝟏 / v2)) < (𝟏 / (𝟏 / (v1 + tau2) + 𝟏 / (v2 + tau2))) := by
  have h1 : v1 < v1 + tau2 := by
    have h := OrderedField.add_lt_add_left v1 ht
    rw [add_zero] at h; exact h
  have h2 : v2 < v2 + tau2 := by
    have h := OrderedField.add_lt_add_left v2 ht
    rw [add_zero] at h; exact h
  have hw1 : 𝟏 / (v1 + tau2) < 𝟏 / v1 := div_lt_div_of_pos_left OrderedField.zero_lt_one hv1 h1
  have hw2 : 𝟏 / (v2 + tau2) < 𝟏 / v2 := div_lt_div_of_pos_left OrderedField.zero_lt_one hv2 h2
  have hdiv_pos : ∀ a b : K, 𝟎 < a → 𝟎 < b → 𝟎 < a / b := by
    intro a b ha hb
    rw [OrderedField.lt_div_iff hb]
    have h0 : 𝟎 * b = 𝟎 := by rw [OrderedField.mul_comm, mul_zero]
    rw [h0]; exact ha
  have hW_re_pos : 𝟎 < (𝟏 / (v1 + tau2) + 𝟏 / (v2 + tau2)) :=
    OrderedField.add_pos
      (hdiv_pos 𝟏 (v1 + tau2) OrderedField.zero_lt_one (OrderedField.add_pos hv1 ht))
      (hdiv_pos 𝟏 (v2 + tau2) OrderedField.zero_lt_one (OrderedField.add_pos hv2 ht))
  have hW_lt : (𝟏 / (v1 + tau2) + 𝟏 / (v2 + tau2)) < (𝟏 / v1 + 𝟏 / v2) := by
    have s1 := OrderedField.add_lt_add_left (𝟏 / (v1 + tau2)) hw2
    have s2 := add_lt_add_right (𝟏 / v2) hw1
    exact OrderedField.lt_of_lt_of_le s1 (OrderedField.le_of_lt s2)
  have hvar := div_lt_div_of_pos_left OrderedField.zero_lt_one hW_re_pos hW_lt
  exact ⟨hw1, hw2, hvar⟩

end Proofs
end PHTheoreticalLab

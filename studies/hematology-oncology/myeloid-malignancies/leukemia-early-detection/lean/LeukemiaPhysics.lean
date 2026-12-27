/-
  LeukemiaPhysics.lean
  Machine-checked formal mathematical proofs for Pre-Leukemic Clonal Dynamics,
  Schedule-Invariant Ornstein-Uhlenbeck Homeostasis, Empirical-Bayes Personal Baselines,
  Survival Censoring Bias, Bayes Value-of-Information (EVSI) NGS Triage, and Batch Confounding.

  Compiled strictly with Lean 4 core (zero Mathlib, zero sorry, zero warnings, zero custom axioms).
-/

namespace LeukemiaPhysics

abbrev Q := Rat

/-! ### Auxiliary Exact Ordered-Field Lemmas over `Rat` -/

private theorem ne_zero_of_pos {b : Q} (hb : 0 < b) : b ≠ 0 := by
  intro h; rw [h] at hb; exact absurd hb (by decide)

private theorem rat_mul_pos_right {x y b : Q} (h : x < y) (hb : 0 < b) : x * b < y * b := by
  have hd : 0 < y - x := by grind
  have hp : 0 < (y - x) * b := Rat.mul_pos hd hb
  grind

private theorem rat_mul_nonneg_left {w x y : Q} (hw : 0 ≤ w) (h : x ≤ y) : w * x ≤ w * y := by
  have hd : 0 ≤ y - x := by grind
  have hp : 0 ≤ w * (y - x) := Rat.mul_nonneg hw hd
  grind

private theorem div_lt_iff_pos {a b c : Q} (hb : 0 < b) : a / b < c ↔ a < c * b := by
  have hne : b ≠ 0 := ne_zero_of_pos hb
  have hcancel : (a / b) * b = a := Rat.div_mul_cancel hne
  constructor
  · intro h
    have hmul : (a / b) * b < c * b := rat_mul_pos_right h hb
    grind
  · intro h
    have hinv : 0 < b⁻¹ := Rat.inv_pos.mpr hb
    have hmul : a * b⁻¹ < (c * b) * b⁻¹ := rat_mul_pos_right h hinv
    have hcb : (c * b) * b⁻¹ = c := by
      rw [Rat.mul_assoc, Rat.mul_inv_cancel b hne, Rat.mul_one]
    have hab : a * b⁻¹ = a / b := (Rat.div_def a b).symm
    rw [hab, hcb] at hmul
    exact hmul

private theorem lt_div_iff_pos {a b c : Q} (hb : 0 < b) : c < a / b ↔ c * b < a := by
  have hne : b ≠ 0 := ne_zero_of_pos hb
  have hcancel : (a / b) * b = a := Rat.div_mul_cancel hne
  constructor
  · intro h
    have hmul : c * b < (a / b) * b := rat_mul_pos_right h hb
    grind
  · intro h
    have hinv : 0 < b⁻¹ := Rat.inv_pos.mpr hb
    have hmul : (c * b) * b⁻¹ < a * b⁻¹ := rat_mul_pos_right h hinv
    have hcb : (c * b) * b⁻¹ = c := by
      rw [Rat.mul_assoc, Rat.mul_inv_cancel b hne, Rat.mul_one]
    have hab : a * b⁻¹ = a / b := (Rat.div_def a b).symm
    rw [hab, hcb] at hmul
    exact hmul

/-! ### Theorem 1: Fast-Fitness Sub-Threshold Blindspot (Exact Backward Logistic Bound) -/

/-- For diagnostic diploid clone fraction `f_dx ∈ (0,1)`, assay limit of detection `L ∈ (0, 1/2)`,
    and growth factor `E = exp(s * T) > 0`, the pre-diagnostic VAF `v(-T) = (1/2) * f_dx / (f_dx + (1-f_dx)*E)`
    is strictly below `L` whenever `f_dx * (1 - 2*L) < E * (1 - f_dx) * (2*L)`. -/
theorem thm01_fast_fitness_subthreshold_blindspot
    (f_dx L E : Q)
    (hf0 : 0 < f_dx) (hf1 : f_dx < 1)
    (hE : 0 < E)
    (hcond : f_dx * (1 - 2 * L) < E * (1 - f_dx) * (2 * L)) :
    (f_dx / (f_dx + (1 - f_dx) * E)) / 2 < L := by
  have h1mf : 0 < 1 - f_dx := by grind
  have hprod : 0 < (1 - f_dx) * E := Rat.mul_pos h1mf hE
  have hden : 0 < f_dx + (1 - f_dx) * E := by grind
  rw [div_lt_iff_pos (by decide : (0 : Q) < 2)]
  rw [div_lt_iff_pos hden]
  grind

/-! ### Theorem 2: Asymptotic SNV-Panel Hard Detection Ceiling -/

/-- If a fraction `pi_sv > 0` of AML cases carry zero panel SNVs even at diagnosis
    (pure structural fusions / cytogenetic drivers), then for ANY sub-threshold miss rate `m ≥ 0`,
    total SNV-only detection sensitivity `1 - pi_sv - m` is bounded above by `1 - pi_sv < 1`,
    even in the infinite-depth limit `m → 0`. -/
theorem thm02_snv_panel_hard_ceiling
    (pi_sv m : Q) (hpi : 0 < pi_sv) (hm : 0 ≤ m) :
    1 - pi_sv - m ≤ 1 - pi_sv ∧ 1 - pi_sv < 1 := by
  constructor <;> grind

/-! ### Theorem 3: Minimum Redraw Wait Time Under Replicate Noise -/

/-- Under 2-draw logit sequencing difference SD `sd_diff > 0` and annual clonal fitness `s > 0`,
    any redraw interval `dt < z * sd_diff / s` yields signal-to-noise ratio `(s * dt) / sd_diff < z`. -/
theorem thm03_minimum_redraw_wait_time
    (s dt sd_diff z : Q)
    (hs : 0 < s) (hsd : 0 < sd_diff)
    (hshort : dt < (z * sd_diff) / s) :
    (s * dt) / sd_diff < z := by
  have h1 : dt * s < z * sd_diff := (lt_div_iff_pos hs).mp hshort
  exact (div_lt_iff_pos hsd).mpr (by grind)

/-! ### Theorem 4: Exact Ornstein-Uhlenbeck Schedule-Invariance & Monotone Variance -/

/-- Exact OU increment variance `V_OU(rho) = 2 * s_lab^2 + 2 * s_bio^2 * (1 - rho)` where `rho = exp(-dt/tau) ∈ (0, 1)`.
    Normalizing any increment of variance `V_OU` by `V_OU` gives exact unit variance `≡ 1` for EVERY lag `dt > 0`,
    and longer lags (`rho2 < rho1`) strictly increase `V_OU` whenever `s_bio > 0`. -/
theorem thm04_ou_schedule_invariance_and_monotonicity
    (s_lab s_bio rho1 rho2 : Q)
    (hlab : 0 < s_lab) (hbio : 0 < s_bio)
    (hr1u : rho1 < 1) (hr2u : rho2 < rho1) :
    let V1 := 2 * s_lab * s_lab + 2 * s_bio * s_bio * (1 - rho1)
    let V2 := 2 * s_lab * s_lab + 2 * s_bio * s_bio * (1 - rho2)
    V1 / V1 = 1 ∧ V2 / V2 = 1 ∧ V1 < V2 := by
  have hl2 : 0 < s_lab * s_lab := Rat.mul_pos hlab hlab
  have hb2 : 0 < s_bio * s_bio := Rat.mul_pos hbio hbio
  have h1mr1 : 0 < 1 - rho1 := by grind
  have h1mr2 : 0 < 1 - rho2 := by grind
  have hV1pos : 0 < 2 * s_lab * s_lab + 2 * s_bio * s_bio * (1 - rho1) := by
    have : 0 < 2 * s_bio * s_bio * (1 - rho1) := Rat.mul_pos (by grind) h1mr1
    grind
  have hV2pos : 0 < 2 * s_lab * s_lab + 2 * s_bio * s_bio * (1 - rho2) := by
    have : 0 < 2 * s_bio * s_bio * (1 - rho2) := Rat.mul_pos (by grind) h1mr2
    grind
  have hdiff : 0 < (2 * s_bio * s_bio) * (rho1 - rho2) :=
    Rat.mul_pos (by grind) (by grind)
  have hdiv1 : (2 * s_lab * s_lab + 2 * s_bio * s_bio * (1 - rho1)) / (2 * s_lab * s_lab + 2 * s_bio * s_bio * (1 - rho1)) = 1 := by
    rw [Rat.div_def]; exact Rat.mul_inv_cancel _ (ne_zero_of_pos hV1pos)
  have hdiv2 : (2 * s_lab * s_lab + 2 * s_bio * s_bio * (1 - rho2)) / (2 * s_lab * s_lab + 2 * s_bio * s_bio * (1 - rho2)) = 1 := by
    rw [Rat.div_def]; exact Rat.mul_inv_cancel _ (ne_zero_of_pos hV2pos)
  refine ⟨hdiv1, hdiv2, ?_⟩
  grind

/-! ### Theorem 5: Naive Annualized Slope Variance Explosion Under Shorter Sampling -/

/-- Under pure zero-drift lab noise `v_lab > 0`, dividing by `dt` gives variance `v_lab / dt^2`.
    If cases are sampled more frequently than controls (`0 < dt1 < dt2`), naive slope variance is
    STRICTLY larger for cases even with ZERO biological difference! -/
theorem thm05_naive_slope_variance_explosion
    (v_lab dt1 dt2 : Q)
    (hv : 0 < v_lab) (h1 : 0 < dt1) (hlt : dt1 < dt2) :
    v_lab / (dt2 * dt2) < v_lab / (dt1 * dt1) := by
  have hd1 : 0 < dt1 * dt1 := Rat.mul_pos h1 h1
  have h2 : 0 < dt2 := by grind
  have hd2 : 0 < dt2 * dt2 := Rat.mul_pos h2 h2
  have hsq : dt1 * dt1 < dt2 * dt2 := by
    have hp : 0 < (dt2 - dt1) * (dt2 + dt1) := Rat.mul_pos (by grind) (by grind)
    grind
  rw [div_lt_iff_pos hd2]
  rw [Rat.mul_comm]
  -- Goal: v_lab < (dt2 * dt2) * (v_lab / (dt1 * dt1)), i.e. v_lab / (dt2 * dt2) already rewritten -> use lt_div_iff_pos!
  have hstep : v_lab * (dt1 * dt1) < v_lab * (dt2 * dt2) := by
    have : 0 < v_lab * (dt2 * dt2 - dt1 * dt1) := Rat.mul_pos hv (by grind)
    grind
  have hinv : 0 < (dt1 * dt1)⁻¹ := Rat.inv_pos.mpr hd1
  have hmul := rat_mul_pos_right hstep hinv
  have hne1 : dt1 * dt1 ≠ 0 := ne_zero_of_pos hd1
  have hL : (v_lab * (dt1 * dt1)) * (dt1 * dt1)⁻¹ = v_lab := by
    rw [Rat.mul_assoc, Rat.mul_inv_cancel (dt1 * dt1) hne1, Rat.mul_one]
  have hR : (v_lab * (dt2 * dt2)) * (dt1 * dt1)⁻¹ = (dt2 * dt2) * (v_lab / (dt1 * dt1)) := by
    rw [Rat.div_def]
    grind
  rw [hL, hR] at hmul
  exact hmul

/-! ### Theorem 6: Personal-Baseline Variance Crossover Law (`II^2 < k`) -/

/-- Exact necessary and sufficient condition for a `k`-draw personal-baseline delta
    (`V_delta = vw + vw / k`) to have strictly lower noise variance than a static population
    reference (`V_pop = vb + vw`): `vw + vw / k < vb + vw ↔ vw < k * vb` (equivalently `II^2 = vw/vb < k`). -/
theorem thm06_personal_baseline_variance_crossover
    (vb vw k : Q) (hk : 0 < k) :
    vw + vw / k < vb + vw ↔ vw < k * vb := by
  constructor
  · intro h
    have h1 : vw / k < vb := by grind
    have h2 := (div_lt_iff_pos hk).mp h1
    grind
  · intro h
    have h1 : vw / k < vb := (div_lt_iff_pos hk).mpr (by grind)
    grind

/-! ### Theorem 7: Empirical-Bayes Kalman Universal Dominance Theorem -/

/-- The optimal Empirical-Bayes shrinkage predictor achieves exact forecast variance:
      `V_EB = vw + (vb * vw) / (k * vb + vw)`.
    For EVERY `vb > 0, vw > 0, k > 0`, `V_EB` STRICTLY beats BOTH:
      (1) Static population reference `V_pop = vb + vw`, AND
      (2) Naive `k`-draw personal delta `V_delta = vw + vw / k`! -/
theorem thm07_eb_kalman_universal_dominance
    (vb vw k : Q)
    (hvb : 0 < vb) (hvw : 0 < vw) (hk : 0 < k) :
    let V_EB := vw + (vb * vw) / (k * vb + vw)
    V_EB < vb + vw ∧ V_EB < vw + vw / k := by
  have hkvb : 0 < k * vb := Rat.mul_pos hk hvb
  have hden : 0 < k * vb + vw := by grind
  constructor
  · have hpart1 : (vb * vw) / (k * vb + vw) < vb := by
      rw [div_lt_iff_pos hden]
      have hpos : 0 < vb * (k * vb) := Rat.mul_pos hvb hkvb
      grind
    grind
  · have hpart2 : (vb * vw) / (k * vb + vw) < vw / k := by
      rw [div_lt_iff_pos hden]
      have hvw2 : 0 < vw * vw := Rat.mul_pos hvw hvw
      have hstep : (vb * vw) * k < vw * (k * vb + vw) := by grind
      have hinv : 0 < k⁻¹ := Rat.inv_pos.mpr hk
      have hmul := rat_mul_pos_right hstep hinv
      have hnek : k ≠ 0 := ne_zero_of_pos hk
      have hL : ((vb * vw) * k) * k⁻¹ = vb * vw := by
        rw [Rat.mul_assoc, Rat.mul_inv_cancel k hnek, Rat.mul_one]
      have hR : (vw * (k * vb + vw)) * k⁻¹ = (vw / k) * (k * vb + vw) := by
        rw [Rat.div_def]
        grind
      rw [hL, hR] at hmul
      exact hmul
    grind

/-! ### Theorem 8: Censored-Exclusion Upward Risk Bias -/

/-- Discarding `c > 0` early-censored patients from a cohort of size `N` with `e > 0` events (`c < N`)
    strictly inflates the apparent cumulative event proportion: `e / N < e / (N - c)`. -/
theorem thm08_censored_exclusion_upward_bias
    (e N c : Q)
    (he : 0 < e) (hc : 0 < c) (hNc : 0 < N - c) :
    e / N < e / (N - c) := by
  have hN : 0 < N := by grind
  rw [div_lt_iff_pos hN]
  have hstep : e * (N - c) < e * N := by
    have : 0 < e * c := Rat.mul_pos he hc
    grind
  have hinv : 0 < (N - c)⁻¹ := Rat.inv_pos.mpr hNc
  have hmul := rat_mul_pos_right hstep hinv
  have hne : N - c ≠ 0 := ne_zero_of_pos hNc
  have hL : (e * (N - c)) * (N - c)⁻¹ = e := by
    rw [Rat.mul_assoc, Rat.mul_inv_cancel (N - c) hne, Rat.mul_one]
  have hR : (e * N) * (N - c)⁻¹ = (e / (N - c)) * N := by
    rw [Rat.div_def]
    grind
  rw [hL, hR] at hmul
  exact hmul

/-! ### Theorem 9: Exact Bayes Risk & Non-Negativity of Value of Information (EVSI) -/

/-- Exact binary decision Bayes risk `g(p) = min(L_FN * p, L_FP * (1 - p))`. -/
def bayesRisk (L_FN L_FP p : Q) : Q :=
  if L_FN * p ≤ L_FP * (1 - p) then L_FN * p else L_FP * (1 - p)

private theorem bayesRisk_le_left (L_FN L_FP p : Q) : bayesRisk L_FN L_FP p ≤ L_FN * p := by
  unfold bayesRisk; split <;> grind

private theorem bayesRisk_le_right (L_FN L_FP p : Q) : bayesRisk L_FN L_FP p ≤ L_FP * (1 - p) := by
  unfold bayesRisk; split <;> grind

/-- Exact 2-branch conditional posterior EVSI (Jensen concavity of Bayes risk):
    For any mixture `p_pre = w * p1 + (1 - w) * p2` with `w ∈ [0, 1]`,
    `EVSI = g(p_pre) - (w * g(p1) + (1 - w) * g(p2)) ≥ 0`. -/
theorem thm09_bayes_evsi_nonnegative
    (L_FN L_FP w p1 p2 : Q)
    (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    w * bayesRisk L_FN L_FP p1 + (1 - w) * bayesRisk L_FN L_FP p2
      ≤ bayesRisk L_FN L_FP (w * p1 + (1 - w) * p2) := by
  have h1mw : 0 ≤ 1 - w := by grind
  have hL1 := rat_mul_nonneg_left hw0 (bayesRisk_le_left L_FN L_FP p1)
  have hL2 := rat_mul_nonneg_left h1mw (bayesRisk_le_left L_FN L_FP p2)
  have hR1 := rat_mul_nonneg_left hw0 (bayesRisk_le_right L_FN L_FP p1)
  have hR2 := rat_mul_nonneg_left h1mw (bayesRisk_le_right L_FN L_FP p2)
  by_cases h : L_FN * (w * p1 + (1 - w) * p2) ≤ L_FP * (1 - (w * p1 + (1 - w) * p2))
  · have hpre : bayesRisk L_FN L_FP (w * p1 + (1 - w) * p2) = L_FN * (w * p1 + (1 - w) * p2) := by
      unfold bayesRisk; split <;> grind
    rw [hpre]; grind
  · have hpre : bayesRisk L_FN L_FP (w * p1 + (1 - w) * p2) = L_FP * (1 - (w * p1 + (1 - w) * p2)) := by
      unfold bayesRisk; split <;> grind
    rw [hpre]; grind

/-! ### Theorem 10: Zero EVSI When Posteriors Never Cross the Bayes Threshold -/

/-- If both post-NGS branches stay on the same side of the Bayes threshold `p*`
    (both clearly low-risk `L_FN * p_i ≤ L_FP * (1 - p_i)`), then `EVSI = 0`,
    so ordering NGS at ANY positive cost `c_NGS > 0` is strictly suboptimal! -/
theorem thm10_zero_evsi_same_side_of_threshold
    (L_FN L_FP w p1 p2 c_ngs : Q)
    (hw0 : 0 ≤ w) (hw1 : w ≤ 1) (hc : 0 < c_ngs)
    (h1 : L_FN * p1 ≤ L_FP * (1 - p1))
    (h2 : L_FN * p2 ≤ L_FP * (1 - p2)) :
    bayesRisk L_FN L_FP (w * p1 + (1 - w) * p2)
      < (w * bayesRisk L_FN L_FP p1 + (1 - w) * bayesRisk L_FN L_FP p2) + c_ngs := by
  have h1mw : 0 ≤ 1 - w := by grind
  have hm1 : bayesRisk L_FN L_FP p1 = L_FN * p1 := by unfold bayesRisk; split <;> grind
  have hm2 : bayesRisk L_FN L_FP p2 = L_FN * p2 := by unfold bayesRisk; split <;> grind
  have hp1 := rat_mul_nonneg_left hw0 h1
  have hp2 := rat_mul_nonneg_left h1mw h2
  have hcomb : L_FN * (w * p1 + (1 - w) * p2) ≤ L_FP * (1 - (w * p1 + (1 - w) * p2)) := by grind
  have hm_pre : bayesRisk L_FN L_FP (w * p1 + (1 - w) * p2) = L_FN * (w * p1 + (1 - w) * p2) := by
    unfold bayesRisk; split <;> grind
  rw [hm1, hm2, hm_pre]
  grind

/-! ### Theorem 11: Optimal EVSI Triage Dominance Over Both Always-NGS and Never-NGS -/

/-- The EVSI triage rule achieves total expected loss ≤ BOTH `Always NGS` AND `Never NGS`. -/
theorem thm11_evsi_triage_dominance
    (R_no R_with c_ngs : Q) :
    let R_opt := if R_no - R_with > c_ngs then R_with + c_ngs else R_no
    R_opt ≤ R_no ∧ R_opt ≤ R_with + c_ngs := by
  dsimp only
  split <;> constructor <;> grind

/-! ### Theorem 12: Exact Batch-Confounding Spurious AUROC Identity -/

/-- If a binary technical batch indicator (e.g., 100 bp vs 150 bp sequencing) is present in
    fraction `q1` of cases and fraction `q0` of controls (`q0 < q1`), then even with ZERO
    biological signal, ranking solely by batch yields exact AUROC `(1 + q1 - q0) / 2 > 1/2`. -/
theorem thm12_batch_confounding_spurious_auroc
    (q1 q0 : Q) (hdiff : q0 < q1) :
    q1 * (1 - q0) + (1 / 2 : Q) * (q1 * q0 + (1 - q1) * (1 - q0)) = (1 + q1 - q0) / 2
    ∧ (1 / 2 : Q) < (1 + q1 - q0) / 2 := by
  constructor <;> grind

/-! ### Audit: Verify Zero Custom Axioms on All 12 Theorems -/

#print axioms thm01_fast_fitness_subthreshold_blindspot
#print axioms thm02_snv_panel_hard_ceiling
#print axioms thm03_minimum_redraw_wait_time
#print axioms thm04_ou_schedule_invariance_and_monotonicity
#print axioms thm05_naive_slope_variance_explosion
#print axioms thm06_personal_baseline_variance_crossover
#print axioms thm07_eb_kalman_universal_dominance
#print axioms thm08_censored_exclusion_upward_bias
#print axioms thm09_bayes_evsi_nonnegative
#print axioms thm10_zero_evsi_same_side_of_threshold
#print axioms thm11_evsi_triage_dominance
#print axioms thm12_batch_confounding_spurious_auroc

end LeukemiaPhysics

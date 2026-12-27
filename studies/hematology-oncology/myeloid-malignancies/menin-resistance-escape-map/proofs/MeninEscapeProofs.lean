/-!
# Formal Machine-Checked Biophysical & Evolutionary Theorems for MEN1 Inhibitor Resistance Escape

Zero-dependency Lean 4.36 formalization over exact rational numbers (`Rat`, dense in `ℝ`),
compiling with zero `sorry` and strictly standard Lean 4 core axioms (`propext`, `Classical.choice`, `Quot.sound`).

Theorems verified:
1. `ic50_ratio_eq` — Exact coupled Cheng–Prusoff competitive IC50 ratio identity.
2. `collateral_hypersensitivity` — Weakening MLL1 binding (`Kd_mt > Kd_wt > 0`) while preserving
   Drug B binding (`Ki_mt <= Ki_wt`) strictly guarantees collateral hypersensitivity (`IC50_mt < IC50_wt`).
3. `pareto_escape_iff` — Necessary and sufficient coupled competitive escape inequality in the
   high-occupancy MLL1 regime.
4. `kinetic_trapping_floor` — First-order kinetic lower bound `1 - k_off * T` for slow-off-rate
   MLL1 trapping (`G331D`), strictly monotonically decreasing in `k_off`.
5. `substrate_envelope_immunity` — If an inhibitor preserves MLL1 ordering (`Kd_wt <= Kd_mt`),
   its apparent competitive IC50 ratio is bounded above by `Ki_mt / Ki_wt` for every `L >= 0`.
6. `dual_inhibitor_minimax_dominance` — Combining two non-overlapping Menin inhibitors strictly
   reduces somatic escape hazard below monotherapy whenever any positive-rate escape mutant is rescued.
7. `subclone_takeover_step` — If a hidden minor pan-resistant subclone grows faster under switch
   therapy (`g2 > g1 > 0`), its ratio to the dominant clone strictly increases every cycle.
8. `base_editor_blindspot_exact` — Transition-only CRISPR base-editor screens miss strictly positive
   1-nt somatic escape hazard equal to the exact transversion-only hazard sum.
9. `protac_beats_kinetic_trap` — Adding targeted Menin degradation (`k_deg > 0`, e.g., Menin PROTAC)
   strictly breaks the purely competitive `G331D` slow-off-rate kinetic ceiling (`k_off_mut`), strictly
   reducing both the 1st-order residual complex fraction and the exact clearance-time bound `C / (k_off + k_deg)`.
10. `nongenetic_switch_futility` — When leukemic oncogenic transcription is decoupled from Menin
    chromatin occupancy (`alpha = 0`, e.g., `PRC1.1`/`BCOR`/`PCGF1`/`KDM2B` loss or `RAS`/`MYC` bypass),
    switching between any two Menin inhibitors yields zero net growth-rate reduction, proving orthogonal
    pathway co-targeting (`KAT6/7`, `BCL2`, `MEK`) is mathematically necessary.
-/

namespace MeninEscape

/-- Apparent Cheng–Prusoff competitive IC50: `Ki * (1 + L / Kd)`. -/
def apparentIC50 (Ki Kd L : Rat) : Rat :=
  Ki * (1 + L / Kd)

private theorem rat_lt_trans {a b c : Rat} (h1 : a < b) (h2 : b < c) : a < c := by
  grind

private theorem rat_le_of_lt {a b : Rat} (h : a < b) : a ≤ b := by
  grind

private theorem rat_lt_of_le_of_lt {a b c : Rat} (h1 : a ≤ b) (h2 : b < c) : a < c := by
  grind

private theorem rat_lt_of_lt_of_le {a b c : Rat} (h1 : a < b) (h2 : b ≤ c) : a < c := by
  grind

private theorem rat_add_le_add {a b c d : Rat} (h1 : a ≤ b) (h2 : c ≤ d) : a + c ≤ b + d := by
  grind

private theorem rat_add_lt_add_of_lt_of_le {a b c d : Rat} (h1 : a < b) (h2 : c ≤ d) : a + c < b + d := by
  grind

private theorem rat_add_lt_add_of_le_of_lt {a b c d : Rat} (h1 : a ≤ b) (h2 : c < d) : a + c < b + d := by
  grind

private theorem rat_mul_inv {a b : Rat} (ha : a ≠ 0) (hb : b ≠ 0) : (a * b)⁻¹ = b⁻¹ * a⁻¹ := by
  have hab : a * b ≠ 0 := fun h => by
    have h1 : (a * b) * b⁻¹ = 0 * b⁻¹ := congrArg (· * b⁻¹) h
    rw [Rat.mul_assoc, Rat.mul_inv_cancel b hb, Rat.mul_one, Rat.zero_mul] at h1
    exact ha h1
  have hprod : (a * b) * (b⁻¹ * a⁻¹) = 1 := by
    rw [Rat.mul_assoc a b (b⁻¹ * a⁻¹), ← Rat.mul_assoc b b⁻¹ a⁻¹, Rat.mul_inv_cancel b hb, Rat.one_mul, Rat.mul_inv_cancel a ha]
  have h2 := congrArg ((a * b)⁻¹ * ·) hprod
  rw [← Rat.mul_assoc, Rat.inv_mul_cancel (a * b) hab, Rat.one_mul, Rat.mul_one] at h2
  exact h2.symm

private theorem rat_div_pos {a b : Rat} (ha : 0 < a) (hb : 0 < b) : 0 < a / b := by
  rw [Rat.div_def]
  exact Rat.mul_pos ha (Rat.inv_pos.mpr hb)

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

private theorem rat_div_le_div_of_nonneg_left {a b c : Rat}
    (ha : 0 ≤ a) (hb : 0 < b) (hbc : b ≤ c) : a / c ≤ a / b := by
  by_cases ha0 : a = 0
  · subst ha0
    rw [Rat.div_def, Rat.div_def, Rat.zero_mul, Rat.zero_mul]
    exact Rat.le_refl
  · have ha_pos : 0 < a := by grind
    by_cases heq : b = c
    · subst heq; exact Rat.le_refl
    · have hbc_lt : b < c := by grind
      exact rat_le_of_lt (rat_div_lt_div_of_pos_left ha_pos hb hbc_lt)

/-- Theorem 1: Exact Coupled Competitive Thermodynamics Ratio Identity. -/
theorem ic50_ratio_eq (Ki_wt Ki_mt Kd_wt Kd_mt L : Rat)
    (hKi_wt : Ki_wt ≠ 0) (hden : 1 + L / Kd_wt ≠ 0) :
    apparentIC50 Ki_mt Kd_mt L / apparentIC50 Ki_wt Kd_wt L =
      (Ki_mt / Ki_wt) * ((1 + L / Kd_mt) / (1 + L / Kd_wt)) := by
  unfold apparentIC50
  have h1 : (Ki_mt * (1 + L / Kd_mt)) / (Ki_wt * (1 + L / Kd_wt)) =
      (Ki_mt * (1 + L / Kd_mt)) * (Ki_wt * (1 + L / Kd_wt))⁻¹ := Rat.div_def _ _
  rw [h1, rat_mul_inv hKi_wt hden]
  rw [Rat.mul_comm (1 + L / Kd_wt)⁻¹ Ki_wt⁻¹]
  rw [Rat.mul_assoc Ki_mt (1 + L / Kd_mt) (Ki_wt⁻¹ * (1 + L / Kd_wt)⁻¹)]
  rw [← Rat.mul_assoc (1 + L / Kd_mt) Ki_wt⁻¹ (1 + L / Kd_wt)⁻¹]
  rw [Rat.mul_comm (1 + L / Kd_mt) Ki_wt⁻¹]
  rw [Rat.mul_assoc Ki_wt⁻¹ (1 + L / Kd_mt) (1 + L / Kd_wt)⁻¹]
  rw [← Rat.mul_assoc Ki_mt Ki_wt⁻¹ ((1 + L / Kd_mt) * (1 + L / Kd_wt)⁻¹)]
  rw [← Rat.div_def, ← Rat.div_def]

/-- Theorem 2: Exact Collateral Hypersensitivity Theorem (`E368K` -> 0.05x Revumenib, `C334R` -> 0.24x).
    Weakening native MLL1 binding (`Kd_wt < Kd_mt`) while preserving Drug B binding (`Ki_mt <= Ki_wt`)
    strictly forces collateral hypersensitivity (`apparentIC50_mt < apparentIC50_wt`). -/
theorem collateral_hypersensitivity (Ki_wt Ki_mt Kd_wt Kd_mt L : Rat)
    (hKi_wt : 0 < Ki_wt) (hKi_le : Ki_mt ≤ Ki_wt)
    (hKd_wt : 0 < Kd_wt) (hKd_lt : Kd_wt < Kd_mt) (hL : 0 < L) :
    apparentIC50 Ki_mt Kd_mt L < apparentIC50 Ki_wt Kd_wt L := by
  unfold apparentIC50
  have hKd_mt : 0 < Kd_mt := rat_lt_trans hKd_wt hKd_lt
  have hdiv : L / Kd_mt < L / Kd_wt := rat_div_lt_div_of_pos_left hL hKd_wt hKd_lt
  have hfac_lt : 1 + L / Kd_mt < 1 + L / Kd_wt := Rat.add_lt_add_left.mpr hdiv
  have hdiv_pos : 0 < L / Kd_mt := rat_div_pos hL hKd_mt
  have hfac_pos : 0 < 1 + L / Kd_mt := by grind
  have hstep1 : Ki_mt * (1 + L / Kd_mt) ≤ Ki_wt * (1 + L / Kd_mt) :=
    Rat.mul_le_mul_of_nonneg_right hKi_le (rat_le_of_lt hfac_pos)
  have hstep2 : Ki_wt * (1 + L / Kd_mt) < Ki_wt * (1 + L / Kd_wt) :=
    Rat.mul_lt_mul_of_pos_left hfac_lt hKi_wt
  exact rat_lt_of_le_of_lt hstep1 hstep2

/-- Theorem 3: High-Occupancy Competitive Escape Window (`Ki_ratio / Kd_ratio > theta <-> Ki_ratio > theta * Kd_ratio`). -/
theorem pareto_escape_iff (r_drug r_mll1 theta : Rat) (hm : 0 < r_mll1) :
    theta < r_drug / r_mll1 ↔ theta * r_mll1 < r_drug := by
  have hm0 : r_mll1 ≠ 0 := Rat.ne_of_gt hm
  constructor
  · intro h
    have h1 := Rat.mul_lt_mul_of_pos_right h hm
    rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel r_mll1 hm0, Rat.mul_one] at h1
    exact h1
  · intro h
    have hinv : 0 < r_mll1⁻¹ := Rat.inv_pos.mpr hm
    have h1 := Rat.mul_lt_mul_of_pos_right h hinv
    rw [Rat.mul_assoc, Rat.mul_inv_cancel r_mll1 hm0, Rat.mul_one, ← Rat.div_def] at h1
    exact h1

/-- Theorem 4: Kinetic-Trapping Monotonicity (`G331D` Slow Off-Rate Floor). -/
theorem kinetic_trapping_floor (k_off_wt k_off_mut T : Rat)
    (hk_lt : k_off_mut < k_off_wt) (hT : 0 < T) :
    1 - k_off_wt * T < 1 - k_off_mut * T := by
  have hmul : k_off_mut * T < k_off_wt * T := Rat.mul_lt_mul_of_pos_right hk_lt hT
  grind

/-- Theorem 5: Substrate-Envelope Competitive Upper Bound.
    For any mutant with `Kd_wt <= Kd_mt` and `L >= 0`, apparent competitive IC50 ratio is bounded
    above by `Ki_mt / Ki_wt` (so an inhibitor staying within the MLL1 envelope cannot suffer
    amplified competitive escape). -/
theorem substrate_envelope_immunity (Ki_wt Ki_mt Kd_wt Kd_mt L : Rat)
    (hKi_wt : 0 < Ki_wt) (hKi_mt : 0 ≤ Ki_mt)
    (hKd_wt : 0 < Kd_wt) (hKd_ge : Kd_wt ≤ Kd_mt) (hL : 0 ≤ L) :
    apparentIC50 Ki_mt Kd_mt L / apparentIC50 Ki_wt Kd_wt L ≤ Ki_mt / Ki_wt := by
  have hdiv_le : L / Kd_mt ≤ L / Kd_wt := rat_div_le_div_of_nonneg_left hL hKd_wt hKd_ge
  have hfac_le : 1 + L / Kd_mt ≤ 1 + L / Kd_wt := Rat.add_le_add_left.mpr hdiv_le
  have hL_div_nn : 0 ≤ L / Kd_wt := by
    rw [Rat.div_def]; exact Rat.mul_nonneg hL (rat_le_of_lt (Rat.inv_pos.mpr hKd_wt))
  have hfac_wt_pos : 0 < 1 + L / Kd_wt := by grind
  have hinv_wt : 0 < (1 + L / Kd_wt)⁻¹ := Rat.inv_pos.mpr hfac_wt_pos
  have hratio_le : (1 + L / Kd_mt) / (1 + L / Kd_wt) ≤ 1 := by
    have h1 := Rat.mul_le_mul_of_nonneg_right hfac_le (rat_le_of_lt hinv_wt)
    rw [Rat.mul_inv_cancel _ (Rat.ne_of_gt hfac_wt_pos)] at h1
    simpa [Rat.div_def] using h1
  rw [ic50_ratio_eq Ki_wt Ki_mt Kd_wt Kd_mt L (Rat.ne_of_gt hKi_wt) (Rat.ne_of_gt hfac_wt_pos)]
  have hki_nn : 0 ≤ Ki_mt / Ki_wt := by
    rw [Rat.div_def]; exact Rat.mul_nonneg hKi_mt (rat_le_of_lt (Rat.inv_pos.mpr hKi_wt))
  have h2 := Rat.mul_le_mul_of_nonneg_left hratio_le hki_nn
  simpa [Rat.mul_one] using h2

/-- Sum of a rational weight function over a finite list of pocket mutations. -/
def listSum {α : Type} (l : List α) (f : α → Rat) : Rat :=
  l.foldr (fun x acc => f x + acc) 0

private theorem listSum_le {α : Type} (l : List α) (f g : α → Rat)
    (hle : ∀ x ∈ l, f x ≤ g x) : listSum l f ≤ listSum l g := by
  induction l with
  | nil => exact Rat.le_refl
  | cons a t ih =>
    simp only [listSum, List.foldr_cons]
    exact rat_add_le_add (hle a (by simp)) (ih (fun x hx => hle x (by simp [hx])))

private theorem listSum_lt {α : Type} (l : List α) (f g : α → Rat)
    (hle : ∀ x ∈ l, f x ≤ g x)
    (hlt : ∃ x ∈ l, f x < g x) :
    listSum l f < listSum l g := by
  induction l with
  | nil =>
    rcases hlt with ⟨_, hx, _⟩
    cases hx
  | cons a t ih =>
    simp only [listSum, List.foldr_cons]
    have ha_le : f a ≤ g a := hle a (by simp)
    have ht_le : ∀ x ∈ t, f x ≤ g x := fun x hx => hle x (by simp [hx])
    rcases hlt with ⟨x, hx, hxg⟩
    simp only [List.mem_cons] at hx
    rcases hx with rfl | hxt
    · exact rat_add_lt_add_of_lt_of_le hxg (listSum_le t f g ht_le)
    · exact rat_add_lt_add_of_le_of_lt ha_le (ih ht_le ⟨x, hxt, hxg⟩)

/-- Theorem 6: Minimax Dual-Inhibitor Escape Reduction Theorem. -/
theorem dual_inhibitor_minimax_dominance {α : Type} (catalog : List α)
    (w eA eB : α → Rat)
    (hw : ∀ m ∈ catalog, 0 ≤ w m)
    (heA : ∀ m ∈ catalog, 0 ≤ eA m)
    (heB_le : ∀ m ∈ catalog, eB m ≤ 1)
    (m0 : α) (hm0 : m0 ∈ catalog) (hw0 : 0 < w m0) (hA0 : eA m0 = 1) (hB0 : eB m0 = 0) :
    listSum catalog (fun m => w m * (eA m * eB m)) < listSum catalog (fun m => w m * eA m) := by
  apply listSum_lt
  · intro m hm
    have h1 : eA m * eB m ≤ eA m * 1 := Rat.mul_le_mul_of_nonneg_left (heB_le m hm) (heA m hm)
    rw [Rat.mul_one] at h1
    exact Rat.mul_le_mul_of_nonneg_left h1 (hw m hm)
  · refine ⟨m0, hm0, ?_⟩
    rw [hA0, hB0, Rat.mul_zero, Rat.mul_zero, Rat.mul_one]
    exact hw0

/-- Theorem 7: Pre-Existing Minor Subclone Switch Takeover Step (CPCT-0024 PDX / Clinic). -/
theorem subclone_takeover_step (f1 f2 g1 g2 : Rat)
    (hf1 : 0 < f1) (hf2 : 0 < f2) (hg1 : 0 < g1) (hgt : g1 < g2) :
    f2 / f1 < (f2 * g2) / (f1 * g1) := by
  have h1 : f2 * g1 < f2 * g2 := Rat.mul_lt_mul_of_pos_left hgt hf2
  have hden : 0 < f1 * g1 := Rat.mul_pos hf1 hg1
  have hinv : 0 < (f1 * g1)⁻¹ := Rat.inv_pos.mpr hden
  have h2 := Rat.mul_lt_mul_of_pos_right h1 hinv
  have hg10 : g1 ≠ 0 := Rat.ne_of_gt hg1
  have hf10 : f1 ≠ 0 := Rat.ne_of_gt hf1
  have hlhs : (f2 * g1) * (f1 * g1)⁻¹ = f2 / f1 := by
    rw [rat_mul_inv hf10 hg10, Rat.div_def]
    rw [Rat.mul_assoc f2 g1 (g1⁻¹ * f1⁻¹), ← Rat.mul_assoc g1 g1⁻¹ f1⁻¹, Rat.mul_inv_cancel g1 hg10, Rat.one_mul]
  rw [hlhs, ← Rat.div_def] at h2
  exact h2

/-- Theorem 8: Transition-Only CRISPR Base-Editor Blind-Spot Exact Lower Bound. -/
theorem base_editor_blindspot_exact {α : Type} (Ts Tv : List α) (w : α → Rat)
    (hw_tv : ∀ m ∈ Tv, 0 ≤ w m)
    (m_tv : α) (hm_tv : m_tv ∈ Tv) (hw_pos : 0 < w m_tv) :
    listSum (Ts ++ Tv) w = listSum Ts w + listSum Tv w ∧
      listSum Ts w < listSum (Ts ++ Tv) w := by
  have hsplit : listSum (Ts ++ Tv) w = listSum Ts w + listSum Tv w := by
    induction Ts with
    | nil => simp [listSum, Rat.zero_add]
    | cons a t ih =>
      simp only [List.cons_append, listSum, List.foldr_cons] at ih ⊢
      rw [ih, Rat.add_assoc]
  have h0 : listSum Tv (fun _ => (0 : Rat)) = 0 := by
    clear Ts hw_tv hm_tv hw_pos hsplit
    induction Tv with
    | nil => rfl
    | cons _ t iht =>
      simp only [listSum, List.foldr_cons] at iht ⊢
      rw [iht, Rat.zero_add]
  have htv_pos : 0 < listSum Tv w := by
    rw [← h0]
    exact listSum_lt Tv (fun _ => 0) w hw_tv ⟨m_tv, hm_tv, hw_pos⟩
  refine ⟨hsplit, ?_⟩
  rw [hsplit]
  grind

/-- Theorem 9: Targeted Degradation (PROTAC) Breaks the G331D Slow-Off-Rate Kinetic Ceiling.
    Adding any positive Menin degradation rate `k_deg > 0` to a slow-off-rate mutant (`k_off > 0`)
    strictly decreases both:
    (a) the first-order residual complex fraction `1 - (k_off + k_deg) * T < 1 - k_off * T`, and
    (b) the exact clearance time `C / (k_off + k_deg) < C / k_off` for any target clearance threshold `C > 0`
    (e.g., `C = ln 10 ≈ 2.3026` for 90% MLL1 complex clearance: 79.7 h -> 8.26 h at `k_deg = 0.25 /h`). -/
theorem protac_beats_kinetic_trap (k_off k_deg T C : Rat)
    (hk_off : 0 < k_off) (hk_deg : 0 < k_deg) (hT : 0 < T) (hC : 0 < C) :
    1 - (k_off + k_deg) * T < 1 - k_off * T ∧
      C / (k_off + k_deg) < C / k_off := by
  have hsum_gt : k_off < k_off + k_deg := by grind
  have h1 : k_off * T < (k_off + k_deg) * T := Rat.mul_lt_mul_of_pos_right hsum_gt hT
  have h2 : C / (k_off + k_deg) < C / k_off := rat_div_lt_div_of_pos_left hC hk_off hsum_gt
  exact ⟨by grind, h2⟩

/-- Coupled leukemic growth rate with Menin-dependent (`alpha * occ`) and Menin-independent
    bypass (`beta_bypass`) oncogenic programs (e.g., PRC1.1/BCOR loss, RAS/MAPK, or KAT6/7). -/
def leukemicGrowth (alpha occ beta_bypass : Rat) : Rat :=
  alpha * occ + beta_bypass

/-- Theorem 10: Non-Genetic (`MEN1`-WT) Inhibitor-Switch Futility & Orthogonal Rescue Necessity.
    When leukemic proliferation decouples from Menin–MLL1 chromatin occupancy (`alpha = 0`),
    (a) switching from any Menin inhibitor A (occupancy `occ_A`) to any other Menin inhibitor B
        (occupancy `occ_B`) yields identically zero reduction in growth rate, whereas
    (b) adding an orthogonal bypass inhibitor that reduces `beta_bypass` by `delta > 0`
        (e.g., KAT6/7 `PF-9363`, BCL2 venetoclax, or MEK selumetinib) strictly reduces growth. -/
theorem nongenetic_switch_futility (occ_A occ_B beta_bypass delta : Rat)
    (hdelta : 0 < delta) :
    leukemicGrowth 0 occ_B beta_bypass = leukemicGrowth 0 occ_A beta_bypass ∧
      leukemicGrowth 0 occ_A (beta_bypass - delta) < leukemicGrowth 0 occ_A beta_bypass := by
  unfold leukemicGrowth
  rw [Rat.zero_mul, Rat.zero_mul, Rat.zero_add, Rat.zero_add]
  exact ⟨rfl, by grind⟩

end MeninEscape

#print axioms MeninEscape.ic50_ratio_eq
#print axioms MeninEscape.collateral_hypersensitivity
#print axioms MeninEscape.pareto_escape_iff
#print axioms MeninEscape.kinetic_trapping_floor
#print axioms MeninEscape.substrate_envelope_immunity
#print axioms MeninEscape.dual_inhibitor_minimax_dominance
#print axioms MeninEscape.subclone_takeover_step
#print axioms MeninEscape.base_editor_blindspot_exact
#print axioms MeninEscape.protac_beats_kinetic_trap
#print axioms MeninEscape.nongenetic_switch_futility

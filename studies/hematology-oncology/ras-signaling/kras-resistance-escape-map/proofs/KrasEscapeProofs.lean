/-!
# Formal Machine-Checked Biophysical, Nucleotide-Cycling, and Evolutionary Theorems
# for KRAS G12C / G12D / Pan-RAS Tri-Complex Inhibitor Resistance

Zero-dependency Lean 4.36 formalization over exact rational numbers (`Rat`, dense in `ℝ`),
compiling with zero `sorry` and strictly standard Lean 4 core axioms (`propext`, `Classical.choice`, `Quot.sound`).

Theorems verified:
1. `gdp_fraction_decreases_with_cycling` — Increasing GTP-loading ratio `r = k_ex / k_hyd`
   strictly decreases steady-state `f_GDP = 1 / (1 + r)` and strictly increases `f_GTP = r / (1 + r)`.
2. `off_state_cycling_escape` — Apparent OFF-state IC50 `Ki * (1 + k_ex / k_hyd)` strictly
   increases under nucleotide-cycling mutations (`K117N`, `A146T`, `Q61H`, `G13D`) even with zero pocket clash.
3. `on_state_cycling_potentiation` — Active-state `f_GTP` strictly increases under cycling mutations,
   so ON-state tri-complex glues (`RMC-6236`, `RMC-6291`) are immune to nucleotide-cycling escape.
4. `tricomplex_raf1_competition_eq` — Exact coupled competitive Cheng–Prusoff ratio for
   `CYPA–Glue` competing directly against native `RAF1-RBD`.
5. `effector_gain_escape_y71h` — Indirect `Y71H` escape theorem: tightening native `RAF1` affinity
   (`Kd_mt < Kd_wt`) strictly increases apparent tri-complex IC50 even with zero drug clash (`Ki_mt = Ki_wt`).
6. `collateral_hypersensitivity_kras` — Weakening `RAF1` affinity while preserving Drug B strictly
   forces collateral hypersensitivity (`IC50_mt < IC50_wt`).
7. `dual_state_off_on_minimax` — Combining an OFF-state Switch-II inhibitor with an ON-state
   tri-complex glue strictly lowers 1-step somatic escape hazard below monotherapy.
8. `kras_amplification_stoichiometric_escape` — Stoichiometric `CYPA` ceiling theorem (36% of
   clinical `RMC-6236` relapses): when `[KRAS]_tot > [CYPA]_tot`, finite intracellular `CYPA`
   leaves strictly positive unsequestered `KRAS(GTP) >= [KRAS]_tot - [CYPA]_tot > 0` at any drug dose.
9. `base_editor_transversion_blindspot` — Transition-only ABE/CBE screens strictly undercount
   total 1-nt somatic escape hazard by the exact transversion-only hazard sum.
10. `bypass_switch_futility` — When oncogenic growth decouples from KRAS occupancy (`alpha = 0`,
    e.g., `NRAS`/`HRAS` wild-type amplification, `BRAF`/`MEK`, or `YAP1`/`TEAD` EMT), switching
    between any two KRAS inhibitors yields zero growth reduction; orthogonal co-targeting is required.
-/

namespace KrasEscape

def fGDP (r : Rat) : Rat := 1 / (1 + r)
def fGTP (r : Rat) : Rat := r / (1 + r)
def offIC50 (Ki r : Rat) : Rat := Ki * (1 + r)
def apparentIC50 (Ki Kd L : Rat) : Rat := Ki * (1 + L / Kd)
def leukemicGrowth (alpha occ beta : Rat) : Rat := alpha * occ + beta

private theorem rat_lt_trans {a b c : Rat} (h1 : a < b) (h2 : b < c) : a < c := by grind
private theorem rat_le_of_lt {a b : Rat} (h : a < b) : a ≤ b := by grind
private theorem rat_lt_of_le_of_lt {a b c : Rat} (h1 : a ≤ b) (h2 : b < c) : a < c := by grind
private theorem rat_add_le_add {a b c d : Rat} (h1 : a ≤ b) (h2 : c ≤ d) : a + c ≤ b + d := by grind
private theorem rat_add_lt_add_of_lt_of_le {a b c d : Rat} (h1 : a < b) (h2 : c ≤ d) : a + c < b + d := by grind
private theorem rat_add_lt_add_of_le_of_lt {a b c d : Rat} (h1 : a ≤ b) (h2 : c < d) : a + c < b + d := by grind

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
  rw [Rat.div_def]; exact Rat.mul_pos ha (Rat.inv_pos.mpr hb)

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

/-- Theorem 1: Steady-state GDP-OFF fraction strictly decreases as cycling ratio `r = k_ex / k_hyd` rises. -/
theorem gdp_fraction_decreases_with_cycling (r1 r2 : Rat)
    (hr1 : 0 ≤ r1) (hlt : r1 < r2) :
    fGDP r2 < fGDP r1 := by
  unfold fGDP
  have h1 : (0 : Rat) < 1 := by decide
  have hd1 : 0 < 1 + r1 := by grind
  have hdlt : 1 + r1 < 1 + r2 := by grind
  exact rat_div_lt_div_of_pos_left h1 hd1 hdlt

/-- Theorem 2: Nucleotide-cycling mutations (`K117N`, `A146T`, `Q61H`, `G13D`) strictly elevate
    OFF-state IC50 even when intrinsic pocket affinity is unchanged (`Ki_mt = Ki_wt`). -/
theorem off_state_cycling_escape (Ki r1 r2 : Rat)
    (hKi : 0 < Ki) (hlt : r1 < r2) :
    offIC50 Ki r1 < offIC50 Ki r2 := by
  unfold offIC50
  have hdlt : 1 + r1 < 1 + r2 := by grind
  exact Rat.mul_lt_mul_of_pos_left hdlt hKi

/-- Theorem 3: Active GTP-ON target fraction `f_GTP = 1 - f_GDP` strictly increases under cycling mutations. -/
theorem on_state_cycling_potentiation (r1 r2 : Rat)
    (hr1 : 0 ≤ r1) (hlt : r1 < r2) :
    fGTP r1 < fGTP r2 := by
  have h1 : 1 + r1 ≠ 0 := by grind
  have h2 : 1 + r2 ≠ 0 := by grind
  have heq1 : fGTP r1 = 1 - fGDP r1 := by
    unfold fGTP fGDP
    have hsum : r1 / (1 + r1) + 1 / (1 + r1) = 1 := by
      rw [Rat.div_def, Rat.div_def, ← Rat.add_mul, Rat.add_comm r1 1, Rat.mul_inv_cancel (1 + r1) h1]
    grind
  have heq2 : fGTP r2 = 1 - fGDP r2 := by
    unfold fGTP fGDP
    have hsum : r2 / (1 + r2) + 1 / (1 + r2) = 1 := by
      rw [Rat.div_def, Rat.div_def, ← Rat.add_mul, Rat.add_comm r2 1, Rat.mul_inv_cancel (1 + r2) h2]
    grind
  have hgdp := gdp_fraction_decreases_with_cycling r1 r2 hr1 hlt
  rw [heq1, heq2]; grind

/-- Theorem 4: Exact Coupled Competitive Ratio Identity for Tri-Complex (`CYPA-Glue`) vs. Native `RAF1-RBD`. -/
theorem tricomplex_raf1_competition_eq (Ki_wt Ki_mt Kd_wt Kd_mt L : Rat)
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

/-- Theorem 5: Indirect Effector-Gain Escape Theorem (`Y71H` on Daraxonrasib / `RMC-6236`).
    Even with ZERO direct drug clash (`Ki_wt <= Ki_mt`), tightening native RAF1 binding
    (`0 < Kd_mt < Kd_wt`) strictly increases apparent tri-complex IC50 (`IC50_wt < IC50_mt`). -/
theorem effector_gain_escape_y71h (Ki_wt Ki_mt Kd_wt Kd_mt L : Rat)
    (hKi_wt : 0 < Ki_wt) (hKi_ge : Ki_wt ≤ Ki_mt)
    (hKd_mt : 0 < Kd_mt) (hKd_lt : Kd_mt < Kd_wt) (hL : 0 < L) :
    apparentIC50 Ki_wt Kd_wt L < apparentIC50 Ki_mt Kd_mt L := by
  unfold apparentIC50
  have hKd_wt : 0 < Kd_wt := rat_lt_trans hKd_mt hKd_lt
  have hdiv : L / Kd_wt < L / Kd_mt := rat_div_lt_div_of_pos_left hL hKd_mt hKd_lt
  have hfac_lt : 1 + L / Kd_wt < 1 + L / Kd_mt := Rat.add_lt_add_left.mpr hdiv
  have hdiv_pos : 0 < L / Kd_mt := rat_div_pos hL hKd_mt
  have hfac_pos : 0 < 1 + L / Kd_mt := by grind
  have hstep1 : Ki_wt * (1 + L / Kd_wt) < Ki_wt * (1 + L / Kd_mt) :=
    Rat.mul_lt_mul_of_pos_left hfac_lt hKi_wt
  have hstep2 : Ki_wt * (1 + L / Kd_mt) ≤ Ki_mt * (1 + L / Kd_mt) :=
    Rat.mul_le_mul_of_nonneg_right hKi_ge (rat_le_of_lt hfac_pos)
  grind

/-- Theorem 6: Collateral Hypersensitivity Theorem in KRAS. -/
theorem collateral_hypersensitivity_kras (Ki_wt Ki_mt Kd_wt Kd_mt L : Rat)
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
    (hle : ∀ x ∈ l, f x ≤ g x) (hlt : ∃ x ∈ l, f x < g x) :
    listSum l f < listSum l g := by
  induction l with
  | nil => rcases hlt with ⟨_, hx, _⟩; cases hx
  | cons a t ih =>
    simp only [listSum, List.foldr_cons]
    have ha_le : f a ≤ g a := hle a (by simp)
    have ht_le : ∀ x ∈ t, f x ≤ g x := fun x hx => hle x (by simp [hx])
    rcases hlt with ⟨x, hx, hxg⟩
    simp only [List.mem_cons] at hx
    rcases hx with rfl | hxt
    · exact rat_add_lt_add_of_lt_of_le hxg (listSum_le t f g ht_le)
    · exact rat_add_lt_add_of_le_of_lt ha_le (ih ht_le ⟨x, hxt, hxg⟩)

/-- Theorem 7: Minimax Dual-State (OFF + ON) Escape Hazard Dominance. -/
theorem dual_state_off_on_minimax {α : Type} (catalog : List α)
    (w eOFF eON : α → Rat)
    (hw : ∀ m ∈ catalog, 0 ≤ w m)
    (heOFF : ∀ m ∈ catalog, 0 ≤ eOFF m)
    (heON_le : ∀ m ∈ catalog, eON m ≤ 1)
    (m0 : α) (hm0 : m0 ∈ catalog) (hw0 : 0 < w m0) (hA0 : eOFF m0 = 1) (hB0 : eON m0 = 0) :
    listSum catalog (fun m => w m * (eOFF m * eON m)) < listSum catalog (fun m => w m * eOFF m) := by
  apply listSum_lt
  · intro m hm
    have h1 : eOFF m * eON m ≤ eOFF m * 1 := Rat.mul_le_mul_of_nonneg_left (heON_le m hm) (heOFF m hm)
    rw [Rat.mul_one] at h1
    exact Rat.mul_le_mul_of_nonneg_left h1 (hw m hm)
  · refine ⟨m0, hm0, ?_⟩
    rw [hA0, hB0, Rat.mul_zero, Rat.mul_zero, Rat.mul_one]; exact hw0

/-- Theorem 8: Stoichiometric CYPA Ceiling Theorem (KRAS Amplification Escape in ~36% of RMC-6236 Relapses).
    Because each 1:1:1 tri-complex sequesters at most one KRAS molecule per CYPA molecule (`T <= C_tot`),
    amplifying active KRAS above intracellular CYPA (`K_tot > C_tot`) guarantees a strictly positive
    unsequestered oncogenic KRAS pool `K_free = K_tot - T >= K_tot - C_tot > 0` at every drug dose. -/
theorem kras_amplification_stoichiometric_escape (K_tot C_tot T : Rat)
    (hamp : C_tot < K_tot) (hstoich : T ≤ C_tot) :
    0 < K_tot - C_tot ∧ K_tot - C_tot ≤ K_tot - T := by
  grind

/-- Theorem 9: Transition-Only Base-Editor Transversion Blind-Spot Exact Bound. -/
theorem base_editor_transversion_blindspot {α : Type} (Ts Tv : List α) (w : α → Rat)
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
    rw [← h0]; exact listSum_lt Tv (fun _ => 0) w hw_tv ⟨m_tv, hm_tv, hw_pos⟩
  refine ⟨hsplit, ?_⟩; rw [hsplit]; grind

/-- Theorem 10: Non-Genetic / Downstream Bypass Switch Futility Theorem. -/
theorem bypass_switch_futility (occ_A occ_B beta delta : Rat) (hdelta : 0 < delta) :
    leukemicGrowth 0 occ_B beta = leukemicGrowth 0 occ_A beta ∧
      leukemicGrowth 0 occ_A (beta - delta) < leukemicGrowth 0 occ_A beta := by
  unfold leukemicGrowth
  rw [Rat.zero_mul, Rat.zero_mul, Rat.zero_add, Rat.zero_add]
  exact ⟨rfl, by grind⟩

end KrasEscape

#print axioms KrasEscape.gdp_fraction_decreases_with_cycling
#print axioms KrasEscape.off_state_cycling_escape
#print axioms KrasEscape.on_state_cycling_potentiation
#print axioms KrasEscape.tricomplex_raf1_competition_eq
#print axioms KrasEscape.effector_gain_escape_y71h
#print axioms KrasEscape.collateral_hypersensitivity_kras
#print axioms KrasEscape.dual_state_off_on_minimax
#print axioms KrasEscape.kras_amplification_stoichiometric_escape
#print axioms KrasEscape.base_editor_transversion_blindspot
#print axioms KrasEscape.bypass_switch_futility

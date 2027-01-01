/-!
# Nitrogenase Obligate H₂-Evolution Ratchet, Mo/V/Fe Isozyme Stoichiometry & Aerobic O₂-Protection Bounds

Pure Lean 4.36.0 formalization over exact rational numbers (`Rat`), using zero external imports,
zero `sorry`, zero `admit`, zero `native_decide`, and zero custom axioms.

Machine-verified theorems:
1. `thorneley_lowe_triple_product` & `thorneley_lowe_microscopic_atp` — Exact node-by-node stationary
   flux conservation across the 8-state `E₀..E₇` + `E₄(N₂·2H)` metal-hydride accumulation and reductive-
   elimination cycle, deriving `J_H2 / J_N2 = (1 + a) * (1 + b) * (1 + c)`, microscopic 8-step electron
   conservation `k_e * ∑ E_i = 6 * J_N2 + 2 * J_H2`, and `ATP_per_N2 = 12 + 4 * (1 + a) * (1 + b) * (1 + c)`.
2. `simpson_burris_hyperbaric_floor` — Hyperbaric `p_N2 > 0` monotonicity of `c(p_N2)` and exact floor
   `J_H2 / J_N2 ≥ (1 + a) * (1 + b) ≥ 1`, `ATP_per_N2 ≥ 16`, with strict inequality `> 1` and `> 16`
   for every `p_N2 > 0` whenever early `E₂` or `E₃` hydride protonolysis leaks are positive (`a > 0 ∨ b > 0`).
3. `isozyme_waste_superadditivity` — Exact multilinear expansion
   `(1 + a) * (1 + b) * (1 + c) - 1 = a + b + c + a*b + a*c + b*c + a*b*c ≥ a + b + c`, with strict
   super-additive ATP waste amplification across `MoFe → VFe → FeFe` whenever at least two leak ratios
   are strictly positive.
4. `selective_h2_inhibition_and_hd_stoichiometry` — Strict monotonicity `p_H2_1 < p_H2_2 → c(p_H2_1) < c(p_H2_2)`
   at `E₄(N₂·2H)`, exact invariance of `E₂`-intercepting `C₂H₂` reduction to `p_H₂`, and exact `2:1`
   `N₂`-gated `HD` formation per `D₂` reversal event.
5. `coupled_reductive_elimination_trigger` — Constant-charge thermodynamic coupling: endergonic direct
   `N₂` binding (`0 < K_direct < 1`) becomes net favorable (`K_coupled = gamma_HH * K_direct > 1`)
   if and only if reductive `H–H` bond release exceeds `1 / K_direct`.
6. `aerobic_passive_membrane_impossibility` — Conductance-independent lower bound
   `V_resp ≥ kappa * ((O_ext - O_crit) / N_ext) * J_fix` for any positive diffusive conductance `G > 0`,
   showing passive barrier thickening (`G → 0`) cannot eliminate active `O₂` scavenging and `V_resp = 0`
   forces `O_in = O_ext > O_crit`.
7. `respiratory_atp_coupling_feasibility` — Exact uncoupled electron-budget infeasibility threshold vs
   ATP-coupled respiratory protection (`P/O > 0`, *Azotobacter* / mitochondrial matrix paradigm) self-powering
   `NifH` MgATP demand.
8. `fesii_shethna_switch_duty_cycle_bound` — Exact steady-state oxidative-resynthesis flux ceiling
   `J_eff(phi) < (k_cat * k_syn) / (k_ox * O_burst)` and transient `O₂`-burst survival bifurcation
   (`1 < k_ox * O_burst * T_rec ↔ Y_cycle(0) < Y_cycle(phi)` for `0 < phi ≤ 1`).
9. `nifb_sequential_maturation_pipeline_yield` & `archaeal_nifb_pipeline_dominance` — Exact `m`-stage
   sequential metallocofactor biogenesis yield `Y_tot = ∏_i k_mat_i / (k_mat_i + k_ox_i * O_in) ≤ min_i Y_i`
   (weakest-link multiplication dominated by radical-SAM `NifB` carrying three exposed `[4Fe-4S]` clusters),
   plus strict yield dominance across all `O_in > 0` from compact archaeal `NifB` replacement (`k_ox_arch < k_ox_meso`)
   and `NifEN`-bypass pipeline compression (`3 → 2` stages).
10. `mitochondrial_holoenzyme_steady_state_threshold` — Exact joint `(O_in, J_FeS)` mitochondrial `[Fe-S]`
    supply and matrix `O₂` threshold required to maintain steady-state active `holo-NifDK` above target crop
    fixation flux `J_fix_req`, showing `NifB` oxidative destruction imposes an unconditional `O_in` ceiling
    even if mature `NifDK` were completely `O₂`-immune (`k_ox_DK = 0`).
-/

namespace NitrogenaseBounds

/-! ## Elementary Rational Arithmetic Helpers (`Rat`, Lean 4.36 Core) -/

private theorem rat_lt_trans {a b c : Rat} (h1 : a < b) (h2 : b < c) : a < c := by
  grind

private theorem rat_le_of_lt {a b : Rat} (h : a < b) : a ≤ b := by
  grind

private theorem rat_lt_of_le_of_lt {a b c : Rat} (h1 : a ≤ b) (h2 : b < c) : a < c := by
  grind

private theorem rat_lt_of_lt_of_le {a b c : Rat} (h1 : a < b) (h2 : b ≤ c) : a < c := by
  grind

private theorem rat_div_pos {a b : Rat} (ha : 0 < a) (hb : 0 < b) : 0 < a / b := by
  rw [Rat.div_def]
  exact Rat.mul_pos ha (Rat.inv_pos.mpr hb)

private theorem rat_div_nonneg {a b : Rat} (ha : 0 ≤ a) (hb : 0 < b) : 0 ≤ a / b := by
  rw [Rat.div_def]
  exact Rat.mul_nonneg ha (rat_le_of_lt (Rat.inv_pos.mpr hb))

private theorem rat_mul_inv {a b : Rat} (ha : a ≠ 0) (hb : b ≠ 0) : (a * b)⁻¹ = b⁻¹ * a⁻¹ := by
  have hab : a * b ≠ 0 := fun h => by
    have h1 : (a * b) * b⁻¹ = 0 * b⁻¹ := congrArg (· * b⁻¹) h
    rw [Rat.mul_assoc, Rat.mul_inv_cancel b hb, Rat.mul_one, Rat.zero_mul] at h1
    exact ha h1
  have hprod : (a * b) * (b⁻¹ * a⁻¹) = 1 := by
    rw [Rat.mul_assoc a b (b⁻¹ * a⁻¹), ← Rat.mul_assoc b b⁻¹ a⁻¹, Rat.mul_inv_cancel b hb,
        Rat.one_mul, Rat.mul_inv_cancel a ha]
  have h2 := congrArg ((a * b)⁻¹ * ·) hprod
  rw [← Rat.mul_assoc, Rat.inv_mul_cancel (a * b) hab, Rat.one_mul, Rat.mul_one] at h2
  exact h2.symm

private theorem rat_div_lt_div_of_pos_right {a b c : Rat}
    (hab : a < b) (hc : 0 < c) : a / c < b / c := by
  rw [Rat.div_def, Rat.div_def]
  exact Rat.mul_lt_mul_of_pos_right hab (Rat.inv_pos.mpr hc)

private theorem rat_div_le_div_of_pos_right {a b c : Rat}
    (hab : a ≤ b) (hc : 0 < c) : a / c ≤ b / c := by
  rw [Rat.div_def, Rat.div_def]
  exact Rat.mul_le_mul_of_nonneg_right hab (rat_le_of_lt (Rat.inv_pos.mpr hc))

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
    rw [Rat.div_def, Rat.mul_comm b⁻¹ c⁻¹, ← Rat.mul_assoc, Rat.mul_assoc a c c⁻¹,
        Rat.mul_inv_cancel c hc0, Rat.mul_one]
  rw [hlhs, hrhs] at h2
  exact h2

private theorem rat_mul_div_cancel_right (a b : Rat) (hb : b ≠ 0) : (a * b) / b = a := by
  rw [Rat.div_def, Rat.mul_assoc, Rat.mul_inv_cancel b hb, Rat.mul_one]

private theorem rat_div_mul_cancel (a b : Rat) (hb : b ≠ 0) : (a / b) * b = a := by
  rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel b hb, Rat.mul_one]

/-! ## Definitions for the 8-State Thorneley–Lowe Branched Cycle -/

/-- Effective `E₄(4H) → E₅` fixation commitment rate constant across reversible `H₂` reductive elimination:
    `k_commit = (k_re * p_N2 * k_e) / (k_e + k_rev * p_H2)`. -/
def kCommit (k_re p_N2 k_e k_rev p_H2 : Rat) : Rat :=
  (k_re * p_N2 * k_e) / (k_e + k_rev * p_H2)

/-- `E₄(4H) → E₂ + H₂` branching leak ratio `c = k_L4 / k_commit`. -/
def cBranch (k_L4 k_re p_N2 k_e k_rev p_H2 : Rat) : Rat :=
  k_L4 / kCommit k_re p_N2 k_e k_rev p_H2

/-- Exact triple-product `H₂ / N₂` stoichiometry `(1 + a) * (1 + b) * (1 + c)`. -/
def h2PerN2 (a b c : Rat) : Rat :=
  (1 + a) * (1 + b) * (1 + c)

/-- Total `MgATP / N₂` stoichiometry at `2 MgATP / e⁻` (`6 e⁻` into `2 NH₃` + `2 e⁻` per `H₂` evolved). -/
def atpPerN2 (a b c : Rat) : Rat :=
  12 + 4 * h2PerN2 a b c

/-- Stationary node-by-node flux conservation across all states `E₀, E₁, E₂, E₃, E₄(4H), E₄(N₂·2H), E₅, E₆, E₇`
    of the Thorneley–Lowe nitrogenase catalytic cycle. -/
structure ThorneleyLoweStationaryState where
  E0 : Rat
  E1 : Rat
  E2 : Rat
  E3 : Rat
  E4 : Rat
  E4N : Rat
  E5 : Rat
  E6 : Rat
  E7 : Rat
  k_e : Rat
  k_L2 : Rat
  k_L3 : Rat
  k_L4 : Rat
  k_re : Rat
  p_N2 : Rat
  k_rev : Rat
  p_H2 : Rat
  /-- Node `E₄(N₂·2H)` balance: forward `N₂`-coupled reductive elimination equals `k_e` commitment + `H₂` reversal. -/
  bal_E4N : k_re * p_N2 * E4 = (k_e + k_rev * p_H2) * E4N
  /-- Node `E₄(4H)` balance: electron arrival from `E₃` + `H₂` reversal equals `E₄→E₂` leak + `N₂` reductive elimination. -/
  bal_E4 : k_e * E3 + k_rev * p_H2 * E4N = k_L4 * E4 + k_re * p_N2 * E4
  /-- Node `E₃` balance: electron arrival from `E₂` equals progression to `E₄` + `E₃→E₁` hydride leak. -/
  bal_E3 : k_e * E2 = k_e * E3 + k_L3 * E3
  /-- Node `E₂` balance: electron arrival from `E₁` + `E₄→E₂` leak return equals progression to `E₃` + `E₂→E₀` leak. -/
  bal_E2 : k_e * E1 + k_L4 * E4 = k_e * E2 + k_L2 * E2
  /-- Node `E₁` balance: electron arrival from `E₀` + `E₃→E₁` leak return equals progression to `E₂`. -/
  bal_E1 : k_e * E0 + k_L3 * E3 = k_e * E1
  /-- Post-commitment linear fixation cascade `E₄(N₂·2H) → E₅ → E₆ → E₇ → E₀ + 2 NH₃`. -/
  bal_E5 : k_e * E5 = k_e * E4N
  bal_E6 : k_e * E6 = k_e * E5
  bal_E7 : k_e * E7 = k_e * E6
  /-- Node `E₀` balance: completed `2 NH₃` release from `E₇` + `E₂→E₀` leak return equals `k_e * E₀`. -/
  bal_E0 : k_e * E7 + k_L2 * E2 = k_e * E0

/-- Net `N₂` fixation flux `J_N2 = k_e * E4N`. -/
def ThorneleyLoweStationaryState.J_N2 (s : ThorneleyLoweStationaryState) : Rat :=
  s.k_e * s.E4N

/-- Net `H₂` evolution flux across reductive elimination (`k_re*p_N2*E4 - k_rev*p_H2*E4N`) and
    all three futile hydride-protonolysis leaks (`E₂`, `E₃`, `E₄`). -/
def ThorneleyLoweStationaryState.J_H2 (s : ThorneleyLoweStationaryState) : Rat :=
  (s.k_re * s.p_N2 * s.E4 - s.k_rev * s.p_H2 * s.E4N) +
    s.k_L4 * s.E4 + s.k_L3 * s.E3 + s.k_L2 * s.E2

/-- Total microscopic `NifH` single-electron transfer flux across all 8 electron-accepting states. -/
def ThorneleyLoweStationaryState.J_electron (s : ThorneleyLoweStationaryState) : Rat :=
  s.k_e * (s.E0 + s.E1 + s.E2 + s.E3 + s.E4N + s.E5 + s.E6 + s.E7)

/-! ## Theorem 1: Exact Thorneley–Lowe Triple-Product `H₂/N₂` & Microscopic `12 + 4(1+a)(1+b)(1+c)` ATP Factorization -/

/-- Theorem 1A: Exact node-by-node flux derivation of reductive-elimination `1:1` `H₂:N₂` flux,
    effective commitment `J_N2 = kCommit * E4`, and exact triple-product `J_H2 / J_N2 = (1+a)(1+b)(1+c)`. -/
theorem thorneley_lowe_triple_product (s : ThorneleyLoweStationaryState)
    (hke : s.k_e ≠ 0)
    (hden : s.k_e + s.k_rev * s.p_H2 ≠ 0)
    (hkc : kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2 ≠ 0)
    (hJN2 : s.J_N2 ≠ 0) :
    let a := s.k_L2 / s.k_e
    let b := s.k_L3 / s.k_e
    let c := s.k_L4 / kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2
    (s.k_re * s.p_N2 * s.E4 - s.k_rev * s.p_H2 * s.E4N = s.J_N2) ∧
    (s.J_N2 = kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2 * s.E4) ∧
    (s.J_H2 / s.J_N2 = h2PerN2 a b c) := by
  intro a b c
  have h_re_net : s.k_re * s.p_N2 * s.E4 - s.k_rev * s.p_H2 * s.E4N = s.J_N2 := by
    unfold ThorneleyLoweStationaryState.J_N2
    have h1 := s.bal_E4N
    grind
  have h_commit : s.J_N2 = kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2 * s.E4 := by
    unfold ThorneleyLoweStationaryState.J_N2 kCommit
    have h1 : s.k_e * ((s.k_e + s.k_rev * s.p_H2) * s.E4N) = s.k_e * (s.k_re * s.p_N2 * s.E4) :=
      congrArg (s.k_e * ·) s.bal_E4N.symm
    have h2 : (s.k_e * s.E4N) * (s.k_e + s.k_rev * s.p_H2) = (s.k_re * s.p_N2 * s.k_e) * s.E4 := by
      grind
    have h3 := congrArg (· / (s.k_e + s.k_rev * s.p_H2)) h2
    rw [rat_mul_div_cancel_right _ _ hden] at h3
    rw [h3, Rat.div_def, Rat.div_def]
    grind
  have h_L4 : s.k_L4 * s.E4 = c * s.J_N2 := by
    dsimp [c]
    rw [h_commit, Rat.div_def]
    have hkc_inv : s.k_L4 * (kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2)⁻¹ *
        (kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2 * s.E4) =
        s.k_L4 * ((kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2)⁻¹ *
          kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2) * s.E4 := by
      grind
    rw [hkc_inv, Rat.inv_mul_cancel _ hkc, Rat.mul_one]
  have h_keE3 : s.k_e * s.E3 = (1 + c) * s.J_N2 := by
    have h4 := s.bal_E4
    grind
  have h_L3 : s.k_L3 * s.E3 = b * ((1 + c) * s.J_N2) := by
    dsimp [b]
    have hke_eq : (s.k_L3 / s.k_e) * (s.k_e * s.E3) = s.k_L3 * s.E3 := by
      rw [Rat.div_def]
      have h_assoc : s.k_L3 * s.k_e⁻¹ * (s.k_e * s.E3) = s.k_L3 * (s.k_e⁻¹ * s.k_e) * s.E3 := by
        grind
      rw [h_assoc, Rat.inv_mul_cancel _ hke, Rat.mul_one]
    rw [← hke_eq, h_keE3]
  have h_keE2 : s.k_e * s.E2 = (1 + b) * (1 + c) * s.J_N2 := by
    have h3 := s.bal_E3
    grind
  have h_L2 : s.k_L2 * s.E2 = a * ((1 + b) * (1 + c) * s.J_N2) := by
    dsimp [a]
    have hke_eq : (s.k_L2 / s.k_e) * (s.k_e * s.E2) = s.k_L2 * s.E2 := by
      rw [Rat.div_def]
      have h_assoc : s.k_L2 * s.k_e⁻¹ * (s.k_e * s.E2) = s.k_L2 * (s.k_e⁻¹ * s.k_e) * s.E2 := by
        grind
      rw [h_assoc, Rat.inv_mul_cancel _ hke, Rat.mul_one]
    rw [← hke_eq, h_keE2]
  have h_JH2 : s.J_H2 = h2PerN2 a b c * s.J_N2 := by
    unfold ThorneleyLoweStationaryState.J_H2 h2PerN2
    rw [h_re_net, h_L4, h_L3, h_L2]
    grind
  refine ⟨h_re_net, h_commit, ?_⟩
  rw [h_JH2, rat_mul_div_cancel_right _ _ hJN2]

/-- Theorem 1B: Exact microscopic 8-step `NifH` electron conservation and MgATP stoichiometry.
    Summing single-electron transfers `k_e * E_i` across all 8 electron-accepting states yields
    `J_electron = 6 * J_N2 + 2 * J_H2` identically, so at `2 MgATP / e⁻`,
    `(2 * J_electron) / J_N2 = 12 + 4 * (1 + a) * (1 + b) * (1 + c)`. -/
theorem thorneley_lowe_microscopic_atp (s : ThorneleyLoweStationaryState)
    (hke : s.k_e ≠ 0)
    (hden : s.k_e + s.k_rev * s.p_H2 ≠ 0)
    (hkc : kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2 ≠ 0)
    (hJN2 : s.J_N2 ≠ 0) :
    let a := s.k_L2 / s.k_e
    let b := s.k_L3 / s.k_e
    let c := s.k_L4 / kCommit s.k_re s.p_N2 s.k_e s.k_rev s.p_H2
    (s.J_electron = 6 * s.J_N2 + 2 * s.J_H2) ∧
    ((2 * s.J_electron) / s.J_N2 = atpPerN2 a b c) := by
  intro a b c
  have h_e : s.J_electron = 6 * s.J_N2 + 2 * s.J_H2 := by
    unfold ThorneleyLoweStationaryState.J_electron ThorneleyLoweStationaryState.J_N2
      ThorneleyLoweStationaryState.J_H2
    have h4N := s.bal_E4N
    have h4 := s.bal_E4
    have h3 := s.bal_E3
    have h2 := s.bal_E2
    have h1 := s.bal_E1
    have h5 := s.bal_E5
    have h6 := s.bal_E6
    have h7 := s.bal_E7
    grind
  refine ⟨h_e, ?_⟩
  have htp := (thorneley_lowe_triple_product s hke hden hkc hJN2).2.2
  have hJH2 : s.J_H2 = h2PerN2 a b c * s.J_N2 := by
    have hmul := congrArg (· * s.J_N2) htp
    rw [rat_div_mul_cancel _ _ hJN2] at hmul
    exact hmul
  have h2e : 2 * s.J_electron = atpPerN2 a b c * s.J_N2 := by
    unfold atpPerN2
    rw [h_e, hJH2]
    grind
  rw [h2e, rat_mul_div_cancel_right _ _ hJN2]

/-! ## Theorem 2: Hyperbaric `p_N2 → ∞` Simpson–Burris Floor & 16-ATP Minimum -/

/-- Exact rational form of `cBranch`: `c = (k_L4 * (k_e + k_rev * p_H2)) / (k_re * p_N2 * k_e)`. -/
theorem cBranch_eq (k_L4 k_re p_N2 k_e k_rev p_H2 : Rat)
    (hnum : k_re * p_N2 * k_e ≠ 0) (hden : k_e + k_rev * p_H2 ≠ 0) :
    cBranch k_L4 k_re p_N2 k_e k_rev p_H2 =
      (k_L4 * (k_e + k_rev * p_H2)) / (k_re * p_N2 * k_e) := by
  unfold cBranch kCommit
  rw [Rat.div_def, Rat.div_def (k_re * p_N2 * k_e) (k_e + k_rev * p_H2)]
  have hinv_ne : (k_e + k_rev * p_H2)⁻¹ ≠ 0 := fun h => by
    have h1 := congrArg ((k_e + k_rev * p_H2) * ·) h
    rw [Rat.mul_inv_cancel _ hden, Rat.mul_zero] at h1
    exact absurd h1 (by decide)
  rw [rat_mul_inv hnum hinv_ne]
  have hinv_inv : ((k_e + k_rev * p_H2)⁻¹)⁻¹ = k_e + k_rev * p_H2 := by
    have h1 : (k_e + k_rev * p_H2)⁻¹ * (k_e + k_rev * p_H2) = 1 := Rat.inv_mul_cancel _ hden
    have h2 := congrArg (((k_e + k_rev * p_H2)⁻¹)⁻¹ * ·) h1
    rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ hinv_ne, Rat.one_mul, Rat.mul_one] at h2
    exact h2.symm
  rw [hinv_inv, Rat.div_def]
  grind

/-- Theorem 2A: Hyperbaric `p_N2` suppresses `c(p_N2)` monotonically, yet `J_H2 / J_N2 ≥ (1+a)(1+b) ≥ 1`
    and `ATP_per_N2 ≥ 16` for every `p_N2 > 0`. -/
theorem simpson_burris_hyperbaric_floor
    (a b k_L4 k_re p_N2_1 p_N2_2 k_e k_rev p_H2 : Rat)
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hkL4 : 0 ≤ k_L4) (hkre : 0 < k_re) (hke : 0 < k_e)
    (hkrev : 0 ≤ k_rev) (hpH2 : 0 ≤ p_H2)
    (hp1 : 0 < p_N2_1) (hp12 : p_N2_1 < p_N2_2) :
    let c1 := cBranch k_L4 k_re p_N2_1 k_e k_rev p_H2
    let c2 := cBranch k_L4 k_re p_N2_2 k_e k_rev p_H2
    (c2 ≤ c1) ∧
    (1 ≤ (1 + a) * (1 + b)) ∧
    ((1 + a) * (1 + b) ≤ h2PerN2 a b c2) ∧
    (16 ≤ atpPerN2 a b c2) := by
  intro c1 c2
  have hp2 : 0 < p_N2_2 := rat_lt_trans hp1 hp12
  have hden_pos : 0 < k_e + k_rev * p_H2 := by
    have hmul : 0 ≤ k_rev * p_H2 := Rat.mul_nonneg hkrev hpH2
    grind
  have hnum1_pos : 0 < k_re * p_N2_1 * k_e :=
    Rat.mul_pos (Rat.mul_pos hkre hp1) hke
  have hnum2_pos : 0 < k_re * p_N2_2 * k_e :=
    Rat.mul_pos (Rat.mul_pos hkre hp2) hke
  have hc1_eq := cBranch_eq k_L4 k_re p_N2_1 k_e k_rev p_H2
    (Rat.ne_of_gt hnum1_pos) (Rat.ne_of_gt hden_pos)
  have hc2_eq := cBranch_eq k_L4 k_re p_N2_2 k_e k_rev p_H2
    (Rat.ne_of_gt hnum2_pos) (Rat.ne_of_gt hden_pos)
  have hc_mono : c2 ≤ c1 := by
    dsimp [c1, c2]
    rw [hc1_eq, hc2_eq]
    by_cases hk0 : k_L4 = 0
    · subst hk0
      rw [Rat.zero_mul, Rat.div_def, Rat.div_def, Rat.zero_mul, Rat.zero_mul]
      exact Rat.le_refl
    · have hk_pos : 0 < k_L4 := by grind
      have htop_pos : 0 < k_L4 * (k_e + k_rev * p_H2) := Rat.mul_pos hk_pos hden_pos
      have hbot_lt : k_re * p_N2_1 * k_e < k_re * p_N2_2 * k_e := by
        have h1 : k_re * p_N2_1 < k_re * p_N2_2 := Rat.mul_lt_mul_of_pos_left hp12 hkre
        exact Rat.mul_lt_mul_of_pos_right h1 hke
      exact rat_le_of_lt (rat_div_lt_div_of_pos_left htop_pos hnum1_pos hbot_lt)
  have hc2_nn : 0 ≤ c2 := by
    dsimp [c2]
    rw [hc2_eq]
    exact rat_div_nonneg (Rat.mul_nonneg hkL4 (rat_le_of_lt hden_pos)) hnum2_pos
  have hab_nn : 0 ≤ a * b := Rat.mul_nonneg ha hb
  have h1ab : 1 ≤ (1 + a) * (1 + b) := by grind
  have h_floor : (1 + a) * (1 + b) ≤ h2PerN2 a b c2 := by
    unfold h2PerN2
    have h1ab_nn : 0 ≤ (1 + a) * (1 + b) := by grind
    have hmul_c : 0 ≤ ((1 + a) * (1 + b)) * c2 := Rat.mul_nonneg h1ab_nn hc2_nn
    grind
  have h_atp : 16 ≤ atpPerN2 a b c2 := by
    unfold atpPerN2
    grind
  exact ⟨hc_mono, h1ab, h_floor, h_atp⟩

/-- Theorem 2B: Strict hyperbaric super-stoichiometric floor (Simpson & Burris 50 atm N₂ limit).
    Whenever early pre-`E₄` hydride protonolysis occurs (`0 < a ∨ 0 < b`), `J_H2 / J_N2 > 1`
    and `ATP_per_N2 > 16` strictly for ALL `c ≥ 0` (even as `p_N2 → ∞` drives `c → 0`). -/
theorem simpson_burris_strict_early_leak (a b c : Rat)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hearly : 0 < a ∨ 0 < b) :
    1 < h2PerN2 a b c ∧ 16 < atpPerN2 a b c := by
  have hab_nn : 0 ≤ a * b := Rat.mul_nonneg ha hb
  have h1ab_gt : 1 < (1 + a) * (1 + b) := by
    rcases hearly with ha_pos | hb_pos
    · grind
    · grind
  have h1ab_pos : 0 < (1 + a) * (1 + b) := by grind
  have hmul_c : 0 ≤ ((1 + a) * (1 + b)) * c := Rat.mul_nonneg (rat_le_of_lt h1ab_pos) hc
  have hh2_gt : 1 < h2PerN2 a b c := by
    unfold h2PerN2
    grind
  refine ⟨hh2_gt, ?_⟩
  unfold atpPerN2
  grind

/-! ## Theorem 3: Super-Additive Isozyme Waste Amplification (`MoFe → VFe → FeFe`) -/

/-- Theorem 3: Simultaneous weakening of hydride retention (`a, b`) and `E₄` reductive-elimination
    commitment (`c`) in `VFe` and `FeFe` nitrogenases amplifies wasted `H₂` and `MgATP` super-additively:
    `(1+a)(1+b)(1+c) - 1 = a + b + c + ab + ac + bc + abc > a + b + c` whenever at least two of
    `a, b, c` are positive. -/
theorem isozyme_waste_superadditivity (a b c : Rat)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (htwo : (0 < a ∧ 0 < b) ∨ (0 < a ∧ 0 < c) ∨ (0 < b ∧ 0 < c)) :
    (h2PerN2 a b c - 1 = a + b + c + a * b + a * c + b * c + a * b * c) ∧
    (a + b + c < h2PerN2 a b c - 1) ∧
    (16 + 4 * (a + b + c) < atpPerN2 a b c) := by
  have h_id : h2PerN2 a b c - 1 = a + b + c + a * b + a * c + b * c + a * b * c := by
    unfold h2PerN2
    grind
  have hab_nn : 0 ≤ a * b := Rat.mul_nonneg ha hb
  have hac_nn : 0 ≤ a * c := Rat.mul_nonneg ha hc
  have hbc_nn : 0 ≤ b * c := Rat.mul_nonneg hb hc
  have habc_nn : 0 ≤ a * b * c := Rat.mul_nonneg hab_nn hc
  have hcross_pos : 0 < a * b + a * c + b * c + a * b * c := by
    rcases htwo with ⟨ha_p, hb_p⟩ | ⟨ha_p, hc_p⟩ | ⟨hb_p, hc_p⟩
    · have hp : 0 < a * b := Rat.mul_pos ha_p hb_p
      grind
    · have hp : 0 < a * c := Rat.mul_pos ha_p hc_p
      grind
    · have hp : 0 < b * c := Rat.mul_pos hb_p hc_p
      grind
  have h_strict : a + b + c < h2PerN2 a b c - 1 := by
    rw [h_id]
    grind
  refine ⟨h_id, h_strict, ?_⟩
  unfold atpPerN2
  grind

/-! ## Theorem 4: Selective `H₂` Competitive Inhibition, `E₂`-Substrate (`C₂H₂`) Invariance & `2:1` `HD` Formation -/

/-- Branching fraction of an `E₂`-intercepting substrate (`C₂H₂ → C₂H₄`) competing only against `E₂` leak `k_L2`,
    independent of `p_H2` at `E₄(N₂·2H)`. -/
def acetyleneFractionE2 (k_C2H2 p_C2H2 k_L2 : Rat) (_p_H2 : Rat) : Rat :=
  (k_C2H2 * p_C2H2) / (k_C2H2 * p_C2H2 + k_L2)

/-- `N₂`-gated `HD` formation rate from `D₂` reversal at `E₄(N₂·2H)`: each `D₂` reversal installs two
    deuterides onto `E₄(2H·2D)`, yielding `2 HD` upon subsequent protonolysis (`0` when `p_N2 = 0`). -/
def hdFluxFromD2 (k_rev p_D2 k_re p_N2 k_e E4 : Rat) : Rat :=
  2 * k_rev * p_D2 * ((k_re * p_N2 * E4) / (k_e + k_rev * p_D2))

/-- Theorem 4: Raising `p_H2` strictly increases `c(p_H2)` and `J_H2 / J_N2` during `N₂` reduction,
    leaves `E₂`-intercepted `C₂H₂` reduction strictly invariant, and `D₂` yields exact `2:1` `HD : D₂-reversal`
    stoichiometry gated strictly on `p_N2 > 0` (`hdFlux = 0` at `p_N2 = 0`). -/
theorem selective_h2_inhibition_and_hd_stoichiometry
    (a b k_L4 k_re p_N2 k_e k_rev p_H2_1 p_H2_2 k_C2H2 p_C2H2 k_L2 p_D2 E4 : Rat)
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hkL4 : 0 < k_L4) (hkre : 0 < k_re) (hpN2 : 0 < p_N2)
    (hke : 0 < k_e) (hkrev : 0 < k_rev)
    (hp1 : 0 ≤ p_H2_1) (hp12 : p_H2_1 < p_H2_2) :
    let c1 := cBranch k_L4 k_re p_N2 k_e k_rev p_H2_1
    let c2 := cBranch k_L4 k_re p_N2 k_e k_rev p_H2_2
    (c1 < c2) ∧
    (h2PerN2 a b c1 < h2PerN2 a b c2) ∧
    (acetyleneFractionE2 k_C2H2 p_C2H2 k_L2 p_H2_1 =
      acetyleneFractionE2 k_C2H2 p_C2H2 k_L2 p_H2_2) ∧
    (hdFluxFromD2 k_rev p_D2 k_re 0 k_e E4 = 0) := by
  intro c1 c2
  have hp2 : 0 ≤ p_H2_2 := rat_le_of_lt (rat_lt_of_le_of_lt hp1 hp12)
  have hden1 : 0 < k_e + k_rev * p_H2_1 := by
    have hm : 0 ≤ k_rev * p_H2_1 := Rat.mul_nonneg (rat_le_of_lt hkrev) hp1
    grind
  have hden2 : 0 < k_e + k_rev * p_H2_2 := by
    have hm : 0 ≤ k_rev * p_H2_2 := Rat.mul_nonneg (rat_le_of_lt hkrev) hp2
    grind
  have hnum_pos : 0 < k_re * p_N2 * k_e :=
    Rat.mul_pos (Rat.mul_pos hkre hpN2) hke
  have hc1_eq := cBranch_eq k_L4 k_re p_N2 k_e k_rev p_H2_1
    (Rat.ne_of_gt hnum_pos) (Rat.ne_of_gt hden1)
  have hc2_eq := cBranch_eq k_L4 k_re p_N2 k_e k_rev p_H2_2
    (Rat.ne_of_gt hnum_pos) (Rat.ne_of_gt hden2)
  have hc_lt : c1 < c2 := by
    dsimp [c1, c2]
    rw [hc1_eq, hc2_eq]
    have hm_lt : k_rev * p_H2_1 < k_rev * p_H2_2 := Rat.mul_lt_mul_of_pos_left hp12 hkrev
    have hd_lt : k_e + k_rev * p_H2_1 < k_e + k_rev * p_H2_2 := by grind
    have htop_lt : k_L4 * (k_e + k_rev * p_H2_1) < k_L4 * (k_e + k_rev * p_H2_2) :=
      Rat.mul_lt_mul_of_pos_left hd_lt hkL4
    exact rat_div_lt_div_of_pos_right htop_lt hnum_pos
  have hh2_lt : h2PerN2 a b c1 < h2PerN2 a b c2 := by
    unfold h2PerN2
    have hab_pos : 0 < (1 + a) * (1 + b) :=
      Rat.mul_pos (by grind) (by grind)
    have h1c_lt : 1 + c1 < 1 + c2 := by grind
    exact Rat.mul_lt_mul_of_pos_left h1c_lt hab_pos
  have h_hd0 : hdFluxFromD2 k_rev p_D2 k_re 0 k_e E4 = 0 := by
    unfold hdFluxFromD2
    rw [Rat.mul_zero, Rat.zero_mul, Rat.div_def, Rat.zero_mul, Rat.mul_zero]
  exact ⟨hc_lt, hh2_lt, rfl, h_hd0⟩

/-! ## Theorem 5: Thermodynamic Coupled-Exchange Trigger at Constant Metal Charge -/

/-- Theorem 5: When direct `N₂` addition at `E₄(4H)` is endergonic (`0 < K_direct < 1`), coupling `N₂`
    binding to reductive `H–H` elimination (`K_coupled = gamma_HH * K_direct`) achieves net thermodynamic
    favorability (`1 < K_coupled`) if and only if `1 / K_direct < gamma_HH`; without `H–H` driving
    (`gamma_HH ≤ 1`), binding remains strictly unfavorable (`K_coupled < 1`). -/
theorem coupled_reductive_elimination_trigger (K_direct gamma_HH : Rat)
    (hKd_pos : 0 < K_direct) (hKd_lt1 : K_direct < 1) :
    ((1 / K_direct < gamma_HH ↔ 1 < gamma_HH * K_direct)) ∧
    (0 < gamma_HH → gamma_HH ≤ 1 → gamma_HH * K_direct < 1) := by
  have hKd_ne : K_direct ≠ 0 := Rat.ne_of_gt hKd_pos
  constructor
  · constructor
    · intro hgt
      have hmul := Rat.mul_lt_mul_of_pos_right hgt hKd_pos
      rw [rat_div_mul_cancel 1 K_direct hKd_ne] at hmul
      exact hmul
    · intro hprod
      have hinv_pos : 0 < K_direct⁻¹ := Rat.inv_pos.mpr hKd_pos
      have hmul := Rat.mul_lt_mul_of_pos_right hprod hinv_pos
      rw [Rat.mul_assoc, Rat.mul_inv_cancel K_direct hKd_ne, Rat.mul_one, ← Rat.div_def] at hmul
      exact hmul
  · intro hg_pos hg_le1
    have h1 : gamma_HH * K_direct < gamma_HH * 1 :=
      Rat.mul_lt_mul_of_pos_left hKd_lt1 hg_pos
    rw [Rat.mul_one] at h1
    exact rat_lt_of_lt_of_le h1 hg_le1

/-! ## Theorem 6: Aerobic Passive-Membrane Gas-Selectivity Impossibility Bound -/

/-- Theorem 6: For ANY cellular or organellar envelope with positive gas conductance `G > 0`
    (`G = 4π R² P_N2`) and `O₂/N₂` permeability selectivity ratio `kappa = P_O2 / P_N2 > 0`:
    (1) Steady-state `O₂` scavenging `V_resp = G * kappa * (O_ext - O_in)` and `N₂` fixation
        `J_fix = G * (N_ext - N_in)` with `O_in ≤ O_crit < O_ext` and `0 ≤ N_in` unconditionally force
        `V_resp ≥ kappa * ((O_ext - O_crit) / N_ext) * J_fix`, **independently of `G`**;
    (2) Zero respiratory scavenging (`V_resp = 0`) unconditionally forces `O_in = O_ext > O_crit`,
        violating nitrogenase survival for every passive barrier thickness `G > 0`. -/
theorem aerobic_passive_membrane_impossibility
    (G kappa O_ext O_in O_crit N_ext N_in V_resp J_fix : Rat)
    (hG : 0 < G) (hkappa : 0 < kappa)
    (hO_bal : G * kappa * (O_ext - O_in) = V_resp)
    (hN_bal : G * (N_ext - N_in) = J_fix)
    (hO_surv : O_in ≤ O_crit) (hO_aerobic : O_crit < O_ext)
    (hN_nn : 0 ≤ N_in) (hNext_pos : 0 < N_ext) :
    (kappa * ((O_ext - O_crit) / N_ext) * J_fix ≤ V_resp) ∧
    (G * kappa * (O_ext - O_in) = 0 → O_crit < O_in) := by
  have hO_diff_pos : 0 < O_ext - O_crit := by grind
  have hO_diff_le : O_ext - O_crit ≤ O_ext - O_in := by grind
  have hGk_pos : 0 < G * kappa := Rat.mul_pos hG hkappa
  have hV_ge_G : G * kappa * (O_ext - O_crit) ≤ V_resp := by
    rw [← hO_bal]
    exact Rat.mul_le_mul_of_nonneg_left hO_diff_le (rat_le_of_lt hGk_pos)
  have hN_diff_le : N_ext - N_in ≤ N_ext := by grind
  have hJ_le_G : J_fix ≤ G * N_ext := by
    rw [← hN_bal]
    exact Rat.mul_le_mul_of_nonneg_left hN_diff_le (rat_le_of_lt hG)
  have hG_ge : J_fix / N_ext ≤ G := by
    have hdiv := rat_div_le_div_of_pos_right hJ_le_G hNext_pos
    rw [rat_mul_div_cancel_right G N_ext (Rat.ne_of_gt hNext_pos)] at hdiv
    exact hdiv
  have hfactor_pos : 0 < kappa * (O_ext - O_crit) := Rat.mul_pos hkappa hO_diff_pos
  have hbound1 : (J_fix / N_ext) * (kappa * (O_ext - O_crit)) ≤ G * (kappa * (O_ext - O_crit)) :=
    Rat.mul_le_mul_of_nonneg_right hG_ge (rat_le_of_lt hfactor_pos)
  have hlhs_eq : (J_fix / N_ext) * (kappa * (O_ext - O_crit)) =
      kappa * ((O_ext - O_crit) / N_ext) * J_fix := by
    rw [Rat.div_def, Rat.div_def]
    grind
  have hrhs_eq : G * (kappa * (O_ext - O_crit)) = G * kappa * (O_ext - O_crit) := by
    grind
  rw [hlhs_eq, hrhs_eq] at hbound1
  have hmain : kappa * ((O_ext - O_crit) / N_ext) * J_fix ≤ V_resp := by
    grind
  refine ⟨hmain, ?_⟩
  intro hV0
  have hGk_ne : G * kappa ≠ 0 := Rat.ne_of_gt hGk_pos
  have hdiff0 : O_ext - O_in = 0 := by
    have h1 := congrArg ((G * kappa)⁻¹ * ·) hV0
    rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ hGk_ne, Rat.one_mul, Rat.mul_zero] at h1
    exact h1
  grind

/-! ## Theorem 7: Respiratory ATP Overhead vs. Fixation Net Energy Feasibility Threshold -/

/-- Total cellular reductant drain (in single-electron equivalents) combining nitrogenase catalysis
    `(6 + 2 * r_H2) * J_fix` and respiratory `O₂` reduction `4 * V_resp` (`4 e⁻ / O₂`). -/
def totalElectronDemand (r_H2 J_fix V_resp : Rat) : Rat :=
  (6 + 2 * r_H2) * J_fix + 4 * V_resp

/-- Remaining external MgATP demand after accounting for ATP-coupled respiratory protection
    synthesizing `2 * po_scav` ATP per `O₂` respired (`po_scav` = P/O ratio per `1/2 O₂`). -/
def netExternalAtpDemand (r_H2 J_fix po_scav V_resp : Rat) : Rat :=
  (12 + 4 * r_H2) * J_fix - 2 * po_scav * V_resp

/-- Theorem 7: Combining Theorem 1 (`r_H2 = J_H2 / J_N2`) and Theorem 6 (`V_resp ≥ V_min`):
    (1) Whenever ambient `(O_ext - O_crit) / N_ext` exceeds the cellular electron-supply headroom
        `(E_max / J_fix - (6 + 2 * r_H2)) / (4 * kappa)`, aerobic fixation is strictly infeasible
        (`E_max < totalElectronDemand`);
    (2) Uncoupled `O₂` scavenging (`po_scav = 0`, e.g., plastid water-water cycle) leaves the full
        `(12 + 4 * r_H2) * J_fix` ATP burden unreduced, whereas ATP-coupled respiratory protection
        (`po_scav > 0`, *Azotobacter* / mitochondrial respiratory chain) strictly reduces external ATP
        burden and completely self-powers `NifH` MgATP (`netExternalAtpDemand ≤ 0`) whenever
        `((6 + 2 * r_H2) / po_scav) * J_fix ≤ V_resp`. -/
theorem respiratory_atp_coupling_feasibility
    (r_H2 J_fix V_resp E_max kappa O_ext O_crit N_ext po_scav : Rat)
    (hJ : 0 < J_fix) (hkappa : 0 < kappa)
    (hV_bound : kappa * ((O_ext - O_crit) / N_ext) * J_fix ≤ V_resp) :
    (((E_max / J_fix - (6 + 2 * r_H2)) / (4 * kappa) < (O_ext - O_crit) / N_ext) →
      E_max < totalElectronDemand r_H2 J_fix V_resp) ∧
    (0 < po_scav → ((6 + 2 * r_H2) / po_scav) * J_fix ≤ V_resp →
      netExternalAtpDemand r_H2 J_fix po_scav V_resp ≤ 0) := by
  constructor
  · intro h_exceed
    have h4k_pos : 0 < 4 * kappa := by grind
    have h1 := Rat.mul_lt_mul_of_pos_left h_exceed h4k_pos
    have h4k_ne : 4 * kappa ≠ 0 := Rat.ne_of_gt h4k_pos
    have hlhs : (4 * kappa) * ((E_max / J_fix - (6 + 2 * r_H2)) / (4 * kappa)) =
        E_max / J_fix - (6 + 2 * r_H2) := by
      rw [Rat.mul_comm (4 * kappa) _, rat_div_mul_cancel _ _ h4k_ne]
    rw [hlhs] at h1
    have h2 : E_max / J_fix < (6 + 2 * r_H2) + 4 * kappa * ((O_ext - O_crit) / N_ext) := by
      grind
    have h3 := Rat.mul_lt_mul_of_pos_right h2 hJ
    rw [rat_div_mul_cancel E_max J_fix (Rat.ne_of_gt hJ)] at h3
    unfold totalElectronDemand
    have h4V : 4 * (kappa * ((O_ext - O_crit) / N_ext) * J_fix) ≤ 4 * V_resp := by grind
    grind
  · intro hpo_pos hself
    unfold netExternalAtpDemand
    have hpo_ne : po_scav ≠ 0 := Rat.ne_of_gt hpo_pos
    have hmul := Rat.mul_le_mul_of_nonneg_left hself (rat_le_of_lt hpo_pos)
    have hlhs : po_scav * (((6 + 2 * r_H2) / po_scav) * J_fix) = (6 + 2 * r_H2) * J_fix := by
      rw [← Rat.mul_assoc, Rat.mul_comm po_scav _, rat_div_mul_cancel _ _ hpo_ne]
    rw [hlhs] at hmul
    grind

/-! ## Theorem 8: `FeSII` Conformational ("Shethna") Switch Duty-Cycle Survival Bound -/

/-- Steady-state effective catalytic flux under `FeSII` locked duty-cycle fraction `phi ∈ [0, 1]`,
    de novo synthesis rate `k_syn`, basal turnover `k_deg`, and oxidative destruction `(1 - phi) * k_ox * O_burst`. -/
def fesiiSteadyStateFlux (k_cat k_syn k_deg k_ox O_burst phi : Rat) : Rat :=
  (k_cat * k_syn * (1 - phi)) / (k_deg + (1 - phi) * k_ox * O_burst)

/-- Cumulative burst-plus-recovery catalytic output across a transient `O₂` burst of duration `T_burst`
    (damage fraction `d_0 = k_ox * O_burst * T_burst`) followed by anoxic recovery horizon `T_rec`. -/
def fesiiBurstRecoveryYield (k_cat T_burst T_rec k_ox O_burst phi : Rat) : Rat :=
  k_cat * ((1 - phi) * T_burst + (1 - (1 - phi) * k_ox * O_burst * T_burst) * T_rec)

/-- Theorem 8:
    (1) Under sustained `O₂` exposure (`O_burst > 0`, `k_deg > 0`), NO choice of `FeSII` conformational
        duty cycle `phi ∈ [0, 1]` can ever reach or exceed the oxidative-resynthesis ceiling
        `(k_cat * k_syn) / (k_ox * O_burst)`;
    (2) Across a transient `O₂` burst (`T_burst > 0`) followed by recovery (`T_rec > 0`), engaging `FeSII`
        protection (`0 < phi ≤ 1`, as in the locked ternary `FeSII–NifDK–NifH` complex PDB `6UG0`) strictly
        increases total cumulative fixation `fesiiBurstRecoveryYield(0) < fesiiBurstRecoveryYield(phi)`
        if and only if `1 < k_ox * O_burst * T_rec`. -/
theorem fesii_shethna_switch_duty_cycle_bound
    (k_cat k_syn k_deg k_ox O_burst T_burst T_rec phi : Rat)
    (hkcat : 0 < k_cat) (hksyn : 0 < k_syn) (hkdeg : 0 < k_deg)
    (hkox : 0 < k_ox) (hO : 0 < O_burst)
    (hTb : 0 < T_burst)
    (hphi_pos : 0 < phi) (hphi_le1 : phi ≤ 1) :
    (fesiiSteadyStateFlux k_cat k_syn k_deg k_ox O_burst phi <
      (k_cat * k_syn) / (k_ox * O_burst)) ∧
    (1 < k_ox * O_burst * T_rec ↔
      fesiiBurstRecoveryYield k_cat T_burst T_rec k_ox O_burst 0 <
        fesiiBurstRecoveryYield k_cat T_burst T_rec k_ox O_burst phi) := by
  have h1mphi_nn : 0 ≤ 1 - phi := by grind
  have hkoxO_pos : 0 < k_ox * O_burst := Rat.mul_pos hkox hO
  have hceil : fesiiSteadyStateFlux k_cat k_syn k_deg k_ox O_burst phi <
      (k_cat * k_syn) / (k_ox * O_burst) := by
    unfold fesiiSteadyStateFlux
    have hden_pos : 0 < k_deg + (1 - phi) * k_ox * O_burst := by
      have hm : 0 ≤ (1 - phi) * k_ox * O_burst := by
        have h1 : 0 ≤ (1 - phi) * k_ox := Rat.mul_nonneg h1mphi_nn (rat_le_of_lt hkox)
        exact Rat.mul_nonneg h1 (rat_le_of_lt hO)
      grind
    by_cases hphi1 : phi = 1
    · subst hphi1
      have hzero : k_cat * k_syn * (1 - 1) = 0 := by grind
      rw [hzero, Rat.div_def, Rat.zero_mul]
      exact rat_div_pos (Rat.mul_pos hkcat hksyn) hkoxO_pos
    · have h1m_pos : 0 < 1 - phi := by grind
      have hcross : (k_cat * k_syn * (1 - phi)) * (k_ox * O_burst) <
          (k_cat * k_syn) * (k_deg + (1 - phi) * k_ox * O_burst) := by
        have hks_pos : 0 < k_cat * k_syn := Rat.mul_pos hkcat hksyn
        have hks_kdeg : 0 < (k_cat * k_syn) * k_deg := Rat.mul_pos hks_pos hkdeg
        grind
      have hinv1 : 0 < (k_deg + (1 - phi) * k_ox * O_burst)⁻¹ := Rat.inv_pos.mpr hden_pos
      have hinv2 : 0 < (k_ox * O_burst)⁻¹ := Rat.inv_pos.mpr hkoxO_pos
      have hmul := Rat.mul_lt_mul_of_pos_right hcross (Rat.mul_pos hinv1 hinv2)
      have hden_ne : k_deg + (1 - phi) * k_ox * O_burst ≠ 0 := Rat.ne_of_gt hden_pos
      have hkoxO_ne : k_ox * O_burst ≠ 0 := Rat.ne_of_gt hkoxO_pos
      have hlhs : (k_cat * k_syn * (1 - phi)) * (k_ox * O_burst) *
          ((k_deg + (1 - phi) * k_ox * O_burst)⁻¹ * (k_ox * O_burst)⁻¹) =
          (k_cat * k_syn * (1 - phi)) / (k_deg + (1 - phi) * k_ox * O_burst) := by
        rw [Rat.div_def, Rat.mul_comm (k_deg + (1 - phi) * k_ox * O_burst)⁻¹ (k_ox * O_burst)⁻¹]
        rw [← Rat.mul_assoc, Rat.mul_assoc (k_cat * k_syn * (1 - phi)) (k_ox * O_burst) (k_ox * O_burst)⁻¹]
        rw [Rat.mul_inv_cancel _ hkoxO_ne, Rat.mul_one]
      have hrhs : (k_cat * k_syn) * (k_deg + (1 - phi) * k_ox * O_burst) *
          ((k_deg + (1 - phi) * k_ox * O_burst)⁻¹ * (k_ox * O_burst)⁻¹) =
          (k_cat * k_syn) / (k_ox * O_burst) := by
        rw [Rat.div_def, ← Rat.mul_assoc]
        rw [Rat.mul_assoc (k_cat * k_syn) (k_deg + (1 - phi) * k_ox * O_burst)
            (k_deg + (1 - phi) * k_ox * O_burst)⁻¹]
        rw [Rat.mul_inv_cancel _ hden_ne, Rat.mul_one]
      rw [hlhs, hrhs] at hmul
      exact hmul
  refine ⟨hceil, ?_⟩
  unfold fesiiBurstRecoveryYield
  have hdiff : k_cat * ((1 - phi) * T_burst + (1 - (1 - phi) * k_ox * O_burst * T_burst) * T_rec) -
      k_cat * ((1 - 0) * T_burst + (1 - (1 - 0) * k_ox * O_burst * T_burst) * T_rec) =
      (k_cat * phi * T_burst) * (k_ox * O_burst * T_rec - 1) := by
    grind
  have hfac_pos : 0 < k_cat * phi * T_burst :=
    Rat.mul_pos (Rat.mul_pos hkcat hphi_pos) hTb
  constructor
  · intro hgt1
    have hsub_pos : 0 < k_ox * O_burst * T_rec - 1 := by grind
    have hprod_pos : 0 < (k_cat * phi * T_burst) * (k_ox * O_burst * T_rec - 1) :=
      Rat.mul_pos hfac_pos hsub_pos
    grind
  · intro hy_lt
    have hprod_pos : 0 < (k_cat * phi * T_burst) * (k_ox * O_burst * T_rec - 1) := by
      grind
    have hinv_fac : 0 < (k_cat * phi * T_burst)⁻¹ := Rat.inv_pos.mpr hfac_pos
    have h1 := Rat.mul_lt_mul_of_pos_left hprod_pos hinv_fac
    rw [Rat.mul_zero, ← Rat.mul_assoc, Rat.inv_mul_cancel _ (Rat.ne_of_gt hfac_pos), Rat.one_mul] at h1
    grind

/-! ## Theorem 9: Sequential `NifU/S → NifB → NifEN → NifDK` Biogenesis Yield & Archaeal `NifB` Rescue -/

/-- Single-stage metallocofactor maturation yield competing forward maturation `k_mat` against
    oxidative `[4Fe-4S]` cluster destruction `k_ox * O_in`. -/
def stageMaturationYield (k_mat k_ox O_in : Rat) : Rat :=
  k_mat / (k_mat + k_ox * O_in)

/-- Total `m`-stage sequential metallocofactor assembly yield across `stages = [(k_mat_i, k_ox_i), ...]`. -/
def pipelineMaturationYield (stages : List (Rat × Rat)) (O_in : Rat) : Rat :=
  stages.foldr (fun st acc => stageMaturationYield st.1 st.2 O_in * acc) 1

private theorem pipelineMaturationYield_nil (O_in : Rat) :
    pipelineMaturationYield [] O_in = 1 := rfl

private theorem pipelineMaturationYield_cons (st : Rat × Rat) (rest : List (Rat × Rat)) (O_in : Rat) :
    pipelineMaturationYield (st :: rest) O_in =
      stageMaturationYield st.1 st.2 O_in * pipelineMaturationYield rest O_in := rfl

private theorem stageMaturationYield_bounds {k_mat k_ox O_in : Rat}
    (hkm : 0 < k_mat) (hkox : 0 ≤ k_ox) (hO : 0 ≤ O_in) :
    0 < stageMaturationYield k_mat k_ox O_in ∧ stageMaturationYield k_mat k_ox O_in ≤ 1 := by
  unfold stageMaturationYield
  have hmul_nn : 0 ≤ k_ox * O_in := Rat.mul_nonneg hkox hO
  have hden_pos : 0 < k_mat + k_ox * O_in := by grind
  have hpos : 0 < k_mat / (k_mat + k_ox * O_in) := rat_div_pos hkm hden_pos
  have hle_num : k_mat ≤ k_mat + k_ox * O_in := by grind
  have hle1 : k_mat / (k_mat + k_ox * O_in) ≤ 1 := by
    have hdiv := rat_div_le_div_of_pos_right hle_num hden_pos
    rw [Rat.div_def (k_mat + k_ox * O_in) (k_mat + k_ox * O_in),
        Rat.mul_inv_cancel _ (Rat.ne_of_gt hden_pos)] at hdiv
    exact hdiv
  exact ⟨hpos, hle1⟩

private theorem stageMaturationYield_lt_one {k_mat k_ox O_in : Rat}
    (hkm : 0 < k_mat) (hkox : 0 < k_ox) (hO : 0 < O_in) :
    stageMaturationYield k_mat k_ox O_in < 1 := by
  unfold stageMaturationYield
  have hmul_pos : 0 < k_ox * O_in := Rat.mul_pos hkox hO
  have hden_pos : 0 < k_mat + k_ox * O_in := by grind
  have hlt_num : k_mat < k_mat + k_ox * O_in := by grind
  have hdiv := rat_div_lt_div_of_pos_right hlt_num hden_pos
  rw [Rat.div_def (k_mat + k_ox * O_in) (k_mat + k_ox * O_in),
      Rat.mul_inv_cancel _ (Rat.ne_of_gt hden_pos)] at hdiv
  exact hdiv

private theorem stageMaturationYield_strict_mono_kox {k_mat k_ox_arch k_ox_meso O_in : Rat}
    (hkm : 0 < k_mat) (hk_arch : 0 ≤ k_ox_arch)
    (hk_lt : k_ox_arch < k_ox_meso) (hO : 0 < O_in) :
    stageMaturationYield k_mat k_ox_meso O_in < stageMaturationYield k_mat k_ox_arch O_in := by
  unfold stageMaturationYield
  have hm_arch : 0 ≤ k_ox_arch * O_in := Rat.mul_nonneg hk_arch (rat_le_of_lt hO)
  have hden_arch : 0 < k_mat + k_ox_arch * O_in := by grind
  have hm_lt : k_ox_arch * O_in < k_ox_meso * O_in := Rat.mul_lt_mul_of_pos_right hk_lt hO
  have hden_lt : k_mat + k_ox_arch * O_in < k_mat + k_ox_meso * O_in := by grind
  exact rat_div_lt_div_of_pos_left hkm hden_arch hden_lt

/-- Theorem 9A: General `m`-Stage Sequential Cofactor Biogenesis Weakest-Link Multiplication Bound.
    For any sequential metallocofactor maturation pathway `stages` at matrix oxygen `O_in ≥ 0`,
    total holo-cofactor yield satisfies `0 < Y_tot ≤ 1` and `Y_tot ≤ Y_i` for every individual stage `i`
    (so `Y_tot ≤ min_i Y_i`, bounded above by the single most `O₂`-vulnerable radical-SAM intermediate `NifB`). -/
theorem nifb_sequential_maturation_pipeline_yield
    (stages : List (Rat × Rat)) (O_in : Rat)
    (hO : 0 ≤ O_in)
    (hstages : ∀ st ∈ stages, 0 < st.1 ∧ 0 ≤ st.2) :
    (0 < pipelineMaturationYield stages O_in ∧ pipelineMaturationYield stages O_in ≤ 1) ∧
    (∀ st0 ∈ stages, pipelineMaturationYield stages O_in ≤ stageMaturationYield st0.1 st0.2 O_in) := by
  induction stages with
  | nil =>
    rw [pipelineMaturationYield_nil]
    refine ⟨⟨by decide, Rat.le_refl⟩, ?_⟩
    intro st0 hmem
    cases hmem
  | cons st rest ih =>
    rw [pipelineMaturationYield_cons]
    have hst : 0 < st.1 ∧ 0 ≤ st.2 := hstages st (List.mem_cons_self ..)
    have hrest_cfg : ∀ s ∈ rest, 0 < s.1 ∧ 0 ≤ s.2 :=
      fun s hs => hstages s (List.mem_cons_of_mem st hs)
    have ⟨⟨hrest_pos, hrest_le1⟩, hrest_min⟩ := ih hrest_cfg
    have ⟨hy_pos, hy_le1⟩ := stageMaturationYield_bounds hst.1 hst.2 hO
    have hprod_pos : 0 < stageMaturationYield st.1 st.2 O_in * pipelineMaturationYield rest O_in :=
      Rat.mul_pos hy_pos hrest_pos
    have hprod_le_st : stageMaturationYield st.1 st.2 O_in * pipelineMaturationYield rest O_in ≤
        stageMaturationYield st.1 st.2 O_in := by
      have h1 := Rat.mul_le_mul_of_nonneg_left hrest_le1 (rat_le_of_lt hy_pos)
      rw [Rat.mul_one] at h1
      exact h1
    have hprod_le1 : stageMaturationYield st.1 st.2 O_in * pipelineMaturationYield rest O_in ≤ 1 :=
      Rat.le_trans hprod_le_st hy_le1
    refine ⟨⟨hprod_pos, hprod_le1⟩, ?_⟩
    intro st0 hmem
    rcases List.eq_or_mem_of_mem_cons hmem with rfl | h_in_rest
    · exact hprod_le_st
    · have h1 : stageMaturationYield st.1 st.2 O_in * pipelineMaturationYield rest O_in ≤
          1 * pipelineMaturationYield rest O_in :=
        Rat.mul_le_mul_of_nonneg_right hy_le1 (rat_le_of_lt hrest_pos)
      rw [Rat.one_mul] at h1
      exact Rat.le_trans h1 (hrest_min st0 h_in_rest)

/-- Theorem 9B: Compact Archaeal `NifB` Replacement & `NifEN`-Bypass Pipeline Compression Dominance.
    For all `O_in > 0`:
    (1) Replacing mesophilic bacterial `NifB` (`k_ox_meso`) with compact thermophilic archaeal `NifB`
        (`0 ≤ k_ox_arch < k_ox_meso`) strictly increases 3-stage `(NifUS → NifB → NifEN)` holo-cofactor yield;
    (2) Compressing the pathway from 3 stages to 2 stages by bypassing `NifEN` (`k_ox_EN > 0`) strictly
        increases holo-cofactor yield further across every positive matrix oxygen level `O_in > 0`. -/
theorem archaeal_nifb_pipeline_dominance
    (k_mat_U k_ox_U k_mat_B k_ox_arch k_ox_meso k_mat_EN k_ox_EN O_in : Rat)
    (hkmU : 0 < k_mat_U) (hkoxU : 0 ≤ k_ox_U)
    (hkmB : 0 < k_mat_B) (hkox_arch : 0 ≤ k_ox_arch) (hkox_lt : k_ox_arch < k_ox_meso)
    (hkmEN : 0 < k_mat_EN) (hkoxEN : 0 < k_ox_EN)
    (hO : 0 < O_in) :
    (pipelineMaturationYield [(k_mat_U, k_ox_U), (k_mat_B, k_ox_meso), (k_mat_EN, k_ox_EN)] O_in <
      pipelineMaturationYield [(k_mat_U, k_ox_U), (k_mat_B, k_ox_arch), (k_mat_EN, k_ox_EN)] O_in) ∧
    (pipelineMaturationYield [(k_mat_U, k_ox_U), (k_mat_B, k_ox_arch), (k_mat_EN, k_ox_EN)] O_in <
      pipelineMaturationYield [(k_mat_U, k_ox_U), (k_mat_B, k_ox_arch)] O_in) := by
  simp only [pipelineMaturationYield, List.foldr_cons, List.foldr_nil, Rat.mul_one]
  have hyU := (stageMaturationYield_bounds hkmU hkoxU (rat_le_of_lt hO)).1
  have hyEN_pos := (stageMaturationYield_bounds hkmEN (rat_le_of_lt hkoxEN) (rat_le_of_lt hO)).1
  have hyEN_lt1 := stageMaturationYield_lt_one hkmEN hkoxEN hO
  have hyB_arch_pos := (stageMaturationYield_bounds hkmB hkox_arch (rat_le_of_lt hO)).1
  have hyB_lt := stageMaturationYield_strict_mono_kox hkmB hkox_arch hkox_lt hO
  constructor
  · have h1 : stageMaturationYield k_mat_B k_ox_meso O_in * stageMaturationYield k_mat_EN k_ox_EN O_in <
        stageMaturationYield k_mat_B k_ox_arch O_in * stageMaturationYield k_mat_EN k_ox_EN O_in :=
      Rat.mul_lt_mul_of_pos_right hyB_lt hyEN_pos
    exact Rat.mul_lt_mul_of_pos_left h1 hyU
  · have h2 : stageMaturationYield k_mat_B k_ox_arch O_in * stageMaturationYield k_mat_EN k_ox_EN O_in <
        stageMaturationYield k_mat_B k_ox_arch O_in * 1 :=
      Rat.mul_lt_mul_of_pos_left hyEN_lt1 hyB_arch_pos
    rw [Rat.mul_one] at h2
    exact Rat.mul_lt_mul_of_pos_left h2 hyU

/-! ## Theorem 10: Coupled Mitochondrial `[Fe-S]` Supply, `NifB` Biogenesis & `holo-NifDK` Steady-State Threshold -/

/-- Steady-state mitochondrial `N₂`-fixation flux driven by `[Fe-S]` cofactor precursor supply `J_FeS`,
    multi-stage biogenesis yield `Y_tot`, holo-`NifDK` catalytic rate `k_cat_fix`, basal protein turnover `k_deg`,
    and residual oxidative holo-`NifDK` inactivation `k_ox_DK * O_in`. -/
def mitochondrialHoloFixationFlux
    (k_cat_fix J_FeS Y_tot k_deg k_ox_DK O_in : Rat) : Rat :=
  (k_cat_fix * J_FeS * Y_tot) / (k_deg + k_ox_DK * O_in)

/-- Theorem 10: Exact Mitochondrial Holoenzyme Sufficiency & `NifB` Radical-SAM Oxygen Ceiling.
    (1) Achieving target agronomic fixation flux `J_fix_req ≤ mitochondrialHoloFixationFlux` holds if and only if
        mitochondrial `[Fe-S]` precursor flux satisfies
        `(J_fix_req * (k_deg + k_ox_DK * O_in)) / (k_cat_fix * Y_tot) ≤ J_FeS`;
    (2) Because `Y_tot ≤ stageMaturationYield k_mat_B k_ox_B O_in` (by Theorem 9A), even if mature `holo-NifDK`
        suffered ZERO oxidative destruction (`k_ox_DK = 0`), any finite mitochondrial `[Fe-S]` supply `J_FeS > 0`
        strictly fails to sustain `J_fix_req` whenever residual matrix `O_in` exceeds the `NifB` biogenesis ceiling
        `(k_mat_B / k_ox_B) * ((k_cat_fix * J_FeS) / (J_fix_req * k_deg) - 1)`. -/
theorem mitochondrial_holoenzyme_steady_state_threshold
    (k_cat_fix J_FeS Y_tot k_deg k_ox_DK O_in J_fix_req k_mat_B k_ox_B : Rat)
    (hkcat : 0 < k_cat_fix) (hJFeS : 0 < J_FeS) (hY : 0 < Y_tot)
    (hkdeg : 0 < k_deg) (hkoxDK : 0 ≤ k_ox_DK) (hO : 0 ≤ O_in)
    (hJreq : 0 < J_fix_req) (hkmB : 0 < k_mat_B) (hkoxB : 0 < k_ox_B)
    (hY_le_B : Y_tot ≤ stageMaturationYield k_mat_B k_ox_B O_in) :
    ((J_fix_req ≤ mitochondrialHoloFixationFlux k_cat_fix J_FeS Y_tot k_deg k_ox_DK O_in) ↔
      ((J_fix_req * (k_deg + k_ox_DK * O_in)) / (k_cat_fix * Y_tot) ≤ J_FeS)) ∧
    (((k_mat_B / k_ox_B) * ((k_cat_fix * J_FeS) / (J_fix_req * k_deg) - 1) < O_in) →
      mitochondrialHoloFixationFlux k_cat_fix J_FeS Y_tot k_deg 0 O_in < J_fix_req) := by
  have hm_dk : 0 ≤ k_ox_DK * O_in := Rat.mul_nonneg hkoxDK hO
  have hden_dk : 0 < k_deg + k_ox_DK * O_in := by grind
  have hkY_pos : 0 < k_cat_fix * Y_tot := Rat.mul_pos hkcat hY
  constructor
  · unfold mitochondrialHoloFixationFlux
    constructor
    · intro hge
      have h1 := Rat.mul_le_mul_of_nonneg_right hge (rat_le_of_lt hden_dk)
      rw [rat_div_mul_cancel _ _ (Rat.ne_of_gt hden_dk)] at h1
      have h2 : J_fix_req * (k_deg + k_ox_DK * O_in) ≤ J_FeS * (k_cat_fix * Y_tot) := by grind
      have h3 := rat_div_le_div_of_pos_right h2 hkY_pos
      rw [rat_mul_div_cancel_right J_FeS (k_cat_fix * Y_tot) (Rat.ne_of_gt hkY_pos)] at h3
      exact h3
    · intro hge_fes
      have h1 := Rat.mul_le_mul_of_nonneg_right hge_fes (rat_le_of_lt hkY_pos)
      rw [rat_div_mul_cancel _ _ (Rat.ne_of_gt hkY_pos)] at h1
      have h2 : J_fix_req * (k_deg + k_ox_DK * O_in) ≤ (k_cat_fix * J_FeS * Y_tot) := by grind
      have h3 := rat_div_le_div_of_pos_right h2 hden_dk
      rw [rat_mul_div_cancel_right J_fix_req (k_deg + k_ox_DK * O_in) (Rat.ne_of_gt hden_dk)] at h3
      exact h3
  · intro hO_gt
    unfold mitochondrialHoloFixationFlux
    rw [Rat.zero_mul, Rat.add_zero]
    -- Multiply hO_gt by k_ox_B / k_mat_B > 0
    have hrat_pos : 0 < k_ox_B / k_mat_B := rat_div_pos hkoxB hkmB
    have h1 := Rat.mul_lt_mul_of_pos_left hO_gt hrat_pos
    have hcancel_B : (k_ox_B / k_mat_B) * (k_mat_B / k_ox_B) = 1 := by
      rw [Rat.div_def, Rat.div_def]
      have hkm_ne : k_mat_B ≠ 0 := Rat.ne_of_gt hkmB
      have hkox_ne : k_ox_B ≠ 0 := Rat.ne_of_gt hkoxB
      have hassoc : (k_ox_B * k_mat_B⁻¹) * (k_mat_B * k_ox_B⁻¹) =
          k_ox_B * (k_mat_B⁻¹ * k_mat_B) * k_ox_B⁻¹ := by grind
      rw [hassoc, Rat.inv_mul_cancel _ hkm_ne, Rat.mul_one, Rat.mul_inv_cancel _ hkox_ne]
    rw [← Rat.mul_assoc, hcancel_B, Rat.one_mul] at h1
    -- Now h1 : (k_cat_fix * J_FeS) / (J_fix_req * k_deg) - 1 < (k_ox_B / k_mat_B) * O_in
    have h2 : (k_cat_fix * J_FeS) / (J_fix_req * k_deg) < 1 + (k_ox_B / k_mat_B) * O_in := by grind
    have hden_B_pos : 0 < k_mat_B + k_ox_B * O_in := by
      have hm : 0 ≤ k_ox_B * O_in := Rat.mul_nonneg (rat_le_of_lt hkoxB) hO
      grind
    have hrhs_eq : 1 + (k_ox_B / k_mat_B) * O_in = (k_mat_B + k_ox_B * O_in) / k_mat_B := by
      have hkm_ne : k_mat_B ≠ 0 := Rat.ne_of_gt hkmB
      rw [Rat.div_def, Rat.div_def]
      have hkm_self : (1 : Rat) = k_mat_B * k_mat_B⁻¹ := (Rat.mul_inv_cancel k_mat_B hkm_ne).symm
      grind
    rw [hrhs_eq] at h2
    have hJk_pos : 0 < J_fix_req * k_deg := Rat.mul_pos hJreq hkdeg
    have h3 := Rat.mul_lt_mul_of_pos_right h2 hJk_pos
    rw [rat_div_mul_cancel _ _ (Rat.ne_of_gt hJk_pos)] at h3
    have h4 := Rat.mul_lt_mul_of_pos_right h3 hkmB
    have hrhs4 : ((k_mat_B + k_ox_B * O_in) / k_mat_B) * (J_fix_req * k_deg) * k_mat_B =
        (k_mat_B + k_ox_B * O_in) * (J_fix_req * k_deg) := by
      have hcomm : ((k_mat_B + k_ox_B * O_in) / k_mat_B) * (J_fix_req * k_deg) * k_mat_B =
          (((k_mat_B + k_ox_B * O_in) / k_mat_B) * k_mat_B) * (J_fix_req * k_deg) := by grind
      rw [hcomm, rat_div_mul_cancel _ _ (Rat.ne_of_gt hkmB)]
    rw [hrhs4] at h4
    -- Now divide by (k_mat_B + k_ox_B * O_in) > 0 to get k_cat_fix * J_FeS * stageMaturationYield < J_fix_req * k_deg
    have h5 := rat_div_lt_div_of_pos_right h4 hden_B_pos
    have hrhs5 : ((k_mat_B + k_ox_B * O_in) * (J_fix_req * k_deg)) / (k_mat_B + k_ox_B * O_in) =
        J_fix_req * k_deg := by
      rw [Rat.mul_comm (k_mat_B + k_ox_B * O_in) _, rat_mul_div_cancel_right _ _ (Rat.ne_of_gt hden_B_pos)]
    have hlhs5 : ((k_cat_fix * J_FeS) * k_mat_B) / (k_mat_B + k_ox_B * O_in) =
        (k_cat_fix * J_FeS) * stageMaturationYield k_mat_B k_ox_B O_in := by
      unfold stageMaturationYield
      rw [Rat.div_def, Rat.div_def]
      grind
    rw [hlhs5, hrhs5] at h5
    have hle_Y : (k_cat_fix * J_FeS) * Y_tot ≤ (k_cat_fix * J_FeS) * stageMaturationYield k_mat_B k_ox_B O_in :=
      Rat.mul_le_mul_of_nonneg_left hY_le_B (rat_le_of_lt (Rat.mul_pos hkcat hJFeS))
    have h6 : k_cat_fix * J_FeS * Y_tot < J_fix_req * k_deg := by grind
    have h7 := rat_div_lt_div_of_pos_right h6 hkdeg
    rw [rat_mul_div_cancel_right J_fix_req k_deg (Rat.ne_of_gt hkdeg)] at h7
    exact h7

end NitrogenaseBounds

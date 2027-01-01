/-!
# Allosteric Networks vs. Folding-Destabilization Epistasis:
# Formal Biophysical Identifiability, MWC Sign-Inversion & Rescue Theorems

Pure Lean 4.36.0 formalization over exact rational numbers (`Rat`, dense in `ℝ`),
using zero external library imports and complete constructive/core proofs throughout.

Author: Pomirleanu Vlad-Andrei
-/

namespace AllosteryEpistasisIdentifiability

/-! ## Core Thermodynamic & Conformational Definitions -/

/-- Two-state Boltzmann folded occupancy (`x = exp(dG_fold / RT) > 0`). -/
def pFold (x : Rat) : Rat :=
  1 / (1 + x)

/-- Three-state Boltzmann ligand-bound occupancy across unfolded, folded-apo, and folded-holo states. -/
def pBound3 (L Kd x : Rat) : Rat :=
  1 / (1 + (Kd / L) * (1 + x))

/-- Apparent dissociation constant of the 3-state folding-binding equilibrium. -/
def KdAppFold (Kd x : Rat) : Rat :=
  Kd * (1 + x)

/-- Apparent double-mutant cycle coupling ratio under two independent folding perturbations `a, b`. -/
def OmegaFold (x a b : Rat) : Rat :=
  ((1 + a * b * x) * (1 + x)) / ((1 + a * x) * (1 + b * x))

/-- Apparent cross-cycle coupling ratio pairing intrinsic binding factor `beta` with folding factor `alpha`. -/
def OmegaCross (Kd x beta alpha : Rat) : Rat :=
  (KdAppFold (beta * Kd) (alpha * x) * KdAppFold Kd x) /
    (KdAppFold (beta * Kd) x * KdAppFold Kd (alpha * x))

/-- Four-state Monod-Wyman-Changeux (MWC) apparent dissociation constant (`0 < c < 1`, `L = [T]_0 / [R]_0 > 0`). -/
def KdAppMWC (Kr c L : Rat) : Rat :=
  Kr * (1 + L) / (1 + c * L)

/-- Apparent double-mutant cycle coupling ratio for an MWC conformational switch under independent shifts `a, b` on `L`. -/
def OmegaMWC (c L a b : Rat) : Rat :=
  ((1 + a * b * L) * (1 + L) * (1 + c * a * L) * (1 + c * b * L)) /
    ((1 + a * L) * (1 + b * L) * (1 + c * a * b * L) * (1 + c * L))

/-- Multi-subunit MWC effective dissociation-constant fold-change (`s = c^(n/2)`, `0 < s < 1`). -/
def mwcFoldChange (L s : Rat) : Rat :=
  (1 + L) / (1 + L * (s * s))

/-- Multi-subunit MWC active-state conformational switching amplitude between holo and apo limits. -/
def mwcSwitchAmp (L s : Rat) : Rat :=
  (1 / (1 + L * (s * s))) - (1 / (1 + L))

/-- Explicit rational decoder recovering unfolded/folded ratio `x` from folded abundance `pF`. -/
def decodeX (pF : Rat) : Rat :=
  (1 - pF) / pF

/-- Explicit rational decoder recovering intrinsic `Kd` from paired abundance `pF` and binding `pB` at ligand `L`. -/
def decodeKd (L pF pB : Rat) : Rat :=
  L * pF * (1 - pB) / pB

/-- Transmitted allosteric coupling energy across a 2-element series spring chain `(k_local, k_switch)` under displacement `d`. -/
def E_trans (k_local k_switch d : Rat) : Rat :=
  ((k_local * k_switch) / (k_local + k_switch)) * (d * d)

/-- Local thermal/crystallographic compliance variance scaling `1 / k_local`. -/
def localCompliance (k_local : Rat) : Rat :=
  1 / k_local

/-- Effective conductance of a buried bottleneck bridge `G_bridge` in series with two parallel surface loops `G_loop1, G_loop2`. -/
def G_eff (G_bridge G_loop1 G_loop2 : Rat) : Rat :=
  (G_bridge * (G_loop1 + G_loop2)) / (G_bridge + G_loop1 + G_loop2)

/-- Fractional (logarithmic) sensitivity `d ln G_eff / d ln G_bridge` of the series-parallel network to the bottleneck strut. -/
def S_bridge (G_bridge G_loop1 G_loop2 : Rat) : Rat :=
  (G_loop1 + G_loop2) / (G_bridge + G_loop1 + G_loop2)

/-- Fractional (logarithmic) sensitivity `d ln G_eff / d ln G_loop1` of the series-parallel network to parallel surface loop 1. -/
def S_loop1 (G_bridge G_loop1 G_loop2 : Rat) : Rat :=
  (G_loop1 * G_bridge) / ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2))

/-! ## Elementary Rational Positivity & Division Lemmas -/

private theorem rat_pos_mul3 {a b c : Rat} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    0 < a * b * c :=
  Rat.mul_pos (Rat.mul_pos ha hb) hc

private theorem rat_pos_mul4 {a b c d : Rat}
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) :
    0 < a * b * c * d :=
  Rat.mul_pos (rat_pos_mul3 ha hb hc) hd

private theorem rat_one_lt_div_iff {num den : Rat} (hden : 0 < den) :
    1 < num / den ↔ den < num := by
  have hden0 : den ≠ 0 := Rat.ne_of_gt hden
  constructor
  · intro h
    have h1 := Rat.mul_lt_mul_of_pos_right h hden
    rw [Rat.one_mul, Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel den hden0, Rat.mul_one] at h1
    exact h1
  · intro h
    have hinv : 0 < den⁻¹ := Rat.inv_pos.mpr hden
    have h1 := Rat.mul_lt_mul_of_pos_right h hinv
    rw [Rat.mul_inv_cancel den hden0, ← Rat.div_def] at h1
    exact h1

private theorem rat_div_lt_one_iff {num den : Rat} (hden : 0 < den) :
    num / den < 1 ↔ num < den := by
  have hden0 : den ≠ 0 := Rat.ne_of_gt hden
  constructor
  · intro h
    have h1 := Rat.mul_lt_mul_of_pos_right h hden
    rw [Rat.one_mul, Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel den hden0, Rat.mul_one] at h1
    exact h1
  · intro h
    have hinv : 0 < den⁻¹ := Rat.inv_pos.mpr hden
    have h1 := Rat.mul_lt_mul_of_pos_right h hinv
    rw [Rat.mul_inv_cancel den hden0, ← Rat.div_def] at h1
    exact h1

private theorem rat_div_eq_one_iff {num den : Rat} (hden : 0 < den) :
    num / den = 1 ↔ num = den := by
  have hden0 : den ≠ 0 := Rat.ne_of_gt hden
  constructor
  · intro h
    have h1 := congrArg (· * den) h
    simp only [Rat.one_mul] at h1
    rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel den hden0, Rat.mul_one] at h1
    exact h1
  · intro h
    rw [h, Rat.div_def, Rat.mul_inv_cancel den hden0]

private theorem rat_mul_inv {a b : Rat} (ha : a ≠ 0) (hb : b ≠ 0) :
    (a * b)⁻¹ = b⁻¹ * a⁻¹ := by
  have hab : a * b ≠ 0 := fun h => by
    have h1 : (a * b) * b⁻¹ = 0 * b⁻¹ := congrArg (· * b⁻¹) h
    rw [Rat.mul_assoc, Rat.mul_inv_cancel b hb, Rat.mul_one, Rat.zero_mul] at h1
    exact ha h1
  have hprod : (a * b) * (b⁻¹ * a⁻¹) = 1 := by
    rw [Rat.mul_assoc a b (b⁻¹ * a⁻¹), ← Rat.mul_assoc b b⁻¹ a⁻¹,
        Rat.mul_inv_cancel b hb, Rat.one_mul, Rat.mul_inv_cancel a ha]
  have h2 := congrArg ((a * b)⁻¹ * ·) hprod
  rw [← Rat.mul_assoc, Rat.inv_mul_cancel (a * b) hab, Rat.one_mul, Rat.mul_one] at h2
  exact h2.symm

private theorem rat_div_eq_div_iff {a b c d : Rat} (hb : b ≠ 0) (hd : d ≠ 0) :
    a / b = c / d ↔ a * d = c * b := by
  grind

private theorem rat_div_mul_div {a b c d : Rat} (hb : b ≠ 0) (hd : d ≠ 0) :
    (a / b) * (c / d) = (a * c) / (b * d) := by
  rw [Rat.div_def a b, Rat.div_def c d, Rat.div_def (a * c) (b * d), rat_mul_inv hb hd]
  grind

private theorem rat_div_div_div {a b c d : Rat} (hb : b ≠ 0) (hc : c ≠ 0) (hd : d ≠ 0) :
    (a / b) / (c / d) = (a * d) / (b * c) := by
  have hd_inv_ne : d⁻¹ ≠ 0 := by grind
  have hdd : (d⁻¹)⁻¹ = d := by grind
  have hcd_inv : (c * d⁻¹)⁻¹ = d * c⁻¹ := by
    rw [rat_mul_inv hc hd_inv_ne, hdd]
  rw [Rat.div_def (a / b) (c / d), Rat.div_def a b, Rat.div_def c d, hcd_inv,
      Rat.div_def (a * d) (b * c), rat_mul_inv hb hc]
  grind

private theorem rat_div_sub_div {a b c d : Rat} (hb : b ≠ 0) (hd : d ≠ 0) :
    (a / b) - (c / d) = (a * d - c * b) / (b * d) := by
  have hrhs : (a * d - c * b) / (b * d) = (a * d) * (b * d)⁻¹ - (c * b) * (b * d)⁻¹ := by
    rw [Rat.div_def]
    grind
  rw [hrhs, rat_mul_inv hb hd]
  have h1 : (a * d) * (d⁻¹ * b⁻¹) = a * b⁻¹ := by
    rw [Rat.mul_assoc a d (d⁻¹ * b⁻¹), ← Rat.mul_assoc d d⁻¹ b⁻¹,
        Rat.mul_inv_cancel d hd, Rat.one_mul]
  have h2 : (c * b) * (d⁻¹ * b⁻¹) = c * d⁻¹ := by
    rw [Rat.mul_comm d⁻¹ b⁻¹, Rat.mul_assoc c b (b⁻¹ * d⁻¹), ← Rat.mul_assoc b b⁻¹ d⁻¹,
        Rat.mul_inv_cancel b hb, Rat.one_mul]
  rw [h1, h2, ← Rat.div_def, ← Rat.div_def]

/-! ## Theorem 1: Full-Titration 3-State Folding-Binding Gauge Non-Identifiability -/

/-- Theorem 1a: The 3-state Boltzmann binding isotherm collapses to an exact single-site Langmuir
    curve `L / (L + Kd * (1 + x))` with invariant `B_max = 1` for all `L > 0`. -/
theorem pBound3_eq_langmuir (L Kd x : Rat)
    (hL : 0 < L) (hKd : 0 < Kd) (hx : 0 < x) :
    pBound3 L Kd x = L / (L + Kd * (1 + x)) := by
  unfold pBound3
  have h1x : 0 < 1 + x := by grind
  have hKdx : 0 < Kd * (1 + x) := Rat.mul_pos hKd h1x
  have _ : 0 < L + Kd * (1 + x) := by grind
  have _ : L ≠ 0 := Rat.ne_of_gt hL
  grind

/-- Theorem 1b: Across EVERY ligand concentration `L > 0`, a pure distal folding perturbation
    `(Kd, a * x)` is identically indistinguishable from the pure intrinsic-binding/allosteric
    perturbation `(Kd * (1 + a * x) / (1 + x), x)`. -/
theorem full_titration_gauge_nonidentifiability (Kd x a : Rat)
    (hKd : 0 < Kd) (hx : 0 < x) (ha : 0 < a) :
    ∀ L : Rat, 0 < L →
      pBound3 L Kd (a * x) = pBound3 L (Kd * (1 + a * x) / (1 + x)) x := by
  intro L hL
  have hax : 0 < a * x := Rat.mul_pos ha hx
  have h1x : 0 < 1 + x := by grind
  have h1ax : 0 < 1 + a * x := by grind
  have hKd_eff : 0 < Kd * (1 + a * x) / (1 + x) := by
    rw [Rat.div_def]
    exact Rat.mul_pos (Rat.mul_pos hKd h1ax) (Rat.inv_pos.mpr h1x)
  rw [pBound3_eq_langmuir L Kd (a * x) hL hKd hax]
  rw [pBound3_eq_langmuir L (Kd * (1 + a * x) / (1 + x)) x hL hKd_eff hx]
  grind

/-- Theorem 1c: Necessary and sufficient gauge orbit characterization — two 3-state parameter pairs
    generate identical full binding titration curves across all `L > 0` iff `KdAppFold` matches. -/
theorem full_titration_orbit_iff (Kd1 x1 Kd2 x2 : Rat)
    (hKd1 : 0 < Kd1) (hx1 : 0 < x1) (hKd2 : 0 < Kd2) (hx2 : 0 < x2) :
    (∀ L : Rat, 0 < L → pBound3 L Kd1 x1 = pBound3 L Kd2 x2) ↔
      KdAppFold Kd1 x1 = KdAppFold Kd2 x2 := by
  unfold KdAppFold
  constructor
  · intro hall
    have h1 := hall 1 (by grind)
    rw [pBound3_eq_langmuir 1 Kd1 x1 (by grind) hKd1 hx1] at h1
    rw [pBound3_eq_langmuir 1 Kd2 x2 (by grind) hKd2 hx2] at h1
    have hd1 : 0 < 1 + Kd1 * (1 + x1) := by
      have : 0 < Kd1 * (1 + x1) := Rat.mul_pos hKd1 (by grind)
      grind
    have hd2 : 0 < 1 + Kd2 * (1 + x2) := by
      have : 0 < Kd2 * (1 + x2) := Rat.mul_pos hKd2 (by grind)
      grind
    have _ := Rat.ne_of_gt hd1
    have _ := Rat.ne_of_gt hd2
    grind
  · intro heq L hL
    rw [pBound3_eq_langmuir L Kd1 x1 hL hKd1 hx1]
    rw [pBound3_eq_langmuir L Kd2 x2 hL hKd2 hx2]
    rw [heq]

/-! ## Theorem 2: Universal Positivity of Apparent Coupling Under Folding Destabilization -/

/-- Theorem 2a: Thermodynamic double-mutant cycle ratio on `KdAppFold` under independent folding
    shifts `(a, b)` simplifies identically to `OmegaFold x a b`, with exact numerator-minus-denominator
    cancellation `x * (a - 1) * (b - 1)`. -/
theorem omegaFold_exact_cancellation (Kd x a b : Rat)
    (hKd : 0 < Kd) (hx : 0 < x) (ha : 0 < a) (hb : 0 < b) :
    (KdAppFold Kd (a * b * x) * KdAppFold Kd x) /
        (KdAppFold Kd (a * x) * KdAppFold Kd (b * x)) = OmegaFold x a b ∧
      ((1 + a * b * x) * (1 + x)) - ((1 + a * x) * (1 + b * x)) =
        x * (a - 1) * (b - 1) := by
  unfold KdAppFold OmegaFold
  have hax : 0 < 1 + a * x := by
    have : 0 < a * x := Rat.mul_pos ha hx
    grind
  have hbx : 0 < 1 + b * x := by
    have : 0 < b * x := Rat.mul_pos hb hx
    grind
  have hden1 : 0 < (Kd * (1 + a * x)) * (Kd * (1 + b * x)) :=
    Rat.mul_pos (Rat.mul_pos hKd hax) (Rat.mul_pos hKd hbx)
  have hden2 : 0 < (1 + a * x) * (1 + b * x) := Rat.mul_pos hax hbx
  constructor
  · rw [rat_div_eq_div_iff (Rat.ne_of_gt hden1) (Rat.ne_of_gt hden2)]
    grind
  · grind

/-- Theorem 2b ("Fake Allostery Theorem"): Any pair of independent folding-destabilizing mutations
    (`a > 1`, `b > 1`) produces strictly supra-multiplicative apparent binding loss (`OmegaFold > 1`)
    across ALL `x > 0`, exhibiting zero sign inversion anywhere in `ℚ_{>0}`. -/
theorem fake_allostery_universal_positivity (x a b : Rat)
    (hx : 0 < x) (ha : 1 < a) (hb : 1 < b) :
    1 < OmegaFold x a b := by
  unfold OmegaFold
  have ha0 : 0 < a := by grind
  have hb0 : 0 < b := by grind
  have hax : 0 < 1 + a * x := by
    have : 0 < a * x := Rat.mul_pos ha0 hx
    grind
  have hbx : 0 < 1 + b * x := by
    have : 0 < b * x := Rat.mul_pos hb0 hx
    grind
  have hden : 0 < (1 + a * x) * (1 + b * x) := Rat.mul_pos hax hbx
  rw [rat_one_lt_div_iff hden]
  have hdiff : ((1 + a * b * x) * (1 + x)) - ((1 + a * x) * (1 + b * x)) =
      x * (a - 1) * (b - 1) := by grind
  have ha1 : 0 < a - 1 := by grind
  have hb1 : 0 < b - 1 := by grind
  have hpos : 0 < x * (a - 1) * (b - 1) := rat_pos_mul3 hx ha1 hb1
  grind

/-! ## Theorem 3: Orthosteric × Folding Cross-Cycle Multiplicative Independence -/

/-- Theorem 3: Crossing a pure intrinsic-binding mutation (`Kd -> beta * Kd`) with an independent
    distal folding mutation (`x -> alpha * x`) yields identically unit apparent coupling `OmegaCross = 1`. -/
theorem orthosteric_folding_cross_cycle_independence (Kd x beta alpha : Rat)
    (hKd : 0 < Kd) (hx : 0 < x) (hbeta : 0 < beta) (halpha : 0 < alpha) :
    OmegaCross Kd x beta alpha = 1 := by
  unfold OmegaCross KdAppFold
  have h1x : 0 < 1 + x := by grind
  have h1ax : 0 < 1 + alpha * x := by
    have : 0 < alpha * x := Rat.mul_pos halpha hx
    grind
  have _ := Rat.ne_of_gt hKd
  have _ := Rat.ne_of_gt hbeta
  have _ := Rat.ne_of_gt h1x
  have _ := Rat.ne_of_gt h1ax
  grind

/-! ## Theorem 4: Exact Degree-4 MWC Conformational Allostery Sign-Inversion Identity -/

/-- Theorem 4a: Double-mutant cycle ratio on 4-state `KdAppMWC` equals `OmegaMWC c L a b`. -/
theorem omegaMWC_from_KdApp (Kr c L a b : Rat)
    (hKr : 0 < Kr) (hc : 0 < c) (hL : 0 < L) (ha : 0 < a) (hb : 0 < b) :
    (KdAppMWC Kr c (a * b * L) * KdAppMWC Kr c L) /
        (KdAppMWC Kr c (a * L) * KdAppMWC Kr c (b * L)) = OmegaMWC c L a b := by
  unfold KdAppMWC OmegaMWC
  have haL : 0 < 1 + a * L := by
    have : 0 < a * L := Rat.mul_pos ha hL
    grind
  have hbL : 0 < 1 + b * L := by
    have : 0 < b * L := Rat.mul_pos hb hL
    grind
  have hcL : 0 < 1 + c * L := by
    have : 0 < c * L := Rat.mul_pos hc hL
    grind
  have hcaL : 0 < 1 + c * (a * L) := by
    have : 0 < c * (a * L) := Rat.mul_pos hc (Rat.mul_pos ha hL)
    grind
  have hcbL : 0 < 1 + c * (b * L) := by
    have : 0 < c * (b * L) := Rat.mul_pos hc (Rat.mul_pos hb hL)
    grind
  have hcabL : 0 < 1 + c * (a * b * L) := by
    have : 0 < c * (a * b * L) := Rat.mul_pos hc (rat_pos_mul3 ha hb hL)
    grind
  have hd_ab : 1 + c * (a * b * L) ≠ 0 := Rat.ne_of_gt hcabL
  have hd_c : 1 + c * L ≠ 0 := Rat.ne_of_gt hcL
  have hd_ca : 1 + c * (a * L) ≠ 0 := Rat.ne_of_gt hcaL
  have hd_cb : 1 + c * (b * L) ≠ 0 := Rat.ne_of_gt hcbL
  have hnum_a : Kr * (1 + a * L) ≠ 0 := Rat.ne_of_gt (Rat.mul_pos hKr haL)
  have hnum_b : Kr * (1 + b * L) ≠ 0 := Rat.ne_of_gt (Rat.mul_pos hKr hbL)
  rw [rat_div_mul_div hd_ab hd_c, rat_div_mul_div hd_ca hd_cb]
  have hd_top : (1 + c * (a * b * L)) * (1 + c * L) ≠ 0 :=
    Rat.ne_of_gt (Rat.mul_pos hcabL hcL)
  have hd_bot : (1 + c * (a * L)) * (1 + c * (b * L)) ≠ 0 :=
    Rat.ne_of_gt (Rat.mul_pos hcaL hcbL)
  have hn_bot : (Kr * (1 + a * L)) * (Kr * (1 + b * L)) ≠ 0 :=
    Rat.ne_of_gt (Rat.mul_pos (Rat.mul_pos hKr haL) (Rat.mul_pos hKr hbL))
  have _ := hnum_a
  have _ := hnum_b
  rw [rat_div_div_div hd_top hn_bot hd_bot]
  have hden_lhs : ((1 + c * (a * b * L)) * (1 + c * L)) * ((Kr * (1 + a * L)) * (Kr * (1 + b * L))) ≠ 0 :=
    Rat.ne_of_gt (Rat.mul_pos (Rat.mul_pos hcabL hcL) (Rat.mul_pos (Rat.mul_pos hKr haL) (Rat.mul_pos hKr hbL)))
  have hden_rhs : (1 + a * L) * (1 + b * L) * (1 + c * a * b * L) * (1 + c * L) ≠ 0 := by
    have hcabL2 : 0 < 1 + c * a * b * L := by grind
    exact Rat.ne_of_gt (rat_pos_mul4 haL hbL hcabL2 hcL)
  rw [rat_div_eq_div_iff hden_lhs hden_rhs]
  grind

/-- Theorem 4b: Exact degree-4 MWC numerator-minus-denominator polynomial factorization
    (both `L^2` and `L^4` cancel identically!). -/
theorem mwc_degree4_sign_inversion_identity (c L a b : Rat) :
    (1 + a * b * L) * (1 + L) * (1 + c * a * L) * (1 + c * b * L) -
      (1 + a * L) * (1 + b * L) * (1 + c * a * b * L) * (1 + c * L) =
      (1 - c) * (a - 1) * (b - 1) * L * (1 - c * a * b * L * L) := by
  grind

/-! ## Theorem 5: Binding-Only Allostery vs. Unfolding Sign-Separation Criterion -/

/-- Theorem 5: For any 4-state MWC switch (`0 < c < 1`, `L > 0`) under two T-stabilizing mutations
    (`a > 1`, `b > 1`), `OmegaMWC` crosses `1` and inverts sign exactly across `c * a * b * L^2 = 1`,
    mathematically separating a saturating 2-conformation switch from 3-state unfolding. -/
theorem mwc_vs_unfolding_sign_separation (c L a b : Rat)
    (hc0 : 0 < c) (hc1 : c < 1) (hL : 0 < L) (ha : 1 < a) (hb : 1 < b) :
    (1 < OmegaMWC c L a b ↔ c * a * b * (L * L) < 1) ∧
      (OmegaMWC c L a b = 1 ↔ c * a * b * (L * L) = 1) ∧
      (OmegaMWC c L a b < 1 ↔ 1 < c * a * b * (L * L)) := by
  unfold OmegaMWC
  have ha0 : 0 < a := by grind
  have hb0 : 0 < b := by grind
  have hd1 : 0 < 1 + a * L := by
    have : 0 < a * L := Rat.mul_pos ha0 hL
    grind
  have hd2 : 0 < 1 + b * L := by
    have : 0 < b * L := Rat.mul_pos hb0 hL
    grind
  have hd3 : 0 < 1 + c * a * b * L := by
    have : 0 < c * a * b * L := rat_pos_mul4 hc0 ha0 hb0 hL
    grind
  have hd4 : 0 < 1 + c * L := by
    have : 0 < c * L := Rat.mul_pos hc0 hL
    grind
  have hden : 0 < (1 + a * L) * (1 + b * L) * (1 + c * a * b * L) * (1 + c * L) :=
    rat_pos_mul4 hd1 hd2 hd3 hd4
  have hpref : 0 < (1 - c) * (a - 1) * (b - 1) * L := by
    have h1c : 0 < 1 - c := by grind
    have ha1 : 0 < a - 1 := by grind
    have hb1 : 0 < b - 1 := by grind
    exact rat_pos_mul4 h1c ha1 hb1 hL
  have hfac := mwc_degree4_sign_inversion_identity c L a b
  refine ⟨?_, ?_, ?_⟩
  · rw [rat_one_lt_div_iff hden]
    constructor
    · intro hlt
      have hprod_pos : 0 < ((1 - c) * (a - 1) * (b - 1) * L) * (1 - c * a * b * L * L) := by
        grind
      by_cases hcond : c * a * b * (L * L) < 1
      · exact hcond
      · have hle : 1 - c * a * b * L * L ≤ 0 := by grind
        have hpref_nn : 0 ≤ (1 - c) * (a - 1) * (b - 1) * L := by grind
        have hnonpos := Rat.mul_le_mul_of_nonneg_left hle hpref_nn
        grind
    · intro hcond
      have h1 : 0 < 1 - c * a * b * L * L := by grind
      have hprod := Rat.mul_pos hpref h1
      grind
  · rw [rat_div_eq_one_iff hden]
    have hpref0 : (1 - c) * (a - 1) * (b - 1) * L ≠ 0 := Rat.ne_of_gt hpref
    constructor
    · intro heq
      have hzero : ((1 - c) * (a - 1) * (b - 1) * L) * (1 - c * a * b * L * L) = 0 := by
        grind
      have hinv := congrArg (((1 - c) * (a - 1) * (b - 1) * L)⁻¹ * ·) hzero
      rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ hpref0, Rat.one_mul, Rat.mul_zero] at hinv
      grind
    · intro hcond
      have hzero : 1 - c * a * b * L * L = 0 := by grind
      grind
  · rw [rat_div_lt_one_iff hden]
    constructor
    · intro hlt
      have hprod_neg : ((1 - c) * (a - 1) * (b - 1) * L) * (1 - c * a * b * L * L) < 0 := by
        grind
      by_cases hcond : 1 < c * a * b * (L * L)
      · exact hcond
      · have hge : 0 ≤ 1 - c * a * b * L * L := by grind
        have hpref_nn : 0 ≤ (1 - c) * (a - 1) * (b - 1) * L := by grind
        have hnonneg := Rat.mul_nonneg hpref_nn hge
        grind
    · intro hcond
      have hneg : 1 - c * a * b * L * L < 0 := by grind
      have hprod : ((1 - c) * (a - 1) * (b - 1) * L) * (1 - c * a * b * L * L) <
          ((1 - c) * (a - 1) * (b - 1) * L) * 0 :=
        Rat.mul_lt_mul_of_pos_left hneg hpref
      grind

/-! ## Theorem 6: MWC Fold-Change Ceiling & Exact Switching-Amplitude Supremum -/

/-- Theorem 6a: For any `n`-subunit MWC switch with `s = c^(n/2)` (`0 < s < 1`) and `L > 0`,
    the effective affinity fold-change lies strictly inside `(1, 1 / s^2)` (finite T-state ceiling). -/
theorem mwc_fold_change_ceiling (L s : Rat)
    (hL : 0 < L) (hs0 : 0 < s) (hs1 : s < 1) :
    1 < mwcFoldChange L s ∧ mwcFoldChange L s < 1 / (s * s) := by
  unfold mwcFoldChange
  have hss_pos : 0 < s * s := Rat.mul_pos hs0 hs0
  have hss_lt1 : s * s < 1 := by
    have h1 : s * s < s * 1 := Rat.mul_lt_mul_of_pos_left hs1 hs0
    grind
  have hLs2_pos : 0 < L * (s * s) := Rat.mul_pos hL hss_pos
  have hden : 0 < 1 + L * (s * s) := by grind
  constructor
  · rw [rat_one_lt_div_iff hden]
    have hLs2_lt : L * (s * s) < L * 1 := Rat.mul_lt_mul_of_pos_left hss_lt1 hL
    grind
  · have hinv_ss : 0 < (s * s)⁻¹ := Rat.inv_pos.mpr hss_pos
    have hden_ss : 0 < (1 + L * (s * s)) * (s * s) := Rat.mul_pos hden hss_pos
    have hdiff : 1 * (1 + L * (s * s)) - (1 + L) * (s * s) = 1 - s * s := by grind
    have hlt_cross : (1 + L) * (s * s) < 1 * (1 + L * (s * s)) := by grind
    have hdiv1 := Rat.mul_lt_mul_of_pos_right hlt_cross (Rat.inv_pos.mpr hden_ss)
    have _ := Rat.ne_of_gt hden
    have _ := Rat.ne_of_gt hss_pos
    have _ := Rat.ne_of_gt hinv_ss
    grind

/-- Theorem 6b: The MWC conformational switching amplitude `(1 / (1 + L * s^2)) - (1 / (1 + L))`
    is bounded above by `(1 - s) / (1 + s)` for all `L > 0`, achieving equality iff `L = 1 / s`. -/
theorem mwc_switching_amplitude_supremum (L s : Rat)
    (hL : 0 < L) (hs0 : 0 < s) (hs1 : s < 1) :
    mwcSwitchAmp L s ≤ (1 - s) / (1 + s) ∧
      (mwcSwitchAmp L s = (1 - s) / (1 + s) ↔ L = 1 / s) := by
  unfold mwcSwitchAmp
  have hss_pos : 0 < s * s := Rat.mul_pos hs0 hs0
  have h1s : 0 < 1 + s := by grind
  have h1L : 0 < 1 + L := by grind
  have h1Ls2 : 0 < 1 + L * (s * s) := by
    have : 0 < L * (s * s) := Rat.mul_pos hL hss_pos
    grind
  have hden : 0 < (1 + s) * (1 + L * (s * s)) * (1 + L) :=
    rat_pos_mul3 h1s h1Ls2 h1L
  have _ := Rat.ne_of_gt h1s
  have _ := Rat.ne_of_gt h1L
  have _ := Rat.ne_of_gt h1Ls2
  have _ := Rat.ne_of_gt hs0
  have hgap :
      (1 - s) / (1 + s) - ((1 / (1 + L * (s * s))) - (1 / (1 + L))) =
        ((1 - s) * ((1 - L * s) * (1 - L * s))) /
          ((1 + s) * (1 + L * (s * s)) * (1 + L)) := by
    rw [rat_div_sub_div (Rat.ne_of_gt h1Ls2) (Rat.ne_of_gt h1L)]
    rw [rat_div_sub_div (Rat.ne_of_gt h1s) (Rat.ne_of_gt (Rat.mul_pos h1Ls2 h1L))]
    rw [rat_div_eq_div_iff
          (Rat.ne_of_gt (Rat.mul_pos h1s (Rat.mul_pos h1Ls2 h1L)))
          (Rat.ne_of_gt hden)]
    grind
  have hsq_nn : 0 ≤ (1 - L * s) * (1 - L * s) := by
    by_cases hsign : 0 ≤ 1 - L * s
    · exact Rat.mul_nonneg hsign hsign
    · have hneg : 0 ≤ -(1 - L * s) := by grind
      have heq : (-(1 - L * s)) * (-(1 - L * s)) = (1 - L * s) * (1 - L * s) := by grind
      rw [← heq]
      exact Rat.mul_nonneg hneg hneg
  have h1ms : 0 < 1 - s := by grind
  have hnum_nn : 0 ≤ (1 - s) * ((1 - L * s) * (1 - L * s)) :=
    Rat.mul_nonneg (by grind) hsq_nn
  have hquot_nn :
      0 ≤ ((1 - s) * ((1 - L * s) * (1 - L * s))) /
            ((1 + s) * (1 + L * (s * s)) * (1 + L)) := by
    rw [Rat.div_def]
    exact Rat.mul_nonneg hnum_nn (by have := Rat.inv_pos.mpr hden; grind)
  constructor
  · grind
  · constructor
    · intro heq
      have hzero :
          ((1 - s) * ((1 - L * s) * (1 - L * s))) /
            ((1 + s) * (1 + L * (s * s)) * (1 + L)) = 0 := by grind
      have hmul1 := congrArg (· * ((1 + s) * (1 + L * (s * s)) * (1 + L))) hzero
      rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel _ (Rat.ne_of_gt hden),
          Rat.mul_one, Rat.zero_mul] at hmul1
      have hmul2 := congrArg ((1 - s)⁻¹ * ·) hmul1
      rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ (Rat.ne_of_gt h1ms),
          Rat.one_mul, Rat.mul_zero] at hmul2
      by_cases hLs : 1 - L * s = 0
      · grind
      · have hpos_or_neg : 0 < 1 - L * s ∨ 1 - L * s < 0 := by grind
        rcases hpos_or_neg with hp | hn
        · have := Rat.mul_pos hp hp
          grind
        · have hp2 : 0 < -(1 - L * s) := by grind
          have hsq2 : 0 < (-(1 - L * s)) * (-(1 - L * s)) := Rat.mul_pos hp2 hp2
          grind
    · intro hLeq
      have hLs0 : 1 - L * s = 0 := by grind
      grind

/-! ## Theorem 7: Dual-Readout Abundance + Binding Biophysical Identifiability Rescue -/

/-- Theorem 7a: Paired single-concentration abundance `pFold x` and binding `pBound3 L Kd x`
    lie strictly in `(0, 1)` and uniquely invert to `(x, Kd)` via explicit rational decoders. -/
theorem dual_readout_identifiability_rescue (L Kd x : Rat)
    (hL : 0 < L) (hKd : 0 < Kd) (hx : 0 < x) :
    0 < pFold x ∧ pFold x < 1 ∧
      0 < pBound3 L Kd x ∧ pBound3 L Kd x < 1 ∧
      decodeX (pFold x) = x ∧
      decodeKd L (pFold x) (pBound3 L Kd x) = Kd := by
  unfold pFold decodeX decodeKd
  rw [pBound3_eq_langmuir L Kd x hL hKd hx]
  have h1x : 0 < 1 + x := by grind
  have hKdx : 0 < Kd * (1 + x) := Rat.mul_pos hKd h1x
  have hdenB : 0 < L + Kd * (1 + x) := by grind
  have hpF_pos : 0 < 1 / (1 + x) := by
    rw [Rat.div_def]; exact Rat.mul_pos (by grind) (Rat.inv_pos.mpr h1x)
  have hpF_lt1 : 1 / (1 + x) < 1 := (rat_div_lt_one_iff h1x).mpr (by grind)
  have hpB_pos : 0 < L / (L + Kd * (1 + x)) := by
    rw [Rat.div_def]; exact Rat.mul_pos hL (Rat.inv_pos.mpr hdenB)
  have hpB_lt1 : L / (L + Kd * (1 + x)) < 1 :=
    (rat_div_lt_one_iff hdenB).mpr (by grind)
  have _ := Rat.ne_of_gt hL
  have _ := Rat.ne_of_gt h1x
  have _ := Rat.ne_of_gt hdenB
  refine ⟨hpF_pos, hpF_lt1, hpB_pos, hpB_lt1, ?_, ?_⟩ <;> grind

/-- Theorem 7b: Across any double-mutant cycle `{WT, A, B, AB}` with arbitrary folding shifts
    `(a, b, gamma_fold)` and microscopic binding coupling `gamma_allostery`, dual-readout decoding
    isolates `gamma_allostery` identically, completely eliminating global folding epistasis. -/
theorem dual_readout_microscopic_coupling_isolation
    (L Kd x betaA betaB a b gamma_allostery gamma_fold : Rat)
    (hL : 0 < L) (hKd : 0 < Kd) (hx : 0 < x)
    (hbetaA : 0 < betaA) (hbetaB : 0 < betaB)
    (ha : 0 < a) (hb : 0 < b)
    (hgA : 0 < gamma_allostery) (hgF : 0 < gamma_fold) :
    let Kd_WT := decodeKd L (pFold x) (pBound3 L Kd x)
    let Kd_A := decodeKd L (pFold (a * x)) (pBound3 L (betaA * Kd) (a * x))
    let Kd_B := decodeKd L (pFold (b * x)) (pBound3 L (betaB * Kd) (b * x))
    let Kd_AB := decodeKd L (pFold (gamma_fold * a * b * x))
                   (pBound3 L (gamma_allostery * betaA * betaB * Kd) (gamma_fold * a * b * x))
    (Kd_AB * Kd_WT) / (Kd_A * Kd_B) = gamma_allostery := by
  dsimp only
  have h0 := (dual_readout_identifiability_rescue L Kd x hL hKd hx).2.2.2.2.2
  have hA := (dual_readout_identifiability_rescue L (betaA * Kd) (a * x)
                hL (Rat.mul_pos hbetaA hKd) (Rat.mul_pos ha hx)).2.2.2.2.2
  have hB := (dual_readout_identifiability_rescue L (betaB * Kd) (b * x)
                hL (Rat.mul_pos hbetaB hKd) (Rat.mul_pos hb hx)).2.2.2.2.2
  have hKdAB_pos : 0 < gamma_allostery * betaA * betaB * Kd :=
    rat_pos_mul4 hgA hbetaA hbetaB hKd
  have hxAB_pos : 0 < gamma_fold * a * b * x :=
    rat_pos_mul4 hgF ha hb hx
  have hAB := (dual_readout_identifiability_rescue L
                (gamma_allostery * betaA * betaB * Kd) (gamma_fold * a * b * x)
                hL hKdAB_pos hxAB_pos).2.2.2.2.2
  rw [h0, hA, hB, hAB]
  have _ := Rat.ne_of_gt hKd
  have _ := Rat.ne_of_gt hbetaA
  have _ := Rat.ne_of_gt hbetaB
  grind

/-! ## Theorem 8: Stabilizing "Thermodynamic Thermometer" Background Rescue -/

/-- Theorem 8a: Measuring binding alone (`KdAppFold`) in two genetic backgrounds with known folding
    shift `x0` vs. `alpha_bg * x0` (`alpha_bg ≠ 1`) leaves pure binding/allosteric fold-changes
    background-invariant (`r1 = r0 = beta`), while forcing any nontrivial pure folding mutation
    (`a ≠ 1`) to shift strictly between backgrounds (`r1 ≠ r0`). -/
theorem thermometer_background_mechanism_discrimination
    (Kd x0 alpha_bg beta a : Rat)
    (hKd : 0 < Kd) (hx0 : 0 < x0) (halpha : 0 < alpha_bg) (hane : alpha_bg ≠ 1) :
    (KdAppFold (beta * Kd) (alpha_bg * x0) / KdAppFold Kd (alpha_bg * x0) =
      KdAppFold (beta * Kd) x0 / KdAppFold Kd x0) ∧
    (a ≠ 1 →
      KdAppFold Kd (a * (alpha_bg * x0)) / KdAppFold Kd (alpha_bg * x0) ≠
        KdAppFold Kd (a * x0) / KdAppFold Kd x0) := by
  unfold KdAppFold
  have h1x0 : 0 < 1 + x0 := by grind
  have h1ax0 : 0 < 1 + alpha_bg * x0 := by
    have : 0 < alpha_bg * x0 := Rat.mul_pos halpha hx0
    grind
  have _ := Rat.ne_of_gt hKd
  have _ := Rat.ne_of_gt h1x0
  have _ := Rat.ne_of_gt h1ax0
  constructor
  · grind
  · intro ha_ne heq
    have hdiff :
        (Kd * (1 + a * (alpha_bg * x0))) / (Kd * (1 + alpha_bg * x0)) -
          (Kd * (1 + a * x0)) / (Kd * (1 + x0)) =
        ((a - 1) * (alpha_bg - 1) * x0) / ((1 + alpha_bg * x0) * (1 + x0)) := by
      have hdA : Kd * (1 + alpha_bg * x0) ≠ 0 := Rat.ne_of_gt (Rat.mul_pos hKd h1ax0)
      have hdB : Kd * (1 + x0) ≠ 0 := Rat.ne_of_gt (Rat.mul_pos hKd h1x0)
      have hdAB : (Kd * (1 + alpha_bg * x0)) * (Kd * (1 + x0)) ≠ 0 :=
        Rat.ne_of_gt (Rat.mul_pos (Rat.mul_pos hKd h1ax0) (Rat.mul_pos hKd h1x0))
      have hdR : (1 + alpha_bg * x0) * (1 + x0) ≠ 0 :=
        Rat.ne_of_gt (Rat.mul_pos h1ax0 h1x0)
      rw [rat_div_sub_div hdA hdB, rat_div_eq_div_iff hdAB hdR]
      grind
    have hnum0 : (a - 1) * (alpha_bg - 1) * x0 = 0 := by
      have hden_pos : 0 < (1 + alpha_bg * x0) * (1 + x0) := Rat.mul_pos h1ax0 h1x0
      have h0 : ((a - 1) * (alpha_bg - 1) * x0) / ((1 + alpha_bg * x0) * (1 + x0)) = 0 := by
        grind
      have hm := congrArg (· * ((1 + alpha_bg * x0) * (1 + x0))) h0
      rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel _ (Rat.ne_of_gt hden_pos),
          Rat.mul_one, Rat.zero_mul] at hm
      exact hm
    have hx0_ne : x0 ≠ 0 := Rat.ne_of_gt hx0
    have hbg_ne : alpha_bg - 1 ≠ 0 := by grind
    have ha1_ne : a - 1 ≠ 0 := by grind
    have hm1 := congrArg (· * x0⁻¹) hnum0
    rw [Rat.mul_assoc, Rat.mul_inv_cancel x0 hx0_ne, Rat.mul_one, Rat.zero_mul] at hm1
    have hm2 := congrArg (· * (alpha_bg - 1)⁻¹) hm1
    rw [Rat.mul_assoc, Rat.mul_inv_cancel _ hbg_ne, Rat.mul_one, Rat.zero_mul] at hm2
    exact ha1_ne hm2

/-- Theorem 8b: Measuring binding fold-changes `r0` and `r1` across two thermodynamic backgrounds
    `x0` and `alpha_bg * x0` (`alpha_bg ≠ 1`) uniquely deconvolves BOTH the intrinsic binding
    factor `beta` and the folding factor `a` of an arbitrary pleiotropic mutation `(beta, a)`. -/
theorem thermometer_background_exact_deconvolution
    (x0 alpha_bg beta a : Rat)
    (hx0 : 0 < x0) (halpha : 0 < alpha_bg) (hane : alpha_bg ≠ 1) (hbeta : 0 < beta) :
    let r0 := beta * (1 + a * x0) / (1 + x0)
    let r1 := beta * (1 + a * alpha_bg * x0) / (1 + alpha_bg * x0)
    let u0 := r0 * (1 + x0)
    let u1 := r1 * (1 + alpha_bg * x0)
    (alpha_bg * u0 - u1) / (alpha_bg - 1) = beta ∧
      (u1 - u0) / (x0 * (alpha_bg * u0 - u1)) = a := by
  dsimp only
  have h1x0 : 0 < 1 + x0 := by grind
  have h1ax0 : 0 < 1 + alpha_bg * x0 := by
    have : 0 < alpha_bg * x0 := Rat.mul_pos halpha hx0
    grind
  have _ := Rat.ne_of_gt hx0
  have _ := Rat.ne_of_gt hbeta
  have _ := Rat.ne_of_gt h1x0
  have _ := Rat.ne_of_gt h1ax0
  have _ : alpha_bg - 1 ≠ 0 := by grind
  constructor <;> grind

/-! ## Bonus Theorem 9: Single-Concentration DMS Occupancy Sigmoid-Arch Factorization -/

/-- Exact degree-3 factorization of single-concentration bounded-occupancy epistasis
    `p(abz) - p(az) - p(bz) + p(z)`: negative (`< 0`, cliff synergy) for `a * b * z^2 < 1`
    and positive (`> 0`, floor diminishing returns) for `a * b * z^2 > 1`. -/
theorem single_conc_occupancy_epistasis_identity (z a b : Rat) :
    (1 + a * z) * (1 + b * z) * (1 + z) -
      (1 + a * b * z) * (1 + b * z) * (1 + z) -
      (1 + a * b * z) * (1 + a * z) * (1 + z) +
      (1 + a * b * z) * (1 + a * z) * (1 + b * z) =
    z * (a - 1) * (b - 1) * (a * b * z * z - 1) := by
  grind

/-! ## Theorem 10: Series-Spring Strain-Coupling vs. Surface-Loop Excursion Paradox -/

/-- Theorem 10: In a 2-element mechanical spring relay `(k_local, k_switch)` under displacement `d > 0`,
    increasing local structural stiffness `0 < k1 < k2` strictly INCREASES transmitted allosteric energy
    `E_trans k1 k_switch d < E_trans k2 k_switch d` while simultaneously strictly DECREASING local
    positional compliance `1 / k2 < 1 / k1` (and `E_trans k1 k_switch d < k1 * d^2` vanishes as `k1 -> 0`).
    This explains why flexible high-excursion surface loops transmit minimal allosteric coupling whereas
    rigid low-excursion buried struts maximize transmitted strain energy. -/
theorem series_spring_strain_coupling_paradox (k1 k2 k_switch d : Rat)
    (hk1 : 0 < k1) (hk12 : k1 < k2) (hks : 0 < k_switch) (hd : 0 < d) :
    E_trans k2 k_switch d - E_trans k1 k_switch d =
        ((k2 - k1) * (k_switch * k_switch) * (d * d)) /
          ((k2 + k_switch) * (k1 + k_switch)) ∧
      E_trans k1 k_switch d < E_trans k2 k_switch d ∧
      localCompliance k2 < localCompliance k1 ∧
      E_trans k1 k_switch d < k1 * (d * d) := by
  unfold E_trans localCompliance
  have hk2 : 0 < k2 := by grind
  have hden1 : 0 < k1 + k_switch := by grind
  have hden2 : 0 < k2 + k_switch := by grind
  have hdd : 0 < d * d := Rat.mul_pos hd hd
  have hkss : 0 < k_switch * k_switch := Rat.mul_pos hks hks
  have hdiff_k : 0 < k2 - k1 := by grind
  have hden12 : 0 < (k2 + k_switch) * (k1 + k_switch) := Rat.mul_pos hden2 hden1
  have heq1 : ((k2 * k_switch) / (k2 + k_switch)) * (d * d) =
      (k2 * k_switch * (d * d)) / (k2 + k_switch) := by
    rw [Rat.div_def (k2 * k_switch) (k2 + k_switch),
        Rat.div_def (k2 * k_switch * (d * d)) (k2 + k_switch)]
    grind
  have heq2 : ((k1 * k_switch) / (k1 + k_switch)) * (d * d) =
      (k1 * k_switch * (d * d)) / (k1 + k_switch) := by
    rw [Rat.div_def (k1 * k_switch) (k1 + k_switch),
        Rat.div_def (k1 * k_switch * (d * d)) (k1 + k_switch)]
    grind
  have hdiff_exact :
      ((k2 * k_switch) / (k2 + k_switch)) * (d * d) -
        ((k1 * k_switch) / (k1 + k_switch)) * (d * d) =
      ((k2 - k1) * (k_switch * k_switch) * (d * d)) /
        ((k2 + k_switch) * (k1 + k_switch)) := by
    rw [heq1, heq2, rat_div_sub_div (Rat.ne_of_gt hden2) (Rat.ne_of_gt hden1)]
    rw [rat_div_eq_div_iff (Rat.ne_of_gt hden12) (Rat.ne_of_gt hden12)]
    grind
  have hnum_pos : 0 < (k2 - k1) * (k_switch * k_switch) * (d * d) :=
    rat_pos_mul3 hdiff_k hkss hdd
  have hquot_pos :
      0 < ((k2 - k1) * (k_switch * k_switch) * (d * d)) /
            ((k2 + k_switch) * (k1 + k_switch)) := by
    rw [Rat.div_def]
    exact Rat.mul_pos hnum_pos (Rat.inv_pos.mpr hden12)
  have hcomp_diff : (1 / k1) - (1 / k2) = (k2 - k1) / (k1 * k2) := by
    rw [rat_div_sub_div (Rat.ne_of_gt hk1) (Rat.ne_of_gt hk2)]
    rw [rat_div_eq_div_iff (Rat.ne_of_gt (Rat.mul_pos hk1 hk2)) (Rat.ne_of_gt (Rat.mul_pos hk1 hk2))]
    grind
  have hcomp_pos : 0 < (k2 - k1) / (k1 * k2) := by
    rw [Rat.div_def]
    exact Rat.mul_pos hdiff_k (Rat.inv_pos.mpr (Rat.mul_pos hk1 hk2))
  have hks_div_lt1 : (k1 * k_switch) / (k1 + k_switch) < k1 := by
    have h1 : k_switch < k1 + k_switch := by grind
    have h2 : k_switch / (k1 + k_switch) < 1 := (rat_div_lt_one_iff hden1).mpr h1
    have h3 := Rat.mul_lt_mul_of_pos_left h2 hk1
    have hrew : k1 * (k_switch / (k1 + k_switch)) = (k1 * k_switch) / (k1 + k_switch) := by
      rw [Rat.div_def k_switch (k1 + k_switch), Rat.div_def (k1 * k_switch) (k1 + k_switch)]
      grind
    rw [hrew, Rat.mul_one] at h3
    exact h3
  have hceil : ((k1 * k_switch) / (k1 + k_switch)) * (d * d) < k1 * (d * d) :=
    Rat.mul_lt_mul_of_pos_right hks_div_lt1 hdd
  refine ⟨hdiff_exact, ?_, ?_, hceil⟩
  · grind
  · grind

/-! ## Theorem 11: Parallel Surface-Loop Redundancy vs. Buried Bottleneck Strut Sensitivity -/

/-- Theorem 11: In a series-parallel elastic conductance network
    `G_eff = (G_bridge * (G_loop1 + G_loop2)) / (G_bridge + G_loop1 + G_loop2)`
    where `G_bridge ≤ G_loop1 + G_loop2` is a single-path buried bottleneck strut in series with
    redundant parallel surface pathways `G_loop1, G_loop2 > 0`:
    (a) Fractional sensitivities satisfy the exact sum rule `S_bridge + S_loop1 + S_loop2 = 1`,
    (b) Bottleneck fractional sensitivity strictly dominates parallel-loop sensitivity (`S_loop1 < S_bridge`), and
    (c) For every finite mutational knockdown `0 ≤ theta < 1`, weakening `G_bridge -> theta * G_bridge`
        degrades end-to-end allosteric conductance strictly more than weakening `G_loop1 -> theta * G_loop1`. -/
theorem parallel_vs_bottleneck_conductance_sensitivity
    (G_bridge G_loop1 G_loop2 theta : Rat)
    (hB : 0 < G_bridge) (hL1 : 0 < G_loop1) (hL2 : 0 < G_loop2)
    (hbot : G_bridge ≤ G_loop1 + G_loop2)
    (hth0 : 0 ≤ theta) (hth1 : theta < 1) :
    S_bridge G_bridge G_loop1 G_loop2 +
        S_loop1 G_bridge G_loop1 G_loop2 +
        S_loop1 G_bridge G_loop2 G_loop1 = 1 ∧
      S_loop1 G_bridge G_loop1 G_loop2 < S_bridge G_bridge G_loop1 G_loop2 ∧
      G_eff (theta * G_bridge) G_loop1 G_loop2 < G_eff G_bridge (theta * G_loop1) G_loop2 := by
  unfold S_bridge S_loop1 G_eff
  have hS : 0 < G_loop1 + G_loop2 := by grind
  have htot : 0 < G_bridge + G_loop1 + G_loop2 := by grind
  have hdenS : 0 < (G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2) :=
    Rat.mul_pos hS htot
  have hdenS_rev : 0 < (G_loop2 + G_loop1) * (G_bridge + G_loop2 + G_loop1) := by
    have h1 : 0 < G_loop2 + G_loop1 := by grind
    have h2 : 0 < G_bridge + G_loop2 + G_loop1 := by grind
    exact Rat.mul_pos h1 h2
  -- (a) Sum rule S_bridge + S_loop1 + S_loop2 = 1
  have hsum :
      (G_loop1 + G_loop2) / (G_bridge + G_loop1 + G_loop2) +
        (G_loop1 * G_bridge) / ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) +
        (G_loop2 * G_bridge) / ((G_loop2 + G_loop1) * (G_bridge + G_loop2 + G_loop1)) = 1 := by
    have hswap :
        (G_loop2 * G_bridge) / ((G_loop2 + G_loop1) * (G_bridge + G_loop2 + G_loop1)) =
          (G_loop2 * G_bridge) / ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) := by
      rw [rat_div_eq_div_iff (Rat.ne_of_gt hdenS_rev) (Rat.ne_of_gt hdenS)]
      grind
    rw [hswap]
    have hrew1 :
        (G_loop1 + G_loop2) / (G_bridge + G_loop1 + G_loop2) =
          ((G_loop1 + G_loop2) * (G_loop1 + G_loop2)) /
            ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) := by
      rw [rat_div_eq_div_iff (Rat.ne_of_gt htot) (Rat.ne_of_gt hdenS)]
      grind
    rw [hrew1]
    have hadd :
        ((G_loop1 + G_loop2) * (G_loop1 + G_loop2)) /
            ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) +
          (G_loop1 * G_bridge) / ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) +
          (G_loop2 * G_bridge) / ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) =
        ((G_loop1 + G_loop2) * (G_loop1 + G_loop2) + G_loop1 * G_bridge + G_loop2 * G_bridge) /
          ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) := by
      simp only [Rat.div_def]
      grind
    rw [hadd, rat_div_eq_one_iff hdenS]
    grind
  -- (b) S_loop1 < S_bridge
  have hs_diff :
      (G_loop1 + G_loop2) / (G_bridge + G_loop1 + G_loop2) -
        (G_loop1 * G_bridge) / ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) =
      ((G_loop1 + G_loop2) * (G_loop1 + G_loop2) - G_bridge * G_loop1) /
        ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) := by
    rw [rat_div_sub_div (Rat.ne_of_gt htot) (Rat.ne_of_gt hdenS)]
    rw [rat_div_eq_div_iff (Rat.ne_of_gt (Rat.mul_pos htot hdenS)) (Rat.ne_of_gt hdenS)]
    grind
  have hnum_s_pos : 0 < (G_loop1 + G_loop2) * (G_loop1 + G_loop2) - G_bridge * G_loop1 := by
    have hle1 : G_bridge * G_loop1 ≤ (G_loop1 + G_loop2) * G_loop1 :=
      Rat.mul_le_mul_of_nonneg_right hbot (by grind)
    have hpos2 : 0 < (G_loop1 + G_loop2) * G_loop2 := Rat.mul_pos hS hL2
    grind
  have hs_quot_pos :
      0 < ((G_loop1 + G_loop2) * (G_loop1 + G_loop2) - G_bridge * G_loop1) /
            ((G_loop1 + G_loop2) * (G_bridge + G_loop1 + G_loop2)) := by
    rw [Rat.div_def]
    exact Rat.mul_pos hnum_s_pos (Rat.inv_pos.mpr hdenS)
  -- (c) Finite knockdown G_eff(theta * B) < G_eff(theta * L1)
  have hthB_nn : 0 ≤ theta * G_bridge := Rat.mul_nonneg hth0 (by grind)
  have hthL1_nn : 0 ≤ theta * G_loop1 := Rat.mul_nonneg hth0 (by grind)
  have hden_kB : 0 < theta * G_bridge + G_loop1 + G_loop2 := by grind
  have hden_kL : 0 < G_bridge + (theta * G_loop1 + G_loop2) := by grind
  have hden_kBL : 0 < (G_bridge + (theta * G_loop1 + G_loop2)) * (theta * G_bridge + G_loop1 + G_loop2) :=
    Rat.mul_pos hden_kL hden_kB
  have hfin_diff :
      (G_bridge * (theta * G_loop1 + G_loop2)) / (G_bridge + (theta * G_loop1 + G_loop2)) -
        ((theta * G_bridge) * (G_loop1 + G_loop2)) / (theta * G_bridge + G_loop1 + G_loop2) =
      (G_bridge * (1 - theta) * (G_loop2 * (G_loop1 + G_loop2) + theta * G_loop1 * (G_loop1 + G_loop2 - G_bridge))) /
        ((G_bridge + (theta * G_loop1 + G_loop2)) * (theta * G_bridge + G_loop1 + G_loop2)) := by
    rw [rat_div_sub_div (Rat.ne_of_gt hden_kL) (Rat.ne_of_gt hden_kB)]
    rw [rat_div_eq_div_iff (Rat.ne_of_gt hden_kBL) (Rat.ne_of_gt hden_kBL)]
    grind
  have h1mth : 0 < 1 - theta := by grind
  have hterm1 : 0 < G_loop2 * (G_loop1 + G_loop2) := Rat.mul_pos hL2 hS
  have hterm2 : 0 ≤ theta * G_loop1 * (G_loop1 + G_loop2 - G_bridge) :=
    Rat.mul_nonneg hthL1_nn (by grind)
  have hbrack_pos : 0 < G_loop2 * (G_loop1 + G_loop2) + theta * G_loop1 * (G_loop1 + G_loop2 - G_bridge) := by
    grind
  have hfin_num_pos :
      0 < G_bridge * (1 - theta) * (G_loop2 * (G_loop1 + G_loop2) + theta * G_loop1 * (G_loop1 + G_loop2 - G_bridge)) :=
    rat_pos_mul3 hB h1mth hbrack_pos
  have hfin_quot_pos :
      0 < (G_bridge * (1 - theta) * (G_loop2 * (G_loop1 + G_loop2) + theta * G_loop1 * (G_loop1 + G_loop2 - G_bridge))) /
            ((G_bridge + (theta * G_loop1 + G_loop2)) * (theta * G_bridge + G_loop1 + G_loop2)) := by
    rw [Rat.div_def]
    exact Rat.mul_pos hfin_num_pos (Rat.inv_pos.mpr hden_kBL)
  refine ⟨hsum, ?_, ?_⟩
  · grind
  · grind

end AllosteryEpistasisIdentifiability

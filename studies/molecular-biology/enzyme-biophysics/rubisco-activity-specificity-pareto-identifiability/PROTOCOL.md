# Pre-Registered Protocol: Rubisco Activity–Specificity Pareto Frontier, Electrostatic Bounds & Sequence Design (v2)

**Author:** Pomirleanu Vlad-Andrei  
**Date:** December 2026  
**Verification Statement & Scope:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## 1. Benchmark Target (FutureHouse Millennium Problem #4)

The target objective requires an enzyme catalyzing ribulose-1,5-bisphosphate (RuBP) carboxylation that simultaneously meets or exceeds:
- **Specificity threshold:** $S_{C/O} \ge S_{C/O}(\text{Galdieria partita})$ (`238` at $25^\circ\text{C}$, Uemura 1997).
- **Turnover threshold:** $k_{\text{cat},C} \ge k_{\text{cat},C}(\text{Zea mays})$ (curated wild-type median `4.1 s^-1` across `use == 1` entries in `DatasetS4`).

---

## 2. Eight Machine-Verified Theorems (`[CONDITIONAL MATH]`)

All eight theorems are derived symbolically in `sympy` (exact symbolic residual `== 0`) and numerically checked across randomized feasible parameter draws:

1. **Theorem 1 (6-State Reversible Markovian Cycle & $^{13}\text{C}$ KIE Identifiability)**
2. **Theorem 2 (LFER Saturating Pareto Ceiling vs Decoupled Collapse)**
3. **Theorem 3 (Screened Multipole Electrostatic Discrimination Bound for $\text{CO}_2$ vs $\text{O}_2$)**
4. **Theorem 4 (Selection–Trade-off Identifiability Bound)**
5. **Theorem 5 (Minimum Free-Energy Gap to Millennium Problem #4 at $25^\circ\text{C}$)**
6. **Theorem 6 (Spin-Forbidden Marcus SET Oxygenation & Monopole-vs-Dipole Decoupling Law):** Shows within the model that monopole potential shifts ($\Delta\Phi$) co-vary $k_{\text{on},O}$ and $k_{\text{on},C}$ positively in the Marcus normal region, whereas zero-monopole dipole/quadrupole shifts ($\Delta\Phi = 0, \Delta E_{\parallel,\text{COO}} > 0$) decouple $\text{CO}_2$ selectivity from $^3\text{O}_2$ single-electron transfer.
7. **Theorem 7 (Dynamic Two-State Open/Closed Loop-6 Conformational Gating Trade-Off):** Derives the exact parametric Pareto slope $d\ln k_{\text{cat},C}^{\text{eff}}/d\ln S_{C/O}^{\text{eff}} < 0$ generated solely by distal hinge modulation of $K_{\text{close}} = e^{-\Delta G_{\text{loop}}/RT}$.
8. **Theorem 8 (Farquhar–von Caemmerer–Berry Leaf-Level $K_C^{\max}$ Feasibility Bound):** Exact analytical maximum allowable $K_C^{\max}$ required for a Millennium Problem #4 enzyme to beat a reference C3 leaf enzyme in net assimilation $A_{\text{net}}$.

---

## 3. Eight Reproducible Modules (`[OBSERVED DATA]` + `[EXPLORATORY SIMULATION]`)

- **Modules 1–5 (v1 core):** Symbolic Theorems 1–5, Global `DatasetS4` kinetics atlas (`211` WT species), `AF_KIE_analysis.xlsx` barrier probes (purified *in vitro* $^{13}\text{C}$ KIE, 2-CABP release, $E_a$, $k_{\text{on},C}/k_{\text{on},O}$ decomposition), `18` biological-assembly `CAP` PDB electrostatics + `1RCX` ground state (chimeric `9Q0R`, `9PVB`, `9PW5` excluded), and `69` paired lab mutants + McDonald 2025 `5C2G` mapping.
- **Module 6 (`module6_spin_loop6_leaf_theorems.py`):** Symbolic + numeric verification of Theorems 6–8, plus a seeded `500`-draw Monte Carlo leaf assimilation ensemble.
- **Module 7 (`module7_dms_8760_and_loop6_dynamics.py`):** Blind validation on `8,760` *Nature* 2025 Prywes et al. DMS mutants (`41586_2024_8455_MOESM4_ESM.csv`) aligned programmatically to `9I27` (`100.00%`, offset `0`), `4` open-vs-closed Loop-6 PDB pairs (`1RCX→8RUC`, `5RUB→9I27`, `1IWA→1BWV`, `1GEH→3A12`), active-site monopole potential $\Phi_{C2}$ across `18` `CAP` assemblies, and extended LOOCV ridge test.
- **Module 8 (`module8_sequence_design_blueprint.py`):** 3D active-site frame superposition mapping `1BWV`, `8BDB`, `8RUC`, and `5C2G` residues onto `9I27` experimental DMS tolerance, evaluating steric clearance, formal charge balance, and `500`-draw MC (`±30%` dielectric/screening) energies across single and charge-balanced double mutants.

---

## 4. Anti-Circularity & Negative-Test Safeguards

1. No theoretical equation is calibrated on held-out clades, mutants, DMS data, or post-2019 benchmarks.
2. All JSON results are written with `allow_nan=False` and verified finite.
3. Negative tests (extended 4-feature LOOCV ridge overfitting on `n=16`, zero `Km < 0.85×` single-mutant winners at high fitness in Prywes 2025, `0/1` Form I Q1 lab mutants, and single-dipole-pair shortfall vs the `1.32–2.33 kJ/mol` gap) are reported transparently.

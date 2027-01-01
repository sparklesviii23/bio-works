# Targeted Protein Degradation (PROTACs & Molecular Glues): Exact 3-Body Hook-Effect Duality, Covalent-Side Asymmetry & Processive Ubiquitination Proofreading Bounds

**Author:** Pomirleanu Vlad-Andrei

> Epistemic Status: Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.
>
> Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## Executive Summary

Heterobifunctional proteolysis-targeting chimeras (PROTACs) and monovalent molecular-glue degraders recruit intracellular E3 ubiquitin ligases (`CRBN`, `VHL`, `cIAP1`, `MDM2`, `DCAF16`) to target proteins, driving polyubiquitination and 26S proteasomal clearance. Unlike classical occupancy-driven 2-body inhibitors, catalytic degraders exhibit non-monotonic 3-body dose responses (the high-concentration Hook collapse), striking covalent-warhead side asymmetry, super-linear kinetic selectivity relative to binary warhead affinity, and high-dose signaling rebound on multifunctional scaffolding proteins.

This repository unifies exact machine-verified algebraic and kinetic bounds (pure Lean 4.36.0 core formalization + SymPy symbolic verification) with a large-scale empirical reanalysis of **63,267 public quantitative records** across `PROTAC-DB` (`15,502` bioactivity/biophysics entries + `3,592` warhead/linker/anchor decompositions), whole-proteome `CRBN`-competition mass spectrometry (`PRIDE PXD084368`, `9,568` protein groups), Dana-Farber Fischer Lab `CRBN` molecular-glue DIA-NN proteomics (`PRIDE PXD072306`, `35,637` precursor rows across `2,515` human gene groups), and an atomic structural audit of **16 RCSB PDB ternary complexes** (`5T35`, `6BOY`, `6BN7`, `6SIS`, `7ZNT`, `7KHH`, `6HAX`, `6HAY`, `6HR2`, `6ZHC`, `6W7O`, `5FQD`, `6H0F`, `6UML`, `5HXB`, `8G46`).

---

## Summary of Machine-Verified Theorems & Empirical Findings

| Pillar | Formal Lean 4 / SymPy Result | Empirical & Structural Counterpart (`[OBSERVED DATA]`) |
| :--- | :--- | :--- |
| **Theorem 1: Conservation-Free 3-Body Elimination** | Exact identity `(Pt - T)(Et - T) * alpha * d = T * (Kp + d)(Ke + d)` without low-receptor approximation (`three_body_elimination_law`). | Zero symbolic residual; max numerical relative error `< 10^-14` across `500` random draws (`results/module1_symbolic_theorems.json`). |
| **Theorem 2: Hook Log-Inversion Duality & Universal Peak** | `phi(Kp*Ke / d) = phi(d)` (`phi_log_inversion_symmetry`) and global minimum `phi >= (sP + sE)^2` iff `d* = sP*sE = sqrt(Kp*Ke)` (`phi_global_min_iff`), reducing `T_max` to an exact 2-body equilibrium with `K_eff = (sP + sE)^2 / alpha`. | Across `PROTAC-DB` (`n = 263`), universal peak scale `sqrt(Kp * Ke)` correlates with cellular `log10(DC50)` at Spearman `rho = 0.498` (`p = 6.31e-18`, Pearson `R^2 = 0.281`), more than doubling explained variance over binary target `Kd` alone (`rho = 0.372`, `R^2 = 0.126`). |
| **Theorem 3: Unconditional High-Dose Hook Collapse** | Under exact 3-species conservation (`Pt`, `Et`, `Dt`), `Dt > Pt + Et` forces `d >= Dt - Pt - Et` and `T <= alpha * Pt * Et / (Kp + Ke + Dt - Pt - Et)` for every finite `alpha > 0` (`unconditional_high_dose_hook_collapse`). | Whole-proteome MS (`PRIDE PXD084368`, `9,568` protein groups, `n = 5`/arm) confirms excess `CRBN` competitor (`lenalidomide`) attenuates `dTAG-13`-induced target depletion by a median of `62.4%` (`Wilcoxon p < 10^-3`). |
| **Theorem 4: Cooperativity Window Expansion** | Strict ternary monotonicity `alpha1 < alpha2 -> T1 < T2` and exact plateau dynamic-range expansion `d1_high / d1_low < d2_high / d2_low` (`cooperativity_window_expansion`). | Within the `VHL-BRD4` congeneric crystal series (`5T35 -> 6SIS -> 7ZNT -> 7KHH`), neo-interface heavy-atom contacts (`112 -> 120 -> 129 -> 141`) track cooperativity (`17.6 -> 20.0 -> 22.0 -> 26.0`, `rho = 1.000`). |
| **Theorem 5: Covalent-Target Trap vs Covalent-E3 Hook Elimination** | Irreversible target-covalent consumption caps `DeltaP / Dt <= 1` while unreacted drug competes at E3 (`covalent_target_stoichiometric_trap`); E3-covalent adduct `E_star` obeys strictly monotonic 2-body saturation (`zero Hook effect`, ceiling `k_cat / k_E3_burnout`, `covalent_e3_hook_elimination`). | 24 h coupled ODE trajectories verify target-covalent `TON_max = 0.969 <= 1.0` with high-dose collapse (`0.6%` at `100 uM`), whereas covalent-E3 (`8G46` `MMH2-DCAF16` archetype) achieves `TON_max = 20.59` and `97.0%` depletion at `100 uM`. |
| **Theorem 6: Processive `N`-Ubiquitin Proofreading** | `N`-step K48 ubiquitin chain assembly commitment `pUbN = (k_ub / (k_ub + k_off / alpha))^N` obeys strict super-linear amplification `(pUbN(a2)/pUbN(a1)) = (pUb1(a2)/pUb1(a1))^N > pUb1(a2)/pUb1(a1)` for all `N >= 2` (`processive_ubiquitin_proofreading_amplification`). | Binary target `Kd` shows null correlation with cellular `Dmax` (`rho = -0.156`, `p = 0.157`, `n = 84`), whereas ternary residence half-life `t1/2` correlates strongly with `DC50` (`rho = -0.609`, `p = 0.0026`) and `Dmax` (`rho = +0.492`, `p = 0.0236`). `Ub4` amplifies `SJF-6683/SJF-6696` selectivity from `1.70x` to `8.28x` (`Dmax` `98.4%` vs `25.1%`). |
| **Theorem 7: Sabatier Catalytic Off-Rate Volcano** | Multi-turnover flux `vTurn(alpha, m+2) = (k_off / alpha) * pUb1(alpha)^(m+2)` attains a unique global maximum at `alpha* = (m + 1) * k_off / k_ub` (`N_ub * k_off / k_ub` for primed + `N_ub` steps) via strict Bernoulli inequality over `Rat`, decaying to `0` as `alpha -> infinity` (`sabatier_catalytic_turnover_volcano`). | Hyper-stabilization (`alpha = 1000` vs `alpha* = 10.0` at `N_ub = 4`) suppresses steady-state catalytic turnover flux by `32.7-fold` due to post-ubiquitination product-release trapping. |
| **Theorem 8: Binary Occupancy Self-Antagonism** | For `d > (Kp + alpha * Et) / eps`, ternary occupancy `[PED]/Pt < eps` while binary occupancy `[PD]/Pt > 1 - eps`, suppressing catalytic-site activity (`< eps`) while distal scaffolding activity rebounds (`> 1 - eps`, `binary_occupancy_self_antagonism`). | At `100 uM` free degrader, binary target engagement reaches `99.1%` (`catalytic residual = 0.01%`), while non-inhibited distal scaffolding output rebounds to `85.3%`. |
| **Theorem 9: Efflux Peak-Shift Invariance & bRo5 Solubility Clipping Wall** | Two-compartment steady-state flux `P_in * f_u * d_ext = (P_in + k_pump) * d_cell` (`R_eff = (P_in + k_pump)/P_in >= 1`) shifts nominal peak to `d_ext* = (R_eff / f_u) * sqrt(Kp * Ke)` while preserving unconstrained `T_max` and `d_high / d_low` (`intracellular_efflux_peak_shift_invariance`); if `(f_u / R_eff) * S_max < d_cell_thresh <= sqrt(Kp * Ke)`, every soluble dose `d_ext <= S_max` clips `T_d < T_thresh` (`bRo5_solubility_efflux_clipping`). | Zero-refit `Caco-2`-calibrated efflux shifting (`5`-fold CV `rho = 0.735, p = 7.2e-11`) on the strictly `Caco-2`-disjoint cohort (`n = 257`) raises explained cellular `log10(DC50)` variance from `R^2 = 0.230` (`Kp`) and `R^2 = 0.286` (`sqrt(Kp*Ke)`) to **`R^2 = 0.387` (`rho = 0.614`)**; across `3,984` degradation records, `Q1 -> Q3` clipping score raises `Dmax < 50%` collapse from `29.8%` (`median Dmax 76.0%`) to `49.2%` (`median Dmax 50.4%`). |
| **Theorem 10: Chameleonic Membrane-Folding Efflux Rescue** | Intramolecular H-bond folding in nonpolar membranes `P_in(K_cham) = P_0 * (1 + gamma * K_cham)` strictly lowers `R_eff(K_cham)` as `K_cham` increases against fixed `k_pump > 0`, lowering extracellular `DC50` while leaving aqueous `(Kp, Ke, alpha)` invariant (`chameleonic_membrane_folding_efflux_rescue`). | Chameleonic PROTACs (`HBD <= 3, N_rot <= 16`) show **`60.6x` lower observed `Caco-2` efflux** (`112.5x -> 1.86x`, `p = 4.3e-4`), **`4.44x` lower cellular `DC50`** (`44.4 -> 10.0 nM`, `p = 6.1e-43`, `n = 2,599`), lower `Dmax < 50%` collapse (`47.2% -> 30.3%`, `p = 1.3e-34`), and **`rho = 0.465`** (`p = 4.2e-131`) across `194` disjoint UniProt scaffolds. |

---

## Repository Layout

- [formal/ProtacHookUbiquitinationBounds.lean](formal/ProtacHookUbiquitinationBounds.lean) — Pure Lean 4.36.0 core formalization of Theorems 1–10 (`16` exported theorems, zero Mathlib imports, zero `sorry`, zero custom axioms).
- [formal/lean-toolchain](formal/lean-toolchain) — Toolchain lock (`leanprover/lean4:v4.36.0`).
- [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) — SymPy exact symbolic & `6,000`-draw numerical verification (`12` theorems) -> [results/module1_symbolic_theorems.json](results/module1_symbolic_theorems.json).
- [src/module2_tpd_datasets_and_validation.py](src/module2_tpd_datasets_and_validation.py) — Live download, SHA-256 caching, and statistical reanalysis of `63,267` `PROTAC-DB` & `PRIDE` records + disjoint-target `GroupKFold` & `1,000`-permutation red-team null -> [results/module2_tpd_datasets_and_validation.json](results/module2_tpd_datasets_and_validation.json).
- [src/module3_pdb_audit.py](src/module3_pdb_audit.py) — Atomic 3D neo-interface, exposed-Lysine, and UniProt truncation audit across `16` RCSB PDB ternary structures -> [results/module3_pdb_audit.json](results/module3_pdb_audit.json).
- [src/module4_kinetic_and_covalent_regimes.py](src/module4_kinetic_and_covalent_regimes.py) — Coupled ODE trajectories for covalent-side asymmetry, `Ub4` proofreading, Sabatier volcano, and scaffolding rebound -> [results/module4_kinetic_and_covalent_regimes.json](results/module4_kinetic_and_covalent_regimes.json).
- [src/module5_efflux_permeability_cellular_rescue.py](src/module5_efflux_permeability_cellular_rescue.py) — Biophysical `Caco-2`/`PAMPA` efflux calibration, zero-refit Theorem 9a cellular `DC50` rescue, `194`-scaffold ablation, and bRo5 `Dmax` clipping wall analysis -> [results/module5_efflux_permeability_cellular_rescue.json](results/module5_efflux_permeability_cellular_rescue.json).
- [src/build_figures.py](src/build_figures.py) — Renders multi-panel figures `F1`–`F6` in `.pdf`, `.svg`, and `.png` inside `figures/`.
- [src/build_explorer.py](src/build_explorer.py) — Generates 100% offline HTML5 interactive simulator [interactive/explorer.html](interactive/explorer.html).
- [paper/protac_glue_hook_ubiquitination_bounds.tex](paper/protac_glue_hook_ubiquitination_bounds.tex) & [paper/protac_glue_hook_ubiquitination_bounds.pdf](paper/protac_glue_hook_ubiquitination_bounds.pdf) — Full LaTeX manuscript and compiled PDF.
- [PROTOCOL.md](PROTOCOL.md) & [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) — Pre-registered analysis protocol, data provenance, and modeling decisions.
- [tests/test_study.py](tests/test_study.py) & [audit/independent_verify.py](audit/independent_verify.py) — End-to-end `pytest` verification and automated epistemic/technical audit gate.
- [run.sh](run.sh) — Single-command reproducible pipeline runner.

---

## End-to-End Reproduction

```bash
bash run.sh
```

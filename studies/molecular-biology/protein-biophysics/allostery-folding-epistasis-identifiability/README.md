# Allosteric Networks vs. Folding-Destabilization Epistasis: Exact MWC Sign-Inversion Identifiability, Dynamic-Range Ceilings & Multi-Domain Biophysical DMS Audit

**Author:** Pomirleanu Vlad-Andrei

**Machine-verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope note:** theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## Executive Summary

1. **`[CONDITIONAL MATH]` Pure Lean 4.36.0 Formalization (`18` Formal Theorems) & Twelve Exact Symbolic Bounds (`residual == 0`, `6,000` numerical draws):**
   - [AllosteryEpistasisIdentifiability.lean](formal/AllosteryEpistasisIdentifiability.lean) compiles cleanly under pure Lean 4.36.0 core (zero external library imports) alongside [module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) (`all_symbolic_residuals_zero = true`).
   - **Theorem 1 (Full-Titration Gauge Collapse):** Across every ligand concentration $[L] > 0$, a 3-state folding-binding isotherm equals $L / (L + K_d(1 + x))$ with invariant $B_{\max} = 1$, rendering pure distal folding perturbations $(K_d, a x)$ indistinguishable from pure binding shifts $(K_d(1+ax)/(1+x), x)$ ($\operatorname{rank}(J) = 1 < 2$).
   - **Theorem 2 ("Fake Allostery" Universal Positivity) vs. Theorems 4 & 5 (Degree-4 MWC Sign-Inversion Separation):** Independent folding destabilizations ($a > 1, b > 1$) satisfy $(1+abx)(1+x) - (1+ax)(1+bx) = x(a-1)(b-1) > 0$, forcing $\Omega_{\mathrm{fold}} > 1$ everywhere in $\mathbb{Q}_{>0}$ with zero sign inversion, whereas a 4-state Monod-Wyman-Changeux (MWC) conformational switch ($0 < c < 1$) obeys the exact degree-4 factorization $(1-c)(a-1)(b-1)L(1 - c a b L^2)$ (both $L^2$ and $L^4$ cancel identically) and inverts double-mutant coupling sign across $L_{\mathrm{crit}} = (c a b)^{-1/2}$.
   - **Theorems 3, 6, 7, 8, 9, 10:** Orthosteric-by-folding cross-cycle multiplicative independence ($\Omega_{\mathrm{cross}} = 1$), MWC dynamic-range ceiling $(1, 1/s^2)$ and switching-amplitude supremum $(1-s)/(1+s)$ at $L^\star = 1/s$, Rubin-Changeux $n$-subunit Hill maximum $1 + (n-1)((1-\sqrt{c})/(1+\sqrt{c}))^2$, single-concentration DMS cliff-to-floor occupancy arch factorization $z(a-1)(b-1)(abz^2 - 1)$, and rank-2 identifiability rescue via paired Abundance + Binding (Theorem 7) or two-background thermodynamic thermometer designs (Theorem 8).
   - **Lean Theorems 10 & 11 (`series_spring_strain_coupling_paradox` & `parallel_vs_bottleneck_conductance_sensitivity`, Table `T11`--`T12`):** In a 2-spring series relay, increasing local packing stiffness $0 < k_1 < k_2$ strictly increases transmitted allosteric strain energy $E_{\mathrm{trans}}(k_1) < E_{\mathrm{trans}}(k_2)$ while strictly decreasing local thermal/crystallographic compliance $1/k_2 < 1/k_1$, mathematically explaining why high-excursion surface loops ($\Delta\mathrm{C}\alpha$ large, $k_{\mathrm{local}} \to 0$) transmit minimal allostery while rigid buried struts maximize force transmission. In a series-parallel conductance relay $G_{\mathrm{eff}} = G_B(G_{L1}+G_{L2})/(G_B+G_{L1}+G_{L2})$ with bottleneck $G_B \le G_{L1}+G_{L2}$, mutating the buried single-path bottleneck bridge strictly dominates mutating redundant parallel surface loops both infinitesimally ($S_{L1} < S_B$) and across every finite knockdown $0 \le \theta < 1$.
2. **`[OBSERVED DATA]` `564,534` Public Biophysical Variant Measurements Audited Across Five Datasets ([module2_dms_allostery_deconvolution.json](results/module2_dms_allostery_deconvolution.json)):**
   - **Paired ddPCA Double-Mutant Deconvolution (`GSE184042`, `GRB2-SH3` `32,258` cycles & `PSD95-PDZ3` `6,459` cycles):** Single-mutant-calibrated zero-refit 3-state thermodynamics lifts out-of-sample double-mutant binding $R^2$ from **`0.571` to `0.825`** ($r = 0.922$) in `GRB2-SH3` and from **`-0.080` to `0.871`** ($r = 0.941$; direct empirical Theorem 7 double-mutant dual-readout inversion `R^2 = 0.839`) in `PSD95-PDZ3`. Deconvolution collapses **`73.8%`** (`GRB2-SH3`, `55.8%` MSE reduction) and **`80.8%`** (`PSD95-PDZ3`, `78.3%` MSE reduction) of apparent $|z| > 2$ distal destabilizing binding epistasis, confirms Theorem 3 cross-cycle independence (`89.6%` and `94.6%` within $2\sigma$), and reproduces Theorem 10's cliff-to-floor sign arch (`84.6%` negative in Q1 to `90.2%` positive in Q4 of `PSD95-PDZ3` while $\Omega_{\mathrm{fold}} > 1$ is `100.0%`).
   - **`200x` Permuted-3D-Distance Adversarial Nulls:** Residual deconvolved epistasis concentrates in direct $<8$ Å 3D contacts in folding-dominated `GRB2-SH3` (`z = +6.51`, `p = 0.0050`), whereas `PSD95-PDZ3` retains a long-range non-contacting sector tail (`z = +1.63`, `p = 0.0647`).
   - **`KRAS` 8-Assay Multi-Effector Allostery Atlas (`Weng et al. Nature 2024`, `29,928` entries):** **`49.8%` to `67.2%`** of apparent distal ($>10$ Å) binding perturbations across seven `KRAS` binding partners (`65.6%` in `RAF1`, `67.2%` in `RALGDS`, `64.8%` in `PIK3CG`) are folding-only artifacts. Deconvolved `RAF1` allostery decays strongly with 3D distance from the Switch-1 interface (`Spearman rho = +0.386`, `z = +5.28`, `200x` null `p = 0.0050`), whereas an **honest negative test on static distal loop excursion** ($\Delta\mathrm{C}\alpha$ at $>10$ Å) gives `rho = -0.182` (`p = 0.0360`), indicating strain transmission across rigid buried central $\beta$-sheet struts rather than flexible surface loops.
   - **`GB1` `149,361`-Variant Multi-Background Thermometer Holdout (`Wu et al. eLife 2016` + `Faure 2022`):** Calibrating strictly on $N_{\mathrm{ham}} \le 2$ (`n = 2,168`, `1.45%` of dataset) and predicting **`147,193` held-out triples and quadruples zero-refit** contrasts Rung 1 WT single-background (`R^2 = 0.035`), Rung 2 linear pairwise without global Boltzmann nonlinearity (`R^2 = -6.822`), Rung 3 cross-study zero-coupling 3-state (`R^2 = 0.665` on `2,091` doubles, `0.259` on `26,019` triples), and Rung 4 two-background global Boltzmann + `<4.5` Å contact energy (**`R^2 = 0.725` on `26,019` triples, `0.531` on `121,174` quadruples, `0.594` across all `147,193` held-out variants**). Destabilized thermometer background `V54G` unmasks cryptic WT-benign folding destabilizers `V39M` (`r1/r0 = 0.302`) and `D40G` (`r1/r0 = 0.328`).
   - **Cell-Free Proteolysis Double Mutants (`Tsuboyama et al. Nature 2023`, `269,516` measurements across `725` grids):** Direct purified folding free energies are additive to **`R^2 = 0.9441`** ($r = 0.9718$, median $|\Delta\Delta\Delta G_{\mathrm{fold}}| = 0.120$ kcal/mol, `91.08% < 0.5` kcal/mol).
3. **`[OBSERVED DATA]` Sixteen-Structure Paired Active ($R$) vs. Inactive ($T$) RCSB PDB Audit ([module3_pdb_audit.json](results/module3_pdb_audit.json)):**
   - Core-anchored Kabsch $\mathrm{C}\alpha$ superposition across `8` canonical paired conformational switches (`6GOD`/`4OBE`, `1BE9`/`1BFE`, `2VWF`/`1GRI`, `1FCC`/`1PGA`, `1HHO`/`1A3N`, `1EFA`/`1LBG`, `1AKE`/`4AKE`, `1PTY`/`1T49`) recovers Switch-2 `E63` (`5.27` Å) in `KRAS`, Bohr salt-bridge `H147/PDB His146` (`3.87` Å) in `Hemoglobin`, LID apex `T149` (`23.47` Å) in `ADK`, and distal-trapped WPD-loop `F182` (`6.12` Å) in `PTP1B`, while flagging `_struct_ref_seq_dif` engineered point mutations on `['1EFA', '1PTY', '2VWF']`.
4. **`[OBSERVED DATA]` Zero-Fit 3D Heavy-Atom Contact-Graph Laplacian Strain Conductance Audit ([module5_contact_network_strain_allostery.json](results/module5_contact_network_strain_allostery.json)):**
   - Across `9` distal/non-orthosteric protein-partner benchmark tracks (`6` `KRAS` partners at $>10$ Å plus `PSD95-PDZ3`, `GRB2-SH3`, and `GB1` at $>5$ Å), static backbone displacement $\Delta\mathrm{C}\alpha$ is negative in **`9/9` tracks** (mean Spearman $\rho = -0.281$; crystal $k_{\mathrm{tert}}$ vs. $\Delta\mathrm{C}\alpha$ $\rho = -0.208, p = 0.00614$), whereas parameter-free 3D heavy-atom contact-graph Laplacian effective conductance $G_{\mathrm{eff}}$ is positive in **`9/9` tracks** (mean $\rho = +0.509$) and exceeds Euclidean proximity ($\bar{\rho} = +0.354$) in **`8/9` tracks**.
   - On distal ($>10$ Å) `KRAS--RAF1` (`n = 115`), zero-fit $G_{\mathrm{eff}}$ reaches **`rho = +0.605` (`AUROC = 0.841`; inactive GDP `4OBE` replication `rho = +0.575`)** vs. `+0.205` Euclidean (`3.0x`) and `-0.323` static $\Delta\mathrm{C}\alpha$, exceeding `200x` Maslov-Sneppen degree-preserving rewired graphs across all **`6/6` `KRAS` partners** (`z = +3.38` to `+4.54, p = 0.0050` on five partners; `z = +1.79, p = 0.0498` on `SOS1`).

---

## Twelve Exact Symbolic & Machine-Verified Theorems `[CONDITIONAL MATH]`

| ID | Theorem | Lean 4.36.0 | SymPy Residual | Draws | Max Num. Error |
| :---: | :--- | :---: | :---: | :---: | :---: |
| `T1` | Full-Titration 3-State Gauge Collapse & Rank-1 Fisher Matrix | Verified | `0` | 500 | `2.22e-16` |
| `T2` | Universal Positivity of $\Omega_{\mathrm{fold}} > 1$ Under Independent Unfolding | Verified | `0` | 500 | `8.88e-16` |
| `T3` | Orthosteric $\times$ Folding Cross-Cycle Multiplicative Independence | Verified | `0` | 500 | `4.44e-16` |
| `T4` | Exact Degree-4 MWC Factorization ($L^2$ and $L^4$ Cancellation) | Verified | `0` | 500 | `1.40e-12` |
| `T5` | Binding-Only MWC vs. Unfolding Sign-Separation ($L_{\mathrm{crit}} = (cab)^{-1/2}$) | Verified | `0` | 500 | `6.66e-16` |
| `T6` | MWC Fold-Change Ceiling $1/s^2$ & Switching Supremum $(1-s)/(1+s)$ | Verified | `0` | 500 | `3.33e-16` |
| `T7` | Dual-Readout $(p_{\mathrm{fold}}, p_{\mathrm{bound}})$ Rank-2 Jacobian & Coupling Isolation | Verified | `0` | 500 | `3.91e-14` |
| `T8` | Two-Background Thermometer Rank-2 Jacobian & $(\beta, a)$ Deconvolution | Verified | `0` | 500 | `6.27e-14` |
| `T9` | Rubin-Changeux Multi-Subunit MWC Hill Supremum ($n = 2, 3, 4$) | SymPy | `0` | 500 | `7.52e-10` |
| `T10` | Single-Concentration DMS Cliff-to-Floor Occupancy Arch Identity | Verified | `0` | 500 | `3.61e-16` |
| `T11` | Series-Spring Strain-Coupling vs. Surface-Loop Excursion Paradox (Lean Thm 10) | Verified | `0` | 500 | `4.44e-16` |
| `T12` | Parallel Loop Redundancy vs. Buried Bottleneck Sensitivity (Lean Thm 11) | Verified | `0` | 500 | `4.44e-16` |

---

## Repository Artifacts

- **Formal Lean 4.36.0 Verification:** [AllosteryEpistasisIdentifiability.lean](formal/AllosteryEpistasisIdentifiability.lean) | [lean-toolchain](formal/lean-toolchain)
- **Analysis Pipeline:** [module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) | [module2_dms_allostery_deconvolution.py](src/module2_dms_allostery_deconvolution.py) | [module3_pdb_audit.py](src/module3_pdb_audit.py) | [module4_generate_figures.py](src/module4_generate_figures.py) | [module5_contact_network_strain_allostery.py](src/module5_contact_network_strain_allostery.py) | [build_explorer.py](src/build_explorer.py)
- **Figures:**
  - [F1: Gauge Non-Identifiability & MWC Sign-Inversion](figures/F1_gauge_nonidentifiability_and_mwc_sign_inversion.png)
  - [F2: Paired ddPCA Double-Mutant Deconvolution](figures/F2_ddpca_double_mutant_deconvolution.png)
  - [F3: KRAS Multi-Effector Allostery Atlas](figures/F3_kras_multi_effector_allostery_atlas.png)
  - [F4: GB1 Thermometer Holdout & Proteolysis Additivity](figures/F4_gb1_thermometer_holdout_and_proteolysis.png)
  - [F5: 16-PDB Paired Conformational Audit](figures/F5_pdb16_paired_conformational_audit.png)
  - [F6: 3D Contact-Graph Laplacian Strain & Bottleneck Conductance](figures/F6_contact_network_strain_allostery.png)
- **Manuscript & Interactive Workbench:** [Compiled Manuscript PDF](paper/allostery_folding_epistasis_identifiability.pdf) | [LaTeX Source](paper/allostery_folding_epistasis_identifiability.tex) | [Offline Interactive Explorer](interactive/explorer.html)
- **Governance & Audit:** [PROTOCOL.md](PROTOCOL.md) | [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) | [test_study.py](tests/test_study.py) | [independent_verify.py](audit/independent_verify.py)

## End-to-End Reproduction

```bash
bash run.sh
```

# Rubisco Activity–Specificity Pareto Frontier, Electrostatic Bounds & Sequence Design (v2)

**Author:** Pomirleanu Vlad-Andrei  
**Paper:** [rubisco_activity_specificity_pareto.pdf](paper/rubisco_activity_specificity_pareto.pdf)  
**Interactive Explorer (100% offline):** [explorer.html](interactive/explorer.html)  
**Protocol:** [PROTOCOL.md](PROTOCOL.md) · **Design Decisions:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)

> **Verification Statement & Scope:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## Core Finding (FutureHouse Millennium Problem #4)

Target: $S_{C/O} \ge 238$ (*Galdieria partita*) and $k_{\text{cat},C} \ge 4.1\,\text{s}^{-1}$ (*Zea mays*).

1. **Hybrid Pareto regime:** A real within-clade catalytic trade-off persists (`γ_within = 0.681`, `p = 2.24e-06`), **yet** Form I hits a sharp saturating ceiling (`k_ceil = 5.49 s^-1`, **`ΔAIC = -41.70`** vs Savir power law), C3 plants sit inside a flat box (`n = 140`, `p = 0.902`), and Form II/III scaffolds operate **4–5× faster**.
2. **3D leaf-level bottleneck (Theorem 8):** Beating Millennium Problem #4 in a C3 leaf requires **`K_C <= 24.4 μM`** (`[24.0, 25.0]`). Keeping *G. partita* `K_C = 6.6 μM` yields **`+148.6%`** leaf gain over spinach; letting `K_C` slip to maize (`31.6 μM`) yields **`-19.4%`**.
3. **Why single mutations rarely win (`Nature` 2025 DMS + `DatasetS4`):** Only `2/69` lab mutants (`2.9%`) reach Q1 (all Form II/III). In `8,760` Prywes 2025 DMS mutants (`457/457` = `100.0%` exact `9I27` alignment), core fitness collapses (`0.005`), `6–12 Å` stays constrained (`0.063`), and **`>12 Å`** opens up (`0.781`), matching McDonald 2025 distal evolved sites (`15.9–20.1 Å`).
4. **Charge-balanced outer-shell stacking (Theorem 6 + Module 8):** Active-site monopole potential $\Phi_{C2}$ (`15 Å`) correlates significantly with $\log k_{\text{on},O}$ (**`r = -0.672`, `p = 0.033`, `ρ = -0.685`**), supporting Marcus SET electrostatic control. Charge-balanced outer-second-shell dipole pairs cancel `ΔΦ_C2` (`< 3.5 kJ/mol`) and deliver `~0.30–0.43 kJ/mol` per pair — implying **`4–6` coordinated dipole pairs** are needed to bridge the `+1.32` to `+2.33 kJ/mol` gap above the species q95 envelope.

---

## 1. Eight Machine-Verified Theorems (`[CONDITIONAL MATH]`)

| Theorem | Exact Analytical Result | Symbolic Residual | Numeric Verification |
|---|---|---|---|
| **Thm. 1** (6-State Cycle & KIE) | $k_{\text{cat},C} = (1/k_3+1/k_7+1/k_{\text{rel}})^{-1}$, $\Delta^{13}\text{C}$ commitment | `0` | max rel err `2.39e-10` (500 draws) |
| **Thm. 2** (LFER Pareto Ceiling) | $k_{\text{ceil}}/[1+(k_{\text{ceil}}/k_{7,0})(S/S_0)^{\beta/\alpha}]$ | `0` | `0/500` violations |
| **Thm. 3** (Screened Multipole) | $U_Q=-\frac{1}{2}Q_{zz}G_{zz}$; pre-TS Boltz. `1.59 kJ/mol` | `0` | bare vs screened grid |
| **Thm. 4** (Selection Confounding) | World A `r=-0.840` vs World B `r=-0.472` | `0` | 200 MC draws |
| **Thm. 5** (Min Free-Energy Gap) | *G. partita*→target `2.33`; *Z. mays*→target `2.76 kJ/mol` | `0` | exact at 25 °C |
| **Thm. 6** (Marcus SET Decoupling) | $\partial\ln k_{\text{on},O}/\partial\ln k_{\text{on},C}\|_\Phi = -e(\lambda+\Delta G)/2\lambda q_{\text{TS}}$ | `0` | `100%` pos. (500 draws) |
| **Thm. 7** (Loop-6 Dynamic Gating) | Two-state $K_{\text{close}}$ trade-off, median $\gamma_{\text{loop}}=1.39$ | `0` | `0/500` violations |
| **Thm. 8** (Farquhar Leaf $K_C^{\max}$) | $K_C^{\max} = 24.40\,\mu\text{M}$ vs C3 spinach | `0` | 500 leaf MC draws |

---

## 2. Global Kinetics Atlas (`[OBSERVED DATA]`)

Dataset: `flamholz/rubisco` `DatasetS4` (`260` paired WT records → **`211`** unique species).

| Clade | Species `n` | $S_{C/O}$ range | $k_{\text{cat},C}$ range | $\gamma$ slope ± SE | Pearson `r` | `p` |
|---|---:|---|---|---|---|---:|
| Form IB: C3 plants | 140 | [77.9, 121.0] | [1.70, 5.80] | +0.032 ± 0.259 | -0.011 | 0.902 |
| Form IB: C4/CAM plants | 30 | [69.9, 107.0] | [2.10, 7.10] | +1.350 ± 0.573 | -0.407 | 0.026 |
| Form ID: Red algae/diatoms | 22 | [57.0, 238.0] | [0.83, 3.70] | +0.605 ± 0.254 | -0.470 | 0.027 |
| Form IB: Cyanobacteria | 8 | [43.0, 82.1] | [2.65, 14.40] | +2.043 ± 0.605 | -0.810 | 0.015 |

- **Direct barrier probes:** Purified *in vitro* $^{13}$C KIE (`39` records → `12` species, `22` whole-cell excluded): $\Delta^{13}\text{C}$ vs $\log_{10}k_{\text{cat},C}$ gives `r = -0.950` (`p = 0.0036`). 2-CABP release (`n=2`): **`+14.72 kJ/mol`** (implied `γ = 0.358`). Arrhenius $E_a$ (`n=2`): **`+20.5 kJ/mol`**. Form I (`n=176`) $k_{\text{on},C}$ vs $k_{\text{on},O}$: **`r = +0.936`** (`88.3% CO2 gain / 11.7% O2 suppression`).

---

## 3. Blind *Nature* 2025 DMS Validation (`8,760` Mutants on `9I27`, `[OBSERVED DATA]`)

Sequence identity vs `9I27` chain A: **`457/457` (`100.00%`, offset `0`)**. Neutral WT-like reference (`n=1393`): `Km_WT = 0.150 mM`, `Vmax_WT = 0.995`. High-confidence kinetic subset (`n=4912`): `Q1 (faster + tighter CO2)` = `397` (`8.1%`), Spearman `Vmax vs Km = -0.760` (`p <1e-300`).

| Structural Shell (`9I27`) | Positions | Mutants | Fitness Median [IQR] | `Km<0.95× & Fit≥0.8` | `Q1 (Vmax>1, Km<0.98)` |
|---|---:|---:|---|---:|---:|
| Active core (<6A) | 10 | 188 | 0.005 [-0.03, 0.03] | 0.0% | 0.0% |
| Loop 6 | 11 | 209 | 0.070 [0.00, 0.81] | 0.0% | 0.0% |
| Second shell (6-12A) | 53 | 1006 | 0.063 [-0.00, 0.49] | 0.7% | 0.4% |
| Distal (>12A) | 383 | 7263 | 0.781 [0.28, 0.94] | 0.8% | 2.0% |

---

## 4. Biological-Assembly 3D Electrostatics & Charge-Balanced Design Blueprint

- **`18/18` WT `CAP` assemblies** dimer-complete & `MG`-present; `17/18` `KCX`-present (caught unmodified `LYS 201` in `1RBL` and `1` sequence discrepancy in `1BWV`); chimeras `9Q0R`, `9PVB`, `9PW5` excluded.
- **Open-to-closed Loop-6 rigidification:** `3/4` real crystal pairs rigidify upon closure (`1RCX→8RUC`: `B_ratio 0.894→0.786`, `dLys6 4.80→2.73 Å`; `1IWA→1BWV`: `1.401→1.154`; `1GEH→3A12`: `1.350→0.952`).
- **Zero-fit shell-radius & monopole checks:** `E∥,COO` vs `log10(S)` rises from `10 Å` (`ρ=+0.347`) → `12 Å` (`ρ=+0.447`) → **`15 Å` (`ρ=+0.565, p=0.023`)**. `Φ_C2 (15 Å)` vs `log k_on,O` hits **`ρ=-0.685` (`p=0.029`, `n=10`)**. Honest negative test: expanding LOOCV ridge to `4` correlated features on `n=16` overfits (`R²=-0.877` vs v1 `0.035`).

| PDB | Form | Charge-Balanced Double Mutant | Add. ΔΔG‡ S (kJ/mol) | Add. ΔΔG‡ kcat (kJ/mol) | Net ΔΦ_C2 (kJ/mol) | Balanced |
|---|---|---|---:|---:|---:|:---:|
| `1BWV` | Form ID | `G-2:Y20D + E:L293K` | -0.418 | +0.405 | +1.1 | Yes |
| `1BWV` | Form ID | `G-2:Y20D + E:I326K` | -0.474 | +0.408 | +0.6 | Yes |
| `1BWV` | Form ID | `E:L293K + G-2:V68E` | -0.205 | +0.409 | +3.4 | Yes |
| `8BDB` | Form ID | `C-2:M26D + O:F314K` | -0.248 | +0.304 | -0.2 | Yes |
| `8BDB` | Form ID | `O:F314K + C-2:V72E` | -0.137 | +0.351 | -2.3 | Yes |
| `8BDB` | Form ID | `O:I329K + C-2:Y23D` | -0.505 | +0.401 | +0.1 | Yes |
| `5C2G` | Form II | `A:Q3R + C:P365E` | +0.426 | -0.279 | -0.2 | Yes |

| PDB | Species | Form | Res (Å) | Muts | D/M/K | $|E|$ (MV/cm) | $E_{\parallel,\text{COO}}$ | `d(Mg–O)` | $S_{C/O}$ |
|---|---|---|---:|---:|:---:|---:|---:|---:|---:|
| `1BWV` | Galdieria partita | Form ID | 2.40 | 1 | Y/Y/Y | 59.0 | -13.2 | 2.30 | 238.0 |
| `8BDB` | Griffithsia monilis | Form ID | 1.70 | 0 | Y/Y/Y | 67.5 | -22.6 | 2.13 | 167.0 |
| `5OYA` | Chaetoceros socialis | Form ID | 1.80 | 0 | Y/Y/Y | 66.1 | -24.2 | 2.19 | 83.5 |
| `5MZ2` | Thalassiosira antarctica | Form ID | 1.90 | 0 | Y/Y/Y | 72.4 | -21.7 | 2.12 | 85.0 |
| `5N9Z` | Thalassiosira hyalina | Form ID | 1.90 | 0 | Y/Y/Y | 70.8 | -23.9 | 2.06 | 97.0 |
| `6FTL` | Skeletonema marinoi | Form ID | 2.60 | 0 | Y/Y/Y | 64.7 | -28.9 | 2.14 | 72.0 |
| `8RUC` | Spinacia oleracea | Form IB | 1.60 | 0 | Y/Y/Y | 66.0 | -16.3 | 2.35 | 93.4 |
| `5IU0` | Arabidopsis thaliana | Form IB | 1.50 | 0 | Y/Y/Y | 68.1 | -26.1 | 2.19 | 105.0 |
| `1WDD` | Oryza sativa | Form IB | 1.35 | 0 | Y/Y/Y | 72.6 | -28.4 | 2.05 | 101.0 |
| `1GK8` | Chlamydomonas reinhardtii | Form IB | 1.40 | 0 | Y/Y/Y | 68.5 | -25.8 | 2.08 | 61.0 |
| `1RBL` | Synechococcus elongatus PCC 6301 | Form IB | 2.20 | 0 | Y/Y/N | 74.6 | -5.3 | 2.41 | 42.0 |
| `3ZXW` | Thermosynechococcus vestitus BP-1 | Form IB | 2.10 | 0 | Y/Y/Y | 64.9 | -25.7 | 2.28 | — |
| `5HQM` | Rhodopseudomonas palustris (Form I) | Form IA/IC | 1.95 | 0 | Y/Y/Y | 77.3 | -32.5 | 2.05 | — |
| `5C2G` | Gallionella sp. GWS1B | Form II | 2.60 | 0 | Y/Y/Y | 58.1 | -28.2 | 2.13 | 10.0 |
| `9I27` | Rhodospirillum rubrum | Form II | 2.30 | 0 | Y/Y/Y | 79.9 | -31.3 | 2.03 | 11.8 |
| `4LF1` | Rhodopseudomonas palustris (Form II) | Form II | 2.38 | 0 | Y/Y/Y | 59.0 | -40.3 | 2.01 | 12.0 |
| `5MAC` | Methanococcoides burtonii | Form II/III | 2.60 | 0 | Y/Y/Y | 88.4 | -31.3 | 1.93 | 1.2 |
| `3A12` | Thermococcus kodakarensis | Form III | 2.30 | 0 | Y/Y/Y | 72.0 | -23.4 | 2.18 | 8.5 |

---

## Reproducibility

```bash
bash run.sh
```

# Rubisco Activity–Specificity Pareto Frontier, Electrostatic Bounds & Sequence Design (v3 — Hostile-Audit Remediated)

**Author:** Pomirleanu Vlad-Andrei  
**Paper:** [rubisco_activity_specificity_pareto.pdf](paper/rubisco_activity_specificity_pareto.pdf)  
**Interactive Explorer (100% offline):** [explorer.html](interactive/explorer.html)  
**Protocol:** [PROTOCOL.md](PROTOCOL.md) · **Design Decisions:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)

> **Verification Statement & Scope:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## Core Findings (FutureHouse Millennium Problem #4, Strict 25 °C & Carbamylated Panel)

Target: $S_{C/O} \ge 238$ (*Galdieria partita*) and $k_{\text{cat},C} \ge 4.1\,\text{s}^{-1}$ (*Zea mays*).

1. **Global Savir power law vanishes at strict `25.0 °C`:** Excluding `4` non-25 °C rows (`A. fulgidus 83 °C`, `T. kodakaraensis 83 °C`, `R. rubrum 30 °C`, `R. palustris 30 °C`) leaves `256` records / **`209`** WT species (`193` strict binomial species). The unadjusted Savir power law (`M1`) collapses completely (`γ = -0.024`, `r = +0.033`, `p = 0.633`), whereas Theorem 2 (`M2`: `k_ceil = 4.11 s^-1`, **`ΔAIC = -22.11`**) and clade+within-clade slope (`M3`: **`γ_within = 0.647`**, **`p = 1.14e-05`**, **`ΔAIC = -155.67`**; binomial check `γ_within = 0.577`, `p = 0.0002`) capture the real within-clade trade-off.
2. **Zero-fit 3D active-site electrostatics jump to `R²_LOOCV = +0.472` once `1RBL` (`KCX=False`) and `83 °C` `3A12` are removed (`n = 14` carbamylated `25 °C` assemblies):** `E∥,COO` (`15 Å`) reaches **`r = +0.708` (`p = 0.0046`)**, **`ρ = +0.648` (`p = 0.012`)**; active-site packing (`n_heavy_6A`) gives **`ρ = -0.589` (`p = 0.027`)**; and LOOCV ridge achieves **`R² = 0.472` (`r = 0.688`, `p = 0.0065`)**.
3. **Hostile-audit retraction of monopole-`k_on,O` correlation:** After excluding non-carbamylated `1RBL` and non-25 °C rows, `Φ_C2 (15 Å)` vs `log k_on,O` (`n = 8`) is **not statistically significant** (`r = -0.344`, `ρ = -0.143`, `p = 0.736`). Theorem 6 unifies the true electrostatic sign (`U = +qΦ`) with shared enolization (`d ln k_on,O / d ln k_on,C | K_enol = 1`), explaining Form I's strong co-variation (`r = +0.936`).
4. **3D leaf-level bottleneck (Theorem 8):** Beating C3 spinach at `(S=238, k_cat=4.1)` requires **`K_C ≤ 24.4 μM`** (`[24.0, 25.0]`), yielding `+148.6%` at *G. partita* `K_C = 6.6 μM` vs `-19.4%` at maize `K_C = 31.6 μM`.
5. **Blind `8,760`-mutant *Nature* 2025 DMS & sign-consistent, `PRO`/`GLY`-protected design blueprint:** Exact `9I27` alignment **`457/457` (`100.00%`, offset `0`)**. Core fitness `<6 Å` = `0.005`, `6–12 Å` = `0.063`, `>12 Å` = `0.781`. Protecting wild-type `PRO`/`GLY` and enforcing the exact Theorem 6 `E∥,COO` sign yields **charge-balanced `Q1_both_gain` dipole pairs** (`net ΔΦ_C2 ∈ [-1.0, +1.1] kJ/mol`) across `1BWV`, `8BDB`, and `8RUC`, delivering `~0.35–0.52 kJ/mol` specificity and `~0.19–0.41 kJ/mol` turnover per pair (implying `4–6` stacked pairs to close the `+1.57` to `+2.33 kJ/mol` gap at `S=238`).

---

## 1. Eight Machine-Verified Theorems (`[CONDITIONAL MATH]`)

| Theorem | Exact Analytical Result | Symbolic Residual | Numeric Verification |
|---|---|---|---|
| **Thm. 1** (6-State Cycle & Dual KIE) | $k_{\text{cat},C}=(1/k_3+1/k_7+1/k_{\text{rel}})^{-1}$; both reverse ($c_r=k_6/k_7$) & forward ($c_f=k_5/k_{-b}$) Northrop KIE | `0` | max rel err `2.39e-10` |
| **Thm. 2** (LFER Pareto Ceiling) | $k_{\text{ceil}}/[1+(k_{\text{ceil}}/k_{7,0})(S/S_0)^{\beta/\alpha}]$ | `0` | `0/500` violations |
| **Thm. 3** (Screened Multipole) | $U_Q=-\frac{1}{2}Q_{zz}G_{zz}$; pre-TS Boltz. `1.59 kJ/mol` | `0` | bare vs screened grid |
| **Thm. 4** (Selection Confounding) | World A `r=-0.840` vs World B `r=-0.472` | `0` | 200 MC draws |
| **Thm. 5** (Min Free-Energy Gap) | *G. partita*→target `2.33`; *Z. mays*→target `2.76 kJ/mol` | `0` | exact at 25 °C |
| **Thm. 6** (Marcus SET & Enolization) | $U=+q\Phi$; $\partial\ln k_{\text{on},O}/\partial E_{\parallel,\text{COO}}<0$, $\partial\ln k_{\text{on},O}/\partial\ln k_{\text{on},C}\|_{K_{\text{enol}}}=1$ | `0` | `100%` normal-region (500 draws) |
| **Thm. 7** (Loop-6 Dynamic Gating) | Two-state $K_{\text{close}}$ trade-off, median $\gamma_{\text{loop}}=1.39$ | `0` | `0/500` violations |
| **Thm. 8** (Farquhar Leaf $K_C^{\max}$) | $K_C^{\max}=24.40\,\mu\text{M}$ vs C3 spinach | `0` | 500 leaf MC draws |

---

## 2. Strict 25 °C Kinetics Atlas & Barrier Probes (`[OBSERVED DATA]`)

| Clade | Species `n` | $S_{C/O}$ range | $k_{\text{cat},C}$ range | $\gamma$ slope ± SE | Pearson `r` | `p` |
|---|---:|---|---|---|---|---:|
| Form IB: C3 plants | 140 | [77.9, 121.0] | [1.70, 5.80] | +0.032 ± 0.259 | -0.011 | 0.902 |
| Form IB: C4/CAM plants | 30 | [69.9, 107.0] | [2.10, 7.10] | +1.350 ± 0.573 | -0.407 | 0.026 |
| Form ID: Red algae/diatoms | 22 | [57.0, 238.0] | [0.83, 3.70] | +0.605 ± 0.254 | -0.470 | 0.027 |
| Form IB: Cyanobacteria | 8 | [43.0, 82.1] | [2.65, 14.40] | +2.043 ± 0.605 | -0.810 | 0.015 |

- **Direct barrier probes:** Purified *in vitro* $^{13}$C KIE (`39` records → `12` species; `22` whole-cell excluded): $\Delta^{13}\text{C}$ vs $\log_{10}k_{\text{cat},C}$ gives `r = -0.950` (`p = 0.0036`, `n = 6`); excluding the `1` flagged legacy entry (*A. nidulans*, Guy 1993) gives **`r = -0.961` (`p = 0.0093`, `n = 5`)**. 2-CABP release (`n=2`): **`+14.72 kJ/mol`**. $E_a$ (`n=2`): **`+20.5 kJ/mol`**. Strict `25 °C` $k_{\text{on},C}$ vs $k_{\text{on},O}$: all WT (`n=181`) **`r = +0.640`** (`74.4% CO2 / 25.6% O2`); Form I (`n=176`) **`r = +0.936`** (`88.3% / 11.7%`).

---

## 3. Blind *Nature* 2025 DMS Validation (`8,760` Mutants on `9I27`, `[OBSERVED DATA]`)

| Structural Shell (`9I27`) | Positions | Mutants | Fitness Median [IQR] | `Km<0.95× & Fit≥0.8` | `Q1 (Vmax>1, Km<0.98)` |
|---|---:|---:|---|---:|---:|
| Active core (<6A) | 10 | 188 | 0.005 [-0.03, 0.03] | 0.0% | 0.0% |
| Loop 6 | 11 | 209 | 0.070 [0.00, 0.81] | 0.0% | 0.0% |
| Second shell (6-12A) | 53 | 1006 | 0.063 [-0.00, 0.49] | 0.7% | 0.4% |
| Distal (>12A) | 383 | 7263 | 0.781 [0.28, 0.94] | 0.8% | 2.0% |

---

## 4. Carbamylated 3D Electrostatics & Charge-Balanced `Q1_both_gain` Blueprint

Excluded from all electrostatic regressions: `1RBL` (`KCX=False`, unmodified `LYS 201`) and chimeras `9Q0R`, `9PVB`, `9PW5`. All `3A12` kinetics matched strictly at `25.0 °C`.

| PDB | Form | Double-Mutant Pair | Class | Add. ΔΔG‡ S | Add. ΔΔG‡ kcat | Net ΔΦ_C2 | Bal. |
|---|---|---|---:|---:|---:|---:|:---:|
| `1BWV` | Form ID | `G-2:Y20D + E:I326K` | Q1_both_gain | +0.473 | +0.407 | +0.6 | Yes |
| `1BWV` | Form ID | `G-2:Y20D + E:L293K` | Q1_both_gain | +0.417 | +0.404 | +1.1 | Yes |
| `8BDB` | Form ID | `C-2:Y23D + O:I329K` | Q1_both_gain | +0.519 | +0.399 | +0.1 | Yes |
| `8BDB` | Form ID | `O:L296K + C-2:Y23D` | Q1_both_gain | +0.483 | +0.396 | +0.6 | Yes |
| `8RUC` | Form IB | `G-2:L107D + G:F394K` | Q1_both_gain | +0.359 | +0.190 | -0.8 | Yes |
| `8RUC` | Form IB | `G-2:L107D + G:I264K` | Q1_both_gain | +0.351 | +0.148 | -1.0 | Yes |
| `5C2G` | Form II | `A:V67E + A:L121D` | Q1_both_gain | +0.338 | +0.053 | -39.7 | No |
| `5C2G` | Form II | `A:Q3D + A:V67E` | Q1_both_gain | +0.373 | +0.228 | -42.2 | No |

| PDB | Species | Form | Res (Å) | Muts | D/M/K | $|E|$ | $E_{\parallel,\text{COO}}$ | `d(Mg–O)` | $S_{C/O}$ (`25 °C`) |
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
| `4LF1` | Rhodopseudomonas palustris (Form II) | Form II | 2.38 | 0 | Y/Y/Y | 59.0 | -40.3 | 2.01 | — |
| `5MAC` | Methanococcoides burtonii | Form II/III | 2.60 | 0 | Y/Y/Y | 88.4 | -31.3 | 1.93 | 1.2 |
| `3A12` | Thermococcus kodakarensis | Form III | 2.30 | 0 | Y/Y/Y | 72.0 | -23.4 | 2.18 | 11.0 |

---

## Reproducibility

```bash
bash run.sh
```
Auto-fetches all public CIFs and `prywes2025_dms.csv` cleanly on a fresh clone.

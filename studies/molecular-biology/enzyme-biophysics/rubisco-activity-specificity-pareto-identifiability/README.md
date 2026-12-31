# Rubisco Activity–Specificity Pareto Frontier, Electrostatic Bounds & Second-Shell Design

**Author:** Pomirleanu Vlad-Andrei  
**Paper:** [rubisco_activity_specificity_pareto.pdf](paper/rubisco_activity_specificity_pareto.pdf)  
**Interactive Explorer (100% offline):** [explorer.html](interactive/explorer.html)  
**Protocol:** [PROTOCOL.md](PROTOCOL.md) · **Design Decisions:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)

> **Verification Statement & Scope:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## Core Finding (FutureHouse Millennium Problem #4)

Target: $S_{C/O} \ge 238$ (*Galdieria partita*) and $k_{\text{cat},C} \ge 4.1\,\text{s}^{-1}$ (*Zea mays*).

The empirical Rubisco landscape reflects a **hybrid regime**: a real within-clade catalytic trade-off persists after removing phylogenetic intercepts, **yet** Form I enzymes hit a sharp saturating ceiling rather than a single global Savir power law, C3 plants remain clustered inside a narrow evolutionary box, Form II/III scaffolds operate **4–5× faster** than the Form I ceiling, and the excess free-energy gap above the species-level 95th-percentile envelope at $S_{C/O} = 238$ is only **`+1.32` to `+2.33` kJ/mol** (`0.32–0.56` kcal/mol).

---

## 1. Five Machine-Verified Theorems (`[CONDITIONAL MATH]`)

- **Theorem 1 (6-State Reversible Markovian Cycle & $^{13}$C KIE):** Exact symbolic residuals `0` for $S_{C/O}$, $k_{\text{cat},C}$, $k_{\text{on},C}$, and $\Delta^{13}\text{C}_{\text{obs}}-1=(\Delta^{13}\text{C}_{\text{int}}-1)/(1+c_f)$; max relative error across `500` random draws is `2.39e-10`.
- **Theorem 2 (LFER Saturating Pareto Ceiling):** Exact closed form $k_{\text{cat},C}^{\max}(S) = k_{\text{ceil}} / [1 + (k_{\text{ceil}}/k_{7,0})(S/S_0)^{\beta/\alpha}]$ with strict log-log concavity (`0/500` violations) and exact collapse to a flat ceiling as $\beta \to 0$.
- **Theorem 3 (Screened Multipole Discrimination Bound):** Symbolic quadrupole identity residual `0` (`U_Q = -1/2 Q_zz G_zz`). An unscreened bare `Mg2+ (+2e)` monopole at `3.0 Å` (`ε=4`) yields `24.52 kJ/mol`, demonstrating why single-ion cartoons overpredict selectivity. Once ligand screening (`q_eff = +0.50e`) and room-temperature Boltzmann averaging are applied, pre-TS multipoles yield only `1.59 kJ/mol` ($S_{\max} = 1.90$), far below maize (`10.81 kJ/mol`) and *G. partita* (`13.57 kJ/mol`).
- **Theorem 4 (Selection–Trade-off Identifiability):** Across `200` seeded Monte Carlo draws, *World A* (hard wall) yields median $r = -0.840$ (`[-0.870, -0.808]`) while *World B* (zero hard wall, pure niche selection) still yields median $r = -0.472$ (`[-0.537, -0.408]`, within-niche slope `-0.14`), confirming that pooled correlation alone cannot identify a hard physical wall.
- **Theorem 5 (Minimum Free-Energy Gap at 25 °C):** From *G. partita* ($S=238, k_{\text{cat}}=1.6$) to target ($k_{\text{cat}}=4.1$) requires **`2.33 kJ/mol`** (`0.56 kcal/mol`); from *Z. mays* ($S=78.3$) to $S=238$ requires **`2.76 kJ/mol`** (`0.66 kcal/mol`).

---

## 2. Global Kinetics Atlas & Rival Model Comparison (`[OBSERVED DATA]`)

Dataset: `flamholz/rubisco` `DatasetS4` (`523` rows, `470` QC `use == 1`, **`260`** paired WT records collapsed to **`211`** unique species).

- **Savir power law (`M1`):** $\gamma = 0.129$, $r = -0.200$, `AIC = -713.38`.
- **Theorem 2 saturating ceiling (`M2`):** $k_{\text{ceil}} = 5.49\,\text{s}^{-1}$, $S^* = 114.4$, $\gamma = 2.047$, **`ΔAIC = -41.70`** vs `M1`.
- **Clade + within-clade slope (`M3`):** $\gamma_{\text{within}} = 0.681$ (`partial p = 2.24e-06`), **`ΔAIC = -138.23`** vs `M1`, **`ΔAIC = -21.55`** vs clade intercepts alone.
- **Post-2019 *Gallionella* sp. GWS1B blind check (`Davidi 2020` / `McDonald 2025`):** Reported $k_{\text{cat},C} = 25.8\,\text{s}^{-1}$ at $S_{C/O} \approx 10$ vs predictions: Savir `4.30`, Theorem 2 `5.45`, Form I only `4.30\,\text{s}^{-1}$.

| Clade | Species `n` | $S_{C/O}$ range | $k_{\text{cat},C}$ range | $\gamma$ slope ± SE | Pearson `r` | `p` |
|---|---:|---|---|---|---|---:|
| Form IB: C3 plants | 140 | [77.9, 121.0] | [1.70, 5.80] | +0.032 ± 0.259 | -0.011 | 0.902 |
| Form IB: C4/CAM plants | 30 | [69.9, 107.0] | [2.10, 7.10] | +1.350 ± 0.573 | -0.407 | 0.026 |
| Form ID: Red algae/diatoms | 22 | [57.0, 238.0] | [0.83, 3.70] | +0.605 ± 0.254 | -0.470 | 0.027 |
| Form IB: Cyanobacteria | 8 | [43.0, 82.1] | [2.65, 14.40] | +2.043 ± 0.605 | -0.810 | 0.015 |

---

## 3. Direct Thermodynamic Barrier Probes (`[OBSERVED DATA]`)

- **Purified *in vitro* $^{13}$C KIE (`AF_KIE_analysis.xlsx`, `39` records → `12` species; `22` whole-cell records excluded):** $\Delta^{13}\text{C}$ vs $\log_{10} k_{\text{cat},C}$ gives **$r = -0.950$ (`p = 0.0036`, $n=6$)**; vs $\log_{10} S_{C/O}$ gives $r = +0.586$ (`p = 0.127`, Spearman $\rho = +0.683$, $n=8$).
- **2-CABP release barrier (`n=2` pair):** *R. rubrum* (`1.4 d`) vs *S. oleracea* (`530.0 d`) corresponds to **`+14.72 kJ/mol`** tighter transition-state-analog binding, yielding empirical $\alpha = 0.320$, $\beta = 0.114$, and implied $\gamma = 0.358$.
- **Arrhenius $E_a(k_{\text{cat},C})$ (`n=2` pair):** *Synechococcus* PCC 6301 (`48.1 kJ/mol`) vs *S. oleracea* (`68.6 kJ/mol`), **`ΔEa = +20.5 kJ/mol`**.
- **Exact $k_{\text{on},C}$ vs $k_{\text{on},O}$ variance decomposition (with partial-identification bounds):** Across all `n=183` WT species, $r(\log k_{\text{on},C}, \log k_{\text{on},O}) = +0.552$ (Shapley share: **`49.0%`** $\text{CO}_2$ gain vs **`51.0%`** $\text{O}_2$ suppression; partial-id $\text{CO}_2$ interval `[49.0%, 110.5%]`). Within Form I (`n=176`), $r = +0.936$ (Shapley share: **`88.3%`** $\text{CO}_2$ gain vs **`11.7%`** $\text{O}_2$ suppression).

---

## 4. Biological-Assembly 3D Active-Site Electrostatics (`[OBSERVED DATA]`)

- **Panel audit:** `18` WT transition-state (`CAP`) biological-assembly structures spanning Forms ID, IB, IA/IC, II, II/III, and III, plus `1RCX` (unactivated RuBP ground state). **`18/18`** satisfy `L2` dimer neighbor completeness (`>=2` protein chains within `6.5 Å`), **`18/18`** contain catalytic `MG`, and **`17/18`** contain carbamylated `KCX` (automated audit detected unmodified `LYS 201` in `1RBL` and `1` sequence discrepancy in `1BWV`). Chimeric `At-rbcL + heterologous-rbcS` structures `9Q0R`, `9PVB`, and `9PW5` were excluded.
- **Ground-state to transition-state closure (`1RCX` → `8RUC`):** Total active-site field $|\mathbf{E}|$ jumps from **`29.7` → `66.0` MV/cm** while Loop 6 `Lys(NZ)–O(carb)` closes from **`3.20` → `2.73` Å**.
- **Zero-fit shell-radius sensitivity ($E_{\parallel,\text{COO}}$ vs $\log_{10} S_{C/O}$, $n=16$):** Expanding the Coulomb shell from `10 Å` (`ρ = +0.347`, `p = 0.188`) → `12 Å` (`ρ = +0.447`, `p = 0.083`) → **`15 Å` (`ρ = +0.565`, `p = 0.023`)** raises correlation monotonically, whereas dropping polar dipoles (`monopole_only`) degrades `ρ` to `+0.356` (`p = 0.176`). Static point-charge LOOCV ridge remains modest (`r = 0.456`, `p = 0.076`, $R^2_{\text{LOOCV}} = 0.035$), indicating dynamic/quantum polarization matters beyond static X-ray coordinates.

| PDB | Species | Form | Res (Å) | Muts | Dimer/MG/KCX | $|E|$ (MV/cm) | $E_{\parallel,\text{COO}}$ | `d(Mg–O)` (Å) | $S_{C/O}$ |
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

## 5. Mutational Trajectories, Post-2019 Blind Check & Second-Shell Design (`[OBSERVED DATA]` + `[EXPLORATORY SIMULATION]`)

- **Real lab mutants (`DatasetS4`, `n=69` paired, `52` same-study):** `Q1 (+S, +kcat)` = **`2` (`2.9%`)**, `Q2 (-S, +kcat)` = `15`, `Q4 (+S, -kcat)` = `12`, `Q3 (-S, -kcat)` = **`40` (`58.0%`)**. Both `Q1` mutants occur in low-$S$ Form II/III scaffolds (*R. rubrum* `RrCt` chimera; *M. burtonii* `E138V`).
- **McDonald 2025 (`PNAS`, `PMC12260525`) evolved GWS1B mutations mapped on `5C2G`:** `T29A` = **`20.10 Å`**, `E40K` = **`15.91 Å`**, `R337C` = **`18.59 Å`** from `CAP` (all distal `>15 Å` from the catalytic center).
- **Rank-stable orthogonal second-shell sites (`500` MC draws, `±30%` dielectric/charge + `0.25 Å` jitter):** Convergent homologous residues (`GLN401/404`, `GLY171/175`, `THR391`) rank at the top with **`97–100%`** Top-15 stability and opposite-sign decoupling across `5C2G`, `8BDB`, and `1BWV`.

| PDB | Form | Residue | Min Dist (Å) | Orthogonal Score [p5, p95] | Sign Coupling | Top-15 Stability |
|---|---|---|---:|---|---|---:|
| `5C2G` | Form II | `C:THR391` | 6.98 | 2.03 [1.38, 2.80] | Opposite | 100% |
| `5C2G` | Form II | `C:GLY162` | 10.92 | 1.49 [0.94, 2.21] | Same | 97% |
| `5C2G` | Form II | `A:GLU48` | 4.95 | 1.48 [1.09, 2.00] | Opposite | 99% |
| `8RUC` | Form IB | `G:CYS172` | 8.38 | 1.70 [1.14, 2.30] | Same | 100% |
| `8RUC` | Form IB | `G-2:VAL124` | 8.64 | 1.68 [1.11, 2.59] | Same | 100% |
| `8RUC` | Form IB | `G:PHE402` | 8.54 | 1.60 [1.04, 2.44] | Same | 99% |
| `8BDB` | Form ID | `O:GLN404` | 6.96 | 1.66 [1.23, 2.18] | Opposite | 100% |
| `8BDB` | Form ID | `O:GLY175` | 10.52 | 1.65 [1.01, 2.55] | Opposite | 99% |
| `8BDB` | Form ID | `O:ALA176` | 8.17 | 1.58 [1.11, 2.20] | Same | 99% |
| `1BWV` | Form ID | `E:GLN401` | 6.52 | 1.69 [1.20, 2.23] | Opposite | 100% |
| `1BWV` | Form ID | `E:GLY171` | 10.29 | 1.61 [1.01, 2.36] | Opposite | 99% |
| `1BWV` | Form ID | `E:GLY380` | 5.16 | 1.61 [1.12, 2.25] | Opposite | 100% |

---

## Reproducibility

```bash
bash run.sh
```

Includes symbolic checks (`sympy`), empirical regression/bootstrap checks, `pytest -q`, and the strict epistemic audit gate (`audit/independent_verify.py`).

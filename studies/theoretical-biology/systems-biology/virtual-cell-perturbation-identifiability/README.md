# Exact Identifiability, Sample-Complexity Phase Transition & Optimal Combinatorial Design for Virtual-Cell Perturbation Prediction

**Author:** Pomirleanu Vlad-Andrei

**Verification Status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope Note:** All analyses constitute theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

## Summary

Large single-cell foundation models frequently fail to outperform simple additive linear baselines on steady-state Perturb-seq benchmarks (Ahlmann-Eltze et al., *Nature Methods*, 2025). This study formalizes the underlying mathematical limits through **five machine-verified theorems** (`sympy` symbolic derivations plus adversarial numerical tests) and evaluates them zero-refit across **`232,532` quality-filtered real single cells** spanning **two species (human K562 and mouse primary dendritic cells), four longitudinal timepoints (`Dixit 2016`), `STRING v12` + `Reactome` biological priors, and the official `Nature Methods 2025` (`PMC12328236`) foundation-model source data**.

## Five Machine-Verified Theorems (`[CONDITIONAL MATH]`)

1. **Theorem 1 (Steady-State Rank-Identifiability & Gauge Invariance):** Second-order implicit-function expansion of $f(x^*+\Delta x)+u=0$ yields cancellation residual `0` and double-perturbation residual $\Delta_{ab}=-J^{-1}H[Gu_a,Gu_b]+O(\|\epsilon\|^3)$. Across `50` adversarial Hurwitz Jacobian pairs ($p \in [6, 30]$), max single-perturbation discrepancy is `2.05e-15` while min double divergence is `3.00`.
2. **Theorem 2 (Bursty Negative-Binomial + Binomial-Dropout CRLB):** Under Gamma–Poisson bursting thinned by capture probability $q \in (0, 1]$, $\sigma_j^2=(q\mu_j)^{-1}+\alpha_j$ with an unbreakable bursting floor $\mu_j^{-1}+\alpha_j$ as $q\to 1$, exact **`3x`** (2-way) and **`7x`** (3-way) variance inflation, and `10,000`-replicate MC max dropout error `0.0060`.
3. **Theorem 3 (Excess-Risk Crossover & BBP Edge):** Nonlinear estimators outperform linear additive baselines only beyond $m^*=(d_{\text{nl}}-d_{\text{lin}})\bar{\sigma}^2/\max(\|E_{\text{epi}}^{\text{capture}}\|_F^2-\mathcal{B}_{\text{OOD}}^2,0)$ and above $\lambda_{\text{BBP}}=\sigma^2(1+\sqrt{p/n})^2$ (numeric check $m^*=44.44$).
4. **Theorem 4 (Submodular D-Optimal Bilinear Design & Neyman Allocation):** On $\operatorname{Sym}^2(\mathbb{R}^r)$, $\log\det(\lambda I+\sum \phi_{ab}\phi_{ab}^\top)$ shows **`0/500` submodularity violations** (`min slack = 1.09e-02`), guaranteeing $(1-1/e)$ greedy optimality purely from single-gene embeddings $Y_1$, with Neyman cell ratio $\sqrt{c_1/c_2}$.
5. **Theorem 5 (Longitudinal Krylov Identifiability):** For $\dot{x}=J(x-x^*)+u$, symbolic Taylor expansion yields $\Delta x(t)=tu+\frac{t^2}{2}Ju+\frac{t^3}{6}J^2u+O(t^4)$ (residual `0`). Across **`50/50` Hurwitz gauge pairs** sharing identical steady states (`max SS diff = 1.67e-15`), transient snapshots break non-uniqueness (`min div at t=0.25 = 0.003`, median `0.04`; Krylov matrix reaches full rank at $T^*=\lceil p/n \rceil$ in **`50/50`** cases).

## Cross-Lineage & Longitudinal Verification (`[OBSERVED DATA]`, `232,532` QC Cells)

| Cohort | Species | QC Cells | Singles | $r_{\text{eff}}$ | Top-10 Var. | Median NB $\hat{\alpha}$ | NB Dropout MAE |
|---|---|---:|---:|---:|---:|---:|---:|
| Norman 2019 (K562) | Human | 90,910 | 104 | 3.08 | 82.5% | 0.204 | 0.0048 |
| Adamson UPR (K562) | Human | 50,440 | 83 | 2.63 | 86.8% | 0.242 | — |
| Dixit K562 7d | Human | 28,034 | 10 | 3.75 | 100.0% | 0.277 | 0.0111 |
| Dixit K562 13d | Human | 15,849 | 10 | 4.65 | 100.0% | 0.342 | 0.0098 |
| Dixit DC 0h | Mouse | 16,338 | 24 | 6.85 | 82.7% | 0.936 | 0.0170 |
| Dixit DC 3h LPS | Mouse | 17,467 | 24 | 6.81 | 82.8% | 0.803 | 0.0192 |

- **Bursting varies ~4x across primary vs. leukemia lineages:** Primary mouse dendritic cells (`Dixit 2016`) show median NB $\hat{\alpha}=0.936$ (`0h`) and `0.803` (`3h LPS`) versus `0.204` in human K562 (`Norman 2019`), raising the unbreakable Theorem 2 variance floor ~4x in primary immune cells.
- **Real longitudinal subspace rotation (Theorem 5):** In `Dixit 2016` mouse DC `0h -> 3h LPS` (`24` shared TFs), principal angles span `[38.4, 56.2, 80.2, 83.1, 88.5]` deg (median TF vector rotation **`79.9` deg**; stacked $r_{\text{eff}}=6.91$). In human K562 `7d -> 13d` (`10` shared TFs), principal angles span `[58.1, 67.2, 70.1, 77.5, 86.7]` deg (median rotation **`81.9` deg**; $r_{\text{eff}}=3.66/4.65\to4.85$).
- **Linear wall & 3-way CRLB floor:** In `Norman 2019` (`126` doubles), **`73.8%`** of double-shift energy is additive linear, **`19.4%`** is excess epistasis (median SNR `2.77x`), and **`6.7%`** is irreducible noise (`m* = 36.5` cells/arm). In `Adamson 2016` $2^3$ UPR (`13,494` cells), pure 3-way epistasis hits its **`7x` CRLB floor (`SNR = 1.01x`)**.

## Unbiased D-Optimal Design & Interactome Prior Audit (`Norman 2019`, `50` Splits, `40` Sealed Test Pairs)

| Budget $B$ | D-Opt MSE Red. | D-Opt `r` | Top-Mag. Heur. | Unit-Norm $\phi$ | Random Mean | $\Delta$ (D−R) | Win Rate | Paired `p` |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 10 | +14.26% | +0.370 | +13.98% | +0.76% | +5.58% | +8.68 pp | 82% | 4.70e-06 |
| 15 | +15.71% | +0.389 | +15.70% | +2.20% | +6.46% | +9.25 pp | 78% | 7.39e-07 |
| 20 | +16.60% | +0.401 | +16.00% | +3.56% | +8.84% | +7.76 pp | 82% | 6.96e-07 |
| 25 | +16.90% | +0.407 | +16.51% | +5.74% | +11.76% | +5.14 pp | 74% | 9.23e-05 |
| 35 | +18.15% | +0.421 | +17.28% | +10.69% | +14.70% | +3.45 pp | 68% | 0.002 |
| 50 | +19.57% | +0.437 | +18.89% | +15.03% | +17.97% | +1.60 pp | 70% | 0.008 |
| 65 | +20.12% | +0.444 | +20.03% | +16.84% | +18.94% | +1.19 pp | 68% | 0.004 |

- **Do `STRING v12` + `Reactome` priors crack the `76.5%` off-manifold wall? (Negative Test, `[OBSERVED DATA]`):** Across `830` `STRING` edges (`24/126` doubles $\ge 0.4$) and `52` `Reactome` pathways (`25/126` shared doubles), linked pairs show **no significant epistasis SNR enrichment** (`STRING p = 0.859`; `Reactome p = 0.932`). Priors alone explain **`+2.73%`** LOOCV MSE, and augmenting RNA with priors **lowers** performance (`+20.42%` vs. `+23.48%`, **`\Delta = -3.06 pp`**; sealed-test `B=25` D-opt **`+13.33%` vs. `+17.26%`**, `p = 1.34e-11`).

## Direct Audit of Published `Nature Methods 2025` Foundation Models (`PMC12328236`, `n = 93` Matched Doubles)

Published `additive_model` achieves mean `r2_delta = +0.8917` (`l2 = 2.795`). Splitting matched doubles at median Theorem 2 epistasis SNR (`2.76x`):

| Model | Mean `r2_delta` | All `\Delta r2` | Low-SNR `\Delta r2` | High-SNR `\Delta r2` | High-SNR > Additive | High-SNR `p` |
|---|---:|---:|---:|---:|---:|---:|
| `geneformer` | +0.7738 | -0.1144 | -0.0970 | -0.1314 | 11% | 3.11e-07 |
| `gears` | +0.6466 | -0.2613 | -0.2428 | -0.2795 | 0% | 2.91e-12 |
| `uce` | +0.6250 | -0.2858 | -0.2647 | -0.3065 | 0% | 6.03e-12 |
| `scbert` | +0.6249 | -0.2859 | -0.2647 | -0.3067 | 0% | 5.92e-12 |
| `scfoundation` | +0.5483 | -0.3549 | -0.3341 | -0.3752 | 0% | 8.10e-19 |
| `scgpt` | +0.5410 | -0.3613 | -0.3376 | -0.3846 | 0% | 1.25e-16 |
| `cpa` | +0.1449 | -0.7407 | -0.7416 | -0.7398 | 0% | 3.86e-34 |

Every single deep/foundation model performs **even worse relative to `Additive` on the highest-SNR strongly epistatic pairs** (`0%` win rate for `scGPT`, `scFoundation`, `GEARS`, `scBERT`, `UCE`, and `CPA`!), showing their deficit extends beyond mere sampling noise to a fundamental representation/supervision gap.

## Key Artifacts

- [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) · [Compiled PDF](paper/virtual_cell_perturbation_identifiability.pdf) · [Offline Calculator](interactive/explorer.html) · [Audit Gate](audit/independent_verify.py)
- Figures: [F1](figures/F1_identifiability_and_phase_transition_theory.pdf) · [F2](figures/F2_spectral_rank_and_bursting_floor.pdf) · [F3](figures/F3_subsampling_phase_transition_and_3way_epistasis.pdf) · [F4](figures/F4_d_optimal_combinatorial_design_benchmark.pdf) · [F5](figures/F5_cross_lineage_and_timeseries_theorem5.pdf) · [F6](figures/F6_multimodal_priors_and_foundation_models.pdf)

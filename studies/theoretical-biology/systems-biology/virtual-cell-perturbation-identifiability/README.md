# Exact Identifiability, Sample-Complexity Phase Transition & Optimal Combinatorial Design for Virtual-Cell Perturbation Prediction

**Verification Status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope Note:** All analyses constitute theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

## Summary

Large single-cell foundation models frequently fail to outperform simple additive linear baselines on steady-state Perturb-seq benchmarks (Ahlmann-Eltze et al., *Nature Methods*, 2025). This study formalizes the underlying mathematical bottleneck through four machine-verified theorems (`sympy` symbolic derivations plus adversarial numerical tests) and evaluates them zero-refit across **`154,844` quality-filtered real human Perturb-seq cells** spanning three NCBI GEO datasets (`Norman 2019` `GSE133344`, `Adamson 2016 Epistasis` `GSM2406677`, and `Adamson 2016 UPR` `GSM2406681`).

## Four Machine-Verified Theorems (`[CONDITIONAL MATH]`)

1. **Theorem 1 (Steady-State Rank-Identifiability & Gauge Invariance):** From steady-state equilibrium $f(x^* + \Delta x) + u = 0$, symbolic second-order implicit-function expansion yields exact cancellation residual `0` and combinatorial double-perturbation residual $\Delta_{ab} = -J^{-1}H[Gu_a, Gu_b] + O(\|\epsilon\|^3)$. Across `50` adversarial Hurwitz Jacobian pairs ($p \in [6, 30]$), distinct Jacobians yield identical single-perturbation responses to `2.05e-15`, and off-diagonal quadratic epistasis tensors remain invisible to all $n = p$ single perturbations while diverging by at least `3.00` on doubles.
2. **Theorem 2 (Bursty Negative-Binomial + Binomial-Dropout CRLB & Fano Bound):** Under Gamma–Poisson bursting thinned by capture probability $q \in (0, 1]$, relative variance obeys $\sigma_j^2 = (q\mu_j)^{-1} + \alpha_j$ with an unbreakable bursting floor $\mu_j^{-1} + \alpha_j$ as $q \to 1$. Combinatorial epistasis contrasts suffer an exact **`3x`** variance inflation (2-way) and **`7x`** inflation (3-way) relative to single-gene shifts. Across `10,000`-replicate Monte Carlo thinned-NB checks, maximum dropout error is `0.0060`.
3. **Theorem 3 (Excess-Risk Crossover & BBP Spectral Edge):** Nonlinear estimators outperform additive linear baselines only beyond $m^* = (d_{\text{nl}} - d_{\text{lin}})\bar{\sigma}^2 / \max(\|E_{\text{epi}}^{\text{capture}}\|_F^2 - \mathcal{B}_{\text{OOD}}^2, 0)$ and above the Marchenko–Pastur/BBP edge $\lambda_{\text{BBP}} = \sigma^2(1 + \sqrt{p/n})^2$ (symbolic verification exact; numeric test $m^* = 44.44$).
4. **Theorem 4 (D-Optimal Submodular Bilinear Tensor Design & Neyman Allocation):** On $\operatorname{Sym}^2(\mathbb{R}^r)$, $F(\mathcal{D}) = \log\det(\lambda I + \sum \phi_{ab}\phi_{ab}^\top)$ exhibits **`0/500` submodularity violations** (`min slack = 1.09e-02`), guaranteeing $(1 - 1/e)$ greedy optimality purely from single-gene embeddings $Y_1$ (zero peeking at double outcomes), with symbolic Neyman allocation ratio $\sqrt{c_1/c_2}$.

## Real Human Perturb-Seq Verification (`[OBSERVED DATA]`)

- **Low-rank single-perturbation spectra:** `Norman 2019` (`n = 90,910` cells, `104` singles, `134` doubles) exhibits participation-ratio effective rank **`3.08`** (BBP rank `74`, top 10 components explain **`82.5%`**); `Adamson 2016 UPR` (`n = 50,440` cells, `83` singles) exhibits effective rank **`2.63`** (BBP rank `45`, top 10 **`86.8%`**).
- **Real K562 dropout & bursting floor:** Across `1,524` expressed genes in `Norman 2019` control cells (median raw UMI `2.48`, median dropout `13.6%`, median NB $\hat{\alpha} = 0.204$, p90 `0.602`), the Theorem 2 Gamma–Poisson curve lowers dropout MAE by **`7.7x`** (`0.0367` Poisson -> **`0.0048`** NB).
- **Exact decomposition of the linear wall (`Norman 2019`, `126` valid doubles):** Additive linear prediction cuts double-shift MSE by **`73.8%`** over zero-shift mean (`mean r = 0.894`). Total double-shift energy splits into **`73.8%`** additive linear shift, **`19.4%`** excess non-additive epistasis, and **`6.7%`** irreducible sampling noise (median SNR `2.77x`; `100.0% > 1.0x`, `77.0% > 2.0x`, `98.4%` FDR `< 0.05`). Zero-refit Theorem 3 predicts crossover **`m* = 36.5` cells/arm** ($r=10$, $\dim\operatorname{Sym}^2 = 55$).
- **Higher-order 3-way epistasis hits the `7x` CRLB floor:** In the full $2^3$ `ATF6 x PERK x IRE1` factorial CRISPRi dataset (`GSM2406677`, `n = 13,494` cells), 2-way interactions span `ATF6+PERK (3.6x)`, `ATF6+IRE1 (1.5x)`, `IRE1+PERK (1.3x)`, while the pure 3-way interaction hits its theoretical **`7x`** CRLB noise floor at **`SNR = 1.01x`** (additive 1-way `r = 0.946` -> `r = 0.977` with 2-way interactions).

## Unbiased Common-Test-Set Theorem 4 Benchmark (`Norman 2019`, `50` Splits, `40` Sealed Test Pairs)

To eliminate shifting-test-set selection bias (D-optimal selects higher-leverage pairs whose mean squared epistasis is larger than interior pairs), all policies select $B$ training pairs from the same remaining pool and are evaluated on the **identical `40` sealed test pairs** per split.

| Budget $B$ | D-Opt MSE Red. | D-Opt `r` | Top-Mag. Heur. | Unit-Norm $\phi$ | Random Mean | $\Delta$ (D-Opt − Rand) | Win Rate | Paired `p` |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 10 | +14.26% | +0.370 | +13.98% | +0.76% | +5.58% | +8.68 pp | 82% | 4.70e-06 |
| 15 | +15.71% | +0.389 | +15.70% | +2.20% | +6.46% | +9.25 pp | 78% | 7.39e-07 |
| 20 | +16.60% | +0.401 | +16.00% | +3.56% | +8.84% | +7.76 pp | 82% | 6.96e-07 |
| 25 | +16.90% | +0.407 | +16.51% | +5.74% | +11.76% | +5.14 pp | 74% | 9.23e-05 |
| 35 | +18.15% | +0.421 | +17.28% | +10.69% | +14.70% | +3.45 pp | 68% | 0.002 |
| 50 | +19.57% | +0.437 | +18.89% | +15.03% | +17.97% | +1.60 pp | 70% | 0.008 |
| 65 | +20.12% | +0.444 | +20.03% | +16.84% | +18.94% | +1.19 pp | 68% | 0.004 |

- **Key result:** Theorem 4 D-optimal outperforms uniform random selection across **all 7/7 budgets** (`B=10`: `+14.26%` vs `+5.58%`, `+8.68 pp`, `82%` wins, `p = 4.70e-06`; `B=15`: `+9.25 pp`, `p = 7.39e-07`; `B=20`: `+7.76 pp`, `82%` wins, `p = 6.96e-07`), beats the top-magnitude heuristic across all 7/7 budgets, and confirms exact outer-product norm scaling is essential (unit-norm ablation collapses to `+0.76%` at `B=10`).
- **Honest manifold ceiling:** Oracle LOOCV ridge on $\operatorname{Sym}^2(\mathbb{R}^6)$ achieves **`+23.48%`** MSE reduction (`r = +0.475`), leaving **`76.5%`** off-manifold idiosyncratic epistasis uncaptured by low-rank single-gene bilinear features.
- **`500`-draw `+/-35%` MC covariance/cell savings (`[EXPLORATORY SIMULATION]`, $B=25$):** A-optimal covariance trace reduction gives **`1.11x`** fewer cells (5th–95th percentile `[1.07x, 1.15x]`).

## Key Artifacts

- Pre-registered protocol: [PROTOCOL.md](PROTOCOL.md)
- Design decisions: [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- Compiled manuscript PDF: [virtual_cell_perturbation_identifiability.pdf](paper/virtual_cell_perturbation_identifiability.pdf)
- Offline interactive calculator & explorer: [explorer.html](interactive/explorer.html)
- Figures: [F1](figures/F1_identifiability_and_phase_transition_theory.pdf), [F2](figures/F2_spectral_rank_and_bursting_floor.pdf), [F3](figures/F3_subsampling_phase_transition_and_3way_epistasis.pdf), [F4](figures/F4_d_optimal_combinatorial_design_benchmark.pdf)
- Audit gate: [audit/independent_verify.py](audit/independent_verify.py)

# Finite-Molecule and Channel-Distribution Gaps in Discrete Chemical Master Equation Feedback Bounds

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Theoretical modeling and public-data reanalysis. Not medical advice or clinical dosing guidance.  
**Verification status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## Artifacts
- Manuscript: [paper/stochastic_cme_feedback_noise_suppression_bounds.pdf](paper/stochastic_cme_feedback_noise_suppression_bounds.pdf) ([source](paper/stochastic_cme_feedback_noise_suppression_bounds.tex))
- Offline Interactive Explorer: [interactive/explorer.html](interactive/explorer.html) (zero external dependencies)
- Protocol and Design Notes: [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- Reproducible Pipeline: `bash run.sh`
- Audit Gate: `audit/independent_verify.py` · `tests/test_study.py`

## Epistemic Summary

| Component | Tier | Headline Quantitative Result |
|---|---|---|
| Six symbolic theorems (`Module 1`) | `[CONDITIONAL MATH]` | `6` exact theorems, all symbolic residuals `= 0`, `3,000` random checks (`500`/theorem) |
| Prefactor ladder (`Theorem 3`) | `[CONDITIONAL MATH]` | Asymptotic Fano constants `(1, sqrt(2), 2)` in $R^{-1/2}$; signaling-event multipliers `(1x, 2x, 4x)` |
| Dual-LP infinite-state CME bounds (`Module 2`) | `[CONDITIONAL MATH]` | `4/10` certified dual lower bounds strictly exceed LVP Eq. (2); `2/10` exceed causal diffusion limit |
| Gillespie + Wonham benchmark (`Module 2`) | `[CONDITIONAL MATH]` | `9/9` runs exceed LVP Eq. (2); ratio range `1.41x` to `2.62x` |
| Pure AIF covariance identity (`Theorem 5`, `Module 3`) | `[CONDITIONAL MATH]` | $\mathrm{Cov}(Z_1 - Z_2, X_1) / N_1 = 1$ across all finite $\eta$; max 3D CME relative error `5.29e-04`; all pure-AIF Fano values `> 1` |
| Active dimer degradation (`Theorem 6`, `Module 3`) | `[CONDITIONAL MATH]` | At `f_act = 0.96` (`flux_mult = 27.67x`): factorial $F = 0.0361$ (hits lattice floor `0.0361`) vs continuous $X_1^2$ bias $F = 0.5506$ |
| Parameter uncertainty (`Module 3`) | `[EXPLORATORY SIMULATION]` | `2,000` draws (`±35%` log-normal): $P(F_{\mathrm{AIF}} > 1) = 1.000$, $P(F_{\mathrm{AIF\text{-}PI}} < F_{\mathrm{AIF}}) = 1.000$, $P(F_{\mathrm{Hill}} > F_{\mathrm{diff}}) = 1.000$ |
| *E. coli* smFISH reanalysis (`Module 4`) | `[OBSERVED DATA]` | `95,207` cells (`61` constitutive, `55` LacI-regulated biological replicates); constitutive median $F_{\mathrm{area}} = 3.073$ vs regulated `5.044` (MWU `p = 1.251e-07`) |

## Exact Symbolic Verification Table (`[CONDITIONAL MATH]`)

| # | Theorem | SymPy Residual | Random Draws | Max Error | Tier |
|---|---|---|---|---|---|
| 1 | Exact Martingale-Wonham Conservation Law on the Discrete CME | `0` | `500` | `3.89e-15` | [CONDITIONAL MATH] |
| 2 | Discrete Integer-Lattice & Bounded-Synthesis Truncated-Poisson Floors | `0` | `500` | `7.11e-15` | [CONDITIONAL MATH] |
| 3 | Gaussian-Poisson Extremal Incompatibility & Exact (1, sqrt(2), 2) Prefactor Ladder | `0` | `500` | `2.22e-16` | [CONDITIONAL MATH] |
| 4 | Foster-Lyapunov Truncated-CME LP Duality & Exact Tail Bounds | `0` | `500` | `0.00e+00` | [CONDITIONAL MATH] |
| 5 | Universal Antithetic Covariance Identity & Pure-AIF Super-Poissonian Barrier | `0` | `500` | `1.35e-12` | [CONDITIONAL MATH] |
| 6 | Stoichiometric Co-Degradation & Dimer-Sensing Turnover Equivalence | `0` | `500` | `2.50e-16` | [CONDITIONAL MATH] |

## Key Quantitative Findings

1. **Exact `(1, sqrt(2), 2)` Asymptotic Prefactor Ladder (`Theorem 3`, `[CONDITIONAL MATH]`):** Lestas, Vinnicombe & Paulsson (*Nature* 2010, Eq. 2) combined a continuous Gaussian rate-distortion inequality with a binary two-point Poisson channel capacity bound. Replacing the binary capacity with Kabanov's exact diffusive point-process mutual information removes a factor of `2` in capacity and raises the causal optimal Fano bound from $2/(1+\sqrt{1+4R})$ to $2/(1+\sqrt{1+2R})$. Comparing with the exact two-species fast-sensor linear-noise minimum $2/(1+\sqrt{1+R})$ shows that attaining identical relative error in the quartic-root regime demands `2x` more signaling births for an optimal causal filter and `4x` more for a direct two-species memoryless feedback loop.
2. **Discrete-State Floors at Infinite Channel Capacity (`Theorem 2` & `Module 2`, `[CONDITIONAL MATH]`):** Even when $R \to \infty$, integer molecule counts impose $F \ge \theta(1-\theta)/N_1$ and bounded synthesis $0 \le u \le \rho_{\max} N_1/\tau_1$ imposes a strictly positive truncated-Poisson bang-bang floor with asymptotic variance $\rho_{\max}/(\rho_{\max}-1)^2$. Certified rational weak-duality linear programs confirm that low-copy two-species CME stationary distributions strictly exceed LVP Eq. (2) without reliance on continuous diffusion approximations.
3. **Stoichiometric Sequestration Limits (`Theorems 5–6`, `[CONDITIONAL MATH]`):** Exact generator analysis yields $\mathrm{Cov}(Z_1-Z_2, X_1) = N_1$ for every finite sequestration rate $\eta > 0$ and every actuation law $u(Z_1, Z_2)$, producing strictly super-Poissonian fluctuations ($F > 1$) under pure antithetic integral control (`AIF`). Adding proportional repression (`AIF-PI`) restores sub-Poissonian noise suppression while keeping exact mean adaptation error below `10^-3`. Under active dimer-mediated degradation, evaluating LVP against basal lifetime $\tau_1$ conceals futile turnover costs; correcting to effective lifetime $\tau_{1,\mathrm{eff}}$ and using physical mass-action factorial propensity $X_1(X_1-1)$ eliminates both the turnover illusion and the continuous $X_1^2$ bias.
4. **Empirical Snapshot Limitations (`Module 4`, `[OBSERVED DATA]`):** Across `95,207` single *E. coli* cells aggregated to `116` biological replicates, LacI-regulated titrations exhibit higher area-adjusted Fano factors than constitutive promoters (`5.044` vs `3.073`, zero-refit negative-binomial mixture residual `1.593`, Wilcoxon `p = 1.563e-07`). Single-timepoint mRNA FISH snapshots cannot uniquely separate burst-size modulation from closed-loop feedback damping without time-resolved perturbation data.

## Certified Dual-LP Table (`[CONDITIONAL MATH]`)

| $N_1$ | $R$ | $\rho_{\max}$ | LVP Eq. (2) | Diffusion* | Dual-LP Lower | Step-Policy CME | Poisson Tail $p_1$ | Exceeds LVP |
|---|---|---|---|---|---|---|---|---|
| 0.5 | 4 | 4.0 | 0.3904 | 0.5000 | 0.5000 | 0.8084 | 2.1e-07 | Yes |
| 0.5 | 16 | 4.0 | 0.2207 | 0.2965 | 0.5000 | 0.6333 | 2.1e-07 | Yes |
| 1.5 | 4 | 4.0 | 0.3904 | 0.5000 | 0.2494 | 0.6930 | 1.8e-05 | No |
| 1.5 | 16 | 4.0 | 0.2207 | 0.2965 | 0.2494 | 0.5038 | 1.8e-05 | Yes |
| 2.0 | 1 | 4.0 | 0.6180 | 0.7321 | 0.1866 | 0.8620 | 6.5e-04 | No |
| 2.0 | 4 | 4.0 | 0.3904 | 0.5000 | 0.1865 | 0.7021 | 6.5e-04 | No |
| 2.0 | 16 | 4.0 | 0.2207 | 0.2965 | 0.1865 | 0.4938 | 6.5e-04 | No |
| 2.0 | 64 | 4.0 | 0.1174 | 0.1618 | 0.1855 | 0.3611 | 6.5e-04 | Yes |
| 3.0 | 16 | 3.0 | 0.2207 | 0.2965 | 0.1082 | 0.4879 | 2.4e-03 | No |
| 3.0 | 64 | 3.0 | 0.1174 | 0.1618 | 0.0847 | 0.3567 | 2.4e-03 | No |

## Public Data & Literature Sources
- `jones_brewster_2014.csv`, `jones_brewster_regulated_2014.csv`, `brewster_jones_2012.csv` (`RPGroup-PBoC/bursty_transcription` GitHub repository).
- `PMC2996232` (10.1038/nature09333): https://europepmc.org/article/PMC/PMC2996232 (mode: `fullTextXML`, sha256: `f306422ecd86...`)
- `PMC9214505` (10.1073/pnas.2122132119): https://europepmc.org/article/PMC/PMC9214505 (mode: `fullTextXML`, sha256: `1096ab8c6e96...`)
- `PMC1681513` (10.1038/msb4100081): https://europepmc.org/article/PMC/PMC1681513 (mode: `fullTextXML`, sha256: `b3131bf002d8...`)

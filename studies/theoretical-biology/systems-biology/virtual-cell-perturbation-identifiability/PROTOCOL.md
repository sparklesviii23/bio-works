> **Historical protocol.** The text below records the original hypotheses and claims. The post hoc [revision notes](DESIGN_DECISIONS.md) and [current results](README.md) supersede the verification status and predictions below. The revised tests were specified after inspection of the original results.

# Pre-Registered Protocol: Exact Identifiability, Sample-Complexity Phase Transition & Optimal Combinatorial Design for Virtual-Cell Perturbation Prediction

**Verification Status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope Note:** All analyses constitute theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

## 1. Five Machine-Verified Theorems (Frozen Before Real Data Exposure)

1. **Theorem 1 (Steady-State Rank-Identifiability & Gauge Invariance):** Second-order implicit-function expansion of $f(x^* + \Delta x) + u = 0$ yields nullspace invariance for Hurwitz Jacobians ($n < p$) and diagonal gauge invariance for quadratic epistasis $H$ across all $n = p$ single perturbations, separated by double contrasts $\Delta_{ab} = -J^{-1}H[Gu_a, Gu_b] + O(\|\epsilon\|^3)$.
2. **Theorem 2 (Bursty Negative-Binomial + Binomial-Dropout CRLB & Fano Lower Bound):** Thinned Gamma–Poisson counts obey $\mathbb{E}[C]=q\mu$, $\operatorname{Var}(C)=q\mu+\alpha(q\mu)^2$, $\delta=(1+\alpha q\mu)^{-1/\alpha}$, unbreakable bursting floor $\mu_j^{-1}+\alpha_j$, and exact $3\times$ (2-way) / $7\times$ (3-way) contrast variance inflation.
3. **Theorem 3 (Excess-Risk Linear-vs-Nonlinear Crossover & BBP Spectral Edge):** Nonlinear estimators beat additive linear baselines only beyond $m^* = (d_{\text{nl}}-d_{\text{lin}})\bar{\sigma}^2/\max(\|E_{\text{epi}}^{\text{capture}}\|_F^2-\mathcal{B}_{\text{OOD}}^2,0)$ and above $\lambda_{\text{BBP}}=\sigma^2(1+\sqrt{p/n})^2$.
4. **Theorem 4 (D-Optimal Submodular Bilinear Tensor Design & Neyman Allocation):** On $\operatorname{Sym}^2(\mathbb{R}^r)$, $F(\mathcal{D})=\log\det(\lambda I+\sum_{(a,b)\in\mathcal{D}}\phi_{ab}\phi_{ab}^\top)$ is monotone submodular, guaranteeing $(1-1/e)$ greedy optimality purely from single-gene vectors $Y_1$, with Neyman cell ratio $\sqrt{c_1/c_2}$.
5. **Theorem 5 (Longitudinal Krylov Identifiability Theorem):** For $\dot{x}=J(x-x^*)+u$ with $x(0)=x^*$, $\Delta x(t)=(e^{Jt}-I)J^{-1}u = tu + \frac{t^2}{2}Ju + \frac{t^3}{6}J^2u + O(t^4)$. Transient snapshots break Theorem 1 steady-state gauge invariance once the Krylov matrix $[U, JU, \dots, J^{T-1}U]$ achieves full rank at $T^* \ge \lceil p/n \rceil$.

## 2. Public Multi-Lineage, Time-Series, Interactome & Foundation-Model Benchmarks

- **`Norman 2019` (`GSE133344`, Human K562 CRISPRa):** Single + combinatorial doubles, unbiased 50-split / 40-sealed-test D-optimal benchmark.
- **`Adamson 2016` (`GSM2406677` $2^3$ UPR & `GSM2406681` UPR screen, Human K562 CRISPRi):** 2-way ($3\times$) vs 3-way ($7\times$) CRLB test and spectral rank replication.
- **`Dixit 2016` (`GSE90063`, Mouse primary DC `0h`/`3h LPS` + Human K562 `7d`/`13d`):** Cross-lineage rank/bursting replication and real longitudinal subspace rotation (Theorem 5).
- **`STRING v12` + `Reactome` (live APIs for all 104 Norman genes):** Multimodal biological-prior test against the `76.5%` off-manifold epistasis residual.
- **`Ahlmann-Eltze et al., Nature Methods 2025` (`PMC12328236`, `MOESM3` + `MOESM4`):** Direct audit of published `scGPT`, `scFoundation`, `GEARS`, `CPA`, `Geneformer`, `scBERT`, and `UCE` predictions stratified by Theorem 2 epistasis SNR.

# Pre-Registered Protocol: Exact Identifiability, Sample-Complexity Phase Transition & Optimal Combinatorial Design for Virtual-Cell Perturbation Prediction

**Verification Status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope Note:** All analyses constitute theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

## 1. Research Objective

This study formalizes the information-theoretic and statistical identifiability limits behind the Perturb-seq "linear baseline wall" (Ahlmann-Eltze et al., *Nature Methods*, 2025): why high-capacity single-cell perturbation models struggle to outperform simple additive linear baselines on steady-state single-cell RNA-seq readouts, and which combinatorial experimental designs break the wall using minimum cells.

## 2. Four Machine-Verified Theorems (Frozen Before Real Data Exposure)

1. **Theorem 1 (Steady-State Rank-Identifiability & Gauge Invariance):** From $f(x^* + \Delta x) + u = 0$, the second-order implicit-function expansion yields exact nullspace invariance under $n < p$ single perturbations for Hurwitz Jacobians $(J_1, J_2)$, and exact diagonal gauge invariance for the quadratic epistasis tensor $H$ across all $n = p$ single perturbations, separated exclusively by combinatorial double contrasts $\Delta_{ab} = \Delta x^{(ab)} - \Delta x^{(a)} - \Delta x^{(b)} = -J^{-1} H[G u_a, G u_b] + O(\|\epsilon\|^3)$.
2. **Theorem 2 (Bursty Negative-Binomial + Binomial-Dropout Cramér–Rao & Fano Lower Bound):** For Gamma–Poisson counts thinned by capture probability $q \in (0, 1]$, $\mathbb{E}[C]=q\mu$, $\operatorname{Var}(C)=q\mu + \alpha(q\mu)^2$, and $\delta=(1+\alpha q\mu)^{-1/\alpha}$. The 4-arm epistasis contrast incurs a $3\times$ variance inflation relative to single-gene shifts ($m_a=m_b=m_{ab}=m, m_0\to\infty$), a $7\times$ inflation for 3-way epistasis, and an unbreakable bursting floor $\lim_{q\to 1}\sigma_j^2 = \mu_j^{-1} + \alpha_j$.
3. **Theorem 3 (Excess-Risk Linear-vs-Nonlinear Crossover & BBP Spectral Edge):** Nonlinear estimators beat additive linear baselines only beyond crossover cell count $m^* = (d_{\text{nl}}-d_{\text{lin}})\bar{\sigma}^2 / \max(\|E_{\text{epi}}^{\text{capture}}\|_F^2 - \mathcal{B}_{\text{OOD}}^2, 0)$ and above the Baik–Ben Arous–Péché (BBP) spectral detection edge $\lambda_{\text{BBP}} = \sigma_{\text{noise}}^2(1 + \sqrt{p/n})^2$.
4. **Theorem 4 (D-Optimal Submodular Bilinear Tensor Design & Neyman Allocation):** On the symmetric bilinear manifold $\phi_{ab} = \frac{1}{2}(v_a \otimes v_b + v_b \otimes v_a) \in \operatorname{Sym}^2(\mathbb{R}^r)$, $F(\mathcal{D}) = \log\det(\lambda I + \sum_{(a,b)\in\mathcal{D}} \phi_{ab}\phi_{ab}^\top)$ is monotone submodular, guaranteeing $(1 - 1/e)$ greedy optimality purely from single-gene responses $Y_1$ (zero peeking at double outcomes), with Neyman cell allocation $m_{ab}^* \propto \sqrt{\operatorname{tr}(\Sigma_{ab})\,\|\phi_{ab}\|_{\Phi^{-1}}^2}$.

## 3. Zero-Refit Real Perturb-Seq Benchmarks

1. **`Norman 2019` (`GSE133344`, K562 single + combinatorial double CRISPRa):** Spectral rank, bursting floor, per-pair epistasis SNR vs. CRLB, `1,000x` permutation null, real-cell subsampling crossover ($m \in \{10, 25, 50, 100, 200\}$), and zero-refit Theorem 4 D-optimal combinatorial design benchmark vs. `100`-seed random and top-magnitude single-shift heuristic.
2. **`Adamson 2016 Epistasis` (`GSM2406677`, full $2^3$ `ATF6 × PERK × IRE1` CRISPRi):** Exact 1st-order vs. 2nd-order ($3\times$ floor) vs. 3rd-order ($7\times$ floor) decomposition and cell subsampling ($m \in \{10, 25, 50, 100, 200, 400\}$).
3. **`Adamson 2016 UPR` (`GSM2406681`, single-gene CRISPRi screen):** Independent spectral rank, BBP spike count, and bursting-floor replication across single-gene perturbations.

## 4. Red-Team Negative Tests & Anti-Circularity

- Theoretical bounds (`Theorems 1–4`) are verified symbolically (`sympy`) and numerically before loading any Perturb-seq file.
- Subsampling curves are compared zero-refit against a priori analytical Theorem 3 crossover $m^*$.
- Theorem 4 D-optimal pair selection sees **only** single-gene perturbation vectors $Y_1$; held-out double responses remain sealed until evaluation.
- Honest reporting of off-manifold idiosyncratic epistasis residual that no low-rank bilinear model recovers.

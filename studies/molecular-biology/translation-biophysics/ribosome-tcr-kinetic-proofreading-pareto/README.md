# Thermodynamic Speed–Accuracy–Dissipation Pareto Frontier of Kinetic Proofreading in the Ribosome and T-Cell Receptor

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Theoretical modeling and public-data reanalysis. Not medical advice or clinical dosing guidance.  
**Verification status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## Key Artifacts
- Paper: [paper/ribosome_tcr_kinetic_proofreading_pareto.pdf](paper/ribosome_tcr_kinetic_proofreading_pareto.pdf) ([source](paper/ribosome_tcr_kinetic_proofreading_pareto.tex))
- Offline Interactive Explorer: [interactive/explorer.html](interactive/explorer.html) (zero external dependencies)
- Protocol & Design Notes: [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- Reproducible Pipeline: `bash run.sh`
- Audit Gate: `audit/independent_verify.py` · `tests/test_study.py`

## Epistemic Summary

| Component | Tier | Headline Quantitative Result |
|---|---|---|
| Symbolic theorems (`Module 1`) | `[CONDITIONAL MATH]` | 12 exact theorems, all symbolic residuals `= 0`, `6,000` randomized numerical checks (`500`/theorem) |
| Ribosome Pareto atlas (`Module 2`) | `[OBSERVED DATA]` + `[CONDITIONAL MATH]` | Live *E. coli* 37 °C polymix (`Holm 2019`): $I = 773.6$, $F = 115.0$, $A = 76600$, `GTP/aa` $= 1.070$. Human 80S (`Holm 2023`): $k_{\mathrm{dec}}(25^\circ\mathrm{C}) = 1.7$ s$^{-1}$, $k_{\mathrm{dec}}(37^\circ\mathrm{C}) = 12.8$ s$^{-1}$, apparent $E_a = 129.3$ kJ/mol |
| Arrhenius pooling bias (`Theorem 8`) | `[OBSERVED DATA]` | Stratified *E. coli* 20 °C slope $= 3.197$ ($R^2 = 0.470$) vs naive mixed-temperature slope $= 2.228$ (bias $= -0.969$) |
| Multi-receptor TCR audit (`Module 3`) | `[OBSERVED DATA]` | `Pettmann 2021` (`n=70` TCR fits): 32 powered significant fits yield median $\alpha = 1.46$ vs classic underpowered OT1 ($n \le 3$) median $\alpha = 11.43$. Non-TCR families cluster near/below equilibrium ($\alpha \le 1$) |
| 1G4 adhesion & optogenetic test (`Module 3`) | `[OBSERVED DATA]` | Raw `1G4` plate pMHC-only yields $\alpha = 0.74$ vs `+CD58` $\alpha = 1.55$ and `+ICAM1` $\alpha = 1.87$, challenging a pure intercept-shift null. `Tischer 2019` LOV2-CAR (`n=4,134` cells) yields $\rho = 0.683$, Hill $N_{\mathrm{opto}} = 1.14$ |
| Yeast tRNA DMS landscape (`Module 4`) | `[OBSERVED DATA]` | `Domingo 2018` (`n=4,176` variants): intact WC stem count correlates with fitness ($\rho = 0.0826$, $p = 9.04e-08$); acceptor pair `6–66` rescues by $\Delta = +0.0457$ ($p = 4.80e-24$). 5-fold CV $R^2$: additive `0.5202` vs 1D sigmoid `0.5285` vs sigmoid+WC `0.5530` |
| Cryo-EM & X-ray structural audit (`Module 5`) | `[OBSERVED DATA]` | Human 80S `8G5Y`→`8G60` closes `G626` from `18.40` Å to `3.52` Å and `A1825` from `6.92` Å to `2.95` Å. Engineered mutation flags detected on `6WD4, 6WD6` |
| Deep mechanistic extensions (`Module 6`) | `[OBSERVED DATA]` + `[CONDITIONAL MATH]` | Three-readout `1G4` adhesion (`CD69`/`IL-2` jump to $\alpha = 1.55$--$1.87$ with `CD58`/`ICAM1`; `Theorem 9` $k_d = 3.26$ s$^{-1}$). Exact Turner 2004 C++ tRNA folding (`4,176` variants): $\Delta G_{\mathrm{clover}}$ $\rho = -0.367$ ($p = 3.9e-133$), nested 2-way CV $R^2 = 0.6077$ (`84.4%` of BioRep ceiling). Human 80S partial-ID (`Theorem 11`): $C_{\mathrm{GTP},R} \in [1.00, 1.63]$. CAR-T $\alpha = 2.0$ feasibility (`Theorem 12`): infeasible for $N \le 5$ at $P_{\max} = 3\times$, wide at $P_{\max} = 5\times$ ($K_D \approx 1.1$--$4.1\,\mu$M) |

## Main Model Findings
1. **Finite-drive optimality (`Theorem 1`, `[CONDITIONAL MATH]`):** At finite chemical drive $\gamma = e^{\Delta\mu/k_B T}$, pushing the proofreading exit branching ratio $c = k_{3,R}/k_{-2,R} \to \infty$ degrades fidelity back toward the equilibrium wall $1/d$ via backward cycle flux. The global error minimum occurs at finite $c^* = \sqrt{\gamma/d}$ with exact closed form $\eta_{\min}(d,\gamma) = d^{-1}((\sqrt{d}+\sqrt{\gamma})/(1+\sqrt{d\gamma}))^2$.
2. **Steep low-cost operating point of wild-type translation (`Theorem 2` & `Module 2`, `[OBSERVED DATA]` + `[CONDITIONAL MATH]`):** Under `Holm 2019` 37 °C polymix kinetics, *E. coli* consumes only `1.070` GTP per cognate peptide bond yet extracts a `115.0`-fold proofreading gain (`~23.7%` of the single-cycle $20\,k_B T$ thermodynamic entropy ceiling), matching the steep $u \to 0^+$ elasticity region $\partial \ln \eta / \partial \ln v = (f_3 - 1)/(1 + f_3 u)$.
3. **Monte Carlo robustness (`Module 2`, `[EXPLORATORY SIMULATION]`):** Across `2,000` seeded `±30%` log-normal parameter perturbations, qualitative orderings remain stable: $P(A_{\mathrm{SmP}} > A_{\mathrm{WT}}) = 1.000$, $P(A_{\mathrm{WT}} > A_{\mathrm{ram}}) = 1.000$, $P(A_{\mathrm{ram}} > A_{\mathrm{HighMg}}) = 0.9875$, and $P(v_{\mathrm{WT}} > v_{\mathrm{SmP}}) = 1.000$.
4. **Negative test of naive adhesion shift invariance (`Theorem 8B` & `Module 3`, `[OBSERVED DATA]`):** Whereas a pure multiplicative on-rate/adhesion ligand leaves discriminatory power $\alpha$ invariant, raw `1G4` plate titrations show $\alpha$ rising from `0.74` (`pMHC` only) to `1.55` (`+CD58`) and `1.87` (`+ICAM1`), consistent with close-contact signaling architecture participating directly in kinetic proofreading engagement.
5. **Context dependence inside the tRNA landscape (`Module 4`, `[OBSERVED DATA]`):** While acceptor stem pairs `6–66` ($p = 4.80e-24$) and `2–70` ($p = 4.76e-06$) display robust Watson–Crick rescue across `4,176` genotypes, `1–71` ($p = 0.99$) and anticodon-stem `27–43` ($p = 1.00$) do not, and `44.7%` of variance remains unexplained by additive effects, 1D thermodynamic curvature, and four pairwise stem indicators.

## Figures
- [fig1_thermodynamic_pareto_wall.png](figures/fig1_thermodynamic_pareto_wall.png) — Theorems 1–3 exact analytical bounds
- [fig2_ribosome_cross_kingdom_pareto.png](figures/fig2_ribosome_cross_kingdom_pareto.png) — Stratified ribosome kinetics, fidelity decomposition, and Arrhenius pooling bias
- [fig3_tcr_multireceptor_proofreading.png](figures/fig3_tcr_multireceptor_proofreading.png) — Multi-receptor $\alpha$, `1G4` adhesion panels, and optimal depth $N^*$
- [fig4_trna_dms_epistasis_landscape.png](figures/fig4_trna_dms_epistasis_landscape.png) — `Domingo 2018` 4,176-variant tRNA DMS landscape and CV rival models
- [fig5_unified_ribosome_tcr_scaling_and_structure.png](figures/fig5_unified_ribosome_tcr_scaling_and_structure.png) — Cryo-EM/X-ray structural audits and unified efficiency correspondence
- [fig6_deep_mechanistic_v2.png](figures/fig6_deep_mechanistic_v2.png) — Three-readout adhesion, Turner 2004 tRNA variance ladder, human 80S partial-ID bounds, and CAR-T design window

## Reproduction
```bash
bash run.sh
```
The script executes `module1` through `module6`, rebuilds all figures and documentation from `results/*.json`, compiles the LaTeX PDF via `tectonic`, generates the offline HTML explorer, runs `pytest`, and enforces `audit/independent_verify.py`.

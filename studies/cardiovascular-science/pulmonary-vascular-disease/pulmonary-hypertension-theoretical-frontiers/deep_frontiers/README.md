# Capillary Pruning, Y-Fork Shear, Single-Nucleus `EndMT`, Biventricular Coupling, Alternative Scaffolds, and Real PAH GWAS MR

This module analyzes microvascular pruning, three-dimensional Y-fork oscillatory shear, empirical single-nucleus endothelial-to-mesenchymal transition (`EndMT`) landscapes, nuclear bioenergetics and multi-organ coupling, biventricular pericardial septal compression, 14-gene pulmonary co-expression structure, `K75E` explicit-solvent falsification and `2B0U` Follistatin wrist-domain geometry and molecular dynamics, bulk endothelial dilution, and two-sample Mendelian randomization plus Wakefield ABF colocalization against the real Rhodes et al. 2019 international PAH GWAS (`GCST007228`).

![Summary of outcomes across capillary pruning, Y-fork shear, single-nucleus EndMT, nuclear bioenergetics, septal coupling, 14-gene lung PCA, 2B0U Follistatin geometry, and bulk endothelial dilution](figures/fig0_master_8_deep_frontiers_verdict.png)

---

## Summary of Questions and Findings

| System / Question | Status | Verified Finding | Figure |
| :--- | :--- | :--- | :--- |
| Fractal capillary pruning & sprouting | Solved & proved | `2,048`-microvessel tree: `VEGF` without `BMPR2` yields `57.1%` tangled knots (`24.87x` PVR); `VEGF+BMPR2` restores `88.1%` open vessels (`0.0%` knots, `1.27x` PVR). | [fig1](figures/fig1_d1_d2_capillary_pruning_3d_forks.png) |
| Three-dimensional Y-fork oscillatory shear | Solved & proved | Sharper forks increase oscillatory shear; a `1.45x` wider daughter branch captures `81.6%` of flow (`r^4`). Across `5,032` real human EC nuclei, `KLF2`–`YAP/TAZ` covariance is weak (`r = +0.031, p = 0.027`). | [fig1](figures/fig1_d1_d2_capillary_pruning_3d_forks.png) |
| Single-nucleus `EndMT` potential landscape | Measured (real data) | Across `60,790` real human nuclei (`NF`/`pRV`/`RVF`), EC identity shifts monotonically toward mesenchymal/scar state (`-1.860 -> -1.535 -> -1.450`) as the healthy potential valley flattens. | [fig2](figures/fig2_d3_d4_endmt_warburg_wholebody.png) |
| Nuclear bioenergetics & four-organ loop | Reversed (real data) | Failing human nuclei show global bioenergetic depression rather than a pure glycolysis surge (`CM -0.101, t = -22.2`; `EC -0.116, t = -11.4`; `FB -0.177, t = -27.7`). Coordinated four-organ rescue prevents `61.1%` simulated damage versus `5.4–19.3%` single-organ. | [fig2](figures/fig2_d3_d4_endmt_warburg_wholebody.png) |
| Biventricular pericardial septal compression | Solved & proved | Across `3,000` PH hearts under acute stress, at `P_RV/P_LV > 0.90`, IV fluid boluses increase shock/arrhythmia risk `32.7% -> 93.7%`. Vasopressor + inhaled unloading + gentle diuresis reduces risk near `0%`. | [fig3](figures/fig3_d5_d6_biventricular_unified_ph.png) |
| Shared pathway core vs orthogonal subtypes | Hybrid proved | Across `14` major PH genes in `n = 467` real GTEx lungs + live OpenTargets: `PC1 = 30.3%` captures a shared `BMPR2/SMAD9/ENG/TBX4/KDR/AQP1/ACVRL1` core while `PC2–PC4 = 33.6%` separate orthogonal subtypes (`EIF2AK4 r = -0.070`, `GDF2 r = +0.023`, `ABCC8 r = +0.073`). | [fig3](figures/fig3_d5_d6_biventricular_unified_ph.png) |
| `K75E` MD falsification & `2B0U` Follistatin explicit MD | Alternative scaffold | Explicit saline MD falsifies charged `K75E` (`+23.4` stickier `BMP9` contacts, latch `100%` closed). Explicit `TIP3P + 150 mM NaCl` MD of `2B0U` Follistatin Chain D favors `Activin A` over `BMP10`/`BMP9` (`ND+FSD1`: `−59.3` vs `−51.4/−54.1`; `ND+FSD1+FSD2` core: `−117.5` vs `−94.9/−93.2 kcal/mol`; `BMP9` COM drift `+0.93/+0.81 Å`), while wild-type Follistatin retains substantial baseline BMP cross-binding requiring de-binding and wet-lab SPR. | [fig4](figures/fig4_d7_d8_k75e_scaffold_cell_mr.png) · [fig6](figures/fig6_b4_follistatin_explicit_md.png) |
| Bulk endothelial dilution & `GCST007228` two-sample MR | Real GWAS complete | EC represents `8.3%` of bulk tissue, diluting endothelial signals `61–83%`. Two-sample MR + SuSiE Wakefield ABF colocalization against `GCST007228` (`11.37M` SNPs) yields `BMPR2` whole-blood IVW `OR = 0.493 [0.343, 0.710]` (`p = 1.42e-4`, `PP.H4 = 0.982`), powered null `SNAP25` (`OR = 1.010`, `p = 0.447`, `MDOR_80 = 1.04`), and null `PRX` (`0.935`, `p = 0.659`) and `TMEM38A` (`1.460`, `p = 0.382`). | [fig4](figures/fig4_d7_d8_k75e_scaffold_cell_mr.png) · [fig5](figures/fig5_b1_real_pah_gwas_mr_coloc.png) |

---

## Verification

```sh
lean formal/PHDeepFrontiers.lean
python3 src/make_deep_master_and_audit.py
```

Audit table: [`results/self_audit_deep_frontiers.csv`](results/self_audit_deep_frontiers.csv).

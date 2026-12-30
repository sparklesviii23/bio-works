# Multi-Scale Pulmonary Vascular Remodeling, BMPR2 Penetrance Modifiers, Single-Nucleus Pathology, and Alternative Ligand-Trap Geometry

[Bio Works](../../../../README.md#study-index)　✦　[Paper 1: Remodeling, Penetrance & Clinical Physiology](paper/ph_seven_walls_and_shield.pdf)　✦　[Paper 2: Multi-Scale Mechanisms, Single-Nucleus & Scaffold Physics](paper/ph_sixteen_open_frontiers.pdf)　✦　[Credit and reuse](#credit-and-reuse)

**[Remodeling, Penetrance & Clinical Physiology · 12 pages](paper/ph_seven_walls_and_shield.pdf)**　 /　 **[Multi-Scale Mechanisms, Single-Nucleus & Scaffold Physics · 12 pages](paper/ph_sixteen_open_frontiers.pdf)**　 /　 **23 main Lean 4 theorems**　 /　 **78/78 self-audit checks PASS**

This study organizes three analytical modules of pulmonary hypertension research into two companion papers, simulation code, real-data tables, 19 figures, and 23 machine-checked Lean 4 theorems (`0 errors, 0 sorry, 0 axioms`).

No wet-lab or clinical trial result is claimed. Nothing here is medical advice.

## Analytical Modules and Verified Totals

| Module | Folder | Audit | Lean 4 file | Questions Investigated and Findings |
|---|---|---|---|---|
| **Module 1: Remodeling, Penetrance & Clinical Physiology** | [`src/`](src/), [`figures/`](figures/), [`results/`](results/) | `24/24 PASS` | [`formal/PHTheoreticalLaws.lean`](formal/PHTheoreticalLaws.lean) (7 main) | Scarred vascular remodeling, right-ventricular failure, incomplete `BMPR2` penetrance (`16,006` genes across 9 cohorts, `p = 0.0005`; `PDE8A` & `LTBP1` elevated in 9/9 cohorts; `BIRC3` disproved), sex-stratified mortality, Group 2/3 PH, diagnostic screening/`PVOD` gating, and dosing safety. |
| **Module 2: Multi-Scale Propagation, Bifurcation & Ligand-Trap Overlap** | [`open_frontiers/`](open_frontiers/) | `28/28 PASS` | [`open_frontiers/formal/PHOpenFrontiers.lean`](open_frontiers/formal/PHOpenFrontiers.lean) (8 main) | Multi-scale `BMPR2` folding-to-survival propagation, scar–epigenetic zero-load bifurcation (`G > 0.70`), `GTEx v11 SuSiE` causal triage (`SNAP25`, `TMEM38A`, `PRX` PIP `0.87–1.00`), `ActRIIA`–`BMP9` geometric overlap and `F102A` explicit-solvent MD falsification, pressure-matched right-ventricular survival (`AUC 0.805`), optimal tapering, Starling `PVOD` capillary filtration (`R_v/R_a ≥ 0.60`), and autoimmune interferon timing. |
| **Module 3: Microvascular Pruning, Single-Nucleus Pathology & Alternative Scaffolds** | [`deep_frontiers/`](deep_frontiers/) | `26/26 PASS` | [`deep_frontiers/formal/PHDeepFrontiers.lean`](deep_frontiers/formal/PHDeepFrontiers.lean) (8 main) | Fractal capillary pruning (`VEGF` vs. `VEGF+BMPR2`), 3D Y-fork oscillatory shear, 60,790-nucleus `EndMT` potential and nuclear bioenergetics (global energy depression rather than pure glycolysis surge), biventricular pericardial septal coupling (IV fluid decompensation `32.7% → 93.7%`), 14-gene pulmonary co-expression PCA (`PC1 = 30.3%`), `K75E` MD falsification and `2B0U` Follistatin wrist epitope geometry (`32` residues, `31.2%` `BMP9` identity), and bulk endothelial dilution (`61–83%`). |

![Mechanistic overview of pulmonary vascular remodeling, right-ventricular failure, and nine-cohort BMPR2 modifier analysis](figures/master_7walls_overview.png)

## Verification

```sh
lean formal/PHTheoreticalLaws.lean
lean open_frontiers/formal/PHOpenFrontiers.lean
lean deep_frontiers/formal/PHDeepFrontiers.lean
```

Each folder's automated self-audit records pass/fail checks in `results/self_audit_report.csv`, `open_frontiers/results/self_audit_open_frontiers.csv`, and `deep_frontiers/results/self_audit_deep_frontiers.csv`.

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

# Multi-Scale Pulmonary Vascular Remodeling, BMPR2 Penetrance Modifiers, Single-Nucleus Pathology, and Alternative Ligand-Trap Geometry

[Bio Works](../../../../README.md#study-index)　✦　[Paper 1: Remodeling, Penetrance & Clinical Physiology](paper/ph_seven_walls_and_shield.pdf)　✦　[Paper 2: Multi-Scale Mechanisms, Single-Nucleus & Scaffold Physics](paper/ph_sixteen_open_frontiers.pdf)　✦　[Credit and reuse](#credit-and-reuse)

**[Remodeling, Modifiers & Clinical Physiology · PDF](paper/ph_seven_walls_and_shield.pdf)**　 /　 **[Multi-Scale Mechanisms, GWAS MR & Scaffold Physics · PDF](paper/ph_sixteen_open_frontiers.pdf)**　 /　 **32 main Lean 4 theorems**　 /　 **78/78 self-audit checks PASS**

This study organizes three analytical modules of pulmonary hypertension research into two companion papers, simulation code, real-data tables, 24+ figures, a worldwide evidence inventory and master gap register (`evidence_inventory/`), a deep computational validation suite (`validation_suite/`), and 32 machine-checked Lean 4 theorems (`0 errors, 0 sorry, 0 axioms`).

No wet-lab or clinical trial result is claimed. Nothing here is medical advice.

## Analytical Modules and Verified Totals

| Module | Folder | Audit | Lean 4 file | Questions Investigated and Findings |
|---|---|---|---|---|
| **Module 1: Remodeling, Modifiers & Clinical Physiology** | [`src/`](src/), [`figures/`](figures/), [`results/`](results/) | `24/24 PASS` | [`formal/PHTheoreticalLaws.lean`](formal/PHTheoreticalLaws.lean) (9 main) | Scarred vascular remodeling, right-ventricular failure, donor-level $\Sigma$-adjusted `BMPR2` modifier analysis (`7` indep. datasets, `9` contrasts, `VIF = 1.276`; perm `p = 0.5747`; `189` Tier-1 nominal carrier + indep-5 FDR genes; `PDE8A`/`LTBP1` Tier-2 multi-tissue assoc.), sex-stratified mortality, Group 2/3 PH, screening/`PVOD` gating, and dosing safety. |
| **Module 2: Multi-Scale Propagation, Bifurcation & Ligand-Trap Overlap** | [`open_frontiers/`](open_frontiers/) | `28/28 PASS` | [`open_frontiers/formal/PHOpenFrontiers.lean`](open_frontiers/formal/PHOpenFrontiers.lean) (13 main) | Multi-scale `BMPR2` folding-to-survival propagation, dimensionless $\tilde{G}_{\mathrm{crit}} = 2$ (Hill $n = 2$) zero-load bifurcation sensitivity, `GTEx v11 SuSiE` causal triage, `ActRIIA`–`BMP9` geometric overlap and `F102A` MD falsification, pressure-matched RV survival, optimal tapering, Starling `PVOD` filtration, and autoimmune interferon timing. |
| **Module 3: Microvascular Pruning, Single-Nucleus Pathology, GWAS MR & Scaffolds** | [`deep_frontiers/`](deep_frontiers/) | `26/26 PASS` | [`deep_frontiers/formal/PHDeepFrontiers.lean`](deep_frontiers/formal/PHDeepFrontiers.lean) (10 main) | Fractal capillary pruning, 3D Y-fork shear, `60,790`-nucleus `EndMT` potential and bioenergetics (global energy depression), septal-shift coupling, 14-gene lung PCA, `K75E` MD falsification and `2B0U` Follistatin geometry, bulk EC dilution, and full `11.37M`-SNP `GCST007228` two-sample MR (`BMPR2 OR = 0.493, PP.H4 = 0.982`; `SNAP25`/`PRX`/`TMEM38A` null). |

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

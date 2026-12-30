# Pulmonary hypertension: theoretical frontiers

[Bio Works](../../../../README.md#study-index)　✦　[Paper 1: Seven Walls](paper/ph_seven_walls_and_shield.pdf)　✦　[Paper 2: Sixteen Frontiers](paper/ph_sixteen_open_frontiers.pdf)　✦　[Credit and reuse](#credit-and-reuse)

**[Seven Core Walls & Shield · 12 pages](paper/ph_seven_walls_and_shield.pdf)**　 /　 **[Sixteen Open & Deep Frontiers · 12 pages](paper/ph_sixteen_open_frontiers.pdf)**　 /　 **23 main Lean 4 theorems**　 /　 **78/78 self-audit checks PASS**

This study organizes three waves of theoretical analysis on pulmonary hypertension into two companion papers, complete simulation code, real-data tables, 19 figures, and 23 machine-checked Lean 4 theorems (`0 errors, 0 sorry, 0 axioms`).

No wet-lab or clinical trial result is claimed. Nothing here is medical advice.

## Structure and verified totals

| Wave | Folder | Audit | Lean 4 file | Highlight |
|---|---|---|---|---|
| **7 Core Walls + 9-Cohort Shield** | [`src/`](src/), [`figures/`](figures/), [`results/`](results/) | `24/24 PASS` | [`formal/PHTheoreticalLaws.lean`](formal/PHTheoreticalLaws.lean) (7 main) | 200,000+ virtual entities; 16,006 stitched genes across 9 cohorts (`p = 0.0005`); `PDE8A` & `LTBP1` in 9/9 cohorts; `BIRC3` disproved. |
| **8 Open Frontiers (`Q1–Q8`)** | [`open_frontiers/`](open_frontiers/) | `28/28 PASS` | [`open_frontiers/formal/PHOpenFrontiers.lean`](open_frontiers/formal/PHOpenFrontiers.lean) (8 main) | Zero-load scar lock (`G > 0.70`); `GTEx v11 SuSiE` switches (`SNAP25`, `TMEM38A`, `PRX` PIP `0.87–1.00`); `F102A` falsified in moving water; right-heart twin `AUC 0.805`; optimal taper; Starling `PVOD` flood law. |
| **8 Deep Frontiers (`D1–D8`)** | [`deep_frontiers/`](deep_frontiers/) | `26/26 PASS` | [`deep_frontiers/formal/PHDeepFrontiers.lean`](deep_frontiers/formal/PHDeepFrontiers.lean) (8 main) | `VEGF+BMPR2` vs knots; 3D Y-fork flow steal; 60,790-nucleus `EndMT` & honest global energy-crash reversal; `IV` fluid backfire (`94%`); hybrid `PC1 = 30.3%` genetics; `K75E` falsified & `2B0U` Follistatin exit door (`32` res, `31.2%` `BMP9` id); `61–83%` bulk EC dilution. |

![Master 7 walls overview](figures/master_7walls_overview.png)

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

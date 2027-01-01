# ActRIIA-Fc Ligand Selectivity, BMPR2 Folding Stability, Right-Ventricular Transcriptomics, and Clinical Trial Safety

[Bio Works](../../../../README.md#study-index)　✦　[Paper PDF](paper/ph_positive_frontiers.pdf)　✦　[Lean 4 proofs](formal/PositiveFrontiers.lean)　✦　[Credit and reuse](#credit-and-reuse)

**[Research paper · 7 pages](paper/ph_positive_frontiers.pdf)**　 /　 [LaTeX source](paper/ph_positive_frontiers.tex)　 /　 [30 main Lean 4 theorems](formal/PositiveFrontiers.lean)　 /　 [Quarantine log](archive_conceptual_toy_models/README_QUARANTINE.md)

This study examines five questions in pulmonary hypertension: whether small-RNA differential counts arise from reverse-complement sequence orientation across all 142 raw files; which `ActRIIA-Fc` point mutations preserve `Activin A` binding while reducing `BMP10` and `BMP9` contacts in explicit saline molecular dynamics; whether a charge-unbiased folding cycle separates destabilizing from catalytic `BMPR2` kinase mutations; which right-ventricular failure genes replicate across two human cohorts under meta-analysis versus single-cohort false-discovery control; and what ChEMBL human target potencies, posted `ZENITH` bleeding rates, and leak-free ASPIRE landmarked walk updates show about treatment safety and prognosis.

No wet-lab or clinical trial result is claimed. Nothing here is medical advice.

## Key verified results

| Question / System | Main Finding | Limit |
|---|---|---|
| **Small-RNA sequence orientation** | `hsa-miR-550a-3p` matches 20,695 exact starts vs. zero for `hsa-miR-550b-2-5p` across all 142 files (`p = 0.00012` / `0.00008`, counting bias `p = 0.352`). | Primary balanced comparison is modest (`n = 64`). |
| **`ActRIIA-Fc` explicit-solvent MD & audit** | Neutral `TYR51` misses `Activin A` (`6.15 Å`). Legacy `w8_3_1ns_md_saltbridge_stability.csv` ran `500 ps`/complex (`1` seed; `4.5 ns` cumulative), giving `+9.3` `Activin A` and `-35.4` `BMP10` contacts for `I83N+Y51S`. | `7PPA` aligns `BMP10:BMPRII` by two-step superposition. Static Baker–Hubbard H-bonds (`>= 120°`) are separated from `< 3.5 Å` polar pairs in `results/actriia_starting_structure_provenance.csv`; experimental $K_d$, folding, and bleeding remain open (`results/actriia_claim_support_audit.csv`). |
| **`BMPR2` kinase folding (`3G2F`)** | Charge-unbiased tripeptide cycle (`ρ = −0.098`, `p = 0.817`) splits misfolding variants (`R491W`, `C347Y`, `C420R`) from folded catalytic mutants. | Qualitative separation only. |
| **Donor-disjoint right-heart DE** | `3` independent bulk cohorts (`N = 214` RVs) yield `3,593` meta `q < 0.05` genes (`OSMR`, `NOX4`, `ANGPT2`, `CA4`, `STAT3` pass single-cohort `GSE198618 q < 0.05`). Excluding the `11` overlapping snRNA donors from `GSE345645` (`n = 131` remaining) yields `3,427` disjoint 4-layer meta `q < 0.05` genes. | `0/417` pass single-cohort `q < 0.05` in the original 2 cohorts alone. |
| **ASPIRE landmarking** | Point estimates rise modestly across `6, 12, 18` mo (`0.740→0.758, 0.755→0.769, 0.772→0.785`). | All three CIs include zero (`p = 0.074, 0.356, 0.592`; inconclusive). |
| **Formal proofs** | `PositiveFrontiers.lean` compiles cleanly (`0 errors, 0 sorry, 0 axioms`; 30 main / 64 total declarations). | Verifies deductive consequences of model equations, not patient outcomes. |

![Explicit-solvent ActRIIA-Fc molecular dynamics selectivity analysis](figures/w8_thorough_3d_drug_sponge.png)

## Verification

```sh
lean formal/PositiveFrontiers.lean
```

Raw external caches (`w5_geo`, `w5_chembl`, `w5_pdb`, `w5_trials`) are excluded to keep repository size small; scripts and curated result tables remain included.

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

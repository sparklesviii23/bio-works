# ActRIIA-Fc Ligand Selectivity, BMPR2 Folding Stability, Right-Ventricular Transcriptomics, and Clinical Trial Safety

[Bio Works](../../../../README.md#study-index)　✦　[Paper PDF](paper/ph_positive_frontiers.pdf)　✦　[Lean 4 proofs](formal/PositiveFrontiers.lean)　✦　[Credit and reuse](#credit-and-reuse)

**[Research paper · 10 pages](paper/ph_positive_frontiers.pdf)**　 /　 [LaTeX source](paper/ph_positive_frontiers.tex)　 /　 [30 main Lean 4 theorems](formal/PositiveFrontiers.lean)　 /　 [Quarantine log](archive_conceptual_toy_models/README_QUARANTINE.md)

This study examines five questions in pulmonary hypertension: whether small-RNA differential counts arise from reverse-complement sequence orientation across all 142 raw files; which `ActRIIA-Fc` point mutations preserve `Activin A` binding while reducing `BMP10` and `BMP9` contacts in explicit saline molecular dynamics; whether a charge-unbiased folding cycle separates destabilizing from catalytic `BMPR2` kinase mutations; which right-ventricular failure genes replicate across two human cohorts under meta-analysis versus single-cohort false-discovery control; and what ChEMBL human target potencies, posted `ZENITH` bleeding rates, and leak-free ASPIRE landmarked walk updates show about treatment safety and prognosis.

No wet-lab or clinical trial result is claimed. Nothing here is medical advice.

## Key verified results

| Question / System | Main Finding | Limit |
|---|---|---|
| **Small-RNA sequence orientation** | `hsa-miR-550a-3p` matches 20,695 exact starts vs. zero for `hsa-miR-550b-2-5p` across all 142 files (`p = 0.00012` / `0.00008`, counting bias `p = 0.352`). | Primary balanced comparison is modest (`n = 64`). |
| **`ActRIIA-Fc` explicit-solvent MD & FEP audit** | Neutral `TYR51` misses `Activin A` (`6.15 Å`). Across `n = 3` seeds (`9100, 9200, 9300`; `9.0 ns`), `I83N+Y51S` reproduces an `Activin A` polar H-bond gain (`+2.00 ± 0.43`, Welch `p = 0.011`), while earlier single-seed `BMP10` drop (`−35.4`) weakens to `−12.7 ± 12.0` (`p = 0.351`) and `BMP9` stays `−9.4 ± 8.8` (`p = 0.343`; latch `90.0%` vs `78.3 ± 16.9%`). Staged 21-window `Y51S` FEP closes `TYR` electrostatics (`0.01–1.00 kcal/mol`) and `Activin A` (`−0.63`), but buried-pocket LJ/hydration hysteresis remains `+7.49` (`BMP10`) and `+3.72 kcal/mol` (`BMP9`). | `7PPA` aligns `BMP10:BMPRII` by two-step superposition. Single-pass FEP and contact counts cannot certify BMP9/BMP10 sparing; wet-lab SPR/BLI remains required (`results/actriia_claim_support_audit.csv`). |
| **`BMPR2` kinase folding & explicit MD (`3G2F`)** | Charge-unbiased tripeptide cycle (`ρ = −0.098`, `p = 0.817`) and `500 ps` explicit `TIP3P + 150 mM NaCl` MD (`results/b5_bmpr2_3g2f_explicit_md.csv`) separate misfolding (`R491W` breaks `R491–E386` `2.72 → 8.05 Å, 0%`; `C347Y` swells core `5.53 → 5.78 Å`, `0.50 → 1.05` H₂O) from catalytic variants (`K230E` breaks `K230–E243` `2.72 → 4.61 Å, 25%`; `R332Q` preserves all 3 bridges). | Qualitative/short-timescale separation only. |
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

# Design Decisions Log

| # | Module | Decision | Alternatives Considered | Rationale |
| :- | :- | :- | :- | :- |
| 1 | M1 | Freeze `results/module1_frozen_predictions.json` prior to loading `Fig 3` ELISA | Simultaneous fit to LC-MS + ELISA | Prevents circular calibration and preserves true out-of-assay evaluation. |
| 2 | M1 | Align MS-to-ELISA strictly on matched `WT-H` only; report both aligned and unaligned ratio MAE plus absolute `Abeta40`/`Abeta42` log-MAE | Fitting scale factor across all mutants | Avoids masking mass-balance or antibody-offset artifacts behind ratio cancellation. |
| 3 | M1 | Evaluate both spreadsheet-mean (`Model B`) and complete-case (`Model B-CC`) ignoring silently zeroed missing LC-MS cells | Dropping variants with missing tripeptides | Exposes imputation sensitivity (`25` exact zero cells) without hiding original spreadsheet entries. |
| 4 | M1 | Audit `6IYC` chain B against UniProt `P49768` | Assuming cryo-EM coordinate WT | Programmatically flagged engineered `Q112C` disulfide crosslink while confirming all 6 FAD sites match WT. |
| 5 | M2 | Use Ensembl-verified `rs12973192` (`19:17642430-17642430`) and `rs12608932` (`19:17641880-17641880`) | Unverified SNP identifiers | Caught that `rs12973499` lies 34 Mb distal to `UNC13A`. |
| 6 | M2 | Residualize `STMN2`/`UNC13A` against pan-synaptic `SNAP25+SYP+SYT1` and aggregate bulk regions to donor IDs | Reporting unadjusted region-level p-values | Separates synapse-loss confounding and repeated-donor pseudoreplication from candidate specificity. |
| 7 | M3 | Enforce exact cumulative myelin mass balance in `H3_B` ODE (`max_err = 2.55e-15`) | Uncoupled phenomenological decay curves | Prevents unphysical creation or loss of shed myelin lipid/iron mass. |
| 8 | M3 | Compare `GSE48350` control-aging signatures against 1,000 matched-size random gene sets | Asymptotic correlation p-values alone | Controls for broad age-related transcriptional drift (`iron_ferritin_4gene p_perm = 0.082`). |
| 9 | M3 | Test `ENIGMA HCP` structural-to-functional coupling against an anatomical-lobe rival null | Raw unadjusted cortical correlations | Quantifies coupling surviving coarse spatial lobe structure (`Delta R^2 = +0.197`). |
| 10 | All | 500-draw `+/-35%` Monte Carlo ensembles, strict impersonal prose, zero banned words, zero-CDN HTML | Single point trajectories and CDN dashboards | Avoids false point precision and guarantees offline reproducibility. |

# Paired blood and lung analysis plan

Written on 15 December 2026 after checking the public GTEx V8 file headers and URLs and before evaluating any expression values. This is a local plan, not an external preregistration. The original observation in the supplied archive is a different target involving PBMCs and unpaired lung tissue.

## Primary comparison

Use the GTEx V8 gene TPM matrix and the matching public sample description. Select whole blood and lung. Link by the standard first two tokens of the GTEx sample code. Average TPM within donor and exact tissue label if needed before applying log2(1 + TPM). Join the two groups on common donors. Require all seven original genes, mapping legacy CTGF and CYR61 to CCN2 and CCN1. Require one unambiguous GENCODE row for each.

Within each tissue over these complete pairs, center and scale each log expression by its sample mean and sample SD. Take the equal-weight mean of the seven standardized genes YAP1, WWTR1, LOX, LOXL2, COL1A1, CCN2 and CCN1. Estimate the Spearman correlation of the two donor scores. Use a two-sided random permutation of donor alignment with 19,999 draws and the plus-one correction. Use a paired donor bootstrap with 5,000 draws for a percentile interval, recalculating the score standardization. The primary comparison is unadjusted. Report it regardless of outcome.

## Secondary checks

- Check donor linkage with a sex-associated positive control, XIST. Report each panel gene, the BMPR2/ACVRL1/ENG reserve score and leave-one-gene-out diagnostics.
- Compare the paired signal with random panels matched to tissue expression, variation and detection. Account for candidate selection when interpreting gene-level results.
- Test shared donor attributes and technical effects with conditional regressions using age band, sex, death classification, RNA integrity, ischemic time and collection center where estimable. Separately assess the effects of leukocyte and erythrocyte marker abundance. Check for dependence on handling, rare detection or a few unusual donors.
- Evaluate out-of-sample prediction on donors held out from fitting, with training-only standardization. Distinguish a rank correlation from utility in predicting continuous lung scores. Compare blood-only with covariate-only and combined predictions.
- Healthy and diseased donors are not distinguished here. This test cannot determine PAH case discrimination, biopsy equivalence, a distal-vessel score or causal direction. Use only public data under GTEx terms. Release aggregate comparisons, with no donor codes.


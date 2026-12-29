# Proposed analysis and access requests

Draft only. No proposal has been submitted. The CO-20 timing pattern, the published donanemab subgroup results and the public ADNI worksheet have already been examined. Treat their analyses as exploratory. Freeze this plan, endpoints, decision rules and code before testing against an independent sample. Follow each custodian’s approved environment and disclosure rules.

## Request A · Test the timing result without individual records

**Update after the first timing screen.** [FDA Table 6](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144) supplies the six rounded estimates, marginal confidence intervals and counts. The [follow-up analysis](mechanisms/README.md) uses the printed weeks as its primary clock, with the original nominal months as a sensitivity check. The main outstanding request is the joint covariance of the adjusted contrasts. The trial's own analysis code and exact timing would also remove rounding and calendar ambiguity.

**Title** — Does the time course of cognitive and functional slowing agree with a two-stage amyloid-to-tau model?

For [CLARITY AD, NCT03887455](https://clinicaltrials.gov/study/NCT03887455), request the unrounded vector of placebo minus lecanemab adjusted CDR-SB changes at months 3, 6, 9, 12, 15 and 18, the full 6 × 6 covariance matrix of those estimated **contrasts**, visit-specific denominators, estimand, model, missingness and sensitivity analysis details. The covariance of raw outcomes alone is insufficient. A minimal alternative is the estimate and standard error of the contrast below, computed by the original analysts. [Eisai's route](https://eisaiclinicaltrials.com/our-commitment/) points to CSDR.

Define B(t) as the absolute placebo minus active difference at month t. The main diagnostic is

```text
L = B(12) − (4/9) B(18)
Var(L) = V12,12 + (16/81) V18,18 − (8/9) V12,18 .
```

The simple cascade requires L ≤ 0. Report the estimate and interval, accounting for the exploratory selection of month 12. For all five early visits jointly, transform the estimated covariance using rows eᵢ − (tᵢ/18)² e₁₈ and obtain simultaneous one-sided lower bounds by a prespecified multivariate normal max statistic or a participant-level bootstrap respecting randomization. A conservative alternative uses Bonferroni across the five visits. A p-value against zero treatment effect at an individual visit is a different test. Repeat in an independent trial with its own calendar, estimating the analogous contrast at a prospectively chosen fraction of follow-up. Include both PET arms where possible to check whether the assumed amyloid difference actually grows monotonically.

## Request B · Estimate average benefit by baseline tau

**Title** — Absolute and relative treatment effects by baseline tau burden with repeated PET and cognitive outcomes in early Alzheimer disease

**Draft scientific summary for a data custodian**

We propose a secondary analysis of randomized treatment assignment in [TRAILBLAZER-ALZ 2, NCT04437511](https://clinicaltrials.gov/study/NCT04437511). We will estimate the relationship of pretreatment tau PET to the treatment effect on CDR-SB at week 76, compare absolute and relative effect scales, and examine whether the timing of clinical separation is consistent with a prespecified two-stage model. We will separately characterize regional PET changes and memory performance in participants with available imaging. We will report aggregate estimates, uncertainty, missingness and sensitivity analyses, following the data provider’s disclosure policy. We will make no individual treatment recommendations. The main scientific contribution beyond the [published subgroup analysis](https://pubmed.ncbi.nlm.nih.gov/42273802/) is a direct comparison of absolute and relative effects with a longitudinal test of the model.

**Requested files** for [Lilly / Vivli](https://vivli.org/ourmember/lilly/) or an analogous approved trial package

- Protocol, analysis plan, data dictionary, anonymized linkage key, randomized arm, randomization strata, visit codes, study day, site or region where available, baseline stage, age, sex, education, screening CDR-SB, prior medication and vascular risk information.
- All available outcomes, including after discontinuation, item-level CDR and CDR-SB, iADRS and cognitive subtests for delayed memory if collected. Keep unrelated scales separate. Specify score directions and allowable ranges.
- Pretreatment and repeat amyloid PET in Centiloids, tau PET global and regional SUVR, including frontal, temporal and staging measures if acquired. Request tracer, acquisition protocol, reference tissue, processing version, quality flags and visit timing. Request plasma p-tau217 if available. Do not assume raw images or GAP-43 are in the release.
- Missing-visit reasons, withdrawals, death, adverse events and ARIA timing, treatment interruptions, switches after clearance and rater blinding information when available. Request the PET substudy eligibility rules, invited counts and reasons for absent scans. Do not require genetic data.

**Analysis plan**

1. Reproduce the primary publication's endpoint, sign convention and analysis population. Tabulate randomization, missing baseline PET, numbers at each visit, linked modalities, follow-up, and attrition by arm and baseline stage. Investigate discrepancies before subgroup analysis. Never restrict the main clinical analysis to follow-up PET completers.
2. Use all randomized participants with valid baseline tau for effect modification, retaining assigned arm even if treatment stops. Distinguish the full randomized treatment effect from this measured-baseline population. Estimate mean change by categorical visit with arm, continuous baseline tau, arm × tau × visit and all lower terms, baseline score × visit and trial adjustment factors. Use a within-person covariance model and report uncertainty. Define the primary interaction as the change in absolute placebo-minus-treatment benefit at week 76 per baseline tau SD. Report estimated arm means and differences at fixed quantiles together with relative effects and their joint uncertainty. Avoid ratios near zero placebo change. Check nonlinear terms, baseline severity and overlap. A comparison of significant versus nonsignificant subgroups is not a test of interaction.
3. Use a treatment-policy estimand for treatment interruptions. Follow the sponsor's strategy for death, report sensitivity to informative withdrawal and distinguish death from ordinary missing scores. Check missing-at-random assumptions with arm-specific pattern-mixture shifts. Compare results with and without selection weighting for imaging availability based on pretreatment variables. Keep ARIA, drug exposure and plaque clearance out of the primary baseline modifier model. Postrandomization conditioning can introduce selection bias.
4. Evaluate the timing contrast separately from subgroup effects. Treat regional tau and amyloid change as mechanistic outcomes. Changes after assignment alone cannot establish that removing a specific molecular species mediated the clinical effect. Report secondary tests with multiplicity control. Estimate detectable interactions by simulation using actual counts, residual covariance and dropout before attempting flexible subgroup models.

## Request C · Natural-history trajectories

Request [HABS release 3](https://www.synapse.org/habs) and, independently, [ADNI](https://adni.loni.usc.edu/data-samples/adni-data/). Request the same imaging definitions where possible, exact elapsed time, memory test versions, delayed recall, PACC components, clinical status, structural MRI, medication exposure, and continuous CSF GAP-43 and p-tau181 where measured. Test whether early amyloid change predicts later regional tau change and whether tau change predicts subsequent memory decline. Require ordered intervals for that specific analysis. Keep contemporaneous associations separate. Fit a repeated-measures model to the original visits with explicit measurement error and practice effects. Do not regress later cognition on a slope estimated using future scans. Hold out people, and preferably an entire cohort, for validation.

### Coverage audit for approved exports

Run [audit.py](audit.py) only inside an approved environment after local mapping, quality checks, unit checks and removal of missing-value sentinels. It expects exactly these columns in order.

```csv
study,person,arm,day,kind,series,value
```

Use a study-specific pseudonym and a consistent study-relative integer day. Use randomized assignment for trials and a constant observational label for cohorts. Allowed kinds are `amyloid_pet`, `tau_pet`, `memory` and `clinical`. Define a separate series per tracer, region, reference, pipeline, units or test version unless harmonization has been validated. A composite or CDR-SB should be classified as clinical, never as pure memory. The program rejects duplicate observations and inconsistent assignments. It does not interpret sponsor dictionaries or verify randomization.

```sh
python audit.py private/approved.csv --window 180 --span 365
python audit.py private/approved.csv --window 90 --span 730
```

These windows are exploratory choices. Each aligned visit requires all three modalities within the indicated total time window. Two visits must use the same series for each measure and be separated by at least the span on **every** measure. Counts of three repeated measures without alignment are also shown. Longitudinal modeling should retain actual timing and incomplete histories. The audit counts people with any supplied observation, so compare against the separate randomized roster. Small aggregate cells may still require suppression. Do not publish protected rows or place them in Git. The included case table uses a different schema and must stay separate.

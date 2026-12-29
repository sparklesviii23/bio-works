# How early did synaptic markers respond in INTERCEPT-AD?

[Arm summaries](intercept_inputs.csv) · [Simulator](intercept.py) · [Nominal visit results](intercept_results.csv) · [Sampling time sensitivity](intercept_timing.csv) · [Tests](test_intercept.py)

**The two repeated-dose groups leave the tie intact.** A model in which soluble tau turns over before synaptic markers respond comes closer to neurogranin. A direct response comes slightly closer to VAMP2. A model in which newly occurring tau events drive injury tracks the direct model almost exactly. A separate single-dose group challenges *all three* immediate-onset models.

This phase 1 trial randomized participants within dose cohorts to sabirnetug or placebo. The two repeated-dose groups approached saturation of the measured antibody–oligomer complex in cerebrospinal fluid (CSF). They provide an early opportunity to compare time courses. The trial studied a different antibody from lecanemab and found no significant clinical benefit. Plaque PET signal also fell, so treatment did not isolate soluble amyloid. Changes in CSF proteins can reflect release or clearance. They cannot establish how many synapses survived or how much cognition changed. [Siemers et al., §§3.6–3.10 and Discussion](https://pmc.ncbi.nlm.nih.gov/articles/PMC12184067/)

## What participants contributed

Each entry is the placebo mean minus the treated mean of individual percentage changes from baseline, in percentage points. Positive values mean lower relative concentrations with treatment. The [Cline et al. supplement, Tables 1, 6 and 7](https://pmc-oa-opendata.s3.amazonaws.com/PMC12184040.1/mmc1.docx) provides schedules, means, standard deviations, sample sizes and contrasts. Calculations use the rounded Table 6 means. The paper's text reports medians.

| CSF marker | Single 60 mg/kg, day 21 | Three 25 mg/kg doses, day 35 | Three 60 mg/kg doses, day 63 | Day 35 / day 63 |
|---|---:|---:|---:|---:|
| Neurogranin | −8.47 | 19.80 | 28.73 | 0.689 |
| VAMP2 | −9.50 | 23.07 | 26.18 | 0.881 |
| p-tau181 | −9.18 | 12.50 | 25.25 | 0.495 |
| p-tau217 | −8.70 | 18.82 | 25.05 | 0.751 |

These are **different cohorts at different doses**, with 5–6 participants per reported arm and marker. Each person contributed one baseline and one follow-up CSF measurement. The pooled repeated-dose placebo group rose by 14.84% for neurogranin and 18.09% for VAMP2. The single-dose placebo group fell by 4.30% and 4.32%. The pooled repeated-dose controls include another schedule at day 70. This design makes the within-person order of changes unknowable. The p-tau rows show how the apparent order depends on which assay is used.

## Comparing the predictions

For each marker, assume the same unknown conversion factor from a simulated response to the placebo gap in both cohorts. Divide the predicted earlier response by the predicted later one to obtain **r**. Test the residual **earlier gap − r × later gap**. This eliminates the scale and keeps the sampling error in the later gap. The displayed observed ratios are descriptive. No ratio of noisy observations enters the test.

| Path, no extra delay | Predicted day 35 / day 63 | Neurogranin residual [95% interval] | VAMP2 residual [95% interval] |
|---|---:|---:|---:|
| Direct response | 0.994 | −8.75 [−19.17, 1.67] | −2.95 [−12.30, 6.41] |
| Fast tau events | 0.993 | −8.72 [−19.13, 1.70] | −2.92 [−12.27, 6.44] |
| Soluble tau, 23-day half-life | 0.732 | −1.22 [−11.67, 9.22] | 3.91 [−6.01, 13.84] |

All intervals are nominal and in percentage points. The common placebo contributes only once, with weight 1 − r. The treated arms receive weights −1 and r. For independent single- and repeated-dose controls, the respective weights are 1 and −r. Assuming independent arm means, each arm contributes vᵢ = wᵢ² SDᵢ² / nᵢ to the variance. The Welch–Satterthwaite degrees of freedom equal (Σvᵢ)² / Σ[vᵢ² / (nᵢ − 1)]. Intervals use the two-sided Student t quantile. They are conditional on fixed model parameters and ignore systematic differences between cohorts. Neither the markers nor the scenarios are independent replications. No multiplicity adjustment was applied.

**Single-dose check.** At the scheduled day 21 draw, direct response predicts +23.21 and +21.15 points for neurogranin and VAMP2, respectively. Soluble tau predicts +11.70 and +10.66. Both observed contrasts point in the opposite direction. Nominal two-sided residual p-values are 0.010 and 0.0067 for direct response and 0.0070 and 0.0025 for soluble tau. The conflict challenges the shared assumption that a single dose and three doses have the same response per unit of modeled engagement. Adding a 28-day wait gives zero at the single-dose visit for every path. Even then the VAMP2 residual has nominal p = 0.036. These small groups and disparate placebo trajectories give little basis for picking one mechanism.

## How the simulator was used

- **Supply.** The single-dose cohort received drug on day 1 and had CSF sampled on day 21, giving 20 elapsed days. Repeated-dose cohorts received infusions on days 0, 14 and 28 or 0, 28 and 56. The model scales each concentration curve to its scheduled CSF median of 282.7, 869.8 or 1,161.6 ng/mL, respectively. The primary interpolation convolves exponentially decaying doses with first-order entry of assumed half-time one day. For repeated doses the remaining fraction x after one interval solves 1 + x + x² = 1.32 or 1.25 using the serum AUC accumulation ratios. The single dose uses the 391.4-hour terminal half-life. [Siemers et al., Table 3 and §3.6](https://pmc.ncbi.nlm.nih.gov/articles/PMC12184067/)
- **Engagement.** The input g = C / (C + 136 ng/mL) uses the [sponsor's fitted half-maximal CSF complex concentration parameter](https://acumenpharm.com/wp-content/uploads/Acumen-Pharmaceuticals_-ADPD_poster_2024.pdf#page=1). Investigators measured total CSF drug and antibody–oligomer complex in separate assays. The unmeasured fraction of synaptic toxin neutralized is assumed to follow g. Alternate inputs assume full immediate engagement, use 283.1/391.4-hour terminal half-lives for repeated doses, slow entry to three days, or multiply or divide 136 by three. These are interpolations around sparse observations.
- **Response.** The [existing filters](../biophysics/pathways.py) act on g with a shared final response time constant of 4.224 days, a [rat slice spine recovery proxy](../biophysics/METHODS.md). The direct path applies just this filter. The events path first computes g + (1 − g) × [1 − exp(−0.14 × integral of g in years)] for immediately affected tau events. The soluble path first filters g with a time constant of 23 / ln(2) days using the [human tau labeling estimate](https://pmc.ncbi.nlm.nih.gov/articles/PMC6137722/). Turnover of the toxic species and the kinetics of the CSF markers remain uncertain. The calculation uses an hourly grid and no clinical score conversion.
- **Sensitivity.** Across six inputs the nominal day 35 / day 63 ratios range from 0.978 to 1.000 for direct response and 0.706 to 0.737 for soluble tau at the reference response time. Increasing the shared time constant to 28 days gives 0.805 and 0.521 with the primary input. A separate fixed delay of 28 days with the reference time constant gives 0.783 and 0.165. All 216 repeated-dose intervals at nominal visits include zero. The same grid applied to single versus repeated dosing adds 216 checks.
- **Sampling uncertainty.** [Cline et al., §2.2](https://pmc.ncbi.nlm.nih.gov/articles/PMC12184040/) report actual intervals of 30–47 days after dose one for the biweekly cohort and 62–92 days across the four-week cohorts. Keeping nominal dose times and concentrations fixed, we pair early draws at 30, 35 and 47 days with late draws at 62, 63 and 92 days. Without added delay, predicted ratios span 0.853–1.273 direct and 0.590–0.881 soluble. Only assigning the late group day 92 creates a nominal conflict for neurogranin with direct and fast event models in this grid. Day 92 is an extreme across pooled schedules, with no evidence it was typical for the 60 mg/kg arm.

## Why the correlations cannot establish mediation

[Supplementary Table 9](https://pmc-oa-opendata.s3.amazonaws.com/PMC12184040.1/mmc1.docx) relates antibody–oligomer complex to individual marker changes. Neurogranin has r = −0.433 (n = 34), p-tau181 −0.325 (33), p-tau217 −0.345 (31) and VAMP2 −0.240 (33). Neurogranin tracks engagement more closely than either measured p-tau marker by point estimate, whereas VAMP2 tracks it less closely. In Table 8, p-tau181 tracks duration more closely than neurogranin (−0.504 versus −0.423). Differences in assay error, participant subsets, dose and timing matter. The published unadjusted regressions neither test the differences between dependent correlations nor condition on a randomized change in tau. The [authors describe exclusions and exploratory tests in §2.5](https://pmc.ncbi.nlm.nih.gov/articles/PMC12184040/).

## Reproduce

From this directory, run `../.venv/bin/python intercept.py` and `../.venv/bin/python -m unittest -v test_intercept`. The two result files regenerate offline using the input CSV and existing simulator. Optional `--verify` checks the source hash, 20 arm summaries and four correlations against the published supplement if cached as `../private/disc_sabir_supp.docx`.

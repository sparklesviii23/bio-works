# Do human trials distinguish direct amyloid injury from fast tau injury?

[Figure](comparison.png) · [Methods and reproducibility](METHODS.md) · [Study 201](STUDY201.md) · [INTERCEPT-AD](INTERCEPT.md) · [CELIA](CELIA.md) · [Original simulator](../biophysics/README.md)

**The timing supports a rapid reduction in ongoing injury. It leaves the molecular cause unresolved.** A direct effect of soluble amyloid and an immediate effect on harmful tau events give almost the same clinical predictions. Across five lecanemab regimens and six visits in a separate trial, the largest difference between those predictions was **0.0069 CDR-SB points**. The typical uncertainty in a single clinical estimate was much larger.

The evidence narrows the possibilities in two ways. A model in which antibody binding immediately reverses the full treatment-responsive deficit predicts too much benefit too soon. A fixed rule equating a change in measured tau with an equal change in harmful tau activity predicts too much benefit in several tau-directed trials. Fast tau toxicity could still involve a specific species or intracellular process that these measurements miss.

These are retrospective tests on published group summaries. The analysis uses no individual treatment records. Positive CDR-SB differences mean less worsening in cognition and daily function. Both Clarity AD groups worsened.

![Clarity AD trajectories and Study 201 week 27 dose comparisons above conditional tau predictions for TOGETHER and CELIA](comparison.png)

## 1. Predict early clinical benefit from the late result

I used the [existing exposure, binding and injury simulator](../biophysics/METHODS.md) to predict each treatment schedule. All three fast pathways start with the same simulated reduction in free amyloid protofibrils. They differ in what is injured next. Each receives one clinical scale factor set by the **0.451-point advantage at week 79** of Clarity AD. The early clinical contrasts and all Study 201 clinical results were left out of that scaling. The scenarios were developed with knowledge of the publications, so this is a retrospective prediction exercise.

The [FDA clinical review, Table 6](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144) reports week 27 worsening of 0.626 on placebo and 0.454 with lecanemab. The adjusted advantage was **0.172 points** (95% CI 0.049 to 0.294).

| What generates clinical benefit | Predicted week 27 advantage | Study 201 error across 30 contrasts¹ |
|---|---:|---:|
| Direct amyloid injury is prevented | 0.150 | 0.222 |
| New harmful tau events are prevented immediately | 0.146 | 0.223 |
| A soluble tau pool turns over with a 23-day half-life | 0.130 | 0.219 |
| The same soluble pool with a further 28-day wait | 0.112 | 0.216 |
| Only accumulated tau burden matters² | 0.051 | 0.207 |
| Existing score impairment reverses rapidly as antibody binds | 0.451 | 0.324 |
| Simple benchmark proportional to dose intensity and elapsed time | 0.154 | 0.193 |

¹ Root mean square error in CDR-SB points. Lower is closer. An always-zero prediction scores 0.227. The dose benchmark beating the more detailed forecasts is a warning that their common drug-to-injury mapping misses some dose behavior. [All predictions](clinical201.csv) · [Timing](timing.csv) · [Joint comparison](joint.csv)

² The accumulated-burden row forces an endpoint fit for shape comparison. It would require **453%** of placebo worsening to be preventable under the model. That violates the assumed capacity. This limitation was already visible in the [original experiment](../biophysics/README.md).

**Using the original CSF and placebo trajectories also leaves a tie.** The cross-dose calculation uses equal protofibril supply between arms and uniform untreated injury over time. That avoids assigning high-dose biomarker measurements to unmeasured regimens. Replaying the high-dose total CSF protofibril results and weighting by observed placebo worsening, now with the same 4.2-day response filter for each pathway and no additional tau delay, gives week 27 estimates of **0.177 direct, 0.171 fast events and 0.152 soluble tau**. The original comparison included a further 28-day wait for tau and no shared final filter on the tau paths. It gave 0.154 for events and 0.131 for soluble tau. Which model comes closest depends on these assumptions. The [23-day estimate](https://pmc.ncbi.nlm.nih.gov/articles/PMC6137722/) describes average human CNS tau turnover. The toxic species could have a different lifetime.

## 2. Challenge the forecasts with five other randomized groups

[Study 201](https://pubmed.ncbi.nlm.nih.gov/33865446/) tested five active schedules and placebo. I combined [tabulated results](https://clinicaltrials.gov/study/NCT01767311?tab=results) at weeks 53 and 79 with 20 readings from supplementary Figure S3B. Chart readings at the ten tabulated contrasts agreed within 0.0025 points. This measures transcription accuracy. The [trial's sampling uncertainty](STUDY201.md) is much larger.

- **At week 27**, 10 mg/kg every two weeks showed about 0.195 points of benefit in Study 201. The corresponding forecasts were 0.150 and 0.146. At 5 mg/kg every two weeks the observed contrast was about −0.239 against a direct prediction of +0.108. The models fit the high dose better than the lower doses.
- **Across all 30 contrasts**, the reference statistical comparison gives a likelihood ratio of **1.04 to 1** for direct injury versus fast tau events. The range was 0.98 to 1.13 across 12 binding and supply scenarios and three assumed visit correlations. These are ratios for fixed forecasts under assumed errors. They give no credible basis for assigning odds to the biology.
- **Measured p-tau provided some predictive information.** Using only the ten tabulated dose-by-visit contrasts, a model driven by CSF p-tau changes had an error of 0.207 versus 0.255 for direct injury, 0.257 for fast events and 0.211 for dose intensity. It uses actual Study 201 biomarker results, an information advantage. All six [uncertainty checks](proxy_noise.csv) for p-tau allowed either ordering versus direct injury. On the separate ADAS-Cog14 scale, the dose benchmark had the smallest error among these four. [Endpoint comparisons](sensitivity.csv)
- **Two 10 mg/kg schedules illustrate the ambiguity.** At month 12, biweekly dosing removed 21.1 more Centiloids of plaque than dosing every four weeks. The clinical advantage was 0.137 points (approximate interval −0.275 to 0.549). The CSF p-tau reduction was 6.0 pg/mL *smaller* (difference −6.0, approximate interval −22.9 to 10.9). Only 10 and 16 participants contributed those p-tau results. APOE ε4 prevalence differed substantially after a safety amendment. [Active-arm estimates](active.csv)

**Why the tie persists.** In the fast event model amyloid can immediately change the rate at which toxic tau events occur. When those events have little feedback on the existing tau pool, their prevention follows the same time course as direct protection. Even exact amyloid measurements would leave that limiting case indistinguishable from direct injury using cognition alone.

## 3. Test the assumption that measured tau carries the benefit

Intervening on tau is more informative than correlating two responses to an amyloid drug. Comparing trials still requires assumptions about which tau species were reached, exposure, patient mix and other drug effects.

| Human perturbation | Conditional prediction and observation | Interpretation |
|---|---|---|
| **Bepranemab** in [TOGETHER](https://pubmed.ncbi.nlm.nih.gov/43008775/) | If the [reported 33–58% slowing of regional tau PET accumulation](https://pmc.ncbi.nlm.nih.gov/articles/PMC12739807/) also prevented that fraction of harmful new tau events, the model predicts **+0.26 to +0.46** points. At week 80 the 90 mg/kg group showed **−0.34** (95% CI −0.78 to +0.09). At 45 mg/kg it was −0.04 (−0.47 to +0.40). | The high dose challenges that equivalence. The PET range spans regions and arms and is a scenario range. PET measures accumulated pathology. The paper also reports a favorable exploratory ADAS-Cog14 signal. [Calculations](together.csv) |
| **Gosuranemab** in [TANGO](https://www.nature.com/articles/s43587-023-00523-w) | At the high dose unbound N-terminal CSF tau fell 92.6%, versus 8.8% with placebo. A separate rule based on CSF p-tau181 or total tau predicts **+0.35 or +0.40**. The observed week 78 difference was about **+0.01**. | The clinical contrast is imprecise, approximately −0.51 to +0.53. Both predictions fit that uncertainty. The antibody targeted extracellular N-terminal tau. |
| **Diranersen** in [CELIA](https://biogen.gcs-web.com/news-releases/news-release-details/biogen-presents-phase-2-celia-data-aaic-demonstrating-meaningful) | From low to high exposure, a linear total-CSF-tau rule predicts **+1.35, +1.57, +1.74** at week 76. Reported gaps were **+0.54, +0.28, +0.18**. | A saturating response gives about +0.51 in all arms. The linear rule looks too strong. The primary dose-response test missed its endpoint (p = 0.21). These are [conference data](CELIA.md), separate from the peer-reviewed evidence. [Calculations](transfer.csv) |

These checks put pressure on **specific proxy assumptions**. None of the trials selectively removed all the tau species that could mediate an amyloid effect. Conversely, direct amyloid injury can coexist with a separate causal effect of tau. A mixed mechanism remains plausible.

## 4. Look for an earlier synaptic response

In [INTERCEPT-AD](https://pubmed.ncbi.nlm.nih.gov/39955261/), an antibody targeting soluble amyloid oligomers changed synaptic markers within weeks. The day 35 versus day 63 response ratio was **0.69 for neurogranin** and **0.88 for VAMP2**. The model gave 0.73 for soluble tau and about 0.99 for both direct injury and fast tau events. Neurogranin came closer to the soluble model, VAMP2 to the other two. All repeated-dose comparisons admitted both explanations. The single-dose group moved in the opposite direction to all three immediate predictions. These were different small cohorts and different schedules, with 5–6 people per group. [Timing analysis and limitations](INTERCEPT.md)

## What would change the conclusion?

The most informative observation would be an **independent change in the proposed toxic tau activity while free amyloid is held comparable**. A randomized comparison of amyloid treatment with and without a tau-directed intervention, also including appropriate control arms, would be informative only if it verified engagement of the relevant tau species. Serial measurements in the same participants would need to distinguish free and antibody-bound amyloid, tau activity, synaptic injury or function, and clinical decline.

The decisive contrast would be whether inhibiting that tau activity removes the *additional* synaptic protection from amyloid treatment. Persistence would favor a direct component. Loss would support tau dependence if ceiling effects, off-target effects and unequal amyloid exposure were excluded. More observations of the same two downstream markers after only one intervention cannot resolve the mathematical equivalence by themselves.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

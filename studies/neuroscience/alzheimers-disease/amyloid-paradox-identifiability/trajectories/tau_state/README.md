# Must amyloid change tau to disrupt a neuron?

[Figure](comparison.png) · [Methods and reproducibility](METHODS.md) · [Original four-group evidence](../human_factorial/README.md) · [Four-arm simulator](../factorial/README.md)

**The strongest conclusion is that some rapid responses to amyloid depend on tau that is already present. The data do not establish whether that tau must change first.** I would keep pre-existing susceptibility as the simpler explanation for the one-hour activity loss. The evidence weakens specific models that require a rise in bulk phosphorylated tau or tau in the cell body to explain all the injury. A fast, localized toxic change at a synapse remains plausible.

Two separate facts matter. Amyloid can alter tau in human neurons. Tau taken from diseased human brains can itself disrupt synaptic function in an animal assay. Establishing that the first process causes the second within an hour in the same human neurons requires an additional link.

![The predictions diverge under selective blockade. Three enzyme interventions, a time series and a patient trial test different aspects of tau biology.](comparison.png)

## What would separate the two explanations?

In the [earlier one-hour experiment](https://doi.org/10.1002/alz.14403), amyloid reduced the proportion of active human-derived neurons by about **15.96 percentage points** with tau and **1.04 points** without it. Both explanations reproduce those numbers.

- **Pre-existing susceptibility.** Amyloid uses an existing feature of the neuron that depends on tau. A later change in tau could be a consequence of injury.
- **Induced toxicity.** Amyloid first alters tau. That altered form or interaction then disrupts neuronal function. Normal tau supplies the material for the change.

I reran the original model and added an idealized intervention that blocks only the proposed change, preserving pre-existing tau function. The one-hour calculations use the measured response scale. The week 12 simulations use the original drug exposure and synaptic injury model. Their units stay separate.

| Modeled intervention | Pre-existing susceptibility | Half of the tau-dependent loss via a change | All tau-dependent loss via a change |
|---|---:|---:|---:|
| Remove all tau, one-hour activity loss | 1.04 points | 1.04 points | 1.04 points |
| Block 80% of the induced change only, one-hour loss | **15.96 points** | 9.99 points | **4.03 points** |
| Block 100% of the change only, one-hour loss | 15.96 points | 8.50 points | 1.04 points |
| Reduce ordinary tau by 80%, extra amyloid-treatment benefit retained at week 12 | 20.1% | 20.1% | 20.1% |
| Block 80% of the induced change only, extra amyloid-treatment benefit retained at week 12 | **100%** | 60.0% | **20.1%** |

The 80% setting is hypothetical. The separation is a consequence of the model assumptions. It describes the measurement we need. It gives no estimate of what a particular therapy would achieve. [Simulation results](results/brain.csv)

## First test — an intervention in human neurons with tau present

[Al Kabbani et al. (2026), Figures 2D and 3B](https://www.mdpi.com/1999-4923/18/8/1038) changed enzymes involved in the organization of microtubules. They measured tau in the cell body and the size of clusters of Homer1, a protein at the receiving side of synapses, three hours after amyloid exposure. The study is a close partial test because tau remained present and its abnormal accumulation was attenuated.

| Group | Tau in cell body | Synaptic Homer1 cluster size | Share of original size deficit remaining |
|---|---:|---:|---:|
| Untreated reference | 100% | 100% | — |
| Amyloid alone | 145% | 55% | 100% |
| Amyloid with reduced TTLL1 | **91%** | **73%** | **59%** |
| Amyloid with reduced TTLL4 | 110% | 93% | 16% |
| Amyloid with reduced TTLL6 | 155% | 45% | 123% |

All values are approximate means I calculated from three plotted biological repeats per condition. The reference is the untreated control with the control intervention. Cluster size measures a structural change. It cannot be read as a count of lost synapses.

**TTLL1 is the most informative comparison.** The excess cell-body tau signal was gone at three hours, while the mean Homer1 cluster size was still about 27% below control. The change from 55% to 73% was uncertain. The authors’ [supplementary Figure S4](https://pmc-oa-opendata.s3.amazonaws.com/PMC13516559.1/pharmaceutics-18-01038-s001.zip) shows no significant difference in cluster size between these two exposed groups. A deficit relative to control at this time could also reflect a transient earlier tau change.

Three checks prevent a strong causal conclusion.

1. **The measured tau signal predicts some variation.** Across three interventions, predicting cluster size from remaining excess cell-body tau gave an error of 16.6 percentage points, versus 25.0 for predicting no change from amyloid alone. The microtubule marker polyglutamylated tubulin gave nearly the same error at 17.1. The enzymes can affect synapses through several routes.
2. **The ranking reverses when one group is left out.** TTLL4 had the widest uncertainty, with a standard error of 27.5 points. Without it, prediction error was 20.3 points using tau versus 14.8 using the unchanged response. Leaving one observation out of each of the amyloid and TTLL1 groups gave a residual deficit ranging from 34% to 92%.
3. **The matched baseline is missing.** The paper lacks a TTLL1-only control for this exact cluster-size outcome. An unexposed level of 73% for that group would imply complete protection, and 118% would imply no protection on an additive scale. The published baseline measures of general neuronal activity do not supply this number.

[Extracted observations](al_kabbani.csv) · [Predictions](results/predictions.csv) · [Errors](results/errors.csv) · [Uncertainty](results/uncertainty.csv) · [Missing baseline sensitivity](results/baselines.csv)

## Second test — can a measured tau change predict the timing?

[Bassil et al. (2021), Figure 2](https://doi.org/10.1038/s41467-021-25344-6) followed human stem-cell-derived neurons over 21 days. I used the [original data workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC8410795.1/41467_2021_25344_MOESM7_ESM.xlsx) to compare phosphorylation at sites S396/404 with synapsin, a presynaptic marker. In one lower exposure group on day 14, the phosphorylation signal was about **0.55** compared with **1.03** in controls, while synapsin counts remained **20% below control**. A preceding signal could have left lasting injury.

I left out one synapsin visit at a time and predicted it from the other visits at that exposure. The table shows the lowest root mean squared error across the tested response delays, in percentage points of control. Lower is better.

| Assumed driver of injury | Main analysis, 14 predictions | Include flagged values | Omit questionable early time point |
|---|---:|---:|---:|
| Steady response during exposure | **10.1** | **11.4** | 11.4 |
| Proportional to excess pS396/404 | 15.2 | 17.7 | 13.6 |
| Response to pS396/404 saturates quickly | 11.0 | 12.6 | **11.1** |

**A strict proportional relationship performed poorly. A saturating response remained competitive.** The steady response is a simple benchmark consistent with pre-existing susceptibility. A rapidly induced and persistent tau state could also look steady. The phosphorylation measurements are noisy, and these data cannot resolve the first hour.

The workbook duplicates all 24 day-one phosphorylation entries at day three. I used the shared row once and repeated the comparison without either day. There were at most four wells per condition. The delay and saturation checks are exploratory. [Full series](results/series.csv) · [Predictions for omitted visits](results/held_out.csv) · [All timing checks](results/timing.csv)

## Third test — did pre-existing tau properties predict vulnerability?

[Buchholz et al. (2025), Figures 4 and 5](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) measured activity at one hour. The first reported measurement of tau in the cell body was at **three hours**, when it was 1.57 times baseline. By 24 hours it was about 0.88 times baseline. Sampling at three hours cannot establish that the redistribution preceded the one-hour effect or that it was absent beforehand.

One tau form, 1N4R, had high phosphorylation at S262 **before** exposure and restored susceptibility. Another form, 2N4R, also had high basal phosphorylation, around 6.9 times the wild-type value, yet showed no comparable drop in activity. The correlation across six reintroduced forms fell from +0.75 to −0.16 when 1N4R was omitted. The signal depends on one form. These data suggest a role for the initial tau context without establishing which feature matters. A pre-existing molecule can also be unusually easy to convert. [Form comparisons](results/forms.csv) · [Influence check](results/influence.csv)

## What happened in living patients?

The [AuTonomy trial, NCT04619420](https://clinicaltrials.gov/study/NCT04619420?tab=results) enrolled 523 participants with early Alzheimer's disease. Posdinemab targets an extracellular form of tau phosphorylated at position 217. Week 104 results were publicly posted in the registry and presented in the [AD/PD conference report](https://www.jnjmedicalconnect.com/media/attestation/congresses/neuroscience/2026/adpd/results-from-the-phase-2b-auonomytrial-of-anti-p-tau.pdf#page=14).

| Week 104 result versus placebo | 1,000 mg group | 3,000 mg group |
|---|---:|---:|
| Difference in change in free CSF p217-positive tau, ng/L | −19.7 | −24.5 |
| Primary iADRS-MCI benefit, points (95% interval) | +1.00 [−2.01, +4.08] | 0.00 [−3.09, +3.04] |
| CDR-SB benefit, points (95% interval) | +0.33 [−0.22, +0.89] | −0.14 [−0.70, +0.42] |

Free tau measured in cerebrospinal fluid fell, with just **5, 10 and 12 people** contributing those changes in the two treatment groups and placebo respectively. The clinical analyses had many more contributors. Neither dose established clinical benefit. An antibody can reduce free measurable protein by binding it. This trial did not verify blockade of the proposed intracellular event at a synapse or independently manipulate amyloid. [Inputs](patients.csv) · [Contrasts](results/patients.csv)

There is independent evidence that some tau species can be toxic. [Ondrejcak et al. (2025), Figures 3–4](https://doi.org/10.1007/s00401-025-02897-0) found that antibodies against particular tau fragments prevented or reversed impaired synaptic plasticity caused by material from human brains in a **rat** assay. This establishes biological plausibility for toxic human tau. It cannot show when that tau became harmful or whether amyloid generated it during the acute response.

## The measurement that would change the verdict

The strongest evidence would come from the same human neuronal system, with **ordinary tau function preserved**, a candidate pathological state measured before the functional change, and independent evidence that this state was selectively suppressed. Compare amyloid exposure with and without that suppression and include both corresponding unexposed baselines. Measure free amyloid and the same early functional endpoint across conditions.

An activity loss still near 16 points despite verified strong suppression would favor pre-existing susceptibility for that candidate. A fall toward 4 points with 80% selective suppression would favor an induced toxic state. A matched effect of the altered tau state without amyloid would strengthen the latter interpretation. The existing studies leave room for both mechanisms acting together.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

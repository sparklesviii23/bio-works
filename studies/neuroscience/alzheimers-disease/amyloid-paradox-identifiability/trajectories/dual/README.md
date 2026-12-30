# Can soluble amyloid, synapses and tau explain the timing of lecanemab’s effect?

**Bound amyloid follow-up** · [Explore residual activity and tau timing](../residual/lab.html) · [Read the evidence and pause–restart comparison](../residual/README.md)

[Run the offline lab](lab.html) · [Equations, assumptions and sources](METHODS.md) · [Reference model scores](results/scores.csv) · [4,096 parameter settings](results/screen.csv) · [Previous timing study](../mechanisms/README.md)

**A fast response combined with slower injury prevention can reproduce the broad clinical pattern. The data do not establish which process preserves the initial benefit.** Two different models can produce indistinguishable month-36 differences even when they use identical free amyloid, antibody-bound amyloid, synaptic and tau trajectories. They disagree sharply when the model disables tau accumulation or simulates an interruption.

The strongest limitation is prospective prediction. Fitting only through month 12 overpredicts the month-18 gap. The later clinical levels depend heavily on the assumed background course of decline, and the regional tau measurements remain difficult to reproduce. No tested model explains every observation robustly.

This is an exploratory in silico study of **group differences** in CLARITY AD. All pathway rates, activity fractions and intervention results below are simulated unless identified as observations. They require independent clinical evaluation. They cannot guide individual treatment or interruption decisions.

## 1. Why total soluble amyloid can rise while harmful activity falls

The trial’s cerebrospinal fluid (CSF) assay counted free and antibody-bound amyloid-β protofibrils together. The [CTAD 2025 presentation, slide 8](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/CTAD-2025/Horie-et-al_Effects-of-LEC-on-PF_CTAD25-final.pdf?hash=304348d8-7554-4f86-97fb-c184adfe48ae#page=8) reports the following adjusted changes. The [abstract](https://pmc.ncbi.nlm.nih.gov/articles/PMC12725903/) describes the assay and sample selection. This is a conference analysis of a subset of the trial.

| Month | Placebo total | Lecanemab total | Reported p | Participants, placebo / lecanemab |
|---|---:|---:|---:|---:|
| 12 | +19% | +59% | 0.0126 | 120 / 117 |
| 18 | +29% | +45% | 0.2774 | 96 / 90 |

The month-18 comparison is uncertain. Neither time point measures the free fraction or toxicity. Antibody binding could sequester active material while release from plaques or slower clearance raises the measured total. A different possibility is a shift of material between tissue and CSF. Our model treats CSF as a proxy for the local pool. That assumption could fail.

**A quantitative condition for the proposed mechanism.** Set both arms’ baselines to 1, treat adjusted percentage changes as comparable representative concentrations, and suppose an unbound unit has activity 1. If b is the fraction bound and ρ is activity retained by a bound unit, then

```text
Effective activity = measured total × [1 − b(1−ρ)]
At month 12, 1.59 × [1 − b(1−ρ)] < 1.19
Therefore b(1−ρ) > 0.252 approximately.
```

If complexes were completely inactive, **more than 25.2%** of treated material would need to be bound for modeled activity to fall below placebo. If they retained half their activity, the requirement would exceed 50.3%. If each bound unit retained at least 74.8% of its original activity, even complete binding would be insufficient under these assumptions. These are conditional thresholds computed from point estimates. The trial did not measure these fractions. Unequal baselines, assay recovery, other active species or nonlinear toxicity change the calculation.

The model has an exact ambiguity. When both forms clear at equal rates, binding simply moves material between the two pools. It cancels out of the equation for total material. The [reference experiment](results/interventions.json) gives precisely the same month-12 total of 1.583 when the simulated binding rate changes from 1.50 to 0.05 per month. Modeled free material rises from 0.366 to 1.177. With 10% residual activity the apparent protection reverses sign. Both scenarios match the same soluble assay.

## 2. How the two pathways interact

Binding and dissociation determine the free and complex pools. Plaque removal can also mobilize material into them. Reduced active exposure relieves modeled synaptic dysfunction. A separate response combines synaptic relief and plaque removal, drives a local tau difference, and then affects a connected region with a delay. A tau difference can feed back onto synaptic function. Each state describes a change relative to an untreated comparison, so a positive tau difference means less tau pathology on treatment.

The important distinction is **how biological changes reach the clinical score**.

- **Synaptic preservation** allows short-term functional relief, an accumulated benefit from avoiding ongoing synaptic injury, and a separate benefit from avoiding tau-related injury. The fitted direct tau coefficient can be zero. Tau still acts through feedback where enabled.
- **Mixed response plus tau injury** allows current synaptic relief, a reversible effect of the mixed response and accumulated prevention of tau-related injury. The mixed response is an unobserved variable. Its timing can be compared with soluble p-tau. The model does not assume that p-tau itself directly changes cognition.

In the first case, early treatment leaves a head start because earlier injury stayed avoided. In the second, the immediate advantage fades as the delayed group catches up, while the accumulated tau-related advantage grows. The two changes can largely offset each other. A stable clinical gap can therefore conceal a substantial change in the biology supporting it.

## 3. What the simulations reproduced

We varied binding, dissociation, release during plaque removal, residual activity, clearance, synaptic recovery, tau spread, feedback and other parameters across 4,096 settings. The screen required agreement with the total CSF measurements, a protective activity change, approximate biomarker timing, the randomized and extension gaps, both groups’ scores through month 36 and subsequent early-start scores. We chose the tolerances for exploration. Passing them is not a statistical validation.

| Successive check | Synaptic preservation | Mixed response + tau injury | Accumulated tau injury alone |
|---|---:|---:|---:|
| Soluble fit and assumed protective direction | 891 | 891 | 891 |
| Also randomized and delayed-start gaps | 170 | 169 | 0 |
| Also biomarker timing | 21 | 33 | 0 |
| Also both arms and later scores, background slope allowed to change | 18 | 27 | 0 |
| Same requirements with continuing quadratic acceleration | 0 | 0 | 0 |

Fourteen kinetic settings passed for **both** main models using the slope change. Counts describe the chosen search, with overlapping models and arbitrary sampling ranges. They cannot be interpreted as probabilities. Tighter clinical and marker tolerances left zero settings. [Screen results](results/screen.json).

### One shared example

The lab opens on the first shared setting in reproducible draw order, index 306. We selected it **after** examining the outcomes. It is an illustration of ambiguity. Both models receive the same simulated biology. Only the clinical weights differ.

| Month | Observed CDR-SB gap | Synaptic preservation | Mixed response + tau injury |
|---|---:|---:|---:|
| 3 | 0.067 | 0.101 | 0.088 |
| 6 | 0.172 | 0.168 | 0.175 |
| 9 | 0.228 | 0.239 | 0.250 |
| 12 | 0.366 | 0.314 | 0.321 |
| 15 | 0.390 | 0.392 | 0.392 |
| 18 | 0.451 | 0.473 | 0.463 |
| 24 | ≈0.35 | 0.401 | 0.403 |
| 30 | ≈0.39 | 0.399 | 0.396 |
| 36 | ≈0.38 | 0.396 | 0.396 |

The [FDA clinical review, Table 6](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144) gives placebo minus treated worsening through month 18. Higher CDR-SB means worse cognition and daily function. Both groups declined on average. After switching, the [extension](https://pmc.ncbi.nlm.nih.gov/articles/PMC12682705/) comparison is delayed minus early start. There was no continuing randomized placebo arm. Participants opted into follow-up, and the later gaps are approximate readings from Figure 3.

**Same gap, different explanation.** At month 36, synaptic preservation assigns 0.015 points to current relief and 0.381 to prior injury avoided. The second model assigns 0.030 to the current mixed response and 0.367 to accumulated tau-related effects. These model decompositions use unobserved quantities. They are not percentages of benefit established in patients.

### Where prediction fails

- **Timing.** Both miss part of the unusually large month-12 difference. When the clinical weights are trained only on months 3–12, the month-18 forecasts are 0.620 and 0.627 versus 0.451 observed. The earlier fit is unstable even with the kinetic setting fixed.
- **Benchmark.** At the separate reference setting, omitting and refitting one randomized visit at a time gives gap errors of 0.045 for synaptic preservation, 0.030 for the mixed model, 0.217 for tau injury alone and 0.031 for a constant rate reduction. The simple rate model predicts the last two visits from the first four more accurately. The mechanistic models earn their value here by generating different experimental predictions.
- **Both arms and five years.** The shared example gives 0.027 and 0.024 CDR-SB points RMS error in the two curves fitted through month 36. It projects 5.62 and 5.60 points of early-start worsening at month 60 versus about 5.39 in the [five-year sponsor figure](https://media-us.eisai.com/2026-11-16-New-Five-Year-Lecanemab-Data-from-Clarity-AD-Study-Long-Term-Extension-Presented-at-CTAD-2026). Only 351 early starters were observed then. A smooth accelerating background instead projects 6.84 and 6.76. The later data were used to screen settings and provide no independent validation.
- **Biomarkers.** At month 12 the shared example reaches 83% of the final simulated synaptic difference versus 71% for CSF neurogranin. Its mixed response reaches 84%, compared with 96% for plasma and 78% for CSF p-tau181. At month 13 the local and averaged tau differences reach 79% and 77%, compared with 97% for medial temporal and 107% for meta-temporal tau PET. The temporal PET comparison, reserved as a further check, reaches 114%. [PMDA Tables 54–56](https://www.pmda.go.jp/files/000267068.pdf#page=74). Sparse scans, small denominators, overlapping regions and different study subsets limit these ratios.
- **Tau dynamics.** All settings passing the clinical and combined biomarker checks require the modeled tau *difference* to decay without continued input. Omitting regional PET allows settings with self-amplification. This dependence on the PET mapping is a weakness. It does not show that pre-existing tangles disappear in a few months.

## 4. Virtual interventions that distinguish the models

The following month-36 differences use the shared example. The intervention changes the specified mechanism and holds the clinical weights fixed. In the first five rows both groups receive treatment after month 18. The last row uses a different comparison.

| Virtual experiment | Synaptic preservation | Mixed response + tau injury |
|---|---:|---:|
| All pathways operate | 0.396 | 0.396 |
| Remove the soluble signal to synapses | 0.010 | 0.258 |
| Remove the direct plaque input to the mixed response | 0.386 | 0.139 |
| Prevent the mixed response from changing local tau | 0.381 | 0.028 |
| Prevent propagation to the connected region | 0.393 | 0.311 |
| End exposure at month 18 versus never treating | 0.337 | 0.563 |

The comparison changes if the clinical weights are allowed to adapt. For example, after disabling propagation, refitting still gives extension errors of about 0.031 and 0.030. The scores alone cannot establish that connected-region propagation is necessary. [Pathway interventions with and without refitting](results/ablations.json).

Across the 14 shared examples, the median model difference at month 36 is 0.009 points for delayed start and 0.172 after virtual interruption. In every case the second model retains more simulated benefit after interruption. The assumed speed of plaque return matters. Changing its half-time from 36 to 6 months lowers the second model’s retained benefit from 0.563 to 0.388. Existing [phase 2 follow-up](https://pubmed.ncbi.nlm.nih.gov/36544184/) suggests an earlier clinical difference can persist off treatment among returners. It does not distinguish these two models. These simulations do not recommend stopping medication.

## 5. What would actually discriminate between the explanations?

1. **Separate free, antibody-bound and total protofibrils.** In linked existing trial specimens, measure all three from baseline through the first six months and later follow-up. Record assay recovery in the presence of antibody. Test whether any reduction in free or functionally active material precedes a synaptic change. A stable free pool and stable activity despite a higher total would weaken the neutralization explanation.
2. **Measure the order of events.** Link the same participants’ early synaptic markers, p-tau, plaque PET, regional tau PET and blinded cognitive and functional testing. A later regional tau difference with early preserved function would favor a route with less dependence on early propagation. A relationship between earlier regional tau change and later retained benefit would support testing the tau route. Randomized assignment alone does not randomize a mediator.
3. **Analyze existing exposure interruptions and restarts.** Compare free-material rebound, synaptic changes, plaque return and later clinical slopes. Account for reasons for interruption, adverse events and differential follow-up. A planned randomized comparison, when available, would be more informative than self-selected returners.
4. **Validate in another cohort.** Freeze the model, scores, timing and selection rules first. Obtain the joint covariance of visit contrasts, paired outcome and marker records, and observation probabilities. Repeat the test without screening on the validation outcomes.

**Try it in the [lab](lab.html).** On Free & bound, choose Fully active. Watch the activity curve rise while the total stays unchanged. Reset, open Clinical gap and disable Mixed response → local tau. Then compare Interruption at different plaque return half-times. Each experiment changes a specific assumption so you can see which conclusion depends on it.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

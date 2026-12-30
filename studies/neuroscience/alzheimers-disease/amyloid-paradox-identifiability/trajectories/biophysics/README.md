# Can either pathway act within six months?

[Open the offline experiment](lab.html) · [Equations and sources](METHODS.md) · [Clearance and ARIA-E](CLEARANCE.md) · [Numerical results](results/summary.json) · [Earlier timing study](../mechanisms/README.md)

**An immediate stop to new tau accumulation is too slow in one specific model. Direct relief from soluble amyloid can act fast enough in some assays. Faster tau-mediated injury can also fit.** The main unknown is how much ongoing damage comes from the species being blocked. We could not establish a physical impossibility for either broad mechanism.

The [FDA clinical review, Table 6, pp. 144–145](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144) reports week 27 worsening of 0.626 on placebo and 0.454 on lecanemab. The adjusted advantage was **0.172 CDR-SB points** (95% CI 0.049–0.294). CDR-SB combines cognition and daily function. Both groups declined. The week 79 advantage was 0.451 (0.233–0.669).

We ran a compartment model for the first 553 days of the trial with 1-hour time steps. It follows drug in the blood, transport into a fluid compartment, finite binding and removal of soluble aggregates, plaque clearance, tau accumulation and delayed injury. It includes separate tests of synaptic dysfunction, persistent injury, immune effects and MRI findings. It uses group data and experimental proxies. It cannot predict an individual outcome or guide dosing.

## From molecular effects to clinical points

No verified human measurement converts a bound protofibril or a preserved synapse into CDR-SB points. We therefore ask what **share of untreated worsening** would need to come from a pathway. The comparison assumes the pathway's contribution falls in proportion to its modeled injury reduction. The remainder is unchanged. For example, preventing 55% of an injury that causes half of the 0.626-point placebo change would spare about 0.172 points.

The first test assigns **100%** of worsening to each mechanism separately, with zero adverse clinical effect. A result below 0.172 misses the point estimate even under that favorable assumption. A result above 0.172 leaves room for other causes of decline. These are conditional calculations. The measured trial uncertainty, the uncertainty in transferring lab measurements to patients and the choice of clinical model are different issues.

![Simulated maximum benefits at week 27 under the proportional injury model, with the observed trial contrast and marginal interval](results/week27.png)

## 1. Can enough antibody reach soluble amyloid?

[Human phase 1 data](https://pmc.ncbi.nlm.nih.gov/articles/PMC4822297/) give **263 and 116 ng/mL** of lecanemab in cerebrospinal fluid (CSF) after the seventh infusion. These equal 1.75 and 0.77 nM. The reported 0.13% and 0.29% values compare concentrations in CSF and serum. They cannot tell us what fraction of a dose crosses the blood–brain barrier or how much free drug surrounds a synapse.

Fitting those two means gave a simulated first-27-week average of **1.38 nM**. This fit overpredicted the 24-hour CSF means in two other dosing groups by more than twofold. A slower transfer model matched those two groups more closely and gave a similar average of 1.36 nM. Peak exposure was more sensitive, 2.12 versus 1.73 nM. Neither curve measures free interstitial drug.

### Binding and protection can give different answers

The reference calculation assumes local exposure close to the fitted CSF proxy, completely inactive complexes and equal free and bound clearance. For protofibrils it linearly interpolates later [total CSF observations](https://pmc.ncbi.nlm.nih.gov/articles/PMC12725903/). The early free fraction is a prediction. Each row represents a different target or assay.

| Assumed cause of direct injury | Mean bound through week 27 | Full-share gap at week 27 | Share needed for 0.172 |
|---|---:|---:|---:|
| Large protofibrils | 88.3% | 0.531 | 32.4% |
| Small protofibrils | 59.5% | 0.339 | 50.7% |
| Stabilized synthetic Aβ40 dimer | 47.7% | 0.288 | 59.7% |
| Crosslinked Aβ42, 2–12 units, three preparations | 0.5–4.5% | 0.003–0.027 | Over 100% |
| Rat spine attachment assay at its central potency | Separate response | 0.086 | Over 100% |

[Söderberg et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC10119362/), [Yang et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12255133/) and [PMDA, pp. 13–16](https://www.pmda.go.jp/files/000267068.pdf#page=13) used different preparations and assay geometries. The large disagreement between dimer assays prevents a general conclusion about human oligomers. Even a high bound fraction leaves open the toxicity of complexes and the importance of other targets.

- **Local access.** In the small-protofibril model, input at 30% of the CSF proxy yields 0.154 points at full share. The minimum needed for the mean is about **34%** of the proxy if this pathway accounts for all decline, or **103%** if it accounts for half. These are local supply requirements, not percentages of the blood dose.
- **Residual activity.** At reference access the full-share result falls to 0.144 if bound material retains half its activity. Above about **43% retained activity** the reference small-protofibril model misses the mean. Different assumptions about release change this threshold.
- **A functional test.** A fetal rat neuron assay measured half-maximal inhibition of protofibril attachment to spines at 8.2 nM (95% CI 2.3–30). Under a unit-slope concentration response the low, central and high values give 0.220, 0.086 and 0.026 points. To reach 0.172 at full share requires an effective half-maximal concentration of **3.35 nM or lower**, or 2.45 times the modeled exposure at the central potency. This sensitivity concerns a rat assay. It provides no human dosing rule.
- **Recovery versus ongoing injury.** Scaling the small-protofibril model once to the week 79 gap gives 0.177 at week 27 if relief prevents further injury. A purely reversible response with the same fast recovery gives 0.437 at week 27 and 0.460 already at week 13, versus the observed 0.067. A fast biochemical effect on its own does not explain the shape.

[Binding grid](results/binding.csv) · [Required local supply](results/access.csv) · [Spine response and recovery](results/response.csv) · [All visits](results/visits.csv)

## 2. Is propagation of tau too slow?

**The decisive distinction is whether previously accumulated tau keeps causing damage.** [Meisl et al.](https://doi.org/10.1126/sciadv.abh1448) estimated an effective human growth rate near 0.14/year. Suppose all that growth is preventable, pre-existing aggregates stay in place, and the injury rate is proportional to the accumulated burden. With immediate arrest, the treated burden is 7.0% below placebo by week 27. Much less has been avoided on average over the preceding months.

| Model with all decline attributed to that pathway | Week 27 gap | Week 27 after scaling the share to week 79 |
|---|---:|---:|
| Accumulated tau, complete arrest from day one | 0.020 | Cannot reach week 79 |
| Accumulated tau, response follows plaque removal | 0.004 | Cannot reach week 79 |
| New seeding events follow plaque removal, 28-day lag | 0.129 | 0.062 |
| New seeding events follow free small protofibrils, 28-day lag | 0.291 | 0.154 |
| Soluble tau follows free small protofibrils, 28-day lag | 0.217 | 0.131 |
| Direct injury follows small protofibrils | 0.339 | 0.177 |

The last column uses the treated contrast only at week 79 to set a share between 0 and 1. Both columns use the placebo trajectory. A separate timing check discards the intermediate placebo observations, integrates absolute injury and forces the final gap to 0.451 with an unrestricted conversion. It gives **0.050** at week 27 for immediate arrest and **0.148** for direct small-protofibril injury. This explains why the earlier [timing calculation](../README.md) and the present full-share test produce different numbers.

**What would rescue a burden-only explanation?** Over 0.08–0.22/year, day-one arrest yields 0.012–0.031 points. Even putting every increment of placebo decline at the end of its first two visit intervals gives at most 0.048 across those rates. Matching the mean with linear interpolation requires a blockable rate of **1.48/year**, about 10.6 times the central net growth estimate. If underlying gross formation is that fast and is offset by clearance near 1.34/year, both high turnover and slow net growth can coexist. This would require an aggregate clearance half-life near 189 days, which the net growth data alone cannot exclude. Nonlinear injury, direct removal of existing tau or a different toxic pool also change this result.

**Transport alone is inconclusive.** At 0.2–0.4 mm/day measured for physiological tau in [mouse optic axons](https://pubmed.ncbi.nlm.nih.gov/8613759/), a hypothetical 10 mm journey takes 25–50 days. A separate 28-day cellular delay makes that 53–78 days. If only new events cause injury, complete cessation by about day 125 could still reach the mean at full share. A 50 mm journey plus 28 days takes 153–278 days. Human pathogenic cargo may travel differently, and local replication can bypass this journey. The [delay grid](results/tau.csv) includes a zero-distance case.

### A check against other human observations

The [PMDA review, Tables 54–56](https://www.pmda.go.jp/files/000267068.pdf#page=74) reports plasma p-tau181 differences of 0.448, 0.744 and 0.776 pg/mL at months 6, 12 and 18. Anchoring only the last value, a soluble pool driven by plaque removal predicts 0.422 and 0.671 at the first two visits. Instant suppression predicts 0.773 and 0.776. The slow input better describes that marker in this comparison. Its full-share clinical result is only 0.125 at week 27.

For meta-temporal tau PET, the same endpoint scaling gives **0.042–0.050 SUVR** at month 13 across four burden models, below the reported **0.076**. The month 18 contrast was 0.071. These measurements have substantial uncertainty and sample different biology. A single time course transferring proportionally across all these markers is questionable. The [cross-checks](results/summary.json) include neurogranin and a separate calculation that treats plasma p-tau literally as the toxic concentration.

## 3. Could immune clearance hide part of the effect?

The plaque model fits four PET differences with a 0.39 Centiloid root mean squared error. The separate [clearance analysis](CLEARANCE.md) tests a short-lived effect of plaque clearance and an MRI-based edema scenario. The main calculation assigns both zero clinical effect because human coefficients are unknown.

With the assumed recovery times, the modeled fraction of treated participants with active ARIA-E at week 27 is 2.90%. A hypothetical one-point penalty per active case would reduce the group difference by 0.029. A separate hypothetical penalty of 0.5 points per unit of the transient plaque response would reduce it by 0.032. Reversing the sign of the latter tests an immune benefit. These quantities cannot establish a loss of synapses, and summing overlapping harms can double count them. [Sensitivity table](results/clearance.csv)

## 4. Measurements that could change the conclusion

1. **Measure free and bound protofibrils separately**, matched to infusion timing, with placebo, assay recovery and drug interference controls. One day after dose seven and just before the next dose, free small protofibrils are predicted to be **36% then 58% of placebo**. For the large preparation the predictions are **9% then 19%**. These conditional predictions concern comparable fluid compartments. Total alone cannot test them. [Sample times and predictions](results/predictions.csv)
2. **Measure seed activity, soluble tau and regional tau PET in the same participants.** Under immediate arrest at the central rate the modeled aggregate gap is only 3.4% at week 13 and 7.0% at week 27. A rapid decrease in seed activity with little change in total burden would be informative. PET SUVR does not directly read out those percentages.
3. **Pair a synaptic marker with a functional measure.** Scaling [observed hippocampal SV2A tracer decline](https://doi.org/10.1002/alz.14412) exponentially gives a hypothetical loss of 1.59% by week 27. Under a flat proportional injury model, the clinical target corresponds to sparing about 0.43 percentage points of baseline tracer signal. Full-share estimates are 0.86 for small-protofibril protection and 0.056 for immediate aggregate arrest. This illustration does not count synapses.
4. **Link blinded clinical and memory assessments to the same visits**, retaining MRI timing, adverse events and randomized assignment. Obtain the joint covariance of visit contrasts. Six marginal intervals cannot substitute for a joint model comparison.

A direct contribution and a fast tau contribution can both use the same free amyloid signal. For example, fitting weeks 27 and 79 exactly gives one solution with 41.6% of untreated decline attributed to direct injury and 10.6% to new seeding events with a 28-day lag. Other couplings fit those two visits too. These constructed weights illustrate ambiguity. They do not estimate the actual human shares.

## Reproduce

From this directory, keeping the adjacent study inputs in place, run

```sh
uv run --no-project --python 3.12 --with-requirements requirements.txt sh run.sh
```

The computation runs offline with the listed dependencies installed. It regenerates the interactive page, figure and tables and runs 13 numerical tests. [Methods](METHODS.md) explain the optional PDF audit and browser checks. All analyses are exploratory and use published summaries. No individual trial data were used.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

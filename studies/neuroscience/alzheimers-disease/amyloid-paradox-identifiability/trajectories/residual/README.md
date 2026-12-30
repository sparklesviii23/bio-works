# Does amyloid still disrupt synapses after lecanemab binds?

**Synaptic function and prognosis** · [Explore matched human scans and simulated recovery](../synaptic/lab.html) · [Read the evidence and model comparison](../synaptic/README.md)

[Open the offline lab](lab.html) · [Methods and reproducibility](METHODS.md) · [Assay measurements](assays.csv) · [Clinical estimates](phase2.csv) · [Earlier dual-pathway study](../dual/README.md)

**An experiment found partial recovery of synaptic plasticity after lecanemab was added. The remaining impairment could all come from free amyloid.** The same measurements also allow a still-active antibody complex. We found no matched human measurement that separated the two sources of activity and followed them through regional tau change.

Two questions need separate tests. First, does the antibody neutralize the material it binds? Second, if some activity survives, does it affect clinical decline through ongoing synaptic injury, later tau pathology or both? We simulated both questions. A clinical advantage that stays roughly constant across a long treatment gap favors the synaptic model when we match the initial advantage. The evidence cannot select a winner.

This is an exploratory in silico study using nonclinical experiments and human group averages. The results require independent clinical evaluation. They do not establish an individual response, a human toxicity range, or the safety of a treatment change.

## 1. What the synaptic experiment can tell us

Long-term potentiation (LTP) measures how much a synaptic response strengthens after stimulation. In a mouse hippocampal slice study the mean field response at 90 minutes rose by 62.8% with vehicle and 18.3% with predominantly oligomeric amyloid-β. The deficit was 44.5 percentage points. Adding lecanemab narrowed it. [Japanese regulatory review, section 3.1.1.7](https://www.pmda.go.jp/files/000267068.pdf#page=16)

| Condition | Field response change | Original deficit remaining | Deficit recovered |
|---|---:|---:|---:|
| Vehicle | +62.8% | 0% | — |
| Amyloid | +18.3% | 100% | 0% |
| Amyloid and lower antibody exposure | +36.8% | 58.4% | 41.6% |
| Amyloid and higher antibody exposure | +47.4% | **34.6%** | **65.4%** |

The study included 4–7 slices per group. Only the higher exposure had a reported significant improvement over amyloid alone. A detectable residual difference from vehicle was not established. The [European assessment, p. 27](https://www.ema.europa.eu/en/documents/assessment-report/leqembi-epar-public-assessment-report_en.pdf#page=27) discusses the same experiment. These percentages are descriptive calculations from means.

The key ambiguity is visible in the arithmetic. Let **b** be the fraction of the original harmful activity captured and **ρ** the fraction of that activity each captured unit retains. Assume equal total material, unchanged activity of the free portion, linear response and no other antibody effects. The higher-exposure result gives

```text
Remaining deficit = (62.8 − 47.4) / (62.8 − 18.3) = 0.3461
                  = free contribution + bound contribution
                  = (1 − b) + bρ
```

| Hypothetical capture b | Retained activity ρ | Free contribution | Bound contribution |
|---:|---:|---:|---:|
| 65.4% | 0% | 34.6% | 0% |
| 81.7% | 20% | 18.3% | 16.3% |
| 93.4% | 30% | 6.6% | 28.0% |
| 100% | 34.6% | 0% | 34.6% |

All four cases reproduce the same higher-exposure mean. They also accommodate the lower-exposure mean with smaller captured shares. **0–34.6% is the range compatible with this linear calculation**, conditional on taking the means literally. A square-root response lowers the ceiling to 12.0%. A squared response raises it to 58.8%. An antibody could preferentially bind highly active species, affect clearance, or block an interaction with another protein. These effects would change the interpretation of capture. [Assumption tests](results/assays.json)

Two other observations support a protective effect in mixtures.

- [Stern and colleagues, Figure 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC10330525/) found that lecanemab mitigated the LTP impairment caused by fibril-rich material from human Alzheimer brains in mouse slices. The assay still involved multiple species.
- [Singh and colleagues, Figure 2 J, K, O and P](https://doi.org/10.1073/pnas.2314450121) measured synaptophysin and PSD-95 in mouse hippocampal cultures. About 19–28% of the original synaptic protein deficits remained by our readings of the bars. Here amyloid interacted with fibrinogen. The preformed complexes in that paper were amyloid plus **fibrinogen**. This offers another explanation for apparent protection and a different outcome from LTP. We kept these four estimates separate.

The [CLARITY AD cerebrospinal fluid analysis](https://pmc.ncbi.nlm.nih.gov/articles/PMC12725903/) reports free and antibody-bound protofibrils together. Total concentration can rise while active exposure falls. It cannot determine which row of the table applies. We therefore varied human ρ independently of the slice calculation.

## 2. How quickly could retained activity affect tau?

In the simulation the harmful input is free amyloid plus ρ times the bound pool. We changed only ρ while preserving the amounts of free and bound material, plaque removal and all kinetic rates. The comparator always had fully inactive complexes. Each value below measures a **loss of protection** relative to that comparator.

An increase in active exposure first reduces synaptic relief. The next state combines that change with an independent plaque signal. Local tau accumulates the effect over time. A second region responds to the local one. Tau can also feed back onto synapses. This sequence explains the delay *within the proposed equations*. The connected region is a simplified representation of propagation.

| Simulated response | Half of the month-18 loss, median [range] in months | Peak after a one-month pulse, months from its start | Loss of month-18 protection at 10% retained activity |
|---|---:|---:|---:|
| Synaptic function | 1.54 [0.69–3.10] | 1.00 | 12.1% |
| Mixed response | 2.67 [1.41–4.29] | 1.75 | 7.3% |
| Local tau | 6.50 [4.05–8.31] | 4.34 | 8.3% |
| Connected-region tau | 9.19 [5.84–10.75] | 7.31 | 8.9% |

The first and last columns use sustained residual activity from month zero. The pulse occurs during months 6–7 and changes activity only. The summaries describe 14 previously selected biological settings. A 10% assumption illustrates sensitivity. The connected-region loss at month 18 varies from **0.7% to 16.2%** of the protection under full neutralization across these settings. [Time courses](results/timing.json) · [Effect sizes and pathway tests](results/coupling.json)

**These times are conditional on the model.** There is no built-in waiting period. The first detectable change would depend on sampling and noise. The equations make the size of the loss proportional to ρ, so every nonzero value has the same relative timing at fixed rates. At zero residual activity there is no incremental loss. A broader set of 891 settings, screened before the clinical and regional tau checks, gave later median half-response times of **9.83 and 11.91 months** for local and connected tau. [Wider sensitivity](results/challenges.json)

The clinical data cannot resolve these clocks. The [PMDA trial tables 54–56](https://www.pmda.go.jp/files/000267068.pdf#page=74) provide plasma p-tau181 comparisons at months 6, 12 and 18, CSF neurogranin at 12 and 18, and regional tau PET comparisons at 13 and 18. A fluid marker change and the transfer of tau between regions are distinct phenomena. Neither PET region directly observes the simulated connection.

## 3. Where the models differ

The two [previous models](../dual/METHODS.md) have **identical biological states at matched settings**. They differ in how those states influence the clinical score, CDR-SB, which measures cognition and function.

- **Model A, synaptic preservation**, lets avoided synaptic injury accumulate. An early improvement can preserve later function even if its immediate effect fades.
- **Model B, mixed response plus tau injury**, lets a reversible response contribute early and avoided tau-related injury accumulate later. A persistent regional advantage can keep widening the clinical gap.

We held the original clinical weights fixed and increased ρ from zero to 10%. The median modeled 18-month advantage fell by **0.084 CDR-SB points in A** and **0.043 points in B**. These changes are predictions of the fitted equations.

**Disconnecting the synaptic input to the mixed response revealed the clearest difference.** Plaque could still affect tau. Residual activity still reduced synaptic protection by 12.1%, but it now had zero effect on either tau state. A still lost 0.084 points of clinical advantage. B lost zero. The zero arises because B assigned zero weight to immediate synaptic relief in all 14 paired fits. That coefficient was free to vary. Other fits could give a different result. Removing feedback alone changed little. Doubling or halving the regional transfer rate shifted the connected half-response to 8.72 or 9.57 months. [Pathway tests](results/coupling.json)

### Could the trial data identify ρ?

We reran 4,096 kinetic settings at 22 fixed activity levels, or 90,112 combinations, and refit the clinical weights at each combination. The screen required agreement with selected soluble, clinical, biomarker and follow-up checks from the [prior analysis](../dual/README.md). It also explicitly required a protective activity change.

| Retained activity | A passes | B passes | Same kinetics pass both |
|---:|---:|---:|---:|
| 0% | 96 | 87 | 68 |
| 10% | 71 | 66 | 51 |
| 20% | 47 | 58 | 39 |
| 30% | 14 | 47 | 11 |
| 34.6% | 2 | 39 | 2 |
| 50% | 0 | 15 | 0 |
| 60% | 0 | 5 | 0 |
| 65% | 0 | 0 | 0 |

Higher residual activity became harder to accommodate, especially for A. At the 34.6% sensitivity point, relaxing three error tolerances increased the counts to 84 and 89. The original follow-up fit also required allowing a change in the background slope of decline. Counts describe the chosen search and thresholds. They do not measure biological likelihood or exclude values beyond the grid. [Complete screen](results/screen.csv)

## 4. A check using a different trial

In [McDade et al., Study 201, Figures 7 and 9](https://pmc.ncbi.nlm.nih.gov/articles/PMC9768996/), participants had an average 24-month treatment gap before both groups received lecanemab. We used the earlier CLARITY AD fits without adjusting the biological or clinical coefficients to these clinical scores. We approximated the pause by its average duration and explored different plaque return rates.

At 90% retention of the plaque difference over the pause, the following are median predictions after matching the phase 2 clinical gap at the end of the randomized period. Positive differences favor the earlier start. The estimates are read from Figure 9A and rounded.

| Visit | Observed gap | A | B |
|---|---:|---:|---:|
| Month 18 | 0.85 | 0.85 | 0.85 |
| Three months off | 0.78 | 0.83 | 0.90 |
| Before restart | 0.76 | 0.75 | 1.27 |
| Six months after restart | 0.88 | 0.83 | 1.30 |
| Twelve months after restart | 0.78 | 0.87 | 1.32 |
| Eighteen months after restart | 0.82 | 0.88 | 1.34 |

With little plaque return, B continues to accumulate an advantage during the gap. A loses immediate relief but retains earlier protection. A tracks this nearly flat series better. A simple forecast of 0.85 at every visit performs better than either model's median error.

| Prediction task | A median RMSE | B median RMSE | Lower error within matched pairs |
|---|---:|---:|---|
| Match month 18, predict the next five visits | 0.080 | 0.446 | A in 14 of 14 |
| Predict the same five visits on the original scale | 0.346 | 0.178 | B in 14 of 14 |
| Predict changes from month 18 without rescaling | 0.055 | 0.266 | A in 14 of 14 |
| Hold the observed starting gap constant | 0.063 | 0.063 | One common benchmark |

**Why the ranking reverses.** On the original scale, both models start near 0.47, well below the roughly 0.85 seen in the selected phase 2 subset. B's upward drift compensates for that starting error. A is closer on changes. These comparisons address different questions. Neither establishes the mechanism.

Three further checks limit confidence.

1. **Selection and uncertainty.** Only 40 prior placebo and 31 prior active participants appear at restart in this comparison. The actual gaps ranged from 9 to 59 months. The approximate standard error of the clinical gap at restart is 0.48 points under independent arm errors. Perturbing the figure readings using those errors and three assumed correlation patterns favored A on shape in only 66–68% of simulations. These are sensitivity frequencies. The 14 model pairs share data and are not independent replications.
2. **Assumptions about plaque.** Figure 7B suggests about 98% of the plaque contrast remained in a very small subset. A still fits the shape better there and under the previous 63% assumption. At only 6% retention, B has the smaller median shape error. The shape preference for A also appears at both 0% and 30% residual activity in the wider screen. [Scenarios](results/phase2.json) · [Fixed-activity comparisons](results/joint.json)
3. **A biomarker mismatch affects both.** In Figure 7D the between-arm difference in standardized plasma p-tau181 changes is approximately 0.55 at month 18 and 0.60 at restart. If proportional to the modeled mixed response, it would retain about 109% of its initial gap. The models retain a median 53% even in the 98% plaque scenario. The samples change across visits. This challenges the assumed marker mapping or response dynamics in both models.

## 5. What would distinguish the explanations?

The most informative observation would be **a change in synaptic function despite similar free amyloid and similar tau trajectories**. It would separate the questions that the aggregate curves conflate.

- For the molecular question, look for paired free and bound measurements with an independent functional readout, accounting for aggregate type, antibody exposure, assay recovery and prior injury. A repeatable association with the bound pool after accounting for the free pool would challenge complete neutralization. Residual confounding and measurement error would still need evaluation.
- For timing, link early synaptic measures and fluid markers to later regional tau PET in the same participants. The simulations motivate examining the first few months separately from months 6–12 and later follow-up. The measurements need enough resolution to test different lags.
- For clinical discrimination, assess whether cumulative synaptic dysfunction predicts future CDR-SB after accounting for current function, the mixed response and tau history. Evaluate prediction in held-out participants and compare with a constant-gap benchmark. Existing interruption records could supply additional variation if the reasons for interruption and selection into follow-up are addressed.

The current data support partial protection in experimental mixtures. They leave the activity of isolated antibody-bound material and the causal route to clinical benefit unresolved.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

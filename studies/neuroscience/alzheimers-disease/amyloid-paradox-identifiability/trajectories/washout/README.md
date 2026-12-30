# What does a rise in spinal fluid amyloid mean during plaque removal?

[Interactive model](lab.html) · [Equations and reproducibility](METHODS.md) · [Human evidence and proposed test](HUMAN.md) · [Numerical results](results/summary.json) · [Earlier free and bound analysis](../dual/README.md)

**A rise in total protofibrils is consistent with less free material, more free material, or an earlier spike in a different assembly.** We can show exactly when each occurs in a model. The reported human measurements do not select one of these histories. There is also a third explanation for the rise itself. Complexes may stay in fluid longer even if no protofibrils are released from plaques.

This study uses published group summaries and hypothetical kinetics. It does not infer a treatment effect on any individual, establish a toxic flare in patients or provide a basis for changing treatment.

## 1. What rose by 59%?

In a subset of CLARITY AD, investigators measured amyloid-β (Aβ) **protofibrils (PF) captured by a lecanemab-based assay** in cerebrospinal fluid (CSF). They reported that the assay recovered free and drug-bound PF together. It did not separately quantify the bound fraction, every soluble Aβ species or their effects on neurons. [Horie et al., CTAD 2025, slides 5–8](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/CTAD-2025/Horie-et-al_Effects-of-LEC-on-PF_CTAD25-final.pdf?hash=304348d8-7554-4f86-97fb-c184adfe48ae#page=8) · [Conference abstract](https://pmc.ncbi.nlm.nih.gov/articles/PMC12725903/)

| Visit | Lecanemab vs own baseline | Placebo vs own baseline | Difference | Reported p | Participants, drug / placebo |
|---|---:|---:|---:|---:|---:|
| Month 12 | +59% | +19% | +40 percentage points | 0.0126 | 117 / 120 |
| Month 18 | +45% | +29% | +16 percentage points | 0.2774 | 90 / 96 |

The month-18 comparison is inconclusive. An estimated difference at one visit and an inconclusive one later do not establish that the treatment contrast fell. Of 410 participants with baseline CSF, 253 had at least one follow-up. The PET and CSF summaries come from different analysis sets. We have no paired participant-level exposure, imaging, PF fraction and activity records.

**The distinction between free and total material has human precedent.** In a separate [57-person study of MEDI1814](https://pubmed.ncbi.nlm.nih.gov/39319998/), free CSF Aβ42 decreased while total Aβ42 increased. That study establishes that opposite directions can occur in people for another analyte and antibody. It cannot settle what happened to PF or smaller oligomers with lecanemab.

## 2. How much binding would offset the rise?

For a single class, let θ be the fraction of total material bound and η the activity per bound unit relative to a free unit. Suppose a free unit has the same potency across arms, the assay recovers both forms equally, placebo has no therapeutic antibody and effects add linearly. Normalize both arms' starting levels to 1 and use the adjusted changes as representative concentrations. Then

```text
Free PF = total PF × (1 − θ)
Modeled activity = total PF × [1 − θ(1 − η)]
```

At month 12, 1.59 × [1 − θ(1 − η)] must fall below 1.19 to be lower than placebo. Comparing with the original baseline instead uses 1.00.

| Comparison | Required θ(1 − η) | Required θ if bound PF retain 10% activity | Required θ if they retain 50% |
|---|---:|---:|---:|
| Month 12 vs placebo | >25.16% | >27.95% | >50.31% |
| Month 12 vs baseline | >37.11% | >41.23% | >74.21% |
| Month 18 vs placebo | >11.03% | >12.26% | >22.07% |
| Month 18 vs baseline | >31.03% | >34.48% | >62.07% |

For **free concentration alone**, use the first numeric column as the required bound fraction. For example, 30% binding gives 1.113 free units at month 12. This is below placebo but still above baseline. If bound PF retain 30% activity, the modeled activity is 1.256, above placebo. Reduced free concentration and reduced activity are different claims.

These are strict arithmetic cutoffs on rounded summaries. They are neither estimates of occupancy nor clinical thresholds. At equilibrium with one effective binding site, θ = A/(A + Kd) for **free local** antibody A. For fully inert complexes, the month-12 placebo comparison needs A/Kd > 0.336. The cutoff rises to 0.59 against baseline. Free local exposure and effective Kd in these participants are unknown. [Recovery and baseline sensitivity](results/assay_sensitivity.csv) · [Measurement assumptions](METHODS.md#5-what-a-fluid-assay-can-identify)

## 3. Where the extra PF could come from

Plaque can contribute to the soluble pool in two ways. Its surface can help new assemblies form from monomers. During removal, some material might also enter fluid as intact assemblies. These effects can oppose each other as plaque disappears. Direct degradation without release remains possible. Reduced washout of the complexes can raise the total even while new formation falls.

We fitted a decreasing removal rate to three [PMDA PET contrasts, Table 52](https://www.pmda.go.jp/files/000267068.pdf#page=73). We then constructed three examples that reproduce **both** reported PF totals. All values in this table are modeled in units of baseline PF. Each example uses two fitted coefficients for two CSF points. The fits demonstrate ambiguity and have no independent validation.

| Mechanism | Fraction bound | Total PF, months 12 / 18 | Free PF, months 12 / 18 | Activity at month 12 if η = 0.10 |
|---|---:|---:|---:|---:|
| Release with weak binding | 9.1% | 1.59 / 1.45 | **1.445 / 1.318** | 1.460 |
| Release with strong binding | 80% | 1.59 / 1.45 | **0.318 / 0.290** | 0.445 |
| Zero PF release with slower complex loss | 80% | 1.59 / 1.45 | **0.318 / 0.290** | 0.445 |

In the first two examples, free and bound PF clear at the same rate. Binding cancels from the total balance, making the entire modeled total curve identical. The third example has a different total curve between visits. It requires a large initial contribution from surface-dependent production and slow loss of complexes relative to free PF. Across 21 chosen washout and geometry settings, all 21 release fits and 8 zero-release fits satisfied the model constraints. Using [more precise sponsor values](https://patents.google.com/patent/WO2025260029A1/en) gave 21 and 7. These counts describe the grid, with no probability attached. [Trajectories](results/pf_trajectories.csv) · [All fits, including rejected settings](results/calibration_grid.csv)

![Models with the same PF totals give opposite free concentrations. A separate hypothetical local oligomer spike can be smoothed out in fluid.](results/washout.png)

Panel A uses the first two models for the free curves. The slight separation of the two total curves reflects the release and zero-release fits. Panel B holds the measured PF history fixed and varies the release of a separate, poorly detected assembly. Time zero shows the immediate binding step. Only the four points in panel A come from reported changes.

### A timing test for release alone

Suppose the *entire* treatment excess is a fixed yield from the fitted plaque removal rate, followed by any time-invariant, nonnegative combination of transit delays and washout. Under those assumptions, the excess at month 18 must be at least **43.98%** of the excess at month 12. That would give at least **17.59 percentage points**, compared with the reported 16. The shortfall is only 1.59 points. Even a favorable approximate error calculation puts the discrepancy at about 0.21 standard errors or less, holding PET fixed.

**This is too little evidence to reject release alone.** The inequality is a way to challenge the mechanism with more precise repeated observations. Reduced formation on shrinking surfaces, changing yield, different baselines, changing drug exposure and altered transport can all invalidate its assumptions. [Derivation](METHODS.md#3-can-plaque-release-alone-explain-the-timing) · [Month-18 checks after fitting yield only at month 12](results/one_visit_calibration.csv)

## 4. When a temporary flare is possible

A spike requires enough material to enter the active pool for long enough to overcome binding and removal. For a sudden, sustained antibody exposure with rapid binding, define **b = A/Kd**, **c/L** as the ratio of bound to free loss rates, and **s** as the source rate during the burst divided by the original source rate. Count time in mean free lifetimes, 1/L.

- Free material can exceed baseline during the burst only if **s > 1 + (c/L)b**. Even then the burst has to last beyond the [calculated crossing time](METHODS.md#4-when-does-an-oligomer-pulse-cross-baseline).
- With b = 2, c/L = 0.2 and a tripled source, free material first crosses baseline after **0.985 free lifetimes**. If bound material retains 10% activity, modeled activity crosses earlier, after **0.693 lifetimes**. These model units have no established conversion to a human risk window.
- **Kd alone cannot predict a short event.** At the same Kd and exposure, changing the speed of association and dissociation can reverse the result. After a half-lifetime pulse, a slow-binding example ends at 1.73 times the original free concentration. The rapid-equilibrium prediction is 0.710. [Finite-rate comparison](results/finite_rates.csv)
- **A flare and later neutralization can coexist.** In panel B the simulated local free concentration briefly reached 1.082 times baseline, while its delayed fluid readout never rose above baseline on the sampled grid. A shorter lag made the peak visible. In the zero-release example there was no local flare. Both allowed the same late PF measurements. [Lag analysis](results/hidden_assembly.csv)

A free concentration spike becomes a toxicity hypothesis only if the relevant species have demonstrable harmful activity. No patient flare, cognitive worsening or imaging abnormality is inferred here. [Try changing the pulse length, washout and residual activity](lab.html).

## 5. Why monomer targeting can disappoint

Solanezumab targets soluble **monomer**. Lecanemab also binds soluble **aggregates**. A drug can occupy monomers yet remove little material per unit time if the bound complexes persist. A maintained source can then replenish free monomer. It can also leave previously formed aggregates and catalytic surfaces in place.

In a steady-state example with 80% monomer occupancy, zero clearance of bound monomer leaves the original free concentration unchanged while total monomer becomes five times higher. Giving the complexes 1% of the free loss rate lowers free monomer by only 3.2%. With equally fast bound and free clearance it falls by 77.9%. These are [illustrations at fixed input](results/monomer.csv). Strong, sustained removal could reduce new aggregation substantially in a monomer-dependent system.

The [solanezumab clinical CSF studies](https://pmc.ncbi.nlm.nih.gov/articles/PMC6258891/) found increased totals with inconsistent free responses. [EXPEDITION3](https://www.nejm.org/doi/full/10.1056/NEJMoa1705971) and [A4](https://www.nejm.org/doi/10.1056/NEJMoa2305032) missed their primary clinical endpoints. [Lecanemab](https://www.nejm.org/doi/full/10.1056/NEJMoa2212948) and [donanemab](https://jamanetwork.com/journals/jama/fullarticle/2807533) slowed average decline in their trials. [Gantenerumab](https://www.nejm.org/doi/full/10.1056/NEJMoa2304430) substantially reduced amyloid PET in two trials that missed their primary clinical endpoints. These trials cannot isolate the cause of one drug's failure or establish plaque removal as sufficient for clinical benefit.

## 6. What would distinguish the mechanisms in humans?

**The most informative observation would be a decline in Aβ-dependent harmful activity in the same samples in which directly measured free assemblies fall and drug-bound material accounts for the higher total.** Test the activity of the complexes themselves, control for drug carried into the assay and track smaller oligomers separately. Early and late measurements answer different questions.

A sponsor analysis reported weaker correlations with downstream markers on treatment. A separate comparison of those correlations using the largest possible follow-up samples gives absolute approximate Fisher statistics of at most 1.22 across the four markers. These summaries provide no clear between-arm evidence of decoupling. [Calculation and study design](HUMAN.md)

Even an excellent CSF result would establish an effect in sampled fluid under the chosen functional assay. Showing a matching effect at human synapses, identifying the source of the extra material and establishing mediation of clinical benefit each require additional evidence. No unique concentration pattern can prove all three.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

# Does amyloid suppression still help when tau is blocked?

[Open the offline lab](lab.html) · [Figure](comparison.png) · [Methods and reproducibility](METHODS.md) · [Four-arm results](results/contrasts.csv) · [Earlier human comparison](../discrimination/README.md)

**The most informative measurement in this simulation was the extra synaptic protection from suppressing amyloid while the relevant tau activity was independently blocked.** At week 12, an 80% block left 100% of the added benefit in the direct model, 61% in a mixed model and 20% in the fast tau model. These are simulated responses. They do not establish which mechanism operates in patients.

The key is to measure the response more than once. A limit on how much injury can be prevented made direct toxicity look almost exactly like tau dependence at high suppression. At lower exposure the predictions separated again. One alternative involving a separate shared downstream process remained indistinguishable even with perfect measurements of all the modeled outcomes.

![Temporary tau suppression separates the modeled responses. A second test shows how an injury ceiling can imitate mediation at high exposure.](comparison.png)

## Four matched conditions

I ran the [existing simulator](../biophysics/METHODS.md) on four copies of the same starting state. Amyloid treatment used the previous lecanemab exposure and small-protofibril binding model. Tau treatment was an independent, hypothetical switch on **remaining harmful tau activity**, with seven days to reach half its target effect. No available drug was assumed to do this. Tau treatment alone protects synapses in both biological stories, by design.

The table shows predicted reductions in a cerebrospinal fluid (CSF) neurogranin proxy at week 12, in pg/mL. Higher numbers mean less modeled injury. The proxy uses a 14-day average of recent injury prevention. Its scale comes from a late lecanemab result. There are no human combination measurements in this table.

| How amyloid acts | Neither | Amyloid only | Tau only | Both | Added on top of tau | Share retained |
|---|---:|---:|---:|---:|---:|---:|
| Directly | 0 | 89.1 | 113.5 | 202.6 | 89.1 | 100% |
| Half via tau | 0 | 87.9 | 113.5 | 166.7 | 53.2 | 61% |
| Through fast tau events | 0 | 86.6 | 113.5 | 130.9 | 17.4 | 20% |

For the last row, the combination still gives the greatest absolute benefit. Subtracting the tau-only response leaves **17.4** of the **86.6** available from amyloid suppression alone. In a separate run with identical single-treatment responses under both hypotheses, adding amyloid suppression on top of tau still yielded 89.1 versus 17.9. The separation comes from the joint intervention.

**Holding tau exactly equal is the cleanest idealized test.** I also forced the harmful tau trajectory to be identical in the tau-only and combination arms. Amyloid suppression then added 89.1 pg/mL under direct injury and zero under complete mediation. At week 27 the corresponding modeled clinical differences were 0.150 and zero CDR-SB points. An ordinary fractional inhibitor permits further tau changes when amyloid falls. It is weaker than this idealized intervention.

## What to measure, and when

| Information needed | Measurement in a human comparison | What it would establish |
|---|---|---|
| Comparable amyloid suppression | Free soluble amyloid, antibody-bound complexes and drug exposure at matched times in the dosing cycle | Check that the combination reaches amyloid as effectively as amyloid treatment alone. [Human CSF target engagement](https://alz-journals.onlinelibrary.wiley.com/doi/10.1002/alz70861_108918) is encouraging. Free toxic activity near a synapse remains uncertain. |
| Independent suppression of the relevant tau activity | A functional assay specific to the proposed mediator, measured in all four groups alongside total and phosphorylated tau | Verify that the tau intervention actually blocks the mechanism. A [positive CSF seeding study](https://pmc.ncbi.nlm.nih.gov/articles/PMC12220128/) and an [earlier negative study](https://doi.org/10.1186/s40478-021-01185-8) illustrate assay dependence. Seeding competence may differ from synaptotoxicity. |
| Early synaptic response | Repeated neurogranin plus an independent synaptic measure, for example VAMP2, at baseline and weeks 8, 12 and 16 | Estimate the four-arm interaction and check for a delayed response. [INTERCEPT-AD](https://pubmed.ncbi.nlm.nih.gov/39955261/) motivates measuring both proteins. Their turnover, release and clearance could also change. Only neurogranin was quantitatively scaled here. |
| Persistence | Later cognition and daily function, with a synaptic density measure where feasible | Check whether an early signal corresponds to sustained protection. The CDR-SB and SV2A comparisons were much less sensitive to this early interaction under the tested noise assumptions. |

The most telling simulated sequence held amyloid treatment constant, turned the tau switch on at day 56 and released it at day 140. This is a counterfactual timing experiment.

| Fraction of amyloid benefit remaining | Day 56, before | Day 140, during | Day 189, after |
|---|---:|---:|---:|
| Direct model | 100% | 100% | 100% |
| Fast tau model | 100% | 20% | 98% |
| Fast tau model, marker with 30 extra days of lag | 100% | 30% | 68% |

A delayed readout can obscure recovery. The [pulse calculations](results/pulse.csv) include slow engagement and 90-day marker delays. The simulation makes no recommendation about starting or interrupting a treatment.

## Would noisy measurements distinguish the models?

I ran **50,000 synthetic trials per setting** using independent, noisy arm means. At 200 observations per arm, the week 12 marker left only the correct pure model compatible in **95.2%** of direct simulations and **91.0%** of fast tau simulations. At six months, CDR-SB alone left both models compatible in **83.7%** and **88.1%**, respectively. When the truth was mixed, the week 12 test often left just one pure model standing. A binary choice can conceal mixed causation. [Simulation outcomes](results/replicates.csv)

These figures depend heavily on the assumed marker sensitivity. I used [Clarity AD Table 55](https://www.pmda.go.jp/files/000267068.pdf#page=75) to scale neurogranin and approximate its variability. The model overpredicts the month 12 amyloid-only difference, about 90 versus 63 pg/mL. Its week 12 magnitude is particularly uncertain. Halving the assumed week 12 signal drops modeled power to reject the direct model under full mediation from **94% to 42%** at 200 observations per arm. The same loss occurs if actual target suppression is only 40%. These are sensitivity calculations, with no established human sample size. [Measurement comparisons](results/measurements.csv) · [Marker assumptions](results/marker_sensitivity.csv)

## What could fool this test?

1. **A ceiling.** With protection capped at 40% of total injury, the direct model retained 18.8% at the 80% reference setting, versus 20.1% through tau. At one-quarter local antibody exposure and 40% tau blockade it retained 100% versus 60%. The latter comparison has less absolute signal. [Exposure grid](results/confounds.csv)
2. **Different amyloid exposure.** When only the combination received one-quarter local antibody exposure, direct protection appeared to fall to 47%. The free amyloid measurement would flag this mismatch.
3. **Wrong tau species.** If the intervention engages a measured tau marker but leaves the causal activity untouched, even fully tau-mediated amyloid protection can persist. A negative interaction test without verified engagement is inconclusive.
4. **Shared downstream effects.** I constructed a direct mechanism in which the second treatment also interferes with a downstream protective process. In the matched-timing limit it reproduces every output of the tau mechanism. Resolving this case requires an independent test of intervention specificity or a readout before the two processes converge.

**Practical conclusion.** The most informative pattern would combine verified target engagement, a reproducible drop and recovery in amyloid's added synaptic effect, and a similar relationship at partial suppression where the response has room to change. No single plaque, total tau, neurogranin or clinical measurement identifies the pathway. [Full assumptions and tests](METHODS.md)

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

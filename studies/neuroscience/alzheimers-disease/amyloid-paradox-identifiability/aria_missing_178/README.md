# Why did so many ARIA-E episodes appear early?

[INFERRED BOUND] **Takeaway. The original model gets the timing wrong. The gap of 178 cannot tell us how many cases came from fragile vessels, inflammation or slow drainage.**

[OBSERVED HUMAN TRIAL] [Zimmer and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/) recorded brain swelling or fluid on MRI (ARIA-E) in **444 of 2,031** people treated with donanemab. **259 of those 444** had a first episode by infusion three. That is 58.3% of first cases and 12.8% of all treated participants.

[IN-SILICO SIMULATION] With 19 opportunities carrying constant risk within each of 13 starting groups, the same final totals predict **81.06** early cases. The difference is **177.94**. The original groups already included superficial siderosis, a sign of previous bleeding, alongside microbleeds and APOE ε4. In a balanced scenario, adding starting plaque levels, blood pressure and antihypertensive use changes the expectation to **81.99**.

[INFERRED BOUND] If the extra factors can change full-course odds by at most 3.91-fold within a group, the ceiling is **84.69**, closing at most 2.04% of the discrepancy. That cap is an explicit assumption. Published summaries do not show how all these factors occur together. Antithrombotic use includes later exposure and cannot be treated as an established independent baseline predictor. [Baseline audit and proof](BASELINE.md)

![Comparison of pooled early counts and FDA first detections by prior infusion](figures/01_gap.png)

## Which explanations survive the tests?

[OBSERVED HUMAN TRIAL] In the randomized [TRAILBLAZER-ALZ 6 trial](https://pmc.ncbi.nlm.nih.gov/articles/PMC12413699/), the standard and modified groups had **49/207 versus 29/212** ARIA-E cases by week 24, and **50/207 versus 33/212** by week 76. Average plaque reductions at week 76 were similar at 72.1 and 70.9 Centiloids. The two other arms had 39/210 and 41/213 cases by week 76. [Trial registry](https://clinicaltrials.gov/study/NCT05738486?tab=results)

[INFERRED BOUND] The crude relative reduction was 42.2% at week 24 and 35.6% at week 76. Comparable later plaque scans leave early vessel-wall exposure unknown. This makes the randomized schedule comparison useful as a test of predictions, with limited ability to identify a specific molecular pathway.

| Model | [IN-SILICO SIMULATION] What it reproduces | [INFERRED BOUND] Main limitation |
|---|---|---|
| M1 • hidden vessel susceptibility | Strong persistent risk differences within MRI groups can fit 259 and flatten the recurrence gradient with a fitted repeat exposure. | The fitted risk need not be capillary amyloid. A stationary response struggles with the observed schedule contrast. |
| M2 • acute immune response | A shrinking response to accessible amyloid fits 259. One setting nearly reproduces the 10-point trial contrast at 24 weeks. | That setting misses the other two arms badly. The curve has no specific information about Fcγ receptors or C1q. |
| M3 • transient drainage load | A retained load of mobilized amyloid fits 259 and gives the lowest held-arm deviance, narrowly ahead of M2. | The tested grid misses most of the schedule contrast. A delayed signal alone cannot identify a drainage route. |
| M4 • exposure and ascertainment | Scheduled mass plus scan and stopping proxies gives 70.42. A freely fitted extra loss of late detections can force 259. | No direct evidence establishes that much late loss. The simple model transfers poorly to the four arms. |

[IN-SILICO SIMULATION] We left out each trial arm in turn. On the score for first events across intervals, M3 and M2 scored 30.14 and 30.54, where lower is better. M1 narrowly led on root mean squared error for cumulative risk. The M2 setting closest to the standard-versus-modified contrast predicted **3.6%** for the Cmax arm, far below the recorded **18.3%**. [Model comparison](results/model_summary.csv) · [Methods and sensitivities](METHODS.md)

[INFERRED BOUND] **The assumed exposure scale can reverse a conclusion.** In an overlapping [FDA cohort](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=317), there were 137 first cases through three infusions, 70 more through six and 29 later. Matching the first two counts with any fixed susceptibility distribution requires at least 69.15 late cases if every infusion carries equal challenge. Weighting by planned drug amount lowers that minimum to 11.26. Under that second assumption a fixed distribution can match all three blocks. Neither calculation knows actual drug delivery or MRI detection. [Derivation](BASELINE.md)

## Three clues beyond the timing curve

1. [IN-SILICO SIMULATION] **Genotype predicts first episodes across antibodies.** In five IgG1 datasets, the fitted odds ratio per ε4 copy was 2.55 (95% model interval 2.28–2.84). Predicting carrier risks from a held-out drug’s noncarrier rate gave mean absolute error of 5.28 percentage points versus 20.57 without a gradient. Endpoint plaque reduction alone transferred poorly. [Antibody data and fits](ANTIBODIES.md)
2. [OBSERVED HUMAN TRIAL] **The low-event comparators differ in several ways.** IgG4 [crenezumab](https://pmc.ncbi.nlm.nih.gov/articles/PMC9486635/) had 2/797 versus 1/785 with placebo. [AAB-003](https://pmc.ncbi.nlm.nih.gov/articles/PMC4772335/), the Fc-attenuated derivative of IgG1 bapineuzumab, had 2/69 versus 0/19. [Interim trontinemab](https://medically.roche.com/content/dam/pdmahub/restricted/neurology/ctad-2025/CTAD-2025-presentation-kulic-brainshuttle-tm-ad-new-interim-results.pdf#page=15) counts of 3/76 and 1/75 include blinded placebo. [Source ledger](ANTIBODIES.md)
3. [OBSERVED HUMAN TRIAL] **Recurrence is a selected outcome.** In [Supplement 2, eTables 3 and 13](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf), 287/444 first-case participants had concurrent ARIA-H on MRI. Among 315 who received further treatment after resolution, 99 had another ARIA-E episode. By zero, one and two ε4 copies, recurrence was 19/55, 52/178 and 28/82. In the same genotype order, first-case risks were 86/682, 239/1,057 and 117/282. The proportion returning also differed by symptoms during the first episode.

[INFERRED BOUND] **A conditional test for healing versus persistent susceptibility.** Even allowing selection of the least susceptible returners, the equal-opportunity model gives a lower expected recurrence of **38.17%** with a full comparable repeat challenge. With a minimum repeat challenge of only 3/19 of the original course, that floor falls to **30.96%**. The observed 31.43% cannot distinguish these scenarios because the effective repeat window is unknown. The result also depends on sampling and the unpublished overlap between early cases and recurrence-free returners. [Derivation and counterexamples](RECURRENCE.md)

![Lower recurrence limits under two exposure assumptions and resampling sensitivity](figures/05_repeat_bound.png)

## What would separate the mechanisms?

[OBSERVED HUMAN PATHOLOGY] [Human autopsy evidence](https://pubmed.ncbi.nlm.nih.gov/29421784/) links capillary amyloid to complement deposits. [An aducanumab series](https://pubmed.ncbi.nlm.nih.gov/41109234/) found complement activity in regions corresponding to ARIA in two treated participants with ARIA.

[INFERRED BOUND] Shared anatomy leaves the sequence of events unresolved. A direct construction makes all four mechanisms produce one identical 19-interval first-event curve. Even a full set of biomarkers can reverse the apparent leading mechanism when their cross-responses are unknown. No uniquely diagnostic panel follows from the aggregate data.

[IN-SILICO SIMULATION] **Most informative next study.** Pair baseline high-resolution susceptibility imaging with early central and systemic complement measurements, delayed free versus bound Aβ, common MRI follow-up and complete exposure records. Link those data to the first negative and positive scans, resolution and subsequent observation. The [infusion 1–4 measurement plan](PANEL.md) specifies sampling times, controls, assumptions for uniqueness, a test with bounded measurement error and results that would count against each hypothesis.

## Reproduce the analysis

From this directory run `./run.sh`. The script uses a local virtual environment if present, then the existing trajectories interpreter if available, then `python3`. Set `PYTHON` to choose another interpreter. [Reference versions](requirements.txt) were tested under Python 3.12. All analyses run offline. The optional [source verification](verify_sources.py) uses separately obtained public files as described in [Methods](METHODS.md).

[IN-SILICO SIMULATION] The full run rebuilt the [results](results/), passed **43 tests**, and produced five figures in PNG and vector PDF. Both formats were inspected. The models are population-level research tools. They provide no individual treatment or restart guidance.

| Figure | Vector PDF | PNG |
|---|---|---|
| 1 · Early counts and FDA timing | [PDF](figures/01_gap.pdf) | [PNG](figures/01_gap.png) |
| 2 · Leave one trial arm out | [PDF](figures/02_held_arms.pdf) | [PNG](figures/02_held_arms.png) |
| 3 · Genotype and recurrence | [PDF](figures/03_recurrence.pdf) | [PNG](figures/03_recurrence.png) |
| 4 · Schedule contrast and biomarker specificity | [PDF](figures/04_stress.pdf) | [PNG](figures/04_stress.png) |
| 5 · Repeat exposure and selection | [PDF](figures/05_repeat_bound.pdf) | [PNG](figures/05_repeat_bound.png) |

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

# Could a warning pulse have fallen between blood draws?

[INFERRED PHYSICAL BOUND] **A three-day signal could have been missed in every case.** If the signal lasted seven days right up to a positive MRI, the study must have sampled at least three cases during that window. Move the end of that same signal three days before the scan and the guaranteed overlap drops to zero. The timing of actual leakage remains unknown.

## What was measured before the scan?

[OBSERVED HUMAN TRIAL] This label includes observational human treatment cohorts here. [Schwartz et al., Tables 1–2 and Fig. 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC13627248/) compared 15 substantial ARIA cases (9 lecanemab and 6 donanemab) with 45 controls (27 and 18). ARIA refers to imaging abnormalities including edema or bleeding. Baseline plasma GFAP and two NfL assays showed no significant difference (p = .69, .77, .30). The closest preceding sample was 78 days earlier for one excluded case. For the other 14 it preceded detection by 11.2 ± 8.7 days, median 11.5. The investigators reported no significant change from baseline. One severe case had absolute NfL and GFAP increases of 13% and 18% before the event, within reported test variability.

[OBSERVED HUMAN TRIAL] [Supplemental Table 1](https://pmc-oa-opendata.s3.amazonaws.com/PMC13627248.1/DAD2-18-e70446-s001.docx) reports percent change in natural-log values, including GFAP −2.0 ± 3.6 versus +1.6 ± 6.4 in symptomatic and asymptomatic groups. [Frozen assay results](data/schwartz.csv) preserve this scale. The table headings count 8 and 7 patients, with uncertain subgroup denominators after the exclusion. The [UCSF abstract](https://pmc.ncbi.nlm.nih.gov/articles/PMC13867890/) appears to overlap and contributes no separate cases.

[INFERRED PHYSICAL BOUND] Percent changes in logged concentrations cannot be read as raw percentages. No independent pooled interval was derived from these subgroups. The 14 nearest visits constrain sampling opportunity only. Other draws, unknown signal amplitude, assay variation and actual biological onset are outside this bound.

## How much sampling was guaranteed?

[INFERRED PHYSICAL BOUND] Each cell gives the minimum and maximum possible counts among the 14 closest samples, with inclusive integer day boundaries.

| Days before detection | 0–1 | 0–3 | 0–7 | 0–10 | 0–14 | 0–21 | 0–30 |
|---|---:|---:|---:|---:|---:|---:|---:|
| [INFERRED PHYSICAL BOUND] Covered | 0–5 | 0–6 | 3–7 | 4–7 | 7–12 | 10–14 | 14 |

[INFERRED PHYSICAL BOUND] In [run.py](run.py) the 31 unknowns count samples by day. Their sum is 14 and their day-weighted total is 157, the sole integer yielding a mean rounded to 11.2. The sum of squared days is constrained so the sample SD rounds to 8.7. Enumerate the seventh and eighth sorted days as a and 23−a for a from 0 to 11. Count inequalities enforce both order statistics. Minimize and maximize the count inside each window by mixed-integer linear programming across all feasible pairs. [Extremizing examples](results/pulse.csv) are synthetic integer schedules, never patient records. The [timing sensitivity](results/lag.csv) includes a deliberately impossible 31-day lag. These bounds depend on integer dates, the reported rounding and the sample-SD convention.

## Scheduled visits and baseline risk

[OBSERVED HUMAN TRIAL] [49 scheduled measurements](results/scheduled.csv) keep each assay's units. The [lecanemab and donanemab sources](../pauses/README.md) give active minus placebo changes. Donanemab week 12 GFAP changed by −0.04 log10 units (95% interval −0.07 to −0.01), with NfL and Aβ42/40 contrasts rounding to zero. Lecanemab month 6 GFAP changed by about −56 pg/mL. Neither comparison is aligned to individual scans.

[OBSERVED HUMAN TRIAL] [Klein et al., interim conference slides 20, 22 and 23](https://medically.gene.com/content/dam/pdmahub/restricted/neurology/aaic-2025/AAIC-2025-presentation-klein-interim-biomarker-results-for-trontinemab.pdf) show a trontinemab cohort with median GFAP approximately +19% on day 22, −18% on day 78 and −27% on day 183. Terminal NfL, Aβ42/40 and Aβ42 changes were +4%, +14% and +22%. Values are within the higher active arm. [Pixel positions](data/tron.csv) use the rightmost four boxes, scaling the zero-to-upper tick distance on the 845-pixel wide renders and preferring printed terminal percentages.

[OBSERVED HUMAN TRIAL] The randomized open-label [TRAILBLAZER-ALZ 4, Fig. 4 and Section 3.3](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089073/) directly compared the antibodies. At weeks 24, 52 and 76 the log10 GFAP contrasts for donanemab minus aducanumab were −0.073, −0.051 and −0.032. NfL differences were −0.025, −0.018 and −0.020, all intervals crossing zero. [Arm counts and confidence intervals](data/tb4.csv) refer to scheduled collections. These comparisons lack a placebo group.

[OBSERVED HUMAN TRIAL] In [aducanumab EMERGE and ENGAGE](https://jamanetwork.com/journals/jamaneurology/fullarticle/2786606) 362 of 1,029 participants in the higher arm developed edema, including 263 within the first eight administrations. This MRI analysis supplies no corresponding pre-event plasma series. The reviewed sources yielded no usable event-aligned Aβ series across the four antibodies.

[OBSERVED HUMAN TRIAL] [Italian cohort, Fig. 2 and Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC13650514/) reported edema in 0/6, 0/12 and 4/13 courses by increasing relative occipital amyloid burden. Median baseline GFAP was 120.5 versus 90.8 pg/mL in elevated versus pooled other groups. The continuous association with edema weakened with adjustment (p = .152). One person contributed two courses.

[INFERRED PHYSICAL BOUND] [Exact conditional tests](results/occipital.csv) reproduce p = .0548 across three groups, .0227 after collapsing the first two, .0139 after also excluding both courses from that patient. A different grouping changes the question. Baseline stratification cannot date a trigger. The decisive missing data are repeated blood measurements linked to the last negative and first positive MRI, interval-matched unaffected controls and independent measures of barrier leakage.

## Could the test have missed a real change?

[IN-SILICO SIMULATION] In an idealized paired-change test, suppose k of the 14 samples overlap the pulse, responses are independent normal changes of known common noise SD, and the signal adds one such SD only to those k. A two-sided 5% test of the mean has a normal test statistic centered at k/√14 with variance one. [Detection power](results/power.csv) for the week through MRI ranges from 12.6% to 46.5%, versus 96.3% if all samples overlap. With no signal, rejection is 5% for every schedule. These values illustrate timing dilution and depend on the assumed test, noise and pulse. The study's actual sensitivity remains unknown.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

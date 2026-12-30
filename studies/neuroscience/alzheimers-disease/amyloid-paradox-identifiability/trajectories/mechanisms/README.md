# Why did lecanemab’s clinical benefit appear so early?

**Dual-pathway follow-up** · [Simulate free and antibody-bound amyloid, synaptic dysfunction and tau](../dual/lab.html) · [Read the evidence and limitations](../dual/README.md). Two models reproduce similar clinical curves but diverge when the simulation removes specific pathways.

[Open the offline lab](compare.html) · [Trial estimates](visits.csv) · [26 scenario scores](results/scores.csv) · [Methods and reproducibility](METHODS.md) · [Original timing analysis](../README.md)

**The most economical explanation is an early reduction in the rate of clinical worsening that leaves a lasting head start.** The clinical gap grew roughly in proportion to time during the randomized trial. Later, when both groups received lecanemab, the gap stayed roughly level. A slowly fading response and several combinations of mechanisms also reproduce these features. A simple chain from plaque removal to less accumulated tau to less accumulated disability takes too long to open the gap. A rapidly reversible symptom effect alone closes it too quickly after the other group starts.

That explains the **timing**. The biological cause remains unresolved. The data are trial averages, and only the first 18 months had a randomized placebo comparison. The following in silico experiments are exploratory and require independent clinical evaluation. They cannot establish an individual’s benefit or guide a treatment change.

## 1. What needs explaining

CDR-SB measures cognition and daily function. Higher scores mean greater impairment. Both groups worsened on average. A positive gap means less worsening with lecanemab. The [FDA clinical review, Table 6, pp. 144–145](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144) gives the adjusted estimates below. Use the reported contrast because the two arm means were separately rounded.

| Month (week) | Placebo | Lecanemab | Gap and marginal 95% CI | Pure cascade ceiling | Constant rate reduction |
|---|---:|---:|---:|---:|---:|
| 3 (13) | 0.364 | 0.296 | 0.067 [−0.035, 0.170] | 0.012 | 0.074 |
| 6 (27) | 0.626 | 0.454 | 0.172 [0.049, 0.294] | 0.053 | 0.154 |
| 9 (39) | 0.824 | 0.595 | 0.228 [0.084, 0.372] | 0.110 | 0.223 |
| 12 (53) | 1.169 | 0.802 | 0.366 [0.199, 0.533] | 0.203 | 0.303 |
| 15 (65) | 1.408 | 1.018 | 0.390 [0.193, 0.586] | 0.305 | 0.371 |
| 18 (79) | 1.663 | 1.213 | 0.451 [0.233, 0.669] | 0.451 | 0.451 |

The last two columns force the final gap to equal 0.451. At week 53, **81% of the final gap had appeared**, versus a maximum of **45%** in the original model and **67%** for a constant rate reduction. The first visit is imprecise and its interval includes zero. The apparent acceleration between months 9 and 12 and slowdown between months 12 and 15 could be sampling variation.

### Why the original model misses

In [AM1](../../README.md), lowering effective amyloid reduces the rate of *new* tau accumulation. Existing tau still drives both groups’ decline. Even immediate complete removal initially leaves the groups with equal tau and equal clinical slopes. First the tau gap must grow. Then each interval of lower tau adds to the clinical gap. With no autonomous amplification, these two successive accumulations yield a quadratic clinical gap. Gradual plaque removal delays it further. Positive tau amplification weights later outcomes more.

For the original assumptions the [timing argument](../README.md#why-there-is-a-bound) gives B(s) ≤ (s/t)² B(t). This holds for mixtures of different prior durations, reserves represented by constant slopes and nonnegative amplification rates, provided weights stay fixed and the readout stays linear. Thus a model can give almost exactly 27% slowing at month 18 and still miss the path to that endpoint. Common additive co-pathology cancels from the absolute gap. Interactions, changing weights or a nonlinear score can alter it.

The month-12 excess is 0.163 points. As a thought experiment, suppose the means are exact and B consists of a pure cascade plus a second nonnegative, nondecreasing component S. Even if S had fully developed by month 12, S(18) must be at least 0.163 / (1 − 0.450) ≈ 0.296 points. **This conditional arithmetic is not an estimate of a biological fraction.** Sampling error, a transient overshoot or changing composition can invalidate that interpretation. The true statistical evidence is less clear.

## 2. Which mechanisms survive more than one test?

Each row below refits the endpoint amplitude as well as adjustable shape parameters. Errors are root mean squared errors in CDR-SB points. For the randomized test, omit a complete visit and refit on the other five, repeating six times. For the extension, freeze that model’s full randomized fit and predict delayed minus early start under the same response per treatment duration. The [36-month study](https://pmc.ncbi.nlm.nih.gov/articles/PMC12682705/) and [Figure 3 of the AAN poster](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/AAN-2025/van-Dyck-et-al_Clarity-AD-36M-OLE---AAN-Poster---02APRIL25.pdf?hash=460cecf5-bdf4-4058-9905-d1a6d574e379) show gaps of approximately **0.35, 0.39 and 0.38** at months 24, 30 and 36. The poster’s 0.95 is a comparison with an external ADNI cohort.

| Candidate | Held-out gap error | Projected gap at month 36 | Interpretation |
|---|---:|---:|---|
| Nonlinear function of current plaque gap | 0.023 | 0.00 | Closest randomized fit. Predicts catch-up with equal plaque responses. |
| Two-stage reversible response | 0.025 | 0.09 | Separation decays too quickly after the switch. |
| Slowly reversible relief **or** fading prevention of injury | 0.025 | 0.33 | Exactly the same during exposure. Different after withdrawal. |
| Constant rate reduction | 0.030 | 0.48 | One-parameter benchmark. Captures persistence, slightly high. |
| Reversible relief plus a slower plaque cascade | 0.031 | 0.37 | Fits both periods. Unstable when fitted only through month 12. |
| Plaque-linked state plus rate reduction | 0.031 | 0.42 | A small reversible component can permit partial catch-up. |
| Rapid suppression, transient tau input or fast turnover | 0.032 | 0.49 | Three distinct explanations with the same mathematical response. |
| Selective absence in the treated group | 0.041 | — | Possible under strong missing-outcome assumptions. |
| Linear response to current plaque gap | 0.065 | 0.00 | Too much separation early, then catch-up. |
| Plaque gap changes injury rate | 0.087 | 0.79 | Too slow initially and too much later. |
| Fast reversible relief, half-time ≤3 months | 0.099 | 0.01 | Has essentially plateaued by the time the observed gap grows. |
| Earliest pure cascade | 0.128 | 1.66 | Too little early, too much later. |
| ARIA-E-linked rating offset alone | 0.131 | — | Predicted bias arrives too early. |
| Observed plaque gap → tau → accumulated decline | 0.185 | 2.57 | The measured gradual plaque response compounds the delay. |
| No differential effect | 0.310 | — | Misses the direction and magnitude of the randomized difference. |

The extension is a **conditional check**. Its participants opted in and remained under observation. Both groups were offered treatment, there was no continuing randomized placebo arm, and disease stage may alter response. The simulation assumes a flat plaque gap after 18 months of exposure and the same trajectory after starting late. The nonlinear plaque model could preserve a 0.38-point gap at month 36 if the delayed group achieved only about 14% of the early group's modeled clinical response. Even assuming a 20% weaker response leaves just 0.088 points. These are sensitivity scenarios, not measurements of late starters. [See the calculations](results/portability.json).

**What the absolute scores add.** A constant rate reduction combined with simple linear extrapolation of the original placebo course misses the extension’s two arm means by 0.41 points RMS. Quadratic extrapolation misses by 0.78. Thus getting the gap right does not establish a model of overall decline. Allowing a common change in slope at the open-label switch and a shared initial transient describes both groups through month 36 with 0.039-point error. It projects 5.50 points of early-start worsening at month 60. Smooth acceleration fits nearly as well through month 36 but projects 6.69. The [five-year sponsor figure](https://media-us.eisai.com/2026-11-16-New-Five-Year-Lecanemab-Data-from-Clarity-AD-Study-Long-Term-Extension-Presented-at-CTAD-2026) shows about 5.39 among 351 observed early starters at month 60. This later data cut has no corresponding continuing placebo series. Neither a change in biology nor a loss of efficacy can be inferred from that slope change alone.

## 3. What might be acting early?

**A rapidly changing driver of injury is plausible.** Reducing ongoing synaptic dysfunction, for instance through a change in biologically active soluble aggregates, could affect decline before a large difference in accumulated tau is visible. An early change in the *rate* of injury leaves a durable gap even if the subsequent slopes match. A quickly equilibrating downstream state, an early pulse of reduced input to tau, or rapid saturation of a plaque-linked pathway can produce nearly the same timing. The group curve cannot identify the molecule.

There are three useful checks on this story.

1. **Plaque reduction and individual outcomes.** In 246 treated participants, the correlation between week-13 plaque change and week-79 CDR-SB change was weak after adjustment for baseline PET and CDR-SB (partial Pearson r = 0.069, p = 0.2801). This weakens a simple linear prediction from plaque reduction alone. Restricted range, measurement error, thresholds and confounding remain possible. A within-arm association cannot measure an individual causal benefit. [FDA review, pp. 392–393](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=392).
2. **Free versus bound aggregates.** A [human CSF study](https://pubmed.ncbi.nlm.nih.gov/39761671/) linked antibody-captured protofibrils to total tau and neurogranin. A [CLARITY AD conference analysis](https://www.neurology.org/doi/10.1212/WNL.0000000000216847) reported higher **total** CSF protofibrils including antibody-bound material on treatment and no significant treated-arm change associations with tau or neurodegenerative markers. A model that assumes the measured total simply falls would be poorly motivated. Free or biologically active material would need a separate measurement.
3. **Whether the difference persists off treatment.** In a [phase 2 follow-up](https://pubmed.ncbi.nlm.nih.gov/36544184/), returning groups progressed at similar rates and retained their prior separation during an off-treatment period averaging 24 months. This weighs against a short-lived functional effect explaining everything. The selected returners, different trial and nonrandomized gap limit that inference. In the lab, two exactly equal on-treatment curves diverge after hypothetical withdrawal at month 18. At a 36-month half-time one retains 0.462 points and the other 0.326 by month 36.

### A second experiment with eight biomarkers

Using [Japan’s PMDA review, Tables 52–56](https://www.pmda.go.jp/files/000267068.pdf#page=73), we tested whether clinical differences follow the current biomarker contrast or its cumulative integral. Both are rescaled to the same clinical endpoint. The table shows simulated month-12 CDR-SB gaps under linear interpolation, compared with the observed **0.366**.

| Marker | First sampled month used | Current level | Cumulative integral |
|---|---:|---:|---:|
| Amyloid PET | 3 | 0.397 | 0.243 |
| Plasma p-tau181 | 6 | 0.432 | 0.235 |
| CSF p-tau181 | 12 | 0.351 | 0.213 |
| CSF total tau | 12 | 0.399 | 0.221 |
| CSF neurogranin | 12 | 0.318 | 0.206 |
| Temporal tau PET | 13 | 0.477 | 0.226 |
| Medial temporal tau PET | 13 | 0.407 | 0.219 |
| Meta-temporal tau PET | 13 | 0.449 | 0.223 |

All eight integrals were late. Even reaching the first sampled value in one tenth of the time and holding it until sampling raised the largest prediction only to 0.302. The first tau PET observations were **after** the clinical discrepancy. The current-level results depend on a chosen clinical scale, noisy marker endpoints and interpolation. The substudies involve different participants. This is a timing comparison, with no evidence of a particular marker mediating the effect. [Inputs](markers.csv) · [All scenarios](results/markers.json).

The [secondary clinical figures, slides CO-22 and CO-23](https://www.fda.gov/media/169338/download#page=22) also show substantial early differences. At month 12 the estimated ADAS-Cog14 gap is about 1.36 of an eventual 1.44 and the ADCS MCI-ADL gap about 1.55 of 2.02. The cognitive gap then appears to peak at month 15. The measures do not share an exact trajectory. They overlap in participants, so these comparisons provide no independent replication.

## 4. How much could be noise or bias?

**Covariance changes the answer.** The marginal intervals do not give the correlations between the six adjusted differences. Simulating 100,000 six-visit estimates under each of seven correlation assumptions gave one-sided tail areas of **0.004–0.136** for exceeding the quadratic ceiling anywhere before month 18. For the weaker linear ceiling the range was **0.280–0.693**. These are conditional scenarios, not a single trial p-value. They account for choosing among five early visits only. The timing question and model library were developed after inspecting the trial. A second FDA analysis population also favors earlier separation, but overlaps the main sample. [Simulation results](results/uncertainty.json).

Even when one of two fixed candidate curves was specified as the truth in simulations, the wrong curve won about 38–45% of comparisons between a constant rate change and a slow 36-month exponential. Small differences in error across the leading candidates are weak grounds for a mechanistic ranking.

**Scoring and missing outcomes.** A shared, strongly compressive score mapping improves the original cascade’s held-out gap error to 0.055, but requires a short assumed prior accumulation period and projects a 1.07-point gap at month 36. With at least two prior years the error is 0.114. A systematic rating shift confined to excess ARIA-E cases would require about 4.14 points per excess case to account for the endpoint alone. A partial rating bias can improve some fits. Equal penalties among missing participants in both arms fit poorly. Selective absence only among treated participants could mimic the shape if their unobserved worsening exceeded the model’s assumed outcomes by about 3.34 points at month 12 and 2.67 at month 18. These are simplifying tipping-point calculations. The [independent rater and censoring analyses](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=146) argue against an exclusively ARIA-driven explanation. Selection after randomization remains a limitation.

## 5. The most useful next experiments

| Discriminating question | Measurement or analysis | Which observation would change the interpretation? |
|---|---|---|
| Does the early excess survive sampling uncertainty? | Obtain the adjusted contrast covariance or a repeated-measures bootstrap. Freeze a timing contrast before testing in another randomized cohort. | A precise positive simultaneous lower bound challenges the pure cascade. An interval spanning zero keeps it viable. |
| Is the earlier gap retained or reversible? | Analyze existing interruption and restart records, reason for interruption, exposure, blinded scores and subsequent biomarker rebound. | Reproducible loss and recovery of the gap supports a reversible component. Parallel deterioration with preserved separation favors earlier injury avoided. |
| Is soluble toxicity upstream of plaque or tau response? | Link repeated measures of unbound and bound aggregates, synaptic injury, plasma p-tau, plaque and regional tau PET to the same participants’ scores. Prioritize samples before month 6. | A reproducible early marker response that precedes subsequent score changes after accounting for baseline stage would prioritize a pathway. Mediation still needs causal assumptions. |
| Can ascertainment explain the excess? | Compare objective tests, informant ratings and treatment guesses. Include post-discontinuation observations and vary the missing-outcome model. | A signal confined to potentially unblinded raters or one missingness assumption would weaken the biological interpretation. |

The highest-value immediate request is the **6 × 6 covariance matrix** in the [access protocol](../PROTOCOL.md). The most informative biological evidence would be linked early samples and subsequent blinded outcomes. Neither can be reconstructed from averages.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

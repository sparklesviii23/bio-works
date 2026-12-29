# Which measurements could distinguish recovery from prevention?

[Main findings](README.md) · [Methods](METHODS.md) · [Selected visits](results/panel.csv) · [Weekly trajectories and alternatives](results/withdrawal.csv) · [Unscaled states](results/states.csv)

[INFERRED BOUND] **First establish that the biological exposure returned.** An antibody can disappear while a reduction in the source of toxic material persists. Without a verified change in free or functionally active amyloid, a stable clinical advantage cannot exclude recovery. No published series here measures the complete panel in the same participants before and after a randomized interruption.

## A conditional prediction that can fail

[INFERRED BOUND] Consider bridge 2, where active contacts can only be lost. Let P and T be the active fractions in the reference and formerly treated groups, with loss hazards hₚ and hₜ. The clinical gap G is a fixed positive multiple of T − P. Then

```text
d ln(T/P) / dt = hₚ − hₜ
G(t) / G(stop) = [P(t) / P(stop)] × [(T/P)(t) − 1] / [(T/P)(stop) − 1]
```

[INFERRED BOUND] If the formerly treated group has no greater cumulative exit hazard than the reference group over the interval, T/P cannot finish below its starting value. **The clinical gap must retain at least as large a fraction as the active stock in the reference group.** This bound assumes common fixed linear scaling, no differential symptomatic effects or new connections, comparable follow-up and a positive initial gap. The hazard concerns leaving active function, which may precede visible structural loss.

[INFERRED BOUND] With the reference loss rate and a 0.451-point starting gap, the day-90 lower limit is **0.4475 points (99.22%)**. An interval clearly below this floor would challenge this specific irreversible model. A larger credible underlying loss rate lowers the floor. Propagate uncertainty in the starting gap, survival and paired endpoint covariance. The test statistic is G₉₀ − sG₀ with s = P₉₀/P₀, evaluated jointly. A ratio of noisy point estimates is inadequate. [Bounds by day](results/loss_bound.csv)

[INFERRED BOUND] **Counterexample.** Allow faster post-stop loss in bridge 2. At day 90 an additional cumulative log hazard of **0.00381** relative to the reference, equivalent to 0.01545/year over this interval, exactly mimics the clinical retention of the fast recovery example below. For starting log advantage H, survival s and target retention q the required excess is H − ln[1 + (exp(H) − 1)q/s]. This construction identifies a structural alternative to any apparent rebound. It is not an observed risk.

## Exact curves under stated assumptions

[IN-SILICO SIMULATION] The reference uses 60% maximal relief with a 1.5-month half-rise and no residual protection after complete washout. At week 79 relief starts halving every 0.5 month. These are assumptions about **harmful exposure**, independent of serum half-life. The clinical and CSF scales are anchored separately to final observed contrasts, exactly 0.451 CDR-SB and 1.442 ADAS-Cog14 at week 79 and 89.660 pg/mL neurogranin at week 77. These are normalized comparisons of shape. [All-visit fits](results/fitted.csv) estimate different scales.

[IN-SILICO SIMULATION] Each cell gives **bridge 1 / bridge 2**. Reference bridge 3 matches bridge 1 on all four columns. Clinical contrasts compare formerly treated with never treated, oriented so positive means less worsening. The structural proxy is the added percentage of the initial stock still present. The last column compares continuing treatment to stopping it, a different estimand.

| Visit | CDR-SB gap | ADAS-Cog14 gap | Structural proxy, pp | CDR-SB advantage of continuation |
|---|---:|---:|---:|---:|
| Baseline | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| Month 3 | 0.124 / 0.040 | 0.397 / 0.127 | 0.137 / 0.129 | 0 / 0 |
| Month 6 | 0.207 / 0.120 | 0.660 / 0.385 | 0.413 / 0.404 | 0 / 0 |
| Month 18, stop | 0.451 / 0.451 | 1.442 / 1.442 | 1.549 / 1.539 | 0 / 0 |
| +7 days | 0.421 / 0.456 | 1.347 / 1.459 | 1.567 / 1.559 | 0.034 / 0.001 |
| +30 days | 0.369 / 0.465 | 1.179 / 1.487 | 1.597 / 1.594 | 0.101 / 0.013 |
| +90 days | 0.341 / 0.467 | 1.090 / 1.495 | 1.605 / 1.605 | 0.167 / 0.063 |
| +183 days | 0.336 / 0.464 | 1.075 / 1.483 | 1.593 / 1.593 | 0.230 / 0.148 |
| +365 days | 0.331 / 0.456 | 1.058 / 1.459 | 1.567 / 1.567 | 0.348 / 0.312 |
| +730 days | 0.320 / 0.441 | 1.022 / 1.410 | 1.514 / 1.514 | 0.572 / 0.626 |

[IN-SILICO SIMULATION] Protection declines gradually. Bridge 2 keeps accumulating a small benefit initially. In bridge 1 the loss of recovered function dominates that residual protection. If relief halves every three or twelve months, the day-90 bridge 1 gaps become 0.431 and 0.484. If half of the relief persists indefinitely and the remainder halves every half-month, the gap is 0.425.

[IN-SILICO SIMULATION] **The single examples overstate separation.** Across fits passing the pointwise screen with the rate marker, day-90 retention after half-month washout spans 12.0–103.9% in bridge 1 and 103.1–105.9% in bridge 2. The intervals overlap even at fixed washout. The sensitivity grid is discrete. These are scenario ranges, without probabilities. [Ranges](results/ranges.csv) · [Individual scenarios](results/persistence.csv)

## Paired marker predictions

[IN-SILICO SIMULATION] The table gives reference bridge 1. The [machine-readable panel](results/panel.csv) includes bridges 2 and 3. The two neurogranin columns test competing observation models with the same late anchor. Positive values mean less increase in the treated group. All columns except neurogranin are dimensionless model indices here. The last two columns represent idealized **synapse-specific components**. They have no calibrated conversion to concentrations.

| Visit | Neurogranin, current injury (pg/mL) | Neurogranin, accumulated loss (pg/mL) | YWHAG:NPTX2, stock proxy | C1q tagging proxy | sTREM2 response proxy |
|---|---:|---:|---:|---:|---:|
| Baseline | 0 | 0 | 0 | 0 | 0 |
| Month 3 | 71.3 | 8.1 | 0.030 | 0.449 | 0.300 |
| Month 6 | 88.8 | 24.6 | 0.091 | 0.566 | 0.514 |
| Month 12 | 91.6 | 58.5 | 0.217 | 0.598 | 0.590 |
| Month 18, fluid visit | 89.7 | 89.7 | 0.333 | 0.600 | 0.594 |
| Month 18, stop | 89.5 | 92.2 | 0.343 | 0.600 | 0.594 |
| +7 days | 64.2 | 93.3 | 0.347 | 0.436 | 0.581 |
| +30 days | 19.8 | 95.1 | 0.353 | 0.153 | 0.443 |
| +90 days | −2.6 | 95.6 | 0.355 | 0.010 | 0.128 |
| +183 days | −4.1 | 94.9 | 0.352 | <0.001 | 0.001 |

[IN-SILICO SIMULATION] A negative rate contrast after washout can arise because more contacts remain available to be lost. The former treatment arm can have a higher absolute number of losses at the same per-contact hazard. No transient increase in toxic drive is required. In bridge 2, week-13 rate and cumulative neurogranin predictions are 70.2 and 7.8 pg/mL. At day 90 they are −2.3 and 96.2. **The marker distinguishes these readout assumptions much better than it distinguishes the bridges.**

[IN-SILICO SIMULATION] **Why measure neurogranin at month 3?** Keeping the original all-visit fitted scales across the screened grid yields **21.1–75.2 pg/mL** for current injury versus **3.6–15.1 pg/mL** for cumulative loss at that visit. The narrowest separation is about 6 pg/mL. At month 6 the ranges are 40.3–74.1 and 15.2–32.0. These disjoint ranges apply only to the two pure marker models, the reference queue length and this grid. Mixed signals, assay error, marker clearance or other lags can fill the gap. This comparison tests the interpretation of neurogranin before using it as evidence for recovery. [Fitted ranges](results/ranges.csv)

[IN-SILICO SIMULATION] The YWHAG:NPTX2 stock index divides the structural gap by untreated structural loss at week 79. An alternative rate index divides the instantaneous total loss difference by untreated loss rate. At day 90 the two give **+0.355 and −0.011**. The C1q index tracks relative suppression of the susceptible input. The sTREM2 index smooths the fractional change in susceptible removal with a hypothetical 30-day half-time. Bridge 3 has zero direct glial contribution. If glia instead respond to intrinsic damage, its reactive indices can exactly match bridge 1. [Formulas in code](withdrawal.py)

[OBSERVED HUMAN TISSUE] [Oh et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12092275/) reported an adjusted progression hazard ratio of 2.24 per SD higher baseline CSF ratio among amyloid- and tau-positive participants with MCI through mild dementia. [Separate natural history data](https://pmc.ncbi.nlm.nih.gov/articles/PMC6110083/) show falling synaptic protein levels alongside worsening cognition. Neither study calibrated a treatment-response scale. [Living cohort comparisons](LIVING.md)

[OBSERVED HUMAN TRIAL] A [different randomized antibody study](https://pmc.ncbi.nlm.nih.gov/articles/PMC11059071/) in dominantly inherited disease found lower CSF neurogranin and higher CSF sTREM2 with gantenerumab. Whole-fluid glial signals include responses beyond synaptic removal.

## Evidence after interruption

[OBSERVED HUMAN TRIAL] The [phase 2 gap](LIVING.md) provides a 90-day comparison among selected returnees with early disease. Approximate CDR-SB gaps were 0.86 before and 0.83 after this interval. At extension entry the gap was 0.66. Timing varied from 9 to 59 months in the extension cohort. The trial had no randomized continuation arm in this gap.

[IN-SILICO SIMULATION] Transferring only the reference retention fraction onto that study’s own starting contrast predicts 0.65 for bridge 1 or 3 and 0.89 for bridge 2 at day 90. At an assumed correlation of 0.5 between estimated contrasts, discrepancies are 0.51 and −0.16 working SEs. The grid optimum for bridge 1 with the injury-rate marker gives 0.22 after fast washout and 0.80 after slow twelve-month washout. These checks include uncertainty in the initial contrast. [CDR-SB and ADAS-Cog14 transport checks](results/gap_check.csv)

[INFERRED BOUND] The small observed change weighs against immediate, complete disappearance in those who returned. Selection at return, unmeasured exposure, clinical noise and different cohorts prevent turning it into a mechanistic estimate. The 730-day calculation is a sensitivity illustration at the approximate mean of the variable gap.

## What to measure together

[INFERRED BOUND] This is a research design for approved studies or existing samples. The following comparisons require the same participants, baseline measurements and blinded assessments.

| Window | Measurements and decision |
|---|---|
| Baseline, months 3, 6 and 18 | Pair CSF neurogranin, YWHAG and NPTX2 separately and as a prespecified ratio, SNAP-25, total C1q, activated complement fragments and sTREM2 with regional SV2A PET. Add repeatable evoked-network function and cognition. Record both plasma and CSF analytes with separate calibrations. |
| During exposure and around any independently planned interruption | Quantify free, bound and total amyloid species and drug, test assay interference and measure residual amyloid-dependent functional activity. Record plaque PET, tau burden, p-tau, GFAP, imaging abnormalities, symptomatic medication and dropout. A clock based solely on last exposure is insufficient. |
| +7, +14, +30, +60, +90 and +183 days, then +1 and +2 years | Prioritize early functional and exposure readings. Pair the CSF panel and structural scans at feasible key visits such as +30, +90 and +183 days. Retain later visits to test slope convergence and delayed loss. Separate former-treatment versus never-treated and continuation versus interruption contrasts. |
| Mechanism-specific comparison | Track activity, synapse-associated C1q/C3, glial entry and structural fate of the **same contact** in a matched experimental system. Test selective interruption of glial removal at equal toxic exposure and equal initial silencing. Record recovery and persistent function as well as puncta. |

[INFERRED BOUND] For a comparative study, random assignment to continuation or interruption where independently justified would reduce selection bias. A persistent untreated reference or a defensible estimate of its active trajectory is needed for the survival bound. Prespecify handling of withdrawal and missing data, estimate joint covariance, and verify comparable exposure return and marker reliability. A nonsignificant structural change alone cannot establish structural preservation.

[INFERRED BOUND] With independently calibrated functional and structural scales, define the residual loss of the activity advantage between stop and follow-up as **D = ΔA(stop) − ΔA(t) − (1 − r₀)[ΔN(stop) − ΔN(t)]**, with Δ denoting treated minus reference and r₀ the untreated stalled fraction. D isolates the change in conditional stalled composition in this model. A finite queue of irreversibly stalled contacts can also change composition. Check its maximum plausible contribution before attributing D to recovery. Raw CDR-SB and PET values cannot simply be subtracted.

[IN-SILICO SIMULATION] At day 90 with rapid return of exposure, D is **0.572 percentage points in bridge 1 and 0.009 in bridge 2**. Changing the mean duration of a terminal stall in bridge 2 from 3 days to 30 or 180 days raises D to 0.083 or 0.163 pp even though no contact recovers. With a hypothetical residual SE of 0.25 pp the first normal interval excludes zero. With SE 0.50 it includes zero. A twelve-month half-life reduces D for bridge 1 to 0.094 pp. [Precision and calibration stress test](results/discriminator.csv)

[INFERRED BOUND] A reproducible functional reversal above the irreversible bound, adequate structural equivalence and confirmed return of harmful exposure would favor a reversible component. Persistent function proportional to conserved structure after exposure returns would favor prevention. Distinguishing glial killing from cleanup additionally requires a selective causal test. The requested fluid panel alone cannot deliver that distinction.

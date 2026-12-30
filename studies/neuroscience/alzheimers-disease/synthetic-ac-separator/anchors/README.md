# Coarse chart alignment

Three different mechanisms give the same scores at every reference visit in this exercise. We deliberately set them up that way. Changing the input while keeping the fitted background fixed reveals which predictions can diverge.

**Takeaway.** The shared coarse chart contains no mechanism labels to learn. The informative quantity is each response to a new perturbation.

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

## What the public numbers represent

[Clarity AD, Study 301](https://www.nejm.org/doi/full/10.1056/NEJMoa2212948) was a Phase 3 randomized comparison of lecanemab and placebo. The [FDA clinical review](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=139) describes the two overlapping analyses. FAS+ included 875 placebo and 859 treated participants. FDA FAS omitted 68 people from sites affected by pandemic closures, leaving 833 per arm. The sensitivity analysis reuses participants from FAS+. It supplies no independent replication.

[public.csv](public.csv) transcribes adjusted changes from baseline, visit counts, and the reported treated-minus-placebo contrasts with their intervals. Calendar months are nominal. Study week 1 is the dosing origin, so weeks 13, 27, 39, 53, 65 and 79 correspond to 12, 26, 38, 52, 64 and 78 elapsed weeks. The [schedule appears in the review](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=131). These are scheduled visits, with no individual dates inferred.

| Source and endpoint | Measurements used | Direction of positive benefit |
|---|---|---|
| [Table 6, pp.144–145, CDR-SB](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144) | Months 3, 6, 9, 12, 15, 18 | Placebo minus treated |
| [Table 8, p.149, ADAS-Cog 14](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=149) | Month 18 | Placebo minus treated |
| [Table 9, p.152, ADCOMS](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=152) | Month 18 | Placebo minus treated |
| [Table 10, p.153, ADCS ADL-MCI](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=153) | Month 18 | Treated minus placebo |

[matched.csv](matched.csv) contains **18 contrasts**, including 12 on visits falling on a six-month grid. Of the 12 on that grid, six are repeated CDR-SB contrasts and six are terminal secondary-endpoint contrasts. Units vary by endpoint. No interpolation is counted as a published measurement.

[arms.csv](arms.csv) separately gives **12 six-month CDR-SB arm means**. These are two analyses × two arms × three visits at months 6, 12 and 18. They describe the same comparisons as the relevant contrast rows. Never add them to the contrast count as new observations.

| Analysis and arm | Month 6 | Month 12 | Month 18 |
|---|---:|---:|---:|
| FAS+ placebo | .626 | 1.169 | 1.663 |
| FAS+ lecanemab | .454 | .802 | 1.213 |
| FDA FAS placebo | .617 | 1.160 | 1.603 |
| FDA FAS lecanemab | .448 | .796 | 1.208 |

Printed contrasts can differ from subtracting independently rounded arm means. For instance, 1.663 − 1.213 = .450, while the FAS+ month-18 contrast is .451. The construction preserves each printed target in its own comparison. The field `printed_gap_correction` records the resulting difference, at most .001 in magnitude. The synthetic **raw** arm means subtract to .450 in this example. There is no claim a single unadjusted subtraction equals both numbers.

## The exact tie and the intervention

Let m(t) interpolate a given analysis and endpoint's oriented public contrasts linearly from zero, t measured in days. For each endpoint choose the FAS+ month-18 contrast divided by 546 days as a positive gain g. The CDR-SB gain is .451/546 points per day in both analyses. This is a scale choice. Keep the same background b(t) = m(t) − g t across mechanisms and input schedules. Each model produces the cumulative benefit

    Y(t) = b(t) + g ∫₀ᵗ x(s) ds = m(t) + g ∫₀ᵗ [x(s)−1] ds.

The reference is normalized steady biological input u = 1 with initial state x = 1. It is an alignment experiment and does not reconstruct treatment initiation or measured serum levels. Model A follows x′ = k(u−x). Model B follows x′ = k max(0,u−x), so it is already latched at 1 on the reference path and remains there for any input in [0,1]. Model C is instantaneous, x = f(u) with f(0) = 0 and f(1) = 1. All three integrals equal t under the reference. Their common clinical changes are positive and follow m(t). No drug-change deviations enter this calibration. The builder checks equality using exact rational arithmetic at all printed points and each intervening integer day.

A single constant-gain law with no background could not reproduce even FAS+ CDR-SB. It would require twice the month-6 contrast to equal month 12, but 2 × .172 = .344 versus .366. The analysis-dependent background absorbs the mismatch. It is not a fitted causal explanation. The exact tie is forced rather than an independent validation of three mechanisms. The synthetic alignment arrays stay separate from the laboratory's unforced patient generator and accuracy estimates.

[probe.csv](probe.csv) freezes that same FAS+ CDR-SB interpolation and adds a mathematical step from input 1 to 0 on days [182,210), then back to 1. Let d be elapsed time in the zero-input interval, capped at 28 days, s elapsed time after restart, k = log(2)/h and φ(d) = (1−exp(−kd))/k. The accumulated departures from m are −g[d−φ(d)exp(−ks)] for A, zero for B and −gd for C. At day 210 with h = 14 days, the predicted benefits are .18005, .19067 and .16754 respectively. State x is the local rate factor and Y is cumulative. Input and C are right-continuous at restart. This binary example uses only f(0) and f(1). The continuous ramp and population stress tests belong to the separate design simulation.

## Reproducing half-point means in synthetic charts

[coarse.npz](coarse.npz) contains 12,000 synthetic profiles per arm in each analysis scenario. Load it with `numpy.load("anchors/coarse.npz", allow_pickle=False)`. Scores are stored as integers in half-point units. The array `scores2` has shape (2, 2, 12000, 4), ordered by analysis, arm, synthetic row and visit. The visit vectors `week` and `month` include baseline. The vectors `analysis` and `arm` identify the first two axes. The same array applies identically to A, B and C, listed in `mechanisms`. There is no redundant mechanism dimension or actual human identifier.

The seed is 723109. Each arm gets its own normal draws. The two analysis scenarios reuse each arm's latent draws to avoid treating them as independent data. We do not know individual set membership. Baselines use reported group centers with a synthetic SD of 1.35 points and round to the nearest half point within .5–9. Changes use the target means, person-specific slopes with SD 1.45 at month 18, and an AR(1) noise term with visit correlation .55 and SD .85, differenced from its baseline. These are illustrative calibration parameters. Scores are rounded and clipped to 0–18. Every synthetic row is complete. Public visit counts remain in the source files.

For a target mean change y the required total is exactly 2 × 12,000 × y half-point ticks. If the rounded total differs by k ticks, any correction needs at least |k| ticks by the triangle inequality. The builder takes |k| eligible rows with the smallest increase in squared deviation from their continuous values and shifts each by one tick in the required direction. This attains minimum total absolute tick displacement with baseline unchanged. It does not minimize the number of people if arbitrary multi-tick moves were allowed. The realized corrections range from 83 to 258 rows out of 12,000 per visit. 

The pre-correction array is `raw2`, the signed correction is `shift2`, and `scores2 = raw2 + shift2`. Integer sums of `scores2 − scores2[..., :1]` over the person axis equal `target_change_ticks`. [alignment.csv](alignment.csv) traces each total and the resulting mean. These synthetic raw averages deliberately reproduce reported adjusted targets. The exercise supplies no information about the underlying individual scores, covariance or missingness.

## Where the old 51.4% came from

[legacy.csv](legacy.csv) preserves selected fields from the finished `amyloid-ac/calibration/transport/choose.csv` row with case `fixed_rate`, error structure `moderate`, point `fit`, and h = 2 weeks. The [benchmark replay](benchmark.csv) recomputes 20,465 correct decisions under A and 20,655 under C out of 40,000 simulated summary vectors **per truth**. Equal weighting gives (20,465 + 20,655)/80,000 = **51.400%**. The simulation used common random numbers across the two truths. This replay uses the archived result and does not refit a classifier to public observations.

That prior comparison used 32 clinical estimates. Twelve early selected Phase 2 Study 201 estimates trained a gain for four later selected scores. Ten Study 201 core estimates trained a second gain for six Phase 3 Clarity FAS+ scores. Each simulated vector had a hypothesized Gaussian covariance. Gains were re-estimated and the candidate with smaller covariance-weighted residual discrepancy on the ten held-out scores was selected. The fixed pair's ideal accuracy given the full mean vectors and covariance is a different metric. It is Φ(.1242008337615/2) = **52.476%**, also checked offline.

Those earlier A and C candidates were close but distinct. This calibration deliberately sets the reference distributions equal, so a blinded decision based solely on these reference charts has balanced accuracy 50% for two classes or one third for three, under equal class weights. No patient-level success rate, universal ceiling or clinical conclusion follows from 51.4%. 

Run `python -B anchors/build.py` from the project root using an environment with NumPy. Both input CSVs are bundled. Nothing is downloaded by the builder.


For a separate check, run `python -B -m pytest -q anchors/test_anchors.py` from that root with pytest installed.

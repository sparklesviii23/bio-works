# How to read the rapid signal

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

A high rapid reading means the hypothetical instrument senses more protection at that moment. The easiest question is whether the signal is **above or below its value early in the gap**. B provides the low-change comparison. With an immediate response C is often above. With a delayed response A can still be below.

## Use the recorded return time

In the simulated calendar there is an input event at day 0 and the next planned event is day 90. A reading on day d occurs at d + 0.5. The schedule can slip and some events never occur. Eligibility uses the recorded event. Visit labels determine which measurements can enter each average.

| Within-person comparison | Subtract the second mean from the first | Extra timing condition |
|---|---|---|
| Depth | (−28, −16, 0) minus (83, 87) | No additional restriction |
| Rebound | (91, 94) minus (17, 25) | First side requires an actual return and day index from 0 to 5 after that event |
| Final change | 146 minus 143 | With respect to the actual last event, first side 0 to 1, second side −4 to −1 |

1. Take the average of available readings **on each side for one person**. Discard that comparison if either side is empty. Keep the person's other valid comparisons.
2. Within each comparison, average the differences over contributing people. Everyone who contributes has equal weight. If any required comparison has no contributors, return an inconclusive result.
3. For each of A, B and C, find the smallest squared distance from the observed vector to its [training centers](../contrast/check.csv). A has five possible speeds. B and C each have a single center in the reference experiment. The forced decision picks the closest class. The [stricter test](inference.md) also requires both score differences to exceed independent [rank cutoffs](../results/compact_limits.csv). The score is minus the squared distance.

The three-comparison rule uses 11 rapid visits. The measurement at 103 remains available for the full paired rule. For the four-reading version, use only rebound. A separate attendance simulation generates those four visits with ordinary misses allowed on all four. An unused baseline slot in the code prevents the first of the four dates from being forced present. No baseline reading enters that decision. Both versions use the actual event record and the direction and scale of the hypothetical sensor.

## Why these dates can work

![Early return sign window and independent group results](../figures/11_sign_window.png)

In the [12,000-person sign audit](../results/paired_signs.csv), 10,532 profiles contributed a rebound pair. At a 3.5-day half-time only 61.5% of eligible A readings were negative after differencing. Only 62.7% of C's were positive. The average changes were −0.256 and +0.305. These are noisy measurements of a difference within one person. Their mean over many independent people can be much more precise.

The timing sweep uses the filtered signal without the instrument's random reading error. It changes the elapsed time of the return-side reading while keeping the original eligible group and early observations. At the fastest speed the mean signs differ at +1.5, +2.5, +3.5, +4.5 and +5.5 days. The two signs are both negative at +0.5. By +6.5 the means are both positive. These [sampled time points](../results/timing_window.csv) describe a specific simulation. A continuous or universal time window does not follow.

There is also a [sufficient mathematical condition](../proof/README.md) for the underlying delayed state. Let E be its early mean, X its value just before return, U an upper bound on the effective input throughout the following interval, and k = log(2)/h. If X < E < U, a delayed reading at time δ remains below E whenever

    δ < log((U − X)/(U − E)) / k.

A beneficial direct reading must separately exceed its own early mean. The audit bounds the input on the first six days only and checks eligible return observations through +5.5 days. A formula value beyond six days gives no certificate beyond that horizon here. The bound concerns an unobserved, unfiltered state. At 3.5 days it certifies both signs for 47.3% of eligible profiles. Direct calculation gives 79.2%. Adding sensor lag and random error changes the signs again. The counterfactual joint sign frequencies in the audit cannot be observed in a single person.

## A fresh test with speed hidden

The [group-size screen](../results/compact_grid.csv) used different people from the [confirmation](../results/compact_confirmation.csv). The first tested group sizes reaching 80%, 90% and 95% correct declaration in the weakest class and speed were 64, 80 and 96 for three comparisons, and 144, 192 and 224 for rebound alone. This is a grid search. Two larger group sizes were fixed for the confirmation.

| Half-time | A/C, three comparisons, N = 128 | A/B/C, three comparisons, N = 128 | A/B/C, four readings, N = 256 |
|---:|---:|---:|---:|
| 3.5 days | 99.94% | 99.41% | 98.48% |
| 7 days | 99.96% | 99.42% | 99.06% |
| 14 days | 99.96% | 99.42% | 99.06% |
| 30 days | 99.96% | 99.42% | 99.06% |
| 90 days | 99.96% | 99.14% | 98.63% |

The confirmation uses 1,310,720 new synthetic profiles, giving 10,240 groups per class at N = 128 and 5,120 at N = 256. The same people are reused across counterfactuals, speeds and rules. The binary A/C test with four readings made no forced-choice errors in this particular confirmation. The finite run cannot establish perfect discrimination.

The weakest correct declaration was 98.35% and 97.46% respectively. One-sided exact binomial lower limits of 97.95% and 96.75% allow for all 30 comparisons within this check using a tail probability of 0.05/30. At 128 every nonnegative three-way cutoff reduced to zero, so a unique closest class was sufficient. At 256 the four-reading rule sometimes abstained. The largest observed false-declaration fractions were 1.65% and 2.09%. The calculation covers variation across simulated groups under the fixed model and fitted rules. Biological uncertainty remains outside it.

## Where the short version loses information

These are the lowest balanced three-way accuracies across the five speeds in [smaller stress runs](../results/compact_stress.csv). Each changed scenario used 384 independent groups per class at N = 128 or 192 at N = 256. Expect more sampling variation here. The two columns also use different group sizes.

| Change to the simulation | Three comparisons, 128 | Four readings, 256 |
|---|---:|---:|
| Two-speed population | 98.44% | 95.83% |
| Two distinct four-term Hill curves | 98.26% | 96.53% |
| Stronger responders pause early more often | 98.44% | 94.97% |
| All three above plus a 0.020-point clinical drift | 96.61% | 86.46% |
| Double noise | 89.50% | 84.20% |
| Sensor drift of 0.30 over 180 days | 81.08% | 76.22% |
| Sensor half-time three days | 68.58% | 65.80% |
| Severe combined attack | 40.97% | 40.62% |
| Sensor measures exposure alone | 33⅓% | 33⅓% |

The clinical drift has no direct effect on either rapid-only calculation. The separate sensor drift attacks the channel they actually use. Under the combined four-factor challenge, the weakest correct declaration at N = 128 fell to 94.53% despite 96.61% average accuracy. Full [settings](../results/attacks.json) and [equal-size comparisons](../results/readable_rules.csv) are available.

| 95% goal across all speeds | Noise SD limit at 15% residual | Residual limit at SD 0.80 |
|---|---:|---:|
| Three comparisons at 128, average accuracy | 1.200 | 36% |
| Three comparisons at 128, weakest correct declaration | 1.025 | 29% |
| Four readings at 256, average accuracy | 1.050 | 29% |
| Four readings at 256, weakest correct declaration | 0.900 | 26% |

The [sensitivity experiment](../results/compact_sensitivity.csv) used new profiles in 2,048 or 1,024 groups, with SD steps of 0.025 and residual steps of 0.01. The [boundaries](../results/compact_boundaries.csv) are the largest tested passing values. Limits taken separately can fail together. A residual floor of 15% means 15% activity in the limit of vanishing concentration. Activity at a particular visit can be higher.

## Two timing and batch checks

![Measurement error shared between people and a timing sensitivity check](../figures/14_shared_error.png)

The main model gives each person their own measurement errors. Repeating the same instrument error for many people can change the conclusion. A constant offset per person cancels because the weights in a contrast sum to zero. A different offset at each visit need not cancel.

In the [shared-error study](../results/shared_errors.csv), each nominal date and each batch get their own independent Gaussian shift with SD τ. Everyone in that batch at that visit shares the shift. The usual 0.80 individual error remains. If the total weight of visit j in batch b after dividing by the number of usable pairs is wᵦⱼ, the contribution to variance is exactly

    τ² Σ over b,j of wᵦⱼ².

With one equally weighted batch per visit this can stay positive as more people join. Independent equal-size batches can reduce the contribution approximately in proportion to the number of batches. At τ = 0.08 the added variance implies about 1% correlation of the measurement errors of two people in the same visit and batch, at the reference variance. This is an assumed stress value.

| Pattern | N | Lowest three-way accuracy over speeds |
|---|---:|---:|
| One batch, no extra error | 128 | 99.04% |
| One batch, shared SD 0.08 | 128 | 95.95% |
| One batch, shared SD 0.20 | 128 | 81.53% |
| One batch, shared SD 0.20 | 1,024 | 83.92% |
| Sixteen independent batches, shared SD 0.20 | 128 | 98.06% |

A separate challenge shifts **every observation independently** within ±8 days using rounded triangular errors. Visits can change order or coincide. The correlated part of the reading error follows the actual time order. This differs from a common calendar shift in the earlier wide-window challenge. With the original three comparisons, 128 people and no shared shift, the lowest three-way accuracy was 97.32%. Adding a single shared shift of SD 0.08 brought it to 94.25%.

As a sensitivity check, regroup readings by actual day regardless of their original labels. The two retained comparisons use days −36 through 8 versus 75 through 89, and actual return day indices 0 through 5 versus days 9 through 33. A missed return provides no rebound. The final change is omitted. The same training centers are projected onto the two remaining coordinates. No new values are fitted. This produced 98.40% with independent timing errors alone and 95.28% with the extra 0.08 shared error. The latter is a simulation point estimate near the target. Further independent confirmation would be needed before relying on that margin.

The study uses 32 cohorts of 16,384, giving 524,288 profiles, 4,096 disjoint groups at 128 and 512 at 1,024. The same people are used across conditions. Every scored group contained at least one pair for each required comparison. The field `correct_all` would count an unusable group as a failure. The [code](../lab/shared_errors.py) retains the original frozen centers in every condition.

## Can independent calibration help?

![Recalibration at equal group size](../figures/12_calibration.png)

A separate [experiment](../results/recalibrated.csv) uses the **full paired rule**. It compares a fixed reference classifier with one trained on an independent population representing each altered instrument or scenario. Both use the same test observations, hidden speed and uniform speed weights for each class. At N = 256 there were 512 groups per class and speed. With a three-day sensor the lowest average three-way accuracy rose from 62.4% to 96.0%. With a 14-day sensor it rose from 45.4% to 83.8%.

Independent knowledge of the instrument is essential to interpret the difference. If the measured C path exactly copies A, the rapid observations alone give 50% A/C even with unlimited people. The paired classifier retains weak digital information and reached about 52.9% A/C at its worst speed after recalibration. The [separate harmonic control experiment](../results/control_experiment.csv) explores a matched reference channel that could reveal a common filter under more restrictive assumptions.


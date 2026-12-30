# Catch an early response without mistaking steady drift for memory

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

Picture a scale that slowly reads higher even if the weight never changes. With two observations we could mistake the drift for a change in weight. With one observation on either side of the event, we can ask how far the middle reading falls below the line connecting the other two. Here each “observation” is a short window measured twice, so we can also correct for the instrument's delay.

The [two-window comparison](order.md) works well in the reference simulation. Its fastest A detection rate fell to 20.90% under a combined challenge at 1,024 people. The new comparison reached 86.13% at the same size, then 99.46% at 2,048. It uses six rapid readings, three exposure reports and a longer calendar. Changing the timing and measuring drift serve different purposes.

![Matched timing and drift checks](../figures/16_three_windows.png)

## Which change did the work?

In a [paired follow-up](../results/bracket_ablation.csv), the **same 256 groups of 2,048 people** were compared across ten variations. We required eligibility for every calendar, leaving a mean of 861.25 people per group. The synthetic population had a 3.5-day central half-time, two response speeds, different four-Hill curves, preferential early interruptions among stronger responders and extra dropout. The reported sensor half-time was correct at 0.75 days. Calendar changes use the same underlying people and noise innovations. The first and last windows move as units. This follow-up holds more conditions fixed than the original two experiments.

| Outside span | Return window | Detect A using two windows | Detect A using three windows |
|---|---|---:|---:|
| 4 days | Hours 12–60 | 45.31% | 53.52% |
| 3 days | Hours 12–60 | 56.25% | 62.50% |
| 3 days | Hours 1–60 | 71.88% | 79.69% |
| 3 days | Hours 12–36 | 79.69% | 86.33% |
| 3 days | Hours 1–36 | 98.05% | 99.22% |

For the six-reading calendar, adding a straight drift of +0.60 sensor units across 180 days changed two-window detection of A from 98.05% to **0.78%**. The third window preserved 99.22%. With a −0.60 drift, two-window detection of a direct rise fell from 98.83% to 1.17%. The corrected comparison stayed at 100% in those 256 groups. These stress sizes illustrate an error mechanism. They are hypothetical.

## The selected synthetic calendar

The [screen](../results/bracket_search.csv) ranked 810 calendars under each of four conditions with 6,144 discovery profiles. It varied the outside start day from 7 to 21, the common outside span over 2, 3, 4, 5, 6 or 8 days and the middle window over nine intervals. For each calendar its criterion was the lowest yield-weighted sign margin across the reference, two-speed, four-Hill and combined cases. Each score is the square root of the eligible fraction times the smallest $2p-1$ across the five A speeds and C. This finite screen measures sign separation. It includes no penalty for length of follow-up.

| Window | Recorded event in the synthetic history | First reading | Last reading |
|---|---|---|---|
| E | Day 0 index | event + 13.5 days | event + 16.5 days |
| R | Actual return, nominal day 90 | event + 1 hour | event + 36 hours |
| F | Eighth subsequent event, nominal day 202 | event + 13.5 days | event + 16.5 days |

The input history contains eight further nominal 14-day intervals followed by an extended interval so that F is on a falling segment. Timing shifts of up to a day move the E and F windows independently as units. Both R measurements are event-triggered. All three events must have happened, and all six readings must be present. The earliest R sample is at the end of the model's one-hour input. This is a hypothetical timing requirement.

Three exposure reports with at most 10% relative error supply an order check. On each outside window a report just before the start bounds the maximum. Just after the R window a report bounds the minimum. In the simulation these times are the adjacent concentration midpoints at day index +0.270833… for the outside starts and +0.75 for the R end. The error-corrected lower bound for R must exceed or equal the larger of the two error-corrected outside upper bounds. Monotone decay and no intermediate input event are essential. [Checks](../tests/test_bracket.py) repeat the inequalities at three integration resolutions.

## Why every straight drift vanishes

For each window let $a,b$ be its endpoint times, $g=b-a$ and $c=1/(\exp(\log(2)g/\tau)-1)$ for the instrument half-time $\tau$. Compute a corrected reading and a corrected time

$$ M=y_b+c(y_b-y_a),\qquad q=b+c(b-a). $$

The [two-window result](order.md) shows that in the absence of error, this measurement is a positively weighted average of the response over the window. An additive recording change $\alpha_i+\beta_i t$ adds $\alpha_i+\beta_i q$ to $M$. The times must therefore receive the same correction as the readings.

For $q_E<q_R<q_F$, form

$$ D=\frac{(q_F-q_R)(M_R-M_E)+(q_R-q_E)(M_R-M_F)}{b_F-b_E}. $$

The coefficient of both $\alpha_i$ and $\beta_i$ is zero. The denominator is positive and fixed by recorded times. Under a fixed nondecreasing direct response, both differences in the numerator are nonnegative by exposure order. A retained constant rate gives zero. A sufficiently lagged state can give a negative difference. This calculation permits arbitrary person-specific offset and straight drift in the recorded channel. A curved change or a change in the underlying response law needs a different argument.

## Two preselected decisions

1. **Known sensor half-time, 2,048 people.** Count signs at the calibrated 0.75 days and use the exact one-sided 0.5% binomial threshold of the [two-window test](order.md). This procedure could also use correctly known person-specific constants.
2. **Shared calibration band, 4,096 people.** Allow sensor half-times from 0.65 to 0.85 days. Each of the three windows may have a different sensor half-time shared across people. Test the eight corners of this box as described below. The simulation uses a true value of 0.75 days unless explicitly varied.

A negative result challenges the joint assumptions of a fixed nondecreasing direct response and valid recording. A positive result challenges a flat rate. The remaining result is **inconclusive**. Counting B in the middle describes three reference patterns. It cannot establish that B is permanent or rule out an inactive C.

### Why checking eight corners suffices

For a downward test take $e(x)=2/(1+\exp(x/4))$. Each factor is nonnegative, decreasing, and $e(x)+e(-x)=2$. Under the direct-response hypothesis a person's true contrast $m$ is nonnegative. Conditional on the absolute measurement error $a$, either sign is equally likely under symmetry. Therefore

$$ [e(m+a)+e(m-a)]/2\le 1. $$

Under independent signs across people, the product has expectation at most one. A product reaching 200 has probability at most 1/200. The same calculation with $-D$ tests for a rise under a flat rate. The simulation works in logs and requires at least $\log(200)$ at **every** corner. The factor 1/4 is fixed in the stated normalized instrument units. Changing it after seeing outcomes would invalidate the nominal test.

Each person's $D$ is affine in any one of the three carryover coefficients when the other two stay fixed. In the numerator, the corrected time of a window never multiplies its own corrected reading. The common spans make the coefficients shared even when start dates differ. Along any single coordinate,

$$ \frac{1}{\prod_i e(D_i)}=2^{-m}\prod_i(1+\exp(D_i/4)) $$

is a sum of exponentials of affine functions, hence convex. If the reciprocal is at most 1/200 at both endpoints, the same is true throughout. Repeat for the three coordinates. Requiring every corner to pass implies passage at the unknown true calibration. This intersection needs no multiple-testing penalty. The separate per-person bound instead takes each person's worst allowed factor before multiplication. The shared-coefficient argument does not apply to person-specific unknown delays.

[Bracket.lean](../proof/Bracket.lean) checks the cancellation, order, coordinate interpolation, conditional finite sign risk and reciprocal interpolation bound. It assumes the contrast conditions and independent equally likely signs. The numerical transformations, biological interpretation and measurement validity have separate checks.

## Independent confirmation

For each condition, 4,194,304 profiles were generated with shared random numbers across conditions. Each 2,048-person test has 2,048 disjoint groups per mechanism and speed. Each 4,096-person test has 1,024. The table shows the **lowest** of the 15 class-by-speed matching rates and its simultaneous lower bound. The single family includes 2 tests × 4 conditions × 5 speeds × 3 classes, with exact one-sided binomial tail area 0.05/120. These confidence limits describe simulation precision.

| Condition | Known timing, 2,048 | Lower limit | Bounded timing, 4,096 | Lower limit |
|---|---:|---:|---:|---:|
| Reference | 98.93% | 97.94% | 100% | 99.24% |
| Two speeds | 98.93% | 97.94% | 100% | 99.24% |
| Four Hill components | 98.93% | 97.94% | 100% | 99.24% |
| Combined | 99.07% | 98.13% | 99.90% | 99.01% |

The [full table](../results/bracket_confirmation.csv) includes additional exploratory sizes and a wider calibration band. On average, 903 of 2,048 people remained in the combined sign test and 1,805 of 4,096 in the combined bounded test. Loss of strong responders changes the population to which the comparison applies.

## Where the test breaks

In [separate challenges](../results/bracket_stress.csv) with 64 groups of 4,096 each, using the 0.65–0.85 band when the true instrument took three days falsely labeled **98.44% of direct groups as delayed**. Double noise erased worst-speed detection of a drop while keeping forced A/C rankings high. A common visit error with SD 0.20 reduced the worst three-pattern match to 59.38%. Sixteen independent batches raised it to 93.23%. In the combined challenge, moving the observed R window from hours 1–36 to 12–60 reduced fastest A detection to 62.5%. These are diagnostic examples with appreciable simulation uncertainty.

The [first combined group](../charts/bracket_example.csv) has 1,787 usable records. A [standard-library reader](../lab/bracket_read.py) reproduces the [14 calibration decisions](../results/bracket_replay.csv) from those observations alone. Run `python lab/bracket_read.py` from the project directory. The [interactive drift demonstration](../explore.html#driftPanel) uses the known-time sign version on that same group.

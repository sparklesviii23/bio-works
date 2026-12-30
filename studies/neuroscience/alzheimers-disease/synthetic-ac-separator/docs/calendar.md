# Can everyone’s score be wrong on the same day?

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

Imagine an app update that makes the memory test slightly harder for everyone on Tuesday. Adding more people on Tuesday does little to average it away. If everyone's experiment starts together, that calendar effect can mimic a biological delay. **Let the same calendar date fall at different stages of the synthetic experiment.** Then compare people on that date.

This analysis uses the [long memory experiment](digital.md). The common calendar error is added to the observed digital score, in the same point-equivalent units. It is an assumption for stress testing.

## First measure the damage

In four new groups of 20,000 we kept the same simulated histories and changed only their calendar start dates. The same daily error affects every observation made on that actual date. The ordinary long-chart rule is fixed. Each group uses 8,192 new measurement-error draws per setting. The table shows [A/C accuracy](../results/calendar_errors.csv) at 3.5 days.

| Common calendar error | All start together | Start over 14 days | Over 56 days | Over 112 days |
|---|---:|---:|---:|---:|
| None | 98.6% | 98.6% | 98.6% | 98.6% |
| Independent daily SD 0.005 | 91.1% | 95.9% | 98.5% | 98.5% |
| Independent daily SD 0.020 | 66.7% | 75.1% | 96.8% | 97.8% |
| 16-day correlated SD 0.005 | 80.2% | 83.8% | 96.0% | 97.2% |
| 16-day correlated SD 0.020 | 58.0% | 59.3% | 72.9% | 79.3% |

The error at different dates is either independent or has exponential correlation with a 16-day decay time. Staggering helps without assuring removal. Even a small common offset with the right pattern can close the gap between C and A. For a mean score margin $m>0$ with aggregate day sensitivities $w_d$, the smallest peak absolute error that can close it is

$$ \epsilon_* = m/\sum_d |w_d|. $$

The triangle inequality gives the lower bound. Choosing each error sign to oppose the margin attains it. Take the smallest radius over the A templates. In the [four realized C cohorts](../results/calendar_radius.csv), an adversarial pattern with peak 0.000493–0.000505 sufficed at a common start. Staggering the starts over 56 days raised that to 0.00388–0.00396. These are deterministic ties at the conditional mean. They are separate from the random error SDs above.

## Method 1. Subtract two scores observed on the same date

Assign pairs before observing outcomes. Give the second chart a delayed calendar start. Keep at most one available reading per person on each shared date, using the first available scheduled slot. Subtract the scores. The common effect vanishes exactly. A personal intercept, slope and practice gain are still removed in the difference. Shifted copies of the assumed exponential practice curve have the same decay shape.

A [screen](../results/memory_pair_search.csv) across nine offsets favored 42 days. This left about 305 shared dates per pair. A separate 40,000-person population calibrated the decision. Each test condition has six fresh groups with 2,048 measurement draws each. Counts below are people, so 40,000 means 20,000 pairs.

| Condition | People | Lowest A/C accuracy | Lowest three-way accuracy | Lowest class recall |
|---|---:|---:|---:|---:|
| Reference | 20,000 | 92.63% | 90.89% | 89.57% |
| Reference | 40,000 | 97.61% | 97.06% | 96.63% |
| Reference | 64,000 | 99.44% | 99.05% | 98.80% |
| Combined | 20,000 | 86.32% | 77.52% | 58.43% |
| Combined | 40,000 | 93.15% | 82.91% | 60.36% |
| Combined | 64,000 | 97.08% | 85.25% | 60.80% |

See the [full pair results](../results/memory_pair.csv). In the combined challenge the 90-day A case can resemble B even in a very large group. Pair differences lose information when the two responses change together slowly. The original size of a group and the number of comparable pairs are different quantities.

## Method 2. Keep the observations and balance their weights

Within each block of 1,000 people, let $W$ be the stacked original weights for the six digital features, $U$ the personal nuisance columns, and $Z$ the indicators of **actual calendar dates**. Repeated dates share an indicator. Missing measurements are excluded. Write $M=I-U(U^TU)^+U^T$ for the orthogonal projection away from the personal nuisance columns. Set

$$ W_* = W - MZ(Z^TMZ)^+Z^T W. $$

Each column of $W$ is already orthogonal to $U$. The correction lies in the same orthogonal space. Since $Z^TMZ=(MZ)^T(MZ)$ and $Z^T W=(MZ)^T W$, the right-hand side of the normal equations is in range even if some date indicators are redundant. Hence $U^T W_*=0$ and $Z^T W_*=0$. For any personal coefficients $a$ and any calendar offsets $b$,

$$ W_*^T(y+Ua+Zb)=W_*^T y. $$

The correction is orthogonal to every feasible change in the weights, so it has minimum Euclidean norm. This is a linear constraint calculation. There is no claim of optimal classification accuracy. The [Lean statements](../proof/Calendar.lean) check the cancellation identities, the nearest-vector implication, loss of a synchronized signal and the sharp error bound. The numerical tests separately compare the implementation with dense linear algebra.

Removing an arbitrary date effect also removes **any true signal that is identical across people on that date**. Staggered starts matter. An exploratory [five-span screen](../results/balanced_search.csv) selected the longest available range of 196 days. Each synthetic start is drawn uniformly from offsets 0 through 195. This lengthens calendar coverage without adding any readings per person. The synchronized control used separate calibration at one start date.

Each group has 20,000 people. The main and combined comparisons each have 12 new groups and the synchronized control has four. Each group uses 4,096 draws of the exact Gaussian measurement distribution after applying the adjusted weights. The classifier was calibrated at the reference condition on 20,000 other profiles. For the [weighted comparison](../results/balanced_confirmation.csv) the minima over speeds were

| Calendar starts | Setting | A/C | Three-way | Weakest class |
|---|---|---:|---:|---:|
| Same day | Reference | 76.43% | 79.96% | 73.66% |
| Over 196 days | Reference | **98.10%** | **98.38%** | **98.07%** |
| Over 196 days | Combined | 94.40% | 89.31% | 73.19% |

The lowest reference conditional class bound with staggered starts was 97.78%. A large, heavy-tailed error sequence was also added directly on the calendar grid. The maximum absolute change in a reference block's mean projected feature was below $10^{-12}$. The exact identity is algebraic. Residuals here reflect finite precision.

Both corrections address **additive** shared calendar effects. Person-by-date interactions, changes tied to time since the input event, shifts in attendance caused by the measurement error, and miscalibrated biological shapes can remain. The independence and observation assumptions in the [digital model](digital.md) still matter.

## What if the calibration also includes the combined challenge?

The single reference calibration had trouble recognizing slow A when both the speed distribution and response curve changed. A second [frozen rule](../results/combined_clock_rule.json) contains five A templates and one C template from each of the reference and combined populations. B still has one flat template. The same 13 scores are available for every group without supplying its population or response speed. Each mechanism takes its largest score. The timing continues to span 196 start days, and all personal and calendar nuisance weights still cancel.

Two training sets of 20,000 shared the same random streams. A [size comparison](../results/combined_clock.csv) used six different groups with 4,096 measurement-error draws per group. The two sizes use nested observations within these groups. Here are the minima across the five speeds.

| Calibration used on | People | A/C | Three-way | Weakest class |
|---|---:|---:|---:|---:|
| Reference | 20,000 | 97.77% | 96.32% | 93.40% |
| Combined | 20,000 | 96.62% | 95.89% | 94.89% |
| Reference | 40,000 | 99.79% | 99.29% | 98.30% |
| Combined | 40,000 | 99.54% | 99.32% | 98.99% |

This is a fixed menu of calibrated conditions. A new combination of effects can fall outside it. We chose the 40,000-person size for an independent confirmation because both 20,000-person weakest classes were below 95%.

### Conditional error audit

For candidate $j$ in the correct class $G$ let $s_j$ denote its linear score. Every wrong winner $k$ must beat every member of $G$. Conditional on a realized group, each score difference is Gaussian with known variance under the noise model. Consequently

$$ P(\text{wrong})\le\sum_{k\notin G}\min_{j\in G} P(s_k\ge s_j). $$

The minimum comes from the intersection of pairwise loss events for a given wrong candidate, followed by a union over all possible wrong winners. This remains a valid inequality if all scores are correlated. The calculation uses the true group moments only to evaluate the fixed classifier. It never uses the true parameter values in a classification decision.

The confirmation uses 64 disjoint 40,000-person groups, each generated under both population settings using the same streams. A whole group passes only when every simulated class and speed in **both** populations has a conditional lower bound strictly greater than 95%. This is one simultaneous pass event per independent group. Additional Gaussian draws estimate accuracy and AUROC. They provide no extra independent groups.

**All 64 paired groups passed.** The weakest class bound among those groups was 98.01% for reference and 98.75% for the combined condition. Across the two settings, [estimated three-way accuracy](../results/clock_confirm.csv) was 99.21–99.46%. Under the same generator, the exact one-sided 95% lower confidence limit for the fraction of groups passing the entire check is $0.05^{1/64}=95.43\%$. This refers to new groups of 40,000 with the assumed covariance, attendance, exposure chronology and calibration. The [saved moments](../results/clock_moments.npz) allow recalculating the [bounds](../results/clock_bounds.csv) without repeating the simulations.

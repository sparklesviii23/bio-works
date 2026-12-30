# Can an immediate response explain a fall?

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

Imagine two short movies of the same person. In the second one the input stays higher than it ever was in the first. If more input can only increase the response or leave it unchanged, **a genuine fall in the corrected response is impossible for a direct, unchanging mechanism**. A delayed response can still be catching up from the gap. This observation lets us test a whole family of direct explanations without choosing one curve to represent it.

A single noisy fall tells us very little. We count how many people show one. The test allows a different curve for every person, including arbitrarily steep sections, saturation, positive sums of Hill curves and flat stretches. A genuine downward sign challenges the conjunction of the mechanism, exposure, sensor and error assumptions. A hidden measurement delay can defeat that interpretation.

![Four readings and two exposure checks](../figures/15_ordered_test.png)

## Exactly what gets recorded

This separate experiment uses the same simulated 90-day gap as the main study. It changes the observation calendar and adds two exposure reports. The [four-reading classifier](compact.md) on days 17, 25, 91 and 94 needs trained centers. **This test uses no trained thresholds for a biological curve.** It does need a calibrated instrument.

| Window | Start | End | Other observation |
|---|---:|---:|---|
| Early, E | 13.5 | 17.5 | Upper exposure bound |
| Return, R | actual return + 0.5 | actual return + 2.5 | Lower exposure bound |

A triangular shift of up to a day applies independently to both E readings and the final R reading. The first R reading is event-triggered. All four sensor values must be present. Each exposure report is the corresponding synthetic concentration multiplied by a number drawn uniformly in [0.9, 1.1]. The mathematical guarantee uses the error bounds alone. Reporting and selection must preserve symmetry of the sensor errors.

Exposure is falling in each window. Let $p$ bound the highest E exposure from above, $q$ bound the lowest R exposure from below, and $m,n$ be their reports. With relative error no more than $\epsilon$, retain the record when

$$ m(1+\epsilon)\le n(1-\epsilon). $$

Then $p\le m/(1-\epsilon)\le n/(1+\epsilon)\le q$. The input in R is at least as high as in E. Only dates, availability and exposure reports enter selection. For a continuous input one needs actual extrema bounds, including any unrecorded peaks. In this experiment exposure is held at subinterval midpoints. The level just before the E start bounds every subsequent E step, and the last R step is the lowest R level. These reported levels are sampled at day index plus 0.270833…, while the sensor endpoint is at day index plus 0.5. The [tests](../tests/test_ordered.py) check every interior step of the selected records in an independent cohort.

## Undo the lag in the instrument

The instrument follows $y'=\ell(F_i(z)-y)$ with $\ell=\log(2)/\tau>0$. Here $z$ is the scalar exposure, $F_i$ is one person's fixed direct response and $\tau$ is the sensor half-time in days. An offset and a positive gain may be personal. For readings separated by $g=b-a>0$, calculate

$$
M(a,b)=\frac{y_b-e^{-\ell g}y_a}{1-e^{-\ell g}}
       = y_b+\frac{y_b-y_a}{e^{\ell g}-1}.
$$

The first expression cancels anything left in the sensor at the start. Solving the differential equation gives

$$
M(a,b) = \int_a^b \frac{\ell e^{-\ell(b-s)}}{1-e^{-\ell g}} F_i(z(s))\,ds.
$$

Weights are positive and integrate to one. The simulation's piecewise-constant case is the corresponding weighted sum. At zero sensor delay the endpoint alone gives the limiting reading. Since every ordered R input is at least every E input, any nondecreasing direct response gives $D=M_R-M_E\ge0$. This is true even if window lengths and calibrated sensor speeds differ. A constant retained response gives zero. A delayed state can give a negative difference. It need not always do so.

For an uncertain sensor half-time take $c(g,\tau)=1/(\exp(\log(2)g/\tau)-1)$, with $c(g,0)=0$. This coefficient increases with the half-time. Each corrected reading is affine in $c$, so the smallest and largest possible observed differences come from endpoint coefficients on each window. Let $L_i,U_i$ be these limits. They allow different delays per person and per window.

## A decision with a controlled false alarm rate

Let $m$ now denote the number of eligible people. Count $K_-=\#\{U_i<0\}$ and $K_+=\#\{L_i>0\}$. An ambiguous sign contributes to neither count and **stays in the denominator**. Find the smallest integer $k$ with

$$
2^{-m}\sum_{j=k}^m {m\choose j}\le 0.005.
$$

If no attainable count passes, use $k=m+1$. The two directions cannot pass together.

| Result | What it challenges | What remains possible |
|---|---|---|
| At least $k$ definite falls | Every fixed nondecreasing direct response under the assumptions, including a constant retained rate | A biological lag, a different history-dependent mechanism, or a broken measurement assumption |
| At least $k$ definite rises | A flat retained rate | C or a lag that produces a rise |
| Neither | No conclusion | B, a flat or weak C, weak lag or inadequate information |

Under C the true corrected difference is nonnegative. Every definite fall requires a negative measurement error at the true correction. Conditional on the person's exposure, times and eligibility, independent symmetric errors across people give negative probability at most one half each. The tail above therefore bounds false rejection by 0.5%. Within-person errors can be correlated and people can have different noise scales. Under a flat response the two directions together have false alarm probability at most 1%. A shared time-specific error or systematic trend violates this argument. [Restart.lean](../proof/Restart.lean) checks the continuous comparison, a piecewise update, the exposure gate, corner bound and count inclusion. The binomial argument here is analytical. A [separate implementation](../lab/order_read.py) checks the tail with exact integer arithmetic.

## What the simulations found

The [calendar search](../results/order_search.csv) compared 1,064 candidates using a separate pilot of 6,144 profiles. Start days ranged from 5 through 23. Eight E lengths and seven R windows were crossed. The objective was the square root of the eligible fraction times the smallest expected signed margin $2p-1$ over the five A speeds and C. It integrated the conditional Gaussian noise distribution at each candidate. The selected E length was four days. The runner-up used five. This is a finite pilot comparison.

The calendar, 0.75-day sensor half-time, 10% exposure error bound, group size 1,024 and threshold were frozen for [confirmation](../results/order_confirmation.csv). The population contained 4,194,304 new simulated profiles in 4,096 disjoint groups per speed and mechanism. Groups were reused across counterfactuals. A mean of 716.3 people per group passed the exposure and availability checks.

| A half-time | A gave a significant fall | B inconclusive | C gave a significant rise | Mean matching the three patterns |
|---|---:|---:|---:|---:|
| 3.5 days | 99.56% | 99.00% | 100% | 99.52% |
| 7 days | 100% | 99.00% | 100% | 99.67% |
| 14 days | 100% | 99.00% | 100% | 99.67% |
| 30 days | 100% | 99.00% | 100% | 99.67% |
| 90 days | 98.39% | 99.00% | 100% | 99.13% |

The lowest pattern recall has a simultaneous one-sided 95% lower confidence limit of **97.78%** using exact binomial bounds with tail area 0.05/15. This measures simulation precision within the reference family. Counting an inconclusive B as a pattern match is useful for describing this simulation. It provides no positive evidence that protection is permanent. A forced A/C comparison based on $K_- - K_+$ made no observed mistakes at 1,024. The finite result gives no uniform power guarantee over all curves. B produced 25 downward decisions in 4,096 groups, or 0.61%. The 0.5% bound applies to the probability, and an empirical fraction can exceed it by chance.

The [replay](../results/order_replay.csv) uses the **first** group, read back from [observable fields](../charts/ordered_example.csv). There were 689 eligible records and a critical count of 379. A at 3.5 days had 401 falls and C had 457 rises. The flat case had 321 falls and 368 rises. Allowing sensor half-times from 0 to 1.5 days reduced the guaranteed fall count in A to 322. The [offline explorer](../explore.html) recalculates those signs directly from the individual readings.

## Try to make it fail

These [separate challenges](../results/order_stress.csv) use 512 disjoint groups of 1,024 per condition and speed. Each cell gives the lowest corresponding proportion across speeds. All measurements retain the instrument's reference 0.75-day half-time except in the two explicitly slower cases.

| Condition | A detected as a drop | B inconclusive | C detected as a rise |
|---|---:|---:|---:|
| Reference | 98.63% | 99.41% | 100% |
| Four Hill components | 99.41% | 99.41% | 100% |
| Exposure reports bounded at 25% | 95.31% | 98.83% | 100% |
| Calibration band 0.65–0.85 days | 91.02% | 100% | 100% |
| Calibration band 0.50–1.00 days | 53.91% | 100% | 99.80% |
| Mixture of two response speeds | 60.35% | 99.41% | 100% |
| Combined challenge | 20.90% | 99.41% | 100% |
| Three-day instrument, correctly calibrated | 36.33% | 100% | 82.23% |
| Three-day instrument, incorrectly treated as 0.75 days | 98.63% | 99.41% | 0% |

The combined challenge mixes fast and slow people, different four-component response curves, stronger responders stopping earlier and extra dropout. Background cognitive drift does not enter a rapid-only calculation. The high A detection with the wrong calibration is misleading. It also calls some C groups delayed, falsely attributing sensor memory to biology. When the measured C trace copies A at the same speed, forced A/C accuracy is exactly 50%. Adding a 0.30-unit downward sensor trend across 180 days reduces the B inconclusive rate to 62.11%. The [three-window experiment](bracket.md) removes a straight-line drift within each person.

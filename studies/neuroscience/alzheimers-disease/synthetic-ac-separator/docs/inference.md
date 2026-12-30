# How to interpret an accuracy or power number

A trial is a group of N independently generated people sharing one mechanism. Each person has their own exposure, response speed, noise, event history and visits. All reported classification scores give A, B and C equal weight, or equal weight to A and C in a two-class comparison. N is the number of people used in **one decision**. It is not a per-person diagnostic sensitivity, a randomized allocation per arm or a recommended enrollment count.

## Four kinds of result

| Result | What is fixed | Where to check |
|---|---|---|
| Forced equality | Identical printed targets and identical constructed coarse records | [Anchor data](../anchors/README.md) |
| Gaussian reference | Fitted means and pooled covariance, speed supplied, independent Gaussian group means | [Probabilities](../results/reference.csv), [minimum N](../results/requirements.csv) |
| Held-out simulation | Rules learned before resampling complete new records, with or without access to the response speed | [Holdout](../results/holdout.csv), [attacks](../results/adversarial.csv) |
| Disjoint confirmation | No participant reused between groups of a fixed size in a given evaluation. The rule has no access to the speed | [Forward replication](../results/independent_groups.csv), [352](../results/confirmation.csv), [416](../results/confirmation_416.csv) |

Only the conditional Gaussian probabilities use a distributional formula. Numerical integration evaluates those probabilities. A Monte Carlo accuracy has sampling error even with many groups. Reusing the same person's error under counterfactual A, B and C reduces comparison noise. The classifiers never see the counterfactuals jointly. Across speeds, B and C generally reuse the same data. The five rows are not five independent replications.

## What the classifier actually sees

1. Use clinical impairment with its sign reversed, or the digital score with higher values better. Remove the fixed population mean progression and digital practice curve using recorded dates. The rapid measurement is already oriented toward greater benefit. Within each modality subtract its own first observed value.
2. An unavailable follow-up contributes a zero change. Expectations, covariance and training use this same conservative convention. It can dilute a real effect, especially under selective participation. The separate event-aligned rules use complete pairs for each feature instead.
3. Learn empirical means and covariance components from 12,000 people. Use no personal clearance, simulated state, latent response gain, unobserved slope or mechanism label from the test set. Subtracting a baseline removes an intercept. Projecting one nuisance slope per modality reduces sensitivity to linear drift. It cannot remove all person-level variation. The projection uses nominal offsets after the fixed population adjustment, so arbitrary jitter and missingness can leave residual drift.
4. The default score uses the same positive-semidefinite precision matrix for all three classes. Pooled within-class covariance is a planning choice. Unequal conditional variances and nonlinearities can alter realized test performance.

Let q = 1−r. A continuous chart can be written as b + q sⱼ + fixed noise + σ e for class j. The reference means and covariance are

    μⱼ = mean(b) + q mean(sⱼ)
    V = V₀ + q V₁ + q² V₂ + σ² E.

V₀ contains the baseline covariance and any fixed channel error. V₁ is the symmetrized baseline and signal cross term averaged over classes. V₂ is the average within-class signal covariance. E is the unit error covariance on the varied channel. Independent mean-zero measurement errors have no population cross term with the pre-error signal. The approximation estimates components separately to avoid fitting chance cross terms.

For clinical scores, held-out tests round and clip each actual observation using the requested error level. The Gaussian approximation integrates the half-point rounding probabilities at nominal σ and uses a linear interpolation of signal versus modulation. It carries an estimated rounding contribution in V₀. Extreme clinical noise settings are especially approximate. The frozen empirical grid recomputes the rounded scores. The enormous N estimates for D1 should only be read as operational failure. At exact forced equality there is no finite N.

For design columns D representing one linear trend per channel, use

    P = V⁻¹ − V⁻¹D (DᵀV⁻¹D)⁻¹ DᵀV⁻¹
    sᵢ(y) = (μᵢ−μᴮ)ᵀ P [y − (μᵢ+μᴮ)/2]
    dᵢⱼ² = (μᵢ−μⱼ)ᵀ P (μᵢ−μⱼ).

A diagonal stabilization of 10⁻¹⁰ in correlation units controls near-singular numerical cases. The fixed-speed rule chooses the largest score for the group mean. The **speed-hidden rule** uses a shared precision from the average fitted covariance, equal prior mass per mechanism and 1/5 of A's mass at each of 3.5, 7, 14, 30 and 90 days. It combines A's template scores by log-mean-exp after multiplying per-person scores by N. There is one B and one C. No speed is selected on test labels. Averaging over possible A speeds and pooling covariance can shift decisions toward B. A conditional result at one speed can exceed or trail the known-speed rule. [Outside the five speeds](../results/between_speeds.csv), very slow A is often assigned to B.

## Conditional probabilities and minimum group sizes

Write Φ for the standard normal distribution function, zₚ for its p quantile and Φ₂ for the standard bivariate normal distribution function with the specified correlation. For equal priors in a two-class problem the reference accuracy is Φ(√N d/2) and the AUROC is Φ(√N d/√2). For each true class i and the two other classes j, k define

    x = √N dᵢⱼ       y = √N dᵢₖ
    ρ = (dᵢⱼ² + dᵢₖ² − dⱼₖ²)/(2 dᵢⱼ dᵢₖ).

Recall for i is Φ₂(x/2,y/2,ρ). The balanced three-way accuracy is the mean of those three recalls. The reported three-way AUROC is the unweighted mean of the three pairwise AUROCs, using the pairwise score differences. Ranking and accuracy ask different questions. The empirical AUROC uses ranks with half credit for ties. Classification splits exact score ties uniformly.

For a **directional test** of A against C, the one-sided 5% test has power Φ(√N d_AC − z₀.₉₅). Its minimum N at target p is the ceiling of [(zₚ + z₀.₉₅)/d_AC]². The same calculation for classification uses 2zₚ in the numerator.

For a **three-way declaration**, the candidate must win both comparisons and reject both alternatives. The two one-sided comparisons against a true null each use 2.5% to bound the probability of falsely declaring either other class by 5% via a union bound. Under the working normal model, the chance of a correct declaration under i is

    Φ₂(min(x/2, x−z₀.₉₇₅), min(y/2, y−z₀.₉₇₅), ρ).

Power is the smallest of the three probabilities. The minimum integer comes from a monotone root search with explicit checks of both N and N−1. For the standard alert, the class only needs to win. For the stricter test, close scores can yield an inconclusive outcome. Exact ties provide no reliable rejection. A bivariate integral with 64 quadrature nodes and a change of variable ρ = sin θ evaluates the formula. The tests compare it with independent one-dimensional conditional integration.

The [Gaussian sensitivities](../results/noise_residual.csv) distinguish recalibration from using the original weights after a perturbation. [Tolerance roots](../results/tolerance.csv) vary one quantity while fixing the other at reference. An entry of −1 means the requested goal was unattainable on that axis even at zero. An infinite limit means the other modality sufficed up to the numerical ceiling. [Frozen grid results](../results/frozen_limits.csv) use the speed-hidden rule, no recalibration, a separate held-out cohort and whole-person resampling. They are tested grid limits. They cannot resolve a threshold between grid points. The maximum noise and residual limits cannot generally be taken together.

## Why check power twice?

At 90 days and N = 256 the known-speed model estimates about 95% power. One resampled cohort produced 92.76%, while a much larger disjoint check produced about 95.78%. The pooled-variance directional A/C size can also drift above 5%. An extra simulation in [the forward audit](../results/independent_groups.csv) estimates each null mean and variance separately using 49,152 calibration profiles. This check is diagnostic. The final declaration procedure uses ranks instead.

### A speed-hidden declaration with an inconclusive option

[ranktest.py](../lab/ranktest.py) fits no new decision weights. Let Rᵢⱼ be the score of candidate i minus that of candidate j. For each tested size and each null template j, use independent calibration groups simulated under j. For each direction i against j, sort m null scores and take the one-based order statistic with index ceil[(m+1)(1−0.025)]. Use infinity if the index exceeds m. Maximize the threshold over the five null speeds and zero. Require a strict exceedance for both competitors.

For a future exchangeable null group, the probability of exceeding that order statistic is at most 2.5%, including ties with a strict comparison. Taking a maximum cannot increase the error. A union bound over the two wrong labels gives at most 5% probability of declaring any wrong label under each covered null. This is a finite-sample statement **over random calibration and future scores** under the specified simulator family. It is not a conditional guarantee for one frozen calibration set, an off-grid speed, all sensors or a real population. The binary A/C test uses its own one-sided 5% threshold. For example its realized false-positive rate at 416 was 5.08%.

The [size sweep](../results/rank_tests.csv) first passed 95% worst-class identification at 352 among the sizes tested. The discrete grid is not a minimum-N proof. A separate 352-person confirmation found 95.55% for the hardest class, with a simultaneous lower bound of 94.64%. After seeing this, a larger size of 416 was frozen and checked on an entirely fresh population. The same threshold table was used. At 416 the hardest class reached 97.32% with lower bound 96.59%. Bounds are one-sided exact binomial limits with tail probability 0.05/(2 × 5 × 3), covering the two decoding procedures, five speeds and three classes **within one fixed-size confirmation**. They measure simulation precision for that frozen procedure. They do not jointly cover all size searches or uncertainty in the biological model.

The simpler [three contrasts](../contrast/README.md) use the recorded return time and compare distances to fixed centers. Their original evaluation and the 352 and 416 comparisons used forced decisions. A separate [confirmation at 128 and 256](compact.md) calibrates this rule and the four-reading version with their own rank cutoffs. The four-reading reduction has its own attendance process in [readable_rules.csv](../results/readable_rules.csv).

## Reproducible random streams

All main streams derive from 620239, a cohort index and a component index in NumPy SeedSequence. The forced alignment uses a separate seed. A repeated seed within a scenario comparison deliberately shares people and errors. A seed reused for different h does not create independent evidence.

| Purpose | Cohort index or range | Use |
|---|---|---|
| Search | 91 | 2,048 people, 19 inputs and constrained schedules |
| Training | 217 | 12,000 people per reference schedule |
| Held out | 709 | 12,000 people, also the chart export |
| Attack panel | 1621 | 12,000 people per scenario, identical scoring rules |
| Stability | 3220–3227 | Eight new discovery populations |
| Independent null calibration | 5040–5043 | 49,152 people |
| Forward audit | 5200–5239 | 491,520 people, 1,920 disjoint groups at 256 |
| Rank calibration and size grid | 6000–6019 and 6100–6139 | Separate 245,760 and 491,520 profiles |
| Frozen noise grid | 6981 | 12,000 people, 3,000 resampled groups per class |
| Simplified attacks | 7600 onward | 12,288-person blocks, 12 for reference and four per attack |
| Simple rule training and validation | 41031–41033 and 99031–99094 | 12,288 and 262,144 people |
| 352 confirmation | 88000–88159 | 1,802,240 profiles |
| 416 confirmation | 90000–90159 | 2,129,920 profiles |
| Rapid-only calibration and size screen | 92000–92019 and 93000–93039 | 245,760 and 491,520 profiles |
| Rapid-only confirmation | 94000–94079 | 1,310,720 profiles used at both sizes |
| Rapid-only tolerances | 95000–95015 | 262,144 fresh profiles |
| Altered instruments | 97000 and 97100–97107 | 12,000 training and 131,072 test profiles per scenario |
| Instrument grid | 8290 | 4,800 people for the lag and noise surface |
| Harmonic experiment | 7310 | Independent coefficient draws indexed by speed, group size and visits |
| Matched repeats | 110000–110063 | 2,097,152 synthetic coefficient profiles shared across conditions |
| Random phase confirmation | 118000–118255 | 8,388,608 profiles, 4,096 disjoint groups per condition |
| Independent visit shifts and shared errors | 124000–124031 | 524,288 profiles shared by both timing and batch comparisons |
| Two ordered windows | 130000 | 6,144 profiles for 1,064 candidate calendars |
| Ordered confirmation | 130100–130355 | 4,194,304 profiles across sizes and speeds, first 1,024 exported for replay |
| Ordered calibration and failure tests | 131000–131031 | 524,288 profiles shared across conditions |
| Three-window timing | 133181 | 6,144 profiles at each of four shared conditions, 810 possible calendars |
| Three-window confirmation | 134000–134511 | 4,194,304 profiles shared across four conditions and two preselected thresholds |
| Timing and error tests | 135000–135031 and 136000–136063 | 262,144 profiles for stress and a separate 524,288 for matched comparisons |
| Daily digital screen and calibration | 138171 and 139000–139039 | 2,048 profiles for timing and 40,000 new profiles for fixed scores |
| Daily digital confirmation | 141000–142999 | 100 disjoint groups of 20,000 profiles, 512 measurement-error draws per group |
| Daily stress and information ceilings | 144000–144119 and 147000–147019 | Six groups of 20,000 per challenge, plus 20,000 separate profiles per ceiling |
| Calendar effects | 149000–149079 | Four groups of 20,000 profiles, shared across start ranges and shock strengths |
| Matched days | 150000–150015, 150300–150339 and 151000–151383 | 8,000 pairs for timing, 20,000 for calibration, six new groups of 32,000 pairs |
| Calendar balancing | 153000–153002, 153100–153119 and 154000–154239 | 3,000 profiles for timing, 20,000 for calibration, 12 new groups of 20,000 |
| Expanded calendar calibration | 155000–155019 and 156000–156239 | 20,000 profiles for each calibration, six new groups of 40,000 shared across settings |
| Expanded calendar confirmation | 158000–160559 | 64 disjoint 40,000-person groups, each evaluated under both populations |
| Continuous speed check | 163000–163063 | 524,288 people across both populations and two timing patterns |

Whole-person resampling keeps every date and channel together. It estimates performance conditional on the empirical cohort, so resampling more groups cannot remove calibration error. Disjoint evaluations generate and aggregate new profiles directly. No original clinical covariances are reconstructed here.

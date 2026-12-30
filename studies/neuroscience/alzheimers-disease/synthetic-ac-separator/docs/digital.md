# Can simulated memory scores do it alone?

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

**Yes, at a much larger scale under the stated model.** The shortest delay leaves only a tiny shape in the memory curve. Many overlapping measurements and many people can reveal that shape. A long record matters because daily values from the same person are strongly related.

The separate experiment uses **no rapid test** and no personal clearance data. It requires daily cognitive measurements, actual input event records, a known practice curve shape, a reference model of the input response and the stated measurement-error assumptions. It takes 20,000 people per decision and 575 scheduled days. The primary 128-person rule in the [main results](../README.md) instead requires a fast biological reading. Neither experiment determines what happens in humans.

![Cognitive-only accuracy and stress tests](../figures/17_daily_memory.png)

## What changes in the longer experiment?

The [screen](../results/digital_search.csv) compared 40 input patterns with 2,048 discovery profiles. It varied one long interval over 28, 35, 42, 49, 56, 63, 70, 77, 84 and 90 days and the number of short 14-day intervals following it from zero through three. Repeat each complete pattern that fits within 546 days, then use 14-day intervals to finish. Rank the smallest of the 15 projected pairwise distances on the complete daily grid after accounting for correlated error, personal intercept, slope and practice. This initial calculation uses the population mean at each date. It supplies a timing choice for a new digital-only experiment. The [12-visit optimization](search.md) solves a separate problem.

The selected synthetic input contained nine consecutive 56-day intervals after day 0, followed by events on days 518, 532 and 546. The measurement calendar is every day from −28 to 546 inclusive. Actual readings are at the day index plus 0.5 with independent triangular shifts rounded to the nearest day within ±1 day. Missed readings, missed input events, delays and withdrawal all apply. Reordered timestamps are sorted and repeated dates share the correlated error component. Two recordings on the same date retain independent white error. Across 100 groups of 20,000 there were **532.28 recorded values per person on average**. This high adherence for a long synthetic experiment is an assumption.

The true simulated digital trajectory has a personal baseline, personal slope, a practice component, an integrated response and noise. A and C differ in the cumulative response by $-(x(t)-x(0))/k$ when the driving signal is the same. This small, time-varying quantity survives even when cumulative scores coincide at the ends of cycles. The true trajectory and every biological parameter remain hidden from the classifier.

## Results at the fastest response

| People | A/C accuracy | A/C AUROC | Three-way accuracy | Lowest class recall | Ideal A/C observer |
|---:|---:|---:|---:|---:|---:|
| 128 | 56.08% | 0.5810 | 44.06% | 38.29% | 60.58% |
| 1,024 | 68.27% | 0.7465 | 66.49% | 61.88% | 77.73% |
| 5,000 | 86.06% | 0.9363 | 89.58% | 85.70% | 95.47% |
| 10,000 | 93.38% | 0.9839 | 95.49% | 93.32% | 99.16% |
| 16,000 | 97.37% | 0.9968 | 98.24% | 97.29% | 99.88% |
| **20,000** | **98.49%** | **0.9989** | **99.00%** | **98.49%** | **99.96%** |

The primary size was 20,000, chosen before the confirmation. The other sizes are exploratory prefixes of the same disjoint groups. The [full table](../results/digital_confirmation.csv) gives every speed, the weakest class, alternative weighting, direct raw replay and the conditional lower limits. Three-way accuracy can exceed binary accuracy because B is often the easiest class.

| Response half-time | A/C accuracy at 20,000 | Three-way accuracy at 20,000 |
|---|---:|---:|
| 3.5 days | 98.49% | 99.00% |
| 7 days | 99.24% | 99.49% |
| 14 days | 99.25% | 99.50% |
| 30 days | 99.25% | 99.50% |
| 90 days | 99.25% | 99.50% |

These estimates use **100 independent groups of 20,000 profiles**, with 512 newly generated Gaussian measurement-error draws per group. The effective number of independent groups is 100. Using one actual set of generated raw readings from every group gave 99.0% balanced A/C and 99.33% three-way at the fastest speed. The 512 draws improve precision over measurement errors. Repeating an error draw cannot add information about a new population.

## A check that separates simulation error from model assumptions

For each of those 100 realized groups, we also calculated a **lower bound on the chance of a correct answer**, conditional on all personal trajectories and visit patterns. Even the smallest class-specific bound over those groups, three mechanisms and five speeds was **98.08%**. The [500 rows](../results/digital_conditional.csv) retain each result. This lower bound integrates over fresh Gaussian measurement errors. It uses latent information for evaluation only.

Every one of the 100 independently generated groups passed the prespecified 95% target simultaneously over speeds and classes. For an independent draw of a whole 20,000-person group from this same generator and with the frozen rule, the one-sided 95% exact binomial lower limit on the proportion of groups that pass this check is $0.05^{1/100}=97.05\%$. That percentage describes the frequency of groups exceeding the conditional target. It is separate from the accuracy of a single draw. This calculation does not address uncertainty in the biological equations, transfer to human measurements or other measurement-error laws.

## How to read an observed series

The implementation is in [digital.py](../lab/digital.py). Start with a synthetic person's recorded event history from the run-in onward, actual measurement times and their observed digital values. A fixed population reference uses the same clearance, volumes, response gain and potency for every prediction. It evaluates five candidate lag lengths and one direct response at those event times. After centering on a retained rate, B contributes a zero template. A late missed event can never influence a previously recorded value.

Write $X_i$ for the six predicted shapes, $y_i$ for one observed digital series and $U_i$ for the nuisance columns $1,t,\exp(-(t+28)/21)$. Only available observations are used. The covariance of standardized visit noise is

$$ R_{ab}=0.53\,\mathbf{1}_{a=b}+0.47\exp(-|t_a-t_b|/16). $$

The full visit SD is 0.35 point-equivalents times a personal scale. The rule uses the same working correlation matrix regardless of that scale. Set

$$
P_i=R_i^{-1}-R_i^{-1}U_i(U_i^T R_i^{-1}U_i)^+U_i^T R_i^{-1},\qquad f_i=X_i^T P_i y_i.
$$

The plus denotes a Moore–Penrose inverse. The residual precision eliminates the nuisance columns. This removes any personal starting level, straight-line drift and gain on that practice curve shape. It leaves other practice curves, nonlinear progression and calendar changes as possible sources of error. The main implementation whitens the observations in time order with a scalar Gaussian prediction-error recursion. An [independent dense solve](../lab/digital_read.py) reconstructs the projected features directly.

The group decision uses the mean of the six observed features. Calibration on 40,000 separate simulated profiles estimates each class template mean $m_j$ and a common covariance $V$. The linear discriminant for candidate $j$ is

$$ s_j(f) = m_j^T V^+ f-\tfrac12 m_j^T V^+m_j. $$

The maximum over the five A scores competes with the B and C scores. The speed is hidden. This maximum rule was selected in pilot calculations for protection at the extremes of the speed band. A second calculation in the table weights the A speeds equally within a total prior of one third. The largest of three scores supplies the group label. The A/C comparison uses the A and C scores alone.

### Why the conditional probability calculation works

Conditional on all personal records before measurement noise, $\bar f$ is Gaussian. The mean is the projected noiseless response and the covariance is

$$ \Sigma=\frac{1}{N^2}\sum_i \sigma_i^2 X_i^T P_i X_i $$

because $P_i R_i P_i=P_i$. A difference between any two discriminants is normal, with mean obtained by applying the two scores to the true conditional mean and variance $(w_j-w_k)^T\Sigma(w_j-w_k)$ for score coefficient vectors $w_j,w_k$. For a true A speed, beating both B and C with that A template is sufficient. For B and C one must beat all templates of other mechanisms. Subtract the sum of corresponding normal loss probabilities from one and truncate at zero. This union bound is conservative and requires no independence between rival scores. Some A observations are rescued by a different A template. Extreme or missing values enter the calculation with the same observation rules as the actual classifier.

## Why a few more memory tests cannot fix the short chart

Give an ideal observer every true personal parameter, trajectory, attendance history and error scale, the correct A speed and the two alternative means before noise. The only remaining uncertainty is the measurement error. In each realized group, if $\delta_i$ is the difference of the two personal means, the best possible equal-prior A/C accuracy is

$$ \Phi\left(\tfrac12\sqrt{\sum_i \delta_i^T R_i^{-1}\delta_i/\sigma_i^2}\right). $$

Any classifier with fewer inputs can do no better on average under these same assumptions. An ideal observer restricted to the nuisance-free observations uses $P_i$ in place of $R_i^{-1}$. These two bounds refer to distinct observation sets. Concavity of $\Phi(\sqrt{x}/2)$ on $x\ge0$ permits replacing individual distances by their mean before the square root to obtain an upper bound for draws from a fixed empirical population.

The [headroom calculation](../results/digital_ceiling.csv) uses independent empirical populations of 20,000 profiles. It gives the following optimistic A/C ceilings for the 3.5-day case. They are conditional on that synthetic family and its Gaussian noise model. They are not universal limits on cognitive testing.

| Input pattern | Frequency | Scheduled values | Ideal upper bound with 128 | Ideal upper bound with 10,000 |
|---|---|---:|---:|---:|
| Single 90-day gap | Weekly | 25 | 53.84% | 80.27% |
| Single 90-day gap | Daily | 175 | 54.99% | 86.60% |
| Alternating 42/14-day intervals | Weekly | 29 | 53.49% | 78.03% |
| Alternating 42/14-day intervals | Daily | 197 | 54.97% | 86.50% |
| Long synthetic pattern | Weekly | 83 | 58.37% | 96.92% |
| Long synthetic pattern | Daily | 575 | 60.71% | 99.18% |

## How it breaks

The [stress table](../results/digital_stress.csv) uses six new 20,000-person groups with 2,048 measurement-error draws per group per setting. The same records are shared across counterfactual settings. Rows show the minimum over the five speeds. A separate direction-only rule profiles a common positive amplitude. It standardizes each nonconstant template score before the intercept, uses the best aligned direction and requires a standardized score above 3 to leave B. This is a fixed classification threshold with no claimed test size.

| Setting | A/C | Three-way | Weakest class | Direction-only three-way |
|---|---:|---:|---:|---:|
| Reference | 98.49% | 98.99% | 98.45% | 98.62% |
| Two speeds | 97.59% | 98.39% | 96.73% | 96.78% |
| Different four-Hill curves | 98.00% | 98.66% | 97.45% | 97.27% |
| Combined | 95.89% | 97.21% | 95.73% | 94.15% |
| Heavy missingness | 94.64% | 96.41% | 89.64% | 85.79% |
| 50% residual activity | 78.95% | 77.08% | 53.48% | 92.21% |
| Double measurement noise | 85.82% | 89.42% | 85.40% | 84.63% |
| Combined + 50% residual | 73.05% | 58.93% | 36.08% | 85.73% |
| No modulation | 50% | 33⅓% | 0% | 33⅓% |

The main risk is a small error shared across people on the same calendar date. A separate [calendar analysis](calendar.md) quantifies its effect and tests two ways of canceling it. Use [the memory panel](../explore.html#dailyPanel) to switch speeds, group sizes and challenge conditions. The [export](../charts/digital_features.npz) contains individual projected features from the first 20,000-person group plus 70 raw series for independent checking.

# Can smooth competition account for a difficult SRSF2 trajectory?

**Yes, as an in-sample possibility.** A smooth six-type model attains binomial deviance **32.69 across 36 read counts** in UKCTOCS case #7. The same six-type restriction with constant relative rates requires **at least 166.55**, even after considering all 1,296 possible mutation trees and arbitrary starting weights. A flexible transition in relative rates can track these measurements without discrete entry or a discontinuity. This is post hoc model criticism in an exposed individual. It cannot date an ancestral marker, establish a causal switch or explain a 50-year delay.

## Observations

[source.py](source.py) reads the [public UKCTOCS tables](https://github.com/the-blundell-lab/preAML_evolutionary_dynamics/tree/5a53fe78c58956e0f2276ba1cac8422d0cfdc60d/Data_files) through the digest-checked [existing parser](../joint_fitness/panel.py). #7 is the local zero-based index in visit-list order. The first draw is 91 months before AML diagnosis, the last five months before diagnosis. Elapsed months are 0, 13, 25, 38, 51, 61, 73 and 86. Assume one mutant copy in a diploid carrier. The five labels, in order, are

| Label | Observed allele |
| --- | --- |
| S | SRSF2 P95H |
| N | TET2 N1266S |
| Q | TET2 Q917X |
| C | TET2 C1273Gfs*25 |
| R | RUNX1 N69S |

The metric is twice the log likelihood lost to individually saturated binomial counts. It uses 36 reported observations. Four unreported cells have no likelihood term. The two late 19q copy-neutral loss-of-heterozygosity estimates lack comparable read denominators. They enter only as an extra target for the smooth examples, under hypothetical linkage to Q. None of the exclusions uses their values.

## What fails under constant relative rates

Each of the five mutations arises once and is inherited without loss. Include one type for each node of that tree plus one unmarked background. Each type's mass follows a positive exponential in ordinary time with its own fixed log rate. A common time-varying multiplicative factor cancels. Starting shares, rates and ordering are free. The argument does not require an initial population size or a rate ceiling. It does require one fixed rate per type, including the unmarked population. It leaves out unmeasured subclonal heterogeneity within nodes and later recruitment.

The [certificate](certify.py) bounds the likelihood directly. A leaf marker's log ratio to any other marker must be concave. Conversely, the log ratio of any marker to the single unmarked type must be convex. The latter is observable through the sum of mutually exclusive top-level marker fractions. [The derivation](PROOF.md) handles an unreported RUNX1 observation by partitioning its entire allowed range. Computation uses rational bounds with outward-rounded logarithms. A search over example rates alone would not exclude all possible rates.

| Allowed displacement per draw | Lower bound, all trees | Lower bound if N is a leaf, including the star |
| --- | ---: | ---: |
| [Nominal](lower.csv) | 166.5588 | 317.6690 |
| [±0.5 month](half_month.csv) | 164.4592 | 284.0591 |
| [±1 month](one_month.csv) | 161.7687 | 249.6456 |

These are certified lower bounds. The true minima can be larger.

## What a smooth alternative achieves

Let x be the six type shares and W the unmarked background. Under the star, the remaining types are S alone and S with one of N, Q, C or R. A second tree places C below N, so the C-bearing type carries S, N and C. Other types are unchanged. Neither tree is phased by the measurements.

Use a replicator equation with rates varying continuously with the current composition. W has rate zero by choice of reference. Put u = x_R/x_W and use

    H₁(u) = 1 / [1 + (u/0.016)²]
    H₂(u) = 1 / [1 + (u/0.004)⁶]
    rᵢ(x) = aᵢ + bᵢ H₁(u) + cᵢ H₂(u)
    xᵢ′ = xᵢ (rᵢ − Σ xⱼrⱼ).

The model is autonomous, with no free date inputs to the rate law, no new types and no change point. The R type has b_R=c_R=0 and a_R<0. Consequently u(t)=u(0) exp(a_R t). On that trajectory both Hill responses are exactly sigmoid time trends. The equations show that an internal marker ratio can act as a clock. They give no evidence that RUNX1 controls the other genotypes. The stronger response in the 18-coefficient nested fit spans roughly 1.48 years from 10% to 90%, so smoothness still allows fairly rapid change.

[fit.csv](fit.csv) reports attained examples. The count of numerical coefficients includes five independent initial shares, five baseline rates and two response coefficients for each responding type. In the 14-coefficient fits only N and Q respond. The 16-coefficient fits add C and the 18-coefficient fits add S alone. The tree, exclusion masks, two scales and two integer powers were chosen after examining this series and add flexibility beyond those counts.

| Responding types | Star deviance | C below N deviance |
| --- | ---: | ---: |
| N and Q | 62.79 | 60.36 |
| N, Q and C | 41.40 | 37.56 |
| S alone, N, Q and C | 39.98 | 32.69 |

All examples have integer initial weights totaling 200,000 effective units, four unreported VAF predictions below 0.001 and absolute errors below 10⁻⁶ for the two 19q estimates assumed equal to Q carrier fractions. These are imposed stress tests. The calling threshold and actual phase are unknown. All 36 predictions also lie within the [earlier wide tolerances](../joint_fitness/README.md).

The nested 18-coefficient example gives an S carrier trajectory of 0.288, 0.307, 0.398, 0.576, 0.678, 0.673, 0.576 and 0.617. Its largest absolute deviance residual is 2.26 or less. The continuous-time share lower bound for every type exceeds 0.000296, and its instantaneous rate width is at most 5.047/year. That is a large spread. Its plausibility in an actual stem-cell population has not been demonstrated.

The attained log likelihood is more than 66.9 natural-log units above the best possible constant six-type tree under the independent-binomial calculation. This gap is unpenalized and fitted on the same series. There is no out-of-sample score, no likelihood for the missingness mechanism, no inference on the true phylogeny and no direct observation of the malignant ancestor. The earlier [open trajectories](../joint_fitness/PROOFS.md) showed interval compatibility despite much higher deviance. The present examples address that particular deficiency.

## Dependence and selection

[The fixed-design calculation](clustered.py) gives finite-sample upper bounds under a limited model of dependence. Within a count, reads can be arbitrarily dependent inside independent blocks of at most B reads. All reads must have the same marginal mutation probability within the count. Blocks must be independent across counts as well. This permits some overdispersion. It does not cover shared sample-wide fluctuations in cell output, larger unobserved clusters or biased read probabilities.

| Maximum block size B | All 36 observations | Tree-specific subset statistic |
| --- | ---: | ---: |
| 1 | 3.81×10⁻⁸ | 3.28×10⁻¹⁹ |
| 2 | 0.688 | 1.37×10⁻⁵ |
| 3 | 1 | 0.0329 |
| 4 | 1 | 0.430 |

For B>1 the deviance is a discrepancy score. It ceases to represent the correct joint likelihood. The second statistic minimizes each tree's discrepancy on a fixed subset of at most 15 observations determined by that tree, then takes the minimum over trees. Its lower bound remains 166.55. The sharper tail bound applies to this distinct statistic. [tails.csv](tails.csv) also gives the date sensitivities. The bounds are conservative and conditional on the specified design. The individual, reported variants, time points, mathematical tests and sampling assumptions were selected or examined after exposure. **These numbers are not calibrated significance levels for the actual study.** The data provide no validated block-size bound.

## Reproduction and search limits

Run `python -B test.py` here with Python 3.12, NumPy and SciPy. The script uses the two local public CSVs listed in [the input guide](../joint_fitness/README.md). It regenerates all five output tables and checks the dual bounds, moment identity, independent numerical ODE integration and candidate reconstruction. [check.py](check.py) verifies [the saved coefficients](witnesses.json) directly without invoking any fitter. [fit.py](fit.py) optionally reconstructs the six examples by constrained nonlinear least squares on signed deviance residuals with ridge regularization, auxiliary 19q and absent-call penalties, then rounds the initial allocation and refits rates. Different solver versions can produce other local solutions. No optimum is claimed.

The exploratory search included additional trees, one to three sigmoid terms, different response masks and mediators, scales and penalties. Some starts failed feasibility and some high-flexibility fits used extremely small hidden shares. The six displayed examples provide a common, reproducible comparison. They are selected constructions, with no confirmatory role.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../README.md#study-index)

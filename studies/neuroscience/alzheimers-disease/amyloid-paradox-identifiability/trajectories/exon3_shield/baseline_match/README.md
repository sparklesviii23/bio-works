# Does matching starting activity erase the 1N4R versus 2N4R gap?

**[INFERRED BOUND] Takeaway — The difference survives several reasonable adjustments. Sampling noise combined with baseline differences could still explain it. The published data cannot establish that exon 3 protects neurons.**

[OBSERVED HUMAN NEURON] In the [Buchholz et al. human neuron study, Figure 5B–C](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=17), the 1N4R group had more active cells in the vehicle condition and fewer active cells in the amyloid condition. The ordering reversed.

| [OBSERVED HUMAN NEURON] Restored tau | Vehicle | Amyloid | Vehicle minus amyloid |
|---|---:|---:|---:|
| 1N4R | 63.71% | 49.56% | +14.15 pp |
| 2N4R | 55.98% | 59.30% | −3.32 pp |

[INFERRED BOUND] The 17.47 percentage point (pp) difference in losses contains two parts. Controls differ by 7.73 pp and the exposed groups differ in the opposite direction by **9.74 pp**. Even complete convergence toward a common expected activity level can account for only the first part at the observed control means. The second part could reflect a real response difference, ordinary variability or another unmeasured difference.

[OBSERVED HUMAN NEURON] [Methods §2.13](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) describes an hour of exposure before calcium staining and imaging. The outcome is the percentage of neurons with spontaneous calcium activity. Figure 5 reports four experiments per condition. Vehicle measurements are from control cultures. The publication and [supplement, Fig. S3](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/ALZ-21-e14403-s002.pdf#page=4) do not provide linked pre-exposure and post-exposure measurements for each 1N4R and 2N4R culture.

[INFERRED BOUND] **Genuine pretreatment matching remains unavailable.** The calculations below separate an observed comparison, an adjustment using group means, and simulations of missing information. They cannot reconstruct who started at which activity level.

![Group data, adjusted contrasts, missing-link sensitivity and matching predictions](figures/baseline.png)

## 1. How much of the gap remains?

[INFERRED BOUND] Suppose a one-point difference in untreated activity predicts β points of difference after exposure, apart from any isoform-specific response. Standardizing both groups to 60% activity gives an adjusted gap of **9.74 + 7.73β pp**. The common linear slope makes this difference independent of the chosen target. The remaining gap is positive across slopes from zero to one.

| [INFERRED BOUND] Assumed dependence of exposed activity on control activity | Remaining gap | Approximate 95% interval |
|---|---:|---:|
| None, β = 0 | **9.74 pp** | **−1.90 to 21.37** |
| Half, β = 0.5 | 13.60 pp | 1.82 to 25.38 |
| One for one, β = 1 | 17.47 pp | 3.70 to 31.24 |

[INFERRED BOUND] To explain the central values entirely through starting activity, each extra control point would have to predict **1.26 fewer points after exposure**. Such an inverted response is logically possible. No such slope is established in these cultures. With sampling error, even a flat true response is compatible with the exposed means. Intervals assume independent arm means and a fixed slope. [Calculations](results/contrasts.csv) · [Slope sweep](results/slopes.csv)

[INFERRED BOUND] The exposed-only result is the most useful check against complete convergence. In 14 of 16 cross-group comparisons, the plotted 1N4R value was lower. These comparisons reuse eight observations. Of 70 ways to allocate the eight exposed symbols to two groups of four, six were at least as extreme as observed (**two-sided permutation P = 0.086**, assuming exchangeable independent experiments). Removing the lowest 1N4R point shrinks the 9.74 pp difference to 5.92 pp. No single point reverses its sign. [Permutation test](results/label_test.csv) · [Influence of individual observations](results/leverage.csv)

[INFERRED BOUND] An additional comparison with nearly equal controls challenges a universal baseline rule. The 1N4R and tau-free GFP groups differed by just 0.75 pp under vehicle, yet by 16.28 pp under amyloid. The tau-free group is biologically distinct. It cannot replace a matched 2N4R group. [Other comparisons](results/neighbors.csv)

## 2. What happens if we try to match the plotted cultures?

[IN-SILICO SIMULATION] I temporarily treated control observations as if they were interchangeable baseline proxies for exposed cultures. The paper does not supply these links. There are four exposed symbols per focal form, four 1N4R control symbols and five apparent 2N4R control symbols. Omitting each possible extra 2N4R control and evaluating every one-to-one assignment gives up to 5 × 24 × 24 = 2,880 scenarios. I reweighted the controls to the same mean, spreading the weights as evenly as the target permits.

| [IN-SILICO SIMULATION] Common control proxy | Feasible assignments | Range with most even weights | Range with any nonnegative weights |
|---|---:|---:|---:|
| 59.0% | 2,880 | +0.35 to +19.97 pp | −1.18 to +23.15 pp |
| 59.5% | 2,880 | −0.33 to +19.57 pp | −1.30 to +22.68 pp |
| 60.0% | 2,304 | +2.93 to +17.36 pp | −1.15 to +22.11 pp |

[INFERRED BOUND] The apparent improvement at 60% comes partly from a change in which scenarios are feasible. If the highest 2N4R control is omitted, the remaining maximum is 59.80%. Just below that value nearly all weight can land on one observation. The sign reversal at 59.5% occurs in this poorly supported case. The ranges describe constructed possibilities, with no probability attached to assignments. They describe missing-link uncertainty only. [Full range](results/proxy_ranges.csv) · [Assignments](results/hypothetical_links.csv) · [Weights](results/control_weights.csv)

## 3. Can the simulator predict the gap without seeing it?

[IN-SILICO SIMULATION] Replaying the original molecular simulator with all groups fitted and both controls set to 60% gives a 15.33 pp gap. Hiding both focal exposed means reduces it to 4.17 pp. The original baseline-only model gives zero by construction at equal activity. To avoid deciding between those assumptions in advance, I also fitted a model that allows **both** a common baseline trend and a molecular effect. [Original replay](results/simulator.csv) · [Combined model](hybrid.py)

| [IN-SILICO SIMULATION] Groups available for the combined fit | Predicted gap at 60%, both focal outcomes included | Predicted gap at 60%, both focal outcomes hidden |
|---|---:|---:|
| Six tau rescues | 13.05 pp | 4.58 pp |
| Six rescues and wild type | 9.37 pp | **0.00 pp** |
| Six rescues, wild type and tau-free GFP | 13.17 pp | 7.76 pp |

[INFERRED BOUND] The combined model cannot reliably predict the focal difference from the other groups. Wild type expresses a mixture of tau forms. The tau-free control may follow a different response rule. With only four to six training groups left, the result is sensitive to those choices. A near-zero prediction shows weak predictive information here. It cannot establish an artifact. [Fit scores and parameters](results/hybrid.csv)

[IN-SILICO SIMULATION] A separate adjustment learned a common baseline slope solely from the non-focal groups, then applied it to the two observed outcomes. The adjusted central gaps were 9.74–14.89 pp depending on the training groups. In 10,000 refits per error model, all three central 95% simulation ranges excluded zero with fixed Gaussian SEMs and included zero with heavier-tailed errors appropriate as a sensitivity check for four experiments. These are assumption-dependent ranges. [Uncertainty results](results/heldout_uncertainty.csv)

## Decision

[INFERRED BOUND] The case for a difference is suggestive. A simple higher-starting-point explanation leaves an unexplained reversal in the observed means. A baseline effect combined with sampling variability remains credible. A residual difference would still leave open whether exon 3 protects 2N4R, 1N4R is unusually susceptible, or expression and network effects differ.

[INFERRED BOUND] The decisive measurement is the **same culture’s activity before and after exposure**. Record pretreatment active fraction and direct synaptic currents in isogenic 1N4R and 2N4R cultures. Within donor and differentiation batch, allocate comparable starting cultures to vehicle or amyloid. Compare vehicle-corrected changes over the shared pretreatment range and report the total contrast alongside the standardized one. A persistently positive and precise difference would weaken the artifact explanation. An interval wholly inside a prespecified equivalence margin would support a negligible residual. A wide interval leaves the question open.

[Methods and reproduction](METHODS.md) · [Vector figure](figures/baseline.svg) · [All tables](results/)

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../README.md#study-index)

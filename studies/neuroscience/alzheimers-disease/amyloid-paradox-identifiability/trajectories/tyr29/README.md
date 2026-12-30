# Does amyloid cause a larger pTyr29 response in 1N4R neurons?

[Figure](comparison.png) · [Methods](METHODS.md) · [Simulator](isoforms.py) · [Data audit](audit.py) · [Earlier two-site analysis](../tau_pair/README.md)

**A larger pTyr29 pulse in 1N4R could explain much of the activity difference. The human studies I found do not establish that the pulse differs.** The simulator reproduced the same activity curve with identical phosphorylation in both groups and weaker downstream effects in 2N4R. Even continuous activity measurements alone cannot separate those mechanisms in this model.

## What was measured in humans

The most relevant functional comparison comes from human stem-cell-derived neurons that lacked endogenous tau and had one human tau isoform restored. I re-read the group summaries and individual symbols from [Buchholz et al. (2025), Figure 5B, C and G](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=17). The readout was the percentage of neurons with spontaneous calcium activity after a one-hour amyloid exposure. The experimental groups were separate cultures.

| Restored form | Control | With amyloid | Drop in activity | Basal pSer262 signal |
|---|---:|---:|---:|---:|
| 1N4R | 63.71% | 49.56% | 14.15 pp | 9.71× |
| 2N4R | 55.98% | 59.30% | −3.32 pp | 6.88× |
| Tau-free GFP control | 64.46% | 65.84% | −1.38 pp | — |

The difference between the two 4R drops was **17.47 percentage points (pp)**. The actual gap between exposed means was 9.74 pp, because the two control groups differed before accounting for exposure. A negative drop is an increase in the plotted mean. The small increase for 2N4R could reflect sampling variability. The basal pSer262 values are staining signals relative to wild type. They do not measure pTyr29 or phosphorylation occupancy.

I extracted 91 plotted symbols across the three panels. The point-derived means and standard errors agree with the corresponding graph summaries to within 0.1 in the plotted units. For 2N4R control I counted five points where the caption reports four experiments. I retained the reported bar estimates for the model. Omitting each possible 2N4R control point in turn left a gap of 14.71–19.55 pp. Omitting one point from each of the four activity groups in all 320 combinations left a gap of **7.55–25.70 pp**, always in the same direction. This tests sensitivity to individual plotted points and does not establish statistical significance. [Extracted symbols](points.csv) · [Checks](results/symbols.csv) · [Omission results](results/deletions.csv)

The equivalent 1N versus 2N contrast for the 3R forms was −1.85 pp. This weakens a simple explanation in which the number of N-terminal inserts alone always determines the response. The small samples leave considerable uncertainty. [Contrasts](results/contrasts.csv)

The [published methods, §2.13](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) describe roughly 20 minutes of staining after the hour of exposure. Cultures had mouse astrocyte support. Calcium activity can reflect synaptic transmission, intrinsic excitability and network behavior. It cannot establish the exact time of synaptic failure.

![Human activity points, sensitivity of the inferred ratio to model assumptions and three alternative molecular time courses](comparison.png)

## How directly has pTyr29 been measured?

| Study | What it establishes | What remains missing |
|---|---|---|
| [Williamson et al. (2002), Figure 5B–C](https://www.jneurosci.org/content/jneuro/22/1/10.full.pdf#page=5) | A transient whole-cell signal assigned to pTyr29 peaked at the first one-minute sample in primary human cortical cultures after exposure to the Aβ25–35 fragment. | No separate 1N4R and 2N4R signals, synaptic measurement or matched activity result. Buchholz used full-length Aβ40/42 oligomers. |
| [Kim et al., Figure 2 and Extended Data Figure 3](https://www.nature.com/articles/s41593-024-01777-2) | The kinase TYK2 can phosphorylate Tyr29 on full-length tau441, the 2N4R form, in human cell models. This argues against 2N4R being intrinsically incapable of Tyr29 phosphorylation. | No matched, acute amyloid comparison between the two neuronal groups. |
| [Xu et al. (2025), Figures 2–3](https://pmc.ncbi.nlm.nih.gov/articles/PMC12337710/) | Intact human brain 1N4R tau carried multiple phosphorylation equivalents. | Intact 2N4R was below detection in this comparison. Total mass shifts do not isolate pTyr29. |
| [Large-scale single-molecule analysis of tau proteoforms](https://www.nature.com/articles/s41592-026-03188-6) | Isoform and phosphorylation measurements can be combined on individual molecules. | The published seven-antibody phosphorylation panel did not include Tyr29. |
| [Kinase-specific mapping study and supplementary workbook](https://doi.org/10.1021/acs.jproteome.6c00539) | I checked how the tables report recombinant human tau. They include peptide lists for 2N4R and protein summaries for 1N4R. | These are different levels of measurement, with no matched neuronal amyloid challenge. Missing entries cannot be scored as absent phosphorylation. [Workbook check](coverage.csv) |

An important limit on generalization comes from the same research group. In a preliminary experiment with **rodent** neurons expressing human tau, 2N4R supported spine loss at three hours while 1N4R did not show the same effect. The species, endpoint and timing differ. I excluded it from the human fit. [Buchholz and Zempel, Figure 1A](https://pmc.ncbi.nlm.nih.gov/articles/PMC10960270/)

## What the simulator learned from the observed means

I first let the measured basal pSer262 signal set vulnerability. I then varied the ratio of the **effective trigger** in 2N4R to that in 1N4R. This is the size of the local signal multiplied by how strongly it affects neuronal function, after accounting for the assumed basal vulnerability. A ratio of 1 means equal effective triggers. A ratio of 0.5 means half as strong in 2N4R.

**Forward prediction.** Holding the 1N4R mean and the tau-free background fixed makes the consequence of a smaller trigger easy to see.

| Effective trigger in 2N4R relative to 1N4R | Predicted 2N4R drop | Predicted gap between drops |
|---|---:|---:|
| 100% | 8.84 pp | 5.31 pp |
| 50% | 4.07 pp | 10.08 pp |
| 17.6% | 0.62 pp | 13.53 pp |
| 0% | −1.38 pp | 15.53 pp |
| **Human group means** | **−3.32 pp** | **17.47 pp** |

Even a zero trigger in 2N4R cannot reproduce the exact observed means with that background fixed. The remaining 1.94-point discrepancy is small compared with the uncertainty in the group means. [Forward predictions](results/gap.csv)

**Fitting both groups.** I next allowed the true activity means and common background effect to vary within the uncertainty of the published graphs. In the reference model, the best fit reached the boundary at zero additional harmful effect in 2N4R. This is a consequence of the observed small increase in activity. It is not evidence that 2N4R lacks pTyr29.

The earlier **17.6%** figure answered a different question. It is the ratio needed to allow only two points of extra loss above the tau-free background, with other assumptions fixed. Two points was an illustrative choice. The direct fit does not support quoting that number as an estimate of phosphorylation.

| Model assumption | Effective ratios consistent with the exploratory fit criterion |
|---|---:|
| Equal baseline susceptibility | 0–0.52 |
| Susceptibility proportional to basal pSer262 | 0–0.74 |
| Allow uncertainty in the basal pSer262 signal | 0–0.76 |
| Add the previous estimate of tau location | 0–1.18 |
| Double the assumed activity variances | 0–1.38 |

These are sensitivity bands from a specified error model. They are **not human pTyr29 confidence intervals**. Including an exploratory measure of where tau concentrates, or allowing more sampling variability, makes an equal effective trigger compatible with the data. A change in that result is meaningful because neither the spatial distribution nor the measurement covariance is known precisely. [Sensitivity bands](results/bounds.csv) · [Profile curves](results/profile.csv) · [Timing checks](results/timing.csv)

## Three explanations with the same one-hour outcome

For comparison with the earlier simulation, I chose a 2N4R loss of two points above the tau-free background. This yields a total 0.62-point drop. All three scenarios give that result. The 1N4R reference pulse peaks at minute 1 and has an assumed five-minute decay half-life.

| Simulated explanation in 2N4R | pTyr29 peak relative to 1N4R | Decay half-life | Downstream sensitivity relative to 1N4R | Added 2N4R loss if it receives the 1N4R pulse |
|---|---:|---:|---:|---:|
| Smaller pulse | 17.6% | 5 min | 100% | 8.22 pp |
| Weaker effect of the same pulse | 100% | 5 min | 17.6% | 0 pp |
| Faster disappearance of the pulse | 100% | 0.63 min | 100% | 8.22 pp |

A fourth possibility is a sharply nonlinear dependence on basal pSer262. It can also reproduce the endpoint with identical pulses. All of these are constructed possibilities. The actual pulse duration, magnitude and downstream sensitivity are unknown. [Matched alternatives](results/alternatives.csv) · [Time courses](results/traces.csv)

The first two explanations make **identical activity predictions at every moment**. Algebraically, only the product of peak signal and downstream sensitivity appears in the response equation. I verified this across 96 sets of pulse amplitudes and time constants using two implementations. The faster-decay scenario differs earlier in the hour, so a single endpoint could miss that distinction. [Numerical check](results/equivalence.csv)

## What would resolve the question?

The most informative comparison would measure the **change from baseline in local pTyr29 relative to total tau** for both isoforms under the same full-length amyloid exposure. Local total tau should also be reported separately. Pair those measurements with direct synaptic transmission and the calcium readout in the same preparation.

* The first few minutes distinguish a smaller peak from a shorter pulse. A similar increase at minute 1 followed by faster decline in 2N4R would favor the duration explanation.
* Similar pTyr29 trajectories with different functional outcomes would shift attention toward tau localization, downstream sensitivity or a different trigger.
* A stronger 1N4R pulse would establish a response difference. To show that it explains the vulnerability gap, selectively equalizing the induced signal would also need to narrow the functional gap while preserving basal tau, pSer262, baseline activity and amyloid engagement. A residual gap could reflect additional pathways.

The evidence supports a difference in acute neuronal vulnerability in this human culture study. It leaves the proposed molecular difference and its causal role unresolved.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

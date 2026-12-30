# Could amyloid make synaptic tau harmful within an hour?

[Figure](comparison.png) · [Methods and reproducible calculations](METHODS.md) · [Earlier tau analysis](../tau_state/README.md)

**Yes, the timing is feasible under specific conditions. Human evidence shows that amyloid can modify tau within minutes and that tau is already present at synapses. It does not show that the modified tau at a synapse caused the one-hour loss of activity.** The strongest constraint from the simulation is persistence. A brief change needs either a lasting downstream effect or amplification to explain a large deficit much later.

I would keep both pre-existing susceptibility and rapid local conversion in contention. This result removes slow bulk tau turnover as an argument against a fast local change. It gives no reason to infer that a new tangle formed, spread or killed a neuron in an hour.

![Three simulated first-hour histories fit one observed endpoint. Two lower plots show the limits on sustained and transient signals in a reversible model.](comparison.png)

## What the human data establish

| Evidence | Observed result | Remaining uncertainty |
|---|---|---|
| Tau is locally available | [Tai et al., Figure 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC4209049/) detected total tau on at least one side of **76.0% ± 2.9%** of paired synapses from nondemented older donors. Including both-sided staining, 42.3% had postsynaptic tau. | These are detected proteins in postmortem tissue. Neither the percentage of neurons at risk nor the percentage of tau that can become toxic was measured. |
| A tau change can occur in minutes | [Williamson et al., Figure 5B–C](https://www.jneurosci.org/content/jneuro/22/1/10.full.pdf#page=5) reported that tau phosphorylation at tyrosine 29 peaked at the **first one-minute sample** in human primary cortical cultures. Total tau stayed stable. | This was a transient whole-cell signal after a short amyloid fragment, Aβ25–35. The preparation differed from the one-hour activity study. Neither the synaptic location nor a toxic action of this modification was established. |
| A local signal can be diluted in a bulk measurement | [Bilousova et al., Figure 7](https://pmc.ncbi.nlm.nih.gov/articles/PMC4715217/) found more than twice as much p-tau positivity among amyloid-positive terminals as among all terminals in each of three brain regions examined in early disease. One illustrative sample went from 8.9% to 21.5%. | This comparison used postmortem tissue and a different phosphorylation marker. The finding is compatible with several causal sequences. |
| Preformed tau can interact with human synapses quickly | [Kadamangudi et al., Figure 4](https://doi.org/10.1007/s00401-024-02839-2) found increased uptake of supplied tau oligomers with amyloid at some exposures in isolated human nerve terminals. A separate [supplementary time series, Figure 8](https://pmc-oa-opendata.s3.amazonaws.com/PMC11652575.1/401_2024_2839_MOESM1_ESM.docx) measured internalized tau by 15 minutes. | The time series supplied preformed tau without added amyloid. It cannot time conversion of a neuron's own tau. |
| Tau can affect a human synaptic readout | [Marcatti et al., Figure 8](https://pmc-oa-opendata.s3.amazonaws.com/PMC8979934.2/PMC8979934.2.pdf#page=13) found that added tau oligomers suppressed a potentiation readout in isolated human hippocampal synapses. Amyloid alone also reduced it. | The assay measured surface markers after a challenge and a separate stimulation phase. It cannot time the original activity loss or establish that endogenous tau was needed. |

**The evidence comes from different preparations.** No single human experiment I found measured the amyloid challenge, the birth of a locally harmful tau state and the subsequent functional decline in the same synapses on this time scale. [Digitized human terminal data](human_synapses.csv) · [Assay contrasts](results/synaptic_assay.csv)

### What exactly happened at one hour?

In [Buchholz et al., Figure 4E and §2.13](https://doi.org/10.1002/alz.14403), the percentage of human-derived neurons showing spontaneous calcium activity fell from 62.21% to 46.25% with tau present and from 58.92% to 57.88% in tau-deficient neurons. The difference between the two losses was **14.92 percentage points**. I used this interaction as the central target. It is an activity readout with three to four experimental repeats, and it does not count dead cells or eliminated synapses.

**One hour describes the exposure.** The methods describe 20 minutes of indicator staining after exposure, followed by imaging. A continuous trace establishing onset by minute 60 is unavailable. I tested a strict 60-minute deadline and an illustrative 80-minute readout. The precise recording time and signaling during staining remain uncertain.

The target amounts to 24.4% of the activity still available after subtracting the 1.04-point residual loss. Omitting one plotted observation from each group in all 256 ways moved that requirement from 17.3% to 30.4%. This checks sensitivity to individual points. It is not a confidence interval. [Activity calculation](results/target.csv) · [Original uncertainty checks](../human_factorial/README.md)

## Which mechanisms fit the clock?

### 1. A sustained change can work

The simulation has two consecutive steps. Amyloid first alters an available local tau state. That state then changes activity. A half-time is the time a step takes to move halfway toward a new steady level when its input is constant. These are candidate rates. We do not have a measured human rate for the proposed toxic species.

| Half-time of each step | Fraction of final response reached at 60 min | Fraction of available activity that must ultimately be susceptible | Could it fit at 60 min? |
|---|---:|---:|---|
| 15 min | 76.4% | 31.9% | Yes |
| 30 min | 40.3% | 60.4% | Yes, with broader susceptibility |
| 60 min | 15.3% | 159% | No, under this linear mapping |

If half the available activity can ultimately be lost, equal half-times must be **25.4 minutes or shorter**. With the full available activity at risk, the bound rises to **44.0 minutes**. A 15-minute wait before the process starts reduces that latter bound to 33.0 minutes. These bounds depend on the response model and exclude amplification.

The 15-minute pair still works at minute 80. The required susceptible fraction is 27.6% if the input continues or 37.7% if it stops at minute 60 and the local state decays. [Model runs](results/scenarios.csv) · [Delay and capacity limits](results/limits.csv)

The average human CNS tau half-life of roughly [23 days](https://pmc.ncbi.nlm.nih.gov/articles/PMC6137722/) implies about 0.13% bulk replacement in an hour under constant turnover. That rate does not govern phosphorylation, altered binding or redistribution of existing protein. It cannot bound the speed of a local change.

### 2. A rapid peak alone can fall short

For a separate test, I placed a peak at minute one based on the human phosphorylation study and varied its subsequent decay. I allowed the simulated downstream activity response to have whichever reversible first-order delay produced the largest remaining effect at minute 60. The decay rates below are hypothetical. Phosphorylation is used as a candidate timing pattern, without assuming pY29 is itself toxic.

| Signal decay half-life after the peak | Maximum additional loss at 60 min | Target of 14.92 points reached? |
|---|---:|---|
| 5 min | 3.35 points | No |
| 10 min | 7.50 points | No |
| 15 min | 12.04 points | No for the central estimate |
| 20 min | 16.33 points | Possible |
| 30 min | 23.49 points | Possible |

Even with every eligible neuron susceptible, this model requires a signal half-life of **at least 18.3 minutes**. Across the observation-deletion checks the threshold ranges from 13.4 to 22.9 minutes. With half the available activity susceptible it rises to 42.1 minutes. A later 80-minute readout is stricter for a fading signal. [Pulse calculation](results/pulses.csv) · [Thresholds](results/pulse_limits.csv)

### 3. A short trigger can still work if the effect lasts or spreads through the network

I relaxed two assumptions separately.

- **Lasting effect.** A signal with a five-minute decay half-life can fit if it produces a persistent functional change. One fitted example gives half the neurons access to this pathway, a downstream recovery half-time of 60 minutes and an onset rate equivalent to a 2.8-minute half-time at peak drive in the absence of recovery. The rate is a requirement calculated from the endpoint. Human data have yet to establish it. [Recovery scenarios](results/recovery.csv)
- **Several critical contacts.** As a stress test, I used the 76% human tau detection fraction and ten independent critical contacts per neuron. Under the best reversible five-minute pulse, a model where any one affected contact is sufficient can reach 21.2 points. Requiring at least three lowers the maximum to 0.43 points. Restricting availability to the postsynaptic side alone gives 12.8 points even with the one-contact rule. These examples show how strongly the inference depends on connections between synapses and firing. The number of critical contacts and the threshold are assumptions. [Contact calculations](results/contacts.csv)

## What observation would discriminate between the explanations?

I calibrated three illustrative histories to the same 14.92-point difference at 60 minutes. The table shows simulated **additional** loss with tau present. Only the last column was set from the observed activity contrast.

| Explanation | 5 min | 15 min | 30 min | 60 min |
|---|---:|---:|---:|---:|
| Existing tau permits a direct response | 3.28 | 7.96 | 11.93 | 14.92 |
| Sustained new tau state | 0.45 | 2.99 | 7.87 | 14.92 |
| Brief tau signal, lasting consequence | 17.51 | 22.63 | 20.71 | 14.92 |

Early measurements would distinguish these example curves. Alternative response times can also imitate one another. The stronger evidence would be a change in **endogenous tau at affected synapses before activity changes**, followed by preserved function when that specific state is selectively prevented while ordinary tau function and amyloid exposure stay the same.

Timing of that comparison matters. In a virtual experiment I removed the induced tau action at minute 15. At minute 60 the predicted additional losses were 14.92 points under pre-existing susceptibility, 0.37 with the sustained state and 13.46 after the brief trigger. **A late intervention could miss an earlier causal event.** Blocking the induced action from the start distinguished both conversion models from pre-existing susceptibility by construction. [Time courses](results/matched.csv) · [Virtual intervention](results/interruption.csv)

**Verdict.** Local toxic conversion survives the timing test. The human data establish quick tau modification, localization and sensitivity to supplied tau separately. The available measurements still cannot identify the particular harmful state or tell us whether the early response instead used ordinary tau already present.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

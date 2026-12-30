# What persists after synaptic recovery?

**Restoring connections and old memories** · [Explore the network experiment](../restoration/lab.html) · [Results and biological evidence](../restoration/README.md)

[Offline lab](lab.html) · [Methods and reproducible code](METHODS.md) · [Previous synaptic study](../synaptic/README.md)

**A temporary disruption can leave a lasting memory problem in all three simulations. The evidence does not establish that a temporary episode causes permanent damage in people with Alzheimer’s disease.** Even recovering one measure of synaptic function leaves open whether the original contacts, network organization and ability to form memories have recovered.

The most informative comparison came from dividing memories into three groups. Test what was learned **before, during and after** the disruption. A gap confined to material presented during the episode can survive full recovery of learning ability. That finding alone would be weak evidence for continuing injury.

## 1. How the three mechanisms recover

We imposed the same temporary reduction in synaptic function on the [previously studied biological trajectories](../synaptic/METHODS.md). It peaked at month 6 and reached zero at month 12. Free and antibody-bound amyloid and plaque were identical in the paired comparisons. Recovery here means that the initiating disruption has ended. Any downstream injury can persist.

The three hypotheses assign different consequences to the same event.

- **Irreversible synapse loss.** Some connections are lost. The remaining synapses can work normally again, while the missing connections reduce the circuit’s capacity.
- **Persistent network disruption.** The contacts remain, but their learned strengths or coordination have changed. The default simulation restores the earlier organization slowly, with a 24-month half-life. A separate setting allows the network change to persist indefinitely.
- **Hidden tau injury.** Synaptic dysfunction alters a mixed response, then tau in two connected regions. The difference in regional tau can subside even as injury from earlier exposure remains. We also let that injury heal as a sensitivity check.

For a fair comparison of shape we gave every mechanism **the same remaining deficit at month 18**. Each percentage below uses that deficit as its denominator. Higher values mean greater residual impairment. Zero would mean full recovery. These are simulated relative effects, without a conversion to percentages of brain tissue, synapses or patient benefit.

| Assumption | Month 12 | Month 18 | Month 24 | Month 36 | Month 60 |
|---|---:|---:|---:|---:|---:|
| Immediate permanent loss | 100% | 100% | 100% | 100% | 100% |
| Network recovery, 24-month half-life | 119% | 100% | 84% | **59%** | 30% |
| Accumulated injury from tau | 62% | 100% | 114% | **119%** | 120% |
| Delayed permanent loss fitted to mimic tau | 66% | 100% | 117% | 129% | 132% |
| Tau injury that can heal, 24-month half-life | 69% | 100% | 99% | 75% | 38% |

The apparent separation depends on the assumptions. Delayed structural loss can look like tau injury. Recovering tau injury can look like network repair. A network change with a half-life of 158 months shrinks by less than 10% over two years. No finite follow-up can exclude sufficiently slow recovery.

**Why late scans can mislead.** In the 14 paired settings, local and connected tau differences peaked around months 10 and 12. At month 36 their medians had fallen to 0.7% and 2.3% of their own peaks, while the accumulated tau-related deficit had grown. Those values describe simulated differences between trajectories. They cannot be read as observed tau PET changes or evidence that human tau pathology clears that quickly.

**Why a second episode did not resolve the question.** We compared one 12-month disruption, a shorter episode with twice the peak and two separated episodes of equal total exposure. Once the modeled biological responses settle, the cumulative tau and synaptic effects are exactly proportional for any of these inputs. The [derivation](METHODS.md) shows why. With unknown clinical scaling, a terminal cognitive score cannot distinguish them. With the earlier fitted weights left unchanged the median long-run gaps were 0.034 and 0.018 CDR-SB points respectively for the synaptic and tau-based clinical models. These magnitudes depend on the assumed disruption size. [Trajectory results](results/paths.json)

## 2. Can the circuit still learn after recovery?

We built a separate 128-unit associative memory. It learns binary patterns and attempts to reconstruct them from partial, noisy cues. We tuned each injury mechanism on 48 simulated networks to yield an approximately 10 percentage point reduction in recall of previously stored patterns at month 18. We then tested 192 new networks. Each comparison uses the same network without injury as a control.

| Model at month 18 | Drop in prior pattern accuracy | Drop in newly learned pattern accuracy |
|---|---:|---:|
| Permanently deleted connections | 10.0 pp | 14.5 pp |
| Old weights scrambled, new learning intact | 9.9 pp | −1.8 pp |
| Tau-linked loss of active units | 10.5 pp | 12.1 pp |
| Scrambling also affects new weights | 9.9 pp | 14.5 pp |
| Physically present connections completely silent | 10.0 pp | 14.5 pp |

The small improvement in the second row can arise from reduced interference in this particular network. Its magnitude has no clinical interpretation. The mapping from tau injury to silenced units is an illustrative hypothesis. Other mappings could produce other results.

Three observations matter.

1. **Old and new learning can separate.** A circuit can retain an altered memory of the past while learning new information well. That distinction disappears when the disruption also corrupts new learning.
2. **Silence and deletion can be indistinguishable.** A zero contribution to the network equations gives exactly the same recall whether the edge is absent or present and silent. Functional testing alone cannot count physical contacts.
3. **Poor encoding can masquerade as permanent damage.** In a separate control we halved encoding strength only for items presented during the episode. Later recall for those items dropped 36.0 percentage points. Items learned before and after the disruption showed no deficit. The network retained its capacity, but the original information was weakly stored. The size of this effect depends on memory load and cue quality.

[Network assumptions and sensitivity](METHODS.md) · [All recall scores](results/memory.json)

## 3. Can we identify the cause from repeated cognitive tests?

We supplied a classifier with three possible curve families, leaving the true cause hidden. It could fit a different amplitude for each curve. For every schedule and noise setting, 4,200 simulated trajectories per family were tested. Each trajectory is synthetic.

| Assessments in months | Noise SD 10% of month-18 gap | Noise SD 25% | Noise SD 100% |
|---|---:|---:|---:|
| 18, 36 | 62.1% | 49.6% | 38.2% |
| 18, 24, 30, 36, 42 | 66.6% | 52.9% | 39.1% |
| **12, 15, 18, 24, 36** | **81.6%** | **65.2%** | **44.0%** |
| 12, 15, 18, 24, 36, 60 | 87.5% | 70.8% | 47.5% |

With the same five visits, including the recovery period helped more than starting six months later. Chance accuracy under equal class weights is 33.3%. The 10% noise case is optimistic. Relative to the earlier median 0.034-point modeled gap it would require an error SD near 0.0034 CDR-SB points. The previous [trial estimates](../mechanisms/visits.csv) have far larger uncertainty. This exercise cannot give clinical diagnostic accuracy or power.

**The hardest failure was a missing explanation.** At the five recovery visits with 10% noise, the classifier recognized immediate structural loss in only 54.9% of its simulations. When we generated delayed structural loss deliberately fitted to resemble tau injury, it labeled 99.9% of those cases as tau injury. It had no delayed-loss option. This is a counterexample to trusting a good match when an important alternative is missing. [Confusion matrices](results/discrimination.json)

## 4. What human and animal evidence supports

**Reversible cognitive effects in people.** The [Generation prevention trials, Tariot et al., Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC11567862/) involved cognitively unimpaired APOE ε4 carriers receiving the BACE inhibitor umibecestat or placebo. The treatment-minus-placebo difference in mean RBANS cognitive change was −2.8 points at the last on-treatment assessment and −0.5 points after washout. The visit samples differed. In participants with paired changes, the former treatment group improved by 0.9 points while the placebo group declined by 1.4 points over a median interval of 3.5 months. The difference in changes was **+2.3 points** with an approximate 95% interval of +0.94 to +3.66, recalculated from [published group summaries](observations.csv). That supports a reversible component. The trial studied a different compound and population and did not verify recovery of synaptic structure or function. Follow-up selection matters.

**Synaptic density and tau can diverge.** In [Vanderlinden et al., Figure 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC11848342/), 21 of 30 people with amnestic mild cognitive impairment had repeat imaging about 25 months later. SV2A PET binding, a proxy for presynaptic density, fell by 5.6–7.2% across six regions. Tau PET rose in Braak III–VI. The changes in I–II were statistically uncertain, yet higher starting tau in those two regions was associated with greater subsequent SV2A decline. This illustrates why an unchanged later tau scan cannot exclude earlier tau-related injury. The study did not observe a confirmed episode and recovery.

**Recovery is possible in experimental systems.** In [Shankar et al., Figure 1](https://sabatini.hms.harvard.edu/sites/g/files/omnuum4056/files/sabatinilab/files/2007_shankar_jnsci.pdf#page=3), mean dendritic spine density in rat hippocampal slices was 0.26 spines/μm after an amyloid oligomer exposure, 0.60 five days after removal and 0.75 in time-matched controls. Different groups were measured. Recovered counts cannot tell whether the same connections were restored. [Balducci et al., Figure 3A](https://pmc.ncbi.nlm.nih.gov/articles/PMC2836680/) detected impaired object recognition in mice at 24 hours and no detectable group difference at day 10. With seven animals per group, that later result does not establish equivalence. [Oddo et al.](https://pubmed.ncbi.nlm.nih.gov/15294141/) found that earlier and more advanced tau pathology responded differently to amyloid removal in a transgenic mouse model. None of these studies establishes that a temporary episode causes permanent tau injury in humans.

## 5. What would distinguish the mechanisms in people?

The informative study would follow the same people through an observed episode and subsequent recovery. It would record prior cognitive trajectory, medication changes, acute illness and other factors that can change performance. It would distinguish recovery of synaptic function from disappearance of symptoms.

| Observation after the episode | Explanation it would support | Remaining ambiguity |
|---|---|---|
| Density proxy remains low, new learning is impaired and an independent functional measure recovers | Loss of functional contacts | Reduced SV2A expression or persistently silent synapses could mimic contact loss |
| Density proxy is stable, network coordination is abnormal and new learning improves before old recall | Prolonged network disruption | Earlier damage or weak original encoding could also affect old recall |
| Regional tau rises during or soon after the episode and cumulative tau predicts later deterioration | Tau-linked injury | Tau could precede the episode or accompany delayed structural damage |
| Deficit is confined to material introduced during the episode | Temporary encoding failure | Earlier memory quality, attention and testing conditions need comparison |

Simultaneous measurement is feasible in principle. A [seven-person study in Alzheimer’s disease](https://pmc.ncbi.nlm.nih.gov/articles/PMC7866464/) combined tau PET, SV2A PET and magnetoencephalography. The signals were related, so no single modality uniquely identifies one mechanism. Repeated assessments around recovery, followed by separate tests of old and new learning, would provide a stronger comparison than a single late cognitive score.

These experiments generate hypotheses for independent clinical evaluation. They cannot establish an individual prognosis or guide treatment.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

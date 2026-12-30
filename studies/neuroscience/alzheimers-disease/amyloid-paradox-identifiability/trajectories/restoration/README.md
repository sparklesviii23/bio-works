# Can restoring synaptic density bring back an old memory?

[Open the offline lab](lab.html) · [Methods and reproducibility](METHODS.md) · [Network results](results/networks.csv) · [Earlier study on persistent injury](../recovery/README.md)

**A count of restored contacts cannot tell us which cells reconnected or what they remember.** In this simulation, old memories sometimes became accessible through different connections. That worked when surviving connections carried enough information to estimate how the new pairs should influence one another. Putting every old pair back with unrelated strengths actually impaired recall.

The most important qualification concerns **where information was stored**. When the original wiring was independent of learning, restoring it conveyed no information about the memories. When learning determined which cells connected, supplying the original wiring diagram brought back a great deal of information even with uniform strengths. A density measurement cannot distinguish these two cases.

This study isolates memory retrieval after hypothetical damage. It uses no patient-level data and makes no prediction of clinical benefit or of the reversibility of Alzheimer’s disease. All percentages in the experimental sections describe simulated outcomes.

## 1. Recovering a count, a partner and a learned relationship

We stored 11 patterns in each of 192 networks. We tested recall before loss, after loss and after replacement using identical partial cues. A cue revealed 64 of 128 details. We scored only the other 64. Nothing learned during testing. The artificial network has 3,840 undirected contacts, leaving room to connect different pairs.

Here is what happened when half the contacts were removed at random. All replacement strategies below restored the original contact count. The “old pairs” column includes surviving connections. The final column is stringent because a single wrong detail disqualifies a cue.

| Condition | Contact count relative to baseline | Old pairs present | Hidden details correct | Cues with all 64 correct |
|---|---:|---:|---:|---:|
| Before damage | 100% | 100% | 98.78% | 58.9% |
| Damaged | 50% | 50% | 93.19% | 3.8% |
| Same partners, initially silent | 100% | 100% | 93.19% | 3.8% |
| Same partners, unrelated strengths | 100% | 100% | 83.12% | <0.1% |
| Same partners, inferred strengths | 100% | 100% | 95.75% | 14.3% |
| All replacements use new partners, inferred strengths | 100% | 50% | 95.73% | 14.2% |
| Random available pairs, inferred strengths | 100% | 65.4% | 95.81% | 14.2% |
| Same partners, exact original strengths supplied | 100% | 100% | 98.78% | 58.9% |

**The cleanest comparison held both the partners and the set of strengths constant.** Placing the original strengths back on the correct pairs returned the network to baseline by construction. Permuting those same values among the restored pairs gave 83.32% accuracy, a 15.46 percentage point difference. The two versions have identical topology, weight distribution and total squared strength. They communicate different information.

**What a reconstruction without an old wiring map could do.** A global algorithm estimated missing strengths from the surviving weights and a known model of how 11 patterns were stored. It saw neither the old patterns nor test cues. Filling uniformly among available pairs brought accuracy up by 2.62 points compared with leaving the damage alone (paired 95% Monte Carlo interval +2.48 to +2.76). Random filling incidentally restored about 31% of lost pairs. Permuting the algorithm’s own estimates among replacements removed the benefit, reducing accuracy by 10.13 points relative to correctly placed estimates.

**Why different partners could work.** Suppose a cue activates cells that used to participate in an association. Several of them can still provide evidence about what another cell should do. A different set of contacts can transmit the same evidence. In our main model the original graph was sampled independently of the memories. After random loss, missing old pairs and never-connected pairs therefore have the same expected usefulness. The mean advantage of old over entirely new replacement pairs was 0.02 points (paired simulation interval −0.09 to +0.13). This similarity follows from the model’s symmetry. It cannot establish that real biological partners are interchangeable.

## 2. Did previously lost memories actually return?

We tracked **the same items** across phases. An item counted as accessible if at least two of three different cues produced at least 90% accuracy. This is a chosen criterion, so we also report continuous scores and exact recall. Out of 2,112 simulated memories, 2,103 met this criterion before damage.

With random placement and the global estimator at its default strength, the results were as follows.

| Contacts removed | Initially accessible items that failed after loss | These items passing again | Other initially accessible items newly failing after repair | Accuracy on a fourth cue among the originally failed items, before → after repair |
|---|---:|---:|---:|---:|
| 50% | 306 | 255 | 39 | 90.3% → 93.7% |
| 75% | 1,917 | 64 | 150 | 83.2% → 80.9% |
| 100% | 2,103 | 0 | 0 | 50.0% → 50.0% |

A fourth, independently chosen cue was held out from the pass/fail decision. It tested the same old patterns using a different subset of details. This guards against mistaking a lucky cue for reliable recovery. The fourth cue may overlap earlier ones. No answers were supplied during repair.

Three cautions change how these numbers should be read.

* **Near-complete recall differs from exact recall.** At 50% loss, mean accuracy returned to 95.81%, yet only 14.2% of cues were error free. The same repair fixed 956 of 1,219 individual cue failures and created 150 new ones among previously successful probes. Each item contributes three cue trials, so these counts are dependent.
* **A stronger reminder can mimic improvement.** Without changing any damaged weights at 50% loss, revealing 96 instead of 32 details improved accuracy on the same 32 always-hidden details from 88.74% to 94.87%. The gain disappears when the weaker cue returns. The test itself does not change this network.
* **New learning can coexist with poor old recall.** After 50% loss and unrelated strengths on the original pairs, old accuracy was 83.12%. The network then scored 97.39% on four newly stored patterns while old accuracy fell to 75.59%. All present contacts could learn again in this branch. Reduced competition from old associations can make new learning easier in this model.

## 3. What determines whether repair helps?

**Which information survives.** At equal 50% contact loss in 96 additional networks, hidden detail accuracy averaged 93.3% after random removal, 83.1% when losses clustered around a subset of cells, and 68.7% when the strongest absolute weights were removed. Randomly placed inferred connections yielded 96.0%, 84.3% and 65.2% respectively. In the clustered case, about 29% of cells had no surviving connection. A predictor cannot infer a disconnected cell’s independent hidden values from other cells alone.

**How the missing strengths are estimated.** In the main experiment, the agreement between predicted and ideal replacement weights, measured by cosine similarity, fell from 0.864 at 50% loss to 0.450 at 75%. In a separate 128-network comparison at 50% loss, inferring from shared neighbors alone decreased accuracy by 2.25 points. The global fit increased it by 2.77 points. Even positively correlated predictions can repeat the same errors already present in the network. The global rule has privileged knowledge of the storage model. Assuming only six underlying patterns when eleven were stored reduced accuracy to 88.6% in the sensitivity panel, below 93.3% without repair.

**How strongly predictions influence recall.** We followed up the apparent reversal at 75% damage on fresh networks. Full-strength global predictions hurt accuracy by 2.49 points (paired simulation interval −2.71 to −2.26). Using one-eighth of the estimated strength gave a small gain of 0.39 points (+0.30 to +0.48). These were exploratory comparisons across six settings. The loss level at which a particular algorithm fails cannot define a biological point of no return.

**Whether past learning is written into the wiring.** In a separate experiment, every individual weight was discarded. With uniform strengths and a common inhibitory background, restoring a random pre-learning graph yielded 50.0% accuracy. Restoring a graph that had selected pairs by similarity across the old memories yielded 99.6%. An independent graph of the same size scored 49.9%. In this deliberately strong counterexample, access to the original graph supplies a copy of memory information. The experiment does not show how a lost wiring map could be recovered.

There is one rigorous limiting case. If the hidden details were independent, all informative weights and structural traces are gone, and there is no informative record elsewhere, no algorithm can infer those bits above chance on average. Many histories fit the same remaining observations. Poor performance by one repair algorithm at partial loss falls short of showing that all information has disappeared.

## 4. What has been observed biologically?

The studies below constrain different parts of the hypothesis. No study here measures the complete sequence from identified cell pairs through loss, verified restoration of those pairs and strengths, and recovery of the same old memories in humans.

* **Regrowth after amyloid-related loss.** [Bhembre et al., Figure 4](https://doi.org/10.1002/alz.70829) repeatedly imaged mouse dendrites. Surviving spines enlarged and new spine formation increased at one week after amyloid-β oligomer exposure. This leaves the identity and function of the new partners unresolved.
* **Normal counts with altered locations.** In a mouse stress model, [Moda-Sava et al., Figure 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC6785189/#F2) reported normalization of prefrontal spine density, even though 51.7% of the lost spines lacked a replacement within 2 μm. Location alone cannot establish the presynaptic partner. This was a different disease context.
* **Retention through structural turnover.** [Lin et al.](https://pubmed.ncbi.nlm.nih.gov/42594194/) reported preservation of memories and associated hippocampal representations during extensive synaptic remodeling in a mouse hibernation model. A subset of specialized contacts survived. This supports studying selective preservation and cannot show that erased information returned.
* **Retrieval of an earlier association.** [Roy et al., Figures 1–3](https://pmc.ncbi.nlm.nih.gov/articles/PMC4847731/) showed that activation of learning-tagged cells could elicit conditioned behavior in early Alzheimer-model mice. Targeted strengthening also restored spine density on tagged cells and improved subsequent recall using natural cues. The study did not compare equal-density repairs of different partner identity.
* **Assistance can improve recall without a detectable count difference.** In young transgenic mice, [Guglielmo et al., Figures 2–3](https://pmc.ncbi.nlm.nih.gov/articles/PMC12658379/) observed discrimination scores of 0.018 versus 0.242 during a recall comparison with seven animals per group. Tagged-cell spine density did not differ significantly between transgenic groups (p = 0.61). Spine morphology differed. A small nonsignificant comparison cannot establish equivalent densities, and assisted testing cannot establish lasting recovery.
* **Human limits.** [Vanderlinden et al.](https://pubmed.ncbi.nlm.nih.gov/39732507/) followed 21 people with amnestic mild cognitive impairment for two years. Change in a presynaptic PET signal was associated with cognitive change. PET does not identify individual synaptic partners or their learned strengths. A [23-participant Alzheimer’s pilot trial](https://pubmed.ncbi.nlm.nih.gov/38273408/) detected no treatment difference in that signal or cognition at 24 weeks, so it could not test what happens after confirmed restoration. In a separate [clinical memory study](https://pubmed.ncbi.nlm.nih.gov/27672033/), participants with Alzheimer’s disease showed less benefit from cues than other dementia groups in immediate testing. A model with perfectly encoded random patterns omits a major possible source of clinical impairment.

## 5. The most informative next comparison

Follow items whose initial learning was documented before decline. Preserve separate sets for unassisted recall, cue-assisted testing and explicit retraining. Avoid revealing answers on the untrained set. At a later visit, use different cues, track false recognitions and compare with entirely new learning. Record regional synaptic imaging, memory-specific patterns of brain activity, tau burden and measures of neuronal loss alongside these tests.

| Observation | Interpretation to investigate | Main ambiguity |
|---|---|---|
| Strong cues help only while present | A surviving trace needs help to be accessed | Cues may allow guessing or reconstruction |
| Untrained old items improve across cues and at later visits | More reliable access to pre-existing information | Compensation elsewhere can produce the same behavior |
| New learning improves but old items stay impaired | Renewed learning capacity with inaccessible old associations | Some old items may never have been learned well |
| Only explicitly retrained items improve | Relearning could account for the change | Retraining could also reactivate an existing trace |
| Synaptic marker rises while item recall stays flat | A regional count proxy is insufficient to predict recovery | Marker biology, location and ongoing injury remain unresolved |

The strongest direct validation would also require longitudinal observations of the same identified partners, their functional influence and memory-specific activity. Clinical evaluation would be needed before drawing any conclusion about recovery in patients.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

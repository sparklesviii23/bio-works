# Can a PS-tagged synapse still be saved?

**[INFERRED BOUND] Takeaway — Some PS-tagged spines are still active. Hiding the tag before microglia arrive can preserve spine density and electrical activity in mouse cultures. No public dataset I could verify shows an already impaired, tagged contact regaining transmission because engulfment was blocked.**

[INFERRED BOUND] Phosphatidylserine (PS) can appear on the outside of a stressed synapse, where it can be recognized by cells that remove material. There are three separate questions. Is the tagged structure still there? Does it transmit signals? Did blocking removal allow that same contact to regain a function it had lost? Different experiments answer parts of these questions.

[Methods and reproduction](METHODS.md) · [PS-masking workbooks](development/README.md) · [Live-image analysis](imaging/README.md) · [Injury controls](injury/README.md) · [Earlier stall analysis](../README.md)

## 1. Can a PS-positive spine still show activity?

[OBSERVED NEURON/PRECLINICAL] **Yes, by a calcium measure.** In [Rueda-Carrasco et al., Fig. 2F](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) and the [author correction](https://pmc.ncbi.nlm.nih.gov/articles/PMC11377753/), **97/157 PS-positive spines (61.8%)** showed at least one calcium transient in a minute 48 hours after an amyloid challenge. The corresponding count was **60/126 (47.6%)** in PS-negative spines. The direction held in each of three experimental blocks. These spines were classified at the time of imaging. [Workbook](data/2E-F.xlsx) · [Counts by experiment](results/ps_activity.csv)

![The five locations marked by the authors and corresponding green fluorescence traces](figures/live_field.png)

[INFERRED BOUND] The raw PS and calcium channels both aligned with the published movie without a spatial shift. All five marked regions fluctuate. Among 35 additional pairs matched for green brightness in the raw image in the same field, PS-bright locations had large green changes in 16.46 seconds per minute versus 2.74 at dimmer locations. These are measurements of rendered fluorescence in one field, without a documented blockade or a later fate check. A calcium fluctuation can reflect abnormal excitation or activity shared with the dendrite. [Image analysis and controls](imaging/README.md)

## 2. Do structures with strong PS signals survive?

[OBSERVED NEURON/PRECLINICAL] In the [Gobbo et al. source data](https://doi.org/10.7488/ds/8077), I followed 1,831 mouse spines exposed to amyloid-containing human brain extract. I called a rise in PS probe signal “high” if it exceeded the 90th percentile of the two-hour changes in amyloid-depleted controls from the same extract batch. Among those high-signal spines, **543/910 (59.7%) were still visible at 24 hours**, compared with **658/921 (71.4%)** of the others. Microglial engulfment was not experimentally blocked. [Individual sites](results/ps_sites.csv) · [Study](https://pmc.ncbi.nlm.nih.gov/articles/PMC13032744/)

[INFERRED BOUND] High signal increased risk without determining fate. Within slices, the high-signal group had lower retention in all 11 mice with both strata, by 24.4 percentage points on average. The pooled gap is smaller because mice contributed different numbers of sites. Using the control 75th or 95th percentile left 61.8% or 58.3% of high-signal spines visible. One mouse contributed 370 of 910 high-signal spines. Dropping each mouse and recomputing the cutoffs gave retention from 54.4% to 62.1%. These cutoffs identify relative signal changes. They have no validated meaning as a binary PS diagnosis. [Thresholds](results/ps_survival.csv) · [Matching](results/ps_matched.csv) · [Omission checks](results/ps_reclassify.csv)

[INFERRED BOUND] **No calcium or electrical readout can be linked to these 910 sites.** The calcium experiment used different slices. In this unblocked group, anywhere from zero to 543 could have been both present and functional at 24 hours. The records cannot tell how many were impaired initially, recovered later or would have benefited from blockade.

## 3. What happened when researchers masked PS?

[OBSERVED NEURON/PRECLINICAL] The closest direct comparison is [Scott-Hewitt et al., Figs. 2A–D](https://pmc.ncbi.nlm.nih.gov/articles/PMC7429741/). They masked exposed PS on mouse neurons with annexin V, washed away excess annexin V, then added microglia for 24 hours. No amyloid was added. Whole-cell recordings measured miniature excitatory postsynaptic currents (mEPSCs), spontaneous electrical events summed across inputs to a neuron.

| Microglia | Measurement | Unmasked | PS masked | Relative change |
|---|---|---:|---:|---:|
| Wild type | Spines per µm | 0.452 | 0.585 | +29.3% |
| Wild type | Electrical events per second | 1.576 | 2.860 | +81.5% |
| TREM2 deficient | Spines per µm | 0.696 | 0.627 | −9.8% |
| TREM2 deficient | Electrical events per second | 2.042 | 2.049 | +0.3% |

![Dendrite measurements and single-neuron electrical event rates under PS masking](figures/culture.png)

[INFERRED BOUND] This supports a role for PS recognition in remodeling. **The intervention preceded microglial exposure.** The archive has no prior loss of function at an identified PS-positive spine followed by recovery. Separate dendrite and whole-cell columns cannot say which contacts produced the extra electrical events. The neuron-only reference also combines values labeled differently in a second workbook. I excluded that reference from the contrasts above. Missing culture identifiers prevent a reliable experiment-level confidence interval. [Original workbook](development/sources/EMBJ-39-e105380-s003.xlsx) · [Extracted values](results/mask_cells.csv) · [Replication and clustering checks](development/README.md)

[IN-SILICO SIMULATION] **Why both readouts still leave room for silent structures.** Scale unmasked density and electrical event frequency to one each. Assume equal dendritic length across conditions. The masked culture then has 1.293 density units and 1.815 event units. If all extra contacts are silent, the original inputs could produce 1.815 times as many events. If every contact contributes equally, each could produce 1.404 times as many. Both examples exactly reproduce the means. This is a demonstration of ambiguity, with no estimate of release rates at individual sites. [Calculations](results/same_means.csv)

## 4. In an amyloid model, did masking restore normal activity?

[OBSERVED NEURON/PRECLINICAL] In [Rueda-Carrasco et al., Figs. 2G–K](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/), annexin V was added at the same time as amyloid. I re-extracted **2,524 spine measurements** at 0, 24 and 48 hours. The table averages the three experimental medians at each time. PS-labeled spots were counted in separately fixed fields.

| Culture | Baseline events/min | 24 h | 48 h | PS spots per 100 µm² at 48 h |
|---|---:|---:|---:|---:|
| Neurons alone | 1.00 | 7.67 | 17.00 | 4.62 |
| With microglia | 1.83 | 7.17 | 1.00 | 1.01 |
| With microglia and PS masked | 5.83 | 9.00 | 19.33 | 4.62 |

![Activity distributions in three independent blocks and PS spot density at 48 hours](figures/amyloid.png)

[INFERRED BOUND] **Activity remained elevated under masking.** Because baselines differed, I compared each arm’s full 48-hour event distribution with its own starting distribution. The average distance was 14.07 events/min with masking versus 1.28 without, larger with masking in all three blocks. A separate high-activity rule gave the same direction. The exact pooled percentages differed from the plotted summary, as documented in the [audit](results/high_activity_audit.csv). [Recalculated blocks](results/calcium_blocks.csv) · [Sensitivity analysis](results/calcium_comparison.csv)

[INFERRED BOUND] Changes in the composition of surviving spines could also move the population average. A PS spot can represent a fragment. A return toward baseline could reflect removal of hyperactive sites or normalization in survivors. The data lack the continuous spine identifiers needed to distinguish these possibilities.

## 5. How well does the result transfer to other settings?

[INFERRED BOUND] **Amyloid and a phagocytic receptor.** I digitized 104 plotted points from [Wu et al., Fig. 4](https://www.thno.org/v16p1238.htm#F4). Among amyloid-challenged mice with versus without Mertk deletion, apparent engulfment was about 6.4% vs 11.0%, paired synaptic markers 78.8% vs 39.1% of the wild-type reference, and hippocampal electrical event frequency 4.04 vs 1.66 Hz. Amplitude was similar. This is compatible with functional preservation at the group level. The deletion was already present, PS was never measured on those specific contacts, and MERTK has other roles. These are graph estimates. [Source figure](data/wu_fig4.jpg) · [Coordinates](results/wu_coordinates.csv) · [Four-group comparisons](results/wu_contrasts.csv)

[OBSERVED NEURON/PRECLINICAL] **Longer-term masking.** [Kurematsu et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC9195048/) tracked fewer disappearing spines in mouse olfactory bulb under persistent PS masking. Separate dentate recordings showed longer intervals between electrical events despite more protrusions. [Graph readings and limitations](development/README.md)

[OBSERVED NEURON/PRECLINICAL] **Injury.** In [Shi et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC8626497/), myeloid MERTK deletion before ischemia was accompanied by more paired synaptic markers and better neurological recovery. The [injury reanalysis](injury/README.md) uses 1,385 source measurements. Behavior, synaptic transmission and the fate of a PS-positive contact are distinct outcomes.

## What would settle the question?

[INFERRED BOUND] The decisive comparison would start **after the same intact spine has exposed PS and lost a previously measured evoked response**. Randomly interrupt engulfment or leave it intact under the same injury conditions. Verify that uptake falls, then check whether the original presynaptic partner still contacts the spine and whether stimulus-evoked transmission returns and persists after washout. Count replacements, residual material and unresolved identities separately.

[INFERRED BOUND] More durable recovery at those original contacts would support rescue. More visible material with unchanged transmission would favor delayed clearance. With the verified records available here, the fraction rescued after impairment remains unidentified. **The 59.7% structural retention and 81.5% rise in electrical event frequency cannot be combined into a recovery probability.**

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../../README.md#study-index)

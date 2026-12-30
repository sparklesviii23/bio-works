# Why saving a synapse may not save a memory

**[INFERRED PHYSICAL BOUND] Takeaway — A brain connection can survive, fire too much and still fail to carry its old message. The strongest new lead is a local calcium-sensitive switch involving ANO3 and ITPR1. Its link to amyloid and tau remains open.**

[INFERRED PHYSICAL BOUND] Imagine trying to repair a phone call. It matters whether the line still exists, whether it carries noise, and whether it connects the right people. The experiments answer different parts of those questions. They do not yet show the entire sequence in one living human synapse.

[Open the offline lab](lab.html) · [Methods and reproducibility](METHODS.md) · [Molecular evidence](molecular/README.md) · [Adult brain analysis](adult/README.md) · [Trials and MRI](clinical/README.md)

## Decision table

| Evidence | Question | Decision | Measurement that would change the decision |
|---|---|---|---|
| [INFERRED PHYSICAL BOUND] | 1 · Does exon 3 protect 2N4R? | A real charge difference and a suggestive human activity contrast. A universal protective effect fails across species. | Activity-matched 1N4R and 2N4R, local tau, phosphorylation per tau and current in the same preparations. |
| [INFERRED PHYSICAL BOUND] | 2 · Does a calcium pulse expose phosphatidylserine (PS)? | A local ANO3–ITPR1 route is plausible. The proposed acute amyloid step and its threshold remain unmeasured. | Local calcium and surface PS in the missing amyloid-by-ANO3 comparison. |
| [INFERRED PHYSICAL BOUND] | 3 · Does preventing clearance restore function? | More surviving structures can coexist with too much activity. Same-contact recovery remains unproven. | Track a previously transmitting contact through stress, rescue and subsequent evoked responses. |
| [IN-SILICO SIMULATION] | 4 · Is 75% loss irreversible? | Only in some storage models. The tested response marker failed a strong shuffle control. | Test restoration with unseen cues, matched lesion burden and independent physiological measures. |
| [INFERRED PHYSICAL BOUND] | 5 · Do resilient brains turn down pruning? | No uniform reduction across six microglia-enriched RNA signals at comparable pathology. Some neuronal subtypes are selectively scarce. | Synaptic complement fragments and internalized synaptic cargo per available synapse in the same donors. |
| [INFERRED PHYSICAL BOUND] | 6 · Can one model explain all drugs and reveal a treatment ceiling? | A common accounting framework permits the observations. A single fixed efficacy fails. MRI composition and a universal ceiling remain unidentified. | Link clinical change, free targets, tissue water, inflammation and synaptic markers within each participant, including after withdrawal. |

## 1–2. The molecular connection worth testing

[OBSERVED HUMAN SINGLE-CELL/TISSUE] In [Buchholz et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/), the digitized fraction of spontaneously calcium-active cells was **63.71% versus 49.56%** in control and exposed 1N4R groups and **55.98% versus 59.30%** with 2N4R. The experiment measured cultures after exposure. It supplied no within-spine calcium surge, no matching pretreatment record and no observation of those same cells exposing PS.

[INFERRED PHYSICAL BOUND] The [article text](https://onlinelibrary.wiley.com/doi/full/10.1002/alz.14403) describes a mild nonsignificant reduction for 2N4R, while the [digitized bars](molecular/data/cultures.csv) suggest a small increase. Neither establishes improvement. The 17.47-point contrast in losses becomes a 9.74-point exposed-group contrast under a flat response to baseline, with approximate 95% interval −1.90 to 21.37. The extra 29 residues contribute roughly −3.96 elementary charges at pH 7.4. The Fyn SH3 structures resolve contacts in a shared segment. Neither fact establishes less kinase access, less synaptic tau or weaker downstream coupling. Those three models give identical downstream curves when their products agree. [Structure, binding, H1/H2 and matched-baseline checks](molecular/README.md)

[OBSERVED MOUSE/FLY EXPERIMENT] In [flies](https://pmc.ncbi.nlm.nih.gov/articles/PMC9655709/), a 2N4R learning advantage depended on the training comparison and coincided with markedly lower 2N4R protein. A [preliminary mouse add-back comparison](https://pmc.ncbi.nlm.nih.gov/articles/PMC10960270/) reported the opposite susceptibility order at three hours using spine counts. Neither test duplicates the human assay.

[OBSERVED HUMAN SINGLE-CELL/TISSUE] A [2026 Shroff et al. preprint](https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/) reports that reducing ANO3 roughly halved synaptic PS exposure in human neuron–astrocyte cultures. Reducing ANO6 did not lower it. A separate 72-hour amyloid comparison increased PS. In its source workbook, ANO3–ITPR1 clusters had more Annexin association than solitary ANO3 in nine fields from just three wells. The study has not established that ANO3 mediates the amyloid response.

[INFERRED PHYSICAL BOUND] In [four culture units](molecular/results/localization.csv), the mean localization signal on the receiving side of the synapse was 14.4 times the sending side for endogenous ANO3 and 24.6 times for ITPR1. These image measurements help locate a candidate switch. They cannot establish its speed or prove that ANO3 itself moves lipids.

[IN-SILICO SIMULATION] In a fast ANO6-like comparison model, a single two-minute pulse at 2 µM exposes 41.7% of the modeled PS pool. Splitting the same calcium exposure across 120 one-second pulses gives a peak of only 6.0% at a four-minute recovery half-time. At a 15-minute half-time the repeated pulses reach 16.2%. **Pulse spacing matters.** The 10% recognition line is hypothetical. The earlier one-in-3,020 loss estimate is conditional rate arithmetic, separate from a molecular commitment threshold. [Pulse trains](molecular/results/pulse_trains.csv) · [Loss calculation](results/episode_clock.csv)

![Molecular evidence, pulse timing, mouse activity and the simulated intervention trade-off](figures/01_synapse.png)

## 3. Keeping a contact versus restoring useful transmission

[OBSERVED MOUSE/FLY EXPERIMENT] The headline percentages belong to separate experiments.

| [OBSERVED MOUSE/FLY EXPERIMENT] Source | Result | Limit |
|---|---|---|
| [Scott-Hewitt et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC7429741/) | PS masking with wild-type microglia coincided with +56.7% mushroom-shaped spine density, +29.3% total density and +81.5% miniature electrical event rate. The event-rate change with TREM2-deficient microglia was +0.3%. | Developmental coculture without amyloid. Counts and whole-cell rates are different endpoints. |
| [Rueda-Carrasco et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) | 97 of 157 PS-positive spines had a calcium transient in a minute. In separate masking recordings, all three blocks showed higher baseline-adjusted 48-hour mean activity with masking. | 2,524 measurements, three blocks. A calcium transient cannot tell which spine was engulfed. |
| [Gobbo et al.](https://doi.org/10.7488/ds/8077) | Among 1,831 challenged sites, 543/910 with high PS signal and 658/921 others remained visible at 24 hours. | Different preparations supplied functional data. Visibility alone cannot establish recovery. |

[INFERRED PHYSICAL BOUND] The average within-slice high-minus-other retention difference was −24.4 percentage points across 11 informative mice (mouse bootstrap interval −33.9 to −15.3). The 48-hour masking contrast was +15.09 events/min after subtracting the baseline imbalance, with only three independent blocks. Selective removal of hyperactive inputs is one explanation. A direct activity change with no retention gain fits the same mean. [Mouse fate](results/mouse_fate.csv) · [Baseline checks](results/mask_contrasts.csv) · [Counterexamples](results/activity_twins.csv)

[IN-SILICO SIMULATION] **The circuit misses one direction.** After scaling event rates to the 24-hour masked result, the [48-hour prediction](results/mouse_holdouts.csv) was +14.40 events/min with masking, close to the observed +14.06. Without masking the model predicted +0.95 while the measurement was −1.03. A floor at zero excess activity prevents this version from capturing suppression below baseline.

[IN-SILICO SIMULATION] A fixed policy applied to 1,024 paired parameter draws gives the following challenge results. A success requires **more healthy contacts and no higher excess activity** at 48 hours relative to the same unmodified circuit. Percentages describe the chosen parameter ranges.

| [IN-SILICO SIMULATION] Strategy | Healthy contacts, reference run | Excess activity, reference run | Dual success in sweep |
|---|---:|---:|---:|
| Unmodified | 46.0% | 0.061 | Reference |
| Broad recognition blockade | 49.0% | 0.915 | 6.3% |
| Amyloid reduction | 62.6% | 0.075 | 95.3% |
| Inhibitory brake plus selective sparing | 57.8% | 0.000 | 100% |
| Lower scrambling and faster inward flipping | 47.5% | 0.388 | 14.9% |
| Brake alone | 54.9% | 0.000 | 100% |
| Combination | 71.3% | 0.000 | 100% |

[IN-SILICO SIMULATION] **The apparent winner benefits from its assumptions.** The brake directly reduces excess and helps hyperactive contacts recover. Removing the selective component still wins the binary test. With imperfect targeting, variable braking and up to 28% loss of useful transmission, dual success falls to 55.7%. After a brief challenge, sustained activity requires a sufficiently strong additional source of amyloid in this model. [Policy sweep](results/circuit_uncertainty.csv) · [Collateral effects](results/off_target.csv) · [Feedback](results/feedback_stability.csv)

## 4. Where the old information can survive

[OBSERVED MOUSE/FLY EXPERIMENT] In [Roy et al., Figure 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC4847731/), approximate model-mouse freezing rose from 9.5% to 27.0% during engram stimulation. A later natural-cue test remained impaired. The [digitized bars](results/roy_freezing.csv) distinguish temporary access from durable recovery.

[IN-SILICO SIMULATION] The earlier saved item counts reproduce 255/306 recoveries at 50% loss and 64/1,917 at 75%. Blind regrowth lowered 50%-loss accuracy from 93.2% to 83.1%. In the new HCP-structured networks, **at the same 75% functional loss**, previously inaccessible items recovered in 97.3% of silent-template trials, 82.0% with a correctly aligned second copy, 14.7% with an excitability tag and 2.3% with two-step reconstruction. These substrates retain unequal amounts of information. The silent-template case assumes many missing functional contacts still exist physically. [Earlier denominators](results/earlier_memory.csv) · [All networks](results/memory.csv)

[IN-SILICO SIMULATION] With broad recognition blockade, activity-dependent release advanced the 75% crossing from model year 19.92 to 17.50. Across 94 paired runs reaching the boundary by year 40 in both scenarios, the median advance was 1.83 model years. The assumed rate, initial state and storage rule control that result. The proposed cue-response stability marker scored AUROC 0.757 on held-out HCP networks versus 0.746 after within-network shuffling. It does not justify an EEG, MRI or personal recoverability cutoff. [Spread sweep](results/spread_sweep.csv) · [Held-out marker tests](results/marker_tests.csv)

![Recall experiments and sensitivity of spread to activity](figures/02_memory.png)

## 5. Adult human falsification

[INFERRED PHYSICAL BOUND] GTEx showed a lower exon 3 junction share in hippocampus than cerebellum (2.78% vs 5.70%, 156 pairs). The 1N share also fell. These junctions cannot phase full 1N4R molecules. Among 82 SEA-AD middle temporal donors, some excitatory, PV and SST subtypes became relatively scarcer with pathology. Broad class tests were inconclusive. The [adult analysis](adult/README.md) also tests 248 Mayo autopsies and the 30 Dallas participants with eligible serial tau PET.

[INFERRED PHYSICAL BOUND] **A new lead with a real failure test.** Using 20 donors to rank baseline expression and 62 different donors to estimate relative decline, ANO3 ranked highest in the positive direction across 18 signals and 34 subtypes (rank association 0.446, nominal p = 0.0116). The adjusted q was 0.209. The donor bootstrap interval was −0.099 to +0.589. The medial entorhinal association was weaker. [Split test](adult/results/subtype_prediction.csv) · [Bootstrap](adult/results/split_bootstrap.csv)

[INFERRED PHYSICAL BOUND] With high pathology and Braak V, 10 without versus 15 with dementia had an adjusted Micro-PVM engulfment RNA ratio of **0.992 (0.879–1.119)**. C3 alone was higher, 1.27×, with q = 0.118. RNA cannot determine where cleaved complement was deposited. Micro-PVM includes perivascular macrophages. [Resilience comparisons](adult/results/sea_resilience.csv)

![Human synaptic PS, adult RNA, splicing and resilience](figures/03_tissue.png)

## 6. Can one mechanism explain the clinical trials?

[OBSERVED HUMAN TRIAL] [CLARITY](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144) showed 0.172 CDR-SB points less worsening at week 27 and 0.451 at week 79. Both groups declined. [Donanemab](https://pmc.ncbi.nlm.nih.gov/articles/PMC10352931/) showed 28.9% slowing on that scale overall and 36.0% in the lower-tau population. These percentages have different denominators.

[IN-SILICO SIMULATION] The coupled model calibrates a single susceptible share at week 79. A proportional readout predicts **0.170** at week 27, while a two-year lag gives **0.071**. Both fall inside the marginal interval 0.049–0.294. The proportional law largely determines the early prediction once calibrated. Applying the same 27.1% to other antibodies misses ENGAGE and both GRADUATE intervals. [Clinical tests](clinical/README.md) · [Transfer failures](results/antibody_transfer.csv)

[OBSERVED HUMAN TRIAL] [Umibecestat](https://pmc.ncbi.nlm.nih.gov/articles/PMC11567862/) showed a 2.5-point relative RBANS disadvantage at week 13. Within-person improvement after stopping exceeded placebo by 2.3 points. [Gosuranemab](https://pmc.ncbi.nlm.nih.gov/articles/PMC10724064/) reduced free N-terminal CSF tau by 92.6% in the highest arm while rounded CDR-SB change was 1.85 in both arms. Bepranemab slowed regional PET accumulation without meeting the primary clinical endpoint. [Trial-specific qualifications, including posdinemab, atabecestat and verubecestat](clinical/README.md)

[INFERRED PHYSICAL BOUND] Lecanemab showed 4.077 mL more whole-brain volume loss than placebo at week 79. A single MRI total constrains the sum of five terms. Four [exact decompositions](results/identical_endpoints.csv) reproduce that total and the clinical gap while assigning −0.612 to +5.096 mL to neural loss. They demonstrate ambiguity and do not estimate the true range. Available visits differ across all six drugs. There is no basis here to certify shrinkage as harmless.

[INFERRED PHYSICAL BOUND] **Conditional ceiling.** If the first intervention prevents fraction S, the second addresses fraction A of the remainder with efficacy E and independent cost C, the total is S + (1 − S)AE − C. For fixed A and C, the maximum occurs at E = 1. Starting at 0.451/1.663, exceeding 36% requires preventing more than **12.2% of the residual worsening** with zero cost, or **16.3%** with a three-percentage-point cost. The trials do not identify A or C.

[IN-SILICO SIMULATION] The favorable reference combination gives 40.0% slowing. Only 691 of 1,024 shared draws fit the reference with a physical susceptible fraction. After allowing incomplete reserve and costs, median modeled slowing was 27.4%, with 5th–95th percentiles 21.8–37.9%. Just 55 of 691 scenarios exceeded 36%. The results depend on the chosen parameter ranges and cannot give odds of clinical success. [Combination draws](results/combo_sweep.csv) · [Memory-dependent alternatives](results/memory_limited_combo.csv)

![Human trial constraints and the combination ceiling](figures/04_trials.png)

## The most discriminating experiment

[INFERRED PHYSICAL BOUND] Compare baseline-matched human 1N4R and 2N4R neurons with and without amyloid and with intact versus reduced ANO3. Include matched tau abundance, an ANO6 comparator and a no-microglia condition. Link the same spine’s local calcium, PS, molecular changes, evoked transmission and subsequent fate. Follow recovery after the insult ends. Predefine successful rescue as durable return of evoked transmission without excessive spontaneous firing.

[INFERRED PHYSICAL BOUND] If the amyloid-specific rise in PS disappears when ANO3 is reduced while the upstream disturbance persists, the proposed switch gains support. If baseline PS falls equally in every group and amyloid still adds the same excess, ANO3 does not explain that increment. If the labeled contact persists but stays silent or overactive, the intervention preserved structure without restoring normal signaling.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

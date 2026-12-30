# Can we verify one permanent loss per 3,020 stalls?

**[INFERRED BOUND] Takeaway — The calculation checks out. The biological rate remains unknown. Some quiet spines showed activity again, and blocking microglial activity changed how many spines disappeared. The experiments cannot tell us how many working connections were saved.**

[INFERRED BOUND] A spine can go quiet, resume activity, then disappear. Counting every disappearance a day later as the outcome of that first quiet spell would give the wrong answer. No public record I could verify followed a confirmed amyloid-induced transmission failure continuously through its first recovery or irreversible loss while also measuring and manipulating microglial engulfment.

[Methods, sources and reproduction](METHODS.md) · [Individual cases](results/quiet_cases.csv) · [All calcium trajectories](results/trajectories.csv) · [Mouse learning](activity/README.md) · [Contact and depletion](contact/README.md) · [Amyloid and TREM2](microglia/README.md) · [Original model](../README.md)

## 1. Which number survives the check?

[OBSERVED HUMAN TISSUE] The original human input was a **6% decline in hippocampal SV2A tracer uptake over about two years** in 21 people with amnestic mild cognitive impairment. This is a regional signal. [Vanderlinden et al., Fig. 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC11848342/) · [Tracer limitations](../LIVING.md)

[IN-SILICO SIMULATION] I independently rebuilt the probability from the yearly flows of recovery and loss. Assuming proportional marker loss, no replacement, 65% of log decline mediated by stalls, 1% stalled occupancy and a one-hour recovery half-time gives **0.02011 permanent exits and 60.761 recoveries per surviving contact-year**. The fraction of exits that are permanent is **0.033085%, or 1 in 3,022.5**. With the same human input, changing only the recovery half-time to 15 minutes or 24 hours gives about **1 in 12,087** or **1 in 127**. [Parameter sweep](results/rate_rebuilt.csv)

[INFERRED BOUND] The 1-in-3,020 estimate depends on those assumptions. Neither a one-hour challenge nor a two-year scan supplies the duration of a stall. Even with perfect classification and independent episodes, a true rate of 1 in 3,020 would require **9,046 completed episodes** for a 95% chance of seeing at least one permanent exit. That is a detection threshold. Estimating the probability precisely would require many more events. [Rare-event calculation](results/rare_event_design.csv)

## 2. What happened to individual amyloid-exposed spines?

[OBSERVED NEURON/PRECLINICAL] [Gobbo et al., Figs. 3–7 and S7](https://pmc.ncbi.nlm.nih.gov/articles/PMC13032744/) recorded spontaneous calcium events in mouse hippocampal slice cultures before and two hours after adding human Alzheimer brain extract. They scored structural survival at 24 hours under continued exposure. Aβ+ denotes mock-depleted extract. Aβ− denotes amyloid-immunodepleted extract. The [public archive](https://doi.org/10.7488/ds/8077) supplies individual event counts or rates and structural annotations. Original microscopy images are available by request. These are mouse contacts.

[OBSERVED NEURON/PRECLINICAL] **In the first recording made two hours after exposure began**, 14 initially active Aβ+ spines in the main experiment had zero events. Eleven had a second recording in that session. **All 11 had events again**, including five that the structural table later marked absent. The 11 came from six mice. The same return occurred in 5/5 similarly measured Aβ− spines. Even before treatment, 4/387 initially positive sites with another baseline recording went to zero. [Counts](results/counts.csv) · [Repeat controls](results/repeat_controls.csv)

![All 14 amyloid-exposed spines with a zero first recording and their later records](figures/histories.png)

[OBSERVED NEURON/PRECLINICAL] **Across all available recordings at the two-hour visit**, just three Aβ+ spines in the main experiment had zero mean activity. Each had only one usable recording. The same definition gave the following counts among sites with positive baseline activity. “Absent” uses the structural file as published.

| Experiment and condition | Eligible sites | Zero at 2 h | Present at 24 h among zeros | Absent | Unscored |
|---|---:|---:|---:|---:|---:|
| Main, Aβ+ | 793 | 3 | 2 | 1 | 0 |
| Main, Aβ− | 701 | 10 | 6 | 1 | 3 |
| Second, vehicle, Aβ+ | 728 | 0 | — | — | — |
| Second, vehicle, Aβ− | 482 | 2 | 1 | 1 | 0 |
| Wild-type check, Aβ+ | 133 | 0 | — | — | — |

[OBSERVED NEURON/PRECLINICAL] **The follow-up files conflict.** Of 675 entries in the 24-hour activity supplement, 667 match the main table on animal, slice and region identifier and agree on both early rates. Of those, 143 have positive activity at 24 hours despite an “absent” structural annotation. Even requiring identical experiment dates leaves 133 conflicts. Four of the five apparent losses after a repeat signal are among them. The one positive 24-hour record for the three Aβ+ session zeros has different dates across files. [Full linkage audit](results/s7_audit.csv)

[INFERRED BOUND] **No Aβ+ session-zero case has a clean, date-matched functional follow-up in the main experiment.** There is no basis for treating missing activity as continued silence. The structural files alone say 1/3 absent, versus 280/790 among those with detectable activity. Neither fraction measures irreversible failure during one stall. The data also miss stalls occurring between recordings.

### Did a large drop in activity predict loss?

[OBSERVED NEURON/PRECLINICAL] Broadening the definition to a decline of at least half gives **17/55 absent vs 264/738** among other active-at-baseline sites in the main Aβ+ group. In the separate Aβ+ vehicle cohort it gives **7/26 vs 264/702**. Of the 38 retained main-cohort sites after a large drop, 12 have a date-matched 24-hour activity record. All 12 show some activity, 11 improved from two hours, and only two reached baseline. The 12 are a selected subset.

![Animal-level differences in 24-hour absence after calcium changes or a phosphatidylserine increase](figures/associations.png)

[INFERRED BOUND] Within slices and weighting mice equally, a large drop changed the estimated absence risk by **−3.9 percentage points** (95% mouse bootstrap interval −14.8 to +7.7) and **−11.5 points** (−35.1 to +15.5). These data do not establish protection or excess risk. Giving the activity supplement priority shifts the first estimate to **+1.8 points**. With adjustment for initial activity and astrocyte proximity, the estimates are +3.0 and −7.8 points, both with intervals spanning zero. An *increase* in activity predicted more disappearance in the second cohort. [Animal comparisons](results/paired.csv) · [Adjusted analysis](results/adjusted.csv)

[INFERRED BOUND] **A surface marker of damage predicted disappearance more consistently.** In a separate set of 1,831 Aβ+ spine records, above-median increases in phosphatidylserine probe signal within a slice predicted **16.5 points more loss** (10.3 to 23.0). The difference was positive in 11/12 mice. It was −0.06 points in Aβ− slices. Only five mice supplied both treatments, and the paired difference between effects was positive in all five (two-sided sign-flip p = .0625). This signal can precede structural disappearance. It cannot identify which cell removed the spine or whether the spine could recover. These records have no matching calcium histories. [Individual mice](results/paired_animals.csv)

[INFERRED BOUND] **[Follow-up on PS masking and functional recovery](ps_recovery/README.md)** — Some tagged spines still have detectable calcium signals. Blocking PS recognition before microglial exposure changed spine density and electrical event frequency in culture. Whether individual, already impaired contacts resumed transmission remains unresolved. [Live-field traces](ps_recovery/figures/live_field.png) · [Study comparison](ps_recovery/METHODS.md)

## 3. An independent test with actual calcium traces

[OBSERVED NEURON/PRECLINICAL] I also reanalyzed [Li et al.'s raw single-spine traces](https://doi.org/10.5281/zenodo.20301802) from [mouse learning](https://pmc.ncbi.nlm.nih.gov/articles/PMC13378561/). Among 111 sites whose tone response changed from positive to nonpositive, **47 were positive again two days later, 46 remained nonpositive and 18 were absent**. Among 130 that stayed positive, 18 were absent. Five of the first 18 absent locations were occupied again at the next visit. [Site histories](activity/observations.csv)

[INFERRED BOUND] The absence difference was +2.4 points (mouse bootstrap interval −9.1 to +13.1). Reallocating outcomes within dendrites produced 43–55 positive returns in the middle 95% of draws. The observed 47 is ordinary under that control. A tone response crossing zero can reflect noise. Later occupancy cannot establish identity. This is a useful check on the measurement, with no amyloid challenge. [Controls and sensitivity](activity/README.md)

## 4. Did microglia cause failure or clear debris?

[INFERRED BOUND] **Microglia influence remodeling. The key unresolved issue is whether an observed removal costs the circuit a contact that could have worked again.** Three kinds of evidence give different information.

[OBSERVED NEURON/PRECLINICAL] **Timing.** In [Weinhard et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC5964317/#Fig6), the published timelines show 31 contacted spines. Digitization places all seven disappearance marks outside apparent contact, roughly 3–130 minutes after the last contact ended. In [Hristovska et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC9586953/#Fig7), 40/68 spines had higher calcium frequency during contact. A different [live-imaging study](https://pubmed.ncbi.nlm.nih.gov/36906076/) documented microglia taking up spine-head protrusions after stress. These studies measure different endpoints. [Timing and contact audit](contact/README.md)

[INFERRED BOUND] **Randomized intervention.** In [Cangalaya et al., Fig. 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC7470825/#fig3), six mice per arm were randomized to microglial depletion or control. After direct laser injury, depletion reduced the change in loss by **6.56 points** (exact p = .0065, Holm-adjusted .058) and the change in formation by **5.08 points** (adjusted .026). Loss minus gain changed by −1.47 points (adjusted p = 1). The broad intervention altered turnover. The measures do not establish net preservation of functional synapses. This was focal injury, without an amyloid challenge. [Results across 924 assignments and 12 comparisons](contact/results/depletion_effects.csv)

![Mouse changes after depletion and two possible explanations for identical post-treatment disappearance](figures/intervention.png)

[IN-SILICO SIMULATION] **Why counts cannot settle the question.** The post-treatment arm means were 9.13% absent in controls and 2.80% after depletion. Both are exactly reproduced if depletion prevents failures and all failed structures disappear. They are also reproduced if the same 9.13% fail in both arms but only 30.6% of failures disappear after depletion. The two examples differ by **6.33 functioning contacts per 100** in the depleted group. This uses post-treatment means alone, whereas the randomized change analysis above includes each mouse’s baseline. [Numerical examples](results/same_observations.csv)

[OBSERVED NEURON/PRECLINICAL] **Amyloid-specific perturbations.** [Hong et al., Figs. 3–4](https://pmc.ncbi.nlm.nih.gov/articles/PMC5094372/) reported preserved hippocampal potentiation with C1q blockade and less structural loss with CR3 deletion in separate experiments. In [Rueda-Carrasco et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) with the [author correction](https://pmc.ncbi.nlm.nih.gov/articles/PMC11377753/), the amyloid-model paired-marker density was 0.818 of its respective control with common TREM2 and 0.953 with impaired TREM2. Separate cultures with impaired TREM2 had more calcium transients at 48 hours (mean of experimental medians 8.00 vs 1.25/min). These experiments involved hyperactivity. [Reanalysis of 15 workbooks](microglia/README.md)

[INFERRED BOUND] Effects on spine formation and network activity suggest that microglia do more than clear debris in these settings. A claim that microglia killed these recoverable, quiet contacts also goes beyond the evidence. Blocking recognition can leave damaged structures visible, change network activity or preserve viable connections. The experiments provide no common identifier across these endpoints.

[OBSERVED HUMAN TISSUE] [Taddei et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC10562992/) found more mature synaptic puncta inside microglia in dementia than in resilient brains (13.3% vs 2.6%). Autopsy provides one time point. [Human tissue audit](../PRUNING.md)

## 5. What would distinguish the mechanisms?

[INFERRED BOUND] Follow both sides of the same identified contact with repeated evoked transmission measurements. Establish that each stall starts while the structure is intact. Record the order of recovery, damage signals, complement deposition, microglial contact, internalization and structural disappearance. Test function again after removing the insult. Track replacements separately and censor unresolved identities.

[INFERRED BOUND] A randomized, selective interruption of engulfment **after the stall begins** would be decisive if it increases sustained recovery of evoked transmission at the original contacts under comparable injury. Persistence of nonfunctional material with unchanged functional failure would instead favor delayed clearance. Both mechanisms may operate. Predefine the follow-up horizon, report durable absence at that horizon, and count only the first exit of each verified episode when estimating the original probability.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../README.md#study-index)

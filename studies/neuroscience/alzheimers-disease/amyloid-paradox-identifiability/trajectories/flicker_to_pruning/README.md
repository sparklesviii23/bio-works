# Can an hour of quiet activity lead to years of synapse loss?

**[INFERRED BOUND] Takeaway — Repeated interruptions could cost the brain connections even if almost every interruption ends in recovery. The human data cannot tell us how often that happens or whether glia cause the loss.**

[INFERRED BOUND] Think of two ways to keep a connection working. A quiet one can start firing again. A working one can avoid permanent damage. Both can help a person lose abilities more slowly. **The clearest sign of recovery would be a rapid loss of function when the harmful exposure returns, while the same connections remain present.** That requires paired measurements of function, structure and exposure.

[Methods and code index](METHODS.md) · [Trial data](TRIAL.md) · [Glial evidence and source reanalysis](PRUNING.md) · [Living cohorts and treatment gap](LIVING.md) · [Paired measurement plan](PREDICTIONS.md)

## 1. What happens in the first hour?

[OBSERVED NEURON/PRECLINICAL] After an hour of amyloid oligomer exposure, spontaneous calcium activity in human-derived neurons fell from **62.21% to 46.25%** with tau and from **58.92% to 57.88%** without it. Reintroducing 1N4R tau restored strong susceptibility in a separate experiment. Imaging followed indicator staining. The investigators did not follow individual contacts through recovery. [Buchholz et al., §2.13 and Figs. 4–5](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) · [Digitized means](data/activity.csv)

[INFERRED BOUND] The 14.92 percentage point difference between the two drops is **93.47% of the wild-type drop**. That is a comparison of group means. It cannot say that 93.47% of stalled synapses contain 1N4R, that 1N4R was already parked at each affected synapse, or that removing amyloid would wake them. A neuronal calcium readout can also change through excitability or network effects. [Calculation](results/activity_target.csv)

![Separate measurements of neuronal activity, glial uptake and human tissue](figures/evidence.png)

[OBSERVED NEURON/PRECLINICAL] In [Tzioras et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC10518633/), cultured human microglia took up isolated synaptic material within minutes. Reanalysis of the [source archive](https://doi.org/10.7488/ds/7492) found a higher uptake index for Alzheimer material at 60 minutes in **10 of 11** paired donors. In [Hong et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC5094372/), mice showed complement-sensitive loss of paired synaptic puncta by 72 hours after an acute challenge. In another model, glia preferentially removed **hyperactive** spines. [Rueda-Carrasco et al., Fig. 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) · [Timing and contradictory findings](PRUNING.md)

[INFERRED BOUND] These are different preparations. Timing uptake of already detached material misses the crucial step of selecting a living contact. Neither the 60-minute uptake signal nor the 72-hour group difference gives a human removal rate per quiet synapse.

### How rare could a permanent event be?

[OBSERVED HUMAN TISSUE] In 21 people with amnestic mild cognitive impairment rescanned after about two years, hippocampal SV2A tracer uptake relative to reference fell by **6.0%**. The regional changes spanned 5.6–7.2%. [Vanderlinden et al., Fig. 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC11848342/) · [Measurement limitations](LIVING.md)

[IN-SILICO SIMULATION] Suppose that decline directly tracks contacts, 65% of its log rate comes from stalls, 1% of surviving contacts are stalled at a time, and an isolated stall has a one-hour recovery half-time. At equilibrium this requires only **about one permanent exit per 3,020 stalls**. The high frequency of interruptions compensates for the small risk each time. These are illustrative assumptions. The culture experiment supplies none of the last three quantities.

[INFERRED BOUND] **[Independent single-spine check](verification/README.md)** — The arithmetic reproduces the scenario. The public longitudinal records show returns of calcium activity and later structural disappearances, but cannot estimate a human first-stall loss probability. [Case histories](verification/figures/histories.png) · [Microglial depletion analysis](verification/contact/README.md)

[INFERRED BOUND] **A month-six benefit cannot come from the original one-hour stalls still waiting to wake up in this model.** With a one-hour recovery half-time, fewer than one in 16 million initial stalls remains continuously stalled a day later, even without exposure relief. What can change for months is how often contacts fall silent again and how many survive those episodes. [First-stall and repeated-entry calculation](results/first_spell.csv)

[INFERRED BOUND] A stricter test asks whether recognition, complement progression and engulfment must all finish before activity recovers. With the above numbers, a fixed serial process lasting more than **11.6 hours** would finish too rarely even if every stalled contact were eligible. Three independent exponential steps could average up to **19.4 hours each** because a small fraction would finish very quickly. Longer-lived tags or commitment before engulfment change the test. [Derivation](METHODS.md#can-tagging-finish-in-time) · [Sensitivity table](results/tag_race.csv)

## 2. Which explanation survives the human trial?

[OBSERVED HUMAN TRIAL] In CLARITY AD both groups worsened. The placebo-minus-lecanemab difference in change on the Clinical Dementia Rating Sum of Boxes (CDR-SB) was **0.172 points at week 27** and **0.451 at week 79**. The first scheduled repeat cerebrospinal fluid (CSF) sample was at week 53. The neurogranin gaps at weeks 53 and 77 were 63.27 and 89.66 pg/mL. [FDA Tables 2 and 6](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=131) · [PMDA Table 55](https://www.pmda.go.jp/files/000267068.pdf#page=75)

[INFERRED BOUND] No early CSF neurogranin or serial CLARITY CSF SNAP-25 or CSF GFAP contrasts were verified. The [full visit table](TRIAL.md) preserves these gaps and separates plasma GFAP and p-tau181 from CSF. Intermediate ADAS-Cog14 and plasma GFAP values are approximate graph readings.

[IN-SILICO SIMULATION] Every contact is active, stalled or permanently lost. All bridges allow additional damage from existing and growing tau burden. The reference fits below use all six CDR-SB, six ADAS-Cog14 and two CSF neurogranin contrasts, with an independent scale for each outcome. Neurogranin tracks the current rate of loss in this table.

| Bridge | What changes with lower toxic exposure | CDR-SB at 6 / 18 months | ADAS-Cog14 at 6 / 18 months | Largest error in working SEs |
|---|---|---:|---:|---:|
| 1. Recovery and glial prevention | Fewer stalls, existing stalls can recover, fewer reach glial removal | 0.194 / 0.423 | 0.774 / 1.690 | 0.98 |
| 2. Irreversible prevention | Fewer contacts enter an irreversible stall, none recover | 0.137 / 0.514 | 0.510 / 1.912 | 1.11 |
| 3. Intrinsic collapse | Stalls can recover but repeated stalls can also end in intrinsic failure | 0.194 / 0.423 | 0.774 / 1.690 | 0.98 |

![Observed clinical and CSF gaps against three reference bridges](figures/trial.png)

[IN-SILICO SIMULATION] Simply slowing removal of **already permanently silent** contacts while letting new ones fall silent at the same rate gives zero clinical benefit under an active-contact readout. Bridge 2 has to prevent entry into irreversible failure. At the opposite extreme, making the entire benefit come from a fast change in the stalled fraction gives 0.462 points by week 13 when anchored to the last visit, above the observed interval of −0.035 to 0.170. Slower relief weakens that objection. [Exit-only control](results/downstream_only.csv) · [Shape controls](results/shape_controls.csv) · [Full fits](results/fitted.csv)

[INFERRED BOUND] The apparent jump between months 9 and 12 and flattening thereafter are weak evidence of a change in mechanism. Accounting for actual week spacing, the slope difference was 0.086 points per 13 weeks. It ranges from 0.57 to 2.61 working SEs as assumed adjacent-visit correlation rises from 0 to 0.95. The real covariance is missing. ADAS-Cog14 has a different shape. [Calculation](results/bend.csv)

[IN-SILICO SIMULATION] **The marker assumption changes which model predicts omitted visits better.** With neurogranin tied to ongoing loss, bridge 1 has a smaller total squared standardized prediction error than bridge 2 (6.14 vs 10.04). With neurogranin tied to accumulated loss, bridge 2 has the smaller error (3.46 vs 5.69). Clinical prediction errors barely change. Only two CSF visits support this exercise. [Leave-one-visit-out results](results/validation.csv)

[INFERRED BOUND] Bridges 1 and 3 have identical observable trajectories when the same stalled-to-lost rate is assigned to different causes. More clinical visits cannot resolve that equality. A separate [intrinsic history model](results/fatigue.csv) also tracks the trial means. A glial response to damage can resemble glia causing damage.

[INFERRED BOUND] Under the prior proportional injury assumption, stopping new aggregate growth immediately while leaving existing tau harmful spares only **0.020** of the 0.172 points at week 27. The 0.14/year input is a [combined human aggregate replication estimate](https://pmc.ncbi.nlm.nih.gov/articles/PMC8555892/). This calculation leaves rapid soluble tau effects and removal of pre-existing toxicity open. [Recalculation](results/tau_arrest.csv)

## 3. Do stage and resilience break the tie?

[OBSERVED HUMAN TRIAL] The month-18 CDR-SB gaps were **0.354 with mild cognitive impairment and 0.621 with mild dementia**, with similar relative slowing (28% and 27%). The exploratory low versus intermediate/high baseline tau PET comparison gave 0.59 versus 0.49 points. [PMDA Table 51](https://www.pmda.go.jp/files/000267068.pdf#page=71) · [Charil et al., slide 14](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/ADPD-2024/Charil_ADPD2024_Presentation---3Mar2024_-final-secured.pdf?hash=f292ee1e-e4df-4038-94f4-8a0792453f0f#page=15)

[INFERRED BOUND] Neither comparison establishes superior preclinical efficacy or a Braak V–VI cutoff. Baseline PET strata, clinical stages and neuropathological stages differ. Applying the MCI fractional reduction to the mild dementia placebo change predicts 0.636 points, close to 0.621. The [AHEAD prevention study](https://clinicaltrials.gov/study/NCT04468659) addresses a distinct population. [Subgroup checks](results/stage_contrasts.csv)

[IN-SILICO SIMULATION] Increasing autonomous toxicity sevenfold reduced bridge 1’s absolute benefit only from 0.423 to 0.385. Adding fewer remaining contacts and less amyloid-sensitive injury reduced it to 0.086. A simulated preclinical population had the largest fraction of active decline averted but a smaller absolute gain of 0.153. A sharp late decline in response takes extra assumptions. [Stage scenarios](results/stages.csv)

[OBSERVED HUMAN TISSUE] In [Taddei et al., Figs. 1–4](https://pmc.ncbi.nlm.nih.gov/articles/PMC10562992/), mature synaptic density in visual cortex in dementia was 3.4 versus 5.6 × 10⁷ per expanded mm³ in resilient donors. The normalized microglial internalization index was 13.3% versus 2.6%, and the astrocytic index 17.2% versus 3.7%. The resilient group still had measurable uptake. Both III–IV groups lacked tangles in the sampled cortex. The broader groups included primary age-related tauopathy. [Tissue audit](PRUNING.md)

[INFERRED BOUND] **A quantitative mismatch matters.** With equal initial densities, a ten-year interval and no replacement, the observed density ratio of 0.607 requires an excess log loss of 0.0499/year. Even assuming the microglial index ratio directly scales chronic commitment, the reference susceptible rate predicts **0.851**, far less separation. Matching 0.607 needs about 31 years at that rate or a higher rate, different initial stocks or other damage. Treating glia as bystanders and varying intrinsic susceptibility can produce the same ratio. These are conditional cross-cohort tests. [Resilience calculations](results/resilience.csv)

## 4. What would distinguish recovery from prevention?

[OBSERVED HUMAN TRIAL] Among selected returnees in the separate phase 2 Study 201, the CDR-SB advantage was approximately 0.86 points at 18 months and 0.83 after 90 days off treatment. The groups continued to decline. Only 180 of 856 participants across all regimens entered the extension. [McDade et al., Fig. 7](https://pmc.ncbi.nlm.nih.gov/articles/PMC9768996/#Fig7) · [Selection and uncertainty](LIVING.md)

[IN-SILICO SIMULATION] With all curves anchored to 0.451 at week 79 and half of the modeled exposure relief disappearing every half-month, the gap after 90 days is **0.341 with recovery versus 0.467 with prevention alone**. Both preserve about 1.61 percentage points of modeled structural signal. A three-month relief half-life raises the recovery prediction to 0.431. These are alternative forecasts for the same starting advantage.

![Withdrawal forecasts and the dependence on assumed exposure decay](figures/withdrawal.png)

[INFERRED BOUND] The decisive comparison requires a measured return of toxic exposure. Under irreversible prevention, no faster subsequent loss than placebo and fixed clinical scaling, the 90-day gap must be at least **0.447** at the reference loss rate. Extra irreversible loss after stopping can also make a gap shrink. Its structural cost must be measured. A stable gap leaves open persistent biochemical relief. **No unique human washout curve follows from the available data.**

[INFERRED BOUND] The [paired readout plan](PREDICTIONS.md) gives visit-by-visit predictions and the conditions for rejecting each explanation. A functional measure alongside structural PET is central. CSF neurogranin, YWHAG:NPTX2, C1q and sTREM2 have no validated one-to-one mapping to lost synapses.

## Reproduce

From this directory, run `./run.sh` with the [pinned packages](requirements.txt) installed. The [methods](METHODS.md) give clean setup, optional source audits and all modeling assumptions. The main run uses local summaries and regenerates the tables, publication PNGs, vector SVGs and numerical tests offline. This is a research analysis of group data. It gives no individual treatment or dosing guidance.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

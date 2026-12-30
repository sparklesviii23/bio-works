# Does one switch control both warning signals?

[INFERRED PHYSICAL BOUND] **A brain cell has an electrical brake. It can also put a “remove me” signal on its connections.** ANO3 seems to help with both jobs in different experiments. If weakening the brake were the whole story, losing ANO3 should put **more** of that signal outside. Human nerve cells showed **less**.

**[INFERRED PHYSICAL BOUND] One-line takeaway — The simple brake-only explanation gets the direction wrong. A second route is likely, and a single ANO3–KCNT1 switch in Alzheimer’s disease remains unproven.**

[Offline explorer](lab.html) · [Four-arm experiment](EXPERIMENT.md) · [Methods](METHODS.md) · [Variant audit](variants/README.md) · [Structures](structure/README.md) · [Adult brains](atlas/README.md)

## Which explanation survives?

| Evidence | Hypothesis | Result |
|---|---|---|
| [INFERRED PHYSICAL BOUND] | **M1**. ANO3 changes surface lipid independently of KCNT1 | Viable for human synapses. Direct lipid transport, delivery, calcium microdomains and inward lipid return remain separable possibilities. A universal version with no electrical role misses the rat result. |
| [INFERRED PHYSICAL BOUND] | **M2**. ANO3 changes KCNT1, firing rises, calcium rises, and more lipid appears | Fails the direction of the human knockdown in this monotone chain. A reversal of the local calcium response, altered sampling or a different circuit could rescue a broader indirect mechanism. |
| [INFERRED PHYSICAL BOUND] | **M3**. ANO3 contributes to both braking and exposure | Accommodates both directions if the rat effect transfers. A model with two separate routes fits identically. The same protein contact is unnecessary to generate these data. |
| [INFERRED PHYSICAL BOUND] | **M4**. A different potassium current changes alongside lipid exposure | A serious alternative in a separate cell experiment. Its relevance to human excitatory synapses is unresolved. |

[INFERRED PHYSICAL BOUND] **The best working explanation is an ANO3-dependent lipid response with a context-dependent electrical effect.** M3 is the broadest fit to both preparations, with an extra fitted parameter. M1 and M3 remain tied for the human synaptic phenotype. No published comparison here jointly identifies the electrical effect, local calcium and surface lipid on the same living human synapse.

## 1. The crucial experiments used different cells and different proteins

[OBSERVED HUMAN SINGLE-CELL/TISSUE] The [Shroff et al. preprint, Fig. 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/) reports that reducing ANO3 roughly halved synaptic exposure of phosphatidylserine (PS) in human stem-cell-derived neurons. ANO6 reduction did not reproduce that decrease. A fresh [chart extraction](results/synapse.csv) gives a ratio near **0.56**. The assay measures fluorescence among active synaptosomes. The separate amyloid experiment is not an amyloid-by-ANO3-by-KCNT1 comparison.

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] In [Huang et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC4034143/), ANO3 loss in rat sensory neurons reduced sodium-dependent outward current at +60 mV from **68.78 to 24.36 pA/pF** (p = 0.001), widened spikes from **5.09 to 6.17 ms** (p = 0.0256) and lowered threshold by **3.11 mV** (p = 0.0007). Co-immunoprecipitation supports association. In transfected cells, tagged mouse ANO3 shifted the Slack sodium half-point from 75.74 to 45.00 mM. [Measurements](data/huang.csv)

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] The closest existing comparison is [Ousingsawat et al., Figs. 1–6](https://pmc.ncbi.nlm.nih.gov/articles/PMC11707858/). The same two ANO3 substitutions, **V561L and S651N**, gave approximately 21.5% basal PS-positive HEK cells versus 4.3% with wild-type ANO3. The paper detected no corresponding alteration of KCNT1 activation under its assay conditions. S651N impaired a different potassium current, SK4/KCNN4. Both variants had greater injury-dye uptake and reduced store-operated calcium entry. [Paired readouts](variants/results/paired_assays.csv)

[INFERRED PHYSICAL BOUND] These separate assays challenge a universal KCNT1 requirement. They lack a matched intracellular sodium curve and an equivalence test. Cell injury could inflate the apparent lipid signal. One Fig. 4C bar is inconsistent with its plotted points under the stated assumptions, so it was excluded from calibration. [Measurement audit](variants/README.md)

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] In [Shroff supplemental Table 4](https://pmc-oa-opendata.s3.amazonaws.com/PMC13344984.1/media-1.xlsx), mouse excitatory synaptosome RNA relative to cell bodies was enriched for Ano3 **1.86×** (q = 6.64 × 10⁻⁹), Kcnt1 **1.37×** (q = 3.83 × 10⁻⁸) and Kcnt2 **1.51×** (q = 9.44 × 10⁻⁵). Ano6 went the other way, **0.62×**. [Recalculation](results/synaptosomes.csv)

[INFERRED PHYSICAL BOUND] A shared compartment makes a local interaction possible. These bulk fractions cannot place both proteins in the same spine. Neither potassium gene appears in the [Table 8 screen subset](results/screen.csv). Absence from the screen gives no functional comparison.

## 2. Why equal grooves give different PS signals

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] The human forms came from [Kim et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC9611045/). [Bushell et al.](https://pubmed.ncbi.nlm.nih.gov/31477691/) studied TMEM16K, encoded by **ANO10**. The Shroff and Huang constructs include tags and loss-of-function perturbations. [Construct ledger](variants/data/constructs.csv)

| [OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] Human ANO3 form | Relative surface signal | Cells exposing PS | With GFP |
|---|---:|---:|---:|
| 1 · long | 0.46 | 23.5% | 2.2% |
| 2 · canonical Q9BYT9 | 0.10 | 2.8% | 0.9% |
| 3 · short | 0.45 | 10.3% | Unreported |

[INFERRED PHYSICAL BOUND] The forms share the final **835 residues**. Delivery explains part of form 2’s weak signal. Forms 1 and 3 differ by only 2.2% in the surface assay, yet the PS response differs **2.28-fold**. Per unit of surface signal the difference is **2.23-fold**. With a saturating detection model, the inferred effective activity ratio is **2.41**. An adverse 20% relative error in each of four readings leaves a ratio of 1.03. At 25% it can reverse. These are sensitivity scenarios. [Calculations](results/form_bounds.csv)

[IN-SILICO SIMULATION] With form 3 as the reference and the calcium sensor held equal, a common per-surface activity predicts **10.5%** for form 1 versus the observed 23.5%. Explaining the gap by the sensor alone requires a **2.41-fold** occupancy difference, possible only if form 3 starts at ≤41.5% occupancy. The sensor was unmeasured. An arbitrary gain per form can reproduce the split exactly but makes no independent prediction. [Form challenge](results/isoform_requirements.csv)

[INFERRED PHYSICAL BOUND] The leading unresolved difference is functional activity at the surface. The data cannot distinguish altered gate opening, membrane location, interacting proteins, calcium history or injury. The large change with a fluorescent tag argues for untagged rescues. [Shroff Tables 13–14](structure/README.md) implicate a 62-residue ANO3 loop in proximity to ITPR1. Two date-averaged estimates give a fitted clustering fraction of 14.06% versus 6.61% for the ANO1 loop and 6.26% for GFP. This supplies a separate calcium hypothesis.

[OBSERVED HUMAN GENETICS] Screening **776 ClinVar records**, UniProt and 24 curated reports yielded **330 distinct mappable changes**, including 306 missense changes and 12 pathogenic or likely pathogenic ClinVar protein changes. [ANO3 dystonia](https://pubmed.ncbi.nlm.nih.gov/23200863/) and [KCNT1 gain-of-function epilepsy](https://www.nature.com/articles/ng.2441) establish different disease associations. They do not establish an Alzheimer mechanism. [Catalog](variants/results/catalog.csv) · [All ClinVar dispositions](variants/results/clinvar.csv)

[INFERRED PHYSICAL BOUND] Coverage is incomplete for the entire published literature. The [2024 review](https://pmc.ncbi.nlm.nih.gov/articles/PMC10928356/) Appendix 2 workbook was inaccessible. Its Fig. 3 was inspected directly. Some reports omit substitutions and some [labels cannot be placed reliably](variants/data/unplaced.csv).

[IN-SILICO SIMULATION] Reference-site mapping on [predicted ANO3](https://alphafold.ebi.ac.uk/entry/Q9BYT9) puts V561, S651 and A599 **5.71, 3.59 and 4.95 Å** from the gate. The one low-response comparator, S116, has confidence 24.84/100. With only four measured substitutions, even perfect separation of three high versus one low gives one-sided p = 0.25. Across 260 missense sites, the clinical-label signal near the groove weakens from p = 0.0022, q = 0.0198 to **p = 0.130, q = 0.711** after matching membrane location and prediction confidence. [All distances](structure/results/variants.csv) · [Matched tests](structure/results/proximity.csv)

[OBSERVED 3D STRUCTURE] Six [human KCNT1 structures](https://pubmed.ncbi.nlm.nih.gov/37494189/) show 16.75–19.46 Å between opposite M354 backbone markers. Chicken [5U76](https://www.rcsb.org/structure/5U76) and [5U70](https://www.rcsb.org/structure/5U70) give 18.68 and 30.62 Å at M333. In the ANO6 comparator the gate separation changes from [4.50 Å](https://www.rcsb.org/structure/9O1M) to [13.78 Å](https://www.rcsb.org/structure/9O1N). None of these structures contains an ANO3–KCNT1 complex.

[INFERRED PHYSICAL BOUND] Distances to cytoplasmic or membrane surfaces and candidate trafficking motifs are geometric proxies. The specific interface distance remains missing for every variant. [Structural methods and map](structure/README.md) · [Molecular figure](figures/01_molecules.pdf)

## 3. Adult brains challenge the starting premise

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [ROSMAP PFC](https://compbio.mit.edu/ad_aging_brain/) yielded **1,027,282 excitatory nuclei from 405 people**, including **501,403** with both ANO3 and KCNT1 detected. The [SEA-AD multiregion release](https://github.com/AllenInstitute/SEA-AD_Multiregion_2026) supplied ten regions. Nine supported the planned subtype ranking. Hippocampus contributed to disease-expression tests.

[INFERRED PHYSICAL BOUND] Matching RNA depth within donor and subtype moved the expected joint count from 475,241 to **501,775**. Mean donor excess fell from +2.398 to **−0.022 percentage points** (95% interval −0.053 to +0.009, p = 0.169, q = 0.344). In the steepest-decline third the residual was −0.057 points (q = 0.0136), with no AD interaction (q = 0.935). Pvalb and Sst excesses were −0.004 and −0.021 points (q = 0.944 and 0.676). [Co-detection](atlas/results/codetection.csv)

[INFERRED PHYSICAL BOUND] There **is** positive co-variation of donor-average RNA in ROSMAP PFC after quality and batch controls (r = +0.370, q = 4.47 × 10⁻¹³). Across vulnerable cell types in the same region the correlation is −0.007 (p = 0.988, q = 1). Eight of nine SEA-AD regional subtype correlations were negative, with shared donors. Across 13 [GTEx v10](https://gtexportal.org/home/) regional medians, r = −0.027 (p = 0.929, q = 0.957). These analyses use different units.

[INFERRED PHYSICAL BOUND] **None of 33 planned KCNT1 comparisons passed BH correction** (31 estimable). Across 527 donor–region observations from 84 SEA-AD donors, a half-unit increase in pathology score gave the following excitatory estimates. [All regional raw p and q](atlas/results/primary.csv) · [Pooled results](atlas/results/pooled.csv)

| [INFERRED PHYSICAL BOUND] Measure | Fold change | 95% interval | p | q |
|---|---:|---:|---:|---:|
| ANO3 | 0.963 | 0.920–1.009 | 0.114 | 0.330 |
| KCNT1 | 0.969 | 0.915–1.027 | 0.291 | 0.519 |
| KCNT1 relative to ANO3 | 1.006 | 0.925–1.095 | 0.883 | 0.946 |

[INFERRED PHYSICAL BOUND] **The earlier ANO3 finding depends on the panel.** Inferior temporal r = +0.610 reproduces in the original combined L2/3 IT, Pvalb and Sst group. Within L2/3 IT it is +0.467 (p = 0.216) and across all excitatory groups +0.063 (p = 0.772). ITPR1 also loses its uniformly negative pattern. Human autopsy proportions cannot date which cells died first. Among 11 versus 13 people with high pathology and Braak V, excitatory KCNT1 in those without versus with dementia was 0.951× (p = 0.55, q = 0.991).

[OBSERVED HUMAN SINGLE-CELL/TISSUE] In [Mathys et al. Table 8](https://www.nature.com/articles/s41586-024-07606-7), ANO3 and KCNT2 had negative excitatory depletion coefficients (−0.311 and −0.277). KCNT1 was absent from the reported excitatory list.

[INFERRED PHYSICAL BOUND] KCNT2 had a small positive excess with ANO3 in depth-matched ROSMAP nuclei (+0.300 points, q = 9.09 × 10⁻⁴⁵), but the inferior temporal vulnerability rank went the other way. Include it as a comparator. The focused [atlas report](atlas/README.md) covers ATP11A/C, SV2A, sodium and potassium channel panels, inhibitory cells, regional exceptions and sensitivity tests. [Adult tissue figure](figures/02_atlas.pdf)

## 4. What the simulated spine could and could not explain

[IN-SILICO SIMULATION] Fit the control spike only, using the rat current and cell sodium response as inputs. With the reference drive, modeled ANO3 loss increased spiking from 1 to 16 spikes in 380 ms and mean spine calcium from 0.66 to 2.78 µM. **M2 predicts 1.423× PS**. In 348 parameter tests the median ratio was 1.266 (5th–95th percentiles 1.021–1.846). All increased PS. Restricting local sodium entry to the persistent component shrank the increase to 1.016×. A network that lowers effective calcium occupancy from 0.702 to 0.134 could recover the half-signal. [Ensemble](results/ensemble.csv) · [Opposite-sign test](results/inverted.csv)

[IN-SILICO SIMULATION] **The electrical fit fails in magnitude.** The reference predicted widening of 0.087 ms and threshold shift −0.171 mV versus observed +1.08 ms and −3.11 mV. The after-hyperpolarization deepened by 0.38 mV, despite faster firing. Only 205 of 348 stress tests showed shallower after-hyperpolarization. A post hoc sodium activation shift and gating slowdown can approximate the rat results. Those changes were chosen after seeing the mismatch. [Challenges](results/challenges.csv)

[IN-SILICO SIMULATION] To match half as much PS, the effective outward activity must fall by **62% in M1 or 81% in M3** at reference drive. This is a fitted requirement. For simultaneous high firing and high PS, one can weaken the electrical branch while leaving lipid activity intact or increased. Whole-protein loss in fitted M3 instead gives **higher firing and lower PS**. No observed human AD variant here establishes a branch-selective change. [Model comparison](results/model_comparison.csv) · [Electrical figure](figures/03_electric.pdf)

## 5. The 48-hour and trial checks do not choose a hub

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] Re-extracting [Rueda-Carrasco et al. Fig. 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) gives **2,524 calcium measurements in three mouse-culture experiments**. In a separate comparison, 97 of 157 PS-positive spines had events during the minute measured. [Block data](results/mouse_activity.csv) · [PS and activity](results/ps_active.csv)

[INFERRED PHYSICAL BOUND] Masking PS versus microglia alone changed baseline-adjusted activity by **+0.32 events/min at 24 h** and **+15.09 at 48 h**. All three late contrasts were positive, two-sided sign p = 0.25. A simple time-invariant saturating response calibrated at the early point gives at most +0.65 at 48 h. The small block count, early disagreement and unlinked contacts prevent a precise delay estimate. This result cannot identify a KCNT1-driven rebound.

[IN-SILICO SIMULATION] A delayed model calibrated on two blocks predicts the third with the same error for every mechanism, **5.13 events/min** on average. Selective removal and quieter surviving spines yield identical means under the chosen mapping. [Delayed comparisons](results/delayed.csv)

[INFERRED PHYSICAL BOUND] **LEV-AD did not establish that tau spread fell below replacement.** The [human trial](https://jamanetwork.com/journals/jamaneurology/fullarticle/2784539) reported a primary difference of 0.07 (95% interval −0.18 to 0.32, p = 0.55). The exploratory Stroop difference was +7.4 in nine participants with epileptiform activity versus −0.3 in thirteen without (interaction p = 0.04). [SV2A is a binding target](https://pubmed.ncbi.nlm.nih.gov/15210974/). The trial did not measure the proposed channel or tau reproduction number.

[IN-SILICO SIMULATION] In the earlier illustrative tau equation, eliminating excess activity lowers R₀ from 1.095 to 0.886, crossing 1 after **45.4%** suppression. Half the assumed release starts below 1. Raising release by 50% keeps it above 1 even with complete suppression. No clinical treatment is assigned any of these values. [Sensitivity grid](results/tau.csv) · [Timing figure](figures/04_timing.pdf)

## 6. The decisive comparison

[INFERRED PHYSICAL BOUND] Cross ANO3 reduction with verified KCNT1 removal under identical amyloid exposure. Measure the potassium current, spike train, local calcium and PS. **If a KCNT1-dependent current change and a residual PS change both survive their controls, two routes operate.** Test the physical interface separately. [Detailed protocol, equivalence rules and uncertainty](EXPERIMENT.md)

[IN-SILICO SIMULATION] With complete block the predicted knockdown/control PS ratios are **0.595 for M1, 1.000 for M2 and 0.364 for M3**. The KCNT1 current interaction is **0, +44.42 and +44.42 pA/pF** respectively. A faster inward lipid return can mimic the late M3 result. At one minute the two alternatives predict **2.12% versus 7.35%** external PS from a matched zero baseline. Early movement and washout are essential to separate them.

## Reproduce and inspect

[IN-SILICO SIMULATION] Run `./run.sh` to verify [inputs](INPUTS.sha256), rebuild and test. Use `CHECK_BROWSER=1 ./run.sh` to include offline interaction checks. [Methods and dependencies](METHODS.md) · [Sources by structure](structure/sources.csv) · [Evidence and model code](study.py) · [Cross-checks](bridges.py)

[IN-SILICO SIMULATION] A clean copy regenerated all 84 outputs byte for byte, including the explorer. [Verification record](VERIFICATION.md) **37 tests passed**. All 36 control/loss pairs agreed between Python and the browser. The explorer made no external requests. The four figures were inspected in PNG and PDF, along with desktop and mobile layouts.

| Figure | PNG | PDF |
|---|---|---|
| Molecular tests | [Image](figures/01_molecules.png) | [Vector](figures/01_molecules.pdf) |
| Adult brain | [Image](figures/02_atlas.png) | [Vector](figures/02_atlas.pdf) |
| Electrical model | [Image](figures/03_electric.png) | [Vector](figures/03_electric.pdf) |
| Timing and alternatives | [Image](figures/04_timing.png) | [Vector](figures/04_timing.pdf) |

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

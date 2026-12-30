# Can an early warning predict which synapse disappears?

**Tier 2 · Independent reanalysis.** In [public mouse slice data](https://doi.org/10.7488/ds/8077), **224 of 413 spines with at least a twofold increase in a surface-lipid probe signal remained visible at 24 hours** in the amyloid-containing condition. A stronger early warning was associated with more frequent loss. It did not settle the fate of an individual spine. The original electrical response of those 224 contacts remains unknown.

The [source ledger and replay code](../src/biological_sources.py) record the observations, their limits, the twelve questions and the aggregate calculations. The [physical ledger](PHYSICAL_SOURCES.md) covers the scales and transport laws. Three distinctions determine what these studies can support.

- **Tier 1 · Established physics and known biology** covers reported measurements or recognized mechanisms in the named preparation. A reported observation can be specific to the preparation.
- **Tier 2 · Model mechanism or gap** covers translation between preparations, all numerical thresholds selected for a simulation, and the independent analyses here. A provisional ANO3 coupling based on a [preprint](https://pubmed.ncbi.nlm.nih.gov/42427633/) is included at this level.
- **Tier 3 · Theoretical molecular prediction** would require additional evidence. These records establish no need for a new protein.

## What the public spines can actually tell us

**Tier 1 · Direct observations.** [Gobbo and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC13032744/) followed dendritic spines in mouse organotypic slices challenged with human brain homogenate. Early calcium activity and exposed phosphatidylserine (PS) were assessed in separate experiments. Spines later lost showed larger early changes under the Aβ-containing challenge. Proximity to astrocyte processes was associated with more structural retention.

**Tier 2 · Reanalysis of Figure 5.** The [university archive](https://datashare.ed.ac.uk/items/639c6d2f-fc9b-4b8a-9398-37c1b753433c/full) contains 2,959 PSVue records. Each slice and region combination was checked within animal. The 1,831 records for Aβ-containing homogenate came from 14 slices in 12 mice. The 1,128 comparison records came from 10 slices in six mice. Some animals contribute to both arms. Counts agree with the separate structural summary for each animal, slice, condition and astrocyte-contact stratum.

For each record, let $x=(I_{2h}-I_0)/I_0$ where $I$ is mean PSVue fluorescence. The calculation checks $x$ against the supplied column. A doubling means $x\ge1$. The cutoffs below are exploratory and nested. They describe the probe response, which can depend on background, baseline and probe binding. None defines a biological PS-positive state, a lipid fraction or an irreversible switch.

| Early fluorescence increase | Aβ-containing homogenate, retained / total | Aβ-depleted comparison, retained / total |
|---|---:|---:|
| All spines | 1,201 / 1,831  (65.6%) | 889 / 1,128  (78.8%) |
| ≥25% | 787 / 1,273  (61.8%) | 243 / 326  (74.5%) |
| ≥50% | 569 / 954  (59.6%) | 95 / 133  (71.4%) |
| ≥100% | 224 / 413  (54.2%) | 15 / 24  (62.5%) |
| ≥150% | 88 / 169  (52.1%) | 2 / 6  (33.3%) |
| ≥200% | 47 / 81  (58.0%) | 0 / 1  (0.0%) |

**Tier 2 · Within-animal checks.** In the Aβ-containing arm, 11 of 12 mice had a lower retention fraction among the spines with at least doubled signal than among the other spines. Eleven of 12 also had at least one doubled-signal spine still visible. The proximity comparison gave 612 / 846  (72.3%) retained with astrocyte contact and 589 / 985  (59.8%) without. Retention was higher with contact in 11 of 12 mice. These are associations. The pooled percentages weight spines equally and the directional counts weight animals equally. An analysis treating every spine as an independent animal would misstate uncertainty.

### A precise limit on a single snapshot

**Tier 2 · Restricted impossibility result.** Consider any rule that predicts disappearance exactly when one measured signal exceeds a common cutoff. Sort the values and move the cutoff across each distinct block of equal values. This lists all possible partitions, including predicting the same outcome for everyone. At each position, the number of errors equals the lost spines below or at the cutoff plus the retained spines above it.

In the Aβ-containing arm, the minimum error count for the relative change is **624 of 1,831**. Even fitting a separate cutoff to every slice leaves **505 errors**. Within each of the 14 slices the ranking did better than chance, so a signal can be informative yet insufficient for deterministic prediction.

| Signal, higher predicts loss | Pooled area under ROC | Best balanced accuracy | Fewest raw errors |
|---|---:|---:|---:|
| Relative change | 0.590 | 57.0% | 624 |
| Signed difference in fluorescence units | 0.611 | 58.0% | 588 |
| Fluorescence at 2 h | 0.600 | 58.5% | 599 |
| Fluorescence at baseline | 0.539 | 53.5% | 629 |

The area under the receiver operating characteristic curve counts the fraction of lost–retained pairs with a higher signal in the lost spine, crediting ties by half. Balanced accuracy averages sensitivity and specificity equally. The last two columns optimize different objectives on the same records. The best common relative-change cutoff for balanced accuracy gave 57.0%. Choosing that cutoff on all other mice and evaluating one held-out mouse at a time gave **57.9%**, averaging the twelve held-mouse scores equally. Each split chooses the lowest equally good cutoff. These estimates have different weighting.

This exact finite-data contradiction applies to deterministic cutoffs on the measured signal. A latent threshold with measurement error, delayed integration, astrocyte context or stochastic recognition could all produce overlap. The result cannot identify which explanation is right. It cannot force a new molecule.

### Where the evidence stops

**Tier 2 · Data linkage.** None of the animal–slice pairs among the 1,513 Figure 3 activity records appeared in the Figure 5 PS table. Local region numbers repeat on different slices. Joining these tables by region alone would manufacture a relationship. A calcium event also differs from an evoked synaptic current. A direct recovery test would need the same identified spine, the same presynaptic partner, a baseline response, documented tagging, a later tag measurement, survival and the recovered response to the same input. A group mean can recover through other contacts [B06](https://pmc.ncbi.nlm.nih.gov/articles/PMC6672572/), [B07](https://pmc.ncbi.nlm.nih.gov/articles/PMC12549219/).

### Reproduce the descriptive check

The source module stores the aggregate numbers and SHA-256 digests of the three CSV files. From the project root, `python3 -B -m src.biological_sources` prints the saved summary offline. The optional command `python3 -B -m src.biological_sources --check-public` reads the three archived tables in memory, verifies their hashes, rechecks individual records against the survival counts and recomputes every saved statistic. It writes no files. The archive is separate from simulator output. This comparison uses published data and contains no simulated spine outcomes.

## How to read the twelve tests

The middle column summarizes observations and counterexamples in the linked systems. The last column gives the inference limit or a proposed way to evaluate a model. A match to a proposed threshold is a Tier 2 result.

| Question | Reported evidence, with source numbers | Tier 2 test and boundary |
|---|---|---|
| 1 · Acute synaptic impairment | Mouse LTP decreased under a specific aged nanomolar preparation. A picomolar preparation increased it. [B01](#b01) [B02](#b02) [B04](#b04) [B05](#b05) | Compare responses to induction under matched baseline and challenge. Report the preparation and units. Cell death needs an independent viability measure. |
| 2 · Washout and loss | A short challenge can permit fast recovery. Material can remain after an exchange. Lost density can return. [B03](#b03) [B04](#b04) [B06](#b06) [B07](#b07) [B08](#b08) [B52](#b52) | Track transmission, exposed PS and structural identity separately. Chronic injury granting a universal irreversible state would overstate this evidence. |
| 3 · Weak synapse, active circuit | Receptor removal, high activity and low activity all occur. PV responses vary with age and strain. [B09](#b09) [B11](#b11) [B12](#b12) [B13](#b13) [B33](#b33) [B53](#b53) | Test AMPAR efficacy and recurrent activity in the same simulated circuit. A rate increase alone cannot establish bursts or hypersynchrony. |
| 4 · Tau dependence | Genetic reduction can reduce seizures without requiring lower Aβ. Combined pathology can instead silence neurons. [B14](#b14) [B15](#b15) [B16](#b16) [B17](#b17) | Clamp Aβ and inputs during a tau perturbation. Treat any direction of network change as conditional on the specified state. |
| 5 · Neighbor divergence | Local injury and synaptic PS heterogeneity occur, including localized changes in calcium and tau. [B08](#b08) [B25](#b25) [B29](#b29) [B32](#b32) [B33](#b33) [B40](#b40) [B53](#b53) [B54](#b54) | Compare neighbors sharing the same shaft and input. Geometry alone determining fate, and the precise threshold, remain hypotheses. |
| 6 · Glutamate spillover | Impaired clearance and increased extrasynaptic currents are observed. Altered release and flux-independent signaling provide alternatives. [B18](#b18) [B19](#b19) [B20](#b20) [B21](#b21) | Report concentration, timing and separate receptor currents. Do not equate spatial location with a unique receptor type or survival signal. |
| 7 · Energy dependence | Local synthesis, transport costs and ATP-sensitive flippases are documented. Focal dendritic activity can leave ATP stable. [B22](#b22) [B23](#b23) [B27](#b27) [B30](#b30) [B45](#b45) [B46](#b46) [B50](#b50) | Test local depletion against a well-supplied shaft. A shared pump-failure concentration or a sharp transition is a prediction. |
| 8 · PS, complement and uptake | PS can normalize in stressed neurons. PS, complement and CD47 participate in recognition. Some contacts lose only a fragment. [B24](#b24) [B29](#b29) [B31](#b31) [B32](#b32) [B33](#b33) [B34](#b34) [B35](#b35) [B53](#b53) [B54](#b54) | Record tagging, clearing, engagement, completed removal and function separately. A common PS-duration rule for human AD has no direct calibration here. |
| 9 · Lipid environment | Human genotype associations and membrane sensitivity in simplified systems support a context effect. [B36](#b36) [B37](#b37) [B47](#b47) [B48](#b48) | Change one physical modifier at fixed nominal burden and separately vary clearance. Neither variable is the complete APOE genotype. |
| 10 · Pause and restart | Fast effects, retention of material and lasting population changes are separately documented. [B03](#b03) [B04](#b04) [B07](#b07) [B44](#b44) | The three stories, 90-day schedule, days 1.5–5.5 and a within-person ordering are synthetic probes. No cited human study establishes those signatures. |
| 11 · Time scales | The cited experiments range from millisecond glutamate clearance to days of remodeling. [B03](#b03) [B06](#b06) [B07](#b07) [B08](#b08) [B18](#b18) [B22](#b22) [B41](#b41) | Keep the time scales distinct. Measurements from different preparations cannot specify a unique multiscale trajectory. |
| 12 · Order-sensitive intervention | Individual manipulations change recognition, inhibition or synaptic measures in particular preparations. [B12](#b12) [B15](#b15) [B31](#b31) [B33](#b33) [B34](#b34) [B44](#b44) [B46](#b46) | Every ranking of intervention orders is a model prediction. Compare equal time and intensity, include untreated controls and separate order effects from first-step delay. |

## Four choices that change interpretation

**Tier 2 · Input.** A wash can leave Aβ in the slice [B04](#b04). Compare the local effective input and the effect at the same time. A loop against bath concentration can arise through retention alone. Synthetic oligomer binding constants expressed in monomer equivalents [B48](#b48) depend on the preparation. They cannot be applied directly to a concentration counted in oligomer particles.

**Tier 2 · Compartments.** Synaptic AMPAR loss, the frequency of local calcium transients and the output of a population measure different processes. Loss and excitation can coexist. Microglial removal of active spines can itself lower excess activity [B33](#b33), so preserving a structural count alone could mislead.

**Tier 2 · Lipid transport.** The known ATP11A and ATP11C enzymes differ in ATP sensitivity [B45](#b45). ATP8A2, CDC50A and GPR56 provide additional known mechanisms [B27](#b27), [B29](#b29), [B30](#b30). An unexplained dependence on ATP, PS or contact geometry should be compared against these alternatives before assigning a hypothetical structure.

**Tier 2 · Structure.** Excised membrane channel-like events [B37](#b37) and altered bilayer conductance [B47](#b47) provide competing interpretations of a leak. Healthy plasticity can involve SynGAP dispersion [B39](#b39). Amyloid experiments report both F-actin disassembly [B42](#b42) and abnormal stabilization [B43](#b43). A single scalar cannot identify all of these structural states.

## Evidence records

Each linked heading names the source. Tier 1 observations apply to the stated system. Interpretive limits are Tier 2 throughout. The provisional preprint and the separate public reanalysis are marked Tier 2.

## Exposure, plasticity and recovery

### B01

[Picomolar amyloid-β positively modulates synaptic plasticity and memory in hippocampus](https://pmc.ncbi.nlm.nih.gov/articles/PMC2673049/)

**Tier 1 · Mouse CA1, Schaffer collateral pathway.** Aged Aβ42 for 20 min impaired LTP at a nominal 200 nM. Around 200 pM, LTP increased instead (Fig. 1).

*Interpretation.* The total peptide concentration does not count active oligomers. A monotone injury model has a restricted concentration range.

### B02

[Amyloid-β protein dimers isolated directly from Alzheimer's brains impair synaptic plasticity and memory](https://www.nature.com/articles/nm1782)

**Tier 1 · Human AD cortical extracts tested in rodent systems.** Soluble human brain Aβ fractions impaired synaptic plasticity. Dimers contributed to this activity in fractionation experiments.

*Interpretation.* Extracts contain multiple species. This transfer experiment does not establish a human synapse dose–response curve.

### B03

[Multiple effects of β-amyloid on single excitatory synaptic connections in the PFC](https://pmc.ncbi.nlm.nih.gov/articles/PMC3759796/)

**Tier 1 · Paired recordings in prefrontal cortex slices from rats and ferrets.** After a 2 min local challenge, the illustrated connection regained its excitatory postsynaptic potential by 10 min of washout. The brief challenge series used two connections with 1 nM Aβ42 and one with 1 µM Aβ40 (Fig. 4).

*Interpretation.* A connected pair may share several contacts. The three recordings lacked PS and complement histories. They do not prove recovery of a previously tagged spine.

### B04

[Effects of secreted oligomers of amyloid β-protein on hippocampal synaptic plasticity — a potent role for trimers](https://pmc.ncbi.nlm.nih.gov/articles/PMC1779683/)

**Tier 1 · Wild-type mouse hippocampal slices exposed to conditioned medium.** After 2 h of washout, LTP remained impaired at 124 ± 9.4% of baseline in seven slices. Oligomeric material remained in the tissue.

*Interpretation.* Slow clearance and delayed downstream action can mimic one another. Exchanging the bath does not fix receptor exposure at zero.

### B05

[Neurotransmitter receptor and time dependence of the synaptic plasticity disrupting actions of Alzheimer's disease Aβ in vivo](https://pmc.ncbi.nlm.nih.gov/articles/PMC3843879/)

**Tier 1 · Rat hippocampus in vivo, human AD brain extract.** Extract 15 min before stimulation yielded 105.4 ± 3.8% of baseline at 3 h versus 149.6 ± 10.6% in pooled controls. Another cohort showed impairment with a 7 d delay between extract and induction.

*Interpretation.* Separate induction cohorts cannot establish a residence time or irreversibility. The normalized endpoint is a field response.

### B06

[Natural Oligomers of the Alzheimer Amyloid-β Protein Induce Reversible Synapse Loss by Modulating an NMDA-Type Glutamate Receptor-Dependent Signaling Pathway](https://pmc.ncbi.nlm.nih.gov/articles/PMC6672572/)

**Tier 1 · Rat organotypic hippocampal slices, cell-derived soluble oligomers.** Reported spine density after 5, 10 and 15 d was 0.28, 0.26 and 0.16 per µm. Ten days of exposure followed by 5 d in control medium yielded 0.60 ± 0.04 per µm.

*Interpretation.* The density can recover through replacement. Contact identity, prior PS status and recovery of the original response remain unresolved.

### B07

[Direct evidence for dendritic spine compensation and regeneration in Alzheimer's disease models](https://pmc.ncbi.nlm.nih.gov/articles/PMC12549219/)

**Tier 1 · Two-photon microscopy in spine-elimination and amyloid models.** Surviving spines enlarged before delayed spine formation. In the artificial in vivo elimination arm, affected dendrites showed enlargement at 24 h and increased formation at 1 week.

*Interpretation.* Compensation can restore a population measure while a particular contact remains absent. These timings belong to the artificial elimination arm.

### B08

[Soluble oligomeric amyloid-β induces calcium dyshomeostasis that precedes synapse loss in the living mouse brain](https://pmc.ncbi.nlm.nih.gov/articles/PMC5361864/)

**Tier 1 · Mouse cortex in vivo, transgenic cell-conditioned medium.** The fraction of overloaded neurites reached 20.6% after 1 h and fell to 1.7% by 5 h. Spine density fell by 28.7 ± 4.3% at 24 h in three mice.

*Interpretation.* The measurements support a temporal separation. A normal calcium readout cannot certify structural recovery. The unit of biological replication is the animal.

## Receptor trafficking, network activity and tau

### B09

[AMPAR removal underlies Abeta-induced synaptic depression and dendritic spine loss](https://pubmed.ncbi.nlm.nih.gov/17145504/)

**Tier 1 · Hippocampal neurons and synaptic recordings.** Aβ engaged LTD-related pathways that internalized AMPA receptors and weakened synapses. Interference with this process affected spine loss.

*Interpretation.* AMPAR abundance alone does not determine the firing rate of a circuit.

### B10

[Amyloid-β Induces AMPA Receptor Ubiquitination and Degradation in Primary Neurons and Human Brains of Alzheimer’s Disease](https://pmc.ncbi.nlm.nih.gov/articles/PMC6353779/)

**Tier 1 · Cultured rat cortical and hippocampal neurons and human AD tissue.** Exposure increased AMPAR ubiquitination and internalization. Total receptor degradation also contributed.

*Interpretation.* Conserving a fixed receptor pool is a short-term trafficking approximation. Long exposures can involve synthesis and degradation.

### B11

[Clusters of hyperactive neurons near amyloid plaques in a mouse model of Alzheimer's disease](https://pubmed.ncbi.nlm.nih.gov/18802001/)

**Tier 1 · Layer 2/3 cortex in amyloid-model mice, calcium imaging.** Spontaneous calcium transients decreased in 29% of neurons and increased in 21% in the same model.

*Interpretation.* These are somatic activity classes. They do not identify AMPAR loss in individual spines or set a population firing-rate threshold.

### B12

[Inhibitory interneuron deficit links altered network activity and cognitive dysfunction in Alzheimer model](https://pubmed.ncbi.nlm.nih.gov/22541439/)

**Tier 1 · hAPP mice, electrophysiology and EEG, with human tissue comparison.** Nav1.1 levels were reduced. Restoring Nav1.1 in mice improved inhibitory function and gamma oscillations and reduced hypersynchrony.

*Interpretation.* The manipulation supports a PV-associated inhibitory route in this context. It does not imply uniform PV impairment throughout disease.

### B13

[Early restoration of parvalbumin interneuron activity prevents memory loss and network hyperexcitability in a mouse model of Alzheimer’s disease](https://pmc.ncbi.nlm.nih.gov/articles/PMC7714697/)

**Tier 1 · APP/PS1 mouse hippocampus.** At 15–17 weeks, PV interneurons showed increased excitability and hippocampal inhibition rose.

*Interpretation.* The direction of PV dysfunction can differ across age, circuit and model. A fixed weakening term omits that regime.

### B14

[Reducing endogenous tau ameliorates amyloid beta-induced deficits in an Alzheimer's disease mouse model](https://pubmed.ncbi.nlm.nih.gov/17478722/)

**Tier 1 · Human APP transgenic mice.** Reducing endogenous tau prevented behavioral deficits while elevated Aβ levels persisted.

*Interpretation.* Behavior is downstream of many pathways. The finding alone cannot identify the responsible ion channel.

### B15

[Amyloid-β/Fyn-induced synaptic, network, and cognitive impairments depend on tau levels in multiple mouse models of Alzheimer's disease](https://pubmed.ncbi.nlm.nih.gov/21228179/)

**Tier 1 · Multiple hAPP transgenic lines with EEG, including Fyn overexpression.** Lowering tau prevented spontaneous epileptiform activity in several hAPP lines and reduced seizure severity with combined Aβ and Fyn overexpression.

*Interpretation.* Gene dosage across development differs from an acute reduction of kinase coupling in a mature synapse.

### B16

[Dendritic Function of Tau Mediates Amyloid-β Toxicity in Alzheimer's Disease Mouse Models](https://www.sciencedirect.com/science/article/pii/S0092867410007269)

**Tier 1 · APP23 mice and cultured neurons.** Tau supported postsynaptic Fyn localization and the NMDAR–PSD-95 interaction implicated in Aβ toxicity.

*Interpretation.* This supports a localized pathway. It leaves the gain, voltage dependence and time course of an effective current open.

### B17

[Tau impairs neural circuits, dominating amyloid-β effects, in Alzheimer models in vivo](https://www.nature.com/articles/s41593-018-0289-8)

**Tier 1 · Mice expressing both human Aβ and tau, cortical calcium imaging.** Tau-associated suppression and neuronal silencing could dominate Aβ-associated hyperactivity. Suppressing tau had weaker effects in the combined model.

*Interpretation.* A rule that more tau always increases firing fails in this regime. Tau expression and phosphorylation are distinct manipulations.

## Glutamate and energy supply

### B18

[Amyloid-β1–42 Slows Clearance of Synaptically Released Glutamate by Mislocalizing Astrocytic GLT-1](https://pmc.ncbi.nlm.nih.gov/articles/PMC3866500/)

**Tier 1 · Acute mouse hippocampal slices and cultured astrocytes.** At 500 nM Aβ42, the clearance centroid rose from 4.1 ± 0.5 ms to 8.3 ± 0.5 ms with oligomerized material. Surface GLT-1 in cultured astrocytes was 0.67 ± 0.07 relative to control at 30 min.

*Interpretation.* The centroid is a temporal moment of clearance. It cannot be equated to an isolated transporter time constant. Monomer preparations also slowed clearance.

### B19

[Soluble Aβ oligomers inhibit long-term potentiation through a mechanism involving excessive activation of extrasynaptic NR2B-containing NMDA receptors](https://pubmed.ncbi.nlm.nih.gov/21543591/)

**Tier 1 · Wild-type mouse hippocampal slices.** Soluble oligomers enhanced extrasynaptic responses and GluN2B currents. GluN2B antagonism prevented LTP impairment, and inhibiting glutamate uptake reproduced portions of the response.

*Interpretation.* Receptor subunit and subcellular position overlap. Equating every GluN2B receptor with an extrasynaptic site is a simplification.

### B20

[Aβ induces astrocytic glutamate release, extrasynaptic NMDA receptor activation, and synaptic loss](https://pmc.ncbi.nlm.nih.gov/articles/PMC3704025/)

**Tier 1 · Astrocyte cultures and AD-transgenic mice.** Astrocytic glutamate release through an α7 nicotinic receptor pathway was linked to excessive extrasynaptic NMDA receptor activation and synaptic changes.

*Interpretation.* Increased release and reduced uptake can raise extrasynaptic glutamate in similar ways. A concentration trace alone cannot separate them.

### B21

[Metabotropic NMDA receptor function is required for β-amyloid–induced synaptic depression](https://pmc.ncbi.nlm.nih.gov/articles/PMC3593880/)

**Tier 1 · Hippocampal synaptic depression experiments.** GluN2B-dependent signaling could drive Aβ-related synaptic depression even when channel ion flow was blocked.

*Interpretation.* A calcium-current-only account omits conformational signaling. Ion flux and receptor signaling have distinct tests.

### B22

[Activity-driven local ATP synthesis is required for synaptic function](https://pmc.ncbi.nlm.nih.gov/articles/PMC3955179/)

**Tier 1 · Cultured hippocampal neurons, ATP sensor targeted to presynaptic boutons.** Mean resting presynaptic ATP was 1.4 mM in the standard condition. Blocking both major energy sources produced an approximately 2 min decay half-time during ongoing activity.

*Interpretation.* These are presynaptic measurements under metabolic blockade. They do not specify a postsynaptic ATP threshold during amyloid exposure.

### B23

[Relation between activity-induced intracellular sodium transients and ATP dynamics in mouse hippocampal neurons](https://doi.org/10.1113/JP278658)

**Tier 1 · Mouse CA1 pyramidal cells, sodium and ATP imaging.** Global sodium entry reduced dendritic and somatic ATP by approximately 0.1–0.6 mM. Locally restricted dendritic sodium transients produced no detectable local ATP decrease.

*Interpretation.* Compensation and diffusion can suppress local deficits. A spine-specific depletion threshold requires evidence for local demand, restricted exchange or impaired supply.

## PS exposure, asymmetry and recovery

### B24

[Phagocytosis executes delayed neuronal death after focal brain ischemia](https://pmc.ncbi.nlm.nih.gov/articles/PMC3808587/)

**Tier 1 · Neuronal cultures in a study of ischemic injury.** At 100 µM glutamate, neuronal PS exposure at 0.5 h reversed by 24 h without neuronal loss. A 1 mM challenge gave a persistent response over the observation period (Table 1).

*Interpretation.* This is a whole-neuron stress experiment. It does not show reversal of synaptic PS, removal of complement deposits or recovery of an amyloid-exposed spine.

### B25

[Synaptic activity controls local exposure of an 'eat-me' signal via ANO3-ITPR1 signaling](https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/)

**Tier 2 · Human induced pluripotent stem cell neuron–astrocyte cultures with complementary mouse experiments.** This preprint reports that silencing ANO3 reduced synaptic exposed PS by about half. ANO6 knockdown did not produce that reduction. Activating ITPR1 recruited an ANO3-dependent route. A separate oligomer challenge roughly doubled exposed synaptic PS (Fig. 2 and extended data).

*Interpretation.* This is a bioRxiv preprint. The proposed coupling is provisional. The perturbations do not establish its catalytic rate or prove it mediates the entire Aβ response. Synaptosome signal and outer-leaflet lipid fraction are different quantities.

### B26

[Calcium-dependent phospholipid scrambling by TMEM16F](https://www.nature.com/articles/nature09583)

**Tier 1 · Cell-based scrambling assays with a Scott syndrome genetic observation.** TMEM16F, also called ANO6, mediates calcium-dependent bidirectional phospholipid scrambling.

*Interpretation.* The demonstrated protein activity does not make ANO6 interchangeable with ANO3 in a postsynaptic compartment.

### B27

[Human Type IV P-type ATPases That Work as Plasma Membrane Phospholipid Flippases and Their Regulation by Caspase and Calcium](https://pmc.ncbi.nlm.nih.gov/articles/PMC4705396/)

**Tier 1 · Recombinant human P4-ATPases in cellular and biochemical assays.** ATP11A, ATP11C and ATP8A2 supported PS transport. High calcium inhibited ATP11A/C more than ATP8A2.

*Interpretation.* The lipid activation constants in these assays describe a lipid substrate. Using those numbers as ATP affinities would confuse two biochemical quantities.

### B28

[Two types of type IV P-type ATPases independently re-establish the asymmetrical distribution of phosphatidylserine in plasma membranes](https://pmc.ncbi.nlm.nih.gov/articles/PMC9597894/)

**Tier 1 · Mouse W3 T-lymphoma cells with targeted P4-ATPase deficiencies.** ATP11A/C rapidly restored asymmetry. At 37 °C ATP8A1 or ATP11B could support a trafficking-dependent alternative. The quadruple-deficient cells failed to restore asymmetry within 1 h.

*Interpretation.* A single flippase term is an aggregate. These cell kinetics do not determine the restoration time of a mature human synapse.

### B29

[Phospholipid-flippase chaperone CDC50A is required for synapse maintenance by regulating phosphatidylserine exposure](https://pmc.ncbi.nlm.nih.gov/articles/PMC8561630/)

**Tier 1 · Murine synapses, activity manipulations and microglial genetics.** Reducing the phospholipid flippase chaperone CDC50A increased exposed synaptic PS and synapse elimination. Removing microglial GPR56 partly attenuated loss.

*Interpretation.* This supplies a known alternative PS-sensing route in addition to TREM2 and complement. The chaperone affects multiple transporters.

### B30

[Loss of Atp8a2 drives neurodegeneration through the dysregulation of spatiotemporal phosphatidylserine externalization in mature neurons](https://pmc.ncbi.nlm.nih.gov/articles/PMC13392023/)

**Tier 1 · Mature neuronal cultures and mouse injury models.** ATP8A2 expression influenced PS distribution and neuronal integrity. Catalytic flippase activity alone could not account for the structural effects.

*Interpretation.* A single ATP-dependent inward flux cannot capture every ATP8A2 phenotype. A separate structural contribution from this known protein deserves consideration.

## Recognition, clearance and structural fate

### B31

[Complement and Microglia Mediate Early Synapse Loss in Alzheimer Mouse Models](https://pmc.ncbi.nlm.nih.gov/articles/PMC5094372/)

**Tier 1 · Mouse amyloid models, acute oligomer challenge and hippocampal slices.** Interfering with C1q, C3 or CR3 reduced early loss in the reported models. C1q blockade prevented oligomer-associated LTP impairment in slices.

*Interpretation.* The data support complement involvement. They do not provide a universal joint PS–C1q threshold or a human commitment time.

### B32

[Local externalization of phosphatidylserine mediates developmental synaptic pruning by microglia](https://pmc.ncbi.nlm.nih.gov/articles/PMC7429741/)

**Tier 1 · Developing mouse hippocampus, retinogeniculate inputs and neuron–microglia cultures.** PS exposure occurred mainly on presynaptic structures in vivo. Only a subset of C1q-positive presynaptic inputs also labeled for PS. PS masking or TREM2 loss partly reduced elimination in culture.

*Interpretation.* The developmental observations challenge any model equating all PS-positive structures with C1q-positive postsynaptic sites.

### B33

[Microglia-synapse engulfment via PtdSer-TREM2 ameliorates neuronal hyperactivity in Alzheimer's disease models](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/)

**Tier 1 · Cultured neuron–microglia preparations, human synaptosomes and hAPP knock-in mice.** Some oligomer-exposed spines became hyperactive and displayed PS. TREM2-dependent uptake reduced excess activity in the reported models.

*Interpretation.* Hyperactive contacts can be selected. Retaining more synapses can worsen a circuit outcome. A rescue test needs both function and activity.

### B34

[Loss of microglial SIRPα promotes synaptic pruning in preclinical models of neurodegeneration](https://www.nature.com/articles/s41467-021-22301-1)

**Tier 1 · Mouse neurodegeneration models and CD47-positive or deficient synaptosomes.** Microglial SIRPα loss impaired discrimination by CD47 status and increased synapse loss in AD-model mice with little change in amyloid deposition.

*Interpretation.* A suppressive recognition signal is plausible. This does not measure a fixed ratio of CD47 to complement at commitment.

### B35

[Microglia remodel synapses by presynaptic trogocytosis and spine head filopodia induction](https://www.nature.com/articles/s41467-018-03566-5)

**Tier 1 · Developing mouse hippocampus, electron microscopy and live imaging.** Microglia removed portions of presynaptic material and induced postsynaptic filopodia. Whole postsynaptic engulfment was not observed in these experiments.

*Interpretation.* A contact, a fragment inside microglia and destruction of a complete spine are distinct events. Developmental remodeling does not settle the outcome in AD.

## Membranes, scaffolds, transport and actin

### B36

[Apolipoprotein E4 effects in Alzheimer’s disease are mediated by synaptotoxic oligomeric amyloid-β](https://pmc.ncbi.nlm.nih.gov/articles/PMC3381721/)

**Tier 1 · Human postmortem cortex, synapse-level array tomography.** APOE ε4 cases showed more synaptic localization of oligomeric Aβ and greater peri-plaque synapse loss than ε3 cases.

*Interpretation.* The comparison combines local burden, handling of Aβ and other genotype effects. It cannot isolate a lipid-packing parameter at fixed oligomer concentration.

### B37

[Ion Channel Formation by Amyloid-β42 Oligomers but Not Amyloid-β40 in Cellular Membranes](https://pmc.ncbi.nlm.nih.gov/articles/PMC5270483/)

**Tier 1 · Excised HEK293 cell membrane patches.** Oligomeric Aβ42 produced events with conductance groups near 337, 490 and 627 pS. Corresponding Aβ40 preparations behaved differently. The authors inferred pore diameters from conductance.

*Interpretation.* Single-event conductance differs from ensemble conductance, which depends on abundance and time open. The recordings do not identify a unique assembly or a pore count at living synapses.

### B38

[Phase Transition in Postsynaptic Densities Underlies Formation of Synaptic Complexes and Synaptic Plasticity](https://www.sciencedirect.com/science/article/pii/S009286741630914X)

**Tier 1 · Reconstituted proteins and synaptic plasticity experiments.** Multivalent association between trimeric SynGAP and PSD-95 supported phase separation and activity-dependent organization.

*Interpretation.* A measured transition in a reduced mixture does not specify a critical concentration, irreversible dissolution or a one-dimensional stability law for AD.

### B39

[Rapid Dispersion of SynGAP from Synaptic Spines Triggers AMPA Receptor Insertion and Spine Enlargement during LTP](https://pmc.ncbi.nlm.nih.gov/articles/PMC4428669/)

**Tier 1 · Cultured hippocampal neurons during long-term potentiation.** CaMKII-dependent SynGAP dispersion accompanied AMPAR incorporation and spine enlargement during potentiation.

*Interpretation.* Dispersion of one component can accompany healthy strengthening. It cannot by itself diagnose collapse of the postsynaptic density.

### B40

[Abeta oligomers cause localized Ca(2+) elevation, missorting of endogenous Tau into dendrites, Tau phosphorylation, and destruction of microtubules and spines](https://pubmed.ncbi.nlm.nih.gov/20826658/)

**Tier 1 · Cultured hippocampal neurons challenged with oligomers.** Local calcium elevation, tau missorting and phosphorylation accompanied spine and microtubule loss. Mitochondria were depleted from affected regions.

*Interpretation.* Several kinases were implicated. The same study did not report a local increase for every candidate kinase, including GSK3β.

### B41

[Amyloid-β oligomers induce synaptic damage via Tau-dependent microtubule severing by TTLL6 and spastin](https://pmc.ncbi.nlm.nih.gov/articles/PMC3831312/)

**Tier 1 · Cultured primary neurons.** The authors linked tau to TTLL6- and spastin-dependent microtubule severing. Somatic mitochondrial clustering was observed from 1 to 6 h.

*Interpretation.* A transport impairment proxy cannot identify the responsible molecular step. The preparation changed its toxicity over time.

### B42

[Aβ mediates F-actin disassembly in dendritic spines leading to cognitive deficits in Alzheimer's disease](https://pmc.ncbi.nlm.nih.gov/articles/PMC5792472/)

**Tier 1 · APP/PS1 mice and human tissue comparisons.** Reduced synaptosomal filamentous actin accompanied a rise in globular actin in young mice and was associated with pathology in human samples.

*Interpretation.* The association with disease does not establish an irreversible structural threshold.

### B43

[Synaptotoxicity in Alzheimer's Disease Involved a Dysregulation of Actin Cytoskeleton Dynamics through Cofilin 1 Phosphorylation](https://pubmed.ncbi.nlm.nih.gov/30341179/)

**Tier 1 · Primary cortical neurons under acute oligomer challenge.** Aβ oligomers could also stabilize F-actin abnormally through cofilin regulation, with impaired plasticity.

*Interpretation.* An intact amount of filamentous actin can coexist with poor turnover. A collapse-only structural proxy misses this phenotype.

## Mechanisms to test before proposing a new molecule

### B44

[Reversal of synapse loss in Alzheimer mouse models by targeting mGluR5 to prevent synaptic tagging by C1Q](https://pmc.ncbi.nlm.nih.gov/articles/PMC9554345/)

**Tier 1 · Aged amyloid and amyloid–tau mouse models.** Selective mGluR5 modulation reduced synaptic C1q-associated changes and restored markers of synaptic density. Benefits persisted after washout.

*Interpretation.* SV2A PET and histology cannot distinguish new synapses from recovery of previously tagged contacts. Persistence over follow-up leaves permanence unresolved.

### B45

[Proteomic Analysis and Functional Characterization of P4-ATPase Phospholipid Flippases from Murine Tissues](https://pmc.ncbi.nlm.nih.gov/articles/PMC6050252/)

**Tier 1 · Purified ATP11–CDC50A complexes in reconstituted membranes.** ATP Michaelis constants in Table 2 were 0.20 ± 0.05 mM for ATP11A, 0.73 ± 0.19 mM for ATP11B and 1.44 ± 0.11 mM for ATP11C.

*Interpretation.* Assay-specific Michaelis constants constrain the scale of a saturating dependence. They are neither binding dissociation constants nor a joint failure threshold of ATP11 and the sodium pump.

### B46

[Cyclophilin D deficiency attenuates mitochondrial and neuronal perturbation and ameliorates learning and memory in Alzheimer's disease](https://pmc.ncbi.nlm.nih.gov/articles/PMC2789841/)

**Tier 1 · APP transgenic mice with cyclophilin D deficiency.** Loss of cyclophilin D reduced mitochondrial stress in the model and increased mitochondrial calcium buffering capacity while lowering reactive oxygen species.

*Interpretation.* The study supports permeability-transition involvement without fixing a unique pore structure or a single-spine opening threshold.

### B47

[Soluble Amyloid Oligomers Increase Bilayer Conductance by Altering Dielectric Structure](https://pmc.ncbi.nlm.nih.gov/articles/PMC2151594/)

**Tier 1 · Artificial lipid bilayers exposed to oligomers.** Lipid mechanical compressibility modified oligomer-induced conductance changes. The authors considered changes to dielectric properties as one explanation.

*Interpretation.* An increase in conductance admits explanations including bilayer perturbation and discrete pores. The current alone does not determine topology.

### B48

[Systematic and standardized comparison of reported amyloid-β receptors for sufficiency, affinity, and Alzheimer's disease relevance](https://pmc.ncbi.nlm.nih.gov/articles/PMC6463724/)

**Tier 1 · Direct binding comparison using synthetic assemblies and human AD brain-derived Aβ.** For the synthetic oligomer preparation, apparent dissociation constants in monomer equivalents were 1.4 nM for PrP, 3.9 nM for NgR1 and 42.3 nM for LilrB2 (Table 1). The human AD brain preparation showed no detectable LilrB2 affinity.

*Interpretation.* The source and physical state of Aβ affect receptor assignment. A bulk dose cannot give a unique receptor affinity or oligomer copy count.

### B49

[Metabotropic Glutamate Receptor 5 is a Co-Receptor for Alzheimer Aβ Oligomer Bound to Cellular Prion Protein](https://pmc.ncbi.nlm.nih.gov/articles/PMC3768018/)

**Tier 1 · Heterologous expression, neurons and mouse studies.** A PrP–mGluR5 pathway coupled oligomer binding to Fyn activation and intracellular calcium changes in the reported systems.

*Interpretation.* This is a known way to couple an extracellular assembly to intracellular signaling. It need not explain all rapid changes.

### B50

[Crystal structure of a human plasma membrane phospholipid flippase](https://pmc.ncbi.nlm.nih.gov/articles/PMC7383378/)

**Tier 1 · Human ATP11C–CDC50A in the E2P state.** The 3.9 Å crystal structure resolved the ATP11C catalytic subunit with ten transmembrane helices and cytoplasmic actuator, phosphorylation and nucleotide-binding domains.

*Interpretation.* A known structure can implement transport. A kinetic fit in the virtual system cannot identify its isoform, orientation, location or number in one spine.

### B51

[Human LilrB2 Is a β-Amyloid Receptor and Its Murine Homolog PirB Regulates Synaptic Plasticity in an Alzheimer’s Model](https://pmc.ncbi.nlm.nih.gov/articles/PMC3853120/)

**Tier 1 · Recombinant human LilrB2 and mouse PirB with amyloid models.** Aβ assemblies interacted with extracellular immunoglobulin domains. PirB-mediated effects on synaptic plasticity involved cofilin signaling.

*Interpretation.* The human and murine proteins and the aggregation preparations are distinct. See B48 for the binding comparison.

## Local turnover, activity and individual fate

### B52

[Rapid, Concurrent Alterations in Pre- and Postsynaptic Structure Induced by Soluble Natural Amyloid-β Protein](https://pmc.ncbi.nlm.nih.gov/articles/PMC2268524/)

**Tier 1 · Live cultured neurons challenged with naturally secreted Aβ.** The reported spine loss rate rose from 0.008 to 0.09 spines per µm per hour. Growth fell from 0.012 to 0.001. After removing the challenge, spine number and length returned to control levels within a day in a separate washout comparison.

*Interpretation.* Concurrent loss and formation make net density an ambiguous recovery measure. These experiments did not measure PS and function in the same persisting spine.

### B53

[Astrocyte proximity protects synapses from human amyloid-beta induced degeneration in a mouse ex vivo model of early Alzheimer’s disease](https://pmc.ncbi.nlm.nih.gov/articles/PMC13032744/)

**Tier 1 · Mouse organotypic slices exposed to human brain homogenate.** In the Aβ-containing arm, spines lost at 24 h had higher early calcium activity changes and, in a separate assay, greater exposed PS signal. Astrocyte proximity was associated with more retention and less PS signal.

*Interpretation.* The 2 h activity and PS measurements in the files used here come from distinct slices. Structural disappearance cannot be assigned uniquely to engulfment. Astrocyte association alone cannot identify a causal pathway.

### B54

[Gobbo and Spires-Jones, public mouse slice data for the astrocyte proximity study](https://doi.org/10.7488/ds/8077)

**Tier 2 · University of Edinburgh DataShare, figures 3 and 5, independent descriptive reanalysis.** With Aβ-containing homogenate, 224 of 413 spines with a doubling or more of the PS probe signal at 2 h remained visible at 24 h. A single high-signal cutoff cannot partition retained and lost spines perfectly.

*Interpretation.* The cutoff is exploratory. Fluorescence does not identify a lipid mole fraction or a point of commitment. The data cannot establish long-term survival or recovery of an original synaptic current.

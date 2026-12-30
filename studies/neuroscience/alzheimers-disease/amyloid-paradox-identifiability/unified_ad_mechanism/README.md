# Why a surviving brain connection can still fail

[INFERRED PHYSICAL BOUND] **In plain English.** A brain connection can go quiet, fire at the wrong time, or disappear. The same chemical flag can appear on a quiet connection and a noisy one. A cleanup cell that removes the noisy one might calm the circuit. Removing a useful one could cost the brain part of a memory.

**[INFERRED PHYSICAL BOUND] One-line takeaway — The key question is whether a stressed connection can carry its old signal again. A calcium-sensitive flag, a brain scan and a count of connections cannot answer that on their own.**

## Decision table

| Module | What held up | Single experiment that would change the decision |
|---|---|---|
| 1 · Calcium and tau | [INFERRED PHYSICAL BOUND] ANO3 is a plausible local switch. Its shape, RNA and knockdown cannot establish that it moves the lipid itself. The mouse result used human tau. | Compare direct lipid movement at equal membrane abundance and calcium for the human forms actually present at synapses, with an ANO6 positive control. |
| 2 · Three cell types | [INFERRED PHYSICAL BOUND] The receptor binds several ligands. Competition with membrane PS remains open. The proposed glial resilience pattern is statistically uncertain. | In one human neuron–astrocyte–microglia comparison, measure uptake of glutamate and recognition of PS at matched surface PS with and without APOE and amyloid, across both TREM2 forms. |
| 3 · Useful or noisy | [INFERRED PHYSICAL BOUND] Some flagged contacts are active. EEG enrichment is a candidate for another trial. The trial evidence does not establish an APOE-selected benefit. | Randomize within prospectively defined spike-positive and spike-negative groups. Test a single prespecified treatment-by-spike interaction on the same clinical endpoint. |
| 4 · Self-sustaining tau | [IN-SILICO SIMULATION] Tau can cross a growth threshold in the model. The same circuit drops below it when firing normalizes. | Remove amyloid, normalize firing and track formation of new seeding-competent tau over multiple turnover periods, distinguishing degradation from productive uptake. |
| 5 · Living-human diagnosis | [INFERRED PHYSICAL BOUND] Some panels separate assumed tissue compartments. None identifies whether a particular memory survives. | In a longitudinal substudy pair blinded serial imaging and fluid markers with controlled re-cueing of learned items, withheld-item tests and independent measures of tissue fate. |

[Open the offline lab](lab.html) · [Methods and reproducibility](METHODS.md) · [Channels and tau](channel/README.md) · [Receptor, amyloid and APOE structures](interfaces/README.md) · [Adult human brain analysis](tissue/README.md) · [Human evidence ledger](HUMAN.md)

## 1. What could connect amyloid to the clearance flag?

[INFERRED PHYSICAL BOUND] The working chain is amyloid stress → disturbed glutamate handling and calcium signaling → local exposure of phosphatidylserine (PS) → recognition and possible removal → changes in firing and tau release → impaired recall. Several arrows remain untested. This work asks which alternatives can produce the same observations.

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Buchholz et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) measured a smaller fraction of spontaneously calcium-active neurons after an hour of exposure with 1N4R tau. They did not record an acute calcium surge in the same spine. In a separate [Shroff et al. preprint](https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/), reducing ANO3 roughly halved synaptic PS exposure in human cultures. Reducing ANO6 did not. The amyloid comparison lasted 72 hours and did not cross amyloid with ANO3 reduction.

[OBSERVED BIOCHEMISTRY/PRECLINICAL] The [rodent add-back study](https://pmc.ncbi.nlm.nih.gov/articles/PMC10960270/) gave mouse tau-knockout neurons **human** tagged tau. A three-hour spine count and a one-hour human culture activity assay have different endpoints. A [human ANO3 study](https://pmc.ncbi.nlm.nih.gov/articles/PMC9611045/) reported approximately 23.5%, 2–3% and 10.3% PS-positive cells for three forms with different surface abundance.

[INFERRED PHYSICAL BOUND] The absent 11-residue mouse segment cannot by itself explain the reversal. Human exon 3 contributes about −3.96 e. Longer contour length reduces an ideal-chain encounter probability while added charge favors attraction to basic tau segments. The short Fyn complexes lack exon 3. Neither the polymer calculation nor sequence charge pattern establishes a paperclip population or phase boundary. [Sequences, distances, charge shuffles and controls](channel/README.md)

[OBSERVED 3D STRUCTURE] Calcium-bound mouse TMEM16F has a 4.50 Å side-chain gap in [9O1M](https://www.rcsb.org/structure/9O1M) and 13.78 Å in [9O1N](https://www.rcsb.org/structure/9O1N). Even the [chloride-channel control](https://www.rcsb.org/structure/5OYB) retains the five acidic positions. The reported gaps measure distances between side chains. They do not measure pore diameters.

[IN-SILICO SIMULATION] The predicted ANO3 F604–I698 gap is 5.06 Å versus 7.03 Å for ANO6 F517–I611. The three ANO3 forms share the tested groove. ITPR1 structures constrain possible calcium sites without establishing direct ANO3 contact. In [matched-output simulations](results/switch_twins.csv), a direct lipid effect and an indirect calcium effect both give **5.11% mean exposed PS**, yet peak excess calcium is **0.835 versus 0.277 µM**. This makes simultaneous calcium and PS much more informative than another PS count. The indirect residual gain was fitted for this comparison.

![Channel states, TREM2 contacts, amyloid surfaces and APOE field challenge](figures/01_structure.png)

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Cheung et al., Fig. 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC2898196/) reported IP₃ receptor open probabilities of 0.18 and 0.23 in two control lymphoblast lines versus 0.62, 0.67 and 0.50 in PSEN1 M146L, PSEN1 A246E and PSEN2 N141I lines. The measurements do not identify spine ITPR1 kinetics.

[IN-SILICO SIMULATION] Transferring those probabilities changes the normalized stress required to reach a hypothetical peak of 10% exposed PS from 0.78 to 0.38, 0.36 and 0.43 respectively. This supplies a testable direction, with no established threshold for engulfment or irreversible damage. [Threshold sweep](results/recognition_threshold.csv)

## 2. What survived in adult brains?

[INFERRED PHYSICAL BOUND] **The joint ANO3–ITPR1 RNA prediction failed.** The [local plan](tissue/PLAN.md) was fixed before new tests. Earlier exploratory results were known. Of ten SEA-AD regions, nine met the primary coverage requirement. ITPR1 pointed opposite the hypothesis in all nine, which share donors. Hippocampus had only two qualifying subtypes. No joint test survived correction.

[INFERRED PHYSICAL BOUND] Inferior temporal ANO3 was the strongest regional lead. Baseline expression tracked relative subtype decline (r = 0.610, subtype permutation p = 0.0014, q = 0.042 across 30 planned tests). Reassigning donor profiles gave p = 0.0823, q = 0.886. Different nulls test different units of evidence. [All regions](tissue/results/regions.csv) · [Donor sensitivity](tissue/results/region_checks.csv)

[INFERRED PHYSICAL BOUND] In [Mathys et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC11338834/), high ANO3 marked relatively depleted excitatory types (published q = 4.86 × 10⁻¹⁵), while ITPR1 favored relative preservation (q = 0.0206). In a second [ROSMAP extraction](tissue/results/pfc.csv) of 2.33 million nuclei from 427 donors, excitatory ANO3 gave r = 0.591, p = 0.0303, q = 0.154. Inhibitory types gave r = −0.437. These analyses share a cohort. ANO6 also tracked decline in some splits, weakening specificity.

[INFERRED PHYSICAL BOUND] The prior Micro-PVM C3 **+29%** and astrocyte C3 **−31%** reproduce before adjustment. In Braak V, high pathology, 10 without versus 15 with dementia, the adjusted ratios were **1.27** (95% interval 1.05–1.55, q = 0.580) and **0.70** (0.33–1.50, q = 0.900). The paired contrast had p = 0.081. Astrocyte EAAT2 RNA was 1.04× (0.73–1.49). These comparisons cannot establish active clearance or preserved glutamate transport. [All 32 contrasts](tissue/results/resilience.csv) · [Bulk, GTEx and cell-type checks](tissue/README.md)

![Regional and independent subtype associations and glial RNA ratios](figures/02_tissue.png)

### Can the same TREM2 site recognize everything?

[OBSERVED 3D STRUCTURE] In [6B8O](https://www.rcsb.org/structure/6B8O), His67 and Asn68 approach a short-chain PS head group to 2.85 and 2.84 Å. The closest Arg47 distance is 5.50 Å. [5UD8](https://www.rcsb.org/structure/5UD8) is the relevant R47H comparison. [6Y6C](https://www.rcsb.org/structure/6Y6C) is a wild-type antibody complex. [Contact map](interfaces/results/ps_patch.csv)

[OBSERVED BIOCHEMISTRY/PRECLINICAL] [Sequential binding assays](https://pmc.ncbi.nlm.nih.gov/articles/PMC11721465/) showed prebound APOE4 reducing oligomer binding by 67% and the reverse order reducing APOE4 binding by 63%. The evidence concerns the two protein ligands. [R47H microglia](https://pmc.ncbi.nlm.nih.gov/articles/PMC8233372/) showed altered PS signaling.

[IN-SILICO SIMULATION] Rigid transfer of the wild-type lipid pose to R47H creates a clash. Assuming fully exclusive simultaneous equilibrium predicts 73% and 99% inhibition for the two protein orders, particularly poor in the second direction. PS occupancy can remain unchanged or fall as APOE rises depending on overlap. Receptor competition, altered signaling after binding and local receptor abundance remain separable hypotheses. [Competition model](results/competition.csv) · [Order control](results/sequence_check.csv)

[IN-SILICO SIMULATION] Restoring EAAT2 capacity and reducing astrocyte C3 together increases the healthy fraction from 21.2% to 32.6% in the deliberately severe 48-hour challenge. Average excess activity falls from 0.452 to 0.371, but activity at hour 48 rises from 0.120 to 0.162. Only 17.6% of 512 paired scenarios preserve more useful contacts without raising final activity. This fails the full resilience prediction. The challenge fractions have no direct human interpretation.

![Spine calcium, PS, site overlap and circuit comparisons](figures/03_circuit.png)

## 3. What would distinguish a quiet contact from a harmful one?

[OBSERVED BIOCHEMISTRY/PRECLINICAL] Re-reading the [mouse source data](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) gives 97/157 PS-positive spines with a calcium event in one minute. In separate recordings PS masking left activity elevated at 48 hours.

[INFERRED PHYSICAL BOUND] **60/157 had no event in that minute and 46/157 exceeded a high-activity cutoff learned from PS-negative spines in the other blocks.** Event count alone discriminated PS status with AUROC 0.62–0.65 across blocks. None of these measurements identifies future rescue. The proposed [test of individual contacts](HUMAN.md) pairs spontaneous bursts and evoked transmission with calcium timing, local PS and later fate. A clinical protein ratio cannot identify the original synaptic partner. [Source reanalysis](results/barcode_mouse.csv)

[OBSERVED 3D STRUCTURE] The [Type I](https://www.rcsb.org/structure/7Q4B) and [Type II](https://www.rcsb.org/structure/7Q4M) human filaments start at residues 9 and 12. Neither resolves pyroglutamate 3. Lys28 lies much closer to the opposite Ala42 terminus in Type II. The [solanezumab peptide complex](https://www.rcsb.org/structure/4XXD) contacts residues 16–24.

[INFERRED PHYSICAL BOUND] Only about 22% of the isolated 16–24 surface is exposed in the interior chains. Rigid Fab transfers clash. The [structural report](interfaces/README.md) separates actual antibody measurements from comparator structures. Reanalysis of 9,678 gold-particle annotations found labeling above spatial shams on several mouse filament preparations, with one animal per preparation. These data cannot identify a toxic soluble surface. Public coordinate searches did not yield direct lecanemab or donanemab Fab complexes.

[OBSERVED HUMAN TRIAL] [HOPE4MCI](https://pmc.ncbi.nlm.nih.gov/articles/PMC10865488/) missed its primary outcome. The APOE ε4 noncarrier estimate was −0.45 CDR-SB points (−1.43 to 0.53). In [LEV-AD](https://pmc.ncbi.nlm.nih.gov/articles/PMC8477304/) the primary outcome also missed. Nine participants with epileptiform activity showed a 7.4-point Stroop signal versus −0.3 in thirteen without. The reported interaction was p = 0.04. [Bakker](https://pmc.ncbi.nlm.nih.gov/articles/PMC3351697/) found task-specific improvement alongside lower hippocampal activation.

[INFERRED PHYSICAL BOUND] A rough independent-subgroup interaction from the HOPE intervals gives −0.35 points (−1.63 to 0.93). The two trials test different populations and endpoints. Neither identifies a clinical combination effect. [Human trial audit](HUMAN.md)

[IN-SILICO SIMULATION] With 40% of a hypothetical cohort responsive, 75% screening sensitivity and 80% specificity, half-overlapping benefits yield **37.6%** slowing among selected people and **31.5%** population-wide if everyone receives clearance and only selected people receive braking. Complete overlap returns 27.1%. These depend on assigned effects. In the linked model the reference combination gives 45.2% versus 43.1% under independent residual effects. Across 512 draws the interaction is positive in only 40.0%. The previous lab's success fractions were conditional on different equations. [Selection](results/stratification.csv) · [Interaction checks](results/interactions.csv) · [Sweep](results/sweep.csv)

## 4. When does tau keep growing?

[OBSERVED HUMAN GENETICS/CASE] The [Christchurch homozygote](https://www.nature.com/articles/s41591-019-0611-3), [heterozygotes](https://www.nejm.org/doi/full/10.1056/NEJMoa2308583) and [RELN-COLBOS case](https://www.nature.com/articles/s41591-023-02318-3) demonstrate delayed impairment in a familial setting. Median onset was 52 versus 47 years in the matched Christchurch heterozygote comparison.

[IN-SILICO SIMULATION] Neutralizing Arg136 on a fixed APOE3 surface reduces mean helix potential by 5.35 mV at 0.15 M. Rebuilding the shorter Ser side chain and resampling the surface gives a 1.73 mV reduction. The substitutions involve different side chains, well beyond a one-atom edit.

[OBSERVED BIOCHEMISTRY/PRECLINICAL] Two heparin studies gave opposite rankings. [SPR](https://pmc.ncbi.nlm.nih.gov/articles/PMC10430763/) found a Christchurch/E3 dissociation constant ratio of 8.0. [BLI](https://pmc.ncbi.nlm.nih.gov/articles/PMC13756727/) gave 0.57. [Christchurch astrocytes](https://pmc.ncbi.nlm.nih.gov/articles/PMC12444642/) showed increased tau uptake.

[IN-SILICO SIMULATION] For a small burden, reproduction equals **local copying plus productive release and re-entry, divided by clearance of intracellular seeds**. Growth requires R₀ > 1 in the absence of external seeding. Under sustained excess firing the reference gives **1.095**. If excess firing stops it gives **0.886**. Mapping the two heparin assays to facilitated entry gives 0.69 or 1.43 at fixed elevated activity. The sign of a modeled protection effect can reverse. Neither clinical data nor binding studies locate a person's threshold. [Derivation](METHODS.md) · [Assay challenge](results/apo_transfer.csv)

![Tau stability, withdrawal and human trial constraints](figures/04_spread.png)

## 5. Can living-human measurements tell the difference?

[OBSERVED HUMAN TRIAL] [CLARITY](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=157) reported 4.077 mL more whole-brain loss alongside 0.451 CDR-SB points less worsening at week 79. [Umibecestat](https://pmc.ncbi.nlm.nih.gov/articles/PMC11567862/) showed cognitive improvement after withdrawal. The [six-drug MRI table](data/volume.csv) preserves different units and missing visits.

[INFERRED PHYSICAL BOUND] Total volume alone leaves multiple possible causes. Even showing zero neural contribution would not establish harmlessness. A count of intact contacts also leaves their learned weights unknown.

| [IN-SILICO SIMULATION] Held-out test | AUROC | Sensitivity | False positives | AUROC with identical measurement distributions |
|---|---:|---:|---:|---:|
| MRI loss · diffusion MRI + SV2A PET + NfL | 0.731 | 33.3% | 9.0% | 0.501 |
| Erased versus silent · PET + CSF YWHAG:NPTX2 + connectivity | 0.857 | 60.9% | 10.7% | 0.497 |

[IN-SILICO SIMULATION] A structural MRI plus two additional modalities can identify the neural component **if** calibration is exact and the assumed linear map holds. The best development-selected three-measurement alternative, diffusion MRI + NfL + ratio, gave 0.731 on held-out data, effectively tied with the displayed panel. No tested panel identifies the stored message in the rank test. At 75% functional loss the prior silent-template model restored 292/300 inaccessible items and core reconstruction restored 7/300. Those simulations provide no patient-level recovery labels. [All 46 panels under seven conditions](results/roc.csv) · [Rank tests](results/rank.csv)

![Monte Carlo receiver operating characteristic curves and failure modes](figures/05_diagnostics.png)

## Highest-value next experiment

[INFERRED PHYSICAL BOUND] Follow the **same human synapse** in baseline-matched 1N4R and 2N4R cultures, crossing amyloid exposure with ANO3 reduction. Match tau abundance, resolve membrane ANO3 forms and include no-microglia and ANO6 comparisons. Track calcium and PS together, then evoked transmission, spontaneous activity and fate after exposure ends. If ANO3 reduction lowers baseline PS equally while leaving the amyloid increment intact, it fails as the proposed amyloid-specific link. If PS falls at unchanged calcium, direct or downstream action gains support. Durable return of the original evoked response without excess firing is the rescue endpoint.

[INFERRED PHYSICAL BOUND] Run `./run.sh` from this folder. See [setup, assumptions, tests and source map](METHODS.md). The [interactive lab](lab.html) opens directly from disk. Figures are also available as [structures](figures/01_structure.pdf), [tissue](figures/02_tissue.pdf), [circuit](figures/03_circuit.pdf), [tau and trials](figures/04_spread.pdf) and [diagnostics](figures/05_diagnostics.pdf).

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

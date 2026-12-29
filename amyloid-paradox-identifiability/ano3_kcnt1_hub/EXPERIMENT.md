# A four-arm test in human excitatory neurons

[INFERRED PHYSICAL BOUND] **Ask two questions in the same preparation. Does ANO3 loss remove potassium current carried by KCNT1? When that current has already been removed, does ANO3 loss still reduce PS?** These separate the minimal causal models if the perturbations work as specified. They cannot establish that ANO3 itself carries a lipid or that both effects require the same protein contact.

## Four randomized arms

[INFERRED PHYSICAL BOUND] Use mature human cortical excitatory neurons with a common astrocyte background. Verify endogenous surface ANO3, KCNT1 and a measurable sodium-activated potassium current before interpreting the system. Keep microglia out of the first measurement so that disappearance of labeled synapses cannot masquerade as less exposure. Use the same characterized amyloid-β oligomer challenge across arms and a matched vehicle series to test amyloid specificity. In every independent donor and balanced differentiation batch, allocate sister preparations to all four arms, blind acquisition and analysis, and keep the unit of inference at the donor.

| [INFERRED PHYSICAL BOUND] Arm | ANO3 | KCNT1 | Primary comparison |
|---|---|---|---|
| A | Non-targeting control | Intact | Reference |
| B | Acute post-maturation reduction | Intact | Total ANO3 effect, B − A |
| C | Non-targeting control | Functionally removed | Isolated brake effect, C − A |
| D | Same reduction as B | Functionally removed | Residual ANO3 effect, D − C |

[INFERRED PHYSICAL BOUND] Prefer an independently validated inducible loss of KCNT1 for C/D. For an acute pharmacological implementation, use VU0606170 as a **candidate probe** with matched vehicle, measured target engagement, an occlusion check in KCNT1-deficient cells and rescue by restored KCNT1. Require ≥90% suppression of the genetically identified current and no material residual probe effect after depletion. At partial block use the measured fraction in the model and withhold the full-block classification. Check KCNT2, SK4/KCNN4, input resistance and sodium current. Demonstrate ANO3 depletion with two independent reagents and restore with untagged, expression-matched ANO3. These specificity controls are additional checks beyond the four analytical arms.

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] [VU0606170 reduced cortical calcium oscillations](https://pubmed.ncbi.nlm.nih.gov/33143429/) in culture. [Loxapine activates sodium-activated potassium channels](https://pmc.ncbi.nlm.nih.gov/articles/PMC11060434/) and [quinidine inhibits Slack](https://pubmed.ncbi.nlm.nih.gov/35369761/). [Mouse Y777H experiments](https://pubmed.ncbi.nlm.nih.gov/37873369/) found opposite excitability changes in PV and SST neurons despite increased subthreshold current in both.

[INFERRED PHYSICAL BOUND] Neither an opener nor a blocker alone proves target specificity. Loxapine is at most an opposite-direction probe and quinidine alone is inadequate for attribution. Localize the primary experiment to excitatory cells. Repeat the decisive contrasts in inhibitory cultures or mixed circuits as a separate transfer test. An intact effect of an inhibitor in target-deficient cells invalidates that inhibitor comparison.

## Measurements and stopping rules

1. [INFERRED PHYSICAL BOUND] Register fields and individual spines before the challenge. Record 5 minutes of baseline firing, spine calcium, PS, synapse count and membrane integrity. Start the same challenge at time zero. Measure voltage continuously during the first minute and in identical windows around 1, 5, 15 and 60 min. Collect independent endpoints at 24, 48 and 72 h. A pre-existing knockdown difference at time zero must be reported separately from the evoked change.
2. [INFERRED PHYSICAL BOUND] Use perforated current clamp for spontaneous and standardized evoked firing, spike width at 0 mV, threshold, rheobase, burst intervals and after-hyperpolarization. Record a matched voltage-clamp series on sister cells for the outward current density at +60 mV at fixed internal sodium and for the sodium-response curve. Record surface abundance and capacitance. A Na-to-Li subtraction includes other currents. Use the difference abolished by KCNT1 loss and recovered by rescue to identify the KCNT1 contribution.
3. [INFERRED PHYSICAL BOUND] Track spine calcium, an ER calcium reporter and an extracellular PS readout at the same identified spines. Use an activity-independent synapse denominator and separately report the active-particle gate used in the [Shroff preprint](https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/). Register baseline contacts, subsequent contacts lost, and mean endpoint fluorescence across all retained viable contacts. Quantify dye uptake, caspase activation, debris, total PS and synaptic area alongside PS. Report loss and death as separate outcomes with bounds assigning lost contacts high or low PS. Do not select only active or surviving spines without this check.
4. [INFERRED PHYSICAL BOUND] Annexin V can itself mask PS and requires extracellular calcium. Use terminal labeling in randomized sister wells for the main endpoint, constant assay calcium, a second PS probe and a separate probe-free physiology arm. Confirm time resolution and lack of probe-dependent firing changes. Keep probe out of the delayed engulfment arm until its endpoint. The published [masking experiment](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) makes this control especially important.
5. [INFERRED PHYSICAL BOUND] Replay the control voltage waveform or missing conductance and independently match **local spine calcium** including the early peak and integrated signal, within a proposed ±10%. Record the fraction meeting this tolerance without selecting cells based on outcome. A restored somatic spike count cannot establish local calcium matching. If matching fails, the mediation test is inconclusive. Measure store-operated entry, surface ORAI1 and calcium-dependent potassium current in parallel if firing changes without a KCNT1 effect.

## Quantitative predictions

[IN-SILICO SIMULATION] The numerical targets below apply only to the reference transfer, complete functional loss, fixed drive 7, and the 60-minute modeled PS fraction. The human fluorescence and modeled lipid fraction have different scales. A and C are controls at the same KCNT1 state as B and D. The current interaction is (D − C) − (B − A), with outward current positive. Rat current values set the scale by construction. [All 72 conditions](results/factorial.csv) · [Contrasts](results/signatures.csv)

| [IN-SILICO SIMULATION] Model | B − A current, pA/pF | B − A Hz | B / A mean Ca | B / A PS | D / C PS | Current interaction | D − C Hz |
|---|---:|---:|---:|---:|---:|---:|---:|
| M1 lipid alone | 0 | 0 | 1.00 | 0.500 | 0.595 | 0 | 0 |
| M2 electrical alone | −44.42 | +39.47 | 4.22 | 1.423 | 1.000 | +44.42 | 0 |
| M3 both routes | −44.42 | +39.47 | 4.22 | 0.500 | 0.364 | +44.42 | 0 |
| M4 alternative calcium-sensitive current | 0 | 0 | 1.45 | 0.500 | 0.670 | 0 | +52.63 |

[IN-SILICO SIMULATION] At **half** block M3 gives a +22.21 pA/pF interaction and a PS ratio of 0.427. M2 gives the same current interaction and a PS ratio of 1.186. With the control calcium trajectory imposed at intact KCNT1 the expected PS ratios are 0.500, 1.000, 0.281 and 0.385 in model order. The model keeps its fitted lipid term fixed throughout.

[INFERRED PHYSICAL BOUND] Predeclare paired donor-level contrasts after background correction. Use the mean PS intensity for each donor and arm, compute log(D/C), then average donors. Report B/A, absolute arm means, baseline-adjusted contrasts and the extra interaction versus vehicle. With a substantial baseline difference, an amyloid-specific claim requires the extra interaction. A signal near the background floor invalidates ratios. Include all batches and average repeated measurements within person before inference, with a nested mixed-model sensitivity analysis.

[INFERRED PHYSICAL BOUND] Proposed decision margins for **two primary contrasts** use simultaneous Bonferroni 97.5% two-sided intervals. Validate measurement precision and recalculate margins in separate pilot material before locking the study.

| [INFERRED PHYSICAL BOUND] Current interaction | D / C PS | Interpretation under successful controls |
|---|---|---|
| Entire interval within ±10 pA/pF | Upper limit <0.80 | M1 pattern. Check M4 with residual firing and other currents. |
| Lower limit >10 pA/pF | Entire interval within 0.80–1.25 | M2 pattern. A lower B/A still requires a measured reversal of the calcium response. |
| Lower limit >10 pA/pF | Upper limit <0.80 | M3 pattern. Test parallel pathways and lipid return. |
| Entire interval within ±10 pA/pF | Within 0.80–1.25 | Neither large effect detected under these conditions. |
| Any interval spanning boundaries or opposite signs | Any | Inconclusive or outside the proposed models. |

[IN-SILICO SIMULATION] [12,000 repeated mock experiments per cell](results/design.csv) assume independent Gaussian errors in donor contrasts. With 24 donors, paired SDs 12 pA/pF and 0.24 log units, M1, M2 and M3 were correctly classified in 89%, 96% and approximately 100% of repeats. At SDs 24 and 0.40, those figures fell to 2%, 29% and approximately 100%. These are conditional design checks with large assumed effects. No donor variance estimate was available to justify a fixed sample size. M4 can be misclassified as M1 by these two endpoints alone.

## A positive M3 result needs one more test

[IN-SILICO SIMULATION] For D, a **4.0 to 0.764 minute** change in PS return half-time reproduces the one-hour signal without changing outward scrambling. If both start at zero external PS, outward suppression predicts 2.12% versus faster return 7.35% at 1 min, and 7.17% versus 10.69% at 5 min. Both approach 10.73%. [Counterexample](results/counterfeit.csv)

[INFERRED PHYSICAL BOUND] Measure the initial externalization slope and washout separately with matched starting PS, including intracellular return and ATP11A/C function. ATP11C can mediate inward PS transport in [human-cell experiments](https://pubmed.ncbi.nlm.nih.gov/24904167/). A nonzero starting fraction changes both slopes. Re-estimate using the measured baseline. Test purified forms 1, 2 and 3 at matched accessible density, orientation, calcium and lipid composition, with empty membranes, leakage controls and ANO6 as a positive control. A reconstitution assay of [this kind](https://www.nature.com/articles/s41467-019-11753-1) tests intrinsic capacity.

[INFERRED PHYSICAL BOUND] To attribute *both* effects to one interface, first map a reproducible ANO3–KCNT1 contact in neurons, then test a separation-of-function rescue that disrupts that contact while preserving expression, location, calcium response and independent lipid transport. Compare with wild-type rescue and untagged N-terminal swaps. If altered KCNT1 coupling leaves PS unchanged under matched calcium, a required shared interface fails. If the two readouts move together, also exclude a shared trafficking defect. No residue in the current structure set qualifies as a validated interface mutant.

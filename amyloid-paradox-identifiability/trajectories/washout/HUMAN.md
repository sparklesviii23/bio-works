# How to distinguish binding, neutralization and a transient increase

[Main findings](README.md) · [Derivations](METHODS.md) · [Assay sensitivity](results/assay_sensitivity.csv)

## What is already measurable?

A rise in total CSF protofibril (PF) signal can reflect complex accumulation, mobilization from tissue, a change in transport or a change in the mix of assemblies the assay detects. A single assay does not separate these explanations. Some trials do report complementary measurements.

| Evidence | What it establishes | What remains open |
|---|---|---|
| [Horie et al., CTAD slides 5–10](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/CTAD-2025/Horie-et-al_Effects-of-LEC-on-PF_CTAD25-final.pdf?hash=304348d8-7554-4f86-97fb-c184adfe48ae#page=5) and [AAN 2026 abstract](https://index.mirasmart.com/AAN2026/PDFfiles/AAN2026-003993.html) | The investigators reported no detected lecanemab interference for their lecanemab capture / 3D6 detection PF assay. The month-12 treatment contrast was positive. | Neither free PF nor biological activity was reported separately. Greater PF change among participants reaching a low PET value is a post-randomization association. |
| [MEDI1814 trial, Figure 5](https://pmc.ncbi.nlm.nih.gov/articles/PMC11567870/) | Human free Aβ42 fell as total Aβ42 rose. | These peptide measurements do not identify free PF during lecanemab treatment. |
| [Solanezumab CSF study](https://pmc.ncbi.nlm.nih.gov/articles/PMC6258891/) | Total Aβ40/42 increased. Free responses varied by analyte and study. The mean trough antibody to baseline peptide molar ratio in EXPEDITION3 was 0.267. | Even two usable sites per antibody would correspond to 0.534 sites per baseline peptide at that mean ratio. This illustrative capacity calculation does not measure occupancy at synapses, apply to all doses or prove the reason for failure. |
| [INTERCEPT-AD, section 2.8](https://pmc.ncbi.nlm.nih.gov/articles/PMC12184067/) | Sabirnetug–oligomer complexes were measured in CSF using capture specific to the drug and an oligomer-directed detector. | Complex signal in arbitrary units does not give the fraction of total oligomers bound. A compatible denominator is necessary. |
| [Crenezumab phase 2 analysis](https://pmc.ncbi.nlm.nih.gov/articles/PMC6771589/) and [CREAD trials](https://pmc.ncbi.nlm.nih.gov/articles/PMC9486635/) | Investigators measured CSF oligomers longitudinally. A lower oligomer signal in the earlier subset did not translate into an established phase 3 clinical benefit. | An oligomer assay alone is insufficient to infer clinical mediation. |
| [Xu et al., 2026](https://pmc.ncbi.nlm.nih.gov/articles/PMC13206186/) | A 71A1-based assay and a lecanemab-based assay showed different sensitivity to smaller and larger assemblies. | This was separate assay work. It does not specify the cross-reactivity of every platform or show that a hidden spike occurred. |

### How much can affinity tell us?

[Phase 1 lecanemab data, Table 5](https://pmc.ncbi.nlm.nih.gov/articles/PMC4822297/) report mean CSF antibody concentrations of 263 and 116 ng/mL at 24 hours and 14 days after the last infusion in one cohort. At 150 kDa these are about 1.75 and 0.77 nM. [Söderberg et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC10119362/) reported apparent binding constants of about 0.97 and 0.16 nM for small and large synthetic protofibrils. As an illustration, if 0.77 nM were free and accessible at equilibrium, these constants would imply about 44% and 83% binding. If only a tenth were accessible, the values would fall to 7% and 32%.

These are independent measurements in different settings. The comparison illustrates sensitivity to access and species. Total lumbar drug is not necessarily local free antibody. [Human brain extract binding experiments](https://doi.org/10.1002/alz.71350) found overlapping accessible aggregate populations and complicate assumptions based on synthetic preparations. [In vitro nanospectroscopy](https://doi.org/10.1021/cbmi.5c00188) found no fragmentation under the conditions studied. [Fc-dependent plaque removal in experimental models](https://doi.org/10.1038/s41593-025-02125-8) provides another route to plaque loss. Human PF yield per unit of plaque loss remains unknown.

Existing quantitative systems pharmacology models already represent several of these processes, including [binding to different assembly states](https://doi.org/10.1002/psp4.12876) and [aggregation and antibody-mediated removal](https://doi.org/10.1002/psp4.12912). The present analysis deliberately reduces the dynamics to ask which explanations can be distinguished using the published summaries.

## Do changing correlations demonstrate neutralization?

No. Testing a correlation against zero in each arm separately asks a different question from testing whether the correlations differ. The sponsor's [patent application, Tables 18–19](https://patents.google.com/patent/WO2025260029A1/en) gives the underlying 18-month correlations for **percentage changes** and additional decimal places for the group means. This is supplementary sponsor material from the same study, with no independent replication. The [transcribed changes](supplementary.csv) reproduce the conference values after rounding.

| Correlate of PF change | Placebo r | Lecanemab r | Approx. absolute z with 96 / 90 | Approx. absolute z with 127 / 126 |
|---|---:|---:|---:|---:|
| Total tau | 0.286 | 0.206 | 0.57 | 0.67 |
| p-tau181 | 0.304 | 0.158 | 1.04 | 1.21 |
| Neurogranin | 0.262 | 0.173 | 0.63 | 0.73 |
| MTBR-tau243 | 0.252 | 0.123 | 0.90 | 1.05 |

We calculated the absolute difference of Fisher-transformed correlations divided by √[1/(nₚ−3) + 1/(nₜ−3)]. The first scenario gives each correlation all PF observations shown at month 18. The deliberately generous second scenario gives it every participant with any follow-up, including those without that visit. Using fewer complete pairs increases this approximate standard error at fixed r. None of the four contrasts reaches 1.96 even under the generous scenario. These are our approximate diagnostics assuming independent arms and ordinary Pearson correlations, not trial-reported interaction tests. Actual paired counts, outliers, baseline dependence of percentage changes and missingness matter. We cannot conclude equality either. [Input](correlations.csv) · [Calculations](results/association_check.csv)

## What would count as evidence in human samples?

The following is a proposed analysis of paired, consented trial material. The first step is to check the inventory and handling history. Stored samples can address occupancy only if the free/complex distribution survives collection and storage or can be validly reconstructed. If only late samples exist, that analysis can test late effects but cannot exclude an early rise.

**Use three distinct endpoints.** Occupancy asks which molecules are drug-bound. Functional neutralization asks whether binding lowers harmful activity per unit and whether the whole specimen is less active. A clinical mechanism asks whether this change occurs at relevant sites in people and contributes to preserved function. Each needs its own evidence.

1. **Quantify compatible fractions on the same specimen.** Include a total assay validated in the presence of drug, an operationally free assay and a direct drug–assembly complex measurement. Use compatible calibrators and require total ≈ free + bound within independently established recovery limits. Check selective loss, dilution, post-collection dissociation, matrix effects, epitope masking and cross-reactivity. Record free and total drug. Repeat for a small-oligomer channel with distinct capture specificity, and measure Aβ40/42 separately. A difference of two large signals alone is a poor estimate of a small free pool. [Bioanalytical issues with free and total targets](https://pmc.ncbi.nlm.nih.gov/articles/PMC3032085/)
2. **Measure Aβ-dependent activity independently of the binding assay.** Prespecify one blinded functional readout, orient it so higher means more impairment, and compare the native mixture, an appropriate mock control and a matched Aβ-depleted condition. Verify specificity and whether material other than Aβ is removed. Compare equal amounts of characterized free and complexed material, controlling for assembly size and preferential capture. Require agreement with a second readout and a validated reconstitution check where possible. If complexes cannot be kept intact, their residual activity remains unresolved.
3. **Exclude antibody carryover as an explanation.** Include drug-only controls and pretreatment or placebo samples with matched antibody added after collection. A drug can suppress an ex vivo response even if harmful exposure in the brain never fell. [Human CSF functional study](https://doi.org/10.1186/s13195-023-01361-z) and [synaptic plasticity study](https://pmc.ncbi.nlm.nih.gov/articles/PMC2685151/) illustrate the distinction. An equivalent effect from post-collection addition prevents attribution to in vivo neutralization.
4. **Distinguish a pulse from steady protection.** Align samples to the actual treatment and sampling times. Compare baseline, early exposure, the next trough, the period of rapid PET change, and later visits against matched placebo. If new research sampling is necessary, stagger early windows across participants within an approved design. Use exposure and assay validation data to choose windows before looking at outcomes. Match volume, time of day, collection frequency and handling. [Serial sampling can change CSF Aβ](https://pmc.ncbi.nlm.nih.gov/articles/PMC4518529/). A narrow individual pulse may disappear in a group mean.
5. **Estimate washout independently.** Use paired drug exposure, complex kinetics and any validated turnover observations. For one class the net input over an interval equals ΔT + ∫(kF + cC)dt. Subtract independently constrained non-plaque production to test whether an excess source is required. Without that constraint, even perfect free and bound concentrations do not identify tissue of origin. [Human transport models](https://www.nature.com/articles/s42003-022-03037-0) distinguish regional exchange, CSF transit and competing loss routes. Monomer turnover cannot simply be assigned to PF complexes.

### A quantitative decision rule

For a single additive class, define H as a calibrated Aβ-specific impairment signal in free-equivalent units. With matched free potency and C > 0, η = (H−F)/C. Estimate η together with uncertainty in all three quantities. Near-zero C makes this unstable. A value outside [0,1] challenges the assumed scale, mixture or residual-activity model. Do not truncate it silently. Multiple classes need extra measurements or bounds on their activities. Validate additivity before interpreting this ratio.

For a matched class and an untreated comparison, a useful bound follows even without a precise estimate of η. Suppose simultaneous bounds on residual activity are η_low to η_high, free and bound concentrations have been calibrated and the comparison has free concentration Fₚ. For positive C, calculate the break-even value

```text
η* = (Fₚ − F) / C
```

If η_high < η*, modeled activity is lower for every allowed residual potency. If η_low > η*, it is higher for every allowed value. Straddling the cutoff leaves the direction unresolved. Allow concentration uncertainty by requiring the upper simultaneous limit on F + η_high C to fall below the lower limit on Fₚ for a conservative reduction claim. With the illustrative 30% binding example, F = 1.113, C = 0.477 and Fₚ = 1.19, so retained activity must be below 16.1% to support a reduction. This rule assumes equal free potency and a single class. A sufficiently large contribution from unmeasured species defeats a whole-fluid interpretation.

For whole fluid, let D be the impairment of the mock-treated sample minus that of its matched Aβ-depleted sample, on the same scale. The primary contrast at a prespecified late visit is the difference of changes in D between randomized groups. Estimate a baseline-adjusted group-by-visit model with participant-level dependence. Report effects and simultaneous confidence intervals across prespecified early windows. Predefine any meaningful effect margins from assay repeatability and biological calibration. Blind laboratory staff, distribute arms and visits across batches, account for quantification limits and examine differential follow-up, adverse-event interruptions and sensitivity to missing data. A non-significant difference is insufficient to claim inactivity.

| Observation, after assay controls | Inference supported | What could defeat it |
|---|---|---|
| More complexes and less free PF, independent total closes | Binding and redistribution among measured forms | Recovery bias, altered transport, a different unmeasured assembly |
| Equal-amount complexes have lower specific activity, and the upper confidence limit on the late treated-minus-placebo change in D is below zero | Functional attenuation and less Aβ-dependent impairment in sampled fluid | Drug carryover, composition changes or failed specificity controls |
| Validated residual activity is below a prespecified equivalence margin | Near-complete neutralization within that assay's resolution | A wide interval crossing the margin leaves it unresolved |
| Early free assembly and D both increase versus matched controls with lower simultaneous limits above zero, then resolve | A transient Aβ-associated functional signal in fluid | A rise only in total PF, sampling drift or an unrelated change in fluid transport |
| Late D falls but early observations are missing | Late attenuation remains possible | No conclusion about a missed early pulse |

### Can a negative result exclude an early pulse?

Consider a baseline-adjusted excess signal Z(t) with a defensible external bound L on the absolute rate of change. If simultaneous upper limits at neighboring visits are U₀ and U₁, each gives an upper limit inside a gap of duration Δ. At time x after the first visit these are U₀ + Lx and U₁ + L(Δ−x). The smaller is no greater than their average. Thus every point in that interval satisfies

```text
Z(t) ≤ (U₀ + U₁ + LΔ) / 2
```

To exclude a prespecified flare magnitude m, require that upper bound to be below m in every covered interval. With a common upper limit U < m, spacing shorter than 2(m−U)/L suffices. This requires a justified rate bound for the measured signal, simultaneous uncertainty control and coverage of the whole interval. Without a rate or minimum-duration constraint, an arbitrarily narrow continuous peak can fit between any finite set of visits. A bound on the group mean in CSF cannot exclude individual events or a faster tissue pulse. The CLARITY AD totals supply neither the early activity samples nor such a rate bound.

**Source, location and clinical mediation remain separate questions.** Even a positive fluid result requires a validated relation to brain exposure and linked synaptic outcomes to support an in vivo mechanism. Randomization of treatment does not randomize the mediator. Plaque loss, changes in tau, inflammatory responses and other pathways can coexist.

## Clinical comparisons used as constraints

Effects below are drug minus placebo. Different scales, populations and visits prevent a direct ranking or a causal comparison of antibody targets.

| Trial | Clinical contrast and 95% interval | What the comparison constrains |
|---|---|---|
| [EXPEDITION3](https://www.nejm.org/doi/full/10.1056/NEJMoa1705971) | ADAS-Cog14 at week 80, −0.80 [−1.73, 0.14] | No significant primary benefit with solanezumab in mild dementia |
| [A4](https://www.nejm.org/doi/10.1056/NEJMoa2305032) | PACC at week 240, −0.30 [−0.82, 0.22] | No significant primary benefit in preclinical disease. PET increased by 11.6 vs 19.3 CL |
| [CLARITY AD](https://www.nejm.org/doi/full/10.1056/NEJMoa2212948) | CDR-SB at month 18, −0.45 [−0.67, −0.23] | Less mean worsening with lecanemab |
| [TRAILBLAZER-ALZ 2](https://jamanetwork.com/journals/jama/fullarticle/2807533) | iADRS in the combined population at week 76, +2.92 [1.51, 4.33] | Less mean worsening with donanemab |
| [GRADUATE I and II](https://www.nejm.org/doi/full/10.1056/NEJMoa2304430) | CDR-SB at week 116, −0.31 [−0.66, 0.05] and −0.19 [−0.55, 0.17] | PET differences −66.44 and −56.46 CL with no significant primary benefit in either trial |

# Living participants and the period after treatment

[Study overview](README.md) · [Study 201 figure data](data/gap.csv) · [External observations and rates](data/living.csv)

[INFERRED BOUND] **Three questions require different evidence.** A scan can help track retained terminals. A protein ratio can predict who declines. A treatment interruption can test whether an advantage persists. None of those measurements alone establishes whether glia destroyed a functioning synapse. Here the tissue label includes in vivo brain imaging and CSF from observational cohorts. Each table inherits the evidence label immediately above it unless the row carries its own.

## Did cognition rebound after treatment stopped?

[OBSERVED HUMAN TRIAL] [McDade et al., Study 201, Methods, Results and Fig. 7](https://pmc.ncbi.nlm.nih.gov/articles/PMC9768996/#Fig7) report a 90-day follow-up and return for an open-label extension (OLE) after a variable interruption. The average interruption was **24 months, range 9–59** across extension entrants. Of 856 randomized, 552 finished the core and 180 volunteered for the extension across all arms. The clinical comparison in the gap analysis selects people with global CDR 0.5 or 1 at return. Both prior groups were off treatment during the gap. This was a phase 2 study separate from CLARITY AD.

[OBSERVED HUMAN TRIAL] Figure 7E and G show worsening from core baseline, mean ± approximate standard error (n), for the prior placebo arm and the prior active arm labeled “10 bi-Weekly”. The gap column subtracts the active mean from placebo. Month 18 means are approximate. Other means are printed on the graph.

| Outcome | Visit | Prior placebo | Prior lecanemab | Gap, points |
|:--|:--|--:|--:|--:|
| CDR-SB | Month 18 | ≈1.14 ± 0.24 (38) | ≈0.28 ± 0.28 (29) | ≈0.86 |
| CDR-SB | 90 days later | 1.28 ± 0.26 (38) | 0.45 ± 0.30 (29) | 0.83 |
| CDR-SB | OLE entry | 1.80 ± 0.32 (40) | 1.14 ± 0.37 (31) | 0.66 |
| ADAS-Cog14 | Month 18 | ≈4.3 ± 1.0 (39) | ≈0.7 ± 1.2 (26) | ≈3.6 |
| ADAS-Cog14 | 90 days later | 4.33 ± 1.1 (37) | 0.69 ± 1.3 (26) | 3.64 |
| ADAS-Cog14 | OLE entry | 16.64 ± 1.4 (40) | 11.94 ± 1.7 (28) | 4.70 |

[INFERRED BOUND] **Digitization.** In the [769 × 1006 source image](https://pmc-oa-opendata.s3.amazonaws.com/PMC9768996.1/13195_2022_1124_Fig7_HTML.jpg), use zero-based vertical pixel coordinates measured from the top. For CDR-SB, y ≈ 663.2 to 542.3 spans 0 to 2 points. The month 18 error bars span approximately 579.5–609 and 629–663. Their midpoints estimate the means. For ADAS, y ≈ 922 to 815.5 spans 0 to 15 points, with month 18 bars at 884–898 and 909–925. All listed SEs use half the cap-to-cap height on the corresponding scale. A one-pixel error is about 0.017 CDR-SB or 0.14 ADAS points before subtraction. Use these as approximate checks. Figure 9 presents a separate summary with different values and cell sizes.

[INFERRED BOUND] **How much rebound could this miss?** Assuming independent arms, the marginal CDR-SB gap SEs are about 0.37, 0.40 and 0.49. If correlation between month 18 and follow-up mean estimates is ρ in each arm, sum the two arm variances `SE₀² + SE₁² − 2ρ SE₀ SE₁` and take the square root. At ρ = 0, 0.5 or 0.9 the SE of the approximately 0.03-point erosion by day 90 is 0.54, 0.38 or 0.17. For the approximately 0.20-point erosion by OLE entry it is 0.61, 0.44 or 0.22. The covariance is unavailable. Selection on returning and still having early disease, plus changing denominators, can bias both contrasts. The means weigh against a large *immediate* disappearance of the entire advantage in these returnees. They leave room for a partial or slow reversible component. There was no randomized continuation group to measure what these same participants would have gained by continuing.

## Which markers came back?

[OBSERVED HUMAN TRIAL] [Study 201, Fig. 7B–D](https://pmc.ncbi.nlm.nih.gov/articles/PMC9768996/#Fig7) gives the following changes from core baseline in the prior active arm. [Bhagunde et al., Fig. 3 and Results](https://pmc.ncbi.nlm.nih.gov/articles/PMC13095857/) also report GFAP. The percentages refer to reversal of a prior change as reported by the investigators. Different visits and assays have different denominators.

| Marker | Month 18 (n) | OLE entry (n) | Reported reversal during interruption |
|:--|--:|--:|--:|
| Amyloid PET, Centiloids | −82.5 (19) | −76.4 (10) | ≈6 CL |
| Plasma Aβ42/40, standardized | +1.05 (24) | +0.55 (25) | 47% |
| Plasma p-tau181, standardized | −0.52 (30) | −0.40 (20) | 24% |
| Plasma GFAP | — | — | 30% |

[OBSERVED HUMAN TRIAL] The [Study 201 registry, results outcome 13](https://clinicaltrials.gov/study/NCT01767311?tab=results) reports other denominators in the OLE set. For the same core active arm, mean PET changes from core baseline were −78.022 CL (n = 13) and −61.031 CL (n = 15). The [FDA review, p. 425](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=425) also flags insufficient CSF neurogranin stability data for the sample storage duration in Studies 201 and 301.

[INFERRED BOUND] I found no post-interruption CSF neurogranin time course in the [registry record](https://clinicaltrials.gov/api/v2/studies/NCT01767311) or either gap report. Differences between those cross-visit means do not estimate a paired annual rate. A fixed 24-month measurement cannot be recovered from a range of follow-up times. Plasma Aβ42/40 does not measure free synaptic protofibrils.

[IN-SILICO SIMULATION] A [published exposure-response model, Results and Discussion](https://pmc.ncbi.nlm.nih.gov/articles/PMC13095857/) estimates approximate half-times for loss of marker response of 0.5 years for plasma Aβ42/40, 1.6 for plasma p-tau181, 1.7 for plasma GFAP and 12.1 for amyloid PET in the referenced plaque model. These fitted constants cannot supply a measured recovery time for silenced synapses.

## What size of structural signal is plausible?

[OBSERVED HUMAN TISSUE] [Vanderlinden et al., Methods §2, Fig. 1 lower panel and §3.3](https://pmc.ncbi.nlm.nih.gov/articles/PMC11848342/#alz14412-fig-0001) studied 30 people with amnestic mild cognitive impairment at baseline and rescanned 21 after two years. The 26 healthy controls had no longitudinal scans. With partial-volume correction and centrum semiovale as reference, [¹¹C]UCB-J uptake ratios declined across all six regional masks. The masks approximate Braak anatomy. All participants with impairment entered at global CDR 0.5. This is one cohort observed across regions.

[OBSERVED HUMAN TISSUE] [Figure 1](https://pmc-oa-opendata.s3.amazonaws.com/PMC11848342.1/ALZ-21-e14412-g003.jpg) labels the within-group changes above the red and blue points. P values are unadjusted.

| Braak region | I | II (hippocampus) | III | IV | V | VI |
|:--|--:|--:|--:|--:|--:|--:|
| 2-year SUVR change | −7.2% | −6.0% | −6.0% | −5.6% | −5.7% | −6.3% |
| P | 0.005 | 0.0002 | 0.001 | 0.0005 | 0.001 | 0.0008 |

[OBSERVED HUMAN TISSUE] Baseline regional tau correlated with the subsequent SV2A change in regions I and II (Spearman −0.51 and −0.52, both nominal P = 0.02), with all P > 0.4 in III–VI. In a separate [eight-person longitudinal AD sample](https://pubmed.ncbi.nlm.nih.gov/35976998/), the authors reported [no significant regional change in UCB-J distribution volume ratios at 12–18 months, Fig. 3B in their preprint](https://www.medrxiv.org/content/10.1101/2021.08.11.21261851v1.full.pdf#page=4).

[INFERRED BOUND] Approximating a two-year fractional decline d with constant exponential decay gives `−ln(1−d)/2` per year. The hippocampal value is **0.03094/year**, with 0.02881–0.03736 across the six regions. That spread describes regional variation. It excludes sampling uncertainty. Applying this rate to synapse numbers assumes stable tracer availability per contact, stable reference uptake and negligible replacement. Even then a net decline cannot separate gross removal from formation without the latter assumption.

[OBSERVED HUMAN TISSUE] In a [28-day repeatability study](https://pubmed.ncbi.nlm.nih.gov/34013797/) of nine controls and eight participants with AD, whole gray matter signed test–retest differences were −2.2% ± 8.5 for distribution volume and +0.4% ± 12.0 for the distribution volume ratio. In [seven healthy volunteers during visual stimulation](https://pubmed.ncbi.nlm.nih.gov/32757741/), tracer influx rose 34.3% in primary visual cortex while the binding potential changed −0.2% ± 9.6 (P = 0.94).

[INFERRED BOUND] Whole-brain repeatability of a kinetic endpoint cannot calibrate regional static SUVR error. Measure repeatability for the actual region, scanner, reference, reconstruction and interval. A small or imprecise PET contrast cannot establish equal synapse numbers. A functional readout alongside PET helps distinguish restored signaling from preserved terminals.

## What can the CSF ratio tell us?

[OBSERVED HUMAN TISSUE] [Oh et al., PMID 40164724, Fig. 1 and Methods](https://pmc.ncbi.nlm.nih.gov/articles/PMC12092275/) assembled CSF data from 3,397 people across Stanford, Knight-ADRC, ADNI, DIAN, BioFINDER2 and Kuopio. On the specified SomaScan assay, the ratio score is a difference of standardized log₁₀ signals, `(log₁₀ YWHAG.1 − 3.425)/0.183 − (log₁₀ NPTX2 − 4.099)/0.171`. In the A+T₁+ analysis of 898 participants the incremental cross-sectional R² above CSF p-tau181/Aβ42 was 0.27. In the separate BioFINDER2 tau PET comparison (Fig. 1j–k, 512 Aβ-positive participants), the additional 0.11 in R² over CSF Aβ42/Aβ40 plus tau PET uses **YWHAZ** as the numerator. The study also reported a distinct plasma signature.

[OBSERVED HUMAN TISSUE] [Full text, Fig. 4f–g and Cox methods](https://www.nature.com/articles/s41591-025-03565-2) give the following prospective A+T₁+ results over 1–15 years. Models include age, sex, APOE4, p-tau181/Aβ42, neurofilament light, neurogranin and baseline impairment where relevant. The article describes excluding GAP-43 due to redundancy. The [abstract](https://pubmed.ncbi.nlm.nih.gov/40164724/) uses narrower or different outcome descriptions. The rows follow the full analysis and figure.

| Baseline sample | Event | Adjusted hazard ratio per SD higher baseline score | P |
|:--|:--|--:|--:|
| 520 with MCI through mild dementia, ADNI, Knight-ADRC and Stanford | Higher impairment stage | 2.24 | 8.16 × 10⁻¹⁶ |
| 171 cognitively normal, ADNI and Knight-ADRC | Dementia onset, at least two stages | 2.97 | 7.03 × 10⁻⁴ |

[OBSERVED HUMAN TISSUE] In the separate MCI stratification (n = 397, Fig. 5b), 17/77 in score group 0 and 93/133 in group 2 progressed. The adjusted hazard ratios relative to group 1 were 0.27 and 2.30.

[INFERRED BOUND] A baseline hazard ratio cannot be used to convert a within-person drug response into months of protection, a pruning rate or CDR-SB points. Report both component proteins. The same ratio can arise from different changes in its numerator and denominator.

[OBSERVED NEURON/PRECLINICAL] [Mouse experiments with Nptx2 and complement](https://pubmed.ncbi.nlm.nih.gov/36989373/) found greater C1q-dependent microglial engulfment and excitatory synapse loss in deficient animals. This gives a reason to consider dependence between panel components.

[OBSERVED HUMAN TRIAL] In [DIAN-TU-001, Results](https://pmc.ncbi.nlm.nih.gov/articles/PMC11059071/), the year-four gantenerumab minus placebo estimates were **−242.43 pg/mL** for CSF neurogranin (P < 0.001) and **+1.06 ng/mL** for CSF sTREM2 (P = 0.04). This was a different antibody in dominantly inherited disease.

[INFERRED BOUND] A decline in injury markers can coexist with elevated microglial signaling. Treating sTREM2 as a direct, sign-fixed assay of synaptic engulfment would miss that possibility. Separate total C1q, activated complement fragments, plaque removal and synapse-associated material whenever possible. A direct glial mechanism test still needs selective perturbation or a validated readout of glial removal of living contacts.

## Do decreases in CSF synaptic proteins always signal recovery?

[OBSERVED HUMAN TISSUE] In the [longitudinal ADNI analysis, Tables 1–3](https://pmc.ncbi.nlm.nih.gov/articles/PMC6110083/), 16 amyloid-positive participants with symptomatic Alzheimer’s disease had estimated annual slopes of −232.43 ± 58.9 pg/mL for neurogranin and −0.172 ± 0.088 pg/mL for SNAP-25, about −6.9% and −2.5% of baseline. MMSE also fell by 2.49 ± 0.3 points/year. Among 58 amyloid-positive participants with MCI the corresponding CSF slopes were −38.63 ± 23.6 and −0.0387 ± 0.037 pg/mL/year. Errors here are SEs. [Observational data](data/observational_csf.csv)

[INFERRED BOUND] A within-person decrease can accompany worsening. A randomized treatment contrast measures a different quantity. Release, remaining source tissue and clearance can all affect a fluid level. Applying these observational slopes to fill gaps in CLARITY would conflate disease stage, assay scale and treatment assignment.

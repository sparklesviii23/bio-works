# Which human comparisons distinguish inflammation from impaired drainage?

[INFERRED BOUND] **Faster plaque loss can coexist with fewer observed edema cases.** The most informative comparison here randomized participants between two antibodies and used a common MRI protocol. It challenges a universal claim that each Centiloid removed carries the same edema hazard. It leaves both an immune response at the vessel wall (M2) and a buildup of mobile material along drainage pathways (M3) plausible. The other studies below challenge specific assumptions used to turn those mechanisms into predictions.

## The randomized comparison with the same scan schedule

[OBSERVED HUMAN TRIAL] [TRAILBLAZER-ALZ 4, Methods, Tables 1–3 and Figures 1–5](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089073/) randomized 74 participants per arm. [NCT05108922, Participant Flow](https://clinicaltrials.gov/study/NCT05108922?tab=results) reports 71 exposed to donanemab and 69 to aducanumab, of whom 58 and 55 completed the study. Treatment was open label with centrally blinded MRI and PET review. Both products are IgG1. Starting amyloid means were 97.2 and 102.3 CL. The regimens differed in titration and target binding. Only donanemab had PET-triggered cessation, assessed at weeks 24 and 52, with continued follow-up.

[OBSERVED HUMAN TRIAL] [Extracted arm data](data/natural_alz4.csv) and [PET contrasts](data/natural_alz4_contrasts.csv) use the registry's same-time **Mean Absolute Change From Baseline** outcomes in the overall population, identifiable in [the registry results](https://clinicaltrials.gov/study/NCT05108922?tab=results) and the [structured record](https://clinicaltrials.gov/api/v2/studies/NCT05108922) under resultsSection → outcomeMeasuresModule. Positive values below denote removal, reversing the sign of change and both confidence bounds. Each arm entry gives least-squares mean CL removed (SE), then analysis n.

| [OBSERVED HUMAN TRIAL] Visit | Donanemab | Aducanumab | Extra CL removed by donanemab (SE) | 95% CI |
|---|---:|---:|---:|---:|
| Week 24 | 62.104 (3.6898), 66 | 16.413 (3.7685), 64 | 45.691 (4.6132) | 36.54–54.84 |
| Week 52 | 80.03 (2.973), 67 | 56.06 (2.977), 65 | 23.97 (4.231) | 15.60–32.35 |
| Week 76 | 84.22 (2.905), 67 | 72.18 (2.883), 65 | 12.04 (4.120) | 3.88–20.19 |

[OBSERVED HUMAN TRIAL] At week 24, the registry ANCOVA adjusts for baseline PET, ε4 carrier status and age. The 52- and 76-week mixed models for repeated measures also include visit and treatment-by-visit effects. The registry model denominators differ from the observed binary clearance denominators in Figures 2 and 3. Counts below 24.1 CL were 25/66 and 1/64 at week 24, 42/60 and 15/61 at week 52, and 43/56 and 25/58 at week 76, respectively.

[INFERRED BOUND] Use the reported contrast SE for the difference. If propagating joint uncertainty of the two adjusted means at one visit, the implied covariance is (SE₁² + SE₂² − SEΔ²)/2, or about 3.2673 CL² at week 24. The registry summary supplies neither serial covariance nor covariance of PET with ARIA. Subtracting these visit estimates gives approximate arm changes subject to model and sample differences.

### Scan timing and outcome definitions

[OBSERVED HUMAN TRIAL] [Protocol AACN(b), section 1.3, printed pp. 17–18 and 21](https://cdn.clinicaltrials.gov/large-docs/22/NCT05108922/Prot_000.pdf#page=18) specifies MRI before visits 3, 5, 8, 10 and 13, nominally weeks 4, 12, 24, 32 and 44. The first MRI could occur from day 21. The other four were to occur at least 14 days after the preceding infusion and could fall outside visit windows. Visit 3 allowed −7 to +10 days and subsequent relevant visits ±7 days. Additional scans were allowed. [Amendment history, printed pp. 3 and 88](https://cdn.clinicaltrials.gov/large-docs/22/NCT05108922/Prot_000.pdf#page=89) records the additions at visits 3 and 10.

[INFERRED BOUND] A day-168 curve reading is a time-specific estimate. It can split the nominal week-24 scan window. Delayed or extra scans, trial amendments and unequal censoring remain relevant under a shared schedule. The last routine MRI precedes the final PET assessment.

| [OBSERVED HUMAN TRIAL] Exposed population | Donanemab (71) | Aducanumab (69) | Location |
|---|---:|---:|---|
| First ARIA-E by safety MRI, events | 17 | 23 | [Figure 5, legend and risk table](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089073.1/PMC12089073.1.pdf#page=10) |
| ARIA-E via MRI or adverse-event cluster | 17 | 24 | Table 3 |
| Symptomatic ARIA-E | 2 | 5 | Table 3 |
| ARIA-H via MRI or adverse-event cluster | 16 | 23 | Table 3 |
| Either ARIA-E or ARIA-H | 21 | 28 | Table 3 |
| Composite ARIA-E by 0 / 1 / 2 ε4 copies | 2/22 · 11/40 · 4/9 | 5/20 · 12/39 · 7/10 | [Supplement 1, Table 1](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089073.1/ALZ-21-e70293-s001.pdf#page=2) |

[OBSERVED HUMAN TRIAL] The Results section places approximately 80% of first MRI events by weeks 24 and 34, respectively. The [sponsor briefing hosted by FDA, p. 93](https://www.fda.gov/media/179167/download#page=93) gives six-month **total ARIA** of 25.4% versus 26.1%. This endpoint includes hemorrhagic findings.

[INFERRED BOUND] In the arm CSV, e_mri records MRI events from the Figure 5 legend, whereas e0–e2 count the broader Table 3 endpoint. The table totals imply 12/71 and 19/69 had both E and H at some point by inclusion–exclusion (E + H − either). Their timing and anatomical overlap are unknown. Neither total ARIA nor the rounded timing description supplies an exact week-24 E count.

[INFERRED BOUND] Donanemab minus aducanumab crude composite risk was −10.84 percentage points, with a 95% unpaired Newcombe interval of −25.31 to +4.21 points. Using MRI-only event totals over exposed n gives −9.39 points (−23.84 to +5.54). These are crude event proportions, distinct from Kaplan–Meier risks under censoring. For each arm use the Wilson limits L and U with z = 1.959964. For d = p − q, subtract the square root of (p − Lₚ)² + (Uq − q)² and add the square root of (Uₚ − p)² + (q − Lq)². Both intervals include zero. The data do not establish that one drug is safer.

## Controls for specific mechanistic assumptions

[INFERRED BOUND] [Control study counts](data/natural_controls.csv) remain separate. The studies differ in disease stage, duration, anatomy, MRI and antibody specificity. A pooled risk ratio would mix those differences with Fc design.

### Fc function and soluble amyloid

- [OBSERVED HUMAN TRIAL] **Fc-inactivated GSK933776.** In [the first-in-human study, Part B, Methods, Results, Table 2 and Fig. S5](https://pmc.ncbi.nlm.nih.gov/articles/PMC4366075/), the repeat-exposure cohorts had no ARIA-E among 24 active or 8 placebo participants. Pooled week-12 CSF ratios to baseline for Aβx–38 and Aβx–42 were 1.65 (95% CI 1.38–1.93) and 1.18 (1.06–1.30). Sampling was three weeks after the third infusion in eligible active cohorts. In a [separate single-exposure study, abstract](https://pubmed.ncbi.nlm.nih.gov/24716469/), six participants per cohort showed 6.2%, 9.2% and 12.5% decreases in CSF Aβ1–42 over 0–12 hours while total plasma Aβ rose. The programs shared some participants.
- [INFERRED BOUND] The 0/24 result has a two-sided 95% Wilson upper limit of 13.8%. It allows appreciable risk. There is no matched PET evidence of rapid clearance. Acute and late CSF samples concern different analytes and cohorts. A total plasma increase can reflect binding or altered half-life and cannot by itself quantify brain outflow.
- [OBSERVED HUMAN TRIAL] **Ponezumab in probable cerebral amyloid angiopathy.** The [randomized phase 2 study, Methods, Tables 1–3 and safety results](https://pmc.ncbi.nlm.nih.gov/articles/PMC6469253/) evaluated an IgG2 antibody designed to minimize complement activation and antibody-dependent cellular cytotoxicity. Active versus placebo baseline superficial siderosis was 14/24 versus 7/12 and median microbleed counts were 40.5 versus 19.5. Six treated participants had over 300 lobar microbleeds. Structural MRI days were 15, 45 and 90. One asymptomatic ARIA-E occurred on day 90 among 24 treated versus none among 12 controls. The investigator judged it unrelated. Day-90 placebo-adjusted total plasma Aβ1–40 increased by 87.7 ng/mL.
- [INFERRED BOUND] Substantial baseline CAA and a circulating biomarker response do not imply frequent edema. The study targeted Aβ40 in probable CAA. It lacks a paired measure of vascular removal and a comparator with the same binding site and intact Fc. Visual-stimulus BOLD reactivity is a vascular function measure, unsuitable as a direct estimate of drainage.
- [OBSERVED HUMAN TRIAL] **Reduced-effector IgG2 sabirnetug.** [INTERCEPT-AD, Table 2, Fig. 2 and Results](https://pmc.ncbi.nlm.nih.gov/articles/PMC12184067/) recorded 1/24 ARIA-E versus 0/8 with single exposure and 4/24 versus 0/6 in the repeated-exposure cohorts. One case was mildly symptomatic. In cohort 6, 2/8 active participants developed ARIA-E and the reported active-arm PET mean fell 18.2 CL by day 63.
- [INFERRED BOUND] ARIA-E can occur during reduced-effector exposure. Residual effector function, spontaneous events and small samples preclude declaring a necessary pathway absent. An observed case on IgG2 challenges an absolute requirement for potent exogenous IgG1. It does not measure local complement. Cohort-level PET cannot link flux to individuals with edema.

### Active immunization

- [OBSERVED HUMAN TRIAL] [ABvac40, Part A, Table 2 and Fig. 4D](https://pmc.ncbi.nlm.nih.gov/articles/PMC12504058/) reported 0/64 versus 0/60 ARIA-E and 8/64 versus 9/60 ARIA-H. Safety groups reflect exposure, including two placebo-assigned participants who received vaccine. The 24-month PET changes were +1.78 and +3.12 CL.
- [OBSERVED HUMAN PATHOLOGY] [ABvac40, Fig. 6](https://pmc.ncbi.nlm.nih.gov/articles/PMC12504058/) shows antibodies from post-immunization plasma and CSF staining vascular deposits in human AD brain sections with CAA.
- [INFERRED BOUND] Ex vivo recognition of vascular deposits supplies no measurement of in vivo vascular occupancy, complement, local clearance or edema. The near-flat PET course makes this a poor control for high clearance.
- [OBSERVED HUMAN TRIAL] [CAD106, Generation Study 1 cohort I, Fig. 3A and Table 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC10984441/) studied cognitively unimpaired ε4 homozygotes with and without amyloid deposition. Anti-Aβ IgG was measurable in 41/42 treated participants. ARIA-E affected 1/42 versus 0/23. In 51 participants with repeat PET the annualized changes were −0.91 versus +8.36 CL. The one symptomatic event did not recur on resumption.
- [OBSERVED HUMAN TRIAL] [AN1792, the dedicated meningoencephalitis report](https://pubmed.ncbi.nlm.nih.gov/12847155/) described meningoencephalitis in 18/298 versus 0/74 with no clear relation to antibody titer. Sixteen of the 18 cases followed two exposures.
- [OBSERVED HUMAN PATHOLOGY] [Boche et al., autopsy comparison](https://pubmed.ncbi.nlm.nih.gov/18953056/) found roughly 14-fold more cortical and sevenfold more leptomeningeal Aβ42-positive vessels in nine immunized cases than in 11 unimmunized controls. Deaths occurred four months to five years after initial immunization.
- [INFERRED BOUND] Meningoencephalitis is a different endpoint from MRI-defined ARIA-E. The selected autopsy series makes redistribution into vessel walls plausible. It cannot show transfer from particular plaques, measure fluid obstruction at onset, or exclude concurrent immune injury.

### Drug delivery and missing comparators

- [OBSERVED HUMAN TRIAL] [Clarity AD subcutaneous substudy, CTAD interim report p. 1](https://investors.biogen.com/node/27311/pdf#page=1) reported 16.7% ARIA-E in 72 newly treated subcutaneous participants versus 12.6% in 898 intravenous core participants. Six-month PET reductions were 40.3 and 35.4 CL. The exposure area under the curve was 11% higher subcutaneously. [FDA label, section 6.1](https://www.accessdata.fda.gov/drugsatfda_docs/label/2026/761375s001lbl.pdf#page=14) identifies the open-label design.
- [INFERRED BOUND] The molecule is shared, but route, selection, total exposure and follow-up differ. These figures do not represent a randomized six-month ARIA-E comparison. The rounded percentage was left out of the count CSV.
- [OBSERVED HUMAN TRIAL] [Trontinemab, CTAD safety table](https://medically.roche.com/content/dam/pdmahub/restricted/neurology/ctad-2025/CTAD-2025-presentation-kulic-brainshuttle-tm-ad-new-interim-results.pdf#page=15) combines placebo with active treatment. The [AAIC 2026 extension, slide 19](https://medically.gene.com/content/dam/pdmahub/restricted/neurology/aaic-2026/AAIC-2026-presentation-kulic-long-term-safety-and-amyloid-removal-with-trontinemab.pdf#page=19) uses the same September 2025 cutoff and reports unequal follow-up without a concurrent control.
- [INFERRED BOUND] These trontinemab reports cannot supply an independent randomized active-arm risk. For remternetug, the [TRAILRUNNER-ALZ 1 record](https://clinicaltrials.gov/study/NCT05463731) updated 22 May 2026 had no posted results module in the [registry extraction](https://clinicaltrials.gov/api/v2/studies/NCT05463731). No active-placebo event contrast was inferred.

## What is left unresolved?

[OBSERVED HUMAN PATHOLOGY] In an [18-donor autopsy binding study, Figs. 1, 2, 4 and 6](https://pmc.ncbi.nlm.nih.gov/articles/PMC13079063/), the antibody preference for parenchymal versus meningeal amyloid showed limited separation. Greater ε4 copy count was associated with more soluble antibody-accessible amyloid in both parenchyma and meninges (each P = 0.01). These are extraction and equilibrium measurements.

[INFERRED BOUND] M2 can accommodate a drug removing more plaque with less local immune activation. M3 can accommodate the same observation if less material reaches a bottleneck, if more is degraded locally or if clearance capacity differs. Neither explanation follows from PET alone. The most useful missing comparison would vary Fc signaling while matching antigen specificity, early local antibody exposure, vascular engagement, transport and MRI timing. Serial immune measurements and a direct estimate of soluble movement or retention would still be needed to establish that those mediators separated.

# Seven antibodies and two routes

[INFERRED PHYSICAL BOUND] **A large drop in plaque on a whole-brain scan can accompany little recorded swelling.** The shuttle comparison challenges simple plaque-proportional toxicity. It does not isolate a particular immune pathway or establish the route taken by amyloid in a human brain.

## 1. Clinical inputs

[OBSERVED HUMAN TRIAL] [Incidence ledger](data/trials.csv) · [Within-arm PET changes](data/pet.csv) · [Genotype cells](data/genotype.csv) · [Brainshuttle counts](data/shuttle.csv). Signs below are magnitudes of reductions from baseline. CL denotes Centiloids. PET subsets and safety populations differ. The two PET contrasts in the incidence ledger are versus placebo and are retained for audit only.

| [OBSERVED HUMAN TRIAL] Product and dataset | ARIA-E on active | Placebo | PET decrease from baseline, CL | Endpoint |
|---|---:|---:|---:|---|
| Aducanumab, high target | 362/1,029 | 29/1,076 | 60.8 and 54.0 | 78 weeks |
| Donanemab, ALZ 2 | 205/853 | 18/874 | 87.03 | 76 weeks |
| Gantenerumab, GRADUATE | 247/993 | 26/946 | 57.38 and 48.00 | 116 weeks |
| Lecanemab, Clarity AD | 113/898 | 15/897 | 55.48 | 18 months |
| Bapineuzumab, common study arm | 117/1,010 | 2/972 | No comparable CL used | 78 weeks |
| Crenezumab, CREAD and CREAD2 | 2/797 | 1/785 | No comparable CL used | Early termination |
| Trontinemab cohort 3 | 3/76 **including placebo** | Blinded | ≈77 | PET day 196, safety snapshot |
| Trontinemab cohort 4 | 1/75 **including placebo** | Blinded | ≈99 | PET day 196, safety snapshot |

- [OBSERVED HUMAN TRIAL] [Aducanumab, Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC8609465/) and [FDA Tables 4 and 6, pp. 13 and 17](https://www.accessdata.fda.gov/drugsatfda_docs/label/2021/761178s000lbl.pdf#page=13). Trials stopped early. MRI weeks included 14, 22, 30, 42, 54, 66 and 78. The publication and the broader FDA safety population differ.
- [OBSERVED HUMAN TRIAL] [Donanemab, Table 3 and Fig. 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC10352931/) and [ALZ 2 registry](https://clinicaltrials.gov/study/NCT04437511?tab=results). This row includes the adverse event composite. MRI-only analyses differ. ALZ 2 allowed PET-triggered switching. Genotype counts refer instead to the two controlled studies in [Zimmer et al., eTable 9](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf). Do not combine these groups.
- [OBSERVED HUMAN TRIAL] [Gantenerumab, MRI population](https://pmc.ncbi.nlm.nih.gov/articles/PMC11574721/) followed escalation over nine months and scans could continue 14 weeks after last dose. PET changes come from [GRADUATE I](https://clinicaltrials.gov/study/NCT03444870?tab=results) and [GRADUATE II](https://clinicaltrials.gov/study/NCT03443973?tab=results). Corresponding placebo changes were +9.06 and +8.46 CL.
- [OBSERVED HUMAN TRIAL] [Lecanemab, corrected Tables 2–3](https://pmc.ncbi.nlm.nih.gov/articles/PMC11084061/) and [Clarity AD, Fig. 2](https://pubmed.ncbi.nlm.nih.gov/36449413/). Scheduled MRI weeks included 9, 13, 27, 53 and 79. In 698 PET participants the difference from placebo was −59.12 CL.
- [OBSERVED HUMAN TRIAL] [Bapineuzumab, Tables 2–3](https://pmc.ncbi.nlm.nih.gov/articles/PMC4159618/). For the historical 0.5 mg/kg group in both trials, carriers had 103/673 and noncarriers 14/337, with 1/448 and 1/524 placebo events. The carrier imaging subset changed +0.001 versus +0.102 SUVR at week 71. Separate randomizations and genotype mixtures limit this sum. No conversion to CL was assumed.
- [OBSERVED HUMAN TRIAL] [Crenezumab, Table 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC9486635/). The postbaseline MRI populations contributed 1/399 and 1/398 active cases, versus 1/397 and 0/388 on placebo. Mean exposure was 78.8 and 41.9 weeks. The absence of a significant PET difference does not establish a zero effect.
- [OBSERVED HUMAN TRIAL] [Trontinemab NCT04639050](https://clinicaltrials.gov/study/NCT04639050) had no posted results module in the [registry extraction](results/source_log.csv). [CTAD 2025, slides 9, 14 and 15](https://medically.roche.com/content/dam/pdmahub/restricted/neurology/ctad-2025/CTAD-2025-presentation-kulic-brainshuttle-tm-ad-new-interim-results.pdf#page=9) provides the interim figures. The safety snapshot was September 5, 2025. All numerical PET values from the curve are approximate. The threshold counts below are preferable to graph readings. The interim presentation has lower evidential weight than a complete unblinded trial publication.

## 2. What the blinding still lets us bound

[OBSERVED HUMAN TRIAL] The CTAD baseline PET rows give 61 active participants in each high cohort. The hemoglobin figure footnote independently gives 61, 61 and 29 placebo for those two cohorts. Safety includes 76 and 75 respectively. On day 196, 33/51 and 54/59 active PET participants were at or below 24 CL. At day 78 in the higher cohort, 19/31 had reached that threshold. Cohort 3 had three affected participants, including one with two episodes. Cohort 4 had one case detected on day 78. The reported first detections were on days 22 and 78. A fatal macrohemorrhage in cohort 3 prompted a change to the superficial siderosis exclusion. Low ARIA-E frequency cannot summarize overall safety.

[INFERRED PHYSICAL BOUND] If the active baseline and safety sets align, for blinded cases E, active n and total N, the active count lies between max(0,E−N+n) and min(E,n). The full [allocation table](results/shuttle_allocations.csv) gives **0–3 of 61** and **0–1 of 61**, respectively. The highest possible recorded fractions are 4.92% and 1.64%. Even if we only assume that the 51 and 59 active PET contributors were represented in safety, the upper bounds become 5.88% and 1.69%. The baseline assumption matters in cohort 3. No allocation identifies a placebo-adjusted effect.

[INFERRED PHYSICAL BOUND] At the maximal active counts, the two-sided exact binomial 95% upper limits are 13.71% and 8.80%, conditional on independent participants at a comparable horizon. These limits can exceed 5%. They do not correct for incomplete observation. Calling the underlying long-term active risk less than 5% is unwarranted.

[OBSERVED HUMAN TRIAL] In the [AAIC 2026 selected extension, slide 19](https://medically.gene.com/content/dam/pdmahub/restricted/neurology/aaic-2026/AAIC-2026-presentation-kulic-long-term-safety-and-amyloid-removal-with-trontinemab.pdf#page=19), cases were 1/22 among former placebo, 0/23 among prior active PET-positive and 1/81 among prior active PET-negative participants. Follow-up was 1–509 days. Selection and overlap preclude adding these to the main study.

[OBSERVED HUMAN TRIAL] In [ALZ 4, registry](https://clinicaltrials.gov/study/NCT05108922?tab=results) 62.104 CL and 16.413 CL were removed at week 24 with donanemab and aducanumab. Among evaluable PET participants 25/66 and 1/64 were below 24.1 CL. The safety MRI population had 71 and 69 exposed participants. There were 17 and 23 MRI cases over the full period. [Salloway et al., Figs. 2 and 5](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089073/)

[INFERRED PHYSICAL BOUND] At day 168, the MRI curves read approximately 21.0% and 22.4%. Using the [digitized coordinates](data/curve_readings.csv) we recover a 3.784 ratio of PET reductions and a 0.931 ratio of marginal cumulative hazards. Equal hazard per CL predicts 61.7% with donanemab. This result is sensitive to the week-24 scan window. The [earlier derivation](../aria_missing_178/m2_m3/METHODS.md) gives the full uncertainty calculation. The high shuttle cohort appears to clear substantial plaque quickly. Its PET endpoint occurs four weeks later than ALZ 4, with differing enrollment, starting burden and imaging subsets. A comparative speed advantage cannot be established from these cohorts.

[INFERRED PHYSICAL BOUND] A stress test uses 49/207 at 24 weeks and a 58.8 CL drop in the [ALZ 6 primary standard arm, Tables S9 and S12](https://pmc-oa-opendata.s3.amazonaws.com/PMC11963282.1/ALZ-21-e70062-s002.pdf). If equal underlying risk applied across studies, a model with no false positives and only differential detection would require relative detection at most (1/61)/(49/207) = **6.93%** in shuttle cohort 4 at the point estimates. Equivalently, on a proportional marginal cumulative-hazard-per-CL model the comparable coefficient is at most 3.63% of the standard arm value. These [limits](results/shuttle_limits.csv) quantify the discrepancy under assumptions. Missed cases and actual exposure remain unknown. The exploratory one-sided Fisher comparisons in the allocation file treat groups as exchangeable and cannot establish causation across trials.

## 3. An actual measurement of vascular binding

[OBSERVED BIOCHEMISTRY] [Söderberg et al., Table 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC11091209/#Tab3) assayed antibody binding to leptomeningeal amyloid fibrils from four AD donors by surface plasmon resonance (SPR). The table gives bound response units and percent remaining after 20 minutes. Most preparations were sequence-derived research antibodies, with lecanemab supplied separately. [24 extracted rows](data/binding.csv) retain nondetects as blanks plus a flag. [ingest.py](ingest.py) verifies the original table against those rows.

| [INFERRED PHYSICAL BOUND] Antibody | Mean bound response units | Mean retained proxy |
|---|---:|---:|
| Aducanumab | 30.38 | 16.397 |
| Bapineuzumab | 10.60 | 8.515 |
| Crenezumab | 0 | 0 |
| Donanemab | 4.30 | 1.565 |
| Gantenerumab | 30.88 | 10.051 |
| Lecanemab | 6.23 | 1.262 |

[INFERRED PHYSICAL BOUND] We multiply each donor’s reported bound value by that donor’s remaining fraction before averaging, counting nondetection as zero in the proxy. This combination of summary values approximates retention. It cannot recover molecular occupancy. Chip loading, accessible epitopes, assay choice and circulating concentrations differ. The presumed IgG4 attenuation factor cannot be learned from a zero wall signal.

[OBSERVED BIOCHEMISTRY] A separate [18-brain equilibrium study](https://pmc.ncbi.nlm.nih.gov/articles/PMC13079063/) did not find significant soluble meningeal-to-parenchymal affinity ratio differences among aducanumab, donanemab and lecanemab. Its extraction, targets and assay differ from SPR. [INFERRED PHYSICAL BOUND] This is a material challenge to using a single assay to rank vascular engagement or to interpreting a preference for protofibrils as proof of exclusive tissue targeting.

[OBSERVED BIOCHEMISTRY] The [trontinemab construct paper, Fig. 1 and discussion](https://pmc.ncbi.nlm.nih.gov/articles/PMC10572082/) describes a gantenerumab-derived, IgG1-based 2+1 format, preserving cargo effector activity in relevant model systems. Steric constraints can suppress Fc receptor engagement during TfR1 binding. [AD/PD 2026, Villaseñor et al.](https://medically.roche.com/content/dam/pdmahub/restricted/neurology/adpd-2026/ADPD-2026-presentation-villasenor-brainshuttle-transport-mechanisms.pdf) reports capillary transport and reduced vascular decoration with a shuttle surrogate in **mice**. The preclinical observations concern construct mechanism and distribution. They supply no measured human wall exposure ratio.

[INFERRED PHYSICAL BOUND] The modeling choice of a gantenerumab reference for the shuttle is motivated by this shared binding design. Treating the shuttle as a clean human experiment that changes only route or only Fc function would require stronger data. See [model equations and falsification tests](METHODS.md).

## 4. The genetic test

[INFERRED PHYSICAL BOUND] The [treated genotype cells](data/genotype.csv) give increasing recorded risk at 0, 1 and 2 APOE ε4 copies for all five informative antibodies. Taking H = −log(1−risk), the [homozygote-to-noncarrier cumulative hazard ratios](results/genotype_gains.csv) range from 3.31 to 7.51. In a proportional susceptibility model these are the multipliers needed to reproduce the margins. They are descriptive and include treatment-independent risks.

[INFERRED PHYSICAL BOUND] A genotype multiplier acting on the common injury response can be fitted after either ordering. A genotype effect on the amyloid substrate, immune threshold or local outflow could also generate these gradients. The [spontaneous and placebo-controlled analysis](spontaneous/README.md) examines typed cases, missing genotypes and the active-minus-placebo contrast. This genetic variation is informative about susceptibility but does not isolate the first event in the causal chain.

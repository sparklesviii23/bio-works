# Can swelling around brain vessels begin without an infused antibody?

[INFERRED PHYSICAL BOUND] **Yes. But spontaneous brain swelling does not isolate an immune trigger.** In a biopsy series, at least 19 of 25 people with spontaneous inflammation around amyloid-bearing vessels also had both signs of plaque removal and vessel injury. Spontaneous cases demonstrate that swelling can occur without treatment. Neither the speed of natural plaque loss nor the amount of amyloid moving through the vessel wall is known.

[INFERRED PHYSICAL BOUND] This is a targeted comparison of cerebral amyloid angiopathy–related inflammation (CAA-ri) and treatment-associated edema or effusion (ARIA-E). The pathology label includes spontaneous clinical cohorts, imaging, biopsy and autopsy series. The biochemistry label marks measured assays. Bounds include descriptive calculations and sensitivity analyses. Source measurements, calculations and automatic checks are separated in [evidence.csv](evidence.csv), [bounds.csv](bounds.csv) and [source_checks.csv](source_checks.csv).

## 1. What overlaps in human tissue?

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Norton et al., Tables 1–2 and Figs. 1–5](https://pmc.ncbi.nlm.nih.gov/articles/PMC13823922/) examined tissue from four UK hospitals. The 25 CAA-ri biopsies had inflammation associated with at least one amyloid-bearing cortical or leptomeningeal vessel. The comparison groups were 16 other CAA biopsies obtained during neurologic evaluation and 43 obtained during hemorrhage evacuation. The study selected tissue with both vessel locations.

| [OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] Biopsy feature | CAA-ri | Other CAA, no acute hemorrhage | CAA, hemorrhage evacuation |
|---|---:|---:|---:|
| Any sign of plaque removal | 22/25 | 4/16 | 12/43 |
| Amyloid inside phagocytic cells | 18/25 | 1/16 | 10/43 |
| Any specified vessel injury | 22/25 | 4/16 | 12/43 |
| Luminal thrombosis | 11/25 | 0/16 | 3/43 |
| Capillary angiopathy | 16/25 | 3/15 | 11/40 |
| APOE ε4/ε4 among genotyped cases | 7/19 | 0/13 | 1/17 |

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] The plaque-removal category included engulfed amyloid, bare plaque cores and partially eroded plaques. The injury category included structural loss of the middle wall layer, fibrinoid degeneration, thrombosis or microaneurysm. T cells, macrophages and microglia appeared in all 25 inflammatory biopsies. Multinucleated giant cells appeared in seven. Vessels with CD8-positive cells were more often leptomeningeal than cortical in CAA-ri (P < 0.0001). **CD68 load did not show a significant location difference within CAA-ri.** Its level was higher than in nonhemorrhagic CAA (P < 0.001), with no significant difference against the hemorrhagic group. The staining area included the wall and a surrounding 50 μm rim.

[INFERRED PHYSICAL BOUND] CD68 labels macrophages and microglia. These stains do not resolve resident perivascular macrophages from other phagocytes or measure Fc receptor engagement. The anatomic split contrasts brain-surface and cortical vessels. It is not a classification of arterioles versus capillaries. These data support a vascular immune process and also implicate capillary pathology.

![Observed biopsy features and allowable overlaps](pathology.png)

[INFERRED PHYSICAL BOUND] **A joint result can be recovered without individual records.** For k findings on the same N people, with marginal counts aⱼ, their joint count lies in

    max(0, Σ aⱼ − (k−1)N)  ≤  count with every finding  ≤  minⱼ aⱼ.

[INFERRED PHYSICAL BOUND] The lower bound follows because each person lacking any finding contributes to at least one missing set. It is attained by covering as many people as possible with those sets. Nesting the positive sets attains the upper bound. These are sharp for the stated margins alone. The participants can have findings in different brain regions and at different times.

| [INFERRED PHYSICAL BOUND] Joint findings | CAA-ri | Other CAA combined | Minimum difference in sample proportions |
|---|---:|---:|---:|
| Plaque-removal signs and vessel injury | 19–22 of 25 | 0–16 of 59 | +48.9 percentage points |
| Both findings plus capillary angiopathy | 10–16 of 25 | 0–16 of 59 | +12.9 percentage points |

[INFERRED PHYSICAL BOUND] The calculation allows all four unassessed capillary samples in the comparison groups to be positive or negative. Even the narrower combination of engulfed amyloid and vessel injury must occur in 15–18 of 25 CAA-ri biopsies. These bounds describe these samples. They do not measure transport rate, identify which change came first, or correct for biopsy selection. CAA-ri classification itself requires inflammation. The tissue series cannot estimate the incidence of clinical edema.

## 2. Compare spontaneous and treatment-associated episodes

| Question | Spontaneous CAA-ri | Treatment-associated ARIA-E |
|---|---|---|
| What appears on MRI? | [OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Panteleienko et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12946602/) found confluent white matter signal in 33/37, sulcal signal in 28/36, gyral swelling in 32/37 and brain-surface membrane enhancement in 17/24 contrast scans. | [OBSERVED HUMAN TRIAL] [Zimmer et al., Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/) recorded 240/984 with ARIA-E on donanemab versus 19/999 on placebo in the controlled trials, using MRI or an adverse-event cluster. Only 57/240 donanemab cases reported symptoms. |
| How frequent is APOE ε4/ε4? | [OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Norton et al.](https://pubmed.ncbi.nlm.nih.gov/43117526/) found 7/19 among genotyped inflammatory biopsies versus 1/30 genotyped comparisons. [Antolini et al., Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC8610623/) found 14/97 typed people in a 113-person clinical registry. | [OBSERVED HUMAN TRIAL] [Zimmer et al., Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/) found ARIA-E in 70/168 homozygotes and 43/291 noncarriers on donanemab, versus 6/174 and 2/282 on placebo. |
| What does soluble amyloid do? | [OBSERVED BIOCHEMISTRY] [Sakai et al.](https://pubmed.ncbi.nlm.nih.gov/36565118/) reported median spinal-fluid Aβ40 and Aβ42 of 6,837 and 324 pg/mL before treatment of CAA-ri. After treatment the corresponding group medians were 1,770 and 167 pg/mL. | [OBSERVED BIOCHEMISTRY] In [one lecanemab case, Fig. 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC13106718/), Aβ40 was 16,486 → 11,572 → 14,168 pg/mL and Aβ42 was 580 → 560 → 821 before exposure, during ARIA-E/H and at day 149. |
| Where is complement seen? | [OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Van den Brink et al., Fig. 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC13815089/) studied **CAA outside overt CAA-ri**. Within nine CAA donors, arteriolar wall C4b was higher at vascular amyloid grades 1, 2 and 3 versus 0 (log₂ effects 2.41, 4.75, 4.33, each adjusted P < 0.001). C5b-9 was similar across affected and unaffected arterioles. | [OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Boon et al., Fig. 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC12550255/) found localized C5b-C9 complement and CD68 staining around injured vessels in prior ARIA regions. Two of five aducanumab recipients had ARIA. Their autopsies were 38 and 32 months after edema resolved. |
| How quickly do abnormalities recede? | [OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Antolini et al., Fig. 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC8610623/) estimated clinical recovery at 70.3%, 80.2% and 84.1% by 3, 6 and 12 months. Complete MRI resolution was 45.1%, 59.3% and 77.4%. | [OBSERVED HUMAN TRIAL] [Zimmer et al., pooled results](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/) reported resolution of 555/578 centrally reviewed MRI episodes, median 58 days, range 13–350. These include repeat episodes. |

[INFERRED PHYSICAL BOUND] Similar appearances on MRI justify testing a shared process. A symptomatic referral cohort and a trial screened at scheduled visits do not establish clinical identity or equal time courses. The direct CAA-ri biopsy panel in Norton et al. did not assay complement. Evidence in other CAA and in late ARIA tissue cannot provide an estimate of complement activation before spontaneous edema.

### Does the genetic signal survive missing data?

[INFERRED PHYSICAL BOUND] In the biopsy study, the complete-case difference in ε4 homozygosity is +33.5 percentage points. The combined comparison has a two-sided Fisher P = 0.0035. [OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] The published three-group comparison gave P = 0.008. Six inflammatory and 29 comparison genotypes are missing. [INFERRED PHYSICAL BOUND] Allowing every completion places the sample difference between 7/25 − 30/59 and 13/25 − 1/59, or **−22.8 to +50.3 points**. By contrast the excess capillary angiopathy is **+33.5 to +40.3 points** even allowing every missing capillary assessment. These are missingness bounds, separate from sampling uncertainty. The pooled Fisher tests in the results table use the available cases and combine the two comparison groups.

[INFERRED PHYSICAL BOUND] In the pooled controlled donanemab comparison the excess risk over placebo is 38.2 points among homozygotes and 14.1 among noncarriers. The **difference of differences is +24.15 points**. A descriptive 95% normal interval is +15.18 to +33.12 points using the sum of four independent plug-in binomial variances. It ignores heterogeneity across the pooled studies, sparse placebo counts and multiple comparisons. This is additive effect modification. Genotype can affect vascular deposits and host responses simultaneously. It cannot isolate either pathway. Case genotype frequency and risk given genotype have different denominators.

## 3. Do autoantibodies establish an immune trigger?

[OBSERVED BIOCHEMISTRY] [Piazza et al., 2013](https://pubmed.ncbi.nlm.nih.gov/23625526/) studied 10 CAA-ri cases, 8 CAA cases, 14 people with multiple sclerosis and 25 controls. Their assay showed an acute increase in apparent anti-Aβ autoantibodies and parallel decreases with soluble amyloid during remission. [A later four-person series, table on p. 4](https://boa.unimib.it/retrieve/f11509a9-3d81-4135-99a4-03447413143c/Piazza-2022-Neurology-VoR.pdf#page=4) reported these concentrations in cerebrospinal fluid.

| [OBSERVED BIOCHEMISTRY] Case | Presentation, ng/mL | Week from first symptoms | Follow-up, ng/mL | Follow-up week |
|---|---:|---:|---:|---:|
| 1, probable | 45.0 | 1 | Unavailable | — |
| 2, possible | 43.6 | 6 | 34.6 | 30 |
| 3, possible | 52.2 | 9 | 24.4 | 28 |
| 4, probable | 113.8 | 4 | Unavailable | — |

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [The same study](https://pmc.ncbi.nlm.nih.gov/articles/PMC9576297/) reported local overlap of inflammatory tracer binding with MRI edema. Both paired spinal-fluid measurements were from possible cases. Neither probable case had paired titers. The table and narrative classify case 4 as probable, despite a conflicting Figure 6 heading. The table places the highest assay reading at week 4, after steroids started in week 3.

[OBSERVED BIOCHEMISTRY] [Van den Berg et al., Figs. 1–2](https://pmc.ncbi.nlm.nih.gov/articles/PMC11514902/) found mean assay signals of 28.7 ± 7.9 ng/mL in six CAA-ri samples, 33.2 ± 13.8 in 20 controls and 37.0 ± 9.2 in three active AN1792 vaccine recipients. The **three-group** ANOVA P was 0.64. Five CAA-ri samples were acute, one was obtained after immunosuppression. Signal in controls correlated with total IgG (Spearman ρ = 0.51, P = 0.02), and nonspecific binding was evident. The assay also detected spiked aducanumab. Figure 2A reports 11 plus 10 controls for the total-IgG analysis. Figure 1 uses 20 for its disease-group comparison.

[INFERRED PHYSICAL BOUND] These assay concentrations cannot establish that specific endogenous anti-Aβ antibodies are obligatory. Exogenous antibodies can also contribute to assay signal in treated samples. All four presentation samples follow symptom onset. Their timing cannot establish immune initiation.

[OBSERVED BIOCHEMISTRY] [Sakai et al.](https://pubmed.ncbi.nlm.nih.gov/36565118/) describe a cross-sectional study of 15 CAA-ri and 15 Alzheimer disease with CAA cases. Pretreatment medians did not differ significantly from the Alzheimer disease with CAA comparison (7,669 and 355 pg/mL, P = 0.345 and 0.760). Post-treatment versus pretreatment P values were 0.056 for Aβ40 and 0.006 for Aβ42.

[INFERRED PHYSICAL BOUND] The medians compare stages, without a paired trajectory established by the abstract. A spinal-fluid concentration depends on production, binding, transport to the sample site and clearance. A low downstream concentration could accompany upstream retention. The tissue findings preclude equating spontaneous illness with an experiment in which endogenous plaque mobilization was held at zero.

## 4. Does response to steroids settle the order?

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] In [Rigney et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC4363890/), language impairment resolved within five days of steroid exposure in one probable case. Day 12 MRI showed only mild local improvement. In the [113-person prospective registry](https://pmc.ncbi.nlm.nih.gov/articles/PMC8610623/), 87 received high-dose steroid pulses. The published recovery rates above are Kaplan–Meier estimates from diagnosis under mixed management, with deaths censored and scheduled imaging. They do not give a median steroid-to-response time.

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Regenhardt et al.](https://pubmed.ncbi.nlm.nih.gov/32568365/) reported clinical improvement in 32/34 recipients of any immunosuppression versus 7/14 untreated, and MRI improvement in 24/28 versus 4/14. Thirty-three of 34 treated people received corticosteroids. [Negro et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC13560943/) compared 30 earlier and 18 later steroid recipients in a retrospective cohort. The weighted ordinal odds ratio for worse edema at follow-up was 0.13 (95% interval 0.04–0.45). The timing groups had different delays before baseline assessment. Mortality findings varied across analyses.

[INFERRED PHYSICAL BOUND] The observed clinical improvement difference is +44.1 points. Even granting a consistent binary definition of any immunosuppression and of improvement, potential outcomes in untreated and treated people remain unobserved under the other exposure. Assigning every missing potential outcome to its least or most favorable value gives an effect envelope of (32−7−34)/48 to (32+14−7)/48, or **−18.8 to +81.3 points**. Accounting for six missing treated MRI outcomes gives **−29.2 to +83.3 points** for imaging. These deliberately broad bounds describe the 48 observed people without exchangeability. They are not confidence intervals.

[OBSERVED HUMAN TRIAL] In the [pooled donanemab study](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/), 21 of 42 people receiving medication for ARIA-E received corticosteroids, generally for more severe episodes. The reported median 17 days describes medication duration.

[INFERRED PHYSICAL BOUND] Even a genuine response to immune suppression could occur if a drainage disturbance triggered an inflammatory amplifier. These comparisons support investigating immune participation while leaving the first change in the vessel unresolved.

## Verification

[INFERRED PHYSICAL BOUND] [analysis.py](analysis.py) uses the offline evidence ledger and regenerates the [bounds](bounds.csv) and [figure](pathology.pdf). [verify.py](verify.py) separately retrieves the two primary XML tables and one indexed abstract powering all 17 numerical comparisons, checks 30 data rows, and stores the source hashes. Other rows were manually extracted from the linked article records. The denominator column is left blank when a table gives only cohort size or a time-dependent estimate. Eligible gives the source group size. The four [tests](test_spontaneous.py) include exhaustive small-cohort intersection checks and enumeration of missing outcomes. Comparisons are exploratory and no adjustment for multiple testing was applied.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

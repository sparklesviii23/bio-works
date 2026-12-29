# What the regulatory records can distinguish

[INFERRED BOUND] **A recorded systemic infusion reaction cannot be a necessary step in most early donanemab ARIA-E.** At least 80 of 116 early MRI cases in one trial lack a recorded reaction by the same cutoff. This leaves local immune activation (M2), impaired drainage (M3), their combination and other causes in contention. A symptom code, circulating anti-drug antibody and local Fc receptor activation measure different phenomena.

## 1. Can an overt systemic reaction explain early edema?

[OBSERVED HUMAN TRIAL] In the controlled phase of AACI (TRAILBLAZER-ALZ 2), 853 participants received donanemab. The FDA tabulated first MRI ARIA-E and first infusion-related adverse reactions separately by number of doses received. [FDA clinical review, Table 36](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=171), [Table 47](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=184), [Table 137](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=336) and [input counts](data/fda_aaci.csv).

| Cutoff | [OBSERVED HUMAN TRIAL] MRI ARIA-E | [OBSERVED HUMAN TRIAL] Infusion reaction | [INFERRED BOUND] Minimum ARIA-E without a reaction by cutoff |
|---|---:|---:|---:|
| Before dose 4 | 116 | 36 | 80/116 (69.0%) |
| Before dose 7 | 179 | 65 | 114/179 (63.7%) |
| Controlled period | 201 | 74 | 127/201 (63.2%) |

[INFERRED BOUND] For E cases and R reactions among N participants, the overlap lies in [max(0,E+R−N), min(E,R)]. Even giving every reaction by dose 3 to an early case, including reactions detected after the edema, at most 36/116 cases qualify. A strict requirement that the reaction precede edema can only lower this ceiling. These bounds describe recorded events. Unreported symptoms, silent immune effects, missed MRI lesions and treatment interruptions remain possible. The separate 259/444 series has a different population and ascertainment. Multiplying 259 by 69% would require a transport assumption.

## 2. A randomized comparison with the same observation window

[OBSERVED HUMAN TRIAL] At week 24 of TRAILBLAZER-ALZ 6, [Table 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC11963282/) reports both outcomes as participants with treatment-emergent adverse events. The [paired arm margins](data/fda_alz6.csv) use the same analysis sets. Additional placebo infusions preserved blinding across schedules.

| Arm | [OBSERVED HUMAN TRIAL] ARIA-E | [OBSERVED HUMAN TRIAL] Infusion reaction |
|---|---:|---:|
| Standard | 49/207 | 28/207 |
| Modified | 29/212 | 36/212 |

[INFERRED BOUND] Modified minus standard was −9.99 percentage points for ARIA-E (95% Newcombe interval −17.39 to −2.53) and +3.45 points for infusion reactions (−3.49 to +10.36). A rise in reactions remains uncertain. In the standard arm at least 21/49 people with ARIA-E had no recorded reaction. In the modified arm at least 7/36 with a reaction had no recorded ARIA-E.

[INFERRED BOUND] A joint check requires no assumed patient matches. Set Y = 1(reaction) − 1(ARIA-E), with j people having both. The arm mean is (R−E)/N. Its estimated sampling variance is

```
v(j) = [(R+E−2j)/N − ((R−E)/N)²] / (N−1).
```

[INFERRED BOUND] The modified minus standard contrast of these means is +13.45 points. Across all overlaps compatible with each arm, the standard error √(v₁+v₂) ranges from 2.44 to 5.66 points. The widest nominal 95% normal interval is +2.35 to +24.54 points, obtained at zero overlap in both arms. This exploratory, unadjusted calculation assumes independent arms, uses recorded event proportions and tests equal **additive** regimen effects. It supplies neither an exact confidence interval nor a mediation estimate. Different response thresholds or scales could generate this result even for a shared upstream mechanism.

[OBSERVED HUMAN TRIAL] The [FDA 2025 label, Table 10](https://www.accessdata.fda.gov/drugsatfda_docs/label/2025/761248s004lbl.pdf#page=15) gives week 52 ARIA-E counts 50 and 33 with Kaplan–Meier estimates 24.9% and 16.2%, standard minus modified 8.7 points (95% CI 0.8 to 16.5). The [trial report, Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC12413699/) gives crude 24.2% and 15.6%. The label prints “NCT0337403” for Study 2. The publication and [trial registry](https://clinicaltrials.gov/study/NCT05738486) identify ALZ 6 as NCT05738486.

[INFERRED BOUND] These are alternative summaries of overlapping cases. Counting them as independent studies would duplicate evidence.

## 3. What did anti-drug antibodies and plaque removal predict?

[OBSERVED HUMAN TRIAL] Among 792 evaluable AACI recipients, 691 developed treatment-emergent anti-drug antibodies (ADA), all with neutralizing activity. Infusion reactions occurred in 68/691 ADA-positive and 2/101 ADA-negative participants. [FDA clinical review, Table 30](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=162) and [label §12.6](https://www.accessdata.fda.gov/drugsatfda_docs/label/2025/761248s004lbl.pdf#page=12). The [pharmacology review](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000ClinPharmR.pdf#page=8) separately reports 693/793. At 12 months in the modified ALZ 6 arm the label reports 176/202 ADA-positive.

[OBSERVED HUMAN TRIAL] In AACI, pre-infusion geometric mean concentrations in time-matched ADA-positive versus negative samples were 2.96 vs 7.53 μg/mL at week 4 (284 vs 543 people), 2.59 vs 9.72 at week 8 (596 vs 192), and 2.52 vs 11.44 at week 12 (664 vs 69). [FDA pharmacology review, Table 7](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000ClinPharmR.pdf#page=39) and [visit data](data/fda_ada.csv).

[INFERRED BOUND] The ADA-stratified reaction difference was +7.86 points (95% Newcombe interval +2.52 to +10.70). The comparison covers 70 of 74 reactions. Event timing relative to seroconversion is unavailable in this table. Ever-positive status uses future data, and visit-specific groups change membership. Neither comparison identifies the causal effect of an immune response to a first infusion. ADA can also change drug exposure.

[OBSERVED HUMAN TRIAL] The [FDA pharmacology review, §4.4.2](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000ClinPharmR.pdf#page=58) reports 462 first ARIA-E events among 2,974 participants in the AACG plus AACI time-to-event dataset. Both studies used a single active schedule. The [earlier analysis](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000ClinPharmR.pdf#page=154) had 37 events in 254 participants.

[IN-SILICO SIMULATION] In the sponsor's fitted model summarized by FDA, APOE, baseline microhemorrhages, time and mean steady-state drug concentration contributed. The applicant reported similar risks across initial rates of plaque removal, baseline C-reactive protein and ADA titers in the larger analysis. Its stated 1.2-fold hazard comparison used an extreme mean concentration of 233 μg/mL (one participant) versus median 52.1. [FDA review, applicant conclusions and reviewer discussion](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000ClinPharmR.pdf#page=60).

[INFERRED BOUND] These are selected covariates in a fitted model. The printed final equation in Table 11 has centered factors that would zero the log-baseline term at the reference values if read literally. The concentration comparison above is quoted as the applicant's summary only. The review provides no equivalence margin or precise exclusion interval for a local soluble Aβ flux effect. Bulk plaque change could miss a brief perivascular surge. Baseline systemic inflammation could miss induced complement. Neither candidate local pathway was directly observed in that analysis.

## 4. A human immune signal with a sampling trap

[OBSERVED HUMAN TRIAL] In lecanemab Study 201 Core, four hours after infusion 1, low lymphocytes among those with normal baseline values occurred in 58/155 in LEC10-BW versus 3/234 with placebo. Subsequent infusion visits sampled **before** infusion. Across all postbaseline samples the reported frequencies were 41.5% vs 9.2%, falling to 6.3% vs 8.4% when the initial post-infusion visit was omitted. [FDA clinical review, PDF pp. 77–80](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2023/761269Orig1s000MedR.pdf#page=77) and [systemic outcomes](data/fda_systemic.csv).

[INFERRED BOUND] The acute between-arm difference was +36.14 points (95% Newcombe interval +28.52 to +44.02). The sampling change alone prevents estimating whether the post-infusion signal attenuated. A repeated design should collect matched pre-infusion and same-hour samples across infusions 1–4, link each to subsequent MRI, and distinguish peripheral cell redistribution from local complement and soluble Aβ transport.

[OBSERVED HUMAN TRIAL] The same LEC10-BW arm had 12/16 first ARIA-E events before infusion 7, with eight recorded after infusion 6. Screening MRI and scans before infusions 5 and 7 were scheduled, with an earlier scan before 4 at European sites. Twenty-five APOE ε4 carriers in this arm were discontinued after a protocol change. [FDA review, PDF pp. 25](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2023/761269Orig1s000MedR.pdf#page=25), [105](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2023/761269Orig1s000MedR.pdf#page=105), [125–126, Table 60](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2023/761269Orig1s000MedR.pdf#page=125) and [dose counts](data/fda_lec.csv).

[INFERRED BOUND] Use the event counts in Table 60. The printed cumulative count after dose 26 is 15, inconsistent with the individual rows summing to 14 through that dose. No paired lymphocyte–ARIA-E table is available here.

[IN-SILICO SIMULATION] For the broader 852-participant Study 201 Core analysis, the sponsor fitted log hazard = B + slope × peak steady-state concentration × exp(−k t). The attenuation parameter k was 0.00479/day (bootstrap 95% interval 0.00256–0.00779). [FDA pharmacology review, Tables 27–28B](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2023/761269Orig1s000ClinPharmR.pdf#page=65).

[INFERRED BOUND] The exposure term halves in ln(2)/k = 145 days (transformed interval 89–271 days). This is a decay time for a log-hazard term. It cannot establish a half-life for microglial desensitization, plaque clearance or vascular repair.

## 5. A different scan calendar

[OBSERVED HUMAN TRIAL] In the high-dose group of aducanumab Studies 301 and 302, 387/1,105 participants developed ARIA-E. First-event counts after infusions 4, 6, 8, 11, 14, 17 and 20 were 88, 93, 81, 54, 16, 8 and 9. These intervals contained scheduled scans at weeks 14, 22, 30, 42, 54, 66 and 78. Five were recorded before infusion 4. [FDA clinical review, Table 11](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2021/761178Orig1s000MedR.pdf#page=159) and [dose counts](data/fda_adu.csv). The [serious ARIA series](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2021/761178Orig1s000MedR.pdf#page=151) includes six extension events among 29. [Protocol version 4](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2021/761178Orig1s000MedR.pdf#page=37) changed high-dose exposure for ε4 carriers.

[INFERRED BOUND] Thus 349/387 (90.2%) first detections aligned with scan intervals. This percentage does not measure the fraction caused by surveillance. Infusion number at detection cannot locate a biological pulse within a scan interval. The 29 serious cases also lack a common denominator with the controlled high-dose cohort.

[INFERRED BOUND] The CSV inputs preserve published counts, with unlisted intervening dose bins set to zero where cumulative totals reconcile. Risk difference intervals above use independent-arm Wilson score limits combined by Newcombe's method without continuity correction. The bounds concern counts in the recorded samples and impose no causal direction.

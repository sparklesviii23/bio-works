# What starts ARIA-E? Immune activation versus impaired drainage

[INFERRED BOUND] **We can narrow the explanations. We cannot identify which process starts swelling from the public human evidence reviewed here.** Immune activity has stronger direct evidence at damaged vessels. A brief drainage bottleneck remains plausible. Neither its presence nor its absence has been demonstrated just before the same vessels start leaking.

[INFERRED BOUND] **M2** proposes that antibody binding activates immune cells or complement around amyloid-bearing vessels and initiates leakage. **M3** proposes that released amyloid accumulates faster than it can leave, disrupting fluid clearance and initiating leakage. Either could amplify the other. The critical question is what happens between exposure and the **first** leak. MRI usually supplies a later detection date.

## Four findings that change the interpretation

### 1 · Much more plaque removed, similar swelling at the same time

[OBSERVED HUMAN TRIAL] In the randomized [TRAILBLAZER-ALZ 4 trial](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089073/), [registry estimates at week 24](https://clinicaltrials.gov/study/NCT05108922?tab=results) show a PET reduction of 62.10 Centiloids with donanemab and 16.41 with aducanumab. Both arms had a common scheduled MRI protocol.

[INFERRED BOUND] **Donanemab removed 3.78 times as much plaque by PET. The swelling curves were close at week 24.** Reading [Figure 5](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089073.1/PMC12089073.1.pdf#page=10) at day 168 gives about 21.0% versus 22.4%. A model in which each removed Centiloid adds the same cumulative hazard would predict **61.7%** with donanemab. Matching the curves would require about **one quarter** of the hazard per Centiloid. Those percentages are approximate curve readings and a conditional calculation. The comparison is much less precise just before the week-24 scans. [Derivation, limits and scan sensitivity](METHODS.md#2-a-randomized-comparison-across-antibodies)

[INFERRED BOUND] This is a problem for a simple version of M3. Whole-brain plaque loss cannot tell how much soluble material enters a particular vessel wall, how quickly it arrives or how much the wall can transport. An immune mechanism could also vary in strength per unit of plaque removed.

### 2 · Most early cases lacked a recorded infusion reaction by the cutoff

[OBSERVED HUMAN TRIAL] In 853 donanemab recipients in ALZ 2, the FDA recorded 116 first MRI edema cases and 36 first infusion reactions through three doses. [Table 36](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=171) and [Table 137](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=336)

[INFERRED BOUND] Even allowing every reaction to overlap with edema, **at least 80 of 116 (69%)** lacked a reaction by that cutoff. This rules out a required overt systemic reaction for most of these recorded cases. If the local mechanism initiated every case, a recorded reaction could flag at most 31% of them in this sample. Local Fc or complement activity could be clinically silent. [FDA analyses of three antibodies](FDA.md)

[OBSERVED HUMAN TRIAL] At 24 weeks in [ALZ 6](https://pmc.ncbi.nlm.nih.gov/articles/PMC11963282/), standard and modified arms had 49/207 and 29/212 edema cases, yet infusion reactions numbered 28/207 and 36/212. [INFERRED BOUND] The regimen effects on these outcomes differ by 13.45 percentage points. The widest nominal 95% normal interval across possible overlaps is 2.35–24.54 points. The change in reactions alone remains uncertain.

[INFERRED BOUND] We tried to assign a percentage to each mechanism using all four arms. Suppose every immune-initiated case has a recorded reaction and every remaining case arises at the same risk per Centiloid. The implied immune share in the standard arm is **40–57%** at the observed point estimates. Allow 50% reaction sensitivity and a relative risk per Centiloid from 0.6 to 1/0.6 of standard, and the set expands to **0–100%**. Even the strict version has an uninformative conservative sampling envelope. **The narrow range comes from the assumptions.** [Algebra and sensitivity](METHODS.md#3-within-one-antibody-four-randomized-schedules)

![Effects of assuming plaque loss and systemic reactions measure the two local mechanisms](figures/proxies.png)

### 3 · Earlier MRI data give a small, unstable advantage to M3

[OBSERVED HUMAN TRIAL] [ALZ 6 supplemental Figure S2](https://pmc-oa-opendata.s3.amazonaws.com/PMC11963282.1/ALZ-21-e70062-s002.pdf#page=18) gives 154 MRI cases across four arms by week 24. [INFERRED BOUND] We bounded the number detected by days 40 and 120 from curve heights and later risk sets. These counts had not been used to fit either model.

[IN-SILICO SIMULATION] With each arm withheld in turn, the conditional timing deviance was **19.32 for M2 and 17.57 for M3**. Lower is better. The 1.75 difference changes sign in resampling (middle 95% from −2.47 to +5.57) and in some scan scenarios. In the standard arm both predicted about **17** cases by day 40 versus about **9** inferred, and about **13** after day 120 versus **23–24** inferred. Neither predicts the timing reliably. A different immune-pulse model also beats M3 on the original longer windows. [Predictions and sensitivity](METHODS.md#4-a-new-test-using-earlier-points-on-the-randomized-curves)

![Timing scores and standard-arm errors](figures/timing.png)

[INFERRED BOUND] The [earlier gap of 178](../README.md) is a discrepancy under constant risk. It cannot be partitioned into 178 individual mechanisms. The [99 recurrences among 315 re-exposed people](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/) also cannot resolve this. Either residual immune susceptibility or persistent drainage limitations could recur. Eligibility to resume and subsequent exposure were selected.

### 4 · Tissue establishes participation more clearly than initiation

[OBSERVED HUMAN PATHOLOGY] [Solopova et al.](https://pubmed.ncbi.nlm.nih.gov/38086820/) found inflammatory vascular injury after lecanemab. [Boon et al.](https://pubmed.ncbi.nlm.nih.gov/41109234/) found complement and macrophage-associated changes in prior ARIA regions after aducanumab. [Boche et al.](https://pubmed.ncbi.nlm.nih.gov/18953056/) found more amyloid-positive vessels after active immunization. [Four of five patients](https://pubmed.ncbi.nlm.nih.gov/41260674/) in a small imaging study had greater PET signal loss in previous edema regions. [Pathology and fluid evidence](PATHOLOGY.md)

[OBSERVED HUMAN PATHOLOGY] The [lecanemab complement cohort](https://pmc.ncbi.nlm.nih.gov/articles/PMC13550506/) had one edema case among seven ARIA cases and **none** with edema in its paired PET cohort. The [immune cell study](https://pmc.ncbi.nlm.nih.gov/articles/PMC12960807/) involved six people. [INFERRED BOUND] Reanalysis of the original workbook shows that the effector memory CD8 difference reverses when expressed within four CD8 subsets. A separate TEMRA shift persists, with only two matched pairs involving edema. [Donor-level results and biomarker audit](BIOMARKERS.md)

[INFERRED BOUND] My working hypothesis is that local amyloid exposure and vascular susceptibility jointly set the conditions for injury, with immune activation and impaired clearance potentially reinforcing each other. Tissue gives greater confidence about **immune involvement** than about a transient flow obstruction. A reactive immune response after impaired clearance would leave many of the same findings. There is no defensible probability here that M2 starts more cases than M3.

## Can existing archives settle it without a new trial?

[INFERRED BOUND] **Possibly, if they contain measurements that are missing from the public tables.** The [order-reversal proof](METHODS.md#1-an-exact-limit-on-inferring-the-order-of-events) shows why even unlimited MRI observations can fail. A two-stage model can yield exactly the same swelling curve when the order of immune and drainage responses is reversed. More endpoint observations cannot always substitute for an intermediate measurement.

[OBSERVED HUMAN TRIAL] The [ALZ 4 data-sharing statement](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089073/) describes a proposal and agreement process through [Vivli](https://vivli.org/) and excludes pharmacokinetic and genetic data from that offer. [OBSERVED HUMAN PATHOLOGY] The [public immune workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC12960807.1/41467_2026_68921_MOESM4_ESM.xlsx) supplies cell counts. [INFERRED BOUND] Neither establishes that the required pre-event samples are banked, accessible or suitable for the assays. No restricted records were obtained and no request was submitted.

1. [INFERRED BOUND] **Audit timestamps first.** Prioritize the randomized ALZ 6 schedules and common-imaging ALZ 4 comparison. Link actual infusion times, last negative and first positive MRI, unscheduled scans, lesion locations, sampling times, PET, withdrawals and exposure changes. Check for stored material *after exposure and before a negative scan*, with enough subsequent follow-up to detect incident edema. An observation between the last negative and first positive scan could already reflect injury.
2. [INFERRED BOUND] **Look for two independent measurements.** In matched pre-event samples, a validated local immune response might include complement cleavage products or terminal complexes with blood–CSF barrier controls. A drainage measurement would need calibrated solute residence or outflow information using existing serial measurements, with free and bound Aβ and local imaging where available. Lumbar concentration, whole-brain PET, enlarged perivascular spaces and diffusion MRI alone cannot establish flux. Check sample handling and marker delay before interpreting a null.
3. [INFERRED BOUND] **Test whether the trial manipulates the two signals differently.** Under an additive model let y contain three randomized arm contrasts for subsequent edema risk, and let X contain corresponding contrasts in calibrated pre-injury immune and transport signals. If y = Xβ, both contrasts are measured without unmodeled cross-response, and no direct schedule effect bypasses them, rank two permits β = (XᵀWX)⁻¹XᵀWy for positive definite W. Check the smallest singular value and whether the remaining contrast fits. Account for error in X and shared controls, and bound a direct effect. Randomization alone does not establish these assumptions. The [public proxy calculation](results/proxy_projection.csv) has rank two but fails to reproduce most of the schedule contrast.
4. [INFERRED BOUND] **Test order separately.** An immune rise while validated transport is still preserved, preceding permeability change and the future lesion, would weaken obligatory drainage-first. Retention with a validated absence of earlier immune response would weaken obligatory immune-first. Compare matched unaffected regions and event-free risk sets, account for interval censoring and selective sampling, and repeat excluding all samples taken during possible occult injury. Simultaneous signals or uncertain assay delays leave the sequence open. The contrast regression alone cannot date the initiating event.

[INFERRED BOUND] The highest-value next action is a check of the existing specimen and imaging inventories. If these archives have only baseline blood, late PET and post-event tissue, they can refine vulnerability and timing but cannot uniquely assign causation. See [additional antibody comparisons](EXPERIMENTS.md), [prior Fc comparisons](../ANTIBODIES.md) and [measurement specificity](../PANEL.md).

## Reproduce

[IN-SILICO SIMULATION] Run from this directory within the parent project. The scripts use the existing parent model and input CSVs read-only. Python dependencies are listed in [requirements.txt](requirements.txt). The default run is offline. The optional second command validates curve colors and workbook rows against public files in memory.

```sh
./run.sh
VERIFY=1 ./run.sh
```

[IN-SILICO SIMULATION] The run regenerates [tables](results/), [PNG and PDF figures](figures/) and executes [17 tests](test_separation.py). The archived [source check](results/sources_checked.csv) records the last live verification. [Methods](METHODS.md) detail approximations, calibration and scope. This is a research analysis with no individual treatment or restart guidance.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

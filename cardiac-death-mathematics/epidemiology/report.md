# Paper A | Independent clinical and survival audit

27 December 2026 UTC. Read with [analysis lock](../research_logs/lock.md), [MUSIC amendment](music_lock.md), [clinical extraction](inputs.json), [derived aggregates](../statistical_analysis/aggregates.json) and [MUSIC estimates](../statistical_analysis/music.json). This is an independent calculation relative to V1 with prior exposure to its results. Extraction and numerical review here were by one researcher. Additional studies are exploratory. This is a targeted audit, without systematic-review or causal claims.

## Decision

A majority above 35% depends on the population, the measurement date, the endpoint and the time allowed for events. The strongest direct counterexample here is chronic ambulatory heart failure. In MUSIC, 22 of 80 recorded pre-transplant sudden cardiac deaths (SCDs) by 36 months were above 35% at baseline. The competing-risk estimate of that share is **27.61% (95% person-bootstrap interval 17.99–37.92%)**. At the same risks an equal mix would give 32.07%. The observed mix reduces that reference share by 4.46 percentage points (1.72–7.04). This is descriptive standardization within MUSIC.

Community echo cohorts ARIC and CHS support a majority using conservative baseline cutoffs. Oregon and Fingesture establish majorities in the measured subsets. The parent case series permit either answer. PROFID's 56.78% describes recorded composite events across unequal follow-up. Its phase 1 fixed-time reconstructions are near the boundary and change sides between 12 and 36 months. A fatal-SCD-only contrast cannot be recovered there.

## A-01 | Population and clocks

At a specified index, let H mean baseline EF ≤35%, L mean >35%, and π the H fraction among those at risk. EF is expressed as a percentage. L includes mildly or moderately reduced function. Let D(t) denote a first target event by time t before specified competing events. For stratum s with positive mass, let r_s(t)=P(D(t)|s). Partition D(t) into disjoint H and L intersections. By the definition of conditional probability their masses are πr_H and (1−π)r_L. Assign a zero joint mass for an empty stratum without requiring its conditional risk to exist. When their sum is positive, the L share is

    F(π,r) = (1−π)r_L / [πr_H + (1−π)r_L].

Cross-multiplication gives a strict majority iff (1−π)r_L > πr_H. Positive equal masses tie. A sole positive mass gets the entire share. If neither mass is positive the share is undefined. For nonempty strata and r_L>0 the equivalent ratio condition is (1−π)/π > r_H/r_L. With r_H+r_L>0 the interior boundary is π*=r_L/(r_H+r_L). For a finite partition sum p_s r_s over the target bands and divide by the sum over all bands. For continuous or mixed EF X use ∫_{x>35} P(D(t)|X=x)dP_X(x) divided by the unrestricted integral, retaining any mass at 35 in H. Plugging in raw event fractions and their own denominators cancels each stratum size. That calculation alone explains no causal fraction of disease.

## A-02 | New analysis of public MUSIC participants

**Attribution.** Contains information from [MUSIC 1.0.1, Martin-Yebra A, Martínez JP, Laguna P, PhysioNet, 2025](https://doi.org/10.13026/z3m7-rf58), made available under the [Open Database License v1.0](https://opendatacommons.org/licenses/odbl/1-0/). See [catalogue](https://physionet.org/content/music-sudden-cardiac-death/1.0.1/) Methods, Data Description, Release Notes and Ethics. [Database paper](https://cinc.org/archives/2024/pdf/CinC2024-355.pdf) pp 1–2 describes enrollment investigations and death definitions. The [MUSIC secondary paper](https://pmc.ncbi.nlm.nih.gov/articles/PMC8519935/) Methods documents committee classification. No individual adjudication dossiers or evidence of blinding to EF were available.

**Flow and coding.** Eight Spanish university hospital HF clinics, April 2003–December 2004 entry, stable symptomatic NYHA II–III, mixed etiologies, selected patients with higher EF required additional HF evidence. Recent acute coronary syndrome, surgically correctable severe valve disease and other survival-limiting disease excluded per catalogue. Baseline echo was part of enrollment. No precise EF-to-entry offset verified. No delayed entry on this enrollment clock. Age 18 to top-coded >89, 718 men, ancestry and center not available for adjustment. One clinical line per distinct study key, 992/992 unique, no linkage or ECG waveform analysis. Three missing EF values excluded, leaving 989. Public file columns B and C are follow-up days and capped days, despite the catalogue's description of dates. All 695 blank exit codes D paired with E=0 and match reported survivors. Treat these as administratively censored. D=1 loss (11), D=2 transplant (20), D=3 death (266) with E=3 sudden (94), E=6/7 pump failure (111), E=1 noncardiac (61). The SCD definition covers witnessed death within 60 minutes absent clear noncardiac cause, unexpected unwitnessed death within 24 hours absent preceding progressive failure or other cause, or death during attempted resuscitation. It does not certify the terminal rhythm.

The [2009 derivation publication](https://pubmed.ncbi.nlm.nih.gov/19240065/) abstract reported 90 sudden and 267 total deaths. The 2024 database paper and current catalogue give the CSV counts but describe median follow-up of 44 months to November 2008. B's median is **1,805 days**, maximum 2,065, and C equals min(B,1460) for every row, differing for 703. No B/C difference affects either horizon. The reason for the discrepancy and version-specific death reclassification remain unresolved. Results use the file as released. No death count or elapsed date was altered to match the older paper.

**Analysis.** Time since enrollment, baseline EF, observed care. Target first pre-transplant SCD. Other death and transplant absorb the person, loss and study end right-censor, event before censor on ties. At each event day u use the number at risk just before u, Y(u). Estimate survival just before u as the product over v<u of 1−d_all(v)/Y(v), counting all three absorbing outcomes. Sum S(u−)d_SCD(u)/Y(u) for u≤t. Death from other causes removes future opportunity for SCD. Treating competing death as ordinary censoring in a Kaplan–Meier complement estimates a different quantity. A cause-specific hazard conditions on being event-free, whereas Fine–Gray relates covariates to a subdistribution retaining competing cases in a modified risk set. Neither coefficient alone determines an individual treatment benefit.

The table reports 12 and 36 months as 365.25 and 1095.75 elapsed days. Cohort membership, including EF prevalence, and both horizons were recomputed in each of 2,000 person bootstrap samples (seed 20261227, percentile limits). Each person contributes once. No center or family key was available. Intervals assume independent people and independent censoring within EF strata, and do not account for between-center clustering or endpoint error. Independent exact inverse-censor weighting agreed within 10⁻¹², with censor survival decremented after same-day events.

| Months | EF | N | SCD | Other death | Transplant | Lost | Still at risk | SCD CIF % (95%) |
|---|---|---:|---:|---:|---:|---:|---:|---|
| 12 | ≤35 | 547 | 28 | 30 | 8 | 1 | 480 | 5.13 (3.29–7.07) |
| 12 | >35 | 442 | 10 | 15 | 0 | 4 | 413 | 2.27 (0.94–3.81) |
| 36 | ≤35 | 547 | 58 | 94 | 18 | 3 | 374 | 10.64 (8.05–13.41) |
| 36 | >35 | 442 | 22 | 46 | 1 | 6 | 367 | 5.02 (3.04–7.12) |

No administrative censor before either horizon. H/L CIF ratios were 2.26 (1.18–5.56) and 2.12 (1.34–3.69). Differences were 2.85 (0.54–5.20) and 5.62 (2.29–8.95) percentage points. Among 240 with EF 36–49 and 202 with EF ≥50, 36-month SCD CIFs were 6.29% (15 events) and 3.50% (7), with other death CIFs 7.96% and 13.56%. These small subgroups are descriptive. Across all released follow-up, 68/547 H and 26/442 L had SCD. EF at death, later device changes, and time-dependent treatment effects are unknown.

**Composition reference.** Retain each observed stratum's full within-stratum covariate and care distribution and change only its mixing mass. This defines a supported, balanced two-stratum pseudo-population by random resampling within strata. No uniformity of age or comorbidity across H and L is assumed. The observed π=55.31% (52.07–58.44) exceeds the tie values 30.70% at 12 and 32.07% at 36 months. With the observed mix, shares are 26.36% (12.94–41.20) and 27.61% (17.99–37.92). At π=0.5 they are 30.70% (15.25–45.89) and 32.07% (21.32–42.67). Observed minus balanced shifts are −4.34 (−7.08 to −1.51) and −4.46 (−7.04 to −1.72) percentage points. Compared with the actual mix itself the shift is zero. No transport to a different health system is warranted.

For a deliberately joint change from balanced at 12 to observed at 36 months the net change is −3.09 points (−14.73 to +8.84). Change composition first and the increments are −4.34 then +1.25. Change horizon first and the increments are +1.36 then −4.46. Symmetric averages are −4.40 composition (−6.91 to −1.64) and +1.31 horizon (−10.00 to +12.19). Holding the actual population fixed, its own 12-to-36 expansion has **zero composition change**. The mixed-reference example does not attribute a shift over time to changes in enrollment.

**Sensitivity.** Let each loss before the horizon either have or avoid SCD by the horizon. Minimize the L share by assigning all H losses to SCD and no L losses, and reverse to maximize it. The finite-cohort envelopes are 25.64–33.33% and 26.51–32.56%, conditional on observed EF and correct cause. Exhausting eight allocations of the three missing EF values gives 27.55–27.69% at 36 months under the primary estimator. Censoring transplant gives 27.30% under a stronger censoring assumption. Only 857/992 have documented absence of any prior device, 11 have specific ICD codes and four unknown device codes. Restricting to the 854 with documented device absence and known EF gives 25.44%. Prior indication cannot be fully separated. Of 992, 92 are at exactly 35. Moving them to L gives 42.56%. Moving the cutoff to 30 or 40 gives 48.89% or 12.59%. These last contrasts change the question.

![Estimated MUSIC incidence and conditional PROFID comparisons](../statistical_analysis/horizons.png)

## A-03 | PROFID clocks and competing endpoints

[Peek et al., EHJ 2024](https://pmc.ncbi.nlm.nih.gov/articles/PMC11560274/), Methods from Data sources through Statistical analysis, Results Phase 1, Tables 1–3, Fig 1 p 4622, [supplement](https://pmc-oa-opendata.s3.amazonaws.com/PMC11560274.1/ehae326_supplementary_data.docx) dataset descriptions, Tables S1–S5 and Fig S3. [Correction, 2026](https://doi.org/10.1093/eurheartj/ehag167) changes coauthor Ivo Roca-Luque's name and disclosure initials only.

Twenty data sets from Europe, USA and Israel. Eligibility includes adults >18 after MI or CAD with ischemic cardiomyopathy and EF <50%. Exclusions include baseline secondary-prevention ICD, ICD within 40 days after MI, baseline CRT, coexisting specified nonischemic, congenital or primary electrical disease and early death or endpoint through day 40. Non-ICD classification uses no device within three months after MI, potentially incorporating future information relative to study time zero, the later of enrollment and 40 days post-MI. Supplement SLSN describes 22 starts at hospitalization, so exact harmonization is unverifiable. Varying elapsed time since infarction creates survivor selection. Later secondary-prevention implantation counted as an endpoint. Later primary-prevention implantation continued in the original group. Table 1 non-ICD H and L mean ages 72.6 and 68.3, male 68.4% and 67.7%. S1 defines echo EF in percent. Table 1 reports 94 missing pre-imputation values across all groups, and Methods describe fuzzy K-means. How those 94 were assigned to strata, the uniformity of EF timing and within-fold imputation cannot be established. Ancestry-specific transport cannot be assessed.

**Endpoint provenance.** Primary non-ICD endpoint includes SCD or arrest. Two datasets add VT/VF. ASTN includes nonfatal arrhythmias and appropriate therapy, ATMS includes resuscitated arrest and uses two independent adjudicators, SWHR uses arrest registries, PRDT uses timing and mechanism, DRVT includes sleep deaths, ISAR counts deaths during resuscitation, MDII describes a much shorter symptomatic window, and SHFT requires sudden arrhythmic cardiac death. The NANC source describes a composite but also device recipients. Without a harmonized patient-by-endpoint map the exact second non-ICD VT/VF contribution is unresolved. The ICD comparison starts at primary-prevention implantation and counts first appropriate pacing/shock or shock alone. Its 1,326/7,543 over mean 30 months and 12/36-month CIFs 9.12/18.42% concern therapy. Figure S3 reports 2,227, 10,877 and 21,489 all-cause deaths in ICD, H and L respectively. The other-death curves dominate the non-ICD composite. Subtracting composite events from total deaths would mix fatal and nonfatal outcomes.

**Contrasts.** H had 1,193/25,058 (4.761%), L 1,567/107,603 (1.456%) with mean follow-up 46.5 and 57.6 months. Ratio 3.26926. L contributed 1,567/2,760 (56.78%, illustrative independent-event binomial interval 54.90–58.63%). No common time or exact person-time rate follows. A reassignment of 187 recorded events from L to H ties the sample. If endpoint refinement only removes L events, removing 374 would tie it. The fatal-only distribution is unknown.

Table 2 reports subgroup **Fine–Gray CIFs** with confidence limits. These are cohort-level published estimates, distinct from model-validation predictions. Exact marginalization, study weighting and censoring implementation are insufficiently specified to certify their equivalence to empirical stratum-specific Aalen–Johansen estimates. Conditional reconstructions use the matching phase and non-ICD denominators, holding π fixed. They assume each estimate pertains to that phase's own stratum distribution. They are not observed event counts or standardized causal effects.

| Phase and month | H % (95% CI) | L % (95% CI) | H/L | L share % | Sensitivity % at ρ=0 |
|---|---|---|---:|---:|---:|
| 1, 12 | 1.84 (1.68–2.01) | 0.38 (0.34–0.41) | 4.84 | 47.00 | 43.79–50.24 |
| 1, 36 | 3.41 (3.18–3.63) | 0.87 (0.81–0.92) | 3.92 | 52.28 | 49.99–54.57 |
| 2, 12 | 3.66 (2.12–5.19) | 0.41 (0.01–0.81) | 8.93 | 16.09 | 1.996–64.36 |
| 2, 36 | 7.34 (5.14–9.54) | 1.89 (1.02–2.75) | 3.88 | 30.59 | 19.72–44.16 |

Phase 1 π=18.89% versus boundaries 17.12% and 20.33%. Rounding each CIF ±0.005 percentage point yields 46.60–47.39% and 52.10–52.46%. This ignores sampling uncertainty. Approximate log-risk SEs use log(upper/lower)/3.92. For log(H/L), combine by s²=s_H²+s_L²−2ρs_H s_L. Transform ±1.96s limits through 1/[1+π(H/L)/(1−π)], reversing order. At ρ=−1 the widest intervals are 42.47–51.58% and 49.04–55.51%. The marginal-CI rectangles give 42.08–51.17% and 48.93–55.40%, with at least nominal 90% simultaneous coverage by a union bound if both published intervals are valid. No paired time-trend test follows. Phase 2 uses 576 H and 986 L from the selected CMR analysis, which adds a dataset and shares six with phase 1. Its sparse, asymmetric 12-month L interval makes log approximations especially fragile. There is no adjustment for sampling the target mix, meta-analysis dependence or outcome definition uncertainty.

### A-04 | Prediction evidence and the precision gate

PROFID held out each dataset in turn, pooled phase 1 validation by random effects and evaluated time-dependent discrimination and observed-to-expected cumulative incidence at 36 months. Table S2 describes screening and interactions. The paper does not fully specify the concordance control set, censor weighting, fold-local preprocessing or paired covariance. These are point estimates with **95% prediction intervals across similar datasets**, not confidence intervals for model differences.

| Group | LVEF only c | Flexible c | Forest c | LVEF only O/E | Flexible O/E | Forest O/E |
|---|---|---|---|---|---|---|
| H | .53 (.51–.54) | .53 (.44–.61) | .55 (.46–.64) | 2.02 (.21–19.13) | 1.31 (.11–16.23) | 1.47 (.25–8.68) |
| L | .56 (.37–.74) | .61 (.46–.73) | .62 (.50–.73) | 1.24 (.37–4.18) | .65 (.05–8.69) | .77 (.19–3.18) |
| ICD therapy | .50 (.49–.51) | .50 (.49–.51) | .50 (.47–.54) | .88 (.21–3.76) | .32 (.07–1.37) | 1.04 (.24–4.56) |

Figure 1, Table S3. There are numerical gains, especially for L. No paired uncertainty establishes a stable gain over continuous EF across cohorts. A PI touching .50 is not a formal test of the difference. Discrimination across H and L includes cross-stratum pairs absent here. O/E describes aggregate calibration and cannot recover calibration slope, intercept or net benefit. Table 3 phase 2 H goes from .40 (.31–.49) to .54 (.44–.63) with CMR added to age, sex and EF. L goes from .52 (.36–.67) to .56 (.42–.71), O/E .37 to .36. The authors call these prediction intervals despite reporting fixed-effect pooling, which leaves between-study generalizability unclear. S4–S5 compare scar definitions chosen using performance across all datasets, creating potential selection optimism.

An important positive comparator is [Chugh et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC9034059/), Methods, Table 2, Dataset 4, external n=255. For out-of-hospital documented VF/pulseless VT versus selected controls, the clinical/ECG/echo model had c=.782 (.718–.846) against EF-only .701 (.641–.760), a numerical gain of .081. The abstract emphasizes ≤35%, with .638 the training comparator. The selected case-control design lacks prospective absolute-risk calibration and a common-horizon continuous-EF benchmark. [Deo et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC5021600/) Results, echo subcohort, assessed adding EF to a general-population score in a largely normal-EF population, a different comparison. Do not equate any of these with a new validation here.

No new prediction fit. Even the whole MUSIC file supplies <200 SCD, before any split or weighting. At sensitivity .5, a normal-approximation 95% half-width of .07 needs 196 independent events. The lock requires ≥200 training events for ≤10 effective parameters and ≥200 independent test events and nonevents after weighting. No precision target can be rescued by counting ECGs. With approved data, verify timing and adjudication first, retain a latest independent study, group families and repeats, learn imputation and a prespecified spline only inside training folds, compare against threshold and continuous EF on exactly the same people, and use prespecified competing-risk controls, censor-adjusted Brier and precision–recall, paired cluster intervals, subgroup calibration intercept/slope and observed vs predicted risk. Evaluate decision utility only with specified tradeoffs and independently identify treatment effects. No restricted workflow was run.

## A-05 | Missing measurements, ascertainment and time drift

[Stecker et al., JACC 2006](https://www.jacc.org/doi/10.1016/j.jacc.2005.11.045), pp 1161–66, Methods, Results opening, Table 1 and ICD eligibility paragraph. Publisher-indexed full-text sections, tables, abstract and discussion were accessible in search. Direct PDF/HTML retrieval failed, so a separate supplement and a complete page audit remain unconfirmed. Multnomah County, all ages, February 2002 through January 2004. EMS, examiner and hospitals with missed-case audits, three cardiologists by majority, witnessed within 1 h of onset or found within 24 h of last well, excluding expected or identified noncardiac deaths. Inclusion irrespective of resuscitation attempt. Do not infer universal autopsy or documented arrhythmia. Of 714 cases, 704 had EMS or examiner records. This does not measure access to earlier imaging. No pre-arrest ICD, four assessed cases had prior arrest without severe dysfunction. The 121 with sufficient antecedent LV information averaged age 70 versus 66 for 593 unknown, 44 vs 238 women. EF assessment modality was echo 107, contrast 13 and radionuclide 1. A separate echo history paragraph reports 112 ever imaged. Quantitative or qualitative EF counts were 36 ≤35, 27 at 36–54 and 58 ≥55. Of 117 dated assessments, 74 fell within two years. No EF-by-date cross-tab was verified, but at least 74−36=38 of 74 recent assessments were above 35. A fixed testing opportunity for all 714 is unproven.

[Silvola et al., Europace 2025](https://pmc.ncbi.nlm.nih.gov/articles/PMC12703369/), Methods, Fig 1, Tables 1–3, Limitations and [supplement](https://pmc-oa-opendata.s3.amazonaws.com/PMC12703369.1/euaf306_supplementary_data.docx) Tables S1–S5. Consecutive unexpected cardiac deaths, Oulu district, 1998–2017. Forensic autopsy plus records and police investigation, noncardiac findings excluded. No systematic terminal rhythm verification. ICD carriage did not exclude a case. Retrospective electronic search for the latest unrelated echo, predominantly Simpson, also visual or M-mode. Median 2 years before death (IQR 1–5), 79.3% within 5 years. Methods, Fig 1 and Table 1 support 5,869=5,153+716 despite Results saying 5,969. The Table 1 total female cell 716 conflicts with 1,086+152 and its ischemic total 4,392 with 3,858+544. Avoid those totals. Measured cases were older (66.2 vs 64.7) and had more gross scar (415/716 vs 1,996/5,153). Neither testing indications nor eligibility are known for each nonrecord. EF counts 110 ≤35, 157 at 36–49 and 449 ≥50 close in both sex and etiology cross-tabs. Ancestry and age range not established from these tables.

A check of the four S1–S4 joint tables gives substantial/moderate/mild/absent fibrosis by ascending EF bands as (30,43,67), (67,83,236), (13,29,116), (0,2,30). Average ranks weighted by cell frequencies give Spearman **−.21368** with increasing EF and increasing severity. Reversing either coding gives +.21368, reproducing the published magnitude (.214, .141–.285, S5). Direction must reference coding. This is ordinal, unrelated to a fitted continuous-EF prognosis. S5 gives .199 (.101–.294) within two years and .225 (.114–.331) within one. Those are correlations, not EF case fractions. Only autopsied cases enter, so fibrosis association cannot establish incremental prediction.

**Estimand.** Suppose a binary clinical classification exists for every target case under a defined measurement opportunity. Let q=m/N denote observable coverage, a the number measured H, b=m−a, θ=a/m, u=P(H|unmeasured,case). Partitioning H gives qθ+(1−q)u. Assigning all unmeasured to L or H realizes the endpoints a/N and (a+N−m)/N. Any fraction between them follows by choosing u in [0,1] in a population. In a finite sample take integer increments of 1/N. The L interval reverses and complements the H interval. When m=0 neither θ nor a selection odds ratio exists and the interval is [0,1]. When m=N there is no imputation. This targets a latent well-defined historical classification. If the variable literally means last recorded EF and there was never an exam, it is undefined. Without a temporal bridge these are not bounds on EF at death. The 714 and 5,869 are all ascertained cases, not certified clinically eligible-for-testing denominators.

| Series | Measured >35 (exact 95% CI) | All-case L range | All-case H range | Outer 95% L region | Missing H needed to end L majority |
|---|---|---|---|---|---|
| Oregon | 85/121, 70.25% (61.26–78.21) | 11.90–94.96% | 5.04–88.10% | 9.62–96.44% | 321/593 ties, 322 reverses |
| Fingesture | 606/716, 84.64% (81.78–87.20) | 10.33–98.13% | 1.87–89.67% | 9.56–98.46% | 2,825/5,153 reverses |

The measured intervals condition on m. For the entire identified interval use the exact one-sided 97.5% binomial lower limits for both P(measured L) and P(measured H) out of N. The L region spans the former through one minus the latter, with joint coverage ≥95% by the union bound under independent sampling of cases. The registry counts themselves are fixed. These hypothetical repetitions do not compensate for selection, geographic clustering or measurement drift.

If missing cases are no more likely to have H than tested cases, the lower endpoint of L becomes 70.25% and 84.64%. If missing H is at least as common, these become upper endpoints while 11.90% and 10.33% remain lower endpoints. Symptom-driven referral supports the first direction, while poor access among severely ill people or newly deteriorating disease could favor the second. For R=odds(H|missing)/odds(H|measured), use u=Rθ/(1−θ+Rθ). At R=¼,1,2,4,8,16 the L percentages are respectively 87.01,70.25,56.87,42.73,30.83,22.58 in Oregon and 94.31,84.64,74.74,61.19,46.13,32.81 in Fingesture. The continuous tie occurs at u=(N/2−a)/(N−m) or R=2.786 and 6.683. Observed data alone leave R unrestricted.

For hypothetical differential misclassification of H among measured cases use θ*=(θ+Sp−1)/(Se+Sp−1), only if the denominator is positive and θ* feasible. Model missing status via R relative to corrected measured status. With R=4 and (Se,Sp)=(.90,.99), L is 40.02% and 59.84%, versus 51.64% and 81.16% for (.98,.90). These asymmetric scenarios concern class error in the measured group. They do not identify errors conditional on time, device or cause. [Pope et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12317826/), Methods, Results and Fig 3, directly document drift. HF cases including eligible arrest survivors with ≥2 prior unrelated echoes ≥6 months apart, first within six years, changed among three bands in 216/526 Oregon and 68/191 Ventura. Of initially H, 45% and 33% moved above 35. Their selection and changing therapy preclude using these as correction factors.

![Measured shares, identified sets and selection sensitivity](../statistical_analysis/selection.png)

## A-06 | Other populations and endpoint specificity

[Konety et al., Circ Cardiovasc Imaging](https://pmc.ncbi.nlm.nih.gov/articles/PMC5010094/), Methods, Tables 1–3, row Reduced LV ejection fraction. Echo landmark and separate physician review blinded to echo. Definite or possible presumed sudden arrhythmic death, out of hospital or ED, no obvious noncardiac cause, stable within 24 h if unwitnessed. In Jackson ARIC (2,383, mean 58.8, 64% female, all African American as reported), 36 cases had EF ≥50, 7 lower, one outside that cross-tab among 44 events. In CHS (5,366, mean 72.9, 58% female, 12% African American), 208 had normal qualitative EF ≥55 and 67 lower among 275. Thus the baseline >35 shares lie within **81.82–100% and 75.64–100%**, ignoring measurement error, with exact binomial intervals for the observable qualifying fractions 67.29–91.81 and 70.12–80.59%. Median follow-up 7.3 and 13.1 years. Methods describe adjudication through 2001 and 2006, despite conflicting Table 3 dates. Do not infer a 35%-specific hazard ratio from the broader groups. Echo timing and qualitative grades matter.

[Gorgels et al., Maastricht](https://doi.org/10.1016/S0195-668X(03)00191-X), [article text](https://scispace.com/pdf/out-of-hospital-cardiac-arrest-the-relevance-of-heart-5dptv2ig7s.pdf), pp 1205–07, Tables 1–3. Ages 20–75, 1997–2000, emergency and GP reports, unexpected out-of-hospital loss of vital signs within 24 h of symptoms, excluding trauma, intoxication and terminal noncardiac illness. Among 492 arrests, 224 with cardiac history, 59 overt HF and 268 without history. Text reports first manifestation in 52% of men, 59% of women. Its 357 men plus 137 women do not sum to 492. Table 3 has 38,32,29,101 among 200 echo cases in 0–30,31–40,41–50,>50 bands. The ambiguous band yields L between 130 and 162 (65–81%) and between 130 and 454 of 492 overall (26.42–92.28%). In 81 with echo within the study period, 41–55 above 35. The regional 9,258 ever-imaged patients cannot provide equal time-at-risk by simple division.

[Tseng et al., POST SCD](https://pmc.ncbi.nlm.nih.gov/articles/PMC6013842/), Methods, Results and Fig IIA. San Francisco 2011–14, multidisciplinary review with autopsy, histology and toxicology. Among 525 autopsied WHO cases, 293 arrhythmic (55.81%, 51.44–60.11), 22 other cardiac and 210 noncardiac. This illustrates misclassification and is not a transferable correction factor. [HF subset](https://pubmed.ncbi.nlm.nih.gov/36752450/) and [12-year update](https://pubmed.ncbi.nlm.nih.gov/42029360/) are related samples. The latter reports substantial occult disease. These abstracts contextualize ascertainment only.

## A-07 | Why the historical meta-analysis is withdrawn

For the three V1 pairs (85/121,606/716,1567/2760), y=log[k/(n−k)], v=1/k+1/(n−k), w=1/v. With fixed-weight mean μ and Q=Σw(y−μ)²=172.425, DL τ²=max(0,(Q−2)/(Σw−Σw²/Σw))=.82145. Reweight by 1/(v+τ²) and back-transform mean ±1.96/√Σw_RE. Result **72.0009% (47.7107–87.8750%), I²=98.8401%**. Omitting Oregon, Finland or PROFID gives 72.84%, 63.03% and 78.58%. Independent 45-digit pairwise dispersion arithmetic agrees. As audit only, logit Paule–Mandel gives 71.98% (53.00–85.41% normal). Modified Hartung–Knapp using t₂ and max(1,Q_RE/2) variance multiplier gives DL 20.91–96.15% and PM 29.65–94.00%. Identity and arcsine DL points are 70.55% and 71.25%. An identity-scale interval can exceed unity. Three studies give little information on heterogeneity.

The larger problem is that the inputs condition on different ascertainment, imaging timing, treatment, outcomes and observation times. Even independence is uncertain. ARTEMIS patients in Oulu, 2007–12, could contribute deaths to Fingesture 1998–2017. PROFID phases overlap, and SCD-HeFT and PRE-DETERMINE are already represented. Oregon 2002–04 nests geographically and temporally within later SUDS case studies. Ventura cohorts reuse PRESTO. Konety and Deo reuse ARIC/CHS. POST reports overlap. MUSIC reports and versions follow the same cohort. No attempt at linking or deduplicating people between studies was made. No pooled clinical target or sum of unique patients is asserted.

## A-08 | Prediction, measurement and decisions

Hypothetically treat 54/100,000 as one-year event probability p. Oregon's incidence rate motivates the example but does not estimate an individual probability. With sensitivity s and specificity c, true and false positives have mass sp and (1−c)(1−p). If the sum is positive, PPV is the first divided by the sum. At s=c=.90 this is 486/(486+99,946)=**0.48391%**. The sensitivity-only maximum at fixed p and c is **0.53739%** at s=1. At c=.95, .99, .999 and s=.90 it becomes 0.963%, 4.637%, 32.717%. Raising p to .01 at s=c=.90 gives 8.333%. At c=1 any positive true-positive mass gives PPV=1. There is no PPV when nobody screens positive. These are stipulated probabilities without sampling uncertainty.

For Y=α+βX+ε and W=X+U with finite second moments, Eε=EU=0, Var X>0, Cov(X,ε)=0 and U independent of (X,ε), the population linear slope with intercept is Cov(W,Y)/Var W=β Var X/(Var X+Var U). Zero covariances with U suffice. For Var U>0 the magnitude decreases strictly only for β≠0. A negative slope moves upward. With independent centered unit-variance X and ε and β=1, U=ε/2 gives slope 1.5/1.25=1.2. U=−2ε gives −1/5. These outcome-dependent errors defeat a general attenuation rule. Neither threshold error nor competing-risk hazards inherit this linear result.

Pairwise AUROC counts strict case wins plus half ties. A strictly increasing transformation preserves both indicators for every pair. A calibrated forecast taking .2 and .8 equally often, with corresponding Bernoulli event risks, keeps its AUROC after halving but now predicts .1 and .4 against observed .2 and .8. Rescaling alone does not establish that an arbitrary forecast was calibrated before or becomes miscalibrated. Ranking, absolute agreement, net benefit at specified consequences and an intervention effect answer separate questions.

### Directed graphs and limits of inference

~~~mermaid
flowchart LR
  U[Underlying disease] --> X[True EF at exam]
  U --> S[Symptoms]
  S --> M[Exam recorded]
  A[Access] --> M
  A --> T[Care]
  X --> W[Recorded EF if tested]
  M --> W
  X --> F[Later EF]
  T --> F
  F --> D[Target event]
  U --> D
  D --> R[Included as case]
  Z[Witnesses and workup] --> R
~~~

Selection on M can associate disease with access, and selection on R associates outcome status with ascertainment. EF distribution among measured cases cannot estimate risk absent the EF-specific noncase denominators.

~~~mermaid
flowchart LR
  C[Age, severity, etiology, era] --> E[Baseline EF]
  C --> I[ICD selection]
  E --> I
  C --> J[Time to other death]
  C --> K[Time to SCD]
  I --> K
  I --> J
  I --> A[Detected therapy]
  P[Device programming] --> A
  V[Arrhythmia] --> A
  V --> K
  K --> O[First observed endpoint]
  J --> O
  L[Loss and follow-up limit] --> O
  C --> L
~~~

The time nodes represent competing processes, without an independence claim about latent failure times. A device changes observation and potentially event occurrence. Conditioning on device status can select on severity and EF. Untreated SCD, preventable death, and lives saved by therapy cannot be read from these curves. A causal analysis would require a target intervention with well-aligned eligibility, randomized evidence or defensible conditional exchangeability, consistency, positivity and adequate follow-up under each strategy.

**Clinical context, checked 27 December 2026.** The [2026 ESC HF guideline, ICD recommendation table](https://academic.oup.com/eurheartj/article/47/38/5346/8766302) includes ischemic symptomatic NYHA II–III HFrEF, EF ≤35 despite ≥3 months of optimal therapy, exclusion of the first 40 days after MI and expected good functional survival >1 year. Nonischemic and secondary prevention indications differ. The [2025 US ACS guideline, Table 17](https://www.jacc.org/doi/10.1016/j.jacc.2024.11.009) uses selected indications with timing ≥40 days after MI and ≥90 days after revascularization. EF alone does not define eligibility. Most historical cohorts predate widespread contemporary HF therapy. These data offer no patient-specific treatment recommendation.

## Search, audit and reproduction

[Search snapshot](search_snapshot.json) stores exact queries, dates, source identifiers, returned counts, correction links and trial status. [Screen](screen.csv) records each decision. Europe PMC MEDLINE queries returned 4, 5, 1, 16, 7, 3, 9 and 1 records on 27 December 2026, 46 hits, 44 distinct after two repeats, 14 retained including correction and contextual abstracts, 30 excluded. Crossref DOI metadata for all seeds had no update link even though MEDLINE linked the PROFID correction. No retractions or other seed corrections found in this check. [PubMed Oregon](https://pubmed.ncbi.nlm.nih.gov/16545646/), [Fingesture](https://pubmed.ncbi.nlm.nih.gov/41313719/), [PROFID](https://pubmed.ncbi.nlm.nih.gov/39378245/) and [Maastricht](https://pubmed.ncbi.nlm.nih.gov/12831814/) were also queried. Some PubMed page opens returned browser checks. Europe PMC supplied MEDLINE records. No separate supplement was indexed there for Oregon or Maastricht. Primary text via article search was used for Oregon and a hosted original article for Maastricht.

Supplemental purposive searches outside the 46-hit count used the exact strings below. Portal inventories and citation chains were selected by relevance to adjudicated events, pre-event EF, access and updates. These web searches do not have a reproducible comprehensive hit count. [Access inventory](access.csv) gives direct study links, public dictionary pages and eligibility obstacles. [Source hashes](source_hashes.csv) records retrievable documents without redistributing the articles.

- `"The exact date of LV function assessment" "SCD" 117 Oregon JACC`
- `"Out-of-hospital cardiac arrest" Maastricht Gorgels 492 ejection fraction full text pdf`
- `site:physionet.org LVEF ejection fraction sudden death longitudinal dataset`
- `"MUSIC" 992 Spain heart failure "classified" sudden cardiac cause of death committee clinical events 94 SCD adjudication`
- `site:biolincc.nhlbi.nih.gov request data requirements research materials agreement IRB`
- `site:framinghamheartstudy.org "sudden" "coronary" death adjudicated outcomes mortality 1 hour`
- `site:biobank.ndph.ox.ac.uk "Left ventricular ejection fraction" 22420 MRI`, plus [death field 40001](https://biobank.ndph.ox.ac.uk/ukb/field.cgi?id=40001) and [imaging field 22420](https://biobank.ndph.ox.ac.uk/crystal/field.cgi?id=22420).
- `2026 ACC AHA ESC ventricular arrhythmia implantable ICD primary prevention MI guideline LVEF criteria 40 days HF guideline official`

**From project root**, with uv, Python and curl. First command downloads only the public MUSIC clinical input into memory and checks its SHA-256. It also regenerates all derived analysis JSON, runs independent regression tests and writes figures and environment hashes. Set MUSIC_CSV to the local path of the original public CSV for a network-free rerun with installed dependencies. The published aggregate transcription is frozen. No separate credentials, agreement signature or other data required.

~~~sh
uv run --python 3.13 --with numpy==2.5.5 --with scipy==1.18.1 --with matplotlib==3.11.2 python statistical_analysis/run.py
python3 epidemiology/verify_sources.py
python3 epidemiology/search.py > /tmp/paper_A_search_refresh.json
~~~

The last two commands are optional live checks. Verification reopens 11 key public documents, tests byte hashes and checks Table 2, Table S3, S1–4 cross-tabs, ARIC/CHS Table 3 and the MUSIC manifest. A changed document requires review. It does not automate every extraction, particularly Fig 1 discrimination. The separate search refresh does not overwrite the dated screen. For just the frozen aggregate analysis use `uv run --with numpy --with scipy python statistical_analysis/aggregate.py`. See [environment](../statistical_analysis/environment.json), [test log](../statistical_analysis/reproduce.log), [source check](verify.log) and [test implementation](../statistical_analysis/checks.py).

**Remaining uncertainties.** A synchronized, adjudicated, fatal-only event file with testing dates, cohort and censoring identifiers would resolve the principal PROFID ambiguities. Representative scheduled imaging or a probability sample of previously unmeasured cases with comparable timed measurements is needed to narrow the historical selection sets. MUSIC needs clarification of the historical versus released follow-up and endpoint coding and independent replication in a larger contemporary cohort. Protected records were neither requested nor accessed. The conditional reconstructions and the exploratory public analysis warrant independent review before submission.

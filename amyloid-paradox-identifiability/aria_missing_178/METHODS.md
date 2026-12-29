# Methods and audit trail

[INFERRED BOUND] **Estimand.** How much timing information is missing from a model of *ever* having MRI-detected ARIA-E? What else can be predicted if that timing is explained by stable susceptibility, transient activation, transient solute load or observation? Throughout, a “case” means a person with a first documented episode unless specified otherwise. A biological onset can precede its observation. Each experiment below uses published group summaries. None reconstructs individual histories.

[INFERRED BOUND] **Evidence key.** Observed labels denote published trial or human pathology findings. The pathology category also identifies explicitly described human imaging and specimen studies. Bound labels denote deductions conditional on assumptions, including analytic intervals and constraints on interpretation. Simulation labels include fitted models, hypothetical observations and resampling. A label introducing a table or displayed equation applies to it, with any column-specific labels taking precedence.

## 1. Cohorts and comparisons

[OBSERVED HUMAN TRIAL] [Zimmer et al., PMID 40063015](https://pubmed.ncbi.nlm.nih.gov/40063015/) and [Supplement 2](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf) report MRI ARIA-E in 237/984 pooled controlled and 207/1,047 open-label participants. Of the 444 people with MRI ARIA-E, 259 had a first episode recorded by infusion three. The 76-week study horizon had a 57-day analysis extension. The main article's broader endpoint includes three additional controlled cases. See [the full audit](BASELINE.md) for all denominator discrepancies, dates of planned assessments, alternate strata, odds bounds and FDA block analysis.

[IN-SILICO SIMULATION] With observed cell sizes $n_j$ and first cases $d_j$, let $H_j=-\log(1-d_j/n_j)$. Under common proportional exposure, the expectation by cumulative share $x$ is $\sum n_j(1-e^{-H_j x})$. The required share $A$ solves this equation for 259 and equals **0.540745829**, versus **0.157894737** under equal opportunities. The cell risks are retrospective calibrations using outcomes through follow-up. This makes 81.06 a counterfactual expectation, not a prospective prediction from an independently trained model.

[OBSERVED HUMAN TRIAL] The [FDA clinical review, Tables 108–109](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=317) reports MRI ARIA-E after at most three and six infusions in 137 and 207 of 236 cases. ARIA-H figures were 129 and 215 of 303. [FDA Summary Review Table 7](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000SumR.pdf#page=53) separately gives 116, 179 and 201 for ARIA-E in the phase 3 trial. These analyses overlap with the pooled series. [E counts](data/baseline_fda.csv) · [H counts](data/fda_h.csv)

[IN-SILICO SIMULATION] As a check on a common schedule effect, force both FDA endpoints to have identical normalized cumulative hazards $x_t=\log(1-y_t/984)/\log(1-y_{19}/984)$ with homogeneous marginal risks. The [ARIA-H timing curve](results/shared_observation.csv) and final E count predict **97.8** E cases by three and **165.1** by six, below 137 and 207. The fitted shares at three are 38.2% for H and 54.7% for E. This check is entirely within the FDA pool.

[INFERRED BOUND] Common scan dates can create spikes in both series. Identical time profiles are a stronger restriction. Hemorrhagic residues and transient edema may have different persistence, detection and biology. The series overlap within people, so an independent two-sample test would be inappropriate. This check challenges one common profile and leaves differential surveillance open.

### The randomized schedule contrast

[OBSERVED HUMAN TRIAL] [Wang et al., primary report, Figure 1 and Methods](https://pmc.ncbi.nlm.nih.gov/articles/PMC11963282/) and [18-month results, Tables 1–2](https://pmc.ncbi.nlm.nih.gov/articles/PMC12413699/) report 843 randomized and 842 in the four safety denominators. [NCT05738486 results](https://clinicaltrials.gov/study/NCT05738486?tab=results) confirm the 24-week ARIA-E and H percentages. The API snapshot had no posted 52-week ARIA-E values. Registry arm order differs from publication order. The table follows the latter. The endpoint combines MRI or a treatment-emergent adverse-event cluster. PET values are adjusted mean changes in Centiloids (CL).

| [OBSERVED HUMAN TRIAL] Arm | n | ARIA-E at weeks 24 / 52 / 76 | ARIA-H at weeks 24 / 52 / 76 | PET change at weeks 24 / 52 / 76 |
|---|---:|---|---|---|
| Standard | 207 | 49 / 50 / 50 | 52 / 57 / 57 | −59.1 / −71.1 / −72.1 |
| Modified | 212 | 29 / 33 / 33 | 43 / 53 / 54 | −57.0 / −70.6 / −70.9 |
| Skipping | 210 | 39 / 39 / 39 | 48 / 59 / 59 | −59.1 / −68.7 / −69.0 |
| Cmax | 213 | 39 / 40 / 41 | 44 / 60 / 62 | −51.0 / −66.4 / −68.1 |

[OBSERVED HUMAN TRIAL] The reported Bayesian relative reductions for modified versus standard were 40.5%, 34.7% and 34.6%. At week 24 the reported 95% credible interval was 13.5%–61.6%. The published MRI schedule lists weeks 4, 12, 24 and 52. The paper also records additional imaging. [Model inputs](data/tb6.csv) · [planned exposure in relative units](data/schedules.csv)

[INFERRED BOUND] Crude relative reductions calculated from counts are 42.2%, 35.6%, 35.6%. At 24 weeks the difference is −9.99 percentage points, risk ratio 0.578 (95% log interval 0.381–0.877). The exploratory two-sided Fisher comparison gives 0.0117 and the four-arm Pearson test gives 0.0739. These answer different questions. They use no multiplicity correction and do not duplicate the Bayesian estimand. The log ratio standard error is $\sqrt{\sum(1/y_i-1/n_i)}$. [All landmarks](results/schedule_bounds.csv)

[OBSERVED HUMAN TRIAL] Expressing each scheduled pulse in later standard units, the first 12 weeks **before** the week-12 visit sum to 1.5 in all four groups. Before week 16 they all sum to 2.5. [Gueorguieva et al., Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC13845715/) report identical planned cumulative amounts for standard and modified **including** the week-12 visit, but different observed amounts in the exposure subset.

[IN-SILICO SIMULATION] The same [published pharmacokinetic model](https://doi.org/10.1002/alz.72066) estimates a modified-to-standard serum area-under-curve ratio of 0.966 (95% interval 0.940–0.982) over weeks 0–12. Its separate post-treatment PET reaccumulation estimate is 2.4 CL/year. Neither is used as a vessel-wall concentration or rate of capillary amyloid recovery.

[INFERRED BOUND] Similar group means at later PET visits cannot establish equal early soluble flux, comparable vessel-wall clearance or equal individual exposures. A treatment effect on the recorded endpoint could also operate through interruptions or surveillance after symptoms. MRI-only genotype rows in Table 1 sum to 37 cases in the skipping arm versus 39 in the composite. The Cmax MRI genotype rows sum to 41, matching its composite. The standard and modified genotyped denominators are short by two and one. We retain both endpoint definitions as printed. No likelihood combines them. The 76-week H severity rows in Table 2 appear inconsistent with the H totals in some arms. Use H occurrence totals and Table 1 MRI subtype rows.

### A limit for memoryless dose effects

[INFERRED BOUND] Suppose each of $n$ historical pulses adds arbitrary nonnegative nondecreasing hazard $g(u)$ with no state, carryover or interaction. Assume full common exposure, complete observation, no differential censoring and matched population distributions. Each person can have their own $g$. Standard and modified hazards are

$$
S=3g(0.5)+(n-3)g(1),\quad
M=g(0.25)+g(0.5)+g(0.75)+(n-3)g(1).
$$

[INFERRED BOUND] Since $M\ge S-g(0.5)$ and $S\ge n g(0.5)$, $M\ge (1-1/n)S$. Concavity of $1-e^{-x}$ and averaging preserve this lower ratio for risks. At 6, 13 and 19 opportunities the limits are **0.833, 0.923 and 0.947**. Each exceeds the observed point ratio, but each lies inside its unadjusted 95% interval. Thus even a very nonlinear stationary pulse response faces tension at the point estimates. Sampling error, time-dependent exposure or ascertainment could account for it. This argument does not reject the entire model class.

## 2. What the simulators calculate

[IN-SILICO SIMULATION] [kinetics.py](kinetics.py) uses 38 two-week bins from week 0 to 76. $u_t$ is the normalized scheduled amount at a bin start. $P_t=\sum_{k<t}u_k$ denotes prior scheduled amount, not PET. After week 24 all arms use one reference unit at each four-week opportunity before thinning. Relative cumulative hazard, accessible substrate and backlog are dimensionless. They are coarse representations of processes, without a spatial vascular geometry, measured receptor kinetics, hydrostatic pressure or CSF flow.

[IN-SILICO SIMULATION] For a row vector of latent intensities $h$, $q=hO$ distributes detections across bins. The substochastic matrix $O$ puts an onset at bin midpoint, retains a fraction $r_t$ at onset, detects fraction $p$ promptly and sends the remainder to the first available scheduled scan at week $v$. The conditional visibility after lag $l$ weeks is $2^{-l/L}$. For visit availability $w_v$ the scheduled contribution is

$$
r_t(1-p)w_v 2^{-(v-t-1)/L}\prod_{t<k<v}(1-w_k).
$$

[IN-SILICO SIMULATION] A prompt event contributes $r_t p$ in its own bin. The default $p=0.20$ is hypothetical. The week-4 availability is 0.16 pooled and 1 in ALZ 6. Visits at 12, 24 and 52 are included in both. The week-76 visit is included only in the pooled template and varied in sensitivity. $r_t$ equals 1 before week 24, 0.83 until week 52, then 0.53. Optional independent loss multiplies it by $(1-\delta)^{t/76}$. This is an intensity approximation to eligibility, not a subject-level stopping or censoring model. The same template applies across cells and arms. A first detected event is taken from the cumulative detectable hazard, consistent with independently thinned Poisson episodes conditional on susceptibility.

[OBSERVED HUMAN TRIAL] [Zimmer et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/) report a median 58 days from detection to radiographic resolution, and week-4 scans in approximately 16% of treated ALZ 2 participants. The [historical FDA label, section 14](https://www.accessdata.fda.gov/drugsatfda_docs/label/2024/761248s000lbl.pdf#page=12) reports PET eligibility for switching of 17%, 47%, 69% by weeks 24, 52 and 76.

[INFERRED BOUND] These observations motivate $L=58/7$ weeks and the preceding fractions as proxies only. Resolution after detection is different from onset-to-resolution time. Eligibility is different from actual stopping. The model omits the extra weeks 16 and 36 in the earlier trial, protocol exceptions, the analysis tail, measured infusion delays, death and symptom-dependent imaging. The proxy maps three infusions to week 12 and six to week 24. That equivalence can fail individually.

### Four mechanisms and two adversarial variants

[IN-SILICO SIMULATION] Normalize cumulative detectable intensity by the final pooled standard intensity. Write $x=\sum q_{\le t}/\sum q_{\rm pool}$. With no hidden heterogeneity the cumulative cell risk is $1-\exp(-H_jx)$. In each mechanism the same 13 cell means fix final pooled risk. In the table, $x_{12}$ denotes the week-12 fraction and $q$ in the power terms is a scalar exponent. This absorbs any constant gain term including Fc potency, permeability or fluid sensitivity. A normalized time profile cannot independently estimate those gains.

| [IN-SILICO SIMULATION] Hypothesis | Latent drive and observation | Pooled timing calibration |
|---|---|---|
| M1 • fixed hidden frailty | $h_t=u_t$. Conditional rate $Z_j$ is gamma with shape $H_j/\log(1+D)$ and scale $D$. Marginal survival is $(1+Dx)^{-H_j/\log(1+D)}$. | Solve $\log(1+Dx_{12})/\log(1+D)=A$ for $D$. |
| M2 • acute immune response | $I_t=m I_{t-1}+(1-m)e^{-\lambda P_t}u_t^q$, $h_t=I_t$. The exponential represents shrinking accessible epitope. | Solve $x_{12}=A$ for $\lambda$. Default power 1.5 and retention 0.25. |
| M3 • delayed drainage load | $J_t=e^{-\lambda P_t}(1-e^{-\lambda u_t})$, $B_t=mB_{t-1}+J_t$, $h_t=B_t^q$. Release depletes a unit pool and load drains between bins. | Solve $x_{12}=A$ for $\lambda$. Default power 2 and retention 0.50. |
| M4 • exposure and observation | $h_t=u_t$ with the common observation operator. | No early fit. Only final cell risks fixed. |
| M4x • forced late loss | Multiply detected M4 intensity in bins after week 12 by $x_{12}(1-A)/[A(1-x_{12})]$ before renormalizing. | Forces 259. No observed source for this extra loss. |

[IN-SILICO SIMULATION] Initial states are zero. M2 represents an Fcγ/complement-dependent activation hypothesis with unknown gain. It neither measures C1q nor separates complement activation from other acute responses. M3 represents a serial capacity burden through retained load and a nonlinear response. The sum of releases is exactly $1-e^{-\lambda\sum u_t}$. It cannot distinguish intramural periarterial drainage from CSF exchange or vascular from parenchymal sources. M1 can represent unobserved cerebral amyloid angiopathy (CAA) or any persistent risk. MRI-negative capillary CAA is one interpretation.

[IN-SILICO SIMULATION] The [hybrid](challenges.py) also permits gamma frailty with a filtered source $u_t^q\exp[-\lambda(w t/4+(1-w)P_t)]$. Here $t$ is in weeks. Search $D\in\{0,1,4,16,32,D_{M1}\}$, $w\in\{0,0.5,1\}$, power in 0.5, 1, 1.5, 2, 3 and retention in 0, 0.4, 0.7, 0.85. Of 360 choices, 345 permit nonnegative decay matching 259 in the specified bracket. A common filtered source could represent inflammatory activation or mobilized material. Its response is algebraically identical under either name.

[INFERRED BOUND] More generally, if stripped epitopes and liberated solute both generate the same $J_t$, and both states have the same retention and hazard map, their trajectories agree by induction for **every** schedule. Arbitrarily many randomized schedules cannot break that equivalence using ARIA-E alone. Distinguishing the two restricted equations above tests their structural assumptions. See [the four-way constructive counterexample and measurement proof](PANEL.md).

## 3. Fitting and failed predictions

[IN-SILICO SIMULATION] Fit on pooled data first. Use scalar root finding for each calibrated model, with $\lambda$ between $10^{-6}$ and 40 or $\log D$ between −25 and 40. For ALZ 6, transport the pooled conditional MRI distribution given APOE into each arm’s observed genotype counts. Fill missing genotypes with the overall pooled distribution. The MRI distribution, exposure process and population risks may differ in ALZ 6. Only the arm genotype composition enters the predictions, never its stratum-specific event count. [Raw transported results](results/model_predictions.csv) · [genotype diagnostics](results/model_genotypes.csv) · [pooled paths](results/model_timing.csv)

[IN-SILICO SIMULATION] With fixed illustrative powers and retentions, before tuning to ALZ 6, the M1 scale is 60.68, M2 decay 0.663, M3 decay 0.426 and M4x late multiplier 0.1344. The table shows first cases by three and six in the pooled template and predicted 24-week cumulative percentages in the separate schedule trial. The six-infusion pooled numbers have no matched observed total in this comparison. [Default fits](results/model_primary.csv)

| Class | Model | By 3 | By 6 | Standard | Modified | Skipping | Cmax |
|---|---|---:|---:|---:|---:|---:|---:|
| [OBSERVED HUMAN TRIAL] | Data | 259 | — | 23.67 | 13.68 | 18.57 | 18.31 |
| [IN-SILICO SIMULATION] | M1 | 259 | 361.0 | 17.25 | 17.16 | 17.44 | 17.28 |
| [IN-SILICO SIMULATION] | M2 | 259 | 431.9 | 22.08 | 22.27 | 26.95 | 16.71 |
| [IN-SILICO SIMULATION] | M3 | 259 | 435.6 | 21.90 | 22.77 | 25.68 | 20.75 |
| [IN-SILICO SIMULATION] | M4 | 70.4 | 197.9 | 9.68 | 9.62 | 9.97 | 9.91 |
| [IN-SILICO SIMULATION] | M4x | 259 | 319.1 | 16.39 | 16.31 | 17.36 | 17.10 |

[IN-SILICO SIMULATION] Vary powers over 0.5, 0.75, 1, 1.25, 1.5, 2, 2.5, 3 and retention over 0, 0.15, 0.25, 0.40, 0.50, 0.65, 0.80, 0.90. All 64 M2 settings and 62/64 M3 settings had a root in the chosen bracket. This checks endpoint signs, not global uniqueness. For each of four folds, withhold one arm’s entire outcome trajectory. For each feasible setting fit a common hazard multiplier $s$ between 0.05 and 5 on the other three arms by bounded minimization. Replace $H_j$ with $sH_j$ in transferred risks, equivalent to scaling gamma shape for M1. Select the lowest training deviance and predict the held arm once. Choices are exploratory, without preregistration. [Grid](results/model_grid.csv) · [feasibility](results/model_feasible.csv) · [arm folds](results/model_loo.csv) · [hybrid grid](results/hybrid_grid.csv) · [hybrid folds](results/hybrid_loo.csv)

[IN-SILICO SIMULATION] The likelihood partitions cumulative counts into mutually exclusive first-event intervals through 24 weeks, 24–52, 52–76 and no recorded event. Their observed counts are $(49,1,0,157)$, $(29,4,0,179)$, $(39,0,0,171)$ and $(39,1,1,172)$. Anyone without a recorded event stays in the last category, including those lost before study end. For arm $r$, interval $i$, frequencies $k_{ri}$ and model probabilities $p_{ri}$, sum $2 k_{ri}\log[k_{ri}/(n_r p_{ri})]$ over positive cells with numerical floor $10^{-15}$ on $p$. This avoids treating three cumulative counts as independent. Also report the root mean squared error over 12 cumulative risks with equal weighting. These metrics weight rare later events differently.

| [IN-SILICO SIMULATION] Model | Held-arm deviance | Held-arm error, percentage points | Range of unscaled modified minus standard risk at week 24, points |
|---|---:|---:|---:|
| M1 | 41.26 | **4.37** | −0.09 |
| M2 | 30.54 | 4.78 | −9.81 to +2.00 |
| M3 | **30.14** | 4.45 | −1.03 to +3.07 |
| M4 | 177.81 | 6.23 | −0.05 |
| M4x | 59.49 | 4.62 | −0.08 |
| Hybrid | 45.75 | 6.11 | −8.83 to +2.00 |

[IN-SILICO SIMULATION] M3 wins on held-arm deviance by only 0.40 over M2. M1 has the smallest cumulative error. The best unscaled four-arm M3 setting predicts a difference of −0.81 points. M2 with power 3 and retention 0.9 reaches −9.81 points yet predicts 27.94% skipping and 3.61% Cmax. The best unscaled M2 setting by global deviance gives only −0.58 points. The larger hybrid improves the best in-sample deviance to 19.34 and worsens held-arm deviance versus M2 and M3. [Comparison](results/model_summary.csv) · [Figure 2](figures/02_held_arms.pdf) · [Figure 4](figures/04_stress.pdf)

[IN-SILICO SIMULATION] A paired sensitivity analysis resamples the four disjoint bins within each arm from its empirical multinomial distribution 10,000 times, seed 178. Use the same draws for each fixed default prediction, without refitting. The 2.5–97.5 percentiles for deviance difference versus M3 are −39.83 to +31.00 for M1, −14.20 to +4.93 for M2 and +75.52 to +192.32 for M4. This is uncertainty for the defaults only. Empirical zero cells remain zero. These spans neither quantify uncertainty for fitted model selection nor assign probabilities to mechanisms. [Paired draws summarized](results/paired_resampling.csv)

[INFERRED BOUND] **Interpretation.** The scarcity of new recorded episodes after week 24 is informative but also depends on the late scan schedule. A model can score well by suppressing the late tail yet miss the randomized group contrast. No model wins all of timing, absolute risk, schedule difference and recurrence. Cross-study comparisons are stress tests with overlapping inputs, not a single joint likelihood. Multiple scoring rules, flexible assumptions, a few arms, heterogeneous follow-up and missing marker data preclude posterior weights for four biological causes.

### How much can observation change the answer?

[IN-SILICO SIMULATION] Equal challenges yield 81.06. Holding final cell risks fixed, scheduled mass alone gives 44.62. PET stopping alone added to mass gives 57.60, scan visibility alone yields 55.66, and both give 70.42. Both with equal challenges give 121.52. Their changes cannot be added to baseline effects because they change the reference exposure. [Scenarios](results/surveillance.csv)

[IN-SILICO SIMULATION] The [960-scenario grid](results/surveillance_grid.csv) varies week-4 coverage (0, 0.16, 0.50, 1), visibility half-life in weeks (2, 4, 58/7, 12, 24), prompt detection (0, 0.20, 0.50, 1), additional loss by week 76 (0, 0.15, 0.35), switching proxy (off/on) and two exposure assumptions. The 480 scheduled-mass scenarios give 44.62–152.51 early cases, the 480 equal-opportunity scenarios 81.06–226.96. Extreme maxima require full early coverage, two-week visibility, zero prompt detection, switching and maximal extra loss. The [observation sensitivity table](results/observation_sensitivity.csv) refits the timing models under eight alternatives, including complete observation and week-76 MRI in ALZ 6.

[INFERRED BOUND] These ranges describe a grid, without constraining actual missing observations. M4x can force a match by multiplying the remaining detected intensity by 0.134 after week 12. This is **additional** suppression relative to the proxy model. It does not imply 86.6% of actual late lesions were missed. The distinct constant-rate observation counterexample in [PANEL.md](PANEL.md) uses neither dose weighting nor MRI strata.

## 4. Hemorrhage, siderosis and triangulation

[OBSERVED HUMAN TRIAL] [Zimmer Supplement 2, eTable 3](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf) reports concurrent ARIA-E and ARIA-H on the same scan for 161/984 controlled active, 126/1,047 open-label and 6/999 placebo participants. That is 287/444 or 64.6% of treated MRI ARIA-E cases. Isolated ARIA-H was recorded in 123/984, 127/1,047 and 117/999 respectively. These categories use different time rules.

[OBSERVED HUMAN TRIAL] [ALZ 6 Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC12413699/) gives 34, 24, 27 and 31 MRI-concurrent cases in publication arm order. Cortical superficial siderosis counts were 31, 19, 20 and 27. Microhemorrhage counts were 45, 49, 52 and 54. The reported modified-versus-standard posterior relative reductions were 38.8% for siderosis and −6.8% for microhemorrhage.

[INFERRED BOUND] For composite E, H and union U, the number with both at any time is $E+H-U$, or 36, 26, 30 and 32. If incident MRI siderosis $S$ is a subset of H, then $\max(0,S-(U-E))\le |E\cap S|\le\min(E,S,E+H-U)$. This gives 10–31, 0–19, 0–20 and 0–27 people, respectively. Neither same-scan siderosis nor its precedence is recoverable from these totals. Baseline siderosis was a separate pre-exposure marker. [Overlap arithmetic](results/cooccurrence.csv)

[INFERRED BOUND] Co-occurrence motivates a shared local vulnerability hypothesis. A scan triggered by edema can also discover hemorrhagic findings. Histology, spatial registration and time ordering would be needed to distinguish vessel injury from correlated detection. The [cross-antibody analysis](ANTIBODIES.md) includes direct gantenerumab siderosis overlap, antibody sources and transfer tests. The [recurrence analysis](RECURRENCE.md) derives two distinct selection bounds. The [measurement study](PANEL.md) specifies how to falsify each restricted mechanism, including the calibration requirements.

## 5. Reproduction and source traceability

[IN-SILICO SIMULATION] Run `./run.sh` here. All fits and tests use local CSV inputs and execute offline. It runs baseline, kinetics, challenges, repeat_bound, cross, panel and figures, then pytest. Seeds, ranges, tolerances and transformations are in the corresponding modules. Figures are vector PDF and 240 dpi PNG, with smaller review copies under ignored `tmp/`. Files in `results/` are regenerable except the historical source-check log. In mixed tables, `observed_label` or `counts_class` refers to recorded source fields and `label` or `classification` to calculated fields. A specified interval class overrides the row class.

[OBSERVED HUMAN TRIAL] [Optional extraction check](verify_sources.py) was run against the public article, registry, FDA and supplement. [Verification log and file digests](results/source_checks.txt) records the source snapshot. It compares total counts, PET, genotype and concurrent MRI rows in the article, registry arm names, denominators and 24-week E/H rates, FDA phase 3 infusion counts and supplement recurrence margins. Remaining published contrasts are transcribed with table references in this report and linked appendices.

[INFERRED BOUND] To repeat the optional check, save [Europe PMC full-text XML](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC12413699/fullTextXML) as `tmp/12413699.xml`, [ClinicalTrials.gov API v2](https://clinicaltrials.gov/api/v2/studies/NCT05738486) as `tmp/TB6.json`, [FDA Summary Review](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000SumR.pdf) as `tmp/FDA.pdf` and [Supplement 2](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf) as `tmp/don-sup.pdf`. Run `pdftotext -layout tmp/FDA.pdf tmp/FDA.txt`, `pdftotext -layout tmp/don-sup.pdf tmp/don.txt` and `python verify_sources.py`. Public files and XML formatting can change. Publisher source copies are excluded from the deliverables.

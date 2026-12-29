# How far can these records identify a cause?

[INFERRED BOUND] The target is **initiation of leakage leading to ARIA-E**. Participation in an established lesion, temporal precedence, prediction and a causal contribution under an intervention are different targets. This is a targeted secondary analysis of public summaries, figures and deposited counts. Hypotheses, curve times and sensitivity settings were selected after publication. No individual trial records or tissue were obtained.

## 1. An exact limit on inferring the order of events

[INFERRED BOUND] Suppose a common stimulus u drives a vascular process with two causal, stable, linear responses. For concreteness let Lρ have output xₜ = ρxₜ₋₁ + (1−ρ)uₜ, starting at zero. Label one response immune (I) and the other drainage (D). Let the readout O include an arbitrary common transformation from the final state to leak, risk, clinical detection and MRI.

    M2 first      y = O( L_D L_I u )
    M3 first      y = O( L_I L_D u )
    L_D L_I = (1−D)(1−I) / [(1−D z⁻¹)(1−I z⁻¹)] = L_I L_D

[INFERRED BOUND] Scalar convolution commutes. The intermediate signals differ unless the filters act identically on u. The final state is identical for **every** u, including interrupted exposure and re-exposure. This survives common subject-specific gains, individual filter rates, censoring and observation applied to the same downstream state. In this example even a randomized schedule and a perfectly observed endpoint cannot identify which came first. It is an existence proof. Feedback, nonzero initial conditions with known compartment assignment, selective interventions, multiple outputs or nonlinearities between the stages can break this equivalence. The original fitted M2 and M3 need not be identical.

[IN-SILICO SIMULATION] [Order reversal](results/order_reversal.csv) applies ρ = 0.15 and 0.80 on the original two-week grid to all four ALZ 6 schedules. The code checks for substantially different intermediates and endpoint errors below 10⁻¹⁴. These rates are demonstrations. They have no estimated human half-life.

[INFERRED BOUND] A second ambiguity affects **parallel** pathways. For any total nonnegative excess hazard h, the pair (fh, (1−f)h) has the same sum for every f in [0,1]. Observing two biomarkers b = A·(I,D)ᵀ with unknown mixing does not generally fix this. For invertible T, replacing the states by T·(I,D)ᵀ and the loadings by AT⁻¹ preserves b. A matching transformation of outcome coefficients preserves the risk. Small transformations preserve strict positivity in the interior. Two genuinely calibrated, linearly independent measurements can remove the rotation. Downstream injury markers alone need not.

[INFERRED BOUND] A serial cascade can have **two necessary stages**. Removing either in that model could avert the same episode. Percentage allocations that add to 100 require an additional convention or mutually exclusive causes. The next calculations deliberately impose restrictive conventions to show their cost.

## 2. A randomized comparison across antibodies

[OBSERVED HUMAN TRIAL] [ALZ 4 registry, mean absolute changes](https://clinicaltrials.gov/study/NCT05108922?tab=results) supplies adjusted PET reductions X in Centiloids (CL) and SEs. [Salloway et al., Figure 5, p. 10](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089073.1/PMC12089073.1.pdf#page=10) supplies a Kaplan–Meier curve for first **MRI** edema. [Arm counts](data/natural_alz4.csv) and [PET contrasts](data/natural_alz4_contrasts.csv) distinguish the denominators. D and A here mean donanemab and aducanumab. The trial was open label with blinded central imaging. [Endpoint audit](EXPERIMENTS.md)

[INFERRED BOUND] We read day 168 as an approximate week-24 comparison. The graph is 2100 × 1051 pixels with origin at the upper left. Use x ≈ 208.5 + 3.161t days and p = (739.5−y)/697 with ±0.005 absolute reading tolerance. See [coordinates and subsequent risk sets](data/curve_readings.csv). Red and gray line pixels are checked in the PDF. Days 154 and 196 hold the same week-24 PET fixed while moving the MRI cutoff to probe scan timing. They are **mismatched-window sensitivity checks**. None supplies the exact count at a nominal visit.

[INFERRED BOUND] For a universal linear model Hᵢ = kXᵢ of the marginal cumulative hazard Hᵢ = −log(1−pᵢ), define

    R = X_D / X_A
    g = (H_D / H_A) / R
    predicted p_D if g = 1  =  1 − (1 − p_A)^R

[INFERRED BOUND] The [central estimates](results/pet_gain.csv) are R = 3.784, H_D/H_A = 0.931, g = 0.246 and predicted p_D = 0.617 versus the curve estimate 0.210. This compares **marginal arm quantities**. It assumes that an adjusted mean plaque decrement can substitute for aggregate local exposure, no other hazard, common response per CL, comparable detection and no relevant differences in missingness. Nonlinear risk, a heterogeneous susceptible fraction, antibody binding and different timing or routing of released material can all violate this model. A common response per individual CL need not aggregate this way.

[INFERRED BOUND] A sharp **conditional component bound** follows with fewer assumptions. Allow Hᵢ = Bᵢ + kᵢXᵢ with Bᵢ ≥ 0 arbitrary and k_D ≥ c k_A ≥ 0 for c > 0. Since c k_A X_D ≤ H_D, the proportion k_A X_A/H_A in the **aducanumab** arm is at most min(1,g/c). Equality is feasible by choosing the largest allowed k_A and k_D = c k_A and assigning the residuals to B. The point ceilings are 24.6% at c = 1 and 49.2% at c = 0.5. At c ≤ 0.246 the ceiling is uninformative. [Ceilings](results/component_cap.csv) do not apply to the donanemab arm or to total local drainage biology.

[IN-SILICO SIMULATION] [Sensitivity table](results/pet_power.csv) replaces X with Xᵅ for α from 0 to 2 and subtracts a common hazard −log(1−p₀) for background risk p₀ from 0 to 10%. Saturation, low effective α, or an antibody-specific coefficient can substantially weaken this test.

### What uncertainty can we recover?

[INFERRED BOUND] In a standard unweighted Kaplan–Meier curve without delayed entry, let rⱼ and dⱼ be those at risk and first events at a jump. Let r* be a known lower bound on the risk set after all included jumps, taken from a later table entry. Then r* ≤ (rⱼ−dⱼ) ∏_{k>j} (1−dₖ/rₖ), where the product runs over subsequent jumps. Multiply each Greenwood term dⱼ/[rⱼ(rⱼ−dⱼ)] by r* and sum. The resulting upper bounds telescope to 1−S = p. Thus the usual plug-in variance of log S is bounded by p/r*. The delta method gives a log H variance ceiling p/(r*H²). Sum the two arm ceilings assuming independent arms.

[INFERRED BOUND] For the log PET ratio, use covariance (SE_D² + SE_A² − SE_diff²)/2 from the same ANCOVA. The delta SE is 0.223. The ceiling for log cumulative hazard ratio SE is 0.385. By Cauchy–Schwarz their sum bounds the combined linearized SE across unknown PET–MRI covariance. A nominal 1.96-SE sensitivity band for g is 0.075–0.811 at day 168. Moving both curves by 0.5 percentage point in the direction favoring g raises the upper limit to 0.854. At day 154 the central upper limit is 3.22, and at day 196 it is 0.79. These are exploratory plug-in bands. The Greenwood inequality does not guarantee finite-sample confidence coverage or handle informative censoring, endpoint mismatch, or uncertain scan windows.

## 3. Within one antibody, four randomized schedules

[OBSERVED HUMAN TRIAL] [Wang et al., supplement](https://pmc-oa-opendata.s3.amazonaws.com/PMC11963282.1/ALZ-21-e70062-s002.pdf) gives 24-week infusion-related reactions (IRR) and adverse-event counts in Table S9, adjusted PET decrements in S12 and MRI counts via the no-event bars in Fig. S2A. We use the contemporaneous ANCOVA means. See [primary inputs](data/alz6_primary.csv) and [MRI and composite outcomes](data/landmarks.csv). The skipping arm has 37 MRI cases, 38 coded edema/effusion adverse events and 39 in the broader composite. The three endpoints are analyzed separately. The [extended trial](https://pmc.ncbi.nlm.nih.gov/articles/PMC12413699/) supplies later composite counts in the parent analysis.

[OBSERVED HUMAN TRIAL] Table S11 reports mean observed 0–12 week drug exposure of 58,700 and 49,300 μg·h/mL for standard and modified. A [later model, Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC13845715/) gives modeled geometric means 64,300 and 62,100. [INFERRED BOUND] These are different summaries. Similar steady-state drug levels and 24-week PET do not fix first-month soluble load, local antibody concentration or immune activation.

[INFERRED BOUND] **First attempt.** Center each column of the four-arm matrix Z = [reaction frequency, CL removed] and center the risk vector. The normalized columns have singular values 1.354 and 0.408. Rank two permits fitting slopes. For MRI, unconstrained least squares gives −0.058 per unit reaction risk and +0.00235 per CL. Constraining slopes to be nonnegative sets the reaction slope to zero. This projection predicts only 0.73 percentage point of the observed 9.99-point standard minus modified contrast. The corresponding fits to the coded and composite outcomes give 0.81 and 0.88 points. [Fits](results/proxy_projection.csv) are unweighted diagnostics with a free intercept, four arm means and noisy covariates. The negative slope has no protective interpretation. Sampling variability alone could affect the fit. Neither slope is a biological effect.

[INFERRED BOUND] **Second attempt.** Allow unknown reaction sensitivity and a varying risk per CL. On the *risk* scale, let eᵢ be 24-week first-event probability, rᵢ reaction probability and xᵢ PET decrement. Partition eᵢ into exclusive immune-attributed risk Iᵢ and a component kᵢxᵢ. Assume at least a fraction s of immune cases have an IRR within the window, and c k₀ ≤ kᵢ ≤ k₀/c for all other arms relative to standard arm 0. Assume 0 < c,s ≤ 1 and allow arbitrary reactions among others. This is a stronger biological partition than the data justify.

    aᵢ = max(0, eᵢ − rᵢ/s) / xᵢ        bᵢ = eᵢ / xᵢ
    L = max(a₀, c maxᵢ≠₀ aᵢ)           U = min(b₀, minᵢ≠₀ bᵢ / c)
    f = I₀/e₀ ∈ [1 − U/b₀, 1 − L/b₀]   if L ≤ U

[INFERRED BOUND] Every k₀ in [L,U] is feasible. For each other arm choose kᵢ = max(aᵢ,c k₀) and allocate reactions so at least sIᵢ coincide. This proves sharpness given these marginal restrictions. [Point sets](results/proxy_sets.csv) range from 39.6–57.1% for c = s = 1 through 24.6–71.4% for c = s = 0.8 to 0–100% for c = 0.6, s = 0.5. If all local immune events could be silent, the reaction upper bound vanishes entirely. The s = 1 assumption is especially stringent in light of the [independent FDA counts](FDA.md).

[INFERRED BOUND] For a deliberately conservative sampling check retain only standard and modified, fix PET means and set c = s = 1. The lower limit is at least max(0,1−e₁x₀/(e₀x₁)) and the upper is at most min(1,r₀/e₀). Use simultaneous one-sided Clopper–Pearson limits at 0.05/3 for e₀ down, e₁ up and r₀ up. A union bound requires no independence between endpoints. The [outer envelope](results/proxy_uncertainty.csv) is [0,1]. This does not imply every fraction fits equally well. More efficient procedures could narrow that envelope under the strict assumptions. It is already vacuous before adding PET uncertainty.

[INFERRED BOUND] For direct FDA overlap and between-endpoint contrasts see [regulatory analysis](FDA.md), [reaction sensitivity](results/reaction_cap.csv) and [maximum-variance calculation](results/systemic_contrast.csv). The 116-case FDA subset and 259 pooled early events have different denominators. No totals are combined.

## 4. A new test using earlier points on the randomized curves

[OBSERVED HUMAN TRIAL] [ALZ 6 Fig. S2A–C, pp. 18–19](https://pmc-oa-opendata.s3.amazonaws.com/PMC11963282.1/ALZ-21-e70062-s002.pdf#page=18) shows MRI-only first detections. Subtraction of the 24-week no-event counts 158, 183, 173 and 174 from 207, 212, 210 and 213 gives 49, 29, 37 and 39 events. At 52 weeks the corresponding counts are 50, 33, 37 and 40. Fig. S2C labels the ordinate both as cumulative hazard and percent with ARIA-E. Its caption describes Kaplan–Meier estimates.

[INFERRED BOUND] We chose days 40 and 120 to sample plateaus between scheduled scans, using the embedded 1739 × 962 pixel raster with x ≈ 271 + 2.715t and p = (688.5−y)/1494. Take 1−S as primary, ±0.002 reading tolerance. For sensitivity use the envelope covering both that scale and −log S with ±0.004 tolerance, converting hazard h to 1−exp(−h). A different nonstandard plotting definition could invalidate both. The reading tolerances are analyst choices.

[INFERRED BOUND] With n initially at risk, d cumulative first events and r a lower bound for participants still at risk, a product-limit risk p satisfies d/n ≤ p ≤ d/(r+d). The extremes put censoring after or before all events. Thus ceil[r p_low/(1−p_low)] ≤ d ≤ floor[n p_high]. We take r from day 50 or day 125. No delayed entry or re-entry is assumed. The argument also covers an ordinary crude fraction with a denominator between r+d and n. These are outer sets. Some completions may be excluded by exact joint censoring times. They do not reconstruct individuals.

| [INFERRED BOUND] Arm | Through day 40 | Through day 120 | After day 120 to week 24 |
|---|---:|---:|---:|
| Standard | 9 | 25–26 | 23–24 |
| Modified | 3 | 20–21 | 8–9 |
| Skipping | 6 | 19 | 18 |
| Cmax | 7 | 26–28 | 11–13 |

[INFERRED BOUND] We require the early events to be nested in the 24-week MRI totals. [All bounds](results/event_bounds.csv) include a wider scenario in which the standard arm has 8–9 cases through day 40. Day 120 is 17.14 weeks, before the next nominal routine visit. These landmarks describe detection time. They cannot date the vascular event.

### Prediction protocol

[IN-SILICO SIMULATION] [timing.py](timing.py) imports the [parent model](../kinetics.py), [baseline strata](../data/baseline_cells.csv), [schedules](../data/schedules.csv) and [composite endpoints](../data/tb6.csv). As in the [original methods](../METHODS.md), each two-week record has normalized exposure u, cumulative prior exposure P, rate a, power q and carryover m. Write Fₘ(v)ₜ = vₜ + m Fₘ(v)ₜ₋₁. Proportional factors cancel in the baseline calibration.

    M2              stimulus = Fₘ( exp(−aP) uᵠ )
    release         J = exp(−aP) [1−exp(−au)]
    M3              stimulus = Fₘ(J)ᵠ
    alternative     stimulus = Fₘ(Jᵠ)

[INFERRED BOUND] In the alternative, activation is nonlinear at release, followed by persistence. In M3, retained material precedes the nonlinear response. For m = 0 or q = 1 these are exactly equal for all input schedules. The names alone imply no unique molecular identity. This equivalence differs from the two-stage cascade in section 1.

[IN-SILICO SIMULATION] For each q in {0.5, 0.75, 1, 1.25, 1.5, 2, 2.5, 3} and m in {0, 0.15, 0.25, 0.4, 0.5, 0.65, 0.8, 0.9}, solve a on [10⁻⁶,40] to match the pooled 259 of 444 first events through three infusions on the baseline cell risk scale. Unreachable combinations are skipped. Within each fold optimize one overall scale on [0.05,5] and select q,m by multinomial deviance in disjoint 24/52/76-week composite windows and event-free remainder in the other three arms. Use baseline genotype weights for the held-out arm. No day-40 or day-120 outcome is fitted. The model family had already been explored against the parent data. The early timing analysis is exploratory internal validation.

[IN-SILICO SIMULATION] Convert held-out cumulative risks to conditional window probabilities by differencing at the two cutoffs and week 24, then normalizing. Conditioning on the observed MRI case total in each arm removes any credit for predicting that total. The composite-trained process is assumed to describe MRI timing. This is most vulnerable in the skipping arm. Folds share training data. Scores cannot be counted as independent trials.

[IN-SILICO SIMULATION] Reference assumptions include a 58-day visibility half-life, 20% prompt detection, a week-4 scan in 16% of pooled and 100% of ALZ 6 participants, visits at 12, 24 and 52 weeks and a final routine scan only in the pooled model. PET switching multiplies future exposure opportunity by 0.83 from week 24 and 0.53 from week 52. The calendar mapping includes midpoint weeks through 5 and 17, including prompt cases. A second mapping truncates at scheduled weeks 4 and 12. Seven separate perturbations set visibility to 4 or 16 weeks, prompt detection to 5% or 50%, disable the switch, add a final ALZ 6 scan, or allow 35% additional loss by week 76. These assumptions describe detection and opportunity. Molecular rates remain unknown.

[INFERRED BOUND] For window counts nᵢⱼ and predictions p₂ and p₃, D₂−D₃ = 2Σ nᵢⱼ log(p₃ᵢⱼ/p₂ᵢⱼ). Positive values favor M3. Because this is linear in counts, summing the separate arm extrema over all nested completions gives sharp paired extremes over the chosen outer sets. No comparison selects favorable counts independently for each model.

[IN-SILICO SIMULATION] The [central scores](results/timing_scores.csv) use mean counts over those completions, which can be fractional. The [predictions](results/early_predictions.csv) give reference deviance 19.319 vs 17.570. The difference is +1.749, +1.61 to +1.89 over central readings and +0.45 to +3.39 over the wider set. The visit mapping gives +0.71 and its wider set spans −0.65 to +2.46. Across all settings and both mappings the midpoint difference spans −1.66 to +10.67. Thirteen of sixteen favor M3. The settings are correlated choices with no assigned probability.

[IN-SILICO SIMULATION] The [resampling check](results/timing_resampling.csv) draws 20,000 independent within-arm multinomials with fixed observed MRI totals and probabilities equal to the central fractions (seed 178). For the reference difference the middle 95% of draws spans −2.47 to +5.57. It is a scale check, conditional on fixed predictions. It omits refitting uncertainty, censoring and model selection and supplies no null p value or posterior odds. Two endpoint completions are included as sensitivity checks.

[IN-SILICO SIMULATION] On the original 24/52/76 outcomes the [sum of held-out deviances](results/folds.csv) is 30.54 for M2, 30.14 for M3 and 29.42 for the alternative release-pulse model. The latter loses to M3 by 2.04 on the new calendar windows. The lead depends on the input function and which data are tested. The largest common discrepancy is in the standard arm. Both predict about 17 of 49 through day 40 and about 13 after day 120, versus roughly 9 and 23–24. The early-time model remains miscalibrated there.

## 5. Data and verification scope

[OBSERVED HUMAN PATHOLOGY] See [immune biomarker reanalysis](BIOMARKERS.md) for all denominator definitions, [raw paired counts](data/cd8.csv) and [paired statistics](results/cd8_paired.csv).

[INFERRED BOUND] The optional [source checker](verify.py) downloads the three public files into memory, records [SHA-256 hashes and checks](results/sources_checked.csv), validates day-to-pixel alignment and curve colors, and checks workbook counts against the six rows. It does not automate the choice of axes, visit meanings, later risk sets or pairing labels. FDA tables and remaining study summaries were transcribed and cross-checked from the linked documents. Tests check arithmetic, internal consistency and the model identities. They cannot validate the assumed biological mapping.

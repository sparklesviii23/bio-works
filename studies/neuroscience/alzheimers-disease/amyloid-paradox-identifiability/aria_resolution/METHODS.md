# Nonlinear initiation and anatomical transport

[INFERRED PHYSICAL BOUND] **Question.** Could immune engagement at an amyloid-bearing vessel initiate leakage before solute retention, or could retention initiate a secondary immune response? A mechanism is distinguishable at fixed parameters if its predicted output differs for some admissible input. Identifying which mechanism operated in people requires more. The best competing parameterizations must also differ on observed outcomes by more than plausible uncertainty, with defensible links from measurements to states.

[INFERRED PHYSICAL BOUND] This is a retrospective, exploratory comparison. New quantities were selected after the human results were public. MRI records detection. Biological initiation, barrier permeability, local antibody occupancy, solute efflux and vascular remodeling were not directly observed together. Cross-product and time-series analyses use different summaries and likelihoods. No combined score counts overlapping participants twice. All uses of immune and drainage labels below refer to hypotheses.

## 1. Break the symmetry explicitly

[INFERRED PHYSICAL BOUND] Let Fᵣ be a two-week response with x₋₁ = 0 and xₜ = r xₜ₋₁ + (1−r)uₜ for 0 ≤ r < 1. Linear scalar filters Fᵣ and Fₛ commute by convolution. A common threshold or MRI operator *after* the cascade preserves that equality. A spatial split alone also does not guarantee separation. Linear matrices A and B separate the order only if the measured projection of (AB−BA)u is nonzero for an observed input.

[IN-SILICO SIMULATION] Define two normalized transformations of a nonnegative dimensionless local challenge.

    Hₖ(x) = (1 + k²)x² / (k² + x²)       Hill activation with exponent 2
    Gₗ(x) = (1 + l)x² / (l + x)           excess after a saturating exit process
    Nᵢ    = Fᵣ ∘ Hₖ                         immune stage
    Nᴅ    = Fₛ ∘ Gₗ                         drainage stage
    M2    = Nᴅ ∘ Nᵢ                         immune first
    M3    = Nᵢ ∘ Nᴅ                         drainage first

[INFERRED PHYSICAL BOUND] For k,l > 0 both maps are increasing for x > 0 and normalized to 1 at x = 1. Before normalization the drainage residual is x−lx/(l+x). At r=s=0, k=l=1 and x=2, **G(H(2)) = 128/65**, whereas **H(G(2)) = 128/73**. This is a strict counterexample to commutation.

[INFERRED PHYSICAL BOUND] More generally write h = (1+k²)/k², g = (1+l)/l and inject one small impulse ε from rest. The first M2 output minus M3 output is

    (1−r)(1−s) h g [(1−r)h − (1−s)g] ε⁴ + O(ε⁵).

[INFERRED PHYSICAL BOUND] A nonzero bracket suffices for separation on weak impulses. Even if it vanishes, H has no cubic term while Gₗ(x) = g x² − (g/l)x³ + O(x⁴). Consequently the fifth-order term in the difference is +2(1−r)(1−s)² h g²/l, strictly positive for finite positive k,l. Thus these particular stages cannot commute as operators. Equality on individual inputs remains possible. An irreversible threshold strictly between the two distinct peak values on a single-step observation would distinguish them. A threshold above both would conceal the distinction.

[INFERRED PHYSICAL BOUND] Exact separation also disappears with sufficiently flexible latent input. On the common range, strictly increasing static response functions f₂ and f₃ satisfy f₃(f₃⁻¹(f₂(x))) = f₂(x). An unmeasured product-specific transport transformation can therefore mimic either order. The experiments below constrain this freedom and then relax it.

## 2. Two anatomical sources over time

[IN-SILICO SIMULATION] The wall pool A represents accessible arterial and leptomeningeal vascular amyloid. The tissue pool P represents capillary-delivered antibody acting on parenchymal plaque. These are separate effective antigen stocks. They do not imply absence of capillary CAA, exclusive TfR1 expression, or identical basement-membrane and interstitial clearance routes. Each stock starts at one, with no replenishment over the modeled observation window.

    Sⱼ(t+1) = Sⱼ(t) exp(−kⱼuₜ)          j ∈ {A,P}
    Jⱼ(t)   = Sⱼ(t) − Sⱼ(t+1)
    xₜ      = λ J_A(t)/[1−exp(−k_A/2)] + (1−λ) J_P(t)/[1−exp(−k_P/2)]

[INFERRED PHYSICAL BOUND] Each source exactly conserves stock plus cumulative release and stays nonnegative. λ is an input weight after scaling by each source’s response to the first standard challenge. It is not a measured amyloid volume fraction. In the static analysis a separate coefficient measures how much of a whole-brain plaque signal reaches the local pathway.

[OBSERVED HUMAN TRIAL] [Wang et al., design figure](https://pmc.ncbi.nlm.nih.gov/articles/PMC11963282/) supplies the four schedules and observation calendar. [The extended report](https://pmc.ncbi.nlm.nih.gov/articles/PMC12413699/) gives 76-week outcomes. [ClinicalTrials.gov NCT05738486](https://clinicaltrials.gov/study/NCT05738486?tab=results) supplies the four 24-week percentages. [Input counts](data/tb6.csv) preserve the composite endpoint. [Separate MRI counts](data/landmarks.csv) come from [Supplement Fig. S2](https://pmc-oa-opendata.s3.amazonaws.com/PMC11963282.1/ALZ-21-e70062-s002.pdf#page=18). There are 842 exposed participants and 156 composite versus 154 MRI cases at week 24.

[IN-SILICO SIMULATION] [dynamics.py](dynamics.py) reads the [historical normalized schedules](data/schedules.csv). Exposure is expressed relative to the trial’s later common amount. The two-week grid uses a common nominal monthly pattern after week 24. Individual interruptions, plasma kinetics, post-PET stopping and changes in scan compliance are not reconstructed. For each training set, fit the tissue decline LΣJ_P by unweighted least squares to the reported PET reductions at 24, 52 and 76 weeks. The pooled fit gives L = 70.20 CL and k_P = 0.3641 in normalized units. A common finite pool forces the same prediction at equal cumulative exposure. In particular it misses the smaller Cmax PET decrement at week 24. [PET and ARIA-E predictions](results/predictions.csv)

[IN-SILICO SIMULATION] The fitted search uses k_A/k_P in {0.5, 2}, λ in {0, 0.5, 1}, k,l in {0.3,1,3}, r in {0,0.3,0.6}, s in {0.1,0.45,0.75}. This makes 486 grid rows per order, including duplicates when the arterial contribution is zero. No parameters were imported from animal experiments or estimated from RNA detection. The [fixed-parameter example](results/witness.csv) sets k=l=1, r=0.30, s=0.45, λ=0.5 and k_A/k_P=2. The largest absolute standard-arm difference is 0.0212 relative units.

### How predicted leakage becomes recorded events

[IN-SILICO SIMULATION] A nonnegative driver w is placed at the midpoint of each two-week interval. A fraction p is detected promptly. The remainder is detectable at the next scheduled scan with probability 2^(−delay/τ). Missed activity is not counted twice. The reference calendar uses weeks 4, 12, 24 and 52, τ=8 weeks, p=0.20. There is no routine week-76 MRI in this reference. Later cases remain possible via prompt detection. Alternatives change τ to 4 or 16, p to 0.05 or 0.50, or add a week-76 MRI. These are sensitivity scenarios. Lesion visibility and molecular lifetimes are distinct.

[IN-SILICO SIMULATION] Let zⱼ be integrated detected activity in each disjoint window 0–24, 24–52 and 52–76 weeks. Model cumulative survival as exp(−aΣzⱼ) with a single common nonnegative scale a. The probabilities are successive survival differences plus final survival. For dⱼ detections and qⱼ people still event-free after each window, solve the decreasing score Σ zⱼ[dⱼ/(exp(a zⱼ)−1) − qⱼ]=0 by bisection. The reported multinomial deviance is twice the log-likelihood loss against the saturated counts. Each holdout re-estimates PET and event parameters using the other arms. Training windows are disjoint, although cross-validation folds overlap.

[INFERRED PHYSICAL BOUND] Early timing uses [curve coordinates](data/curve_readings.csv) and [integer bounds](results/early.csv). With n initially observed, d events, r still at risk and 1−S = p, d/n ≤ p ≤ d/(r+d). The endpoints place censoring after or before events. We use r from a later risk table, p = (688.5−y)/1494 ± 0.002, no delayed entry, and the risk interpretation of the ambiguous vertical axis. This gives cumulative counts of 9, 3, 6, 7 through day 40 and 25–26, 20–21, 19, 26–28 through day 120. Midpoints can be fractional. These estimates have graph-reading uncertainty. See the [earlier detailed digitization and alternative scale analysis](../aria_missing_178/m2_m3/METHODS.md).

[IN-SILICO SIMULATION] Early conditional scores normalize the predicted window risks by each arm’s week-24 risk and condition on the **MRI** total. The calendar mapping includes midpoints through weeks 5 and 17. The visit mapping truncates at weeks 4 and 12. A composite-trained model is thereby tested on MRI timing. Neither score contributes to parameter fitting.

| [IN-SILICO SIMULATION] Assessment | M2 | M3 |
|---|---:|---:|
| Reference, fitted all four arms | 20.10 | 23.52 |
| One arm withheld at a time | 37.69 | 44.17 |
| Earlier conditional windows, calendar | 12.62 | 10.81 |
| Earlier conditional windows, visit | 9.67 | 14.19 |
| Withheld arms, tissue source only | 46.41 | 36.43 |
| Withheld arms, equal source weight | 41.88 | 41.49 |
| Withheld arms, wall source only | 37.97 | 40.25 |

[IN-SILICO SIMULATION] The unrestricted held-out deviance difference spans −7.59 to +6.68 over six surveillance settings. [Scores](results/scores.csv) · [selected parameters](results/selected.csv) · [full reference surfaces](results/shapes.csv). The best fitting parameters frequently lie at grid limits. Lower error does not establish a model as adequate.

### Direct checks on apparent separation

[IN-SILICO SIMULATION] [contrast.py](contrast.py) holds **both** standard and modified arms out at once, fitting only Cmax and skipping. The [reference predictions](results/contrast.csv) for standard minus modified at week 24 are −0.19 and +0.37 percentage points. Even the largest values across these shape grids with scales trained on the other two arms are 3.38 and 3.15 points. These are finite-grid results. They are not universal limits or confidence intervals.

[OBSERVED HUMAN TRIAL] The [primary trial](https://pmc.ncbi.nlm.nih.gov/articles/PMC11963282/) reports 49/207 versus 29/212. [INFERRED PHYSICAL BOUND] The crude difference is +9.99 percentage points. Its unadjusted 95% Newcombe interval is approximately 2.53–17.39 points. Comparing only to the point estimate would ignore sampling variability.

[IN-SILICO SIMULATION] [transient.py](transient.py) asks whether a shared initial amplification xₜ(1+m·2^(−t/h)) helps. Here t is weeks, m ∈ {0,1,3,7}, h ∈ {2,6}. This exploratory extension followed the initial failure. Both fitted families select m=7 and h=2 at the grid edge when fitted to all arms. The leave-one-arm-out errors change to 34.76 for M2 and 20.89 for M3. The held-pair predictions are now +2.49 and +1.04 points. The extension improves the fit but still misses much of the main contrast. A time-dependent multiplier can encode immune responsiveness, available substrate, transport or ascertainment. [Results](results/transient.csv) · [grid](results/transient_grid.csv)

[IN-SILICO SIMULATION] [Recovery check](results/recovery.csv) draws 500 four-arm multinomials per fitted generator and sample size, with seed 202612. Each replicate selects again over the original shapes and 41 scale multiples from 0.2 to 5 on a log grid around the observed optimum for that shape. At actual sample size the generating family wins 53.4% of M2 draws and 77.8% of M3 draws. At ten times that size these become 82.0% and 98.8%. This is a conditional, discretized identifiability diagnostic incorporating selection among shapes. It holds PET and surveillance fixed. It supplies no probability that a mechanism is true.

## 3. Cross-antibody model and transfer tests

[OBSERVED HUMAN TRIAL] [Clinical populations, sources and confounders](ANTIBODIES.md) · [clinical input](data/trials.csv) · [PET input](data/pet.csv). [OBSERVED BIOCHEMISTRY] [Independent donor signals](data/binding.csv) come from four leptomeningeal specimens. There is no patient matching between the donor study and the trials.

[IN-SILICO SIMULATION] With no common time series across products, we fit an endpoint approximation using the same two maps with zero temporal memory. This approximation evaluates a response to an aggregate challenge. It is not the time integral of the dynamic fit. The normalizations set input units before testing order.

    B = mean over four donors of (bound RU × fraction retained), divided by the gantenerumab mean
    P = active-arm decline in CL / 60
    x = λ ρ B + (1−λ) δ P
    M2   f₂ = Gₗ(e Hₖ(x))
    M3   f₃ = e Hₖ(Gₗ(x))
    p = 1 − (1−p₀) exp(−s f (weeks/78)^α)

[IN-SILICO SIMULATION] Arithmetic averaging is used for parallel PET trials. For conventional antibodies ρ=δ=1. For the shuttle B=1 by the gantenerumab reference assumption. ρ is then unobserved wall access relative to that reference and δ the effective transmission of a unit of PET decline into local challenge relative to the conventional model. δ combines routing, processing and other scale differences. Neither is a measured physical fraction. We vary them separately. e=1 except in indicated IgG4 sensitivity calculations. α=0 by default, with α=1 for a linear-duration stress test. The 60.35 weeks for CREAD duration sensitivity is the mean of two reported mean exposures. Setting α=0 does not make the observation schedules interchangeable.

[IN-SILICO SIMULATION] [routes.py](routes.py) searches k,l ∈ {0.1,0.3,1,3,10} and optimizes a common s ≥ 0 using the binomial score. p₀ is the observed matched placebo proportion, held fixed even for a withheld active arm. Uncertainty in background, PET and assay loading is not propagated by this likelihood. The comparison is conditional on those summaries. The linear comparator has f=x. The rate proxy replaces P with P·78/weeks and λ=0. Separate studies do not become randomized against each other by fitting these models.

[IN-SILICO SIMULATION] Six conventional drugs can be assessed with the wall proxy. Four have usable CL and binding data for the comparison of wall, tissue, rate and mixed signals. In [held-out predictions](results/cross_predictions.csv) the model is refitted without the active event count of each tested product. The weight λ=0.5 is an illustrative normalization. The biological mediation fraction is unknown.

| [IN-SILICO SIMULATION] Mean absolute held-out error, percentage points | Linear | M2 | M3 |
|---|---:|---:|---:|
| Wall, six products | 7.62 | 7.04 | 7.14 |
| Wall, four products | 12.56 | 8.11 | 5.90 |
| Total PET decline, four | 10.67 | 20.54 | 20.60 |
| Average PET rate, four | 13.14 | 8.68 | 9.39 |
| Equal-weight mixture, four | 2.56 | 1.59 | 3.47 |

[IN-SILICO SIMULATION] The [summary](results/cross_scores.csv) favors combining the signals on four drugs. On six, the wall model overpredicts bapineuzumab (28.4% M2 and 29.7% M3 against 11.6%). The crenezumab zero wall proxy yields exactly the placebo background for both orders regardless of e. Reduced Fc activity cannot be inferred from that agreement.

[IN-SILICO SIMULATION] In [transport.py](transport.py), leaving out one of four donors or none, using raw versus retained binding and varying λ changes the ordering. At λ=0.5 M2 has lower held-out deviance in five of ten such combinations. These sensitivity checks reuse the same data. Explicitly making one channel modulate the next stage, G(P·H(B)) versus H(B·G(P)), gives mean errors 6.73 and 5.57 points on four products. [Cross sensitivity](results/cross_sensitivity.csv) · [wall and duration sensitivity](results/binding_sensitivity.csv)

### An independent randomized check on the form of the model

[INFERRED PHYSICAL BOUND] Consider x = (w B + P)/2 and any strictly increasing common hazard response with no drug-specific background. Equal predicted ALZ 4 hazards for D = donanemab and A = aducanumab require w = (P_D−P_A)/(B_A−B_D). This is 0.516 on the stipulated scale. A higher relative weight on binding predicts higher risk with aducanumab. It says nothing about which downstream stage is first.

[IN-SILICO SIMULATION] Anchor to the day-168 aducanumab risk and use the fitted nonlinear forms. With w=1, predicted donanemab risks are 12.13% and 12.02%, below the 21.02% graph reading. Matching that reading requires w≈0.547 under **either** order. This calculation moves a full-course binding proxy into a shorter study. It assumes common time scaling and no extra background. [Donor sensitivity](results/alz4_transport.csv)

### What the shuttle would require

[IN-SILICO SIMULATION] In a withheld-cohort stress test take ρ=0.20, δ=1, p₀=0. The value 0.20 is illustrative. A mouse staining ratio is not a calibrated human concentration. The four-product mixed fits predict 24.55% and 24.61% in cohort 4. With δ=0.10 the predictions are 0.85% and 1.02%. These changes re-route the input while keeping measured PET fixed. The values in [shuttle predictions](results/shuttle_predictions.csv) include a binomial lower-tail diagnostic at the full blinded event total under each fixed hypothesis. No blinded assignment is asserted.

[INFERRED PHYSICAL BOUND] Conditional on the model, for an upper risk u and the shuttle reference B=1, the admissible region satisfies

    λρ + (1−λ)δP ≤ f⁻¹(−log(1−u)/s).

[IN-SILICO SIMULATION] Solving this with λ=0.5, ρ=0.20 and the cohort 4 point ceiling gives δ ≤ 0.155 or 0.145. Using the conservative sampling upper limit instead permits δ up to 0.437 or 0.440. The bounds move together. In [transmission.csv](results/transmission.csv), −1 denotes an empty feasible set for δ∈[0,1] and 1 means no restriction within that interval. None of these limits measures human solute flux.

[IN-SILICO SIMULATION] [Duration and reading sensitivity](results/shuttle_stress.csv) varies the shuttle PET decrease from 80 to 110 CL. With α=0, M2 predictions at δ=1 span 19.8–26.9%. With α=1 and 99 CL, both predict about 8.5%, which falls inside the conservative cohort 4 sampling envelope. The duration assumption worsens conventional-drug cross-validation. Enrollment, exposure, antibody targets and scan selection could also contribute. More data are needed before attributing the difference to routing.

### Simultaneous test across seven products

[IN-SILICO SIMULATION] [joint.py](joint.py) profiles a deliberately favorable discrepancy across eight study rows representing seven antibodies. For the two missing comparable PET inputs, permit 0–100 CL separately. This interval defines a sensitivity analysis. The true inputs are missing. e for crenezumab is 0.15 or 1. For the two blinded shuttle cohorts use the interval [0, E/61] for the observed active fraction, a continuous relaxation of the possible integer counts. Background is zero for this stress test. For each shape, choose the closest feasible value to each observed risk or risk interval in binomial deviance, and refit the common s. Outside the zero-loss interval the derivative of the negative log likelihood with respect to s is n z (1−r/p), where z=f·(weeks/78)^α and r is the closest target. It is increasing there. Bisection therefore minimizes the fixed-shape objective. This favorable discrepancy has no ordinary chi-square reference distribution.

| [IN-SILICO SIMULATION] Source and transmission | M2 | M3 |
|---|---:|---:|
| Wall only | 190.6 | 213.7 |
| Full tissue only | 166.6 | 166.6 |
| Equal weights, full transmission | 39.70 | 39.87 |
| Equal weights, 10% transmission | 3.64 | 3.75 |

[IN-SILICO SIMULATION] Rows use ρ=0.20, α=0 and e=0.15 for IgG4. With full transmission about 35 deviance units come from the shuttle rows under either order. With low transmission those rows contribute zero by interval construction. Both missing PET rows can then contribute zero too. The useful observation is how the discrepancy changes with the restrictions. The two missing PET estimates required to hit the exact point targets are 12.8–13.1 CL for bapineuzumab and 20.2–33.0 CL for crenezumab at e=0.15. There is no independent validation of those values. One or two recorded cases cannot constrain them tightly. [All 240 settings](results/joint.csv) · [per-product components](results/joint_components.csv) · [missing PET inversions](results/missing_pet.csv)

[INFERRED PHYSICAL BOUND] No single mechanistic fit has been validated across all seven. Good agreement after relaxing transport, duration and missing-input constraints does not choose M2 or M3. The next measurement must constrain at least one of those freedoms independently. A co-registered human study that already banked matched pre-event measurements could do so without assigning new exposures.

## 4. Independent evidence modules

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Atlas methods](atlas/README.md) detail feature selection, nucleus classification, sample overlap, downsampling, donor pairing and the independent vascular atlas. [Spontaneous inflammation](spontaneous/README.md) includes biopsy overlaps, biochemical replication, steroids and longitudinal evidence. Tissue, RNA and clinical outcomes enter as independent checks. They do not calibrate fitted Fc potency or transit rates.

[INFERRED PHYSICAL BOUND] [Repeat-risk derivation](replay/README.md) includes the three-window Jensen inequality, numerical sampling check, genotype-constrained recurrence limits, dual certificate and a finite counterexample. [The recurrence ledger](replay/EVIDENCE.md) documents incompatible windows, continued exposure versus restart, reductions, missing duration and grade selection. No recurrence counts are used as independent evidence for a particular nonlinear fit.

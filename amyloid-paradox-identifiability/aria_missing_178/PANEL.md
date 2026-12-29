# Which early observations would discriminate mechanisms?

[INFERRED BOUND] **A common event curve cannot identify the cause.** A stable vascular marker, an acute immune signal, a delayed solute signal and an independently audited observation process can separate four *specified* responses if their calibrations are known and distinct. Even a complete panel cannot guarantee a unique biological cause if those calibrations are unknown.

## 1. A direct attempt to fool the first-event model

[OBSERVED HUMAN TRIAL] [Zimmer et al., Results and Supplement 2](https://doi.org/10.1001/jamaneurol.2025.0065) report 259 first MRI cases by infusion 3 and 444 cases across the treated series of 2,031. 

[INFERRED BOUND] Using only these two landmarks, index hypothetical observation opportunities by infusion. Let survival at index $j$ be $S_j=(1+v j)^{-r}$. Choose $v>0$ from $\log(1+3v)/\log(1+19v)=L_3/L_{19}$, where $L_3=-\log(1-259/2031)$ and $L_{19}=-\log(1-444/2031)$. Set $r=L_{19}/\log(1+19v)$. This gives $v=2.5480$ and $r=0.06325$. Define $h_j=\log(S_{j-1}/S_j)$. Four distinct mechanisms give the same entire constructed sequence.

| Class | Construction | What the construction assumes |
|---|---|---|
| [INFERRED BOUND] M1 | Each person has a fixed Poisson rate drawn once from Gamma(shape $r$, scale $v$). Its Laplace transform at $j$ is $S_j$. | Strong residual heterogeneity and equal opportunities. This does not locate the frailty in capillaries. |
| [INFERRED BOUND] M2 | Accessible epitopes $E(t)=1/(1+vt)$ obey $E'=-vE^2$. Integrated immune drive $rvE(t)$ on $(j-1,j]$ equals $h_j$. | A rapidly shrinking response to repeated challenge, without between-person frailty. No evidence here identifies a specific receptor. |
| [INFERRED BOUND] M3 | A backlog $B_j=qB_{j-1}+U_j$, starting at zero, drives hazard directly. Set $U_j=h_j-qh_{j-1}$ with $h_0=0$. | Nonnegative inputs exist for $0\le q\le\min_{j\ge2}h_j/h_{j-1}=0.4274$. A freely chosen source can reproduce the immune signature. |
| [INFERRED BOUND] M4 | Recurrent latent episodes follow a constant-rate Poisson process of rate $m\ge h_1$. Independently retain episodes with probability $d_j=h_j/m$. Stop counting at first detection. | One opportunity per latent episode and no carryover. It is an extreme detection model with no persistent missed lesion. |

[IN-SILICO SIMULATION] With $q=0.15$ and $m=h_1$, [all 19 constructed cumulative probabilities](results/panel_alias.csv) agree within $10^{-14}$. Intermediate values are interpolations. The hypotheses here use flexible inputs to test identifiability and are separate from restricted cross-trial model fits.

[INFERRED BOUND] **Observation-only stress test.** In this constant-rate thinning model the two anchors alone force $\bar d_{4:19}/\bar d_{1:3}=3(L_{19}-L_3)/(16L_3)=0.152$. Since average early detection cannot exceed one, $m\ge L_3/3$. Thus the latent probability of one or more events must reach at least $1-\exp(-19L_3/3)=57.85\%$. For the particular interpolated path above, the stronger condition $m\ge h_1$ implies at least 78.17% latent incidence and at most 4.18% last-interval detection. These are point-estimate implications of restrictive assumptions. No actual scan sensitivity was estimated. Unequal pharmacological exposure, persistent lesions detectable at several visits, competing events and heterogeneous rates break these bounds.

## 2. Why specificity must be checked

[OBSERVED HUMAN PATHOLOGY] In [Matsuo et al.](https://pubmed.ncbi.nlm.nih.gov/29421784/), 34 autopsy brains included 22 with cerebral amyloid angiopathy (CAA). C1q, C3d and ApoE colocalized with capillary amyloid. [Boon et al.](https://pubmed.ncbi.nlm.nih.gov/41109234/) compared five aducanumab-treated and 12 untreated brains. Two treated participants had ARIA. Corresponding regions showed complement activity and CD68-positive vessel walls. Treatment-to-death intervals ranged from 5 to 41 months.

[INFERRED BOUND] These observations support testing a vascular immune response. They cannot establish an acute Fcγ-receptor burst before edema or distinguish innate activation intrinsic to CAA from treatment-triggered activation.

[OBSERVED HUMAN PATHOLOGY] [Söderberg et al.](https://pubmed.ncbi.nlm.nih.gov/38740836/) found differing antibody binding to human leptomeningeal CAA fibrils ex vivo.

[INFERRED BOUND] Differences between antibodies therefore cannot isolate Fc activity without a binding control.

[OBSERVED HUMAN PATHOLOGY] [Perosa et al.](https://pubmed.ncbi.nlm.nih.gov/34928427/) linked white-matter perivascular space enlargement to histological vessel amyloid in the overlying cortex. In a separate living CAA imaging study, [Botta et al.](https://pubmed.ncbi.nlm.nih.gov/42580856/) counted 1,551 microbleeds at 7 T and 818 at 3 T across scans. These are lesion counts. [Margraf et al.](https://pubmed.ncbi.nlm.nih.gov/35237145/) reported limited discrimination of probable CAA versus Alzheimer disease using CSF Aβ40 or Aβ42 in a retrospective cohort.

[INFERRED BOUND] Higher field strength can change the measurement itself. Imaging blood products does not directly quantify capillary amyloid. Enlarged spaces do not establish the rate, direction or route of transport. Intramural periarterial drainage and CSF–interstitial exchange are distinct hypotheses within M3.

[OBSERVED HUMAN TRIAL] In the [MEDI1814 trial](https://pubmed.ncbi.nlm.nih.gov/39319998/), free CSF Aβ42 fell as total Aβ42 increased. In [DIAN-TU-001](https://pubmed.ncbi.nlm.nih.gov/38683602/), gantenerumab increased CSF sTREM2 relative to placebo at years 2 and 4.

[INFERRED BOUND] A rise in total analyte can reflect drug-bound material persisting longer. As in the preceding washout analysis, delayed transit can also mask a local pulse. Measurements in other antibodies, species of Aβ or time windows cannot establish acute donanemab responses. Delayed sTREM2 alone cannot identify Fc activation at infusion 1.

## 3. Prospective measurement contract for infusions 1–4

[IN-SILICO SIMULATION] The following windows define a proposed research comparison in consented cohorts with independently determined treatment and safety follow-up. They are hypotheses for study design. Use actual timestamps relative to each infusion. Collect comparable placebo or untreated time controls where available. Do not select only people completing all four infusions. Use stored samples or separately approved substudies for CSF, and preserve the distinction between paired samples and staggered group means.

| Class and landmark | Measurements | Prespecified comparison |
|---|---|---|
| [IN-SILICO SIMULATION] Baseline within 14 days before infusion 1 | Same-session 3 T and optional 7 T susceptibility imaging in a paired subset. Central blinded counts by location, superficial siderosis extent, white-matter disease, T2 perivascular spaces, FLAIR, diffusion, APOE, PET, prior blood pressure and medication history. Obtain baseline CSF Aβ40/42 when available. | Test additional information from 7 T lesions conditional on existing 3 T counts, siderosis, genotype and exposure. Use repeat reads and a scanner-matched control. Keep follow-up field strength fixed per participant. |
| [IN-SILICO SIMULATION] Each infusion 1–4, pre-infusion, +2 h, +24 h and +72 h | Plasma drug, C3a, C5a, soluble terminal complement complex, C1q, IL-6, TNF and systemic infusion symptoms. In an approved paired subset, pre-exposure and +24 h CSF complement and albumin quotient with concurrent plasma. | Primary early immune feature is CSF C3a change at +24 h adjusted for concurrent systemic signal. Confirm with C5a and terminal complex. Track C1q separately from cleavage products. Compare infusion 1 with 4 at common exposure. |
| [IN-SILICO SIMULATION] Paired pre-infusion, +24 h and day 7, with day 14 in a kinetic subset | Drug concentration, separately quantified free and bound aqueous Aβ40/42, size-resolved soluble aggregates, independent total recovery and sTREM2. Prespecify day-7 free Aβ40 as the primary solute feature. Use the same compartment, species and molar units for mass balance. | Estimate early-to-late trajectories and free versus total changes. Test persistence of delayed free material after accounting for the binding fraction and acute complement signal. Validate drug interference and recovery before subtraction. Use staggered sampling only for population contrasts. |
| [IN-SILICO SIMULATION] Before each exposure, days 7 and 14, with a final common assessment 28 days after the fourth opportunity | Harmonized FLAIR lesion and sulcal-effusion volumes, diffusion/ADC, T2 perivascular-space maps and susceptibility imaging of new ARIA-H. Central blinded reads and separate timestamps for symptom-triggered imaging. | Hold out new regional fluid changes as a check on the preceding features. Register spatial overlap with baseline vessels, microbleeds and perivascular spaces. A positive marker after a positive scan may reflect injury. |
| [IN-SILICO SIMULATION] Continuously through the full study endpoint | Planned and actual infusion and scan dates, measured exposure, site, scanner, protocol amendments, symptoms, detection method, reasons for holds, stopping, loss to follow-up and death. | Re-read the same cases on a common observation grid and on the full grid. Compare within randomized schedule and common exposure support. Analyze later opportunities as well. The first four visits cannot determine missing late cases. |

[INFERRED BOUND] Pairing is essential for subject-level lead–lag tests. A marker measured between the last negative and first positive MRI has ambiguous temporal order. For the strict precedence analysis require a negative scan at or after the marker and a subsequent incident lesion. Retain the ambiguous group in the interval-censored analysis. Standardize specimen handling and record batch, storage, contamination and missingness. [A human specimen handling study](https://pubmed.ncbi.nlm.nih.gov/25780008/) demonstrated matrix-dependent complement measurements.

[IN-SILICO SIMULATION] Estimate separate contrasts for randomized exposure policy and conditional exposure matching. The latter can select on illness, adherence or earlier toxicity. Fit an interval-censored first-detection model with common calendar windows, site effects, baseline risk and competing death. Use inverse observation weights under conditional exchangeability and positivity, and repeat under informative missed-lesion scenarios. Keep unscheduled and scheduled results separate. Restrict any comparison to overlapping support, freeze calibration on independent data, then evaluate held-out sites and prediction of subsequent MRI changes. Retain MRI-negative participants as controls.

## 4. What conditional uniqueness would require

[INFERRED BOUND] Let $x=(F,I,D,A)$ be four unconstrained amplitudes for frailty, acute immune response, delayed drainage load and the combined exposure/ascertainment effect. These are response amplitudes rather than fractions of 178 people. Use seven cohort-level measurements in calibrated units. Let $B$ be the baseline vascular association with later lesions, $C$ the early immune association, $C_0$ its systemic background, $T$ the delayed total-solute association, $R$ its bound component, and $X,X_0$ the early clustering statistic under actual and standardized exposure/observation. Use common linear contrasts for $T$ and $R$ before any nonlinear transform. Enrollment and censoring must be handled consistently.

[IN-SILICO SIMULATION] The following local linear sensitivity model is a deliberately idealized transfer function. Coefficients are chosen for the stress test, without estimates from human samples. Equal nuisance offsets within matched pairs, linear shared units and complete removal of M4 from biological contrasts are strong assumptions.

$$
\begin{aligned}
B &= \beta F+c(I+D),\\
C &= cF+I+\rho D+g, & C_0 &=g,\\
T &= cF+\rho I+D+b, & R&=b,\\
X &= A+o, &X_0&=o.
\end{aligned}
$$

[INFERRED BOUND] The determinant for the mapping from $x$ to $(B,C-C_0,T-R,X-X_0)$ is $(1-\rho)[\beta(1+\rho)-2c^2]$. It vanishes when the immune and drainage channels respond identically or when the baseline signal is a linear combination of the two others. In particular,

$$
I-D=\frac{(C-C_0)-(T-R)}{1-\rho}.
$$

[INFERRED BOUND] For independent corrected-feature errors with common standard deviation $\sigma$, the uncertainty of this difference is $\sqrt{2}\sigma/|1-\rho|$. A small effect compared with that uncertainty is unresolved. The [ablation analysis](results/panel_ablations.csv) projects known nuisance columns out of the retained raw matrix. At $\beta=1,c=0.2,\rho=0.3$, dropping any one raw channel reduces rank from four to three. This minimality applies only to these seven measurements with three free offsets. A direct calibrated free-species assay or a known offset changes the count.

[INFERRED BOUND] **Attack on calibration.** Even strict diagonal dominance cannot guarantee identification under unknown off-diagonal responses. Let the cross-effect of drainage on the immune feature be $2/7$ and the reverse effect $4/9$. The vector $(0.10,0.45,0.35,0.10)$ gives $(0.26,0.57,0.57,0.10)$. Swap the two cross-effects and swap the immune and drainage amplitudes. Both calibrations are full rank with the same unit diagonals. All four corrected signals are unchanged while the dominant mechanism reverses. [Numerical witness](results/panel_summary.json).

[IN-SILICO SIMULATION] In [10,000 synthetic mixtures per setting](results/panel_noise.csv), draw amplitudes from a uniform Dirichlet distribution and add independent Gaussian noise after subtraction. Estimate with an unconstrained pseudoinverse. With known calibration and $\sigma=0.05$, the largest amplitude is correctly identified 90.33% of the time at $\rho=0.30$, 48.54% at 0.95 and 30.36% at 0.99. The grid also fixes the fitted coupling to 0.30 under misspecification. At exactly 1 the pseudoinverse collapses the unidentified direction, and a tie receives fractional credit. An apparent improvement there reflects the tie convention. These are neither power estimates nor clinical classification accuracies.

### A sign test that tolerates incomplete calibration

[INFERRED BOUND] Suppose independent calibration can subtract the common frailty term and bound all remaining additive errors by $\epsilon$ per contrast. Let true nonnegative signals satisfy $U=I+aD$ and $V=bI+D$ with $0\le a,b\le g<1$. Then

$$
I-D=\frac{(1+b)U-(1+a)V}{1-ab}.
$$

[INFERRED BOUND] Given nonnegative measured contrasts $u,v$, a sufficient certificate of $I>D$ is $u-\epsilon>(1+g)(v+\epsilon)$. Swap $u,v$ to certify the opposite direction. Otherwise report unresolved. The certificate compares two standardized amplitudes only. It requires external error bounds including the uncertainty of frailty subtraction, assumes the specified linear response and does not infer a clinical threshold.

[IN-SILICO SIMULATION] With $g=0.5$ and $\epsilon=0.02$, the equal pair $(0.55,0.55)$ from the counterexample after frailty subtraction is unresolved. A pair $(0.8,0.4)$ still favors the immune amplitude even at the adverse calibration limit. These examples appear in [panel_summary.json](results/panel_summary.json).

## 5. Prespecified ways to challenge each restricted explanation

| Class | Prediction given calibrated readouts | Evidence against the restricted explanation |
|---|---|---|
| [INFERRED BOUND] M1 | At equal exposure and ascertainment, additional baseline vascular burden predicts later lesions. Prior early events enrich susceptibility on matched repeat exposure. | A reliable vascular measure adds no information with bounds excluding the prespecified effect, and recurrence does not track prior timing under matched conditions. A weak proxy leaves latent M1 open. |
| [INFERRED BOUND] M2 | A central complement response precedes new MRI changes and attenuates across exposures after adjustment for systemic activation, exposure and vascular burden. | A sensitive, adequately timed panel bounds the antecedent pulse below the calibrated requirement. A late pulse alone could be a consequence. Even a true complement pulse need not imply Fcγ mediation. |
| [INFERRED BOUND] M3 | Delayed free species and slow loss precede regional water changes beyond the acute immune contrast. | Only bound species increase and independent transport measures exclude a backlog sufficient for the fitted response. Without transport calibration, a hidden local surge remains possible. |
| [INFERRED BOUND] M4 | Harmonizing exposure, follow-up and observation explains the excess without a residual serial biological signal. | Comparable early clustering persists on common masked scans under comparable challenge and retention. Independent limits on missed events can challenge the thinning bounds. Unmeasured local exposure remains an alternative. |

[INFERRED BOUND] Quantitative exclusion thresholds require externally measured assay sensitivity, response timing, clearance and marker-to-lesion calibration. No such thresholds follow from these aggregate outcomes. A negative plasma result alone does not exclude a local response, and an exposure-induced change in antibody binding can affect multiple channels simultaneously.

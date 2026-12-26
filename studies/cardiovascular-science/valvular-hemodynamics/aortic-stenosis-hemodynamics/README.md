# The non-invasive hemodynamics misclassification paradox in severe aortic stenosis and low-flow states

[Bio Works](../../../../README.md#study-index)　✦　[Visual walkthrough](#visual-walkthrough)　✦　[Replaying the checks](#replaying-the-checks)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei** · December 2026 · draft

**[Research paper · v12 Titanium Rebuild: Exact Conservation, 4-State Bayes Optimality, 1.6M-Patient Stress Suite & Cox Survival (PDF)](paper/main.pdf)** · [LaTeX source](paper/main.tex) · [Lean 4 proofs](formal/AorticStenosisFluidTheorems.lean) · [Scripts](scripts/) · [Audit logs](audit/) · [SHA-256 manifest](SHA256SUMS.txt)

---

**Between 30% and 46% of patients evaluated for severe aortic stenosis have discordant echocardiography reports: an aortic valve area below 1.0 cm² paired with a mean pressure gradient below 40 mmHg.** This study presents a mechanistic computational fluid-mechanics and decision-theoretic framework—not a clinically validated replacement for current grading guidelines—building on Garcia (2000), TOPAS/Blais (2006), Minners (2008), and the 2025 ESC/EACTS Valvular Heart Disease Guidelines. **Thirty-four mathematical theorem groups (59 Lean 4 declarations)** are machine-checked with zero placeholders and zero custom axioms, stress-tested across **1.6 million synthetic patient trajectories (20 independent seeds × 8 scenarios)**, and accompanied by exploratory physiological/prognostic analyses across seven SHA-256-verified open-access hospital cohorts ($N=1{,}105$, including multivariable Cox survival in Japanese TAVI, `ValveValid` $N=402$, Charité Berlin 309 3D CT-CFD, and Akershus `EchoXFlow` deduplicated across 77 distinct recordings). **Seventy-one adversarial checks across twelve audit rounds** are documented transparently.

## Key findings at a glance

| Question | Core result (v7 audited) | Verification & Honest Scope |
| :--- | :--- | :--- |
| Does pressure-recovery modeling hold within 3D Navier--Stokes CFD? | Across **309 Charité Berlin 3D CT-CFD simulations (103 AS anatomies, Figshare `19478117`)**, patient-grouped 5-fold OOF eccentricity-damped UHVI reduces net gradient MAE vs.\ simplified Bernoulli (`13.52 mmHg`) to **`1.50 mmHg`** ($\hat{\kappa}_T=0.726$, 103-patient cluster CI `1.17–1.93`, `98.7%` agreement at 30 mmHg) and **`1.27 mmHg`** ($\hat{\kappa}_S=0.6605$, cluster CI `1.01–1.60`) using the consistent $R/(BS)$ denominator. | Under corrected squared 4% velocity noise, noisy MAE is **`4.52 mmHg`** (**2.88$\times$** lower than simplified Bernoulli `13.00 mmHg`). Validates downstream recovery inside CFD, not independent clinical catheter error. |
| Why does simplified Bernoulli ($4v^2$) overestimate invasive gradients? | Drops proximal kinetic energy ($1-\mathrm{DI}^2$) and Borda--Carnot recovery $2r(1-r)$, peaking at **50%** at $r=1/2$ (Theorems 1--2). Unsteady inertia cancels over the mean ($+0.03$\,mmHg); earlier peak pressure holds strictly for unimodal pulses (Theorem 1C, whereas two-hump pulses can peak later). | Cuts Ha et al.\ equal-pipe phantom MAE **5.45$\times$** (`6.752 -> 1.239 mmHg`; static `1.029 mmHg`); reproduces Abbas post-TAVR aggregate sweep (`1.79–2.28 mmHg` subtractive vs.\ `2.0 mmHg` observed). |
| Why does 2D echo continuity overcall severe AS and "low-flow"? | Real CT annuli in `ValveValid` ($n=229$) are elliptical (median $\varepsilon=1.217$; `1.238` in small annuli), underestimating area by **17.1%** (**2.35%** median ellipse error vs.\ direct CT planimetry). | Hypothetical fixed-`AVA=1.15` sensitivity: `77.3%` (`177/229`) along minor axis ($0^\circ$), `25.8%` at $30^\circ$, `0.0%` at $45^\circ$; exact decimal `SVI=40` gives `79.0%` (`181/229`). |
| Why do normal-flow guidelines contradict themselves, and what happens to area vs.\ gradient cutoffs? | At $Q=250\,\mathrm{mL/s}$, $\mathrm{AVA}=1.00\,\mathrm{cm}^2$ generates `30.8 mmHg`, creating a discordant wedge $[0.88,1.00]\,\mathrm{cm}^2$ (Theorem 5A). Moreover, **Theorem 19** proves `ELCo_UHVI` and flow-normalized gradient are **not equivalent** (LVOT-area dependence causes `150/10,000` exact disagreements). | **Mandatory safety referral gate (Attack #30):** wiring resting `SVi <= 35` or `dP_net < 31` referral eliminates all `165–180/696` silent pseudo-severe escapes (**0/696** unflagged; Stage-1 unreferred `95.8%`, two-stage `92.8%`). 10k ablation: 3D AVA `89.0%`, fixed $\kappa=0.90$ `90.8%`, UHVI `91.1%` (`+0.35 pp` overall, **`+1.58 pp` in BAV**, halving BAV FN `18.8% -> 10.8%`). |
| Can routine echo detect extreme 3D aortic wall shear stress? | Across all 309 CFD scenarios (`40.5%` $\ge 30$\,Pa), patient-grouped OOF **`UHVI-WSS`** reaches MAE `5.79 Pa` and **AUROC `0.963`** (vs.\ equivalent diameter `0.484`). Applying the original Charité $\Delta P_{\max}\le 120$\,mmHg screen ($n=267$) lowers prevalence to **`31.8%`** while preserving **AUROC `0.954`** (MAE `4.45 Pa`; speed-only `0.937`). | Screened middle flow per anatomy ($n=90$): `36.7%` $\ge 30$\,Pa, AUROC `0.952`. Measures cross-sectional-averaged CFD scenario discrimination, not clinical dissection risk. |
| Do automated tracing and `UHVI` work on real hospital ultrasound pixels (`EchoXFlow`)? | Across 209 sampled Akershus exams (**106 annotated exams / 311 cardiologist traces**, **36 paired manual exams**), 5-fold patient-disjoint OOF pixel tracing reproduces CW VTI ($r=0.984$) and PW VTI ($r=0.915$), with strict fold-specific OOF paired UHVI tracing agreement **MAE `1.368 mmHg`** ($r=0.975$; 6 pairs $\ge 3$\,m/s MAE `4.31 mmHg`; 1 pair $\ge 4$\,m/s `17.62 mmHg`). | Measures automated-vs-cardiologist tracing agreement (`26/36` defaulted $D_{\mathrm{AA}}=3.2$\,cm; not catheter pressure). Median non-simultaneous ejection-duration difference is `65.5 ms` across 1,905 beats (`25.75 ms` in the 36 manual pairs). |
| Which non-simultaneous compliance index actually guarantees a positive sign (Theorem 16C)? | Separate 20% peak-fraction trimming (`Q-OCI`, core `MPR-OCI`) admits negative-sign counterexamples (`-57.3%`, `-27.4%`, `-0.54%`) and drifts `1.6–4.9%` under non-uniform peak warps (Attack #32). **Full-beat peak-normalized `MPR-OCI`** stays strictly positive on every counterexample (`+8.11%`, `+10.25%`, Theorem 16C) and is exactly invariant (`0.000%`) to clock shift, uniform stretch, and amplitude scaling. | On 36 paired `EchoXFlow` exams, Spearman correlation with peak-timing shift is $\rho=-0.074$ (20,000-resample 95% CI `-0.439` to `+0.307`). Simulated 5-beat AUROC spans `0.959` (independent residuals) to **`0.798`** (persistent within-exam tracing bias). |
| In dual-valve severe AS + MR, what does isolated TAVR achieve vs.\ preload & BP control? | Holding pulmonary venous pressure fixed ($P_{\mathrm{pv}}=20$\,mmHg), isolated TAVR drops functional MR by **`-22.7%` (`46.7 -> 36.1 mL`, not `<30 mL` alone)**; concurrent preload lowering (`20 -> 17.5 mmHg`) reaches `28.8 mL` (`-38.3%`). Organic/MAC MR drops only **`-11.6%`** (`69.6 -> 61.5 mL`, Theorem 17A); hypertensive MR steps `59.5 -> 44.5 (R_s) -> 41.1 (R_s+C_a) -> 30.4 mL (+P_pv)`. | 2,000-draw persistence model (`UHVI-MR` AUROC `0.918` vs.\ EROA `0.812`) drops to `0.818` when permuting the assumed CT rigidity proxy (250 repeats), demonstrating reliance on real CT proxy fidelity. |
| Can longitudinal echo screen for silent 1-leaflet post-TAVR HALT? | 9-state 3-leaflet FSI ODE shows 1-leaflet HALT keeps echo MG `<20 mmHg` (`18.3–19.1 mmHg`) while mean net static $\Delta P$ rises `5.72 -> 10.91 mmHg` (fixed $\kappa=0.90$) and `12.24 mmHg` ($\kappa=0.62$). Vollema et al.\ reported `1/16` abnormal echo using combined `MG>=20` **and** `AVA<=1.1 cm²`. | At matched 95% specificity, high-flow false positives are **`19.8%`** ($\Delta\mathrm{MG}$), **`3.67%`** ($\Delta\mathrm{DI}$), and **`3.39%`** (combined). Under independent errors, sensitivity is `89.2%` (AUROC `0.978`); under shared-trace lognormal covariance ($\rho=-0.6483$), sensitivity drops to **`73.2%`** (AUROC **`0.940`**, tied with $\Delta\mathrm{DI}$ alone). |
| Post-TAVR BEV/SEV, series energy split $\Phi_v$, allometric indexing, coronary SEVR & tandem SAM | Mechanistic ODE models characterize small-annulus STJ pressure recovery (Theorem 10), $\Phi_v$ post-TAVR SBP surges (Theorem 9), non-circular allometric-metabolic indexing (`87.0%` Acc, Theorem 11), Weissler `UHVI-SEVR` (`<0.45` cutoff aligned in code & Fig 9, Theorem 14), and subvalvular PW screening for tandem AS+SAM (post-TAVR peak $\ge 30$\,mmHg AUROC `0.942`, `3/80` newly incident, Theorem 15). | All ODE extensions are framed explicitly as mechanistic hypotheses requiring prospective independent clinical endpoints. |
| **v8 Closed-Loop & Real-Hospital Covariance Lockdown** | (1) **Volume-conserving closed-loop AS+MR (Theorem 20, zero hand-tuned $P_{\mathrm{pv}}$):** TAVR alone shifts `+17.6 mL` out of the lungs ($P_{\mathrm{pv}} -1.25$\,mmHg) and drops functional MR **`-41.3%` (`40.4 -> 23.7 mL`, `<30 mL` autonomously!)** while organic/MAC MR persists (`-13.6%`, `61.7 mL`). (2) **Zero-pressure `KE`-only 3D CFD:** $r=0.985$ (`4.04–5.59 mmHg` MAE); true $D_{\max,\mathrm{AAo}}$ (`98.1% < 45 mm`) stays a `0.487/0.505` coin flip. (3) **100% blinded `EchoXFlow` tracing & measured covariance:** CW `140/140` ($r=0.976$ VTI, $r=0.984$ MG); measured within-exam **ICC `0.616`** pins full-beat `MPR-OCI` 5-beat AUROC at **`0.900`**; measured shared-trace **$\rho(\ln\mathrm{DI},\ln Q)=+0.984$** proves longitudinal **$\Delta\mathrm{DI}$ alone (`0.941`)** ties combined `UHVI-HALT` (`0.943`). | Closes every computational sensitivity gap using measured real-hospital noise statistics and exact closed-loop volume conservation (`<1e-11 mL`). |
| **v9 Physics-Grounded Referral Collapse (Theorems 21–25)** | Replaces the over-referring v7 safety gate (`77.62%`, which referred `95.0%` of benign valves) with 5 new Lean 4 theorems (Monotone Low-Flow Rule-Out, Bounded-Compliance Irreversible Floor, High-Gradient Monotonicity, Kish ICC vs. Multi-Window Contraction, and Zero-Extrapolation 1-Min Bedside PLR). External Dobutamine/CT referral collapses **2.65×** at pure rest (**`29.27%`**, `98.43%` acc, `0/696` pseudo-sev), **3.14×** with 2-window repeat (**`24.70%`**), **4.02×** with 1-min bedside PLR (**`19.29%`**, `97.98%` acc, **`0/696` silent pseudo-severe**), and **4.67×** with real-ICC `MPR-OCI` (**`16.62%`**). Survives all 8 hostile attacks, resolving **86.7% of real Charité 309-CFD at `100.0%` accuracy (`13.3%` refer)** and collapsing real **Akershus 36-exam referral `94.4% → 16.7%`**. | Eliminates 3 out of 4 unnecessary external stress-echo / CT referrals while preserving **0/696** silent pseudo-severe surgeries and improving resolved accuracy (`94.1% → 98.0%`). |
| **v10 Real-Patient Multi-Cohort ($N=1{,}105$), QA-Gated Viterbi PW & Joint Mixed AS+AR (Theorems 26A–C, 27)** | (1) **100% blinded QA-gated Viterbi PW-LVOT (`164/171` matched):** `67.1%` (`110/164`) auto-accepted at $V_{\max}$ **$r=0.902$** (`0.093 m/s` MAE), VTI **$r=0.894$**, median VTI error **`8.21%`** (`17.5% → 8.21%`), worst-10% error cut `51.6% → 25.8%`, while flagging true clutter scans (`VTI r=0.534, worst-10% 75.5%`) for 2s UI review. (2) **7 SHA-256-verified real-patient hospital cohorts ($N=1{,}105$):** Berlin 80 cath (`+14.5 mmHg`, $p=1.3\times 10^{-7}$), Quito 390 CT (`83.1%` discordant severe calcium), TAVI 258 (BEV vs. SEV small annulus $p=0.0012$, post-TAVR MR `72.2%` regression), Surgical AVR 201 (mixed AS+AR $+35.8\%$, $p=0.0095$), Geometry 63 STJ (`26.7%` ELCo reclass), Exercise 32, MRI 81. (3) **Joint Mixed AS+AR (Theorems 26A–C):** Sensitivity jumps **`80.9% → 95.7%`** (`95.8%` even at hostile $\pm 10$ pp RF noise!), FP collapses **`69.6% → 4.3%`**, triaged resolved acc **`98.51%`** at `10.1%` refer (`0.76%` FN). (4) **Biplane 2D-Echo-Only (Theorem 27, Zero CT):** referral collapses **`36.8% → 28.5%`** (`0/696` pseudo-sev). (5) **Honest KE-CFD OOF skewness audit:** modest gain on 267 (`3.89 → 3.69 mmHg`) and null on 309 (`5.74 → 5.82`). | Moves into 1,105 real individual hospital patients while hitting clinical-grade zero-click PW-LVOT (`r=0.902`), `>95%` sensitive joint AS+AR grading, and zero-CT biplane collapse with full hostile-audit transparency. |
| **v12 Titanium Rebuild: Exact Conservation, 4-State Imperfect-Test Bayes, 1.6M-Patient Stress Suite & Cox Survival (Theorems 32–34)** | (1) **Exact eccentric energy conservation (Thm 32A):** $f_{\mathrm{loss,exact}} = (1-r)^2 + 2(1-\kappa)r(1-r)$ closes the three-term energy sum identically ($\max|\text{err}| = 2.2\times 10^{-16}$, fixing v11's $105.5\%$ excess). (2) **Exact 4-state imperfect-test Bayes optimality (Thm 33):** $\arg\min\{R_{\mathrm{Obs}}, R_{\mathrm{Trt}}, R_{\mathrm{Tst}}\}$ with zero ad-hoc vetoes passes the $p=0.07$ counterexample; precision-pooled continuity+gradient fusion slashes borderline ($\pm 0.05\,\mathrm{cm}^2$) Brier **$0.2489 \to 0.2134$** (`85%` of gap to `0.2071` noise floor; borderline acc **`80.4%`**). (3) **Zero causal & zero 3D-leakage unit tests:** `0/5,466` changed when future stages or 3D LVOT are set to `NaN`; pure Biplane 2D resolves **`61.9%`** discordant at **`97.3%`** acc (`0/587` PS). (4) **1.6M-patient stress suite (20 seeds × 8 scenarios):** Locked Stage-3 default (no waveform) hits **`98.00%`** acc, cuts regret **`27.3%–60.5%`** vs matched-coverage $|\ln\ELCo|$, achieves **`0/11,572`** PS across base/overlap/$\pm 5\%$ bias, and bounds coherent nonlinear delayed-opening (Thm 34A) to **`0.069%`** (`8/11,616`, CI `0.035–0.136%`). (5) **Corrected exploratory real cohorts:** Japanese TAVI Cox MACCE **HR `3.01` (`1.45–6.24`)**, ADHF **HR `5.91` (`1.67–20.95`)**, death HR `1.95` (`0.72–5.26`, inconclusive); Exercise 32 cm/s-fixed (`16/16 ≤ 0.40`); deduplicated `EchoXFlow` (`57/77` QA-auto VTI $r=\mathbf{0.882}$, err `8.74%`). | Resolves every mathematical, leakage, unit, comparator, and survival-modeling issue identified by independent 1.2M-case replication. |

---

## Visual walkthrough

Every figure below is generated directly from the verified cohort tables, Navier--Stokes ODE solutions, 10,000-patient trial, and hostile audit outputs (dark theme for GitHub viewing; matching light-theme 300-DPI figures are embedded in the [compiled PDF](paper/main.pdf) under [`figures/light/`](figures/light/)).

### 1. Unsteady Navier--Stokes inertia, exact Borda--Carnot partition, and real cath--echo validation

![Figure 1: Unsteady waveforms, Borda-Carnot partition, Ha et al. in-vitro benchmark, and Abbas 808 TAVR cath-echo](figures/dark/Fig1_unsteady_bernoulli_and_invitro.png)

**What this shows:** Panel **a** displays converged systolic pressure drops from our unsteady Navier--Stokes + Windkessel simulator: blood inertia peaks at $+16.0$\,mmHg in early systole (shifting peak catheter gradient $7.2$\,ms ahead of peak Doppler velocity) yet cancels across the full ejection pulse (mean $+0.03$\,mmHg, Theorem 1B). Panel **b** proves the exact three-way Borda--Carnot energy split ($2r(1-r) + (1-r)^2 + r^2 = 1$, Theorem 2): pressure recovery climbs monotonically to its 50\% ceiling at $r = 0.5$, explaining why expanding a valve during TAVR paradoxically amplifies relative Doppler overestimation. Panels **c--d** test these zero-parameter equations directly against real data, cutting in-vitro MAE **6.6-fold** (6.75 to 1.03 mmHg in Ha et al., `PMC5397859`) and reproducing the **2.5$\times$ post-TAVR echo-vs-cath paradox** across 808 patients (Abbas et al., `PMC8649128`).

---

### 2. Real CT LVOT ellipticity (`ValveValid`), NEDA discordance ($N=8{,}162$), and Theorem 5A

![Figure 2: ValveValid ellipticity, circular LVOT misclassification, NEDA 8162 subgroups, and Theorem 5A phase map](figures/dark/Fig2_valvevalid_ellipticity_and_neda.png)

**What this shows:** Across 229 real pre-TAVI CT patients in `ValveValid` (**a**), true annuli are elliptical (median $\varepsilon = 1.217$), causing circular 2D echo to underestimate LVOT area by 17.1\%. Purely from circular geometry (**b**), **77.3%** of true moderate valves ($\mathrm{AVA}=1.15\,\mathrm{cm}^2$) are falsely labeled severe ($<1.0\,\mathrm{cm}^2$) and **79.5%** of normal-flow patients ($\mathrm{SVI}=40$) are falsely called low-flow ($<35$). Panel **c** shows how this plays out in 8,162 real Australian patients (NEDA, `PMC8751961`): 31.4\% are discordant, and female-enriched paradoxical LFLG patients have 27\% smaller 2D LVOT areas and receive $3.1\times$ fewer valve replacements. Panel **d** maps Theorem 5A's mandatory discordant wedge: at normal flow ($250\,\mathrm{mL/s}$), $1.00\,\mathrm{cm}^2$ generates only 30.8 mmHg, so $1.00\,\mathrm{cm}^2$ and 40 mmHg are mathematically inconsistent.

---

### 3. The four physical failure regimes in a coupled Navier--Stokes + Windkessel heart

![Figure 3: Small aortic root, hypertension blunting, eccentric BAV over-correction, and LF-LG Dobutamine separation](figures/dark/Fig3_four_failure_regimes_ode.png)

**What this shows:** Four controlled physics sweeps isolate every mechanism of misclassification: (**a**) small aortic roots ($D_{\mathrm{AA}} = 2.2$\,cm) cause $4v^2$ to overestimate true invasive gradient by $+60\%$; (**b**) raising blood pressure from 113 to 178 mmHg on the *exact same severe valve* ($\mathrm{EOA}=0.75\,\mathrm{cm}^2$) blunts gradient from 45.8 down to 29.2 mmHg, hiding severe stenosis behind hypertension (Theorem 6A); (**c**) eccentric bicuspid wall-impinging jets break concentric Garcia pressure-recovery corrections by $-8.9$\,mmHg (Theorem 3A); and (**d**) rigid true-severe and compliant pseudo-severe LF-LG valves are indistinguishable at rest ($Q\approx 145\,\mathrm{mL/s}$) before diverging cleanly under Dobutamine flow augmentation (Theorem 6B).

---

### 4. The Unified Hydraulic Valve Index (UHVI) across 10,000 noise-realistic patients

![Figure 4: 10,000-patient noise-realistic diagnostic trial comparing standard echo, Garcia ELI, DI, and UHVI](figures/dark/Fig4_uhvi_diagnostic_trial_10k.png)

**What this shows:** In our 10,000-case simulation benchmark (**a**), UHVI Hybrid reaches **91.1% ordinary accuracy** (AUROC **0.973**), with ablation showing 3D LVOT geometry + aligned threshold (`89.0%`) and fixed $\kappa=0.90$ recovery (`90.8%`) drive most of the overall gain while eccentric $\kappa$ adds `+0.35 pp` overall and **`+1.58 pp` in bicuspid valves** (halving BAV false negatives `18.8% -> 10.8%`). Simulated catheter gradient MAE drops **4.2-fold** overall (`6.60 -> 1.58 mmHg`) and **5.9-fold** in small roots (**b**), and matched any-either disagreement drops `65.8% -> 12.1%` (**c**); wiring the mandatory low-flow / low-gradient safety referral gate eliminates all `165–180/696` silent pseudo-severe escapes (**0/696** unflagged, two-stage accuracy **92.8%**).

---

### 5. Round-1 six-attack adversarial audit and hard clinical boundaries

![Figure 5: ELCo singularity noise explosion, excluded blind scalar scaling, BAV misses, resting LF-LG impossibility, and catheter distance error](figures/dark/Fig5_hostile_audit_and_boundaries.png)

**What this shows:** Every failure mode was audited deliberately: (**a**) naive ELCo measurement noise explodes to **52.8% CV** at $r=0.65$, whereas our singularity-guarded damped ELCo caps CV at **10.1%** and diameter-immune DI holds **5.3%** (Theorem 7); (**b**) blindly multiplying 2D LVOT area by the cohort mean ($1.214$) misses **10.5%** of severe patients on circular annuli (**excluded**), while eccentricity-damped UHVI halves concentric Garcia's dangerous BAV false-negative rate from **25.7% to 11.9%**; (**c**) resting single-flow mean echo sits at random chance (AUROC **0.495**) separating matched pseudo-severe vs.\ true-severe LF-LG valves until 2-flow Dobutamine jumps to **0.984**; and (**d**) even gold-standard invasive catheterization overestimates net pressure drop by **+10% to +24%** in BAV when parked $<75$\,mm downstream of the valve (Fernandes 2023).

---

### 6. Validation on 309 real patient-specific 3D CT-CFD cases & intra-beat compliance (Theorem 8)

![Figure 6: Validation on 309 real patient-specific 3D CT-CFD cases (103 AS patients) and intra-beat compliance audit](figures/dark/Fig6_v2_real309_cfd_and_intrabeat.png)

**What this shows:** Across **309 Charité Berlin 3D CT-CFD simulations (103 AS anatomies, Figshare `19478117`)**, patient-grouped 5-fold OOF UHVI cuts net gradient MAE vs.\ simplified Bernoulli (`13.52 mmHg`) to **`1.27 mmHg`** (consistent $R/(BS)$ $\hat{\kappa}_S=0.6605$, cluster CI `1.01–1.60`) and **`1.50 mmHg`** ($\hat{\kappa}_T=0.726$, **a--b**), retaining a **2.88-fold** advantage (`13.00 -> 4.52 mmHg`) under corrected squared 4% velocity noise. Panel **c** tests Theorem 8 (`IB-OCI`) inside coupled ODEs. Panel **d** plots the 3D recovery-distance distribution within the 25--110\,mm search window (pooled median **102.5 mm**, `127/309` within 2\,mm of the 110\,mm cap; dashed line shows Fernandes et al.'s $n=10$ high-velocity BAV subgroup mean `104.1 mm`; full BAV cohort mean `78.8 mm`).

---

### 7. Post-TAVR prosthesis solver, series energy split, and non-circular allometric indexing (Theorems 9--11)

![Figure 7: Post-TAVR SAPIEN vs Evolut pressure-recovery solver, pre-TAVR valve-vs-aorta energy split, and non-circular allometric indexing](figures/dark/Fig7_v2_posttavr_energy_and_allometric.png)

**What this shows:** Panel **a** applies Theorem 10 to SMART-matched small annuli ($\le 430\,\mathrm{mm}^2$): STJ pressure recovery produces a $1.85\times$ BEV echo/cath ratio (15.6 vs.\ 8.4 mmHg) and cuts echo-defined severe BEV prosthesis--patient mismatch **9.9-fold** (9.9\% to 1.0\%). Panel **b** applies Theorem 9: pre-TAVR valvular energy share $\Phi_v$ stratifies acute post-TAVR systolic pressure surges ($+13.9$ vs.\ $+1.7$\,mmHg, buffered under 15\% baroreflex vasodilation) and stroke-volume rescue ($+11.2\%$ vs.\ $+2.7\%$). Panels **c--d** test Theorem 11 non-circularly across 8,000 patients against independent metabolic cardiac-output truth: **Allometric-Metabolic UHVI** reaches **87.0%** overall accuracy while slashing Class II/III obesity false positives from **73.4% (BSA) to 0.3%** and petite-woman false positives from **48.3% to 1.4%**.

---

### 8. Real 309-case 3D wall shear stress (`UHVI-WSS`) & 2nd-order FSI leaflet hysteresis (Theorems 12--13)

![Figure 8: 309 real 3D CT-CFD wall shear stress (UHVI-WSS) and 2nd-order FSI leaflet hysteresis cancellation](figures/dark/Fig8_v3_real309_wss_and_fsi_hysteresis.png)

**What this shows:** Across all **309 real patient-specific 3D CT-CFD aortas (103 Charité Berlin AS patients)**—every single one below the 45 mm surgical dilation cutoff, yet 40.5\% exceeding 30 Pa—laminar Poiseuille pipe theory fails by 30.99 Pa while patient-grouped OOF **`UHVI-WSS`** tracks true 3D Navier--Stokes peak wall shear stress with **MAE 5.79 Pa** ($r=0.924$, $\rho=0.938$, **a**). Panel **b** proves surgical diameter is a **0.484 coin flip** for extreme shear, whereas `UHVI-WSS` achieves **AUROC 0.963** (**0.959** under clinical echo noise, Theorem 12). Panels **c--d** test 2nd-order FSI leaflet inertia and viscous damping (Theorem 13): symmetric upstroke--downstroke averaging (`Sym-IB-OCI`) cancels opposite-sign viscous lag cleanly ($+1.2\%$ rigid vs.\ $+18.9\%$ heavy-lag flexible) and holds **AUROC 0.991** under 5-beat breath-hold ECG alignment (Attack #15).

---

### 9. Weissler coronary ischemia (`UHVI-SEVR`) & tandem AS + dynamic SAM ("suicide LV") solver (Theorems 14--15)

![Figure 9: Weissler diastolic-collapse coronary ischemia (UHVI-SEVR) and Venturi tandem AS + dynamic SAM suicide LV solver](figures/dark/Fig9_v3_coronary_sevr_and_suicide_lv.png)

**What this shows:** Panel **a** maps Buckberg Subendocardial Viability Ratio ($\mathrm{SEVR} = \mathrm{DPTI}/\mathrm{SPTI}$) under physiological Weissler systolic-time scaling, showing monotonic diastolic compression toward ischemic collapse ($<0.50$) during tachycardia in severe AS. Panel **b** confirms Theorem 14 (Attack #16): simplified $4v^2$ artificially depresses SEVR by $-0.054$ to $-0.134$, whereas **`UHVI-SEVR`** tracks invasive SEVR within **$\le 0.010$**. Panels **c--d** solve tandem AS + dynamic SAM (Theorem 15, Attack #17B): removing the fixed valve surges early-systolic flow ($347 \to 647$\,mL/s) and locks a **41.2 mmHg** dynamic Venturi SAM gradient that preload + $\beta$-blockade + phenylephrine abolishes by **99.3%** ($0.3$\,mmHg); resting CW-only `EL-SAR` is blinded by the fixed valve (**0.540**, excluded), whereas **subvalvular PW LVOT velocity reaches AUROC 0.943**.

---

### 10. Real clinical ultrasound machine pixel validation (`EchoXFlow`: 209 hospital exams, 311 traces, 1,905 beats)

![Figure 10: Real clinical ultrasound machine pixel validation on EchoXFlow across 209 exhaustive hospital exams](figures/dark/Fig10_v4_echoxflow_real_ultrasound_validation.png)

**What this shows:** Panel **a** overlays a human cardiologist manual polyline (`3.27 m/s`, discordant severe AS `AVA 0.82 cm²`) and our automated raw-pixel edge-tracer directly on native beamspace scanner pixels from Akershus University Hospital (`EchoXFlow`). Panel **b** evaluates strict 5-fold patient-disjoint OOF raw-pixel tracing against all **311 cardiologist manual polylines** (CW AV VTI $r=0.984$, median error 5.1\%; PW LVOT $r=0.915$) and real-patient paired **`UHVI` net gradient** (MAE **1.36 mmHg**, median **0.62 mmHg**, $r=0.971$). Panel **c** documents our honest **Hostile Audit #20 catch**: on routine non-simultaneous clinical scans (median 65.5 ms ET mismatch across 1,905 real beats), `Sym-IB-OCI` is confounded by PW-vs-CW peak-timing asymmetry ($\rho=-0.549$, $p=0.00053$). Panel **d** bootstraps all 311 real `EchoXFlow` speckle residual curves + empirical respiratory CV into the 2nd-order FSI LF-LG benchmark, proving routine 1-beat R-wave fails (**0.833**) while 5-beat breath-hold $\tau$-aligned (**0.982**) and 5-beat simultaneous dual-gate (**0.988**) clear the real-scanner noise floor.

---

### 11. Breaking the 65.5 ms non-simultaneous wall: phase-invariant `Q-OCI` & `MPR-OCI` (Theorem 16)

![Figure 11: Phase-invariant Q-OCI and MPR-OCI eliminating the 65.5 ms non-simultaneous confounder on routine free-breathing and AFib scans](figures/dark/Fig11_v5_phase_invariant_qoci_mproci.png)

**What this shows:** Panel **a** subjects the coupled 2nd-order FSI leaflet ODE to combined distortion; exact invariance (`0.000%`) holds strictly for clock shift, uniform time stretch, and amplitude scaling (non-uniform peak-warp drift is `1.6–4.9%`, and **full-beat peak-normalized `MPR-OCI`** [Theorem 16C] is the provably sign-preserving metric surviving counterexamples that flip trimmed `Q-OCI`/`Core MPR-OCI` negative). Panel **b** shows the 36 paired `EchoXFlow` exams ($\rho=-0.074$, 20,000-resample 95% CI `-0.439` to `+0.307`) and `3.96–3.97%` beat-to-beat fill-factor CV across 209 sampled exams. Panel **c** shows simulated free-breathing and AFib AUROC under independent tracing residuals (`0.923` 3-beat, `0.959` 5-beat, `0.962` AFib; dropping to `0.798–0.826` under persistent within-exam tracing bias). Panel **d** documents Attack #22's exclusion of double-envelope CW inner-ridge tracing.

---

### 12. Dual-valve severe AS + mitral regurgitation & silent 3-leaflet post-TAVR HALT (Theorems 17--18)

![Figure 12: Dual-valve AS+MR virtual TAVR unloading (Theorem 17) and 3-leaflet FSI silent post-TAVR HALT detection (Theorem 18)](figures/dark/Fig12_v6_track_a_dual_valve_and_halt.png)

**What this shows:** Panel **a** separates **isolated TAVR at fixed pulmonary venous pressure (`46.7 -> 36.1 mL`, `-22.7%`, not `<30 mL` alone)** from **combined TAVR + preload drop (`28.8 mL`, `-38.3%`)**, organic/MAC square-root ceiling (`69.6 -> 61.5 mL`, `-11.6%`), and hypertensive blunting (`65.4 -> 59.5 mL`, `-9.0%`). Panel **b** evaluates **`UHVI-MR`** in the 2,000-draw persistence model (AUROC `0.918` vs.\ `0.812` EROA alone; drops to `0.818` when permuting the assumed CT rigidity proxy). Panel **c** runs a 9-state 3-leaflet FSI post-TAVR valve (Theorem 18): silent 1-leaflet HALT keeps echo MG `<20 mmHg` (`18.3 mmHg`) while mean net static $\Delta P$ rises `5.7 -> 10.9 mmHg` (fixed $\kappa=0.90$) and `12.2 mmHg` ($\kappa=0.62$). Panel **d** evaluates Attacks #26--#28 & #34: at matched 95% specificity, high-flow false positives are `19.8%` ($\Delta\mathrm{MG}$), `3.67%` ($\Delta\mathrm{DI}$), and `3.39%` (combined); under shared-trace lognormal covariance, sensitivity moves from `89.2%` to `73.2%` (AUROC `0.940`, tied with $\Delta\mathrm{DI}$ alone).

---

### 13. v8 Lockdown: Closed-loop AS+MR (Theorem 20), zero-pressure KE CFD, blinded EchoXFlow & measured hospital covariance

![Figure 13: v8 Lockdown closed-loop AS+MR, zero-pressure KE CFD, 100% blinded EchoXFlow tracing and real-hospital measured error covariance](figures/dark/Fig13_v8_closed_loop_ke_and_blinded_echo.png)

**What this shows:** Panel **a** runs a 7-compartment volume-conserving closed-loop cardiopulmonary circulation ($\max|\Delta V|<10^{-11}$\,mL, zero hand-tuning of $P_{\mathrm{pv}}$, Theorem 20): opening ONLY the aortic valve shifts `+17.6 mL` out of the pulmonary veins ($P_{\mathrm{pv}} -1.25$\,mmHg) and drops functional MR **`-41.3%` (`40.4 -> 23.7 mL`)** autonomously below 30\,mL, while organic/MAC MR persists (`-13.6%`, `61.7 mL`) and hypertensive functional MR requires BP control (`-58.5%`, `26.7 mL`). Panel **b** evaluates strictly zero-pressure velocity-only (`KE[J/m³]`) predictions on 309/267 Charité CFD runs ($r=0.985$, MAE `4.04–5.59 mmHg`) alongside true maximum ascending diameter $D_{\max,\mathrm{AAo}}$ (`98.1% < 45 mm`, WSS AUROC `0.487/0.505`). Panel **c** reports 100% blinded window-free `EchoXFlow` tracing (`140/140` CW VTI $r=0.976$, `168/171` PW) and directly measures real-hospital within-exam tracing **ICC = `0.616`**, pinning full-beat `MPR-OCI` 5-beat AUROC at **`0.900`**. Panel **d** plugs the directly measured real-hospital shared-trace covariance ($n=30$ paired exams, $\rho(\ln\mathrm{DI},\ln Q)=+0.984$) into the HALT benchmark, proving single-metric longitudinal **$\Delta\mathrm{DI}$ alone (`AUROC 0.941`)** ties combined `UHVI-HALT` (`0.943`) without double-counting shared PW trace noise.

### 14. v9 Referral Collapse (Theorems 21–25): Cutting External Referrals from 77.62% to 19.29% with Zero Silent Pseudo-Severe Surgery

![Figure 14: v9 physics-grounded multi-tier referral collapse, Pareto frontier, and 8-attack hostile audit](figures/dark/fig14_v9_referral_collapse_and_pareto.png)

**What this shows:** Panel **a** tracks the sequential collapse of external Dobutamine/CT referral rates across the exact 10,000-patient trial: from **77.62%** (v7 baseline) down to **29.27%** (Tier 1 pure resting physics via Theorems 21–23, improving resolved accuracy `94.1% → 98.4%`), **24.70%** (+ same-exam 2-window repeat, Theorem 24), **19.29%** (+ zero-drug 1-minute bedside passive leg raise, Theorem 25, **`0/696` silent pseudo-severe**, `98.0%` resolved accuracy), and **16.62%** (+ real-hospital-ICC `MPR-OCI`), alongside the zero-CT 2D-Echo-Only pathway (`36.8%`). Panel **b** maps the continuous Safety–Referral Pareto frontier proving strict Pareto dominance over v7 across every uncertainty margin $z \in [0.5, 2.0]$. Panel **c** verifies all 8 hostile attacks (extreme OOD compliance $\alpha \le 0.50$, $16^\circ$ BAV misalignment, poor 35% PLR responsiveness, worst-case $\mathrm{ICC}=1.0$, $\mathrm{EOA}<0.90$ ground truth, and classical HFrEF), plus **13.3% referral / 100.0% resolved accuracy (`0` FN/FP)** on real Charité 309-patient CFD and **94.4% → 16.7%** referral collapse on real Akershus 36-exam `EchoXFlow`.

### 15. v10 Real-Patient Multi-Cohort ($N = 1{,}105$), Blinded Viterbi PW-LVOT, Mixed AS+AR (Theorem 26) & Biplane 2D-Echo-Only Collapse (Theorem 27)

![Figure 15: v10 blinded Viterbi PW-LVOT, 7 real-patient hospital cohorts (N=1,105), mixed AS+AR de-loading, and biplane 2D collapse](figures/dark/fig15_v10_real_patients_viterbi_and_asar.png)

**What this shows:** Panel **a** benchmarks 100% blinded QA-gated Modal-Ridge Viterbi PW-LVOT tracing across 164/171 Akershus hospital scans: the `67.1%` (`n=110`) zero-click QA auto-accepted scans hit $V_{\max}$ **$r=0.902$** (`0.093 m/s` MAE), VTI **$r=0.894$**, median VTI error **`8.21%`**, and worst-10% error **`25.8%`**, while automatically flagging the noisy clutter tail (`VTI r=0.534, worst-10% 75.5%`) for 2-second UI review. Panel **b** summarizes direct individual-patient validations across seven SHA-256-verified hospital cohorts ($N=1{,}105$): Berlin 80 invasive cath (`80.0%` Echo overestimation, `+14.5 mmHg`, $p=1.3\times 10^{-7}$), Quito 390 CT (`83.1%` discordant severe calcium), TAVI 258 (small-annulus BEV vs. SEV `16.0% vs 7.1% ≥20 mmHg`, $p=0.0012$; post-TAVR MR `72.2%` regression), Surgery 201 (mixed AS+AR $+35.8\%$ flow-squared gradient inflation, $p=0.0095$), and Geometry 63 (`26.7%` ELCo reclassification). Panel **c** shows Joint Mixed AS+AR sensitivity jumping **`80.9% → 95.7%`** (`95.8%` even under hostile $\pm 10$ pp RF noise, FP **`69.6% → 4.3%`**, triaged **`98.5%`** resolved accuracy at `10.1%` referral), biplane 2D-Echo-Only zero-CT referral collapse (`36.8% → 28.5%`, `0/696` pseudo-severe), and the honest zero-pressure `KE`-CFD skewness OOF audit.

### 16. v11 Discordant Grading Lockdown ($N = 5{,}466$): Exact 4-Regime Identifiability, Real-Patient Outcomes & 4-State Bayes Regret (Theorems 28–31)

![Figure 16: v11 discordant grading lockdown, real-patient clinical outcomes, and exact 4-regime mathematical identifiability limits](figures/dark/fig16_v11_discordant_identifiability_and_real_burden.png)

**What this shows:** Initial v11 discordant subgroup analysis (`N=5,466`), real-hospital outcome exploration, and the 385-trace `EchoXFlow` manual CW baseline-truncation discovery (`0/162` full-foot; superseded for policy/survival evaluation by the strict causal, exact-conservation, 1.6M-patient v12 Titanium Rebuild in Figure 17).

### 17. v12 Titanium Rebuild: Exact Conservation, 4-State Bayes Optimality, 1.6M-Patient Stress Suite & Exploratory Cox Survival (Theorems 32–34)

![Figure 17: v12 Titanium Rebuild exact conservation, borderline Brier collapse, 1.6M-patient multi-seed stress suite, and exploratory Cox survival](figures/dark/fig17_v12_titanium_rebuild_and_1M_stress.png)

**What this shows:** Panel **a** proves exact eccentric energy conservation ($\max|\text{err}|=2.2\times 10^{-16}$, Theorem 32A), zero causal/3D leakage (`0/5,466`), and precision-pooled borderline (`±0.05 cm²`) Brier collapse from **`0.2489 → 0.2134`** (closing `85%` of the gap to the `0.2071` theoretical noise floor; borderline accuracy **`80.4%`**). Panel **b** evaluates **1.6 million synthetic patients (20 independent seeds × 8 scenarios)**: locked Stage-3 exact 4-state Bayes (Theorem 33, zero unvalidated waveform) cuts clinical regret **`27%–60%`** below the matched-coverage $|\ln\ELCo|$ baseline, yields **`0/11,572`** pseudo-severe errors across baseline, overlapping slopes, and $\pm 5\%$ LVOT bias, and bounds coherent nonlinear delayed-opening (Theorem 34A) to **`0.069%`** (`8/11,616`, Wilson 95% CI `0.035–0.136%`). Panel **c** reports exploratory multivariable Cox survival in Japanese TAVI (`PMC7895360`, $N=256$, Efron ties): composite MACCE **adjusted HR `3.01` (`1.45–6.24`, $p=0.0031$)**, ADHF **adjusted HR `5.91` (`1.67–20.95`, $p=0.0059$)**, all-cause death **HR `1.95` (`0.72–5.26`, inconclusive)**, alongside deduplicated `EchoXFlow` (`57/77` QA-auto VTI $r=\mathbf{0.882}$, err `8.74%`), cm/s-corrected Exercise 32 (`16/16 ≤ 0.40`), and Surgery 188 paired bootstrap CIs.

---

## Replaying the checks

Start inside `studies/cardiovascular-science/valvular-hemodynamics/aortic-stenosis-hemodynamics/`.

```sh
# 1. Verify all 34 mathematical theorem groups (59 declarations) in Lean 4:
elan run leanprover/lean4:v4.36.0 lean formal/AorticStenosisFluidTheorems.lean

# 2. Replay all portable analyses, bundled-safe 309-CFD/WSS, ODEs, figures & v7 audit suite:
python3 -m venv .venv
.venv/bin/python -m pip install numpy scipy pandas scikit-learn matplotlib openpyxl xlrd h5py hdf5plugin
.venv/bin/python scripts/01_real_cohorts_and_valvevalid_analysis.py
.venv/bin/python scripts/02_pulsatile_valve_windkessel_simulator.py
.venv/bin/python scripts/03_physics_corrected_index_and_diagnostic_trial.py
.venv/bin/python scripts/04_hostile_professor_audit_and_remediation.py
.venv/bin/python scripts/05_make_deepmind_light_dark_figures.py --root . --out figures
.venv/bin/python scripts/06_v2_real_cfd_and_five_extensions.py
.venv/bin/python scripts/07_v2_hostile_audit2_and_refinements.py
.venv/bin/python scripts/08_make_v2_figures_6_and_7.py
.venv/bin/python scripts/09_v3_four_unsolved_frontiers.py
.venv/bin/python scripts/10_v3_hostile_audit3_and_remediations.py
.venv/bin/python scripts/11_v3_suicide_lv_venturi_remediation.py
.venv/bin/python scripts/12_make_v3_figures_8_and_9.py
.venv/bin/python scripts/16_phase_invariant_qoci_mproci_and_double_envelope.py
.venv/bin/python scripts/17_hostile_audit5_phase_invariant_and_fig11.py
.venv/bin/python scripts/18_track_a_dual_valve_and_halt_labs.py
.venv/bin/python scripts/19_make_v6_figure12_track_a.py
.venv/bin/python scripts/20_v7_audit_remediation_suite.py
.venv/bin/python scripts/21_v8_closed_loop_ke_cfd_and_blinded_echoxflow.py
.venv/bin/python scripts/22_make_v8_figure13_lockdown.py
.venv/bin/python scripts/23_v9_referral_collapse_and_hostile_audit.py
.venv/bin/python scripts/24_make_v9_figure14_referral_collapse.py
.venv/bin/python scripts/25_v10_viterbi_blinded_pw_lvot.py
.venv/bin/python scripts/26_v10_ke_cfd_skewness_and_as_ar_ode.py
.venv/bin/python scripts/27_v10_seven_real_patient_cohorts_audit.py
.venv/bin/python scripts/28_make_v10_figure15.py
.venv/bin/python scripts/29_v11_discordant_identifiability_and_real_burden.py
.venv/bin/python scripts/30_make_v11_figure16.py
.venv/bin/python scripts/31_v12_titanium_rebuild_and_1M_audit.py
.venv/bin/python scripts/32_make_v12_figure17.py

# Optional raw EchoXFlow HDF5 harvest (requires zeahub/echoxflow metadata CSVs):
# .venv/bin/python scripts/13_echoxflow_real_doppler_harvest.py
# .venv/bin/python scripts/14_real_echo_pixel_tracing_uhvi_and_symiboci.py
# .venv/bin/python scripts/15_make_v4_figure10_echoxflow.py

# 3. Verify cryptographic SHA-256 integrity & recompile PDF:
shasum -a 256 -c SHA256SUMS.txt
(cd paper && tectonic main.tex)
```

---

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

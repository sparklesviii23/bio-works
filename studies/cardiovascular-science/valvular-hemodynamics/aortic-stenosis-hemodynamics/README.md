# The non-invasive hemodynamics misclassification paradox in severe aortic stenosis and low-flow states

[Bio Works](../../../../README.md#study-index)　✦　[Visual walkthrough](#visual-walkthrough)　✦　[Replaying the checks](#replaying-the-checks)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei** · December 2026 · draft

**[Research paper · 43 pages (PDF)](paper/main.pdf)** · [LaTeX source](paper/main.tex) · [Lean 4 proofs](formal/AorticStenosisFluidTheorems.lean) · [Scripts](scripts/) · [Audit logs](audit/) · [SHA-256 manifest](SHA256SUMS.txt)

---

**Between 30% and 46% of patients evaluated for severe aortic stenosis have discordant echocardiography reports: an aortic valve area below 1.0 cm² paired with a mean pressure gradient below 40 mmHg.** This contradiction delays or distorts transcatheter and surgical valve replacement (TAVR/SAVR) decisions, disproportionately affecting women and low-flow patients.

Rather than patching equation failures with empirical cutpoint workarounds, this study solves the underlying fluid-mechanics inverse problem from first principles. **Eighteen mathematical theorems (29 statements)** are machine-checked in Lean 4 with zero placeholders, coupled to an unsteady Navier--Stokes, 2nd-order / 3-leaflet FSI, dual-valve AS+MR, Weissler coronary viability, Venturi dynamic SAM, and 3-element Windkessel cardiovascular simulator, and evaluated against six real open-access cohorts and 3D CFD / native ultrasound datasets totaling over 9,800 patients, 309 patient-specific 3D CFD flows, and 1,905 real ECG-gated clinical Doppler heartbeats (`ValveValid` $N=402$ pre-TAVI CT, Charité Berlin Figshare `19478117` $N=103$ real AS patients / 309 3D CFD cases, Akershus University Hospital `EchoXFlow` $N=209$ exhaustive triple-paired hospital exams / 311 cardiologist manual Doppler traces, Ha et al.\ 4D-Flow MRI, Abbas et al.\ $N=808$ paired simultaneous catheterization vs.\ echo, and NEDA $N=8{,}162$ severe AS patients), anchored to AMTRAC ($N=7{,}303$), Cortés ($N=1{,}110$), SMART, Evolut Low Risk CT, Vollema, and Pache cohorts. **Twenty-nine adversarial attacks across six audit rounds** are documented transparently.

## Key findings at a glance

| Question | Core result | Verification |
| :--- | :--- | :--- |
| Does UHVI hold on real patient-specific 3D Navier--Stokes flows? | Across **309 real 3D CT-CFD cases (103 Charité Berlin AS patients, Figshare `19478117`)**, patient-grouped OOF eccentricity-damped UHVI ($\hat{\kappa}=0.726$) cuts net gradient MAE **9.0-fold** ($13.52 \to 1.50$\,mmHg [95\% CI 1.25--1.78]; $r=0.9988$; 98.4\% accuracy, 0.0\% false severe) vs.\ simplified Bernoulli ($4v^2$), and **4.3-fold** even under superimposed clinical echo noise. | Replicates a **102.5\,mm** median 3D pressure-recovery distance (matching Fernandes 104\,mm) and within-patient flow exponent $\beta=1.917$. |
| Why does simplified Bernoulli ($4v^2$) overestimate invasive gradients? | Drops proximal kinetic energy ($1 - \mathrm{DI}^2$) and Borda--Carnot pressure recovery $2r(1-r)$, peaking at **50%** at $r = \mathrm{EOA}/A_A = 1/2$ (Theorems 1--2). Unsteady inertia adds $+16$\,mmHg in early systole but cancels over the mean ($+0.03$\,mmHg). | Cuts in-vitro MAE **6.6-fold** ($6.75 \to 1.03$\,mmHg, `PMC5397859`) and reproduces the **$2.5\times$ post-TAVR overestimation paradox** in 808 paired cath--echo patients (`PMC8649128`). |
| Why does 2D echo continuity overcall severe AS and "low-flow"? | Real annuli are elliptical (median $\varepsilon = 1.217$ in 229 real `ValveValid` CT patients; **1.238** in SMART $\le 430\,\mathrm{mm}^2$ small annuli). Circular 2D LVOT assumptions underestimate area by **17.1%** (**19.3%** in small annuli; Theorem 4A), falsely labeling **77.3%** of moderate $\mathrm{AVA}=1.15\,\mathrm{cm}^2$ valves as severe. | Direct CT surface validation ($n=197$): ellipse matches CT planimetry within **2.35%** median error vs.\ $-14.9\%$ circular bias. |
| Why do normal-flow guidelines contradict themselves? | At normal systolic flow $Q = 250\,\mathrm{mL/s}$, $\mathrm{AVA} = 1.00\,\mathrm{cm}^2$ produces only **30.8 mmHg** (not 40 mmHg), creating a mathematically mandatory discordant wedge $[0.88, 1.00]\,\mathrm{cm}^2$ (Theorem 5A). | Directly explains NEDA's 31.4% discordance ($2{,}561/8{,}162$ patients; PLFLG $-27\%$ LVOT area & $3.1\times$ lower AVR). |
| Can intra-beat pulsatile dynamics break Theorem 6B at rest? | While resting *mean* flow is blind to pseudo-severe LF-LG AS (AUROC 0.495, Theorem 6B), instantaneous within-beat compliance (`IB-OCI`, Theorem 8) separates rigid ($0.0\%$) from compliant ($+135.8\%$) valves in coupled ODEs (**AUROC 0.989** with 5-beat mid-band alignment vs.\ CW-only AT/ET 0.60). | Benchmarked against Cleveland Clinic `PMC12810529` ($N=866$); framed explicitly as a theoretical hypothesis for simultaneous dual-Doppler trials. |
| Why do post-TAVR BEV and SEV valves diverge more on echo than clinically? | In SMART-matched small annuli ($\le 430\,\mathrm{mm}^2$), STJ pressure recovery drives a $1.85\times$ BEV echo/cath gap ($15.6$ vs.\ $8.4$\,mmHg) and causes echo to overcall severe BEV PPM **9.9-fold** ($9.9\% \to 1.0\%$ after STJ PR correction; Theorem 10). | Reconciles SMART *NEJM* 2024 (32.2\% vs.\ 3.2\% echo $\ge 20$\,mmHg yet 10.6\% vs.\ 9.4\% noninferior 12-month events) and van den Dorpel 2025. |
| Can pre-TAVR physics predict post-TAVR blood pressure surge & EF recovery? | Pre-TAVR valvular energy share $\Phi_v = \Delta P_{\mathrm{net}}/(\mathrm{MAP}+\Delta P_{\mathrm{net}})$ (Theorem 9) separates pure valvular hypertrophied AS ($\Phi_v=37.7\%$: $+13.9$\,mmHg $\Delta$SBP, $+3.0$\,pp LVEF) from stiff-aorta weak-LV patients ($\Phi_v=8.1\%$: $+1.7$\,mmHg, $+0.7$\,pp LVEF). | Stress-tested across 0\%, 15\%, and 25\% baroreflex vasodilation (Attack #10), matching Perlman, Yotti, and Lindman/PARTNER phenotypes. |
| How do we fix obesity and petite-woman indexing bias? | Raw BSA indexing inflates false-positive severe AS to **73.4%** in Class II/III obesity and **48.3%** in petite women (Theorem 11). Non-circular **Allometric-Metabolic UHVI** ($H_{\mathrm{eff}}^2$) achieves **87.0%** overall accuracy and slashes obesity FP to **0.3%** and petite-woman FP to **1.4%**. | Evaluated non-circularly against independent metabolic cardiac-output truth across 8,000 patients (Attack #11). |
| Can routine echo detect extreme 3D aortic wall shear stress in non-dilated aortas? | Across all **309 real 3D CT-CFD aortas** (100\% non-dilated $<45$\,mm, yet 40.5\% $>30$\,Pa), surgical diameter is a **0.484 coin flip** and laminar Poiseuille has 30.99\,Pa MAE. Patient-grouped OOF **`UHVI-WSS`** reaches **MAE 5.79\,Pa** ($r=0.924$, $\rho=0.938$) and **AUROC 0.963** (**0.959** under clinical noise; Theorem 12). | Directly validated out-of-fold on 103 real Charité Berlin AS patients (Figshare `19478117`; Attack #14). |
| Does real 2nd-order leaflet inertia/viscous lag break resting `IB-OCI`? | Viscous damping biases upstroke high ($+23.8\%$) and downstroke low ($+14.4\%$), but symmetric averaging (**`Sym-IB-OCI`**, Theorem 13) cancels viscous lag cleanly ($+1.2\%$ rigid vs.\ $+18.9\%$ heavy-lag flexible) and holds **AUROC 0.991** under 5-beat breath-hold ECG alignment (Attack #15). | Single-beat non-simultaneous drops to 0.889 under $\pm 5\%$ respiratory drift; 5-beat breath-hold restores 0.991. |
| Why do asymptomatic severe AS patients suffer silent coronary ischemia & how does $4v^2$ distort risk? | Weissler diastolic-collapse engine reproduces Buckberg $\mathrm{SEVR} = \mathrm{DPTI}/\mathrm{SPTI}$ dropping from **1.799** (mild) to **0.482** (critical + tachycardia, $<0.50$ ischemic). Simplified $4v^2$ biases SEVR low by **$-0.054$ to $-0.134$** (Theorem 14), while **`UHVI-SEVR`** tracks invasive SEVR within **$\le 0.010$**. | Pass-1 fixed-duty-cycle elastance was audited and excluded (Attack #16); replaced with physiological Weissler $T_{\mathrm{sys}}$. |
| Can echo predict post-TAVR "suicide LV" (tandem AS + dynamic SAM) and how is it rescued? | Removing the fixed valve surges early-systolic flow ($347 \to 647$\,mL/s, Theorem 15), locking **41.2\,mmHg** dynamic Venturi SAM. Resting CW Doppler is blinded (**`EL-SAR` AUROC 0.540**, excluded), whereas **subvalvular PW LVOT velocity reaches AUROC 0.943**, and preload + $\beta$-blocker + phenylephrine abolishes SAM by **99.3%** ($41.2 \to 0.3$\,mmHg). | Audited across Pass-1 cavity bug & CW blinding (Attacks #17 & #17B) with $+6\%$ Doppler noise. |
| Do automated edge-tracing, `UHVI`, and `Sym-IB-OCI` survive real hospital ultrasound pixels? | Across all **209 exhaustive triple-paired hospital exams in `EchoXFlow` (311 cardiologist manual polylines, 1,905 real beats)**, 5-fold patient-disjoint OOF pixel tracing reproduces CW AV VTI ($r=0.984$, median error 5.1\%, MG MAE 1.22\,mmHg), PW LVOT $V_{\max}$ ($r=0.909$, MAE 0.086\,m/s), and real-patient **`UHVI` net gradient (MAE 1.36\,mmHg, median 0.62\,mmHg, $r=0.971$)**. | **Honest Audit #20 catch:** routine non-simultaneous scans suffer 65.5\,ms ET mismatch & $\Delta(\mathrm{AT/ET})$ confounding ($\rho=-0.549$, $p=0.00053$). |
| How do we completely bypass the 65.5\,ms non-simultaneous wall on routine free-breathing scans? | Replacing clock-time division with phase-invariant **`Q-OCI`** (quantile optimal transport) and **`MPR-OCI`** ($\mathcal{F}_{\mathrm{CW}}/\mathcal{F}_{\mathrm{PW}}-1$, Theorem 16) eliminates $\Delta(\mathrm{AT/ET})$ confounding across all 36 real hospital patients ($\rho=-0.074$, $p=0.666$, SD halved to **5.6%**), achieves **3.96%–3.97%** fill-factor CV across 209 exams, and jumps free-breathing non-simultaneous FSI AUROC to **0.923** (3-beat), **0.959** (5-beat), and **0.962** in AFib ($\pm 25\%$ SV swing) with **zero breath-hold or dual-gate hardware**. | Same-beat double-envelope CW (`DE-OCI`) honestly failed (`MAE 0.615 m/s`, `r=0.206`, Attack #22) and was excluded. |
| In dual-valve severe AS + mitral regurgitation, whose MR auto-cures after TAVR vs.\ needs mitral repair? | Coupled dual-valve ODE proves the square-root unloading ceiling in organic/MAC MR (**$-14.7\%$** RVol, persists) vs.\ normotensive functional MR (**$-38.3\%$**, regresses) and stiff-aorta hypertension blunting (**$-11.9\%$**, rescued to **$-53.5\%$** by BP control; Theorem 17). Pre-TAVR **`UHVI-MR`** reaches **AUROC 0.918** vs.\ EROA alone (`0.812`, Attack #25). | Anchored to AMTRAC ($N=7{,}303$), Cortés ($N=1{,}110$), Bedogni ($N=1{,}007$), and Chakravarty ($N=8{,}927$); atrial AFib MR persistence (`79.2%`) flagged explicitly. |
| Can zero-radiation echo catch silent early post-TAVR valve clotting (HALT) *before* MG hits 20 mmHg? | 9-state 3-leaflet FSI ODE proves why 1-leaflet HALT stays silent below 20\,mmHg (`12.8 -> 18.3 mmHg`, sensitivity **21.5%**) while eccentric jet loss **doubles true net energy loss (`5.7 -> 12.2 mmHg`)** (Theorem 18). Under hostile inter-visit noise, discharge-anchored flow-immune **`UHVI-HALT`** achieves **AUROC 0.979** (**91.0% sensitivity at 95% specificity**) and slashes high-flow anemia false positives **13-fold (`44.9% -> 3.4%`)**. | Single-visit cross-sectional `MPR-OCI` (`0.668`, Attack #26) and naive $\Delta\mathrm{MG}$ (`44.9%` high-flow FP, Attack #28) both honestly excluded; anchored to Vollema, Pache, and Evolut Low Risk 4D-CT. |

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

**What this shows:** Grounded in real `ValveValid` ellipticity, NEDA flow states, and realistic clinical ultrasound noise, UHVI Hybrid achieves **91.1% balanced accuracy** (AUROC **0.973**, sensitivity 91.4\%, specificity 90.9\%) compared to 58.5\% for 2D AVA and 78.5\% for Bernoulli mean gradient (**a**), while even the zero-CT 2D-Echo-Only tier reaches **83.9%**. Invasive catheter gradient MAE drops **4.1-fold** overall and **5.8-fold** in small roots (**b**), discordant grading collapses **5.5-fold** ($65.7\% \to 12.0\%$), and performance holds identically against pure anatomic severity ($\mathrm{EOA} < 0.90\,\mathrm{cm}^2$: AUROC **0.967**, **c**).

---

### 5. Round-1 six-attack adversarial audit and hard clinical boundaries

![Figure 5: ELCo singularity noise explosion, excluded blind scalar scaling, BAV misses, resting LF-LG impossibility, and catheter distance error](figures/dark/Fig5_hostile_audit_and_boundaries.png)

**What this shows:** Every failure mode was audited deliberately: (**a**) naive ELCo measurement noise explodes to **52.8% CV** at $r=0.65$, whereas our singularity-guarded damped ELCo caps CV at **10.1%** and diameter-immune DI holds **5.3%** (Theorem 7); (**b**) blindly multiplying 2D LVOT area by the cohort mean ($1.214$) misses **10.5%** of severe patients on circular annuli (**excluded**), while eccentricity-damped UHVI halves concentric Garcia's dangerous BAV false-negative rate from **25.7% to 11.9%**; (**c**) resting single-flow mean echo sits at random chance (AUROC **0.495**) separating matched pseudo-severe vs.\ true-severe LF-LG valves until 2-flow Dobutamine jumps to **0.984**; and (**d**) even gold-standard invasive catheterization overestimates net pressure drop by **+10% to +24%** in BAV when parked $<75$\,mm downstream of the valve (Fernandes 2023).

---

### 6. Validation on 309 real patient-specific 3D CT-CFD cases & intra-beat compliance (Theorem 8)

![Figure 6: Validation on 309 real patient-specific 3D CT-CFD cases (103 AS patients) and intra-beat compliance audit](figures/dark/Fig6_v2_real309_cfd_and_intrabeat.png)

**What this shows:** Across **309 real patient-specific 3D Navier--Stokes CFD cases (103 Charité Berlin AS patients, Figshare `19478117`)**, patient-grouped OOF UHVI ($\hat{\kappa}=0.726$) cuts net gradient MAE **9.0-fold** from 13.52 to **1.50 mmHg** ($r=0.999$, **a--b**), retaining a **6.6-fold** reduction in small roots and **4.3-fold** reduction under superimposed clinical echo noise. Panel **c** tests Theorem 8 (`IB-OCI`): exploiting the natural systolic flow sweep inside one resting beat reaches AUROC **0.989** under 5-beat mid-band alignment (framed as a theoretical hypothesis for simultaneous dual-Doppler validation), vs.\ 0.60 for CW-only AT/ET and 0.495 for resting mean AVA. Panel **d** independently replicates a **102.5 mm** median 3D pressure-recovery distance across 103 real patients (matching Fernandes 104 mm).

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

**What this shows:** Panel **a** subjects the coupled 2nd-order FSI leaflet ODE to brutal $+65.5$\,ms shift, $+18\%$ ET stretch, $-12\%$ breathing SV, and $+0.12\,\Delta(\mathrm{AT/ET})$ peak warp: legacy clock-aligned `Sym-IB-OCI` collapses (`+6.65% -> -6.68%`), while distribution-based **`Q-OCI`** ($\le 0.21\%$ drift) and fill-factor **`MPR-OCI`** ($\le 0.56\%$ drift) remain invariant (Theorem 16). Panel **b** proves complete elimination of the $\Delta(\mathrm{AT/ET})$ confounder on all 36 real `EchoXFlow` patients ($\rho=-0.074$, $p=0.666$, SD halved to **5.6%**) alongside **3.96%–3.97%** beat-to-beat fill-factor stability across all 209 hospital exams (Attack #24). Panel **c** demonstrates **0.923** AUROC on routine 3-beat free-breathing scans, **0.959** on 5-beat free-breathing scans, and **0.962** even under extreme atrial fibrillation ($\pm 25\%$ SV swings, Attack #23)—with zero breath-hold or dual-gate hardware. Panel **d** documents Attack #22's honest exclusion of same-beat double-envelope CW inner-ridge tracing (`MAE 0.615 m/s`, `r=0.206`).

---

### 12. Dual-valve severe AS + mitral regurgitation & silent 3-leaflet post-TAVR HALT (Theorems 17--18)

![Figure 12: Dual-valve AS+MR virtual TAVR unloading (Theorem 17) and 3-leaflet FSI silent post-TAVR HALT detection (Theorem 18)](figures/dark/Fig12_v6_track_a_dual_valve_and_halt.png)

**What this shows:** Panel **a** runs coupled dual-valve virtual TAVR simulations (Theorem 17): normotensive functional MR drops **$-38.3\%$** into regression (`46.7 -> 28.8 mL`), organic/MAC MR hits the square-root ceiling (**$-14.7\%$**, persisting at `59.4 mL`), and stiff-aorta hypertension blunts functional MR unloading (**$-11.9\%$**) until post-TAVR BP control rescues it by **$-53.5\%$** (`30.4 mL`). Panel **b** validates **`UHVI-MR`** across 2,000 AMTRAC-calibrated patients (**AUROC 0.918** vs.\ `0.812` EROA alone, Attack #25). Panel **c** runs a 9-state 3-leaflet independent FSI post-TAVR valve (Theorem 18): silent 1-leaflet HALT keeps echo MG below 20\,mmHg (`18.3 mmHg`) while doubling true net energy loss (`5.7 -> 12.2 mmHg`), whereas clot-free high-flow anemia triggers a fake `26.7 mmHg` alarm. Panel **d** audits Attacks #26--#28 under hostile inter-visit sonographer noise: single-visit `MPR-OCI` (`0.668`) and naive $\Delta\mathrm{MG}$ (`44.9%` high-flow FP) are excluded, while discharge-anchored flow-immune **`UHVI-HALT`** reaches **AUROC 0.979** (**91% sensitivity at 95% specificity**, **3.4%** high-flow FP).

---

## Replaying the checks

Start inside `studies/cardiovascular-science/valvular-hemodynamics/aortic-stenosis-hemodynamics/`.

```sh
# 1. Verify all 18 mathematical theorems (29 statements) in Lean 4:
elan run leanprover/lean4:v4.36.0 lean formal/AorticStenosisFluidTheorems.lean

# 2. Replay all real-cohort analyses, 309-case 3D CFD/WSS, FSI/SEVR/SAM ODEs, audits & figures:
python3 -m venv .venv
.venv/bin/python -m pip install numpy scipy pandas scikit-learn matplotlib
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
.venv/bin/python scripts/13_echoxflow_real_doppler_harvest.py
.venv/bin/python scripts/14_real_echo_pixel_tracing_uhvi_and_symiboci.py
.venv/bin/python scripts/15_make_v4_figure10_echoxflow.py
.venv/bin/python scripts/16_phase_invariant_qoci_mproci_and_double_envelope.py
.venv/bin/python scripts/17_hostile_audit5_phase_invariant_and_fig11.py
.venv/bin/python scripts/18_track_a_dual_valve_and_halt_labs.py
.venv/bin/python scripts/19_make_v6_figure12_track_a.py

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

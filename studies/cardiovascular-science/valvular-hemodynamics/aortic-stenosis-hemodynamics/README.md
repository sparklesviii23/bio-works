# The non-invasive hemodynamics misclassification paradox in severe aortic stenosis and low-flow states

[Bio Works](../../../../README.md#study-index)　✦　[Visual walkthrough](#visual-walkthrough)　✦　[Replaying the checks](#replaying-the-checks)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei** · December 2026 · draft

**[Research paper (PDF)](paper/main.pdf)** · [LaTeX source](paper/main.tex) · [Lean 4 proofs](formal/AorticStenosisFluidTheorems.lean) · [Scripts](scripts/) · [Audit logs](audit/) · [SHA-256 manifest](SHA256SUMS.txt)

---

**Between 30% and 46% of patients evaluated for severe aortic stenosis have discordant echocardiography reports: an aortic valve area below 1.0 cm² paired with a mean pressure gradient below 40 mmHg.** This contradiction delays or distorts transcatheter and surgical valve replacement (TAVR/SAVR) decisions, disproportionately affecting women and low-flow patients.

Rather than patching equation failures with empirical cutpoint workarounds, this study solves the underlying fluid-mechanics inverse problem from first principles. Seven mathematical theorems (14 statements) are machine-checked in Lean 4 with zero placeholders, coupled to an unsteady Navier--Stokes and 3-element Windkessel cardiovascular simulator, and tested against four real open-access cohorts totaling over 9,500 patients and phantom flows (`ValveValid` $N=402$ pre-TAVI CT, Ha et al.\ 4D-Flow MRI, Abbas et al.\ $N=808$ paired simultaneous catheterization vs.\ echo, and NEDA $N=8{,}162$ severe AS patients).

## Key findings at a glance

| Question | Core result | Verification |
| :--- | :--- | :--- |
| Why does simplified Bernoulli ($4v^2$) overestimate invasive gradients? | Drops proximal kinetic energy ($1 - \mathrm{DI}^2$) and Borda--Carnot pressure recovery $2r(1-r)$, which peaks at **50%** at $r = \mathrm{EOA}/A_A = 1/2$ (Theorems 1--2). Unsteady inertia adds $+16$\,mmHg in early systole but cancels over the mean ($+0.03$\,mmHg). | Cuts in-vitro MAE **6.6-fold** ($6.75 \to 1.03$\,mmHg, `PMC5397859`) and predicts the **$2.5\times$ post-TAVR overestimation paradox** in 808 paired cath--echo patients (`PMC8649128`). |
| Why does 2D echo continuity overcall severe AS and "low-flow"? | Real annuli are elliptical (median $\varepsilon = 1.217$ in 229 real `ValveValid` CT patients). Circular 2D LVOT assumptions underestimate area by **17.1%** (Theorem 4A), falsely labeling **77.3%** of moderate $\mathrm{AVA}=1.15\,\mathrm{cm}^2$ valves as severe and **79.5%** of normal-flow ($\mathrm{SVI}=40$) patients as low-flow. | Direct CT surface validation ($n=197$): ellipse matches CT planimetry within **2.35%** median error vs.\ $-14.9\%$ circular bias. |
| Why do normal-flow guidelines contradict themselves? | At normal systolic flow $Q = 250\,\mathrm{mL/s}$, $\mathrm{AVA} = 1.00\,\mathrm{cm}^2$ produces only **30.8 mmHg** (not 40 mmHg), creating a mathematically mandatory discordant wedge $[0.88, 1.00]\,\mathrm{cm}^2$ (Theorem 5A). | Directly explains NEDA's 31.4% discordance ($2{,}561/8{,}162$ patients; NFLG $\mathrm{AVA}=0.94\,\mathrm{cm}^2$, $\mathrm{MG}=27.6$\,mmHg; PLFLG $-27\%$ LVOT area & $3.1\times$ lower AVR). |
| How do hypertension, eccentric bicuspid jets, and low-flow mask severity? | Raising SBP from 113 to 178 mmHg blunts the *exact same* severe $\mathrm{EOA}=0.75\,\mathrm{cm}^2$ valve from **45.8 to 29.2 mmHg** (Theorem 6A). Concentric Garcia ELCo over-corrects eccentric BAV jets, missing **25.7%** of severe BAV patients (Theorem 3A). | Coupled Navier--Stokes + 3-element Windkessel ODE + 10,000-patient trial. |
| How well does the physics-corrected UHVI framework perform? | Combining 3D/CT elliptical LVOT area, eccentricity-damped singularity-guarded $\mathrm{ELCo}_\kappa$, and flow-normalized net gradients cuts invasive gradient MAE **4.1-fold** (**5.8-fold** in small roots), cuts discordance **5.5-fold** ($65.7\% \to 12.0\%$), and reaches **91.1% accuracy** (AUROC **0.973**) vs.\ 58.5% for 2D AVA. | Holds on zero-circularity anatomic truth (AUROC **0.967**); zero-CT 2D-only tier reaches **83.9%** accuracy. |
| Where do non-invasive equations hit hard mathematical walls? | Resting single-flow echo is algebraically blind to pseudo-severe vs.\ true-severe LF-LG AS (AUROC **0.495** vs.\ Dobutamine **0.984**, Theorem 6B); naive ELCo explodes to **52.8% CV** as $r \to 0.65$ (Theorem 7); and invasive catheters parked $<75$\,mm downstream overestimate BAV net drop by **+10% to +24%**. | Six-attack hostile adversarial audit (`audit/hostile_audit_as_hemodynamics.json`). |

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

### 5. Six-attack hostile adversarial audit and hard clinical boundaries

![Figure 5: ELCo singularity noise explosion, killed blind scalar scaling, BAV misses, resting LF-LG impossibility, and catheter distance error](figures/dark/Fig5_hostile_audit_and_boundaries.png)

**What this shows:** Every failure mode was hunted deliberately: (**a**) naive ELCo measurement noise explodes to **52.8% CV** at $r=0.65$, whereas our singularity-guarded damped ELCo caps CV at **10.1%** and diameter-immune DI holds **5.3%** (Theorem 7); (**b**) blindly multiplying 2D LVOT area by the cohort mean ($1.214$) misses **10.5%** of severe patients on circular annuli (**killed!**), while eccentricity-damped UHVI halves concentric Garcia's dangerous BAV false-negative rate from **25.7% to 11.9%**; (**c**) resting single-flow echo sits at random chance (AUROC **0.495**) separating matched pseudo-severe vs.\ true-severe LF-LG valves until 2-flow Dobutamine jumps to **0.984**; and (**d**) even gold-standard invasive catheterization overestimates net pressure drop by **+10% to +24%** in BAV when parked $<75$\,mm downstream of the valve (Fernandes 2023).

---

## Replaying the checks

Start inside `studies/cardiovascular-science/valvular-hemodynamics/aortic-stenosis-hemodynamics/`.

```sh
# 1. Verify all 7 mathematical theorems (14 statements) in Lean 4:
elan run leanprover/lean4:v4.36.0 lean formal/AorticStenosisFluidTheorems.lean

# 2. Replay all real-cohort analyses, Navier-Stokes ODEs, 10k trial, audit & figures:
python3 -m venv .venv
.venv/bin/python -m pip install numpy scipy pandas scikit-learn matplotlib
.venv/bin/python scripts/01_real_cohorts_and_valvevalid_analysis.py
.venv/bin/python scripts/02_pulsatile_valve_windkessel_simulator.py
.venv/bin/python scripts/03_physics_corrected_index_and_diagnostic_trial.py
.venv/bin/python scripts/04_hostile_professor_audit_and_remediation.py
.venv/bin/python scripts/05_make_deepmind_light_dark_figures.py --root . --out figures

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

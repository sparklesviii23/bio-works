# Viscoelastic Transmitral Wave Mechanics, Pericardial Restraint, Pre-Capillary Pulmonary Hypertension Gating, and the E/e' Filling-Pressure Gray Zone in HFpEF (v2)

**Author:** Pomirleanu Vlad-Andrei  
**Study Directory:** `studies/cardiovascular-science/diastolic-hemodynamics/hfpef-diastolic-filling-physics`  
**Full Manuscript:** [paper/main.pdf](paper/main.pdf) | [paper/main.tex](paper/main.tex)  
**Machine-Verified Proofs:** [formal/DiastolicFillingTheorems.lean](formal/DiastolicFillingTheorems.lean) (**14 theorems, 22 statements**, Lean 4 v4.36.0 — `0 errors, 0 sorry, 0 custom axioms`)

---

## Plain-English Summary

Half of all heart failure patients have a heart that pumps out a normal percentage of blood (**HFpEF** — Heart Failure with Preserved Ejection Fraction), yet its muscle wall is stiff and struggles to relax and fill. To diagnose HFpEF without threading a pressure catheter into the heart, hospitals measure one ultrasound ratio—**`E/e'`** (how fast blood enters the heart divided by how fast the muscle relaxes).

Across real hospital catheterization labs, **`E/e'` fails or lands in an indeterminate gray zone (8–14) in 24% to 48% of patients** (meta-analytic correlation only $r = 0.49$, and 2016 guideline resting sensitivity only 34% in simultaneous cath–echo studies).

This study solves the underlying four-chamber diastolic physics from first principles, proves **14 formal mathematical theorems in Lean 4**, and builds a **zero-regression, physics-corrected Diastolic Filling-Pressure Index (`D-FPI v2`)** that:
1. **Unmasks obese pericardial HFpEF (Theorems 1 & 13):** Proves why external pericardial pressure (`RAP`) cancels algebraically out of `E/e'` while directly raising catheter `PCWP`.
2. **Solves Primary Severe Mitral Regurgitation instead of excluding it (Theorem 9):** Removes regurgitant flow recirculation exactly via continuity de-loading $E_{\mathrm{fwd}} = E_{\mathrm{obs}}(1 - \mathrm{RF}_{\mathrm{MR}})$, collapsing MR false positives from **61.0% → 1.5%** (MAE `1.66 mmHg`).
3. **Separates Pre-Capillary PAH from Post-Capillary HFpEF (Theorem 14):** Introduces a left-atrial load restraint gate ($\Gamma_{\mathrm{LA}}$) that collapses Pre-Capillary PAH false positives from **45.3% (ungated v1) → 12.0% at rest** and **5.4% after a 1-minute leg raise**.
4. **Breaks the Resting Identifiability Ceiling without a Supine Bicycle (Theorems 7, 10 & 11):** Combines resting intra-beat electromechanical crossover delay ($T_{E-e'}$) + deceleration curvature (`DCI`, AUROC **0.975**) and a zero-equipment **1-minute bedside Passive Leg Raise (`PLR`, AUROC 0.978, 93.3% specificity at 90% sensitivity)**.
5. **Generalizes across 16 International Catheter Cohorts ($N = 1{,}841$) & Real Hospital Scanner Pixels:** Cuts group-level resting `PCWP` MAE **2.41×** (`2.30 → 0.95 mmHg`, pure non-Mayo external `N = 1,077`: `1.86 → 1.39 mmHg`), matches human cardiologist Doppler calipers on real Akershus University Hospital `EchoXFlow` pixels ($r = 0.874$ for mitral $E$, $r = 0.798$ for tissue $e'$), confirms **Theorem 12 RR-matching** reduces real clinical beat-to-beat `E/e'` spread by **−21.3%**, and survives all **16 adversarial stress attacks**—including a 5,000-patient out-of-distribution Power-Law + Fung viscoelasticity constitutive misspecification test (`MAE 1.71 mmHg, AUROC 0.959`).

---

## Visual Summary (Dark Theme Figures)

### 1. Four-Chamber Exponential Pericardial ODE & Provocation Trajectories
![Fig 1](figures/dark/fig1_4chamber_ode_mechanisms.png)
*Coupled four-chamber ODE trajectories from rest through 1-minute bedside passive leg raise (PLR, Theorem 10) to 20 W supine exercise (left), alongside resting pericardial restraint and `RAP/PCWP` inversion separating Obese Pericardial HFpEF (`0.75`) from RV-dominant Pre-Capillary PAH (`1.43`, Theorems 13 & 14).*

### 2. Multi-Center International Invasive Catheterization Benchmark (16 Cohorts, $N = 1{,}841$)
![Fig 2](figures/dark/fig2_intl_16group_validation.png)
*Zero-regression `D-FPI v2` cuts resting `PCWP` MAE 2.41-fold (`2.30 → 0.95 mmHg`; weighted `2.38 → 1.09 mmHg`) across nine Mayo Clinic invasive cohorts ($N=764$) and seven pure non-Mayo external international cohorts ($N=1{,}077$: `EHJ-CVI 2021`, `JAHA 2021`, `OPTICS 2020`).*

### 3. 20,000-Patient Eight-Phenotype Virtual Catheterization Trial & 3-Tier Escalation
![Fig 3](figures/dark/fig3_20k_8phenotype_and_escalation.png)
*Phenotype-stratified MAE across all eight clinical phenotypes—highlighting the two v2 breakthroughs in Primary Severe MR (`11.51 → 1.66 mmHg`) and Pre-Capillary PAH (`6.63 → 3.04 mmHg`)—and three-tier occult HFpEF escalation (`0.746 → 0.955 → 0.975 → 0.978 → 0.983`, raising matched 90%-sensitivity specificity from `48.8%` to `93.3%` with a 1-minute bedside leg raise).*

### 4. Real-Hospital Akershus University Hospital `EchoXFlow` Native-Pixel Audit
![Fig 4](figures/dark/fig4_echoxflow_v2_real_hospital_audit.png)
*Direct audit of 21 paired Akershus clinical exams (64 mitral PW + 119 TDI beats, 47 manual cardiologist calipers). Per-row clutter subtraction + Weissler systolic gating yields $r = 0.874$ (MAE `11.4 cm/s`) for mitral $E$ and $r = 0.798$ (MAE `3.13 cm/s`) for tissue $e'$, while Theorem 12 RR-matching ($\le 60\text{ ms}$) reduces intra-exam `E/e'` spread by **−21.3%** (`2.21 → 1.74`).*

### 5. Sixteen-Attack, Two-Round Hostile Stress Audit & OOD Constitutive Physics
![Fig 5](figures/dark/fig5_hostile_audit_16_attacks.png)
*False-positive collapse across MAC tethering (`71.5% → 0.6%`), Primary Severe MR (`61.0% → 1.5%`), Pre-Capillary PAH (`45.3% → 12.0%` rest / `5.4%` PLR), and tachycardia fusion (`41.3% → 0.4%`), paired with 5,000-patient out-of-distribution Power-Law + Fung viscoelasticity robustness (`MAE 1.71 mmHg, AUROC 0.959`), simultaneous Obese + AFib + MR triple-confounding (`MAE 2.42 mmHg, 97.2% sens`), and Brier calibration (`0.224 → 0.079`).*

### 6. Unified Clinical Decision Architecture & Prospective Cath-Lab Validation Protocol
![Fig 6](figures/dark/fig6_clinical_decision_architecture.png)
*End-to-end physics-guided clinical workflow integrating pre-solver safety gates (Mitral Stenosis and Constrictive Pericarditis), four physics de-confounders, zero-regression `D-FPI v2`, and the three-tier escalation pathway structured for prospective paired right-heart catheterization validation.*

---

## Key Headline Results

| Metric / Stress Test | Classic Nagueh `E/e'` | Ungated `D-FPI v1` | **`D-FPI v2` (Theorems 1–14)** |
| :--- | :---: | :---: | :---: |
| **16 International Cath Cohorts ($N = 1{,}841$) MAE** | 2.30 mmHg (wtd 2.38) | 0.94 mmHg | **0.95 mmHg (wtd 1.09)** |
| **7 Pure Non-Mayo External Cohorts ($N = 1{,}077$) MAE** | 1.86 mmHg | — | **1.39 mmHg** |
| **20,000-Patient 8-Phenotype Trial MAE / $r$** | 5.90 mmHg / 0.450 | 2.63 mmHg | **1.99 mmHg / 0.865** |
| **Rest $\mathrm{PCWP} \ge 15$ AUROC / Spec @ 85% Sens** | 0.740 / 52.6% | 0.912 / 83.1% | **0.961 / 92.3%** |
| **All-HFpEF AUROC (Rest → IntraBeat → 1-Min PLR → 20W)** | 0.746 | 0.866 | **0.955 → 0.975 → 0.978 → 0.983** |
| **All-HFpEF Specificity @ 90% Sensitivity (1-Min PLR)** | 48.8% | — | **93.3%** (94.8% at 20W) |
| **Primary Severe MR False Positives (Theorem 9)** | 61.0% | 60.9% | **1.5%** (2.5% with ±20% PISA noise) |
| **Pre-Capillary PAH False Positives (Theorem 14)** | 0.7% (misses HFpEF) | 45.3% | **12.0% rest / 5.4% PLR** |
| **MAC Annular Tethering False Positives (Theorem 4)** | 71.5% | 0.7% | **0.6%** |
| **OOD Power-Law + Fung Physics ($n = 5{,}000$) MAE / AUROC** | 2.64 / 0.881 | — | **1.71 mmHg / 0.959** |
| **Triple Confounder Obese + AFib + MR ($n = 500$)** | MAE 5.86 | — | **MAE 2.42 / 97.2% Sens** |
| **Real Hospital `EchoXFlow` Manual Caliper $E$ / $e'$** | — | — | **$r = 0.874$ (11.4 cm/s) / $r = 0.798$ (3.13 cm/s)** |

---

## Reproducing Every Proof, Table, and Figure

```bash
# 1. Verify all 14 Lean 4 theorems (22 statements, 0 errors, 0 sorry)
lean formal/DiastolicFillingTheorems.lean

# 2. Run real Akershus EchoXFlow pixel & manual-caliper audit
python scripts/05_v2_echoxflow_exhaustive_diastolic_and_manual_benchmark.py

# 3. Run 4-chamber ODE, 16-cohort international cath validation & 20,000-patient trial
python scripts/06_v2_closed_loop_4chamber_and_dfpi_v2.py

# 4. Run full 16-attack, 2-round hostile audit (incl. 5,000-patient OOD Power-Law/Fung test)
python scripts/07_v2_hostile_audit_16_attacks.py

# 5. Regenerate all 6 Light & Dark DeepMind-styled figures
python scripts/08_make_v2_figures.py

# 6. Compile LaTeX manuscript
tectonic paper/main.tex

# 7. Verify SHA-256 checksums
shasum -a 256 -c SHA256SUMS.txt
```

---

## Data sources

- **Open-Access Data Sources:** Europe PMC (`PMC4859370`, `PMC5330848`, `PMC5501170`, `PMC7455760`, `PMC8685600`, `PMC8649534`, `PMC7792270`, `PMC8742061`, `PMC11145885`, `PMC6899218`) and Akershus University Hospital `EchoXFlow` (`zeahub/echoxflow` on HuggingFace).

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

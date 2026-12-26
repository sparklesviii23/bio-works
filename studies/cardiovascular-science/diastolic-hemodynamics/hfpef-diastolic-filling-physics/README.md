# Viscoelastic Transmitral Wave Mechanics, Pericardial Restraint, and the $E/e'$ Filling-Pressure Gray Zone in HFpEF

**Author:** Pomirleanu Vlad-Andrei  
**Study Manuscript:** [paper/main.pdf](paper/main.pdf) | **Formal Proofs (Lean 4.36.0):** [formal/DiastolicFillingTheorems.lean](formal/DiastolicFillingTheorems.lean)

---

## Executive Summary

Roughly half of heart failure patients have a preserved ejection fraction ($\mathrm{LVEF} \ge 50\%$, HFpEF), yet standard resting echocardiography relies on the linear early transmitral-to-annular velocity ratio ($E/e'$), which leaves **24% to 48%** of patients in an indeterminate gray zone and misses obese pericardial-restraint HFpEF while over-flagging elderly mitral annular calcification (MAC).

This study resolves the underlying diastolic fluid--viscoelasticity inverse problem through **8 machine-checked Lean 4 theorems (12 formal statements, zero `sorry`)**, a **coupled LA--Mitral--LV--Pericardium diastolic ODE simulator**, direct validation against **9 published Mayo Clinic simultaneous invasive catheterization cohorts ($N=764$)**, a **native-pixel clinical Doppler audit of Akershus University Hospital (`EchoXFlow`) exams**, a **10,000-patient virtual catheterization trial**, and an **8-attack hostile audit**.

| Metric | Classic $E/e'$ / 2016 ASE | Physics-Corrected **D-FPI** | Improvement |
| :--- | :---: | :---: | :---: |
| **Mayo Invasive Cohorts ($N=764$, 9 groups) MAE** | 2.64 mmHg | **0.61 mmHg** | **4.29× lower error** |
| **10k Virtual Cath Trial: Resting PCWP $r$ / MAE** | $r = 0.481$ / 5.49 mmHg | **$r = 0.886$ / 1.83 mmHg** | **3.00× lower error** |
| **Resting Elevated PCWP ($\ge 15$ mmHg) AUROC** | 0.758 | **0.961** | **+0.203 AUROC** |
| **All HFpEF (Rest + 20W Exercise) AUROC** | 0.779 (Rest $E/e'$) | **0.980** (D-FPI + 20W) | **+0.201 AUROC** |
| **Indeterminate Gray Zone** | 47.8% ($E/e'$) / 27.8% (ASE) | **16.7% (Rest) / 12.4% (20W)** | **Up to 3.9× collapse** |
| **Obese Pericardial HFpEF Rest Sensitivity** | 34.8% | **73.3%** (90.6% at 20W) | **2.1× higher** |
| **MAC-Tethered Control False Positives** | 71.1% | **0.8%** | **89× reduction** |
| **Tachycardia $E/A$ Fusion False Positives** | 44.1% (unguarded) | **0.7%** (fusion-safe) | **63× reduction** |

---

## Visual Walkthrough (Dark Theme)

### 1. Pericardial Restraint Blindness & Real Mayo Invasive Validation
External pericardial pressure ($P_{\mathrm{ext}} \approx \mathrm{RAP}$) adds equally to both $P_{\mathrm{LA}}$ and $P_{\mathrm{LV,min}}$, leaving transmitral $E$ and $E/e'$ completely flat while true invasive PCWP climbs +12 mmHg (Theorem 1). Accounting for $P_{\mathrm{ext}}$, quadratic kinetic energy, DT stiffness, and LA compliance cuts error 4.29× across 764 real Mayo Clinic catheterized patients.

![Pericardial restraint and Mayo validation](figures/dark/Fig1_pericardial_restraint_and_mayo_validation.png)

### 2. Real Hospital Doppler Pixel Audit (`EchoXFlow`, Akershus University Hospital)
Direct native-pixel auditing of paired Mitral PW + Spectral TDI clinical HDF5 exams ($n=22$ exams, 70 mitral beats, 123 tissue beats, 64 manual cardiologist annotations) confirms 18.2% clinical gray-zone prevalence, a 3.6-unit median non-simultaneous all-beat $E/e'$ spread (31.8% crossing $E/e'=8$ on single beats), 14.6% median septal--lateral annular divergence, and 13.6% inter-clip heart-rate drift $>5$ bpm.

![Real EchoXFlow diastolic audit](figures/dark/Fig2_real_echoxflow_diastolic_audit.png)

### 3. 10,000-Patient Virtual Catheterization Benchmark
Classic $E/e'$ replicates meta-analytic clinical scatter ($r=0.481$, MAE $5.49$ mmHg). D-FPI collapses scatter 3.00-fold ($r=0.886$, MAE $1.83$ mmHg) and raises resting $\mathrm{PCWP}\ge 15$ AUROC from 0.758 to 0.961.

![10k virtual catheterization benchmark](figures/dark/Fig3_dfpi_vs_ee_10k_benchmark.png)

### 4. Eight-Attack Hostile Audit & Physical Boundaries
Ablation proves pericardial restraint ($P_{\mathrm{ext}}$) is the largest single error driver. Attack 4 empirically proves Theorem 7: among euvolemic patients with resting $\mathrm{PCWP}<15$ mmHg, resting pressure alone hits an identifiability ceiling (Rest Cath AUROC 0.785), which resting stiffness reserve and 20W stress echo break (AUROC 0.950--0.955). Severe primary MR ($73.3\%$ FP) is explicitly excluded by safety gate.

![Hostile audit and remediations](figures/dark/Fig4_hostile_audit_ablation_and_euvolemic_ceiling.png)

### 5. Non-Invasive Clinical Routing Architecture
Combining resting D-FPI with LA reservoir strain ($\varepsilon_{\mathrm{LA}}$) partitions patients into confident rule-out, targeted 20W stress-echo referral, and confident resting rule-in, collapsing the indeterminate gray zone to 12.4%.

![Clinical phase map and gray zone collapse](figures/dark/Fig5_clinical_phase_map_and_gray_zone_collapse.png)

---

## Reproduction

```bash
# 1. Verify all 8 formal Lean 4 theorems (12 statements, 0 errors, 0 sorry)
lean formal/DiastolicFillingTheorems.lean

# 2. Run real EchoXFlow pixel audit, viscoelastic ODE, 10k trial, hostile audit, and figure suite
python scripts/01_harvest_echoxflow_diastolic_and_invasive_cohorts.py
python scripts/02_viscoelastic_diastolic_simulator_and_dfpi.py
python scripts/03_hostile_audit_and_remediation.py
python scripts/04_make_deepmind_figures.py

# 3. Compile manuscript PDF
tectonic paper/main.tex

# 4. Verify cryptographic checksums
shasum -a 256 -c SHA256SUMS.txt
```

---

## License & Attribution

- **Code, Proofs, and Scripts:** MIT License (see repository root `LICENSE-MIT`).
- **Manuscript Text and Figures:** Creative Commons Attribution 4.0 International (CC BY 4.0; see repository root `LICENSE-CC-BY-4.0`).
- **Third-Party Open Data Sources:** Akershus University Hospital `EchoXFlow` (`zeahub/echoxflow`, CC-BY-NC-SA 4.0); Europe PMC Open Access invasive HFpEF cohorts (`PMC4859370`, `PMC5330848`, `PMC5501170`, `PMC7455760`).

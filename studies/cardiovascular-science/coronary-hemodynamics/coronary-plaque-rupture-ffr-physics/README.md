# The Silent Myocardial Infarction Paradox: Why $<50\%$ Coronary Plaques Rupture, Microvascular FFR Masking, and Dual-Axis Wire-Free Hemodynamics

**Author:** Pomirleanu Vlad-Andrei  
**Study Manuscript:** [paper/main.pdf](paper/main.pdf) | **Formal Proofs (Lean 4.36.0):** [formal/CoronaryPlaqueFFRTheorems.lean](formal/CoronaryPlaqueFFRTheorems.lean)

---

## Executive Summary

Why do a large share of fatal heart attacks arise from **mild ($<50\%$), non-ischemic ($\mathrm{FFR} > 0.80$) coronary plaques**, while invasive pressure wires still miss severely stenosed diabetic arteries with microvascular dysfunction (high IMR) and tandem serial lesions?

This study resolves both coronary blindspots through **8 machine-checked Lean 4 theorems (11 formal statements, zero `sorry`)**, a **coupled nonlinear Young--Tsai fluid + microvascular resistance + finite-wall fibrous-cap stress solver (`CoroPhys`)**, direct validation against **6 open-access clinical benchmarks** (`PMC5743106` $N=567$ vessels, FAVOR II `PMC6064860` $N=317$, Reith diabetic OCT `PMC5709861` $N=105$, ADVANCE `PMC6215963` $N=4{,}737$, ESC WSS `PMC6823616`, CMD `PMC7563453`, and COMBINE OCT-FFR), a **10,000-vessel virtual cath+OCT benchmark**, and an **8-attack hostile audit**.

| Metric | Angio `%DS` / Invasive Wire FFR | Dual-Axis **CoroPhys** | Gain |
| :--- | :---: | :---: | :---: |
| **Rupture-Prone Plaque AUROC** | **0.392** (worse than chance!) | **0.948 (CTA) / 0.995 (OCT)** | **+0.556 to +0.603** |
| **Silent `<50%` TCFA Detection** | 6.6% (`%DS`) / 8.5% (Wire FFR) | **57.3% (CTA) / 85.6% (OCT)** | **Up to 10× higher** |
| **Composite High-Risk Culprit AUROC** | 0.902 (`%DS`) / 0.917 (Wire FFR) | **0.962 (CTA) / 0.988 (OCT)** | **+0.045 to +0.071** |
| **Wire-Free `FFR_phys` vs. Invasive Wire** | Invasive wire required | **MAE 0.045 ($r=0.963$, AUC 0.989)** | **Zero-wire** |
| **High-IMR Diabetic Wire Misses** | 26.8% missed (`FFR > 0.80`) | **3.5% residual** (96.5% rescued) | **7.7× reduction** |
| **Tandem Pre-Stent Proximal Misses** | 54.4% missed (+0.177 bias) | **5.8%** (serial decoupling) | **9.4× reduction** |
| **Heavy-Calcium CTA Blooming FP** | 46.2% false positives | **2.4%** (calcium de-blooming gate) | **19× reduction** |

---

## Visual Walkthrough (Dark Theme)

### 1. The Glagov `<50%` Rupture Paradox & High-IMR Masking
Theorem 3B proves why mild `<50%` thin-cap plaques experience **higher** circumferential hoop stress (`434 kPa` at `40% DS`, `FFR = 0.938`) than tighter `70%` stenoses (`262 kPa`) due to larger preserved lumen radius $R$. Theorem 2 proves why high microvascular resistance (IMR $\ge 25$) falsely lifts wire FFR above `0.80` at fixed epicardial narrowing.

![Glagov rupture paradox and IMR masking](figures/dark/Fig1_glagov_rupture_paradox_and_imr_masking.png)

### 2. Zero-Parameter Validation on Published Clinical Cohorts (`PMC5743106`, COMBINE)
Across all five real clinical vessel groups in Cook et al. ($N=567$), the solver reproduces both discordant quadrants—including diabetic high-IMR `FFR-/iFR+` (observed `0.86 / 0.88`, predicted `0.861 / 0.876`).

![Clinical validation anchors](figures/dark/Fig2_real_clinical_discordance_and_combine_anchors.png)

### 3. 10,000-Vessel Dual-Axis Benchmark
Wire FFR alone is blind to the upper-right "silent killer" quadrant (`FFR > 0.80` yet `CRI >= 1.0`). Fusing wire-free `FFR_phys` with `CRI` lifts composite culprit AUROC to `0.962` (CTA) and `0.988` (OCT).

![10k dual-axis coronary benchmark](figures/dark/Fig3_corophys_dual_axis_10k_benchmark.png)

### 4. Eight-Attack Hostile Audit & Remediations
Respecting Theorem 7's `500 μm` CT voxel wall (direct voxel HU AUROC `0.706`), staged CTA-to-OCT triage refers only `13.1%` of vessels to `10 μm` OCT yet reaches AUROC `0.954`. Hypertensive surges (`120 -> 185 mmHg`) push borderline `70 μm` caps from `288 kPa` (safe) to `444 kPa` (past the `300 kPa` rupture cliff).

![Hostile audit remediations](figures/dark/Fig4_hostile_audit_cta_wall_tandem_and_bp_surge.png)

---

## Reproduction

```bash
lean formal/CoronaryPlaqueFFRTheorems.lean
python scripts/01_coronary_hemodynamics_and_cap_stress_lab.py
python scripts/02_hostile_audit_paper4.py
python scripts/03_make_deepmind_figures_paper4.py
tectonic paper/main.tex
shasum -a 256 -c SHA256SUMS.txt
```

---

## Data sources

- **Open Clinical Benchmarks:** Europe PMC Open Access (`PMC5743106`, `PMC6064860`, `PMC5709861`, `PMC6215963`, `PMC6823616`, `PMC7563453`).

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

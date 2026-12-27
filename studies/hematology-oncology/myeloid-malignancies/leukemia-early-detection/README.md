# Clonal Dynamics, Schedule-Invariant Blood Baselines, Value-of-Information Sequencing Triage, and Cell-Free 5hmC Epigenomics in Pre-Leukemia and Myelodysplastic Syndromes

**Author:** Pomirleanu Vlad-Andrei  
**Paper:** [paper/main.pdf](paper/main.pdf) ([LaTeX source](paper/main.tex))  
**Formal Proofs:** [lean/LeukemiaPhysics.lean](lean/LeukemiaPhysics.lean) (12 Lean 4 theorems, 0 `sorry`, 0 custom axioms)  
**Checker:** [checker/hospital_leukemia_checker.py](checker/hospital_leukemia_checker.py)

---

## Overview

Acute myeloid leukemia (AML) and high-risk myelodysplastic syndromes (MDS) often evolve quietly for years before clinical presentation, yet early detection from blood tests, targeted DNA sequencing, and cell-free epigenomics runs into four persistent barriers:

1. **The ~28% missing-mutation ceiling:** Roughly three in ten individuals who later develop AML show no detectable driver mutation on their first targeted DNA blood draw.
2. **The 12–13 month confirmation delay:** Waiting for a second blood draw to confirm low-level mutations delays risk stratification by a year while providing minimal statistical power to measure slow clone growth.
3. **Visit-schedule confounding in longitudinal blood counts:** Dividing routine blood-count changes by elapsed time ($\Delta Y / \Delta t$) produces high spurious accuracy simply because sicker patients are sampled more frequently.
4. **Sequencing batch collapse in epigenomic assays:** Mixed read lengths or instrument batches can generate strong apparent separation that disappears completely across laboratories.

This study integrates **15 independent real-world human cohorts (>155,000 individuals and >600,000 longitudinal laboratory or genomic records)** with **12 machine-checked Lean 4 theorems** and an **offline clinical validation tool** to separate hard biological limits from fixable methodological errors.

---

## Key Visual Findings

### 1. Why Targeted DNA Panels Hit a ~72% Ceiling — and How Single-Draw Risk Saves 12 Months

![Clonal Evolution Physics, the Pre-AML Detection Ceiling, and Single-Draw Risk Transfer](figures/dark/Fig1_clonal_ceiling_and_evolution_dark.png)

- **Panel A (The ~72% ceiling is biological, not merely technical):** Across 977 unique AML patients (BeatAML 2.0 `n = 777`, TCGA-LAML `n = 200`), exactly **72.9%** carry slow clonal hematopoiesis drivers (`74.1%` BeatAML, `68.0%` TCGA), matching EPIC's observed pre-AML ceiling (`68.2%–71.8%`). The remaining **25.9%–32.0%** split into fast/late signaling-only drivers (`17.0%–21.0%`) and structural fusion-only AML (`6.2%–8.5%`) that cannot be detected by small-variant panels even at infinite sequencing depth (asymptotic ceiling **90.5%**).
- **Panel B (Cross-continent fitness replication & redraw blindness):** Annual gene fitness rates replicate across independent aging cohorts (Fabre SardiNIA vs. Bick Lab BioVU, Spearman $\rho = 0.664, p = 0.0185$). Using real technical replicate noise ($\sigma_{\mathrm{logit}} = 0.345$, Horizon Tru-Q median relative error `23.8%`), an 80%-powered growth test requires **4.7 years** for *U2AF1*, **11.1–11.5 years** for *SF3B1/IDH2*, and **13.8–15.8 years** for *ASXL1/TET2* — proving a 1-year redraw cannot measure slow growth.
- **Panel C (Zero-shot first-draw risk transfer):** A single-draw evolutionary risk score calibrated strictly outside the test cohorts outperforms maximum VAF, mutation count, and a CHRS genetic proxy across **UKCTOCS (full 47v46 cohort: AUROC 0.781; carriers: 0.800)** and **EPIC (Discovery 0.837, Validation 0.818, Pooled carriers 0.827)** while eliminating the **12.0-month** confirmation delay.

---

### 2. MDS Competing-Risk Stratification, Value-of-Information NGS Triage, and Therapy Regimes

![MDS Competing-Risk Stratification, Value-of-Information Sequencing Triage, and Therapy Regimes](figures/dark/Fig2_mds_ladder_and_evsi_triage_dark.png)

- **Panel A (Eliminating censored-exclusion bias):** On MDS-IWG 2022 (`n = 2,792` LFS patients), discarding patients censored before 24 months drops **22.4% (625/2,792)** of the cohort and inflates apparent 24-month risk by **+4.30 percentage points** (`45.96%` vs. exact Kaplan–Meier `41.66%`). Censoring-unbiased IPCW 24-month AUROC across `n = 2,393` matched IPSS-M/IPSS-R patients climbs cleanly from `0.696` (3-CBC only) → `0.751` (Blood + Marrow Blast) → `0.774` (Clinical + Cytogenetics, +0.027 above official IPSS-R) → `0.799` (out-of-fold 152-gene molecular model).
- **Panel B (Saving ~40% of 152-gene NGS panels with zero missed high-risk upgrades):** Ordering a 152-gene sequencing panel only when its Expected Value of Sample Information exceeds test cost ($\mathrm{EVSI}(p_{\mathrm{pre}}) > c_{\mathrm{NGS}}$, active pre-sequencing band `4.5%–42.2%`) beats both Always-NGS and Never-NGS in **60/60** multi-seed splits (`0.0` bitwise causal leakage), saving **39.85%** (95% CI `39.65%–40.07%`) of panels (`49.53%` at $p^* = 20\%$) while capturing **98.54%** of treatment-changing results and **100.0%** of true high-risk molecular upgrades.
- **Panel C (Cytotoxic/radiation therapy selection):** Across **24,146** patients in MSK-CH 2020, prior chemo/radiation selectively enriches DNA-damage-response clones — *CHEK2* **3.98×** ($p = 5.6 \times 10^{-7}$), *PPM1D* **3.47×** ($p = 4.3 \times 10^{-15}$), and *TP53* **2.57×** ($p = 2.0 \times 10^{-4}$) — while leaving *DNMT3A*, *TET2*, and *ASXL1* unchanged (`~1.0×`).

---

### 3. Schedule-Invariant Ornstein–Uhlenbeck Blood Baselines Across 523,844 Real Hospital CBCs

![Schedule-Invariant Ornstein-Uhlenbeck Blood Baselines and Empirical-Bayes Marrow Drift Detection](figures/dark/Fig3_ou_baselines_and_marrow_drift_dark.png)

- **Panel A (Exact homeostatic relaxation):** Across **77,355 patients (523,844 CBCs)** at Klinikum Lippe, red-cell indices obey continuous-time Ornstein–Uhlenbeck relaxation (`MCV` $\tau = 62.4\text{ d}$, $R^2 = 0.973$; `RDW` $\tau = 35.5\text{ d}$, $R^2 = 0.931$; `HB` $\tau = 373.7\text{ d}$, $R^2 = 0.961$). Filtering out `<14`-day acute inpatient spikes restores clean OU fits across all lineages (`WBC` $R^2 = 0.977$, `HB` $0.947$, `PLT` $0.941$). Causal Year-2 forecast MAE drops by **25.8%–45.3%** relative to population means and **2.5%–8.2%** relative to a Year-1 median.
- **Panel B (Complete immunity to visit-schedule confounding):** Under 300 null Monte Carlo simulations with zero biological drift (cases sampled every 30 days vs. controls every 365 days), naive annualized slope $|\Delta Y / \Delta t|$ explodes by `322×–947×` across lags and produces a spurious **0.923 AUROC**, whereas the exact OU Z-score stays flat (`1.19×–1.42×`) at exact **0.499** null AUROC.
- **Panel C (Empirical-Bayes universal dominance):** Across 100,000 simulated aging trajectories, combining orthogonal baseline level with Empirical-Bayes innovation strictly dominates both static population Z-scores and naive personal deltas (`0.919–0.934` primary care, `0.852–0.856` hospital), rescuing **41.0%–54.3%** of SNV-negative fast-late and fusion AML cases in the final 6–12 months before diagnosis (`0.958–0.980` AUROC).

---

### 4. Cell-Free 5hmC Epigenomics Across 753 Human Samples: Diagnosing Batch Collapse and Proving Cross-Sequencer Transfer

![Cell-Free 5hmC Epigenomics Across 753 Human Samples](figures/dark/Fig4_cross_sequencer_5hmc_epigenomics_dark.png)

- **Panel A (Batch collapse vs. genuine biological transfer):** In Singapore `GSE253126` (`n = 233`), `85.5%` of controls were sequenced at `150 bp` vs. `67.9%` of AML at `100 bp`; zero-shot cross-length transfer collapses completely (`0.09–0.39` AUROC, peak-effect $\rho = -0.036$, `43.3%` sign match). In independent plasma `GSE237057` (`n = 365`), within-sample rank-normalized 5hmC achieves **99.74% sign agreement** across NovaSeq 6000 and NextSeq 550 ($\rho = +0.678, p < 10^{-300}$) and **0.923–0.955** bidirectional zero-shot cross-sequencer AUROC.
- **Panel B (Compact 50-gene plasma liquid biopsy):** Selecting just 50 genes strictly on NovaSeq 6000 transfers zero-shot to NextSeq 550 at **AUROC 0.962** ($p = 0.002$), driven by global 5hmC depletion ($t = -8.1$ to $-11.6$). On 134 exact read-depth-matched pairs (read-depth AUROC `0.501`), 5hmC achieves **0.985 AUROC**.
- **Panel C (Cross-continent transfer & marrow identity):** Mapping `1,982` overlapping genomic loci from `GSE237057` zero-shot into Singapore recovers biological signal inside `142–150 bp` (`0.938`, $p = 0.010$; `0.673`, $p = 0.050$) while failing inside distorted `100 bp` reads (`0.51–0.53`). In `GSE152431` (`n = 155`), peripheral blood 5hmC mirrors paired bone marrow aspirates ($r = 0.844$ same-patient vs. $0.705$ different-patient, $p = 5.3 \times 10^{-8}$).

---

### 5. Unified Clinical Architecture and Machine-Checked Verification

![Unified Pre-Leukemia and Myelodysplastic Early-Detection Architecture](figures/dark/Fig5_unified_clinical_architecture_and_audit_dark.png)

---

## Reproducibility and Local Hospital Verification

See [DATA_SOURCES.md](DATA_SOURCES.md) for all public dataset URLs, GEO/PMC/cBioPortal accessions, and file checksums.

```bash
# 1. Verify all 12 machine-checked Lean 4 theorems (0 sorry, 0 custom axioms):
lean lean/LeukemiaPhysics.lean

# 2. Verify SHA-256 integrity of all tracked study files:
shasum -a 256 -c SHA256SUMS.txt

# 3. Recompile the LaTeX manuscript PDF:
(cd paper && tectonic main.tex)

# 4. Run the offline hospital checker on anonymized local clinical exports:
python checker/hospital_leukemia_checker.py --mode cbc --input hospital_cbc.xlsx --output cbc_report.json
python checker/hospital_leukemia_checker.py --mode mds --input hospital_mds.xlsx --output mds_report.json
python checker/hospital_leukemia_checker.py --mode chip --input hospital_ngs.csv --output chip_report.json
python checker/hospital_leukemia_checker.py --mode epigenomics --input seq_meta.csv --output batch_report.json
```

---

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

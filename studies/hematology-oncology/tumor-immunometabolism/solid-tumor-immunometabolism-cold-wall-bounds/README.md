# Solid-Tumor Immunometabolism & Checkpoint-Blockade Resistance Bounds (v2)

**Author:** Pomirleanu Vlad-Andrei

**Scope note:** This study presents theoretical mathematical modeling and public-dataset reanalysis only. It is not medical advice, therapeutic recommendation, or clinical dosing guidance.

**Machine-verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

---

## Executive Summary

Version 2 extends the cold-tumor resistance framework across four orthogonal axes addressing bulk confounding, survival independence, direct metabolite/spatial measurement, and engineered cell-therapy thresholds:

1. **`[CONDITIONAL MATH]` Fourteen Exact Symbolic Bounds (`residual == 0`, `7000` numerical draws):** Theorems 1--10 (`MCT1` proton-coupled lactate export reversal, glucose starvation, `IDO1`/`TDO2` parallel bypass, `CD39--CD73--A2AR` orthogonal ceiling, collagen diffusion exclusion, `TOX` epigenetic lock, saddle-node self-shielding, super-additive synergy, adaptive sign-flip, affine invariance) plus Theorems 11--14 covering armored cell-therapy `TOX`-desert clearance thresholds, systemic metabolic inhibitor toxicity-window caps, bulk-to-single-cell purity confounding decomposition, and Cox proportional-hazards survival amplification.
2. **`[OBSERVED DATA]` Seven-Cohort Full-RNA-seq Human Immunotherapy Atlas (`264` pre-treatment patients, `369` total biopsies, `35/35` frozen panel genes in every cohort):** Weighted pooled zero-refit AUROC predicting non-response is **`MERI = 0.656`** (ICI-6 cohorts, `n = 239`) vs. `-PD-1/PD-L1 = 0.645` and `-Tpex/Cytolytic = 0.632` (`0.652` across all 7 cohorts including adoptive TIL `GSE100797`). All **7/7 cohorts** exhibit inducible `IDO1--IFNG` coupling (`rho = +0.49` to `+0.86`) and substantial `TDO2/(IDO1+TDO2)` bypass (`0.16--0.47`).
3. **`[OBSERVED DATA]` Honest Survival & Negative Tests (`GSE176307` bladder, `GSE135222` NSCLC, `GSE165252` esophageal):** In `GSE135222` (`n = 27`), `MERI` separates progression-free survival (Kaplan--Meier log-rank `p = 0.0172`, AUROC `0.754`). In `GSE176307` (`n = 87`), `MERI` shows borderline univariable PFS separation (`p = 0.0792`), **but in multivariable orthogonal Cox regression `TMB_high` dominates** (PFS `HR = 0.31`, `p = 0.0003`; OS `HR = 0.33`, `p = 0.0046`), while bulk `Metabolic_Barrier_z` is null (`PFS HR = 0.92`, `p = 0.548`). In chemoradiotherapy-combined esophageal adenocarcinoma (`GSE165252`, `n = 32`), baseline `MERI` is near chance (`AUROC = 0.546`).
4. **`[OBSERVED DATA]` Single-Cell `CD8+` T-Cell Donor-Level Deconvolution (`GSE120575`, `6869` `CD8+` T cells, `48` unique biopsies):** Physically removing tumor and CAF RNA via `CD45+` sorting amplifies the intrinsic `Tex - Tpex` signal to **donor-level `AUROC = 0.820` (`p = 0.0003`)** across all 48 biopsies and **`AUROC = 0.922` (`p = 0.0022`)** in pre-treatment biopsies (`n = 19`), contrasted against the inflated cell-level `p = 5.96e-101` to expose pseudoreplication. Post-treatment non-responders also elevate `CD8+`-intrinsic `LDHA` (`AUROC = 0.774`, `p = 0.0241`).
5. **`[OBSERVED DATA]` Direct Human LC-MS Tumor Interstitial Fluid Metabolomics (`eLife 95652`, `n = 46` human ccRCC Tumor IF vs `n = 27` Plasma):** Measured Tumor IF lactate reaches **`10.26 mM`** vs `1.47 mM` plasma (`7.0x`), exceeding Theorem 1's `MCT1` reversal threshold (`L_crit = 0.80 mM` at `pH 6.5`) in **`46/46` (`100.0%`)** of human tumors (and `43/46` even at `pH 7.2`). Measured Tumor IF glucose drops to **`0.95 mM`** (`5.20 mM` plasma; `56.5% < 1.0 mM`), while extracellular `AMP` rises **`129x`** (`149.5` vs `1.2` μM).
6. **`[OBSERVED DATA]` Direct Human GeoMx Spatial Compartmentalization (`GSE240531`, `112` CRC AOIs, `4` scans):** `Stroma_TGFB` segregates cleanly into `Vim+FAP+` CAF stroma (`ROI AUROC = 1.000`, `scan AUROC = 1.000`, `p = 0.0286`) and peaks at the invasive margin vs tumor core (`AUROC = 0.617`, `p = 0.0483`), `Warburg_Glycolysis` segregates into `PanCK+` tumor nests (`ROI AUROC = 0.049`), and cytolytic T cells remain sequestered in CAF stroma (`ROI AUROC = 0.806`).
7. **`[EXPLORATORY SIMULATION]` Armored `CAR-T` & Theorem 12 Toxicity-Cap Ensemble (`2000` draws, ±30% jitter):** In the `warburg_acid` archetype, applying a normal-tissue toxicity cap drops triplet regression from **`99.9%`** to **`91.8%`**. In the `tox_desert` archetype, unconstrained systemic triplet reaches only **`0.1%`** (capped `0.0%`), whereas metabolically armored `TCF7+/c-Jun` `CAR-T` lifts regression to **`93.0%`** (without stroma targeting) and **`100.0%`** with stroma penetration.

---

## Seven-Cohort Human Immunotherapy Table `[OBSERVED DATA]`

| Cohort | Cancer & Therapy | n (NR/R) | MERI AUROC (p) | -PD1/PDL1 | -Tpex/Cyto | IDO1–IFNG ρ | Med TDO2 frac |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `GSE78220` | Melanoma (Pembrolizumab) | 28 (13/15) | 0.651 (p=0.182) | 0.544 | 0.462 | +0.54 | 0.41 |
| `GSE91061` | Melanoma (Nivolumab, Pre) | 49 (39/10) | 0.585 (p=0.420) | 0.592 | 0.628 | +0.86 | 0.36 |
| `GSE126044` | NSCLC (anti-PD-1) | 16 (11/5) | 0.836 (p=0.038) | 0.836 | 0.982 | +0.49 | 0.47 |
| `GSE176307` | Urothelial Bladder (Atezolizumab/Pembro) | 87 (71/16) | 0.675 (p=0.030) | 0.653 | 0.594 | +0.65 | 0.33 |
| `GSE135222` | NSCLC (anti-PD-1/PD-L1) | 27 (21/6) | 0.754 (p=0.065) | 0.762 | 0.722 | +0.56 | 0.16 |
| `GSE165252` | Esophageal Adeno (PERFECT, Atezo+CRT) | 32 (20/12) | 0.546 (p=0.683) | 0.596 | 0.637 | +0.63 | 0.47 |
| `GSE100797` | Melanoma (Adoptive TIL Therapy) | 25 (14/11) | 0.617 (p=0.338) | 0.675 | 0.630 | +0.80 | 0.28 |

## Fourteen Exact Symbolic Theorems `[CONDITIONAL MATH]`

| # | Theorem | Residual | Random Draws | Max Numerical Error |
| :---: | :--- | :---: | :---: | :---: |
| 1 | Warburg Lactate-MCT1 Export Reversal Threshold | `0` | 500 | `1.18e-21` |
| 2 | Interstitial Glucose Competition Starvation Bound | `0` | 500 | `3.52e-16` |
| 3 | IDO1-TDO2 Parallel Redundancy Bypass Floor | `0` | 500 | `8.88e-12` |
| 4 | CD39-CD73-A2AR Residual Ceiling Under Full PD-1 Blockade | `0` | 500 | `1.67e-16` |
| 5 | Collagen Stroma Diffusion-Exclusion Penetration Bound | `0` | 500 | `7.23e-10` |
| 6 | Irreversible TOX Epigenetic Lock Rescue Fraction | `0` | 500 | `1.67e-16` |
| 7 | Metabolic Self-Shielding Saddle-Node Eradication Peak | `0` | 500 | `5.06e-16` |
| 8 | Multi-Barrier Super-Additive Combination Synergy | `0` | 500 | `1.67e-16` |
| 9 | Inducible Adaptive Resistance Sign-Flip Condition | `0` | 500 | `4.35e-09` |
| 10 | Affine Platform-Invariance of Standardized MERI Score | `0` | 500 | `2.44e-15` |
| 11 | Armored Cell-Therapy Threshold for TOX-Desert Clearance | `0` | 500 | `1.11e-16` |
| 12 | Systemic Metabolic Inhibitor Therapeutic-Window Bound | `0` | 500 | `2.22e-16` |
| 13 | Bulk-to-Single-Cell Purity Confounding Decomposition | `0` | 500 | `1.33e-15` |
| 14 | Cox Proportional-Hazards Survival Amplification | `0` | 500 | `4.44e-15` |

## Twelve-Structure PDB Audit `[OBSERVED DATA]`

Audited `12` experimental X-ray and cryo-EM structures (`4ZQK`, `5GGS`, `5WT9`, `1I10`, `6LZ0`, `7CKO`, `5WN8`, `6E40`, `4H2I`, `2YDO`, `5IU4`, `6TXZ`). Engineered mutations annotated via `_struct_ref_seq_dif` are flagged transparently on `['4ZQK', '5GGS', '4H2I', '5IU4']`.

## Paired Pre→On Adaptive Remodeling `[OBSERVED DATA]`

- **`GSE91061` Melanoma (`n = 43` pairs):** Significant on-treatment induction of `CXCL9`, `IFNG`, `IDO1`, `PDCD1`, `CD274`, and `TOX` (consistent with Theorem 9 inducible feedback).
- **`GSE165252` Esophageal Adeno (`n = 26` pairs, Atezo+CRT):** Significant `CD274` induction (`+1.46 log2`, `p = 0.0039`) accompanied by chemoradiation-associated `LDHA` reduction (`-0.42 log2`, `p = 0.012`).

## Figures & Artifacts

- [Figure 1: 7-Cohort AUROC & Survival](figures/fig1_geo7_human_ici_and_survival.png)
- [Figure 2: Single-Cell CD8+ & GeoMx Spatial](figures/fig2_sc_deconvolution_and_spatial.png)
- [Figure 3: Human LC-MS TIF & MCT1 Wall](figures/fig3_tif_metabolomics_and_mct1_wall.png)
- [Figure 4: 12-PDB Structural Audit](figures/fig4_pdb12_structural_pocket_audit.png)
- [Figure 5: Armored CAR-T & Toxicity-Window Ensemble](figures/fig5_cold_to_hot_and_armored_cart.png)
- [Figure 6: Dual-Cancer Paired Adaptive Remodeling](figures/fig6_paired_adaptive_remodeling.png)
- [Compiled Manuscript PDF](paper/solid_tumor_immunometabolism_cold_wall_bounds.pdf)
- [Offline Interactive Explorer](interactive/explorer.html)
- [Protocol](PROTOCOL.md) | [Design Decisions](DESIGN_DECISIONS.md)

## Reproduction

```bash
bash run.sh
```

## Limitations Requiring Experimental / Clinical Studies

- **Systemic human dose-limiting toxicity** of `MCT1`/`LDHA`/`CD73` inhibitors in erythrocytes, cardiomyocytes, and retina cannot be inferred from computational models alone.
- **Direct live-patient interstitial pH and free extracellular adenosine (μM)** remain unmeasured in paired pre/post clinical biopsies.
- **Prospective randomized stratification trials** are required before any biomarker (`MERI` or single-cell `Tpex/Tex`) can guide therapy selection.

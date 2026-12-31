# Pre-Registered Frozen Evaluation Protocol — Trial 2 Blind Holdout Validation

**Study:** Living-Human TDP-43 (LATE-NC), α-Synuclein (LB), and VCID Co-Pathology Stratification Before Phase 3 AD Trials  
**Seed:** `42` · **Discovery Cohort:** `discovery_8stratum_cohort.csv` (`N = 960` unique Aβ+ donors; `Pure_AD` reference `mean = 0.0, sd = 1.0`)  
**Evaluation Policy:** Strictly **1 primary free shot** per sealed encrypted holdout cohort (`PRIMARY_FREE_SHOT`, two-sided Mann-Whitney test at `alpha_0 = 0.05`, 300-draw bootstrap 95% CI, and `±30%` parameter-jitter interval). No post-lock modification to this protocol or to either frozen model JSON is permitted.

## 1. Pre-Registered Feature Dictionary (Pure-AD Aβ+ Reference Standardized)

All continuous features are standardized relative to the Pure-AD (Aβ+, LATE-NC−, LB−, VCID−) reference stratum (`mean = 0.0, sd = 1.0`):

- `csf_hdgfl2_ip_nulisa_z`: Ultra-sensitive IP-NULISA CSF cryptic `HDGFL2` neo-peptide (positive in LATE-NC; Irwin 2024, Seddighi 2024).
- `plasma_sev_tdp43_z`: Plasma CNS-derived sEV TDP-43 (positive in LATE-NC; Chatterjee 2024).
- `csf_asyn_saa_pos`: Binary CSF α-synuclein seed amplification assay (`1` = positive; Palmqvist 2023, Bellomo 2024).
- `blood_skin_asyn_saa_z`: Peripheral blood/skin α-synuclein seeding score (positive in LB; Bregendahl 2025).
- `mri_amygdala_hipp_ratio_z`: Structural MRI amygdala-to-hippocampus volume ratio (`V_amygdala / V_hippocampus`; **negative** in Stage 1 amygdala-only LATE-NC and amygdala-predominant LB due to disproportionate amygdalar shrinkage).
- `fdg_imt_ratio_z`: FDG-PET inferior-to-medial temporal SUVR ratio (positive in LATE-NC; Botha 2018, Grothe 2022, Corriveau-Lecavalier 2024).
- `olfactory_upsit_deficit_z`: Olfactory UPSIT deficit score (positive = worse olfaction; elevated in LB and early limbic co-pathology; Beach 2020, McShane 2001).
- `mri_wmh_volume_z`: MRI white matter hyperintensity burden (positive in VCID; Hinman 2023, Kern 2025).
- `plasma_plgf_z`: Plasma placental growth factor (positive in VCID / microvascular permeability; Hinman 2023, Kern 2025).

## 2. Locked Declarative Models

### 2.1 Primary Mixed Co-Pathology Classifier (`models/frozen_mixed_copath.json`)
- **Holdout target:** `H1_external_mixed_ad` (`n = 420`, `target_col = any_copathology`)
- **Model family:** Declarative L2-regularized logistic regression (`lambda = 2.0`, `seed = 42`)
- **Linear predictor:**
  `logit(p) = -1.57294 + 0.668425 * csf_hdgfl2_ip_nulisa_z + 0.340047 * plasma_sev_tdp43_z + 1.954537 * csf_asyn_saa_pos + 0.232644 * blood_skin_asyn_saa_z - 0.739996 * mri_amygdala_hipp_ratio_z + 0.857043 * fdg_imt_ratio_z + 0.792844 * olfactory_upsit_deficit_z + 0.840789 * mri_wmh_volume_z + 0.75502 * plasma_plgf_z`
- **Primary metric & gate:** ROC AUC via two-sided Mann-Whitney U test (`alpha_eff = 0.05` on Shot 1).

### 2.2 Focal Stage 1 Amygdala-Only Stress Classifier (`models/frozen_stage1_focal.json`)
- **Holdout target:** `H2_stage1_focal_stress` (`n = 220`, `target_col = stage1_focal_copathology`)
- **Model family:** Declarative L2-regularized logistic regression (`lambda = 2.0`, `seed = 42`), fitted on the discovery focal contrast (`Pure_AD` `N = 211` vs. focal Stage 1 amygdala-only `N = 94`).
- **Linear predictor:**
  `logit(p) = -3.179561 + 0.59937 * csf_hdgfl2_ip_nulisa_z + 0.327641 * plasma_sev_tdp43_z + 1.132213 * csf_asyn_saa_pos + 0.199626 * blood_skin_asyn_saa_z - 1.27953 * mri_amygdala_hipp_ratio_z + 1.177893 * fdg_imt_ratio_z + 1.079942 * olfactory_upsit_deficit_z`
- **Primary metric & gate:** ROC AUC via two-sided Mann-Whitney U test (`alpha_eff = 0.05` on Shot 1).

## 3. Pre-Lock Gate Verification Summary

- **Stage 1 Hygiene (`bio-omp lint`):** All 7 checks passed (`structure_wt` on `7KWZ`/`Q13148` and `6CU7`/`P37840`, `pseudoreplication` donor-level `N = 960`, `censoring` on proteome screen and discovery cohort, and dual `conservation` checks with max relative drift `5.68e-16`).
- **Stage 3 Red-Team Null Audit (`bio-omp null`):** 5 `SURVIVED_NULLS` (`M4` severity, `M3` focal severity, `M4` batch offset, Class A1 cryptic fluid gene permutation, and 4-visit 24-month IP-NULISA RTM separation) and 4 `UNIDENTIFIABLE / NEGATIVE` verdicts (`plasma_nfl_z` severity confounding, Class A3 NMD-degraded gene permutation, 2-visit 12-month noisy RTM, and single-threshold CDR-SB bifurcation vs. heterogeneous mixture). All negative verdicts are retained verbatim.

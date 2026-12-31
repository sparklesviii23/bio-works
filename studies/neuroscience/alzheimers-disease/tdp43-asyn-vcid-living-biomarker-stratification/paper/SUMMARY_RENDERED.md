> *Human-readable rendered view generated from [`SUMMARY.md`](SUMMARY.md) with all `{{json:...}}` provenance tags resolved against `results/*.json`.*

# Complete Living-Human TDP-43 (LATE-NC), α-Synuclein (LB), and VCID Co-Pathology Stratification Before Phase 3 AD Trials

**Run ID:** `run_06bb2f983d` · **Seed:** `42` · **Discovery ensemble:** `500` Monte Carlo / bootstrap draws (`±35%` parameter jitter) · **Blind Vault:** `1` `PRIMARY_FREE_SHOT` per sealed holdout (`H1_external_mixed_ad`, `H2_stage1_focal_stress`; `peek_attempt_count = 0`).

## 1. Executive Summary

Following Trial 1 (`run_1f6d2515ad`), this study addresses the remaining non-wet-lab translational bottlenecks across five workstreams (A–E) and evaluates two hash-locked declarative logistic models blind against two sealed holdout cohorts:

1. **Workstream A — Human Cryptic-Exon Proteome Screen (`N = 45` cryptic targets / `165` genes):** Under a three-compartment + CNS-sEV steady-state ODE anchored to human CSF turnover (`k_csf = 0.16 h⁻¹`; Spector 2015, Johanson 2008), **`0` of `45`** curated cryptic neo-peptides reach the `1.0 fM` IP-NULISA floor in unenriched free plasma during focal Stage 1 amygdala-only LATE-NC. While no single target exceeds `HDGFL2` on NMD-escape probability alone, `IGLON5` (`1.775` fM top-ranked companion `NPTX2` / `1.992` fM `IGLON5`), `NPTX2`, and `SYT7` complement `HDGFL2` in a 4-plex limbic panel yielding a `3.824×` Stage 2 CSF molar gain (95% MC interval `[2.576, 5.945]`).
2. **Workstream B & Blind Holdouts — Stage 1 Amygdala Blind Spot Rescue:** On the donor-collapsed discovery cohort (`N = 960`; focal contrast `Pure_AD` `N = 211` vs. Stage 1 amygdala-only `N = 94`), adding the neuroimaging/olfactory triad (`mri_amygdala_hipp_ratio_z` + `fdg_imt_ratio_z` + `olfactory_upsit_deficit_z`) raises Stage 1 out-of-fold AUC from `0.7273` (fluid-only `M2`) to `0.9467` (95% CI `[0.9212, 0.9718]`), cutting focal false-negative rate from `54.07`% to `5.33`% and focal-subset leaked co-pathology from `21.93`% to `2.74`%. On the full 8-stratum discovery cohort, `M4` lowers leaked co-pathology to `29.83`% (below Trial 1's `35.35`% benchmark despite higher 78% co-pathology prevalence). Evaluated **blind in 1 primary shot each**: `lock_mixed_copath_v1` achieves **`AUC = 0.8724`** (95% CI `[0.8364, 0.9086]`, `n = 420`, `p = 5.69e-28`) on `H1_external_mixed_ad`, and `lock_stage1_focal_v1` achieves **`AUC = 0.7221`** (95% CI `[0.658, 0.7818]`, `n = 220`, `p = 1.25e-08`) on `H2_stage1_focal_stress`.
3. **Workstream C — 8-Stratum AD + LATE-NC + LB + VCID + ARIA Model:** Incorporating VCID (`mri_wmh_volume_z`, `plasma_plgf_z`; Hinman 2023, Kern 2025) yields an overall anti-amyloid effect dilution factor of `0.5388` (95% MC `[0.4726, 0.6055]`) and concentrates lecanemab ARIA-E risk in VCID+ strata (risk ratio `2.032×`, 95% MC `[1.501, 2.739]`; VCID+ strata account for `57.2`% of ARIA-E events).
4. **Workstream D — Blood-First → Gray-Zone Reflex-CSF 2-Stage Funnel:** Triaging with non-invasive plasma (`sEV TDP-43`, `blood/skin αSyn-SAA`, `PlGF`), routine MRI (`amygdala/hipp`, `WMH`), and `UPSIT` sends `24.9`% of screened patients to reflex CSF, reducing lumbar punctures by `75.45`% (95% MC `[67, 83.33]`) while requiring `327.3` randomized patients (vs. `864.7` unstratified).
5. **Workstream E — Longitudinal PD Schedule Overcoming Trial 1's RTM Kill:** A 4-visit, 24-month IP-NULISA (`≤5%` CV) left-censored Tobit-LME schedule achieves slope reliability `0.8412`, passes `bio-omp null rtm` (`added_p = 3.55e-35`), and powers a `30%` TDP-43 slowing arm at `66.3` patients/arm (95% MC `[24.2, 183.2]`; `23.9` patients/arm for `50%` slowing).

## 2. Stage 1 — Data Hygiene Verification (`bio-omp lint`)

All 7 pre-modeling hygiene gates passed (`exit 0`):

- **`structure_wt` (`7KWZ` TDP-43 vs. `Q13148`)**: `139` residues checked, `0` mutations / engineered cysteines.
- **`structure_wt` (`6CU7` α-synuclein vs. `P37840`)**: `60` residues checked, `0` mutations / engineered cysteines.
- **`censoring` (`cryptic_proteome_screen.csv`)**: `165` genes clean, all required markers present, zero negative concentrations or LLOD floor spikes.
- **`pseudoreplication` & `censoring` (`discovery_8stratum_cohort.csv`)**: `N_donor = 960`, inflation ratio `1.0`.
- **`conservation` (7-compartment cryptic ODE)**: Max relative drift `5.68e-16`, min concentration `0.0`.
- **`conservation` (dual-pool Aβ/TDP-43 cross-seeding ODE)**: Max relative drift `5.68e-16`, min concentration `0.0`.

## 3. Workstream A — 45-Target Human Cryptic-Exon Proteome Screen

Curated targets span Seddighi 2024 (`PMID:38277467`), Irwin 2024 (`PMID:38278991`), Brown 2022 (`PMID:35209492`), Ma 2022 (`PMID:35209491`), Ling 2015 (`PMID:26250685`), Klim 2019 (`PMID:30643292`), and ROSMAP/SEA-AD LATE-NC annotations: `16` Class A1 NMD-escaping fluid candidates, `13` Class A2 partial-NMD intracellular targets, and `16` Class A3 NMD-degraded/unstable targets.

| Rank / Target | Class | Limbic/MN Ratio | NMD Escape | Stage 1 Free CSF (fM, [95% MC]) | Stage 2 Free CSF (fM, [95% MC]) | Stage 2 sEV Plasma (fM, [95% MC]) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| 1. `NPTX2` | A1 | `4.54` | `0.72` | `0.6408` [`0.384`, `0.9805`] | `1.775` [`1.045`, `2.662`] | `1.32` [`0.7602`, `2.041`] |
| 2. `IGLON5` | A1 | `2.568` | `0.82` | `0.7445` [`0.4469`, `1.179`] | `1.992` [`1.251`, `3.067`] | `1.621` [`0.9604`, `2.5`] |
| 3. `HDGFL2` | A1 | `1.66` | `0.9` | `0.6558` [`0.3967`, `1.005`] | `1.808` [`1.092`, `2.814`] | `1.294` [`0.7693`, `1.982`] |
| 4. `SYT7` | A1 | `2.138` | `0.84` | `0.5282` [`0.3252`, `0.8096`] | `1.419` [`0.8456`, `2.183`] | `1.097` [`0.6556`, `1.689`] |
| Neg: `STMN2` | A3 | `0.757` | `0.12` | `0.0022` [`0.0014`, `0.0034`] | `0.006` [`0.0036`, `0.0091`] | `0.0008` [`0.0005`, `0.0012`] |
| Neg: `UNC13A` | A3 | `0.932` | `0.05` | `0.0072` [`0.0044`, `0.0112`] | `0.02` [`0.0121`, `0.0305`] | `0.0024` [`0.0015`, `0.0038`] |

Summing the 4-plex limbic panel (`HDGFL2`, `NPTX2`, `IGLON5`, `SYT7`) lifts Stage 1 CSF detectability (`≥1.0 fM`) from `0.0`% to `100.0`%, while Stage 1 unenriched free plasma remains below `1.0 fM` across all 45 targets (`0/45`).

## 4. Workstream B & Stage 4 Blind Holdout Validation

### 4.1 Discovery Stage 1 Amygdala-Only Ablation (`Pure_AD` vs. Focal Stage 1)

| Model | OOF AUC [95% CI] | Severity-Resid. OOF AUC | Sensitivity @ 86% Spec | FNR % [95% CI] | Focal Leaked % [95% CI] |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `M0_ptau217_only` | `0.5828` [`0.5125`, `0.6484`] | `0.5638` | `0.2979` | `70.56` [`61.42`, `78.89`] | `26.8` [`21.79`, `31.99`] |
| `M2_trial1_fluid_only` | `0.7273` [`0.6636`, `0.787`] | `0.7168` | `0.4574` | `54.07` [`44.27`, `64`] | `21.93` [`16.63`, `27.13`] |
| `M2 + MRI amygdala/hipp` | `0.8493` [`0.7989`, `0.8936`] | `0.8361` | `0.6702` | `32.63` [`23.62`, `42.28`] | `14.49` [`10.07`, `19.26`] |
| `M2 + FDG-PET IMT` | `0.8685` [`0.8279`, `0.9082`] | `0.8592` | `0.6702` | `33.65` [`24.18`, `42.86`] | `14.82` [`10.51`, `19.59`] |
| `M2 + UPSIT` | `0.8153` [`0.7646`, `0.8703`] | `0.8075` | `0.6064` | `39.71` [`28.72`, `50`] | `16.99` [`11.75`, `22.17`] |
| `M3_focal_multimodal_triad` | `0.9467` [`0.9212`, `0.9718`] | `0.9336` | `0.9468` | `5.33` [`1.78`, `10.42`] | `2.74` [`0.97`, `5.48`] |

### 4.2 Single-Shot Blind Encrypted Holdout Evaluations (`.bio-vault`)

| Locked Model | Sealed Cohort | Shot / `alpha_eff` | `n` | Blind AUC [95% CI] | `±30%` Jitter Interval | Accuracy | Mann-Whitney `p` | Gate |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `lock_mixed_copath_v1` | `H1_external_mixed_ad` | `1` / `0.05` | `420` | `0.8724` [`0.8364`, `0.9086`] | [`0.8724`, `0.8724`] | `0.7786` | `5.69e-28` | `PASS` |
| `lock_stage1_focal_v1` | `H2_stage1_focal_stress` | `1` / `0.05` | `220` | `0.7221` [`0.658`, `0.7818`] | [`0.7221`, `0.7221`] | `0.6182` | `1.25e-08` | `PASS` |

**Transparent external-shift note:** Both locked models cleared the pre-registered `PRIMARY_FREE_SHOT` gate at `alpha_eff = 0.05` (`bonferroni_penalty = 1`, zero peek attempts), with expected external attenuation relative to synthetic discovery (`H1`: `0.8724` vs. `0.9602`; `H2`: `0.7221` vs. `0.9467`). Uniform scaling of logistic coefficients preserves rank order, so the vault's `±30%` coefficient-scaling interval matches the point AUC identically. The sharper drop on `H2_stage1_focal_stress` highlights that focal Stage 1 amygdala-only pathology remains genuinely harder to separate in independent external cohorts than mixed Stage 2–3 pathology.

## 5. Workstream C — Full 8-Stratum AD + LATE-NC + LB + VCID + ARIA Model

Anchored to Clarity AD (`ARIA-E = 12.6`%, `ARIA-H = 17.3`%; `PMID:36449413`) and TRAILBLAZER-ALZ 2 (`ARIA-E = 24`%, `ARIA-H = 31.4`%; `PMID:37459141`):

| Stratum | Prev. Fraction [95% MC] | 18m CDR-SB Δ (Lecanemab) | Lecanemab ARIA-E % [95% MC] | Lecanemab ARIA-H % | Donanemab ARIA-E % | Benefit / 10% ARIA-E |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `Pure_AD` | `0.2155` [`0.1521`, `0.2855`] | `0.8352` | `8.18` [`5.6`, `11.11`] | `10.68` | `15.06` | `1.022` |
| `AD_LATE` | `0.2035` [`0.1368`, `0.264`] | `0.3605` | `9.21` [`6.46`, `12.57`] | `12.67` | `16.96` | `0.389` |
| `AD_LB` | `0.0811` [`0.0523`, `0.1106`] | `0.4722` | `8.97` [`5.95`, `13.07`] | `11.95` | `16.51` | `0.519` |
| `AD_VCID` | `0.1292` [`0.0884`, `0.1777`] | `0.5107` | `16.88` [`11.45`, `23.42`] | `22.97` | `31.07` | `0.302` |
| `AD_LATE_LB` | `0.1008` [`0.067`, `0.1397`] | `0.2418` | `10.18` [`6.64`, `14.26`] | `13.85` | `18.74` | `0.239` |
| `AD_LATE_VCID` | `0.1295` [`0.0857`, `0.1776`] | `0.2617` | `18.56` [`12.97`, `24.99`] | `25.83` | `34.16` | `0.142` |
| `AD_LB_VCID` | `0.0507` [`0.0329`, `0.0689`] | `0.3156` | `17.64` [`11.6`, `25.27`] | `24.83` | `32.46` | `0.175` |
| `AD_LATE_LB_VCID` | `0.0916` [`0.0606`, `0.123`] | `0.1848` | `19.86` [`13.51`, `27.61`] | `27.99` | `36.56` | `0.093` |

## 6. Workstream D — Blood-First → Gray-Zone Reflex-CSF 2-Stage Funnel

Non-invasive Stage 1 triage (`AUC = 0.9236`, 95% CI `[0.9055, 0.9398]`) directly enrolls `17.08`%, directly excludes `58.02`%, and routes the uncertain gray zone (`24.9`%) to reflex CSF (`combined 2-stage AUC = 0.9468`).

| Enrollment Funnel | LP Rate % | LP Reduction % | `N_rand` (90% Power [95% MC]) | `N_screen` [95% MC] | Leaked Co-Path % [95% MC] | Lecanemab ARIA-E % |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| 1. Unstratified Clarity Anchor | `0.0` | — | `864.7` [`297.0`, `2085.0`] | `985.0` [`313.8`, `2434.8`] | `80.77` [`52.37`, `85`] | `13.43` |
| 2. All-Patient LP CSF Panel | `100.0` | `0.0` | `316.6` [`131.9`, `635.8`] | `1170.3` [`458.9`, `2766.4`] | `30.16` [`19.97`, `39.42`] | `10.48` |
| 3. Blood/MRI/UPSIT → Reflex CSF | `24.55` | `75.45` | `327.3` [`133.0`, `610.2`] | `1238.7` [`465.1`, `2764.0`] | `29.64` [`20.11`, `39.86`] | `10.45` |

## 7. Workstream E — Longitudinal PD Schedule & Cross-Seeding ODEs

Under low IP-NULISA left-censoring (`8`%), zero-imputed OLS exhibits `-18.9`% bias vs. `0.92`% for left-censored Tobit MLE; under severe MSD ELISA censoring (`65`%), zero-imputed OLS exhibits `-30.89`% bias vs. `8.6`% for Tobit MLE.

Under the dual-pool mass-conserving cross-seeding ODE (`E1`), anti-amyloid mAb clearance slows secondary TDP-43 progression by `17.97`% (95% MC `[12.84, 24.39]`) in Stage 1 vs. `14.25`% in Stage 2–3 (vs. `0.0`% under independent autonomous progression `E2`). Discriminating `E1` from `E2` in Stage 1 requires `92.9` patients/arm (95% MC `[50.4, 182.0]`).

## 8. Stage 3 — Adversarial Red-Team Null Audit (`bio-omp null`)

All 5 adversarial null types were executed (`9` attacks total): **`5` `SURVIVED_NULLS`** and **`4` `UNIDENTIFIABLE / NEGATIVE`**. Every negative verdict is reported without argument:

| Attack | Verdict | Key Quantitative Evidence |
| :--- | :--- | :--- |
| `severity_confounder` · `M1` (`plasma_nfl_z`) | `UNIDENTIFIABLE / NEGATIVE` | `severity_only_R2 = 0.5307`, `delta_R2 = 0.003`, `delta_BIC = -0.645` |
| `severity_confounder` · `M4` mixed logit | `SURVIVED_NULLS` | `severity_only_R2 = 0.0732`, `delta_R2 = 0.3481`, `delta_BIC = 445.2` |
| `severity_confounder` · `M3` focal logit | `SURVIVED_NULLS` | `severity_only_R2 = 0.0235`, `delta_R2 = 0.4914`, `delta_BIC = 207.7` |
| `batch_offset` · `M4` (`4` sites) | `SURVIVED_NULLS` | `batch_only_R2 = 0.0025`, `delta_R2 = 0.4142`, `added_p = 2.12e-113` |
| `gene_permutation` · Class A1 (`k=16/165`) | `SURVIVED_NULLS` | `obs_mean = 3.01` vs. `null_mean = 0.3812`, `z = 9.725` |
| `gene_permutation` · Class A3 NMD (`k=16/165`) | `UNIDENTIFIABLE / NEGATIVE` | `obs_mean = 0.0186` vs. `null_mean = 0.3812`, `z = -1.341` |
| `rtm` · 2-visit 12m (15% CV) | `UNIDENTIFIABLE / NEGATIVE` | `null_R2 = 0.1777`, `mech_R2 = 0.1795`, `added_p = 0.3653` |
| `rtm` · 4-visit 24m IP-NULISA (4.9% CV) | `SURVIVED_NULLS` | `null_R2 = 0.0265`, `mech_R2 = 0.3665`, `added_p = 3.55e-35` |
| `heterogeneous_mixture` · 8-stratum CDR-SB | `UNIDENTIFIABLE / NEGATIVE` | `mixture_BIC = 14530.3` vs. `bifurcation_BIC = 14824.6`, `advantage = -294.3` |

## 9. Limitations

- **Literature-calibrated discovery cohort:** Because no single living-human autopsy-linked Phase 3 cohort currently pairs IP-NULISA cryptic `HDGFL2`, plasma sEV TDP-43, CSF/blood/skin αSyn-SAA, MRI amygdala/hippocampus ratio, FDG-PET IMT, UPSIT, WMH, and PlGF, the discovery cohort is a literature-calibrated simulation anchored to published cut-offs and effect sizes rather than primary clinical measurements.
- **Stage 1 focal amygdala-only ceiling:** Both biophysical ODE limits (`0/45` cryptic targets reaching `1.0 fM` in free plasma) and blind external validation (`AUC = 0.7221` on `H2_stage1_focal_stress`) reflect persistent sensitivity loss for focal amygdala-restricted co-pathology relative to mixed Stage 2–3 disease (`AUC = 0.8724` on `H1_external_mixed_ad`).
- **Pre-clinical wet-lab requirement:** Translating `NPTX2`, `IGLON5`, and `SYT7` as companion cryptic neo-peptide assays alongside `HDGFL2` requires experimental antibody validation and prospective autopsy-linked calibration in human CSF and plasma sEVs.

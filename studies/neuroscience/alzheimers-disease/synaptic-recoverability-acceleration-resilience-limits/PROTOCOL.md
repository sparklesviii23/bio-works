# Frozen Pre-Analysis Protocol — Recoverability Boundaries, Pre-Symptomatic Acceleration Holdout, Dementia Resistance, and Memory Erasure Limits

**Protocol Date:** 2026-12-30  
**Status:** Frozen prior to evaluating `OASIS-2` Visit 3..5 longitudinal progression outcomes (`OASIS-2` longitudinal outcomes remain untouched during `DLBS` calibration).  
**Nature of Work:** Theoretical work, machine-verified, and retrospective reanalysis of public human and experimental datasets. *Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.*  
**Scope Note:** Computational modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.

---

## Flagship Pre-Registered Study (Area 5): Do Biomarker Dynamics Predict Future Deterioration Beyond Static Levels?

### Competing Hypotheses
- **`M0_static` (Static-Level Baseline):** Visit-2 cross-sectional structural brain integrity (`z_struct_t2`), Visit-2 cognitive score (`z_cog_t2`), age, and sex explain future clinical/cognitive deterioration without rate-of-change features.
- **`M1_velocity` (Linear Rate Dynamics):** Adds annualized Visit 1 to Visit 2 finite-difference structural and cognitive slopes (`v_struct`, `v_cog`) to `M0_static`.
- **`M2_nonlinear_accel` (State × Velocity Cliff Coupling):** Adds a nonlinear acceleration interaction term `accel_cliff = max(0, -z_struct_t2) * max(0, -v_struct)` capturing accelerated collapse once structural integrity drops below the cohort healthy mean.

### Analytical Measurement-Noise Threshold (`[CONDITIONAL MATH]`)
Under additive independent measurement error with standard deviation `sigma_eps` at two visits separated by `Delta_t`, finite-difference velocity `v_hat = (X_2 - X_1) / Delta_t` carries noise variance `2 * sigma_eps^2 / Delta_t^2`. Velocity adds positive signal-to-noise ratio above zero only when true population rate variance `sigma_v^2` exceeds noise variance, i.e., `Delta_t > Delta_t_crit = sqrt(2) * sigma_eps / sigma_v`.

### Zero-Refit External Validation Protocol
1. **Discovery Cohort (`DLBS`, `ds004856`):** Harmonize structural MRI (`mean_thick` + `CortWM` composite z-score) and cognition (`MMSE` z-score) to baseline healthy-control z-scores. Calibrate regularized logistic models (`L2` penalty) predicting Wave-3 deterioration (`MMSE` drop >= 2 points or `LetNumSeqTot5` drop >= 0.5 SD) from Waves 1 and 2 only. Freeze exact coefficients in `results/module1_frozen_dlbs_model.json`.
2. **Locked-Box External Cohort (`OASIS-2`, `N = 150` unique adults; `>= 3` visits subset):** Apply the exact frozen `DLBS` weights with zero refitting to harmonized `OASIS-2` Visit 1 and Visit 2 (`nWBV` z-score, `MMSE` z-score, age, sex) to predict future Visit 3..5 progression (`Delta CDR > 0`, dementia conversion, or `MMSE` drop >= 2 points).
3. **Evaluation Metrics & Negative-Result Rule:** Report AUROC, PR-AUC, Brier score, 1,000-draw subject-bootstrap 95% intervals, and interval stratification (`Delta_t < 1.5 yr` vs `Delta_t >= 1.5 yr`). If `M1_velocity` or `M2_nonlinear_accel` fails to exceed `M0_static` beyond bootstrap uncertainty, report the negative result without post-hoc retuning.

---

## Protocols for Recoverability Areas 1–4, 6, and 7

- **Areas 1 & 2 (Irreversibility Point & 5-Dimension Synaptic Recovery):** Test proportional local coupling (`H2_prop`) vs Stage 3-to-4 threshold commitment (`H2_commit`) against published 2-year human `SV2A PET` vs Braak 1–6 tau staging (`PMC11848342`). Evaluate recovery across five dimensions (AMPA responsiveness, vesicle release probability, `[ATP]`/`ATP11` energy, LTP capacity, and original partner weight correlation) across a 500-draw `+/-35%` Monte Carlo ensemble and Edinburgh slice records (`Fig5Data_PsVue_changes.csv`).
- **Area 3 (Dementia-Resistant Brains Across 6 Systems):** Collapse `GSE118553` cortical arrays to unique human donors (`Control`, `AsymAD`, `AD`, using `Cerebellum` as internal low-pathology control) and cross-check `Allen SEA-AD` (`High-ADNC No-Dementia` vs `High-ADNC Dementia`) after adjusting for continuous `CPS_Global_ABeta` and `CPS_Global_pTau` to test the pathology-load confounding rival null.
- **Area 4 (Why Amyloid Removal Fails to Halt Decline):** Bound stage-dependent shares across six mechanisms (`E1` late timing, `E2` self-propagating tau, `E3` residual soluble `Abeta`, `E4` permanent Stage-4 loss, `E5` vascular/immune autonomy, `E6` `LATE`/co-pathology) across preclinical (`NCT04468659`, `NCT05026866`), early symptomatic, high-tau, and age-80+ mixed strata, plus counterfactual projections for `DIAN-TU Tau NexGen` (`NCT05269394`).
- **Area 6 (Biologically Meaningful Patient Groups at Matched Cognition):** Operationalize 2025 `LATE` clinical criteria (`PMC11772733`) alongside vascular and pure ADNC strata in `SEA-AD` and `DLBS`/`OASIS-2` cognition-matched groups, comparing subtype separation against a 1D continuous-severity rival null.
- **Area 7 (Inaccessible vs Physically Destroyed Memories):** Derive Fano-Shannon erasure thresholds across 4 memory-loss states (`M1` retrieval gate calibrated to `roy.csv`, `M2` uniform weakening, `M3` network basis rotation calibrated to `restoration.csv`, `M4` physical erasure), evaluating 3-observable living-human classification accuracy across 500 `+/-35%` noisy synthetic subjects.

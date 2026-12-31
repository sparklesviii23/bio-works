# Summary — Recoverability, Pre-Symptomatic Acceleration Holdout, Resilience & Memory Erasure

Theoretical work, machine-verified, and public-data reanalysis. *Machine verification checks that mathematical bounds follow logically from stated assumptions; it does not verify that those assumptions hold in living biology.* Not medical advice or clinical dosing guidance.

## Flagship External Validation (Area 5)
- `DLBS` 5-fold CV AUROC (`n = 194`): `M0_static = 0.455`, `M1_velocity = 0.527`, `M2_nonlinear_accel = 0.515`.
- `OASIS-2` zero-refit external AUROC (`n = 55`, `13` progressors): `M0_static = 0.674`, `M1_velocity = 0.346`, `M2_nonlinear_accel = 0.350`.
- Paired delta `M1 - M0 = -0.328` `[-0.502, -0.147]`; `M2 - M0 = -0.324` `[-0.502, -0.138]` (`NEGATIVE_TEST_STATIC_LEVELS_MATCH_OR_EXCEED_2POINT_DYNAMICS`).

## Areas 1–4, 6 & 7 Outcomes
- **Areas 1–2:** Human `SV2A PET` declines across all Braak 1–6 (`p <= 0.005`) despite Braak 1–2 tau plateau (`-8%`, `p = 0.70`). Median 5-dimension recovery drops from `0.77` (Stage 3) to `0.37` (Stage 4).
- **Area 3:** `GSE118553` donor-level cortex top system `Tau_Regulation` (`d = +1.49`, `p = 5.32e-08`). `SEA-AD` `High-ADNC` `No-dementia` vs `Dementia` shows lower continuous `pTau` (`d = -1.10`, `p = 0.0032`). `Mathys 2024` `nrad` vs `cogdxad` Spearman `r = +0.308`.
- **Area 4:** Six-mechanism residual-share bounds distinguish preclinical, early low/high-tau, and mixed age-80+ failure modes.
- **Area 6:** `DLBS` `MMSE >= 27` proxy subtypes achieve `R^2 = 0.054` vs 1D severity rival `R^2 = 0.011`.
- **Area 7:** Fano erasure limit `f_crit = 0.667` (`r = 3`); 3-observable 4-way synthetic classifier accuracy `89.0%`.

# Synaptic Recoverability, Pre-Symptomatic Acceleration Holdout, Dementia Resistance, and Memory Erasure Limits

Theoretical work, machine-verified, and retrospective reanalysis of public longitudinal human and experimental datasets. *Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.*

> **Scope note:** Computational modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.
>
> **Epistemic tags:** `[OBSERVED DATA]` = direct calculations on public human/experimental datasets; `[CONDITIONAL MATH]` = deductive bounds under stated assumptions; `[EXPLORATORY SIMULATION]` = multi-parameter scenario ensembles reported with sensitivity intervals.

## Flagship Pre-Registered Study (Area 5): Acceleration Dynamics vs Static Levels
- **Frozen protocol:** Regularized logistic models (`M0_static`, `M1_velocity`, `M2_nonlinear_accel`) calibrated strictly on `DLBS` (`ds004856`, Waves 1+2 to Wave 3) and frozen in [module1_frozen_dlbs_model.json](results/module1_frozen_dlbs_model.json) prior to evaluating `OASIS-2` Visit 3..5 outcomes ([PROTOCOL.md](PROTOCOL.md)).
- **Analytical velocity noise floor `[CONDITIONAL MATH]`:** Two-point finite-difference velocity crosses `SNR = 1` only when `Delta_t > sqrt(2) * sigma_eps / sigma_v` — `1.18 yr` for MRI `nWBV`, `0.82 yr` for plasma `p-tau217`, and `1.81 yr` for `MMSE`.
- **Zero-refit external holdout (`OASIS-2`, `n = 55` subjects with `>= 3` visits, `13` progressors) `[OBSERVED DATA]`:**
  - `DLBS` 5-fold CV AUROC: `M0_static = 0.455`, `M1_velocity = 0.527`, `M2_nonlinear_accel = 0.515`.
  - `OASIS-2` zero-refit external AUROC: `M0_static = 0.674` `[0.503, 0.841]`, `M1_velocity = 0.346` `[0.159, 0.539]`, `M2_nonlinear_accel = 0.350` `[0.170, 0.571]`.
  - Paired bootstrap deltas: `M1 - M0 = -0.328` `[-0.502, -0.147]`; `M2 - M0 = -0.324` `[-0.502, -0.138]` (**Verdict:** `NEGATIVE_TEST_STATIC_LEVELS_MATCH_OR_EXCEED_2POINT_DYNAMICS`).
  - **Mechanism of negative transfer (bidirectional regression-to-the-mean):** In healthy `DLBS`, noisy 2-wave structural slopes learned a *positive* weight (`v_struct = +0.338` in `M1`, `+0.501` in `M2`), inverting against real atrophy progression in `OASIS-2` (univariate `v_struct` AUROC `0.634`, static `nWBV` `0.756`, `accel_cliff` `0.712`, while 2-wave `MMSE` slope `v_cog` inverted to `0.267`).

## Recoverability Areas 1–4, 6, and 7
- **Areas 1 & 2 (Irreversibility & 5-Dimension Synaptic Restoration) `[OBSERVED DATA + CONDITIONAL MATH + EXPLORATORY SIMULATION]`:** In longitudinal human `SV2A PET` (`PMC11848342`, `n = 21` aMCI follow-ups), Braak 1–2 tau plateaus (`-8%`, `p = 0.70`) while `SV2A` declines significantly across all Braak 1–6 (`p <= 0.005`), linked to baseline Braak 1–2 tau (`r_s = -0.51 / -0.52`). Across 500 `+/-35%` Monte Carlo draws, median post-rescue recovery drops from `0.77` (`Stage 3`) to `0.37` (`Stage 4`), with original partner correlation decaying steepest.
- **Area 3 (Dementia-Resistant Brains) `[OBSERVED DATA]`:** In `GSE118553` collapsed to `112` unique human donors (`46` genes mapped via `GPL10558`), strongest cortex system shift (`AsymAD` vs `AD`) is `Tau_Regulation` (`d = +1.49`, `p = 5.32e-08`, cerebellum ctrl `d = -0.22`); top single gene is `NDUFB8` (`d = +1.49`). **Pathology-confound check in `SEA-AD`:** Even inside `High-ADNC`, `No-dementia` (`n = 11`) carries lower continuous `CPS_Global_pTau` than `Dementia` (`n = 31`, `d = -1.10`, `p = 0.0032`).
- **Area 4 (Why Amyloid Removal Fails) `[CONDITIONAL MATH]`:** Stage-dependent residual share bounds across six mechanisms (`E1` late timing through `E6` `LATE`/co-pathology) separate preclinical (`AHEAD 3-45` / `TRAILBLAZER-ALZ 3`), early symptomatic, high-tau, and age-80+ mixed strata, with counterfactual projections for `DIAN-TU Tau NexGen` (`NCT05269394`).
- **Area 6 (Patient Groups at Matched Cognition) `[OBSERVED DATA + CONDITIONAL MATH]`:** In `DLBS` adults matched at `MMSE >= 27` (`n = 107`), discrete amyloid/vascular/atrophy proxy groups yield `R^2 = 0.054` vs 1D continuous severity `R^2 = 0.011`.
- **Area 7 (Inaccessible vs Destroyed Memories) `[CONDITIONAL MATH + EXPLORATORY SIMULATION]`:** Under redundancy factor `r = 3`, Fano-Shannon erasure capacity collapses past `f_crit = 0.667`. Across 500 `+/-35%` noisy synthetic subjects, a 3-observable protocol (`cued recall gain`, `RSA boost`, `SV2A PET`) reaches `89.0%` 4-way accuracy across retrieval-gate (`roy.csv` AD optogenetic gain `+17.5` pp), weakening, rotation, and erasure states.

## Deliverables
- [Manuscript PDF](paper/synaptic_recoverability_acceleration_limits.pdf) · [LaTeX](paper/synaptic_recoverability_acceleration_limits.tex) · [Summary](paper/SUMMARY.md)
- [Offline Interactive Explorer](interactive/recoverability_acceleration_lab.html) (zero CDNs)
- [Pre-Analysis Protocol](PROTOCOL.md) · [Design Decisions](DESIGN_DECISIONS.md)
- Figures: `figures/F1_flagship_acceleration_holdout.{svg,pdf}`, `figures/F2_irreversibility_synaptic_restoration.{svg,pdf}`, `figures/F3_resilience_failure_subtypes.{svg,pdf}`, `figures/F4_memory_erasure_and_synthesis.{svg,pdf}`

## Reproduce
```bash
chmod +x run.sh
./run.sh
```

# Gamma-Secretase Processivity Clock, Zero-Refit Human Holdouts, and Cryo-EM Allosteric Stratification of Clinical GSMs

> **Scope & Verification Note:** This study consists of theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. **Theoretical work, machine-verified.** Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Single Unresolved Question

What quantitative biophysical observable of sequential gamma-secretase tripeptide cleavage predicts human clinical Age at Symptom Onset (`AAO`, 24–78 yr) across pathogenic `PSEN1` and `PSEN2` variants and living human CSF conversion, and which human mutation carriers are biophysically rescuable versus allosterically resistant to clinical imidazole-class gamma-secretase modulators (`nivegacetor`, `RG6289`)?

Competing hypotheses were pre-registered in [PROTOCOL.md](PROTOCOL.md), calibrated **exclusively** on Cohort 1 (`Liu et al. 2023`, `PMC9464800` `Table 1`, `n = 131` `PSEN1` variants), frozen to `results/module1_frozen_psen1_clock.json`, and evaluated **zero-refit** across four external human datasets (`H1`–`H4`) plus cryo-EM `7D8X`/`6IYC` pocket stratification and `nivegacetor` (`RG6289`) dose-response data (`PMC13254515`).

## 2. Headline Findings (Positive Discoveries and Honest Negative Tests)

1. **`[OBSERVED DATA]` Living human sporadic CSF sign-flip & separation (`H4`, `n = 79`: `38 CN`, `25 MCI`, `16 AD`):**
   Consistent with extracellular plaque-sink depletion of `Aβ42` relative to non-aggregating `Aβ37`, sporadic AD CSF shows the opposite sign from mutant secretion (`Aβ37/Aβ42` rises while `Aβ42/Aβ40` falls). On `AD vs CN`, `CSF Aβ37/Aβ42` (`T2a`) reaches `AUC = 0.962` (`PR-AUC = 0.909`) versus classical `CSF Aβ42/Aβ40` (`T0`) `AUC = 0.863` (`PR-AUC = 0.647`): paired bootstrap `ΔAUC = +0.099`, 95% CI `[+0.030, +0.186]`, `p = 0.005`. On `MCI vs CN`, separation is statistically indistinguishable (`AUC 0.782` vs `0.803`, `p = 0.714`).

2. **`[OBSERVED DATA]` + `[CONDITIONAL MATH]` Why clinical GSIs worsen the pathogenic ratio while nivegacetor shifts `Aβ37/Aβ42` invisibly to `Aβ42/Aβ40`:**
   Feeding in vivo `APPSwe` brain measurements (`PMC13254515` `Table 5`) through the frozen `PSEN1` clocks exposes a sharp mechanistic contrast:
   - `GSI 30 mg/kg` cuts total `Aβ` to `30.0%`, drops `Aβ37/Aβ42` to `0.42× WT`, and raises `Aβ42/Aβ40` to `2.41× WT` (conditional full-span `ΔAAO = -7.2` yr under `T2a`, `-11.2` yr under `T0`).
   - `Nivegacetor 10 mg/kg` (`346 ng/g` brain) lowers `Aβ42` (`39.4%`) and `Aβ40` (`37.3%`) nearly equally, leaving `T0` (`Aβ42/Aβ40`) almost unchanged (`ΔAAO = -0.32` yr) while raising `Aβ37/Aβ42` strongly (Hill `EC50 = 3247 ng/g`, `Emax = 62.7× WT`).

3. **`[EXPLORATORY SIMULATION]` Cryo-EM `7D8X` allosteric collapse separates `PSEN1 E280A` from `PSEN2 N141I` and flags `26` Tier 1 human variants:**
   In `7D8X` (`307` resolved `PSEN1` residues, zero mismatches vs UniProt `P49768`; `6IYC` carries engineered `Q112C`), `25` residues lie within `8.0 Å` of `GZR` (`E2012` GSM) and `6` differ between `PSEN1` and `PSEN2` (`F176L`, `S178T`, `F179Y`, `L172M`, `D110N`, `R108E`).
   - `PSEN1 E280A` (`31.4 Å` distal): `1.27×` IC50 shift (`+0.15 kcal/mol`). Under 500-draw `±35%` MC at `10 mg/kg`, conditional `T2a` `ΔAAO = +16.5` yr (`[+10.7, +23.5]` yr at `τ = 0`; `+4.9` yr at `τ = 0.7`), and `+24.0` yr at `30 mg/kg`.
   - `PSEN2 N141I` (homolog `N135`, `16.1 Å`): `1,180.2×` IC50 collapse (`+4.36 kcal/mol`). Conditional `T2a` `ΔAAO = +0.19` yr (`[+0.10, +0.35]` yr at `10 mg/kg`; `+0.61` yr at `30 mg/kg`).
   - Across `220` unique human variants (`PSEN1 = 146`, `PSEN2 = 74`), `26` map to **Tier 1** direct contact (`< 8.0 Å`), `98` to **Tier 2** allosteric latch (`8–18 Å`), `76` to **Tier 3** distal (`> 18 Å`), and `20` to unresolved loops.

4. **`[OBSERVED DATA]` Honest reversal on `PSEN1` `AAO` (`Liu 2023` + `H1` `Petit 2022 MEF`) & cross-lab assay noise:**
   - Total catalytic flux (`T1`) shows negligible correlation with human `AAO` in both intact cells (`R² = 0.001`, `r = 0.036`, `ΔAIC = +73.3`) and cell-free liposomes (`Sun 2017`, `r = -0.020`, `p = 0.832`).
   - On `PSEN1` `AAO`, classical `Aβ42/Aβ40` (`T0`: `R² = 0.429`, `MAE = 5.66` yr) outperformed `T2a` (`R² = 0.340`, `MAE = 6.27` yr) and `T2b` (`R² = 0.371`, `MAE = 5.94` yr), though nested F-tests show `T0` and `T2a` carry statistically distinct signal (`T2a+T0 p = 2.16e-07`, `T0+T2a p = 0.0042`).
   - In `H1` (`Petit 2022 MEF`, zero-refit `n = 28`, `n = 9` disjoint), `T0` achieved `MAE = 6.14` yr (`r = 0.813`) vs `T2a` `MAE = 7.86` yr (`r = 0.391`). Cross-lab audit across `19` shared variants identifies the source: `Aβ42/Aβ40` reproduces at `r = 0.873` whereas `Aβ37/Aβ42` reproduces at `r = 0.568` because low-abundance `Aβ37` amplifies inter-platform noise.

5. **`[OBSERVED DATA]` + `[CONDITIONAL MATH]` Out-of-gene `PSEN2` (`H2`, `n = 67` variants, `21` homologous pairs) & technical RNA dropout audit:**
   - Residue-matched `PSEN2` variants present `+16.7` yr later than identical `PSEN1` substitutions (median `+21.6` yr, paired `p = 7.92e-07`).
   - `GTEx v8` bulk `Brain_Cortex` shows near-equal abundance (`PSEN1 = 8.78`, `PSEN2 = 9.55` TPM), while `GSE138852` dropped `PSEN2` and `PSENEN` from its filtered gene matrix (matrix-absence audit catch, not zero biological expression).
   - Zero-refit late-endosomal secretory partitioning (`P2`, `w = 0.15`) reduces `T2a` `MAE` from `9.54` yr to `8.29` yr (`R²_ref = 0.636`) and consistently beats `T0` (`9.45` yr). `ACMG` discrimination (`n = 7` `P/LP`, `19` `B/LB`) ties at `AUC = 0.940` (`PR-AUC = 0.924`).

6. **`[OBSERVED DATA]` Cell-free liposome distortion & `AlphaMissense` saturation (`H3`):**
   - Detergent-reconstituted `Sun 2017` liposomes double the log-SD of `Aβ42/Aβ40` (`1.079` vs `0.525`) and nearly triple total-activity log-SD (`1.386` vs `0.477`) relative to intact cells.
   - `AlphaMissense` saturates above `0.90` on `61.4%` of pathogenic `PSEN1` variants (median `0.969`), limiting `|rho|` vs `AAO` to `0.320`.

7. **Partial-Identification Bounds:** Observational `R²` in `Liu 2023` does not equal a causal share; conservative confounding-aware bounds for `T2a`/`T0` lie in `[0.00, 0.371]`.

## 3. Sample Tier 1 Direct-Contact Variants (`< 8.0 Å` to `7D8X` `GZR`)

| Gene | Variant | AAO (yr) | Dist to `GZR` (`Å`) | Dist to Dyad (`Å`) |
| --- | --- | ---: | ---: | ---: |
| `PSEN1` | `F177S` | 30.0 | 3.47 | 15.57 |
| `PSEN2` | `F183S` | 46.0 | 3.47 | 15.57 |
| `PSEN1` | `F105C` | 48.6 | 3.70 | 21.21 |
| `PSEN1` | `F105I` | 53.0 | 3.70 | 21.21 |
| `PSEN1` | `F105V` | 52.0 | 3.70 | 21.21 |
| `PSEN2` | `L238F` | 49.0 | 4.05 | 11.63 |
| `PSEN2` | `L238P` | 54.0 | 4.05 | 11.63 |
| `PSEN1` | `F176L` | 51.0 | 4.13 | 20.83 |
| `PSEN1` | `L235P` | 33.0 | 5.24 | 11.33 |
| `PSEN1` | `L235R` | 45.0 | 5.24 | 11.33 |
| `PSEN1` | `L235V` | 47.0 | 5.24 | 11.33 |
| `PSEN1` | `E184D` | 42.0 | 5.99 | 22.90 |
| `PSEN1` | `M233I` | 28.0 | 6.11 | 9.41 |
| `PSEN1` | `M233T` | 38.0 | 6.11 | 9.41 |
| `PSEN1` | `M233V` | 31.0 | 6.11 | 9.41 |
| `PSEN2` | `M239I` | 49.6 | 6.11 | 9.41 |

## 4. Reproducibility & Repository Map

- **Pre-registered protocol:** [PROTOCOL.md](PROTOCOL.md)
- **Design rationale:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- **Executive summary:** [paper/SUMMARY.md](paper/SUMMARY.md)
- **Full compiled manuscript:** [paper/gsecretase_processivity_onset_gsm_allostery.pdf](paper/gsecretase_processivity_onset_gsm_allostery.pdf)
- **Offline interactive explorer:** [interactive/processivity_onset_gsm_explorer.html](interactive/processivity_onset_gsm_explorer.html)
- **Vector figures:** [F1_discovery_processivity_clock.pdf](figures/F1_discovery_processivity_clock.pdf), [F2_blind_human_holdouts.pdf](figures/F2_blind_human_holdouts.pdf), [F3_cryoem_gsm_allostery_rg6289.pdf](figures/F3_cryoem_gsm_allostery_rg6289.pdf), [F4_pharmacogenomic_trial_stratification.pdf](figures/F4_pharmacogenomic_trial_stratification.pdf)
- **Full reproduction:** `./run.sh` (runs data fetch, Modules 1–3, explorer, reports/PDF, `pytest`, and `audit/independent_verify.py`).

# Pre-Registered Protocol: Gamma-Secretase Processivity Clock and Cryo-EM Allosteric Stratification

- **Study folder:** `gsecretase-processivity-onset-clock-gsm-allostery`
- **Registration status:** Frozen prior to evaluating external cohorts `H1` through `H4` and clinical GSM onset-shift simulations.
- **Scope note:** This document specifies theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.
- **Verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Single Unresolved Scientific Question

What quantitative biophysical quantity derived from sequential gamma-secretase tripeptide cleavage predicts human clinical Age at Symptom Onset (`AAO`, spanning approximately 24 to 78 yr) across pathogenic `PSEN1` and `PSEN2` variants and living human CSF conversion, and which human mutation carriers are biophysically rescuable versus structurally resistant to clinical imidazole-class gamma-secretase modulators (`nivegacetor`, `RG6289`)?

## 2. Competing Models Calibrated Exclusively on Cohort 1 (`Liu 2023`)

Cohort 1 (`PMC9464800`, `Table 1`, `HEK293 PS1/PS2 dKO`, `131` non-WT `PSEN1` variants plus `3` `WT-PSEN1` replicates) is the sole calibration cohort. All features use within-assay wild-type log-ratio normalization:

$$\Delta\ln X = \ln(X_{\text{mut}} / X_{\text{WT}})$$

which cancels lab-specific and platform-specific linear antibody scaling constants with zero free harmonization parameters.

1. **`T0` (Classical Amyloid-42/40 Ratio Model):**
   $$T_{\text{AAO}} = \beta_0 + \beta_1\,\Delta\ln(\text{A}\beta_{42}/\text{A}\beta_{40})$$
2. **`T1` (Total Catalytic Flux / Presenilin Loss-of-Function Model):**
   $$T_{\text{AAO}} = \beta_0 + \beta_1\,\Delta\ln(F_{\text{tot}}), \quad F_{\text{tot}} = \sum_i \text{A}\beta_i$$
   (In two-peptide assays, $F_{\text{tot}} = \text{A}\beta_{40} + \text{A}\beta_{42}$.)
3. **`T2a` (4th-Cycle Enzyme-Substrate Processivity Clock):**
   From sequential carboxypeptidase branching $k_{\text{cat},4}/k_{\text{off},4} = \exp(\Delta G_{\text{E-S}}/RT)$, where $\Delta\Delta G_{\text{E-S}}^{(37/42)}/RT = \Delta\ln(\text{A}\beta_{37}/\text{A}\beta_{42})$:
   $$T_{\text{AAO}} = \beta_0 + \beta_1\,\Delta\ln(\text{A}\beta_{37}/\text{A}\beta_{42})$$
   Sensitivity variants recorded alongside ordinary least squares (`OLS`): Huber-robust linear regression and a kinetic bounded-floor variant $T_{\text{AAO}} = T_{\min} + \exp(\alpha_0 + \alpha_1 \Delta\ln(\text{A}\beta_{37}/\text{A}\beta_{42}))$ with $T_{\min} = 22$ yr.
4. **`T2b` (Dual-Line 3rd+4th Cycle Partition Clock):**
   $$T_{\text{AAO}} = \beta_0 + \beta_1\,\Delta\ln\left(\frac{\text{A}\beta_{37}+\text{A}\beta_{38}}{\text{A}\beta_{42}+\text{A}\beta_{43}}\right)$$
5. **`T3` (Sequence-Evolution and Structural Pathogenicity Nulls):**
   `AlphaMissense`, `ESM1b`, `REVEL`, `CADD`, AlphaFold3 DSSP relative solvent accessibility (`RSA`), and cryo-EM Euclidean distance to catalytic `ASP257`/`ASP385` in `6IYC` and `7D8X`.

## 3. Zero-Refit Freezing Rule

Module 1 writes exact fitted parameters (`beta0`, `beta1`, wild-type reference baselines, residual SD, and LOD-handling indicators) to `results/module1_frozen_psen1_clock.json`. Module 2 loads only that frozen JSON file when evaluating `H1` through `H4`; zero slopes, intercepts, or harmonization offsets are refitted to external datasets.

## 4. Pre-Registered External Human Holdouts (`H1`–`H4`)

Primary evaluation metrics: `MAE` (yr), `RMSE` (yr), Pearson `r`, Spearman `rho`, out-of-sample $R^2_{\text{oos}} = 1 - \text{SSE}_{\text{model}} / \text{SSE}_{\text{train-mean}}$, and 2,000-resample paired bootstrap 95% confidence intervals for $\Delta\text{MAE} = \text{MAE}(T_0) - \text{MAE}(T_{2a/2b})$ and $\Delta\text{AUC}$.

- **`H1` (Independent Lab `PSEN1` Holdout):** `Petit et al. 2022` (`Psen1/2 dKO MEF`, `PMC9156411` `Table 1` and `PSEN1_Petit.csv`). Report overall matched, strictly disjoint (non-`Liu 2023`), and overlapping cross-lab reproducibility subsets.
- **`H2` (Independent Gene `PSEN2` Holdout):** `PMC11667513` `TABLE 1` (`74` `PSEN2` variants plus `21` homologous `PSEN2`–`PSEN1` pairs with reported human `AAO`), combined with measured human brain `PSEN1`/`PSEN2` stoichiometry (`GSE138852` entorhinal donor pools `AD1_AD2`..`Ct5_Ct6` and `GTEx v8` brain TPM). Pre-register three zero-refit allelic-compartment dilution rules mapping normalized ratio $r_{\text{mut}} = R_{\text{mut}}/R_{\text{WT}}$ to effective neuronal secreted ratio $r_{\text{eff}}(w) = (1 - w) + w\,r_{\text{mut}}$:
  - `P0` (Equal-paralog heterozygote): $r_{\text{eff}} = r_{\text{mut}}$.
  - `P1` (Measured neuronal transcript stoichiometry): $w_{\text{PSEN2}}/w_{\text{PSEN1}} = f_{\text{PSEN2}}^{(\text{neuron})}/(1 - f_{\text{PSEN2}}^{(\text{neuron})})$ from `GSE138852` neurons (also compared to `GTEx v8` bulk cortex/hippocampus TPM).
  - `P2` (Subcellular endolysosomal secretory-pool partitioning): `PSEN2` acidic-dileucine sorting limits extracellular secretory share to $f_{\text{sec,PSEN2}} = 0.15$ (`±35%` Monte Carlo `[0.10, 0.20]`).
  Also evaluate `ACMG` pathogenic/likely-pathogenic versus benign/likely-benign classification (`ROC-AUC`, `PR-AUC`) and derive the partial-identification interval $[w_{\text{lower}}, w_{\text{upper}}]$ implied by the `21` residue-matched `PSEN2`–`PSEN1` pairs.
- **`H3` (Cell-Free Liposome and Variant-Effect-Predictor Benchmark):** `Sun et al. 2017` (`177` `PSEN1` variants: `72` overlapping `Liu 2023`, `105` disjoint) and `Pillai` `PSEN1`/`PSEN2`/`APP` datasets with `AlphaMissense`, `ESM1b`, `REVEL`, `CADD`, `RSA`, and 3D catalytic-dyad distances.
- **`H4` (Living Human Sporadic CSF Holdout):** `PMC9464800` `Table 3` (`38 CN`, `25 MCI`, `16 AD`; total `79` samples). Explicit directional prediction: intracellular mutant processivity collapse lowers secreted `Aβ37/Aβ42`, whereas extracellular plaque-sink sequestration in sporadic AD selectively depletes CSF `Aβ42` relative to non-aggregating `Aβ37`, raising CSF `Aβ37/Aβ42` (opposite physical sign). Both raw signed and two-sided discrimination (`ROC-AUC`, `PR-AUC`, `Mann-Whitney U`) are reported.

## 5. Pre-Registered Cryo-EM Allosteric Stratification and GSM Simulation

- Structures: `7D8X` (`GZR` = `E2012` imidazole GSM, `FTO` = `L-685,458` active-site GSI) and `6IYC` (`APP-C83` substrate), audited programmatically against UniProt `P49768` (`PSEN1`), `P49810` (`PSEN2`), and `P05067` (`APP`).
- Three structural GSM pharmacogenomic tiers defined by minimum heavy-atom distance from `PSEN1` (or homologous `PSEN2`) residue to `GZR` in `7D8X`:
  - `Tier 1`: Direct GSM contact shell (`< 8.0 Å`).
  - `Tier 2`: `TM2-HL1-TM3-TM5` allosteric latch (`8.0–18.0 Å`).
  - `Tier 3`: Distal pore/cytosolic (`> 18.0 Å`).
- Clinical GSM pharmacology: `PMC13254515` `Table 5` (in vivo `APPSwe` brain `nivegacetor` `1, 3, 10, 30 mg/kg` and `GSI 30 mg/kg`) and `Table 6` (`WT PSEN1`, `PSEN1 E280A`, `WT PSEN2`, `PSEN2 N141I` `IC50`).
- Uncertainty quantification: Seeded `500`-draw `±35%` Monte Carlo ensemble reporting medians and 5th–95th percentile intervals across intervention start fractions $\tau_{\text{start}} \in \{0.0, 0.4, 0.7, 0.9\}$.

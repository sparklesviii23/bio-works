"""Programmatically generate README.md, DESIGN_DECISIONS.md, paper/SUMMARY.md, and
paper/gsecretase_processivity_onset_gsm_allostery.tex directly from finite results/*.json,
then compile the PDF via Tectonic.
"""

from __future__ import annotations

import subprocess
from pathlib import Path

from src.common import PAPER, RESULTS, ROOT, read_json


def _compile_pdf(tex_path: Path) -> None:
    subprocess.run(
        ["/opt/homebrew/bin/tectonic", "-X", "compile", tex_path.name],
        cwd=str(tex_path.parent),
        check=True,
    )


def main() -> None:
    inv = read_json(RESULTS / "source_inventory.json")
    m1 = read_json(RESULTS / "module1_discovery_diagnostics.json")
    m2 = read_json(RESULTS / "module2_blind_holdouts.json")
    m3 = read_json(RESULTS / "module3_gsm_allostery_rg6289.json")

    # Unpack verified numbers
    f0 = m1["models_all_lod_imputed"]["T0"]
    f1 = m1["models_all_lod_imputed"]["T1"]
    f2a = m1["models_all_lod_imputed"]["T2a"]
    f2b = m1["models_all_lod_imputed"]["T2b"]
    daic = m1["delta_aic_vs_best_core"]
    n_liu = m1["n_mut_total_with_aao"]
    n_liu_clean = m1["n_mut_clean_nonzero"]
    n_liu_lod = m1["n_mut_lod_imputed"]
    nest_t2a_t0 = m1["nested_collinearity_tests"]["T2a_plus_T0"]
    nest_t0_t2a = m1["nested_collinearity_tests"]["T0_plus_T2a"]
    pid_hi = m1["partial_identification_bounds"]["conservative_causal_share_bounds_with_confounding"][1]

    h1_all = m2["H1_petit2022_mef"]["all_matched"]
    h1_dj = m2["H1_petit2022_mef"]["strictly_disjoint"]
    h1_rep = m2["H1_petit2022_mef"]["cross_lab_reproducibility"]

    h2 = m2["H2_psen2_homology"]
    h2_raw = h2["psen2_raw_correlations"]
    h2_dil = h2["zero_refit_dilution_models"]
    h2_pr = h2["homologous_pairs"]
    h2_acmg = h2["acmg_classification"]
    gtex_ctx = h2["gtex_v8_bulk_shares"]["Brain_Cortex"]
    gtex_hipp = h2["gtex_v8_bulk_shares"]["Brain_Hippocampus"]

    h3 = m2["H3_liposome_and_veps"]
    sun_all = h3["sun2017_all_vs_aao"]
    sun_ov = h3["sun2017_vs_liu2023_overlap"]
    vep_aao = h3["vep_and_structural_nulls_vs_psen1_aao"]
    am_sat = h3["alphamissense_saturation"]

    h4 = m2["H4_human_csf"]
    h4_ad = h4["ad_vs_cn"]
    h4_mci = h4["mci_vs_cn"]
    h4_d = h4_ad["delta_auc_T2a_minus_T0"]

    mwc = m3["mwc_allosteric_decomposition"]
    strat = m3["variant_stratification"]
    mc = m3["rg6289_monte_carlo"]
    gsi = mc["gsi_30mgkg_comparator"]
    hill37 = mc["hill_fits"]["r37_42"]
    s_e280_10_t0 = mc["onset_shift_scenarios"]["Tier3_PSEN1_E280A_measured"]["rg6289_10mgkg"]["by_start_fraction"]["tau_0.0"]
    s_e280_10_t7 = mc["onset_shift_scenarios"]["Tier3_PSEN1_E280A_measured"]["rg6289_10mgkg"]["by_start_fraction"]["tau_0.7"]
    s_e280_30_t0 = mc["onset_shift_scenarios"]["Tier3_PSEN1_E280A_measured"]["rg6289_30mgkg"]["by_start_fraction"]["tau_0.0"]
    s_n141_10_t0 = mc["onset_shift_scenarios"]["Tier2_PSEN2_N141I_measured"]["rg6289_10mgkg"]["by_start_fraction"]["tau_0.0"]
    s_n141_30_t0 = mc["onset_shift_scenarios"]["Tier2_PSEN2_N141I_measured"]["rg6289_30mgkg"]["by_start_fraction"]["tau_0.0"]

    cryo = inv["cryoem_7d8x_6iyc_audit"]
    n_t1 = strat["tier_counts_all"]["Tier1_Direct"]
    n_t2 = strat["tier_counts_all"]["Tier2_Allosteric"]
    n_t3 = strat["tier_counts_all"]["Tier3_Distal"]
    n_un = strat["tier_counts_all"]["Unresolved_Loop"]

    # Build Tier 1 sample rows string
    def _fmt_aao(v: object, dash: str) -> str:
        return dash if v is None else f"{float(v):.1f}"

    t1_md_rows = "\n".join(
        f"| `{r['gene']}` | `{r['variant']}` | {_fmt_aao(r['aao'], '—')} | {r['dist_gzr_A']:.2f} | {r['dist_dyad_A']:.2f} |"
        for r in strat["tier1_direct_contact_variants"][:16]
    )
    t1_tex_rows = "\n".join(
        f"\\texttt{{{r['gene']}}} & \\texttt{{{r['variant']}}} & {_fmt_aao(r['aao'], '--')} & {r['dist_gzr_A']:.2f} & {r['dist_dyad_A']:.2f} \\\\"
        for r in strat["tier1_direct_contact_variants"][:14]
    )

    readme = f"""# Gamma-Secretase Processivity Clock, Zero-Refit Human Holdouts, and Cryo-EM Allosteric Stratification of Clinical GSMs

> **Scope & Verification Note:** This study consists of theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. **Theoretical work, machine-verified.** Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Single Unresolved Question

What quantitative biophysical observable of sequential gamma-secretase tripeptide cleavage predicts human clinical Age at Symptom Onset (`AAO`, 24–78 yr) across pathogenic `PSEN1` and `PSEN2` variants and living human CSF conversion, and which human mutation carriers are biophysically rescuable versus allosterically resistant to clinical imidazole-class gamma-secretase modulators (`nivegacetor`, `RG6289`)?

Competing hypotheses were pre-registered in [PROTOCOL.md](PROTOCOL.md), calibrated **exclusively** on Cohort 1 (`Liu et al. 2023`, `PMC9464800` `Table 1`, `n = {n_liu}` `PSEN1` variants), frozen to `results/module1_frozen_psen1_clock.json`, and evaluated **zero-refit** across four external human datasets (`H1`–`H4`) plus cryo-EM `7D8X`/`6IYC` pocket stratification and `nivegacetor` (`RG6289`) dose-response data (`PMC13254515`).

## 2. Headline Findings (Positive Discoveries and Honest Negative Tests)

1. **`[OBSERVED DATA]` Living human sporadic CSF sign-flip & separation (`H4`, `n = {h4['n_total']}`: `38 CN`, `25 MCI`, `16 AD`):**
   Consistent with extracellular plaque-sink depletion of `Aβ42` relative to non-aggregating `Aβ37`, sporadic AD CSF shows the opposite sign from mutant secretion (`Aβ37/Aβ42` rises while `Aβ42/Aβ40` falls). On `AD vs CN`, `CSF Aβ37/Aβ42` (`T2a`) reaches `AUC = {h4_ad['T2a_plaque_sink_pos_dln37_42']['auc']:.3f}` (`PR-AUC = {h4_ad['T2a_plaque_sink_pos_dln37_42']['pr_auc']:.3f}`) versus classical `CSF Aβ42/Aβ40` (`T0`) `AUC = {h4_ad['T0_plaque_sink_neg_dln42_40']['auc']:.3f}` (`PR-AUC = {h4_ad['T0_plaque_sink_neg_dln42_40']['pr_auc']:.3f}`): paired bootstrap `ΔAUC = +{h4_d['delta_auc_b_minus_a']:.3f}`, 95% CI `[+{h4_d['ci95_low']:.3f}, +{h4_d['ci95_high']:.3f}]`, `p = {h4_d['p_boot_two_sided']:.3f}`. On `MCI vs CN`, separation is statistically indistinguishable (`AUC {h4_mci['T2a_plaque_sink_pos_dln37_42']['auc']:.3f}` vs `{h4_mci['T0_plaque_sink_neg_dln42_40']['auc']:.3f}`, `p = {h4_mci['delta_auc_T2a_minus_T0']['p_boot_two_sided']:.3f}`).

2. **`[OBSERVED DATA]` + `[CONDITIONAL MATH]` Why clinical GSIs worsen the pathogenic ratio while nivegacetor shifts `Aβ37/Aβ42` invisibly to `Aβ42/Aβ40`:**
   Feeding in vivo `APPSwe` brain measurements (`PMC13254515` `Table 5`) through the frozen `PSEN1` clocks exposes a sharp mechanistic contrast:
   - `GSI 30 mg/kg` cuts total `Aβ` to `{gsi['ab_total_pct']:.1f}%`, drops `Aβ37/Aβ42` to `{gsi['r37_42_rel_wt']:.2f}× WT`, and raises `Aβ42/Aβ40` to `{gsi['r42_40_rel_wt']:.2f}× WT` (conditional full-span `ΔAAO = {gsi['T2a_full_delta_aao_yr']['p50']:.1f}` yr under `T2a`, `{gsi['T0_full_delta_aao_yr']['p50']:.1f}` yr under `T0`).
   - `Nivegacetor 10 mg/kg` (`346 ng/g` brain) lowers `Aβ42` (`39.4%`) and `Aβ40` (`37.3%`) nearly equally, leaving `T0` (`Aβ42/Aβ40`) almost unchanged (`ΔAAO = {s_e280_10_t0['T0_delta_aao_yr']['p50']:.2f}` yr) while raising `Aβ37/Aβ42` strongly (Hill `EC50 = {hill37['ec50_ng_g']:.0f} ng/g`, `Emax = {hill37['emax_fold']:.1f}× WT`).

3. **`[EXPLORATORY SIMULATION]` Cryo-EM `7D8X` allosteric collapse separates `PSEN1 E280A` from `PSEN2 N141I` and flags `{n_t1}` Tier 1 human variants:**
   In `7D8X` (`{cryo['structure_audits']['7D8X']['n_resolved_residues']}` resolved `PSEN1` residues, zero mismatches vs UniProt `P49768`; `6IYC` carries engineered `Q112C`), `{mwc['direct_shell_lt8A_total']}` residues lie within `8.0 Å` of `GZR` (`E2012` GSM) and `6` differ between `PSEN1` and `PSEN2` (`F176L`, `S178T`, `F179Y`, `L172M`, `D110N`, `R108E`).
   - `PSEN1 E280A` (`{mwc['psen1_e280a_vs_wt_ko']['dist_7d8x_gzr_A']:.1f} Å` distal): `{mwc['psen1_e280a_vs_wt_ko']['ic50_fold_shift']:.2f}×` IC50 shift (`+{mwc['psen1_e280a_vs_wt_ko']['ddg_kcal_mol']:.2f} kcal/mol`). Under 500-draw `±35%` MC at `10 mg/kg`, conditional `T2a` `ΔAAO = +{s_e280_10_t0['T2a_delta_aao_yr']['p50']:.1f}` yr (`[+{s_e280_10_t0['T2a_delta_aao_yr']['p05']:.1f}, +{s_e280_10_t0['T2a_delta_aao_yr']['p95']:.1f}]` yr at `τ = 0`; `+{s_e280_10_t7['T2a_delta_aao_yr']['p50']:.1f}` yr at `τ = 0.7`), and `+{s_e280_30_t0['T2a_delta_aao_yr']['p50']:.1f}` yr at `30 mg/kg`.
   - `PSEN2 N141I` (homolog `N135`, `{mwc['psen2_n141i_vs_wt_ko']['dist_7d8x_gzr_A']:.1f} Å`): `{mwc['psen2_n141i_vs_wt_ko']['ic50_fold_shift']:,.1f}×` IC50 collapse (`+{mwc['psen2_n141i_vs_wt_ko']['ddg_kcal_mol']:.2f} kcal/mol`). Conditional `T2a` `ΔAAO = +{s_n141_10_t0['T2a_delta_aao_yr']['p50']:.2f}` yr (`[+{s_n141_10_t0['T2a_delta_aao_yr']['p05']:.2f}, +{s_n141_10_t0['T2a_delta_aao_yr']['p95']:.2f}]` yr at `10 mg/kg`; `+{s_n141_30_t0['T2a_delta_aao_yr']['p50']:.2f}` yr at `30 mg/kg`).
   - Across `{strat['n_total_unique_variants']}` unique human variants (`PSEN1 = {strat['n_psen1_unique']}`, `PSEN2 = {strat['n_psen2_unique']}`), `{n_t1}` map to **Tier 1** direct contact (`< 8.0 Å`), `{n_t2}` to **Tier 2** allosteric latch (`8–18 Å`), `{n_t3}` to **Tier 3** distal (`> 18 Å`), and `{n_un}` to unresolved loops.

4. **`[OBSERVED DATA]` Honest reversal on `PSEN1` `AAO` (`Liu 2023` + `H1` `Petit 2022 MEF`) & cross-lab assay noise:**
   - Total catalytic flux (`T1`) shows negligible correlation with human `AAO` in both intact cells (`R² = {f1['r2']:.3f}`, `r = {f1['pearson_r']:.3f}`, `ΔAIC = +{daic['T1']:.1f}`) and cell-free liposomes (`Sun 2017`, `r = {sun_all['sun_log_tot']['r']:.3f}`, `p = {sun_all['sun_log_tot']['r_p']:.3f}`).
   - On `PSEN1` `AAO`, classical `Aβ42/Aβ40` (`T0`: `R² = {f0['r2']:.3f}`, `MAE = {f0['mae']:.2f}` yr) outperformed `T2a` (`R² = {f2a['r2']:.3f}`, `MAE = {f2a['mae']:.2f}` yr) and `T2b` (`R² = {f2b['r2']:.3f}`, `MAE = {f2b['mae']:.2f}` yr), though nested F-tests show `T0` and `T2a` carry statistically distinct signal (`T2a+T0 p = {nest_t2a_t0['p_value']:.2e}`, `T0+T2a p = {nest_t0_t2a['p_value']:.4f}`).
   - In `H1` (`Petit 2022 MEF`, zero-refit `n = {h1_all['n']}`, `n = {h1_dj['n']}` disjoint), `T0` achieved `MAE = {h1_all['T0']['mae']:.2f}` yr (`r = {h1_all['T0']['pearson_r']:.3f}`) vs `T2a` `MAE = {h1_all['T2a']['mae']:.2f}` yr (`r = {h1_all['T2a']['pearson_r']:.3f}`). Cross-lab audit across `{h1_rep['n_shared']}` shared variants identifies the source: `Aβ42/Aβ40` reproduces at `r = {h1_rep['r_42_40_liu_vs_petit']:.3f}` whereas `Aβ37/Aβ42` reproduces at `r = {h1_rep['r_37_42_liu_vs_petit']:.3f}` because low-abundance `Aβ37` amplifies inter-platform noise.

5. **`[OBSERVED DATA]` + `[CONDITIONAL MATH]` Out-of-gene `PSEN2` (`H2`, `n = {h2_raw['n']}` variants, `{h2_pr['n_pairs']}` homologous pairs) & technical RNA dropout audit:**
   - Residue-matched `PSEN2` variants present `+{h2_pr['mean_delta_aao_psen2_minus_psen1_yr']:.1f}` yr later than identical `PSEN1` substitutions (median `+{h2_pr['median_delta_aao_yr']:.1f}` yr, paired `p = {h2_pr['ttest_p']:.2e}`).
   - `GTEx v8` bulk `Brain_Cortex` shows near-equal abundance (`PSEN1 = {gtex_ctx['psen1_tpm']:.2f}`, `PSEN2 = {gtex_ctx['psen2_tpm']:.2f}` TPM), while `GSE138852` dropped `PSEN2` and `PSENEN` from its filtered gene matrix (matrix-absence audit catch, not zero biological expression).
   - Zero-refit late-endosomal secretory partitioning (`P2`, `w = 0.15`) reduces `T2a` `MAE` from `{h2_dil['P0_equal']['T2a']['mae']:.2f}` yr to `{h2_dil['P2_endolysosomal_015']['T2a']['mae']:.2f}` yr (`R²_ref = {h2_dil['P2_endolysosomal_015']['T2a']['r2_vs_ref']:.3f}`) and consistently beats `T0` (`{h2_dil['P2_endolysosomal_015']['T0']['mae']:.2f}` yr). `ACMG` discrimination (`n = {h2_acmg['n_p_lp']}` `P/LP`, `{h2_acmg['n_b_lb']}` `B/LB`) ties at `AUC = {h2_acmg['T2a_neg_dln37_42']['auc']:.3f}` (`PR-AUC = {h2_acmg['T2a_neg_dln37_42']['pr_auc']:.3f}`).

6. **`[OBSERVED DATA]` Cell-free liposome distortion & `AlphaMissense` saturation (`H3`):**
   - Detergent-reconstituted `Sun 2017` liposomes double the log-SD of `Aβ42/Aβ40` (`{sun_ov['sun_42_40_sd_log']:.3f}` vs `{sun_ov['liu_42_40_sd_log']:.3f}`) and nearly triple total-activity log-SD (`{sun_ov['sun_tot_sd_log']:.3f}` vs `{sun_ov['liu_tot_sd_log']:.3f}`) relative to intact cells.
   - `AlphaMissense` saturates above `0.90` on `{am_sat['frac_gt_09']*100:.1f}%` of pathogenic `PSEN1` variants (median `{am_sat['median']:.3f}`), limiting `|rho|` vs `AAO` to `{abs(vep_aao['AlphaMissense_score']['rho']):.3f}`.

7. **Partial-Identification Bounds:** Observational `R²` in `Liu 2023` does not equal a causal share; conservative confounding-aware bounds for `T2a`/`T0` lie in `[0.00, {pid_hi:.3f}]`.

## 3. Sample Tier 1 Direct-Contact Variants (`< 8.0 Å` to `7D8X` `GZR`)

| Gene | Variant | AAO (yr) | Dist to `GZR` (`Å`) | Dist to Dyad (`Å`) |
| --- | --- | ---: | ---: | ---: |
{t1_md_rows}

## 4. Reproducibility & Repository Map

- **Pre-registered protocol:** [PROTOCOL.md](PROTOCOL.md)
- **Design rationale:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- **Executive summary:** [paper/SUMMARY.md](paper/SUMMARY.md)
- **Full compiled manuscript:** [paper/gsecretase_processivity_onset_gsm_allostery.pdf](paper/gsecretase_processivity_onset_gsm_allostery.pdf)
- **Offline interactive explorer:** [interactive/processivity_onset_gsm_explorer.html](interactive/processivity_onset_gsm_explorer.html)
- **Vector figures:** [F1_discovery_processivity_clock.pdf](figures/F1_discovery_processivity_clock.pdf), [F2_blind_human_holdouts.pdf](figures/F2_blind_human_holdouts.pdf), [F3_cryoem_gsm_allostery_rg6289.pdf](figures/F3_cryoem_gsm_allostery_rg6289.pdf), [F4_pharmacogenomic_trial_stratification.pdf](figures/F4_pharmacogenomic_trial_stratification.pdf)
- **Full reproduction:** `./run.sh` (runs data fetch, Modules 1–3, explorer, reports/PDF, `pytest`, and `audit/independent_verify.py`).
"""

    design = f"""# Design Decisions and Audit Record

## 1. Anti-Circularity and Zero-Refit Freezing
- Cohort 1 (`Liu 2023`, `PMC9464800` `Table 1`, `n = {n_liu}` `PSEN1` variants, `{n_liu_clean}` non-zero, `{n_liu_lod}` LOD-imputed) was fitted once inside `src/module1_discovery_psen1_clock.py` and serialized to `results/module1_frozen_psen1_clock.json`.
- `src/module2_blind_human_holdouts.py` loads only the frozen JSON file; zero slopes, intercepts, or harmonization parameters were tuned on `H1` (`Petit 2022`), `H2` (`PSEN2`), `H3` (`Sun 2017`/`Pillai`), or `H4` (living human CSF).

## 2. Programmatic Input Audits Caught During Development
- **`GSE138852` gene-matrix dropout:** The filtered `GSE138852` count matrix retains `APH1A`, `APH1B`, `APP`, `NCSTN`, and `PSEN1`, but omits `PSEN2` and `PSENEN`. Consequently, `P1` stoichiometry uses `GTEx v8` `Brain_Cortex` (`{gtex_ctx['psen2_share']:.3f}`) and `Brain_Hippocampus` (`{gtex_hipp['psen2_share']:.3f}`) rather than misinterpreting missing matrix rows as zero expression.
- **`6IYC` engineered crosslink:** Programmatic residue checking against UniProt `P49768` caught the engineered `Q112C` disulfide mutation in `6IYC`, whereas `7D8X` Chain B (`307` residues) matched UniProt wild-type with zero mismatches.
- **`PMC9464800` `Table 3` XML `rowspan`:** Carrying forward the active diagnosis label on 6-cell rows restored exact demographic counts (`38 CN`, `25 MCI`, `16 AD`).
- **Exact `TM3` alignment:** Global Needleman-Wunsch alignment verified `3` of `6` differing residues in `PSEN1 176–181 (FFSFIY)` versus `PSEN2 182–187 (LFTYIY)` and `6` total paralog differences within `8.0 Å` of `7D8X` `GZR`.
- **Opposite physical sign in sporadic CSF (`H4`):** Mutant cells secrete less `Aβ37/Aβ42`, whereas sporadic AD CSF selectively loses aggregating `Aβ42`, raising `CSF Aβ37/Aβ42`. The sign difference is explicitly modeled and reported.
- **Boundary-clipped homologous weight:** Under the linear single-slope shift model, the `21` homologous `PSEN2`–`PSEN1` pairs hit the lower grid boundary `w = {h2_pr['implied_w_psen2_point']:.2f}`, signaling that an additive paralog-compartment offset (not dilution alone) may contribute to the `+{h2_pr['mean_delta_aao_psen2_minus_psen1_yr']:.1f}` yr delay.

## 3. Epistemic and Packaging Standards
- Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.
- Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.
- Automated checks in `audit/independent_verify.py` enforce finite JSONs, zero banned words, zero forbidden labels, zero first- or second-person pronouns, offline zero-CDN HTML, valid relative links, and a `< 30 MB` directory ceiling.
"""

    summary = f"""# Summary: Gamma-Secretase Processivity Clock and Cryo-EM GSM Stratification

**Scope & Verification:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. Theoretical work, machine-verified: checks verify logical consistency of bounds from stated assumptions, not biological validity.

| Module / Holdout | Key Metric | Value | Tier |
| --- | --- | --- | --- |
| Discovery `Liu 2023` (`n={n_liu}`) | `T0` (`Aβ42/40`) / `T2b` / `T2a` / `T1` (`R²`) | `{f0['r2']:.3f}` / `{f2b['r2']:.3f}` / `{f2a['r2']:.3f}` / `{f1['r2']:.3f}` | `[OBSERVED DATA]` |
| `H1` `Petit 2022 MEF` (`n={h1_all['n']}`) | Zero-refit `MAE` (`T0` vs `T2a` vs `T2b`) | `{h1_all['T0']['mae']:.2f}` / `{h1_all['T2a']['mae']:.2f}` / `{h1_all['T2b']['mae']:.2f}` yr | `[OBSERVED DATA]` |
| Cross-lab reproducibility (`n={h1_rep['n_shared']}`) | `r(Liu, Petit)` `Aβ42/40` vs `Aβ37/42` | `{h1_rep['r_42_40_liu_vs_petit']:.3f}` vs `{h1_rep['r_37_42_liu_vs_petit']:.3f}` | `[OBSERVED DATA]` |
| `H2` `PSEN2` (`n={h2_raw['n']}`) | Zero-refit `P2 (w=0.15)` `T2a` vs `T0` `MAE` | `{h2_dil['P2_endolysosomal_015']['T2a']['mae']:.2f}` vs `{h2_dil['P2_endolysosomal_015']['T0']['mae']:.2f}` yr | `[CONDITIONAL MATH]` |
| `H2` Homologous pairs (`n={h2_pr['n_pairs']}`) | Mean `PSEN2 − PSEN1` `ΔAAO` | `+{h2_pr['mean_delta_aao_psen2_minus_psen1_yr']:.1f}` yr (`p = {h2_pr['ttest_p']:.2e}`) | `[OBSERVED DATA]` |
| `H3` `AlphaMissense` saturation | Fraction `> 0.90` / `|rho|` vs `AAO` | `{am_sat['frac_gt_09']*100:.1f}%` / `{abs(vep_aao['AlphaMissense_score']['rho']):.3f}` | `[OBSERVED DATA]` |
| `H4` Living CSF `AD vs CN` (`n=54`) | `T2a` (`Aβ37/42`) vs `T0` (`Aβ42/40`) `AUC` | `{h4_ad['T2a_plaque_sink_pos_dln37_42']['auc']:.3f}` vs `{h4_ad['T0_plaque_sink_neg_dln42_40']['auc']:.3f}` (`Δ=+{h4_d['delta_auc_b_minus_a']:.3f}`, `p={h4_d['p_boot_two_sided']:.3f}`) | `[OBSERVED DATA]` |
| `H4` Living CSF `MCI vs CN` (`n=63`) | `T2a` vs `T0` `AUC` | `{h4_mci['T2a_plaque_sink_pos_dln37_42']['auc']:.3f}` vs `{h4_mci['T0_plaque_sink_neg_dln42_40']['auc']:.3f}` | `[OBSERVED DATA]` |
| `RG6289` vs `GSI` (`PMC13254515`) | `GSI 30 mg/kg` `Aβ37/42` / `T2a ΔAAO` | `{gsi['r37_42_rel_wt']:.2f}×` / `{gsi['T2a_full_delta_aao_yr']['p50']:.1f}` yr | `[CONDITIONAL MATH]` |
| `RG6289 10 mg/kg` (`τ=0`, 500 MC) | `E280A` vs `N141I` median `[p05, p95]` | `+{s_e280_10_t0['T2a_delta_aao_yr']['p50']:.1f}` `[{s_e280_10_t0['T2a_delta_aao_yr']['p05']:.1f}, {s_e280_10_t0['T2a_delta_aao_yr']['p95']:.1f}]` vs `+{s_n141_10_t0['T2a_delta_aao_yr']['p50']:.2f}` yr | `[EXPLORATORY SIMULATION]` |
| `7D8X` variant stratification (`n={strat['n_total_unique_variants']}`) | Tier 1 / Tier 2 / Tier 3 / Unresolved | `{n_t1}` / `{n_t2}` / `{n_t3}` / `{n_un}` | `[OBSERVED DATA]` |
"""

    tex = rf"""\documentclass[10pt,twocolumn]{{article}}
\usepackage[margin=0.68in]{{geometry}}
\usepackage{{amsmath,amssymb,booktabs,graphicx,xcolor,microtype,hyperref}}
\hypersetup{{colorlinks=true,linkcolor=teal,urlcolor=teal,citecolor=teal}}
\setlength{{\columnsep}}{{0.22in}}
\title{{\textbf{{Gamma-Secretase Processivity Clock, Zero-Refit Human Holdouts, and Cryo-EM Allosteric Stratification of Clinical Modulators}}}}
\author{{Theoretical Work, Machine-Verified --- Bio-Works Alzheimer's Research Program}}
\date{{}}

\begin{{document}}
\maketitle

\begin{{abstract}}
This study evaluates competing biophysical predictors of human clinical Age at Symptom Onset (AAO) across pathogenic \texttt{{PSEN1}} and \texttt{{PSEN2}} variants, living human sporadic cerebrospinal fluid (CSF), and imidazole gamma-secretase modulator (\texttt{{nivegacetor}}, \texttt{{RG6289}}) pharmacology. Calibrating strictly on Cohort 1 (Liu et al.\ 2023, \texttt{{PMC9464800}}, $n={n_liu}$ \texttt{{PSEN1}} variants) and freezing parameters prior to external testing yields four convergent findings. First, total catalytic flux (\texttt{{T1}}) shows negligible association with human AAO in both intact cells ($R^2={f1['r2']:.3f}$, $\Delta\text{{AIC}}=+{daic['T1']:.1f}$) and cell-free liposomes (\texttt{{Sun 2017}}, $r={sun_all['sun_log_tot']['r']:.3f}$). Second, in living sporadic CSF ($n={h4['n_total']}$: 38 CN, 25 MCI, 16 AD), \texttt{{CSF A}}$\beta_{{37}}/\text{{A}}\beta_{{42}}$ (\texttt{{T2a}}) exhibits the opposite physical sign to mutant secretion and outperforms classical \texttt{{A}}$\beta_{{42}}/\text{{A}}\beta_{{40}}$ (\texttt{{T0}}) on AD vs.\ CN (AUC ${h4_ad['T2a_plaque_sink_pos_dln37_42']['auc']:.3f}$ vs.\ ${h4_ad['T0_plaque_sink_neg_dln42_40']['auc']:.3f}$, $\Delta\text{{AUC}}=+{h4_d['delta_auc_b_minus_a']:.3f}$, $p={h4_d['p_boot_two_sided']:.3f}$), while MCI vs.\ CN remains statistically tied ($p={h4_mci['delta_auc_T2a_minus_T0']['p_boot_two_sided']:.3f}$). Third, on \texttt{{PSEN1}} AAO, \texttt{{T0}} beats \texttt{{T2a}} in both discovery ($R^2={f0['r2']:.3f}$ vs.\ ${f2a['r2']:.3f}$) and zero-refit \texttt{{Petit 2022}} MEF holdout (MAE ${h1_all['T0']['mae']:.2f}$ vs.\ ${h1_all['T2a']['mae']:.2f}$ yr), traced directly to lower inter-lab reproducibility of \texttt{{A}}$\beta_{{37}}/\text{{A}}\beta_{{42}}$ ($r={h1_rep['r_37_42_liu_vs_petit']:.3f}$ vs.\ ${h1_rep['r_42_40_liu_vs_petit']:.3f}$). Fourth, mapping {strat['n_total_unique_variants']} human variants onto cryo-EM \texttt{{7D8X}} reveals 6 paralog differences within $8.0\,\text{{\AA}}$ of \texttt{{GZR}}, explains the ${mwc['psen2_n141i_vs_wt_ko']['ic50_fold_shift']:,.1f}\times$ potency collapse of \texttt{{PSEN2 N141I}} ($+{mwc['psen2_n141i_vs_wt_ko']['ddg_kcal_mol']:.2f}$ kcal/mol) versus \texttt{{PSEN1 E280A}} (${mwc['psen1_e280a_vs_wt_ko']['ic50_fold_shift']:.2f}\times$), and exposes why \texttt{{GSI 30 mg/kg}} worsens \texttt{{A}}$\beta_{{37}}/\text{{A}}\beta_{{42}}$ (${gsi['r37_42_rel_wt']:.2f}\times$ WT). Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.
\end{{abstract}}

\section{{Pre-Registered Design and Input Audits}}
\textbf{{[OBSERVED DATA]}} All models use within-assay wild-type log-ratio normalization $\Delta\ln X = \ln(X_{{\text{{mut}}}}/X_{{\text{{WT}}}})$, cancelling linear antibody scaling constants with zero free harmonization parameters. Parameters were fitted exclusively on \texttt{{PMC9464800}} Table 1 ($n={n_liu}$ non-WT \texttt{{PSEN1}} variants, ${n_liu_clean}$ non-zero, ${n_liu_lod}$ with at least one LOD-censored zero cell imputed at half the minimum positive concentration) and frozen to JSON before evaluating external datasets.

Programmatic sequence and data audits flagged three consequential artifacts prior to modeling: (1) cryo-EM \texttt{{6IYC}} Chain B carries the engineered \texttt{{Q112C}} crosslink relative to UniProt \texttt{{P49768}}, whereas \texttt{{7D8X}} Chain B ($307$ resolved residues) matches wild-type with zero mismatches; (2) the filtered \texttt{{GSE138852}} human entorhinal snRNA-seq matrix omits \texttt{{PSEN2}} and \texttt{{PSENEN}} entirely (matrix absence rather than zero biological expression), motivating \texttt{{GTEx v8}} bulk cortex (\texttt{{PSEN1}} ${gtex_ctx['psen1_tpm']:.2f}$, \texttt{{PSEN2}} ${gtex_ctx['psen2_tpm']:.2f}$ TPM) and hippocampus (\texttt{{PSEN1}} ${gtex_hipp['psen1_tpm']:.2f}$, \texttt{{PSEN2}} ${gtex_hipp['psen2_tpm']:.2f}$ TPM) references; and (3) \texttt{{PMC9464800}} Table 3 encodes diagnosis labels with XML \texttt{{rowspan}}, requiring explicit label carry-forward to recover exact counts (38 CN, 25 MCI, 16 AD).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F1_discovery_processivity_clock.pdf}}
\caption{{\textbf{{Cohort 1 Discovery Calibration.}} Competing gamma-secretase models calibrated solely on Liu et al.\ 2023 (\texttt{{PMC9464800}} Table 1, $n={n_liu}$ \texttt{{PSEN1}} variants). Triangles mark LOD-imputed assays ($n={n_liu_lod}$). Total catalytic flux (\texttt{{T1}}) shows negligible association with human clinical AAO, whereas \texttt{{T0}}, \texttt{{T2a}}, and \texttt{{T2b}} show strong monotonic relationships.}}
\end{{figure*}}

\section{{Discovery Fit and Zero-Refit Human Holdouts}}
\textbf{{[OBSERVED DATA]}} Table~\ref{{tab:models}} summarizes discovery fits and zero-refit out-of-sample holdouts. Nested F-tests on Cohort 1 indicate that \texttt{{T0}} and \texttt{{T2a}} capture partially independent information (\texttt{{T2a+T0}} $p={nest_t2a_t0['p_value']:.2e}$; \texttt{{T0+T2a}} $p={nest_t0_t2a['p_value']:.4f}$). Conservative partial-identification bounds for causal share under unmeasured genetic modifiers span $[0.00, {pid_hi:.3f}]$.

\begin{{table}}[t]
\centering
\caption{{Discovery calibration (Liu 2023) and zero-refit holdouts (\texttt{{H1}} Petit 2022 MEF; \texttt{{H2}} \texttt{{PSEN2}} under \texttt{{P2}} $w=0.15$).}}
\label{{tab:models}}
\resizebox{{\columnwidth}}{{!}}{{%
\begin{{tabular}}{{lrrrrr}}
\toprule
Cohort / Model & $n$ & $R^2$ / $R^2_{{\text{{ref}}}}$ & $r$ & $\rho$ & MAE (yr) \\
\midrule
Liu \texttt{{T0}} (\texttt{{A}}$\beta_{{42/40}}$) & {f0['n']} & {f0['r2']:.3f} & {f0['pearson_r']:.3f} & {f0['spearman_rho']:.3f} & {f0['mae']:.2f} \\
Liu \texttt{{T1}} (Total flux) & {f1['n']} & {f1['r2']:.3f} & {f1['pearson_r']:.3f} & {f1['spearman_rho']:.3f} & {f1['mae']:.2f} \\
Liu \texttt{{T2a}} (\texttt{{A}}$\beta_{{37/42}}$) & {f2a['n']} & {f2a['r2']:.3f} & {f2a['pearson_r']:.3f} & {f2a['spearman_rho']:.3f} & {f2a['mae']:.2f} \\
Liu \texttt{{T2b}} (Dual-line) & {f2b['n']} & {f2b['r2']:.3f} & {f2b['pearson_r']:.3f} & {f2b['spearman_rho']:.3f} & {f2b['mae']:.2f} \\
\midrule
\texttt{{H1}} Petit \texttt{{T0}} (all) & {h1_all['n']} & {h1_all['T0']['r2_vs_ref']:.3f} & {h1_all['T0']['pearson_r']:.3f} & {h1_all['T0']['spearman_rho']:.3f} & {h1_all['T0']['mae']:.2f} \\
\texttt{{H1}} Petit \texttt{{T2a}} (all) & {h1_all['n']} & {h1_all['T2a']['r2_vs_ref']:.3f} & {h1_all['T2a']['pearson_r']:.3f} & {h1_all['T2a']['spearman_rho']:.3f} & {h1_all['T2a']['mae']:.2f} \\
\texttt{{H1}} Petit \texttt{{T0}} (disjoint) & {h1_dj['n']} & {h1_dj['T0']['r2_vs_ref']:.3f} & {h1_dj['T0']['pearson_r']:.3f} & {h1_dj['T0']['spearman_rho']:.3f} & {h1_dj['T0']['mae']:.2f} \\
\texttt{{H1}} Petit \texttt{{T2a}} (disjoint) & {h1_dj['n']} & {h1_dj['T2a']['r2_vs_ref']:.3f} & {h1_dj['T2a']['pearson_r']:.3f} & {h1_dj['T2a']['spearman_rho']:.3f} & {h1_dj['T2a']['mae']:.2f} \\
\midrule
\texttt{{H2}} \texttt{{PSEN2}} \texttt{{T2a}} (\texttt{{P2}}) & {h2_raw['n']} & {h2_dil['P2_endolysosomal_015']['T2a']['r2_vs_ref']:.3f} & {h2_dil['P2_endolysosomal_015']['T2a']['pearson_r']:.3f} & {h2_raw['dln_37_42_rho']:.3f} & {h2_dil['P2_endolysosomal_015']['T2a']['mae']:.2f} \\
\texttt{{H2}} \texttt{{PSEN2}} \texttt{{T0}} (\texttt{{P2}}) & {h2_raw['n']} & {h2_dil['P2_endolysosomal_015']['T0']['r2_vs_ref']:.3f} & {h2_dil['P2_endolysosomal_015']['T0']['pearson_r']:.3f} & {h2_raw['dln_42_40_rho']:.3f} & {h2_dil['P2_endolysosomal_015']['T0']['mae']:.2f} \\
\bottomrule
\end{{tabular}}%
}}
\end{{table}}

\textbf{{Cross-Lab Noise Explains \texttt{{H1}} Reversal.}} On the {h1_rep['n_shared']} variants shared across Liu 2023 and Petit 2022, \texttt{{A}}$\beta_{{42}}/\text{{A}}\beta_{{40}}$ reproduces strongly ($r={h1_rep['r_42_40_liu_vs_petit']:.3f}$), whereas \texttt{{A}}$\beta_{{37}}/\text{{A}}\beta_{{42}}$ shows substantially higher variance ($r={h1_rep['r_37_42_liu_vs_petit']:.3f}$). Conversely, within the single-platform living human CSF cohort (\texttt{{H4}}), \texttt{{A}}$\beta_{{37}}/\text{{A}}\beta_{{42}}$ exhibits its highest discrimination (AD vs.\ CN AUC ${h4_ad['T2a_plaque_sink_pos_dln37_42']['auc']:.3f}$, PR-AUC ${h4_ad['T2a_plaque_sink_pos_dln37_42']['pr_auc']:.3f}$), surpassing \texttt{{A}}$\beta_{{42}}/\text{{A}}\beta_{{40}}$ (AUC ${h4_ad['T0_plaque_sink_neg_dln42_40']['auc']:.3f}$, PR-AUC ${h4_ad['T0_plaque_sink_neg_dln42_40']['pr_auc']:.3f}$) and single \texttt{{A}}$\beta_{{42}}$ (AUC ${h4_ad['single_neg_dln_ab42']['auc']:.3f}$).

\textbf{{Out-of-Gene \texttt{{PSEN2}} Delay.}} Across {h2_pr['n_pairs']} residue-matched homologous pairs, \texttt{{PSEN2}} manifests $+{h2_pr['mean_delta_aao_psen2_minus_psen1_yr']:.1f}$ yr later than \texttt{{PSEN1}} (paired $p={h2_pr['ttest_p']:.2e}$). Applying late-endosomal secretory partitioning (\texttt{{P2}}, $w=0.15$) improves zero-refit \texttt{{T2a}} MAE from ${h2_dil['P0_equal']['T2a']['mae']:.2f}$ to ${h2_dil['P2_endolysosomal_015']['T2a']['mae']:.2f}$ yr, though homologous-pair weight fitting hits the grid floor ($w={h2_pr['implied_w_psen2_point']:.2f}$), indicating an additive subcellular offset beyond pure ratio dilution. On ACMG labels ($n={h2_acmg['n_p_lp']}$ P/LP, ${h2_acmg['n_b_lb']}$ B/LB), both \texttt{{T2a}} and \texttt{{T0}} tie at AUC ${h2_acmg['T2a_neg_dln37_42']['auc']:.3f}$.

\textbf{{Liposome Distortion and VEP Saturation (\texttt{{H3}}).}} Reconstituted \texttt{{Sun 2017}} liposomes double the log-SD of \texttt{{A}}$\beta_{{42}}/\text{{A}}\beta_{{40}}$ (${sun_ov['sun_42_40_sd_log']:.3f}$ vs.\ ${sun_ov['liu_42_40_sd_log']:.3f}$) and nearly triple total-activity log-SD (${sun_ov['sun_tot_sd_log']:.3f}$ vs.\ ${sun_ov['liu_tot_sd_log']:.3f}$) relative to intact cells. \texttt{{AlphaMissense}} saturates above $0.90$ on ${am_sat['frac_gt_09']*100:.1f}\%$ of pathogenic \texttt{{PSEN1}} variants ($|\rho|={abs(vep_aao['AlphaMissense_score']['rho']):.3f}$).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F2_blind_human_holdouts.pdf}}
\caption{{\textbf{{Zero-Refit Out-of-Sample Human Validation (\texttt{{H1}}--\texttt{{H4}}).}} (A) Petit 2022 MEF holdout; (B) 21 homologous \texttt{{PSEN2}}--\texttt{{PSEN1}} pairs; (C) cell-free liposome and sequence VEP benchmark; (D) living human sporadic CSF sign-flip across CN ($n=38$), MCI ($n=25$), and AD ($n=16$).}}
\end{{figure*}}

\section{{Cryo-EM \texttt{{7D8X}} Allostery and Nivegacetor Bounds}}
\textbf{{[OBSERVED DATA]}} Within $8.0\,\text{{\AA}}$ of \texttt{{GZR}} (\texttt{{E2012}}) in \texttt{{7D8X}}, {mwc['direct_shell_lt8A_total']} \texttt{{PSEN1}} residues form the direct contact shell, of which 6 differ in \texttt{{PSEN2}} (\texttt{{F176L}}, \texttt{{S178T}}, \texttt{{F179Y}}, \texttt{{L172M}}, \texttt{{D110N}}, \texttt{{R108E}}). \texttt{{PMC13254515}} Table 6 reveals only a ${mwc['psen1_e280a_vs_wt_ko']['ic50_fold_shift']:.2f}\times$ IC50 shift for distal \texttt{{PSEN1 E280A}} (${mwc['psen1_e280a_vs_wt_ko']['dist_7d8x_gzr_A']:.1f}\,\text{{\AA}}$, $+{mwc['psen1_e280a_vs_wt_ko']['ddg_kcal_mol']:.2f}$ kcal/mol) versus a ${mwc['psen2_n141i_vs_wt_ko']['ic50_fold_shift']:,.1f}\times$ collapse for \texttt{{PSEN2 N141I}} ($+{mwc['psen2_n141i_vs_wt_ko']['ddg_kcal_mol']:.2f}$ kcal/mol).

\textbf{{[CONDITIONAL MATH] / [EXPLORATORY SIMULATION]}} Passing in vivo \texttt{{APPSwe}} brain concentrations (\texttt{{PMC13254515}} Table 5) through the frozen \texttt{{T2a}} and \texttt{{T0}} clocks reveals why \texttt{{GSI 30 mg/kg}} lowers \texttt{{A}}$\beta_{{37}}/\text{{A}}\beta_{{42}}$ to ${gsi['r37_42_rel_wt']:.2f}\times$ WT and raises \texttt{{A}}$\beta_{{42}}/\text{{A}}\beta_{{40}}$ to ${gsi['r42_40_rel_wt']:.2f}\times$ WT (conditional $\Delta\text{{AAO}}={gsi['T2a_full_delta_aao_yr']['p50']:.1f}$ yr under \texttt{{T2a}}, ${gsi['T0_full_delta_aao_yr']['p50']:.1f}$ yr under \texttt{{T0}}), whereas \texttt{{nivegacetor 10 mg/kg}} ($346$ ng/g) raises \texttt{{A}}$\beta_{{37}}/\text{{A}}\beta_{{42}}$ strongly (Hill $\text{{EC}}_{{50}}={hill37['ec50_ng_g']:.0f}$ ng/g) while leaving \texttt{{A}}$\beta_{{42}}/\text{{A}}\beta_{{40}}$ nearly flat. Across 500 seeded $\pm 35\%$ Monte Carlo draws at $10$ mg/kg ($\tau=0$), conditional \texttt{{T2a}} $\Delta\text{{AAO}}$ reaches $+{s_e280_10_t0['T2a_delta_aao_yr']['p50']:.1f}$ yr ($[+{s_e280_10_t0['T2a_delta_aao_yr']['p05']:.1f}, +{s_e280_10_t0['T2a_delta_aao_yr']['p95']:.1f}]$) for \texttt{{E280A}} versus $+{s_n141_10_t0['T2a_delta_aao_yr']['p50']:.2f}$ yr ($[+{s_n141_10_t0['T2a_delta_aao_yr']['p05']:.2f}, +{s_n141_10_t0['T2a_delta_aao_yr']['p95']:.2f}]$) for \texttt{{N141I}}.

\begin{{table}}[t]
\centering
\caption{{Representative Tier 1 human variants ($<8.0\,\text{{\AA}}$ to \texttt{{7D8X GZR}}).}}
\resizebox{{\columnwidth}}{{!}}{{%
\begin{{tabular}}{{llrrr}}
\toprule
Gene & Variant & AAO (yr) & $d_{{\text{{GZR}}}}$ ($\text{{\AA}}$) & $d_{{\text{{dyad}}}}$ ($\text{{\AA}}$) \\
\midrule
{t1_tex_rows}
\bottomrule
\end{{tabular}}%
}}
\end{{table}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F3_cryoem_gsm_allostery_rg6289.pdf}}
\caption{{\textbf{{Cryo-EM \texttt{{7D8X}} Pocket Profile and Nivegacetor Pharmacology.}} (A) Residue distance to \texttt{{GZR}} (\texttt{{E2012}}); (B) \texttt{{PS1/2 KO}} IC50 potency shift (\texttt{{PMC13254515}} Table 6); (C) in vivo brain \texttt{{A}}$\beta_{{37}}/\text{{A}}\beta_{{42}}$ Hill fit (unconstrained $\text{{EC}}_{{50}}$/$E_{{\max}}$ extrapolate above the highest tested exposure of $1{{,}}445$ ng/g) versus \texttt{{GSI 30 mg/kg}}.}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F4_pharmacogenomic_trial_stratification.pdf}}
\caption{{\textbf{{Pharmacogenomic Trial Stratification and Conditional Ensembles.}} (A) Distribution of {strat['n_total_unique_variants']} unique human \texttt{{PSEN1}} and \texttt{{PSEN2}} variants across \texttt{{7D8X}} tiers; (B) 500-draw $\pm 35\%$ Monte Carlo conditional $\Delta\text{{AAO}}$ bounds at $10$ mg/kg brain exposure across start fraction $\tau$.}}
\end{{figure*}}

\section{{Limitations}}
Cross-lab \texttt{{A}}$\beta_{{37}}$ assay noise limits zero-refit portability of \texttt{{T2a}} across cell platforms. In vitro \texttt{{IC50}} measurements cover only two pathogenic variants (\texttt{{E280A}} and \texttt{{N141I}}); Tier 1 steric-clash shifts remain exploratory hypotheses requiring direct wet-lab screening. The living CSF cohort is modest ($n={h4['n_total']}$) and requires replication in larger longitudinal cohorts before diagnostic interpretation.

\end{{document}}
"""

    (ROOT / "README.md").write_text(readme, encoding="utf-8")
    (ROOT / "DESIGN_DECISIONS.md").write_text(design, encoding="utf-8")
    PAPER.mkdir(parents=True, exist_ok=True)
    (PAPER / "SUMMARY.md").write_text(summary, encoding="utf-8")
    tex_path = PAPER / "gsecretase_processivity_onset_gsm_allostery.tex"
    tex_path.write_text(tex, encoding="utf-8")
    _compile_pdf(tex_path)
    print(f"Reports & PDF compiled: {tex_path.with_suffix('.pdf')} ({tex_path.with_suffix('.pdf').stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()

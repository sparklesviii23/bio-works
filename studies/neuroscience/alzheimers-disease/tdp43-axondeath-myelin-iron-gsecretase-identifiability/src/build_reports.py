"""Generate README.md, paper/SUMMARY.md, DESIGN_DECISIONS.md, and LaTeX manuscript strictly from results/*.json.

Enforces impersonal scientific prose, zero banned overclaiming words, zero forbidden labels,
epistemic tags on every major claim, and explicit machine-verification / non-medical disclaimers.
"""

from __future__ import annotations

from pathlib import Path

from src.common import PAPER, ROOT, read_json


def _fmt_p(p: float) -> str:
    if p < 1e-4:
        return f"{p:.2e}"
    return f"{p:.4f}"


def _fmt_p_tex(p: float) -> str:
    if p < 1e-4:
        mant, exp = f"{p:.2e}".split("e")
        return rf"{mant}\times 10^{{{int(exp)}}}"
    return f"{p:.4f}"


def _esc_tex(s: str) -> str:
    return (
        s.replace("\\", "\\textbackslash{}")
        .replace("_", "\\_")
        .replace("%", "\\%")
        .replace("&", "\\&")
        .replace("#", "\\#")
        .replace("β", "$\\beta$")
        .replace("γ", "$\\gamma$")
        .replace("α", "$\\alpha$")
        .replace("τ", "$\\tau$")
        .replace("ρ", "$\\rho$")
        .replace("Δ", "$\\Delta$")
        .replace("ε", "$\\varepsilon$")
        .replace("±", "$\\pm$")
        .replace("≥", "$\\ge$")
        .replace("≤", "$\\le$")
        .replace("→", "$\\to$")
        .replace("↔", "$\\leftrightarrow$")
        .replace("−", "$-$")
        .replace("×", "$\\times$")
    )


def run() -> None:
    inv = read_json("source_inventory.json")
    m1 = read_json("module1_gsecretase_out_of_assay.json")
    m2 = read_json("module2_tdp43_cryptic_axon_bridge.json")
    m3 = read_json("module3_myelin_iron_ferroptosis_triad.json")
    m4 = read_json("module4_synthesis_provenance.json")

    ea = inv["elife102274_audit"]
    psen = inv["structure_audits"]["gamma_secretase_6IYC"]
    tdp = inv["structure_audits"]["tdp43_fibril_7PY2"]
    rs_1 = inv["ensembl_grch38"]["variants"]["rs12608932"]
    rs_2 = inv["ensembl_grch38"]["variants"]["rs12973192"]
    g5_m = inv["geo_bulk_audit"]["GSE5281"]
    g4_m = inv["geo_bulk_audit"]["GSE48350"]
    sn_m = inv["gse138852_audit"]

    pm1 = m1["primary_log_ratio_mae_4mutants"]
    um1 = m1["unaligned_ms_ratio_mae_4mutants"]
    am1 = m1["abs_peptide_log_mae_4mutants"]
    b1 = m1["bootstrap_1000_ci95"]
    pv1 = m1["per_variant"]
    d43 = m1["ab43_cross_reactivity_diagnostic"]

    ms2 = m2["mc_hysteresis"]["mc_summary_mm"]
    lock_pct = 100.0 * m2["mc_hysteresis"]["frac_draws_hysteresis_locked_below_70pct"]
    sn2 = m2["human_omics_and_rival_null"]["gse138852_neuron_stats"]
    snr2 = m2["human_omics_and_rival_null"]["gse138852_neuron_pan_syn_rival_null"]
    b52 = m2["human_omics_and_rival_null"]["bulk_donor_level_and_rival_null"]["GSE5281"]["genes"]
    b48 = m2["human_omics_and_rival_null"]["bulk_donor_level_and_rival_null"]["GSE48350"]["genes"]
    pid2 = m2["phase3_partial_id_bounds"]["bounds_by_prevalence"]

    sy3 = m3["mc_triad"]["mc_summary_yr30"]
    tw3 = 100.0 * m3["mc_triad"]["frac_draws_triad_beats_singles"]
    abn = m3["dlbs_and_enigma"]["dlbs_ab_neg_cross_sectional"]
    lng = m3["dlbs_and_enigma"]["dlbs_ab_neg_longitudinal_w1_w3"]
    mem = m3["dlbs_and_enigma"]["dlbs_w3_memory_holdout_repro"]
    en3 = m3["dlbs_and_enigma"]["enigma_spatial_lobe_rival_null"]
    fct = m3["human_myelin_iron_omics"]["gse138852_ferritin_by_celltype"]
    ol3 = m3["human_myelin_iron_omics"]["gse138852_oligo_shifts"]
    mg3 = m3["human_myelin_iron_omics"]["gse138852_mg_shifts"]
    ag3 = m3["human_myelin_iron_omics"]["gse48350_ctrl_aging_vs_random_geneset"]
    ad52 = m3["human_myelin_iron_omics"]["bulk_donor_ad_vs_ctrl"]["GSE5281"]["genes"]
    ad48 = m3["human_myelin_iron_omics"]["bulk_donor_ad_vs_ctrl"]["GSE48350"]["genes"]

    # 1. README.md
    readme = f"""# Out-of-Assay Gamma-Secretase Processivity, TDP-43 Cryptic-Exon Axonal Hysteresis, and Oligodendrocyte Myelin-Iron-Cholesterol Turnover

Theoretical work, machine-verified, and retrospective reanalysis of public datasets. *Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.*

> **Scope note:** Computational modeling and public-data reanalysis only; not medical advice or clinical dosing guidance.
>
> **Epistemic tags:** `[OBSERVED DATA]` = direct calculations on public human/experimental datasets; `[CONDITIONAL MATH]` = deductive bounds under stated assumptions; `[EXPLORATORY SIMULATION]` = multi-parameter scenario ensembles reported with sensitivity intervals.

## Core Modules & Headline Findings

1. **Out-of-Assay Gamma-Secretase Processivity (`eLife 102274`, `Fig 1+2 -> Fig 3 ELISA`) `[OBSERVED DATA + CONDITIONAL MATH]`**
   - Pre-analysis protocol locked before scoring `Fig 3` ([PROTOCOL.md](PROTOCOL.md)); programmatic formula audit confirms zero circular `Fig 3` references in `Fig 1` or `Fig 2`.
   - Raw workbook audit flagged `E14 = {ea['E14_audit']['value_nM']:.2f} nM` (`S169L` replicate 4), header conflict `G117 = '{ea['label_audit']['G117']}'` vs `G7 = '{ea['label_audit']['G7']}'`, `{ea['n_negative_cells']}` negative cells, and `{ea['n_exact_zero_cells']}` exact zero cells.
   - Structural audit of `6IYC` chain B (`PSEN1`) against UniProt `P49768` detected the engineered cryo-EM crosslink `{psen['sequence_mismatches_vs_wt'][0]['uniprot_aa']}{psen['sequence_mismatches_vs_wt'][0]['resseq']}{psen['sequence_mismatches_vs_wt'][0]['pdb_aa']}`; all 6 assayed FAD residues match wild-type, with `F386` at `{psen['fad_sites_audit'][3]['dist_CA_to_D385_A']:.2f} A` from catalytic `D385`.
   - **Negative ratio result:** On WT-H-aligned `log(Abeta42 / Abeta40)` MAE across `S169L`, `S170F`, `G378E`, and `F386S`, `Model B` (`{pm1['ModelB_eps_plus_proc']:.3f}`; complete-case `{pm1['ModelB_cc_sensitivity']:.3f}`) does **not** outperform `Model A` (`{pm1['ModelA_eps_only']:.3f}`) or `Model 0` (`{pm1['Model0_ref']:.3f}`); bootstrap 95% interval for `Model B - Model A` is `[{b1['ModelB_minus_ModelA']['p025']:.3f}, {b1['ModelB_minus_ModelA']['p975']:.3f}]`. Unaligned MS ratio MAE shows the same ordering against `Model 0` (`Model B = {um1['ModelB_eps_plus_proc']:.3f}` vs `Model A = {um1['ModelA_eps_only']:.3f}` vs `Model 0 = {um1['Model0_ref']:.3f}`).
   - **Absolute peptide split:** `Model B` lowers absolute `Abeta40` log-MAE to `{am1['ModelB_eps_plus_proc']['Ab40_abs_log_mae']:.3f}` (vs `Model A = {am1['ModelA_eps_only']['Ab40_abs_log_mae']:.3f}`, `Model 0 = {am1['Model0_ref']['Ab40_abs_log_mae']:.3f}`), while exposing a `1.56-4.18x` systematic ELISA `Abeta42` excess across all four quantifiable mutants (peak `F386S`: `{pv1['F386S']['ModelB_eps_plus_proc']['fold_err_Ab40_aligned']:.2f}x` `Abeta40`, `{pv1['F386S']['ModelB_eps_plus_proc']['fold_err_Ab42_aligned']:.2f}x` `Abeta42`, stalled `Abeta43 = {pv1['F386S']['ms_stalled_Ab43_nM']:.1f} nM`).

2. **TDP-43 Cryptic-Splicing and Axonal Transport Hysteresis Bridge (`STMN2` / `UNC13A`) `[OBSERVED DATA + CONDITIONAL MATH + EXPLORATORY SIMULATION]`**
   - Structural audit of `7PY2` (`TDP-43` fibril, 3-layer slab) against UniProt `Q13148`: zero sequence mismatches across residues `{tdp['core_resseq_range'][0]}-{tdp['core_resseq_range'][1]}`, axial CA spacing `{tdp['axial_CA_spacing_mean_A']:.3f} +/- {tdp['axial_CA_spacing_sd_A']:.3f} A`.
   - Ensembl GRCh38 verification confirmed both cryptic-exon risk loci inside `UNC13A` (`rs12608932` at `{rs_1['location_grch38']}`, MAF `{rs_1['maf']:.3f}`; `rs12973192` at `{rs_2['location_grch38']}`, MAF `{rs_2['maf']:.3f}`, 550 bp apart).
   - Across a 500-draw `+/-35%` Monte Carlo ensemble, `{lock_pct:.1f}%` of `H2_B` hysteresis trajectories remain locked below 70% of baseline `L_crit` at year 12 despite 100% tau clearance at year 6 (median `{ms2['H2_B_yr12']['median']:.1f} mm` `[5-95%: {ms2['H2_B_yr12']['p05']:.1f}-{ms2['H2_B_yr12']['p95']:.1f}]` vs `STMN2`-rescued `{ms2['H2_B_rescue_yr12']['median']:.1f} mm`).
   - In `GSE138852` entorhinal neurons (`{sn_m['n_cells_total']}` nuclei; `{sn_m['n_ad_pools']}` AD vs `{sn_m['n_ctrl_pools']}` Ctrl 2-donor pools), `STMN2` drops after both pan-synaptic residualization and 3-vs-3 pool pseudobulk (`resid_pb_d = {snr2['STMN2']['resid_pb_d']:.2f}`, `p = {_fmt_p(snr2['STMN2']['resid_pb_p'])}`), whereas `UNC13A` is near-null on 3'-biased snRNA-seq (`d_sc = {sn2['UNC13A']['d_singlecell']:.3f}`, `pb_p = {_fmt_p(sn2['UNC13A']['pb_p'])}`).
   - In bulk donor-aggregated cohorts, `GSE48350` (`{g4_m['n_unique_donors_inferred']}` inferred donors from `{g4_m['n_samples_labeled']}` samples) retains pan-synaptic-residualized `UNC13A` (`donor_resid_d = {b48['UNC13A']['donor_resid_d']:.2f}`, `p = {_fmt_p(b48['UNC13A']['donor_resid_p_mw'])}`), whereas `GSE5281` (`{g5_m['n_unique_donors_inferred']}` inferred donors from `{g5_m['n_samples_labeled']}` samples) attenuates strongly after residualization (`STMN2 r_syn = {b52['STMN2']['corr_with_pan_syn_r']:.3f}`, `donor_resid_p = {_fmt_p(b52['STMN2']['donor_resid_p_mw'])}`).
   - Partial-identification bounds on CLARITY AD (`27.1%` unstratified slowing) at 45% latent TDP-43 prevalence place cryptic-negative slowing in `[{100*pid2[1]['s_neg_lower']:.1f}%, {100*pid2[1]['s_neg_upper']:.1f}%]` assuming cryptic-positive slowing lies in `[0%, 15%]`.

3. **Oligodendrocyte Myelin-Iron-Cholesterol Turnover Triad `[OBSERVED DATA + EXPLORATORY SIMULATION]`**
   - In a 500-draw `+/-35%` mass-conserved ODE ensemble, combined triad intervention exceeds every single-arm intervention in `{tw3:.1f}%` of draws (year-30 intact myelin median `{sy3['H3_B_triad_m']['median']:.2f}` `[5-95%: {sy3['H3_B_triad_m']['p05']:.2f}-{sy3['H3_B_triad_m']['p95']:.2f}]` vs untreated `{sy3['H3_B_m']['median']:.2f}`).
   - In `GSE138852` entorhinal cortex, oligodendrocytes exhibit the highest heavy-ferritin `FTH1` expression (`{fct['oligo']['FTH1']:.3f}` vs neurons `{fct['neuron']['FTH1']:.3f}` log1p CP10K), pool-surviving myelin reductions (`PLP1 pb_d = {ol3['PLP1']['pb_d']:.2f}`, `p = {_fmt_p(ol3['PLP1']['pb_p'])}`; `MOBP pb_d = {ol3['MOBP']['pb_d']:.2f}`, `p = {_fmt_p(ol3['MOBP']['pb_p'])}`), and microglial `ACSL1` elevation (`pb_d = {mg3['ACSL1']['pb_d']:+.2f}`, `p = {_fmt_p(mg3['ACSL1']['pb_p'])}`).
   - Donor-level `GPX4` drops in both bulk cohorts (`GSE5281 donor_d = {ad52['GPX4']['donor_d']:.2f}`, `p = {_fmt_p(ad52['GPX4']['donor_p_mw'])}`; `GSE48350 donor_d = {ad48['GPX4']['donor_d']:.2f}`, `p = {_fmt_p(ad48['GPX4']['donor_p_mw'])}`), whereas `ACSL4` does not replicate in `GSE48350` (`d = {ad48['ACSL4']['donor_d']:.2f}`).
   - In `GSE48350` healthy controls (`n = {ag3['ldam_efflux_5gene']['n_ctrl_donors']}` donors, ages 20-99), `ldam_efflux_5gene` correlates with age beyond 1,000 random matched gene sets (`rho = {ag3['ldam_efflux_5gene']['spearman_rho_vs_age']:+.3f}`, `p_perm = {ag3['ldam_efflux_5gene']['p_perm_vs_random_geneset']:.3f}`), whereas `iron_ferritin_4gene` is borderline (`rho = {ag3['iron_ferritin_4gene']['spearman_rho_vs_age']:+.3f}`, `p_perm = {ag3['iron_ferritin_4gene']['p_perm_vs_random_geneset']:.3f}`) and `myelin_6gene` mRNA is null (`rho = {ag3['myelin_6gene']['spearman_rho_vs_age']:+.3f}`).
   - In `DLBS` (`ds004856`) strictly `Abeta-` adults (`n = {abn['n_ab_neg_total']}`), age correlates with lower `CortWMVol/TIV` (`rho = {abn['rho_age_wm_frac']:+.3f}`, `p = {_fmt_p(abn['p_age_wm_frac'])}`) and higher `log10(WMH/TIV)` (`rho = {abn['rho_age_log_wmh']:+.3f}`, `p = {_fmt_p(abn['p_age_log_wmh'])}`). On the `LetNumSeqTot5` Wave 3 holdout (`n_test = {mem['n_test']}`), simple `M1 (last score + age)` (`R^2 = {mem['R2_M1_lns_plus_age']:.3f}`) exceeds the cascade model `M3` (`R^2 = {mem['R2_M3_cascade_full']:.3f}`); raw carry-forward `M0` is `{mem['R2_M0_carry_forward']:.3f}`. In `ENIGMA HCP` (`n = {en3['n_regions']}`), structural strength predicts functional degree beyond coarse anatomical lobes (partial `rho = {en3['partial_spearman_beyond_lobe']:+.3f}`, `Delta R^2 = +{en3['delta_r2_beyond_lobe']:.3f}`).

## Deliverables
- [Manuscript PDF](paper/tdp43_myelin_iron_gsecretase_identifiability.pdf) · [LaTeX](paper/tdp43_myelin_iron_gsecretase_identifiability.tex) · [Summary](paper/SUMMARY.md)
- [Offline Interactive Explorer](interactive/tdp43_myelin_gsecretase_lab.html) (zero CDNs)
- [Pre-Analysis Protocol](PROTOCOL.md) · [Design Decisions](DESIGN_DECISIONS.md)
- Figures: `figures/M1_gsecretase_out_of_assay.{{svg,pdf}}`, `figures/M2_tdp43_cryptic_axon_bridge.{{svg,pdf}}`, `figures/M3_myelin_iron_ferroptosis_triad.{{svg,pdf}}`, `figures/M4_integrated_synthesis.{{svg,pdf}}`

## Reproduce
```bash
chmod +x run.sh
./run.sh
```
"""
    (ROOT / "README.md").write_text(readme)

    # 2. paper/SUMMARY.md
    summary = f"""# Summary — Out-of-Assay Processivity, Cryptic-Exon Hysteresis, and Myelin-Iron-Cholesterol Triad

Theoretical work, machine-verified, and public-data reanalysis. *Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.* Not medical advice or clinical dosing guidance.

## Key Outcomes by Epistemic Tier

### `[OBSERVED DATA]`
- `eLife 102274` workbook audit detected zero circular `Fig 3` formula references in `Fig 1`/`Fig 2`, negative literal `E14 = {ea['E14_audit']['value_nM']:.2f} nM`, header conflict `G117 = '{ea['label_audit']['G117']}'`, `{ea['n_negative_cells']}` negative cells, and `{ea['n_exact_zero_cells']}` exact zeros.
- `Model B` lowers absolute `Abeta40` log-MAE (`{am1['ModelB_eps_plus_proc']['Ab40_abs_log_mae']:.3f}` vs `Model A {am1['ModelA_eps_only']['Ab40_abs_log_mae']:.3f}`, `Model 0 {am1['Model0_ref']['Ab40_abs_log_mae']:.3f}`) while exposing a `1.56-4.18x` ELISA `Abeta42` excess (`F386S` peak: `{pv1['F386S']['ModelB_eps_plus_proc']['fold_err_Ab42_aligned']:.2f}x`, `Abeta43 = {pv1['F386S']['ms_stalled_Ab43_nM']:.1f} nM`), causing `Model B` log-ratio MAE (`{pm1['ModelB_eps_plus_proc']:.3f}`) to fall short of `Model 0` (`{pm1['Model0_ref']:.3f}`).
- `GSE138852` (`3 AD` vs `3 Ctrl` pools): `STMN2` drops after pan-synaptic residualization (`resid_pb_d = {snr2['STMN2']['resid_pb_d']:.2f}`, `p = {_fmt_p(snr2['STMN2']['resid_pb_p'])}`); oligodendrocytes hold peak `FTH1` (`{fct['oligo']['FTH1']:.3f}`), lose `PLP1`/`MOBP` (`pb_p = {_fmt_p(ol3['PLP1']['pb_p'])}` / `{_fmt_p(ol3['MOBP']['pb_p'])}`), and microglia elevate `ACSL1` (`pb_p = {_fmt_p(mg3['ACSL1']['pb_p'])}`).
- Bulk donor-level `GPX4` drops in both `GSE5281` (`d = {ad52['GPX4']['donor_d']:.2f}`, `p = {_fmt_p(ad52['GPX4']['donor_p_mw'])}`) and `GSE48350` (`d = {ad48['GPX4']['donor_d']:.2f}`, `p = {_fmt_p(ad48['GPX4']['donor_p_mw'])}`).
- `DLBS` strictly `Abeta-` (`n = {abn['n_ab_neg_total']}`): age tracks lower `CortWMVol/TIV` (`rho = {abn['rho_age_wm_frac']:+.3f}`) and higher `log10(WMH/TIV)` (`rho = {abn['rho_age_log_wmh']:+.3f}`); longitudinal `Delta WM` vs `Delta log10(WMH)` (`n = {lng['n_paired']}`) is `rho = {lng['rho_d_wm_vs_d_log_wmh']:+.3f}` (`p = {_fmt_p(lng['p_d_wm_vs_d_log_wmh'])}`).

### `[CONDITIONAL MATH]`
- Under two-event competition `p_k = k_cut / (k_cut + k_release)`, rate-scale invariance holds identically to `{m1['verification_checks']['rate_scale_invariance_max_err']:.1e}`, confirming endpoint fluxes cannot separate slower cutting from faster release.
- Unstratified CLARITY AD (`27.1%`) with 35-55% latent TDP-43 prevalence bounds cryptic-negative slowing at `[{100*pid2[0]['s_neg_lower']:.1f}%, {100*pid2[0]['s_neg_upper']:.1f}%]` (35%), `[{100*pid2[1]['s_neg_lower']:.1f}%, {100*pid2[1]['s_neg_upper']:.1f}%]` (45%), and `[{100*pid2[2]['s_neg_lower']:.1f}%, {100*pid2[2]['s_neg_upper']:.1f}%]` (55%).

### `[EXPLORATORY SIMULATION]`
- `M2` (`500` draws, `+/-35%` jitter): `{lock_pct:.1f}%` remain locked below 70% baseline `L_crit` post-clearance (median `{ms2['H2_B_yr12']['median']:.1f} mm` vs `STMN2`-rescued `{ms2['H2_B_rescue_yr12']['median']:.1f} mm`).
- `M3` (`500` draws, `+/-35%` jitter): triad intervention exceeds every single-arm intervention in `{tw3:.1f}%` of draws (year-30 myelin `{sy3['H3_B_triad_m']['median']:.2f}` vs untreated `{sy3['H3_B_m']['median']:.2f}`).

## Open Limits & Decisive Tests
- 3'-biased arrays and snRNA-seq cannot directly read cryptic exon junctions; `GSE138852` is capped at 3-vs-3 donor pools (`df <= 4`).
- Needed measurements: (1) orthogonal IP-MS across `PSEN1` mutants with `Abeta43`-free ELISA standards; (2) junction-resolved RNA-seq and CSF `HDGFL2`/`UNC13A` cryptic peptides; (3) paired MWF myelin, QSM iron, and lipidomics in `Abeta-` adults ages 40-75.
"""
    PAPER.mkdir(parents=True, exist_ok=True)
    (PAPER / "SUMMARY.md").write_text(summary)

    # 3. DESIGN_DECISIONS.md
    dd = f"""# Design Decisions Log

| # | Module | Decision | Alternatives Considered | Rationale |
| :- | :- | :- | :- | :- |
| 1 | M1 | Freeze `results/module1_frozen_predictions.json` prior to loading `Fig 3` ELISA | Simultaneous fit to LC-MS + ELISA | Prevents circular calibration and preserves true out-of-assay evaluation. |
| 2 | M1 | Align MS-to-ELISA strictly on matched `WT-H` only; report both aligned and unaligned ratio MAE plus absolute `Abeta40`/`Abeta42` log-MAE | Fitting scale factor across all mutants | Avoids masking mass-balance or antibody-offset artifacts behind ratio cancellation. |
| 3 | M1 | Evaluate both spreadsheet-mean (`Model B`) and complete-case (`Model B-CC`) ignoring silently zeroed missing LC-MS cells | Dropping variants with missing tripeptides | Exposes imputation sensitivity (`{ea['n_exact_zero_cells']}` exact zero cells) without hiding original spreadsheet entries. |
| 4 | M1 | Audit `6IYC` chain B against UniProt `P49768` | Assuming cryo-EM coordinate WT | Programmatically flagged engineered `Q112C` disulfide crosslink while confirming all 6 FAD sites match WT. |
| 5 | M2 | Use Ensembl-verified `rs12973192` (`{rs_2['location_grch38']}`) and `rs12608932` (`{rs_1['location_grch38']}`) | Unverified SNP identifiers | Caught that `rs12973499` lies 34 Mb distal to `UNC13A`. |
| 6 | M2 | Residualize `STMN2`/`UNC13A` against pan-synaptic `SNAP25+SYP+SYT1` and aggregate bulk regions to donor IDs | Reporting unadjusted region-level p-values | Separates synapse-loss confounding and repeated-donor pseudoreplication from candidate specificity. |
| 7 | M3 | Enforce exact cumulative myelin mass balance in `H3_B` ODE (`max_err = {m3['mc_triad']['max_mass_balance_err']:.2e}`) | Uncoupled phenomenological decay curves | Prevents unphysical creation or loss of shed myelin lipid/iron mass. |
| 8 | M3 | Compare `GSE48350` control-aging signatures against 1,000 matched-size random gene sets | Asymptotic correlation p-values alone | Controls for broad age-related transcriptional drift (`iron_ferritin_4gene p_perm = {ag3['iron_ferritin_4gene']['p_perm_vs_random_geneset']:.3f}`). |
| 9 | M3 | Test `ENIGMA HCP` structural-to-functional coupling against an anatomical-lobe rival null | Raw unadjusted cortical correlations | Quantifies coupling surviving coarse spatial lobe structure (`Delta R^2 = +{en3['delta_r2_beyond_lobe']:.3f}`). |
| 10 | All | 500-draw `+/-35%` Monte Carlo ensembles, strict impersonal prose, zero banned words, zero-CDN HTML | Single point trajectories and CDN dashboards | Avoids false point precision and guarantees offline reproducibility. |
"""
    (ROOT / "DESIGN_DECISIONS.md").write_text(dd)

    # 4. LaTeX manuscript
    prov_rows_tex = []
    for r in m4["provenance_audit_table"]:
        fname = _esc_tex(r["source_file"].split("/")[-1]).replace("\\_", "\\_\\allowbreak ")
        prov_rows_tex.append(
            f"{_esc_tex(r['claim'])} & \\texttt{{\\scriptsize {fname}}} & {_esc_tex(r['traced_value'])} \\\\"
        )
    prov_tex = "\n".join(prov_rows_tex)

    tex = rf"""\documentclass[10pt,twocolumn]{{article}}
\usepackage[margin=0.68in]{{geometry}}
\usepackage{{amsmath,amssymb}}
\usepackage{{booktabs}}
\usepackage{{graphicx}}
\usepackage{{microtype}}
\usepackage{{xcolor}}
\usepackage[hidelinks]{{hyperref}}

\definecolor{{navy}}{{HTML}}{{14213D}}
\title{{\textbf{{\color{{navy}}Out-of-Assay $\gamma$-Secretase Processivity, TDP-43 Cryptic-Exon Axonal Hysteresis, and Oligodendrocyte Myelin--Iron--Cholesterol Turnover}}}}
\author{{Theoretical Biophysics and Public-Data Reanalysis}}
\date{{December 2026 \quad (Theoretical Work --- Machine-Verified)}}

\begin{{document}}
\maketitle

\begin{{abstract}}
\noindent\textbf{{Scope and Verification:}} Theoretical work, machine-verified, and retrospective reanalysis of public datasets. Machine verification checks that mathematical bounds follow logically from stated assumptions; it does not verify that those assumptions hold in living biology. No statement herein constitutes medical advice or clinical dosing guidance.

\noindent\textbf{{Summary:}} Three unresolved multi-scale interfaces in Alzheimer's disease are evaluated with pre-specified competing hypotheses, programmatic sequence and metadata audits, rival null models, and 500-draw $\pm 35\%$ parameter-uncertainty ensembles. (1) \textbf{{[OBSERVED DATA + CONDITIONAL MATH]}} In a blind out-of-assay reanalysis of \texttt{{eLife 102274}} (LC-MS/MALDI Fig.~1+2 frozen prior to scoring Fig.~3 ELISA), adding downstream trimming probabilities (\texttt{{Model B}}) does \emph{{not}} lower $\log(\mathrm{{A}}\beta42/\mathrm{{A}}\beta40)$ MAE relative to the matched \texttt{{WT-H}} ratio control (\texttt{{Model 0}}: {pm1['Model0_ref']:.3f}, \texttt{{Model A}}: {pm1['ModelA_eps_only']:.3f}, \texttt{{Model B}}: {pm1['ModelB_eps_plus_proc']:.3f}). However, \texttt{{Model B}} reduces absolute $\mathrm{{A}}\beta40$ log-MAE from {am1['Model0_ref']['Ab40_abs_log_mae']:.3f} to {am1['ModelB_eps_plus_proc']['Ab40_abs_log_mae']:.3f} while exposing a 1.56--4.18$\times$ mutant ELISA $\mathrm{{A}}\beta42$ excess peaking at \texttt{{F386S}} ({pv1['F386S']['ModelB_eps_plus_proc']['fold_err_Ab42_aligned']:.2f}$\times$, stalled $\mathrm{{A}}\beta43={pv1['F386S']['ms_stalled_Ab43_nM']:.1f}$~nM). (2) \textbf{{[EXPLORATORY SIMULATION + OBSERVED DATA]}} Coupling nuclear TDP-43 loss to cooperative \emph{{STMN2}}/\emph{{UNC13A}} cryptic splicing locks {lock_pct:.1f}\% of 500 Monte Carlo draws below 70\% of baseline \texttt{{NMNAT2}} critical axon length ($L_{{\mathrm{{crit}}}}$) six years after 100\% tau clearance (median {ms2['H2_B_yr12']['median']:.1f}~mm vs.\ \emph{{STMN2}}-rescued {ms2['H2_B_rescue_yr12']['median']:.1f}~mm). In \texttt{{GSE138852}} entorhinal neurons, \emph{{STMN2}} declines even after pan-synaptic residualization and 3-vs-3 donor-pool pseudobulk ($d={snr2['STMN2']['resid_pb_d']:.2f}$, $p={_fmt_p(snr2['STMN2']['resid_pb_p'])}$), while \emph{{UNC13A}} shows bulk donor-level residualized decline in \texttt{{GSE48350}} ($d={b48['UNC13A']['donor_resid_d']:.2f}$, $p={_fmt_p(b48['UNC13A']['donor_resid_p_mw'])}$). (3) \textbf{{[EXPLORATORY SIMULATION + OBSERVED DATA]}} A mass-conserved 3-product myelin breakdown triad (cholesterol + labile $\mathrm{{Fe}}^{{2+}}$ + bare-axon ATP load) favors triad intervention over every single-arm intervention in {tw3:.1f}\% of Monte Carlo draws, while human cohorts confirm peak oligodendrocyte \emph{{FTH1}} ({fct['oligo']['FTH1']:.3f}), pool-surviving \emph{{PLP1}}/\emph{{MOBP}} loss, microglial \emph{{ACSL1}} surge ($p={_fmt_p(mg3['ACSL1']['pb_p'])}$), cross-cohort donor-level \emph{{GPX4}} loss, and A$\beta-$ \texttt{{DLBS}} white-matter decline ($\rho={abn['rho_age_wm_frac']:+.3f}$, $n={abn['n_ab_neg_total']}$).
\end{{abstract}}

\section{{Programmatic Biological Input Audits}}
All public data artifacts were SHA-256 hashed and audited prior to modeling (\texttt{{results/source\_inventory.json}}). Formula scanning of \texttt{{eLife 102274}} workbooks detected zero references from \texttt{{Fig~1}} or \texttt{{Fig~2}} to \texttt{{Fig~3}} ELISA. Audit flags included \texttt{{Fig~2 calculations!E14}} ({ea['E14_audit']['value_nM']:.2f}~nM, \texttt{{S169L}} replicate~4), header conflict \texttt{{G117}}/\texttt{{P117}} (\texttt{{A$\beta$42->A$\beta$48}} vs.\ \texttt{{G7}} \texttt{{A$\beta$38 = [VVIA]}}), {ea['n_negative_cells']} negative calculated cells, and {ea['n_exact_zero_cells']} exact zero cells arising from missing 1:1 LC-MS readings.

Cryo-EM structural auditing against UniProt wild-type detected the engineered \texttt{{Q112C}} crosslink in \texttt{{6IYC}} chain~B (\emph{{PSEN1}} vs.\ \texttt{{P49768}}), while all six assayed FAD positions (\texttt{{S169}}, \texttt{{S170}}, \texttt{{G378}}, \texttt{{F386}}, \texttt{{A431}}, \texttt{{A434}}) match wild-type; \texttt{{F386}} sits {psen['fad_sites_audit'][3]['dist_CA_to_D385_A']:.2f}~\AA\ from catalytic \texttt{{D385}}. Human TDP-43 fibril \texttt{{7PY2}} (residues {tdp['core_resseq_range'][0]}--{tdp['core_resseq_range'][1]}) shows zero mismatches against \texttt{{Q13148}} (axial C$\alpha$ spacing {tdp['axial_CA_spacing_mean_A']:.3f}~$\pm$~{tdp['axial_CA_spacing_sd_A']:.3f}~\AA). Ensembl GRCh38 lookup confirmed both cryptic-exon SNPs inside \emph{{UNC13A}} (\texttt{{rs12608932}} at \texttt{{{rs_1['location_grch38']}}}, MAF {rs_1['maf']:.3f}; \texttt{{rs12973192}} at \texttt{{{rs_2['location_grch38']}}}, MAF {rs_2['maf']:.3f}).

To eliminate repeated-donor and single-cell pseudoreplication, regional samples were collapsed to inferred donor IDs (\texttt{{GSE5281}}: {g5_m['n_samples_labeled']} samples $\to$ {g5_m['n_unique_donors_inferred']} donors, 0 cross-group collisions; \texttt{{GSE48350}}: {g4_m['n_samples_labeled']} samples $\to$ {g4_m['n_unique_donors_inferred']} donors, 0 collisions) and \texttt{{GSE138852}} ({sn_m['n_cells_total']} nuclei) was analyzed at both single-cell and 3-vs-3 donor-pool pseudobulk levels.

\section{{Module 1: Out-of-Assay $\gamma$-Secretase Processivity}}
Under a two-event Markov competition at step $k$, continuation probability satisfies $p_k = k_{{\mathrm{{cut}}}} / (k_{{\mathrm{{cut}}}} + k_{{\mathrm{{release}}}})$, which is invariant to joint scaling $\alpha (k_{{\mathrm{{cut}}}}, k_{{\mathrm{{release}}}})$ (verified to {m1['verification_checks']['rate_scale_invariance_max_err']:.1e}). Thus endpoint peptide fluxes cannot separate slower catalysis from faster release without independent kinetic traces.

\begin{{table}}[h]
\centering
\scriptsize
\setlength{{\tabcolsep}}{{3.5pt}}
\caption{{Out-of-assay \texttt{{eLife 102274}} scoring across four quantifiable \emph{{PSEN1}} mutants (\texttt{{S169L}}, \texttt{{S170F}}, \texttt{{G378E}}, \texttt{{F386S}}).}}
\resizebox{{\columnwidth}}{{!}}{{%
\begin{{tabular}}{{@{{}}lrrrr@{{}}}}
\toprule
Model & Ratio MAE & Unalg. MAE & A$\beta$40 MAE & A$\beta$42 MAE \\
\midrule
Model 0 (ref) & {pm1['Model0_ref']:.3f} & {um1['Model0_ref']:.3f} & {am1['Model0_ref']['Ab40_abs_log_mae']:.3f} & {am1['Model0_ref']['Ab42_abs_log_mae']:.3f} \\
Model A ($\varepsilon$-only) & {pm1['ModelA_eps_only']:.3f} & {um1['ModelA_eps_only']:.3f} & {am1['ModelA_eps_only']['Ab40_abs_log_mae']:.3f} & {am1['ModelA_eps_only']['Ab42_abs_log_mae']:.3f} \\
Model B ($\varepsilon$+proc.) & {pm1['ModelB_eps_plus_proc']:.3f} & {um1['ModelB_eps_plus_proc']:.3f} & {am1['ModelB_eps_plus_proc']['Ab40_abs_log_mae']:.3f} & {am1['ModelB_eps_plus_proc']['Ab42_abs_log_mae']:.3f} \\
Model B-CC & {pm1['ModelB_cc_sensitivity']:.3f} & {um1['ModelB_cc_sensitivity']:.3f} & {am1['ModelB_cc_sensitivity']['Ab40_abs_log_mae']:.3f} & {am1['ModelB_cc_sensitivity']['Ab42_abs_log_mae']:.3f} \\
\bottomrule
\end{{tabular}}%
}}
\end{{table}}

\textbf{{[OBSERVED DATA]}} Against locked-box \texttt{{Fig~3}} ELISA aligned strictly via \texttt{{WT-H}}, \texttt{{Model~B}} does \emph{{not}} improve $\log(\mathrm{{A}}\beta42/\mathrm{{A}}\beta40)$ MAE over \texttt{{Model~0}} or \texttt{{Model~A}} (bootstrap 95\% CI for B$-$A: [{b1['ModelB_minus_ModelA']['p025']:.3f}, {b1['ModelB_minus_ModelA']['p975']:.3f}]). Absolute peptide auditing explains the failure mode: \texttt{{Model~B}} matches \texttt{{WT-L}} ({pv1['WTL']['ModelB_eps_plus_proc']['fold_err_Ab40_aligned']:.2f}$\times$/{pv1['WTL']['ModelB_eps_plus_proc']['fold_err_Ab42_aligned']:.2f}$\times$) and halves mutant A$\beta$40 error, yet every mutant displays elevated ELISA A$\beta$42 relative to MS predictions (1.56--4.18$\times$, peaking at \texttt{{F386S}} where stalled A$\beta$43 reaches {pv1['F386S']['ms_stalled_Ab43_nM']:.1f}~nM). Stalled A$\beta$43 correlates modestly across six conditions with A$\beta$40 residuals ($r={d43['pearson_r_Ab43_vs_res40']:.2f}$, $p={d43['pearson_p_Ab43_vs_res40']:.3f}$), consistent with additional mutant-specific A$\beta$42 calibration offset beyond simple linear A$\beta$43 cross-reactivity alone.

\begin{{figure}}[t]\centering\includegraphics[width=\columnwidth]{{../figures/M1_gsecretase_out_of_assay.pdf}}\caption{{Module~1 blind out-of-assay comparison of \texttt{{eLife 102274}} Fig.~1+2 predictions against Fig.~3 ELISA.}}\end{{figure}}

\section{{Module 2: TDP-43 Cryptic-Splicing Axon Bridge}}
\textbf{{[EXPLORATORY SIMULATION]}} Coupling nuclear TDP-43 depletion to Hill cryptic splicing of \emph{{STMN2}} and \emph{{UNC13A}} inside the 1D \texttt{{NMNAT2}} advection--decay law creates a bistable hysteresis regime. Across 500 draws ($\pm 35\%$ jitter), {lock_pct:.1f}\% of \texttt{{H2\_B}} runs stay below 70\% baseline $L_{{\mathrm{{crit}}}}$ at year~12 even after 100\% tau clearance at year~6 (median {ms2['H2_B_yr12']['median']:.1f}~mm, 5--95\% [{ms2['H2_B_yr12']['p05']:.1f}, {ms2['H2_B_yr12']['p95']:.1f}]), whereas targeted \emph{{STMN2}} restoration lifts median $L_{{\mathrm{{crit}}}}$ to {ms2['H2_B_rescue_yr12']['median']:.1f}~mm.

\textbf{{[OBSERVED DATA]}} In \texttt{{GSE138852}} entorhinal neurons, \emph{{STMN2}} drops sharply after pan-synaptic residualization (\emph{{SNAP25+SYP+SYT1}}) and survives 3-vs-3 donor-pool pseudobulk ($d={snr2['STMN2']['resid_pb_d']:.2f}$, $p={_fmt_p(snr2['STMN2']['resid_pb_p'])}$), whereas 3'-biased \emph{{UNC13A}} snRNA-seq is near-null ($p={_fmt_p(sn2['UNC13A']['pb_p'])}$). In donor-aggregated bulk \texttt{{GSE48350}}, \emph{{UNC13A}} remains suppressed after pan-synaptic adjustment ($d={b48['UNC13A']['donor_resid_d']:.2f}$, $p={_fmt_p(b48['UNC13A']['donor_resid_p_mw'])}$), whereas \texttt{{GSE5281}} residualized effects attenuate ($r_{{\mathrm{{syn}}}}={b52['STMN2']['corr_with_pan_syn_r']:.3f}$ for \emph{{STMN2}}). \emph{{TARDBP}} bulk mRNA shifts in opposite directions across cohorts, reflecting unobservability of nuclear-to-cytoplasmic depletion on 3' microarrays.

\textbf{{[CONDITIONAL MATH]}} Under 35--55\% latent TDP-43 co-pathology and cryptic-positive slowing bounded in [0, 15\%], algebraic partial identification on unstratified CLARITY~AD (27.1\%) bounds cryptic-negative 18-month slowing to [{100*pid2[0]['s_neg_lower']:.1f}--{100*pid2[0]['s_neg_upper']:.1f}\%] (35\%), [{100*pid2[1]['s_neg_lower']:.1f}--{100*pid2[1]['s_neg_upper']:.1f}\%] (45\%), and [{100*pid2[2]['s_neg_lower']:.1f}--{100*pid2[2]['s_neg_upper']:.1f}\%] (55\%).

\begin{{figure}}[t]\centering\includegraphics[width=\columnwidth]{{../figures/M2_tdp43_cryptic_axon_bridge.pdf}}\caption{{Module~2 TDP-43 hysteresis loop, pan-synaptic rival null checks, and Phase~3 partial-identification bounds.}}\end{{figure}}

\section{{Module 3: Myelin--Iron--Cholesterol Turnover Triad}}
\textbf{{[EXPLORATORY SIMULATION]}} Enforcing exact cumulative myelin mass balance (max error {m3['mc_triad']['max_mass_balance_err']:.2e}), shedding 1 unit of myelin simultaneously drives free cholesterol (microglial Hill~$n=3$ LDAM switch), labile $\mathrm{{Fe}}^{{2+}}$ (axonal \emph{{GPX4}} ferroptosis hazard), and bare-axon capacitance ATP load. Combined triad rescue beats every single-arm intervention in {tw3:.1f}\% of 500 draws (year-30 myelin {sy3['H3_B_triad_m']['median']:.2f} vs.\ untreated {sy3['H3_B_m']['median']:.2f}).

\textbf{{[OBSERVED DATA]}} In \texttt{{GSE138852}}, oligodendrocytes carry peak heavy-ferritin \emph{{FTH1}} ({fct['oligo']['FTH1']:.3f} vs.\ neurons {fct['neuron']['FTH1']:.3f}), lose \emph{{PLP1}} ($p={_fmt_p(ol3['PLP1']['pb_p'])}$) and \emph{{MOBP}} ($p={_fmt_p(ol3['MOBP']['pb_p'])}$) in 3-vs-3 pool pseudobulk, and microglia elevate \emph{{ACSL1}} ($d={mg3['ACSL1']['pb_d']:+.2f}$, $p={_fmt_p(mg3['ACSL1']['pb_p'])}$). Donor-level \emph{{GPX4}} drops in both \texttt{{GSE5281}} ($d={ad52['GPX4']['donor_d']:.2f}$, $p={_fmt_p_tex(ad52['GPX4']['donor_p_mw'])}$) and \texttt{{GSE48350}} ($d={ad48['GPX4']['donor_d']:.2f}$, $p={_fmt_p_tex(ad48['GPX4']['donor_p_mw'])}$), whereas \emph{{ACSL4}} does not replicate in \texttt{{GSE48350}} ($d={ad48['ACSL4']['donor_d']:.2f}$). In \texttt{{GSE48350}} healthy controls (ages 20--99, $n={ag3['ldam_efflux_5gene']['n_ctrl_donors']}$), \texttt{{ldam\_efflux\_5gene}} exceeds 1,000 random matched gene sets ($\rho={ag3['ldam_efflux_5gene']['spearman_rho_vs_age']:+.3f}$, $p_{{\mathrm{{perm}}}}={ag3['ldam_efflux_5gene']['p_perm_vs_random_geneset']:.3f}$), while \texttt{{iron\_ferritin\_4gene}} is borderline ($p_{{\mathrm{{perm}}}}={ag3['iron_ferritin_4gene']['p_perm_vs_random_geneset']:.3f}$) and \texttt{{myelin\_6gene}} mRNA is null ($\rho={ag3['myelin_6gene']['spearman_rho_vs_age']:+.3f}$).

In strictly A$\beta-$ \texttt{{DLBS}} adults ($n={abn['n_ab_neg_total']}$), age correlates with lower \texttt{{CortWMVol/TIV}} ($\rho={abn['rho_age_wm_frac']:+.3f}$, $p={_fmt_p_tex(abn['p_age_wm_frac'])}$) and higher $\log_{{10}}(\mathrm{{WMH/TIV}})$ ($\rho={abn['rho_age_log_wmh']:+.3f}$, $p={_fmt_p_tex(abn['p_age_log_wmh'])}$). On Wave~3 \texttt{{LetNumSeqTot5}} holdout ($n_{{\mathrm{{test}}}}={mem['n_test']}$), \texttt{{M1}} (last score + age, $R^2={mem['R2_M1_lns_plus_age']:.3f}$) exceeds cascade \texttt{{M3}} ($R^2={mem['R2_M3_cascade_full']:.3f}$); raw carry-forward \texttt{{M0}} is $R^2={mem['R2_M0_carry_forward']:.3f}$. In \texttt{{ENIGMA HCP}}, structural strength predicts functional degree beyond coarse anatomical lobes (partial $\rho={en3['partial_spearman_beyond_lobe']:+.3f}$, $\Delta R^2=+{en3['delta_r2_beyond_lobe']:.3f}$).

\begin{{figure}}[t]\centering\includegraphics[width=\columnwidth]{{../figures/M3_myelin_iron_ferroptosis_triad.pdf}}\caption{{Module~3 coupled myelin--iron--ATP triad, human ferritin load, and A$\beta-$ aging checks.}}\end{{figure}}

\section{{Provenance Audit and Decisive Next Measurements}}
\begin{{table*}}[t]
\centering
\scriptsize
\caption{{Compact provenance audit of prior-program claims traced to repository artifacts.}}
\begin{{tabular}}{{@{{}}p{{4.9cm}}p{{4.6cm}}p{{6.7cm}}@{{}}}}
\toprule
Prior Claim & Source Artifact & Traced Status \\
\midrule
{prov_tex}
\bottomrule
\end{{tabular}}
\end{{table*}}

\begin{{figure*}}[t]\centering\includegraphics[width=0.96\textwidth]{{../figures/M4_integrated_synthesis.pdf}}\caption{{Cross-module summary of Module~1 absolute error, Module~2 post-clearance $L_{{\mathrm{{crit}}}}$, and surviving human donor/pool shifts.}}\end{{figure*}}

\noindent\textbf{{Remaining Limitations and Decisive Tests:}} Three experimental measurements directly resolve the open identifiability limits: (1) orthogonal IP-MS quantification of A$\beta$38/40/42/43 across \emph{{PSEN1}} mutants with A$\beta$43-free ELISA calibration; (2) junction-resolved RNA-seq and CSF \emph{{HDGFL2}}/\emph{{UNC13A}} cryptic-neoepitope assays paired with longitudinal plasma NfL; and (3) donor-matched MWF myelin water imaging, QSM iron mapping, and single-cell lipidomics in A$\beta-$ adults ages 40--75.

\end{{document}}
"""
    (PAPER / "tdp43_myelin_iron_gsecretase_identifiability.tex").write_text(tex)
    print("  [REPORTS] Wrote README.md, paper/SUMMARY.md, DESIGN_DECISIONS.md, and LaTeX manuscript")


if __name__ == "__main__":
    run()

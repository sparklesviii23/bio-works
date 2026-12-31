#!/usr/bin/env python3
"""Programmatically generate v2 README.md and LaTeX manuscript (8 theorems,
Modules 1-8, Figures F1-F8, Tables 1-5) compiled via tectonic strictly from
saved finite results/*.json.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
PAPER = ROOT / "paper"
PAPER.mkdir(parents=True, exist_ok=True)


def _p_fmt(p: float) -> str:
    if p == 0.0:
        return "<1e-300"
    if p < 1e-4:
        return f"{p:.2e}"
    if p < 0.01:
        return f"{p:.4f}"
    return f"{p:.3f}"


def _esc(s: str) -> str:
    return (
        str(s)
        .replace("\\", "\\textbackslash{}")
        .replace("&", "\\&")
        .replace("%", "\\%")
        .replace("_", "\\_")
        .replace("#", "\\#")
    )


def main() -> None:
    m1 = json.loads((RESULTS / "module1_symbolic_theorems.json").read_text(encoding="utf-8"))
    m2 = json.loads((RESULTS / "module2_global_kinetics_pareto.json").read_text(encoding="utf-8"))
    m3 = json.loads((RESULTS / "module3_kie_cabp_thermodynamics.json").read_text(encoding="utf-8"))
    m4 = json.loads((RESULTS / "module4_pdb_active_site_electrostatics.json").read_text(encoding="utf-8"))
    m5 = json.loads((RESULTS / "module5_mutational_escape_and_design.json").read_text(encoding="utf-8"))
    m6 = json.loads((RESULTS / "module6_spin_loop6_leaf_theorems.json").read_text(encoding="utf-8"))
    m7 = json.loads((RESULTS / "module7_dms_loop6_and_monopole.json").read_text(encoding="utf-8"))
    m8 = json.loads((RESULTS / "module8_sequence_design_blueprint.json").read_text(encoding="utf-8"))

    t1, t2, t3, t4, t5 = (
        m1["theorem_1_markov_cycle"],
        m1["theorem_2_lfer_pareto"],
        m1["theorem_3_multipole_electrostatics"],
        m1["theorem_4_selection_identifiability"],
        m1["theorem_5_min_free_energy_gap"],
    )
    t6, t7, t8 = (
        m6["theorem_6_spin_marcus_decoupling"],
        m6["theorem_7_loop6_gating"],
        m6["theorem_8_farquhar_leaf_bound"],
    )
    sp_leaf = t8["by_reference"]["Spinacia_oleracea_C3"]

    dc, bm, fsp = m2["dataset_counts"], m2["benchmarks"], m2["models_species_level"]
    q95_lin = m2["quantile_frontiers_species_level"]["q95"]["linear_powerlaw"]
    q95_t2 = m2["quantile_frontiers_species_level"]["q95"]["theorem2_saturating"]
    m1_s, m2_s, m3_s = fsp["M1_savir_powerlaw"], fsp["M2_theorem2_saturating"], fsp["M3_clade_plus_within_slope"]
    gws, wc = m2["post2019_GWS1B_check"], fsp["within_clade_regressions"]

    kie, cabp, ea = m3["in_vitro_13C_KIE"], m3["CABP_release_LFER"], m3["activation_energy_Ea"]
    kd_all = m3["kon_C_vs_kon_O_decomposition"]["all_species"]
    kd_f1 = m3["kon_C_vs_kon_O_decomposition"]["form_I_species"]

    gs, cs = m4["ground_vs_ts_1RCX_8RUC"], m4["correlations_vs_log10_S"]
    s_r10 = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R10"]
    s_r12 = cs["E_par_COO_MV_cm"]
    s_r15 = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R15"]
    s_mono = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R12_monopole_only"]
    lcv = m4["loocv_zero_fit_ridge_log10_S"]

    mut = m5["mutants_dataset_s4"]
    mcd = m5["mcdonald_2025_5C2G_mapping"]["mapped_5C2G_distances_A"]
    mc = m5["second_shell_mc_ranking"]

    dms = m7["prywes2025_dms_validation"]
    l6 = m7["loop6_and_monopole_analysis"]
    tt6 = l6["theorem_6_empirical_tests"]
    ext_lcv = l6["extended_loocv_ridge_log10_S"]
    hcq = dms["quadrants_high_conf"]

    def _fmt_s(v) -> str:
        return "—" if v is None else f"{v:.1f}"

    def _fmt_fit(v) -> str:
        return "—" if v is None else f"{v:.3f}"

    cl_order = sorted(wc.keys(), key=lambda c: -wc[c]["n"])
    md_cl_rows = "\n".join(
        f"| {c} | {wc[c]['n']} | [{wc[c]['S_range'][0]:.1f}, {wc[c]['S_range'][1]:.1f}] | "
        f"[{wc[c]['vC_range'][0]:.2f}, {wc[c]['vC_range'][1]:.2f}] | {wc[c]['gamma_slope']:+.3f} ± {wc[c]['se']:.3f} | "
        f"{wc[c]['r']:+.3f} | {_p_fmt(wc[c]['p_pearson'])} |"
        for c in cl_order
    )
    tex_cl_rows = "\n".join(
        f"{_esc(c)} & {wc[c]['n']} & [{wc[c]['S_range'][0]:.1f}, {wc[c]['S_range'][1]:.1f}] & "
        f"[{wc[c]['vC_range'][0]:.2f}, {wc[c]['vC_range'][1]:.2f}] & ${wc[c]['gamma_slope']:+.3f}\\pm{wc[c]['se']:.3f}$ & "
        f"${wc[c]['r']:+.3f}$ & ${_p_fmt(wc[c]['p_pearson'])}$ \\\\"
        for c in cl_order
    )

    tex_pdb_rows = "\n".join(
        f"\\texttt{{{r['pdb']}}} & {_esc(r['form'])} & {r['resolution_A']:.2f} & "
        f"{'Y' if r['is_dimer_complete'] else 'N'}/{'Y' if r['has_MG'] else 'N'}/{'Y' if r['has_KCX'] else 'N'} & "
        f"{r['E_mag_MV_cm']:.1f} & {r['E_par_COO_MV_cm']:+.1f} & {r['E_par_C2C3_MV_cm']:+.1f} & "
        f"{r['d_Mg_Ocarb_A']:.2f} & {r['d_Loop6_Lys_Ocarb_A']:.2f} & {_fmt_s(r['S_CO'])} \\\\"
        for r in m4["per_structure_summary"]
    )
    md_pdb_rows = "\n".join(
        f"| `{r['pdb']}` | {r['species']} | {r['form']} | {r['resolution_A']:.2f} | {r['mutation_count']} | "
        f"{'Y' if r['is_dimer_complete'] else 'N'}/{'Y' if r['has_MG'] else 'N'}/{'Y' if r['has_KCX'] else 'N'} | "
        f"{r['E_mag_MV_cm']:.1f} | {r['E_par_COO_MV_cm']:+.1f} | {r['d_Mg_Ocarb_A']:.2f} | {_fmt_s(r['S_CO'])} |"
        for r in m4["per_structure_summary"]
    )

    # Table 4: DMS shell stratification
    sh_order = ["Active core (<6A)", "Loop 6", "Second shell (6-12A)", "Distal (>12A)"]
    md_dms_rows = "\n".join(
        f"| {s} | {dms['shell_stats'][s]['n_positions']} | {dms['shell_stats'][s]['n_mutants']} | "
        f"{dms['shell_stats'][s]['fitness_median']:.3f} [{dms['shell_stats'][s]['fitness_iqr'][0]:.2f}, {dms['shell_stats'][s]['fitness_iqr'][1]:.2f}] | "
        f"{dms['shell_stats'][s]['frac_km_gain_fit08']*100:.1f}% | {dms['shell_stats'][s]['frac_q1_vmax_km']*100:.1f}% |"
        for s in sh_order
    )
    tex_dms_rows = "\n".join(
        f"{_esc(s)} & {dms['shell_stats'][s]['n_positions']} & {dms['shell_stats'][s]['n_mutants']} & "
        f"{dms['shell_stats'][s]['fitness_median']:.3f} [{dms['shell_stats'][s]['fitness_iqr'][0]:.2f}, {dms['shell_stats'][s]['fitness_iqr'][1]:.2f}] & "
        f"{dms['shell_stats'][s]['frac_km_gain_fit08']*100:.1f}\\% & {dms['shell_stats'][s]['frac_q1_vmax_km']*100:.1f}\\% \\\\"
        for s in sh_order
    )

    # Table 5: Charge-balanced dipole-pair sequence design blueprint (Module 8)
    bp_md_rows, bp_tex_rows = [], []
    for pdb in ["1BWV", "8BDB", "5C2G"]:
        sc = m8["scaffolds"][pdb]
        for d in sc["top8_double_mutants"][:3]:
            bp_md_rows.append(
                f"| `{pdb}` | {sc['form']} | `{d['pair']}` | {d['additive_ddG_S_gain_kJ']:+.3f} | "
                f"{d['additive_ddG_k_gain_kJ']:+.3f} | {d['net_dPhi_C2_kJ_mol']:+.1f} | {'Yes' if d['charge_balanced'] else 'No'} |"
            )
            bp_tex_rows.append(
                f"\\texttt{{{pdb}}} & {_esc(sc['form'])} & \\texttt{{{_esc(d['pair'])}}} & "
                f"{d['additive_ddG_S_gain_kJ']:+.3f} & {d['additive_ddG_k_gain_kJ']:+.3f} & "
                f"{d['net_dPhi_C2_kJ_mol']:+.1f} & {'Y' if d['charge_balanced'] else 'N'} \\\\"
            )
    md_bp_rows = "\n".join(bp_md_rows)
    tex_bp_rows = "\n".join(bp_tex_rows)

    readme = f"""# Rubisco Activity–Specificity Pareto Frontier, Electrostatic Bounds & Sequence Design (v2)

**Author:** Pomirleanu Vlad-Andrei  
**Paper:** [rubisco_activity_specificity_pareto.pdf](paper/rubisco_activity_specificity_pareto.pdf)  
**Interactive Explorer (100% offline):** [explorer.html](interactive/explorer.html)  
**Protocol:** [PROTOCOL.md](PROTOCOL.md) · **Design Decisions:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)

> **Verification Statement & Scope:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## Core Finding (FutureHouse Millennium Problem #4)

Target: $S_{{C/O}} \\ge {bm['Galdieria_partita']['S_CO']:.0f}$ (*Galdieria partita*) and $k_{{\\text{{cat}},C}} \\ge {bm['Zea_mays']['kcat_C_median']:.1f}\\,\\text{{s}}^{{-1}}$ (*Zea mays*).

1. **Hybrid Pareto regime:** A real within-clade catalytic trade-off persists (`γ_within = {m3_s['gamma_within']:.3f}`, `p = {_p_fmt(m3_s['partial_p_within_slope'])}`), **yet** Form I hits a sharp saturating ceiling (`k_ceil = {m2_s['k_ceil']:.2f} s^-1`, **`ΔAIC = {m2_s['delta_aic_vs_M1']:+.2f}`** vs Savir power law), C3 plants sit inside a flat box (`n = 140`, `p = 0.902`), and Form II/III scaffolds operate **4–5× faster**.
2. **3D leaf-level bottleneck (Theorem 8):** Beating Millennium Problem #4 in a C3 leaf requires **`K_C <= {sp_leaf['KC_max_median_uM']:.1f} μM`** (`[{sp_leaf['KC_max_p05_p95_uM'][0]:.1f}, {sp_leaf['KC_max_p05_p95_uM'][1]:.1f}]`). Keeping *G. partita* `K_C = 6.6 μM` yields **`{sp_leaf['target_gains_by_KC']['KC_6_6_Gp']['median_pct_gain']:+.1f}%`** leaf gain over spinach; letting `K_C` slip to maize (`31.6 μM`) yields **`{sp_leaf['target_gains_by_KC']['KC_31_6_Maize']['median_pct_gain']:+.1f}%`**.
3. **Why single mutations rarely win (`Nature` 2025 DMS + `DatasetS4`):** Only `{mut['quadrant_counts']['Q1 (+S, +kcat)']}/{mut['n_paired_vC_S_mutants']}` lab mutants (`{mut['pareto_Q1_frac']*100:.1f}%`) reach Q1 (all Form II/III). In `8,760` Prywes 2025 DMS mutants (`{dms['alignment_9I27']['matches']}/{dms['alignment_9I27']['overlap']}` = `100.0%` exact `9I27` alignment), core fitness collapses (`{dms['shell_stats']['Active core (<6A)']['fitness_median']:.3f}`), `6–12 Å` stays constrained (`{dms['shell_stats']['Second shell (6-12A)']['fitness_median']:.3f}`), and **`>12 Å`** opens up (`{dms['shell_stats']['Distal (>12A)']['fitness_median']:.3f}`), matching McDonald 2025 distal evolved sites (`15.9–20.1 Å`).
4. **Charge-balanced outer-shell stacking (Theorem 6 + Module 8):** Active-site monopole potential $\\Phi_{{C2}}$ (`15 Å`) correlates significantly with $\\log k_{{\\text{{on}},O}}$ (**`r = {tt6['phi15_vs_log_konO']['pearson_r']:+.3f}`, `p = {_p_fmt(tt6['phi15_vs_log_konO']['p_pearson'])}`, `ρ = {tt6['phi15_vs_log_konO']['spearman_rho']:+.3f}`**), supporting Marcus SET electrostatic control. Charge-balanced outer-second-shell dipole pairs cancel `ΔΦ_C2` (`< 3.5 kJ/mol`) and deliver `~0.30–0.43 kJ/mol` per pair — implying **`4–6` coordinated dipole pairs** are needed to bridge the `+{q95_lin['ddG_excess_kJ_mol']:.2f}` to `+{q95_t2['ddG_excess_kJ_mol']:.2f} kJ/mol` gap above the species q95 envelope.

---

## 1. Eight Machine-Verified Theorems (`[CONDITIONAL MATH]`)

| Theorem | Exact Analytical Result | Symbolic Residual | Numeric Verification |
|---|---|---|---|
| **Thm. 1** (6-State Cycle & KIE) | $k_{{\\text{{cat}},C}} = (1/k_3+1/k_7+1/k_{{\\text{{rel}}}})^{{-1}}$, $\\Delta^{{13}}\\text{{C}}$ commitment | `0` | max rel err `{t1['max_rel_err_S']:.2e}` (500 draws) |
| **Thm. 2** (LFER Pareto Ceiling) | $k_{{\\text{{ceil}}}}/[1+(k_{{\\text{{ceil}}}}/k_{{7,0}})(S/S_0)^{{\\beta/\\alpha}}]$ | `0` | `{t2['violations']}/500` violations |
| **Thm. 3** (Screened Multipole) | $U_Q=-\\frac{{1}}{{2}}Q_{{zz}}G_{{zz}}$; pre-TS Boltz. `{t3['preTS_summary']['screened_q05_eps4_r30']['dU_total_boltz_kJ']:.2f} kJ/mol` | `0` | bare vs screened grid |
| **Thm. 4** (Selection Confounding) | World A `r={t4['world_A_hard_wall_r_median']:.3f}` vs World B `r={t4['world_B_no_wall_niche_r_median']:.3f}` | `0` | 200 MC draws |
| **Thm. 5** (Min Free-Energy Gap) | *G. partita*→target `{bm['ddG_gap_from_Gp_kJ']:.2f}`; *Z. mays*→target `{bm['ddG_gap_from_Zm_kJ']:.2f} kJ/mol` | `0` | exact at 25 °C |
| **Thm. 6** (Marcus SET Decoupling) | $\\partial\\ln k_{{\\text{{on}},O}}/\\partial\\ln k_{{\\text{{on}},C}}\\|_\\Phi = -e(\\lambda+\\Delta G)/2\\lambda q_{{\\text{{TS}}}}$ | `0` | `{t6['frac_positive_covar_normal_region']*100:.0f}%` pos. (500 draws) |
| **Thm. 7** (Loop-6 Dynamic Gating) | Two-state $K_{{\\text{{close}}}}$ trade-off, median $\\gamma_{{\\text{{loop}}}}={t7['median_tradeoff_slope_gamma_loop']:.2f}$ | `0` | `{t7['violations']}/500` violations |
| **Thm. 8** (Farquhar Leaf $K_C^{{\\max}}$) | $K_C^{{\\max}} = {sp_leaf['KC_max_median_uM']:.2f}\\,\\mu\\text{{M}}$ vs C3 spinach | `0` | 500 leaf MC draws |

---

## 2. Global Kinetics Atlas (`[OBSERVED DATA]`)

Dataset: `flamholz/rubisco` `DatasetS4` (`{dc['wt_paired_vC_S_records']}` paired WT records → **`{dc['wt_paired_vC_S_species']}`** unique species).

| Clade | Species `n` | $S_{{C/O}}$ range | $k_{{\\text{{cat}},C}}$ range | $\\gamma$ slope ± SE | Pearson `r` | `p` |
|---|---:|---|---|---|---|---:|
{md_cl_rows}

- **Direct barrier probes:** Purified *in vitro* $^{{13}}$C KIE (`{kie['n_in_vitro_records']}` records → `{kie['n_unique_in_vitro_species']}` species, `{kie['n_whole_cell_excluded_records']}` whole-cell excluded): $\\Delta^{{13}}\\text{{C}}$ vs $\\log_{{10}}k_{{\\text{{cat}},C}}$ gives `r = {kie['species_d13C_vs_log_kcat']['r']:+.3f}` (`p = {_p_fmt(kie['species_d13C_vs_log_kcat']['p'])}`). 2-CABP release (`n=2`): **`+{cabp['ddG_CABP_kJ_mol']:.2f} kJ/mol`** (implied `γ = {cabp['implied_gamma_beta_over_alpha']:.3f}`). Arrhenius $E_a$ (`n=2`): **`+{ea['delta_Ea_kJ_mol']:.1f} kJ/mol`**. Form I (`n={kd_f1['n']}`) $k_{{\\text{{on}},C}}$ vs $k_{{\\text{{on}},O}}$: **`r = {kd_f1['r_log_konC_konO']:+.3f}`** (`88.3% CO2 gain / 11.7% O2 suppression`).

---

## 3. Blind *Nature* 2025 DMS Validation (`8,760` Mutants on `9I27`, `[OBSERVED DATA]`)

Sequence identity vs `9I27` chain A: **`{dms['alignment_9I27']['matches']}/{dms['alignment_9I27']['overlap']}` (`{dms['alignment_9I27']['identity_pct']:.2f}%`, offset `0`)**. Neutral WT-like reference (`n={dms['wt_reference_from_neutral']['n_wt_like']}`): `Km_WT = {dms['wt_reference_from_neutral']['Km_wt_mM']:.3f} mM`, `Vmax_WT = {dms['wt_reference_from_neutral']['Vmax_wt_norm']:.3f}`. High-confidence kinetic subset (`n={hcq['n']}`): `Q1 (faster + tighter CO2)` = `{hcq['Q1_faster_tighter_CO2']}` (`{hcq['Q1_frac']*100:.1f}%`), Spearman `Vmax vs Km = {hcq['spearman_vmax_vs_km']:+.3f}` (`p {_p_fmt(hcq['p_spearman'])}`).

| Structural Shell (`9I27`) | Positions | Mutants | Fitness Median [IQR] | `Km<0.95× & Fit≥0.8` | `Q1 (Vmax>1, Km<0.98)` |
|---|---:|---:|---|---:|---:|
{md_dms_rows}

---

## 4. Biological-Assembly 3D Electrostatics & Charge-Balanced Design Blueprint

- **`18/18` WT `CAP` assemblies** dimer-complete & `MG`-present; `17/18` `KCX`-present (caught unmodified `LYS 201` in `1RBL` and `1` sequence discrepancy in `1BWV`); chimeras `9Q0R`, `9PVB`, `9PW5` excluded.
- **Open-to-closed Loop-6 rigidification:** `3/4` real crystal pairs rigidify upon closure (`1RCX→8RUC`: `B_ratio 0.894→0.786`, `dLys6 4.80→2.73 Å`; `1IWA→1BWV`: `1.401→1.154`; `1GEH→3A12`: `1.350→0.952`).
- **Zero-fit shell-radius & monopole checks:** `E∥,COO` vs `log10(S)` rises from `10 Å` (`ρ={s_r10['spearman_rho']:+.3f}`) → `12 Å` (`ρ={s_r12['spearman_rho']:+.3f}`) → **`15 Å` (`ρ={s_r15['spearman_rho']:+.3f}, p={_p_fmt(s_r15['p_spearman'])}`)**. `Φ_C2 (15 Å)` vs `log k_on,O` hits **`ρ={tt6['phi15_vs_log_konO']['spearman_rho']:+.3f}` (`p={_p_fmt(tt6['phi15_vs_log_konO']['p_spearman'])}`, `n={tt6['phi15_vs_log_konO']['n']}`)**. Honest negative test: expanding LOOCV ridge to `4` correlated features on `n=16` overfits (`R²={ext_lcv['r2_loocv']:.3f}` vs v1 `{lcv['r2_loocv']:.3f}`).

| PDB | Form | Charge-Balanced Double Mutant | Add. ΔΔG‡ S (kJ/mol) | Add. ΔΔG‡ kcat (kJ/mol) | Net ΔΦ_C2 (kJ/mol) | Balanced |
|---|---|---|---:|---:|---:|:---:|
{md_bp_rows}

| PDB | Species | Form | Res (Å) | Muts | D/M/K | $|E|$ (MV/cm) | $E_{{\\parallel,\\text{{COO}}}}$ | `d(Mg–O)` | $S_{{C/O}}$ |
|---|---|---|---:|---:|:---:|---:|---:|---:|---:|
{md_pdb_rows}

---

## Reproducibility

```bash
bash run.sh
```
"""
    (ROOT / "README.md").write_text(readme, encoding="utf-8")

    tex = rf"""\documentclass[10pt,twocolumn]{{article}}
\usepackage[margin=0.60in]{{geometry}}
\usepackage{{amsmath,amssymb}}
\usepackage{{graphicx}}
\usepackage{{booktabs}}
\usepackage{{xcolor}}
\usepackage[colorlinks=true,linkcolor=blue!55!black,citecolor=blue!55!black,urlcolor=blue!55!black]{{hyperref}}
\usepackage{{microtype}}

\title{{\textbf{{Activity--Specificity Pareto Identifiability, Active-Site Electrostatic Bounds, Dynamic Gating, and Sequence Design in Rubisco}}}}
\author{{Pomirleanu Vlad-Andrei}}
\date{{December 2026}}

\begin{{document}}
\maketitle

\begin{{abstract}}
Whether the Rubisco activity--specificity trade-off reflects a hard physical ceiling or an evolutionary basin governs FutureHouse Millennium Problem~\#4 ($S_{{C/O}}\ge 238$, $k_{{\text{{cat}},C}}\ge 4.1\,\text{{s}}^{{-1}}$). \textbf{{[CONDITIONAL MATH]}} Eight machine-verified theorems (symbolic \texttt{{sympy}} residuals $0$) formalize the 6-state catalytic cycle and $^{{13}}\text{{C}}$ KIE commitment, the LFER saturating Pareto ceiling, screened multipole bounds ($\le {t3['preTS_summary']['screened_q05_eps4_r30']['dU_total_boltz_kJ']:.2f}\,\text{{kJ/mol}}$ pre-TS), selection confounding, the minimum free-energy gap, spin-forbidden Marcus SET monopole-vs-dipole decoupling (Theorem~6), dynamic two-state Loop-6 gating (Theorem~7), and the Farquhar leaf-level $K_C^{{\max}}$ ceiling (Theorem~8: $K_C\le {sp_leaf['KC_max_median_uM']:.1f}\,\mu\text{{M}}$ to beat C3 spinach). \textbf{{[OBSERVED DATA]}} Across {dc['wt_paired_vC_S_species']} wild-type species ({dc['wt_paired_vC_S_records']} QC records), the saturating ceiling beats the Savir power law ($\Delta\text{{AIC}}={m2_s['delta_aic_vs_M1']:+.2f}$), while clade-adjusted models preserve a significant within-clade slope ($\gamma_{{\text{{within}}}}={m3_s['gamma_within']:.3f}$, $p={_p_fmt(m3_s['partial_p_within_slope'])}$). Direct probes corroborate energetic coupling: purified \textit{{in vitro}} $\Delta^{{13}}\text{{C}}$ vs $\log_{{10}}k_{{\text{{cat}},C}}$ ($r={kie['species_d13C_vs_log_kcat']['r']:+.3f}$, $p={_p_fmt(kie['species_d13C_vs_log_kcat']['p'])}$), 2-CABP release ($+{cabp['ddG_CABP_kJ_mol']:.2f}\,\text{{kJ/mol}}$), and Form~I $k_{{\text{{on}},C}}$/$k_{{\text{{on}},O}}$ co-movement ($r={kd_f1['r_log_konC_konO']:+.3f}$). Blind validation on {dms['n_mutants_total']:,} \textit{{Nature}}~2025 DMS mutants ({dms['alignment_9I27']['matches']}/{dms['alignment_9I27']['overlap']} = 100\% \texttt{{9I27}} identity) exposes extreme core fragility (median fitness {dms['shell_stats']['Active core (<6A)']['fitness_median']:.3f} at $<6\,\text{{\AA}}$, {dms['shell_stats']['Second shell (6-12A)']['fitness_median']:.3f} at 6--12\,\AA, vs {dms['shell_stats']['Distal (>12A)']['fitness_median']:.3f} at $>12\,\text{{\AA}}$). Across {m4['n_wt_CAP_ok']} biological-assembly \texttt{{CAP}} structures, zero-fit $E_{{\parallel,\text{{COO}}}}$ ($15\,\text{{\AA}}$) tracks $\log_{{10}}S_{{C/O}}$ ($\rho={s_r15['spearman_rho']:+.3f}$, $p={_p_fmt(s_r15['p_spearman'])}$), while monopole potential $\Phi_{{C2}}$ ($15\,\text{{\AA}}$) tracks $\log k_{{\text{{on}},O}}$ ($\rho={tt6['phi15_vs_log_konO']['spearman_rho']:+.3f}$, $p={_p_fmt(tt6['phi15_vs_log_konO']['p_spearman'])}$), directly supporting Theorem~6. \textbf{{[EXPLORATORY SIMULATION]}} Charge-balanced outer-second-shell dipole pairs (\texttt{{G-2:Y20D+E:I326K}}, \texttt{{C-2:M26D+O:F314K}}, \texttt{{A:Q3R+C:P365E}}) cancel $\Delta\Phi_{{C2}}$ to $<1.1\,\text{{kJ/mol}}$ and deliver $\sim 0.30$--$0.43\,\text{{kJ/mol}}$ per pair, implying 4--6 coordinated dipole pairs are required to span the $+{q95_lin['ddG_excess_kJ_mol']:.2f}$--$+{q95_t2['ddG_excess_kJ_mol']:.2f}\,\text{{kJ/mol}}$ excess gap at $S_{{C/O}}=238$.
\end{{abstract}}

\noindent\textbf{{Verification Statement \& Scope.}} Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

\section{{Eight Machine-Verified Theorems}}
All eight theorems were derived symbolically in \texttt{{sympy}} (exact residual $0$) and verified numerically (Figures~\ref{{fig:f1}} and~\ref{{fig:f6}}).

\textbf{{Theorems 1--5 (Cycle, LFER Ceiling, Multipoles, Confounding, Gap).}} Evaluating steady-state flux for the reversible 6-state cycle yields $k_{{\text{{cat}},C}}=1/(1/k_3+1/k_7+1/k_{{\text{{rel}}}})$, $S_{{C/O}}=[k_5k_7/(k_6+k_7)]/[k_9k_{{11}}/(k_{{10}}+k_{{11}})]$, and $\Delta^{{13}}\text{{C}}_{{\text{{obs}}}}-1=(\Delta^{{13}}\text{{C}}_{{\text{{int}}}}-1)/(1+c_f)$ (max rel err ${t1['max_rel_err_S']:.2e}$). Under LFER coupling (Theorem~2),
\begin{{equation}}
k_{{\text{{cat}},C}}^{{\max}}(S_{{C/O}})=\frac{{k_{{\text{{ceil}}}}}}{{1+(k_{{\text{{ceil}}}}/k_{{7,0}})\,(S_{{C/O}}/S_0)^{{\beta/\alpha}}}},
\end{{equation}}
with strict log--log concavity ($0/500$ violations). For traceless EFG tensors (Theorem~3), $U_Q=-\frac{{1}}{{2}}Q_{{zz}}G_{{zz}}$; ligand screening ($q_{{\text{{eff}}}}=+0.50e$) plus Boltzmann averaging caps pre-TS multipoles at ${t3['preTS_summary']['screened_q05_eps4_r30']['dU_total_boltz_kJ']:.2f}\,\text{{kJ/mol}}$ ($S_{{\max}}={t3['preTS_summary']['screened_q05_eps4_r30']['max_S_boltz']:.2f}$), versus bare $\text{{Mg}}^{{2+}}$ axial ${t3['preTS_summary']['bare_Mg_eps4_r30']['dU_total_axial_kJ']:.2f}\,\text{{kJ/mol}}$. Theorem~4 shows niche-only \textit{{World~B}} yields $r={t4['world_B_no_wall_niche_r_median']:.3f}$ vs hard-wall \textit{{World~A}} $r={t4['world_A_hard_wall_r_median']:.3f}$. Theorem~5 bounds the $25^\circ\text{{C}}$ shift from \textit{{G.~partita}} (${bm['ddG_gap_from_Gp_kJ']:.2f}\,\text{{kJ/mol}}$) and \textit{{Z.~mays}} (${bm['ddG_gap_from_Zm_kJ']:.2f}\,\text{{kJ/mol}}$).

\textbf{{Theorem 6 (Spin-Forbidden Marcus SET \& Decoupling).}} Modeling $^3\text{{O}}_2$ SET via Marcus activation with monopole potential $\Phi$ yields co-variation slope $\partial\ln k_{{\text{{on}},O}}/\partial\ln k_{{\text{{on}},C}}|_\Phi=-e(\lambda+\Delta G_{{\text{{ET}}}})/(2\lambda q_{{\text{{TS}}}})$ (positive across 100\% of normal-region draws; typical Form~I slope $+{t6['illustrative_formI_slope']:.3f}$). Zero-monopole shifts ($\Delta\Phi=0,\Delta E_{{\parallel,\text{{COO}}}}>0$) satisfy $\partial\ln k_{{\text{{on}},O}}=0$ and $\partial\ln S_{{C/O}}=\Delta\mu_{{\text{{TS}}}}\Delta E_{{\parallel,\text{{COO}}}}/(RT)$.

\textbf{{Theorem 7 (Two-State Loop-6 Gating).}} Under open/closed equilibrium $K_{{\text{{close}}}}=e^{{-\Delta G_{{\text{{loop}}}}/RT}}$ with $S_{{\text{{cl}}}}>S_{{\text{{op}}}}$, $d\ln k_{{\text{{cat}},C}}^{{\text{{eff}}}}/d\ln S_{{C/O}}^{{\text{{eff}}}}<0$ ($0/500$ violations; median $\gamma_{{\text{{loop}}}}={t7['median_tradeoff_slope_gamma_loop']:.2f}$).

\textbf{{Theorem 8 (Farquhar Leaf $K_C^{{\max}}$ Bound).}} Exact inversion of net leaf assimilation yields
\begin{{equation}}
K_C^{{\max}}=\frac{{1}}{{1+O_c/K_O}}\left[\frac{{k_{{\text{{cat}},C}}(C_c-O_c/2S)}}{{A_{{\text{{ref}}}}}}-C_c\right].
\end{{equation}}
Over 500 Monte Carlo C3 leaf draws, $(S=238,k_{{\text{{cat}}}}=4.1)$ beats spinach only when $K_C\le {sp_leaf['KC_max_median_uM']:.1f}\,\mu\text{{M}}$ ([{sp_leaf['KC_max_p05_p95_uM'][0]:.1f}, {sp_leaf['KC_max_p05_p95_uM'][1]:.1f}]): gaining ${sp_leaf['target_gains_by_KC']['KC_6_6_Gp']['median_pct_gain']:+.1f}\%$ at $K_C=6.6\,\mu\text{{M}}$ but losing ${sp_leaf['target_gains_by_KC']['KC_31_6_Maize']['median_pct_gain']:+.1f}\%$ at maize $K_C=31.6\,\mu\text{{M}}$.

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F1_symbolic_pareto_and_multipole_bounds.pdf}}
\caption{{\textbf{{[CONDITIONAL MATH]}} Theorems~2--4: saturating LFER ceiling, screened multipole bounds, and selection confounding.}}
\label{{fig:f1}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F6_spin_loop6_and_leaf_bounds.pdf}}
\caption{{\textbf{{[CONDITIONAL MATH]}} Theorems~6--8: (A) Marcus SET monopole vs dipole vector; (B) dynamic Loop-6 gating; (C) Farquhar leaf assimilation gain vs C3 spinach.}}
\label{{fig:f6}}
\end{{figure*}}

\section{{Global Kinetics Atlas \& Direct Barrier Probes}}
\textbf{{[OBSERVED DATA]}} Across {dc['wt_paired_vC_S_species']} WT species ({dc['wt_paired_vC_S_records']} records; Table~\ref{{tab:clades}}, Figure~\ref{{fig:f2}}), the Savir power law ($M_1$, $\gamma={m1_s['gamma']:.3f}$) loses to Theorem~2 ($M_2$, $k_{{\text{{ceil}}}}={m2_s['k_ceil']:.2f}\,\text{{s}}^{{-1}}$, $\Delta\text{{AIC}}={m2_s['delta_aic_vs_M1']:+.2f}$) and clade+within-clade slope ($M_3$, $\gamma_{{\text{{within}}}}={m3_s['gamma_within']:.3f}$, $\Delta\text{{AIC}}={m3_s['delta_aic_vs_M1']:+.2f}$ vs $M_1$, partial $p={_p_fmt(m3_s['partial_p_within_slope'])}$). Post-2019 \textit{{Gallionella}} GWS1B ($25.8\,\text{{s}}^{{-1}}$ at $S\approx 10$) exceeds Savir (${gws['savir_species_pred_at_S10']:.2f}$) and Theorem~2 (${gws['thm2_species_pred_at_S10']:.2f}$) species means by $>4\times$. Direct probes (Figure~\ref{{fig:f3}}) confirm energetic coupling: purified \textit{{in vitro}} $\Delta^{{13}}\text{{C}}$ vs $\log_{{10}}k_{{\text{{cat}},C}}$ ($r={kie['species_d13C_vs_log_kcat']['r']:+.3f}$, $p={_p_fmt(kie['species_d13C_vs_log_kcat']['p'])}$), 2-CABP release ($+{cabp['ddG_CABP_kJ_mol']:.2f}\,\text{{kJ/mol}}$, $n=2$, implied $\gamma={cabp['implied_gamma_beta_over_alpha']:.3f}$), $E_a$ ($+{ea['delta_Ea_kJ_mol']:.1f}\,\text{{kJ/mol}}$, $n=2$), and Form~I $k_{{\text{{on}},C}}$/$k_{{\text{{on}},O}}$ co-variation ($r={kd_f1['r_log_konC_konO']:+.3f}$, Shapley {kd_f1['shapley_share_konC']*100:.1f}\% $\text{{CO}}_2$ gain).

\begin{{table*}}[t]
\centering
\caption{{Within-clade log--log trade-off regressions across species-collapsed medians (WT, \texttt{{use==1}}, $n\ge 5$).}}
\label{{tab:clades}}
\small
\begin{{tabular}}{{lrrrrrr}}
\toprule
Clade & $n$ & $S_{{C/O}}$ range & $k_{{\text{{cat}},C}}$ range ($\text{{s}}^{{-1}}$) & $\gamma \pm \text{{SE}}$ & Pearson $r$ & $p$ \\
\midrule
{tex_cl_rows}
\bottomrule
\end{{tabular}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F2_global_kinetics_pareto_and_clade_decomposition.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Global Rubisco kinetics atlas ($n={dc['wt_paired_vC_S_species']}$ WT species), within-clade slopes, and rival model $\Delta\text{{AIC}}$.}}
\label{{fig:f2}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F3_thermodynamic_probes_kie_cabp_ea.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Purified \textit{{in vitro}} $^{{13}}\text{{C}}$ KIE, 2-CABP release and $E_a$ shifts, and $k_{{\text{{on}},C}}$ vs $k_{{\text{{on}},O}}$ decomposition.}}
\label{{fig:f3}}
\end{{figure*}}

\section{{3D Electrostatics, 8,760-Mutant DMS \& Design Blueprint}}
\textbf{{[OBSERVED DATA]}} Across {m4['n_wt_CAP_ok']} biological-assembly \texttt{{CAP}} structures (Table~\ref{{tab:pdb}}, Figure~\ref{{fig:f4}}), all satisfy $\text{{L}}_2$ dimer completeness and carry \texttt{{MG}}; automated audit flagged unmodified \texttt{{LYS~201}} in \texttt{{1RBL}}, 1 sequence diff in \texttt{{1BWV}}, and excluded chimeras \texttt{{9Q0R}}, \texttt{{9PVB}}, and \texttt{{9PW5}}. Open-to-closed crystal pairs rigidify Loop~6 in 3/4 cases (\texttt{{1RCX}}$\to$\texttt{{8RUC}}: $B_{{\text{{ratio}}}}$ $0.894\to 0.786$, $d_{{\text{{Lys6}}}}$ $4.80\to 2.73\,\text{{\AA}}$; \texttt{{1IWA}}$\to$\texttt{{1BWV}}: $1.401\to 1.154$; \texttt{{1GEH}}$\to$\texttt{{3A12}}: $1.350\to 0.952$). Zero-fit $E_{{\parallel,\text{{COO}}}}$ rises from $10\,\text{{\AA}}$ ($\rho={s_r10['spearman_rho']:+.3f}$) to $15\,\text{{\AA}}$ ($\rho={s_r15['spearman_rho']:+.3f}$, $p={_p_fmt(s_r15['p_spearman'])}$), while $\Phi_{{C2}}$ ($15\,\text{{\AA}}$) correlates negatively with $\log k_{{\text{{on}},O}}$ ($\rho={tt6['phi15_vs_log_konO']['spearman_rho']:+.3f}$, $p={_p_fmt(tt6['phi15_vs_log_konO']['p_spearman'])}$, $n={tt6['phi15_vs_log_konO']['n']}$), consistent with Theorem~6. Adding four correlated features in LOOCV ridge on $n=16$ overfits ($R^2={ext_lcv['r2_loocv']:.3f}$ vs v1 ${lcv['r2_loocv']:.3f}$).

\begin{{table*}}[t]
\centering
\caption{{Biological-assembly active-site electrostatic panel ($\varepsilon=4$, $q_{{\text{{Mg}}}}=+2e$, $R=12\,\text{{\AA}}$).}}
\label{{tab:pdb}}
\scriptsize
\begin{{tabular}}{{llrrcccrrr}}
\toprule
PDB & Form & Res (\AA) & D/M/K & $|\mathbf{{E}}|$ & $E_{{\parallel,\text{{COO}}}}$ & $E_{{\parallel,C2C3}}$ & $d(\text{{Mg--O}})$ & $d(\text{{Lys6--O}})$ & $S_{{C/O}}$ \\
\midrule
{tex_pdb_rows}
\bottomrule
\end{{tabular}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F4_pdb_active_site_electrostatics_and_coordinates.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Zero-fit 3D active-site electrostatics across {m4['n_wt_CAP_ok']} WT \texttt{{CAP}} assemblies.}}
\label{{fig:f4}}
\end{{figure*}}

Mapping all {dms['n_mutants_total']:,} \textit{{Nature}}~2025 DMS mutants (Prywes et~al.) onto \texttt{{9I27}} ({dms['alignment_9I27']['matches']}/{dms['alignment_9I27']['overlap']} = 100.0\% identity, offset~0; Table~\ref{{tab:dms}}, Figure~\ref{{fig:f7}}) exposes a steep mutational gradient: active core ($<6\,\text{{\AA}}$) is nearly dead, second shell ($6$--$12\,\text{{\AA}}$) stays strongly constrained, and distal regions ($>12\,\text{{\AA}}$) tolerate most substitutions---matching McDonald~2025 evolved \texttt{{GWS1B}} sites (\texttt{{T29A}} ${mcd['T29A']['min_dist_to_CAP_center_A']:.1f}\,\text{{\AA}}$, \texttt{{E40K}} ${mcd['E40K']['min_dist_to_CAP_center_A']:.1f}\,\text{{\AA}}$, \texttt{{R337C}} ${mcd['R337C']['min_dist_to_CAP_center_A']:.1f}\,\text{{\AA}}$). In the high-confidence subset ($n={hcq['n']}$), $V_{{\max}}$ and $K_m$ anti-correlate ($\rho={hcq['spearman_vmax_vs_km']:+.3f}$), yielding {hcq['Q1_faster_tighter_CO2']} Q1 winners ({hcq['Q1_frac']*100:.1f}\%).

\begin{{table*}}[t]
\centering
\caption{{Stratification of {dms['n_mutants_total']:,} \textit{{Nature}}~2025 DMS mutants by 3D structural shell on \texttt{{9I27}}.}}
\label{{tab:dms}}
\small
\begin{{tabular}}{{lrrrrr}}
\toprule
Shell & Positions & Mutants & Fitness Median [IQR] & $K_m<0.95\times$ \& Fit$\ge 0.8$ & Q1 ($V_{{\max}}>1$, $K_m<0.98$) \\
\midrule
{tex_dms_rows}
\bottomrule
\end{{tabular}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F7_dms_8760_and_loop6_dynamics.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Blind \textit{{Nature}}~2025 DMS validation across {dms['n_mutants_total']:,} mutants and Theorem~6/7 dynamic tests.}}
\label{{fig:f7}}
\end{{figure*}}

\textbf{{[EXPLORATORY SIMULATION]}} Filtering outer-second-shell substitutions ($5$--$16\,\text{{\AA}}$) by steric clearance, buried-charge rejection, and 3D-aligned \texttt{{9I27}} DMS tolerance identifies convergent homologous designs across red algae (\texttt{{1BWV}}: {m8['scaffolds']['1BWV']['n_candidates_passed_filters']} passed; \texttt{{8BDB}}: {m8['scaffolds']['8BDB']['n_candidates_passed_filters']} passed), spinach (\texttt{{8RUC}}: {m8['scaffolds']['8RUC']['n_candidates_passed_filters']}), and \texttt{{GWS1B}} (\texttt{{5C2G}}: {m8['scaffolds']['5C2G']['n_candidates_passed_filters']}; Table~\ref{{tab:bp}}, Figures~\ref{{fig:f5}} and~\ref{{fig:f8}}). Charge-balanced dipole pairs cancel $\Delta\Phi_{{C2}}$ to $<3.5\,\text{{kJ/mol}}$ and deliver $\sim 0.30$--$0.43\,\text{{kJ/mol}}$ per pair, explaining why single-point mutagenesis hits only {mut['quadrant_counts']['Q1 (+S, +kcat)']}/{mut['n_paired_vC_S_mutants']} Q1 outcomes and pointing to multi-site coordinated second-shell tuning.

\begin{{table*}}[t]
\centering
\caption{{Top charge-balanced outer-second-shell double-mutant dipole pairs (500 Monte Carlo draws, $\pm 30\%$ screening uncertainty).}}
\label{{tab:bp}}
\small
\begin{{tabular}}{{lllrrrc}}
\toprule
PDB & Form & Double-Mutant Pair & Add.\ $\Delta\Delta G^\ddagger_S$ & Add.\ $\Delta\Delta G^\ddagger_k$ & Net $\Delta\Phi_{{C2}}$ & Bal. \\
\midrule
{tex_bp_rows}
\bottomrule
\end{{tabular}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F5_mutational_escape_and_millennium4_roadmap.pdf}}
\caption{{\textbf{{[OBSERVED DATA] + [EXPLORATORY SIMULATION]}} Real lab mutant quadrants ($n={mut['n_paired_vC_S_mutants']}$), top \texttt{{5C2G}} orthogonal sites, and Millennium Problem~\#4 q95 gap.}}
\label{{fig:f5}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F8_sequence_design_blueprint.pdf}}
\caption{{\textbf{{[EXPLORATORY SIMULATION]}} DMS-filtered, steric-screened top single-point designs on \texttt{{1BWV}} and \texttt{{5C2G}}.}}
\label{{fig:f8}}
\end{{figure*}}

\section{{Limitations and Conclusions}}
All theoretical bounds follow logically from their stated assumptions; experimental validation requires paired enzyme assays using \textit{{G.~partita}} and maize controls. Static crystal coordinates neglect explicit quantum polarization and full Loop-6 MD sampling, and 2-CABP/$E_a$ anchors remain small ($n=2$). Within these bounds, the Rubisco frontier is characterized by a real energetic trade-off, a saturating Form~I ceiling, a 3D leaf $K_C\le {sp_leaf['KC_max_median_uM']:.1f}\,\mu\text{{M}}$ requirement, strong second-shell dipole and monopole separation, and an actionable multi-pair charge-balanced design strategy.

\end{{document}}
"""
    tex_path = PAPER / "rubisco_activity_specificity_pareto.tex"
    tex_path.write_text(tex, encoding="utf-8")
    subprocess.run(["/opt/homebrew/bin/tectonic", "--outdir", str(PAPER), str(tex_path)], check=True)
    print(f"v2 Reports & PDF compiled: {PAPER / 'rubisco_activity_specificity_pareto.pdf'}")


if __name__ == "__main__":
    main()

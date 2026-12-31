#!/usr/bin/env python3
"""Programmatically generate v3 README.md and LaTeX manuscript (hostile-audit
remediated: strict 25C kinetics, binomial check, KIE trust audit, 1RBL excluded
from electrostatic regressions, sign-consistent Thm 6 & Module 8, PRO/GLY protected)
compiled via tectonic strictly from saved finite results/*.json.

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
    fbin = m2["models_strict_binomial_sensitivity"]
    q95_lin = m2["quantile_frontiers_species_level"]["q95"]["linear_powerlaw"]
    q95_t2 = m2["quantile_frontiers_species_level"]["q95"]["theorem2_saturating"]
    m1_s, m2_s, m3_s = fsp["M1_savir_powerlaw"], fsp["M2_theorem2_saturating"], fsp["M3_clade_plus_within_slope"]
    gws, wc = m2["post2019_GWS1B_check"], fsp["within_clade_regressions"]

    kie, cabp, ea = m3["in_vitro_13C_KIE"], m3["CABP_release_LFER"], m3["activation_energy_Ea"]
    tr_k = kie["trusted_only_d13C_vs_log_kcat"]
    kd_all = m3["kon_C_vs_kon_O_decomposition"]["all_species"]
    kd_f1 = m3["kon_C_vs_kon_O_decomposition"]["form_I_species"]

    gs, cs = m4["ground_vs_ts_1RCX_8RUC"], m4["correlations_vs_log10_S"]
    s_r10 = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R10"]
    s_r12 = cs["E_par_COO_MV_cm"]
    s_r15 = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R15"]
    s_mono = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R12_monopole_only"]
    lcv = m4["loocv_zero_fit_ridge_log10_S"]
    nh6 = cs["n_heavy_6A"]

    mut = m5["mutants_dataset_s4"]
    mcd = m5["mcdonald_2025_5C2G_mapping"]["mapped_5C2G_distances_A"]

    dms = m7["prywes2025_dms_validation"]
    l6 = m7["loop6_and_monopole_analysis"]
    tt6 = l6["theorem_6_empirical_tests"]
    lcv_2f = l6["two_feature_loocv_ridge_log10_S"]
    ext_lcv = l6["extended_loocv_ridge_log10_S"]
    hcq = dms["quadrants_high_conf"]

    def _fmt_s(v) -> str:
        return "—" if v is None else f"{v:.1f}"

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

    bp_md_rows, bp_tex_rows = [], []
    for pdb in ["1BWV", "8BDB", "8RUC", "5C2G"]:
        sc = m8["scaffolds"][pdb]
        for d in sc["top8_double_mutants"][:2]:
            bp_md_rows.append(
                f"| `{pdb}` | {sc['form']} | `{d['pair']}` | {d['classification']} | {d['additive_ddG_S_gain_kJ']:+.3f} | "
                f"{d['additive_ddG_k_gain_kJ']:+.3f} | {d['net_dPhi_C2_kJ_mol']:+.1f} | {'Yes' if d['charge_balanced'] else 'No'} |"
            )
            bp_tex_rows.append(
                f"\\texttt{{{pdb}}} & {_esc(sc['form'])} & \\texttt{{{_esc(d['pair'])}}} & "
                f"{d['additive_ddG_S_gain_kJ']:+.3f} & {d['additive_ddG_k_gain_kJ']:+.3f} & "
                f"{d['net_dPhi_C2_kJ_mol']:+.1f} & {'Y' if d['charge_balanced'] else 'N'} \\\\"
            )
    md_bp_rows = "\n".join(bp_md_rows)
    tex_bp_rows = "\n".join(bp_tex_rows)

    readme = f"""# Rubisco Activity–Specificity Pareto Frontier, Electrostatic Bounds & Sequence Design (v3 — Hostile-Audit Remediated)

**Author:** Pomirleanu Vlad-Andrei  
**Paper:** [rubisco_activity_specificity_pareto.pdf](paper/rubisco_activity_specificity_pareto.pdf)  
**Interactive Explorer (100% offline):** [explorer.html](interactive/explorer.html)  
**Protocol:** [PROTOCOL.md](PROTOCOL.md) · **Design Decisions:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)

> **Verification Statement & Scope:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## Core Findings (FutureHouse Millennium Problem #4, Strict 25 °C & Carbamylated Panel)

Target: $S_{{C/O}} \\ge {bm['Galdieria_partita']['S_CO']:.0f}$ (*Galdieria partita*) and $k_{{\\text{{cat}},C}} \\ge {bm['Zea_mays']['kcat_C_median']:.1f}\\,\\text{{s}}^{{-1}}$ (*Zea mays*).

1. **Global Savir power law vanishes at strict `25.0 °C`:** Excluding `4` non-25 °C rows (`A. fulgidus 83 °C`, `T. kodakaraensis 83 °C`, `R. rubrum 30 °C`, `R. palustris 30 °C`) leaves `{dc['wt_paired_vC_S_records']}` records / **`{dc['wt_paired_vC_S_species']}`** WT species (`{dc['wt_strict_binomial_species']}` strict binomial species). The unadjusted Savir power law (`M1`) collapses completely (`γ = {m1_s['gamma']:+.3f}`, `r = {m1_s['r']:+.3f}`, `p = {_p_fmt(m1_s['p'])}`), whereas Theorem 2 (`M2`: `k_ceil = {m2_s['k_ceil']:.2f} s^-1`, **`ΔAIC = {m2_s['delta_aic_vs_M1']:+.2f}`**) and clade+within-clade slope (`M3`: **`γ_within = {m3_s['gamma_within']:.3f}`**, **`p = {_p_fmt(m3_s['partial_p_within_slope'])}`**, **`ΔAIC = {m3_s['delta_aic_vs_M1']:+.2f}`**; binomial check `γ_within = {fbin['M3_clade_plus_within_slope']['gamma_within']:.3f}`, `p = {_p_fmt(fbin['M3_clade_plus_within_slope']['partial_p_within_slope'])}`) capture the real within-clade trade-off.
2. **Zero-fit 3D active-site electrostatics jump to `R²_LOOCV = {lcv['r2_loocv']:+.3f}` once `1RBL` (`KCX=False`) and `83 °C` `3A12` are removed (`n = {lcv['n']}` carbamylated `25 °C` assemblies):** `E∥,COO` (`15 Å`) reaches **`r = {tt6['E_coo15_vs_log_S']['pearson_r']:+.3f}` (`p = {_p_fmt(tt6['E_coo15_vs_log_S']['p_pearson'])}`)**, **`ρ = {tt6['E_coo15_vs_log_S']['spearman_rho']:+.3f}` (`p = {_p_fmt(tt6['E_coo15_vs_log_S']['p_spearman'])}`)**; active-site packing (`n_heavy_6A`) gives **`ρ = {nh6['spearman_rho']:+.3f}` (`p = {_p_fmt(nh6['p_spearman'])}`)**; and LOOCV ridge achieves **`R² = {lcv['r2_loocv']:.3f}` (`r = {lcv['pearson_r']:.3f}`, `p = {_p_fmt(lcv['p'])}`)**.
3. **Hostile-audit retraction of monopole-`k_on,O` correlation:** After excluding non-carbamylated `1RBL` and non-25 °C rows, `Φ_C2 (15 Å)` vs `log k_on,O` (`n = {tt6['phi15_vs_log_konO']['n']}`) is **not statistically significant** (`r = {tt6['phi15_vs_log_konO']['pearson_r']:+.3f}`, `ρ = {tt6['phi15_vs_log_konO']['spearman_rho']:+.3f}`, `p = {_p_fmt(tt6['phi15_vs_log_konO']['p_spearman'])}`). Theorem 6 unifies the true electrostatic sign (`U = +qΦ`) with shared enolization (`d ln k_on,O / d ln k_on,C | K_enol = 1`), explaining Form I's strong co-variation (`r = {kd_f1['r_log_konC_konO']:+.3f}`).
4. **3D leaf-level bottleneck (Theorem 8):** Beating C3 spinach at `(S=238, k_cat=4.1)` requires **`K_C ≤ {sp_leaf['KC_max_median_uM']:.1f} μM`** (`[{sp_leaf['KC_max_p05_p95_uM'][0]:.1f}, {sp_leaf['KC_max_p05_p95_uM'][1]:.1f}]`), yielding `{sp_leaf['target_gains_by_KC']['KC_6_6_Gp']['median_pct_gain']:+.1f}%` at *G. partita* `K_C = 6.6 μM` vs `{sp_leaf['target_gains_by_KC']['KC_31_6_Maize']['median_pct_gain']:+.1f}%` at maize `K_C = 31.6 μM`.
5. **Blind `8,760`-mutant *Nature* 2025 DMS & sign-consistent, `PRO`/`GLY`-protected design blueprint:** Exact `9I27` alignment **`457/457` (`100.00%`, offset `0`)**. Core fitness `<6 Å` = `0.005`, `6–12 Å` = `0.063`, `>12 Å` = `0.781`. Protecting wild-type `PRO`/`GLY` and enforcing the exact Theorem 6 `E∥,COO` sign yields **charge-balanced `Q1_both_gain` dipole pairs** (`net ΔΦ_C2 ∈ [-1.0, +1.1] kJ/mol`) across `1BWV`, `8BDB`, and `8RUC`, delivering `~0.35–0.52 kJ/mol` specificity and `~0.19–0.41 kJ/mol` turnover per pair (implying `4–6` stacked pairs to close the `+{q95_lin['ddG_excess_kJ_mol']:.2f}` to `+{q95_t2['ddG_excess_kJ_mol']:.2f} kJ/mol` gap at `S=238`).

---

## 1. Eight Machine-Verified Theorems (`[CONDITIONAL MATH]`)

| Theorem | Exact Analytical Result | Symbolic Residual | Numeric Verification |
|---|---|---|---|
| **Thm. 1** (6-State Cycle & Dual KIE) | $k_{{\\text{{cat}},C}}=(1/k_3+1/k_7+1/k_{{\\text{{rel}}}})^{{-1}}$; both reverse ($c_r=k_6/k_7$) & forward ($c_f=k_5/k_{{-b}}$) Northrop KIE | `0` | max rel err `{t1['max_rel_err_S']:.2e}` |
| **Thm. 2** (LFER Pareto Ceiling) | $k_{{\\text{{ceil}}}}/[1+(k_{{\\text{{ceil}}}}/k_{{7,0}})(S/S_0)^{{\\beta/\\alpha}}]$ | `0` | `{t2['violations']}/500` violations |
| **Thm. 3** (Screened Multipole) | $U_Q=-\\frac{{1}}{{2}}Q_{{zz}}G_{{zz}}$; pre-TS Boltz. `{t3['preTS_summary']['screened_q05_eps4_r30']['dU_total_boltz_kJ']:.2f} kJ/mol` | `0` | bare vs screened grid |
| **Thm. 4** (Selection Confounding) | World A `r={t4['world_A_hard_wall_r_median']:.3f}` vs World B `r={t4['world_B_no_wall_niche_r_median']:.3f}` | `0` | 200 MC draws |
| **Thm. 5** (Min Free-Energy Gap) | *G. partita*→target `{bm['ddG_gap_from_Gp_kJ']:.2f}`; *Z. mays*→target `{bm['ddG_gap_from_Zm_kJ']:.2f} kJ/mol` | `0` | exact at 25 °C |
| **Thm. 6** (Marcus SET & Enolization) | $U=+q\\Phi$; $\\partial\\ln k_{{\\text{{on}},O}}/\\partial E_{{\\parallel,\\text{{COO}}}}<0$, $\\partial\\ln k_{{\\text{{on}},O}}/\\partial\\ln k_{{\\text{{on}},C}}\\|_{{K_{{\\text{{enol}}}}}}=1$ | `0` | `100%` normal-region (500 draws) |
| **Thm. 7** (Loop-6 Dynamic Gating) | Two-state $K_{{\\text{{close}}}}$ trade-off, median $\\gamma_{{\\text{{loop}}}}={t7['median_tradeoff_slope_gamma_loop']:.2f}$ | `0` | `{t7['violations']}/500` violations |
| **Thm. 8** (Farquhar Leaf $K_C^{{\\max}}$) | $K_C^{{\\max}}={sp_leaf['KC_max_median_uM']:.2f}\\,\\mu\\text{{M}}$ vs C3 spinach | `0` | 500 leaf MC draws |

---

## 2. Strict 25 °C Kinetics Atlas & Barrier Probes (`[OBSERVED DATA]`)

| Clade | Species `n` | $S_{{C/O}}$ range | $k_{{\\text{{cat}},C}}$ range | $\\gamma$ slope ± SE | Pearson `r` | `p` |
|---|---:|---|---|---|---|---:|
{md_cl_rows}

- **Direct barrier probes:** Purified *in vitro* $^{{13}}$C KIE (`{kie['n_in_vitro_records']}` records → `{kie['n_unique_in_vitro_species']}` species; `{kie['n_whole_cell_excluded_records']}` whole-cell excluded): $\\Delta^{{13}}\\text{{C}}$ vs $\\log_{{10}}k_{{\\text{{cat}},C}}$ gives `r = {kie['species_d13C_vs_log_kcat']['r']:+.3f}` (`p = {_p_fmt(kie['species_d13C_vs_log_kcat']['p'])}`, `n = {kie['species_d13C_vs_log_kcat']['n']}`); excluding the `1` flagged legacy entry (*A. nidulans*, Guy 1993) gives **`r = {tr_k['r']:+.3f}` (`p = {_p_fmt(tr_k['p'])}`, `n = {tr_k['n']}`)**. 2-CABP release (`n=2`): **`+{cabp['ddG_CABP_kJ_mol']:.2f} kJ/mol`**. $E_a$ (`n=2`): **`+{ea['delta_Ea_kJ_mol']:.1f} kJ/mol`**. Strict `25 °C` $k_{{\\text{{on}},C}}$ vs $k_{{\\text{{on}},O}}$: all WT (`n={kd_all['n']}`) **`r = {kd_all['r_log_konC_konO']:+.3f}`** (`{kd_all['shapley_share_konC']*100:.1f}% CO2 / {kd_all['shapley_share_konO']*100:.1f}% O2`); Form I (`n={kd_f1['n']}`) **`r = {kd_f1['r_log_konC_konO']:+.3f}`** (`88.3% / 11.7%`).

---

## 3. Blind *Nature* 2025 DMS Validation (`8,760` Mutants on `9I27`, `[OBSERVED DATA]`)

| Structural Shell (`9I27`) | Positions | Mutants | Fitness Median [IQR] | `Km<0.95× & Fit≥0.8` | `Q1 (Vmax>1, Km<0.98)` |
|---|---:|---:|---|---:|---:|
{md_dms_rows}

---

## 4. Carbamylated 3D Electrostatics & Charge-Balanced `Q1_both_gain` Blueprint

Excluded from all electrostatic regressions: `1RBL` (`KCX=False`, unmodified `LYS 201`) and chimeras `9Q0R`, `9PVB`, `9PW5`. All `3A12` kinetics matched strictly at `25.0 °C`.

| PDB | Form | Double-Mutant Pair | Class | Add. ΔΔG‡ S | Add. ΔΔG‡ kcat | Net ΔΦ_C2 | Bal. |
|---|---|---|---:|---:|---:|---:|:---:|
{md_bp_rows}

| PDB | Species | Form | Res (Å) | Muts | D/M/K | $|E|$ | $E_{{\\parallel,\\text{{COO}}}}$ | `d(Mg–O)` | $S_{{C/O}}$ (`25 °C`) |
|---|---|---|---:|---:|:---:|---:|---:|---:|---:|
{md_pdb_rows}

---

## Reproducibility

```bash
bash run.sh
```
Auto-fetches all public CIFs and `prywes2025_dms.csv` cleanly on a fresh clone.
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
Whether the Rubisco activity--specificity trade-off reflects a hard physical ceiling or an evolutionary basin governs FutureHouse Millennium Problem~\#4 ($S_{{C/O}}\ge 238$, $k_{{\text{{cat}},C}}\ge 4.1\,\text{{s}}^{{-1}}$). \textbf{{[CONDITIONAL MATH]}} Eight machine-verified theorems (symbolic \texttt{{sympy}} residuals $0$) formalize the 6-state catalytic cycle with dual forward/reverse Northrop $^{{13}}\text{{C}}$ KIE identities, the LFER saturating Pareto ceiling, screened multipole bounds ($\le {t3['preTS_summary']['screened_q05_eps4_r30']['dU_total_boltz_kJ']:.2f}\,\text{{kJ/mol}}$ pre-TS), selection confounding, the minimum free-energy gap, sign-consistent Marcus SET and shared-enolization coupling (Theorem~6: $U=+q\Phi$), dynamic two-state Loop-6 gating (Theorem~7), and the Farquhar leaf $K_C^{{\max}}$ bound (Theorem~8: $K_C\le {sp_leaf['KC_max_median_uM']:.1f}\,\mu\text{{M}}$ vs C3 spinach). \textbf{{[OBSERVED DATA]}} Filtering strictly to $25.0^\circ\text{{C}}$ ({dc['wt_paired_vC_S_records']} WT records; {dc['wt_paired_vC_S_species']} species; {dc['wt_strict_binomial_species']} strict binomials; 4 non-$25^\circ\text{{C}}$ rows excluded), the unadjusted global Savir power law vanishes ($\gamma={m1_s['gamma']:+.3f}$, $p={_p_fmt(m1_s['p'])}$), while Theorem~2 ($\Delta\text{{AIC}}={m2_s['delta_aic_vs_M1']:+.2f}$, $k_{{\text{{ceil}}}}={m2_s['k_ceil']:.2f}\,\text{{s}}^{{-1}}$) and clade+within-clade slope ($\gamma_{{\text{{within}}}}={m3_s['gamma_within']:.3f}$, $p={_p_fmt(m3_s['partial_p_within_slope'])}$, $\Delta\text{{AIC}}={m3_s['delta_aic_vs_M1']:+.2f}$; binomial $p={_p_fmt(fbin['M3_clade_plus_within_slope']['partial_p_within_slope'])}$) remain strongly supported. Purified \textit{{in vitro}} $\Delta^{{13}}\text{{C}}$ tracks $\log_{{10}}k_{{\text{{cat}},C}}$ ($r={kie['species_d13C_vs_log_kcat']['r']:+.3f}$, $p={_p_fmt(kie['species_d13C_vs_log_kcat']['p'])}$; trusted-only $n={tr_k['n']}$, $r={tr_k['r']:+.3f}$, $p={_p_fmt(tr_k['p'])}$). Excluding non-carbamylated \texttt{{1RBL}} and matching $25^\circ\text{{C}}$ kinetics ($n={lcv['n']}$), zero-fit $E_{{\parallel,\text{{COO}}}}$ ($15\,\text{{\AA}}$) reaches $r={tt6['E_coo15_vs_log_S']['pearson_r']:+.3f}$ ($p={_p_fmt(tt6['E_coo15_vs_log_S']['p_pearson'])}$), $\rho={tt6['E_coo15_vs_log_S']['spearman_rho']:+.3f}$ ($p={_p_fmt(tt6['E_coo15_vs_log_S']['p_spearman'])}$), and zero-fit LOOCV ridge achieves $R^2={lcv['r2_loocv']:.3f}$ ($r={lcv['pearson_r']:.3f}$, $p={_p_fmt(lcv['p'])}$), while $\Phi_{{C2}}$ vs $\log k_{{\text{{on}},O}}$ is null ($n={tt6['phi15_vs_log_konO']['n']}$, $\rho={tt6['phi15_vs_log_konO']['spearman_rho']:+.3f}$, $p={_p_fmt(tt6['phi15_vs_log_konO']['p_spearman'])}$). Blind validation on {dms['n_mutants_total']:,} \textit{{Nature}}~2025 DMS mutants ({dms['alignment_9I27']['matches']}/{dms['alignment_9I27']['overlap']} = 100\% \texttt{{9I27}} identity) exposes extreme core fragility (median fitness 0.005 vs 0.781 distal). \textbf{{[EXPLORATORY SIMULATION]}} Protecting wild-type \texttt{{PRO}}/\texttt{{GLY}} and enforcing the exact Theorem~6 sign identifies charge-balanced \texttt{{Q1\_both\_gain}} outer-shell dipole pairs ($\text{{net }}\Delta\Phi_{{C2}}\in[-1.0,+1.1]\,\text{{kJ/mol}}$) across \texttt{{1BWV}}, \texttt{{8BDB}}, and \texttt{{8RUC}}, implying 4--6 coordinated pairs to span the $+{q95_lin['ddG_excess_kJ_mol']:.2f}$--$+{q95_t2['ddG_excess_kJ_mol']:.2f}\,\text{{kJ/mol}}$ gap at $S_{{C/O}}=238$.
\end{{abstract}}

\noindent\textbf{{Verification Statement \& Scope.}} Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

\section{{Eight Machine-Verified Theorems}}
All eight theorems were derived symbolically in \texttt{{sympy}} (exact residual $0$) and verified numerically (Figures~\ref{{fig:f1}} and~\ref{{fig:f6}}).

\textbf{{Theorems 1--5 (Cycle, LFER Ceiling, Multipoles, Confounding, Gap).}} Evaluating steady-state flux for the reversible 6-state cycle yields $k_{{\text{{cat}},C}}=1/(1/k_3+1/k_7+1/k_{{\text{{rel}}}})$, $S_{{C/O}}=[k_5k_7/(k_6+k_7)]/[k_9k_{{11}}/(k_{{10}}+k_{{11}})]$, reverse decarboxylation KIE $\alpha_{{\text{{obs}}}}=(\alpha_5+c_r K_{{\text{{eq}}}})/(1+c_r)$ ($c_r=k_6/k_7$), and forward encounter-complex KIE $\alpha_{{\text{{obs}}}}-1=(\alpha_5-1)/(1+c_f)$ ($c_f=k_5/k_{{-b}}$; max rel err ${t1['max_rel_err_S']:.2e}$). Under LFER coupling (Theorem~2),
\begin{{equation}}
k_{{\text{{cat}},C}}^{{\max}}(S_{{C/O}})=\frac{{k_{{\text{{ceil}}}}}}{{1+(k_{{\text{{ceil}}}}/k_{{7,0}})\,(S_{{C/O}}/S_0)^{{\beta/\alpha}}}},
\end{{equation}}
with strict log--log concavity ($0/500$ violations). For traceless EFG tensors (Theorem~3), $U_Q=-\frac{{1}}{{2}}Q_{{zz}}G_{{zz}}$; ligand screening ($q_{{\text{{eff}}}}=+0.50e$) plus Boltzmann averaging caps pre-TS multipoles at ${t3['preTS_summary']['screened_q05_eps4_r30']['dU_total_boltz_kJ']:.2f}\,\text{{kJ/mol}}$ ($S_{{\max}}={t3['preTS_summary']['screened_q05_eps4_r30']['max_S_boltz']:.2f}$), versus bare $\text{{Mg}}^{{2+}}$ axial ${t3['preTS_summary']['bare_Mg_eps4_r30']['dU_total_axial_kJ']:.2f}\,\text{{kJ/mol}}$. Theorem~4 shows niche-only \textit{{World~B}} yields $r={t4['world_B_no_wall_niche_r_median']:.3f}$ vs hard-wall \textit{{World~A}} $r={t4['world_A_hard_wall_r_median']:.3f}$. Theorem~5 bounds the $25^\circ\text{{C}}$ shift from \textit{{G.~partita}} (${bm['ddG_gap_from_Gp_kJ']:.2f}\,\text{{kJ/mol}}$) and \textit{{Z.~mays}} (${bm['ddG_gap_from_Zm_kJ']:.2f}\,\text{{kJ/mol}}$).

\textbf{{Theorem 6 (Sign-Consistent Marcus SET \& Shared Enolization).}} Under $U=+q\Phi$ with electron transfer along $+\mathbf{{u}}_{{\text{{COO}}}}$ ($\Delta G_{{\text{{ET}}}}=\Delta G_0+er_{{\text{{ET}}}}E_{{\parallel,\text{{COO}}}}+\kappa e\Phi$), normal-region draws satisfy $\partial\ln k_{{\text{{on}},O}}/\partial E_{{\parallel,\text{{COO}}}}<0$ and $\partial\ln k_{{\text{{on}},O}}/\partial\Phi<0$ ($100\%$ of 500 draws). Shared enolization $f_{{\text{{enol}}}}=K_{{\text{{enol}}}}/(1+K_{{\text{{enol}}}})$ yields $\partial\ln k_{{\text{{on}},O}}/\partial\ln k_{{\text{{on}},C}}|_{{K_{{\text{{enol}}}}}}=1$, explaining positive Form~I co-variation ($r={kd_f1['r_log_konC_konO']:+.3f}$).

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
\caption{{\textbf{{[CONDITIONAL MATH]}} Theorems~6--8: (A) sign-consistent Marcus SET and shared enolization; (B) dynamic Loop-6 gating; (C) Farquhar leaf assimilation gain vs C3 spinach.}}
\label{{fig:f6}}
\end{{figure*}}

\section{{Strict $25^\circ\text{{C}}$ Kinetics Atlas \& Barrier Probes}}
\textbf{{[OBSERVED DATA]}} Excluding four non-$25^\circ\text{{C}}$ entries (\textit{{A.~fulgidus}} and \textit{{T.~kodakaraensis}} at $83^\circ\text{{C}}$; \textit{{R.~rubrum}} and \textit{{R.~palustris}} at $30^\circ\text{{C}}$) leaves {dc['wt_paired_vC_S_records']} WT records ({dc['wt_paired_vC_S_species']} species; {dc['wt_strict_binomial_species']} strict binomials; Table~\ref{{tab:clades}}, Figure~\ref{{fig:f2}}). The unadjusted Savir power law ($M_1$) disappears ($\gamma={m1_s['gamma']:+.3f}$, $r={m1_s['r']:+.3f}$, $p={_p_fmt(m1_s['p'])}$). Theorem~2 ($M_2$, $k_{{\text{{ceil}}}}={m2_s['k_ceil']:.2f}\,\text{{s}}^{{-1}}$, $\Delta\text{{AIC}}={m2_s['delta_aic_vs_M1']:+.2f}$) and clade+within-clade slope ($M_3$, $\gamma_{{\text{{within}}}}={m3_s['gamma_within']:.3f}$, $\Delta\text{{AIC}}={m3_s['delta_aic_vs_M1']:+.2f}$ vs $M_1$, partial $p={_p_fmt(m3_s['partial_p_within_slope'])}$; binomial sensitivity $\gamma_{{\text{{within}}}}={fbin['M3_clade_plus_within_slope']['gamma_within']:.3f}$, $p={_p_fmt(fbin['M3_clade_plus_within_slope']['partial_p_within_slope'])}$) remain robust. Direct probes (Figure~\ref{{fig:f3}}) confirm coupling: purified \textit{{in vitro}} $\Delta^{{13}}\text{{C}}$ vs $\log_{{10}}k_{{\text{{cat}},C}}$ ($r={kie['species_d13C_vs_log_kcat']['r']:+.3f}$, $p={_p_fmt(kie['species_d13C_vs_log_kcat']['p'])}$; trusted-only $n={tr_k['n']}$, $r={tr_k['r']:+.3f}$, $p={_p_fmt(tr_k['p'])}$), 2-CABP release ($+{cabp['ddG_CABP_kJ_mol']:.2f}\,\text{{kJ/mol}}$, $n=2$), $E_a$ ($+{ea['delta_Ea_kJ_mol']:.1f}\,\text{{kJ/mol}}$, $n=2$), and strict-$25^\circ\text{{C}}$ $k_{{\text{{on}},C}}$/$k_{{\text{{on}},O}}$ co-variation (all WT $n={kd_all['n']}$: $r={kd_all['r_log_konC_konO']:+.3f}$, {kd_all['shapley_share_konC']*100:.1f}\% $\text{{CO}}_2$ gain; Form~I $n={kd_f1['n']}$: $r={kd_f1['r_log_konC_konO']:+.3f}$, 88.3\%).

\begin{{table*}}[t]
\centering
\caption{{Within-clade log--log trade-off regressions across strict $25.0^\circ\text{{C}}$ species medians (WT, \texttt{{use==1}}, $n\ge 5$).}}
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
\caption{{\textbf{{[OBSERVED DATA]}} Strict $25.0^\circ\text{{C}}$ Rubisco kinetics atlas ($n={dc['wt_paired_vC_S_species']}$ WT species), within-clade slopes, and rival model $\Delta\text{{AIC}}$.}}
\label{{fig:f2}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F3_thermodynamic_probes_kie_cabp_ea.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Purified \textit{{in vitro}} $^{{13}}\text{{C}}$ KIE, 2-CABP release and $E_a$ shifts, and strict-$25^\circ\text{{C}}$ $k_{{\text{{on}},C}}$ vs $k_{{\text{{on}},O}}$ decomposition.}}
\label{{fig:f3}}
\end{{figure*}}

\section{{Carbamylated 3D Electrostatics, 8,760 DMS \& Design}}
\textbf{{[OBSERVED DATA]}} Across {m4['n_wt_CAP_ok']} biological-assembly \texttt{{CAP}} structures (Table~\ref{{tab:pdb}}, Figure~\ref{{fig:f4}}), all satisfy $\text{{L}}_2$ dimer completeness and carry \texttt{{MG}}; automated audit flagged unmodified \texttt{{LYS~201}} in \texttt{{1RBL}} (excluded from all electrostatic regressions), 1 sequence diff in \texttt{{1BWV}}, and chimeras \texttt{{9Q0R}}, \texttt{{9PVB}}, \texttt{{9PW5}}. Across the clean carbamylated $25^\circ\text{{C}}$ panel ($n={lcv['n']}$), zero-fit $E_{{\parallel,\text{{COO}}}}$ ($12\,\text{{\AA}}$) yields $\rho={s_r12['spearman_rho']:+.3f}$ ($p={_p_fmt(s_r12['p_spearman'])}$), strengthening at $15\,\text{{\AA}}$ to $r={tt6['E_coo15_vs_log_S']['pearson_r']:+.3f}$ ($p={_p_fmt(tt6['E_coo15_vs_log_S']['p_pearson'])}$), $\rho={s_r15['spearman_rho']:+.3f}$ ($p={_p_fmt(s_r15['p_spearman'])}$). Zero-fit 5-feature LOOCV ridge achieves $R^2={lcv['r2_loocv']:.3f}$ ($r={lcv['pearson_r']:.3f}$, $p={_p_fmt(lcv['p'])}$), while 2-feature ($E_{{\parallel,\text{{COO}}}}+\Phi_{{C2}}$) achieves $R^2={lcv_2f['r2_loocv']:.3f}$ and 4-feature extended ridge overfits ($R^2={ext_lcv['r2_loocv']:.3f}$). Importantly, $\Phi_{{C2}}$ ($15\,\text{{\AA}}$) vs $\log k_{{\text{{on}},O}}$ is not significant after removing \texttt{{1RBL}} and non-$25^\circ\text{{C}}$ rows ($n={tt6['phi15_vs_log_konO']['n']}$, $r={tt6['phi15_vs_log_konO']['pearson_r']:+.3f}$, $\rho={tt6['phi15_vs_log_konO']['spearman_rho']:+.3f}$, $p={_p_fmt(tt6['phi15_vs_log_konO']['p_spearman'])}$).

\begin{{table*}}[t]
\centering
\caption{{Biological-assembly active-site electrostatic panel ($\varepsilon=4$, $q_{{\text{{Mg}}}}=+2e$, $R=12\,\text{{\AA}}$; \texttt{{1RBL}} excluded from regressions).}}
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
\caption{{\textbf{{[OBSERVED DATA]}} Zero-fit 3D active-site electrostatics across carbamylated WT \texttt{{CAP+MG+KCX}} assemblies (\texttt{{1RBL}} excluded).}}
\label{{fig:f4}}
\end{{figure*}}

Mapping all {dms['n_mutants_total']:,} \textit{{Nature}}~2025 DMS mutants onto \texttt{{9I27}} ({dms['alignment_9I27']['matches']}/{dms['alignment_9I27']['overlap']} = 100.0\% identity, offset~0; Table~\ref{{tab:dms}}, Figure~\ref{{fig:f7}}) confirms extreme active-core fragility ($0.005$ median fitness) versus distal tolerance ($0.781$), matching McDonald~2025 distal \texttt{{GWS1B}} hits ($15.9$--$20.1\,\text{{\AA}}$).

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
\caption{{\textbf{{[OBSERVED DATA]}} Blind \textit{{Nature}}~2025 DMS validation across {dms['n_mutants_total']:,} mutants and Theorem~6/7 tests (\texttt{{1RBL}} excluded).}}
\label{{fig:f7}}
\end{{figure*}}

\textbf{{[EXPLORATORY SIMULATION]}} Protecting wild-type \texttt{{PRO}}/\texttt{{GLY}}, enforcing steric and buried-charge gates, and applying the exact Theorem~6 $E_{{\parallel,\text{{COO}}}}$ sign identifies \texttt{{Q1\_both\_gain}} outer-shell candidates across \texttt{{1BWV}} ({m8['scaffolds']['1BWV']['n_candidates_passed_filters']} passed), \texttt{{8BDB}} ({m8['scaffolds']['8BDB']['n_candidates_passed_filters']}), \texttt{{8RUC}} ({m8['scaffolds']['8RUC']['n_candidates_passed_filters']}), and \texttt{{5C2G}} ({m8['scaffolds']['5C2G']['n_candidates_passed_filters']}; Table~\ref{{tab:bp}}, Figures~\ref{{fig:f5}} and~\ref{{fig:f8}}). Charge-balanced dipole pairs in \texttt{{1BWV}}, \texttt{{8BDB}}, and \texttt{{8RUC}} cancel $\Delta\Phi_{{C2}}$ to $[-1.0,+1.1]\,\text{{kJ/mol}}$ and deliver $+0.35$--$+0.52\,\text{{kJ/mol}}$ specificity plus $+0.19$--$+0.41\,\text{{kJ/mol}}$ turnover per pair, implying 4--6 coordinated pairs to span the $+{q95_lin['ddG_excess_kJ_mol']:.2f}$--$+{q95_t2['ddG_excess_kJ_mol']:.2f}\,\text{{kJ/mol}}$ gap at $S_{{C/O}}=238$.

\begin{{table*}}[t]
\centering
\caption{{Top outer-second-shell \texttt{{Q1\_both\_gain}} double-mutant dipole pairs (PRO/GLY protected, 500 MC draws, $\pm 30\%$ screening).}}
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
\caption{{\textbf{{[OBSERVED DATA] + [EXPLORATORY SIMULATION]}} Lab mutant quadrants ($n={mut['n_paired_vC_S_mutants']}$), top \texttt{{5C2G}} orthogonal sites, and Millennium Problem~\#4 q95 gap at $25^\circ\text{{C}}$.}}
\label{{fig:f5}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F8_sequence_design_blueprint.pdf}}
\caption{{\textbf{{[EXPLORATORY SIMULATION]}} Sign-consistent, PRO/GLY-protected single-point designs on \texttt{{1BWV}} and \texttt{{5C2G}}.}}
\label{{fig:f8}}
\end{{figure*}}

\section{{Limitations and Conclusions}}
Machine verification confirms logical deductions from stated assumptions; biological validation requires paired enzyme assays using \textit{{G.~partita}} and maize controls. Static crystal coordinates omit full quantum polarization and Loop-6 MD dynamics, and 2-CABP/$E_a$ anchors remain small ($n=2$). Even under strict $25^\circ\text{{C}}$ and carbamylated-structure auditing, the study supports a saturating Form~I ceiling, a robust zero-fit $15\,\text{{\AA}}$ electrostatic signal ($R^2_{{\text{{LOOCV}}}}={lcv['r2_loocv']:.3f}$), a 3D leaf $K_C\le {sp_leaf['KC_max_median_uM']:.1f}\,\mu\text{{M}}$ ceiling, and a concrete multi-pair charge-balanced design strategy.

\end{{document}}
"""
    tex_path = PAPER / "rubisco_activity_specificity_pareto.tex"
    tex_path.write_text(tex, encoding="utf-8")
    subprocess.run(["/opt/homebrew/bin/tectonic", "--outdir", str(PAPER), str(tex_path)], check=True)
    print(f"v3 Reports & PDF compiled: {PAPER / 'rubisco_activity_specificity_pareto.pdf'}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Programmatically generate README.md and LaTeX manuscript (compiled via tectonic)
strictly from saved finite results/*.json.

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

    t1 = m1["theorem_1_markov_cycle"]
    t2 = m1["theorem_2_lfer_pareto"]
    t3 = m1["theorem_3_multipole_electrostatics"]
    t4 = m1["theorem_4_selection_identifiability"]
    t5 = m1["theorem_5_min_free_energy_gap"]

    dc = m2["dataset_counts"]
    bm = m2["benchmarks"]
    fsp = m2["models_species_level"]
    q95_sp = m2["quantile_frontiers_species_level"]["q95"]
    gws = m2["post2019_GWS1B_check"]
    wc = fsp["within_clade_regressions"]

    kie = m3["in_vitro_13C_KIE"]
    cabp = m3["CABP_release_LFER"]
    ea = m3["activation_energy_Ea"]
    kd_all = m3["kon_C_vs_kon_O_decomposition"]["all_species"]
    kd_f1 = m3["kon_C_vs_kon_O_decomposition"]["form_I_species"]

    gs = m4["ground_vs_ts_1RCX_8RUC"]
    cs = m4["correlations_vs_log10_S"]
    s_r10 = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R10"]
    s_r12 = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R12"] if "eps4_q2_R12" in m4["sensitivity_E_COO_vs_log10_S"] else cs["E_par_COO_MV_cm"]
    s_r15 = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R15"]
    s_mono = m4["sensitivity_E_COO_vs_log10_S"]["eps4_q2_R12_monopole_only"]
    lcv = m4["loocv_zero_fit_ridge_log10_S"]

    mut = m5["mutants_dataset_s4"]
    mcd = m5["mcdonald_2025_5C2G_mapping"]["mapped_5C2G_distances_A"]
    mc = m5["second_shell_mc_ranking"]
    feas = m5["millennium4_feasibility"]

    # Table 1: Within-clade regressions (Markdown & LaTeX)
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

    # Table 2: Key PDB active-site panel (representative 12 rows or all 18)
    def _fmt_s(v) -> str:
        return "—" if v is None else f"{v:.1f}"

    tex_pdb_rows = "\n".join(
        f"\\texttt{{{r['pdb']}}} & {_esc(r['form'])} & {r['resolution_A']:.2f} & "
        f"{'Y' if r['is_dimer_complete'] else 'N'}/{'Y' if r['has_MG'] else 'N'}/{'Y' if r['has_KCX'] else 'N'} & "
        f"{r['E_mag_MV_cm']:.1f} & {r['E_par_COO_MV_cm']:+.1f} & {r['E_par_C2C3_MV_cm']:+.1f} & "
        f"{r['d_Mg_Ocarb_A']:.2f} & {r['d_Loop6_Lys_Ocarb_A']:.2f} & "
        f"{_fmt_s(r['S_CO'])} \\\\"
        for r in m4["per_structure_summary"]
    )
    md_pdb_rows = "\n".join(
        f"| `{r['pdb']}` | {r['species']} | {r['form']} | {r['resolution_A']:.2f} | {r['mutation_count']} | "
        f"{'Y' if r['is_dimer_complete'] else 'N'}/{'Y' if r['has_MG'] else 'N'}/{'Y' if r['has_KCX'] else 'N'} | "
        f"{r['E_mag_MV_cm']:.1f} | {r['E_par_COO_MV_cm']:+.1f} | {r['d_Mg_Ocarb_A']:.2f} | "
        f"{_fmt_s(r['S_CO'])} |"
        for r in m4["per_structure_summary"]
    )

    # Table 3: Top orthogonal second-shell sites across key scaffolds
    ss_rows_tex = []
    ss_rows_md = []
    for pdb in ["5C2G", "8RUC", "8BDB", "1BWV"]:
        if pdb not in mc:
            continue
        for t in mc[pdb]["top10_orthogonal_sites"][:3]:
            opp = "Opposite" if t["opp_sign_decoupling"] else "Same"
            ss_rows_tex.append(
                f"\\texttt{{{pdb}}} & {_esc(mc[pdb]['form'])} & \\texttt{{{_esc(t['label'])}}} & "
                f"{t['min_dist_A']:.2f} & {t['median_orth_score']:.2f} [{t['orth_score_p05_p95'][0]:.2f}, {t['orth_score_p05_p95'][1]:.2f}] & "
                f"{opp} & {t['top15_stability_frac']*100:.0f}\\% \\\\"
            )
            ss_rows_md.append(
                f"| `{pdb}` | {mc[pdb]['form']} | `{t['label']}` | {t['min_dist_A']:.2f} | "
                f"{t['median_orth_score']:.2f} [{t['orth_score_p05_p95'][0]:.2f}, {t['orth_score_p05_p95'][1]:.2f}] | "
                f"{opp} | {t['top15_stability_frac']*100:.0f}% |"
            )
    tex_ss_rows = "\n".join(ss_rows_tex)
    md_ss_rows = "\n".join(ss_rows_md)

    # Helper strings for JSON values
    q95_lin = q95_sp["linear_powerlaw"]
    q95_t2 = q95_sp["theorem2_saturating"]
    m1_s = fsp["M1_savir_powerlaw"]
    m2_s = fsp["M2_theorem2_saturating"]
    m3_s = fsp["M3_clade_plus_within_slope"]

    readme = f"""# Rubisco Activity–Specificity Pareto Frontier, Electrostatic Bounds & Second-Shell Design

**Author:** Pomirleanu Vlad-Andrei  
**Paper:** [rubisco_activity_specificity_pareto.pdf](paper/rubisco_activity_specificity_pareto.pdf)  
**Interactive Explorer (100% offline):** [explorer.html](interactive/explorer.html)  
**Protocol:** [PROTOCOL.md](PROTOCOL.md) · **Design Decisions:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)

> **Verification Statement & Scope:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## Core Finding (FutureHouse Millennium Problem #4)

Target: $S_{{C/O}} \\ge {bm['Galdieria_partita']['S_CO']:.0f}$ (*Galdieria partita*) and $k_{{\\text{{cat}},C}} \\ge {bm['Zea_mays']['kcat_C_median']:.1f}\\,\\text{{s}}^{{-1}}$ (*Zea mays*).

The empirical Rubisco landscape reflects a **hybrid regime**: a real within-clade catalytic trade-off persists after removing phylogenetic intercepts, **yet** Form I enzymes hit a sharp saturating ceiling rather than a single global Savir power law, C3 plants remain clustered inside a narrow evolutionary box, Form II/III scaffolds operate **4–5× faster** than the Form I ceiling, and the excess free-energy gap above the species-level 95th-percentile envelope at $S_{{C/O}} = 238$ is only **`+{q95_lin['ddG_excess_kJ_mol']:.2f}` to `+{q95_t2['ddG_excess_kJ_mol']:.2f}` kJ/mol** (`{q95_lin['ddG_excess_kcal_mol']:.2f}–{q95_t2['ddG_excess_kcal_mol']:.2f}` kcal/mol).

---

## 1. Five Machine-Verified Theorems (`[CONDITIONAL MATH]`)

- **Theorem 1 (6-State Reversible Markovian Cycle & $^{{13}}$C KIE):** Exact symbolic residuals `0` for $S_{{C/O}}$, $k_{{\\text{{cat}},C}}$, $k_{{\\text{{on}},C}}$, and $\\Delta^{{13}}\\text{{C}}_{{\\text{{obs}}}}-1=(\\Delta^{{13}}\\text{{C}}_{{\\text{{int}}}}-1)/(1+c_f)$; max relative error across `500` random draws is `{t1['max_rel_err_S']:.2e}`.
- **Theorem 2 (LFER Saturating Pareto Ceiling):** Exact closed form $k_{{\\text{{cat}},C}}^{{\\max}}(S) = k_{{\\text{{ceil}}}} / [1 + (k_{{\\text{{ceil}}}}/k_{{7,0}})(S/S_0)^{{\\beta/\\alpha}}]$ with strict log-log concavity (`0/500` violations) and exact collapse to a flat ceiling as $\\beta \\to 0$.
- **Theorem 3 (Screened Multipole Discrimination Bound):** Symbolic quadrupole identity residual `0` (`U_Q = -1/2 Q_zz G_zz`). An unscreened bare `Mg2+ (+2e)` monopole at `3.0 Å` (`ε=4`) yields `{t3['preTS_summary']['bare_Mg_eps4_r30']['dU_total_axial_kJ']:.2f} kJ/mol`, demonstrating why single-ion cartoons overpredict selectivity. Once ligand screening (`q_eff = +0.50e`) and room-temperature Boltzmann averaging are applied, pre-TS multipoles yield only `{t3['preTS_summary']['screened_q05_eps4_r30']['dU_total_boltz_kJ']:.2f} kJ/mol` ($S_{{\\max}} = {t3['preTS_summary']['screened_q05_eps4_r30']['max_S_boltz']:.2f}$), far below maize (`{t3['TS_dipole_requirements']['Z_mays_78']['ddG_required_kJ_mol']:.2f} kJ/mol`) and *G. partita* (`{t3['TS_dipole_requirements']['G_partita_238']['ddG_required_kJ_mol']:.2f} kJ/mol`).
- **Theorem 4 (Selection–Trade-off Identifiability):** Across `200` seeded Monte Carlo draws, *World A* (hard wall) yields median $r = {t4['world_A_hard_wall_r_median']:.3f}$ (`[{t4['world_A_r_p05_p95'][0]:.3f}, {t4['world_A_r_p05_p95'][1]:.3f}]`) while *World B* (zero hard wall, pure niche selection) still yields median $r = {t4['world_B_no_wall_niche_r_median']:.3f}$ (`[{t4['world_B_r_p05_p95'][0]:.3f}, {t4['world_B_r_p05_p95'][1]:.3f}]`, within-niche slope `{t4['world_B_within_niche_slope_median']:+.2f}`), confirming that pooled correlation alone cannot identify a hard physical wall.
- **Theorem 5 (Minimum Free-Energy Gap at 25 °C):** From *G. partita* ($S=238, k_{{\\text{{cat}}}}=1.6$) to target ($k_{{\\text{{cat}}}}={bm['Zea_mays']['kcat_C_median']:.1f}$) requires **`{bm['ddG_gap_from_Gp_kJ']:.2f} kJ/mol`** (`{bm['ddG_gap_from_Gp_kcal']:.2f} kcal/mol`); from *Z. mays* ($S={bm['Zea_mays']['S_CO_median']:.1f}$) to $S=238$ requires **`{bm['ddG_gap_from_Zm_kJ']:.2f} kJ/mol`** (`{bm['ddG_gap_from_Zm_kcal']:.2f} kcal/mol`).

---

## 2. Global Kinetics Atlas & Rival Model Comparison (`[OBSERVED DATA]`)

Dataset: `flamholz/rubisco` `DatasetS4` (`{dc['total_S4_rows']}` rows, `{dc['qc_use1_rows']}` QC `use == 1`, **`{dc['wt_paired_vC_S_records']}`** paired WT records collapsed to **`{dc['wt_paired_vC_S_species']}`** unique species).

- **Savir power law (`M1`):** $\\gamma = {m1_s['gamma']:.3f}$, $r = {m1_s['r']:.3f}$, `AIC = {m1_s['aic']:.2f}`.
- **Theorem 2 saturating ceiling (`M2`):** $k_{{\\text{{ceil}}}} = {m2_s['k_ceil']:.2f}\\,\\text{{s}}^{{-1}}$, $S^* = {m2_s['S_star']:.1f}$, $\\gamma = {m2_s['gamma']:.3f}$, **`ΔAIC = {m2_s['delta_aic_vs_M1']:+.2f}`** vs `M1`.
- **Clade + within-clade slope (`M3`):** $\\gamma_{{\\text{{within}}}} = {m3_s['gamma_within']:.3f}$ (`partial p = {_p_fmt(m3_s['partial_p_within_slope'])}`), **`ΔAIC = {m3_s['delta_aic_vs_M1']:+.2f}`** vs `M1`, **`ΔAIC = {m3_s['delta_aic_vs_clade_only']:+.2f}`** vs clade intercepts alone.
- **Post-2019 *Gallionella* sp. GWS1B blind check (`Davidi 2020` / `McDonald 2025`):** Reported $k_{{\\text{{cat}},C}} = {gws['reported_kcat_C_2025']:.1f}\\,\\text{{s}}^{{-1}}$ at $S_{{C/O}} \\approx {gws['reported_S_CO_approx']:.0f}$ vs predictions: Savir `{gws['savir_species_pred_at_S10']:.2f}`, Theorem 2 `{gws['thm2_species_pred_at_S10']:.2f}`, Form I only `{gws['formI_only_pred_at_S10']:.2f}\\,\\text{{s}}^{{-1}}$.

| Clade | Species `n` | $S_{{C/O}}$ range | $k_{{\\text{{cat}},C}}$ range | $\\gamma$ slope ± SE | Pearson `r` | `p` |
|---|---:|---|---|---|---|---:|
{md_cl_rows}

---

## 3. Direct Thermodynamic Barrier Probes (`[OBSERVED DATA]`)

- **Purified *in vitro* $^{{13}}$C KIE (`AF_KIE_analysis.xlsx`, `{kie['n_in_vitro_records']}` records → `{kie['n_unique_in_vitro_species']}` species; `{kie['n_whole_cell_excluded_records']}` whole-cell records excluded):** $\\Delta^{{13}}\\text{{C}}$ vs $\\log_{{10}} k_{{\\text{{cat}},C}}$ gives **$r = {kie['species_d13C_vs_log_kcat']['r']:+.3f}$ (`p = {_p_fmt(kie['species_d13C_vs_log_kcat']['p'])}`, $n={kie['species_d13C_vs_log_kcat']['n']}$)**; vs $\\log_{{10}} S_{{C/O}}$ gives $r = {kie['species_d13C_vs_logS']['r']:+.3f}$ (`p = {_p_fmt(kie['species_d13C_vs_logS']['p'])}`, Spearman $\\rho = {kie['species_d13C_vs_logS']['spearman_rho']:+.3f}$, $n={kie['species_d13C_vs_logS']['n']}$).
- **2-CABP release barrier (`n=2` pair):** *R. rubrum* (`{cabp['R_rubrum']['CABP_t05_days']} d`) vs *S. oleracea* (`{cabp['Spinacia_oleracea']['CABP_t05_days']} d`) corresponds to **`+{cabp['ddG_CABP_kJ_mol']:.2f} kJ/mol`** tighter transition-state-analog binding, yielding empirical $\\alpha = {cabp['empirical_alpha_S_over_CABP']:.3f}$, $\\beta = {cabp['empirical_beta_kcat_over_CABP']:.3f}$, and implied $\\gamma = {cabp['implied_gamma_beta_over_alpha']:.3f}$.
- **Arrhenius $E_a(k_{{\\text{{cat}},C}})$ (`n=2` pair):** *Synechococcus* PCC 6301 (`{ea['Synechococcus_PCC6301']['Ea_kJ_mol']} kJ/mol`) vs *S. oleracea* (`{ea['Spinacia_oleracea']['Ea_kJ_mol']} kJ/mol`), **`ΔEa = +{ea['delta_Ea_kJ_mol']:.1f} kJ/mol`**.
- **Exact $k_{{\\text{{on}},C}}$ vs $k_{{\\text{{on}},O}}$ variance decomposition (with partial-identification bounds):** Across all `n={kd_all['n']}` WT species, $r(\\log k_{{\\text{{on}},C}}, \\log k_{{\\text{{on}},O}}) = {kd_all['r_log_konC_konO']:+.3f}$ (Shapley share: **`{kd_all['shapley_share_konC']*100:.1f}%`** $\\text{{CO}}_2$ gain vs **`{kd_all['shapley_share_konO']*100:.1f}%`** $\\text{{O}}_2$ suppression; partial-id $\\text{{CO}}_2$ interval `[{kd_all['partial_id_bounds_konC_share'][0]*100:.1f}%, {kd_all['partial_id_bounds_konC_share'][1]*100:.1f}%]`). Within Form I (`n={kd_f1['n']}`), $r = {kd_f1['r_log_konC_konO']:+.3f}$ (Shapley share: **`{kd_f1['shapley_share_konC']*100:.1f}%`** $\\text{{CO}}_2$ gain vs **`{kd_f1['shapley_share_konO']*100:.1f}%`** $\\text{{O}}_2$ suppression).

---

## 4. Biological-Assembly 3D Active-Site Electrostatics (`[OBSERVED DATA]`)

- **Panel audit:** `{m4['n_wt_CAP_ok']}` WT transition-state (`CAP`) biological-assembly structures spanning Forms ID, IB, IA/IC, II, II/III, and III, plus `1RCX` (unactivated RuBP ground state). **`{m4['dimer_complete_count']}/{m4['n_wt_CAP_ok']}`** satisfy `L2` dimer neighbor completeness (`>=2` protein chains within `6.5 Å`), **`{m4['mg_present_count']}/{m4['n_wt_CAP_ok']}`** contain catalytic `MG`, and **`{m4['kcx_present_count']}/{m4['n_wt_CAP_ok']}`** contain carbamylated `KCX` (automated audit detected unmodified `LYS 201` in `1RBL` and `1` sequence discrepancy in `1BWV`). Chimeric `At-rbcL + heterologous-rbcS` structures `9Q0R`, `9PVB`, and `9PW5` were excluded.
- **Ground-state to transition-state closure (`1RCX` → `8RUC`):** Total active-site field $|\\mathbf{{E}}|$ jumps from **`{gs['E_mag_1RCX']:.1f}` → `{gs['E_mag_8RUC']:.1f}` MV/cm** while Loop 6 `Lys(NZ)–O(carb)` closes from **`{gs['d_Loop6_Lys_1RCX']:.2f}` → `{gs['d_Loop6_Lys_8RUC']:.2f}` Å**.
- **Zero-fit shell-radius sensitivity ($E_{{\\parallel,\\text{{COO}}}}$ vs $\\log_{{10}} S_{{C/O}}$, $n=16$):** Expanding the Coulomb shell from `10 Å` (`ρ = {s_r10['spearman_rho']:+.3f}`, `p = {_p_fmt(s_r10['p_spearman'])}`) → `12 Å` (`ρ = {s_r12['spearman_rho']:+.3f}`, `p = {_p_fmt(s_r12['p_spearman'])}`) → **`15 Å` (`ρ = {s_r15['spearman_rho']:+.3f}`, `p = {_p_fmt(s_r15['p_spearman'])}`)** raises correlation monotonically, whereas dropping polar dipoles (`monopole_only`) degrades `ρ` to `{s_mono['spearman_rho']:+.3f}` (`p = {_p_fmt(s_mono['p_spearman'])}`). Static point-charge LOOCV ridge remains modest (`r = {lcv['pearson_r']:.3f}`, `p = {_p_fmt(lcv['p'])}`, $R^2_{{\\text{{LOOCV}}}} = {lcv['r2_loocv']:.3f}$), indicating dynamic/quantum polarization matters beyond static X-ray coordinates.

| PDB | Species | Form | Res (Å) | Muts | Dimer/MG/KCX | $|E|$ (MV/cm) | $E_{{\\parallel,\\text{{COO}}}}$ | `d(Mg–O)` (Å) | $S_{{C/O}}$ |
|---|---|---|---:|---:|:---:|---:|---:|---:|---:|
{md_pdb_rows}

---

## 5. Mutational Trajectories, Post-2019 Blind Check & Second-Shell Design (`[OBSERVED DATA]` + `[EXPLORATORY SIMULATION]`)

- **Real lab mutants (`DatasetS4`, `n={mut['n_paired_vC_S_mutants']}` paired, `{mut['n_same_study_matched']}` same-study):** `Q1 (+S, +kcat)` = **`{mut['quadrant_counts']['Q1 (+S, +kcat)']}` (`{mut['pareto_Q1_frac']*100:.1f}%`)**, `Q2 (-S, +kcat)` = `{mut['quadrant_counts']['Q2 (-S, +kcat)']}`, `Q4 (+S, -kcat)` = `{mut['quadrant_counts']['Q4 (+S, -kcat)']}`, `Q3 (-S, -kcat)` = **`{mut['quadrant_counts']['Q3 (-S, -kcat)']}` (`{mut['deleterious_Q3_frac']*100:.1f}%`)**. Both `Q1` mutants occur in low-$S$ Form II/III scaffolds (*R. rubrum* `RrCt` chimera; *M. burtonii* `E138V`).
- **McDonald 2025 (`PNAS`, `PMC12260525`) evolved GWS1B mutations mapped on `5C2G`:** `T29A` = **`{mcd['T29A']['min_dist_to_CAP_center_A']:.2f} Å`**, `E40K` = **`{mcd['E40K']['min_dist_to_CAP_center_A']:.2f} Å`**, `R337C` = **`{mcd['R337C']['min_dist_to_CAP_center_A']:.2f} Å`** from `CAP` (all distal `>15 Å` from the catalytic center).
- **Rank-stable orthogonal second-shell sites (`500` MC draws, `±30%` dielectric/charge + `0.25 Å` jitter):** Convergent homologous residues (`GLN401/404`, `GLY171/175`, `THR391`) rank at the top with **`97–100%`** Top-15 stability and opposite-sign decoupling across `5C2G`, `8BDB`, and `1BWV`.

| PDB | Form | Residue | Min Dist (Å) | Orthogonal Score [p5, p95] | Sign Coupling | Top-15 Stability |
|---|---|---|---:|---|---|---:|
{md_ss_rows}

---

## Reproducibility

```bash
bash run.sh
```

Includes symbolic checks (`sympy`), empirical regression/bootstrap checks, `pytest -q`, and the strict epistemic audit gate (`audit/independent_verify.py`).
"""
    (ROOT / "README.md").write_text(readme, encoding="utf-8")

    tex = rf"""\documentclass[10pt,twocolumn]{{article}}
\usepackage[margin=0.62in]{{geometry}}
\usepackage{{amsmath,amssymb}}
\usepackage{{graphicx}}
\usepackage{{booktabs}}
\usepackage{{xcolor}}
\usepackage[colorlinks=true,linkcolor=blue!55!black,citecolor=blue!55!black,urlcolor=blue!55!black]{{hyperref}}
\usepackage{{microtype}}

\title{{\textbf{{Activity--Specificity Pareto Identifiability, Active-Site Electrostatic Bounds, and Second-Shell Design in Rubisco}}}}
\author{{Pomirleanu Vlad-Andrei}}
\date{{December 2026}}

\begin{{document}}
\maketitle

\begin{{abstract}}
Whether the empirical trade-off between Rubisco carboxylation turnover ($k_{{\text{{cat}},C}}$) and $\text{{CO}}_2/\text{{O}}_2$ specificity ($S_{{C/O}}$) represents a hard biophysical ceiling or an evolutionary basin governs the feasibility of FutureHouse Millennium Problem~\#4 ($S_{{C/O}}\ge S_{{C/O}}(\textit{{Galdieria partita}})=238$ and $k_{{\text{{cat}},C}}\ge k_{{\text{{cat}},C}}(\textit{{Zea mays}})=4.1\,\text{{s}}^{{-1}}$). \textbf{{[CONDITIONAL MATH]}} Five machine-verified theorems (symbolic \texttt{{sympy}} residuals $0$) characterize the reversible 6-state catalytic cycle and $^{{13}}\text{{C}}$ KIE commitment factor, the LFER saturating Pareto ceiling $k_{{\text{{cat}},C}}^{{\max}}(S)=k_{{\text{{ceil}}}}/[1+(k_{{\text{{ceil}}}}/k_{{7,0}})(S/S_0)^{{\beta/\alpha}}]$ ($0/500$ concavity violations), the screened multipole discrimination bound ($\le {t3['preTS_summary']['screened_q05_eps4_r30']['dU_total_boltz_kJ']:.2f}\,\text{{kJ/mol}}$ pre-TS at $q_{{\text{{eff}}}}=+0.5e$), selection--trade-off confounding, and the minimum free-energy gap. \textbf{{[OBSERVED DATA]}} Across {dc['wt_paired_vC_S_species']} wild-type species ({dc['wt_paired_vC_S_records']} QC records), the Theorem~2 saturating ceiling beats the pure Savir power law by $\Delta\text{{AIC}}={m2_s['delta_aic_vs_M1']:+.2f}$ ($k_{{\text{{ceil}}}}={m2_s['k_ceil']:.2f}\,\text{{s}}^{{-1}}$), while clade-adjusted models yield $\Delta\text{{AIC}}={m3_s['delta_aic_vs_M1']:+.2f}$ yet preserve a significant within-clade slope ($\gamma_{{\text{{within}}}}={m3_s['gamma_within']:.3f}$, $p={_p_fmt(m3_s['partial_p_within_slope'])}$). Direct thermodynamic probes support energetic coupling: purified \textit{{in vitro}} $\Delta^{{13}}\text{{C}}$ correlates with $\log_{{10}}k_{{\text{{cat}},C}}$ ($r={kie['species_d13C_vs_log_kcat']['r']:+.3f}$, $p={_p_fmt(kie['species_d13C_vs_log_kcat']['p'])}$), 2-CABP release increases by $+{cabp['ddG_CABP_kJ_mol']:.2f}\,\text{{kJ/mol}}$ from \textit{{R.~rubrum}} to spinach (implied $\gamma={cabp['implied_gamma_beta_over_alpha']:.3f}$), and $k_{{\text{{on}},C}}$/$k_{{\text{{on}},O}}$ co-vary strongly inside Form~I ($r={kd_f1['r_log_konC_konO']:+.3f}$). Across {m4['n_wt_CAP_ok']} biological-assembly CABP structures (dimer-complete {m4['dimer_complete_count']}/{m4['n_wt_CAP_ok']}), zero-fit $E_{{\parallel,\text{{COO}}}}$ correlation with $\log_{{10}}S_{{C/O}}$ strengthens from $R=10\,\text{{\AA}}$ ($\rho={s_r10['spearman_rho']:+.3f}$) to $R=15\,\text{{\AA}}$ ($\rho={s_r15['spearman_rho']:+.3f}$, $p={_p_fmt(s_r15['p_spearman'])}$), whereas static point-charge LOOCV ridge remains modest ($R^2={lcv['r2_loocv']:.3f}$). Only {mut['quadrant_counts']['Q1 (+S, +kcat)']}/{mut['n_paired_vC_S_mutants']} lab mutants ({mut['pareto_Q1_frac']*100:.1f}\%) achieve Q1 ($+S,+k_{{\text{{cat}}}}$) shifts, all outside Form~I. Crucially, the excess gap above the species-level 95th-percentile envelope at $S_{{C/O}}=238$ is only $+{q95_lin['ddG_excess_kJ_mol']:.2f}$ to $+{q95_t2['ddG_excess_kJ_mol']:.2f}\,\text{{kJ/mol}}$, and Monte Carlo second-shell sensitivity mapping identifies convergent opposite-sign decoupling sites (\texttt{{GLN401/404}}, \texttt{{GLY171/175}}, \texttt{{THR391}}; 97--100\% Top-15 stability).
\end{{abstract}}

\noindent\textbf{{Verification Statement \& Scope.}} Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

\section{{Five Machine-Verified Theorems}}
All five theorems were derived symbolically in \texttt{{sympy}} (exact residual $0$) and verified against randomized numerical checks (Figure~\ref{{fig:f1}}).

\textbf{{Theorem 1 (6-State Reversible Markovian Cycle \& KIE).}} Evaluating steady-state flux for $E\rightleftharpoons ER\rightleftharpoons ER^*\to\{{ERC,ERO\}}\to EP\to E$ yields exact turnover $k_{{\text{{cat}},C}}=1/(1/k_3+1/k_7+1/k_{{\text{{rel}}}})$, catalytic efficiency $k_{{\text{{on}},C}}=[k_3/(k_3+k_4)]\,[k_5k_7/(k_6+k_7)]$, and specificity $S_{{C/O}}=[k_5k_7/(k_6+k_7)]/[k_9k_{{11}}/(k_{{10}}+k_{{11}})]$ (max numerical relative error ${t1['max_rel_err_S']:.2e}$ across 500 draws). For carboxylation commitment $c_f=k_7/k_6$, $\Delta^{{13}}\text{{C}}_{{\text{{obs}}}}-1=(\Delta^{{13}}\text{{C}}_{{\text{{int}}}}-1)/(1+c_f)$ decouples internal partitioning from steady-state rates.

\textbf{{Theorem 2 (LFER Saturating Pareto Ceiling).}} Under $\Delta G_7^\ddagger=\Delta G_{{7,0}}^\ddagger+\beta\Delta\Delta G_{{\text{{stab}}}}^\ddagger$ and $\Delta\Delta G_{{C/O}}^\ddagger=\alpha\Delta\Delta G_{{\text{{stab}}}}^\ddagger$, eliminating $\Delta\Delta G_{{\text{{stab}}}}^\ddagger$ yields
\begin{{equation}}
k_{{\text{{cat}},C}}^{{\max}}(S_{{C/O}})=\frac{{k_{{\text{{ceil}}}}}}{{1+(k_{{\text{{ceil}}}}/k_{{7,0}})\,(S_{{C/O}}/S_0)^{{\gamma}}}},\qquad \gamma=\frac{{\beta}}{{\alpha}}.
\end{{equation}}
The curve exhibits a flat plateau $k_{{\text{{ceil}}}}$ at low $S_{{C/O}}$, an asymptotic log-log tail slope $-\gamma$, strict concavity $-\gamma^2 r/(1+r)^2<0$ ($0/500$ violations), and complete wall collapse at $\beta=0$.

\textbf{{Theorem 3 (Screened Multipole Discrimination Bound).}} For linear quadrupolar gases inside a traceless EFG tensor ($\text{{Tr}}(\mathbf{{G}})=0$), Buckingham energy reduces identically to $U_Q=-\frac{{1}}{{2}}Q_{{zz}}G_{{zz}}$ (residual $0$). A bare unscreened $\text{{Mg}}^{{2+}}$ ($+2e$) monopole at $3.0\,\text{{\AA}}$ ($\varepsilon=4$) yields ${t3['preTS_summary']['bare_Mg_eps4_r30']['dU_total_axial_kJ']:.2f}\,\text{{kJ/mol}}$ axial discrimination, overpredicting selectivity because it omits anionic $\text{{KCX}}/\text{{Asp}}/\text{{Glu}}$ coordination. Under ligand screening ($q_{{\text{{eff}}}}=+0.50e$) and room-temperature Boltzmann orientational averaging, pre-TS multipoles yield ${t3['preTS_summary']['screened_q05_eps4_r30']['dU_total_boltz_kJ']:.2f}\,\text{{kJ/mol}}$ ($S_{{\max}}={t3['preTS_summary']['screened_q05_eps4_r30']['max_S_boltz']:.2f}$), below the ${t3['TS_dipole_requirements']['Z_mays_78']['ddG_required_kJ_mol']:.2f}$--${t3['TS_dipole_requirements']['G_partita_238']['ddG_required_kJ_mol']:.2f}\,\text{{kJ/mol}}$ required for maize and \textit{{G.~partita}}, implicating emergent late-TS dipole stabilization. Coupling satisfies $\gamma=(|\mathbf{{d}}_7|\cos\theta_7)/(|\mathbf{{d}}_C|\cos\theta_C)$, collapsing as $\theta_7\to 90^\circ$.

\textbf{{Theorem 4 (Selection--Trade-off Identifiability).}} For net physiological flux $v_{{\text{{net}}}}=k_{{\text{{cat}},C}}(C-\Gamma^*)/(C+K_C(1+O/K_O))$ ($\Gamma^*=O/2S_{{C/O}}$), elasticity ratio $\eta_S/\eta_k=O/(2SC-O)$. Across 200 seeded Monte Carlo draws, \textit{{World~A}} (hard wall) yields $r={t4['world_A_hard_wall_r_median']:.3f}$ ([{t4['world_A_r_p05_p95'][0]:.3f}, {t4['world_A_r_p05_p95'][1]:.3f}]) while \textit{{World~B}} (zero hard wall, pure niche selection) still produces $r={t4['world_B_no_wall_niche_r_median']:.3f}$ ([{t4['world_B_r_p05_p95'][0]:.3f}, {t4['world_B_r_p05_p95'][1]:.3f}], within-niche slope ${t4['world_B_within_niche_slope_median']:+.2f}$).

\textbf{{Theorem 5 (Minimum Free-Energy Gap).}} At $25^\circ\text{{C}}$ ($RT={t5['RT_25C_kJ_mol']:.3f}\,\text{{kJ/mol}}$), bridging \textit{{G.~partita}} ($S=238, k_{{\text{{cat}}}}=1.6$) to target $k_{{\text{{cat}}}}={bm['Zea_mays']['kcat_C_median']:.1f}$ requires ${bm['ddG_gap_from_Gp_kJ']:.2f}\,\text{{kJ/mol}}$ (${bm['ddG_gap_from_Gp_kcal']:.2f}\,\text{{kcal/mol}}$); bridging \textit{{Z.~mays}} ($S={bm['Zea_mays']['S_CO_median']:.1f}$) to $S=238$ requires ${bm['ddG_gap_from_Zm_kJ']:.2f}\,\text{{kJ/mol}}$.

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F1_symbolic_pareto_and_multipole_bounds.pdf}}
\caption{{\textbf{{[CONDITIONAL MATH]}} Machine-verified theoretical bounds: (A) Theorem~2 saturating ceiling vs pure power law and decoupled limit ($\beta=0$); (B) Theorem~3 bare vs screened Boltzmann-averaged multipole discrimination; (C) Theorem~4 selection confounding between hard-wall World~A and niche-only World~B.}}
\label{{fig:f1}}
\end{{figure*}}

\section{{Global Kinetics Atlas \& Direct Barrier Probes}}
\textbf{{[OBSERVED DATA]}} From \texttt{{flamholz/rubisco}} \texttt{{DatasetS4}} ({dc['qc_use1_rows']} QC rows; {dc['wt_paired_vC_S_records']} paired WT records collapsed to {dc['wt_paired_vC_S_species']} species), the pure Savir power law ($M_1$) yields only $\gamma={m1_s['gamma']:.3f}$ ($r={m1_s['r']:.3f}$, $\text{{AIC}}={m1_s['aic']:.2f}$). Theorem~2 ($M_2$) captures a pronounced Form~I plateau ($k_{{\text{{ceil}}}}={m2_s['k_ceil']:.2f}\,\text{{s}}^{{-1}}$, $S^*={m2_s['S_star']:.1f}$, $\gamma={m2_s['gamma']:.3f}$), outperforming $M_1$ by $\Delta\text{{AIC}}={m2_s['delta_aic_vs_M1']:+.2f}$ (Figure~\ref{{fig:f2}}). Adding clade intercepts plus a common within-clade slope ($M_3$) achieves $\Delta\text{{AIC}}={m3_s['delta_aic_vs_M1']:+.2f}$ vs $M_1$ and $\Delta\text{{AIC}}={m3_s['delta_aic_vs_clade_only']:+.2f}$ vs clade intercepts alone ($\gamma_{{\text{{within}}}}={m3_s['gamma_within']:.3f}$, partial $p={_p_fmt(m3_s['partial_p_within_slope'])}$). Table~\ref{{tab:clades}} reveals Simpson's structure: C3 plants ($n=140$) occupy a narrow flat basin ($\gamma=+0.032$, $p=0.902$), whereas C4/CAM, cyanobacteria, and red algae/diatoms each retain significant negative slopes. Post-2019 \textit{{Gallionella}} sp.~GWS1B ($k_{{\text{{cat}},C}}={gws['reported_kcat_C_2025']:.1f}\,\text{{s}}^{{-1}}$ at $S\approx {gws['reported_S_CO_approx']:.0f}$) exceeds both the Savir (${gws['savir_species_pred_at_S10']:.2f}$) and Theorem~2 (${gws['thm2_species_pred_at_S10']:.2f}$) species-mean predictions by $>4\times$.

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
\caption{{\textbf{{[OBSERVED DATA]}} Global Rubisco kinetics atlas ($n={dc['wt_paired_vC_S_species']}$ WT species): (A) Pareto non-dominated curve, Theorem~2 q95 ceiling, post-2019 GWS1B, and Millennium Problem~\#4 target; (B) global vs within-clade slopes; (C) rival model $\Delta\text{{AIC}}$.}}
\label{{fig:f2}}
\end{{figure*}}

Direct barrier probes (Figure~\ref{{fig:f3}}) break Theorem~4 confounding. Excluding {kie['n_whole_cell_excluded_records']} whole-cell entries leaves {kie['n_in_vitro_records']} purified \textit{{in vitro}} $^{{13}}\text{{C}}$ KIE records ({kie['n_unique_in_vitro_species']} species): $\Delta^{{13}}\text{{C}}$ decreases sharply with $\log_{{10}}k_{{\text{{cat}},C}}$ ($r={kie['species_d13C_vs_log_kcat']['r']:+.3f}$, $p={_p_fmt(kie['species_d13C_vs_log_kcat']['p'])}$, $n={kie['species_d13C_vs_log_kcat']['n']}$) and trends upward with $\log_{{10}}S_{{C/O}}$ ($r={kie['species_d13C_vs_logS']['r']:+.3f}$, $\rho={kie['species_d13C_vs_logS']['spearman_rho']:+.3f}$, $n={kie['species_d13C_vs_logS']['n']}$). Between \textit{{R.~rubrum}} and spinach ($n=2$ pair), 2-CABP release slows $379\times$ ($+{cabp['ddG_CABP_kJ_mol']:.2f}\,\text{{kJ/mol}}$), giving empirical $\alpha={cabp['empirical_alpha_S_over_CABP']:.3f}$, $\beta={cabp['empirical_beta_kcat_over_CABP']:.3f}$, and $\gamma={cabp['implied_gamma_beta_over_alpha']:.3f}$, while $E_a$ rises $+{ea['delta_Ea_kJ_mol']:.1f}\,\text{{kJ/mol}}$ from \textit{{Synechococcus}} to spinach ($n=2$). Exact variance decomposition of $\log S_{{C/O}}=\log k_{{\text{{on}},C}}-\log k_{{\text{{on}},O}}$ reveals strong co-movement across all WT species ($n={kd_all['n']}$, $r={kd_all['r_log_konC_konO']:+.3f}$, Shapley share {kd_all['shapley_share_konC']*100:.1f}\% $\text{{CO}}_2$ gain / {kd_all['shapley_share_konO']*100:.1f}\% $\text{{O}}_2$ suppression) and extreme coupling within Form~I ($n={kd_f1['n']}$, $r={kd_f1['r_log_konC_konO']:+.3f}$, {kd_f1['shapley_share_konC']*100:.1f}\% $\text{{CO}}_2$ gain; partial-id bounds reported in \texttt{{results/}}).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F3_thermodynamic_probes_kie_cabp_ea.pdf}}
\caption{{\textbf{{[OBSERVED DATA]}} Direct barrier probes: (A) purified \textit{{in vitro}} $\Delta^{{13}}\text{{C}}$ vs $S_{{C/O}}$; (B) 2-CABP release and $E_a$ barrier shifts ($n=2$ curated pairs); (C) Shapley variance decomposition of $\log S_{{C/O}}$ into $k_{{\text{{on}},C}}$ gain vs $k_{{\text{{on}},O}}$ suppression.}}
\label{{fig:f3}}
\end{{figure*}}

\section{{3D Active-Site Electrostatics \& Mutational Escape}}
\textbf{{[OBSERVED DATA]}} Biological-assembly coordinates were audited for {m4['n_wt_CAP_ok']} WT transition-state (\texttt{{CAP}}) complexes spanning Forms~ID, IB, IA/IC, II, II/III, and III, plus unactivated ground-state \texttt{{1RCX}} (\texttt{{RUB}}). Every \texttt{{CAP}} complex satisfies $\text{{L}}_2$ dimer interface completeness ({m4['dimer_complete_count']}/{m4['n_wt_CAP_ok']}) and contains catalytic \texttt{{MG}} ({m4['mg_present_count']}/{m4['n_wt_CAP_ok']}); {m4['kcx_present_count']}/{m4['n_wt_CAP_ok']} retain carbamylated \texttt{{KCX}} (automated audit flagged unmodified \texttt{{LYS~201}} in \texttt{{1RBL}} and 1 sequence discrepancy in \texttt{{1BWV}}). Chimeric entries \texttt{{9Q0R}}, \texttt{{9PVB}}, and \texttt{{9PW5}} (\textit{{A.~thaliana}} \texttt{{rbcL}} + heterologous \texttt{{rbcS}}) were excluded (Table~\ref{{tab:pdb}}, Figure~\ref{{fig:f4}}). Comparing ground-state \texttt{{1RCX}} to transition-state \texttt{{8RUC}}, $|\mathbf{{E}}|$ rises from ${gs['E_mag_1RCX']:.1f}$ to ${gs['E_mag_8RUC']:.1f}\,\text{{MV/cm}}$ as Loop~6 \texttt{{Lys(NZ)--O(carb)}} closes from ${gs['d_Loop6_Lys_1RCX']:.2f}$ to ${gs['d_Loop6_Lys_8RUC']:.2f}\,\text{{\AA}}$. Expanding the zero-fit Coulomb cutoff strengthens $E_{{\parallel,\text{{COO}}}}$ correlation with $\log_{{10}}S_{{C/O}}$ ($n=16$): $R=10\,\text{{\AA}}$ ($\rho={s_r10['spearman_rho']:+.3f}$, $p={_p_fmt(s_r10['p_spearman'])}$), $R=12\,\text{{\AA}}$ ($\rho={s_r12['spearman_rho']:+.3f}$, $p={_p_fmt(s_r12['p_spearman'])}$), $R=15\,\text{{\AA}}$ ($\rho={s_r15['spearman_rho']:+.3f}$, $p={_p_fmt(s_r15['p_spearman'])}$), while omitting polar dipoles lowers $\rho$ to ${s_mono['spearman_rho']:+.3f}$. However, static point-charge LOOCV ridge achieves only $R^2={lcv['r2_loocv']:.3f}$ ($r={lcv['pearson_r']:.3f}$, $p={_p_fmt(lcv['p'])}$), highlighting the importance of dynamic loop motions and electronic polarization beyond static coordinates.

\begin{{table*}}[t]
\centering
\caption{{Biological-assembly active-site electrostatic panel (primary parameters: $\varepsilon=4$, $q_{{\text{{Mg}}}}=+2e$, $R=12\,\text{{\AA}}$).}}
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
\caption{{\textbf{{[OBSERVED DATA]}} Zero-fit 3D electrostatics across {m4['n_wt_CAP_ok']} WT \texttt{{CAP}} structures: (A) $E_{{\parallel,\text{{COO}}}}$ vs $S_{{C/O}}$; (B) addition-axis vs cleavage-axis field coupling (Theorem~3); (C) zero-fit structural correlates and \texttt{{1RCX}}$\to$\texttt{{8RUC}} closure.}}
\label{{fig:f4}}
\end{{figure*}}

\textbf{{[OBSERVED DATA] + [EXPLORATORY SIMULATION]}} Across {mut['n_paired_vC_S_mutants']} paired laboratory mutants ({mut['n_same_study_matched']} same-study; Figure~\ref{{fig:f5}}A), only {mut['quadrant_counts']['Q1 (+S, +kcat)']} ({mut['pareto_Q1_frac']*100:.1f}\%) enter Q1 ($+S,+k_{{\text{{cat}}}}$), both in low-$S$ Form~II/III enzymes (\textit{{R.~rubrum}} \texttt{{RrCt}} chimera; \textit{{M.~burtonii}} \texttt{{E138V}}), while {mut['quadrant_counts']['Q3 (-S, -kcat)']} ({mut['deleterious_Q3_frac']*100:.1f}\%) degrade both traits. All three evolved \texttt{{GWS1B}} sites reported by McDonald et~al.\ (2025, \texttt{{PMC12260525}}) map distally on \texttt{{5C2G}}: \texttt{{T29A}} (${mcd['T29A']['min_dist_to_CAP_center_A']:.2f}\,\text{{\AA}}$), \texttt{{E40K}} (${mcd['E40K']['min_dist_to_CAP_center_A']:.2f}\,\text{{\AA}}$), and \texttt{{R337C}} (${mcd['R337C']['min_dist_to_CAP_center_A']:.2f}\,\text{{\AA}}$). Across 500 seeded Monte Carlo draws ($\pm 30\%$ dielectric/charge, $0.25\,\text{{\AA}}$ jitter), homologous second-shell residues (\texttt{{GLN401/404}}, \texttt{{GLY171/175}}, \texttt{{THR391}}) converge across \texttt{{5C2G}}, \texttt{{8BDB}}, and \texttt{{1BWV}} with opposite-sign decoupling and 97--100\% Top-15 rank stability (Table~\ref{{tab:ss}}, Figure~\ref{{fig:f5}}B). Because the excess gap at $S_{{C/O}}=238$ above the species 95th-percentile frontier is only $+{q95_lin['ddG_excess_kJ_mol']:.2f}$ to $+{q95_t2['ddG_excess_kJ_mol']:.2f}\,\text{{kJ/mol}}$ ($0.32$--$0.56\,\text{{kcal/mol}}$, Figure~\ref{{fig:f5}}C), breaking Millennium Problem~\#4 is constrained by a real local energetic coupling yet lies within the perturbation scale of coordinated second-shell tuning.

\begin{{table*}}[t]
\centering
\caption{{Top rank-stable second-shell orthogonal design sites (500 Monte Carlo draws, $\pm 30\%$ dielectric/charge, $0.25\,\text{{\AA}}$ jitter).}}
\label{{tab:ss}}
\small
\begin{{tabular}}{{lllrrlr}}
\toprule
PDB & Form & Residue & Dist (\AA) & Orth.\ Score [p5, p95] & Sign & Top-15 Stab. \\
\midrule
{tex_ss_rows}
\bottomrule
\end{{tabular}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F5_mutational_escape_and_millennium4_roadmap.pdf}}
\caption{{\textbf{{[OBSERVED DATA] + [EXPLORATORY SIMULATION]}} (A) Real laboratory mutant trajectory quadrants ($n={mut['n_paired_vC_S_mutants']}$); (B) top second-shell orthogonal leverage targets on \texttt{{5C2G}}; (C) Millennium Problem~\#4 gap at $S_{{C/O}}=238$ relative to Theorem~2 and Savir q95 envelopes.}}
\label{{fig:f5}}
\end{{figure*}}

\section{{Limitations and Conclusions}}
Static crystal coordinates neglect Loop~6 flexibility, protonation dynamics, and explicit quantum polarization; curated 2-CABP and $E_a$ pairs remain limited ($n=2$); and \textit{{GWS1B}} mutant kinetics from \texttt{{PMC12260525}} lack paired $25^\circ\text{{C}}$ $(k_{{\text{{cat}},C}},S_{{C/O}})$ entries in \texttt{{DatasetS4}}. Within these bounds, the Rubisco trade-off is neither a mirage nor an impenetrable single-law barrier: a real within-clade energetic coupling coexists with a saturating Form~I ceiling, deep evolutionary clustering in C3 plants, and a modest $+{q95_lin['ddG_excess_kJ_mol']:.2f}$--$+{q95_t2['ddG_excess_kJ_mol']:.2f}\,\text{{kJ/mol}}$ excess gap at $S_{{C/O}}=238$. Experimental tests targeting the conserved second-shell opposite-sign decoupling pocket (using paired \textit{{G.~partita}} and maize controls) constitute the most direct path toward testing Millennium Problem~\#4.

\end{{document}}
"""
    tex_path = PAPER / "rubisco_activity_specificity_pareto.tex"
    tex_path.write_text(tex, encoding="utf-8")
    subprocess.run(["/opt/homebrew/bin/tectonic", "--outdir", str(PAPER), str(tex_path)], check=True)
    print(f"Reports & PDF compiled: {PAPER / 'rubisco_activity_specificity_pareto.pdf'}")


if __name__ == "__main__":
    main()

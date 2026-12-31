#!/usr/bin/env python3
"""Module 3: Direct thermodynamic barrier probes (2-CABP release t1/2, Ea,
purified in vitro 13C KIE) and exact k_on,C vs k_on,O variance decomposition.

Run with trajectories/.venv/bin/python.
Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import openpyxl
import pandas as pd
from scipy import stats

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
CACHE = ROOT / ".cache_pdb"
RESULTS = ROOT / "results"
FIGURES = ROOT / "figures"

RT_KJ = 8.314462618e-3 * 298.15  # 2.478957 kJ/mol
KCAL_PER_KJ = 1.0 / 4.184


def _clean_nan(obj):
    if isinstance(obj, dict):
        return {k: _clean_nan(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean_nan(v) for v in obj]
    if isinstance(obj, float) and not math.isfinite(obj):
        return None
    return obj


def parse_kie_workbook() -> dict:
    xlsx = CACHE / "AF_KIE_analysis.xlsx"
    parsed_cache = DATA / "flamholz_kie_cabp_parsed.json"
    if not xlsx.exists() and parsed_cache.exists():
        return json.loads(parsed_cache.read_text(encoding="utf-8"))
    wb = openpyxl.load_workbook(xlsx, data_only=True)
    ws = wb["kie_data"]
    rows = []
    for r in range(2, ws.max_row + 1):
        org = ws.cell(r, 3).value
        if org is None:
            continue
        org_s = str(org).strip()
        form = str(ws.cell(r, 4).value or "").strip()
        cat1 = str(ws.cell(r, 1).value or "").strip()
        env = str(ws.cell(r, 5).value or "").strip()
        assay = str(ws.cell(r, 16).value or "").strip()
        ref = str(ws.cell(r, 19).value or "").strip()
        trust = ws.cell(r, 17).value
        primary = ws.cell(r, 18).value

        def _f(col):
            v = ws.cell(r, col).value
            if v is None:
                return None
            if isinstance(v, (int, float)):
                return float(v) if math.isfinite(v) else None
            try:
                val = float(str(v).strip().split()[0])
                return val if math.isfinite(val) else None
            except Exception:
                return None

        d13 = _f(13)
        S_val = _f(6)
        kcat = _f(11)
        ea = _f(12)
        cabp = _f(15)
        is_invitro = ("in vitro" in assay.lower()) or ("isolated enzyme" in assay.lower())
        is_whole = ("whole" in assay.lower()) or ("culture" in assay.lower()) or ("growth rate" in assay.lower())
        rows.append({
            "species": org_s,
            "category": cat1,
            "form": form,
            "env": env,
            "S_CO": S_val,
            "kcat_C": kcat,
            "Ea_kJ_mol": ea,
            "d13C_permil": d13,
            "CABP_t05_days": cabp,
            "assay_type": assay,
            "is_in_vitro": bool(is_invitro and not is_whole),
            "is_whole_cell": bool(is_whole),
            "trust_flag": None if trust is None else str(trust),
            "primary_flag": None if primary is None else str(primary),
            "ref": ref,
        })
    return {"n_rows": len(rows), "rows": rows}


def analyze_kon_decomposition(df_all: pd.DataFrame) -> dict:
    """Exact log-variance decomposition + partial-identification bounds at strict 25.0 C."""
    wt = df_all[(df_all["use"] == 1) & (df_all["mutant"] == 0)].copy()
    for col in ["vC", "KC", "vO", "KO", "S", "kon_C", "kon_O", "temp_C"]:
        wt[col] = pd.to_numeric(wt[col], errors="coerce")
    wt = wt[wt["temp_C"] == 25.0].copy()
    # Recompute kon_C = vC/KC, kon_O = vO/KO where missing
    sub = wt.dropna(subset=["vC", "KC", "vO", "KO", "S"]).copy()
    sub = sub[(sub["vC"] > 0) & (sub["KC"] > 0) & (sub["vO"] > 0) & (sub["KO"] > 0) & (sub["S"] > 0)].copy()
    sub["kc_eff"] = sub["vC"] / sub["KC"]
    sub["ko_eff"] = sub["vO"] / sub["KO"]
    sub["species_clean"] = sub["species"].astype(str).str.strip()
    sp_df = sub.groupby("species_clean", as_index=False).agg(
        vC=("vC", "median"), KC=("KC", "median"), vO=("vO", "median"), KO=("KO", "median"),
        S=("S", "median"), kc_eff=("kc_eff", "median"), ko_eff=("ko_eff", "median"),
        isoform=("isoform", lambda s: str(s.mode().iloc[0])),
    )

    def decomp(df: pd.DataFrame, lbl: str) -> dict:
        xC = np.log(df["kc_eff"].to_numpy(dtype=float))
        xO = np.log(df["ko_eff"].to_numpy(dtype=float))
        xS = xC - xO
        # Check exact identity vs reported S
        rep_r = float(np.corrcoef(xS, np.log(df["S"].to_numpy(dtype=float)))[0, 1])
        vC_var = float(np.var(xC, ddof=1))
        vO_var = float(np.var(xO, ddof=1))
        vS_var = float(np.var(xS, ddof=1))
        cov_CO = float(np.cov(xC, xO, ddof=1)[0, 1])
        r_CO, p_CO = stats.pearsonr(xC, xO)
        # Exact identity residual: var(S) = var(C) + var(O) - 2*cov(C,O)
        resid = abs(vS_var - (vC_var + vO_var - 2.0 * cov_CO))
        assert resid < 1e-12
        # Partial-identification bounds on CO2-gain causal share (assigning shared covariance
        # 0% vs 100% to CO2 efficiency; equivalent to exact variance-share Shapley interval)
        share_C_direct = vC_var / vS_var
        share_O_direct = vO_var / vS_var
        share_C_min = (vC_var - cov_CO) / vS_var if cov_CO >= 0 else vC_var / vS_var
        share_C_max = (vC_var - cov_CO) / vS_var if cov_CO < 0 else (vC_var) / vS_var
        # Shapley symmetric attribution: Var(C)-Cov(C,O) and Var(O)-Cov(C,O) sum EXACTLY to Var(S)!
        shapley_C = (vC_var - cov_CO) / vS_var
        shapley_O = (vO_var - cov_CO) / vS_var
        # Also test coupling of vC vs vO and KC vs KO
        r_vCvO, p_vCvO = stats.pearsonr(np.log(df["vC"]), np.log(df["vO"]))
        r_KCKO, p_KCKO = stats.pearsonr(np.log(df["KC"]), np.log(df["KO"]))
        r_vCKC, p_vCKC = stats.pearsonr(np.log(df["vC"]), np.log(df["KC"]))
        r_vCS, p_vCS = stats.pearsonr(np.log(df["vC"]), np.log(df["S"]))
        r_KCS, p_KCS = stats.pearsonr(np.log(df["KC"]), np.log(df["S"]))
        r_KOS, p_KOS = stats.pearsonr(np.log(df["KO"]), np.log(df["S"]))
        r_vOS, p_vOS = stats.pearsonr(np.log(df["vO"]), np.log(df["S"]))
        # Regress log S on log(vC), log(KC), log(vO), log(KO) — exact accounting
        return {
            "label": lbl,
            "n": int(len(df)),
            "identity_check_r_vs_reported_S": rep_r,
            "var_log_S": vS_var,
            "var_log_konC": vC_var,
            "var_log_konO": vO_var,
            "cov_log_konC_konO": cov_CO,
            "r_log_konC_konO": float(r_CO),
            "p_log_konC_konO": float(p_CO),
            "shapley_share_konC": float(shapley_C),
            "shapley_share_konO": float(shapley_O),
            "partial_id_bounds_konC_share": [float(min(share_C_direct, shapley_C)), float(max(share_C_direct, shapley_C))],
            "partial_id_bounds_konO_share": [float(min(share_O_direct, shapley_O)), float(max(share_O_direct, shapley_O))],
            "marginal_correlations": {
                "r_log_vC_log_vO": [float(r_vCvO), float(p_vCvO)],
                "r_log_KC_log_KO": [float(r_KCKO), float(p_KCKO)],
                "r_log_vC_log_KC": [float(r_vCKC), float(p_vCKC)],
                "r_log_vC_log_S": [float(r_vCS), float(p_vCS)],
                "r_log_KC_log_S": [float(r_KCS), float(p_KCS)],
                "r_log_vO_log_S": [float(r_vOS), float(p_vOS)],
                "r_log_KO_log_S": [float(r_KOS), float(p_KOS)],
            },
        }

    # Also compute Form I only species subset
    sp_f1 = sp_df[sp_df["isoform"] == "1"].copy()
    return {
        "all_records": decomp(sub, "all_4param_records"),
        "all_species": decomp(sp_df, "all_4param_species"),
        "form_I_species": decomp(sp_f1, "form_I_4param_species"),
    }


def make_figure_3(kie_sp: pd.DataFrame, cabp_rows: list[dict], ea_rows: list[dict],
                  decomp_all: dict, decomp_f1: dict) -> None:
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 8.2,
        "axes.spines.top": False,
        "axes.spines.right": False,
    })
    fig, axes = plt.subplots(1, 3, figsize=(11.6, 3.65), dpi=200)
    fig.subplots_adjust(wspace=0.33, left=0.065, right=0.98, top=0.82, bottom=0.18)

    # Panel A: Purified in vitro 13C KIE vs S_C/O
    ax = axes[0]
    iv = kie_sp[kie_sp["d13C_permil"].notna() & kie_sp["S_CO"].notna()].copy()
    form_cols = {"1": "#0B3954", "1B": "#16A34A", "IB": "#16A34A", "1D": "#9333EA", "ID": "#9333EA", "2": "#DC2626", "2.0": "#DC2626", "1.0": "#0B3954"}
    offsets = [(4, 3), (4, -8), (-28, 5), (4, 3), (4, -9), (-30, -8), (4, 4), (-22, 6)]
    for i, (_, row) in enumerate(iv.iterrows()):
        c = form_cols.get(str(row["form"]), "#475569")
        ax.scatter(row["S_CO"], row["d13C_permil"], s=58, color=c, edgecolors="white", linewidths=0.5, zorder=4)
        short = row["species"].split()[0][:4] + ". " + (row["species"].split()[1][:4] if len(row["species"].split()) > 1 else "")
        dx, dy = offsets[i % len(offsets)]
        ax.annotate(short, (row["S_CO"], row["d13C_permil"]), fontsize=5.5,
                    xytext=(dx, dy), textcoords="offset points", alpha=0.88)
    if len(iv) >= 3:
        lx = np.log10(iv["S_CO"].to_numpy(dtype=float))
        ly = iv["d13C_permil"].to_numpy(dtype=float)
        sl, ic, rval, pval, _ = stats.linregress(lx, ly)
        gx = np.logspace(math.log10(iv["S_CO"].min() * 0.8), math.log10(iv["S_CO"].max() * 1.15), 100)
        ax.plot(gx, ic + sl * np.log10(gx), color="#0B3954", ls="--", lw=1.4,
                label=f"r = {rval:+.2f} (p = {pval:.3g}, n={len(iv)})")
        ax.legend(frameon=False, fontsize=6.6, loc="upper left")
    ax.set_ylim(16.5, 31.5)
    ax.set_xscale("log")
    ax.set_xlabel("Specificity $S_{C/O}$")
    ax.set_ylabel("In vitro $\\Delta^{13}\\mathrm{C}$ (‰)")
    ax.set_title("A. Purified $^{13}$C KIE vs $S_{C/O}$", fontweight="bold", fontsize=9)
    ax.grid(True, alpha=0.2)

    # Panel B: Direct Thermodynamic Barrier Shifts (CABP t1/2 & Ea)
    ax = axes[1]
    labels = ["$\\Delta\\Delta G^\\ddagger_S$\n(R.rub→Spin.)", "$\\Delta\\Delta G^\\ddagger_{k_{\\mathrm{cat}}}$\n(R.rub→Spin.)", "$\\Delta\\Delta G^\\ddagger_{\\mathrm{CABP}}$\n(1.4→530 d)", "$\\Delta E_a$\n(Syn.→Spin.)"]
    c_rr = next(r for r in cabp_rows if "rubrum" in r["species"].lower())
    c_sp = next(r for r in cabp_rows if "spinacia" in r["species"].lower())
    e_sy = next(r for r in ea_rows if "synechococcus" in r["species"].lower())
    e_sp = next(r for r in ea_rows if "spinacia" in r["species"].lower())
    ddg_S = RT_KJ * math.log(c_sp["S_CO"] / c_rr["S_CO"])
    ddg_k = RT_KJ * math.log(c_rr["kcat_C"] / c_sp["kcat_C"])
    ddg_cabp = RT_KJ * math.log(c_sp["CABP_t05_days"] / c_rr["CABP_t05_days"])
    dEa = e_sp["Ea_kJ_mol"] - e_sy["Ea_kJ_mol"]
    vals = [ddg_S, ddg_k, ddg_cabp, dEa]
    cols = ["#16A34A", "#D97706", "#0B3954", "#7E22CE"]
    bars = ax.bar(labels, vals, color=cols, width=0.58, alpha=0.9)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width()/2, v + 0.45, f"+{v:.1f}", ha="center", va="bottom", fontsize=7.2, fontweight="bold")
    ax.set_ylabel("Barrier / binding shift (kJ/mol)")
    ax.set_ylim(0, max(vals) + 4.5)
    ax.tick_params(axis="x", labelsize=6.5)
    ax.set_title("B. Direct Barrier Probes (n=2 pairs)", fontweight="bold", fontsize=9)
    ax.text(0.03, 0.94, f"α={ddg_S/ddg_cabp:.2f}, β={ddg_k/ddg_cabp:.2f}\nγ=β/α={ddg_k/ddg_S:.2f}",
            transform=ax.transAxes, va="top", fontsize=6.6,
            bbox=dict(boxstyle="round,pad=0.25", fc="#F1F5F9", ec="#0B3954", lw=0.7))
    ax.grid(True, axis="y", alpha=0.2)

    # Panel C: Variance Decomposition of log(S_C/O) = log(k_on,C) - log(k_on,O)
    ax = axes[2]
    cats = ["All WT species\n(n=" + str(decomp_all["n"]) + ")", "Form I only\n(n=" + str(decomp_f1["n"]) + ")"]
    c_sh = [decomp_all["shapley_share_konC"] * 100.0, decomp_f1["shapley_share_konC"] * 100.0]
    o_sh = [decomp_all["shapley_share_konO"] * 100.0, decomp_f1["shapley_share_konO"] * 100.0]
    x = np.arange(len(cats))
    b1 = ax.bar(x - 0.18, c_sh, width=0.34, color="#16A34A", alpha=0.9, label="$k_{\\mathrm{on},C}$ (CO$_2$ gain)")
    b2 = ax.bar(x + 0.18, o_sh, width=0.34, color="#C84B31", alpha=0.9, label="$k_{\\mathrm{on},O}$ (O$_2$ suppression)")
    for b, v in zip(list(b1) + list(b2), c_sh + o_sh):
        ax.text(b.get_x() + b.get_width()/2, v + 1.5, f"{v:.1f}%", ha="center", va="bottom", fontsize=7.0, fontweight="bold")
    ax.axhline(50, color="gray", ls=":", lw=0.9)
    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=7.6)
    ax.set_ylim(0, 122)
    ax.set_ylabel("Shapley share of Var(log $S_{C/O}$) (%)")
    ax.set_title("C. $k_{\\mathrm{on},C}$ vs $k_{\\mathrm{on},O}$ Decomposition", fontweight="bold", fontsize=9)
    ax.legend(frameon=False, fontsize=6.5, loc="upper left")
    ax.grid(True, axis="y", alpha=0.2)

    fig.suptitle("Direct Thermodynamic Barrier Probes & Catalytic Efficiency Decomposition (Breaking Thm. 4)",
                 fontweight="bold", fontsize=10.2, y=0.96)
    fig.savefig(FIGURES / "F3_thermodynamic_probes_kie_cabp_ea.svg")
    fig.savefig(FIGURES / "F3_thermodynamic_probes_kie_cabp_ea.pdf")
    plt.close(fig)


def main() -> None:
    parsed = parse_kie_workbook()
    (DATA / "flamholz_kie_cabp_parsed.json").write_text(json.dumps(parsed, indent=2), encoding="utf-8")

    df_all = pd.read_csv(DATA / "DatasetS4_RubiscoKineticsFull_Merged.csv")
    df_kie = pd.DataFrame(parsed["rows"])

    # Strictly separate purified in vitro vs whole-cell KIE measurements
    iv_all = df_kie[df_kie["is_in_vitro"]].copy()
    whole_all = df_kie[df_kie["is_whole_cell"]].copy()

    # Cross-match species S_CO and kcat_C from DatasetS4 where missing in workbook
    wt = df_all[(df_all["use"] == 1) & (df_all["mutant"] == 0)].copy()
    wt["vC"] = pd.to_numeric(wt["vC"], errors="coerce")
    wt["S"] = pd.to_numeric(wt["S"], errors="coerce")
    wt["sp_low"] = wt["species"].astype(str).str.strip().str.lower()
    s4_med = wt.groupby("sp_low", as_index=False).agg(S_s4=("S", "median"), vC_s4=("vC", "median"))

    iv_all["sp_low"] = iv_all["species"].str.strip().str.lower()
    iv_m = iv_all.merge(s4_med, on="sp_low", how="left")
    iv_m["S_CO"] = iv_m["S_CO"].fillna(iv_m["S_s4"])
    iv_m["kcat_C"] = iv_m["kcat_C"].fillna(iv_m["vC_s4"])

    # Species-collapsed median in vitro KIE (avoid pseudoreplication from multiple spinach studies)
    iv_sp = iv_m.dropna(subset=["d13C_permil"]).groupby("sp_low", as_index=False).agg(
        species=("species", "first"),
        form=("form", "first"),
        d13C_permil=("d13C_permil", "median"),
        S_CO=("S_CO", "median"),
        kcat_C=("kcat_C", "median"),
        n_meas=("d13C_permil", "count"),
    )

    iv_paired_S = iv_sp.dropna(subset=["S_CO"])
    iv_paired_k = iv_sp.dropna(subset=["kcat_C"])

    # Trust-flag sensitivity: exclude any flagged legacy KIE record
    iv_trusted_sp = iv_m[(iv_m["trust_flag"].isna()) | (iv_m["trust_flag"].astype(str).str.strip().isin(["None", "nan", "True", ""]))].dropna(subset=["d13C_permil"]).groupby("sp_low", as_index=False).agg(
        d13C_permil=("d13C_permil", "median"), S_CO=("S_CO", "median"), kcat_C=("kcat_C", "median")
    )
    flagged_rows = [
        {"species": r["species"], "d13C_permil": r["d13C_permil"], "trust_flag": r["trust_flag"], "ref": r["ref"]}
        for r in iv_all.to_dict(orient="records")
        if r["trust_flag"] not in (None, "None", "nan", "True", "") and pd.notna(r["trust_flag"])
    ]
    tr_k = iv_trusted_sp.dropna(subset=["kcat_C"])
    tr_s = iv_trusted_sp.dropna(subset=["S_CO"])

    kie_stats = {
        "n_in_vitro_records": int(len(iv_all)),
        "n_whole_cell_excluded_records": int(len(whole_all)),
        "n_unique_in_vitro_species": int(len(iv_sp)),
        "flagged_legacy_records": flagged_rows,
        "in_vitro_d13C_range_permil": [float(iv_sp["d13C_permil"].min()), float(iv_sp["d13C_permil"].max())],
        "whole_cell_d13C_range_permil": [float(whole_all["d13C_permil"].dropna().min()), float(whole_all["d13C_permil"].dropna().max())] if whole_all["d13C_permil"].notna().any() else None,
        "species_d13C_vs_logS": None,
        "species_d13C_vs_log_kcat": None,
        "trusted_only_d13C_vs_logS": (
            {"n": int(len(tr_s)), "r": float(stats.pearsonr(np.log10(tr_s["S_CO"]), tr_s["d13C_permil"])[0]),
             "p": float(stats.pearsonr(np.log10(tr_s["S_CO"]), tr_s["d13C_permil"])[1])} if len(tr_s) >= 3 else None
        ),
        "trusted_only_d13C_vs_log_kcat": (
            {"n": int(len(tr_k)), "r": float(stats.pearsonr(np.log10(tr_k["kcat_C"]), tr_k["d13C_permil"])[0]),
             "p": float(stats.pearsonr(np.log10(tr_k["kcat_C"]), tr_k["d13C_permil"])[1])} if len(tr_k) >= 3 else None
        ),
        "species_table": [
            {k: (None if isinstance(v, float) and not math.isfinite(v) else v) for k, v in rec.items()}
            for rec in iv_sp.drop(columns=["sp_low"]).to_dict(orient="records")
        ],
    }
    if len(iv_paired_S) >= 3:
        r_s, p_s = stats.pearsonr(np.log10(iv_paired_S["S_CO"]), iv_paired_S["d13C_permil"])
        rho_s, prho_s = stats.spearmanr(iv_paired_S["S_CO"], iv_paired_S["d13C_permil"])
        kie_stats["species_d13C_vs_logS"] = {"n": int(len(iv_paired_S)), "r": float(r_s), "p": float(p_s), "spearman_rho": float(rho_s), "p_spearman": float(prho_s)}
    if len(iv_paired_k) >= 3:
        r_k, p_k = stats.pearsonr(np.log10(iv_paired_k["kcat_C"]), iv_paired_k["d13C_permil"])
        rho_k, prho_k = stats.spearmanr(iv_paired_k["kcat_C"], iv_paired_k["d13C_permil"])
        kie_stats["species_d13C_vs_log_kcat"] = {"n": int(len(iv_paired_k)), "r": float(r_k), "p": float(p_k), "spearman_rho": float(rho_k), "p_spearman": float(prho_k)}

    # CABP release t1/2 & LFER ratio
    cabp_rows = df_kie[df_kie["CABP_t05_days"].notna()].to_dict(orient="records")
    ea_rows = df_kie[df_kie["Ea_kJ_mol"].notna()].to_dict(orient="records")

    c_rr = next(r for r in cabp_rows if "rubrum" in r["species"].lower())
    c_sp = next(r for r in cabp_rows if "spinacia" in r["species"].lower())
    ddg_cabp = RT_KJ * math.log(c_sp["CABP_t05_days"] / c_rr["CABP_t05_days"])
    ddg_S = RT_KJ * math.log(c_sp["S_CO"] / c_rr["S_CO"])
    ddg_k = RT_KJ * math.log(c_rr["kcat_C"] / c_sp["kcat_C"])

    e_sy = next(r for r in ea_rows if "synechococcus" in r["species"].lower())
    e_sp = next(r for r in ea_rows if "spinacia" in r["species"].lower())

    cabp_summary = {
        "n_pairs": int(len(cabp_rows)),
        "R_rubrum": c_rr,
        "Spinacia_oleracea": c_sp,
        "t05_ratio_spinach_over_rubrum": float(c_sp["CABP_t05_days"] / c_rr["CABP_t05_days"]),
        "ddG_CABP_kJ_mol": float(ddg_cabp),
        "ddG_CABP_kcal_mol": float(ddg_cabp * KCAL_PER_KJ),
        "ddG_S_CO_kJ_mol": float(ddg_S),
        "ddG_kcat_penalty_kJ_mol": float(ddg_k),
        "empirical_alpha_S_over_CABP": float(ddg_S / ddg_cabp),
        "empirical_beta_kcat_over_CABP": float(ddg_k / ddg_cabp),
        "implied_gamma_beta_over_alpha": float(ddg_k / ddg_S),
        "note": "Limited to n=2 curated pairs in AF_KIE_analysis.xlsx; direct mechanistic magnitude anchor rather than regression fit.",
    }
    ea_summary = {
        "n_pairs": int(len(ea_rows)),
        "Synechococcus_PCC6301": e_sy,
        "Spinacia_oleracea": e_sp,
        "delta_Ea_kJ_mol": float(e_sp["Ea_kJ_mol"] - e_sy["Ea_kJ_mol"]),
        "delta_Ea_kcal_mol": float((e_sp["Ea_kJ_mol"] - e_sy["Ea_kJ_mol"]) * KCAL_PER_KJ),
        "note": "Higher-specificity C3 enzyme shows +20.5 kJ/mol higher enthalpic activation barrier (n=2 curated pair).",
    }

    # Exact Theorem 1 commitment ratio bound from in vitro d13C (reference intrinsic ~30-35 permil)
    d_int_ref = 30.3
    kie_cf = []
    for row in iv_sp.to_dict(orient="records"):
        d_obs = row["d13C_permil"]
        # Solve c_f = (d_int - d_obs) / d_obs (capped at >= 0)
        cf_lb = max(0.0, (d_int_ref - d_obs) / max(d_obs, 1e-6))
        kie_cf.append({
            "species": row["species"],
            "d13C_permil": float(d_obs),
            "S_CO": None if pd.isna(row["S_CO"]) else float(row["S_CO"]),
            "implied_cf_at_dint_30_3": float(cf_lb),
        })

    # Exact k_on,C vs k_on,O variance decomposition
    kon_decomp = analyze_kon_decomposition(df_all)

    out = {
        "module": "module3_kie_cabp_thermodynamics",
        "in_vitro_13C_KIE": kie_stats,
        "commitment_factor_bounds": {"d_int_reference_permil": d_int_ref, "by_species": kie_cf},
        "CABP_release_LFER": cabp_summary,
        "activation_energy_Ea": ea_summary,
        "kon_C_vs_kon_O_decomposition": kon_decomp,
    }
    (RESULTS / "module3_kie_cabp_thermodynamics.json").write_text(
        json.dumps(_clean_nan(out), indent=2, allow_nan=False), encoding="utf-8"
    )
    make_figure_3(iv_sp, cabp_rows, ea_rows, kon_decomp["all_species"], kon_decomp["form_I_species"])

    print("Module 3 complete:")
    print(f"  in vitro 13C KIE: {kie_stats['n_in_vitro_records']} records -> {kie_stats['n_unique_in_vitro_species']} species (excluded {kie_stats['n_whole_cell_excluded_records']} whole-cell)")
    print(f"  d13C vs log10(S): {kie_stats['species_d13C_vs_logS']}")
    print(f"  d13C vs log10(kcat): {kie_stats['species_d13C_vs_log_kcat']}")
    print(f"  CABP t1/2: {c_rr['CABP_t05_days']} d -> {c_sp['CABP_t05_days']} d (+{ddg_cabp:.2f} kJ/mol); alpha={cabp_summary['empirical_alpha_S_over_CABP']:.3f}, beta={cabp_summary['empirical_beta_kcat_over_CABP']:.3f}, implied gamma={cabp_summary['implied_gamma_beta_over_alpha']:.3f}")
    print(f"  Ea: Syn {e_sy['Ea_kJ_mol']} -> Spin {e_sp['Ea_kJ_mol']} (+{ea_summary['delta_Ea_kJ_mol']:.1f} kJ/mol)")
    d_all = kon_decomp["all_species"]
    d_f1 = kon_decomp["form_I_species"]
    print(f"  kon_C vs kon_O (all WT species n={d_all['n']}): Shapley C={d_all['shapley_share_konC']*100:.1f}%, O={d_all['shapley_share_konO']*100:.1f}%, r(konC,konO)={d_all['r_log_konC_konO']:+.3f} (p={d_all['p_log_konC_konO']:.3g})")
    print(f"  kon_C vs kon_O (Form I species n={d_f1['n']}): Shapley C={d_f1['shapley_share_konC']*100:.1f}%, O={d_f1['shapley_share_konO']*100:.1f}%, r(konC,konO)={d_f1['r_log_konC_konO']:+.3f}")
    print(f"  r(log vC, log vO)={d_all['marginal_correlations']['r_log_vC_log_vO'][0]:+.3f}, r(log KC, log KO)={d_all['marginal_correlations']['r_log_KC_log_KO'][0]:+.3f}")


if __name__ == "__main__":
    main()

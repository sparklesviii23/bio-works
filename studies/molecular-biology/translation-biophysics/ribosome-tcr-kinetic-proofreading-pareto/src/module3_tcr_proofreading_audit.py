#!/usr/bin/env python3
"""
Module 3 — Multi-Receptor T-Cell Receptor Kinetic Proofreading Audit.

Live-fetches and audits:
  1. Pettmann et al. (2021 eLife, 10.7554/eLife.67092):
     - elife-67092-fig3-data1-v2.csv (all published TCR alpha fits)
     - elife-67092-fig6-data1-v2.csv (multi-receptor family alpha fits: Cytokine, RTK, GPCR, CAR)
     - elife-67092-fig1-data2-v2.csv & fig1-data3-v2.csv (1G4 & A6 SPR KD)
     - elife-67092-fig2-data1-v2.zip & fig4-data1-v2.zip (raw paired dose-response curves)
  2. Tischer & Weiner (2019 eLife, 10.7554/eLife.42498):
     - elife-42498-fig4-data1-v2.xlsx (optogenetic LOV2-TCR half-life tuning)

Tests Theorems 4, 5, 6, and 8 directly against zero-leakage public datasets.

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module3_tcr_proofreading_audit.json
"""

import io
import json
import math
import os
import subprocess
import zipfile
import numpy as np
import pandas as pd
from scipy import optimize, stats

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CACHE_ELIFE = os.path.join(STUDY_DIR, ".cache_data", "elife")
OUT_DIR = os.path.join(STUDY_DIR, "results")
os.makedirs(CACHE_ELIFE, exist_ok=True)
os.makedirs(OUT_DIR, exist_ok=True)

DELTA_MU_ATP_KBT = 20.0  # Physiological cytosolic Delta_mu_ATP / (k_B T)


def _clean_nan(obj):
    if isinstance(obj, dict):
        return {str(k): _clean_nan(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [_clean_nan(v) for v in obj]
    if isinstance(obj, (float, np.floating)):
        v = float(obj)
        if not math.isfinite(v):
            return None
        return v
    if isinstance(obj, (int, np.integer)):
        return int(obj)
    if isinstance(obj, (bool, np.bool_)):
        return bool(obj)
    return obj


def _dl(url, path):
    if os.path.exists(path) and os.path.getsize(path) > 100:
        return True
    r = subprocess.run(["curl", "-sfL", "--max-time", "45", "-o", path, url], capture_output=True, text=True)
    return r.returncode == 0 and os.path.exists(path) and os.path.getsize(path) > 100


def _hill_ec50(conc, resp):
    """Fit 4-parameter / 3-parameter sigmoid to extract EC50 cleanly."""
    mask = np.isfinite(conc) & np.isfinite(resp) & (conc > 0)
    x, y = conc[mask], resp[mask]
    if len(x) < 4:
        return None
    y_max = float(np.max(y))
    y_min = float(np.min(y))
    if y_max - y_min < 8.0:  # insufficient dynamic range for reliable EC50
        return None
    logx = np.log10(x)

    def fn(lx, lo, hi, lec50, n):
        return lo + (hi - lo) / (1.0 + 10.0 ** (n * (lec50 - lx)))

    try:
        popt, _ = optimize.curve_fit(
            fn, logx, y,
            p0=[y_min, y_max, float(np.median(logx)), 1.0],
            bounds=([-10.0, max(5.0, y_max * 0.5), float(np.min(logx)) - 2.0, 0.2], [50.0, max(120.0, y_max * 1.5), float(np.max(logx)) + 2.0, 5.0]),
            maxfev=5000,
        )
        ec50 = 10.0 ** popt[2]
        # Require EC50 within reasonable extrapolation range of tested concentrations
        if not (np.min(x) * 0.05 <= ec50 <= np.max(x) * 20.0):
            return None
        return float(ec50)
    except Exception:
        return None


def _fit_power_law_vs_eq_null(kd_vals, ec50_vals, n_boot=2000, seed=42):
    """Compare free-alpha KPR power law vs fixed alpha=1 equilibrium null (delta AIC)."""
    lx = np.log(np.asarray(kd_vals, dtype=float))
    ly = np.log(np.asarray(ec50_vals, dtype=float))
    n = len(lx)
    reg = stats.linregress(lx, ly)
    alpha = float(reg.slope)
    intercept = float(reg.intercept)
    pred_kpr = intercept + alpha * lx
    rss_kpr = float(np.sum((ly - pred_kpr) ** 2))
    aic_kpr = n * math.log(max(rss_kpr / n, 1e-12)) + 2 * 2  # intercept + alpha

    # Equilibrium null: alpha == 1 fixed, optimize intercept only
    c_eq = float(np.mean(ly - lx))
    pred_eq = c_eq + lx
    rss_eq = float(np.sum((ly - pred_eq) ** 2))
    aic_eq = n * math.log(max(rss_eq / n, 1e-12)) + 2 * 1  # intercept only

    # Bootstrap CI on alpha
    rng = np.random.default_rng(seed)
    alphas = []
    for _ in range(n_boot):
        idx = rng.integers(0, n, size=n)
        if np.std(lx[idx]) < 1e-9:
            continue
        r = stats.linregress(lx[idx], ly[idx])
        if math.isfinite(r.slope):
            alphas.append(float(r.slope))
    alphas = np.asarray(alphas)
    return {
        "n_pairs": int(n),
        "alpha": alpha,
        "alpha_se": float(reg.stderr),
        "alpha_boot_median": float(np.median(alphas)),
        "alpha_ci95_low": float(np.percentile(alphas, 2.5)),
        "alpha_ci95_high": float(np.percentile(alphas, 97.5)),
        "intercept": intercept,
        "r_squared": float(reg.rvalue ** 2),
        "p_value_vs_zero": float(reg.pvalue),
        "delta_aic_kpr_minus_eq": float(aic_kpr - aic_eq),
        "implied_N_eff_min": float(max(0.0, alpha - 1.0)),  # Theorem 4 lower bound: N >= alpha - 1
        "one_sided_p_alpha_gt_1": float(np.mean(alphas <= 1.0)),
    }


def parse_pettmann_fig3_and_fig6():
    f3_path = os.path.join(CACHE_ELIFE, "elife-67092-fig3-data1-v2.csv")
    f6_path = os.path.join(CACHE_ELIFE, "elife-67092-fig6-data1-v2.csv")
    assert _dl("https://cdn.elifesciences.org/articles/67092/elife-67092-fig3-data1-v2.csv", f3_path)
    assert _dl("https://cdn.elifesciences.org/articles/67092/elife-67092-fig6-data1-v2.csv", f6_path)

    df3 = pd.read_csv(f3_path, header=1, encoding="utf-8-sig")
    df3["Power_num"] = pd.to_numeric(df3["Power"], errors="coerce")
    df3["n_num"] = pd.to_numeric(df3["n"], errors="coerce")
    df3["R2_num"] = pd.to_numeric(df3["R squared"], errors="coerce")
    df3["signf_clean"] = df3["signf"].astype(str).str.strip().str.lower()

    # Separate powered significant fits vs underpowered/degenerate (n <= 3 or "Perfect line")
    df3["is_perfect_line"] = df3["Std Error"].astype(str).str.contains("Perfect", case=False, na=False)
    df3["powered_sig"] = (df3["signf_clean"] == "sig") & (df3["n_num"] >= 4) & df3["Power_num"].notna() & (~df3["is_perfect_line"])
    df3["underpowered_or_ns"] = ~df3["powered_sig"]

    sig3 = df3[df3["powered_sig"]].copy()
    under3 = df3[df3["underpowered_or_ns"]].copy()
    classic_oti_deg = df3[(df3["TCR clone"].astype(str).str.contains("OT1", case=False, na=False)) & (df3["n_num"] <= 3)]

    def summ(arr):
        a = np.asarray(arr, dtype=float)
        a = a[np.isfinite(a)]
        if len(a) == 0:
            return {"n": 0}
        return {
            "n": int(len(a)),
            "median": float(np.median(a)),
            "iqr_low": float(np.percentile(a, 25)),
            "iqr_high": float(np.percentile(a, 75)),
            "mean": float(np.mean(a)),
            "min": float(np.min(a)),
            "max": float(np.max(a)),
        }

    # Stratifications on powered significant TCRs (Theorem 8 coreceptor/species/assay test)
    strat = {}
    for col in ["Coreceptor", "Species", "Type", "Assay"]:
        strat[col] = {}
        groups = {}
        for val, sub in sig3.groupby(col):
            vals = sub["Power_num"].dropna().to_numpy()
            if len(vals) >= 2:
                strat[col][str(val)] = summ(vals)
                groups[str(val)] = vals
        if len(groups) == 2:
            k1, k2 = list(groups.keys())
            u_stat, p_val = stats.mannwhitneyu(groups[k1], groups[k2], alternative="two-sided")
            strat[col]["mannwhitney_test"] = {
                "group_a": k1, "group_b": k2, "U": float(u_stat), "p_value": float(p_val)
            }

    # Multi-receptor family comparison (fig6)
    df6 = pd.read_csv(f6_path, encoding="utf-8-sig")
    df6["Power_num"] = pd.to_numeric(df6["Power"], errors="coerce")
    df6["n_num"] = pd.to_numeric(df6["n"], errors="coerce")
    df6["signf_clean"] = df6["signf."].astype(str).str.strip().str.lower()
    df6_sig = df6[(df6["signf_clean"] == "sig") & df6["Power_num"].notna()].copy()

    families = {"TCR (powered sig, Fig 3)": summ(sig3["Power_num"].to_numpy())}
    tcr_arr = sig3["Power_num"].to_numpy(dtype=float)
    family_tests = {}
    for fam, sub in df6_sig.groupby("Family"):
        vals = sub["Power_num"].to_numpy(dtype=float)
        families[str(fam)] = summ(vals)
        if len(vals) >= 2:
            u_stat, p_val = stats.mannwhitneyu(tcr_arr, vals, alternative="two-sided")
            family_tests[str(fam)] = {"U_vs_TCR": float(u_stat), "p_value_vs_TCR": float(p_val), "n": int(len(vals))}

    # Fraction of powered TCRs strictly > 1.0 vs non-TCR families
    frac_tcr_gt1 = float(np.mean(tcr_arr > 1.0))
    nontcr_arr = df6_sig["Power_num"].to_numpy(dtype=float)
    frac_nontcr_gt1 = float(np.mean(nontcr_arr > 1.0))

    return {
        "fig3_total_rows": int(len(df3)),
        "fig3_powered_sig_rows": int(len(sig3)),
        "fig3_underpowered_or_ns_rows": int(len(under3)),
        "fig3_classic_OT1_n_le_3": summ(classic_oti_deg["Power_num"].dropna().to_numpy()),
        "fig3_powered_sig_summary": summ(tcr_arr),
        "fig3_powered_sig_frac_alpha_gt_1": frac_tcr_gt1,
        "fig3_underpowered_summary": summ(under3["Power_num"].dropna().to_numpy()),
        "fig3_stratifications": strat,
        "fig6_total_rows": int(len(df6)),
        "fig6_sig_rows": int(len(df6_sig)),
        "fig6_nontcr_sig_frac_alpha_gt_1": frac_nontcr_gt1,
        "families_powered_sig": families,
        "mannwhitney_tcr_vs_family": family_tests,
        "fig3_powered_sig_values": [float(v) for v in tcr_arr],
        "fig6_family_points": [
            {"family": str(r["Family"]), "receptor": str(r["Receptor"]), "alpha": float(r["Power_num"]), "n": int(r["n_num"]) if pd.notna(r["n_num"]) else None}
            for _, r in df6_sig.iterrows()
        ],
    }


def parse_1g4_and_a6_raw_curves():
    """Fit raw EC50 curves from Pettmann fig2-data1.zip & fig4-data1.zip and pair with SPR KD."""
    kd1_path = os.path.join(CACHE_ELIFE, "elife-67092-fig1-data2-v2.csv")
    kd2_path = os.path.join(CACHE_ELIFE, "elife-67092-fig1-data3-v2.csv")
    z2_path = os.path.join(CACHE_ELIFE, "elife-67092-fig2-data1-v2.zip")
    z4_path = os.path.join(CACHE_ELIFE, "elife-67092-fig4-data1-v2.zip")
    assert _dl("https://cdn.elifesciences.org/articles/67092/elife-67092-fig1-data2-v2.csv", kd1_path)
    assert _dl("https://cdn.elifesciences.org/articles/67092/elife-67092-fig1-data3-v2.csv", kd2_path)
    assert _dl("https://cdn.elifesciences.org/articles/67092/elife-67092-fig2-data1-v2.zip", z2_path)
    assert _dl("https://cdn.elifesciences.org/articles/67092/elife-67092-fig4-data1-v2.zip", z4_path)

    df_kd_1g4 = pd.read_csv(kd1_path, header=1, encoding="utf-8-sig")
    kd_1g4 = {}
    for _, r in df_kd_1g4.iterrows():
        short = str(r["Name"]).replace("NYE ", "").strip()
        val = pd.to_numeric(r.iloc[2], errors="coerce")  # Bmax fitted KD (uM)
        if pd.notna(val):
            kd_1g4[short] = float(val)

    df_kd_a6 = pd.read_csv(kd2_path, header=1, encoding="utf-8-sig")
    kd_a6 = {}
    for _, r in df_kd_a6.iterrows():
        short = str(r["Name"]).replace("Tax ", "").strip()
        val = pd.to_numeric(r.iloc[2], errors="coerce")
        if pd.notna(val):
            kd_a6[short] = float(val)

    def extract_zip_panel(zpath, folder_substr, kd_map, file_filter=None):
        ec50_by_pep = {}
        with zipfile.ZipFile(zpath) as z:
            for nm in z.namelist():
                if not nm.endswith(".csv") or nm.startswith("__MACOSX"):
                    continue
                if folder_substr not in nm:
                    continue
                if file_filter and file_filter not in nm:
                    continue
                txt = z.read(nm).decode("utf-8-sig", errors="replace")
                df = pd.read_csv(io.StringIO(txt))
                conc = pd.to_numeric(df.iloc[:, 0], errors="coerce").to_numpy(dtype=float)
                # Normalize nM-unit files (max conc >= 500) to uM so all replicates share the same unit!
                finite_c = conc[np.isfinite(conc) & (conc > 0)]
                if len(finite_c) > 0 and float(np.max(finite_c)) >= 500.0:
                    conc = conc / 1000.0
                for col in df.columns[1:]:
                    pep = str(col).replace("Tax ", "").replace("NYE ", "").strip()
                    if pep not in kd_map:
                        continue
                    resp = pd.to_numeric(df[col], errors="coerce").to_numpy(dtype=float)
                    ec = _hill_ec50(conc, resp)
                    if ec is not None:
                        ec50_by_pep.setdefault(pep, []).append(ec)
        pts = []
        for pep, vals in ec50_by_pep.items():
            pts.append({
                "peptide": pep,
                "KD_uM": kd_map[pep],
                "EC50_geom_mean": float(np.exp(np.mean(np.log(vals)))),
                "n_replicates": int(len(vals)),
            })
        pts.sort(key=lambda d: d["KD_uM"])
        return pts

    panels = {
        "1G4_blasts_U87": extract_zip_panel(z2_path, "1G4 blasts and U87", kd_1g4),
        "1G4_memory_DC": extract_zip_panel(z2_path, "1G4 memory and DC", kd_1g4),
        "1G4_naive_DC": extract_zip_panel(z2_path, "1G4 naive and DC", kd_1g4),
        "A6_blasts_U87": extract_zip_panel(z2_path, "A6 blasts and U87", kd_a6),
        "1G4_plate_pMHC_only": extract_zip_panel(z4_path, "1G4 blasts and plate", kd_1g4, "pMHC.csv"),
        "1G4_plate_plus_CD58": extract_zip_panel(z4_path, "1G4 blasts and plate", kd_1g4, "+CD58.csv"),
        "1G4_plate_plus_ICAM1": extract_zip_panel(z4_path, "1G4 blasts and plate", kd_1g4, "+ICAM1.csv"),
    }

    fits = {}
    for name, pts in panels.items():
        if len(pts) >= 4:
            fit = _fit_power_law_vs_eq_null([p["KD_uM"] for p in pts], [p["EC50_geom_mean"] for p in pts])
            fits[name] = {"fit": fit, "points": pts}
        else:
            fits[name] = {"fit": None, "points": pts}

    # Test Theorem 8 explicitly: CD58 / ICAM-1 adhesion ligands shift intercept (-ln kappa) vs pMHC-only
    adhesion_shift = {}
    base_pts = {p["peptide"]: p["EC50_geom_mean"] for p in panels["1G4_plate_pMHC_only"]}
    for cond in ["1G4_plate_plus_CD58", "1G4_plate_plus_ICAM1"]:
        shared = [p for p in panels[cond] if p["peptide"] in base_pts]
        if shared:
            ratios = [math.log(base_pts[p["peptide"]] / p["EC50_geom_mean"]) for p in shared]
            d_alpha = None
            if fits[cond]["fit"] and fits["1G4_plate_pMHC_only"]["fit"]:
                d_alpha = fits[cond]["fit"]["alpha"] - fits["1G4_plate_pMHC_only"]["fit"]["alpha"]
            adhesion_shift[cond] = {
                "n_shared_peptides": len(shared),
                "mean_ln_potency_gain": float(np.mean(ratios)),
                "fold_potency_gain": float(math.exp(np.mean(ratios))),
                "delta_alpha_vs_pMHC_only": d_alpha,
            }

    return {"kd_1g4_uM": kd_1g4, "kd_a6_uM": kd_a6, "panels": fits, "adhesion_shift_theorem8": adhesion_shift}


def parse_tischer2019_optogenetic():
    """Parse Tischer & Weiner 2019 eLife (42498) single-cell optogenetic LOV2-TCR half-life data."""
    xlsx = os.path.join(CACHE_ELIFE, "elife-42498-fig4-data1-v2.xlsx")
    assert _dl("https://cdn.elifesciences.org/articles/42498/elife-42498-fig4-data1-v2.xlsx", xlsx)
    df = pd.read_excel(xlsx, sheet_name="DAG normalized to sat", header=2)

    # Collect all 3 datasets: cols (1,2,3), (5,6,7), (9,10,11)
    records = []
    for ds_idx, (c_hl, c_occ, c_dag) in enumerate([(1, 2, 3), (5, 6, 7), (9, 10, 11)], start=1):
        sub = df.iloc[:, [c_hl, c_occ, c_dag]].copy()
        sub.columns = ["half_life_s", "occupancy", "dag_norm"]
        for _, r in sub.iterrows():
            hl = pd.to_numeric(r["half_life_s"], errors="coerce")
            occ = pd.to_numeric(r["occupancy"], errors="coerce")
            dag = pd.to_numeric(r["dag_norm"], errors="coerce")
            if pd.notna(hl) and pd.notna(dag) and hl > 0:
                records.append({"dataset": ds_idx, "half_life_s": float(hl), "occupancy": float(occ) if pd.notna(occ) else None, "dag_norm": float(dag)})

    rdf = pd.DataFrame(records)
    # Bin by half-life to compute clean median DAG response curves
    bins = np.quantile(rdf["half_life_s"], np.linspace(0.0, 1.0, 9))
    bins = np.unique(bins)
    rdf["bin"] = pd.cut(rdf["half_life_s"], bins=bins, include_lowest=True)
    grouped = rdf.groupby("bin", observed=True).agg(
        hl_median=("half_life_s", "median"),
        dag_mean=("dag_norm", "mean"),
        dag_median=("dag_norm", "median"),
        dag_sem=("dag_norm", lambda s: float(np.std(s, ddof=1) / math.sqrt(len(s)))),
        n=("dag_norm", "count"),
    ).reset_index()

    # Fit Hill / proofreading half-life response on binned means: DAG = A * tau^N / (tau_half^N + tau^N)
    x = grouped["hl_median"].to_numpy(dtype=float)
    y = grouped["dag_mean"].to_numpy(dtype=float)
    try:
        popt, pcov = optimize.curve_fit(
            lambda t, A, t50, n: A * (t ** n) / (t50 ** n + t ** n),
            x, y, p0=[float(np.max(y)), float(np.median(x)), 2.5],
            bounds=([0.05, 0.2, 0.1], [2.0, 50.0, 10.0]),
            maxfev=5000,
        )
        A_fit, t50_fit, N_opto = float(popt[0]), float(popt[1]), float(popt[2])
        N_opto_se = float(math.sqrt(pcov[2, 2])) if np.isfinite(pcov[2, 2]) else None
        # Compare against N=1 equilibrium null (delta AIC)
        pred_kpr = A_fit * (x ** N_opto) / (t50_fit ** N_opto + x ** N_opto)
        rss_kpr = float(np.sum((y - pred_kpr) ** 2))
        popt1, _ = optimize.curve_fit(
            lambda t, A, t50: A * t / (t50 + t),
            x, y, p0=[float(np.max(y)), float(np.median(x))],
            bounds=([0.05, 0.2], [2.0, 50.0]), maxfev=5000,
        )
        pred_eq = popt1[0] * x / (popt1[1] + x)
        rss_eq = float(np.sum((y - pred_eq) ** 2))
        m = len(x)
        delta_aic = (m * math.log(max(rss_kpr / m, 1e-12)) + 6) - (m * math.log(max(rss_eq / m, 1e-12)) + 4)
    except Exception:
        A_fit, t50_fit, N_opto, N_opto_se, delta_aic = None, None, None, None, None

    rho, p_val = stats.spearmanr(rdf["half_life_s"], rdf["dag_norm"])
    return {
        "source_id": "Tischer & Weiner 2019 eLife (10.7554/eLife.42498)",
        "n_single_cells": int(len(rdf)),
        "spearman_rho_single_cell": float(rho),
        "spearman_p_single_cell": float(p_val),
        "half_life_range_s": [float(rdf["half_life_s"].min()), float(rdf["half_life_s"].max())],
        "hill_fit_N_opto": N_opto,
        "hill_fit_N_opto_se": N_opto_se,
        "hill_fit_tau50_s": t50_fit,
        "hill_fit_A": A_fit,
        "delta_aic_kpr_vs_N1_eq": delta_aic,
        "binned_curve": [
            {"hl_median_s": float(r["hl_median"]), "dag_mean": float(r["dag_mean"]), "dag_sem": float(r["dag_sem"]), "n": int(r["n"])}
            for _, r in grouped.iterrows()
        ],
    }


def compute_theorem5_pareto_nstar():
    """Project typical human TCR parameters (koff_R=0.1 s^-1, kp=0.33 s^-1, rho=10) onto Theorem 5."""
    koff_R = 0.1
    kp = 0.33  # typical ~3 s phosphorylation step time (Pettmann 2021)
    rho = 10.0  # 10-fold self/foreign unbinding ratio
    x = koff_R / kp
    Ns = np.arange(0, 9, dtype=float)
    rows = []
    for n in Ns:
        D = rho * ((1.0 + rho * x) / (1.0 + x)) ** n
        P = (1.0 + x) ** n
        tau = n / (kp * (1.0 + x))
        phi = P - 1.0
        # total phosphorylations per triggered complex (Theorem 6)
        phi_tot = 0.0 if n == 0 else ((1.0 + x) / x) * ((1.0 + x) ** n - 1.0)
        E_kpr = 0.0 if n == 0 else math.log(D / rho) / (n * DELTA_MU_ATP_KBT)
        rows.append({
            "N": int(n),
            "D_specificity": float(D),
            "P_sensitivity_penalty": float(P),
            "tau_delay_s": float(tau),
            "futile_ratio": float(phi),
            "total_phos_per_signal": float(phi_tot),
            "E_KPR_efficiency": float(E_kpr),
        })
    # Optimal N* for sensitivity ceiling P_max = 3.0 and delay ceiling tau_max = 10.0 s
    N_sens = math.log(3.0) / math.log(1.0 + x)
    N_delay = 10.0 * kp * (1.0 + x)
    return {
        "koff_R_s": koff_R, "kp_s": kp, "x_ratio": x, "rho_self_foreign": rho,
        "P_max_constraint": 3.0, "tau_max_s_constraint": 10.0,
        "N_star_sensitivity": N_sens, "N_star_delay": N_delay, "N_star_joint": min(N_sens, N_delay),
        "sweep": rows,
    }


def main():
    multirec = parse_pettmann_fig3_and_fig6()
    raw_curves = parse_1g4_and_a6_raw_curves()
    opto = parse_tischer2019_optogenetic()
    pareto_nstar = compute_theorem5_pareto_nstar()

    out = {
        "module": "module3_tcr_proofreading_audit",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA] + [CONDITIONAL MATH]",
        "pettmann2021_multireceptor": multirec,
        "pettmann2021_raw_1g4_a6": raw_curves,
        "tischer2019_optogenetic": opto,
        "theorem5_pareto_nstar": pareto_nstar,
    }
    clean = _clean_nan(out)
    out_path = os.path.join(OUT_DIR, "module3_tcr_proofreading_audit.json")
    with open(out_path, "w", encoding="utf-8") as fh:
        json.dump(clean, fh, indent=2, allow_nan=False)
    print(f"OK: Module 3 saved -> {out_path}")
    print(f"  Fig3 TCRs: total={multirec['fig3_total_rows']}, powered_sig={multirec['fig3_powered_sig_rows']} (median alpha={multirec['fig3_powered_sig_summary']['median']:.2f}), classic OT1 n<=3 median={multirec['fig3_classic_OT1_n_le_3'].get('median')}")
    print(f"  Multi-receptor families: { {k: (v['n'], round(v['median'], 2)) for k, v in multirec['families_powered_sig'].items()} }")
    for k, v in raw_curves["panels"].items():
        if v["fit"]:
            f = v["fit"]
            print(f"  Raw panel {k}: n={f['n_pairs']}, alpha={f['alpha']:.2f} [{f['alpha_ci95_low']:.2f}, {f['alpha_ci95_high']:.2f}], dAIC={f['delta_aic_kpr_minus_eq']:.2f}")
    print(f"  Tischer2019 opto: n={opto['n_single_cells']} cells, rho={opto['spearman_rho_single_cell']:.3f}, N_opto={opto['hill_fit_N_opto']}")


if __name__ == "__main__":
    main()

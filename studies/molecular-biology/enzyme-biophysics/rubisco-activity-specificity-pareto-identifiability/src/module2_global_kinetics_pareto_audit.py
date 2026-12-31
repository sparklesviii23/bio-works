#!/usr/bin/env python3
"""Module 2: Global Rubisco kinetics atlas, rival Pareto model comparison,
within-clade niche decomposition, stochastic upper envelope, and post-2019 check.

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
import pandas as pd
from scipy import optimize, stats

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
RESULTS = ROOT / "results"
FIGURES = ROOT / "figures"

RT_KJ = 8.314462618e-3 * 298.15  # 2.478957 kJ/mol at 25 C
KCAL_PER_KJ = 1.0 / 4.184


def map_clade(row: pd.Series) -> str:
    iso = str(row.get("isoform", "")).strip()
    var = str(row.get("variant", "")).strip()
    tax = str(row.get("taxonomy", "")).strip()
    if iso == "2":
        return "Form II"
    if iso == "3":
        return "Form III"
    if iso in ("2_3", "2/3"):
        return "Form II/III"
    if iso == "1":
        if "C3" in tax:
            return "Form IB: C3 plants"
        if "C4" in tax or "CAM" in tax:
            return "Form IB: C4/CAM plants"
        if "Cyano" in tax:
            return "Form IB: Cyanobacteria"
        if "Green" in tax:
            return "Form IB: Green algae"
        if "Red" in tax or var == "D":
            return "Form ID: Red algae/diatoms"
        if var in ("A", "C"):
            return "Form IA/IC: Bacteria"
        return "Form I: Other"
    return "Other"


def ccm_group(clade: str) -> str:
    if clade in ("Form IB: C3 plants",):
        return "No CCM (C3)"
    if clade in ("Form IB: C4/CAM plants", "Form IB: Cyanobacteria", "Form IB: Green algae", "Form ID: Red algae/diatoms", "Form IA/IC: Bacteria"):
        return "CCM / variable"
    return "Anaerobic / microaerobic"


def aic_bic(sse: float, n: int, k: int) -> tuple[float, float]:
    rss = max(sse, 1e-18)
    ll_term = n * math.log(rss / n)
    aic = ll_term + 2.0 * k
    bic = ll_term + k * math.log(n)
    return float(aic), float(bic)


def fit_four_models(df: pd.DataFrame, label: str) -> dict:
    """Compare M0 constant, M1 Savir power law, M2 Thm.2 saturating ceiling, M3 clade+within-slope."""
    x = np.log10(df["S"].to_numpy(dtype=float))
    y = np.log10(df["vC"].to_numpy(dtype=float))
    S = df["S"].to_numpy(dtype=float)
    clades = df["clade"].to_numpy()
    n = len(y)

    # M0: constant null
    y0 = np.full_like(y, y.mean())
    sse0 = float(np.sum((y - y0) ** 2))
    aic0, bic0 = aic_bic(sse0, n, 1)

    # M1: Savir pure power law: log10(vC) = a - gamma * log10(S)
    slope1, intercept1, r1, p1, se1 = stats.linregress(x, y)
    y1 = intercept1 + slope1 * x
    sse1 = float(np.sum((y - y1) ** 2))
    aic1, bic1 = aic_bic(sse1, n, 2)
    r2_1 = 1.0 - sse1 / sse0

    # M2: Theorem 2 saturating ceiling in log10 space:
    # log10(vC) = log10(k_ceil) - log10(1 + (S / S_star)^gamma)
    def m2_pred(params, S_arr):
        log_kc, log_Sstar, gamma = params
        return log_kc - np.log10(1.0 + (S_arr / (10.0 ** log_Sstar)) ** gamma)

    def m2_loss(params):
        return np.sum((y - m2_pred(params, S)) ** 2)

    best_m2 = None
    for lk in [0.9, 1.15, 1.35, 1.6]:
        for ls in [0.5, 1.0, 1.4, 1.8]:
            for g in [0.4, 0.7, 1.0, 1.4]:
                res = optimize.minimize(
                    m2_loss,
                    [lk, ls, g],
                    bounds=[(0.3, 2.5), (-0.5, 3.0), (0.05, 4.0)],
                    method="L-BFGS-B",
                )
                if best_m2 is None or res.fun < best_m2.fun:
                    best_m2 = res
    p2 = best_m2.x
    sse2 = float(best_m2.fun)
    aic2, bic2 = aic_bic(sse2, n, 3)
    r2_2 = 1.0 - sse2 / sse0

    # M3: Clade fixed intercepts + common within-clade slope gamma_within
    uniq_clades = sorted(set(clades))
    X3 = np.zeros((n, len(uniq_clades) + 1), dtype=float)
    for i, c in enumerate(uniq_clades):
        X3[:, i] = (clades == c).astype(float)
    X3[:, -1] = x
    beta3, *_ = np.linalg.lstsq(X3, y, rcond=None)
    y3 = X3 @ beta3
    sse3 = float(np.sum((y - y3) ** 2))
    k3 = len(uniq_clades) + 1
    aic3, bic3 = aic_bic(sse3, n, k3)
    r2_3 = 1.0 - sse3 / sse0
    gamma_within = float(-beta3[-1])

    # Clade-only model (M3_null: zero slope)
    X3n = X3[:, :-1]
    beta3n, *_ = np.linalg.lstsq(X3n, y, rcond=None)
    sse3n = float(np.sum((y - X3n @ beta3n) ** 2))
    aic3n, bic3n = aic_bic(sse3n, n, len(uniq_clades))
    r2_3n = 1.0 - sse3n / sse0

    # Partial F-test for adding common within-clade slope on top of clade intercepts
    df1 = 1
    df2 = n - k3
    F_within = ((sse3n - sse3) / df1) / (sse3 / df2) if sse3 > 0 else 0.0
    p_within = float(stats.f.sf(F_within, df1, df2))

    # Leave-one-clade-out CV MSE for M1 vs M2 (clades with >= 4 rows)
    loco_m1, loco_m2, loco_clades = [], [], []
    for c in uniq_clades:
        mask_val = clades == c
        if mask_val.sum() < 4:
            continue
        mask_tr = ~mask_val
        s_l, i_l, *_ = stats.linregress(x[mask_tr], y[mask_tr])
        mse1_c = float(np.mean((y[mask_val] - (i_l + s_l * x[mask_val])) ** 2))
        best_cv = None
        S_tr, y_tr = S[mask_tr], y[mask_tr]
        for lk in [1.0, 1.35]:
            for ls in [0.8, 1.4]:
                for g in [0.6, 1.0]:
                    res = optimize.minimize(
                        lambda p: np.sum((y_tr - m2_pred(p, S_tr)) ** 2),
                        [lk, ls, g],
                        bounds=[(0.3, 2.5), (-0.5, 3.0), (0.05, 4.0)],
                        method="L-BFGS-B",
                    )
                    if best_cv is None or res.fun < best_cv.fun:
                        best_cv = res
        mse2_c = float(np.mean((y[mask_val] - m2_pred(best_cv.x, S[mask_val])) ** 2))
        loco_m1.append(mse1_c)
        loco_m2.append(mse2_c)
        loco_clades.append(c)

    # Fit Savir on Form I only for comparison
    is_f1 = np.array([str(c).startswith("Form I") for c in clades])
    f1_slope, f1_int, f1_r, f1_p, _ = stats.linregress(x[is_f1], y[is_f1])

    # Within-clade regressions (each clade with n >= 5)
    within = {}
    for c in uniq_clades:
        sub = df[df["clade"] == c]
        if len(sub) >= 5:
            sx = np.log10(sub["S"].to_numpy(dtype=float))
            sy = np.log10(sub["vC"].to_numpy(dtype=float))
            sl, ic, rval, pval, se = stats.linregress(sx, sy)
            rho, p_rho = stats.spearmanr(sx, sy)
            within[c] = {
                "n": int(len(sub)),
                "gamma_slope": float(-sl),
                "se": float(se),
                "r": float(rval),
                "p_pearson": float(pval),
                "spearman_rho": float(rho),
                "p_spearman": float(p_rho),
                "S_range": [float(sub["S"].min()), float(sub["S"].max())],
                "vC_range": [float(sub["vC"].min()), float(sub["vC"].max())],
            }

    return {
        "label": label,
        "n": int(n),
        "n_clades": int(len(uniq_clades)),
        "M0_constant": {"sse": sse0, "aic": aic0, "bic": bic0, "r2": 0.0},
        "M1_savir_powerlaw": {
            "intercept": float(intercept1),
            "gamma": float(-slope1),
            "se_gamma": float(se1),
            "r": float(r1),
            "p": float(p1),
            "sse": sse1, "aic": aic1, "bic": bic1, "r2": float(r2_1),
            "spearman_rho": float(stats.spearmanr(x, y)[0]),
            "spearman_p": float(stats.spearmanr(x, y)[1]),
        },
        "M2_theorem2_saturating": {
            "k_ceil": float(10.0 ** p2[0]),
            "S_star": float(10.0 ** p2[1]),
            "gamma": float(p2[2]),
            "sse": sse2, "aic": aic2, "bic": bic2, "r2": float(r2_2),
            "delta_aic_vs_M1": float(aic2 - aic1),
            "delta_bic_vs_M1": float(bic2 - bic1),
        },
        "M3_clade_only": {
            "k_params": len(uniq_clades),
            "sse": sse3n, "aic": aic3n, "bic": bic3n, "r2": float(r2_3n),
        },
        "M3_clade_plus_within_slope": {
            "k_params": int(k3),
            "gamma_within": gamma_within,
            "sse": sse3, "aic": aic3, "bic": bic3, "r2": float(r2_3),
            "delta_aic_vs_M1": float(aic3 - aic1),
            "delta_aic_vs_M2": float(aic3 - aic2),
            "delta_aic_vs_clade_only": float(aic3 - aic3n),
            "partial_F_within_slope": float(F_within),
            "partial_p_within_slope": p_within,
        },
        "Form_I_only_powerlaw": {
            "n": int(is_f1.sum()),
            "intercept": float(f1_int),
            "gamma": float(-f1_slope),
            "r": float(f1_r),
            "p": float(f1_p),
        },
        "loco_cv": {
            "clades": loco_clades,
            "M1_mean_mse": float(np.mean(loco_m1)),
            "M2_mean_mse": float(np.mean(loco_m2)),
            "M1_mse_by_clade": {c: float(v) for c, v in zip(loco_clades, loco_m1)},
            "M2_mse_by_clade": {c: float(v) for c, v in zip(loco_clades, loco_m2)},
        },
        "within_clade_regressions": within,
    }


def quantile_pinball(resid: np.ndarray, tau: float) -> float:
    return float(np.sum(np.where(resid >= 0, tau * resid, (tau - 1.0) * resid)))


def fit_quantile_frontiers(df: pd.DataFrame, S_gp: float, k_maize: float, n_boot: int = 1000) -> dict:
    """Fit 90th & 95th percentile linear power-law & Thm 2 saturating upper envelopes."""
    S = df["S"].to_numpy(dtype=float)
    x = np.log10(S)
    y = np.log10(df["vC"].to_numpy(dtype=float))

    def fit_q_lin(xs, ys, tau):
        res = optimize.minimize(
            lambda p: quantile_pinball(ys - (p[0] + p[1] * xs), tau),
            [1.3, -0.5],
            method="Nelder-Mead",
            options={"maxiter": 4000},
        )
        return res.x  # [intercept, slope]

    def fit_q_thm2(Ss, ys, tau):
        best = None
        for lk in [1.1, 1.4, 1.6]:
            for ls in [0.9, 1.3, 1.7]:
                for g in [0.5, 0.85, 1.2]:
                    res = optimize.minimize(
                        lambda p: quantile_pinball(
                            ys - (p[0] - np.log10(1.0 + (Ss / (10.0 ** p[1])) ** p[2])), tau
                        ),
                        [lk, ls, g],
                        bounds=[(0.5, 2.3), (-0.2, 2.8), (0.1, 3.0)],
                        method="L-BFGS-B",
                    )
                    if best is None or res.fun < best.fun:
                        best = res
        return best.x

    out = {}
    rng = np.random.default_rng(2026)
    for tau in [0.90, 0.95]:
        p_lin = fit_q_lin(x, y, tau)
        p_t2 = fit_q_thm2(S, y, tau)
        k_lin_gp = float(10.0 ** (p_lin[0] + p_lin[1] * math.log10(S_gp)))
        k_t2_gp = float(10.0 ** (p_t2[0] - math.log10(1.0 + (S_gp / (10.0 ** p_t2[1])) ** p_t2[2])))

        # Bootstrap linear 90/95th envelope (1000 resamples) for exact 5-95% CI
        boot_k_gp = []
        boot_g = []
        n = len(x)
        for _ in range(n_boot):
            idx = rng.integers(0, n, size=n)
            pb = fit_q_lin(x[idx], y[idx], tau)
            boot_g.append(float(-pb[1]))
            boot_k_gp.append(float(10.0 ** (pb[0] + pb[1] * math.log10(S_gp))))
        boot_k_gp = np.array(boot_k_gp)
        boot_g = np.array(boot_g)

        ddg_excess_lin = RT_KJ * math.log(k_maize / k_lin_gp)
        ddg_excess_t2 = RT_KJ * math.log(k_maize / k_t2_gp)
        ddg_boot = RT_KJ * np.log(k_maize / boot_k_gp)

        # Evaluate GWS1B post-2019 (S~10, kcat=22.0 corrected & 25.8 McDonald 2025)
        k_lin_gws = float(10.0 ** (p_lin[0] + p_lin[1] * math.log10(10.0)))
        k_t2_gws = float(10.0 ** (p_t2[0] - math.log10(1.0 + (10.0 / (10.0 ** p_t2[1])) ** p_t2[2])))

        out[f"q{int(tau*100)}"] = {
            "linear_powerlaw": {
                "intercept": float(p_lin[0]),
                "gamma": float(-p_lin[1]),
                "gamma_boot_p05_p95": [float(np.quantile(boot_g, 0.05)), float(np.quantile(boot_g, 0.95))],
                "pred_kcat_at_S_Gp": k_lin_gp,
                "pred_kcat_at_S_Gp_boot_p05_p95": [float(np.quantile(boot_k_gp, 0.05)), float(np.quantile(boot_k_gp, 0.95))],
                "maize_over_frontier_ratio": float(k_maize / k_lin_gp),
                "ddG_excess_kJ_mol": float(ddg_excess_lin),
                "ddG_excess_kcal_mol": float(ddg_excess_lin * KCAL_PER_KJ),
                "ddG_excess_boot_p05_p95_kJ": [float(np.quantile(ddg_boot, 0.05)), float(np.quantile(ddg_boot, 0.95))],
                "pred_kcat_at_S10_GWS1B": k_lin_gws,
            },
            "theorem2_saturating": {
                "k_ceil": float(10.0 ** p_t2[0]),
                "S_star": float(10.0 ** p_t2[1]),
                "gamma": float(p_t2[2]),
                "pred_kcat_at_S_Gp": k_t2_gp,
                "maize_over_frontier_ratio": float(k_maize / k_t2_gp),
                "ddG_excess_kJ_mol": float(ddg_excess_t2),
                "ddG_excess_kcal_mol": float(ddg_excess_t2 * KCAL_PER_KJ),
                "pred_kcat_at_S10_GWS1B": k_t2_gws,
            },
        }
    return out


def pareto_nondominated(df: pd.DataFrame) -> list[dict]:
    """Identify all empirical non-dominated (S_C/O, kcat_C) species points."""
    pts = df[["species", "clade", "S", "vC"]].copy().reset_index(drop=True)
    nd = []
    for i, r in pts.iterrows():
        dominated = ((pts["S"] >= r["S"]) & (pts["vC"] >= r["vC"]) &
                     ((pts["S"] > r["S"]) | (pts["vC"] > r["vC"]))).any()
        if not dominated:
            nd.append({
                "species": str(r["species"]),
                "clade": str(r["clade"]),
                "S": float(r["S"]),
                "kcat_C": float(r["vC"]),
            })
    nd.sort(key=lambda d: d["S"])
    return nd


def make_figure_2(df_sp: pd.DataFrame, fit_sp: dict, q_sp: dict, nd: list[dict],
                  S_gp: float, k_maize: float, S_maize: float, k_gp: float) -> None:
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 8.2,
        "axes.spines.top": False,
        "axes.spines.right": False,
    })
    fig, axes = plt.subplots(1, 3, figsize=(11.8, 3.85), dpi=200)
    fig.subplots_adjust(wspace=0.42, left=0.06, right=0.985, top=0.82, bottom=0.18)

    palette = {
        "Form ID: Red algae/diatoms": "#9333EA",
        "Form IB: C3 plants": "#16A34A",
        "Form IB: C4/CAM plants": "#D97706",
        "Form IB: Green algae": "#0D9488",
        "Form IB: Cyanobacteria": "#0284C7",
        "Form IA/IC: Bacteria": "#4F46E5",
        "Form II": "#DC2626",
        "Form III": "#64748B",
        "Form II/III": "#334155",
    }

    # Panel A: Global Pareto Landscape (species-collapsed medians)
    ax = axes[0]
    for cl, grp in df_sp.groupby("clade"):
        ax.scatter(grp["S"], grp["vC"], s=24, alpha=0.78, color=palette.get(cl, "#555555"),
                   edgecolors="white", linewidths=0.3, label=cl.replace("Form ", "F"))
    # Pareto step/curve
    ax.plot([d["S"] for d in nd], [d["kcat_C"] for d in nd], color="black", lw=1.0, ls=":", alpha=0.7, label="Empirical Pareto")
    # Curves
    Sg = np.logspace(0.0, 2.5, 250)
    m1 = fit_sp["M1_savir_powerlaw"]
    ax.plot(Sg, 10.0 ** (m1["intercept"] - m1["gamma"] * np.log10(Sg)),
            color="#374151", ls="--", lw=1.5, label=f"Savir OLS (γ={m1['gamma']:.2f})")
    q95_t2 = q_sp["q95"]["theorem2_saturating"]
    ax.plot(Sg, q95_t2["k_ceil"] / (1.0 + (Sg / q95_t2["S_star"]) ** q95_t2["gamma"]),
            color="#0B3954", lw=2.0, label="Thm. 2 q95 ceiling")
    # External post-2019 GWS1B (Davidi 2020 corrected 22.0 & McDonald 2025 25.8)
    ax.scatter([10.0], [25.8], marker="^", s=70, color="#B91C1C", edgecolors="black", zorder=6, label="GWS1B (2025)")
    # Millennium Problem #4 target star
    ax.scatter([S_gp], [k_maize], marker="*", s=160, color="#FACC15", edgecolors="black", lw=0.9, zorder=7, label="Millennium #4 target")
    ax.scatter([S_gp], [k_gp], marker="D", s=45, color="#9333EA", edgecolors="black", zorder=6)
    ax.scatter([S_maize], [k_maize], marker="D", s=45, color="#D97706", edgecolors="black", zorder=6)
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlim(0.9, 320)
    ax.set_ylim(0.35, 38)
    ax.set_xlabel("Specificity $S_{C/O}$")
    ax.set_ylabel("Turnover $k_{\\mathrm{cat},C}$ (s$^{-1}$)")
    ax.set_title("A. Species-Level Pareto Frontier", fontweight="bold", fontsize=9)
    ax.legend(frameon=False, fontsize=5.3, loc="lower left", ncol=2, handletextpad=0.3, columnspacing=0.6)
    ax.grid(True, which="major", alpha=0.18)

    # Panel B: Within-Clade Slope Decomposition (Theorem 4 test!)
    ax = axes[1]
    wc = fit_sp["within_clade_regressions"]
    order = sorted(wc.keys(), key=lambda c: wc[c]["gamma_slope"], reverse=True)
    y_pos = np.arange(len(order))
    gammas = [wc[c]["gamma_slope"] for c in order]
    errs = [1.96 * wc[c]["se"] for c in order]
    cols = [palette.get(c, "#555555") for c in order]
    ax.barh(y_pos, gammas, xerr=errs, color=cols, alpha=0.88, height=0.6, error_kw={"elinewidth": 1.1, "capsize": 3})
    ax.axvline(0.0, color="black", lw=0.9)
    ax.axvline(m1["gamma"], color="#DC2626", ls="--", lw=1.3, label=f"Global γ={m1['gamma']:.2f}")
    ax.axvline(fit_sp["M3_clade_plus_within_slope"]["gamma_within"], color="#0B3954", ls="-.", lw=1.3,
               label=f"Pooled within γ={fit_sp['M3_clade_plus_within_slope']['gamma_within']:.2f}")
    ax.set_yticks(y_pos)
    short_cl = {
        "Form IB: C3 plants": "F1B: C3",
        "Form IB: C4/CAM plants": "F1B: C4/CAM",
        "Form IB: Cyanobacteria": "F1B: Cyano",
        "Form ID: Red algae/diatoms": "F1D: Red",
    }
    ax.set_yticklabels([f"{short_cl.get(c, c.replace('Form ','F'))} (n={wc[c]['n']})" for c in order], fontsize=6.8)
    ax.invert_yaxis()
    ax.set_xlabel("Trade-off slope $\\gamma = -d\\log k_{\\mathrm{cat}}/d\\log S$")
    ax.set_title("B. Global vs Within-Clade Slopes", fontweight="bold", fontsize=9)
    ax.legend(frameon=False, fontsize=6.4, loc="lower right")
    ax.grid(True, axis="x", alpha=0.2)

    # Panel C: Model Comparison ΔAIC relative to M1 Savir power law
    ax = axes[2]
    aic_ref = fit_sp["M1_savir_powerlaw"]["aic"]
    models = ["M0\nConst.", "M1\nSavir PL", "M2\nThm.2", "M3₀\nClade", "M3₁\nClade+γ"]
    daics = [
        fit_sp["M0_constant"]["aic"] - aic_ref,
        0.0,
        fit_sp["M2_theorem2_saturating"]["aic"] - aic_ref,
        fit_sp["M3_clade_only"]["aic"] - aic_ref,
        fit_sp["M3_clade_plus_within_slope"]["aic"] - aic_ref,
    ]
    bar_cols = ["#94A3B8", "#64748B", "#0B3954", "#D97706", "#16A34A"]
    bars = ax.bar(models, daics, color=bar_cols, width=0.58, alpha=0.9)
    ax.axhline(0.0, color="black", lw=0.9)
    ax.set_ylabel("$\\Delta$AIC relative to Savir M1 (lower = better)")
    ax.set_title("C. Rival Model AIC (Species-Level)", fontweight="bold", fontsize=9)
    for b, v in zip(bars, daics):
        va = "bottom" if v >= 0 else "top"
        off = 1.5 if v >= 0 else -1.5
        ax.text(b.get_x() + b.get_width()/2, v + off, f"{v:+.1f}", ha="center", va=va, fontsize=6.8, fontweight="bold")
    ax.set_ylim(min(daics) - 18, max(daics) + 20)
    ax.tick_params(axis="x", labelsize=6.8)
    ax.grid(True, axis="y", alpha=0.2)

    fig.suptitle(f"Global Rubisco Kinetics Atlas (n={fit_sp['n']} WT species): Frontier Shape, Clade Structure & Model Selection",
                 fontweight="bold", fontsize=10.3, y=0.96)
    fig.savefig(FIGURES / "F2_global_kinetics_pareto_and_clade_decomposition.svg")
    fig.savefig(FIGURES / "F2_global_kinetics_pareto_and_clade_decomposition.pdf")
    plt.close(fig)


def main() -> None:
    df_all = pd.read_csv(DATA / "DatasetS4_RubiscoKineticsFull_Merged.csv")
    df_s2 = pd.read_csv(DATA / "DatasetS2_RubiscoKinetics_Merged.csv")
    df_br = pd.read_csv(DATA / "DatasetS3_BRENDA_Kinetics.csv", encoding="latin-1")

    # Audit benchmark species
    gp_rows = df_all[(df_all["species"].str.contains("Galdieria partita", case=False, na=False)) & (df_all["use"] == 1)]
    gs_rows = df_all[(df_all["species"].str.contains("Galdieria sulfuraria", case=False, na=False)) & (df_all["use"] == 1)]
    zm_rows = df_all[(df_all["species"].str.contains("Zea mays", case=False, na=False)) & (df_all["use"] == 1)]

    S_gp = float(gp_rows["S"].median())
    k_gp = float(gp_rows["vC"].median())
    k_maize = float(zm_rows["vC"].dropna().median())
    S_maize = float(zm_rows["S"].dropna().median())
    k_maize_all = [float(x) for x in zm_rows["vC"].dropna().tolist()]
    S_maize_all = [float(x) for x in zm_rows["S"].dropna().tolist()]

    # Filter wild-type QC records strictly at 25.0 C with finite (vC, S)
    wt = df_all[(df_all["use"] == 1) & (df_all["mutant"] == 0)].copy()
    wt["vC"] = pd.to_numeric(wt["vC"], errors="coerce")
    wt["S"] = pd.to_numeric(wt["S"], errors="coerce")
    wt["KC"] = pd.to_numeric(wt["KC"], errors="coerce")
    wt["KO"] = pd.to_numeric(wt["KO"], errors="coerce")
    wt["vO"] = pd.to_numeric(wt["vO"], errors="coerce")
    wt["temp_C"] = pd.to_numeric(wt["temp_C"], errors="coerce")
    wt["clade"] = wt.apply(map_clade, axis=1)
    wt["ccm"] = wt["clade"].apply(ccm_group)

    df_rec_all_temp = wt.dropna(subset=["vC", "S"]).copy()
    df_rec_all_temp = df_rec_all_temp[(df_rec_all_temp["vC"] > 0) & (df_rec_all_temp["S"] > 0)].copy()
    excluded_non25 = df_rec_all_temp[df_rec_all_temp["temp_C"] != 25.0][
        ["species", "isoform", "temp_C", "vC", "S", "short_ref"]
    ].to_dict(orient="records")
    df_rec = df_rec_all_temp[df_rec_all_temp["temp_C"] == 25.0].copy()

    # Clean species name (strip trailing whitespace)
    df_rec["species_clean"] = df_rec["species"].astype(str).str.strip()
    df_sp = (
        df_rec.groupby("species_clean", as_index=False)
        .agg(vC=("vC", "median"), S=("S", "median"), KC=("KC", "median"),
             KO=("KO", "median"), clade=("clade", lambda s: s.mode().iloc[0]),
             n_records=("vC", "count"))
        .rename(columns={"species_clean": "species"})
    )

    # Strict binomial species-collapse sensitivity check (strip cultivar/strain suffixes)
    import re as _re
    def _binomial(s: str) -> str:
        s = _re.sub(r"\s*\([^)]*\)", "", s).strip()
        toks = s.split()
        if len(toks) >= 2 and toks[1].lower() not in ("sp.", "cv.", "var.", "subsp.", "ii", "i"):
            return f"{toks[0]} {toks[1]}"
        return " ".join(toks[:2]) if len(toks) >= 2 else s
    df_rec_b = df_rec.copy()
    df_rec_b["binom"] = df_rec_b["species_clean"].apply(_binomial)
    df_binom = (
        df_rec_b.groupby("binom", as_index=False)
        .agg(vC=("vC", "median"), S=("S", "median"), clade=("clade", lambda s: s.mode().iloc[0]))
        .rename(columns={"binom": "species"})
    )
    fit_binom = fit_four_models(df_binom, "strict_binomial_25C_WT")

    fit_rec = fit_four_models(df_rec, "record_level_QC_WT")
    fit_sp = fit_four_models(df_sp, "species_median_QC_WT")

    q_rec = fit_quantile_frontiers(df_rec, S_gp, k_maize, n_boot=1000)
    q_sp = fit_quantile_frontiers(df_sp, S_gp, k_maize, n_boot=1000)
    nd_sp = pareto_nondominated(df_sp)

    # Exact Theorem 5 gaps using curated DatasetS4 targets
    gap_from_gp_kJ = RT_KJ * math.log(k_maize / k_gp)
    gap_from_zm_kJ = RT_KJ * math.log(S_gp / S_maize)
    gap_from_gws_kJ = RT_KJ * math.log(S_gp / 10.0)

    # BRENDA context (DatasetS3)
    br_kcat = pd.to_numeric(df_br.get("kcat", pd.Series(dtype=float)), errors="coerce").dropna()
    br_kcat = br_kcat[br_kcat > 0]
    brenda_ctx = {
        "n_brenda_rows": int(len(df_br)),
        "n_valid_kcat": int(len(br_kcat)),
        "median_enzyme_kcat_s1": float(br_kcat.median()) if len(br_kcat) else None,
        "rubisco_median_kcat_s1": float(df_sp["vC"].median()),
        "rubisco_percentile_in_brenda": float(np.mean(br_kcat <= df_sp["vC"].median()) * 100.0) if len(br_kcat) else None,
    }

    # Check post-2019 GWS1B (Davidi 2020 corrected kcat ~22.0 / McDonald 2025 25.8 at S~10)
    gws_check = {
        "source": "Davidi 2020 (EMBO J, 2x dilution note PMC7507306) & McDonald 2025 (PNAS PMC12260525)",
        "reported_kcat_C_2025": 25.8,
        "reported_S_CO_approx": 10.0,
        "savir_species_pred_at_S10": float(10.0 ** (fit_sp["M1_savir_powerlaw"]["intercept"] - fit_sp["M1_savir_powerlaw"]["gamma"] * math.log10(10.0))),
        "thm2_species_pred_at_S10": float(
            fit_sp["M2_theorem2_saturating"]["k_ceil"] /
            (1.0 + (10.0 / fit_sp["M2_theorem2_saturating"]["S_star"]) ** fit_sp["M2_theorem2_saturating"]["gamma"])
        ),
        "formI_only_pred_at_S10": float(10.0 ** (fit_sp["Form_I_only_powerlaw"]["intercept"] - fit_sp["Form_I_only_powerlaw"]["gamma"] * math.log10(10.0))),
    }

    out = {
        "module": "module2_global_kinetics_pareto",
        "dataset_counts": {
            "total_S4_rows": int(len(df_all)),
            "qc_use1_rows": int((df_all["use"] == 1).sum()),
            "mutant_rows_total": int((df_all["mutant"] == 1).sum()),
            "wt_paired_vC_S_records_25C": int(len(df_rec)),
            "wt_paired_vC_S_records": int(len(df_rec)),
            "wt_paired_vC_S_species": int(len(df_sp)),
            "wt_strict_binomial_species": int(len(df_binom)),
            "excluded_non_25C_count": int(len(excluded_non25)),
            "excluded_non_25C": excluded_non25,
            "S2_merged_rows": int(len(df_s2)),
            "clade_counts_species": {k: int(v) for k, v in df_sp["clade"].value_counts().items()},
        },
        "benchmarks": {
            "Galdieria_partita": {"S_CO": S_gp, "kcat_C": k_gp, "n_rows": int(len(gp_rows))},
            "Galdieria_sulfuraria": {"S_CO": float(gs_rows["S"].median()), "kcat_C": float(gs_rows["vC"].median()), "n_rows": int(len(gs_rows))},
            "Zea_mays": {
                "S_CO_median": S_maize, "kcat_C_median": k_maize,
                "kcat_C_values": k_maize_all, "S_CO_values": S_maize_all,
                "n_rows": int(len(zm_rows)),
            },
            "target_millennium4": {"S_CO": S_gp, "kcat_C": k_maize},
            "ddG_gap_from_Gp_kJ": float(gap_from_gp_kJ),
            "ddG_gap_from_Gp_kcal": float(gap_from_gp_kJ * KCAL_PER_KJ),
            "ddG_gap_from_Zm_kJ": float(gap_from_zm_kJ),
            "ddG_gap_from_Zm_kcal": float(gap_from_zm_kJ * KCAL_PER_KJ),
            "ddG_gap_from_GWS1B_kJ": float(gap_from_gws_kJ),
        },
        "models_record_level": fit_rec,
        "models_species_level": fit_sp,
        "models_strict_binomial_sensitivity": fit_binom,
        "quantile_frontiers_record_level": q_rec,
        "quantile_frontiers_species_level": q_sp,
        "pareto_nondominated_species": nd_sp,
        "post2019_GWS1B_check": gws_check,
        "brenda_context": brenda_ctx,
        "species_table_top": [
            {k: (None if isinstance(v, float) and not math.isfinite(v) else v) for k, v in rec.items()}
            for rec in df_sp.sort_values("S", ascending=False).head(12).to_dict(orient="records")
        ],
    }
    def _clean_nan(obj):
        if isinstance(obj, dict):
            return {k: _clean_nan(v) for k, v in obj.items()}
        if isinstance(obj, list):
            return [_clean_nan(v) for v in obj]
        if isinstance(obj, float) and not math.isfinite(obj):
            return None
        return obj

    (RESULTS / "module2_global_kinetics_pareto.json").write_text(
        json.dumps(_clean_nan(out), indent=2, allow_nan=False), encoding="utf-8"
    )
    make_figure_2(df_sp, fit_sp, q_sp, nd_sp, S_gp, k_maize, S_maize, k_gp)

    print("Module 2 complete:")
    print(f"  Records={len(df_rec)}, Species={len(df_sp)}, Gp=({S_gp}, {k_gp}), Zm=({S_maize}, {k_maize})")
    print(f"  Species M1 Savir: gamma={fit_sp['M1_savir_powerlaw']['gamma']:.3f}, r={fit_sp['M1_savir_powerlaw']['r']:.3f}, AIC={fit_sp['M1_savir_powerlaw']['aic']:.2f}")
    print(f"  Species M2 Thm2:  k_ceil={fit_sp['M2_theorem2_saturating']['k_ceil']:.2f}, S*={fit_sp['M2_theorem2_saturating']['S_star']:.2f}, gamma={fit_sp['M2_theorem2_saturating']['gamma']:.3f}, dAIC={fit_sp['M2_theorem2_saturating']['delta_aic_vs_M1']:+.2f}")
    print(f"  Species M3 clade+slope: gamma_within={fit_sp['M3_clade_plus_within_slope']['gamma_within']:.3f}, partial_p={fit_sp['M3_clade_plus_within_slope']['partial_p_within_slope']:.2e}, dAIC_vs_M1={fit_sp['M3_clade_plus_within_slope']['delta_aic_vs_M1']:+.2f}, dAIC_vs_clade0={fit_sp['M3_clade_plus_within_slope']['delta_aic_vs_clade_only']:+.2f}")
    print(f"  q95 species frontier at S={S_gp}: lin={q_sp['q95']['linear_powerlaw']['pred_kcat_at_S_Gp']:.2f} s^-1 (excess={q_sp['q95']['linear_powerlaw']['ddG_excess_kJ_mol']:.2f} kJ/mol); Thm2={q_sp['q95']['theorem2_saturating']['pred_kcat_at_S_Gp']:.2f} s^-1 (excess={q_sp['q95']['theorem2_saturating']['ddG_excess_kJ_mol']:.2f} kJ/mol)")
    print(f"  Post-2019 GWS1B (25.8 at S~10): Savir={gws_check['savir_species_pred_at_S10']:.2f}, Thm2={gws_check['thm2_species_pred_at_S10']:.2f}, FormI_only={gws_check['formI_only_pred_at_S10']:.2f}")
    print("  Within-clade slopes (species):")
    for c, v in fit_sp["within_clade_regressions"].items():
        print(f"    {c:28s} n={v['n']:3d} gamma={v['gamma_slope']:+.3f} (se={v['se']:.3f}) r={v['r']:+.3f} p={v['p_pearson']:.3g}")


if __name__ == "__main__":
    main()

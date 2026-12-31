"""Module 1: Discovery calibration and freezing of competing gamma-secretase AAO clocks.

Calibrates exclusively on Cohort 1 (Liu et al. 2023, PMC9464800 Table 1, HEK293 PS1/PS2 dKO).
ZERO access to Petit 2022, PSEN2, Sun 2017, Pillai, or Human CSF datasets.
Outputs:
  - results/module1_frozen_psen1_clock.json (strictly frozen parameters for Module 2)
  - results/module1_discovery_diagnostics.json
  - figures/F1_discovery_processivity_clock.{svg,pdf}
"""

from __future__ import annotations

from typing import Dict, List, Tuple

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import optimize, stats

from src.common import (
    DATA,
    PALETTE,
    RESULTS,
    read_json,
    regression_metrics,
    safe_pearson,
    safe_spearman,
    save_fig,
    setup_mpl,
    write_json,
)


def _fit_ols(x: np.ndarray, y: np.ndarray) -> Dict[str, object]:
    n = len(x)
    xm, ym = float(np.mean(x)), float(np.mean(y))
    sxx = float(np.sum((x - xm) ** 2))
    slope = float(np.sum((x - xm) * (y - ym)) / sxx) if sxx > 0 else 0.0
    intercept = ym - slope * xm
    pred = intercept + slope * x
    resid = y - pred
    sse = float(np.sum(resid ** 2))
    sst = float(np.sum((y - ym) ** 2))
    r2 = float(1.0 - sse / sst) if sst > 0 else 0.0
    adj_r2 = float(1.0 - (1.0 - r2) * (n - 1) / max(n - 2, 1))
    sigma2 = sse / max(n, 1)
    k = 3  # intercept, slope, sigma^2
    aic = float(n * np.log(max(sigma2, 1e-12)) + 2.0 * k)
    bic = float(n * np.log(max(sigma2, 1e-12)) + k * np.log(n))
    resid_sd = float(np.sqrt(sse / max(n - 2, 1)))
    se_slope = float(resid_sd / np.sqrt(max(sxx, 1e-12)))
    t_stat = slope / se_slope if se_slope > 0 else 0.0
    p_slope = float(2.0 * stats.t.sf(abs(t_stat), df=max(n - 2, 1)))
    # Closed-form LOOCV hat-matrix leverage
    h = 1.0 / n + ((x - xm) ** 2) / max(sxx, 1e-12)
    loo_err = resid / np.maximum(1.0 - h, 1e-6)
    loo_mae = float(np.mean(np.abs(loo_err)))
    loo_rmse = float(np.sqrt(np.mean(loo_err ** 2)))
    loo_r2 = float(1.0 - np.sum(loo_err ** 2) / max(sst, 1e-12))

    # 2000-draw bootstrap CIs for slope & intercept
    rng = np.random.default_rng(1410)
    slopes = np.empty(2000, dtype=float)
    intercepts = np.empty(2000, dtype=float)
    for b in range(2000):
        idx = rng.integers(0, n, size=n)
        xb, yb = x[idx], y[idx]
        xmb, ymb = np.mean(xb), np.mean(yb)
        sxxb = np.sum((xb - xmb) ** 2)
        sb = np.sum((xb - xmb) * (yb - ymb)) / max(sxxb, 1e-12)
        slopes[b] = sb
        intercepts[b] = ymb - sb * xmb

    return {
        "n": int(n),
        "intercept": intercept,
        "intercept_ci95": [float(v) for v in np.percentile(intercepts, [2.5, 97.5])],
        "slope": slope,
        "slope_se": se_slope,
        "slope_ci95": [float(v) for v in np.percentile(slopes, [2.5, 97.5])],
        "slope_p": p_slope,
        "r2": r2,
        "adj_r2": adj_r2,
        "aic": aic,
        "bic": bic,
        "resid_sd": resid_sd,
        "train_mean_aao": ym,
        "train_sd_aao": float(np.std(y, ddof=1)),
        "mae": float(np.mean(np.abs(resid))),
        "rmse": float(np.sqrt(np.mean(resid ** 2))),
        "pearson_r": safe_pearson(x, y)[0],
        "pearson_p": safe_pearson(x, y)[1],
        "spearman_rho": safe_spearman(x, y)[0],
        "spearman_p": safe_spearman(x, y)[1],
        "loo_mae": loo_mae,
        "loo_rmse": loo_rmse,
        "loo_r2": loo_r2,
    }


def _fit_huber(x: np.ndarray, y: np.ndarray, delta: float = 1.35) -> Dict[str, float]:
    def loss(params: np.ndarray) -> float:
        r = y - (params[0] + params[1] * x)
        scale = max(float(np.median(np.abs(y - np.median(y)))) * 1.4826, 1.0)
        u = r / scale
        return float(np.sum(np.where(np.abs(u) <= delta, 0.5 * u ** 2, delta * (np.abs(u) - 0.5 * delta))))

    p0 = np.array([np.mean(y), np.cov(x, y)[0, 1] / max(np.var(x), 1e-9)])
    res = optimize.minimize(loss, p0, method="BFGS")
    b0, b1 = float(res.x[0]), float(res.x[1])
    pred = b0 + b1 * x
    return {
        "intercept": b0,
        "slope": b1,
        "mae": float(np.mean(np.abs(y - pred))),
        "rmse": float(np.sqrt(np.mean((y - pred) ** 2))),
    }


def _fit_bounded_floor(x: np.ndarray, y: np.ndarray, t_min: float = 22.0) -> Dict[str, float]:
    """Kinetic floor variant: T_AAO = T_min + exp(a0 + a1 * x)."""
    y_shift = np.maximum(y - t_min, 0.5)
    log_y = np.log(y_shift)
    xm, ym = float(np.mean(x)), float(np.mean(log_y))
    a1_init = float(np.sum((x - xm) * (log_y - ym)) / max(np.sum((x - xm) ** 2), 1e-12))
    a0_init = ym - a1_init * xm

    res = optimize.minimize(
        lambda p: float(np.sum((y - (t_min + np.exp(np.clip(p[0] + p[1] * x, -5, 6)))) ** 2)),
        np.array([a0_init, a1_init]),
        method="Nelder-Mead",
    )
    a0, a1 = float(res.x[0]), float(res.x[1])
    pred = t_min + np.exp(np.clip(a0 + a1 * x, -5, 6))
    resid = y - pred
    n = len(y)
    sigma2 = float(np.sum(resid ** 2) / n)
    aic = float(n * np.log(max(sigma2, 1e-12)) + 2.0 * 3)
    return {
        "t_min_yr": t_min,
        "alpha0": a0,
        "alpha1": a1,
        "mae": float(np.mean(np.abs(resid))),
        "rmse": float(np.sqrt(np.mean(resid ** 2))),
        "aic": aic,
        "r2": float(1.0 - np.sum(resid ** 2) / max(np.sum((y - np.mean(y)) ** 2), 1e-12)),
    }


def _nested_f_test(y: np.ndarray, x_base: np.ndarray, x_add: np.ndarray) -> Dict[str, float]:
    n = len(y)
    X0 = np.column_stack([np.ones(n), x_base])
    X1 = np.column_stack([np.ones(n), x_base, x_add])
    b0, *_ = np.linalg.lstsq(X0, y, rcond=None)
    b1, *_ = np.linalg.lstsq(X1, y, rcond=None)
    sse0 = float(np.sum((y - X0 @ b0) ** 2))
    sse1 = float(np.sum((y - X1 @ b1) ** 2))
    sst = float(np.sum((y - np.mean(y)) ** 2))
    df2 = max(n - 3, 1)
    f_stat = ((sse0 - sse1) / 1.0) / max(sse1 / df2, 1e-12)
    p_val = float(stats.f.sf(max(f_stat, 0.0), 1, df2))
    # VIF between x_base and x_add
    r_col = safe_pearson(x_base, x_add)[0]
    vif = float(1.0 / max(1.0 - r_col ** 2, 1e-9))
    return {
        "r2_base": float(1.0 - sse0 / sst),
        "r2_full": float(1.0 - sse1 / sst),
        "delta_r2": float((sse0 - sse1) / sst),
        "f_stat": float(f_stat),
        "p_value": p_val,
        "coef_added": float(b1[2]),
        "predictor_corr_r": float(r_col),
        "vif": vif,
    }


def _make_figure_f1(df_mut: pd.DataFrame, fits: Dict[str, Dict[str, object]], fits_clean: Dict[str, Dict[str, object]]) -> None:
    setup_mpl()
    fig, axes = plt.subplots(2, 2, figsize=(10.2, 7.2))
    panels = [
        (axes[0, 0], "x_t0", "T0", "A. Classical Aβ42/Aβ40 Ratio (T0)", r"$\Delta\ln(\mathrm{A}\beta_{42}/\mathrm{A}\beta_{40})$", PALETTE["amber"]),
        (axes[0, 1], "x_t1", "T1", "B. Total Catalytic Flux (T1)", r"$\Delta\ln(F_{\mathrm{tot}})$", PALETTE["slate"]),
        (axes[1, 0], "x_t2a", "T2a", "C. 4th-Cycle Processivity Clock (T2a)", r"$\Delta\ln(\mathrm{A}\beta_{37}/\mathrm{A}\beta_{42})$", PALETTE["teal"]),
        (axes[1, 1], "x_t2b", "T2b", "D. Dual-Line 3rd+4th Partition (T2b)", r"$\Delta\ln[(\mathrm{A}\beta_{37}+\mathrm{A}\beta_{38})/(\mathrm{A}\beta_{42}+\mathrm{A}\beta_{43})]$", PALETTE["indigo"]),
    ]

    for ax, col, key, title, xlabel, color in panels:
        clean = ~df_mut["any_zero_lod"]
        cens = df_mut["any_zero_lod"]
        ax.scatter(df_mut.loc[clean, col], df_mut.loc[clean, "aao"], s=24, alpha=0.80, color=color, edgecolor="white", linewidth=0.35, label="Non-zero assays")
        if cens.any():
            ax.scatter(df_mut.loc[cens, col], df_mut.loc[cens, "aao"], s=28, alpha=0.90, marker="^", facecolor="none", edgecolor=PALETTE["crimson"], linewidth=0.9, label="LOD-imputed cell")
        f = fits[key]
        xgrid = np.linspace(df_mut[col].min(), df_mut[col].max(), 120)
        yline = f["intercept"] + f["slope"] * xgrid
        ax.plot(xgrid, yline, color=PALETTE["navy"], linewidth=1.6)
        ax.fill_between(xgrid, yline - f["resid_sd"], yline + f["resid_sd"], color=color, alpha=0.12)
        ax.set_title(title, loc="left")
        ax.set_xlabel(xlabel)
        ax.set_ylabel("Human PSEN1 clinical AAO (yr)")
        ax.set_ylim(18, 80)
        ax.grid(alpha=0.22, linestyle="--")
        txt = (
            f"n={f['n']} (clean {fits_clean[key]['n']})\n"
            f"R²={f['r2']:.3f} | r={f['pearson_r']:.3f}\n"
            f"MAE={f['mae']:.2f} yr | AIC={f['aic']:.1f}"
        )
        loc_x = 0.03 if f["slope"] < 0 else 0.56
        ax.text(loc_x, 0.96, txt, transform=ax.transAxes, va="top", ha="left", fontsize=7.6,
                bbox=dict(boxstyle="round,pad=0.28", facecolor="white", edgecolor="#cbd5e1", alpha=0.92))
        if key == "T2a":
            ax.legend(loc="lower right", fontsize=7.4)

    fig.suptitle("Cohort 1 Discovery Calibration: Liu et al. 2023 HEK293 dKO PSEN1 Panel", fontsize=11.0, fontweight="bold", y=1.01)
    fig.tight_layout()
    save_fig(fig, "F1_discovery_processivity_clock")


def main() -> None:
    df = pd.read_csv(DATA / "psen1_liu2023_discovery.csv")
    wt = df[df["is_wt"]]
    mut = df[(~df["is_wt"]) & df["aao"].notna()].copy()

    # WT reference geometric means (exact WT replicates have zero LOD censoring)
    wt_ref = {
        "r_42_40": float(np.exp(np.mean(np.log(wt["ab42"] / wt["ab40"])))),
        "f_tot": float(np.exp(np.mean(np.log(wt["total_ab"])))),
        "r_37_42": float(np.exp(np.mean(np.log(wt["ab37"] / wt["ab42"])))),
        "r_dual": float(np.exp(np.mean(np.log((wt["ab37"] + wt["ab38"]) / (wt["ab42"] + wt["ab43"]))))),
        "r_37_38_40_vs_42_43": float(np.exp(np.mean(np.log((wt["ab37"] + wt["ab38"] + wt["ab40"]) / (wt["ab42"] + wt["ab43"]))))),
    }

    # Compute WT-normalized log-ratio features using LOD-imputed columns (all mutations retained)
    mut["x_t0"] = np.log((mut["ab42_imp"] / mut["ab40_imp"]) / wt_ref["r_42_40"])
    mut["x_t1"] = np.log(mut["total_ab_imp"] / wt_ref["f_tot"])
    mut["x_t2a"] = np.log((mut["ab37_imp"] / mut["ab42_imp"]) / wt_ref["r_37_42"])
    mut["x_t2b"] = np.log(((mut["ab37_imp"] + mut["ab38_imp"]) / (mut["ab42_imp"] + mut["ab43_imp"])) / wt_ref["r_dual"])
    mut["x_t2c"] = np.log(((mut["ab37_imp"] + mut["ab38_imp"] + mut["ab40_imp"]) / (mut["ab42_imp"] + mut["ab43_imp"])) / wt_ref["r_37_38_40_vs_42_43"])

    y = mut["aao"].to_numpy(dtype=float)
    model_cols = {"T0": "x_t0", "T1": "x_t1", "T2a": "x_t2a", "T2b": "x_t2b", "T2c_short_long": "x_t2c"}
    fits_all: Dict[str, Dict[str, object]] = {}
    for k, col in model_cols.items():
        fits_all[k] = _fit_ols(mut[col].to_numpy(dtype=float), y)

    # Clean non-zero sensitivity check (zero LOD imputation)
    clean_df = mut[~mut["any_zero_lod"]].copy()
    yc = clean_df["aao"].to_numpy(dtype=float)
    fits_clean: Dict[str, Dict[str, object]] = {}
    for k, col in model_cols.items():
        fits_clean[k] = _fit_ols(clean_df[col].to_numpy(dtype=float), yc)

    # Robust Huber & bounded kinetic floor variants for T2a & T2b
    huber_t2a = _fit_huber(mut["x_t2a"].to_numpy(dtype=float), y)
    floor_t2a = _fit_bounded_floor(mut["x_t2a"].to_numpy(dtype=float), y, t_min=22.0)
    floor_t2b = _fit_bounded_floor(mut["x_t2b"].to_numpy(dtype=float), y, t_min=22.0)

    # Nested tests: does T0 or T1 add independent signal beyond T2a / T2b?
    nested = {
        "T2a_plus_T0": _nested_f_test(y, mut["x_t2a"].to_numpy(float), mut["x_t0"].to_numpy(float)),
        "T2a_plus_T1": _nested_f_test(y, mut["x_t2a"].to_numpy(float), mut["x_t1"].to_numpy(float)),
        "T0_plus_T2a": _nested_f_test(y, mut["x_t0"].to_numpy(float), mut["x_t2a"].to_numpy(float)),
        "T2b_plus_T0": _nested_f_test(y, mut["x_t2b"].to_numpy(float), mut["x_t0"].to_numpy(float)),
        "T2b_plus_T1": _nested_f_test(y, mut["x_t2b"].to_numpy(float), mut["x_t1"].to_numpy(float)),
        "T2a_plus_T2b": _nested_f_test(y, mut["x_t2a"].to_numpy(float), mut["x_t2b"].to_numpy(float)),
    }

    # AIC comparison relative to best model among pre-registered {T0, T1, T2a, T2b}
    core_keys = ("T0", "T1", "T2a", "T2b")
    best_aic = min(fits_all[k]["aic"] for k in core_keys)
    delta_aic = {k: float(fits_all[k]["aic"] - best_aic) for k in core_keys}

    # Partial-identification bounds: observed R^2 is NOT causal treatment share
    r2_best = max(fits_all["T2a"]["r2"], fits_all["T2b"]["r2"])
    # Manski-style unmeasured modifier caveat: biological causal share lies within [0, r2_best] under confounding,
    # or up to r2_best / reliability under classical attenuation if measurement error reduces observed r.
    partial_id = {
        "observed_r2_t2a": float(fits_all["T2a"]["r2"]),
        "observed_r2_t2b": float(fits_all["T2b"]["r2"]),
        "unexplained_variance_share_t2a": float(1.0 - fits_all["T2a"]["r2"]),
        "conservative_causal_share_bounds_with_confounding": [0.0, float(r2_best)],
        "reliability_adjusted_upper_bound_rho085": float(min(1.0, r2_best / 0.85)),
    }

    # Frozen JSON strictly for Module 2 & Module 3
    frozen = {
        "calibration_cohort": "Liu et al. 2023 (PMC9464800 Table 1, HEK293 PS1/PS2 dKO)",
        "n_wt_replicates": int(len(wt)),
        "n_mut_calibrated": int(len(mut)),
        "n_mut_clean_nonzero": int(len(clean_df)),
        "wt_reference_baselines": wt_ref,
        "models": {
            k: {
                "intercept": float(fits_all[k]["intercept"]),
                "slope": float(fits_all[k]["slope"]),
                "resid_sd": float(fits_all[k]["resid_sd"]),
                "train_mean_aao": float(fits_all[k]["train_mean_aao"]),
            }
            for k in ("T0", "T1", "T2a", "T2b", "T2c_short_long")
        },
        "t2a_huber": huber_t2a,
        "t2a_bounded_floor": floor_t2a,
        "t2b_bounded_floor": floor_t2b,
    }
    write_json(RESULTS / "module1_frozen_psen1_clock.json", frozen)

    diag = {
        "calibration_cohort": "Liu et al. 2023 (PMC9464800 Table 1)",
        "n_mut_total_with_aao": int(len(mut)),
        "n_mut_clean_nonzero": int(len(clean_df)),
        "n_mut_lod_imputed": int(mut["any_zero_lod"].sum()),
        "aao_min": float(y.min()),
        "aao_max": float(y.max()),
        "aao_mean": float(y.mean()),
        "aao_sd": float(y.std(ddof=1)),
        "models_all_lod_imputed": fits_all,
        "models_clean_nonzero": fits_clean,
        "delta_aic_vs_best_core": delta_aic,
        "nested_collinearity_tests": nested,
        "partial_identification_bounds": partial_id,
        "huber_t2a": huber_t2a,
        "bounded_floor_t2a": floor_t2a,
        "bounded_floor_t2b": floor_t2b,
        "wt_reference_baselines": wt_ref,
    }
    write_json(RESULTS / "module1_discovery_diagnostics.json", diag)
    _make_figure_f1(mut, fits_all, fits_clean)

    print("Module 1 DONE (discovery calibration frozen).")
    for k in core_keys:
        f = fits_all[k]
        print(f"  {k:4s}: R2={f['r2']:.3f} r={f['pearson_r']:.3f} rho={f['spearman_rho']:.3f} MAE={f['mae']:.2f}yr AIC={f['aic']:.1f} (dAIC={delta_aic[k]:.1f})")
    print("  T2a+T0 nested p=", f"{nested['T2a_plus_T0']['p_value']:.4g}", "| T0+T2a nested p=", f"{nested['T0_plus_T2a']['p_value']:.4g}")


if __name__ == "__main__":
    main()

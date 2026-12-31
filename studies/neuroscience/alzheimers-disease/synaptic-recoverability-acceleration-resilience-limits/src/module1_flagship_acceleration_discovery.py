"""Module 1 (Flagship, Area 5) — Pre-Registered Biomarker Acceleration vs Static Levels.

Strict zero-refit external longitudinal validation:
  1. Analytical measurement-noise floor [CONDITIONAL MATH]:
     Derives exact critical interval Delta_t_crit = sqrt(2) * sigma_eps / sigma_v where 2-point
     finite-difference velocity crosses SNR = 1 for MRI nWBV/thickness and plasma p-tau217.
  2. Discovery cohort calibration (DLBS ds004856, Waves 1+2 -> Wave 3 deterioration):
     Fits L2-regularized logistic models for M0_static, M1_velocity, and M2_nonlinear_accel
     strictly on DLBS and freezes exact weights into results/module1_frozen_dlbs_model.json
     BEFORE reading OASIS-2 Visit 3..5 outcomes.
  3. Locked-box external validation (OASIS-2, independent older adults):
     Applies frozen DLBS weights with ZERO refitting to OASIS-2 Visit 1+2 (nWBV, MMSE, Age, Sex)
     to predict future Visit 3..5 progression (Delta CDR > 0, conversion, or MMSE drop >= 2).
     Reports AUROC, PR-AUC, Brier score, 1,000-draw subject-bootstrap 95% CIs, and Delta_t
     stratification (< 1.5 yr noise regime vs >= 1.5 yr post-threshold regime).
"""

from __future__ import annotations

import json
import math
from typing import Dict, List, Tuple

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy.optimize import minimize

from src.common import DATA, PALETTE, load_dlbs_longitudinal, save_fig, setup_mpl, write_json


def _sigmoid(z: np.ndarray) -> np.ndarray:
    return 1.0 / (1.0 + np.exp(-np.clip(z, -35.0, 35.0)))


def _fit_l2_logreg(X: np.ndarray, y: np.ndarray, lam: float = 1.0) -> Tuple[float, np.ndarray]:
    """Stable L2-regularized logistic regression (intercept unpenalized)."""
    n, d = X.shape
    w0 = np.zeros(d + 1, dtype=float)

    def obj(params: np.ndarray) -> float:
        b = params[0]
        w = params[1:]
        z = b + X @ w
        loss = np.mean(np.logaddexp(0.0, z) - y * z)
        return float(loss + 0.5 * (lam / max(n, 1)) * np.dot(w, w))

    def grad(params: np.ndarray) -> np.ndarray:
        b = params[0]
        w = params[1:]
        p = _sigmoid(b + X @ w)
        diff = (p - y) / max(n, 1)
        gb = float(np.sum(diff))
        gw = X.T @ diff + (lam / max(n, 1)) * w
        return np.concatenate([[gb], gw])

    res = minimize(obj, w0, jac=grad, method="BFGS")
    return float(res.x[0]), res.x[1:].astype(float)


def _auroc(y_true: np.ndarray, score: np.ndarray) -> float:
    y = np.asarray(y_true, dtype=int)
    s = np.asarray(score, dtype=float)
    pos = s[y == 1]
    neg = s[y == 0]
    if len(pos) == 0 or len(neg) == 0:
        return 0.5
    diff = pos[:, None] - neg[None, :]
    return float(np.mean((diff > 0) + 0.5 * (diff == 0)))


def _pr_auc(y_true: np.ndarray, score: np.ndarray) -> float:
    y = np.asarray(y_true, dtype=int)
    s = np.asarray(score, dtype=float)
    if y.sum() == 0:
        return 0.0
    order = np.argsort(-s)
    ys = y[order]
    tp = np.cumsum(ys)
    fp = np.cumsum(1 - ys)
    prec = tp / np.maximum(tp + fp, 1)
    rec = tp / y.sum()
    rec_prev = np.concatenate([[0.0], rec[:-1]])
    return float(np.sum((rec - rec_prev) * prec))


def _brier(y_true: np.ndarray, prob: np.ndarray) -> float:
    return float(np.mean((np.asarray(prob) - np.asarray(y_true)) ** 2))


def _analytical_noise_floor() -> Dict[str, object]:
    """Exact SNR = 1 threshold Delta_t_crit = sqrt(2) * sigma_eps / sigma_v."""
    modalities = [
        {"name": "Structural MRI (nWBV)", "sigma_eps": 0.005, "sigma_v_per_yr": 0.006},
        {"name": "Cortical Thickness (mm)", "sigma_eps": 0.030, "sigma_v_per_yr": 0.015},
        {"name": "Plasma p-tau217 (rel. CV)", "sigma_eps": 0.070, "sigma_v_per_yr": 0.120},
        {"name": "MMSE (points)", "sigma_eps": 1.150, "sigma_v_per_yr": 0.900},
    ]
    rows = []
    for m in modalities:
        dt_crit = math.sqrt(2.0) * m["sigma_eps"] / m["sigma_v_per_yr"]
        rows.append({
            **m,
            "delta_t_crit_yr_snr1": float(dt_crit),
            "delta_t_snr2_yr": float(2.0 * dt_crit),
        })
    # Continuous SNR curve across dt in [0.25, 5.0] yr for plotting
    dt_grid = np.linspace(0.25, 5.0, 60)
    snr_mri = (0.006 * dt_grid) / (math.sqrt(2.0) * 0.005)
    snr_ptau = (0.120 * dt_grid) / (math.sqrt(2.0) * 0.070)
    snr_mmse = (0.900 * dt_grid) / (math.sqrt(2.0) * 1.150)
    return {
        "modalities": rows,
        "dt_grid_yr": dt_grid.tolist(),
        "snr_nwbv": snr_mri.tolist(),
        "snr_ptau217": snr_ptau.tolist(),
        "snr_mmse": snr_mmse.tolist(),
    }


def _build_and_freeze_dlbs_models() -> Tuple[Dict[str, object], Dict[str, object]]:
    """Calibrate M0, M1, M2 strictly on DLBS W1+W2 -> W3 decline and freeze weights."""
    df = load_dlbs_longitudinal()
    cols_req = ["sid", "Sex", "AgeMRI_W2", "MRIW1toW2", "mean_thick_w1", "mean_thick_w2",
                "brain_frac_w1", "brain_frac_w2", "MMSE_W1", "MMSE_W2", "MMSE_W3",
                "lns_w2", "lns_w3", "CogW1toW2"]
    sub = df[cols_req].copy()
    sub = sub.dropna(subset=["AgeMRI_W2", "MRIW1toW2", "mean_thick_w1", "mean_thick_w2",
                             "MMSE_W1", "MMSE_W2", "MMSE_W3"])
    sub = sub[sub["MRIW1toW2"] > 0.5].copy()

    # Healthy-baseline standardization (DLBS W1 means/SDs, cohort-free z-score frame)
    th_mu, th_sd = float(sub["mean_thick_w1"].mean()), float(sub["mean_thick_w1"].std(ddof=1))
    bf_mu, bf_sd = float(sub["brain_frac_w1"].mean()), float(sub["brain_frac_w1"].std(ddof=1))
    mm_mu, mm_sd = float(sub["MMSE_W1"].mean()), float(sub["MMSE_W1"].std(ddof=1))
    ag_mu, ag_sd = float(sub["AgeMRI_W2"].mean()), float(sub["AgeMRI_W2"].std(ddof=1))

    z_s1 = 0.5 * ((sub["mean_thick_w1"] - th_mu) / th_sd + (sub["brain_frac_w1"] - bf_mu) / bf_sd)
    z_s2 = 0.5 * ((sub["mean_thick_w2"] - th_mu) / th_sd + (sub["brain_frac_w2"] - bf_mu) / bf_sd)
    z_c1 = (sub["MMSE_W1"] - mm_mu) / mm_sd
    z_c2 = (sub["MMSE_W2"] - mm_mu) / mm_sd
    dt_mri = sub["MRIW1toW2"].to_numpy()
    dt_cog = np.where(np.isfinite(sub["CogW1toW2"].to_numpy()) & (sub["CogW1toW2"].to_numpy() > 0.5),
                      sub["CogW1toW2"].to_numpy(), dt_mri)

    feat_df = pd.DataFrame({
        "z_struct_t2": z_s2.to_numpy(),
        "z_cog_t2": z_c2.to_numpy(),
        "z_age": ((sub["AgeMRI_W2"] - ag_mu) / ag_sd).to_numpy(),
        "is_female": sub["Sex"].astype(str).str.lower().str.startswith("f").astype(float).to_numpy(),
        "v_struct": (z_s2.to_numpy() - z_s1.to_numpy()) / dt_mri,
        "v_cog": (z_c2.to_numpy() - z_c1.to_numpy()) / dt_cog,
    })
    feat_df["accel_cliff"] = np.maximum(0.0, -feat_df["z_struct_t2"]) * np.maximum(0.0, -feat_df["v_struct"])

    # Outcome: Wave-3 deterioration (MMSE drop >= 2 pts OR LetNumSeq drop >= 0.5 SD when available)
    mmse_drop = (sub["MMSE_W2"] - sub["MMSE_W3"]).to_numpy()
    lns_sd = float(sub["lns_w2"].std(ddof=1))
    lns_drop = np.where(sub["lns_w2"].notna() & sub["lns_w3"].notna(),
                        (sub["lns_w2"] - sub["lns_w3"]).to_numpy() / max(lns_sd, 1e-6), 0.0)
    y = ((mmse_drop >= 2.0) | (lns_drop >= 0.5)).astype(int)

    model_cols = {
        "M0_static": ["z_struct_t2", "z_cog_t2", "z_age", "is_female"],
        "M1_velocity": ["z_struct_t2", "z_cog_t2", "z_age", "is_female", "v_struct", "v_cog"],
        "M2_nonlinear_accel": ["z_struct_t2", "z_cog_t2", "z_age", "is_female", "v_struct", "v_cog", "accel_cliff"],
    }

    # Internal 5-fold CV on DLBS (deterministic seed)
    rng = np.random.default_rng(20261230)
    folds = np.zeros(len(y), dtype=int)
    pos_idx = rng.permutation(np.where(y == 1)[0])
    neg_idx = rng.permutation(np.where(y == 0)[0])
    for i, idx in enumerate(pos_idx):
        folds[idx] = i % 5
    for i, idx in enumerate(neg_idx):
        folds[idx] = i % 5

    dlbs_cv = {}
    frozen_models = {}
    for mname, cols in model_cols.items():
        X_raw = feat_df[cols].to_numpy()
        mu_f = X_raw.mean(axis=0)
        sd_f = np.where(X_raw.std(axis=0, ddof=1) > 1e-9, X_raw.std(axis=0, ddof=1), 1.0)
        X_std = (X_raw - mu_f) / sd_f

        oof = np.zeros(len(y), dtype=float)
        for f in range(5):
            tr = folds != f
            te = folds == f
            b_f, w_f = _fit_l2_logreg(X_std[tr], y[tr], lam=2.0)
            oof[te] = _sigmoid(b_f + X_std[te] @ w_f)
        dlbs_cv[mname] = {
            "n": int(len(y)),
            "n_events": int(y.sum()),
            "cv_auroc": _auroc(y, oof),
            "cv_pr_auc": _pr_auc(y, oof),
            "cv_brier": _brier(y, oof),
        }
        # Fit final frozen model on full DLBS discovery cohort (zero OASIS-2 data seen!)
        b_all, w_all = _fit_l2_logreg(X_std, y, lam=2.0)
        frozen_models[mname] = {
            "features": cols,
            "feat_mean_dlbs": mu_f.tolist(),
            "feat_sd_dlbs": sd_f.tolist(),
            "intercept": float(b_all),
            "weights": w_all.tolist(),
        }

    frozen_payload = {
        "frozen_before_oasis2_scoring": True,
        "discovery_cohort": "DLBS (OpenNeuro ds004856)",
        "n_dlbs_discovery": int(len(y)),
        "n_dlbs_events": int(y.sum()),
        "event_rate_dlbs": float(y.mean()),
        "models": frozen_models,
    }
    write_json("module1_frozen_dlbs_model.json", frozen_payload)
    return frozen_payload, dlbs_cv


def _evaluate_frozen_on_oasis2(frozen: Dict[str, object]) -> Dict[str, object]:
    """Zero-refit external evaluation strictly on independent OASIS-2 adults (>= 3 visits)."""
    df = pd.read_csv(DATA / "oasis_longitudinal.csv")
    df = df.sort_values(["Subject ID", "Visit"]).copy()

    # Baseline (Visit 1) healthy reference distribution inside OASIS-2 Nondemented subjects
    # (uses only Visit-1 baseline cross-section, zero Visit 3..5 outcome information!)
    v1_nd = df[(df["Visit"] == 1) & (df["CDR"] == 0.0)]
    nwbv_mu, nwbv_sd = float(v1_nd["nWBV"].mean()), float(v1_nd["nWBV"].std(ddof=1))
    mm_mu, mm_sd = float(v1_nd["MMSE"].mean()), float(v1_nd["MMSE"].std(ddof=1))
    ag_mu, ag_sd = float(df[df["Visit"] == 1]["Age"].mean()), float(df[df["Visit"] == 1]["Age"].std(ddof=1))

    rows = []
    for sid, grp in df.groupby("Subject ID"):
        if len(grp) < 3:
            continue
        grp = grp.sort_values("Visit")
        r1 = grp.iloc[0]
        r2 = grp.iloc[1]
        fut = grp.iloc[2:]
        if pd.isna(r1["nWBV"]) or pd.isna(r2["nWBV"]) or pd.isna(r1["MMSE"]) or pd.isna(r2["MMSE"]):
            continue
        dt_yr = float(r2["MR Delay"] - r1["MR Delay"]) / 365.25
        if dt_yr <= 0.2:
            continue
        z_s1 = (float(r1["nWBV"]) - nwbv_mu) / max(nwbv_sd, 1e-6)
        z_s2 = (float(r2["nWBV"]) - nwbv_mu) / max(nwbv_sd, 1e-6)
        z_c1 = (float(r1["MMSE"]) - mm_mu) / max(mm_sd, 1e-6)
        z_c2 = (float(r2["MMSE"]) - mm_mu) / max(mm_sd, 1e-6)
        v_s = (z_s2 - z_s1) / dt_yr
        v_c = (z_c2 - z_c1) / dt_yr
        accel = max(0.0, -z_s2) * max(0.0, -v_s)

        # Future Visit 3..5 progression: CDR worsening OR MMSE drop >= 2 pts relative to Visit 2
        cdr_worse = bool((fut["CDR"] > float(r2["CDR"])).any())
        mmse_drop_fut = float(r2["MMSE"]) - float(fut["MMSE"].min())
        prog = int(cdr_worse or (mmse_drop_fut >= 2.0))
        rows.append({
            "sid": str(sid),
            "group": str(r1["Group"]),
            "dt_12_yr": dt_yr,
            "z_struct_t2": z_s2,
            "z_cog_t2": z_c2,
            "z_age": (float(r2["Age"]) - ag_mu) / max(ag_sd, 1e-6),
            "is_female": float(str(r1["M/F"]).upper() == "F"),
            "v_struct": v_s,
            "v_cog": v_c,
            "accel_cliff": accel,
            "cdr_v2": float(r2["CDR"]),
            "future_progress": prog,
            "cdr_worse_only": int(cdr_worse),
        })
    odf = pd.DataFrame(rows)
    y = odf["future_progress"].to_numpy()
    rng = np.random.default_rng(20261230)

    ext_results = {}
    scores_map = {}
    for mname, mspec in frozen["models"].items():
        cols = mspec["features"]
        X_raw = odf[cols].to_numpy()
        mu_f = np.asarray(mspec["feat_mean_dlbs"], dtype=float)
        sd_f = np.asarray(mspec["feat_sd_dlbs"], dtype=float)
        X_std = (X_raw - mu_f) / sd_f
        probs = _sigmoid(float(mspec["intercept"]) + X_std @ np.asarray(mspec["weights"], dtype=float))
        scores_map[mname] = probs

        # 1,000-draw subject bootstrap CI
        aucs = []
        for _ in range(1000):
            idx = rng.integers(0, len(y), size=len(y))
            if y[idx].sum() == 0 or y[idx].sum() == len(y):
                continue
            aucs.append(_auroc(y[idx], probs[idx]))
        ext_results[mname] = {
            "n_subjects": int(len(y)),
            "n_progressors": int(y.sum()),
            "auroc": _auroc(y, probs),
            "auroc_ci95": [float(np.percentile(aucs, 2.5)), float(np.percentile(aucs, 97.5))],
            "pr_auc": _pr_auc(y, probs),
            "brier": _brier(y, probs),
        }

    # Bootstrap paired delta AUROC (M1 - M0, M2 - M0)
    def paired_delta(k1: str, k0: str) -> Dict[str, object]:
        ds = []
        for _ in range(1000):
            idx = rng.integers(0, len(y), size=len(y))
            if y[idx].sum() == 0 or y[idx].sum() == len(y):
                continue
            ds.append(_auroc(y[idx], scores_map[k1][idx]) - _auroc(y[idx], scores_map[k0][idx]))
        arr = np.asarray(ds)
        return {
            "point_delta": float(ext_results[k1]["auroc"] - ext_results[k0]["auroc"]),
            "ci95": [float(np.percentile(arr, 2.5)), float(np.percentile(arr, 97.5))],
            "frac_positive": float(np.mean(arr > 0)),
        }

    # Stratify by Visit 1->2 interval length (< 1.5 yr noise regime vs >= 1.5 yr)
    strata = {}
    for lbl, mask in (("dt_lt_1p5yr", odf["dt_12_yr"] < 1.5), ("dt_ge_1p5yr", odf["dt_12_yr"] >= 1.5)):
        ym = y[mask.to_numpy()]
        if len(ym) >= 5 and ym.sum() > 0 and ym.sum() < len(ym):
            strata[lbl] = {
                "n": int(len(ym)),
                "n_events": int(ym.sum()),
                "M0_static_auroc": _auroc(ym, scores_map["M0_static"][mask.to_numpy()]),
                "M1_velocity_auroc": _auroc(ym, scores_map["M1_velocity"][mask.to_numpy()]),
                "M2_accel_auroc": _auroc(ym, scores_map["M2_nonlinear_accel"][mask.to_numpy()]),
            }
        else:
            strata[lbl] = {"n": int(len(ym)), "n_events": int(ym.sum()), "note": "Insufficient class variation"}

    # Subset: non-demented / very mild (CDR <= 0.5 at Visit 2)
    m_early = (odf["cdr_v2"] <= 0.5).to_numpy()
    early_res = {}
    if y[m_early].sum() > 0 and y[m_early].sum() < m_early.sum():
        early_res = {
            "n": int(m_early.sum()),
            "n_events": int(y[m_early].sum()),
            "M0_static_auroc": _auroc(y[m_early], scores_map["M0_static"][m_early]),
            "M1_velocity_auroc": _auroc(y[m_early], scores_map["M1_velocity"][m_early]),
            "M2_accel_auroc": _auroc(y[m_early], scores_map["M2_nonlinear_accel"][m_early]),
        }

    # Also evaluate standalone univariate velocity SNR check (v_struct alone vs z_struct_t2 alone)
    uni = {
        "z_struct_t2_alone_auroc": _auroc(y, -odf["z_struct_t2"].to_numpy()),
        "v_struct_alone_auroc": _auroc(y, -odf["v_struct"].to_numpy()),
        "z_cog_t2_alone_auroc": _auroc(y, -odf["z_cog_t2"].to_numpy()),
        "v_cog_alone_auroc": _auroc(y, -odf["v_cog"].to_numpy()),
        "accel_cliff_alone_auroc": _auroc(y, odf["accel_cliff"].to_numpy()),
    }

    return {
        "n_oasis2_eval_subjects": int(len(odf)),
        "n_oasis2_progressors": int(y.sum()),
        "dt_12_median_yr": float(odf["dt_12_yr"].median()),
        "dt_12_iqr_yr": [float(odf["dt_12_yr"].quantile(0.25)), float(odf["dt_12_yr"].quantile(0.75))],
        "metrics": ext_results,
        "paired_delta_M1_minus_M0": paired_delta("M1_velocity", "M0_static"),
        "paired_delta_M2_minus_M0": paired_delta("M2_nonlinear_accel", "M0_static"),
        "interval_strata": strata,
        "early_cdr_le_0p5_subset": early_res,
        "univariate_auroc_checks": uni,
    }


def _plot(noise: Dict[str, object], dlbs_cv: Dict[str, object], oasis: Dict[str, object]) -> None:
    setup_mpl()
    fig, axes = plt.subplots(2, 2, figsize=(10.2, 7.6))

    # Panel A: Analytical SNR = 1 noise floor
    ax = axes[0, 0]
    dt = np.array(noise["dt_grid_yr"])
    ax.plot(dt, noise["snr_ptau217"], color=PALETTE["teal"], lw=2.1, label="Plasma p-tau217 (CV 7%)")
    ax.plot(dt, noise["snr_nwbv"], color=PALETTE["indigo"], lw=2.1, label="MRI nWBV (err 0.5%)")
    ax.plot(dt, noise["snr_mmse"], color=PALETTE["amber"], lw=2.1, label="MMSE (err 1.15 pts)")
    ax.axhline(1.0, color=PALETTE["crimson"], ls="--", lw=1.1, label="SNR = 1 threshold")
    ax.set_xlabel("Follow-up interval Δt between Visits 1 & 2 (yr)")
    ax.set_ylabel("2-point velocity SNR (σ_v · Δt / √2 σ_ε)")
    ax.set_title("A. Analytical Measurement-Noise Floor for Velocity")
    ax.legend(fontsize=7.2, loc="upper left")

    # Panel B: Discovery (DLBS 5-fold CV) vs Zero-Refit External (OASIS-2) AUROC
    ax = axes[0, 1]
    keys = ["M0_static", "M1_velocity", "M2_nonlinear_accel"]
    lbls = ["M0\n(static)", "M1\n(+velocity)", "M2\n(+accel. cliff)"]
    x = np.arange(3)
    w = 0.34
    d_vals = [dlbs_cv[k]["cv_auroc"] for k in keys]
    o_vals = [oasis["metrics"][k]["auroc"] for k in keys]
    o_lo = [o_vals[i] - oasis["metrics"][keys[i]]["auroc_ci95"][0] for i in range(3)]
    o_hi = [oasis["metrics"][keys[i]]["auroc_ci95"][1] - o_vals[i] for i in range(3)]
    ax.bar(x - w / 2, d_vals, w, color=PALETTE["slate"], label="DLBS 5-fold CV (discovery)")
    ax.bar(x + w / 2, o_vals, w, color=PALETTE["teal"], label="OASIS-2 zero-refit (external)")
    ax.errorbar(x + w / 2, o_vals, yerr=[o_lo, o_hi], fmt="none", ecolor=PALETTE["navy"], capsize=3.5, lw=1.1)
    ax.axhline(0.5, color=PALETTE["muted"], ls=":", lw=1.0)
    ax.set_xticks(x)
    ax.set_xticklabels(lbls, fontsize=8.0)
    ax.set_ylim(0.35, 1.02)
    ax.set_ylabel("AUROC (95% subject-bootstrap CI)")
    ax.set_title("B. Zero-Refit External Holdout (DLBS → OASIS-2)")
    ax.legend(fontsize=7.0, loc="upper right")

    # Panel C: Interval-Length Stratification on OASIS-2 (Delta_t < 1.5 vs >= 1.5 yr)
    ax = axes[1, 0]
    st = oasis["interval_strata"]
    s_labels = [k for k in ("dt_lt_1p5yr", "dt_ge_1p5yr") if "M0_static_auroc" in st.get(k, {})]
    if s_labels:
        xs = np.arange(len(s_labels))
        ws = 0.24
        ax.bar(xs - ws, [st[k]["M0_static_auroc"] for k in s_labels], ws, color=PALETTE["muted"], label="M0 static")
        ax.bar(xs, [st[k]["M1_velocity_auroc"] for k in s_labels], ws, color=PALETTE["amber"], label="M1 velocity")
        ax.bar(xs + ws, [st[k]["M2_accel_auroc"] for k in s_labels], ws, color=PALETTE["teal"], label="M2 accel.")
        ax.set_xticks(xs)
        ax.set_xticklabels([f"{k.replace('dt_lt_1p5yr','Δt < 1.5 yr').replace('dt_ge_1p5yr','Δt ≥ 1.5 yr')}\n(n={st[k]['n']})" for k in s_labels])
        ax.set_ylim(0.30, 1.02)
        ax.axhline(0.5, color=PALETTE["muted"], ls=":", lw=1.0)
        ax.legend(fontsize=7.2, loc="lower right")
    ax.set_ylabel("External AUROC")
    ax.set_title("C. OASIS-2 Stratified by Visit 1→2 Interval Δt")

    # Panel D: Univariate Level vs Rate Features on OASIS-2
    ax = axes[1, 1]
    uni = oasis["univariate_auroc_checks"]
    u_lbls = ["Static\nnWBV", "Rate\nv_nWBV", "Static\nMMSE", "Rate\nv_MMSE", "Accel.\ncliff"]
    u_vals = [
        uni["z_struct_t2_alone_auroc"], uni["v_struct_alone_auroc"],
        uni["z_cog_t2_alone_auroc"], uni["v_cog_alone_auroc"], uni["accel_cliff_alone_auroc"],
    ]
    u_cols = [PALETTE["navy"], PALETTE["sky"], PALETTE["indigo"], PALETTE["amber"], PALETTE["teal"]]
    bars = ax.bar(np.arange(5), u_vals, color=u_cols, width=0.58)
    for b, val in zip(bars, u_vals):
        ax.text(b.get_x() + b.get_width() / 2, val + 0.02, f"{val:.2f}", ha="center", va="bottom", fontsize=7.5)
    ax.axhline(0.5, color=PALETTE["muted"], ls=":", lw=1.0)
    ax.set_xticks(np.arange(5))
    ax.set_xticklabels(u_lbls, fontsize=7.6)
    ax.set_ylim(0.30, 0.96)
    ax.set_ylabel("OASIS-2 univariate AUROC")
    ax.set_title("D. Static Level vs 2-Point Slope Signal (External)")

    fig.suptitle(
        "Flagship Area 5: Pre-Registered Biomarker Acceleration Test (DLBS Discovery → OASIS-2 Zero-Refit)",
        fontsize=10.6, fontweight="bold", y=1.01,
    )
    fig.tight_layout()
    save_fig(fig, "F1_flagship_acceleration_holdout")


def run() -> Dict[str, object]:
    noise = _analytical_noise_floor()
    frozen, dlbs_cv = _build_and_freeze_dlbs_models()
    oasis = _evaluate_frozen_on_oasis2(frozen)
    lit = json.loads((DATA / "clinical_literature_anchors.json").read_text())

    d1 = oasis["paired_delta_M1_minus_M0"]
    d2 = oasis["paired_delta_M2_minus_M0"]
    if d2["ci95"][0] > 0 or d1["ci95"][0] > 0:
        verdict = "DYNAMIC_FEATURES_IMPROVE_EXTERNAL_PREDICTION_BEYOND_STATIC"
    elif max(d1["point_delta"], d2["point_delta"]) > 0:
        verdict = "INCONCLUSIVE_MODEST_DIRECTIONAL_GAIN_CI_CROSSES_ZERO"
    else:
        verdict = "NEGATIVE_TEST_STATIC_LEVELS_MATCH_OR_EXCEED_2POINT_DYNAMICS"

    payload = {
        "module": "M1_flagship_acceleration_discovery",
        "epistemic_tags": {
            "noise_floor_theorem": "CONDITIONAL MATH",
            "dlbs_cv_and_oasis2_external": "OBSERVED DATA",
        },
        "noise_floor": noise,
        "dlbs_discovery_5fold_cv": dlbs_cv,
        "oasis2_zero_refit_external": oasis,
        "prevent_ad_ptau217_context": lit["prevent_ad_ptau217_anchors"],
        "verdict": verdict,
    }
    write_json("module1_flagship_acceleration.json", payload)
    _plot(noise, dlbs_cv, oasis)
    print(
        f"  [F1] OASIS-2 (n={oasis['n_oasis2_eval_subjects']}, ev={oasis['n_oasis2_progressors']}): "
        f"M0={oasis['metrics']['M0_static']['auroc']:.3f}, "
        f"M1={oasis['metrics']['M1_velocity']['auroc']:.3f}, "
        f"M2={oasis['metrics']['M2_nonlinear_accel']['auroc']:.3f} | Verdict={verdict}"
    )
    return payload


if __name__ == "__main__":
    run()

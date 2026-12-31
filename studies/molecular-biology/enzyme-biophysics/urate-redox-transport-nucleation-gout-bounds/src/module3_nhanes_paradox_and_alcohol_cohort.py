#!/usr/bin/env python3
"""
Module 3: Live CDC NHANES Two-Cycle Human Gout & Hyperuricemia Cohort
(2015-2016 _I Discovery/Train -> 2017-2018 _J Zero-Refit Temporal Holdout).
Includes direct RXQ_RX prescription urate-lowering therapy (ULT) identification
and Theorem 10 sharp partial-identification bounds.

Authors: Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu
Run with PY_DATA.
Outputs: results/module3_nhanes_paradox_and_alcohol_cohort.json
"""

import io
import json
import math
import os
import subprocess
import time
import numpy as np
import pandas as pd
from scipy.optimize import minimize
from scipy.stats import spearmanr, mannwhitneyu


def _std_fit(X):
    mu = X.mean(axis=0)
    sd = np.where(X.std(axis=0) > 1e-12, X.std(axis=0), 1.0)
    return mu, sd


def _ols_fit_r2(X, y):
    Xd = np.column_stack([np.ones(len(X)), X])
    beta, *_ = np.linalg.lstsq(Xd, y, rcond=None)
    pred = Xd @ beta
    ss_res = float(np.sum((y - pred) ** 2))
    ss_tot = float(np.sum((y - y.mean()) ** 2))
    return beta, 1.0 - ss_res / ss_tot


def _logit_fit(X, y, l2=1.0):
    Xd = np.column_stack([np.ones(len(X)), X])
    def nll(w):
        z = np.clip(Xd @ w, -30.0, 30.0)
        loss = np.sum(np.logaddexp(0.0, z) - y * z) + 0.5 * l2 * np.sum(w[1:] ** 2)
        p = 1.0 / (1.0 + np.exp(-z))
        grad = Xd.T @ (p - y)
        grad[1:] += l2 * w[1:]
        return float(loss), grad
    res = minimize(nll, np.zeros(Xd.shape[1]), jac=True, method="L-BFGS-B")
    return res.x


def _logit_proba(X, w):
    Xd = np.column_stack([np.ones(len(X)), X])
    z = np.clip(Xd @ w, -30.0, 30.0)
    return 1.0 / (1.0 + np.exp(-z))


def _auroc(y, p):
    pos = p[y == 1]
    neg = p[y == 0]
    u, _ = mannwhitneyu(pos, neg, alternative="greater")
    return float(u / (len(pos) * len(neg)))


def _brier(y, p):
    return float(np.mean((y - p) ** 2))

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CACHE_DIR = os.path.join(STUDY_DIR, ".cache_data", "nhanes")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module3_nhanes_paradox_and_alcohol_cohort.json")
os.makedirs(CACHE_DIR, exist_ok=True)
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)

ULT_DRUGS = ("ALLOPURINOL", "FEBUXOSTAT", "PROBENECID", "LESINURAD", "PEGLOTICASE")
FLARE_DRUGS = ("COLCHICINE",)


def _clean(obj):
    if isinstance(obj, (bool, np.bool_)):
        return bool(obj)
    if isinstance(obj, (int, np.integer)):
        return int(obj)
    if isinstance(obj, (float, np.floating)):
        v = float(obj)
        if not math.isfinite(v):
            raise ValueError(f"Non-finite float: {v}")
        return v
    if isinstance(obj, dict):
        return {str(k): _clean(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean(x) for x in obj]
    return obj


def _dl_xpt(year, table, suffix):
    dest = os.path.join(CACHE_DIR, f"{table}_{suffix}.xpt")
    if os.path.exists(dest) and os.path.getsize(dest) > 5000:
        return dest
    url = f"https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/{year}/DataFiles/{table}_{suffix}.xpt"
    for attempt in range(4):
        r = subprocess.run(
            ["curl", "-sfL", "--max-time", "60", url, "-o", dest],
            capture_output=True, text=True,
        )
        if r.returncode == 0 and os.path.exists(dest) and os.path.getsize(dest) > 5000:
            return dest
        time.sleep(2 ** attempt)
    raise RuntimeError(f"Failed downloading {url}")


def _ckd_epi_2021(scr, age, sex_code):
    # sex_code: 1 = Male, 2 = Female (NHANES RIAGENDR)
    kappa = np.where(sex_code == 2, 0.7, 0.9)
    alpha = np.where(sex_code == 2, -0.241, -0.302)
    mult = np.where(sex_code == 2, 1.012, 1.0)
    ratio = np.clip(scr / kappa, 0.05, 50.0)
    egfr = 142.0 * (np.minimum(ratio, 1.0) ** alpha) * (np.maximum(ratio, 1.0) ** -1.200) * (0.9938 ** age) * mult
    return egfr


def _decode_str(series):
    return series.apply(lambda v: v.decode("latin1", errors="ignore").strip().upper() if isinstance(v, (bytes, bytearray)) else ("" if pd.isna(v) else str(v).strip().upper()))


def load_cycle(year, suffix, cycle_label):
    demo = pd.read_sas(_dl_xpt(year, "DEMO", suffix), format="xport")
    bio = pd.read_sas(_dl_xpt(year, "BIOPRO", suffix), format="xport")
    mcq = pd.read_sas(_dl_xpt(year, "MCQ", suffix), format="xport")
    alq = pd.read_sas(_dl_xpt(year, "ALQ", suffix), format="xport")
    dr1 = pd.read_sas(_dl_xpt(year, "DR1TOT", suffix), format="xport")
    rx = pd.read_sas(_dl_xpt(year, "RXQ_RX", suffix), format="xport")

    rx_drug = _decode_str(rx["RXDDRUG"])
    ult_ids = set(rx.loc[rx_drug.apply(lambda s: any(k in s for k in ULT_DRUGS)), "SEQN"].dropna().astype(int))
    colch_ids = set(rx.loc[rx_drug.apply(lambda s: any(k in s for k in FLARE_DRUGS)), "SEQN"].dropna().astype(int))

    df = demo[["SEQN", "RIDAGEYR", "RIAGENDR", "WTMEC2YR"]].merge(
        bio[["SEQN", "LBXSUA", "LBXSCR", "LBXSC3SI", "LBXSNASI", "LBXSCLSI", "LBXSTR", "LBXSAL"]],
        on="SEQN", how="inner",
    ).merge(
        mcq[["SEQN", "MCQ160N"]],
        on="SEQN", how="inner",
    ).merge(
        dr1[["SEQN", "DR1TALCO"]],
        on="SEQN", how="left",
    ).merge(
        alq[["SEQN", "ALQ130"]],
        on="SEQN", how="left",
    )

    df = df.loc[
        (df["RIDAGEYR"] >= 20)
        & (df["MCQ160N"].isin([1.0, 2.0]))
        & (df["LBXSUA"].notna())
        & (df["LBXSCR"].notna())
        & (df["LBXSC3SI"].notna())
        & (df["LBXSNASI"].notna())
        & (df["LBXSCLSI"].notna())
        & (df["LBXSTR"].notna())
        & (df["LBXSAL"].notna())
        & (df["WTMEC2YR"] > 0)
    ].copy()

    df["cycle"] = cycle_label
    df["SEQN"] = df["SEQN"].astype(int)
    df["gout"] = (df["MCQ160N"] == 1.0).astype(int)
    df["female"] = (df["RIAGENDR"] == 2.0).astype(int)
    df["on_ult"] = df["SEQN"].isin(ult_ids).astype(int)
    df["on_colchicine"] = df["SEQN"].isin(colch_ids).astype(int)
    df["egfr"] = _ckd_epi_2021(df["LBXSCR"].values, df["RIDAGEYR"].values, df["RIAGENDR"].values)
    df["anion_gap"] = df["LBXSNASI"] - (df["LBXSCLSI"] + df["LBXSC3SI"])
    df["log_tg"] = np.log1p(np.maximum(0.0, df["LBXSTR"].values))
    df["alcohol_g_24h"] = df["DR1TALCO"].where(df["DR1TALCO"].notna() & (df["DR1TALCO"] >= 0), 0.0)
    df["has_dr1"] = df["DR1TALCO"].notna().astype(int)
    df["drinks_per_day"] = df["ALQ130"].where(df["ALQ130"].notna() & (df["ALQ130"] < 50), np.nan)
    return df


def _wmean(vals, w):
    return float(np.sum(vals * w) / np.sum(w))


def strata_summary(df):
    bins = [0.0, 5.0, 6.0, 6.8, 8.0, 9.0, 10.0, 25.0]
    labels = ["<5.0", "5.0-6.0", "6.0-6.8", "6.8-8.0", "8.0-9.0", "9.0-10.0", ">=10.0"]
    out = []
    for lo, hi, lbl in zip(bins[:-1], bins[1:], labels):
        sub = df.loc[(df["LBXSUA"] >= lo) & (df["LBXSUA"] < hi)]
        if len(sub) == 0:
            continue
        gp_u = float(sub["gout"].mean())
        gp_w = _wmean(sub["gout"].values, sub["WTMEC2YR"].values)
        out.append({
            "sua_bin_mgdl": lbl,
            "n_unweighted": int(len(sub)),
            "n_gout": int(sub["gout"].sum()),
            "n_on_ult": int(sub["on_ult"].sum()),
            "gout_prev_unweighted": gp_u,
            "gout_prev_weighted": gp_w,
            "asymptomatic_frac_weighted": 1.0 - gp_w,
        })
    return out


def paradox_bounds(df):
    w = df["WTMEC2YR"].values
    hu = (df["LBXSUA"].values > 6.8).astype(float)
    g = df["gout"].values.astype(float)
    ult = df["on_ult"].values.astype(float)
    # Composite phenotype: observed hyperuricemia OR ULT-treated gout
    hu_or_ult_g = ((hu == 1.0) | ((g == 1.0) & (ult == 1.0))).astype(float)

    pG_u = float(g.mean())
    pG_w = _wmean(g, w)
    pU_u = float(hu.mean())
    pU_w = _wmean(hu, w)
    pGU_u = float(((g == 1.0) & (hu == 1.0)).mean())
    pGU_w = _wmean(((g == 1.0) & (hu == 1.0)).astype(float), w)

    # Observed asymptomatic fraction among SUA > 6.8
    asym_obs_u = 1.0 - (pGU_u / pU_u)
    asym_obs_w = 1.0 - (pGU_w / pU_w)
    # Direct RXQ_RX-adjusted penetrance: shift ULT-treated normouricemic gout back to hyperuricemic
    n_gout_normo = int(((g == 1.0) & (hu == 0.0)).sum())
    n_gout_normo_ult = int(((g == 1.0) & (hu == 0.0) & (ult == 1.0)).sum())
    theta_ult_emp = float(n_gout_normo_ult / max(1, n_gout_normo))
    pen_ult_adj_w = _wmean(((g == 1.0) & (hu_or_ult_g == 1.0)).astype(float), w) / _wmean(hu_or_ult_g, w)

    # Theorem 10 sharp partial-ID bounds across theta_ult in [theta_ult_emp, 0.70]
    p_lo_w = pGU_w / pU_w
    p_hi_50_w = (pGU_w + 0.50 * (pG_w - pGU_w)) / (pU_w + 0.50 * (pG_w - pGU_w))
    p_hi_70_w = (pGU_w + 0.70 * (pG_w - pGU_w)) / (pU_w + 0.70 * (pG_w - pGU_w))
    p_hi_100_w = pG_w / (pU_w + (pG_w - pGU_w))

    # Gout patients currently below 6.8 mg/dL (shows clinical reverse causation + non-SUA factors)
    frac_gout_normo_u = float(((g == 1.0) & (hu == 0.0)).sum() / max(1, g.sum()))
    frac_gout_ult_u = float(((g == 1.0) & (ult == 1.0)).sum() / max(1, g.sum()))

    return {
        "n_adults": int(len(df)),
        "n_gout_total": int(g.sum()),
        "n_hyperuricemic_gt6p8": int(hu.sum()),
        "gout_prevalence_weighted": pG_w,
        "hyperuricemia_prevalence_weighted": pU_w,
        "observed_gout_given_SUA_gt6p8_unweighted": pGU_u / pU_u,
        "observed_gout_given_SUA_gt6p8_weighted": pGU_w / pU_w,
        "asymptomatic_frac_observed_unweighted": asym_obs_u,
        "asymptomatic_frac_observed_weighted": asym_obs_w,
        "frac_gout_on_ULT_RXQ_RX": frac_gout_ult_u,
        "frac_gout_currently_le6p8": frac_gout_normo_u,
        "n_normouricemic_gout_on_ULT": n_gout_normo_ult,
        "empirical_theta_ULT_among_normouricemic_gout": theta_ult_emp,
        "ult_adjusted_gout_penetrance_weighted": pen_ult_adj_w,
        "ult_adjusted_asymptomatic_frac_weighted": 1.0 - pen_ult_adj_w,
        "theorem10_sharp_asymptomatic_bounds_weighted": {
            "at_theta_0_observed": 1.0 - p_lo_w,
            "at_theta_0p50": 1.0 - p_hi_50_w,
            "at_theta_0p70": 1.0 - p_hi_70_w,
            "at_theta_1p00_extreme_floor": 1.0 - p_hi_100_w,
        },
        "sua_strata": strata_summary(df),
    }


def alcohol_and_acidbase_analysis(df):
    sub = df.loc[df["has_dr1"] == 1].copy()
    sub["alc_bin"] = pd.cut(
        sub["alcohol_g_24h"],
        bins=[-0.01, 0.0, 14.0, 30.0, 500.0],
        labels=["0_g", "0.1-14_g", "14-30_g", ">30_g"],
    )
    bins_out = []
    for lbl in ["0_g", "0.1-14_g", "14-30_g", ">30_g"]:
        b = sub.loc[sub["alc_bin"] == lbl]
        if len(b) == 0:
            continue
        w = b["WTMEC2YR"].values
        bins_out.append({
            "ethanol_bin_24h": lbl,
            "n": int(len(b)),
            "mean_SUA_weighted": _wmean(b["LBXSUA"].values, w),
            "mean_bicarbonate_weighted": _wmean(b["LBXSC3SI"].values, w),
            "mean_anion_gap_weighted": _wmean(b["anion_gap"].values, w),
            "mean_triglycerides_weighted": _wmean(b["LBXSTR"].values, w),
            "gout_prev_weighted": _wmean(b["gout"].values, w),
        })

    # Adjusted OLS for ethanol (per +30 g/day) controlling for age, sex, eGFR
    X_base = sub[["RIDAGEYR", "female", "egfr"]].values
    X_full = np.column_stack([X_base, sub["alcohol_g_24h"].values / 30.0])
    y_sua = sub["LBXSUA"].values
    beta_b, r2_b = _ols_fit_r2(X_base, y_sua)
    beta_f, r2_f = _ols_fit_r2(X_full, y_sua)
    beta_alc_30g = float(beta_f[-1])
    rho_alc_sua, p_alc_sua = spearmanr(sub["alcohol_g_24h"], sub["LBXSUA"])

    # Acid-base (anion gap / bicarbonate) associations with SUA
    rho_ag_sua, p_ag_sua = spearmanr(df["anion_gap"], df["LBXSUA"])
    rho_bc_sua, p_bc_sua = spearmanr(df["LBXSC3SI"], df["LBXSUA"])
    rho_tg_sua, p_tg_sua = spearmanr(df["LBXSTR"], df["LBXSUA"])
    rho_egfr_sua, p_egfr_sua = spearmanr(df["egfr"], df["LBXSUA"])

    # ALQ130 drinks/drinking day among drinkers
    drk = df.loc[df["drinks_per_day"].notna()].copy()
    rho_alq, p_alq = spearmanr(drk["drinks_per_day"], drk["LBXSUA"])

    return {
        "n_with_dr1_recall": int(len(sub)),
        "ethanol_24h_bins": bins_out,
        "ols_SUA_per_30g_ethanol_adj_age_sex_egfr": beta_alc_30g,
        "ols_R2_base_age_sex_egfr": r2_b,
        "ols_R2_full_plus_ethanol": r2_f,
        "delta_R2_ethanol_partial": r2_f - r2_b,
        "spearman_ethanol24h_vs_SUA": {"rho": float(rho_alc_sua), "p": float(p_alc_sua)},
        "spearman_drinks_per_day_ALQ130_vs_SUA": {"n": int(len(drk)), "rho": float(rho_alq), "p": float(p_alq)},
        "spearman_correlates_of_SUA": {
            "eGFR": {"rho": float(rho_egfr_sua), "p": float(p_egfr_sua)},
            "triglycerides": {"rho": float(rho_tg_sua), "p": float(p_tg_sua)},
            "anion_gap": {"rho": float(rho_ag_sua), "p": float(p_ag_sua)},
            "bicarbonate": {"rho": float(rho_bc_sua), "p": float(p_bc_sua)},
        },
        "variance_note": "Observational partial R^2 reflects association in cross-sectional recall data and is not equated to a causal treatment share.",
    }


def temporal_holdout(df_tr, df_te):
    cols_m2 = ["LBXSUA", "egfr", "LBXSC3SI", "anion_gap", "log_tg", "LBXSAL", "RIDAGEYR", "female", "alcohol_g_24h"]
    # Target 1: raw self-reported gout; Target 2: gout among untreated (excludes ULT reverse causation)
    res = {}
    for target_name, tr, te in [
        ("all_gout", df_tr, df_te),
        ("untreated_gout_no_ULT", df_tr.loc[df_tr["on_ult"] == 0], df_te.loc[df_te["on_ult"] == 0]),
    ]:
        y_tr = tr["gout"].values
        y_te = te["gout"].values

        # M0: Naive 37 C threshold (SUA > 6.8 mg/dL)
        p0_te = (te["LBXSUA"].values > 6.8).astype(float)
        auc0 = _auroc(y_te, p0_te)
        brier0 = _brier(y_te, np.where(p0_te > 0.5, y_tr[tr["LBXSUA"] > 6.8].mean(), y_tr[tr["LBXSUA"] <= 6.8].mean()))

        # M1: Continuous LBXSUA only
        mu1, sd1 = _std_fit(tr[["LBXSUA"]].values)
        w1 = _logit_fit((tr[["LBXSUA"]].values - mu1) / sd1, y_tr)
        p1_te = _logit_proba((te[["LBXSUA"]].values - mu1) / sd1, w1)

        # M2: Full renal-metabolic-acid-base model
        mu2, sd2 = _std_fit(tr[cols_m2].values)
        w2 = _logit_fit((tr[cols_m2].values - mu2) / sd2, y_tr)
        p2_te = _logit_proba((te[cols_m2].values - mu2) / sd2, w2)

        res[target_name] = {
            "n_train": int(len(tr)), "n_train_gout": int(y_tr.sum()),
            "n_test": int(len(te)), "n_test_gout": int(y_te.sum()),
            "M0_threshold_gt6p8": {"auroc": auc0, "brier": brier0},
            "M1_continuous_SUA": {"auroc": _auroc(y_te, p1_te), "brier": _brier(y_te, p1_te)},
            "M2_multifactor_renal_metabolic": {
                "auroc": _auroc(y_te, p2_te),
                "brier": _brier(y_te, p2_te),
                "coefficients_std": {c: float(v) for c, v in zip(cols_m2, w2[1:])},
            },
        }
    return res


def main():
    df_1516 = load_cycle(2015, "I", "2015-2016")
    df_1718 = load_cycle(2017, "J", "2017-2018")
    df_pool = pd.concat([df_1516, df_1718], ignore_index=True)

    payload = {
        "module": "module3_nhanes_paradox_and_alcohol_cohort",
        "author": "Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu",
        "epistemic_tier": "[OBSERVED DATA] + [CONDITIONAL MATH]",
        "sources": {
            "NHANES_2015_2016": "DEMO_I, BIOPRO_I, MCQ_I, ALQ_I, DR1TOT_I, RXQ_RX_I",
            "NHANES_2017_2018": "DEMO_J, BIOPRO_J, MCQ_J, ALQ_J, DR1TOT_J, RXQ_RX_J",
            "ult_drug_keywords": list(ULT_DRUGS),
        },
        "pooled_paradox_and_ult_bounds": paradox_bounds(df_pool),
        "cycle_2015_2016_paradox": {
            k: v for k, v in paradox_bounds(df_1516).items() if k != "sua_strata"
        },
        "cycle_2017_2018_paradox": {
            k: v for k, v in paradox_bounds(df_1718).items() if k != "sua_strata"
        },
        "pooled_alcohol_and_acidbase": alcohol_and_acidbase_analysis(df_pool),
        "temporal_holdout_1516_to_1718": temporal_holdout(df_1516, df_1718),
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)

    pb = payload["pooled_paradox_and_ult_bounds"]
    al = payload["pooled_alcohol_and_acidbase"]
    th = payload["temporal_holdout_1516_to_1718"]
    print(f"OK: Module 3 saved (n={pb['n_adults']:,} adults, {pb['n_gout_total']} gout) -> {OUT_PATH}")
    print(f"  Hyperuricemic (>6.8 mg/dL): {pb['n_hyperuricemic_gt6p8']} | Asymptomatic (obs w): {100*pb['asymptomatic_frac_observed_weighted']:.1f}% | ULT-adj w: {100*pb['ult_adjusted_asymptomatic_frac_weighted']:.1f}%")
    print(f"  Gout on ULT (RXQ_RX): {100*pb['frac_gout_on_ULT_RXQ_RX']:.1f}% | Gout currently <=6.8: {100*pb['frac_gout_currently_le6p8']:.1f}% ({pb['n_normouricemic_gout_on_ULT']} on ULT)")
    print(f"  Ethanol OLS +30 g/day -> SUA: {al['ols_SUA_per_30g_ethanol_adj_age_sex_egfr']:+.3f} mg/dL (dR2={al['delta_R2_ethanol_partial']:.4f})")
    print(f"  Holdout 2017-2018 AUROC (all): M0={th['all_gout']['M0_threshold_gt6p8']['auroc']:.3f} | M1={th['all_gout']['M1_continuous_SUA']['auroc']:.3f} | M2={th['all_gout']['M2_multifactor_renal_metabolic']['auroc']:.3f}")
    print(f"  Holdout 2017-2018 AUROC (no ULT): M0={th['untreated_gout_no_ULT']['M0_threshold_gt6p8']['auroc']:.3f} | M1={th['untreated_gout_no_ULT']['M1_continuous_SUA']['auroc']:.3f} | M2={th['untreated_gout_no_ULT']['M2_multifactor_renal_metabolic']['auroc']:.3f}")


if __name__ == "__main__":
    main()

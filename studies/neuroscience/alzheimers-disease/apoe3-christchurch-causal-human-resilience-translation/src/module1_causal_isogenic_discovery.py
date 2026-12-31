"""Module 1: Causal isogenic discovery of APOE3 Christchurch (R136S) transcriptional axes.

Fits TWO explicitly pre-registered directional gene weight sets EXCLUSIVELY on:
  1. GSE338592: human PSEN1 E280A +/- APOE3ch hiPSC neural cultures (strict 3-vs-3
     CRISPR clone pseudobulk + 7-vs-3 replicate check to expose pseudoreplication)
  2. GSE297743: humanized APOE3-R136S microglia under amyloid (n=11) and tau (n=22, 2 batches)

Outputs:
  - meta_causal_weights (W_main): static post-challenge R136S - WT Hedges' g (preserved for bulk comparison)
  - did_interaction_weights (W_did): batch-controlled 2x2 factorial R136S x Challenge attenuation
    signature (beta_DiD t-statistic, 0.65 * Tau + 0.35 * Amyloid)

ZERO access to GSE206744, GSE118553, GSE132903, GSE33000, ROSMAP 427, or SEA-AD 84.
Outputs results/module1_frozen_christchurch_axes.json and figures/F1_isogenic_christchurch_causal_axes.{svg,pdf}.
"""

from __future__ import annotations

import math
from typing import Dict, List, Tuple

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

from src.common import AXES_GENES, DATA, PALETTE, RESULTS, group_contrast, save_fig, setup_mpl, write_json


def _axis_summary(df_log: pd.DataFrame, pos_cols: List[str], neg_cols: List[str], genes: List[str]) -> Dict[str, object]:
    present = [g for g in genes if g in df_log.columns]
    per_gene = {}
    gs = []
    for g in present:
        c = group_contrast(df_log.loc[pos_cols, g].to_numpy(float), df_log.loc[neg_cols, g].to_numpy(float))
        per_gene[g] = c
        gs.append(c["hedges_g"])
    w_raw = {g: float(np.clip(per_gene[g]["hedges_g"], -3.0, 3.0)) for g in present}
    denom = float(np.sum(np.abs(list(w_raw.values())))) or 1.0
    w_norm = {g: float(v / denom) for g, v in w_raw.items()}
    return {
        "n_genes_present": int(len(present)),
        "mean_hedges_g": float(np.mean(gs)) if gs else 0.0,
        "median_hedges_g": float(np.median(gs)) if gs else 0.0,
        "mean_abs_hedges_g": float(np.mean(np.abs(gs))) if gs else 0.0,
        "n_up": int(sum(1 for x in gs if x > 0)),
        "n_down": int(sum(1 for x in gs if x < 0)),
        "weights_norm": w_norm,
        "per_gene": per_gene,
    }


def _ols_factorial(y: np.ndarray, X: np.ndarray, target_col: int) -> Tuple[np.ndarray, float, float, float]:
    """Fit OLS y = X @ beta and return (beta, beta_target, t_target, p_target)."""
    n, p = X.shape
    df = max(n - p, 1)
    beta, *_ = np.linalg.lstsq(X, y, rcond=None)
    resid = y - X @ beta
    s2 = float(np.sum(resid * resid) / df)
    xtx_inv = np.linalg.pinv(X.T @ X)
    se = math.sqrt(max(s2 * float(xtx_inv[target_col, target_col]), 1e-18))
    bt = float(beta[target_col])
    if s2 <= 1e-18 or abs(bt) <= 1e-15:
        t_val, p_val = 0.0, 1.0
    else:
        t_val = float(bt / se)
        if not math.isfinite(t_val):
            t_val, p_val = 0.0, 1.0
        else:
            p_val = float(2.0 * stats.t.sf(abs(t_val), df))
            if not math.isfinite(p_val):
                p_val = 1.0
    return beta, bt, t_val, p_val


def _did_tau_analysis(ta_log: pd.DataFrame, genes: List[str]) -> Dict[str, object]:
    b1_wt_c = ["E3B1SAN", "E3B2SAN", "E3B3SAN"]
    b1_wt_t = ["E3T4SAN", "E3T5SAN", "E3T6SAN"]
    b1_ch_c = ["E3CB2SAN", "E3CB3SAN"]
    b1_ch_t = ["E3CT4SAN", "E3CT5SAN", "E3CT6SAN"]

    b2_wt_c = ["E3_1", "E3_2", "E3_3"]
    b2_wt_t = ["E3_4", "E3_5", "E3_6"]
    b2_ch_c = ["E3CC_2", "E3CC_3"]
    b2_ch_t = ["E3CC_4", "E3CC_5", "E3CC_6"]

    order = b1_wt_c + b1_wt_t + b1_ch_c + b1_ch_t + b2_wt_c + b2_wt_t + b2_ch_c + b2_ch_t
    is_b2 = np.array([0] * 11 + [1] * 11, dtype=float)
    is_ch = np.array([0] * 6 + [1] * 5 + [0] * 6 + [1] * 5, dtype=float)
    is_tau = np.array([0] * 3 + [1] * 3 + [0] * 2 + [1] * 3 + [0] * 3 + [1] * 3 + [0] * 2 + [1] * 3, dtype=float)
    inter = is_ch * is_tau
    X = np.column_stack([np.ones(22), is_b2, is_ch, is_tau, inter])

    present = [g for g in genes if g in ta_log.columns]
    per_gene = {}
    b_ch_list, b_tau_list, b_did_list, t_did_list = [], [], [], []
    dd_b1_list, dd_b2_list = [], []
    for g in present:
        y = ta_log.loc[order, g].to_numpy(float)
        beta, b_did, t_did, p_did = _ols_factorial(y, X, target_col=4)
        dd_b1 = float((ta_log.loc[b1_ch_t, g].mean() - ta_log.loc[b1_ch_c, g].mean()) - (ta_log.loc[b1_wt_t, g].mean() - ta_log.loc[b1_wt_c, g].mean()))
        dd_b2 = float((ta_log.loc[b2_ch_t, g].mean() - ta_log.loc[b2_ch_c, g].mean()) - (ta_log.loc[b2_wt_t, g].mean() - ta_log.loc[b2_wt_c, g].mean()))
        per_gene[g] = {
            "beta_intercept_b1_wt_ctrl": float(beta[0]),
            "beta_batch2": float(beta[1]),
            "beta_ch_basal": float(beta[2]),
            "beta_tau_wt_jump": float(beta[3]),
            "beta_did_tau": b_did,
            "t_did_tau": t_did,
            "p_did_tau": p_did,
            "dd_batch1": dd_b1,
            "dd_batch2": dd_b2,
        }
        b_ch_list.append(float(beta[2]))
        b_tau_list.append(float(beta[3]))
        b_did_list.append(b_did)
        t_did_list.append(t_did)
        dd_b1_list.append(dd_b1)
        dd_b2_list.append(dd_b2)

    return {
        "n_samples": 22,
        "df": 17,
        "mean_beta_ch_basal": float(np.mean(b_ch_list)) if b_ch_list else 0.0,
        "mean_beta_tau_wt_jump": float(np.mean(b_tau_list)) if b_tau_list else 0.0,
        "mean_beta_did_tau": float(np.mean(b_did_list)) if b_did_list else 0.0,
        "mean_t_did_tau": float(np.mean(t_did_list)) if t_did_list else 0.0,
        "mean_dd_batch1": float(np.mean(dd_b1_list)) if dd_b1_list else 0.0,
        "mean_dd_batch2": float(np.mean(dd_b2_list)) if dd_b2_list else 0.0,
        "per_gene": per_gene,
    }


def _did_amyl_analysis(am_log: pd.DataFrame, genes: List[str]) -> Dict[str, object]:
    wt_c = ["E3B1SAN", "E3B2SAN", "E3B3SAN"]
    wt_a = ["E3A7SAN", "E3A8SAN", "E3A9SAN"]
    ch_c = ["E3CB2SAN", "E3CB3SAN"]
    ch_a = ["E3CA7SAN", "E3CA8SAN", "E3CA9SAN"]
    order = wt_c + wt_a + ch_c + ch_a
    is_ch = np.array([0] * 6 + [1] * 5, dtype=float)
    is_am = np.array([0] * 3 + [1] * 3 + [0] * 2 + [1] * 3, dtype=float)
    inter = is_ch * is_am
    X = np.column_stack([np.ones(11), is_ch, is_am, inter])

    present = [g for g in genes if g in am_log.columns]
    per_gene = {}
    b_ch_list, b_am_list, b_did_list, t_did_list = [], [], [], []
    for g in present:
        y = am_log.loc[order, g].to_numpy(float)
        beta, b_did, t_did, p_did = _ols_factorial(y, X, target_col=3)
        per_gene[g] = {
            "beta_ch_basal": float(beta[1]),
            "beta_amyl_wt_jump": float(beta[2]),
            "beta_did_amyl": b_did,
            "t_did_amyl": t_did,
            "p_did_amyl": p_did,
        }
        b_ch_list.append(float(beta[1]))
        b_am_list.append(float(beta[2]))
        b_did_list.append(b_did)
        t_did_list.append(t_did)

    return {
        "n_samples": 11,
        "df": 7,
        "mean_beta_ch_basal": float(np.mean(b_ch_list)) if b_ch_list else 0.0,
        "mean_beta_amyl_wt_jump": float(np.mean(b_am_list)) if b_am_list else 0.0,
        "mean_beta_did_amyl": float(np.mean(b_did_list)) if b_did_list else 0.0,
        "mean_t_did_amyl": float(np.mean(t_did_list)) if t_did_list else 0.0,
        "per_gene": per_gene,
    }


def main() -> None:
    # 1. GSE338592 hiPSC PSEN1 E280A +/- APOE3ch (log2 TPM + 1)
    hi = pd.read_csv(DATA / "gse338592_hipsc_christchurch.csv.gz", index_col=0).T
    hi_log = np.log2(hi.clip(lower=0.0) + 1.0)
    rep_ch = [c for c in hi_log.index if "Ch" in c]
    rep_wt = [c for c in hi_log.index if "Ch" not in c]

    clone_rows = {
        "Ch_c1": hi_log.loc[[c for c in rep_ch if "_c1_" in c]].mean(axis=0),
        "Ch_c2": hi_log.loc[[c for c in rep_ch if "_c2_" in c]].mean(axis=0),
        "Ch_c3": hi_log.loc[[c for c in rep_ch if "_c3_" in c]].mean(axis=0),
        "WT_1": hi_log.loc["T_PS1_1"],
        "WT_2": hi_log.loc["T_PS1_2"],
        "WT_3": hi_log.loc["T_PS1_3"],
    }
    hi_clone = pd.DataFrame.from_dict(clone_rows, orient="index")

    # 2. GSE297743 humanized APOE3-R136S microglia under amyloid & tau challenge (log2 CPM + 1)
    am = pd.read_csv(DATA / "gse297743_amyloid_counts.csv.gz", index_col=0).T
    am_log = np.log2(am.clip(lower=0.0) + 1.0)
    am_ch = [c for c in am_log.index if c.startswith("E3CA")]
    am_wt = [c for c in am_log.index if c.startswith("E3A")]

    ta = pd.read_csv(DATA / "gse297743_tau_counts.csv.gz", index_col=0).T
    ta_log = np.log2(ta.clip(lower=0.0) + 1.0)
    ta_ch = [c for c in ta_log.index if c.startswith("E3CT")]
    ta_wt = [c for c in ta_log.index if c.startswith("E3T")]
    ta_e3cc = [c for c in ta_log.index if c.startswith("E3CC")]
    ta_e3wt = [c for c in ta_log.index if c.startswith("E3_")]

    hipsc_clone_res = {}
    hipsc_rep_res = {}
    mg_am_res = {}
    mg_ta_res = {}
    mg_basal_res = {}
    did_tau_res = {}
    did_amyl_res = {}
    meta_weights: Dict[str, Dict[str, float]] = {}
    did_weights: Dict[str, Dict[str, float]] = {}

    for ax_name, genes in AXES_GENES.items():
        hc = _axis_summary(hi_clone, ["Ch_c1", "Ch_c2", "Ch_c3"], ["WT_1", "WT_2", "WT_3"], genes)
        hr = _axis_summary(hi_log, rep_ch, rep_wt, genes)
        ma = _axis_summary(am_log, am_ch, am_wt, genes)
        mt = _axis_summary(ta_log, ta_ch, ta_wt, genes)
        mb = _axis_summary(ta_log, ta_e3cc, ta_e3wt, genes)
        dt = _did_tau_analysis(ta_log, genes)
        da = _did_amyl_analysis(am_log, genes)

        hipsc_clone_res[ax_name] = hc
        hipsc_rep_res[ax_name] = hr
        mg_am_res[ax_name] = ma
        mg_ta_res[ax_name] = mt
        mg_basal_res[ax_name] = mb
        did_tau_res[ax_name] = dt
        did_amyl_res[ax_name] = da

        # W_main: meta-analytic static post-challenge Hedges' g (exact backward match)
        all_g = sorted(set(hc["weights_norm"]) | set(ma["weights_norm"]) | set(mt["weights_norm"]))
        raw_m = {}
        for g in all_g:
            vals = []
            if g in hc["per_gene"]:
                vals.append(np.clip(hc["per_gene"][g]["hedges_g"], -3.0, 3.0))
            if g in ma["per_gene"]:
                vals.append(np.clip(ma["per_gene"][g]["hedges_g"], -3.0, 3.0))
            if g in mt["per_gene"]:
                vals.append(np.clip(mt["per_gene"][g]["hedges_g"], -3.0, 3.0))
            raw_m[g] = float(np.mean(vals)) if vals else 0.0
        denom_m = float(np.sum(np.abs(list(raw_m.values())))) or 1.0
        meta_weights[ax_name] = {g: float(v / denom_m) for g, v in raw_m.items()}

        # W_did: 2x2 factorial R136S x Challenge interaction weight (0.65 * t_tau + 0.35 * t_amyl)
        did_g = sorted(set(dt["per_gene"]) | set(da["per_gene"]))
        raw_d = {}
        for g in did_g:
            tt = dt["per_gene"][g]["t_did_tau"] if g in dt["per_gene"] else 0.0
            ta_v = da["per_gene"][g]["t_did_amyl"] if g in da["per_gene"] else 0.0
            raw_d[g] = float(np.clip(0.65 * tt + 0.35 * ta_v, -3.0, 3.0))
        denom_d = float(np.sum(np.abs(list(raw_d.values())))) or 1.0
        did_weights[ax_name] = {g: float(v / denom_d) for g, v in raw_d.items()}

    # Quantitative Baseline-vs-Induction Paradox breakdown on H_B (all present H_B genes)
    hb_genes = [g for g in AXES_GENES["H_B_cGAS_STING_IFN"] if g in ta_log.columns]
    hb_traj = {
        "batch1": {
            "WT_Ctrl": float(ta_log.loc[["E3B1SAN", "E3B2SAN", "E3B3SAN"], hb_genes].to_numpy().mean()),
            "WT_Tau": float(ta_log.loc[["E3T4SAN", "E3T5SAN", "E3T6SAN"], hb_genes].to_numpy().mean()),
            "Ch_Ctrl": float(ta_log.loc[["E3CB2SAN", "E3CB3SAN"], hb_genes].to_numpy().mean()),
            "Ch_Tau": float(ta_log.loc[["E3CT4SAN", "E3CT5SAN", "E3CT6SAN"], hb_genes].to_numpy().mean()),
        },
        "batch2": {
            "WT_Ctrl": float(ta_log.loc[["E3_1", "E3_2", "E3_3"], hb_genes].to_numpy().mean()),
            "WT_Tau": float(ta_log.loc[["E3_4", "E3_5", "E3_6"], hb_genes].to_numpy().mean()),
            "Ch_Ctrl": float(ta_log.loc[["E3CC_2", "E3CC_3"], hb_genes].to_numpy().mean()),
            "Ch_Tau": float(ta_log.loc[["E3CC_4", "E3CC_5", "E3CC_6"], hb_genes].to_numpy().mean()),
        },
    }
    for bk in ("batch1", "batch2"):
        d = hb_traj[bk]
        d["wt_tau_jump"] = d["WT_Tau"] - d["WT_Ctrl"]
        d["ch_tau_jump"] = d["Ch_Tau"] - d["Ch_Ctrl"]
        d["did_interaction"] = d["ch_tau_jump"] - d["wt_tau_jump"]
        d["abs_ch_minus_wt_tau"] = d["Ch_Tau"] - d["WT_Tau"]
        d["basal_ch_minus_wt"] = d["Ch_Ctrl"] - d["WT_Ctrl"]

    # Also compute exact 15-gene core IFN panel summary (matches diagnostic)
    core_ifn = [g for g in ["CGAS", "STING1", "TBK1", "IRF3", "IRF7", "IRF9", "STAT1", "STAT2", "ISG15", "IFIT1", "IFIT2", "IFIT3", "IFITM3", "MX1", "OAS1", "OAS2", "BST2", "CXCL10", "USP18", "IFIH1", "DDX58", "C3"] if g in ta_log.columns]
    ifn_n = len(core_ifn)

    frozen = {
        "frozen_before_human_holdouts": True,
        "discovery_datasets": {
            "GSE338592": {"n_clones_ch": 3, "n_reps_ch": len(rep_ch), "n_wt": len(rep_wt)},
            "GSE297743_amyloid": {"n_ch": len(am_ch), "n_wt": len(am_wt), "n_factorial_total": 11},
            "GSE297743_tau": {"n_ch": len(ta_ch), "n_wt": len(ta_wt), "n_factorial_total": 22, "n_batches": 2},
            "GSE297743_e3cc_vs_e3": {"n_ch": len(ta_e3cc), "n_wt": len(ta_e3wt)},
        },
        "meta_causal_weights": meta_weights,
        "did_interaction_weights": did_weights,
        "hipsc_clone_weights": {k: v["weights_norm"] for k, v in hipsc_clone_res.items()},
        "microglia_tau_weights": {k: v["weights_norm"] for k, v in mg_ta_res.items()},
        "microglia_amyloid_weights": {k: v["weights_norm"] for k, v in mg_am_res.items()},
        "hb_ifn_baseline_vs_induction_paradox": {
            "n_hb_genes_in_gse297743": ifn_n,
            "beta_ch_basal_mean_log2": did_tau_res["H_B_cGAS_STING_IFN"]["mean_beta_ch_basal"],
            "beta_tau_wt_jump_mean_log2": did_tau_res["H_B_cGAS_STING_IFN"]["mean_beta_tau_wt_jump"],
            "beta_did_tau_mean_log2": did_tau_res["H_B_cGAS_STING_IFN"]["mean_beta_did_tau"],
            "beta_did_amyl_mean_log2": did_amyl_res["H_B_cGAS_STING_IFN"]["mean_beta_did_amyl"],
            "trajectories": hb_traj,
        },
        "did_summary": {
            k: {
                "mean_beta_ch_basal_tau": did_tau_res[k]["mean_beta_ch_basal"],
                "mean_beta_tau_wt_jump": did_tau_res[k]["mean_beta_tau_wt_jump"],
                "mean_beta_did_tau": did_tau_res[k]["mean_beta_did_tau"],
                "mean_t_did_tau": did_tau_res[k]["mean_t_did_tau"],
                "mean_dd_batch1": did_tau_res[k]["mean_dd_batch1"],
                "mean_dd_batch2": did_tau_res[k]["mean_dd_batch2"],
                "mean_beta_did_amyl": did_amyl_res[k]["mean_beta_did_amyl"],
                "mean_t_did_amyl": did_amyl_res[k]["mean_t_did_amyl"],
                "n_neg_did_tau": int(sum(1 for d in did_tau_res[k]["per_gene"].values() if d["beta_did_tau"] < 0)),
                "n_pos_did_tau": int(sum(1 for d in did_tau_res[k]["per_gene"].values() if d["beta_did_tau"] > 0)),
            }
            for k in AXES_GENES
        },
        "did_tau_per_gene": {k: did_tau_res[k]["per_gene"] for k in AXES_GENES},
        "discovery_summary": {
            k: {
                "hipsc_clone_3v3_mean_g": hipsc_clone_res[k]["mean_hedges_g"],
                "hipsc_clone_3v3_abs_g": hipsc_clone_res[k]["mean_abs_hedges_g"],
                "hipsc_rep_7v3_abs_g": hipsc_rep_res[k]["mean_abs_hedges_g"],
                "microglia_amyloid_mean_g": mg_am_res[k]["mean_hedges_g"],
                "microglia_amyloid_abs_g": mg_am_res[k]["mean_abs_hedges_g"],
                "microglia_tau_mean_g": mg_ta_res[k]["mean_hedges_g"],
                "microglia_tau_abs_g": mg_ta_res[k]["mean_abs_hedges_g"],
                "e3cc_vs_e3_mean_g": mg_basal_res[k]["mean_hedges_g"],
                "n_up_tau": mg_ta_res[k]["n_up"],
                "n_down_tau": mg_ta_res[k]["n_down"],
                "n_up_hipsc": hipsc_clone_res[k]["n_up"],
                "n_down_hipsc": hipsc_clone_res[k]["n_down"],
            }
            for k in AXES_GENES
        },
    }
    write_json(RESULTS / "module1_frozen_christchurch_axes.json", frozen)

    # Figure F1: Static W_main vs 2x2 DiD W_did + H_B Batch 1/2 trajectory + Top 12 R136S x Tau DiD genes
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(12.8, 4.3))
    ax_keys = list(AXES_GENES.keys())
    short_lbls = ["H_A\nHSPG/\nEndolys.", "H_B\ncGAS-STING\nType-1 IFN", "H_C\nLipid/\nOXPHOS/Syn"]
    x = np.arange(3)
    w = 0.165

    ax = axes[0]
    v_hc = [hipsc_clone_res[k]["mean_hedges_g"] for k in ax_keys]
    v_am = [mg_am_res[k]["mean_hedges_g"] for k in ax_keys]
    v_ta = [mg_ta_res[k]["mean_hedges_g"] for k in ax_keys]
    v_dt = [did_tau_res[k]["mean_t_did_tau"] for k in ax_keys]
    v_da = [did_amyl_res[k]["mean_t_did_amyl"] for k in ax_keys]
    ax.bar(x - 2 * w, v_hc, width=w * 0.9, color=PALETTE["navy"], label="hiPSC 3v3 g (W_main)")
    ax.bar(x - w, v_am, width=w * 0.9, color=PALETTE["amber"], label="MG+Amyl g (W_main)")
    ax.bar(x, v_ta, width=w * 0.9, color=PALETTE["sky"], label="MG+Tau g (W_main)")
    ax.bar(x + w, v_da, width=w * 0.9, color=PALETTE["violet"], label="DiD Amyl t (W_did)")
    ax.bar(x + 2 * w, v_dt, width=w * 0.9, color=PALETTE["teal"], label="DiD Tau t (W_did)")
    ax.axhline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.set_xticks(x)
    ax.set_xticklabels(short_lbls, fontsize=7.3)
    ax.set_ylabel("Mean signed Hedges' g or OLS t_DiD")
    ax.set_title("A. Static Level vs 2×2 DiD Interaction", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="best", fontsize=5.9, ncol=1)

    ax = axes[1]
    xp2 = np.array([0, 1])
    b1 = hb_traj["batch1"]
    b2 = hb_traj["batch2"]
    ax.plot(xp2, [b1["WT_Ctrl"], b1["WT_Tau"]], "-o", color=PALETTE["navy"], lw=2.0, ms=5.5, label=f"B1 WT (Δ={b1['wt_tau_jump']:+.2f})")
    ax.plot(xp2, [b1["Ch_Ctrl"], b1["Ch_Tau"]], "-s", color=PALETTE["crimson"], lw=2.0, ms=5.5, label=f"B1 Ch (Δ={b1['ch_tau_jump']:+.2f})")
    ax.plot(xp2, [b2["WT_Ctrl"], b2["WT_Tau"]], "--o", color=PALETTE["sky"], lw=1.7, ms=5.0, label=f"B2 WT (Δ={b2['wt_tau_jump']:+.2f})")
    ax.plot(xp2, [b2["Ch_Ctrl"], b2["Ch_Tau"]], "--s", color=PALETTE["amber"], lw=1.7, ms=5.0, label=f"B2 Ch (Δ={b2['ch_tau_jump']:+.2f})")
    ax.set_xticks(xp2)
    ax.set_xticklabels(["Control", "Tau Challenge"], fontsize=8.0)
    ax.set_xlim(-0.22, 1.22)
    ymin = min(b1["WT_Ctrl"], b1["Ch_Ctrl"], b2["WT_Ctrl"], b2["Ch_Ctrl"]) - 0.35
    ymax = max(b1["WT_Tau"], b1["Ch_Tau"], b2["WT_Tau"], b2["Ch_Tau"]) + 0.85
    ax.set_ylim(ymin, ymax)
    ax.set_ylabel(f"Mean log2(CPM+1) ({ifn_n} H_B genes)")
    ax.set_title("B. H_B Baseline-vs-Induction Paradox", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="upper left", fontsize=6.4, ncol=1)
    ax.text(
        0.5, ymin + 0.12,
        f"Pooled β_Ch={did_tau_res['H_B_cGAS_STING_IFN']['mean_beta_ch_basal']:+.2f} | "
        f"β_DiD={did_tau_res['H_B_cGAS_STING_IFN']['mean_beta_did_tau']:+.2f}",
        ha="center", va="bottom", fontsize=6.4, color=PALETTE["slate"],
    )

    ax = axes[2]
    all_pg = []
    for k in ax_keys:
        for g, d in did_tau_res[k]["per_gene"].items():
            all_pg.append((abs(d["beta_did_tau"]), g, d["beta_did_tau"], d["p_did_tau"], k.split("_")[1]))
    all_pg.sort(reverse=True)
    top = all_pg[:12]
    yt = np.arange(len(top))[::-1]
    cols = [PALETTE["teal"] if row[2] < 0 else PALETTE["crimson"] for row in top]
    ax.barh(yt, [row[2] for row in top], color=cols, height=0.68, alpha=0.88)
    ax.axvline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.set_yticks(yt)
    ax.set_yticklabels([f"{row[1]} ({row[4]})" for row in top], fontsize=6.6)
    ax.set_xlabel("β_DiD,Tau (log2 CPM, R136S × Tau)")
    ax.set_title("C. Strongest Causal R136S × Tau Genes", loc="left")
    ax.grid(axis="x", alpha=0.22, linestyle="--")

    fig.suptitle("Causal Isogenic Discovery: Static W_main vs 2×2 Factorial DiD W_did Axes (GSE338592 & GSE297743)", fontsize=10.3, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F1_isogenic_christchurch_causal_axes")

    print("Study 16 Module 1 DONE (W_main + W_did frozen).")
    for k, v in frozen["did_summary"].items():
        s = frozen["discovery_summary"][k]
        print(
            f"  {k:25s}: hiPSC g={s['hipsc_clone_3v3_mean_g']:+.2f} | Tau g={s['microglia_tau_mean_g']:+.2f} | "
            f"DiD_Tau β={v['mean_beta_did_tau']:+.3f} (t={v['mean_t_did_tau']:+.2f}, B1={v['mean_dd_batch1']:+.2f}, B2={v['mean_dd_batch2']:+.2f}) | "
            f"DiD_Amyl β={v['mean_beta_did_amyl']:+.3f}"
        )


if __name__ == "__main__":
    main()

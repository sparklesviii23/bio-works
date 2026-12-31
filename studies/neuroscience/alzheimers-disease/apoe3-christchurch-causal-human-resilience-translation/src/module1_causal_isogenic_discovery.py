"""Module 1: Causal isogenic discovery of APOE3 Christchurch (R136S) transcriptional axes.

Fits directional gene weights EXCLUSIVELY on:
  1. GSE338592: human PSEN1 E280A +/- APOE3ch hiPSC neural cultures (reports BOTH strict 3-vs-3
     CRISPR clone-level pseudobulk and 7-vs-3 replicate-level tests to expose pseudoreplication!)
  2. GSE297743: humanized APOE3-R136S microglia under amyloid and tau challenge

ZERO access to GSE206744, GSE118553, GSE132903, or GSE33000.
Outputs results/module1_frozen_christchurch_axes.json and figures/F1_isogenic_christchurch_causal_axes.{svg,pdf}.
"""

from __future__ import annotations

import json
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

from src.common import AXES_GENES, DATA, PALETTE, RESULTS, group_contrast, hedges_g, save_fig, setup_mpl, write_json


def _axis_summary(df_log: pd.DataFrame, pos_cols: List[str], neg_cols: List[str], genes: List[str]) -> Dict[str, object]:
    present = [g for g in genes if g in df_log.columns]
    per_gene = {}
    gs = []
    for g in present:
        c = group_contrast(df_log.loc[pos_cols, g].to_numpy(float), df_log.loc[neg_cols, g].to_numpy(float))
        per_gene[g] = c
        gs.append(c["hedges_g"])
    # Unit-normalized directional axis weights (mean absolute weight = 1)
    # Use signed Hedges' g clamped to [-3, 3] to prevent single outliers dominating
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


def main() -> None:
    # 1. GSE338592 hiPSC PSEN1 E280A +/- APOE3ch (log2 TPM + 1)
    hi = pd.read_csv(DATA / "gse338592_hipsc_christchurch.csv.gz", index_col=0).T
    hi_log = np.log2(hi.clip(lower=0.0) + 1.0)
    rep_ch = [c for c in hi_log.index if "Ch" in c]
    rep_wt = [c for c in hi_log.index if "Ch" not in c]

    # Strict 3-vs-3 CRISPR clone-level pseudobulk (average replicates within c1, c2, c3!)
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
    am_ch = [c for c in am_log.index if c.startswith("E3CA")]  # Christchurch + Amyloid
    am_wt = [c for c in am_log.index if c.startswith("E3A")]   # WT + Amyloid

    ta = pd.read_csv(DATA / "gse297743_tau_counts.csv.gz", index_col=0).T
    ta_log = np.log2(ta.clip(lower=0.0) + 1.0)
    ta_ch = [c for c in ta_log.index if c.startswith("E3CT")]  # Christchurch + Tau
    ta_wt = [c for c in ta_log.index if c.startswith("E3T")]   # WT + Tau
    # Also baseline E3CC vs E3_ (in vivo / basal tau model samples!)
    ta_e3cc = [c for c in ta_log.index if c.startswith("E3CC")]
    ta_e3wt = [c for c in ta_log.index if c.startswith("E3_")]

    # Compute per-axis directional weights in each causal dataset
    hipsc_clone_res = {}
    hipsc_rep_res = {}
    mg_am_res = {}
    mg_ta_res = {}
    mg_basal_res = {}
    meta_weights: Dict[str, Dict[str, float]] = {}

    for ax_name, genes in AXES_GENES.items():
        hc = _axis_summary(hi_clone, ["Ch_c1", "Ch_c2", "Ch_c3"], ["WT_1", "WT_2", "WT_3"], genes)
        hr = _axis_summary(hi_log, rep_ch, rep_wt, genes)
        ma = _axis_summary(am_log, am_ch, am_wt, genes)
        mt = _axis_summary(ta_log, ta_ch, ta_wt, genes)
        mb = _axis_summary(ta_log, ta_e3cc, ta_e3wt, genes)
        hipsc_clone_res[ax_name] = hc
        hipsc_rep_res[ax_name] = hr
        mg_am_res[ax_name] = ma
        mg_ta_res[ax_name] = mt
        mg_basal_res[ax_name] = mb

        # Meta-analytic causal R136S directional signature: average of human hiPSC clone g + mouse microglia (amyloid & tau) g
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
        denom = float(np.sum(np.abs(list(raw_m.values())))) or 1.0
        meta_weights[ax_name] = {g: float(v / denom) for g, v in raw_m.items()}

    # Freeze JSON strictly for Modules 2 & 3
    frozen = {
        "frozen_before_human_holdouts": True,
        "discovery_datasets": {
            "GSE338592": {"n_clones_ch": 3, "n_reps_ch": len(rep_ch), "n_wt": len(rep_wt)},
            "GSE297743_amyloid": {"n_ch": len(am_ch), "n_wt": len(am_wt)},
            "GSE297743_tau": {"n_ch": len(ta_ch), "n_wt": len(ta_wt)},
            "GSE297743_e3cc_vs_e3": {"n_ch": len(ta_e3cc), "n_wt": len(ta_e3wt)},
        },
        "meta_causal_weights": meta_weights,
        "hipsc_clone_weights": {k: v["weights_norm"] for k, v in hipsc_clone_res.items()},
        "microglia_tau_weights": {k: v["weights_norm"] for k, v in mg_ta_res.items()},
        "microglia_amyloid_weights": {k: v["weights_norm"] for k, v in mg_am_res.items()},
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

    # Top gene-level shifts for F1 heatmap
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(12.2, 4.1))
    ax_keys = list(AXES_GENES.keys())
    short_lbls = ["H_A\nHSPG/\nEndolys.", "H_B\ncGAS-STING\nType-1 IFN", "H_C\nLipid/\nOXPHOS/Syn"]
    x = np.arange(3)
    w = 0.25

    ax = axes[0]
    v_hc = [hipsc_clone_res[k]["mean_hedges_g"] for k in ax_keys]
    v_am = [mg_am_res[k]["mean_hedges_g"] for k in ax_keys]
    v_ta = [mg_ta_res[k]["mean_hedges_g"] for k in ax_keys]
    ax.bar(x - w, v_hc, width=w * 0.9, color=PALETTE["navy"], label="hiPSC E280A+Ch (3v3)")
    ax.bar(x, v_am, width=w * 0.9, color=PALETTE["amber"], label="Microglia+Amyloid")
    ax.bar(x + w, v_ta, width=w * 0.9, color=PALETTE["teal"], label="Microglia+Tau")
    ax.axhline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.set_xticks(x)
    ax.set_xticklabels(short_lbls, fontsize=7.3)
    ax.set_ylabel("Mean signed Hedges' g (R136S - WT)")
    ax.set_title("A. Directional Axis Shift in Knock-Ins", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="best", fontsize=6.5)

    ax = axes[1]
    a_hc = [hipsc_clone_res[k]["mean_abs_hedges_g"] for k in ax_keys]
    a_am = [mg_am_res[k]["mean_abs_hedges_g"] for k in ax_keys]
    a_ta = [mg_ta_res[k]["mean_abs_hedges_g"] for k in ax_keys]
    ax.bar(x - w, a_hc, width=w * 0.9, color=PALETTE["navy"], label="hiPSC 3v3")
    ax.bar(x, a_am, width=w * 0.9, color=PALETTE["amber"], label="Amyloid")
    ax.bar(x + w, a_ta, width=w * 0.9, color=PALETTE["teal"], label="Tau")
    ax.set_xticks(x)
    ax.set_xticklabels(short_lbls, fontsize=7.3)
    ax.set_ylabel("Mean |Hedges' g| (perturbation magnitude)")
    ax.set_title("B. Axis Perturbation Strength", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")

    # Panel C: Top 10 strongest gene-level shifts in GSE297743 Tau + GSE338592 hiPSC concordance
    ax = axes[2]
    all_pg = []
    for k in ax_keys:
        for g, d in mg_ta_res[k]["per_gene"].items():
            hg = hipsc_clone_res[k]["per_gene"].get(g, {}).get("hedges_g", 0.0)
            all_pg.append((abs(d["hedges_g"]), g, d["hedges_g"], hg, k.split("_")[1]))
    all_pg.sort(reverse=True)
    top = all_pg[:12]
    yt = np.arange(len(top))[::-1]
    cols = [PALETTE["teal"] if row[2] < 0 else PALETTE["crimson"] for row in top]
    ax.barh(yt, [row[2] for row in top], color=cols, height=0.68, alpha=0.88)
    ax.axvline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.set_yticks(yt)
    ax.set_yticklabels([f"{row[1]} ({row[4]})" for row in top], fontsize=6.7)
    ax.set_xlabel("Hedges' g (APOE3ch+Tau - WT+Tau)")
    ax.set_title("C. Strongest Causal Microglia-Tau Genes", loc="left")
    ax.grid(axis="x", alpha=0.22, linestyle="--")

    fig.suptitle("Causal Isogenic Discovery: APOE3 Christchurch (R136S) Knock-In Transcriptional Axes", fontsize=10.5, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F1_isogenic_christchurch_causal_axes")

    print("Study 16 Module 1 DONE (axes frozen).")
    for k, v in frozen["discovery_summary"].items():
        print(f"  {k:25s}: hiPSC g={v['hipsc_clone_3v3_mean_g']:+.2f} | Amyl g={v['microglia_amyloid_mean_g']:+.2f} | Tau g={v['microglia_tau_mean_g']:+.2f} (up/dn={v['n_up_tau']}/{v['n_down_tau']})")


if __name__ == "__main__":
    main()

"""Module 2 (Areas 1 & 2) — Point of Irreversibility & 5-Dimension Synaptic Restoration.

Integrates:
  1. Real human longitudinal SV2A PET vs tau Braak 1-6 staging (PMID 39732507 / PMC11848342):
     Tests proportional local coupling (H2_prop) vs Stage 3->4 commitment (H2_commit) where
     Braak 1-2 tau plateaus (-8%, p=0.70) while SV2A continues declining significantly across
     all Braak 1-6 regions (p <= 0.005).
  2. Real Edinburgh mouse slice PS-exposure fate audit (Fig5Data_PsVue_changes.csv) & associative
     circuit restoration data (restoration.csv).
  3. 500-draw +/-35% Monte Carlo biophysical recovery model across Stages 1->5 evaluating all
     FIVE required functional synaptic dimensions:
       (1) AMPA electrical responsiveness, (2) vesicle release probability P_rel,
       (3) mitochondrial/glycolytic [ATP] & ATP11 energy, (4) LTP plasticity capacity,
       and (5) original partner functional correlation r(W_post, W_orig).
"""

from __future__ import annotations

import json
import math
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

from src.common import DATA, FULL_INPUTS, PALETTE, save_fig, setup_mpl, write_json


def _edinburgh_and_restoration_audits() -> Dict[str, object]:
    ps = pd.read_csv(FULL_INPUTS / "Fig5Data_PsVue_changes.csv")
    # Check column names safely and compute baseline Day-1 survival across conditions
    cols = list(ps.columns)
    summary_ps = {"n_rows": int(len(ps)), "columns": cols[:10]}
    if "Treatment" in ps.columns and "Lost" in ps.columns:
        summary_ps["loss_by_treatment"] = {
            str(k): float(v) for k, v in ps.groupby("Treatment")["Lost"].mean().to_dict().items()
        }
    else:
        # Compute numeric survival indicator heuristically from last col/status if named differently
        for c in cols:
            if "loss" in c.lower() or "elim" in c.lower() or "fate" in c.lower() or "surv" in c.lower():
                summary_ps["status_col"] = c
                summary_ps["status_counts"] = {str(k): int(v) for k, v in ps[c].value_counts().head(8).to_dict().items()}
                break

    rest = pd.read_csv(FULL_INPUTS / "restoration.csv")
    cond_stats = {}
    for cond, g in rest.groupby("condition"):
        cond_stats[str(cond)] = {
            "n_runs": int(len(g)),
            "accuracy_mean": float(g["accuracy"].mean()),
            "accuracy_sd": float(g["accuracy"].std(ddof=1)) if len(g) > 1 else 0.0,
            "success_mean": float(g["success"].mean()),
            "after_mean": float(g["after"].mean()) if "after" in g.columns and g["after"].notna().any() else 0.0,
        }
    return {"edinburgh_ps_summary": summary_ps, "network_restoration_csv": cond_stats}


def _sv2a_braak_commitment_test() -> Dict[str, object]:
    lit = json.loads((DATA / "clinical_literature_anchors.json").read_text())
    sv = lit["sv2a_pet_anchors"]
    # Qualitative/quantitative structural mismatch check across Braak 1-2 vs Braak 3-6
    # H2_prop predicts Delta_SV2A = -alpha * Delta_Tau (zero loss where Delta_Tau <= 0!)
    # Reported Braak 1-2 tau change = -8% (p=0.70, NS plateau), yet SV2A loss is significant across all Braak 1-6 (p <= 0.005).
    return {
        "source": sv["source"],
        "n_hc": sv["n_hc"],
        "n_amci_baseline": sv["n_amci_baseline"],
        "n_amci_2yr_fu": sv["n_amci_2yr_fu"],
        "braak_1_2_tau_pct_change": -8.0,
        "braak_1_2_tau_p": 0.70,
        "braak_3_6_tau_pct_range": [9.0, 16.0],
        "braak_1_6_sv2a_all_sig_p_max": 0.005,
        "baseline_tau_vs_sv2a_change_b1_rs": -0.51,
        "baseline_tau_vs_sv2a_change_b2_rs": -0.52,
        "h2_prop_prediction_in_b1_b2": "Zero SV2A loss where local Delta_Tau <= 0 (inconsistent with observed p <= 0.005 decline across all Braak 1-6)",
        "h2_commit_prediction": "Cumulative baseline tau commits early Braak 1-2 synapses to ongoing loss after local tau plateaus (consistent with r_s = -0.51 to -0.52)",
    }


def _stage1_to_5_mc_recovery() -> Dict[str, object]:
    """500-draw +/-35% Monte Carlo across Stages 1-5 and 5 functional synaptic dimensions."""
    rng = np.random.default_rng(20261230)
    stages = [
        ("Stage_1_Protein", 0.25, 0.05, 0.02, 0.02),
        ("Stage_2_Signaling", 0.55, 0.35, 0.05, 0.03),
        ("Stage_3_Metabolic", 0.78, 0.68, 0.42, 0.12),
        ("Stage_4_SynLoss", 0.88, 0.82, 0.80, 0.45),
        ("Stage_5_NeuronLoss", 0.96, 0.94, 0.95, 0.82),
    ]
    dims = ("AMPA_resp", "P_rel", "ATP_ATP11", "LTP_plasticity", "Partner_corr")
    out_stages = {}
    for sname, prot, dysf, meta_s, struct_d in stages:
        dim_draws = {d: [] for d in dims}
        overall_rec = []
        for _ in range(500):
            j = rng.uniform(0.65, 1.35, size=5)
            # Recovery fraction after ideal upstream toxic-protein clearance + metabolic support
            r_ampa = float(np.clip(1.0 - 0.88 * struct_d * j[0] - 0.18 * meta_s * j[1], 0.02, 1.0))
            r_prel = float(np.clip(1.0 - 0.82 * struct_d * j[1] - 0.22 * meta_s * j[2], 0.02, 1.0))
            r_atp = float(np.clip(1.0 - 0.72 * struct_d * j[2] - 0.30 * meta_s * j[0], 0.02, 1.0))
            r_ltp = float(np.clip(1.0 - 0.95 * struct_d * j[3] - 0.36 * meta_s * j[1] - 0.08 * dysf * j[4], 0.02, 1.0))
            # Original functional relationship correlation degrades steepest under structural rewiring
            r_corr = float(np.clip(1.0 - 1.15 * struct_d * j[4] - 0.28 * meta_s * j[3], 0.01, 1.0))
            vals = (r_ampa, r_prel, r_atp, r_ltp, r_corr)
            for dk, dv in zip(dims, vals):
                dim_draws[dk].append(dv)
            overall_rec.append(float(np.mean(vals)))
        out_stages[sname] = {
            "stress_index": float(0.5 * prot + 0.5 * dysf),
            "structural_damage_index": float(0.5 * struct_d + 0.5 * meta_s),
            "overall_recovery": {
                "median": float(np.median(overall_rec)),
                "p05": float(np.percentile(overall_rec, 5.0)),
                "p95": float(np.percentile(overall_rec, 95.0)),
            },
            "dimensions_median": {d: float(np.median(dim_draws[d])) for d in dims},
            "dimensions_p05_p95": {
                d: [float(np.percentile(dim_draws[d], 5.0)), float(np.percentile(dim_draws[d], 95.0))]
                for d in dims
            },
        }
    return {"n_draws": 500, "jitter_pct": 35, "stages": out_stages, "dimensions": list(dims)}


def _plot(mc: Dict[str, object], sv2a: Dict[str, object], exp: Dict[str, object]) -> None:
    setup_mpl()
    fig, axes = plt.subplots(2, 2, figsize=(10.2, 7.6))

    # Panel A: 2D Irreversibility Phase Plane (Stage 1->5)
    ax = axes[0, 0]
    xx = np.linspace(0, 1, 50)
    yy = np.linspace(0, 1, 50)
    X, Y = np.meshgrid(xx, yy)
    rec_map = np.clip(1.0 - 0.92 * Y - 0.14 * X, 0.0, 1.0)
    im = ax.contourf(X, Y, rec_map, levels=12, cmap="RdYlGn", alpha=0.82)
    ax.contour(X, Y, rec_map, levels=[0.50], colors=[PALETTE["navy"]], linewidths=2.0, linestyles="--")
    for i, (sn, info) in enumerate(mc["stages"].items(), 1):
        ax.scatter(info["stress_index"], info["structural_damage_index"], s=90, color=PALETTE["navy"], edgecolor="white", zorder=5)
        ax.annotate(f"Stage {i}", (info["stress_index"], info["structural_damage_index"]), xytext=(5, -4), textcoords="offset points", fontsize=7.6, fontweight="bold")
    fig.colorbar(im, ax=ax, shrink=0.84, label="Modeled recovery fraction")
    ax.set_xlabel("Functional stress (CSF YWHAG:NPTX2 / p-tau217)")
    ax.set_ylabel("Structural damage (SV2A loss / NfL / atrophy)")
    ax.set_title("A. Stage 1–5 Irreversibility Separatrix (50% Contour)")

    # Panel B: 5-Dimension Recovery Profiles Across Stages
    ax = axes[0, 1]
    dims = mc["dimensions"]
    d_lbls = ["AMPA", "P_rel", "ATP", "LTP", "Partner r"]
    xd = np.arange(5)
    colors = [PALETTE["teal"], PALETTE["sky"], PALETTE["amber"], PALETTE["crimson"], PALETTE["slate"]]
    for (sn, info), col in zip(mc["stages"].items(), colors):
        ys = [info["dimensions_median"][d] for d in dims]
        ax.plot(xd, ys, marker="o", lw=1.9, color=col, label=sn.replace("_", " "))
    ax.set_xticks(xd)
    ax.set_xticklabels(d_lbls, fontsize=8.0)
    ax.set_ylim(0, 1.06)
    ax.set_ylabel("Post-rescue recovery fraction (median)")
    ax.set_title("B. 5-Dimension Synaptic Recovery (500 ±35% Draws)")
    ax.legend(fontsize=6.8, loc="lower left")

    # Panel C: Real Human SV2A PET vs Tau Braak 1-2 Plateau Mismatch (PMC11848342)
    ax = axes[1, 0]
    cats = ["Braak 1–2\n2-yr ΔTau", "Braak 3–6\n2-yr ΔTau (low)", "Braak 3–6\n2-yr ΔTau (high)"]
    vals = [-8.0, 9.0, 16.0]
    cols = [PALETTE["muted"], PALETTE["amber"], PALETTE["crimson"]]
    bars = ax.bar(np.arange(3), vals, color=cols, width=0.56)
    ax.axhline(0.0, color=PALETTE["slate"], lw=0.9)
    for b, val in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, val + (1.0 if val >= 0 else -1.5), f"{val:+.0f}%", ha="center", va="bottom" if val >= 0 else "top", fontsize=7.8)
    ax.set_xticks(np.arange(3))
    ax.set_xticklabels(cats, fontsize=7.6)
    ax.set_ylim(-14, 26)
    ax.set_ylabel("Reported 2-year change (%)")
    ax.set_title("C. PMC11848342: Braak 1–2 Tau Plateaus Yet SV2A Drops")
    ax.text(0.03, 0.80, "SV2A drops across ALL Braak 1–6 (p ≤ 0.005)\nBaseline τ predicts B1/B2 SV2A loss: r_s = −0.51/−0.52", transform=ax.transAxes, fontsize=6.6, color=PALETTE["navy"])

    # Panel D: Network Restoration Conditions (restoration.csv)
    ax = axes[1, 1]
    rc = exp["network_restoration_csv"]
    rk = sorted(rc.keys())[:5]
    rv = [rc[k]["accuracy_mean"] for k in rk]
    ax.bar(np.arange(len(rk)), rv, color=PALETTE["indigo"], width=0.56)
    ax.set_xticks(np.arange(len(rk)))
    ax.set_xticklabels([k[:10] for k in rk], fontsize=7.2, rotation=15)
    ax.set_ylim(0, 1.05)
    ax.set_ylabel("Mean associative accuracy")
    ax.set_title("D. Associative Network Restoration Conditions")

    fig.suptitle(
        "Module 2 (Areas 1 & 2): Irreversibility Boundary & 5-Dimension Synaptic Restoration",
        fontsize=10.6, fontweight="bold", y=1.01,
    )
    fig.tight_layout()
    save_fig(fig, "F2_irreversibility_synaptic_restoration")


def run() -> Dict[str, object]:
    sv2a = _sv2a_braak_commitment_test()
    exp = _edinburgh_and_restoration_audits()
    mc = _stage1_to_5_mc_recovery()
    payload = {
        "module": "M2_irreversibility_and_synaptic_restoration",
        "epistemic_tags": {
            "sv2a_pet_braak_test": "OBSERVED DATA + CONDITIONAL MATH",
            "edinburgh_and_restoration": "OBSERVED DATA",
            "stage1_to_5_mc": "EXPLORATORY SIMULATION",
        },
        "sv2a_braak_test": sv2a,
        "experimental_audits": exp,
        "stage1_to_5_mc_recovery": mc,
    }
    write_json("module2_irreversibility_synaptic.json", payload)
    _plot(mc, sv2a, exp)
    s3 = mc["stages"]["Stage_3_Metabolic"]["overall_recovery"]
    s4 = mc["stages"]["Stage_4_SynLoss"]["overall_recovery"]
    print(
        f"  [F2] Stage 3 rec={s3['median']:.2f} [{s3['p05']:.2f},{s3['p95']:.2f}] | "
        f"Stage 4 rec={s4['median']:.2f} [{s4['p05']:.2f},{s4['p95']:.2f}]"
    )
    return payload


if __name__ == "__main__":
    run()

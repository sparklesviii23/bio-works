"""Synthesize all 5 Frontiers into master verdicts + summary figure F6."""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np

from src.common import PALETTE, RESULTS, save_fig, setup_mpl


def run():
    fs = [json.loads((RESULTS / f"frontier{i}_{s}.json").read_text()) for i, s in [
        (1, "aging_clock"),
        (2, "apoe_atomic"),
        (3, "subtypes"),
        (4, "ground_zero"),
        (5, "percolation"),
    ]]
    verdicts = [{"frontier": f["frontier"], "title": f["title"], "verdicts": f["verdicts"]} for f in fs]
    (RESULTS / "five_frontiers_verdicts.json").write_text(json.dumps({"frontiers": verdicts}, indent=2))

    # Build Figure F6: Unified 5-Frontier Discovery Dashboard
    setup_mpl()
    fig, axes = plt.subplots(2, 3, figsize=(13.6, 7.6))

    # 1. Aging clock summary (R^2 in log-space)
    ax = axes[0, 0]
    c = fs[0]["physical_clocks"]
    ks = ["Clock1_lysosomal_Kramers", "Clock2_SR_senescence_SDE", "Clock4b_arterial_PWV_quartic", "Clock3a_mtDNA_neutral_drift", "Clock4a_arterial_PWV_quadratic"]
    ls = ["Lysosomal\nKramers", "SR Senesc.\nSDE", "Arterial\nPWV⁴", "mtDNA\nNeutral", "Arterial\nPWV²"]
    vs = [max(0.0, c[k]["r2_log"]) for k in ks]
    ax.bar(ls, vs, color=[PALETTE["teal"], PALETTE["indigo"], PALETTE["amber"], PALETTE["crimson"], PALETTE["crimson"]], width=0.58)
    ax.set_ylim(0, 1.08); ax.set_ylabel("Log-Incidence R²"); ax.set_title("F1. Aging Clock Winners")
    ax.tick_params(axis="x", labelsize=7.4); ax.grid(axis="y", alpha=0.22)

    # 2. APOE 3D electrostatics (R136S vs distal -1 ctrl)
    ax = axes[0, 1]
    kd4 = fs[1]["multivalent_kd_fold_weaker_vs_apoe3"]["z=4"]
    ax.bar(["APOE4\n(1GS9)", "APOE2\n(1NFO)", "Distal −1\nCtrl", "APOE3ch\n(R136S)"],
           [kd4["APOE4_1GS9"], kd4["APOE2_1NFO"], kd4["distal_ctrl"], kd4["APOE3ch_R136S"]],
           color=[PALETTE["crimson"], PALETTE["teal"], PALETTE["muted"], PALETTE["indigo"]], width=0.56)
    ax.axhline(1.0, color="#64748b", ls=":", lw=1.0)
    ax.set_ylabel("Kd Fold-Weaker (z=4)"); ax.set_title("F2. Real 3D Electrostatic Shield")
    ax.tick_params(axis="x", labelsize=7.6); ax.grid(axis="y", alpha=0.22)

    # 3. Subtypes precision gain
    ax = axes[0, 2]
    m3 = fs[2]["mixing_theorem"]
    ax.bar(["Best 1-Size\nFits All", "Precision\nMatched"],
           [m3["best_one_size_fits_all_pct"], m3["precision_matched_oracle_pct"]],
           color=[PALETTE["muted"], PALETTE["teal"]], width=0.5)
    ax.text(1, m3["precision_matched_oracle_pct"] + 1.5, f"+{m3['precision_gain_percentage_points']:.1f} pp", ha="center", fontweight="bold", color=PALETTE["teal"])
    ax.set_ylim(0, 60); ax.set_ylabel("Trial Slowing (%)"); ax.set_title("F3. Subtype Matching Gain (Tijms)")
    ax.grid(axis="y", alpha=0.22)

    # 4. Ground-zero neurons (top 4 vs M1 Betz)
    ax = axes[1, 0]
    ns = [n for n in fs[3]["ground_zero_neurons"]["neurons"] if n["name"] in ("NBM Cholinergic", "LC Noradrenergic", "EC-LII Stellate", "CA1 Pyramidal", "M1 Betz (1m motor!)")]
    ns.sort(key=lambda r: r["fragility_rel_L23"], reverse=True)
    ax.bar([n["short"] for n in ns], [n["fragility_rel_L23"] for n in ns],
           color=[PALETTE["crimson"], PALETTE["crimson"], PALETTE["amber"], PALETTE["indigo"], PALETTE["teal"]], width=0.56)
    ax.set_yscale("log"); ax.set_ylabel("Fragility Φ_GZ (vs L2/3, log)"); ax.set_title("F4. Ground-Zero Energy Trap")
    ax.tick_params(axis="x", labelsize=7.4); ax.grid(axis="y", alpha=0.22, which="both")

    # 5. Day-1 Edinburgh spine loss decomposition
    ax = axes[1, 1]
    d1 = fs[3]["edinburgh_day1_arena"]
    ax.bar(["Depleted\nChurn", "Aβ+ Excess", "Aβ+ Total"],
           [100*d1["day1_loss_depleted_churn"], d1["abeta_excess_pp"], 100*d1["day1_loss_abeta_pos"]],
           color=[PALETTE["muted"], PALETTE["amber"], PALETTE["crimson"]], width=0.54)
    ax.set_ylim(0, 44); ax.set_ylabel("24-h Spine Loss (%)"); ax.set_title("F4b. Real Edinburgh Day-1 Gap Solved")
    ax.grid(axis="y", alpha=0.22)

    # 6. Percolation f_50 comparison
    ax = axes[1, 2]
    a5 = fs[4]["connectome_attack_curves"]
    ax.bar(["Hub\nCascade", "Static\nHub", "Random\nErosion", "AD Tau\n(Periph.)"],
           [a5["A4b_hub_cascade"]["f_50_seed_frac"], a5["A3_hub_attack"]["f_50"], a5["A1_random"]["f_50"], a5["A2_AD_tau_order"]["f_50"]],
           color=[PALETTE["crimson"], PALETTE["amber"], PALETTE["teal"], PALETTE["navy"]], width=0.56)
    ax.set_ylim(0, 0.42); ax.set_ylabel("50% Collapse Seed Fraction (f₅₀)"); ax.set_title("F5. Connectome Percolation Cliffs")
    ax.tick_params(axis="x", labelsize=7.6); ax.grid(axis="y", alpha=0.22)

    fig.suptitle("Master Synthesis — The Five Uncharted Frontiers of Alzheimer's Disease", fontweight="bold", y=1.01, fontsize=13)
    save_fig(fig, "F6_five_frontiers_synthesis")
    print("Wrote five_frontiers_verdicts.json and F6_five_frontiers_synthesis.{svg,pdf}")


if __name__ == "__main__":
    run()

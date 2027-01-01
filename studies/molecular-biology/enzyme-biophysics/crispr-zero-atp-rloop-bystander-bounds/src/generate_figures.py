#!/usr/bin/env python3
"""
Generate 5 Multi-Panel Publication Figures (PDF, SVG, PNG) for
Zero-ATP CRISPR R-Loop Zipping Proofreading, Speed-Specificity Ceiling & Base-Editor Bystander Purity Bounds.

Figures generated in figures/:
  - F1_rloop_harmonic_pareto_ceiling.{pdf,svg,png}
  - F2_nucleaseq_positional_masking_hifi_tradeoff.{pdf,svg,png}
  - F3_dual_mismatch_epistasis_and_pdb16_audit.{pdf,svg,png}
  - F4_behive_bystander_purity_envelope.{pdf,svg,png}
  - F5_cell_invariance_narrow_window_and_rloop_deamination.{pdf,svg,png}
  - F6_cellular_repair_and_chromatin_atp_rescue.{pdf,svg,png}
"""

import json
import math
import os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
FIG_DIR = os.path.join(STUDY_DIR, "figures")

# Okabe-Ito colorblind-safe publication palette
PAL = {
    "navy": "#1B365D",
    "blue": "#0072B2",
    "sky": "#56B4E9",
    "teal": "#009E73",
    "amber": "#E69F00",
    "vermilion": "#D55E00",
    "purple": "#CC79A7",
    "slate": "#5A6772",
    "light": "#F4F6F8",
}

plt.rcParams.update({
    "font.family": "sans-serif",
    "font.sans-serif": ["DejaVu Sans", "Arial", "Helvetica"],
    "font.size": 9.5,
    "axes.titlesize": 10.5,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.5,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 8.5,
    "legend.fontsize": 8.2,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.grid": True,
    "grid.alpha": 0.25,
    "grid.linestyle": "--",
    "savefig.dpi": 300,
})


def load_res(name: str) -> dict:
    with open(os.path.join(RES_DIR, name), encoding="utf-8") as fh:
        return json.load(fh)


def save_all_formats(fig, stem: str) -> None:
    os.makedirs(FIG_DIR, exist_ok=True)
    for ext in ("pdf", "svg", "png"):
        fig.savefig(os.path.join(FIG_DIR, f"{stem}.{ext}"), bbox_inches="tight", pad_inches=0.14)
    plt.close(fig)


def build_f1(m1: dict) -> None:
    """F1: Exact 1D Birth-Death R-Loop Harmonic Splitting & Zero-ATP Speed-Specificity Pareto Ceiling."""
    fig, axes = plt.subplots(1, 3, figsize=(14.2, 4.3), constrained_layout=True)

    # Panel A: Harmonic splitting probability h(m) across R-loop states m = 0..21
    ax = axes[0]
    M = 20
    states = np.arange(0, M + 2)
    configs = [
        ("WT On-Target (fast HNH, $R_{\\mathrm{on}}=0.25$)", 0.08, [0.85] * 20, 0.02, PAL["blue"], "-"),
        ("Seed Mismatch bp 3 ($\\lambda=45$)", 0.08, [0.85] * 2 + [38.0] + [0.85] * 17, 0.02, PAL["vermilion"], "--"),
        ("Distal Mismatch bp 19 (WT, masked)", 0.08, [0.85] * 18 + [38.0, 0.85], 0.02, PAL["amber"], "-."),
        ("Distal Mismatch bp 19 (HiFi $c=25$, unmasked)", 0.08, [0.85] * 18 + [38.0, 0.85], 0.50, PAL["teal"], ":"),
    ]
    for label, w0, ratios, c_term, col, ls in configs:
        W = [w0]
        for r in ratios[:-1]:
            W.append(W[-1] * r)
        W.append(W[-1] * ratios[-1] * (c_term / 0.02))
        pref = [0.0]
        for w in W:
            pref.append(pref[-1] + w)
        R_tot = pref[-1]
        h = np.array([(1.0 + p) / (1.0 + R_tot) for p in pref])
        ax.plot(states, h, color=col, linestyle=ls, linewidth=2.1, label=label)
    ax.set_xlabel("R-Loop Hybridization State $m$ (0=PAM, 21=Cleaved)")
    ax.set_ylabel("Cleavage Splitting Probability $h(m)$")
    ax.set_title("A. 1D Birth-Death Harmonic Splitting (Thm 1)")
    ax.set_ylim(-0.02, 1.05)
    ax.legend(loc="lower right", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.5)

    # Panel B: Universal Zero-ATP Speed-Specificity Pareto Ceiling (Thm 2)
    ax = axes[1]
    p_grid = np.linspace(0.001, 0.999, 300)
    for lam, col in [(10.0, PAL["sky"]), (50.0, PAL["blue"]), (250.0, PAL["navy"]), (1000.0, PAL["vermilion"])]:
        s_max = 1.0 + (lam - 1.0) * (1.0 - p_grid)
        ax.plot(p_grid, s_max, color=col, linewidth=2.2, label=f"$\\lambda = {int(lam)}$ ($\\Delta\\Delta G = {math.log(lam):.1f}\\,k_BT$)")
        if lam == 250.0:
            ax.fill_between(p_grid, 1.0, s_max, color=col, alpha=0.09)
    ax.set_yscale("log")
    ax.set_xlabel("On-Target Cleavage Commitment $p_{\\mathrm{clv}}(R_{\\mathrm{on}})$")
    ax.set_ylabel("Maximum Specificity $S = p_{\\mathrm{clv,on}} / p_{\\mathrm{clv,off}}$")
    ax.set_title("B. Zero-ATP Speed-Specificity Ceiling (Thm 2)")
    ax.set_xlim(0.0, 1.0)
    ax.set_ylim(1.0, 1400.0)
    ax.annotate("Forbidden without\nexternal $\\Delta\\mu_{\\mathrm{ATP}} > 0$", xy=(0.74, 240), fontsize=8.3, color=PAL["vermilion"], fontweight="bold")
    ax.legend(loc="lower left", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.6)

    # Panel C: Positional Tail-Weight Decay & HNH Checkpoint Unmasking (Thm 3 & 4)
    ax = axes[2]
    pos = np.arange(1, 21)
    for c_val, col, lbl in [
        (1.0, PAL["amber"], "Fast catalysis ($c=1$, WT Cas9)"),
        (5.0, PAL["blue"], "Moderate HNH barrier ($c=5$)"),
        (25.0, PAL["teal"], "Strong HNH checkpoint ($c=25$, HiFi)"),
        (100.0, PAL["navy"], "Slow catalysis limit ($c=100$)"),
    ]:
        base_w = np.exp(-0.14 * np.arange(0, 20))
        base_w[-1] = 0.015 * c_val
        r_on = float(np.sum(base_w))
        lam_mm = 40.0
        s_pos = np.array([
            1.0 + (1.0 - 1.0 / (1.0 + r_on)) * ((lam_mm - 1.0) * float(np.sum(base_w[s - 1:])) / r_on)
            for s in pos
        ])
        ax.plot(pos, s_pos, marker="o", markersize=3.5, linewidth=1.9, color=col, label=lbl)
    ax.axvspan(16.5, 20.4, color=PAL["amber"], alpha=0.12, label="PAM-distal zone (17-20)")
    ax.set_xlabel("Mismatch Protospacer Position $s$ (1=PAM Seed, 20=Distal)")
    ax.set_ylabel("Theoretical Specificity Ratio $S(s)$")
    ax.set_title("C. Tail-Weight Masking & HNH Unmasking (Thm 3-4)")
    ax.legend(loc="lower left", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.5)

    save_all_formats(fig, "F1_rloop_harmonic_pareto_ceiling")


def build_f2(m2: dict) -> None:
    """F2: Empirical 29,964-Target NucleaSeq Positional Specificity, Binding-Cleavage Masking, and HiFi Pareto Shift."""
    fig, axes = plt.subplots(1, 3, figsize=(14.4, 4.4), constrained_layout=True)

    profiles = m2["positional_profiles_spcas9"]
    v_meta = [
        ("wtCas9", "WT SpCas9", PAL["amber"], "o"),
        ("SpCas9_HF1", "SpCas9-HF1", PAL["blue"], "s"),
        ("HypaCas9", "HypaCas9", PAL["purple"], "^"),
        ("eSpCas9_1_1", "eSpCas9(1.1)", PAL["teal"], "D"),
    ]

    # Panel A: Positional single-mismatch cleavage specificity profile bp 1..20
    ax = axes[0]
    for vk, vlabel, col, mk in v_meta:
        rows = profiles[vk]
        xs = [r["position"] for r in rows]
        ys = [r["mean_log10_S"] for r in rows]
        ax.plot(xs, ys, color=col, marker=mk, markersize=4.0, linewidth=1.9, label=vlabel)
    ax.axvspan(0.6, 8.4, color=PAL["blue"], alpha=0.06)
    ax.axvspan(16.6, 20.4, color=PAL["vermilion"], alpha=0.08)
    ax.axhline(0.0, color=PAL["slate"], linewidth=1.0, linestyle=":")
    ax.text(4.5, 0.08, "PAM Seed (1-8)", ha="center", fontsize=8.0, color=PAL["navy"], fontweight="bold")
    ax.text(18.5, 2.30, "Distal\n(17-20)", ha="center", fontsize=7.9, color=PAL["vermilion"], fontweight="bold")
    ax.set_ylim(-0.20, 2.55)
    ax.set_xlabel("Protospacer Position from PAM (bp)")
    ax.set_ylabel("Mean Cleavage Specificity $\\log_{10} S$")
    ax.set_title("A. NucleaSeq Positional Specificity Profile")
    ax.legend(loc="upper left", frameon=True, facecolor="white", framealpha=0.94, fontsize=7.8)

    # Panel B: WT SpCas9 dCas9 Binding Penalty (dABA) vs Active Cleavage Specificity + Cas12a Cross-Ortholog
    ax = axes[1]
    wt_rows = profiles["wtCas9"]
    xs = [r["position"] for r in wt_rows]
    wt_aba = [r["mean_dABA_kBT"] for r in wt_rows]
    wt_clv = [r["mean_log10_S"] for r in wt_rows]
    c12_clv = [r["mean_log10_S"] for r in m2["ascas12a_cross_ortholog_summary"]["positional_profile"]]

    ax.plot(xs, wt_clv, color=PAL["amber"], marker="o", markersize=4.2, linewidth=2.0, label="WT SpCas9 $\\log_{10} S_{\\mathrm{clv}}$")
    ax.plot(xs, wt_aba, color=PAL["navy"], marker="s", markersize=3.8, linestyle="--", linewidth=1.8, label="WT dCas9 $\\Delta\\mathrm{ABA}$ ($k_BT$)")
    ax.plot(xs, c12_clv, color=PAL["vermilion"], marker="^", markersize=3.8, linestyle="-.", linewidth=1.7, label="WT AsCas12a $\\log_{10} S_{\\mathrm{clv}}$")
    ax.axhline(0.0, color=PAL["slate"], linewidth=1.0, linestyle=":")
    ax.set_xlabel("Position Relative to Cognate PAM (bp 1..20)")
    ax.set_ylabel("Specificity / Binding Penalty")
    ax.set_title("B. Binding-Cleavage Masking & Cas12a Ortholog")
    ax.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.8)

    # Panel C: Empirical On-Target Speed vs PAM-Distal (17-20) Specificity Trade-Off (Thm 4)
    ax = axes[2]
    pareto = m2["hifi_checkpoint_pareto_table"]
    color_map = {"wtCas9": PAL["amber"], "SpCas9_HF1": PAL["blue"], "HypaCas9": PAL["purple"], "eSpCas9_1_1": PAL["teal"]}
    label_map = {"wtCas9": "WT SpCas9", "SpCas9_HF1": "SpCas9-HF1", "HypaCas9": "HypaCas9", "eSpCas9_1_1": "eSpCas9(1.1)"}
    offsets = {"wtCas9": (-0.11, 0.65), "SpCas9_HF1": (-0.12, 0.55), "HypaCas9": (-0.09, -1.15), "eSpCas9_1_1": (0.02, -0.85)}

    # Overlay fitted Theorem 4 linear checkpoint trajectory S(p_rel)
    xs_emp = np.array([row["on_target_speed_ratio_vs_wt"] for row in pareto])
    ys_emp = np.array([row["distal_17_20_geometric_mean_S"] for row in pareto])
    slope, intercept = np.polyfit(xs_emp, ys_emp, 1)
    x_line = np.linspace(0.58, 1.04, 100)
    ax.plot(x_line, slope * x_line + intercept, color=PAL["slate"], linestyle="--", linewidth=1.6, label="Thm 4 HNH checkpoint trend")

    for row in pareto:
        vn = row["variant"]
        xv = row["on_target_speed_ratio_vs_wt"]
        yv = row["distal_17_20_geometric_mean_S"]
        ax.scatter([xv], [yv], s=110, color=color_map[vn], edgecolor="black", linewidth=0.9, zorder=5)
        dx, dy = offsets[vn]
        ax.annotate(
            f"{label_map[vn]}\n({yv:.2f}x distal $S$)",
            xy=(xv, yv),
            xytext=(xv + dx, yv + dy),
            fontsize=8.1,
            fontweight="bold",
            color=color_map[vn],
        )
    ax.set_xlim(0.56, 1.11)
    ax.set_ylim(0.0, 11.2)
    ax.set_xlabel("Matched On-Target Cleavage Rate Ratio ($k_{\\mathrm{on}} / k_{\\mathrm{on,WT}}$)")
    ax.set_ylabel("PAM-Distal (bp 17-20) Geometric Mean $S$")
    ax.set_title("C. Empirical Speed vs. Distal Unmasking (Thm 4)")
    ax.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.92)

    save_all_formats(fig, "F2_nucleaseq_positional_masking_hifi_tradeoff")


def build_f3(m2: dict, m3: dict) -> None:
    """F3: Dual-Mismatch Epistasis Sign Flip (13,680 Pairs) & 16-Structure RCSB PDB 3D Checkpoint Audit."""
    fig, axes = plt.subplots(1, 3, figsize=(14.6, 4.6), constrained_layout=True)

    # Panel A: Dual-Mismatch Sub-Multiplicative Fraction Across Region Pairs & Variants (Thm 5A vs 5B)
    ax = axes[0]
    pclasses = [
        ("seed_1_8_x_seed_1_8", "Seed x\nSeed"),
        ("seed_1_8_x_central_9_16", "Seed x\nCentral"),
        ("seed_1_8_x_distal_17_20", "Seed x\nDistal"),
        ("central_9_16_x_distal_17_20", "Central x\nDistal"),
        ("distal_17_20_x_distal_17_20", "Distal x\nDistal"),
    ]
    x = np.arange(len(pclasses))
    w = 0.20
    ep = m2["dual_mismatch_epistasis"]
    for idx, (vk, vlbl, col) in enumerate([
        ("wtCas9", "WT SpCas9", PAL["amber"]),
        ("eSpCas9_1_1", "eSpCas9(1.1)", PAL["teal"]),
        ("HypaCas9", "HypaCas9", PAL["purple"]),
        ("SpCas9_HF1", "SpCas9-HF1", PAL["blue"]),
    ]):
        vals = [ep[vk]["by_region_pair"][pc]["fraction_submultiplicative_S12_lt_S1S2"] for pc, _ in pclasses]
        ax.bar(x + (idx - 1.5) * w, vals, width=w, color=col, edgecolor="white", linewidth=0.5, label=vlbl)
    ax.axhline(0.50, color=PAL["vermilion"], linestyle="--", linewidth=1.2, label="Multiplicative null (0.50)")
    ax.set_xticks(x)
    ax.set_xticklabels([lbl for _, lbl in pclasses], fontsize=8.0)
    ax.set_ylim(0.0, 1.04)
    ax.set_ylabel("Fraction Sub-Multiplicative ($S_{12} < S_1 S_2$)")
    ax.set_title("A. Dual-Mismatch Epistasis Sign Flip (Thm 5)")
    ax.legend(loc="upper left", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.3, ncol=2)

    # Panel B: 16-Structure RCSB PDB Catalytic His840-to-DNA Scissile Phosphate Distance
    ax = axes[1]
    structs = [s for s in m3["structures"] if s["min_catalytic_ca_to_dna_P_A"] is not None]
    structs_sorted = sorted(structs, key=lambda s: s["min_catalytic_ca_to_dna_P_A"])
    docked_set = set(m3["hnh_docking_geometry_comparison"]["docked_pdb_ids"])

    y_idx = np.arange(len(structs_sorted))
    dists = [s["min_catalytic_ca_to_dna_P_A"] for s in structs_sorted]
    bar_cols = []
    labels = []
    for s in structs_sorted:
        pid = s["pdb_id"]
        trap_mark = "*" if len(s["catalytic_trap_flags"]) > 0 else ""
        labels.append(f"{pid}{trap_mark}")
        if pid in docked_set:
            bar_cols.append(PAL["teal"])
        elif pid == "6VPC":
            bar_cols.append(PAL["purple"])
        elif pid in ("7S4U", "7Z4L", "7Z4K"):
            bar_cols.append(PAL["blue"])
        elif pid == "5B43":
            bar_cols.append(PAL["amber"])
        else:
            bar_cols.append(PAL["slate"])

    ax.barh(y_idx, dists, color=bar_cols, edgecolor="none", height=0.72)
    ax.set_yticks(y_idx)
    ax.set_yticklabels(labels, fontsize=8.0)
    ax.axvline(11.5, color=PAL["vermilion"], linestyle="--", linewidth=1.2)
    ax.text(12.2, 1.1, "Active HNH\ndocking gate\n(11.5 \u00c5)", fontsize=7.9, color=PAL["vermilion"], fontweight="bold")
    ax.set_xlabel("Catalytic Anchor $C_\\alpha$ to Nearest DNA $\\mathrm{P}$ (\u00c5)")
    ax.set_title("B. 16-PDB Catalytic Docking Distance (*=Trap)")

    # Panel C: REC3 Distal Duplex Sensing Contacts vs Resolution & ABE8e 6VPC Pocket Summary
    ax = axes[2]
    cas9_s = [s for s in m3["structures"] if s["uniprot_ref"] == "Q99ZW2" and s["min_catalytic_ca_to_dna_P_A"] is not None]
    pdb_lbl_offsets = {
        "4UN3": (-27, 5),
        "5B2R": (-27, -9),
        "5FQ5": (5, 2),
        "4OO8": (5, -4),
        "6O0Y": (6, 10),
        "7S4X": (6, 1),
        "7Z4J": (6, -9),
        "6VPC": (-26, -6),
        "7S4U": (5, -7),
    }
    for s in cas9_s:
        pid = s["pdb_id"]
        xv = s["rec3_domain_na_contacts_lt_8p5A"]
        yv = s["min_catalytic_ca_to_dna_P_A"]
        col = PAL["teal"] if pid in docked_set else (PAL["purple"] if pid == "6VPC" else (PAL["blue"] if pid in ("7S4U", "7Z4L", "7Z4K") else PAL["amber"]))
        ax.scatter([xv], [yv], s=85, color=col, edgecolor="black", linewidth=0.8, zorder=4)
        ox, oy = pdb_lbl_offsets.get(pid, (5, 3))
        ax.annotate(pid, (xv, yv), xytext=(ox, oy), textcoords="offset points", fontsize=7.6)

    abe_s = [s for s in m3["structures"] if s["pdb_id"] == "6VPC"][0]
    tp = abe_s["tada_base_editor_pocket"]
    if tp:
        box_txt = (
            f"6VPC (ABE8e ssDNA Pocket)\n"
            f"TadA-8e chains: {','.join(tp['tada_chains'])}\n"
            f"ssDNA P <10 \u00c5: {tp['dna_phosphates_within_10A_of_tada']} nt (window 4-8)\n"
            f"Min TadA-DNA: {tp['min_tada_ca_to_ssdna_P_A']:.2f} \u00c5"
        )
        ax.text(
            0.03, 0.04, box_txt, transform=ax.transAxes, fontsize=7.6,
            bbox=dict(boxstyle="round,pad=0.35", facecolor=PAL["light"], edgecolor=PAL["purple"], alpha=0.95),
        )
    ax.set_xlim(3, 43)
    ax.set_xlabel("REC3 Domain Contacts (<8.5 \u00c5) to RNA/DNA Backbone")
    ax.set_ylabel("His840/Ala840 $C_\\alpha$ to DNA $\\mathrm{P}$ (\u00c5)")
    ax.set_title("C. REC3 Sensing Contacts & ABE8e Bubble")

    save_all_formats(fig, "F3_dual_mismatch_epistasis_and_pdb16_audit")


def build_f4(m1: dict, m4: dict) -> None:
    """F4: Theorem 6 Base-Editor Single-Edit Bystander Purity Envelopes vs >20,000 Sequenced BE-Hive Loci."""
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.4), constrained_layout=True)

    # Panel A: Theoretical (1 - u)*u^B trajectories + empirical BE-Hive scatter across B = 1, 2, 3
    ax = axes[0]
    u_grid = np.linspace(0.0, 1.0, 300)
    b_styles = [
        (1, "B = 1 (ceiling 1/4 = 0.250)", PAL["blue"]),
        (2, "B = 2 (ceiling 4/27 = 0.148)", PAL["amber"]),
        (3, "B = 3 (ceiling 27/256 = 0.105)", PAL["vermilion"]),
    ]
    sample = m4["scatter_sample"]
    for b_val, lbl, col in b_styles:
        y_curve = (1.0 - u_grid) * (u_grid ** b_val)
        ax.plot(u_grid, y_curve, color=col, linewidth=2.2, label=lbl)
        u_star = b_val / (b_val + 1.0)
        y_star = (b_val ** b_val) / ((b_val + 1.0) ** (b_val + 1.0))
        ax.scatter([u_star], [y_star], color=col, edgecolor="black", s=65, zorder=6)
        # Plot empirical scatter points with comparable bystander rate (rho >= 0.85 * B)
        pts = [p for p in sample if p["B_window"] == b_val and p["rho"] >= 0.85 * b_val]
        if pts:
            ax.scatter(
                [p["u_focal_survival"] for p in pts],
                [p["Y_pure"] for p in pts],
                color=col, alpha=0.35, s=16, zorder=3,
            )
    ax.set_xlabel("Focal Target Unedited Survival $u = 1 - p_{\\mathrm{focal}}$")
    ax.set_ylabel("Pure Single-Edit Yield $Y_{\\mathrm{pure}}$")
    ax.set_title("A. Active-Site Bystander Purity Wall (Thm 6)")
    ax.set_xlim(0.0, 1.0)
    ax.set_ylim(0.0, 0.31)
    ax.legend(loc="upper left", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.8)

    # Panel B: Empirical 95th-Percentile Envelope vs Bystander Count B = 1,2,3,4+ Across 4 Editors
    ax = axes[1]
    eb = m4["by_editor_and_bystander_count"]
    ed_styles = [
        ("eA3A-BE4", PAL["teal"], "o"),
        ("ABE", PAL["blue"], "s"),
        ("BE4", PAL["amber"], "^"),
        ("evoAPOBEC1-BE4", PAL["vermilion"], "D"),
    ]
    for ed, col, mk in ed_styles:
        rows = [r for r in eb[ed]["by_bystander_count"] if r["B_bin"] != "0"]
        xs = [1, 2, 3, 4][:len(rows)]
        ys = [r["p95_Y_pure"] for r in rows]
        ax.plot(xs, ys, color=col, marker=mk, markersize=5.2, linewidth=2.0, label=f"{ed} ($p_{{95}}$)")
    th_x = [1, 2, 3, 4]
    th_y = [(b ** b) / ((b + 1) ** (b + 1)) for b in th_x]
    ax.plot(th_x, th_y, color=PAL["navy"], linestyle="--", linewidth=2.1, marker="*", markersize=8, label="Thm 6 $r=1$ ceiling")
    ax.set_xticks([1, 2, 3, 4])
    ax.set_xticklabels(["1", "2", "3", "4+"])
    ax.set_ylim(0.0, 0.285)
    ax.set_xlabel("Active-Window Bystander Count $B \\geq 1$")
    ax.set_ylabel("95th-Percentile Pure Yield $Y_{\\mathrm{pure}}$")
    ax.set_title("B. BE-Hive Upper Envelope Across $B \\geq 1$")
    ax.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.6)

    # Panel C: Continuous Rate-Ratio Ceiling C(rho) vs Observed Y_pure Across All Sampled B >= 1 Loci
    ax = axes[2]
    rho_grid = np.logspace(-2.2, 1.3, 300)
    c_rho = (1.0 / (1.0 + rho_grid)) * ((rho_grid / (1.0 + rho_grid)) ** rho_grid)
    ax.plot(rho_grid, c_rho, color=PAL["navy"], linewidth=2.4, label="Exact rate-ratio ceiling $C(\\rho)$")
    ax.fill_between(rho_grid, 0.0, c_rho, color=PAL["sky"], alpha=0.14)

    ed_col = {"eA3A-BE4": PAL["teal"], "ABE": PAL["blue"], "BE4": PAL["amber"], "evoAPOBEC1-BE4": PAL["vermilion"]}
    for ed, col in ed_col.items():
        pts = [p for p in sample if p["B_window"] >= 1 and p["editor"] == ed and p["rho"] > 0.006]
        ax.scatter([p["rho"] for p in pts], [p["Y_pure"] for p in pts], color=col, alpha=0.50, s=18, label=ed)

    ax.set_xscale("log")
    ax.set_xlim(0.006, 20.0)
    ax.set_ylim(0.0, 0.92)
    ax.set_xlabel("Empirical Bystander-to-Target Hazard Ratio $\\rho = B_{\\mathrm{eff}} / r$")
    ax.set_ylabel("Observed Pure Single-Edit Yield $Y_{\\mathrm{pure}}$")
    ax.set_title("C. Continuous Rate-Weighted Envelope (Thm T6/T8)")
    ax.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.6)

    save_all_formats(fig, "F4_behive_bystander_purity_envelope")


def build_f5(m1: dict, m4: dict) -> None:
    """F5: Cell-Heterogeneity Invariance (HEK293T vs U2OS), Narrow-Window Gain, and Coupled R-Loop Visit Ceiling."""
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.4), constrained_layout=True)

    # Panel A: Theorem 7 Cross-Cell-Type Compliance (HEK293T vs U2OS 99th-Percentile & Compliance Rate)
    ax = axes[0]
    cinv = m4["cell_type_heterogeneity_invariance"]
    editors = ["eA3A-BE4", "ABE", "BE4", "evoAPOBEC1-BE4"]
    x = np.arange(len(editors))
    w = 0.34
    hek_p99 = [cinv[e]["HEK293T_p99_Y_pure"] for e in editors]
    u2os_p99 = [cinv[e]["U2OS_p99_Y_pure"] for e in editors]
    ax.bar(x - w / 2, hek_p99, width=w, color=PAL["blue"], label="HEK293T ($p_{99}\\;Y_{\\mathrm{pure}},\\;B\\geq 1$)")
    ax.bar(x + w / 2, u2os_p99, width=w, color=PAL["sky"], edgecolor=PAL["navy"], linewidth=0.6, label="U2OS ($p_{99}\\;Y_{\\mathrm{pure}},\\;B\\geq 1$)")
    for idx, e in enumerate(editors):
        fc = cinv[e]["HEK293T_frac_within_rate_ceiling"] * 100.0
        ax.text(idx, max(hek_p99[idx], u2os_p99[idx]) + 0.02, f"{fc:.1f}%\n<=C(rho)", ha="center", fontsize=7.5, color=PAL["navy"])
    ax.set_xticks(x)
    ax.set_xticklabels(["eA3A", "ABE", "BE4", "evoAPOBEC"], fontsize=8.5)
    ax.set_ylim(0.0, 0.96)
    ax.set_ylabel("99th-Percentile Pure Yield ($B \\geq 1$)")
    ax.set_title("A. Cross-Cell Exposure Invariance (Thm 7)")
    ax.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.7)

    # Panel B: Theorem 8 Matched-Locus Narrow-Window Gain + Honest Assumption Boundary / Permutation Null
    ax = axes[1]
    comp = m4["narrow_vs_wide_window_matched_comparison_HEK293T"]
    bars_lbl = ["eA3A-BE4\n(Narrow)", "BE4\n(Standard)", "evoAPOBEC1\n(Hyperwide)"]
    means = [comp["eA3A_mean_Y_pure"], comp["BE4_mean_Y_pure"], comp["evoAPOBEC_mean_Y_pure"]]
    rhos = [comp["eA3A_median_rho"], comp["BE4_median_rho"], comp["evoAPOBEC_median_rho"]]
    cols = [PAL["teal"], PAL["amber"], PAL["vermilion"]]
    bx = np.arange(3)
    ax.bar(bx, means, width=0.52, color=cols, edgecolor="black", linewidth=0.7)
    for i, (mv, rv) in enumerate(zip(means, rhos)):
        ax.text(i, mv + 0.008, f"mean={mv:.3f}\nmed $\\rho$={rv:.2f}", ha="center", fontsize=7.9, fontweight="bold")
    ax.set_xticks(bx)
    ax.set_xticklabels(bars_lbl)
    ax.set_ylim(0.0, max(means) * 1.34 + 0.02)
    ax.set_ylabel("Matched-Locus Pure Yield $Y_{\\mathrm{pure}}$ ($B \\geq 1$)")
    ax.set_title(f"B. Narrow-Window Purity Gain (n={comp['n_matched_active_loci_B_ge_1']})")

    # Panel C: Coupled Stochastic R-Loop Single-Visit Deamination Ceiling vs Deterministic Ceiling (Thm T10)
    ax = axes[2]
    ref_rows = [r for r in m1["bystander_reference_table_r_eq_1"] if r["B"] >= 1]
    bs = [r["B"] for r in ref_rows]
    det_c = [r["deterministic_ceiling_Y_max"] for r in ref_rows]
    vis_c = [r["single_rloop_visit_ceiling"] for r in ref_rows]

    ax.plot(bs, det_c, color=PAL["navy"], marker="o", linewidth=2.2, label="Deterministic time ceiling $B^B / (B+1)^{B+1}$")
    ax.plot(bs, vis_c, color=PAL["vermilion"], marker="s", linestyle="--", linewidth=2.2, label="Single R-loop visit $1 / (\\sqrt{B+1}+\\sqrt{B})^2$")
    ax.fill_between(bs, vis_c, det_c, color=PAL["vermilion"], alpha=0.14, label="Jensen dwell-time smearing loss (~31.4%)")
    ax.set_xticks(bs)
    ax.set_xlabel("Active-Window Bystander Count $B$ ($r = 1$)")
    ax.set_ylabel("Maximum Achievable Pure Yield $Y_{\\mathrm{pure}}^*$")
    ax.set_title("C. Coupled R-Loop Dwell Smearing Gap (Thm T10)")
    ax.set_ylim(0.0, 0.28)
    ax.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.92, fontsize=7.6)

    save_all_formats(fig, "F5_cell_invariance_narrow_window_and_rloop_deamination")


def build_f6(m5: dict) -> None:
    """F6: Cellular BER/UNG Repair Partitioning (Thm 9) & Chromatin Breathing vs Active ATP Remodeling (Thm 10)."""
    fig, axes = plt.subplots(1, 3, figsize=(14.6, 4.5), constrained_layout=True)

    # Panel A: Causal +/- UGI & Cross-Cell UNG C->G/A Excision Partitioning (Theorem 9)
    ax = axes[0]
    ugi = m5["cellular_repair_partitioning"]["causal_ugi_perturbation_HEK293T_eA3A"]
    cats = [
        "Transition Share\n$p_{\\mathrm{rep}}$ (C$\\to$T only)",
        "UNG Transversion\n(C$\\to$G/A Share)",
        "Cond. Pure C$\\to$T\n(All Edited)",
        "Norm. Pure C$\\to$T\n(Among C$\\to$T, $B\\geq 1$)",
    ]
    v_plus = [
        ugi["plus_UGI_mean_transition_retention_p_rep"],
        ugi["plus_UGI_mean_transversion_share"],
        ugi["plus_UGI_mean_cond_pure_CtoT"],
        ugi["plus_UGI_normalized_single_edit_share_among_transitions"],
    ]
    v_no = [
        ugi["no_UGI_mean_transition_retention_p_rep"],
        ugi["no_UGI_mean_transversion_share"],
        ugi["no_UGI_mean_cond_pure_CtoT"],
        ugi["no_UGI_normalized_single_edit_share_among_transitions"],
    ]
    x = np.arange(len(cats))
    w = 0.35
    ax.bar(x - w / 2, v_plus, width=w, color=PAL["teal"], label="eA3A +UGI (UNG inhibited)")
    ax.bar(x + w / 2, v_no, width=w, color=PAL["vermilion"], label="eA3A -UGI (active cellular UNG)")
    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=7.6)
    ax.set_ylim(0.0, 1.05)
    ax.set_ylabel("Single-Molecule Allele Fraction")
    ax.set_title(f"A. Causal +/-UGI BER Partition (n={ugi['n_matched_targets']})")
    ax.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.93, fontsize=7.6)

    # Panel B: Isaac 2016 Time-Resolved SNF2h + ATP Chromatin Remodeler Rescue on 80/80 Nucleosomes
    ax = axes[1]
    snf = m5["chromatin_breathing_and_atp_remodeling"]["snf2h_atp_remodeler_rescue"]
    ts = snf["timepoints_min"]
    ax.plot(ts, snf["mean_cleaved_trajectory_naked_DNA"], color=PAL["navy"], marker="^", markersize=4.2, linestyle=":", linewidth=1.9, label="Naked DNA (-Snf2h)")
    ax.plot(ts, snf["mean_cleaved_trajectory_nuc_plus_Snf2h_ATP"], color=PAL["teal"], marker="o", markersize=4.8, linewidth=2.3, label="Nucleosome + Snf2h + ATP")
    ax.plot(ts, snf["mean_cleaved_trajectory_nuc_minus_Snf2h"], color=PAL["vermilion"], marker="s", markersize=4.5, linestyle="--", linewidth=2.1, label="Nucleosome - Snf2h (passive)")
    ax.fill_between(
        ts,
        snf["mean_cleaved_trajectory_nuc_minus_Snf2h"],
        snf["mean_cleaved_trajectory_nuc_plus_Snf2h_ATP"],
        color=PAL["teal"],
        alpha=0.13,
        label=f"ATP remodeler rescue ({snf['atp_remodeler_rate_acceleration_fold']:.1f}x rate)",
    )
    ax.set_xlabel("Reaction Time (min)")
    ax.set_ylabel("Cleaved Fraction ($1 - \\mathrm{Uncleaved/Total}$)")
    ax.set_title("B. Active SNF2h + ATP Nucleosome Rescue")
    ax.set_ylim(-0.03, 1.02)
    ax.legend(loc="center right", frameon=True, facecolor="white", framealpha=0.93, fontsize=7.5)

    # Panel C: Theorem 10 ATP Eviction Quadratic Proofreading vs Zero-ATP Ceiling + 18,380 In Vivo MNase Quintiles
    ax = axes[2]
    lam = 25.0
    p_grid = np.linspace(0.002, 0.998, 300)
    s_zero = 1.0 + (lam - 1.0) * (1.0 - p_grid)
    # Symmetric 2-stage ATP cascade (R1 = r_ev = r -> p_on = 1/(1+r)^2 -> r = 1/sqrt(p_on) - 1)
    r_sym = 1.0 / np.sqrt(p_grid) - 1.0
    s_atp_2stage = ((1.0 + lam * r_sym) ** 2) / ((1.0 + r_sym) ** 2)

    ax.plot(p_grid, s_zero, color=PAL["amber"], linewidth=2.2, linestyle="--", label="Zero-ATP ceiling $S \\leq 1 + (\\lambda-1)(1-p_{\\mathrm{on}})$")
    ax.plot(p_grid, s_atp_2stage, color=PAL["blue"], linewidth=2.4, label="2-stage ATP eviction $S_{\\mathrm{ATP}} \\to \\lambda^2$ (Thm 10A)")
    ax.axhline(lam, color=PAL["slate"], linestyle=":", linewidth=1.2, label=f"1-stage thermodynamic limit $\\lambda={int(lam)}$")
    ax.fill_between(p_grid, s_zero, s_atp_2stage, color=PAL["sky"], alpha=0.16)

    hor = m5["chromatin_breathing_and_atp_remodeling"]["horlbeck2016_in_vivo_human_chromatin"]
    box_txt = (
        f"In Vivo Human Chromatin (Horlbeck 2016)\n"
        f"n = {hor['total_human_sgrnas_evaluated']:,} chromosomal sgRNAs\n"
        f"MNase vs. Activity $\\rho$ = {hor['spearman_mnase_vs_activity']:.3f}\n"
        f"Partial $\\rho$ (Doench-adj) = {hor['partial_spearman_controlling_doench_sequence']:.3f}\n"
        f"Open Q1 vs. Nucleosome Q5: {hor['open_q1_mean_activity']:.3f} vs {hor['occupied_q5_mean_activity']:.3f}"
    )
    ax.text(
        0.04, 0.05, box_txt, transform=ax.transAxes, fontsize=7.5,
        bbox=dict(boxstyle="round,pad=0.35", facecolor=PAL["light"], edgecolor=PAL["navy"], alpha=0.95),
    )
    ax.set_yscale("log")
    ax.set_xlim(0.0, 1.0)
    ax.set_ylim(1.0, 750.0)
    ax.set_xlabel("Net On-Target Cleavage Commitment $p_{\\mathrm{on}}$")
    ax.set_ylabel("Specificity Ratio $S$ ($\\lambda = 25$)")
    ax.set_title("C. ATP Remodeler Proofreading & In Vivo MNase")
    ax.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.93, fontsize=7.3)

    save_all_formats(fig, "F6_cellular_repair_and_chromatin_atp_rescue")


def main() -> None:
    m1 = load_res("module1_symbolic_theorems.json")
    m2 = load_res("module2_crispr_rloop_kinetics.json")
    m3 = load_res("module3_pdb_audit.json")
    m4 = load_res("module4_base_editor_bystanders.json")
    m5 = load_res("module5_repair_and_chromatin_rescue.json")

    build_f1(m1)
    build_f2(m2)
    build_f3(m2, m3)
    build_f4(m1, m4)
    build_f5(m1, m4)
    build_f6(m5)
    print("[Figures] Generated F1..F6 in PDF, SVG, and PNG formats.")


if __name__ == "__main__":
    main()

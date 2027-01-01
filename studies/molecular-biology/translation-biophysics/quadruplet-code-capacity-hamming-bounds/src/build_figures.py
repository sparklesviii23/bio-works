#!/usr/bin/env python3
"""Generate 5 multi-panel publication figures (F1_* .. F5_* in .pdf, .svg, .png) from study JSON results."""

from __future__ import annotations

import json
import os
from typing import Any, Dict

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RESULTS_DIR = os.path.join(STUDY_DIR, "results")
FIG_DIR = os.path.join(STUDY_DIR, "figures")

NAVY = "#154360"
TEAL = "#148F77"
AMBER = "#D68910"
CORAL = "#C0392B"
SLATE = "#5D6D7E"
PURPLE = "#6C3483"
LIGHT_BG = "#F8F9F9"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 9.5,
    "axes.titlesize": 10.5,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.5,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 8.5,
    "legend.fontsize": 8.2,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "figure.dpi": 180,
    "savefig.dpi": 240,
})


def save_all_formats(fig: plt.Figure, stem: str) -> None:
    os.makedirs(FIG_DIR, exist_ok=True)
    for ext in ("pdf", "svg", "png"):
        fig.savefig(os.path.join(FIG_DIR, f"{stem}.{ext}"), bbox_inches="tight")
    plt.close(fig)


def load_json(name: str) -> Dict[str, Any]:
    return json.load(open(os.path.join(RESULTS_DIR, name), encoding="utf-8"))


def make_f1(m1: Dict[str, Any], m2: Dict[str, Any]) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.2, 4.5), constrained_layout=True)

    # Panel A: Kraft-McMillan Mixed (3,4) Capacity Frontier 4*N3 + N4 <= 256
    ax = axes[0]
    n3 = np.linspace(0, 64, 257)
    n4_max = 256 - 4 * n3
    ax.fill_between(n3, 0, n4_max, color=TEAL, alpha=0.14, label="Collision-free feasible polytope")
    ax.plot(n3, n4_max, color=NAVY, lw=2.3, label=r"Exact boundary $4N_3 + N_4 = 256$")

    landmarks = [
        (64, 0, "WT (b=0, N4=0)", (-27, 10)),
        (63, 4, "C321.dA (b=1, N4=4)", (-32, 34)),
        (61, 12, "Syn61 (b=3, N4=12)", (-34, 62)),
        (57, 28, "7-codon recode (b=7, N4=28)", (-49, 82)),
        (0, 256, "All-quadruplet (b=64, N4=256)", (5, -42)),
    ]
    for x, y, lbl, (dx, dy) in landmarks:
        ax.scatter([x], [y], color=CORAL, s=48, zorder=5)
        ax.annotate(
            lbl,
            xy=(x, y),
            xytext=(x + dx, y + dy),
            fontsize=8.0,
            fontweight="bold",
            color=NAVY,
            arrowprops={"arrowstyle": "->", "color": SLATE, "lw": 0.9},
        )
    ax.set_xlim(-2, 67)
    ax.set_ylim(-8, 272)
    ax.set_xlabel(r"Assigned triplet codons $N_3 = 64 - b$")
    ax.set_ylabel(r"Collision-free quadruplet capacity $N_4$")
    ax.set_title("A. Kraft-McMillan Mixed-Radix Capacity")
    ax.legend(loc="upper right", frameon=True)

    # Panel B: Theorem 3 & 4 Yield-Survival Dual Wall (K = 4 ncAA target)
    ax = axes[1]
    yk = np.linspace(1e-4, 0.92, 400)
    p4 = yk ** 0.25  # K = 4
    m_agga = m2["quadruplet_table_256"]["AGGA"]["essential_windows"]
    m_ucga = m2["quadruplet_table_256"]["UCGA"]["essential_windows"]
    m_cccu = m2["quadruplet_table_256"]["CCCU"]["essential_windows"]
    m_uag = m2["triplet_table_64"]["UAG"]["essential_tokens"]

    curves = [
        (m_agga, f"WT unblanked AGGA (M={m_agga})", AMBER, "-"),
        (m_uag, f"WT unblanked UAG stop (M={m_uag})", PURPLE, "-"),
        (m_ucga, f"WT unblanked UCGA (M={m_ucga})", CORAL, "-"),
        (m_cccu, f"WT unblanked CCCU (M={m_cccu})", SLATE, "--"),
    ]
    for m_val, lbl, col, ls in curves:
        surv = (1.0 - p4) ** max(1, m_val)
        ax.plot(yk * 100.0, surv * 100.0, color=col, lw=2.0, ls=ls, label=lbl)

    # Orthogonal ribosome ribo-Q1 on AGGA (eps_cross = 1e-3) and Syn61 blanked (M=0 -> S=100%)
    surv_orth = (1.0 - 1e-3 * p4) ** max(1, m_agga)
    ax.plot(yk * 100.0, surv_orth * 100.0, color=TEAL, lw=2.3, label=f"ribo-Q1 on AGGA (eps=1e-3, M={m_agga})")
    ax.axhline(100.0, color=NAVY, lw=2.1, ls="-.", label="Syn61 blanked UCGA/UAGA (M=0)")
    ax.set_xlim(0, 92)
    ax.set_ylim(-3, 105)
    ax.set_xlabel("4-site target full-length yield Y_4 (%)")
    ax.set_ylabel("Essential-proteome survival S_host (%)")
    ax.set_title("B. Unblanked Yield-Survival Wall vs Rescue")
    ax.legend(loc="center right", frameon=True, fontsize=7.5)

    # Panel C: Theorem 5 +1 Frameshift Drift vs Real Essential ORF Lengths
    ax = axes[2]
    L_grid = np.linspace(1, 1600, 400)
    for qv, col in [(5e-4, TEAL), (2e-3, AMBER), (5e-3, CORAL)]:
        exact_ret = (1.0 - qv) ** L_grid
        bound_ret = 1.0 / (1.0 + L_grid * qv)
        ax.plot(L_grid, exact_ret * 100.0, color=col, lw=2.1, label=f"Exact (1-q)^L, q={qv:g}")
        ax.plot(L_grid, bound_ret * 100.0, color=col, lw=1.2, ls=":", label=f"Bound 1/(1+Lq), q={qv:g}")

    med_L = m2["genome_summary"]["median_essential_orf_codons"]
    max_L = m2["genome_summary"]["max_essential_orf_codons"]
    ax.axvline(med_L, color=NAVY, lw=1.4, ls="--")
    ax.text(med_L + 25, 88, f"Median E. coli\nessential ORF\n({int(med_L)} codons)", fontsize=7.8, color=NAVY)
    ax.axvline(min(max_L, 1550), color=SLATE, lw=1.2, ls="--")
    ax.text(min(max_L, 1550) - 380, 74, f"Max essential\n({max_L} codons)", fontsize=7.8, color=SLATE)
    ax.set_xlim(0, 1600)
    ax.set_ylim(0, 103)
    ax.set_xlabel("Quadruplet ORF length L (codons)")
    ax.set_ylabel("In-frame retention (%)")
    ax.set_title("C. Concatenated +1 Frameshift Drift Bound")
    ax.legend(loc="lower left", frameon=True, fontsize=7.2, ncol=1)

    save_all_formats(fig, "F1_kraft_capacity_and_yield_survival_bounds")


def make_f2(m2: Dict[str, Any], m4: Dict[str, Any]) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.6), constrained_layout=True)

    prefixes = ["UAG", "AGG", "AGA", "UGA", "UCA", "UCG", "UAA", "CCC", "CGG", "GGG"]
    foc = m2["focal_prefixes"]

    # Panel A: Essential-proteome prefix occurrences (WT vs Syn61 blanking)
    ax = axes[0]
    wt_counts = [foc[p]["essential_prefix_tokens"] for p in prefixes]
    syn61_counts = [0 if p in ("UAG", "UCA", "UCG") else foc[p]["essential_prefix_tokens"] for p in prefixes]
    y_pos = np.arange(len(prefixes))
    ax.barh(y_pos - 0.18, wt_counts, height=0.35, color=CORAL, alpha=0.85, label="Wild-Type K-12 MG1655")
    ax.barh(y_pos + 0.18, syn61_counts, height=0.35, color=TEAL, alpha=0.9, label="Syn61 (UCG/UCA/UAG -> 0)")
    ax.set_yticks(y_pos)
    ax.set_yticklabels(prefixes, fontweight="bold")
    ax.set_xscale("symlog", linthresh=10)
    ax.set_xlabel("In-frame occurrences across 290 essential ORFs")
    ax.set_title("A. Essential-Proteome Prefix Collisions")
    ax.legend(loc="lower right", frameon=True)

    # Panel B: 10 x 4 Heatmap of Essential-Proteome 4-Base Window Collisions
    ax = axes[1]
    bases4 = ["U", "C", "A", "G"]
    mat = np.array([
        [foc[p]["essential_quad_windows_by_4th_base"][p + b] for b in bases4]
        for p in prefixes
    ], dtype=float)
    im = ax.imshow(np.log10(mat + 1.0), cmap="YlGnBu", aspect="auto")
    ax.set_xticks(range(4))
    ax.set_xticklabels([f"+{b}" for b in bases4], fontweight="bold")
    ax.set_yticks(range(len(prefixes)))
    ax.set_yticklabels([f"{p}N" for p in prefixes], fontweight="bold")
    for i in range(len(prefixes)):
        for j in range(4):
            val = int(mat[i, j])
            txt_col = "white" if np.log10(val + 1.0) > 1.8 else NAVY
            ax.text(j, i, str(val), ha="center", va="center", fontsize=8.0, color=txt_col, fontweight="bold")
    cbar = fig.colorbar(im, ax=ax, shrink=0.86)
    cbar.set_label(r"$\log_{10}(\mathrm{essential\ windows} + 1)$")
    ax.set_title("B. Essential 4-Base Quadruplet Windows")

    # Panel C: Observed DeBenedictis (2022) Unblanked qtRNA Efficiency Distribution vs Theorem 3 Cap
    ax = axes[2]
    eff_by_pref = m4["debenedictis_2022_qtrna_atlas"]["compiled_readthrough_efficiency"]["mean_efficiency_by_prefix"]
    p_keys = sorted(eff_by_pref.keys(), key=lambda k: eff_by_pref[k]["max_pct"], reverse=True)[:10]
    means = [eff_by_pref[k]["mean_pct"] for k in p_keys]
    maxes = [eff_by_pref[k]["max_pct"] for k in p_keys]
    x_idx = np.arange(len(p_keys))
    ax.bar(x_idx - 0.18, means, width=0.35, color=NAVY, label="Mean unblanked efficiency (%)")
    ax.bar(x_idx + 0.18, maxes, width=0.35, color=AMBER, label="Max evolved efficiency (%)")
    med_all = m4["debenedictis_2022_qtrna_atlas"]["compiled_readthrough_efficiency"]["all_unblanked_median_pct"]
    ax.axhline(med_all, color=CORAL, ls="--", lw=1.5, label=f"236-qtRNA median ({med_all:.2f}%)")
    ax.set_xticks(x_idx)
    ax.set_xticklabels(p_keys, rotation=35, ha="right", fontweight="bold")
    ax.set_ylabel("Translation efficiency (% of triplet WT)")
    ax.set_title("C. Observed Unblanked qtRNA Readthrough")
    ax.legend(loc="upper right", frameon=True, fontsize=7.8)

    save_all_formats(fig, "F2_ecoli_essential_proteome_collision_atlas")


def make_f3(m1: Dict[str, Any], m4: Dict[str, Any]) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.6, 4.6), constrained_layout=True)

    # Panel A: Exact H(3,4) Edge-Isoperimetric Upper Bound F3(s) vs SGC Amino-Acid Classes
    ax = axes[0]
    f3_map = {int(k): int(v) for k, v in m1["isoperimetric_F3_0_to_16"].items()}
    s_vals = np.arange(0, 13)
    f3_vals = [f3_map[s] for s in s_vals]
    ax.plot(s_vals, f3_vals, "o-", color=NAVY, lw=2.2, ms=5.5, label=r"Exact $H(3,4)$ ceiling $F_3(s)$")
    ax.fill_between(s_vals, 0, f3_vals, color=NAVY, alpha=0.10)

    # Overlay real SGC classes
    sgc_points = [
        (1, 0, "Met, Trp (2x1)"),
        (2, 2, "9 doublets (9x2)"),
        (3, 6, "Ile (1x3, 6/6)"),
        (3, 4, "Stop (1x3, 4/6)"),
        (4, 12, "5 quartets (5x4)"),
        (6, 18, "Leu, Arg (2x6, 18/18)"),
        (6, 14, "Ser split (1x6, 14/18)"),
    ]
    for sx, ey, lbl in sgc_points:
        col = CORAL if ey < f3_map[sx] else TEAL
        ax.scatter([sx], [ey], color=col, s=62, zorder=6, edgecolor="white", lw=0.8)
    ax.annotate("Leu, Arg (18/18)", xy=(6, 18), xytext=(6.6, 18.5), fontsize=7.8, color=TEAL, fontweight="bold",
                arrowprops={"arrowstyle": "->", "color": TEAL, "lw": 0.9})
    ax.annotate("Split Ser (-4 deficit)", xy=(6, 14), xytext=(6.6, 11.5), fontsize=7.8, color=CORAL, fontweight="bold",
                arrowprops={"arrowstyle": "->", "color": CORAL, "lw": 0.9})
    ax.annotate("5 quartets (12/12)", xy=(4, 12), xytext=(0.4, 24), fontsize=7.8, color=TEAL, fontweight="bold",
                arrowprops={"arrowstyle": "->", "color": TEAL, "lw": 0.9})
    ax.annotate("Split Stop (4/6)", xy=(3, 4), xytext=(3.6, 2.0), fontsize=7.6, color=CORAL,
                arrowprops={"arrowstyle": "->", "color": CORAL, "lw": 0.8})
    ax.set_xlim(0, 12.2)
    ax.set_ylim(-2, max(f3_vals) + 4)
    ax.set_xlabel("Codon family size s = |S|")
    ax.set_ylabel("Internal synonymous directed edges")
    ax.set_title("A. H(3,4) Edge-Isoperimetric Bound F3(s)")
    ax.legend(loc="upper left", frameon=True)

    # Panel B: Sense-Synonymous Edges: 10,000 Random Codes vs SGC (134) & Theorem 6 Universal Ceiling (138)
    ax = axes[1]
    pb = m4["ncbi_natural_codes_and_hamming_benchmarks"]["permutation_benchmark_64codon_10000"]
    mu_e, sd_e = pb["random_mean_sense_edges"], pb["random_sd_sense_edges"]
    xs = np.linspace(0, 60, 300)
    gauss = (1.0 / (sd_e * np.sqrt(2 * np.pi))) * np.exp(-0.5 * ((xs - mu_e) / sd_e) ** 2)
    ax.fill_between(xs, 0, gauss, color=SLATE, alpha=0.28, label=f"10k random codes (mean={mu_e:.1f})")
    ax.plot(xs, gauss, color=SLATE, lw=1.8)
    ax.axvline(pb["random_max_sense_edges_in_10k"], color=AMBER, ls="--", lw=1.6,
               label=f"10k random max ({pb['random_max_sense_edges_in_10k']})")
    ax.axvline(134, color=TEAL, lw=2.5, label="Standard Genetic Code (134 / 576)")
    ax.axvline(138, color=CORAL, lw=2.2, ls="-.", label="Theorem 6 universal ceiling (138)")
    ax.text(74, max(gauss) * 0.62, f"SGC = 97.10% of\nuniversal ceiling\n(Z = +{pb['sgc_sense_edges_z_score']:.1f})",
            fontsize=8.3, fontweight="bold", color=NAVY,
            bbox={"boxstyle": "round,pad=0.3", "facecolor": LIGHT_BG, "edgecolor": TEAL})
    ax.set_xlim(0, 148)
    ax.set_xlabel("Sense-synonymous directed edges in H(3,4)")
    ax.set_ylabel("Density across 21^64 degeneracy class")
    ax.set_title("B. Deterministic Ceiling vs 10,000 Permutations")
    ax.legend(loc="upper left", frameon=True, fontsize=7.5)

    # Panel C: All 27 NCBI Natural Genetic Codes in (Isoperimetric Optimality %, Polar-Requirement Rayleigh)
    ax = axes[2]
    nat_codes = m4["ncbi_natural_codes_and_hamming_benchmarks"]["natural_codes_table"]
    x_ray = [c["polar_requirement_rayleigh"] for c in nat_codes]
    y_opt = [c["sense_isoperimetric_optimality_pct"] for c in nat_codes]
    ax.scatter(x_ray, y_opt, color=TEAL, s=50, alpha=0.85, edgecolor=NAVY, lw=0.7,
               label=f"All {len(nat_codes)} NCBI natural codes")
    sgc_c = next(c for c in nat_codes if c["ncbi_id"] == 1)
    ax.scatter([sgc_c["polar_requirement_rayleigh"]], [sgc_c["sense_isoperimetric_optimality_pct"]],
               color=CORAL, s=95, marker="*", zorder=8, label="Standard Code (ID 1)")

    blk = m4["ncbi_natural_codes_and_hamming_benchmarks"]["block_preserving_20aa_shuffle_test_10000"]
    ax.axvline(4.0, color=NAVY, ls="-.", lw=1.8, label="Spectral floor lambda_2 = 4.0")
    ax.axvline(blk["block_shuffled_mean_rayleigh"], color=AMBER, ls="--", lw=1.7,
               label=f"Block-preserved 20-AA shuffle ({blk['block_shuffled_mean_rayleigh']:.2f})")
    ax.axvline(64.0 / 7.0, color=SLATE, ls=":", lw=1.8, label="64! random mean (64/7 = 9.14)")
    ax.set_xlim(3.7, 9.7)
    ax.set_ylim(88.5, 99.5)
    ax.set_xlabel("Polar-Requirement Rayleigh quotient on H(3,4)")
    ax.set_ylabel("Isoperimetric ceiling achieved (%)")
    ax.set_title("C. All 27 Natural Codes vs Spectral Floor")
    ax.legend(loc="lower left", frameon=True, fontsize=7.3)

    save_all_formats(fig, "F3_hamming_H3_4_isoperimetric_and_spectral_optimality")


def make_f4(m3: Dict[str, Any]) -> None:
    fig, axes = plt.subplots(1, 2, figsize=(13.6, 5.0), constrained_layout=True)
    structs = m3["structures"]

    # Panel A: Anticodon-loop max P-P span and P32-P38 neck width across 16 PDB structures
    ax = axes[0]
    ordered = sorted(
        structs,
        key=lambda s: (0 if s["group"] == "quadruplet_frameshift" else 1, -(s["max_anticodon_loop_P_span_A"] or 0)),
    )
    pids = [s["pdb_id"] for s in ordered]
    max_spans = [s["max_anticodon_loop_P_span_A"] or 0.0 for s in ordered]
    p32_38 = [s["d_loop_P32_P38_A"] or np.nan for s in ordered]
    bar_colors = []
    for s in ordered:
        if s["group"] == "quadruplet_frameshift":
            bar_colors.append(CORAL if s["has_paromomycin_trap"] else AMBER)
        else:
            bar_colors.append(PURPLE if s["has_paromomycin_trap"] else TEAL)

    x_pos = np.arange(len(ordered))
    ax.bar(x_pos, max_spans, width=0.62, color=bar_colors, alpha=0.88, edgecolor=NAVY, lw=0.7)
    ax.scatter(x_pos, p32_38, color=NAVY, marker="D", s=34, zorder=6, label="P32-P38 loop-neck width (A)")

    # Legend proxies
    from matplotlib.patches import Patch
    legend_items = [
        Patch(facecolor=CORAL, edgecolor=NAVY, label="Quadruplet / +1 FS (+PAR trap)"),
        Patch(facecolor=AMBER, edgecolor=NAVY, label="Quadruplet / +1 FS (no PAR)"),
        Patch(facecolor=TEAL, edgecolor=NAVY, label="Triplet control (no PAR)"),
        Patch(facecolor=PURPLE, edgecolor=NAVY, label="Triplet control (+PAR trap)"),
        plt.Line2D([0], [0], color=NAVY, marker="D", ls="none", label="P32-P38 neck width (A)"),
    ]
    ax.set_xticks(x_pos)
    ax.set_xticklabels(pids, rotation=45, ha="right", fontweight="bold")
    ax.set_ylim(0, 24.5)
    ax.set_ylabel("Anticodon-loop phosphate span (Angstrom)")
    ax.set_title("A. 16-PDB 70S Anticodon-Loop Phosphate Expansion")
    ax.legend(handles=legend_items, loc="lower left", frameon=True, fontsize=7.5)

    # Panel B: Decoding-center monitoring latch d(A1492/1493, G530) vs A-site contact distance
    ax = axes[1]
    for s in structs:
        x_dc = s["d_asite_dc_to_anticodon_A"]
        y_lt = s["d_monitoring_latch_min_A"]
        if x_dc is None or y_lt is None:
            continue
        is_quad = s["group"] == "quadruplet_frameshift"
        col = CORAL if is_quad else TEAL
        mk = "^" if s["has_paromomycin_trap"] else "o"
        ax.scatter([x_dc], [y_lt], color=col, marker=mk, s=78, edgecolor=NAVY, lw=0.8, zorder=5)

    # Annotate key biological pairs cleanly without overlap
    highlights = {
        "4L47": (1.6, 0.05, "4L47 (+PAR SufA6)"),
        "4LFZ": (1.5, 0.85, "4LFZ (-PAR SufA6)"),
        "7K53": (1.1, 0.45, "7K53 (+1 FS CCC-A)"),
        "7K00": (1.8, -0.55, "7K00 (2.0A WT +PAR)"),
        "8UX8": (-6.8, -0.85, "8UX8 (P-site CCC-C)"),
        "8B0X": (-6.6, -0.95, "8B0X (P-site WT)"),
    }
    for s in structs:
        pid = s["pdb_id"]
        if pid in highlights:
            dx, dy, txt = highlights[pid]
            x0, y0 = s["d_asite_dc_to_anticodon_A"], s["d_monitoring_latch_min_A"]
            ax.annotate(txt, xy=(x0, y0), xytext=(x0 + dx, y0 + dy), fontsize=7.8, fontweight="bold",
                        color=NAVY, arrowprops={"arrowstyle": "->", "color": SLATE, "lw": 0.8})

    ax.scatter([], [], color=CORAL, marker="o", s=65, label="Quadruplet / +1 FS (no PAR)")
    ax.scatter([], [], color=CORAL, marker="^", s=65, label="Quadruplet / +1 FS (+PAR)")
    ax.scatter([], [], color=TEAL, marker="o", s=65, label="Triplet control (no PAR)")
    ax.scatter([], [], color=TEAL, marker="^", s=65, label="Triplet control (+PAR)")
    ax.set_ylim(1.8, 13.3)
    ax.set_xlabel("Distance from 16S A1492/A1493/G530 to tRNA anticodon (A)")
    ax.set_ylabel("Monitoring latch min distance A1492/1493-G530 (A)")
    ax.set_title("B. 16S Decoding-Center Latch & Paromomycin Traps")
    ax.legend(loc="upper left", frameon=True, fontsize=7.8)

    save_all_formats(fig, "F4_pdb16_70S_ribosome_quadruplet_structural_audit")


def make_f5(m4: Dict[str, Any]) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.6, 4.6), constrained_layout=True)

    # Panel A: Domingo et al. (Nature 2018, GSE99418) 4,176 tRNA DMS Fitness vs Hamming Distance
    ax = axes[0]
    dms = m4["domingo_2018_trna_dms"]
    by_d = dms["by_hamming_distance"]
    ds = sorted(int(k) for k in by_d.keys())
    med_f = [by_d[str(d)]["median_ln_fitness"] for d in ds]
    via_pct = [by_d[str(d)]["viable_ge_minus0_2_pct"] for d in ds]

    ax.plot(ds, med_f, "o-", color=NAVY, lw=2.2, ms=5.5, label="Median ln(fitness)")
    ax.set_xlabel("Hamming distance from WT tRNA (substitutions)")
    ax.set_ylabel("Median ln(fitness) relative to WT", color=NAVY)
    ax2 = ax.twinx()
    ax2.spines["top"].set_visible(False)
    ax2.plot(ds, via_pct, "s--", color=TEAL, lw=1.9, ms=4.8, label="Viable >= -0.2 (%)")
    ax2.set_ylabel("Viable genotypes (%)", color=TEAL)
    ax2.set_ylim(-4, 106)
    ax.text(
        0.38,
        min(med_f) * 0.35,
        f"n = {dms['n_genotypes']:,} genotypes\n"
        f"Spearman rho = {dms['spearman_hamming_vs_fitness_rho']:.3f}\n"
        f"Sign epistasis = {dms['sign_epistasis_pairs_pct']:.1f}%",
        fontsize=8.0,
        fontweight="bold",
        color=NAVY,
        bbox={"boxstyle": "round,pad=0.3", "facecolor": LIGHT_BG, "edgecolor": SLATE},
    )
    ax.set_title("A. tRNA DMS Mutational Cliff (GSE99418)")

    # Panel B: DeBenedictis (2022) 41 x 64 = 2,624 Loop-Side (32/37/38) Remodeling Gains
    ax = axes[1]
    import csv
    f4_path = os.path.join(STUDY_DIR, ".cache_data", "trna", "elife-76941-fig4-data1-v2.csv")
    rows = list(csv.reader(open(f4_path, encoding="utf-8")))
    libs = rows[0][1:]
    triplets = [r[0].strip() for r in rows[1:] if r]
    M4 = np.array([[float(x) if x.strip() else np.nan for x in r[1:]] for r in rows[1:] if r], dtype=float)
    idx_caa = triplets.index("CAA")
    best_gain = np.nanmax(M4, axis=0) - M4[idx_caa, :]
    valid_mask = np.isfinite(best_gain)
    gains_sorted = np.sort(best_gain[valid_mask])[::-1]
    libs_sorted = [libs[i] for i in np.argsort(best_gain)[::-1] if np.isfinite(best_gain[i])]

    top_k = min(16, len(gains_sorted))
    cols_b = [TEAL if nm.endswith("-TAGA") else AMBER for nm in libs_sorted[:top_k]]
    ax.barh(np.arange(top_k)[::-1], gains_sorted[:top_k], color=cols_b, edgecolor=NAVY, lw=0.6)
    ax.set_yticks(np.arange(top_k)[::-1])
    ax.set_yticklabels(libs_sorted[:top_k], fontsize=7.6, fontweight="bold")
    ax.set_xlabel("Log-enrichment gain over WT C32-A37-A38")
    ax.set_title("B. Top Loop-Side (32/37/38) Remodeling Gains")
    from matplotlib.patches import Patch
    ax.legend(
        handles=[
            Patch(facecolor=TEAL, edgecolor=NAVY, label="Stop-prefix (*-TAGA)"),
            Patch(facecolor=AMBER, edgecolor=NAVY, label="Sense-prefix qtRNA"),
        ],
        loc="lower right",
        frameon=True,
        fontsize=7.6,
    )

    # Panel C: Experimental 10 x 10 Miniature All-Quadruplet Genetic Code Crosstalk Matrix
    ax = axes[2]
    ct = m4["debenedictis_2022_qtrna_atlas"]["miniature_10x10_quadruplet_code_crosstalk"]
    C10 = np.array(ct["matrix_log10"], dtype=float)
    im = ax.imshow(C10, cmap="magma", vmin=-0.15, vmax=3.8, aspect="auto")
    short_trnas = [nm.split("-")[-2] + "-" + nm.split("-")[-1] if "-" in nm else nm for nm in ct["qtrnas"]]
    ax.set_xticks(range(len(ct["codons"])))
    ax.set_xticklabels(ct["codons"], rotation=45, ha="right", fontsize=7.6, fontweight="bold")
    ax.set_yticks(range(len(short_trnas)))
    ax.set_yticklabels(short_trnas, fontsize=7.6, fontweight="bold")
    cbar = fig.colorbar(im, ax=ax, shrink=0.86)
    cbar.set_label(r"$\log_{10}$ luminescence fold change")
    ax.set_title(
        f"C. 10-Channel Quadruplet Crosstalk ({ct['mean_per_channel_cognate_specificity_pct']:.1f}% spec.)"
    )

    save_all_formats(fig, "F5_trna_epistasis_loop_remodeling_and_quadruplet_crosstalk")


def make_f6(m5: Dict[str, Any]) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.6, 4.6), constrained_layout=True)

    # Panel A: 2x2 Essential-Proteome Full-Length Retention Ablation (290 E. coli essential ORFs)
    ax = axes[0]
    ab = m5["ecoli_synonymous_slippery_recoding"]["ablation_2x2_essential_proteome_retention"]
    regimes = [
        ("1_baseline_WT_motifs_single_checkpoint", "WT motifs +\n1-stage (2e-3)"),
        ("2_theorem7_only_synonymous_motif_recoding", "Thm 7 recode\nonly (L_slip=0)"),
        ("3_theorem8_only_twostage_pawl_unrecoded_motifs", "Thm 8 2-stage\npawl only"),
        ("4_combined_theorem7_recoding_plus_theorem8_pawl", "Thm 7 + Thm 8\ncombined (4.08e-4)"),
    ]
    ge50 = [ab[k]["essential_orfs_ge_50pct_yield_pct"] for k, _ in regimes]
    med_y = [ab[k]["median_essential_orf_yield_pct"] for k, _ in regimes]
    min_y = [ab[k]["min_longest_essential_orf_yield_pct"] for k, _ in regimes]

    x_idx = np.arange(len(regimes))
    ax.bar(x_idx - 0.25, ge50, width=0.24, color=TEAL, label="Essential ORFs >= 50% yield (%)")
    ax.bar(x_idx, med_y, width=0.24, color=NAVY, label="Median essential ORF yield (%)")
    ax.bar(x_idx + 0.25, min_y, width=0.24, color=CORAL, label="Longest ORF (1,487 cod.) yield (%)")
    ax.axhline(50.0, color=SLATE, ls="--", lw=1.2)
    ax.set_xticks(x_idx)
    ax.set_xticklabels([lbl for _, lbl in regimes], fontsize=7.6, fontweight="bold")
    ax.set_ylim(0, 124)
    ax.set_ylabel("Retention / Proteome Coverage (%)")
    ax.set_title("A. 290 Essential ORFs: Thm 7 x Thm 8 Synergy")
    ax.legend(loc="upper left", frameon=True, fontsize=7.3)

    # Panel B: Theorem 8 Two-Checkpoint Translocation Slippage Map q_recycle(delta_loop, delta_pawl)
    ax = axes[1]
    grid = np.logspace(-3.0, -0.7, 160)
    DL, DP = np.meshgrid(grid, grid)
    Q_EFF = (DL * DP) / (1.0 - DL * (1.0 - DP))
    cf = ax.contourf(np.log10(DL), np.log10(DP), np.log10(Q_EFF), levels=16, cmap="YlGnBu_r")
    cs = ax.contour(np.log10(DL), np.log10(DP), Q_EFF, levels=[5e-4], colors=[CORAL], linewidths=2.3)
    ax.clabel(cs, fmt={5e-4: "q_eff = 5e-4"}, fontsize=8.0, manual=[(-1.35, -1.95)])
    ax.scatter([np.log10(0.02)], [np.log10(0.02)], color=CORAL, s=75, edgecolor="white", lw=1.1, zorder=6)
    ax.annotate(
        "(2e-2, 2e-2) -> 4.08e-4\n(1/2451 < 5e-4)",
        xy=(np.log10(0.02), np.log10(0.02)),
        xytext=(-2.92, -2.68),
        fontsize=7.9,
        fontweight="bold",
        color=NAVY,
        bbox={"boxstyle": "round,pad=0.25", "facecolor": LIGHT_BG, "edgecolor": CORAL},
        arrowprops={"arrowstyle": "->", "color": CORAL, "lw": 1.0},
    )
    cbar = fig.colorbar(cf, ax=ax, shrink=0.86)
    cbar.set_label(r"$\log_{10}(q_{\mathrm{recycle}})$ per codon")
    ax.set_xlabel(r"$\log_{10}(\delta_{\mathrm{loop}})$ [32-38 anticodon neck]")
    ax.set_ylabel(r"$\log_{10}(\delta_{\mathrm{pawl}})$ [EF-G / C1397-A1503 pawl]")
    ax.set_title("B. Two-Checkpoint Translocation Gating")

    # Panel C: Empirical 32-38 Neck Pair Enrichment & Watson-Crick Over-Closure
    ax = axes[2]
    epi = m5["qtrna_32_38_neck_epistasis"]
    pawl = m5["pdb16_translocation_pawl_and_neck_geometry"]
    pairs = epi["ranked_16_neck_32_38_pairs"]
    lbls = [p["pair_32_38"] for p in pairs]
    vals = [p["mean_log_enrichment"] for p in pairs]
    wc_set = {"CG", "GC", "AU", "UA"}
    cols_c = [CORAL if p in wc_set else TEAL for p in lbls]
    xp = np.arange(len(lbls))
    ax.bar(xp, vals, color=cols_c, edgecolor=NAVY, lw=0.6)
    ax.axhline(0.0, color=NAVY, lw=0.9)
    ax.set_xticks(xp)
    ax.set_xticklabels(lbls, rotation=45, ha="right", fontsize=7.8, fontweight="bold")
    ax.set_ylim(min(vals) * 1.18, 0.12)
    ax.set_ylabel("Mean log-enrichment across active libraries")
    ax.set_title("C. 32-38 Neck Over-Closure & Sign Epistasis")
    from matplotlib.patches import Patch
    ax.legend(
        handles=[
            Patch(facecolor=TEAL, edgecolor=NAVY, label="Non-Watson-Crick 32-38 neck"),
            Patch(facecolor=CORAL, edgecolor=NAVY, label="Watson-Crick 32-38 (over-closed)"),
        ],
        loc="lower left",
        frameon=True,
        fontsize=7.4,
    )
    ax.text(
        6.1,
        -0.52,
        f"32x38 sign epistasis = {epi['sign_epistasis_32_38_at_A37_pct']:.1f}%\n"
        f"Loop epistasis var. = {epi['mean_total_loop_epistasis_variance_pct']:.1f}%\n"
        f"16S C1397-A1503: {pawl['C1397_A1503_unrotated_7K00_A']:.1f}A -> {pawl['C1397_A1503_post_transloc_7K52_A']:.1f}A",
        fontsize=7.5,
        fontweight="bold",
        color=NAVY,
        bbox={"boxstyle": "round,pad=0.26", "facecolor": LIGHT_BG, "edgecolor": TEAL},
    )

    save_all_formats(fig, "F6_slippery_recoding_and_efg_pawl_gating")


def main() -> None:
    m1 = load_json("module1_symbolic_theorems.json")
    m2 = load_json("module2_ecoli_proteome_collisions.json")
    m3 = load_json("module3_pdb_audit.json")
    m4 = load_json("module4_trna_dms_and_natural_codes.json")
    m5 = load_json("module5_translocation_pawl_and_slippery_recoding.json")

    make_f1(m1, m2)
    make_f2(m2, m4)
    make_f3(m1, m4)
    make_f4(m3)
    make_f5(m4)
    make_f6(m5)
    print("[Figures] Generated F1..F6 in .pdf, .svg, and .png formats.")


if __name__ == "__main__":
    main()

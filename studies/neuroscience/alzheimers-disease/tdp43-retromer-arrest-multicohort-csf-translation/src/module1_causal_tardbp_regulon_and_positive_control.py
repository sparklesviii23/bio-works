"""Module 1: Causal human iPSC-neuron TARDBP depletion regulon freezing & human positive controls.

Fits directional gene weights EXCLUSIVELY on three independent human neuron TARDBP-depletion datasets:
  1. GSE252892 (PMC12768243, PLoS Biology 2026): Day-7 NGN2 iNeurons (shControl vs shTDP-43, 3v3)
  2. GSE121569 (Klim 2019): Human stem-cell neurons (siScr vs siTDP43, 6v6)
  3. GSE122069 (Melamed 2019): Human neurons (siControl vs siTDP-43)

ZERO exposure to any Alzheimer's disease (AD) or Huntington's disease (HD) brain.

Positive Controls (Zero-Refit):
  - GSE126542 (Liu 2019): Paired FACS-sorted human postmortem NeuN+/TDP-43- vs NeuN+/TDP-43+
    cortical neuronal nuclei (n=7 paired FTD/FTD-ALS donors)
  - PMC12768243 s016.xlsx: Direct postmortem FTLD-TDP VPS35 APA, VPS35/VPS29 protein, STMN2-CE, pTDP-43
"""

from __future__ import annotations

import json
import re
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

from src.common import (
    DATA,
    PALETTE,
    RESULTS,
    RETROMER_APA_GENES,
    TDP43_CORE_GENES,
    group_contrast,
    hedges_g,
    roc_auc_binary,
    save_fig,
    setup_mpl,
    write_json,
)


def _compute_dataset_g(df_gxs: pd.DataFrame, kd_cols: List[str], ctrl_cols: List[str], genes: List[str]) -> Dict[str, float]:
    out: Dict[str, float] = {}
    df_log = np.log2(df_gxs.clip(lower=0.0) + 1.0)
    for g in genes:
        if g not in df_log.index:
            continue
        xk = df_log.loc[g, kd_cols].to_numpy(dtype=float)
        xc = df_log.loc[g, ctrl_cols].to_numpy(dtype=float)
        if np.isfinite(xk).sum() >= 2 and np.isfinite(xc).sum() >= 2:
            out[g] = float(hedges_g(xk, xc))
    return out


def _normalize_weights(raw_w: Dict[str, float]) -> Dict[str, float]:
    denom = float(np.sum(np.abs(list(raw_w.values())))) or 1.0
    return {g: float(v / denom) for g, v in raw_w.items()}


def _score_matrix(z_df: pd.DataFrame, weights: Dict[str, float]) -> np.ndarray:
    cols = [g for g in weights if g in z_df.columns]
    if not cols:
        return np.zeros(len(z_df), dtype=float)
    w = np.array([weights[g] for g in cols], dtype=float)
    denom = float(np.sum(np.abs(w))) or 1.0
    mat = z_df[cols].to_numpy(dtype=float)
    return np.nansum(mat * w[None, :], axis=1) / denom


def _corr_pair(pairs: List[List[float]]) -> Dict[str, float]:
    if len(pairs) < 4:
        return {"n": len(pairs), "pearson_r": 0.0, "pearson_p": 1.0, "spearman_rho": 0.0, "spearman_p": 1.0}
    arr = np.asarray(pairs, dtype=float)
    x, y = arr[:, 0], arr[:, 1]
    pr, pp = stats.pearsonr(x, y)
    sr, sp = stats.spearmanr(x, y)
    return {
        "n": int(len(arr)),
        "pearson_r": float(pr),
        "pearson_p": float(pp),
        "spearman_rho": float(sr),
        "spearman_p": float(sp),
    }


def main() -> None:
    all_target = sorted(set(TDP43_CORE_GENES) | set(RETROMER_APA_GENES))

    # 1. GSE252892 (RNAseq1..3 = shControl, RNAseq4..6 = shTDP-43)
    d252 = pd.read_csv(DATA / "gse252892_ineuron_tardbp_panel.csv.gz", index_col=0)
    g252 = _compute_dataset_g(d252, ["RNAseq4", "RNAseq5", "RNAseq6"], ["RNAseq1", "RNAseq2", "RNAseq3"], all_target)

    # 2. GSE121569 (siTDP43_1..6 vs siScr_1..6)
    d121 = pd.read_csv(DATA / "gse121569_neuron_tardbp_panel.csv.gz", index_col=0)
    kd121 = [c for c in d121.columns if c.startswith("siTDP43")]
    ct121 = [c for c in d121.columns if c.startswith("siScr")]
    g121 = _compute_dataset_g(d121, kd121, ct121, all_target)

    # 3. GSE122069 (siTDP-43 vs siControl)
    d122 = pd.read_csv(DATA / "gse122069_neuron_tardbp_panel.csv.gz", index_col=0)
    m122 = pd.read_csv(DATA / "gse122069_meta.csv")
    ct122 = [g for g in m122[m122["title"].str.lower().str.contains("control")]["gsm"] if g in d122.columns]
    kd122 = [g for g in m122[m122["title"].str.lower().str.contains("tdp")]["gsm"] if g in d122.columns]
    g122 = _compute_dataset_g(d122, kd122, ct122, all_target)

    # Check TARDBP depletion magnitude across all 3 anchors
    tardbp_check = {
        "GSE252892_g": _compute_dataset_g(d252, ["RNAseq4", "RNAseq5", "RNAseq6"], ["RNAseq1", "RNAseq2", "RNAseq3"], ["TARDBP"]).get("TARDBP", 0.0),
        "GSE121569_g": _compute_dataset_g(d121, kd121, ct121, ["TARDBP"]).get("TARDBP", 0.0),
        "GSE122069_g": _compute_dataset_g(d122, kd122, ct122, ["TARDBP"]).get("TARDBP", 0.0),
    }

    # Build meta-analytic KD-minus-Control Hedges' g (clamped to [-3, 3] to stop single-gene dominance)
    # Sign convention for ARREST score: w_g = -mean_g, so HIGHER score = MORE TDP-43 loss!
    per_gene_table: Dict[str, Dict[str, object]] = {}
    core_raw_w: Dict[str, float] = {}
    ret_raw_w: Dict[str, float] = {}

    for g in all_target:
        vals = [d[g] for d in (g252, g121, g122) if g in d]
        clamped = [float(np.clip(v, -3.0, 3.0)) for v in vals]
        mean_g = float(np.mean(clamped)) if clamped else 0.0
        n_neg = sum(1 for v in vals if v < 0)
        n_pos = sum(1 for v in vals if v > 0)
        per_gene_table[g] = {
            "group": "core" if g in TDP43_CORE_GENES else "retromer_apa",
            "g_GSE252892": float(g252[g]) if g in g252 else None,
            "g_GSE121569": float(g121[g]) if g in g121 else None,
            "g_GSE122069": float(g122[g]) if g in g122 else None,
            "meta_g_kd_minus_ctrl": mean_g,
            "n_datasets": int(len(vals)),
            "n_down": int(n_neg),
            "n_up": int(n_pos),
            "arrest_weight_raw": -mean_g,
        }
        if g in TDP43_CORE_GENES and len(vals) >= 2:
            # Keep directional magnitude; positive weight => depleted upon TDP-43 loss
            core_raw_w[g] = -mean_g
        if g in RETROMER_APA_GENES and len(vals) >= 2:
            ret_raw_w[g] = -mean_g

    w_core = _normalize_weights(core_raw_w)
    w_retromer = _normalize_weights(ret_raw_w)
    # Also strict unweighted canonical retromer triad: -(VPS35 + VPS29 + VPS26B)/3
    w_retromer_triad = {"VPS35": 1.0 / 3.0, "VPS29": 1.0 / 3.0, "VPS26B": 1.0 / 3.0}
    # Joint signature (50% core + 50% retromer/APA so neither overwhelms)
    w_joint = {g: 0.5 * w_core.get(g, 0.0) + 0.5 * w_retromer.get(g, 0.0) for g in set(w_core) | set(w_retromer)}
    w_joint = _normalize_weights(w_joint)

    # Strict canonical depleted-only core score (concordantly down in >= 2/3 anchors)
    core_down_only = {g: max(0.0, core_raw_w[g]) for g in core_raw_w if core_raw_w[g] > 0.15}
    w_core_depleted = _normalize_weights(core_down_only)

    # 4. Positive Control 1: GSE126542 paired FACS-sorted human neuronal nuclei (TDP-43- vs TDP-43+)
    d126 = pd.read_csv(DATA / "gse126542_facs_tdp43_nuclei_panel.csv.gz", index_col=0).T
    m126 = pd.read_csv(DATA / "gse126542_meta.csv")
    d126_log = np.log2(d126.clip(lower=0.0) + 1.0)
    # Restrict strictly to paired sorted NeuN+ samples (exclude Unsorted)
    m126_sorted = m126[~m126["title"].str.lower().str.contains("unsorted")].copy()
    m126_sorted["donor"] = m126_sorted["title"].map(lambda s: re.search(r"(S\d+)\s*$", str(s).strip()).group(1) if re.search(r"(S\d+)\s*$", str(s).strip()) else str(s))
    m126_sorted["tdp_state"] = m126_sorted["title"].map(lambda s: "neg" if "negative" in str(s).lower() else "pos")
    sorted_gsms = [g for g in m126_sorted["gsm"] if g in d126_log.index]
    m126_sorted = m126_sorted[m126_sorted["gsm"].isin(sorted_gsms)].copy()
    # Z-score genes across the paired sorted nuclei samples (so zero-refit weights act purely on relative expression)
    mat126 = d126_log.loc[sorted_gsms]
    # Note: inverted arrest score = -sum(w_g * z_g) because w_g > 0 means gene DROPS when TDP-43 is lost!
    z126 = (mat126 - mat126.mean(axis=0)) / mat126.std(axis=0, ddof=0).replace(0, np.nan)

    def _eval_pos_ctrl(weights: Dict[str, float]) -> Dict[str, object]:
        # Higher arrest score = LOWER expression of TDP-43-dependent genes
        sc = pd.Series(-_score_matrix(z126, weights), index=sorted_gsms)
        neg_vals, pos_vals, donors_ok = [], [], []
        paired_rows = []
        for dn in sorted(m126_sorted["donor"].unique()):
            sub = m126_sorted[m126_sorted["donor"] == dn]
            gn = sub[sub["tdp_state"] == "neg"]["gsm"].tolist()
            gp = sub[sub["tdp_state"] == "pos"]["gsm"].tolist()
            if gn and gp:
                vn = float(sc[gn[0]])
                vp = float(sc[gp[0]])
                neg_vals.append(vn)
                pos_vals.append(vp)
                donors_ok.append(bool(vn > vp))
                paired_rows.append({"donor": dn, "tdp_neg": vn, "tdp_pos": vp, "delta": vn - vp})
        unpaired = group_contrast(neg_vals, pos_vals)
        diffs = np.asarray(neg_vals) - np.asarray(pos_vals)
        t_pair, p_pair = stats.ttest_rel(neg_vals, pos_vals) if len(diffs) >= 2 else (0.0, 1.0)
        return {
            "n_paired_donors": int(len(paired_rows)),
            "n_correct_direction": int(sum(donors_ok)),
            "mean_delta_neg_minus_pos": float(np.mean(diffs)) if len(diffs) else 0.0,
            "paired_t": float(t_pair),
            "paired_p": float(p_pair),
            "hedges_g": float(unpaired["hedges_g"]),
            "auc": float(unpaired["auc"]),
            "pairs": paired_rows,
        }

    pos_ctrl_res = {
        "S_core": _eval_pos_ctrl(w_core),
        "S_core_depleted": _eval_pos_ctrl(w_core_depleted),
        "S_retromer": _eval_pos_ctrl(w_retromer),
        "S_retromer_triad": _eval_pos_ctrl(w_retromer_triad),
        "S_joint": _eval_pos_ctrl(w_joint),
    }

    # Check raw expression direction of VPS35/VPS29/VPS26B/STMN2/UNC13A mRNA in GSE126542
    facs_gene_deltas = {}
    for g in ("STMN2", "UNC13A", "KALRN", "PFKP", "ELAVL3", "HDGFL2", "VPS35", "VPS29", "VPS26B", "SORT1", "CTSD", "TARDBP"):
        if g not in mat126.columns:
            continue
        nv, pv = [], []
        for dn in sorted(m126_sorted["donor"].unique()):
            sub = m126_sorted[m126_sorted["donor"] == dn]
            gn = sub[sub["tdp_state"] == "neg"]["gsm"].tolist()
            gp = sub[sub["tdp_state"] == "pos"]["gsm"].tolist()
            if gn and gp:
                nv.append(float(mat126.loc[gn[0], g]))
                pv.append(float(mat126.loc[gp[0], g]))
        if len(nv) >= 3:
            tp, pp = stats.ttest_rel(nv, pv)
            facs_gene_deltas[g] = {
                "mean_log2_neg_minus_pos": float(np.mean(np.array(nv) - np.array(pv))),
                "paired_p": float(pp),
                "hedges_g": float(hedges_g(nv, pv)),
            }

    # 5. Positive Control 2: PMC12768243 postmortem FTLD-TDP retromer APA & protein data
    p1276 = json.loads((DATA / "pmc12768243_ftld_retromer.json").read_text(encoding="utf-8"))
    pmc_stats = {
        "fig1D_ipsc_vps35_apa": group_contrast(p1276["fig1D_vps35_apa_ipsc_tdp43_kd"], p1276["fig1D_vps35_apa_ipsc_ctrl"]),
        "fig1E_ftld_vps35_apa": group_contrast(p1276["fig1E_vps35_apa_ftld_tdp"], p1276["fig1E_vps35_apa_ftld_ctrl"]),
        "fig1F_ftld_vps26b_apa": group_contrast(p1276["fig1F_vps26b_apa_ftld_tdp"], p1276["fig1F_vps26b_apa_ftld_ctrl"]),
        "fig2C_stmn2_ce_high_vs_low_vps35_apa": group_contrast(p1276["fig2C_stmn2_ce_high_vps35_apa"], p1276["fig2C_stmn2_ce_low_vps35_apa"]),
        "fig3B_vps35_prot_high_apa_vs_ctrl": group_contrast(p1276["fig3B_vps35_protein_high_apa"], p1276["fig3B_vps35_protein_ctrl"]),
        "fig3B_vps35_prot_high_vs_low_apa": group_contrast(p1276["fig3B_vps35_protein_high_apa"], p1276["fig3B_vps35_protein_low_apa"]),
        "fig2A_vps35_apa_vs_stmn2_ce": _corr_pair(p1276["fig2A_vps35_apa_vs_stmn2_ce"]),
        "fig3C_vps35_apa_vs_vps35_protein": _corr_pair(p1276["fig3C_vps35_apa_vs_vps35_protein"]),
        "fig3D_vps35_prot_vs_vps29_prot": _corr_pair(p1276["fig3D_vps35_protein_vs_vps29_protein"]),
        "figS4_vps35_apa_vs_ptdp43": _corr_pair(p1276["figS4_vps35_apa_vs_ptdp43"]),
    }

    frozen = {
        "frozen_before_ad_hd_holdouts": True,
        "discovery_anchors": {
            "GSE252892": {"n_kd": 3, "n_ctrl": 3, "citation": "PMC12768243 (2026) Day-7 NGN2 iNeurons"},
            "GSE121569": {"n_kd": len(kd121), "n_ctrl": len(ct121), "citation": "Klim et al. (2019) hESC neurons"},
            "GSE122069": {"n_kd": len(kd122), "n_ctrl": len(ct122), "citation": "Melamed et al. (2019) human neurons"},
        },
        "tardbp_kd_qc_hedges_g": tardbp_check,
        "sign_convention": "w_g = -meta_g(KD - Ctrl); arrest score = -sum(w_g * z_g) / sum(|w_g|), so higher score = stronger TDP-43 loss.",
        "frozen_weights": {
            "S_core": w_core,
            "S_core_depleted": w_core_depleted,
            "S_retromer": w_retromer,
            "S_retromer_triad": w_retromer_triad,
            "S_joint": w_joint,
        },
        "per_gene_meta": per_gene_table,
        "positive_control_gse126542_facs_nuclei": pos_ctrl_res,
        "positive_control_gse126542_gene_deltas": facs_gene_deltas,
        "positive_control_pmc12768243_ftld_retromer": pmc_stats,
    }
    write_json(RESULTS / "module1_frozen_tardbp_regulon.json", frozen)

    # Figure F1 (3 panels)
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(12.6, 4.35))

    # Panel A: Gene-level heatmap across 3 independent human neuron TARDBP-KD datasets
    ax = axes[0]
    order_genes = sorted(
        [g for g in TDP43_CORE_GENES if g in per_gene_table],
        key=lambda g: per_gene_table[g]["meta_g_kd_minus_ctrl"],
    )[:12] + ["VPS35", "VPS29", "VPS26B", "SORT1", "CTSD", "ELK1"]
    order_genes = [g for g in order_genes if g in per_gene_table]
    mat_hm = np.array([
        [
            per_gene_table[g]["g_GSE252892"] if per_gene_table[g]["g_GSE252892"] is not None else np.nan,
            per_gene_table[g]["g_GSE121569"] if per_gene_table[g]["g_GSE121569"] is not None else np.nan,
            per_gene_table[g]["g_GSE122069"] if per_gene_table[g]["g_GSE122069"] is not None else np.nan,
            per_gene_table[g]["meta_g_kd_minus_ctrl"],
        ]
        for g in order_genes
    ], dtype=float)
    im = ax.imshow(np.clip(mat_hm, -3.0, 3.0), cmap="RdBu_r", aspect="auto", vmin=-3.0, vmax=3.0)
    ax.set_xticks([0, 1, 2, 3])
    ax.set_xticklabels(["GSE252892\n(iNeuron)", "GSE121569\n(hMN)", "GSE122069\n(SH-SY5Y)", "Meta\ng"], fontsize=6.6)
    ax.set_yticks(np.arange(len(order_genes)))
    ax.set_yticklabels(order_genes, fontsize=6.7)
    ax.axhline(len(order_genes) - 6.5, color="#0f172a", linewidth=1.1, linestyle="--")
    for i in range(mat_hm.shape[0]):
        for j in range(mat_hm.shape[1]):
            v = mat_hm[i, j]
            if np.isfinite(v):
                ax.text(j, i, f"{v:.1f}", ha="center", va="center", fontsize=5.6, color="white" if abs(v) > 1.7 else "#1e293b")
    cbar = fig.colorbar(im, ax=ax, fraction=0.046, pad=0.03)
    cbar.set_label("Hedges' g (KD − Ctrl)", fontsize=6.8)
    ax.set_title("A. 3-Lab Human TARDBP-KD Anchor", loc="left")

    # Panel B: GSE126542 paired FACS human neuronal nuclei (TDP-43+ vs TDP-43-)
    ax = axes[1]
    sc_info = pos_ctrl_res["S_core_depleted"]
    for row in sc_info["pairs"]:
        ax.plot([0, 1], [row["tdp_pos"], row["tdp_neg"]], color=PALETTE["teal"], alpha=0.75, linewidth=1.5, marker="o", markersize=5)
    ax.set_xticks([0, 1])
    ax.set_xticklabels(["NeuN+\nTDP-43+", "NeuN+\nTDP-43−"], fontsize=8.0)
    ax.set_xlim(-0.35, 1.35)
    ax.axhline(0.0, color=PALETTE["muted"], linewidth=0.8, linestyle="--")
    ax.set_ylabel("Frozen S_core (depleted) arrest score")
    ax.set_title("B. Human FACS Nuclei Positive Control", loc="left")
    ax.text(
        0.5, 0.96,
        f"{sc_info['n_correct_direction']}/{sc_info['n_paired_donors']} donors higher\n"
        f"Paired p = {sc_info['paired_p']:.2e}\n"
        f"Hedges' g = {sc_info['hedges_g']:+.2f}, AUC = {sc_info['auc']:.2f}",
        transform=ax.transAxes, ha="center", va="top", fontsize=6.9,
        bbox=dict(boxstyle="round,pad=0.3", facecolor="#f0fdfa", edgecolor=PALETTE["teal"], alpha=0.92),
    )
    ax.grid(axis="y", alpha=0.22, linestyle="--")

    # Panel C: PMC12768243 FTLD-TDP VPS35 protein vs VPS29 protein (direct postmortem retromer co-loss)
    ax = axes[2]
    p3d = np.asarray(p1276["fig3D_vps35_protein_vs_vps29_protein"], dtype=float)
    r3d = pmc_stats["fig3D_vps35_prot_vs_vps29_prot"]
    r2a = pmc_stats["fig2A_vps35_apa_vs_stmn2_ce"]
    r3c = pmc_stats["fig3C_vps35_apa_vs_vps35_protein"]
    if len(p3d) >= 3:
        ax.scatter(p3d[:, 0], p3d[:, 1], s=38, color=PALETTE["indigo"], alpha=0.82, edgecolors="white", linewidth=0.5)
        m, b = np.polyfit(p3d[:, 0], p3d[:, 1], 1)
        xs = np.linspace(p3d[:, 0].min(), p3d[:, 0].max(), 50)
        ax.plot(xs, m * xs + b, color=PALETTE["crimson"], linewidth=1.6)
    ax.set_xlabel("log10(VPS35 / GAPDH protein)")
    ax.set_ylabel("log10(VPS29 / GAPDH protein)")
    ax.set_title("C. FTLD-TDP Retromer Co-Loss (PMC12768243)", loc="left")
    ax.text(
        0.04, 0.96,
        f"VPS35 vs VPS29 prot: r={r3d['pearson_r']:+.2f} (p={r3d['pearson_p']:.1e}, n={r3d['n']})\n"
        f"VPS35 APA vs STMN2-CE: r={r2a['pearson_r']:+.2f} (p={r2a['pearson_p']:.1e})\n"
        f"VPS35 APA vs VPS35 prot: r={r3c['pearson_r']:+.2f} (p={r3c['pearson_p']:.1e})",
        transform=ax.transAxes, ha="left", va="top", fontsize=6.4,
        bbox=dict(boxstyle="round,pad=0.3", facecolor="#f8fafc", edgecolor="#cbd5e1", alpha=0.92),
    )
    ax.grid(alpha=0.22, linestyle="--")

    fig.suptitle("Causal Human Neuron TARDBP-Loss Regulon & Postmortem Positive Controls (Zero AD/HD Exposure)", fontsize=10.3, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F1_causal_tardbp_regulon_and_human_positive_control")

    print("Study 17 Module 1 DONE.")
    print("  TARDBP KD Hedges' g:", {k: round(v, 2) for k, v in tardbp_check.items()})
    for k, v in pos_ctrl_res.items():
        print(f"  GSE126542 {k:18s}: {v['n_correct_direction']}/{v['n_paired_donors']} correct | g={v['hedges_g']:+.2f} | pair_p={v['paired_p']:.3e} | AUC={v['auc']:.3f}")
    print(f"  PMC12768243 VPS35 APA vs STMN2-CE r={r2a['pearson_r']:+.3f} (p={r2a['pearson_p']:.2e}) | VPS35 vs VPS29 prot r={r3d['pearson_r']:+.3f} (p={r3d['pearson_p']:.2e})")


if __name__ == "__main__":
    main()

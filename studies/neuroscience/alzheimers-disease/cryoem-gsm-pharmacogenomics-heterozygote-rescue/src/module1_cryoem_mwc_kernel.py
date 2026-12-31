"""Module 1: Freeze zero-refit 3D structural + MWC allosteric kernel (M0, M1, M2) using ONLY
7D8X/6IYC geometry, PMC9627667 MD contacts, amino-acid chemistry, and wild-type GSM IC50s.
ZERO mutant drug-response data is read in this module.
"""

from __future__ import annotations

import math
import re
from typing import Dict

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

from src.common import DATA, PALETTE, RESULTS, RT_KCAL, canonical_variant_key, read_json, save_fig, setup_mpl, write_json


def _aa_steric_factor(wt: str, mut: str) -> float:
    """First-principles side-chain perturbation multiplier (no fitting to drug outcomes)."""
    if not mut or mut == wt:
        return 0.0
    if mut == "P":
        return 2.0  # helix breaker
    if wt in ("G", "P") or mut == "G":
        return 1.6  # backbone hinge change
    charged = {"D", "E", "K", "R"}
    polar = {"N", "Q", "S", "T", "H", "Y"}
    if (wt in charged) != (mut in charged):
        return 1.5
    if (wt in polar) != (mut in polar):
        return 1.25
    return 1.0


def _parse_variant(key: str) -> tuple[str, int | None, str]:
    m = re.match(r"^([A-Z])(\d+)([A-Z])$", str(key).strip())
    if m:
        return m.group(1), int(m.group(2)), m.group(3)
    m2 = re.search(r"(\d+)", str(key))
    return "", (int(m2.group(1)) if m2 else None), ""


def main() -> None:
    atlas = pd.read_csv(DATA / "unified_7d8x_6iyc_psen1_psen2_app_atlas.csv")
    inv = read_json(RESULTS / "source_inventory.json")
    liu = pd.read_csv(DATA / "psen1_liu2023_discovery.csv")
    petit = pd.read_csv(DATA / "psen1_petit2022_mef_holdout.csv")
    psen2 = pd.read_csv(DATA / "psen2_homology_holdout.csv")
    app_tmd = pd.read_csv(DATA / "app_tmd_pmc12032737.csv")
    vep = pd.read_csv(DATA / "vep_and_liposome_benchmark.csv")
    pillai = pd.read_csv(DATA / "pillai_psen1_psen2_app.csv")

    # Build lookup tables from unified atlas
    p1_map = atlas[atlas["gene"] == "PSEN1"].set_index("resnum")
    p2_tmp = atlas[(atlas["gene"] == "PSEN1") & atlas["homolog_psen2_resnum"].notna()].copy()
    p2_tmp["p2_ri"] = p2_tmp["homolog_psen2_resnum"].astype(int)
    p2_map = p2_tmp.drop_duplicates("p2_ri").set_index("p2_ri")
    app_map = atlas[atlas["gene"] == "APP"].set_index("resnum")

    # Baseline intrinsic ddG_ES from biochemical Aβ37/42 or Aβ42/40 (ZERO drug response!)
    wt_liu = liu[liu["is_wt"]]
    wt_37_42_liu = float(np.exp(np.mean(np.log(wt_liu["ab37"] / wt_liu["ab42"]))))
    wt_42_40_liu = float(np.exp(np.mean(np.log(wt_liu["ab42"] / wt_liu["ab40"]))))
    ddg_es_map: Dict[tuple[str, str], float] = {}
    for _, r in liu[~liu["is_wt"]].iterrows():
        vk = str(r["variant_key"])
        # Positive ddG_ES = destabilizes closed/processive state E-S
        ddg_es_map[("PSEN1", vk)] = float(-RT_KCAL * np.log((r["ab37_imp"] / r["ab42_imp"]) / wt_37_42_liu))
    for _, r in petit[~petit["is_wt"]].iterrows():
        vk = str(r["variant_key"])
        if ("PSEN1", vk) not in ddg_es_map and pd.notna(r["ab37_imp"]) and pd.notna(r["ab42_imp"]):
            ddg_es_map[("PSEN1", vk)] = float(-RT_KCAL * np.log((r["ab37_imp"] / r["ab42_imp"]) / wt_37_42_liu))
    wt_p2 = psen2[psen2["is_wt"]].iloc[0]
    for _, r in psen2[~psen2["is_wt"]].iterrows():
        vk = str(r["psen2_key"])
        if pd.notna(r["psen2_ab37_42"]) and r["psen2_ab37_42"] > 0:
            ddg_es_map[("PSEN2", vk)] = float(-RT_KCAL * np.log(r["psen2_ab37_42"] / float(wt_p2["psen2_ab37_42"])))
    for _, r in pillai.iterrows():
        g, vk = str(r["gene"]), str(r["variant_key"])
        if (g, vk) not in ddg_es_map and pd.notna(r["ab42_40_ratio"]) and r["ab42_40_ratio"] > 0:
            ddg_es_map[(g, vk)] = float(RT_KCAL * np.log(r["ab42_40_ratio"] / 1.0))

    # AlphaMissense lookup (M0 null)
    am_map: Dict[tuple[str, str], float] = {}
    if "AlphaMissense_score" in vep.columns:
        for _, r in vep.dropna(subset=["AlphaMissense_score"]).iterrows():
            am_map[("PSEN1", str(r["variant_key"]))] = float(r["AlphaMissense_score"])
    if "AlphaMissense_score" in pillai.columns:
        for _, r in pillai.dropna(subset=["AlphaMissense_score"]).iterrows():
            am_map[(str(r["gene"]), str(r["variant_key"]))] = float(r["AlphaMissense_score"])

    # Frozen physical parameters (ZERO fitting to any mutant drug-response!)
    kernel = {
        "lambda_pocket_A": 6.0,
        "ddg_pocket_direct_scale_kcal": 2.4,  # ~1.5-3.5 kcal/mol steric contact energy
        "md_contact_weight": 1.0,
        "scaffold_dg_kcal": {
            "sulindac_sulfide_30uM": float(-RT_KCAL * math.log(30.0 / 35.0)),   # low coupling
            "sulindac_sulfide_60uM": float(-RT_KCAL * math.log(60.0 / 35.0)),
            "GSM-1_2500nM": float(-RT_KCAL * math.log(2500.0 / 180.0)),         # ~-1.62 kcal/mol
            "RO5254601_2500nM": float(-RT_KCAL * math.log(2500.0 / 380.0)),     # indole NTF/CTF
            "RO-02_500nM": float(-RT_KCAL * math.log(500.0 / 15.0)),            # ~-2.16 kcal/mol
            "RO7019009_500nM": float(-RT_KCAL * math.log(500.0 / 14.0)),        # ~-2.20 kcal/mol
            "BPN-15606_360nM": float(-RT_KCAL * math.log(360.0 / 12.0)),        # ~-2.10 kcal/mol
            "RG6289_10mgkg": float(-RT_KCAL * math.log(346.0 / 21.86)),         # brain exposure / WT IC50
        },
        "wt_ref_42_40_liu": wt_42_40_liu,
        "wt_ref_37_42_liu": wt_37_42_liu,
        "kabsch_rmsd_A": float(inv["unified_cryoem_atlas"]["kabsch_rmsd_A"]),
    }

    # Score all unique human variants across PSEN1, PSEN2, APP TMD
    all_vars = []
    seen = set()
    for _, r in liu[~liu["is_wt"]].iterrows():
        seen_k = ("PSEN1", str(r["variant_key"]))
        if seen_k not in seen:
            all_vars.append(("PSEN1", str(r["variant_key"]), float(r["aao"]) if pd.notna(r["aao"]) else None, "Liu2023"))
            seen.add(seen_k)
    for _, r in petit[~petit["is_wt"]].iterrows():
        seen_k = ("PSEN1", str(r["variant_key"]))
        if seen_k not in seen:
            all_vars.append(("PSEN1", str(r["variant_key"]), float(r["aao"]) if pd.notna(r["aao"]) else None, "Petit2022"))
            seen.add(seen_k)
    for _, r in psen2[~psen2["is_wt"]].iterrows():
        seen_k = ("PSEN2", str(r["psen2_key"]))
        if seen_k not in seen:
            all_vars.append(("PSEN2", str(r["psen2_key"]), float(r["psen2_aao"]) if pd.notna(r["psen2_aao"]) else None, "PMC11667513"))
            seen.add(seen_k)
    for _, r in app_tmd.iterrows():
        seen_k = ("APP", str(r["variant_key"]))
        if seen_k not in seen:
            all_vars.append(("APP", str(r["variant_key"]), float(r["aao"]) if pd.notna(r["aao"]) else None, "PMC12032737"))
            seen.add(seen_k)

    v_rows = []
    for gene, vk, aao, src in all_vars:
        wt_aa, rn, mut_aa = _parse_variant(vk)
        if gene == "PSEN1" and rn in p1_map.index:
            ar = p1_map.loc[rn]
        elif gene == "PSEN2" and rn in p2_map.index:
            ar = p2_map.loc[rn]
        elif gene == "APP" and rn in app_map.index:
            ar = app_map.loc[rn]
        else:
            ar = None
        if ar is not None and pd.notna(ar["dist_gzr_A"]):
            dg, df, dd = float(ar["dist_gzr_A"]), float(ar["dist_fto_A"]), float(ar["dist_dyad_A"])
            md_pct = float(ar["md_contact_pct"])
            tier = str(ar["gsm_tier"])
        else:
            dg = df = dd = np.nan
            md_pct = 0.0
            tier = "Unresolved_Loop"
        steric = _aa_steric_factor(wt_aa, mut_aa)
        if np.isfinite(dg):
            m1_decay = float(math.exp(-dg / kernel["lambda_pocket_A"]))
            ddg_pocket = float(kernel["ddg_pocket_direct_scale_kcal"] * m1_decay * (1.0 + md_pct / 100.0) * max(steric, 1.0))
        else:
            m1_decay = 0.0
            ddg_pocket = 0.0
        ddg_es = ddg_es_map.get((gene, vk), 0.5)
        v_rows.append({
            "gene": gene,
            "variant": vk,
            "source": src,
            "aao": aao,
            "dist_gzr_A": dg,
            "dist_fto_A": df,
            "dist_dyad_A": dd,
            "md_contact_pct": md_pct,
            "gsm_tier": tier,
            "m0_alphamissense": am_map.get((gene, vk), np.nan),
            "m1_dist_decay": m1_decay,
            "ddg_es_kcal": ddg_es,
            "ddg_pocket_kcal": ddg_pocket,
            "m2_total_barrier_kcal": ddg_es + ddg_pocket,
        })

    vdf = pd.DataFrame(v_rows)
    vdf.to_csv(DATA / "unified_3gene_variant_scores.csv", index=False)

    # Save frozen kernel JSON
    tier_by_gene = {
        g: {str(k): int(v) for k, v in gdf["gsm_tier"].value_counts().items()}
        for g, gdf in vdf.groupby("gene")
    }
    kernel_out = {
        "frozen_before_mutant_drug_eval": True,
        "parameters": kernel,
        "n_unique_variants_3gene": int(len(vdf)),
        "counts_by_gene": {str(k): int(v) for k, v in vdf["gene"].value_counts().items()},
        "tier_counts_by_gene": tier_by_gene,
        "tier_counts_total": {str(k): int(v) for k, v in vdf["gsm_tier"].value_counts().items()},
    }
    write_json(RESULTS / "module1_frozen_mwc_kernel.json", kernel_out)

    # Figure F1: Unified 3-gene 7D8X/6IYC E-S-GSM interface + APP TMD contacts
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(12.4, 4.1))

    # Panel A: APP-C83 TMD (APP770 numbering) distance to superposed 7D8X GZR GSM
    ax = axes[0]
    app_a = atlas[atlas["gene"] == "APP"].sort_values("resnum")
    ax.plot(app_a["resnum"], app_a["dist_gzr_A"], color=PALETTE["indigo"], linewidth=1.6, marker="o", markersize=3.5, label="APP-C83 -> 7D8X GZR")
    ax.plot(app_a["resnum"], app_a["dist_dyad_A"], color=PALETTE["slate"], linewidth=1.1, linestyle="--", label="APP-C83 -> catalytic dyad")
    ax.axhspan(0, 8.0, color=PALETTE["crimson"], alpha=0.09, label="Tier 1 (<8 Å)")
    for rn, lbl in [(705, "L705"), (714, "T714"), (716, "I716"), (717, "V717")]:
        sub = app_a[app_a["resnum"] == rn]
        if len(sub):
            y = float(sub["dist_gzr_A"].iloc[0])
            ax.scatter([rn], [y], s=32, color=PALETTE["crimson"], zorder=5)
            ax.annotate(lbl, (rn, y), xytext=(rn - 1.5, y + 2.0), fontsize=6.9, color=PALETTE["navy"])
    ax.set_xlabel("APP770 residue index (6IYC Chain E)")
    ax.set_ylabel("Min heavy-atom distance (Å)")
    ax.set_title(f"A. APP-C83 in 7D8X Frame (RMSD={kernel['kabsch_rmsd_A']:.2f} Å)", loc="left")
    ax.set_ylim(0, 34)
    ax.grid(alpha=0.22, linestyle="--")
    ax.legend(loc="upper right", fontsize=6.6)

    # Panel B: 3-gene human variant stratification
    ax = axes[1]
    tiers = ["Tier1_Direct", "Tier2_Allosteric", "Tier3_Distal", "Unresolved_Loop"]
    tlbls = ["Tier 1\n(<8 Å)", "Tier 2\n(8–18 Å)", "Tier 3\n(>18 Å)", "Unresolved\nLoop"]
    xp = np.arange(len(tiers))
    c1 = np.array([tier_by_gene.get("PSEN1", {}).get(t, 0) for t in tiers])
    c2 = np.array([tier_by_gene.get("PSEN2", {}).get(t, 0) for t in tiers])
    c3 = np.array([tier_by_gene.get("APP", {}).get(t, 0) for t in tiers])
    ax.bar(xp, c1, width=0.58, color=PALETTE["navy"], label=f"PSEN1 (n={int(c1.sum())})")
    ax.bar(xp, c2, bottom=c1, width=0.58, color=PALETTE["sky"], label=f"PSEN2 (n={int(c2.sum())})")
    ax.bar(xp, c3, bottom=c1 + c2, width=0.58, color=PALETTE["amber"], label=f"APP TMD (n={int(c3.sum())})")
    for i, tot in enumerate(c1 + c2 + c3):
        ax.text(i, tot + 2.5, str(int(tot)), ha="center", va="bottom", fontsize=7.5, fontweight="bold")
    ax.set_xticks(xp)
    ax.set_xticklabels(tlbls, fontsize=7.4)
    ax.set_ylabel("Unique human ADAD variants")
    ax.set_title(f"B. Three-Gene Variant Map (n={len(vdf)})", loc="left")
    ax.set_ylim(0, max(c1 + c2 + c3) * 1.18)
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="upper left", fontsize=7.0)

    # Panel C: Intrinsic ddG_ES vs Structural ddG_pocket (divergent predictions of M1 vs M2!)
    ax = axes[2]
    for g, col, mk in [("PSEN1", PALETTE["navy"], "o"), ("PSEN2", PALETTE["sky"], "s"), ("APP", PALETTE["amber"], "^")]:
        sub = vdf[vdf["gene"] == g]
        ax.scatter(sub["ddg_pocket_kcal"], sub["ddg_es_kcal"], s=22, alpha=0.76, color=col, marker=mk, label=g)
    ax.axhline(1.6, color=PALETTE["crimson"], linestyle="--", linewidth=1.0, label="GSM-1 coupling (~1.6)")
    ax.axhline(2.2, color=PALETTE["teal"], linestyle=":", linewidth=1.2, label="RO7019009 (~2.2)")
    ax.set_xlabel(r"Pocket perturbation $\Delta\Delta G_{\mathrm{pocket}}$ (kcal/mol)")
    ax.set_ylabel(r"Intrinsic E–S tilt $\Delta\Delta G_{\mathrm{E\text{-}S}}$ (kcal/mol)")
    ax.set_title("C. M1 (Pocket) vs M2 (Coupled MWC)", loc="left")
    ax.grid(alpha=0.22, linestyle="--")
    ax.legend(loc="upper right", fontsize=6.4)

    fig.suptitle("Unified Cryo-EM 7D8X/6IYC Enzyme–Substrate–Modulator Atlas Across PSEN1, PSEN2, and APP", fontsize=10.6, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F1_unified_cryoem_es_gsm_interface")

    print(f"Study 15 Module 1 DONE: {len(vdf)} unique variants stratified; Kabsch RMSD={kernel['kabsch_rmsd_A']:.3f} A")
    print("  Tiers by gene:", tier_by_gene)


if __name__ == "__main__":
    main()

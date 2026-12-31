"""Module 3: Cryo-EM 7D8X/6IYC GSM allosteric pocket atlas, MWC decomposition of nivegacetor
(RG6289) potency shifts, pharmacogenomic trial-tier stratification of human PSEN1/PSEN2 variants,
and 500-draw +/-35% Monte Carlo onset-shift bounds under frozen Module 1 clocks (T2a and T0).

Outputs:
  - results/module3_gsm_allostery_rg6289.json
  - figures/F3_cryoem_gsm_allostery_rg6289.{svg,pdf}
  - figures/F4_pharmacogenomic_trial_stratification.{svg,pdf}
"""

from __future__ import annotations

import math
import re
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import optimize, stats

from src.common import (
    DATA,
    PALETTE,
    RESULTS,
    RT_KCAL,
    read_json,
    save_fig,
    setup_mpl,
    write_json,
)


def _extract_resnum(key: str) -> int | None:
    m = re.search(r"(\d+)", str(key))
    return int(m.group(1)) if m else None


def _fit_hill_exposure(exposures: np.ndarray, y_rel: np.ndarray) -> Dict[str, float]:
    """Fit 1 + (Emax - 1) * x^h / (EC50^h + x^h) to in vivo RG6289 brain exposure vs WT ratio."""
    pos = exposures > 0
    xp = exposures[pos]
    yp = y_rel[pos]
    emax_init = float(yp[-1])
    ec50_init = float(np.median(xp))

    def resid(p: np.ndarray) -> np.ndarray:
        emax, log_ec50, log_h = p
        ec50 = np.exp(np.clip(log_ec50, -3, 10))
        h = np.exp(np.clip(log_h, -1.5, 1.5))
        pred = 1.0 + (emax - 1.0) * (xp ** h) / (ec50 ** h + xp ** h)
        return pred - yp

    res = optimize.least_squares(
        resid,
        x0=np.array([emax_init, np.log(max(ec50_init, 1.0)), 0.0]),
        bounds=([0.0, -3.0, -1.5], [100.0, 10.0, 1.5]),
    )
    emax, log_ec50, log_h = [float(v) for v in res.x]
    return {
        "emax_fold": emax,
        "ec50_ng_g": float(np.exp(log_ec50)),
        "hill_h": float(np.exp(log_h)),
    }


def _hill_eval(x: np.ndarray | float, emax: float, ec50: float, h: float) -> np.ndarray | float:
    xa = np.asarray(x, dtype=float)
    return 1.0 + (emax - 1.0) * (xa ** h) / (ec50 ** h + xa ** h)


def _stratify_variants(atlas: pd.DataFrame) -> Dict[str, object]:
    """Map all human PSEN1 (Liu 2023 + Petit 2022) and PSEN2 (PMC11667513) variants to 7D8X GSM tiers."""
    p1_idx = atlas.set_index("psen1_resnum")
    p2_idx = atlas.dropna(subset=["psen2_resnum"]).copy()
    p2_idx["psen2_resnum_i"] = p2_idx["psen2_resnum"].astype(int)
    p2_idx = p2_idx.drop_duplicates("psen2_resnum_i").set_index("psen2_resnum_i")

    liu = pd.read_csv(DATA / "psen1_liu2023_discovery.csv")
    liu_mut = liu[(~liu["is_wt"]) & liu["aao"].notna()].copy()
    petit = pd.read_csv(DATA / "psen1_petit2022_mef_holdout.csv")
    petit_mut = petit[(~petit["is_wt"])].copy()
    psen2 = pd.read_csv(DATA / "psen2_homology_holdout.csv")
    p2_mut = psen2[(~psen2["is_wt"])].copy()

    def lookup_psen1(key: str) -> Dict[str, object]:
        rn = _extract_resnum(key)
        if rn is None or rn not in p1_idx.index:
            return {"resnum": rn, "dist_gzr_A": None, "dist_fto_A": None, "dist_dyad_A": None, "gsm_tier": "Unresolved_Loop"}
        row = p1_idx.loc[rn]
        return {
            "resnum": rn,
            "dist_gzr_A": float(row["dist_7d8x_gzr_gsm_A"]) if pd.notna(row["dist_7d8x_gzr_gsm_A"]) else None,
            "dist_fto_A": float(row["dist_7d8x_fto_gsi_A"]) if pd.notna(row["dist_7d8x_fto_gsi_A"]) else None,
            "dist_dyad_A": float(row["dist_7d8x_dyad_A"]) if pd.notna(row["dist_7d8x_dyad_A"]) else None,
            "gsm_tier": str(row["gsm_tier"]),
        }

    def lookup_psen2(key: str) -> Dict[str, object]:
        rn = _extract_resnum(key)
        if rn is None or rn not in p2_idx.index:
            return {"resnum": rn, "homolog_psen1": None, "dist_gzr_A": None, "dist_fto_A": None, "dist_dyad_A": None, "gsm_tier": "Unresolved_Loop"}
        row = p2_idx.loc[rn]
        return {
            "resnum": rn,
            "homolog_psen1": int(row["psen1_resnum"]),
            "dist_gzr_A": float(row["dist_7d8x_gzr_gsm_A"]) if pd.notna(row["dist_7d8x_gzr_gsm_A"]) else None,
            "dist_fto_A": float(row["dist_7d8x_fto_gsi_A"]) if pd.notna(row["dist_7d8x_fto_gsi_A"]) else None,
            "dist_dyad_A": float(row["dist_7d8x_dyad_A"]) if pd.notna(row["dist_7d8x_dyad_A"]) else None,
            "gsm_tier": str(row["gsm_tier"]),
        }

    recs = []
    seen = set()
    # Liu 2023 PSEN1
    for _, r in liu_mut.iterrows():
        vk = str(r["variant_key"])
        info = lookup_psen1(vk)
        recs.append({"gene": "PSEN1", "variant": vk, "source": "Liu2023", "aao": float(r["aao"]), **info})
        seen.add(("PSEN1", vk))
    # Petit 2022 PSEN1 disjoint additions
    for _, r in petit_mut.iterrows():
        vk = str(r["variant_key"])
        if ("PSEN1", vk) in seen:
            continue
        info = lookup_psen1(vk)
        aao_v = float(r["aao"]) if pd.notna(r["aao"]) else None
        recs.append({"gene": "PSEN1", "variant": vk, "source": "Petit2022", "aao": aao_v, **info})
        seen.add(("PSEN1", vk))
    # PMC11667513 PSEN2
    for _, r in p2_mut.iterrows():
        vk = str(r["psen2_key"])
        if ("PSEN2", vk) in seen:
            continue
        info = lookup_psen2(vk)
        aao_v = float(r["psen2_aao"]) if pd.notna(r["psen2_aao"]) else None
        recs.append({"gene": "PSEN2", "variant": vk, "source": "PMC11667513", "aao": aao_v, **info})
        seen.add(("PSEN2", vk))

    vdf = pd.DataFrame(recs)
    tier_counts_all = {str(k): int(v) for k, v in vdf["gsm_tier"].value_counts().items()}
    tier_counts_by_gene = {
        g: {str(k): int(v) for k, v in gdf["gsm_tier"].value_counts().items()}
        for g, gdf in vdf.groupby("gene")
    }
    tier1_list = (
        vdf[vdf["gsm_tier"] == "Tier1_Direct"]
        .sort_values(["dist_gzr_A", "gene", "variant"])
        [["gene", "variant", "source", "aao", "dist_gzr_A", "dist_dyad_A"]]
        .astype(object)
        .where(lambda x: pd.notna(x), None)
        .to_dict("records")
    )
    tier2_examples = (
        vdf[(vdf["gsm_tier"] == "Tier2_Allosteric") & (vdf["variant"].isin(["N141I", "N135D", "M139V", "M139T", "I143T", "M146L", "M146V", "L166P", "S169L", "S170F", "H163R", "H163Y", "G384A"]))]
        .sort_values(["dist_gzr_A"])
        [["gene", "variant", "source", "aao", "dist_gzr_A", "dist_dyad_A"]]
        .astype(object)
        .where(lambda x: pd.notna(x), None)
        .to_dict("records")
    )

    # Check AAO by tier among resolved PSEN1 variants
    p1_res = vdf[(vdf["gene"] == "PSEN1") & vdf["aao"].notna() & (vdf["gsm_tier"] != "Unresolved_Loop")].copy()
    tier_aao_stats = {}
    groups = []
    for tname in ("Tier1_Direct", "Tier2_Allosteric", "Tier3_Distal"):
        vals = p1_res.loc[p1_res["gsm_tier"] == tname, "aao"].to_numpy(float)
        if len(vals):
            groups.append(vals)
            tier_aao_stats[tname] = {
                "n": int(len(vals)),
                "mean_aao": float(np.mean(vals)),
                "median_aao": float(np.median(vals)),
                "sd_aao": float(np.std(vals, ddof=1)) if len(vals) > 1 else 0.0,
            }
    kw_stat, kw_p = stats.kruskal(*groups) if len(groups) == 3 else (0.0, 1.0)

    return {
        "n_total_unique_variants": int(len(vdf)),
        "n_psen1_unique": int((vdf["gene"] == "PSEN1").sum()),
        "n_psen2_unique": int((vdf["gene"] == "PSEN2").sum()),
        "tier_counts_all": tier_counts_all,
        "tier_counts_by_gene": tier_counts_by_gene,
        "psen1_aao_by_tier": tier_aao_stats,
        "psen1_aao_kruskal_stat": float(kw_stat),
        "psen1_aao_kruskal_p": float(kw_p),
        "tier1_direct_contact_variants": tier1_list,
        "tier2_latch_examples": tier2_examples,
        "all_variants_compact": vdf[["gene", "variant", "aao", "dist_gzr_A", "gsm_tier"]].astype(object).where(lambda x: pd.notna(x), None).to_dict("records"),
    }


def _run_rg6289_monte_carlo(
    rg: Dict[str, object],
    frozen: Dict[str, object],
    mwc: Dict[str, object],
) -> Dict[str, object]:
    """500-draw +/-35% MC ensemble mapping in vivo RG6289 brain exposure -> delta AAO bounds."""
    t5 = rg["in_vivo_appswe_table5"]
    arms = ["vehicle", "rg6289_1mgkg", "rg6289_3mgkg", "rg6289_10mgkg", "rg6289_30mgkg"]
    exposures = np.array([0.0 if a == "vehicle" else float(t5[a]["brain_exposure_ng_g"]) for a in arms])
    r37_42_rel = np.array([float(t5[a]["ab37_pct"]) / float(t5[a]["ab42_pct"]) for a in arms])
    r42_40_rel = np.array([float(t5[a]["ab42_pct"]) / float(t5[a]["ab40_pct"]) for a in arms])
    rdual_rel = np.array([
        (float(t5[a]["ab37_pct"]) + float(t5[a]["ab38_pct"])) / float(t5[a]["ab42_pct"])
        for a in arms
    ])

    hill_37_42 = _fit_hill_exposure(exposures, r37_42_rel)
    hill_42_40 = _fit_hill_exposure(exposures, r42_40_rel)

    # GSI 30 mg/kg comparison (no Aβ37 enrichment; collapses total flux to 30%!)
    gsi = t5["gsi_30mgkg"]
    gsi_summary = {
        "ab42_pct": float(gsi["ab42_pct"]),
        "ab40_pct": float(gsi["ab40_pct"]),
        "ab37_pct": float(gsi["ab37_pct"]),
        "ab_total_pct": float(gsi["ab_total_pct"]),
        "r37_42_rel_wt": float(gsi["ab37_pct"] / gsi["ab42_pct"]),
        "r42_40_rel_wt": float(gsi["ab42_pct"] / gsi["ab40_pct"]),
    }

    slope_t2a = float(frozen["models"]["T2a"]["slope"])
    slope_t0 = float(frozen["models"]["T0"]["slope"])  # negative

    # Table 6 IC50 fold shifts (KO background avoids endogenous WT masking)
    fold_e280a = float(mwc["psen1_e280a_vs_wt_ko"]["ic50_fold_shift"])
    fold_n141i = float(mwc["psen2_n141i_vs_wt_ko"]["ic50_fold_shift"])

    # Seeded 500-draw +/-35% MC parameter jitter
    rng = np.random.default_rng(1430)
    n_mc = 500
    j_slope_2a = rng.uniform(0.65, 1.35, n_mc)
    j_slope_0 = rng.uniform(0.65, 1.35, n_mc)
    j_ec50 = rng.uniform(0.65, 1.35, n_mc)
    j_emax = rng.uniform(0.65, 1.35, n_mc)
    j_fold_t1 = rng.uniform(10.0, 200.0, n_mc)  # representative severe Tier 1 pocket steric clash (unmeasured!)
    j_fold_n141i = fold_n141i * rng.uniform(0.65, 1.35, n_mc)
    j_fold_e280a = fold_e280a * rng.uniform(0.65, 1.35, n_mc)

    # Evaluate across doses (ng/g brain exposure) and intervention start fractions tau_start
    # Linear remaining-fraction hazard rule: starting at age fraction tau_start of untreated T_AAO,
    # only (1 - tau_start) fraction of the remaining path length can be slowed by GSM modulation.
    # For Tier 3 (E280A), Tier 2 (N141I measured), Tier 1 (hypothetical steric clash 10-200x), and GSI.
    doses = [
        ("rg6289_1mgkg", float(t5["rg6289_1mgkg"]["brain_exposure_ng_g"])),
        ("rg6289_3mgkg", float(t5["rg6289_3mgkg"]["brain_exposure_ng_g"])),
        ("rg6289_10mgkg", float(t5["rg6289_10mgkg"]["brain_exposure_ng_g"])),
        ("rg6289_30mgkg", float(t5["rg6289_30mgkg"]["brain_exposure_ng_g"])),
    ]
    tau_starts = [0.0, 0.4, 0.7, 0.9]

    def summarize_draws(arr: np.ndarray) -> Dict[str, float]:
        p05, p50, p95 = np.percentile(arr, [5, 50, 95])
        return {"p05": float(p05), "p50": float(p50), "p95": float(p95)}

    scenarios: Dict[str, Dict[str, Dict[str, object]]] = {}
    for gname, fold_draws in (
        ("Tier3_PSEN1_E280A_measured", j_fold_e280a),
        ("Tier2_PSEN2_N141I_measured", j_fold_n141i),
        ("Tier1_Hypothetical_Steric_Clash_10_200x", j_fold_t1),
    ):
        scenarios[gname] = {}
        for dlabel, exp_ng in doses:
            eff_exp = exp_ng / fold_draws
            r37_eff = _hill_eval(
                eff_exp,
                1.0 + (hill_37_42["emax_fold"] - 1.0) * j_emax,
                hill_37_42["ec50_ng_g"] * j_ec50,
                hill_37_42["hill_h"],
            )
            r42_eff = 1.0 + (hill_42_40["emax_fold"] - 1.0) * j_emax * (eff_exp ** hill_42_40["hill_h"]) / (
                (hill_42_40["ec50_ng_g"] * j_ec50) ** hill_42_40["hill_h"] + eff_exp ** hill_42_40["hill_h"]
            )
            r42_eff = np.maximum(r42_eff, 0.05)
            d_t2a_full = (slope_t2a * j_slope_2a) * np.log(np.maximum(r37_eff, 1e-6))
            d_t0_full = (slope_t0 * j_slope_0) * np.log(r42_eff)
            tau_out = {}
            for tau in tau_starts:
                rem = 1.0 - tau
                tau_out[f"tau_{tau:.1f}"] = {
                    "remaining_fraction": float(rem),
                    "T2a_delta_aao_yr": summarize_draws(d_t2a_full * rem),
                    "T0_delta_aao_yr": summarize_draws(d_t0_full * rem),
                }
            scenarios[gname][dlabel] = {
                "brain_exposure_ng_g": exp_ng,
                "r37_42_fold_p50": float(np.median(r37_eff)),
                "r42_40_fold_p50": float(np.median(r42_eff)),
                "by_start_fraction": tau_out,
            }

    # GSI 30 mg/kg hypothetical shift under frozen T2a (showing collapse of flux + weak processivity change)
    gsi_d_t2a = (slope_t2a * j_slope_2a) * np.log(gsi_summary["r37_42_rel_wt"])
    gsi_d_t0 = (slope_t0 * j_slope_0) * np.log(gsi_summary["r42_40_rel_wt"])

    return {
        "n_mc_draws": n_mc,
        "parameter_jitter_range": [0.65, 1.35],
        "in_vivo_appswe_points": {
            "arms": arms,
            "exposures_ng_g": exposures.tolist(),
            "r37_42_rel_wt": r37_42_rel.tolist(),
            "r42_40_rel_wt": r42_40_rel.tolist(),
            "rdual_rel_wt": rdual_rel.tolist(),
        },
        "hill_fits": {"r37_42": hill_37_42, "r42_40": hill_42_40},
        "gsi_30mgkg_comparator": {
            **gsi_summary,
            "T2a_full_delta_aao_yr": summarize_draws(gsi_d_t2a),
            "T0_full_delta_aao_yr": summarize_draws(gsi_d_t0),
        },
        "onset_shift_scenarios": scenarios,
    }


def _make_figures_f3_f4(
    atlas: pd.DataFrame,
    mwc: Dict[str, object],
    strat: Dict[str, object],
    mc: Dict[str, object],
) -> None:
    setup_mpl()

    # Figure F3: Cryo-EM 7D8X pocket profile + MWC IC50 shift + RG6289 Hill curves
    fig, axes = plt.subplots(1, 3, figsize=(12.2, 4.1))

    # Panel A: Residue distance profile to 7D8X GZR (E2012 GSM) highlighting TM3 switch & key mutations
    ax = axes[0]
    res_df = atlas.dropna(subset=["dist_7d8x_gzr_gsm_A"])
    ax.plot(res_df["psen1_resnum"], res_df["dist_7d8x_gzr_gsm_A"], color=PALETTE["slate"], linewidth=0.9, alpha=0.8)
    ax.axhspan(0, 8.0, color=PALETTE["crimson"], alpha=0.09, label="Tier 1 (<8 Å)")
    ax.axhspan(8.0, 18.0, color=PALETTE["amber"], alpha=0.08, label="Tier 2 (8–18 Å)")
    diff = res_df[(~res_df["paralog_identical"]) & (res_df["dist_7d8x_gzr_gsm_A"] < 8.0)]
    ax.scatter(diff["psen1_resnum"], diff["dist_7d8x_gzr_gsm_A"], s=24, color=PALETTE["crimson"], zorder=4, label="Paralog diff (<8 Å)")
    for ri, lbl, dx, dy in [(135, "N135\n(N141)", -42, 6.0), (177, "TM3\nF177", 14, 2.0), (280, "E280A", 14, 1.5)]:
        row = res_df[res_df["psen1_resnum"] == ri]
        if len(row):
            d = float(row["dist_7d8x_gzr_gsm_A"].iloc[0])
            ax.scatter([ri], [d], s=36, color=PALETTE["navy"], zorder=5)
            ax.annotate(lbl, (ri, d), xytext=(ri + dx, d + dy), fontsize=6.8, color=PALETTE["navy"],
                        arrowprops=dict(arrowstyle="-", color=PALETTE["navy"], lw=0.6))
    ax.set_xlabel("PSEN1 residue index (UniProt P49768)")
    ax.set_ylabel("Min heavy-atom dist to 7D8X GZR (Å)")
    ax.set_title("A. 7D8X GSM Contact Profile", loc="left")
    ax.set_ylim(0, 49)
    ax.grid(alpha=0.22, linestyle="--")
    ax.legend(loc="upper center", ncol=2, fontsize=6.4)

    # Panel B: MWC IC50 potency shift (PMC13254515 Table 6, PS1/2 KO background)
    ax = axes[1]
    labels = ["WT\nPSEN1", "PSEN1\nE280A", "WT\nPSEN2", "PSEN2\nN141I"]
    means = [
        mwc["wt_psen1_ko_ic50_nm"],
        mwc["psen1_e280a_ko_ic50_nm"],
        mwc["wt_psen2_ko_ic50_nm"],
        mwc["psen2_n141i_ko_ic50_nm"],
    ]
    sds = [
        mwc["wt_psen1_ko_sd_nm"],
        mwc["psen1_e280a_ko_sd_nm"],
        mwc["wt_psen2_ko_sd_nm"],
        mwc["psen2_n141i_ko_sd_nm"],
    ]
    colors = [PALETTE["teal"], PALETTE["teal"], PALETTE["amber"], PALETTE["crimson"]]
    x = np.arange(4)
    bars = ax.bar(x, means, yerr=sds, capsize=3, color=colors, width=0.6, alpha=0.88)
    ax.set_yscale("log")
    ax.set_ylim(1, 55000)
    ax.set_xticks(x)
    ax.set_xticklabels(labels, fontsize=7.6)
    ax.set_ylabel("Nivegacetor (RG6289) IC50 (nM)")
    ax.set_title("B. Measured Potency Collapse (KO)", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    for b, v, sd in zip(bars, means, sds):
        ax.text(b.get_x() + b.get_width() / 2, (v + sd) * 1.18, f"{v:.1f}" if v < 100 else f"{v:,.0f}", ha="center", va="bottom", fontsize=7.0)
    ax.text(0.03, 0.96, f"E280A: {mwc['psen1_e280a_vs_wt_ko']['ic50_fold_shift']:.2f}× (+{mwc['psen1_e280a_vs_wt_ko']['ddg_kcal_mol']:.2f} kcal/mol)\nN141I: {mwc['psen2_n141i_vs_wt_ko']['ic50_fold_shift']:,.0f}× (+{mwc['psen2_n141i_vs_wt_ko']['ddg_kcal_mol']:.2f} kcal/mol)",
            transform=ax.transAxes, ha="left", va="top", fontsize=6.8,
            bbox=dict(boxstyle="round,pad=0.24", facecolor="white", edgecolor="#cbd5e1", alpha=0.92))

    # Panel C: In vivo APPSwe brain exposure vs Aβ37/42 fold increase (PMC13254515 Table 5)
    ax = axes[2]
    pts = mc["in_vivo_appswe_points"]
    exps = np.array(pts["exposures_ng_g"])
    y37 = np.array(pts["r37_42_rel_wt"])
    y42 = np.array(pts["r42_40_rel_wt"])
    h37 = mc["hill_fits"]["r37_42"]
    xg = np.logspace(0.3, 3.3, 120)
    yg = _hill_eval(xg, h37["emax_fold"], h37["ec50_ng_g"], h37["hill_h"])
    ax.plot(xg, yg, color=PALETTE["teal"], linewidth=1.7, label="Hill fit: Aβ37/Aβ42")
    ax.scatter(exps[1:], y37[1:], s=34, color=PALETTE["teal"], zorder=4)
    ax.axhline(mc["gsi_30mgkg_comparator"]["r37_42_rel_wt"], color=PALETTE["slate"], linestyle="--", linewidth=1.1, label="GSI 30 mg/kg (total Aβ=30%)")
    ax.set_xscale("log")
    ax.set_xlabel("Brain nivegacetor exposure (ng/g)")
    ax.set_ylabel("Relative to vehicle WT (=1.0)")
    ax.set_title("C. In Vivo Brain Processivity Shift", loc="left")
    ax.grid(alpha=0.22, linestyle="--")
    ax.legend(loc="upper left", fontsize=6.8)
    ax.text(0.97, 0.06, f"EC50 = {h37['ec50_ng_g']:.0f} ng/g\nEmax = {h37['emax_fold']:.1f}× WT",
            transform=ax.transAxes, ha="right", va="bottom", fontsize=7.0,
            bbox=dict(boxstyle="round,pad=0.24", facecolor="white", edgecolor="#cbd5e1", alpha=0.92))

    fig.suptitle("Cryo-EM 7D8X Allosteric Pocket and Clinical Nivegacetor (RG6289) Pharmacology", fontsize=10.6, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F3_cryoem_gsm_allostery_rg6289")

    # Figure F4: Pharmacogenomic stratification counts + Monte Carlo onset-shift bounds
    fig, axes = plt.subplots(1, 2, figsize=(10.2, 4.3))

    # Panel A: Human PSEN1 + PSEN2 mutation counts across 3 GSM tiers
    ax = axes[0]
    tiers = ["Tier1_Direct", "Tier2_Allosteric", "Tier3_Distal", "Unresolved_Loop"]
    tlabels = ["Tier 1\nDirect\n(<8 Å)", "Tier 2\nAllosteric\n(8–18 Å)", "Tier 3\nDistal\n(>18 Å)", "Unresolved\nLoop\n(no 7D8X)"]
    c1 = [strat["tier_counts_by_gene"].get("PSEN1", {}).get(t, 0) for t in tiers]
    c2 = [strat["tier_counts_by_gene"].get("PSEN2", {}).get(t, 0) for t in tiers]
    xp = np.arange(len(tiers))
    ax.bar(xp, c1, width=0.58, color=PALETTE["navy"], label=f"PSEN1 (n={strat['n_psen1_unique']})")
    ax.bar(xp, c2, bottom=c1, width=0.58, color=PALETTE["sky"], label=f"PSEN2 (n={strat['n_psen2_unique']})")
    for i, (a, b) in enumerate(zip(c1, c2)):
        ax.text(i, a + b + 2, str(a + b), ha="center", va="bottom", fontsize=7.6, fontweight="bold")
    ax.set_xticks(xp)
    ax.set_xticklabels(tlabels, fontsize=7.5)
    ax.set_ylabel("Unique human variants")
    ax.set_title("A. Structural Stratification of Human Variants", loc="left")
    ax.set_ylim(0, max(a + b for a, b in zip(c1, c2)) * 1.18)
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="upper left", fontsize=7.4)

    # Panel B: 500-draw +/-35% MC predicted onset shifts at 10 mg/kg brain exposure across start fraction
    ax = axes[1]
    taus = [0.0, 0.4, 0.7, 0.9]
    x_t = np.arange(len(taus))
    w = 0.25
    scen_specs = [
        ("Tier3_PSEN1_E280A_measured", "Tier 3: PSEN1 E280A (1.27×)", PALETTE["teal"], -w),
        ("Tier2_PSEN2_N141I_measured", "Tier 2: PSEN2 N141I (1,180×)", PALETTE["crimson"], 0.0),
        ("Tier1_Hypothetical_Steric_Clash_10_200x", "Tier 1: Steric clash (10–200×)", PALETTE["amber"], w),
    ]
    for skey, slbl, col, off in scen_specs:
        meds, lo_err, hi_err = [], [], []
        for tau in taus:
            d = mc["onset_shift_scenarios"][skey]["rg6289_10mgkg"]["by_start_fraction"][f"tau_{tau:.1f}"]["T2a_delta_aao_yr"]
            meds.append(d["p50"])
            lo_err.append(d["p50"] - d["p05"])
            hi_err.append(d["p95"] - d["p50"])
        ax.bar(x_t + off, meds, width=w * 0.92, yerr=[lo_err, hi_err], capsize=2.8, color=col, alpha=0.88, label=slbl)
    ax.set_xticks(x_t)
    ax.set_xticklabels([f"τ = {t:.1f}\n({int((1-t)*100)}% rem.)" for t in taus], fontsize=7.5)
    ax.set_ylabel("Conditional ΔAAO shift (yr, T2a clock)")
    ax.set_title("B. RG6289 10 mg/kg Bounds (500 MC Draws, ±35%)", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="upper right", fontsize=6.8)

    fig.suptitle("Pharmacogenomic Trial Stratification and Conditional Onset-Shift Ensembles", fontsize=10.6, fontweight="bold", y=1.02)
    fig.tight_layout()
    save_fig(fig, "F4_pharmacogenomic_trial_stratification")


def main() -> None:
    atlas = pd.read_csv(DATA / "cryoem_7d8x_6iyc_pocket_atlas.csv")
    rg = read_json(DATA / "rg6289_clinical_gsm_pharmacology.json")
    frozen = read_json(RESULTS / "module1_frozen_psen1_clock.json")

    ic = rg["mutation_ic50_table6"]
    wt1 = float(ic["WT_PSEN1_KO"]["ic50_mean_nm"])
    e280 = float(ic["PSEN1_E280A_KO"]["ic50_mean_nm"])
    wt2 = float(ic["WT_PSEN2_KO"]["ic50_mean_nm"])
    n141 = float(ic["PSEN2_N141I_KO"]["ic50_mean_nm"])

    fold_e280 = e280 / wt1
    fold_n141 = n141 / wt2
    ddg_e280 = RT_KCAL * math.log(fold_e280)
    ddg_n141 = RT_KCAL * math.log(fold_n141)

    n135_d = float(atlas.loc[atlas["psen1_resnum"] == 135, "dist_7d8x_gzr_gsm_A"].iloc[0])
    e280_d = float(atlas.loc[atlas["psen1_resnum"] == 280, "dist_7d8x_gzr_gsm_A"].iloc[0])

    # Paralog differences inside direct GSM contact shell (< 8.0 A)
    direct = atlas[atlas["dist_7d8x_gzr_gsm_A"] < 8.0].sort_values("dist_7d8x_gzr_gsm_A")
    direct_diffs = direct[~direct["paralog_identical"]]

    mwc = {
        "wt_psen1_ko_ic50_nm": wt1,
        "wt_psen1_ko_sd_nm": float(ic["WT_PSEN1_KO"]["ic50_sd_nm"]),
        "psen1_e280a_ko_ic50_nm": e280,
        "psen1_e280a_ko_sd_nm": float(ic["PSEN1_E280A_KO"]["ic50_sd_nm"]),
        "wt_psen2_ko_ic50_nm": wt2,
        "wt_psen2_ko_sd_nm": float(ic["WT_PSEN2_KO"]["ic50_sd_nm"]),
        "psen2_n141i_ko_ic50_nm": n141,
        "psen2_n141i_ko_sd_nm": float(ic["PSEN2_N141I_KO"]["ic50_sd_nm"]),
        "wt_psen2_vs_wt_psen1_potency_ratio": float(wt1 / wt2),
        "psen1_e280a_vs_wt_ko": {
            "dist_7d8x_gzr_A": e280_d,
            "ic50_fold_shift": float(fold_e280),
            "ddg_kcal_mol": float(ddg_e280),
        },
        "psen2_n141i_vs_wt_ko": {
            "homolog_psen1_resnum": 135,
            "dist_7d8x_gzr_A": n135_d,
            "ic50_fold_shift": float(fold_n141),
            "ddg_kcal_mol": float(ddg_n141),
            "excess_ddg_over_e280a_kcal_mol": float(ddg_n141 - ddg_e280),
        },
        "direct_shell_lt8A_total": int(len(direct)),
        "direct_shell_lt8A_paralog_diffs": direct_diffs[
            ["psen1_resnum", "psen1_aa", "psen2_resnum", "psen2_aa", "dist_7d8x_gzr_gsm_A"]
        ].astype(object).where(lambda x: pd.notna(x), None).to_dict("records"),
    }

    strat = _stratify_variants(atlas)
    mc = _run_rg6289_monte_carlo(rg, frozen, mwc)

    out = {
        "mwc_allosteric_decomposition": mwc,
        "variant_stratification": strat,
        "rg6289_monte_carlo": mc,
    }
    write_json(RESULTS / "module3_gsm_allostery_rg6289.json", out)
    _make_figures_f3_f4(atlas, mwc, strat, mc)

    print("Module 3 DONE (cryo-EM allostery + RG6289 MC bounds).")
    print(f"  Direct shell (<8A): {len(direct)} residues, {len(direct_diffs)} paralog differences")
    print(f"  E280A fold shift: {fold_e280:.2f}x (+{ddg_e280:.2f} kcal/mol) | N141I: {fold_n141:,.1f}x (+{ddg_n141:.2f} kcal/mol)")
    print(f"  Unique variants stratified: {strat['n_total_unique_variants']} (PSEN1={strat['n_psen1_unique']}, PSEN2={strat['n_psen2_unique']})")
    print(f"  Tier counts: {strat['tier_counts_all']}")
    t3 = mc["onset_shift_scenarios"]["Tier3_PSEN1_E280A_measured"]["rg6289_10mgkg"]["by_start_fraction"]["tau_0.0"]["T2a_delta_aao_yr"]
    t2 = mc["onset_shift_scenarios"]["Tier2_PSEN2_N141I_measured"]["rg6289_10mgkg"]["by_start_fraction"]["tau_0.0"]["T2a_delta_aao_yr"]
    print(f"  RG6289 10mg/kg tau=0 T2a ΔAAO: E280A med={t3['p50']:.1f} [{t3['p05']:.1f}, {t3['p95']:.1f}] yr | N141I med={t2['p50']:.2f} [{t2['p05']:.2f}, {t2['p95']:.2f}] yr")


if __name__ == "__main__":
    main()

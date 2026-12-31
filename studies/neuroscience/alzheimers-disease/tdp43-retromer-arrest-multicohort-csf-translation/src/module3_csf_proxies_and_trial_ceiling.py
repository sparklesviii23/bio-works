"""Module 3: Living human CSF mass-spectrometry proxy audit (2026) & conditional Phase 3 ceiling bounds.

Part A ([OBSERVED DATA]):
  1. PMC13071172 (Alzheimers & Dementia DADM 2026): Discovery (Table_1), Replication 1 (Table_2),
     and Replication 2 (Table_3) CSF MS detectability & standardized group differences (FTD/AD/DLB vs SCD/CN).
  2. PMC13846432 (Molecular Neurodegeneration Sep 2026, n=1,104 ADNI): TMT-MS Table S4
     Asymptomatic AD vs AT- Controls and Symptomatic MCI/AD vs AT- Controls across synaptic-vesicle,
     lysosomal/retromer, and neuronal-injury axes.

Part B ([CONDITIONAL MATH] + [EXPLORATORY SIMULATION]):
  Non-circular algebraic Phase 3 anti-amyloid efficacy ceiling bounds:
    E_obs = rho_pure * [1 - pi_TDP * (1 - alpha_res)]
  Anchors pi_TDP directly to explicit partial-identification bounds:
    - Lower bound: bulk-RNA excess above Ctrl 95th pct (Module 2, deduplicated n=649 AD)
    - Upper range: literature neuropathological LATE-NC prevalence in older AD (25% - 40%)
  Runs a seeded 500-draw +/-35% Monte Carlo sensitivity ensemble (zero calibration on trial outcomes)
  and computes screening enrichment gain for trial sample-size/effect-size calculations.
"""

from __future__ import annotations

import json
import math
from typing import Dict, List, Optional

import matplotlib.pyplot as plt
import numpy as np
from scipy import stats

from src.common import DATA, PALETTE, RESULTS, read_json, save_fig, setup_mpl, write_json


def _diff_z(entry: Dict[str, object], g1: str, g2: str) -> Optional[Dict[str, float]]:
    em = entry["emmean"]
    se = entry["se"]
    m1, m2 = em.get(g1), em.get(g2)
    s1, s2 = se.get(g1), se.get(g2)
    if m1 is None or m2 is None or s1 is None or s2 is None:
        return None
    sed = math.sqrt(max(s1 * s1 + s2 * s2, 1e-12))
    z = (m1 - m2) / sed
    p = float(2.0 * (1.0 - stats.norm.cdf(abs(z))))
    return {"diff": float(m1 - m2), "se_diff": float(sed), "z": float(z), "p": p}


def main() -> None:
    p1307 = json.loads((DATA / "pmc13071172_csf_ms.json").read_text(encoding="utf-8"))
    p1384 = json.loads((DATA / "pmc13846432_adni_csf_ms.json").read_text(encoding="utf-8"))
    m2 = read_json(RESULTS / "module2_multicohort_ad_hd.json")

    # Part A1: Audit PMC13071172 detectability & differential profiles
    key_direct = ["VPS35", "VPS29", "VPS26B", "VPS26A", "STMN2", "UNC13A", "TARDBP"]
    key_proxies = ["NPTX2", "NPTX1", "NPTXR", "VGF", "SCG2", "PCSK1N", "CHGB", "CTSD", "CTSB", "CTSL", "SORT1", "LAMP1", "LAMP2", "GRN", "GAP43", "SYT1", "NRGN", "YWHAG", "NEFL", "MAPT", "SNAP25", "TREM2", "GFAP", "SPP1"]

    def _summarize_1307(block: Dict[str, object], ref_grp: str, target_grps: List[str]) -> Dict[str, object]:
        by_gene: Dict[str, List[Dict[str, object]]] = {}
        for row in block["proteins"]:
            by_gene.setdefault(row["gene"], []).append(row)
        res: Dict[str, object] = {}
        for g in key_direct + key_proxies:
            rows = by_gene.get(g, [])
            if not rows:
                res[g] = {"detected_in_table": False, "presence_pct": 0.0, "included": False, "contrasts": {}}
                continue
            # Prefer highest presence_pct row (canonical isoform)
            best = max(rows, key=lambda r: r["presence_pct"])
            contrasts: Dict[str, object] = {}
            if best["included"]:
                for tg in target_grps:
                    d = _diff_z(best, tg, ref_grp)
                    if d is not None:
                        contrasts[f"{tg}_vs_{ref_grp}"] = d
                if "FTD" in target_grps and "AD" in target_grps:
                    d_fa = _diff_z(best, "FTD", "AD")
                    if d_fa is not None:
                        contrasts["FTD_vs_AD"] = d_fa
            res[g] = {
                "detected_in_table": True,
                "uniprot": best["uniprot"],
                "gene_raw": best["gene_raw"],
                "presence_pct": float(best["presence_pct"]),
                "included": bool(best["included"]),
                "contrasts": contrasts,
            }
        return res

    disc_sum = _summarize_1307(p1307["discovery"], "SCD", ["MCI_Ab+", "AD", "DLB", "FTD"])
    rep1_sum = _summarize_1307(p1307["replication_1"], "SCD", ["MCI_Ab+", "AD", "DLB", "FTD"])
    rep2_sum = _summarize_1307(p1307["replication_2"], "CN", ["MCI_Ab-", "MCI_Ab+", "AD"])

    # Part A2: PMC13846432 (n=1,104 ADNI TMT-MS)
    adni_by_gene: Dict[str, Dict[str, object]] = {}
    for r in p1384["tmt_ms_focus"]:
        g = r["gene"]
        # Keep row with smaller symptomatic p-value if multiple isoforms exist
        if g not in adni_by_gene or (r["sym_ad_vs_atneg_p"] or 1.0) < (adni_by_gene[g]["sym_ad_vs_atneg_p"] or 1.0):
            adni_by_gene[g] = r

    # Compute direct detectability summary
    direct_detect = {}
    for g in key_direct:
        direct_detect[g] = {
            "PMC13071172_disc_pct": disc_sum[g]["presence_pct"],
            "PMC13071172_rep1_pct": rep1_sum[g]["presence_pct"],
            "PMC13071172_rep2_pct": rep2_sum[g]["presence_pct"],
            "PMC13846432_adni_tmt_present": g in adni_by_gene,
        }

    # Synaptic-vesicle depression vs Neuronal-injury surge divergence in ADNI TMT-MS
    syn_genes = ["NPTX2", "VGF", "SCG2", "CHGB", "PCSK1N", "CTSL", "CTSD"]
    inj_genes = ["YWHAG", "NEFL", "MAPT", "GAP43", "NRGN", "SYT1"]
    syn_sym = [adni_by_gene[g]["sym_ad_vs_atneg_std_coef"] for g in syn_genes if g in adni_by_gene and adni_by_gene[g]["sym_ad_vs_atneg_std_coef"] is not None]
    inj_sym = [adni_by_gene[g]["sym_ad_vs_atneg_std_coef"] for g in inj_genes if g in adni_by_gene and adni_by_gene[g]["sym_ad_vs_atneg_std_coef"] is not None]
    syn_asym = [adni_by_gene[g]["asym_ad_vs_atneg_std_coef"] for g in syn_genes if g in adni_by_gene and adni_by_gene[g]["asym_ad_vs_atneg_std_coef"] is not None]
    inj_asym = [adni_by_gene[g]["asym_ad_vs_atneg_std_coef"] for g in inj_genes if g in adni_by_gene and adni_by_gene[g]["asym_ad_vs_atneg_std_coef"] is not None]

    # Part B: Non-circular algebraic Phase 3 anti-amyloid efficacy ceiling & 500-draw MC ensemble
    dedup = m2["deduplicated_pool_S_core_depleted"]
    pi_bulk_excess = max(0.0, float(dedup["excess_above_ctrl_p95"]))
    pi_bulk_raw = float(dedup["ad_frac_gt_ctrl_p95"])
    pi_late_low, pi_late_high = 0.25, 0.40

    # Deterministic scenario grid for exact algebraic identity:
    # E_obs = rho_pure * [1 - pi_TDP * (1 - alpha_res)]
    pi_grid = np.linspace(0.0, 0.55, 56)
    rho_pure_nom = 0.45   # Hypothetical counterfactual efficacy in pure Aβ+tau (NOT fitted to trials)
    alpha_res_nom = 0.15  # Hypothetical residual responsiveness in TDP-43-arrested stratum

    rng = np.random.default_rng(1703)
    n_mc = 500
    # +/-35% jitter around nominal priors (truncated to physical domain [0, 1])
    rho_mc = np.clip(rho_pure_nom * rng.uniform(0.65, 1.35, size=n_mc), 0.10, 0.85)
    alpha_mc = np.clip(alpha_res_nom * rng.uniform(0.65, 1.35, size=n_mc), 0.0, 0.60)
    # Also draw sensitivity & specificity for a future cryptic-peptide CSF assay (Se=0.75 +/- 20%, Sp=0.85 +/- 10%)
    se_mc = np.clip(0.75 * rng.uniform(0.80, 1.20, size=n_mc), 0.40, 0.98)
    sp_mc = np.clip(0.85 * rng.uniform(0.90, 1.10, size=n_mc), 0.60, 0.99)

    def _mc_summary(pi_val: float) -> Dict[str, object]:
        e_unscreened = rho_mc * (1.0 - pi_val * (1.0 - alpha_mc))
        # Post-screening residual prevalence of TDP-43 arrest among test-negative enrolled cohort:
        # P(TDP+ | Test-) = [pi * (1 - Se)] / [pi * (1 - Se) + (1 - pi) * Sp]
        num = pi_val * (1.0 - se_mc)
        den = np.maximum(num + (1.0 - pi_val) * sp_mc, 1e-12)
        pi_post = num / den
        e_enriched = rho_mc * (1.0 - pi_post * (1.0 - alpha_mc))
        gain_abs = e_enriched - e_unscreened
        # Trial sample size multiplier proportional to (E_unscreened / E_enriched)^2
        ss_ratio = (e_unscreened / np.maximum(e_enriched, 1e-6)) ** 2
        return {
            "pi_tdp": float(pi_val),
            "unscreened_eff_p05_p50_p95": [float(x) for x in np.percentile(e_unscreened, [5, 50, 95])],
            "enriched_eff_p05_p50_p95": [float(x) for x in np.percentile(e_enriched, [5, 50, 95])],
            "abs_gain_p05_p50_p95": [float(x) for x in np.percentile(gain_abs, [5, 50, 95])],
            "sample_size_ratio_p05_p50_p95": [float(x) for x in np.percentile(ss_ratio, [5, 50, 95])],
            "attenuation_frac_p05_p50_p95": [float(x) for x in np.percentile(pi_val * (1.0 - alpha_mc), [5, 50, 95])],
        }

    scenarios = {
        "bulk_rna_excess_bound": _mc_summary(pi_bulk_excess),
        "bulk_rna_raw_p95_bound": _mc_summary(pi_bulk_raw),
        "late_neuropath_lower_25pct": _mc_summary(pi_late_low),
        "late_neuropath_mid_33pct": _mc_summary(0.325),
        "late_neuropath_upper_40pct": _mc_summary(pi_late_high),
    }

    # Partial-identification band across pi in [pi_bulk_excess, pi_late_high]
    pi_id_lo, pi_id_hi = pi_bulk_excess, pi_late_high
    # Worst/best algebraic bounds given rho_pure in [0.35, 0.55] and alpha_res in [0.0, 0.30]
    e_curve_med = np.array([np.median(rho_mc * (1.0 - p * (1.0 - alpha_mc))) for p in pi_grid])
    e_curve_p05 = np.array([np.percentile(rho_mc * (1.0 - p * (1.0 - alpha_mc)), 5) for p in pi_grid])
    e_curve_p95 = np.array([np.percentile(rho_mc * (1.0 - p * (1.0 - alpha_mc)), 95) for p in pi_grid])

    out = {
        "direct_tdp43_retromer_csf_detectability": direct_detect,
        "pmc13071172_discovery": disc_sum,
        "pmc13071172_replication_1": rep1_sum,
        "pmc13071172_replication_2": rep2_sum,
        "pmc13846432_adni": {
            "cohort_n_total": p1384["cohort_n_total"],
            "dx_bl_counts": p1384["dx_bl_counts"],
            "amyloid_status_counts": p1384["amyloid_status_counts"],
            "n_tmt_proteins_tested": p1384["n_tmt_proteins_tested"],
            "by_gene": adni_by_gene,
            "mean_std_coef_summary": {
                "synaptic_lysosomal_sym_ad": float(np.mean(syn_sym)) if syn_sym else 0.0,
                "injury_shedding_sym_ad": float(np.mean(inj_sym)) if inj_sym else 0.0,
                "synaptic_lysosomal_asym_ad": float(np.mean(syn_asym)) if syn_asym else 0.0,
                "injury_shedding_asym_ad": float(np.mean(inj_asym)) if inj_asym else 0.0,
            },
        },
        "trial_ceiling_model": {
            "epistemic_tier": "[CONDITIONAL MATH] + [EXPLORATORY SIMULATION]",
            "non_circular_note": "Parameters (rho_pure=0.45 +/-35%, alpha_res=0.15 +/-35%) are NOT calibrated to any Phase 3 clinical trial outcome.",
            "n_mc_draws": n_mc,
            "seed": 1703,
            "partial_id_pi_bounds": [float(pi_id_lo), float(pi_id_hi)],
            "scenarios": scenarios,
            "reference_phase3_band_pct": [27.0, 35.0],
        },
    }
    write_json(RESULTS / "module3_csf_and_trial_ceiling.json", out)

    # ---------- FIGURE F4: Living CSF Proteomics + Conditional Phase 3 Trial Ceiling ----------
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(13.0, 4.35))

    # Panel A: PMC13071172 Replication 1 (best coverage, 92-100%) FTD vs SCD, AD vs SCD, DLB vs SCD z-scores
    ax = axes[0]
    p_show = ["NPTX2", "NPTXR", "VGF", "SCG2", "PCSK1N", "CTSD", "CTSB", "CTSL", "SORT1", "LAMP2", "TREM2"]
    p_show = [g for g in p_show if rep1_sum[g]["included"] and "FTD_vs_SCD" in rep1_sum[g]["contrasts"]]
    yp = np.arange(len(p_show))[::-1]
    h = 0.25
    z_ftd = [rep1_sum[g]["contrasts"]["FTD_vs_SCD"]["z"] for g in p_show]
    z_ad = [rep1_sum[g]["contrasts"]["AD_vs_SCD"]["z"] for g in p_show]
    z_dlb = [rep1_sum[g]["contrasts"]["DLB_vs_SCD"]["z"] for g in p_show]
    ax.barh(yp + h, z_ftd, height=h * 0.9, color=PALETTE["crimson"], alpha=0.88, label="FTD vs SCD")
    ax.barh(yp, z_ad, height=h * 0.9, color=PALETTE["teal"], alpha=0.88, label="AD vs SCD")
    ax.barh(yp - h, z_dlb, height=h * 0.9, color=PALETTE["amber"], alpha=0.82, label="DLB vs SCD")
    ax.axvline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.axvline(-1.96, color=PALETTE["muted"], linewidth=0.7, linestyle=":")
    ax.axvline(1.96, color=PALETTE["muted"], linewidth=0.7, linestyle=":")
    ax.set_yticks(yp)
    ax.set_yticklabels(p_show, fontsize=7.0)
    ax.set_xlabel("Standardized difference (z-score vs SCD)")
    ax.set_title("A. PMC13071172 Rep1 Living CSF MS", loc="left")
    ax.legend(loc="lower left", fontsize=6.1)
    ax.text(0.03, 0.96, "Direct VPS35/STMN2:\n0.0–1.3% detected", transform=ax.transAxes, ha="left", va="top",
            fontsize=5.9, bbox=dict(boxstyle="round,pad=0.22", facecolor="#fef2f2", edgecolor=PALETTE["crimson"], alpha=0.92))
    ax.set_xlim(min(min(z_ftd), min(z_ad), min(z_dlb)) - 0.5, max(max(z_ftd), max(z_ad), max(z_dlb)) + 0.6)
    ax.set_ylim(-0.7, len(p_show) + 0.35)
    ax.grid(axis="x", alpha=0.22, linestyle="--")

    # Panel B: PMC13846432 (n=1,104 ADNI TMT-MS) Asymptomatic AD vs Symptomatic AD divergence
    ax = axes[1]
    adni_order = ["NPTX2", "VGF", "SCG2", "CHGB", "PCSK1N", "CTSL", "CTSD", "SORT1", "VPS29", "SNAP25", "SYT1", "NRGN", "GAP43", "MAPT", "NEFL", "YWHAG"]
    adni_order = [g for g in adni_order if g in adni_by_gene and adni_by_gene[g]["sym_ad_vs_atneg_std_coef"] is not None]
    ya = np.arange(len(adni_order))[::-1]
    c_sym = [adni_by_gene[g]["sym_ad_vs_atneg_std_coef"] for g in adni_order]
    c_asym = [adni_by_gene[g]["asym_ad_vs_atneg_std_coef"] for g in adni_order]
    ax.barh(ya + 0.17, c_sym, height=0.33, color=PALETTE["navy"], alpha=0.90, label="Symp. MCI/AD vs AT−")
    ax.barh(ya - 0.17, c_asym, height=0.33, color=PALETTE["sky"], alpha=0.80, label="Asymp. AD vs AT−")
    ax.axvline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.set_yticks(ya)
    ax.set_yticklabels(adni_order, fontsize=6.8)
    ax.set_xlabel("Standardized TMT-MS coefficient (ADNI n=1,104)")
    ax.set_title("B. PMC13846432 CSF Divergence", loc="left")
    ax.legend(loc="lower right", fontsize=6.1)
    ax.grid(axis="x", alpha=0.22, linestyle="--")

    # Panel C: Non-circular Phase 3 efficacy ceiling curve (500-draw +/-35% MC)
    ax = axes[2]
    ax.fill_between(pi_grid * 100, e_curve_p05 * 100, e_curve_p95 * 100, color=PALETTE["teal"], alpha=0.22, label="MC 5th–95th pct (±35%)")
    ax.plot(pi_grid * 100, e_curve_med * 100, color=PALETTE["teal"], linewidth=2.0, label="Median E_obs ceiling")
    ax.axhspan(27.0, 35.0, color=PALETTE["muted"], alpha=0.20, label="Ref. Phase 3 range (27–35%)")
    ax.axvspan(pi_bulk_excess * 100, pi_bulk_raw * 100, color=PALETTE["indigo"], alpha=0.14, label=f"Bulk RNA ({pi_bulk_excess*100:.1f}–{pi_bulk_raw*100:.1f}%)")
    ax.axvspan(25.0, 40.0, color=PALETTE["amber"], alpha=0.16, label="LATE neuropath (25–40%)")
    ax.set_xlim(0, 55)
    ax.set_ylim(0, 68)
    ax.set_xlabel("Occult TDP-43 / retromer arrest fraction π_TDP (%)")
    ax.set_ylabel("Observed anti-amyloid slowing ceiling (%)")
    ax.set_title("C. Conditional Phase 3 Efficacy Ceiling", loc="left")
    ax.legend(loc="upper right", fontsize=5.8)
    ax.grid(alpha=0.22, linestyle="--")

    fig.suptitle("Living Human CSF Mass-Spectrometry Proxies (2026) & Conditional Phase 3 Trial Efficacy Bounds", fontsize=10.2, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F4_csf_proteomics_and_trial_ceiling")

    print("Study 17 Module 3 DONE.")
    print("  Direct CSF MS detectability:", direct_detect)
    print(f"  ADNI TMT-MS divergence: syn/lyso sym={out['pmc13846432_adni']['mean_std_coef_summary']['synaptic_lysosomal_sym_ad']:+.3f} vs injury sym={out['pmc13846432_adni']['mean_std_coef_summary']['injury_shedding_sym_ad']:+.3f}")
    for sk, sv in scenarios.items():
        print(f"  {sk:28s}: π={sv['pi_tdp']*100:4.1f}% | E_unscr={sv['unscreened_eff_p05_p50_p95'][1]*100:4.1f}% [{sv['unscreened_eff_p05_p50_p95'][0]*100:.1f},{sv['unscreened_eff_p05_p50_p95'][2]*100:.1f}] -> E_enr={sv['enriched_eff_p05_p50_p95'][1]*100:4.1f}% | SS ratio={sv['sample_size_ratio_p05_p50_p95'][1]:.2f}x")


if __name__ == "__main__":
    main()

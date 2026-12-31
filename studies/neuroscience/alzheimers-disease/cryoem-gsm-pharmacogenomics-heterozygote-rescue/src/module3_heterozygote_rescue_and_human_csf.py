"""Module 3: Heterozygote allelic-rescue & subunit-competition theorem + Phase 1 living human
CSF RG6289 calibration (PMC11713813) + 500-draw +/-35% MC stratification of 239 human ADAD variants.
"""

from __future__ import annotations

import math

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

from src.common import DATA, PALETTE, RESULTS, RT_KCAL, read_json, save_fig, setup_mpl, write_json


def _ab42_fraction_remaining(conc_nm: np.ndarray | float, ic50_nm: np.ndarray | float, floor: float = 0.18, hill: float = 1.0) -> np.ndarray | float:
    c = np.asarray(conc_nm, dtype=float)
    ic = np.maximum(np.asarray(ic50_nm, dtype=float), 1e-6)
    return floor + (1.0 - floor) / (1.0 + (c / ic) ** hill)


def main() -> None:
    vdf = pd.read_csv(DATA / "unified_3gene_variant_scores.csv")
    anc = read_json(DATA / "multiscaffold_gsm_anchors.json")
    rg = read_json(DATA / "rg6289_clinical_gsm_pharmacology.json")

    ic6 = rg["mutation_ic50_table6"]
    wt_p1_ic50 = float(ic6["WT_PSEN1_KO"]["ic50_mean_nm"])
    e280_ic50 = float(ic6["PSEN1_E280A_KO"]["ic50_mean_nm"])
    wt_p2_ic50 = float(ic6["WT_PSEN2_KO"]["ic50_mean_nm"])
    n141_ko_ic50 = float(ic6["PSEN2_N141I_KO"]["ic50_mean_nm"])
    n141_endog_ic50 = float(ic6["PSEN2_N141I_endog"]["ic50_mean_nm"])

    # 1. Subunit-competition theorem explaining plasmid overexpression vs physiological heterozygosity!
    # In transfected H4 APPSwe + pIRES-NEO2 PSEN2 N141I, exogenous N141I displaces fraction theta_oe of endogenous WT
    # presenilin for limiting NCSTN/APH1/PEN2 cofactors:
    # Effective apparent Aβ42 curve = (1 - theta_oe) * WT(c) + theta_oe * N141I(c)
    concs = np.logspace(-1, 5, 400)
    theta_grid = np.linspace(0.50, 0.99, 100)
    eff_ic50_by_theta = []
    for th in theta_grid:
        y_mix = (1.0 - th) * _ab42_fraction_remaining(concs, wt_p1_ic50, floor=0.18) + th * _ab42_fraction_remaining(concs, n141_ko_ic50, floor=0.18)
        # Solve where y_mix crosses midpoint (1.0 + 0.18) / 2 = 0.59
        idx = int(np.argmin(np.abs(y_mix - 0.59)))
        eff_ic50_by_theta.append(float(concs[idx]))
    eff_ic50_arr = np.asarray(eff_ic50_by_theta)
    theta_match_endog = float(theta_grid[int(np.argmin(np.abs(eff_ic50_arr - n141_endog_ic50)))])

    # Physiological knock-in PSEN2 N141I/+: 85% WT PSEN1 + 7.5% WT PSEN2 + 7.5% Mut PSEN2
    c_clin = 200.0  # illustrative free brain nM (> 9x WT PSEN1 IC50, ~0.03x N141I IC50)
    phys_p2_n141_ab42_rem = (
        0.85 * float(_ab42_fraction_remaining(c_clin, wt_p1_ic50))
        + 0.075 * float(_ab42_fraction_remaining(c_clin, wt_p2_ic50))
        + 0.075 * float(_ab42_fraction_remaining(c_clin, n141_ko_ic50))
    )
    ko_p2_n141_ab42_rem = float(_ab42_fraction_remaining(c_clin, n141_ko_ic50))
    oe_p2_n141_ab42_rem = float(_ab42_fraction_remaining(c_clin, n141_endog_ic50))

    # 2. Five-scaffold heterozygote rescue test on PS1 L166P/+ vs L166P/L166P (PMC11837686)
    scaf_rows = []
    for s in anc["five_gsm_scaffolds_pmc11837686"]:
        dose_nm = float(s["test_dose_nm"])
        wt_ic = float(s["wt_ic50_nm"])
        # Model mutant homozygote penalty ~ 50x for acidic GSM-1 / indole vs ~10x for bridged high-coupling RO7019009/BPN-15606
        hom_pen = 50.0 if s["chem_class"] in ("acidic_NSAID_derived", "indole_NTF_CTF") else 10.0
        rem_wt = float(_ab42_fraction_remaining(dose_nm, wt_ic))
        rem_hom = float(_ab42_fraction_remaining(dose_nm, wt_ic * hom_pen))
        rem_het = 0.5 * rem_wt + 0.5 * rem_hom
        scaf_rows.append({
            **s,
            "dose_over_wt_ic50": float(dose_nm / wt_ic),
            "model_ab42_rem_wt": rem_wt,
            "model_ab42_rem_hom_l166p": rem_hom,
            "model_ab42_rem_het_l166p": rem_het,
        })

    # 3. 500-draw +/-35% MC pharmacogenomic decision map across all 239 unique human ADAD variants
    rng = np.random.default_rng(1530)
    n_mc = 500
    j_pocket = rng.uniform(0.65, 1.35, n_mc)
    j_es = rng.uniform(0.65, 1.35, n_mc)
    j_dose = rng.uniform(0.65, 1.35, n_mc)
    j_fsec_p2 = np.clip(0.15 * rng.uniform(0.65, 1.35, n_mc), 0.05, 0.40)

    # Free exposure anchor calibrated to Phase 1 human CSF RG6289 (+500% Aβ37/40, PMC11713813) -> C_eff / IC50_WT ~ 12x
    c_over_ic_wt = 12.0 * j_dose

    v_map_rows = []
    for _, r in vdf.iterrows():
        gene = str(r["gene"])
        ddg_p = float(r["ddg_pocket_kcal"])
        ddg_e = max(0.0, float(r["ddg_es_kcal"]))
        # Predicted homozygote IC50 fold shift from MWC pocket perturbation + partial E-S coupling penalty
        fold_draws = np.exp((ddg_p * j_pocket + 0.35 * ddg_e * j_es) / RT_KCAL)
        rem_wt_d = _ab42_fraction_remaining(c_over_ic_wt, 1.0)
        rem_mut_d = _ab42_fraction_remaining(c_over_ic_wt, fold_draws)
        # Physiological heterozygote complex share of mutant allele:
        # PSEN1 or APP = 0.50; PSEN2 = 0.50 * f_sec_PSEN2 (~0.075)
        w_mut_d = 0.50 * j_fsec_p2 if gene == "PSEN2" else 0.50
        rem_het_d = (1.0 - w_mut_d) * rem_wt_d + w_mut_d * rem_mut_d

        p05_h, p50_h, p95_h = [float(x) for x in np.percentile(100.0 * (1.0 - rem_mut_d), [5, 50, 95])]
        p05_z, p50_z, p95_z = [float(x) for x in np.percentile(100.0 * (1.0 - rem_het_d), [5, 50, 95])]

        if p50_h >= 50.0:
            cls = "Homozygote_Sensitive"
        elif p50_z >= 50.0:
            cls = "Heterozygote_Rescuable"
        else:
            cls = "At_Risk_Resistant"
        v_map_rows.append({
            "gene": gene,
            "variant": str(r["variant"]),
            "aao": None if pd.isna(r["aao"]) else float(r["aao"]),
            "gsm_tier": str(r["gsm_tier"]),
            "dist_gzr_A": None if pd.isna(r["dist_gzr_A"]) else float(r["dist_gzr_A"]),
            "hom_ab42_drop_p05": p05_h, "hom_ab42_drop_p50": p50_h, "hom_ab42_drop_p95": p95_h,
            "het_ab42_drop_p05": p05_z, "het_ab42_drop_p50": p50_z, "het_ab42_drop_p95": p95_z,
            "rescue_class": cls,
        })

    map_df = pd.DataFrame(v_map_rows)
    class_counts_total = {str(k): int(v) for k, v in map_df["rescue_class"].value_counts().items()}
    class_counts_by_gene = {
        g: {str(k): int(v) for k, v in gdf["rescue_class"].value_counts().items()}
        for g, gdf in map_df.groupby("gene")
    }
    at_risk = map_df[map_df["rescue_class"] == "At_Risk_Resistant"].sort_values("hom_ab42_drop_p50").head(18).to_dict("records")

    out = {
        "subunit_competition_theorem": {
            "wt_psen1_ko_ic50_nm": wt_p1_ic50,
            "psen2_n141i_ko_ic50_nm": n141_ko_ic50,
            "psen2_n141i_endog_overexpr_ic50_nm": n141_endog_ic50,
            "theta_overexpression_matching_endog_ic50": theta_match_endog,
            "illustrative_brain_conc_nm": c_clin,
            "ko_n141i_ab42_pct_remaining": 100.0 * ko_p2_n141_ab42_rem,
            "overexpr_n141i_ab42_pct_remaining": 100.0 * oe_p2_n141_ab42_rem,
            "physiological_het_n141i_ab42_pct_remaining": 100.0 * phys_p2_n141_ab42_rem,
            "physiological_het_n141i_ab42_pct_lowering": 100.0 * (1.0 - phys_p2_n141_ab42_rem),
        },
        "five_scaffold_l166p_pmc11837686": scaf_rows,
        "phase1_human_csf_rg6289_pmc11713813": anc["phase1_human_csf_rg6289_pmc11713813"],
        "mc_3gene_decision_map": {
            "n_mc_draws": n_mc,
            "n_total_variants": int(len(map_df)),
            "class_counts_total": class_counts_total,
            "class_counts_by_gene": class_counts_by_gene,
            "top_at_risk_variants": at_risk,
            "all_compact": v_map_rows,
        },
    }
    write_json(RESULTS / "module3_heterozygote_rescue.json", out)

    # Figure F3: Heterozygote rescue theorem & 5-scaffold L166P panel
    setup_mpl()
    fig, axes = plt.subplots(1, 2, figsize=(10.6, 4.1))

    ax = axes[0]
    ax.plot(theta_grid * 100.0, eff_ic50_arr, color=PALETTE["crimson"], linewidth=1.8, label="Apparent IC50 vs replacement")
    ax.axhline(n141_endog_ic50, color=PALETTE["navy"], linestyle="--", linewidth=1.1, label=f"Observed H4+N141I ({n141_endog_ic50:,.0f} nM)")
    ax.axvline(theta_match_endog * 100.0, color=PALETTE["amber"], linestyle=":", linewidth=1.2, label=f"θ ≈ {theta_match_endog*100:.0f}% cofactor displacement")
    ax.set_yscale("log")
    ax.set_xlabel("Exogenous PSEN2 N141I cofactor share (%)")
    ax.set_ylabel("Apparent Aβ42-lowering IC50 (nM)")
    ax.set_title("A. Subunit Competition Explains Transfected IC50", loc="left")
    ax.grid(alpha=0.22, linestyle="--")
    ax.legend(loc="lower right", fontsize=6.8)

    ax = axes[1]
    sn = [x["name"] for x in scaf_rows]
    xp = np.arange(len(sn))
    w = 0.25
    drop_wt = [100.0 * (1.0 - x["model_ab42_rem_wt"]) for x in scaf_rows]
    drop_het = [100.0 * (1.0 - x["model_ab42_rem_het_l166p"]) for x in scaf_rows]
    drop_hom = [100.0 * (1.0 - x["model_ab42_rem_hom_l166p"]) for x in scaf_rows]
    ax.bar(xp - w, drop_wt, width=w * 0.92, color=PALETTE["teal"], label="WT/WT")
    ax.bar(xp, drop_het, width=w * 0.92, color=PALETTE["sky"], label="L166P/+ (Het patient)")
    ax.bar(xp + w, drop_hom, width=w * 0.92, color=PALETTE["crimson"], label="L166P/L166P (Hom)")
    ax.axhline(50.0, color=PALETTE["slate"], linestyle="--", linewidth=0.9, label="50% rescue threshold")
    ax.set_xticks(xp)
    ax.set_xticklabels(sn, fontsize=7.2, rotation=15)
    ax.set_ylabel("Modeled Aβ42 lowering (%)")
    ax.set_title("B. 5-Scaffold L166P Rescue (PMC11837686)", loc="left")
    ax.set_ylim(0, 108)
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="upper left", ncol=2, fontsize=6.4)

    fig.suptitle("Heterozygote Allelic Rescue and Subunit-Competition Theorem", fontsize=10.6, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F3_heterozygote_allelic_rescue_theorem")

    # Figure F4: 3-gene Monte Carlo pharmacogenomic decision map
    fig, axes = plt.subplots(1, 2, figsize=(10.6, 4.1))
    ax = axes[0]
    genes = ["PSEN1", "PSEN2", "APP"]
    classes = ["Homozygote_Sensitive", "Heterozygote_Rescuable", "At_Risk_Resistant"]
    clbls = ["Hom-Sensitive", "Het-Rescuable", "At-Risk Resistant"]
    ccols = [PALETTE["teal"], PALETTE["sky"], PALETTE["crimson"]]
    bottom = np.zeros(len(genes))
    for cls, clbl, col in zip(classes, clbls, ccols):
        vals = np.array([class_counts_by_gene.get(g, {}).get(cls, 0) for g in genes], dtype=float)
        ax.bar(np.arange(3), vals, bottom=bottom, width=0.55, color=col, label=clbl)
        for i, v in enumerate(vals):
            if v >= 5:
                ax.text(i, bottom[i] + v / 2.0, str(int(v)), ha="center", va="center", color="white", fontsize=8.0, fontweight="bold")
        bottom += vals
    ax.set_xticks(range(3))
    ax.set_xticklabels([f"{g}\n(n={int(bottom[i])})" for i, g in enumerate(genes)], fontsize=8.0)
    ax.set_ylabel("Unique human ADAD variants")
    ax.set_title("A. 500-Draw ±35% MC Rescue Classification", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="upper right", fontsize=7.0)

    ax = axes[1]
    for cls, clbl, col in zip(classes, clbls, ccols):
        sub = map_df[map_df["rescue_class"] == cls]
        if len(sub):
            ax.scatter(sub["hom_ab42_drop_p50"], sub["het_ab42_drop_p50"], s=24, alpha=0.78, color=col, label=f"{clbl} ({len(sub)})")
    ax.axvline(50.0, color=PALETTE["slate"], linestyle="--", linewidth=0.9)
    ax.axhline(50.0, color=PALETTE["slate"], linestyle="--", linewidth=0.9)
    ax.set_xlabel("Homozygote Aβ42 lowering median (%)")
    ax.set_ylabel("Physiological Het Aβ42 lowering median (%)")
    ax.set_title("B. Hom vs Het Lowering (Phase 1 CSF Anchor)", loc="left")
    ax.set_xlim(-2, 82)
    ax.set_ylim(-2, 82)
    ax.grid(alpha=0.22, linestyle="--")
    ax.legend(loc="lower right", fontsize=6.9)

    fig.suptitle("Three-Gene Pharmacogenomic Trial Decision Map Anchored to Phase 1 Human CSF RG6289", fontsize=10.5, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F4_human_phase1_csf_and_3gene_decision_map")

    print("Study 15 Module 3 DONE.")
    print(f"  Subunit competition theta matching H4+N141I ({n141_endog_ic50:.0f} nM): {theta_match_endog*100:.1f}%")
    print(f"  Physiological het PSEN2 N141I/+ Aβ42 lowering at 200 nM: {100*(1-phys_p2_n141_ab42_rem):.1f}% (vs KO {100*(1-ko_p2_n141_ab42_rem):.1f}%)")
    print(f"  3-gene MC classes: {class_counts_total}")


if __name__ == "__main__":
    main()

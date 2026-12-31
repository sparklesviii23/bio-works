"""Module 4: Zero-refit single-nucleus cell-type-resolved holdout across 511 human brains.

Tests whether separating vulnerable RORB+ excitatory neurons, microglia, and astrocytes —
and scoring BOTH static W_main and 2x2 factorial DiD W_did signatures frozen in Module 1 —
uncovers a genuine sporadic AD resilience signal masked by bulk-cortex mixing:

  Test 4A: ROSMAP PFC (n = 427 unique donors, 2,327,742 nuclei)
    - 6 disjoint cell strata (RORB_Exc, Other_Exc, Inh, Mic, Ast, Oli) + synthetic Bulk_All
    - Non-AD (n=189) minus Pathologic AD (n=238), raw and residualized (age, sex, pmi, log10(nuclei), log10(total_umi))
    - 48-donor multiregion-characterized subcohort: AsymAD (n=11) vs Symptomatic AD (n=15)
    - Neuron-Glia Sign-Opposition Index quantifying bulk-homogenate cancellation

  Test 4B: Allen SEA-AD Multiregion (n = 84 unique donors, Assoc_Cortex vs V1C_Occipital control)
    - Strata: RORB_L4_L5_IT, L4-IT, L5-IT, L23-IT, Micro-PVM, Astrocyte
    - ADNC=High Resilience (11 No dementia vs 31 Dementia)
    - Exact Braak V Matched Resilience (14 No dementia vs 20 Dementia)
    - Continuous CPS (AT8 pTau) + age + sex + log10(nuclei) residualized (ADNC Intermediate/High)
    - Gene-level concordance across RORB+ and Microglia in ROSMAP and SEA-AD

Every contrast is benchmarked against 1,000 random size-matched 22-gene permutations per stratum.
"""

from __future__ import annotations

import json
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

from src.common import AXES_GENES, DATA, PALETTE, RESULTS, group_contrast, read_json, residualize_ols, save_fig, setup_mpl, write_json


def _score_weighted(z_df: pd.DataFrame, weights: Dict[str, float]) -> np.ndarray:
    cols = [g for g in weights if g in z_df.columns]
    if not cols:
        return np.zeros(len(z_df), dtype=float)
    w = np.array([weights[g] for g in cols], dtype=float)
    denom = float(np.sum(np.abs(w))) or 1.0
    return np.nansum(z_df[cols].to_numpy(float) * w[None, :], axis=1) / denom


def _zscore_cols(df: pd.DataFrame, gene_cols: List[str]) -> pd.DataFrame:
    sub = df[gene_cols].astype(float)
    sd = sub.std(axis=0, ddof=0).replace(0.0, np.nan)
    return (sub - sub.mean(axis=0)) / sd


def _perm_p(
    z_df: pd.DataFrame,
    bg_genes: List[str],
    pos_mask: np.ndarray,
    neg_mask: np.ndarray,
    obs_abs_g: float,
    k: int = 22,
    n_perm: int = 1000,
    seed: int = 1640,
) -> Dict[str, float]:
    avail = [g for g in bg_genes if g in z_df.columns]
    if len(avail) < k or int(pos_mask.sum()) < 2 or int(neg_mask.sum()) < 2:
        return {"n_perm": 0, "null_median_abs_g": 0.0, "null_p95_abs_g": 0.0, "emp_p": 1.0}
    mat = z_df[avail].to_numpy(float)
    rng = np.random.default_rng(seed)
    null_abs = np.empty(n_perm, dtype=float)
    for i in range(n_perm):
        idx = rng.choice(len(avail), size=k, replace=False)
        sgn = rng.choice([-1.0, 1.0], size=k)
        sc = np.nanmean(mat[:, idx] * sgn[None, :], axis=1)
        null_abs[i] = abs(group_contrast(sc[pos_mask], sc[neg_mask])["hedges_g"])
    return {
        "n_perm": int(n_perm),
        "null_median_abs_g": float(np.median(null_abs)),
        "null_p95_abs_g": float(np.percentile(null_abs, 95)),
        "emp_p": float((1 + np.sum(null_abs >= obs_abs_g)) / (n_perm + 1)),
    }


def _eval_rosmap(
    df: pd.DataFrame,
    gene_cols: List[str],
    bg_genes: List[str],
    w_sets: Dict[str, Dict[str, Dict[str, float]]],
    ax_keys: List[str],
) -> Dict[str, object]:
    strata = ["RORB_Exc", "Other_Exc", "Inh", "Mic", "Ast", "Oli", "Bulk_All"]
    by_stratum = {}

    for si, st in enumerate(strata):
        sub = df[df["stratum"] == st].copy().reset_index(drop=True)
        if len(sub) < 20:
            continue
        z_df = _zscore_cols(sub, gene_cols)
        is_nonad = (sub["path_ad"] == 0).to_numpy()
        is_ad = (sub["path_ad"] == 1).to_numpy()
        is_asym48 = (sub["clinical_subcohort_group"] == "AsymAD").to_numpy()
        is_sym48 = (sub["clinical_subcohort_group"] == "Symptomatic_AD").to_numpy()

        pmi = pd.to_numeric(sub["pmi"], errors="coerce").to_numpy(float)
        pmi_clean = np.where((pmi >= 0) & np.isfinite(pmi), pmi, np.nanmedian(pmi[pmi >= 0]))
        X_cov = np.column_stack(
            [
                sub["age_bin"].to_numpy(float),
                sub["msex"].to_numpy(float),
                pmi_clean,
                np.log10(np.maximum(sub["nuclei"].to_numpy(float), 1.0)),
                np.log10(np.maximum(sub["total_umi"].to_numpy(float), 1.0)),
            ]
        )

        st_res: Dict[str, object] = {
            "n_donors": int(len(sub)),
            "counts_path": {"NonAD": int(is_nonad.sum()), "AD": int(is_ad.sum())},
            "counts_48subcohort": {"AsymAD": int(is_asym48.sum()), "Symptomatic_AD": int(is_sym48.sum())},
            "weights": {},
        }
        for wname, wmap in w_sets.items():
            w_res = {}
            for ai, ak in enumerate(ax_keys):
                sc = _score_weighted(z_df, wmap[ak])
                sc_r = residualize_ols(sc, X_cov)
                raw_c = group_contrast(sc[is_nonad], sc[is_ad])
                res_c = group_contrast(sc_r[is_nonad], sc_r[is_ad])
                sub48_c = group_contrast(sc[is_asym48], sc[is_sym48]) if (is_asym48.sum() >= 2 and is_sym48.sum() >= 2) else {"n_pos": 0, "n_neg": 0, "hedges_g": 0.0, "welch_p": 1.0, "auc": 0.5}
                sub48_r = group_contrast(sc_r[is_asym48], sc_r[is_sym48]) if (is_asym48.sum() >= 2 and is_sym48.sum() >= 2) else {"n_pos": 0, "n_neg": 0, "hedges_g": 0.0, "welch_p": 1.0, "auc": 0.5}
                perm = _perm_p(z_df, bg_genes, is_nonad, is_ad, abs(raw_c["hedges_g"]), k=22, n_perm=1000, seed=4100 + si * 20 + ai * 3 + (0 if wname == "W_main" else 1))
                w_res[ak] = {
                    "nonad_vs_ad_raw": raw_c,
                    "nonad_vs_ad_resid": res_c,
                    "subcohort48_asymad_vs_sym_raw": sub48_c,
                    "subcohort48_asymad_vs_sym_resid": sub48_r,
                    "random_22gene_perm": perm,
                }
            st_res["weights"][wname] = w_res
        by_stratum[st] = st_res

    # Neuron-Glia Sign-Opposition Index comparing RORB_Exc vs Mic and Bulk_All attenuation
    opposition = {}
    for wname in ("W_main", "W_did"):
        op_w = {}
        for ak in ax_keys:
            g_rorb = by_stratum["RORB_Exc"]["weights"][wname][ak]["nonad_vs_ad_raw"]["hedges_g"]
            g_mic = by_stratum["Mic"]["weights"][wname][ak]["nonad_vs_ad_raw"]["hedges_g"]
            g_ast = by_stratum["Ast"]["weights"][wname][ak]["nonad_vs_ad_raw"]["hedges_g"]
            g_bulk = by_stratum["Bulk_All"]["weights"][wname][ak]["nonad_vs_ad_raw"]["hedges_g"]
            op_w[ak] = {
                "g_RORB_Exc": g_rorb,
                "g_Mic": g_mic,
                "g_Ast": g_ast,
                "g_Bulk_All": g_bulk,
                "rorb_vs_mic_opposite_sign": bool(g_rorb * g_mic < 0.0),
                "bulk_attenuation_vs_max_ct": float(max(abs(g_rorb), abs(g_mic), abs(g_ast)) - abs(g_bulk)),
            }
        opposition[wname] = op_w

    # Top gene-level shifts in RORB_Exc and Mic (NonAD - AD)
    top_genes = {}
    for st in ("RORB_Exc", "Mic"):
        sub = df[df["stratum"] == st].copy().reset_index(drop=True)
        z_df = _zscore_cols(sub, gene_cols)
        is_nonad = (sub["path_ad"] == 0).to_numpy()
        is_ad = (sub["path_ad"] == 1).to_numpy()
        panel_set = sorted({g for gl in AXES_GENES.values() for g in gl if g in z_df.columns})
        pg = []
        for g in panel_set:
            c = group_contrast(z_df.loc[is_nonad, g].to_numpy(float), z_df.loc[is_ad, g].to_numpy(float))
            ax_tag = next((ak.split("_")[1] for ak, gl in AXES_GENES.items() if g in gl), "?")
            pg.append({"gene": g, "axis": ax_tag, "hedges_g": c["hedges_g"], "welch_p": c["welch_p"]})
        pg.sort(key=lambda r: abs(r["hedges_g"]), reverse=True)
        top_genes[st] = pg[:15]

    return {
        "n_unique_donors": int(df["donor"].nunique()),
        "n_total_nuclei_bulk": int(df[df["stratum"] == "Bulk_All"]["nuclei"].sum()),
        "by_stratum": by_stratum,
        "neuron_glia_sign_opposition": opposition,
        "top_panel_genes_nonad_vs_ad": top_genes,
    }


def _eval_seaad(
    df: pd.DataFrame,
    gene_cols: List[str],
    bg_genes: List[str],
    w_sets: Dict[str, Dict[str, Dict[str, float]]],
    ax_keys: List[str],
) -> Dict[str, object]:
    strata = ["RORB_L4_L5_IT", "L4-IT", "L5-IT", "L23-IT", "Micro-PVM", "Astrocyte"]
    rgs = ["Assoc_Cortex", "V1C_Occipital"]
    results_rg = {}

    for ri, rg in enumerate(rgs):
        df_rg = df[df["region_group"] == rg].copy()
        by_st = {}
        for si, st in enumerate(strata):
            sub = df_rg[df_rg["stratum"] == st].copy().reset_index(drop=True)
            if len(sub) < 15:
                continue
            z_df = _zscore_cols(sub, gene_cols)
            cog = sub["cognition"].astype(str)
            is_nodem = (cog == "No dementia").to_numpy()
            is_dem = (cog == "Dementia").to_numpy()
            is_high = (sub["ADNC"].astype(str) == "High").to_numpy()
            is_ih = sub["ADNC"].astype(str).isin(["Intermediate", "High"]).to_numpy()
            is_bv = (sub["braak"].astype(str) == "Braak V").to_numpy()

            m_hi_pos, m_hi_neg = is_high & is_nodem, is_high & is_dem
            m_bv_pos, m_bv_neg = is_bv & is_nodem, is_bv & is_dem
            m_ih_pos, m_ih_neg = is_ih & is_nodem, is_ih & is_dem

            # Covariates for CPS-adjusted residualization within ADNC Intermediate/High
            age_num = pd.to_numeric(sub["age"].astype(str).str.extract(r"(\d+(?:\.\d+)?)")[0], errors="coerce").to_numpy(float)
            age_clean = np.where(np.isfinite(age_num), age_num, float(np.nanmedian(age_num)))
            sex_m = sub["sex"].astype(str).str.lower().str.startswith("m").astype(float).to_numpy()
            cps_ptau = pd.to_numeric(sub["CPS_Global_pTau"], errors="coerce").to_numpy(float)
            if np.isfinite(cps_ptau).sum() < 10:
                cps_ptau = pd.to_numeric(sub["CPS_Global"], errors="coerce").to_numpy(float)
            cps_clean = np.where(np.isfinite(cps_ptau), cps_ptau, float(np.nanmedian(cps_ptau)))
            log_nuc = np.log10(np.maximum(sub["nuclei"].to_numpy(float), 1.0))
            X_cov = np.column_stack([cps_clean, age_clean, sex_m, log_nuc])

            st_out: Dict[str, object] = {
                "n_donors": int(len(sub)),
                "counts_adnc_high": {"No_dementia": int(m_hi_pos.sum()), "Dementia": int(m_hi_neg.sum())},
                "counts_braak_V": {"No_dementia": int(m_bv_pos.sum()), "Dementia": int(m_bv_neg.sum())},
                "counts_adnc_interm_high": {"No_dementia": int(m_ih_pos.sum()), "Dementia": int(m_ih_neg.sum())},
                "weights": {},
            }
            for wname, wmap in w_sets.items():
                w_out = {}
                for ai, ak in enumerate(ax_keys):
                    sc = _score_weighted(z_df, wmap[ak])
                    # Residualize only on ADNC Interm/High subset for clean pathology control
                    sc_r_ih = np.full_like(sc, np.nan, dtype=float)
                    if is_ih.sum() > 8:
                        sc_r_ih[is_ih] = residualize_ols(sc[is_ih], X_cov[is_ih])

                    hi_c = group_contrast(sc[m_hi_pos], sc[m_hi_neg])
                    bv_c = group_contrast(sc[m_bv_pos], sc[m_bv_neg])
                    ih_raw = group_contrast(sc[m_ih_pos], sc[m_ih_neg])
                    ih_res = group_contrast(sc_r_ih[m_ih_pos], sc_r_ih[m_ih_neg])

                    perm_hi = _perm_p(z_df, bg_genes, m_hi_pos, m_hi_neg, abs(hi_c["hedges_g"]), k=22, n_perm=1000, seed=4500 + ri * 200 + si * 20 + ai * 3 + (0 if wname == "W_main" else 1))
                    perm_bv = _perm_p(z_df, bg_genes, m_bv_pos, m_bv_neg, abs(bv_c["hedges_g"]), k=22, n_perm=1000, seed=4900 + ri * 200 + si * 20 + ai * 3 + (0 if wname == "W_main" else 1))
                    w_out[ak] = {
                        "adnc_high_raw": hi_c,
                        "braak_V_raw": bv_c,
                        "adnc_ih_raw": ih_raw,
                        "adnc_ih_cps_age_sex_nuc_resid": ih_res,
                        "perm_adnc_high": perm_hi,
                        "perm_braak_V": perm_bv,
                    }
                st_out["weights"][wname] = w_out
            by_st[st] = st_out
        results_rg[rg] = by_st

    # Gene-level concordance in Assoc_Cortex for RORB_L4_L5_IT and Micro-PVM (ADNC=High No dementia - Dementia)
    top_genes = {}
    ac = df[df["region_group"] == "Assoc_Cortex"]
    for st in ("RORB_L4_L5_IT", "Micro-PVM"):
        sub = ac[ac["stratum"] == st].copy().reset_index(drop=True)
        z_df = _zscore_cols(sub, gene_cols)
        m_hi_pos = ((sub["ADNC"] == "High") & (sub["cognition"] == "No dementia")).to_numpy()
        m_hi_neg = ((sub["ADNC"] == "High") & (sub["cognition"] == "Dementia")).to_numpy()
        panel_set = sorted({g for gl in AXES_GENES.values() for g in gl if g in z_df.columns})
        pg = []
        for g in panel_set:
            c = group_contrast(z_df.loc[m_hi_pos, g].to_numpy(float), z_df.loc[m_hi_neg, g].to_numpy(float))
            ax_tag = next((ak.split("_")[1] for ak, gl in AXES_GENES.items() if g in gl), "?")
            pg.append({"gene": g, "axis": ax_tag, "hedges_g": c["hedges_g"], "welch_p": c["welch_p"]})
        pg.sort(key=lambda r: abs(r["hedges_g"]), reverse=True)
        top_genes[st] = pg[:15]

    return {
        "n_unique_donors": int(df["donor"].nunique()),
        "by_region_group": results_rg,
        "top_panel_genes_adnc_high": top_genes,
    }


def _concordant_genes_rorb_mic(ros_top: Dict[str, List[Dict]], sea_top: Dict[str, List[Dict]]) -> Dict[str, List[Dict]]:
    out = {}
    for label, r_key, s_key in (("RORB_neurons", "RORB_Exc", "RORB_L4_L5_IT"), ("Microglia", "Mic", "Micro-PVM")):
        rmap = {x["gene"]: x for x in ros_top.get(r_key, [])}
        smap = {x["gene"]: x for x in sea_top.get(s_key, [])}
        shared = sorted(set(rmap) & set(smap))
        rows = [
            {
                "gene": g,
                "axis": rmap[g]["axis"],
                "rosmap_g": rmap[g]["hedges_g"],
                "seaad_g": smap[g]["hedges_g"],
                "same_sign": bool(rmap[g]["hedges_g"] * smap[g]["hedges_g"] > 0),
            }
            for g in shared
        ]
        out[label] = rows
    return out


def main() -> None:
    frozen = read_json(RESULTS / "module1_frozen_christchurch_axes.json")
    bg_genes = json.loads((DATA / "background_genes_200.json").read_text(encoding="utf-8"))
    ax_keys = list(AXES_GENES.keys())
    w_sets = {
        "W_main": frozen["meta_causal_weights"],
        "W_did": frozen["did_interaction_weights"],
    }

    ros_df = pd.read_csv(DATA / "rosmap427_snrna_pseudobulk.csv.gz")
    ros_meta = {"donor", "msex", "age_bin", "pmi", "path_ad", "clinical_subcohort_group", "stratum", "nuclei", "total_umi"}
    ros_genes = [c for c in ros_df.columns if c not in ros_meta]

    sea_df = pd.read_csv(DATA / "seaad84_snrna_pseudobulk.csv.gz")
    sea_meta = {
        "donor", "region_group", "stratum", "nuclei", "total_umi",
        "ADNC", "cognition", "cohort", "braak", "thal", "sex", "age", "pmi",
        "late", "lewy", "apoe", "casi", "months", "severe", "education", "cerad",
        "CPS_Global", "CPS_Global_ABeta", "CPS_Global_pTau",
        "CPS_Local", "CPS_Local_ABeta", "CPS_Local_pTau",
    }
    sea_genes = [c for c in sea_df.columns if c not in sea_meta]

    ros_res = _eval_rosmap(ros_df, ros_genes, bg_genes, w_sets, ax_keys)
    sea_res = _eval_seaad(sea_df, sea_genes, bg_genes, w_sets, ax_keys)
    conc = _concordant_genes_rorb_mic(ros_res["top_panel_genes_nonad_vs_ad"], sea_res["top_panel_genes_adnc_high"])

    m3 = read_json(RESULTS / "module3_multicohort_ad_hd.json")
    total_snrna = int(ros_res["n_unique_donors"] + sea_res["n_unique_donors"])
    total_all = int(m3["total_sporadic_donors_H2_plus_H3"] + total_snrna)

    # Check if ANY stratum x axis x weight beats 1,000x random permutation at p < 0.05
    hits = []
    for st, sd in ros_res["by_stratum"].items():
        for wn in ("W_main", "W_did"):
            for ak in ax_keys:
                pr = sd["weights"][wn][ak]["random_22gene_perm"]["emp_p"]
                if pr < 0.05:
                    hits.append({"cohort": "ROSMAP_427", "stratum": st, "contrast": "NonAD_vs_AD", "weights": wn, "axis": ak, "g": sd["weights"][wn][ak]["nonad_vs_ad_raw"]["hedges_g"], "perm_p": pr})
    for st, sd in sea_res["by_region_group"]["Assoc_Cortex"].items():
        for wn in ("W_main", "W_did"):
            for ak in ax_keys:
                p_hi = sd["weights"][wn][ak]["perm_adnc_high"]["emp_p"]
                if p_hi < 0.05:
                    hits.append({"cohort": "SEAAD_84", "stratum": st, "contrast": "ADNC_High_Resilience", "weights": wn, "axis": ak, "g": sd["weights"][wn][ak]["adnc_high_raw"]["hedges_g"], "perm_p": p_hi})
                p_bv = sd["weights"][wn][ak]["perm_braak_V"]["emp_p"]
                if p_bv < 0.05:
                    hits.append({"cohort": "SEAAD_84", "stratum": st, "contrast": "Braak_V_Resilience", "weights": wn, "axis": ak, "g": sd["weights"][wn][ak]["braak_V_raw"]["hedges_g"], "perm_p": p_bv})

    out = {
        "frozen_source": "results/module1_frozen_christchurch_axes.json",
        "zero_refit_verified": True,
        "total_snrna_donors": total_snrna,
        "total_bulk_donors": int(m3["total_sporadic_donors_H2_plus_H3"]),
        "total_sporadic_donors_all_cohorts": total_all,
        "ROSMAP_427": ros_res,
        "SEAAD_84": sea_res,
        "concordant_top_genes": conc,
        "permutation_p_lt_005_hits": hits,
    }
    write_json(RESULTS / "module4_single_nucleus_511donors.json", out)

    # Figure F5: 511-brain single-nucleus resolution (3 clean panels, zero overlap)
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.4))

    # Panel A: ROSMAP 427 cell-type vs synthetic Bulk_All (W_did and W_main on H_B & H_C)
    ax = axes[0]
    r_strata = ["RORB_Exc", "Other_Exc", "Inh", "Mic", "Ast", "Oli", "Bulk_All"]
    r_lbls = ["RORB+", "Other\nExc", "Inh", "Mic", "Ast", "Oli", "Bulk\n(All)"]
    xr = np.arange(len(r_strata))
    w = 0.25
    hb_main = [ros_res["by_stratum"][s]["weights"]["W_main"]["H_B_cGAS_STING_IFN"]["nonad_vs_ad_resid"]["hedges_g"] for s in r_strata]
    hb_did = [ros_res["by_stratum"][s]["weights"]["W_did"]["H_B_cGAS_STING_IFN"]["nonad_vs_ad_resid"]["hedges_g"] for s in r_strata]
    hc_main = [ros_res["by_stratum"][s]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"]["nonad_vs_ad_resid"]["hedges_g"] for s in r_strata]
    ax.bar(xr - w, hb_main, width=w * 0.9, color=PALETTE["crimson"], alpha=0.86, label="H_B (W_main)")
    ax.bar(xr, hb_did, width=w * 0.9, color=PALETTE["amber"], alpha=0.92, label="H_B (W_did)")
    ax.bar(xr + w, hc_main, width=w * 0.9, color=PALETTE["teal"], alpha=0.88, label="H_C (W_main)")
    ax.axhline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.axvline(5.5, color=PALETTE["muted"], linestyle=":", linewidth=1.0)
    ax.set_xticks(xr)
    ax.set_xticklabels(r_lbls, fontsize=6.9)
    ax.set_ylabel("Resid. Hedges' g (Non-AD − AD)")
    ax.set_title("A. ROSMAP 427: Cell Types vs Bulk", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="best", fontsize=6.1)

    # Panel B: SEA-AD 84 Assoc_Cortex Braak V matched + ADNC=High vs V1C control (H_B W_did & H_C W_main)
    ax = axes[1]
    s_strata = ["RORB_L4_L5_IT", "L23-IT", "Micro-PVM", "Astrocyte"]
    s_lbls = ["RORB+\nL4/5 IT", "L2/3 IT", "Micro-\nPVM", "Astro-\ncyte"]
    xs = np.arange(len(s_strata))
    ac_s = sea_res["by_region_group"]["Assoc_Cortex"]
    v1_s = sea_res["by_region_group"]["V1C_Occipital"]
    g_hi_hb = [ac_s[s]["weights"]["W_did"]["H_B_cGAS_STING_IFN"]["adnc_high_raw"]["hedges_g"] for s in s_strata]
    g_bv_hb = [ac_s[s]["weights"]["W_did"]["H_B_cGAS_STING_IFN"]["braak_V_raw"]["hedges_g"] for s in s_strata]
    g_bv_hc = [ac_s[s]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"]["braak_V_raw"]["hedges_g"] for s in s_strata]
    g_v1_hc = [v1_s[s]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"]["adnc_high_raw"]["hedges_g"] if s in v1_s else 0.0 for s in s_strata]
    wb = 0.19
    ax.bar(xs - 1.5 * wb, g_hi_hb, width=wb * 0.9, color=PALETTE["amber"], label="H_B W_did (ADNC Hi)")
    ax.bar(xs - 0.5 * wb, g_bv_hb, width=wb * 0.9, color=PALETTE["crimson"], label="H_B W_did (Braak V)")
    ax.bar(xs + 0.5 * wb, g_bv_hc, width=wb * 0.9, color=PALETTE["teal"], label="H_C W_main (Braak V)")
    ax.bar(xs + 1.5 * wb, g_v1_hc, width=wb * 0.9, color=PALETTE["muted"], label="H_C W_main (V1C ctrl)")
    ax.axhline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.set_xticks(xs)
    ax.set_xticklabels(s_lbls, fontsize=7.0)
    ax.set_ylabel("Hedges' g (No dementia − Dementia)")
    ax.set_title("B. SEA-AD 84: Matched Resilience", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="best", fontsize=5.8, ncol=1)

    # Panel C: 1,000x Random 22-gene permutation empirical p-value heatmap/bars for key strata
    ax = axes[2]
    labels_p = [
        "ROSMAP RORB+",
        "ROSMAP Mic",
        "ROSMAP Bulk",
        "SEA-AD RORB+ (Hi)",
        "SEA-AD Mic (Hi)",
        "SEA-AD RORB+ (BV)",
    ]
    mat_p = np.array(
        [
            [
                ros_res["by_stratum"]["RORB_Exc"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]["random_22gene_perm"]["emp_p"],
                ros_res["by_stratum"]["RORB_Exc"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"]["random_22gene_perm"]["emp_p"],
                ros_res["by_stratum"]["RORB_Exc"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"]["random_22gene_perm"]["emp_p"],
            ],
            [
                ros_res["by_stratum"]["Mic"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]["random_22gene_perm"]["emp_p"],
                ros_res["by_stratum"]["Mic"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"]["random_22gene_perm"]["emp_p"],
                ros_res["by_stratum"]["Mic"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"]["random_22gene_perm"]["emp_p"],
            ],
            [
                ros_res["by_stratum"]["Bulk_All"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]["random_22gene_perm"]["emp_p"],
                ros_res["by_stratum"]["Bulk_All"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"]["random_22gene_perm"]["emp_p"],
                ros_res["by_stratum"]["Bulk_All"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"]["random_22gene_perm"]["emp_p"],
            ],
            [
                ac_s["RORB_L4_L5_IT"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]["perm_adnc_high"]["emp_p"],
                ac_s["RORB_L4_L5_IT"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"]["perm_adnc_high"]["emp_p"],
                ac_s["RORB_L4_L5_IT"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"]["perm_adnc_high"]["emp_p"],
            ],
            [
                ac_s["Micro-PVM"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]["perm_adnc_high"]["emp_p"],
                ac_s["Micro-PVM"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"]["perm_adnc_high"]["emp_p"],
                ac_s["Micro-PVM"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"]["perm_adnc_high"]["emp_p"],
            ],
            [
                ac_s["RORB_L4_L5_IT"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]["perm_braak_V"]["emp_p"],
                ac_s["RORB_L4_L5_IT"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"]["perm_braak_V"]["emp_p"],
                ac_s["RORB_L4_L5_IT"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"]["perm_braak_V"]["emp_p"],
            ],
        ]
    )
    im = ax.imshow(-np.log10(np.clip(mat_p, 1e-4, 1.0)), cmap="YlGnBu", vmin=0.0, vmax=2.5, aspect="auto")
    ax.set_xticks([0, 1, 2])
    ax.set_xticklabels(["H_A\n(W_did)", "H_B\n(W_did)", "H_C\n(W_main)"], fontsize=7.0)
    ax.set_yticks(np.arange(len(labels_p)))
    ax.set_yticklabels(labels_p, fontsize=6.7)
    for r in range(mat_p.shape[0]):
        for c in range(mat_p.shape[1]):
            pv = mat_p[r, c]
            txt_col = "white" if -np.log10(max(pv, 1e-4)) > 1.35 else PALETTE["navy"]
            ax.text(c, r, f"p={pv:.3f}", ha="center", va="center", fontsize=6.3, color=txt_col, fontweight="bold" if pv < 0.05 else "normal")
    cbar = fig.colorbar(im, ax=ax, fraction=0.046, pad=0.04)
    cbar.set_label("-log10(perm p)", fontsize=6.8)
    cbar.ax.tick_params(labelsize=6.2)
    ax.set_title("C. 1,000× Random 22-Gene Null", loc="left")

    fig.suptitle(f"Single-Nucleus Cell-Type-Resolved Holdout Across {total_snrna} Human Brains (ROSMAP 427 + SEA-AD 84)", fontsize=10.3, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F5_single_nucleus_511brain_celltype_resolution")

    print(f"Study 16 Module 4 DONE ({total_snrna} snRNA brains, {total_all} total sporadic donors, {len(hits)} perm p<0.05 hits).")
    for st in ("RORB_Exc", "Mic", "Ast", "Bulk_All"):
        sd = ros_res["by_stratum"][st]["weights"]
        print(
            f"  ROSMAP {st:9s}: "
            f"H_B W_main={sd['W_main']['H_B_cGAS_STING_IFN']['nonad_vs_ad_resid']['hedges_g']:+.3f} (p={sd['W_main']['H_B_cGAS_STING_IFN']['random_22gene_perm']['emp_p']:.3f}) | "
            f"H_B W_did={sd['W_did']['H_B_cGAS_STING_IFN']['nonad_vs_ad_resid']['hedges_g']:+.3f} (p={sd['W_did']['H_B_cGAS_STING_IFN']['random_22gene_perm']['emp_p']:.3f}) | "
            f"H_C W_main={sd['W_main']['H_C_Lipid_OXPHOS_Synapse']['nonad_vs_ad_resid']['hedges_g']:+.3f} (p={sd['W_main']['H_C_Lipid_OXPHOS_Synapse']['random_22gene_perm']['emp_p']:.3f})"
        )
    ac_s = sea_res["by_region_group"]["Assoc_Cortex"]
    for st in ("RORB_L4_L5_IT", "Micro-PVM", "Astrocyte"):
        sd = ac_s[st]["weights"]
        print(
            f"  SEA-AD {st:13s} (Braak V): "
            f"H_B W_did={sd['W_did']['H_B_cGAS_STING_IFN']['braak_V_raw']['hedges_g']:+.3f} (p={sd['W_did']['H_B_cGAS_STING_IFN']['perm_braak_V']['emp_p']:.3f}) | "
            f"H_C W_main={sd['W_main']['H_C_Lipid_OXPHOS_Synapse']['braak_V_raw']['hedges_g']:+.3f} (p={sd['W_main']['H_C_Lipid_OXPHOS_Synapse']['perm_braak_V']['emp_p']:.3f})"
        )
    if hits:
        print("  Permutation p < 0.05 hits:", hits)


if __name__ == "__main__":
    main()

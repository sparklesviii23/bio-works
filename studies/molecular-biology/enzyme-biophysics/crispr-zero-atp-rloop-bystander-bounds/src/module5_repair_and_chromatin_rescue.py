#!/usr/bin/env python3
"""
Module 5: Cellular DNA Repair (BER/UNG & MMR Nickase) Partitioning and
Chromatin Nucleosome Breathing vs. Active ATP-Driven Remodeler Rescue.

[OBSERVED DATA] Reanalyzes three primary public experimental archives:
  1. Arbab et al., Cell 2020 (BE-Hive, Figshare 10673816 & 10678097):
     - Causal +/- UGI perturbation on identical human 12kChar targets in HEK293T:
       HEK293T_12kChar_eA3A.pkl (+UGI) vs. HEK293T_12kChar_eA3A_noUGI.pkl (-UGI, active cellular UNG)
     - C->T transition purity vs. C->G/A UNG-abasic transversion byproducts across BE4, evoAPOBEC1-BE4,
       and eA3A-BE4 in HEK293T vs. U2OS cells (plus ABE A->G inosine control).
  2. Isaac, Jiang, Doudna & Narlikar, eLife 2016 (10.7554/eLife.13450):
     - Time-resolved SpCas9 cleavage kinetics (0..120 min) across rotational/translational
       nucleosome positions RNA#1..RNA#6 (naked DNA vs. 601 nucleosomes), breathing 5S vs. 601
       nucleosomes, and active ATP-dependent ISWI chromatin remodeler SNF2h (-Snf2h vs. +Snf2h + ATP,
       3 biological replicates).
  3. Horlbeck, Witkowsky, Guglielmi, Tjian & Weissman, eLife 2016 (10.7554/eLife.12677):
     - 18,380 endogenous human chromosomal sgRNA targets matching in vivo CRISPR activity scores,
       MNase-seq target-site nucleosome occupancy, and intrinsic Doench sequence scores.

Directly tests Theorems 9A, 9B, 10A, and 10B.
Outputs: results/module5_repair_and_chromatin_rescue.json
"""

import hashlib
import json
import math
import os
import pickle
import sys
import types
import warnings
import numpy as np
import pandas as pd
import requests
from scipy import stats

warnings.filterwarnings("ignore", category=UserWarning, module="openpyxl")

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
BE_CACHE = os.path.join(STUDY_DIR, ".cache_data", "base_editor")
CHR_CACHE = os.path.join(STUDY_DIR, ".cache_data", "chromatin")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module5_repair_and_chromatin_rescue.json")

if "pandas.core.indexes.numeric" not in sys.modules:
    _mod = types.ModuleType("pandas.core.indexes.numeric")
    _mod.Int64Index = pd.Index
    _mod.UInt64Index = pd.Index
    _mod.Float64Index = pd.Index
    sys.modules["pandas.core.indexes.numeric"] = _mod

ISAAC_URLS = {
    "fig1_scan_601": "https://cdn.elifesciences.org/articles/13450/elife-13450-fig1-data12-v2.xlsx",
    "fig2_5S_breathing": "https://cdn.elifesciences.org/articles/13450/elife-13450-fig2-data7-v2.xlsx",
    "fig2_601_entry": "https://cdn.elifesciences.org/articles/13450/elife-13450-fig2-data8-v2.xlsx",
    "fig3_snf2h_atp": "https://cdn.elifesciences.org/articles/13450/elife-13450-fig3-data4-v2.xlsx",
}
HORLBECK_URL = "https://cdn.elifesciences.org/articles/12677/elife-12677-supp1-v4.xlsx"

STD_TIMES_MIN = np.array([0.0, 0.25, 0.5, 1.0, 3.0, 10.0, 30.0, 60.0, 120.0], dtype=float)


def fetch_cached(url: str, cache_dir: str, filename: str) -> tuple[str, str]:
    os.makedirs(cache_dir, exist_ok=True)
    path = os.path.join(cache_dir, filename)
    if not os.path.exists(path) or os.path.getsize(path) < 500:
        resp = requests.get(url, timeout=120)
        resp.raise_for_status()
        with open(path, "wb") as fh:
            fh.write(resp.content)
    sha = hashlib.sha256(open(path, "rb").read()).hexdigest()
    return path, sha


# =============================================================================
# Part A: Cellular BER/UNG & MMR Nickase Repair Partitioning (Theorem 9)
# =============================================================================

def analyze_cellular_repair_partition() -> dict:
    manifest = json.load(open(os.path.join(BE_CACHE, "figshare_manifest.json"), encoding="utf-8"))
    pkl_urls = manifest["pkl"]

    # 1. Causal +/- UGI comparison on identical HEK293T 12kChar targets (eA3A +UGI vs eA3A -UGI)
    nougi_path, nougi_sha = fetch_cached(
        pkl_urls["HEK293T_12kChar_eA3A_noUGI.pkl"],
        BE_CACHE,
        "HEK293T_12kChar_eA3A_noUGI.pkl",
    )
    plus_ugi_path = os.path.join(BE_CACHE, "HEK293T_12kChar_eA3A.pkl")
    plus_ugi_sha = hashlib.sha256(open(plus_ugi_path, "rb").read()).hexdigest()

    d_plus = pickle.load(open(plus_ugi_path, "rb"))
    d_nougi = pickle.load(open(nougi_path, "rb"))

    shared_targets = sorted(set(d_plus.keys()) & set(d_nougi.keys()))
    paired_rows = []
    for nm in shared_targets:
        for mode, adf in [("plus_UGI", d_plus[nm]), ("no_UGI", d_nougi[nm])]:
            pos_cols = []
            for col in adf.columns:
                if col in ("Count", "Frequency", "Y"):
                    continue
                try:
                    pos_cols.append((col, col[0], int(col[1:])))
                except ValueError:
                    continue
            win_cs = [(col, idx) for col, wb, idx in pos_cols if wb == "C" and 4 <= idx <= 8]
            if not win_cs:
                break
            focal_col, focal_pos = min(win_cs, key=lambda x: (abs(x[1] - 6), x[1]))
            b_win = len(win_cs) - 1
            w = adf["Y"].values.astype(float)
            ws = float(np.sum(w))
            if ws <= 0:
                break
            w = w / ws

            f_vals = adf[focal_col].values
            other_wt = np.ones(len(adf), dtype=bool)
            any_c_to_ga = np.zeros(len(adf), dtype=bool)
            any_c_to_t = np.zeros(len(adf), dtype=bool)
            for col, wb, idx in pos_cols:
                vals = adf[col].values
                if col != focal_col:
                    other_wt &= (vals == wb)
                if wb == "C" and 1 <= idx <= 20:
                    any_c_to_t |= (vals == "T")
                    any_c_to_ga |= np.isin(vals, ["G", "A"])

            pure_ct = float(np.sum(w[(f_vals == "T") & other_wt]))
            pure_cga = float(np.sum(w[np.isin(f_vals, ["G", "A"]) & other_wt]))
            share_transversion = float(np.sum(w[any_c_to_ga]))
            share_clean_ct_only = float(np.sum(w[any_c_to_t & (~any_c_to_ga)]))

            if mode == "plus_UGI":
                rec = {
                    "target": nm,
                    "B_window": b_win,
                    "plus_pure_CtoT_cond": pure_ct,
                    "plus_pure_CtoGA_cond": pure_cga,
                    "plus_transversion_allele_share": share_transversion,
                    "plus_transition_only_share": share_clean_ct_only,
                }
            else:
                rec.update({
                    "nougi_pure_CtoT_cond": pure_ct,
                    "nougi_pure_CtoGA_cond": pure_cga,
                    "nougi_transversion_allele_share": share_transversion,
                    "nougi_transition_only_share": share_clean_ct_only,
                })
                paired_rows.append(rec)

    df_ugi = pd.DataFrame(paired_rows)
    df_ugi_b1 = df_ugi[df_ugi["B_window"] >= 1]

    # Test Theorem 9A: Removing UGI lowers transition retention p_rep (slashing transition-only allele share
    # and surging UNG-driven C->G/A transversion share), while on B >= 1 targets selective UNG excision shifts
    # conditional C->T purity among transition-resolved alleles!
    w_tv = stats.wilcoxon(
        df_ugi["nougi_transversion_allele_share"].values - df_ugi["plus_transversion_allele_share"].values,
        alternative="greater",
    )
    w_ct_drop = stats.wilcoxon(
        df_ugi["plus_pure_CtoT_cond"].values - df_ugi["nougi_pure_CtoT_cond"].values,
        alternative="greater",
    )

    # Conditional single-edit C->T purity AMONG C->T-only resolved reads (testing selective bystander excision shift)
    valid_cond = df_ugi_b1[
        (df_ugi_b1["plus_transition_only_share"] > 0.05) & (df_ugi_b1["nougi_transition_only_share"] > 0.05)
    ]
    plus_norm_purity = (valid_cond["plus_pure_CtoT_cond"] / valid_cond["plus_transition_only_share"]).values
    nougi_norm_purity = (valid_cond["nougi_pure_CtoT_cond"] / valid_cond["nougi_transition_only_share"]).values
    w_sel_shift = stats.wilcoxon(nougi_norm_purity - plus_norm_purity, alternative="greater")

    # 2. Cross-Editor & Cross-Cell-Type UNG Transversion Partitioning Across All 8 Cached 12kChar Screens
    screen_repair_rows = []
    for cell in ["HEK293T", "U2OS"]:
        for editor, suffix, sub_b, prod_b in [
            ("BE4", "BE4", "C", "T"),
            ("evoAPOBEC1-BE4", "evoAPOBEC", "C", "T"),
            ("eA3A-BE4", "eA3A", "C", "T"),
            ("ABE", "ABE", "A", "G"),
        ]:
            sid = f"{cell}_12kChar_{suffix}"
            df_csv = pd.read_csv(os.path.join(BE_CACHE, f"{sid}.csv"))
            d_pkl = pickle.load(open(os.path.join(BE_CACHE, f"{sid}.pkl"), "rb"))

            aberrant_csv = (
                float(df_csv["Fraction CBE aberrant edit"].dropna().mean())
                if "Fraction CBE aberrant edit" in df_csv.columns
                else 0.0
            )

            tv_shares = []
            tr_shares = []
            for _, adf in d_pkl.items():
                w = adf["Y"].values.astype(float)
                ws = float(np.sum(w))
                if ws <= 0:
                    continue
                w = w / ws
                any_tr = np.zeros(len(adf), dtype=bool)
                any_tv = np.zeros(len(adf), dtype=bool)
                for col in adf.columns:
                    if col in ("Count", "Frequency", "Y"):
                        continue
                    wb = col[0]
                    try:
                        p_idx = int(col[1:])
                    except ValueError:
                        continue
                    if wb == sub_b and 1 <= p_idx <= 20:
                        vals = adf[col].values
                        any_tr |= (vals == prod_b)
                        tv_bases = ["G", "A"] if sub_b == "C" else ["C", "T"]
                        any_tv |= np.isin(vals, tv_bases)
                tv_shares.append(float(np.sum(w[any_tv])))
                tr_shares.append(float(np.sum(w[any_tr & (~any_tv)])))

            mean_tv = float(np.mean(tv_shares))
            mean_tr = float(np.mean(tr_shares))
            p_rep_eff = mean_tr / max(mean_tr + mean_tv, 1e-9)
            screen_repair_rows.append({
                "screen_id": sid,
                "cell_type": cell,
                "editor": editor,
                "n_loci": len(tv_shares),
                "mean_transition_only_allele_share_p_rep": round(p_rep_eff, 5),
                "mean_transversion_byproduct_allele_share": round(mean_tv, 5),
                "csv_mean_cbe_aberrant_fraction": round(aberrant_csv, 5),
            })

    return {
        "causal_ugi_perturbation_HEK293T_eA3A": {
            "plus_ugi_sha256": plus_ugi_sha,
            "no_ugi_sha256": nougi_sha,
            "n_matched_targets": int(len(df_ugi)),
            "n_matched_B_ge_1_targets": int(len(df_ugi_b1)),
            "plus_UGI_mean_transversion_share": round(float(df_ugi["plus_transversion_allele_share"].mean()), 5),
            "no_UGI_mean_transversion_share": round(float(df_ugi["nougi_transversion_allele_share"].mean()), 5),
            "transversion_fold_surge_without_UGI": round(
                float(df_ugi["nougi_transversion_allele_share"].mean() / max(df_ugi["plus_transversion_allele_share"].mean(), 1e-9)),
                3,
            ),
            "transversion_surge_wilcoxon_p": float(w_tv.pvalue),
            "plus_UGI_mean_transition_retention_p_rep": round(float(df_ugi["plus_transition_only_share"].mean()), 5),
            "no_UGI_mean_transition_retention_p_rep": round(float(df_ugi["nougi_transition_only_share"].mean()), 5),
            "plus_UGI_mean_cond_pure_CtoT": round(float(df_ugi["plus_pure_CtoT_cond"].mean()), 5),
            "no_UGI_mean_cond_pure_CtoT": round(float(df_ugi["nougi_pure_CtoT_cond"].mean()), 5),
            "pure_CtoT_drop_without_UGI_wilcoxon_p": float(w_ct_drop.pvalue),
            "b1_transition_resolved_subset_n": int(len(valid_cond)),
            "plus_UGI_normalized_single_edit_share_among_transitions": round(float(np.mean(plus_norm_purity)), 5),
            "no_UGI_normalized_single_edit_share_among_transitions": round(float(np.mean(nougi_norm_purity)), 5),
            "selective_excision_purity_enrichment_wilcoxon_p": float(w_sel_shift.pvalue),
        },
        "cross_editor_cell_repair_partition": screen_repair_rows,
    }


# =============================================================================
# Part B: Nucleosome Breathing Gate vs. Active ATP Chromatin Remodeler Rescue (Theorem 10)
# =============================================================================

def extract_isaac_fig1_series(df: pd.DataFrame) -> list[np.ndarray]:
    """Extract 9-timepoint Uncleaved/Total decay trajectories from Isaac 2016 fig1/fig2 sheets."""
    series = []
    cur = []
    for _, row in df.iterrows():
        contents = str(row.iloc[6]).strip() if len(row) > 6 else ""
        val = row.iloc[7] if len(row) > 7 else np.nan
        if contents == "Uncleaved" and pd.notna(val):
            try:
                fv = float(val)
                if math.isfinite(fv):
                    cur.append(min(max(fv, 1e-4), 1.0))
            except ValueError:
                pass
            if len(cur) == 9:
                series.append(np.array(cur, dtype=float))
                cur = []
        else:
            if len(cur) == 9:
                series.append(np.array(cur, dtype=float))
            cur = []
    return series


def fit_first_order_rate(uncleaved_9pt: np.ndarray) -> tuple[float, float]:
    """Fit k_obs (min^-1) from ln(Uncleaved(t) / Uncleaved(0)) = -k_obs * t via origin-anchored least squares."""
    u0 = max(float(uncleaved_9pt[0]), 0.2)
    norm_u = np.clip(uncleaved_9pt / u0, 1e-3, 1.05)
    y = -np.log(norm_u)
    k_obs = float(np.sum(STD_TIMES_MIN * y) / np.sum(STD_TIMES_MIN ** 2))
    k_obs = max(k_obs, 1e-5)
    cleaved_120 = float(max(0.0, 1.0 - uncleaved_9pt[-1]))
    return k_obs, cleaved_120


def extract_snf2h_sheet_rate(df: pd.DataFrame) -> tuple[float, float, list[float]]:
    times, uncl = [], []
    for _, row in df.iterrows():
        frac = str(row.iloc[1]).strip() if len(row) > 1 else ""
        if frac == "Uncleaved":
            try:
                t_v = float(row.iloc[0])
                u_v = float(row.iloc[6])
                if math.isfinite(t_v) and math.isfinite(u_v):
                    times.append(t_v)
                    uncl.append(min(max(u_v, 1e-4), 1.0))
            except (ValueError, TypeError):
                pass
    t_arr = np.array(times, dtype=float)
    u_arr = np.array(uncl, dtype=float)
    u0 = max(float(u_arr[0]), 0.2)
    y = -np.log(np.clip(u_arr / u0, 1e-3, 1.05))
    k_obs = max(float(np.sum(t_arr * y) / np.sum(t_arr ** 2)), 1e-5)
    interp_cleaved = np.interp(STD_TIMES_MIN, t_arr, np.clip(1.0 - u_arr, 0.0, 1.0))
    cleaved_120 = float(interp_cleaved[-1])
    return k_obs, cleaved_120, [round(float(c), 4) for c in interp_cleaved]


def analyze_chromatin_and_atp_remodeling() -> dict:
    paths = {}
    shas = {}
    for key, url in ISAAC_URLS.items():
        fn = url.split("/")[-1]
        paths[key], shas[key] = fetch_cached(url, CHR_CACHE, fn)

    # 1. Positional scan across 601 nucleosome (RNA#1..RNA#6: Naked DNA vs 601 Nucleosome)
    pos_scan = []
    xl1 = pd.ExcelFile(paths["fig1_scan_601"], engine="openpyxl")
    for rna_idx in range(1, 7):
        dna_s = f"RNA#{rna_idx},DNA"
        nuc_s = f"RNA#{rna_idx},Nucleosomes"
        if dna_s not in xl1.sheet_names or nuc_s not in xl1.sheet_names:
            continue
        dna_reps = extract_isaac_fig1_series(pd.read_excel(paths["fig1_scan_601"], sheet_name=dna_s, engine="openpyxl"))
        nuc_reps = extract_isaac_fig1_series(pd.read_excel(paths["fig1_scan_601"], sheet_name=nuc_s, engine="openpyxl"))
        k_dna_list = [fit_first_order_rate(r)[0] for r in dna_reps]
        c_dna_list = [fit_first_order_rate(r)[1] for r in dna_reps]
        k_nuc_list = [fit_first_order_rate(r)[0] for r in nuc_reps]
        c_nuc_list = [fit_first_order_rate(r)[1] for r in nuc_reps]

        k_dna = float(np.mean(k_dna_list))
        k_nuc = float(np.mean(k_nuc_list))
        k_unwrap_emp = min(k_nuc / max(k_dna, 1e-6), 1.0)
        # Predicted Theorem 10B passive specificity amplification for a mismatch with lam=40, R_on_naked=0.15
        r_naked = 0.15
        lam_ref = 40.0
        s_naked = (1.0 + lam_ref * r_naked) / (1.0 + r_naked)
        r_nuc = r_naked / max(k_unwrap_emp, 1e-5)
        s_nuc_passive = (1.0 + lam_ref * r_nuc) / (1.0 + r_nuc)

        pos_scan.append({
            "guide": f"RNA#{rna_idx}",
            "n_replicates_dna": len(k_dna_list),
            "n_replicates_nucleosome": len(k_nuc_list),
            "k_dna_per_min": round(k_dna, 5),
            "k_nucleosome_601_per_min": round(k_nuc, 5),
            "cleaved_120min_dna": round(float(np.mean(c_dna_list)), 4),
            "cleaved_120min_nucleosome_601": round(float(np.mean(c_nuc_list)), 4),
            "empirical_K_unwrap_ratio": round(float(k_unwrap_emp), 5),
            "nucleosome_slowdown_fold": round(float(k_dna / max(k_nuc, 1e-6)), 2),
            "thm10B_predicted_passive_S_at_lam40": round(float(s_nuc_passive), 3),
            "thm10B_naked_S_at_lam40": round(float(s_naked), 3),
        })

    # 2. Natural breathing 5S vs tightly wrapped 601 nucleosome comparison
    breathing_comp = []
    for key, sheet_dna, sheet_nuc, label in [
        ("fig2_5S_breathing", "RNA Entry 5S DNA", "RNA Entry 5S Nucleosomes", "5S_Entry_HighBreathing"),
        ("fig2_5S_breathing", "RNA Core 5S DNA", "RNA Core 5S Nucleosomes", "5S_Core_ModerateBreathing"),
        ("fig2_601_entry", "RNA Entry 601 DNA", "RNA Entry 601 Nucleosomes", "601_Entry_LowBreathing"),
    ]:
        dr = extract_isaac_fig1_series(pd.read_excel(paths[key], sheet_name=sheet_dna, engine="openpyxl"))
        nr = extract_isaac_fig1_series(pd.read_excel(paths[key], sheet_name=sheet_nuc, engine="openpyxl"))
        kd = float(np.mean([fit_first_order_rate(r)[0] for r in dr]))
        kn = float(np.mean([fit_first_order_rate(r)[0] for r in nr]))
        cn = float(np.mean([fit_first_order_rate(r)[1] for r in nr]))
        breathing_comp.append({
            "substrate": label,
            "k_dna_per_min": round(kd, 5),
            "k_nucleosome_per_min": round(kn, 5),
            "empirical_K_unwrap": round(float(min(kn / max(kd, 1e-6), 1.0)), 5),
            "cleaved_120min_nucleosome": round(cn, 4),
        })

    # 3. Active ATP-Driven ISWI Chromatin Remodeler SNF2h Rescue (3 Replicates, Theorem 10A)
    xl3 = pd.ExcelFile(paths["fig3_snf2h_atp"], engine="openpyxl")
    snf_groups = {"dna_minus": [], "dna_plus": [], "nuc_minus": [], "nuc_plus": []}
    snf_curves = {"nuc_minus": [], "nuc_plus": [], "dna_minus": [], "dna_plus": []}
    for sname in xl3.sheet_names:
        df_s = pd.read_excel(paths["fig3_snf2h_atp"], sheet_name=sname, engine="openpyxl")
        k_v, c120, curve = extract_snf2h_sheet_rate(df_s)
        sl = sname.lower().replace(" ", "")
        if "nucleosomes" in sl and "-snf2h" in sl:
            snf_groups["nuc_minus"].append((k_v, c120))
            snf_curves["nuc_minus"].append(curve)
        elif "nucleosomes" in sl and "+snf2h" in sl:
            snf_groups["nuc_plus"].append((k_v, c120))
            snf_curves["nuc_plus"].append(curve)
        elif "dna" in sl and "-snf2h" in sl:
            snf_groups["dna_minus"].append((k_v, c120))
            snf_curves["dna_minus"].append(curve)
        elif "dna" in sl and "+snf2h" in sl:
            snf_groups["dna_plus"].append((k_v, c120))
            snf_curves["dna_plus"].append(curve)

    k_nuc_minus = [x[0] for x in snf_groups["nuc_minus"]]
    k_nuc_plus = [x[0] for x in snf_groups["nuc_plus"]]
    c_nuc_minus = [x[1] for x in snf_groups["nuc_minus"]]
    c_nuc_plus = [x[1] for x in snf_groups["nuc_plus"]]
    t_snf, p_snf = stats.ttest_rel(c_nuc_plus, c_nuc_minus, alternative="greater")

    mean_curve_minus = np.mean(np.array(snf_curves["nuc_minus"], dtype=float), axis=0).tolist()
    mean_curve_plus = np.mean(np.array(snf_curves["nuc_plus"], dtype=float), axis=0).tolist()
    mean_curve_dna = np.mean(np.array(snf_curves["dna_minus"], dtype=float), axis=0).tolist()

    # 4. In Vivo Human Chromatin Validation: 18,380 sgRNAs (Horlbeck et al., eLife 2016)
    horl_path, horl_sha = fetch_cached(HORLBECK_URL, CHR_CACHE, "elife-12677-supp1-v4.xlsx")
    df_h = pd.read_excel(horl_path, sheet_name=0, engine="openpyxl")
    df_hc = df_h.dropna(
        subset=["Activity score", "Target site MNase signal", "Doench et al. Nat. Biotech. 2014 sgRNA sequence score"]
    ).copy()

    act = df_hc["Activity score"].values.astype(float)
    mnase = df_hc["Target site MNase signal"].values.astype(float)
    doench = df_hc["Doench et al. Nat. Biotech. 2014 sgRNA sequence score"].values.astype(float)

    rho_raw, p_raw = stats.spearmanr(mnase, act)
    # Partial Spearman correlation controlling for intrinsic Doench sequence score via rank residuals
    r_act = stats.rankdata(act)
    r_mn = stats.rankdata(mnase)
    r_dn = stats.rankdata(doench)
    sl_a, int_a = np.polyfit(r_dn, r_act, 1)
    sl_m, int_m = np.polyfit(r_dn, r_mn, 1)
    rho_partial, p_partial = stats.pearsonr(r_mn - (sl_m * r_dn + int_m), r_act - (sl_a * r_dn + int_a))

    # Stratify into 5 equal-count quintiles of MNase nucleosome occupancy via ordinal ranks
    ord_ranks = stats.rankdata(mnase, method="ordinal")
    n_tot = len(mnase)
    q_idx = np.minimum((ord_ranks - 1) * 5 // n_tot, 4).astype(int)
    mnase_bins = []
    for bi in range(5):
        mask = (q_idx == bi)
        sub_a = act[mask]
        sub_m = mnase[mask]
        mnase_bins.append({
            "quintile": bi + 1,
            "n_sgrnas": int(np.sum(mask)),
            "mean_mnase_signal": round(float(np.mean(sub_m)), 4),
            "mean_in_vivo_activity": round(float(np.mean(sub_a)), 4),
            "median_in_vivo_activity": round(float(np.median(sub_a)), 4),
        })

    mw_open_vs_occ = stats.mannwhitneyu(
        act[q_idx == 0],
        act[q_idx == 4],
        alternative="greater",
    )

    return {
        "isaac2016_sha256": shas,
        "horlbeck2016_sha256": horl_sha,
        "nucleosome_601_positional_scan": pos_scan,
        "breathing_5S_vs_601_comparison": breathing_comp,
        "snf2h_atp_remodeler_rescue": {
            "n_biological_replicates": len(c_nuc_plus),
            "timepoints_min": STD_TIMES_MIN.tolist(),
            "nucleosome_minus_Snf2h_mean_k_per_min": round(float(np.mean(k_nuc_minus)), 5),
            "nucleosome_plus_Snf2h_ATP_mean_k_per_min": round(float(np.mean(k_nuc_plus)), 5),
            "atp_remodeler_rate_acceleration_fold": round(
                float(np.mean(k_nuc_plus) / max(np.mean(k_nuc_minus), 1e-6)),
                2,
            ),
            "nucleosome_minus_Snf2h_120min_cleaved": round(float(np.mean(c_nuc_minus)), 4),
            "nucleosome_plus_Snf2h_ATP_120min_cleaved": round(float(np.mean(c_nuc_plus)), 4),
            "paired_ttest_rescue_pvalue": float(p_snf),
            "mean_cleaved_trajectory_nuc_minus_Snf2h": [round(x, 4) for x in mean_curve_minus],
            "mean_cleaved_trajectory_nuc_plus_Snf2h_ATP": [round(x, 4) for x in mean_curve_plus],
            "mean_cleaved_trajectory_naked_DNA": [round(x, 4) for x in mean_curve_dna],
        },
        "horlbeck2016_in_vivo_human_chromatin": {
            "total_human_sgrnas_evaluated": int(len(df_hc)),
            "spearman_mnase_vs_activity": round(float(rho_raw), 4),
            "spearman_pvalue": float(p_raw),
            "partial_spearman_controlling_doench_sequence": round(float(rho_partial), 4),
            "partial_spearman_pvalue": float(p_partial),
            "open_q1_vs_occupied_q5_mannwhitney_p": float(mw_open_vs_occ.pvalue),
            "open_q1_mean_activity": mnase_bins[0]["mean_in_vivo_activity"],
            "occupied_q5_mean_activity": mnase_bins[4]["mean_in_vivo_activity"],
            "activity_suppression_ratio_q5_over_q1": round(
                mnase_bins[4]["mean_in_vivo_activity"] / max(mnase_bins[0]["mean_in_vivo_activity"], 1e-9),
                4,
            ),
            "mnase_quintiles": mnase_bins,
        },
    }


def main() -> None:
    repair_res = analyze_cellular_repair_partition()
    chrom_res = analyze_chromatin_and_atp_remodeling()

    result = {
        "module": "module5_repair_and_chromatin_rescue",
        "data_tag": "[OBSERVED DATA]",
        "citations": [
            "Arbab M et al., Cell 182, 463-480 (2020) [BE-Hive +/- UGI & C->G/A UNG repair partitioning]",
            "Isaac RS, Jiang F, Doudna JA, Narlikar GJ, eLife 5:e13450 (2016) [Nucleosome breathing & SNF2h ATP remodeling]",
            "Horlbeck MA, Witkowsky LB, Guglielmi B, Tjian R, Weissman JS, eLife 5:e12677 (2016) [18,380 in vivo human MNase-seq CRISPR loci]",
        ],
        "cellular_repair_partitioning": repair_res,
        "chromatin_breathing_and_atp_remodeling": chrom_res,
    }
    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(result, fh, indent=2)

    ugi = repair_res["causal_ugi_perturbation_HEK293T_eA3A"]
    snf = chrom_res["snf2h_atp_remodeler_rescue"]
    hor = chrom_res["horlbeck2016_in_vivo_human_chromatin"]
    print(
        f"[Module 5] +/-UGI matched={ugi['n_matched_targets']} (transversions {ugi['transversion_fold_surge_without_UGI']}x) | "
        f"SNF2h+ATP rescue={snf['atp_remodeler_rate_acceleration_fold']}x | "
        f"Horlbeck in vivo sgRNAs={hor['total_human_sgrnas_evaluated']} (rho={hor['spearman_mnase_vs_activity']})"
    )


if __name__ == "__main__":
    main()

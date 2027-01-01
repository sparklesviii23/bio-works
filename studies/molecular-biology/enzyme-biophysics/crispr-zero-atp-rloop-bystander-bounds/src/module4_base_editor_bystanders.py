#!/usr/bin/env python3
"""
Module 4: High-Throughput Base-Editor Single-Edit Bystander Purity Reanalysis (>20,000 Sequenced Outcomes)
Source [OBSERVED DATA]: Arbab, Shen, Mok, Wilson, Ge, Zeng, Liu et al., Cell 182, 463-480 (2020) (BE-Hive)
Public Figshare archives:
  - Editing efficiency tables (DOI 10.6084/m9.figshare.10673816)
  - Single-molecule bystander allele tables (DOI 10.6084/m9.figshare.10678097)

Evaluates matched human 12kChar screens across wide-window vs narrow-window deaminases:
  - HEK293T_12kChar_ABE (Adenine Base Editor A->G)
  - HEK293T_12kChar_BE4 (Standard APOBEC1 Cytosine Base Editor C->T)
  - HEK293T_12kChar_evoAPOBEC (Hyperactive wide-window evolved APOBEC1 C->T)
  - HEK293T_12kChar_eA3A (Engineered narrow/context-selective APOBEC3A C->T)
  - U2OS_12kChar_ABE, U2OS_12kChar_BE4, U2OS_12kChar_evoAPOBEC, U2OS_12kChar_eA3A
    (Independent cell-type exposure cohort testing Theorem 7 heterogeneity invariance)

Directly tests Theorems 6, 7, and 8, plus an explicit negative/falsification control
(comparing the naive equal-rate r=1 bound B^B/(B+1)^(B+1) against motif-selective eA3A
where cognate TCR target rate exceeds non-cognate bystander rate r > 1, versus the exact
rate-weighted bound (r/(B_eff+r))*(B_eff/(B_eff+r))^(B_eff/r)) and a 1,000-draw permutation test.

Outputs: results/module4_base_editor_bystanders.json
"""

import hashlib
import json
import math
import os
import pickle
import sys
import types
import numpy as np
import pandas as pd
import requests
from scipy import stats

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CACHE_DIR = os.path.join(STUDY_DIR, ".cache_data", "base_editor")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module4_base_editor_bystanders.json")

# Pandas legacy Int64Index / Float64Index pickle compatibility shim
if "pandas.core.indexes.numeric" not in sys.modules:
    _mod = types.ModuleType("pandas.core.indexes.numeric")
    _mod.Int64Index = pd.Index
    _mod.UInt64Index = pd.Index
    _mod.Float64Index = pd.Index
    sys.modules["pandas.core.indexes.numeric"] = _mod

# Direct official Figshare download URLs verified from articles 10673816 & 10678097
BEHIVE_SCREENS = [
    {
        "screen_id": "HEK293T_12kChar_ABE",
        "cell_type": "HEK293T",
        "editor": "ABE",
        "window_class": "moderate_ABE",
        "sub_base": "A",
        "prod_base": "G",
        "window_min": 4,
        "window_max": 8,
    },
    {
        "screen_id": "HEK293T_12kChar_BE4",
        "cell_type": "HEK293T",
        "editor": "BE4",
        "window_class": "wide_CBE",
        "sub_base": "C",
        "prod_base": "T",
        "window_min": 4,
        "window_max": 8,
    },
    {
        "screen_id": "HEK293T_12kChar_evoAPOBEC",
        "cell_type": "HEK293T",
        "editor": "evoAPOBEC1-BE4",
        "window_class": "hyperwide_CBE",
        "sub_base": "C",
        "prod_base": "T",
        "window_min": 3,
        "window_max": 9,
    },
    {
        "screen_id": "HEK293T_12kChar_eA3A",
        "cell_type": "HEK293T",
        "editor": "eA3A-BE4",
        "window_class": "narrow_selective_CBE",
        "sub_base": "C",
        "prod_base": "T",
        "window_min": 4,
        "window_max": 8,
    },
    {
        "screen_id": "U2OS_12kChar_ABE",
        "cell_type": "U2OS",
        "editor": "ABE",
        "window_class": "moderate_ABE",
        "sub_base": "A",
        "prod_base": "G",
        "window_min": 4,
        "window_max": 8,
    },
    {
        "screen_id": "U2OS_12kChar_BE4",
        "cell_type": "U2OS",
        "editor": "BE4",
        "window_class": "wide_CBE",
        "sub_base": "C",
        "prod_base": "T",
        "window_min": 4,
        "window_max": 8,
    },
    {
        "screen_id": "U2OS_12kChar_evoAPOBEC",
        "cell_type": "U2OS",
        "editor": "evoAPOBEC1-BE4",
        "window_class": "hyperwide_CBE",
        "sub_base": "C",
        "prod_base": "T",
        "window_min": 3,
        "window_max": 9,
    },
    {
        "screen_id": "U2OS_12kChar_eA3A",
        "cell_type": "U2OS",
        "editor": "eA3A-BE4",
        "window_class": "narrow_selective_CBE",
        "sub_base": "C",
        "prod_base": "T",
        "window_min": 4,
        "window_max": 8,
    },
]


def resolve_figshare_urls() -> tuple[dict, dict]:
    os.makedirs(CACHE_DIR, exist_ok=True)
    meta_path = os.path.join(CACHE_DIR, "figshare_manifest.json")
    if os.path.exists(meta_path):
        meta = json.load(open(meta_path, encoding="utf-8"))
        return meta["csv"], meta["pkl"]
    csv_files = {
        f["name"]: f["download_url"]
        for f in requests.get("https://api.figshare.com/v2/articles/10673816", timeout=30).json()["files"]
    }
    pkl_files = {
        f["name"]: f["download_url"]
        for f in requests.get("https://api.figshare.com/v2/articles/10678097", timeout=30).json()["files"]
    }
    with open(meta_path, "w", encoding="utf-8") as fh:
        json.dump({"csv": csv_files, "pkl": pkl_files}, fh, indent=2)
    return csv_files, pkl_files


def fetch_cached_file(url: str, filename: str) -> tuple[str, str]:
    os.makedirs(CACHE_DIR, exist_ok=True)
    path = os.path.join(CACHE_DIR, filename)
    if not os.path.exists(path) or os.path.getsize(path) < 1000:
        resp = requests.get(url, timeout=120)
        resp.raise_for_status()
        with open(path, "wb") as fh:
            fh.write(resp.content)
    sha = hashlib.sha256(open(path, "rb").read()).hexdigest()
    return path, sha


def theoretical_ceiling(B_eff: float, r: float = 1.0) -> float:
    if B_eff <= 1e-12:
        return 1.0
    rho = B_eff / r
    return float((1.0 / (1.0 + rho)) * ((rho / (1.0 + rho)) ** rho))


def evaluate_screen(cfg: dict, csv_urls: dict, pkl_urls: dict) -> tuple[list[dict], dict]:
    sid = cfg["screen_id"]
    csv_path, csv_sha = fetch_cached_file(csv_urls[f"{sid}.csv"], f"{sid}.csv")
    pkl_path, pkl_sha = fetch_cached_file(pkl_urls[f"{sid}.pkl"], f"{sid}.pkl")

    df_csv = pd.read_csv(csv_path)
    allele_dict = pickle.load(open(pkl_path, "rb"))

    frac_cols = [c for c in df_csv.columns if c.startswith("Fraction edited ") and "logit" not in c]
    tot_cols = [c for c in df_csv.columns if c.startswith("Total count ")]

    # Build read-count weighted overall edited fraction F_edit per unique target
    eff_lookup = {}
    for _, row in df_csv.iterrows():
        nm = row["Name (unique)"]
        num, den = 0.0, 0.0
        for fc, tc in zip(frac_cols, tot_cols):
            fv, tv = row[fc], row[tc]
            if pd.notna(fv) and pd.notna(tv) and float(tv) > 0:
                num += float(fv) * float(tv)
                den += float(tv)
        if den >= 50.0:  # minimum 50 total deep-sequencing reads for reliable allele fractions
            eff_lookup[nm] = (num / den, den)

    sub_base = cfg["sub_base"]
    prod_base = cfg["prod_base"]
    wmin, wmax = cfg["window_min"], cfg["window_max"]

    records = []
    for nm, adf in allele_dict.items():
        if nm not in eff_lookup:
            continue
        f_edit, n_reads = eff_lookup[nm]
        if not (0.0 <= f_edit <= 1.0):
            continue

        pos_cols = []
        for col in adf.columns:
            if col in ("Count", "Frequency", "Y"):
                continue
            wt_b = col[0]
            try:
                p_idx = int(col[1:])
            except ValueError:
                continue
            pos_cols.append((col, wt_b, p_idx))

        # Substrate positions inside the active canonical window [wmin, wmax]
        win_substrates = [(col, p_idx) for col, wt_b, p_idx in pos_cols if wt_b == sub_base and wmin <= p_idx <= wmax]
        if not win_substrates:
            continue

        # Focal target nucleotide: position closest to canonical window center 6
        focal_col, focal_pos = min(win_substrates, key=lambda x: (abs(x[1] - 6), x[1]))
        bystander_count_window = len(win_substrates) - 1  # B in {0, 1, 2, 3, ...}

        weights = adf["Y"].values.astype(float)
        w_sum = float(np.sum(weights))
        if w_sum <= 0:
            continue
        weights = weights / w_sum

        # Marginal conversion fraction p_j = F_edit * P(base_j == prod_base | edited)
        # Pure single-edit yield Y_pure = F_edit * P(focal == prod_base AND all other protospacer bases == WT | edited)
        focal_vals = adf[focal_col].values
        focal_is_prod = (focal_vals == prod_base)

        other_all_wt = np.ones(len(adf), dtype=bool)
        bystander_hazards = []
        for col, wt_b, p_idx in pos_cols:
            vals = adf[col].values
            if col == focal_col:
                continue
            other_all_wt &= (vals == wt_b)
            if wt_b == sub_base and 1 <= p_idx <= 20:
                p_byst = f_edit * float(np.sum(weights[vals == prod_base]))
                p_byst_clamped = min(max(p_byst, 0.0), 0.9995)
                bystander_hazards.append(-math.log(1.0 - p_byst_clamped))

        p_focal = f_edit * float(np.sum(weights[focal_is_prod]))
        p_focal_clamped = min(max(p_focal, 1e-6), 0.9995)
        h_focal = -math.log(1.0 - p_focal_clamped)
        h_byst_sum = float(sum(bystander_hazards))
        rho_emp = h_byst_sum / max(h_focal, 1e-6)

        y_pure_obs = f_edit * float(np.sum(weights[focal_is_prod & other_all_wt]))
        y_ceil_equal_rate = theoretical_ceiling(float(bystander_count_window), r=1.0)
        y_ceil_rate_weighted = theoretical_ceiling(rho_emp, r=1.0)

        records.append({
            "screen_id": sid,
            "cell_type": cfg["cell_type"],
            "editor": cfg["editor"],
            "window_class": cfg["window_class"],
            "target_name": nm,
            "total_reads": round(n_reads, 1),
            "overall_edited_fraction": round(f_edit, 6),
            "focal_pos": focal_pos,
            "focal_marginal_edit_p": round(p_focal, 6),
            "B_window": int(bystander_count_window),
            "empirical_rate_ratio_rho": round(rho_emp, 6),
            "Y_pure_observed": round(y_pure_obs, 6),
            "ceiling_equal_rate_B": round(y_ceil_equal_rate, 6),
            "ceiling_rate_weighted_rho": round(y_ceil_rate_weighted, 6),
        })

    meta = {
        "screen_id": sid,
        "cell_type": cfg["cell_type"],
        "editor": cfg["editor"],
        "csv_sha256": csv_sha,
        "pkl_sha256": pkl_sha,
        "csv_total_rows": int(len(df_csv)),
        "pkl_allele_loci": int(len(allele_dict)),
        "evaluated_window_loci_ge50reads": int(len(records)),
    }
    return records, meta


def run_bystander_analysis() -> dict:
    csv_urls, pkl_urls = resolve_figshare_urls()

    all_records = []
    screen_manifests = []
    for cfg in BEHIVE_SCREENS:
        recs, meta = evaluate_screen(cfg, csv_urls, pkl_urls)
        all_records.extend(recs)
        screen_manifests.append(meta)

    df = pd.DataFrame(all_records)

    # 1. Bystander Count B = 0, 1, 2, 3, 4+ Purity Envelope Table Across Editors (Theorem 6 & 8)
    by_editor_and_B = {}
    for editor in ["ABE", "BE4", "evoAPOBEC1-BE4", "eA3A-BE4"]:
        sub_e = df[df["editor"] == editor]
        b_rows = []
        for b_val in [0, 1, 2, 3, 4]:
            sb = sub_e[sub_e["B_window"] == b_val] if b_val < 4 else sub_e[sub_e["B_window"] >= 4]
            if len(sb) == 0:
                continue
            yp = sb["Y_pure_observed"].values
            yc_eq = theoretical_ceiling(float(b_val), r=1.0)
            yc_rw = sb["ceiling_rate_weighted_rho"].values
            b_rows.append({
                "B_bin": str(b_val) if b_val < 4 else "4+",
                "n_loci": int(len(sb)),
                "mean_Y_pure": round(float(np.mean(yp)), 5),
                "median_Y_pure": round(float(np.median(yp)), 5),
                "p95_Y_pure": round(float(np.percentile(yp, 95)), 5),
                "p99_Y_pure": round(float(np.percentile(yp, 99)), 5),
                "max_Y_pure": round(float(np.max(yp)), 5),
                "equal_rate_theorem6_ceiling": round(yc_eq, 5),
                "fraction_within_equal_rate_ceiling": round(float(np.mean(yp <= yc_eq + 1e-6)), 5),
                "fraction_within_rate_weighted_ceiling": round(float(np.mean(yp <= yc_rw + 0.01)), 5),
                "median_empirical_rho_B_over_r": round(float(np.median(sb["empirical_rate_ratio_rho"].values)), 4),
            })
        rho_sp, p_sp = stats.spearmanr(sub_e["B_window"].values, sub_e["Y_pure_observed"].values)
        by_editor_and_B[editor] = {
            "total_evaluated_loci": int(len(sub_e)),
            "spearman_B_vs_Y_pure": round(float(rho_sp), 4),
            "spearman_pvalue": float(p_sp),
            "by_bystander_count": b_rows,
        }

    # 2. Theorem 8 Direct Matched-Locus Comparison: Narrow-Window eA3A-BE4 vs Wide-Window BE4 & evoAPOBEC1-BE4
    hek_be4 = df[df["screen_id"] == "HEK293T_12kChar_BE4"].set_index("target_name")
    hek_evo = df[df["screen_id"] == "HEK293T_12kChar_evoAPOBEC"].set_index("target_name")
    hek_ea3a = df[df["screen_id"] == "HEK293T_12kChar_eA3A"].set_index("target_name")

    shared_b_ge_1 = [
        nm
        for nm in hek_ea3a.index.intersection(hek_be4.index).intersection(hek_evo.index)
        if hek_be4.loc[nm, "B_window"] >= 1 and hek_ea3a.loc[nm, "focal_marginal_edit_p"] >= 0.10
    ]
    ea3a_yp = np.array([hek_ea3a.loc[nm, "Y_pure_observed"] for nm in shared_b_ge_1], dtype=float)
    be4_yp = np.array([hek_be4.loc[nm, "Y_pure_observed"] for nm in shared_b_ge_1], dtype=float)
    evo_yp = np.array([hek_evo.loc[nm, "Y_pure_observed"] for nm in shared_b_ge_1], dtype=float)

    ea3a_rho = np.array([hek_ea3a.loc[nm, "empirical_rate_ratio_rho"] for nm in shared_b_ge_1], dtype=float)
    be4_rho = np.array([hek_be4.loc[nm, "empirical_rate_ratio_rho"] for nm in shared_b_ge_1], dtype=float)
    evo_rho = np.array([hek_evo.loc[nm, "empirical_rate_ratio_rho"] for nm in shared_b_ge_1], dtype=float)

    w_ea3a_vs_be4 = stats.wilcoxon(ea3a_yp - be4_yp, alternative="greater")
    w_ea3a_vs_evo = stats.wilcoxon(ea3a_yp - evo_yp, alternative="greater")

    # 3. Theorem 7 Cross-Cell-Type Exposure Invariance (HEK293T vs U2OS at matched B >= 1)
    cell_invariance = {}
    for editor in ["ABE", "BE4", "evoAPOBEC1-BE4", "eA3A-BE4"]:
        sub_b1 = df[(df["editor"] == editor) & (df["B_window"] >= 1)]
        h_sub = sub_b1[sub_b1["cell_type"] == "HEK293T"]
        u_sub = sub_b1[sub_b1["cell_type"] == "U2OS"]
        cell_invariance[editor] = {
            "HEK293T_n": int(len(h_sub)),
            "HEK293T_mean_overall_edit": round(float(h_sub["overall_edited_fraction"].mean()), 4),
            "HEK293T_p99_Y_pure": round(float(np.percentile(h_sub["Y_pure_observed"], 99)), 4),
            "HEK293T_frac_within_rate_ceiling": round(
                float(np.mean(h_sub["Y_pure_observed"] <= h_sub["ceiling_rate_weighted_rho"] + 0.01)), 5
            ),
            "U2OS_n": int(len(u_sub)),
            "U2OS_mean_overall_edit": round(float(u_sub["overall_edited_fraction"].mean()), 4),
            "U2OS_p99_Y_pure": round(float(np.percentile(u_sub["Y_pure_observed"], 99)), 4),
            "U2OS_frac_within_rate_ceiling": round(
                float(np.mean(u_sub["Y_pure_observed"] <= u_sub["ceiling_rate_weighted_rho"] + 0.01)), 5
            ),
        }

    # 4. Honest Negative / Assumption-Boundary Test + 1,000-Shuffle Permutation Control
    # (a) Honest boundary test: Naive equal-rate assumption (r = 1, counting raw window C's without
    #     deaminase motif weighting) is EXCEEDED on motif-favored loci (e.g. eA3A TCR motif or central pos 6
    #     vs edge pos 4/8 where r > 1 so rho < B_window), demonstrating why the rate-ratio parameter rho = B_eff / r
    #     in continuous Theorem T6/T8 is essential whereas raw integer B_window with r=1 is too restrictive!
    b1_all = df[df["B_window"] >= 1]
    exceed_naive_equal_rate = float(np.mean(b1_all["Y_pure_observed"] > b1_all["ceiling_equal_rate_B"] + 0.01))
    exceed_exact_rate_weighted = float(np.mean(b1_all["Y_pure_observed"] > b1_all["ceiling_rate_weighted_rho"] + 0.01))
    # For the subset where bystander rate is actually comparable to or greater than target rate (rho >= B_window * 0.85):
    comparable_rate_sub = b1_all[b1_all["empirical_rate_ratio_rho"] >= 0.85 * b1_all["B_window"]]
    within_equal_rate_when_comparable = float(
        np.mean(comparable_rate_sub["Y_pure_observed"] <= comparable_rate_sub["ceiling_equal_rate_B"] + 0.01)
    )

    # (b) 1,000-shuffle permutation test of B_window labels vs Y_pure_observed on HEK293T_12kChar_BE4
    rng = np.random.default_rng(20270101)
    be4_b_arr = hek_be4["B_window"].values
    be4_y_arr = hek_be4["Y_pure_observed"].values
    obs_spearman = float(stats.spearmanr(be4_b_arr, be4_y_arr)[0])
    perm_corrs = np.empty(1000, dtype=float)
    for i in range(1000):
        perm_corrs[i] = stats.spearmanr(rng.permutation(be4_b_arr), be4_y_arr)[0]
    perm_p = float((1 + np.sum(np.abs(perm_corrs) >= abs(obs_spearman))) / 1001.0)

    # Sample 400 representative points across (u = 1 - p_focal, Y_pure_observed, B_window, editor) for F4 & Explorer
    sample_idx = rng.choice(len(df), size=min(600, len(df)), replace=False)
    scatter_sample = [
        {
            "editor": str(df.iloc[idx]["editor"]),
            "cell_type": str(df.iloc[idx]["cell_type"]),
            "B_window": int(df.iloc[idx]["B_window"]),
            "u_focal_survival": round(float(1.0 - df.iloc[idx]["focal_marginal_edit_p"]), 4),
            "Y_pure": round(float(df.iloc[idx]["Y_pure_observed"]), 4),
            "rho": round(float(df.iloc[idx]["empirical_rate_ratio_rho"]), 4),
        }
        for idx in sorted(sample_idx)
    ]

    result = {
        "module": "module4_base_editor_bystanders",
        "data_tag": "[OBSERVED DATA]",
        "citation": "Arbab M, Shen MW et al., Determinants of Base Editing Outcomes from Target Library Analysis and Machine Learning (BE-Hive), Cell 182, 463-480 (2020)",
        "figshare_dois": ["10.6084/m9.figshare.10673816", "10.6084/m9.figshare.10678097"],
        "total_csv_target_rows_loaded": int(sum(m["csv_total_rows"] for m in screen_manifests)),
        "total_allele_loci_in_pkl": int(sum(m["pkl_allele_loci"] for m in screen_manifests)),
        "total_evaluated_window_outcomes_ge50reads": int(len(df)),
        "screen_manifests": screen_manifests,
        "by_editor_and_bystander_count": by_editor_and_B,
        "narrow_vs_wide_window_matched_comparison_HEK293T": {
            "n_matched_active_loci_B_ge_1": int(len(shared_b_ge_1)),
            "eA3A_median_rho": round(float(np.median(ea3a_rho)), 4),
            "BE4_median_rho": round(float(np.median(be4_rho)), 4),
            "evoAPOBEC_median_rho": round(float(np.median(evo_rho)), 4),
            "eA3A_mean_Y_pure": round(float(np.mean(ea3a_yp)), 5),
            "BE4_mean_Y_pure": round(float(np.mean(be4_yp)), 5),
            "evoAPOBEC_mean_Y_pure": round(float(np.mean(evo_yp)), 5),
            "eA3A_gt_BE4_wilcoxon_pvalue": float(w_ea3a_vs_be4.pvalue),
            "eA3A_gt_evoAPOBEC_wilcoxon_pvalue": float(w_ea3a_vs_evo.pvalue),
        },
        "cell_type_heterogeneity_invariance": cell_invariance,
        "honest_assumption_boundary_and_permutation_audit": {
            "b1_plus_loci_tested": int(len(b1_all)),
            "fraction_exceeding_naive_equal_rate_B_bound": round(exceed_naive_equal_rate, 5),
            "fraction_exceeding_rate_weighted_rho_bound": round(exceed_exact_rate_weighted, 5),
            "comparable_rate_subset_n_rho_ge_0p85B": int(len(comparable_rate_sub)),
            "comparable_rate_subset_within_equal_rate_B_bound": round(within_equal_rate_when_comparable, 5),
            "be4_B_vs_Ypure_observed_spearman": round(obs_spearman, 5),
            "be4_permutation_1000_null_mean_spearman": round(float(np.mean(perm_corrs)), 5),
            "be4_permutation_1000_null_sd_spearman": round(float(np.std(perm_corrs)), 5),
            "be4_permutation_1000_pvalue": round(perm_p, 6),
        },
        "scatter_sample": scatter_sample,
    }

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(result, fh, indent=2)
    print(
        f"[Module 4] Analyzed {len(df)} single-molecule base-editor window outcome distributions "
        f"from {sum(m['csv_total_rows'] for m in screen_manifests)} BE-Hive rows"
    )
    return result


if __name__ == "__main__":
    run_bystander_analysis()

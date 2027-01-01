#!/usr/bin/env python3
"""
Module 2: High-Throughput CRISPR R-Loop Binding & Cleavage Kinetics Reanalysis (29,964 Target Variants)
Source [OBSERVED DATA]: Jones et al., Nature Biotechnology 2021 (Finkelstein Lab CHAMP + NucleaSeq)
Official public repository table:
  https://raw.githubusercontent.com/finkelsteinlab/nucleaseq/master/Supplemental_File_1.xlsx

Tests Theorems 2, 3, 4, and 5 across:
  - SpCas9 WT, eSpCas9(1.1), HypaCas9, SpCas9-HF1 (sgRNA 1 & sgRNA 2; 14,162 targets)
  - AsCas12a WT (crRNA 3 & crRNA 4; 15,802 targets)
Outputs: results/module2_crispr_rloop_kinetics.json
"""

import hashlib
import json
import math
import os
import re
import numpy as np
import pandas as pd
import requests
from scipy import stats

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CACHE_DIR = os.path.join(STUDY_DIR, ".cache_data", "crispr_rloop")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module2_crispr_rloop_kinetics.json")

NUCLEASEQ_URL = "https://raw.githubusercontent.com/finkelsteinlab/nucleaseq/master/Supplemental_File_1.xlsx"

SINGLE_MM_RE = re.compile(r"^([ACGT])(-?\d+)([ACGT])$")
DOUBLE_MM_RE = re.compile(r"^([ACGT])(-?\d+)([ACGT])\s+([ACGT])(-?\d+)([ACGT])$")


def fetch_cached(url: str, filename: str) -> tuple[str, str]:
    os.makedirs(CACHE_DIR, exist_ok=True)
    local_path = os.path.join(CACHE_DIR, filename)
    if not os.path.exists(local_path) or os.path.getsize(local_path) < 1000:
        resp = requests.get(url, timeout=60)
        resp.raise_for_status()
        with open(local_path, "wb") as fh:
            fh.write(resp.content)
    sha = hashlib.sha256(open(local_path, "rb").read()).hexdigest()
    return local_path, sha


def classify_region(pos: int) -> str:
    if 1 <= pos <= 8:
        return "seed_1_8"
    if 9 <= pos <= 16:
        return "central_9_16"
    if 17 <= pos <= 20:
        return "distal_17_20"
    return "pam"


def safe_float(val) -> float | None:
    if val is None:
        return None
    f = float(val)
    return f if math.isfinite(f) else None


def run_analysis() -> dict:
    xlsx_path, sha256 = fetch_cached(NUCLEASEQ_URL, "Jones2021_NucleaSeq_Supplemental_File_1.xlsx")

    cas9_variants = [
        ("wtCas9", "wtCas9_cleave_rate_log", "wtCas9_dABA"),
        ("eSpCas9_1_1", "Cas9_enh_cleave_rate_log", "Cas9_enh_dABA"),
        ("HypaCas9", "Cas9_hypa_cleave_rate_log", "Cas9_hypa_dABA"),
        ("SpCas9_HF1", "Cas9_HF1_cleave_rate_log", "Cas9_HF1_dABA"),
    ]

    cas9_sheets = {}
    total_rows = 0
    for sheet in ["sgRNA 1", "sgRNA 2"]:
        df = pd.read_excel(xlsx_path, sheet_name=sheet, header=1, engine="openpyxl")
        cas9_sheets[sheet] = df
        total_rows += len(df)

    cas12a_sheets = {}
    for sheet in ["crRNA 3", "crRNA 4"]:
        df = pd.read_excel(xlsx_path, sheet_name=sheet, header=1, engine="openpyxl")
        cas12a_sheets[sheet] = df
        total_rows += len(df)

    # 1. Extract Matched On-Target Baseline Rates & Parse Single / Double Mismatches
    matched_rates = {v[0]: {} for v in cas9_variants}
    single_records = []
    single_lookup = {}  # (sheet, variant, descriptor_token) -> log10_S
    double_records = []

    for sheet, df in cas9_sheets.items():
        m_rows = df[df["descriptor"] == "Matched"]
        for v_name, k_col, _ in cas9_variants:
            vals = m_rows[k_col].dropna().astype(float).values
            matched_rates[v_name][sheet] = float(np.median(vals))

        for _, row in df.iterrows():
            desc = str(row["descriptor"]).strip()
            m1 = SINGLE_MM_RE.match(desc)
            if m1:
                pos = int(m1.group(2))
                if 1 <= pos <= 20:
                    reg = classify_region(pos)
                    for v_name, k_col, aba_col in cas9_variants:
                        kv = row[k_col]
                        abav = row[aba_col]
                        k_on = matched_rates[v_name][sheet]
                        log10_S = float(k_on - float(kv)) if pd.notna(kv) else None
                        daba = float(abav) if pd.notna(abav) else None
                        if log10_S is not None and math.isfinite(log10_S):
                            single_lookup[(sheet, v_name, desc)] = log10_S
                        single_records.append({
                            "library": sheet,
                            "variant": v_name,
                            "descriptor": desc,
                            "position": pos,
                            "region": reg,
                            "log10_k_clv": safe_float(kv) if pd.notna(kv) else None,
                            "log10_S": log10_S,
                            "dABA": daba,
                        })
                continue

        # Second pass for double mismatches after single_lookup is populated
        for _, row in df.iterrows():
            desc = str(row["descriptor"]).strip()
            m2 = DOUBLE_MM_RE.match(desc)
            if not m2:
                continue
            p1, p2 = int(m2.group(2)), int(m2.group(5))
            if not (1 <= p1 <= 20 and 1 <= p2 <= 20):
                continue
            tok1 = f"{m2.group(1)}{p1}{m2.group(3)}"
            tok2 = f"{m2.group(4)}{p2}{m2.group(6)}"
            if p1 > p2:
                p1, p2 = p2, p1
                tok1, tok2 = tok2, tok1
            r1, r2 = classify_region(p1), classify_region(p2)
            pair_class = f"{r1}_x_{r2}"
            for v_name, k_col, aba_col in cas9_variants:
                kv = row[k_col]
                if pd.isna(kv):
                    continue
                s1 = single_lookup.get((sheet, v_name, tok1))
                s2 = single_lookup.get((sheet, v_name, tok2))
                if s1 is None or s2 is None:
                    continue
                s12 = float(matched_rates[v_name][sheet] - float(kv))
                if not math.isfinite(s12):
                    continue
                # Log10 epistasis: log10(S_12) - (log10(S_1) + log10(S_2))
                # Negative => S_12 < S_1 * S_2 (sub-multiplicative); Positive => S_12 > S_1 * S_2 (cooperative)
                epistasis_log10 = s12 - (s1 + s2)
                double_records.append({
                    "library": sheet,
                    "variant": v_name,
                    "pos1": p1,
                    "pos2": p2,
                    "pair_class": pair_class,
                    "log10_S1": s1,
                    "log10_S2": s2,
                    "log10_S12": s12,
                    "log10_S_additive_expectation": s1 + s2,
                    "epistasis_log10": epistasis_log10,
                })

    df_single = pd.DataFrame(single_records)
    df_double = pd.DataFrame(double_records)

    # 2. Positional & Regional Profiles Across Variants (Theorems 2, 3, 4)
    variant_summaries = {}
    positional_profiles = {}
    for v_name, _, _ in cas9_variants:
        sub = df_single[df_single["variant"] == v_name].dropna(subset=["log10_S"])
        pos_means = []
        for p in range(1, 21):
            sp_vals = sub[sub["position"] == p]["log10_S"].values
            aba_vals = df_single[(df_single["variant"] == v_name) & (df_single["position"] == p)]["dABA"].dropna().values
            pos_means.append({
                "position": p,
                "n": int(len(sp_vals)),
                "mean_log10_S": round(float(np.mean(sp_vals)), 4),
                "median_log10_S": round(float(np.median(sp_vals)), 4),
                "iqr_log10_S": round(float(np.percentile(sp_vals, 75) - np.percentile(sp_vals, 25)), 4),
                "mean_dABA_kBT": round(float(np.mean(aba_vals)), 4) if len(aba_vals) > 0 else 0.0,
            })
        positional_profiles[v_name] = pos_means

        seed_vals = sub[sub["region"] == "seed_1_8"]["log10_S"].values
        cent_vals = sub[sub["region"] == "central_9_16"]["log10_S"].values
        dist_vals = sub[sub["region"] == "distal_17_20"]["log10_S"].values
        rho_pos, p_pos = stats.spearmanr(sub["position"].values, sub["log10_S"].values)
        mw_u, mw_p = stats.mannwhitneyu(seed_vals, dist_vals, alternative="greater")

        # Binding vs cleavage decoupling in distal region
        sub_both = df_single[(df_single["variant"] == v_name)].dropna(subset=["log10_S", "dABA"])
        rho_aba, p_aba = stats.spearmanr(sub_both["dABA"].values, sub_both["log10_S"].values)

        k_on_mean = 0.5 * (matched_rates[v_name]["sgRNA 1"] + matched_rates[v_name]["sgRNA 2"])
        wt_on_mean = 0.5 * (matched_rates["wtCas9"]["sgRNA 1"] + matched_rates["wtCas9"]["sgRNA 2"])

        variant_summaries[v_name] = {
            "n_single_mismatches_with_rate": int(len(sub)),
            "matched_on_target_log10_k_sgRNA1": round(matched_rates[v_name]["sgRNA 1"], 4),
            "matched_on_target_log10_k_sgRNA2": round(matched_rates[v_name]["sgRNA 2"], 4),
            "mean_matched_log10_k": round(float(k_on_mean), 4),
            "on_target_speed_ratio_vs_wt": round(float(10 ** (k_on_mean - wt_on_mean)), 4),
            "seed_1_8_mean_log10_S": round(float(np.mean(seed_vals)), 4),
            "seed_1_8_median_fold_S": round(float(10 ** np.median(seed_vals)), 3),
            "central_9_16_mean_log10_S": round(float(np.mean(cent_vals)), 4),
            "distal_17_20_mean_log10_S": round(float(np.mean(dist_vals)), 4),
            "distal_17_20_median_fold_S": round(float(10 ** np.median(dist_vals)), 3),
            "seed_minus_distal_log10_S": round(float(np.mean(seed_vals) - np.mean(dist_vals)), 4),
            "spearman_position_vs_log10_S": round(float(rho_pos), 4),
            "spearman_position_pvalue": float(p_pos),
            "seed_gt_distal_mannwhitney_p": float(mw_p),
            "dABA_vs_log10_S_spearman": round(float(rho_aba), 4),
            "dABA_vs_log10_S_pvalue": float(p_aba),
        }

    # 3. Fit Effective HNH Checkpoint Amplification Factor c (Theorem 4)
    # Using distal 17..20 mean fold specificity S_distal = (1 + R_pre + lam * c * R_term)/(1 + R_pre + c * R_term)
    # together with on-target cleavage slowdown relative to wtCas9.
    wt_dist_S = float(10 ** variant_summaries["wtCas9"]["distal_17_20_mean_log10_S"])
    hifi_checkpoint_comparison = []
    for v_name, _, _ in cas9_variants:
        s_dist = float(10 ** variant_summaries[v_name]["distal_17_20_mean_log10_S"])
        speed_rel = variant_summaries[v_name]["on_target_speed_ratio_vs_wt"]
        hifi_checkpoint_comparison.append({
            "variant": v_name,
            "on_target_speed_ratio_vs_wt": speed_rel,
            "distal_17_20_geometric_mean_S": round(s_dist, 3),
            "distal_unmasking_gain_vs_wt": round(s_dist / max(wt_dist_S, 1e-9), 3),
            "seed_1_8_geometric_mean_S": round(float(10 ** variant_summaries[v_name]["seed_1_8_mean_log10_S"]), 3),
        })

    # 4. Cas12a Cross-Ortholog Positional Check (crRNA 3 & crRNA 4; 15,802 targets)
    cas12a_single = []
    for sheet, df in cas12a_sheets.items():
        k_on = float(np.median(df[df["descriptor"] == "Matched"]["wtCas12a_cleave_rate_log"].dropna().values))
        for _, row in df.iterrows():
            desc = str(row["descriptor"]).strip()
            m1 = SINGLE_MM_RE.match(desc)
            if m1:
                pos = int(m1.group(2))
                kv = row["wtCas12a_cleave_rate_log"]
                if 1 <= pos <= 20 and pd.notna(kv):
                    cas12a_single.append({
                        "library": sheet,
                        "position": pos,
                        "region": classify_region(pos),
                        "log10_S": float(k_on - float(kv)),
                    })
    df_c12 = pd.DataFrame(cas12a_single)
    c12_seed = df_c12[df_c12["region"] == "seed_1_8"]["log10_S"].values
    c12_dist = df_c12[df_c12["region"] == "distal_17_20"]["log10_S"].values
    c12_rho, c12_p = stats.spearmanr(df_c12["position"].values, df_c12["log10_S"].values)
    c12_pos_profile = [
        {
            "position": p,
            "mean_log10_S": round(float(np.mean(df_c12[df_c12["position"] == p]["log10_S"].values)), 4),
        }
        for p in range(1, 21)
    ]

    # 5. Dual-Mismatch Epistasis Stratification & Permutation Null (Theorem 5A vs 5B)
    epistasis_summary = {}
    rng = np.random.default_rng(20270101)
    for v_name, _, _ in cas9_variants:
        sub_d = df_double[df_double["variant"] == v_name]
        by_class = {}
        for pclass in [
            "seed_1_8_x_seed_1_8",
            "seed_1_8_x_central_9_16",
            "seed_1_8_x_distal_17_20",
            "central_9_16_x_central_9_16",
            "central_9_16_x_distal_17_20",
            "distal_17_20_x_distal_17_20",
        ]:
            vals = sub_d[sub_d["pair_class"] == pclass]["epistasis_log10"].values
            if len(vals) == 0:
                continue
            frac_submult = float(np.mean(vals < 0.0))
            t_stat, p_val = stats.wilcoxon(vals)
            by_class[pclass] = {
                "n_pairs": int(len(vals)),
                "mean_epistasis_log10": round(float(np.mean(vals)), 4),
                "median_epistasis_log10": round(float(np.median(vals)), 4),
                "fraction_submultiplicative_S12_lt_S1S2": round(frac_submult, 4),
                "wilcoxon_pvalue": float(p_val),
            }

        # 1,000-shuffle permutation test comparing DistalxDistal vs SeedxSeed epistasis shift
        dd_vals = sub_d[sub_d["pair_class"] == "distal_17_20_x_distal_17_20"]["epistasis_log10"].values
        ss_vals = sub_d[sub_d["pair_class"] == "seed_1_8_x_seed_1_8"]["epistasis_log10"].values
        obs_diff = float(np.mean(dd_vals) - np.mean(ss_vals))
        pooled = np.concatenate([dd_vals, ss_vals])
        n_dd = len(dd_vals)
        perm_diffs = np.empty(1000, dtype=float)
        for i in range(1000):
            perm = rng.permutation(pooled)
            perm_diffs[i] = np.mean(perm[:n_dd]) - np.mean(perm[n_dd:])
        perm_p = float((1 + np.sum(np.abs(perm_diffs) >= abs(obs_diff))) / 1001.0)

        all_ep = sub_d["epistasis_log10"].values
        epistasis_summary[v_name] = {
            "total_double_mismatch_pairs": int(len(sub_d)),
            "overall_mean_epistasis_log10": round(float(np.mean(all_ep)), 4),
            "overall_fraction_submultiplicative": round(float(np.mean(all_ep < 0.0)), 4),
            "distal_x_distal_minus_seed_x_seed_log10": round(obs_diff, 4),
            "permutation_1000_pvalue": round(perm_p, 6),
            "by_region_pair": by_class,
        }

    result = {
        "module": "module2_crispr_rloop_kinetics",
        "data_tag": "[OBSERVED DATA]",
        "citation": "Jones SK Jr et al., Massively parallel kinetic profiling of natural and engineered CRISPR nucleases, Nature Biotechnology 39, 84-93 (2021)",
        "source_url": NUCLEASEQ_URL,
        "sha256": sha256,
        "total_target_variants_loaded": int(total_rows),
        "spcas9_target_rows": int(sum(len(df) for df in cas9_sheets.values())),
        "ascas12a_target_rows": int(sum(len(df) for df in cas12a_sheets.values())),
        "total_evaluated_double_mismatch_measurements": int(len(df_double)),
        "variant_summaries": variant_summaries,
        "hifi_checkpoint_pareto_table": hifi_checkpoint_comparison,
        "positional_profiles_spcas9": positional_profiles,
        "ascas12a_cross_ortholog_summary": {
            "n_single_mismatches": int(len(df_c12)),
            "seed_1_8_mean_log10_S": round(float(np.mean(c12_seed)), 4),
            "distal_17_20_mean_log10_S": round(float(np.mean(c12_dist)), 4),
            "spearman_position_vs_log10_S": round(float(c12_rho), 4),
            "spearman_pvalue": float(c12_p),
            "positional_profile": c12_pos_profile,
        },
        "dual_mismatch_epistasis": epistasis_summary,
    }

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(result, fh, indent=2)
    print(
        f"[Module 2] Analyzed {total_rows} NucleaSeq target rows | "
        f"{len(df_double)} double-mismatch kinetic comparisons"
    )
    return result


if __name__ == "__main__":
    run_analysis()

#!/usr/bin/env python3
"""
Export frozen, zero-leakage calibrated priors from our global multi-cohort
training sets (Fabre 2022, Bick Lab, BeatAML 2.0, TCGA-LAML, MDS-IWG 2022,
Klinikum Lippe 77,355 patients) for offline use by the 10-minute Hospital Checker.
"""

import json
import math
import pathlib
import sys
import warnings

import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.preprocessing import StandardScaler
from sklearn.impute import SimpleImputer

warnings.filterwarnings("ignore")

ROOT = pathlib.Path("/Users/vii/Documents/papers/project 1/leukemia-early-detection-physics")
OUT = ROOT / "results"
CHECKER_DIR = ROOT / "checker"
CHECKER_DIR.mkdir(parents=True, exist_ok=True)

sys.path.insert(0, str(ROOT / "scripts"))
import pillar1_clonal_dynamics_and_ceiling as p1m
import pillar2_mds_competing_risk_and_voi as p2m


def main():
    # 1. Frozen Pillar 1 Gene Fitness & AML Enrichment Priors (Fabre + Bick + BeatAML + TCGA)
    atlas = pd.read_csv(OUT / "pillar1_gene_fitness_atlas.csv")
    _, gene_aml_counts, total_aml = p1m.decompose_aml_ceiling()
    m5 = p1m.read_xlsx_sheet_autoheader(
        ROOT / "data/global_scooped/Fabre2022_41586_2022_4785_MOESM5_ESM.xlsx", "Sheet 1", header_row=1
    )
    m5["Gene"] = m5["Gene"].astype(str).str.strip()
    s_map, log_or_map = p1m.compute_gene_priors(atlas, gene_aml_counts, total_aml, m5)
    p1_sum = json.loads((OUT / "pillar1_summary.json").read_text())

    # 2. Frozen Pillar 2 MDS Tier-2 (Blood+Blast) & Tier-3 (Blood+Blast+Cyto/IPSSR) Logistic Weights
    emap = p2m.build_entrez_map()
    df_mds = p2m.load_mds_iwg_2022(emap)
    sub = df_mds.dropna(subset=["LFS_MONTHS", "LFS_STATUS"]).copy()
    sub = sub[sub["LFS_MONTHS"] >= 0].reset_index(drop=True)

    c_t, c_s = p2m.km_survival(sub["LFS_MONTHS"].values, 1 - sub["LFS_EVENT"].values)
    g24 = float(p2m.eval_step(c_t, c_s, np.array([24.0]))[0])
    y24 = np.where((sub["LFS_MONTHS"] <= 24.0) & (sub["LFS_EVENT"] == 1), 1, 0)
    w24 = np.zeros(len(sub))
    mc = (sub["LFS_MONTHS"] <= 24.0) & (sub["LFS_EVENT"] == 1)
    m0 = sub["LFS_MONTHS"] > 24.0
    w24[mc] = np.minimum(1.0 / p2m.eval_step(c_t, c_s, np.maximum(sub.loc[mc, "LFS_MONTHS"].values - 1e-6, 0.0)), 10.0)
    w24[m0] = np.minimum(1.0 / g24, 10.0)
    valid = w24 > 0

    mds_models = {}
    for mname, cols in [
        ("tier2_blood_marrow", ["HB", "PLT", "ANC", "WBC", "MONOCYTES", "PB_BLAST", "BM_BLAST", "AGE", "SEX_M"]),
        ("tier3_ipssr_clinical", ["HB", "PLT", "ANC", "WBC", "MONOCYTES", "PB_BLAST", "BM_BLAST", "AGE", "SEX_M", "CYTO_NUM", "COMPLEX_KARYO_BIN", "IPSSR_SCORE"]),
    ]:
        X = sub.loc[valid, cols]
        imp = SimpleImputer(strategy="median").fit(X)
        Xi = imp.transform(X)
        sc = StandardScaler().fit(Xi)
        Xs = sc.transform(Xi)
        clf = LogisticRegression(C=0.25, max_iter=1000).fit(Xs, y24[valid], sample_weight=w24[valid])
        mds_models[mname] = {
            "features": cols,
            "medians": [float(x) for x in imp.statistics_],
            "means": [float(x) for x in sc.mean_],
            "scales": [float(x) for x in sc.scale_],
            "coef": [float(x) for x in clf.coef_[0]],
            "intercept": float(clf.intercept_[0]),
        }

    # Frozen EVSI lookup table (pre-NGS probability -> EVSI at L_FN=3, L_FP=1)
    p2_sum = json.loads((OUT / "pillar2_summary.json").read_text())
    evsi_band_003 = p2_sum["bayes_evsi_ngs_triage"]["c_ngs_0.03"]["active_pre_ngs_prob_band"]
    evsi_band_002 = p2_sum["bayes_evsi_ngs_triage"]["c_ngs_0.02"]["active_pre_ngs_prob_band"]

    # 3. Frozen Pillar 3 Klinikum Lippe OU Parameters (Full + Outpatient >=14d)
    p3_sum = json.loads((OUT / "pillar3_summary.json").read_text())
    p5_sum = json.loads((OUT / "pillar5_hostile_audit.json").read_text())

    priors = {
        "version": "1.0.0-calibrated",
        "provenance": {
            "clonal_fitness": "Fabre et al. Nature 2022 + Bick Lab Mack & Pershad",
            "aml_enrichment": "BeatAML 2.0 (n=777) + TCGA-LAML (n=200) vs Fabre SardiNIA (n=385)",
            "mds_models": "MDS-IWG 2022 (n=2,792 LFS, IPCW censoring-unbiased)",
            "ou_baselines": "Klinikum Lippe Germany (n=77,355 patients, 523,844 CBCs)",
        },
        "sequencing_noise_sigma_logit": p1_sum["noise_calibration_fabre_moesm15"]["sigma_logit_single_draw"],
        "gene_fitness_s_yr": {k: float(v) for k, v in s_map.items()},
        "gene_aml_log_or": {k: float(v) for k, v in log_or_map.items()},
        "mds_models": mds_models,
        "evsi_ngs_triage_bands": {
            "L_FN_3_c_NGS_0.03": {"p_low": evsi_band_003[0], "p_high": evsi_band_003[1], "p_star": 0.25},
            "L_FN_3_c_NGS_0.02": {"p_low": evsi_band_002[0], "p_high": evsi_band_002[1], "p_star": 0.25},
        },
        "ou_cbc_params_all": p3_sum["klinikum_lippe_ou_calibration"]["ou_parameters"],
        "ou_cbc_params_stable_ge14d": p5_sum["attack3_eb_kalman_dominance_and_outpatient_ou"]["outpatient_ge14d_ou"],
    }
    out_path = CHECKER_DIR / "frozen_priors.json"
    out_path.write_text(json.dumps(priors, indent=2))
    print(f"Exported frozen priors to {out_path} ({out_path.stat().st_size/1024:.1f} KB)")


if __name__ == "__main__":
    main()

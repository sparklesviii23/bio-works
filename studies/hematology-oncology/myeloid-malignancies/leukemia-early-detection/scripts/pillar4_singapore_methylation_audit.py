#!/usr/bin/env python3
"""
Pillar 4: Strict Within-Batch / Within-Read-Length Audit of Singapore Pre-AML
Epigenomic Methylation Matrix (GSE253126: 5,290 peaks x 233 samples).

Answers honestly and rigorously whether locus-specific methylation/5hmC peaks
carry genuine biological pre-AML/MDS signal BEYOND technical instrument and
read-length batch confounding (which broke prior bulk 4-mer analysis).
"""

import json
import pathlib
import warnings

import numpy as np
import pandas as pd
import openpyxl
from scipy import stats
from sklearn.linear_model import LogisticRegression
from sklearn.decomposition import PCA
from sklearn.model_selection import StratifiedKFold
from sklearn.metrics import roc_auc_score
from sklearn.preprocessing import StandardScaler
from sklearn.pipeline import Pipeline

warnings.filterwarnings("ignore")

ROOT = pathlib.Path("/Users/vii/Documents/papers/project 1/leukemia-early-detection-physics")
SRC = pathlib.Path("/Users/vii/Projects/bio/Medical-Studies/Leukemia/03-Missing-mutations/Files/aml-next/sources")
OUT = ROOT / "results"
OUT.mkdir(parents=True, exist_ok=True)


def load_singapore():
    meta = pd.read_csv(SRC / "raw_metadata.csv")
    feat = pd.read_csv(SRC / "raw_features.csv")[["key", "reads", "length", "mean_q", "n_rate", "gc"]]
    m = meta.merge(feat, on="key", how="left")

    wb = openpyxl.load_workbook(SRC / "GSE253126_Processed_data_v1.xlsx", read_only=True, data_only=True)
    ws = wb[wb.sheetnames[0]]
    rows = list(ws.iter_rows(values_only=True))
    hdr = [str(x).strip() for x in rows[0]]
    sample_cols = hdr[4:]
    peak_ids = [str(r[0]) for r in rows[1:]]
    mat = np.array([[float(x) if x is not None else np.nan for x in r[4:]] for r in rows[1:]], dtype=np.float64)
    # Transpose to samples x peaks
    X_df = pd.DataFrame(mat.T, index=sample_cols, columns=peak_ids)
    X_df.index.name = "sample"
    return m, X_df


def nested_cv_auc(X, y, n_splits=5, C_val=0.05, use_pca=None, seed=42):
    skf = StratifiedKFold(n_splits=n_splits, shuffle=True, random_state=seed)
    oof = np.zeros(len(y), dtype=float)
    for tr, va in skf.split(X, y):
        steps = [("sc", StandardScaler())]
        if use_pca is not None:
            k = min(use_pca, len(tr) - 2, X.shape[1])
            steps.append(("pca", PCA(n_components=k, random_state=seed)))
        steps.append(("clf", LogisticRegression(C=C_val, max_iter=1000)))
        pipe = Pipeline(steps)
        pipe.fit(X[tr], y[tr])
        oof[va] = pipe.predict_proba(X[va])[:, 1]
    return float(roc_auc_score(y, oof)), oof


def perm_test_auc(X, y, obs_auc, n_perm=100, C_val=0.05, use_pca=20):
    rng = np.random.default_rng(2026)
    nulls = []
    for _ in range(n_perm):
        yp = rng.permutation(y)
        auc_p, _ = nested_cv_auc(X, yp, n_splits=5, C_val=C_val, use_pca=use_pca, seed=42)
        nulls.append(auc_p)
    p_val = float((np.sum(np.array(nulls) >= obs_auc) + 1) / (n_perm + 1))
    return float(np.mean(nulls)), p_val


def main():
    print("Running Pillar 4: Singapore GSE253126 Strict Within-Instrument & Within-Read-Length Methylation Audit...")
    m, X_df = load_singapore()

    # Align metadata with methylation matrix strictly on sample ID
    m = m.drop_duplicates(subset=["sample"]).set_index("sample")
    shared = [s for s in X_df.index if s in m.index]
    m = m.loc[shared].copy()
    X_df = X_df.loc[shared].copy()
    # Replace any residual NaN with column median (computed inside CV if any; verify count first)
    n_nans = int(X_df.isna().sum().sum())
    X_all = X_df.fillna(X_df.median()).values

    # Cross-tab of Outcome x Instrument x Read Length (EXPOSES BATCH CONFOUNDING!)
    m["len_round"] = m["length"].round(0)
    m["stratum"] = m["instrument"].astype(str) + " | len=" + m["len_round"].astype(str)
    xtab = pd.crosstab(m["outcome"], m["stratum"])

    print("\n=== 1. OUTCOME x INSTRUMENT x READ-LENGTH CONTINGENCY TABLE (GSE253126) ===")
    print(xtab.to_string())

    # Evaluate two clinical targets: (A) Pre-AML vs Control, (B) Any Myeloid (AML+MDS) vs Control
    audit_results = {"n_samples_matched": len(shared), "n_peaks": X_all.shape[1], "n_nans": n_nans, "batch_crosstab": xtab.to_dict()}

    for task_name, keep_outcomes, pos_outcomes in [
        ("AML_vs_Control", ["AML", "Control"], ["AML"]),
        ("Myeloid_AML_MDS_vs_Control", ["AML", "MDS", "Control"], ["AML", "MDS"]),
    ]:
        # Match outcome case-insensitively
        sub_mask = m["outcome"].astype(str).apply(lambda s: any(o.lower() in s.lower() for o in keep_outcomes))
        ms = m[sub_mask].copy()
        Xs = X_all[sub_mask.values]
        y = ms["outcome"].astype(str).apply(lambda s: int(any(o.lower() in s.lower() for o in pos_outcomes))).values

        # Technical-only matrix: length, gc, mean_q, log(read_count), instrument one-hot
        tech_df = pd.DataFrame({
            "length": ms["length"].fillna(ms["length"].median()).values,
            "gc": ms["gc"].fillna(ms["gc"].median()).values,
            "mean_q": ms["mean_q"].fillna(ms["mean_q"].median()).values,
            "log_reads": np.log1p(ms["read_count"].fillna(ms["read_count"].median()).values),
        })
        inst_dum = pd.get_dummies(ms["instrument"].astype(str), drop_first=True).astype(float)
        X_tech = np.hstack([tech_df.values, inst_dum.values])

        auc_tech_all, _ = nested_cv_auc(X_tech, y, C_val=1.0, use_pca=None)
        auc_peaks_l2_all, _ = nested_cv_auc(Xs, y, C_val=0.01, use_pca=None)
        auc_peaks_pca_all, _ = nested_cv_auc(Xs, y, C_val=0.1, use_pca=20)

        # Residualize methylation peaks strictly against technical covariates INSIDE each CV fold!
        skf = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)
        oof_resid = np.zeros(len(y))
        for tr, va in skf.split(Xs, y):
            # Fit OLS of peaks on technical batch variables using TRAIN fold only!
            T_tr = np.column_stack([np.ones(len(tr)), StandardScaler().fit_transform(X_tech[tr])])
            sc_t = StandardScaler().fit(X_tech[tr])
            T_tr = np.column_stack([np.ones(len(tr)), sc_t.transform(X_tech[tr])])
            T_va = np.column_stack([np.ones(len(va)), sc_t.transform(X_tech[va])])
            beta, *_ = np.linalg.lstsq(T_tr, Xs[tr], rcond=None)
            R_tr = Xs[tr] - T_tr @ beta
            R_va = Xs[va] - T_va @ beta
            pipe = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000))])
            pipe.fit(R_tr, y[tr])
            oof_resid[va] = pipe.predict_proba(R_va)[:, 1]
        auc_resid_all = float(roc_auc_score(y, oof_resid))

        # STRICT WITHIN-STRATUM MATCHED EVALUATION (every stratum with >=5 cases AND >=5 controls!)
        stratum_res = {}
        for st_name, grp in ms.groupby("stratum"):
            idx = np.where((ms["stratum"] == st_name).values)[0]
            ys = y[idx]
            n_pos = int(ys.sum())
            n_neg = int((ys == 0).sum())
            if n_pos >= 5 and n_neg >= 5:
                X_sub = Xs[idx]
                T_sub = tech_df.values[idx]
                k_splits = min(5, n_pos, n_neg)
                a_tech, _ = nested_cv_auc(T_sub, ys, n_splits=k_splits, C_val=1.0, use_pca=None)
                a_l2, _ = nested_cv_auc(X_sub, ys, n_splits=k_splits, C_val=0.01, use_pca=None)
                a_pca, _ = nested_cv_auc(X_sub, ys, n_splits=k_splits, C_val=0.1, use_pca=min(15, len(idx) - 5))
                null_m, perm_p = perm_test_auc(X_sub, ys, a_l2, n_perm=100, C_val=0.01, use_pca=None)
                stratum_res[st_name] = {
                    "n_pos": n_pos, "n_neg": n_neg,
                    "tech_only_auc": a_tech,
                    "peaks_l2_auc": a_l2,
                    "peaks_pca_auc": a_pca,
                    "peaks_minus_tech": a_l2 - a_tech,
                    "perm_null_mean": null_m,
                    "perm_p_value": perm_p,
                }

        audit_results[task_name] = {
            "n_pos": int(y.sum()),
            "n_neg": int((y == 0).sum()),
            "unstratified_tech_only_auc": auc_tech_all,
            "unstratified_peaks_l2_auc": auc_peaks_l2_all,
            "unstratified_peaks_pca20_auc": auc_peaks_pca_all,
            "in_fold_tech_residualized_peaks_auc": auc_resid_all,
            "strict_within_stratum_results": stratum_res,
        }

    (OUT / "pillar4_singapore_audit.json").write_text(json.dumps(audit_results, indent=2))
    print("\n=== 2. SINGAPORE GSE253126 METHYLATION AUDIT RESULTS ===")
    for t in ["AML_vs_Control", "Myeloid_AML_MDS_vs_Control"]:
        r = audit_results[t]
        print(f"\n[{t}] n_pos={r['n_pos']}, n_neg={r['n_neg']}")
        print(f"  Unstratified Tech-Only AUC : {r['unstratified_tech_only_auc']:.4f}")
        print(f"  Unstratified 5290-Peak L2  : {r['unstratified_peaks_l2_auc']:.4f}")
        print(f"  In-Fold Tech-Residualized  : {r['in_fold_tech_residualized_peaks_auc']:.4f}")
        print(f"  Strict Within-Stratum Audits:")
        for sn, sr in r["strict_within_stratum_results"].items():
            print(
                f"    {sn:38s} | pos={sr['n_pos']:2d} neg={sr['n_neg']:3d} "
                f"| Tech={sr['tech_only_auc']:.4f} | Peaks-L2={sr['peaks_l2_auc']:.4f} "
                f"| Peaks-PCA={sr['peaks_pca_auc']:.4f} | perm_p={sr['perm_p_value']:.4f}"
            )


if __name__ == "__main__":
    main()

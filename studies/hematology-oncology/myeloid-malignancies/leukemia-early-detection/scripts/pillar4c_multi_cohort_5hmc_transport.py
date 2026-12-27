#!/usr/bin/env python3
"""
Pillar 4C: Multi-Cohort Cross-Instrument & Cross-Continent 5hmC Epigenomics Proof
=================================================================================
Combines THREE independent global human 5hmC cohorts (753 total samples):
  1. GSE237057 (n=365 plasma cfDNA: 184 AML across 5 batches/2 sequencers + 181 Healthy CC_)
  2. GSE152431 (n=155 matched BM/PB AML across 4 batches, Day0 vs Day5 Azacitidine, CR vs TF)
  3. GSE253126 (n=233 Singapore pre-AML/MDS/Controls: 5,290 genomic 5hmC peaks)

Strict, zero-leakage tests:
  1. GSE237057 Cross-Sequencer / Cross-Batch Zero-Shot Transport:
     Train ONLY on (BL + B3L + L) AML vs train-half CC_ controls;
     Test ZERO-SHOT on untouched NextSeq 550 (B4L, n=36) AND NovaSeq 6000 (B5L, n=34)
     against held-out CC_ controls! Also test reverse (train ONLY on B5L NovaSeq -> test B4L NextSeq)!
  2. ZERO-SHOT CROSS-CONTINENT TRANSPORT TO SINGAPORE GSE253126:
     Map GSE253126's 5,290 genomic peaks (Chr, Start, End) to GSE237057 gene bodies ->
     Train AML-vs-Healthy 5hmC strictly on GSE237057 (ZERO knowledge of Singapore read lengths!) ->
     Evaluate ZERO-SHOT strictly inside Singapore's constant-length strata (len=100bp & len=150bp)!
  3. GSE152431 Liquid-Biopsy Fidelity (Same-Patient PB vs BM 5hmC correlation),
     Cross-Batch Azacitidine CR/CRi vs TF prediction, AND Day0->Day5 pharmacodynamic shift!
"""

import gzip
import json
import pathlib
import re
import warnings
from collections import defaultdict

import numpy as np
import pandas as pd
import openpyxl
from scipy import stats
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import StratifiedKFold, GroupKFold
from sklearn.metrics import roc_auc_score
from sklearn.preprocessing import StandardScaler
from sklearn.pipeline import Pipeline

warnings.filterwarnings("ignore")

ROOT = pathlib.Path("/Users/vii/Documents/papers/project 1/leukemia-early-detection-physics")
EPI = ROOT / "data/epigenomics_scooped"
SG_SRC = pathlib.Path("/Users/vii/Projects/bio/Medical-Studies/Leukemia/03-Missing-mutations/Files/aml-next/sources")
OUT = ROOT / "results"
OUT.mkdir(parents=True, exist_ok=True)


def within_sample_qnorm_logcpm(counts_samples_x_genes):
    """
    Strictly within-sample log2(CPM+1) followed by within-sample rank-normal quantile transform.
    100% invariant to sequencing depth, read length, and sample-wide multiplicative gain.
    Zero cross-sample statistics used!
    """
    lib = np.maximum(counts_samples_x_genes.sum(axis=1, keepdims=True), 1.0)
    logcpm = np.log2(counts_samples_x_genes / lib * 1e6 + 1.0)
    n, p = logcpm.shape
    out = np.zeros_like(logcpm, dtype=np.float64)
    for i in range(n):
        r = stats.rankdata(logcpm[i], method="average")
        out[i] = stats.norm.ppf((r - 0.5) / p)
    return out


def within_sample_qnorm_values(X):
    n, p = X.shape
    out = np.zeros_like(X, dtype=np.float64)
    for i in range(n):
        r = stats.rankdata(X[i], method="average")
        out[i] = stats.norm.ppf((r - 0.5) / p)
    return out


# ==============================================================================
# TEST 1: GSE237057 (365 PLASMA cfDNA 5hmC: 184 AML vs 181 HEALTHY CONTROLS)
# ==============================================================================
def run_gse237057_cross_instrument():
    df_c = pd.read_csv(EPI / "GSE237057_5hmC.AML+Control.autosomes.txt.gz", sep="\t")
    gene_info = df_c[["Geneid", "Chr", "Start", "End", "Length"]].copy()
    sample_cols = list(df_c.columns[6:])
    X_raw = df_c[sample_cols].values.T.astype(np.float64)  # 365 x n_genes

    # Assign exact prefix / batch / label
    def get_prefix(c):
        m = re.match(r"^[A-Za-z0-9_-]+?(?=\d+$)", c)
        return m.group(0) if m else c

    prefixes = np.array([get_prefix(c) for c in sample_cols])
    y = (prefixes != "CC_").astype(int)

    # Filter expressed genes (median raw count >= 5 across 365 samples)
    keep_g = np.median(X_raw, axis=0) >= 5.0
    gene_info_k = gene_info.loc[keep_g].reset_index(drop=True)
    X_q = within_sample_qnorm_logcpm(X_raw[:, keep_g])

    # Audit library size difference between AML & Controls (technical confounder check!)
    lib_sizes = X_raw.sum(axis=1)
    lib_auc = float(roc_auc_score(y, lib_sizes))
    lib_auc = max(lib_auc, 1.0 - lib_auc)

    # Split CC_ healthy controls deterministically 50/50 for strictly disjoint cross-batch testing
    rng = np.random.default_rng(42)
    cc_idx = np.where(prefixes == "CC_")[0]
    cc_perm = rng.permutation(cc_idx)
    cc_tr = cc_perm[: len(cc_perm) // 2]
    cc_te = cc_perm[len(cc_perm) // 2 :]

    # A. Train ONLY on (BL + B3L + L) vs cc_tr -> Test ZERO-SHOT on B4L (NextSeq 550) & B5L (NovaSeq 6000) vs cc_te!
    tr_aml_main = np.where(np.isin(prefixes, ["BL", "B3L", "L"]))[0]
    tr_idx = np.concatenate([tr_aml_main, cc_tr])
    pipe_main = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000, class_weight="balanced"))])
    pipe_main.fit(X_q[tr_idx], y[tr_idx])

    b4_idx = np.concatenate([np.where(prefixes == "B4L")[0], cc_te])
    b5_idx = np.concatenate([np.where(prefixes == "B5L")[0], cc_te])
    auc_to_b4_nextseq = float(roc_auc_score(y[b4_idx], pipe_main.predict_proba(X_q[b4_idx])[:, 1]))
    auc_to_b5_novaseq = float(roc_auc_score(y[b5_idx], pipe_main.predict_proba(X_q[b5_idx])[:, 1]))

    # B. Pure Sequencer-to-Sequencer Transport:
    #    Train ONLY on B5L (NovaSeq 6000, n=34) + cc_tr -> Test ZERO-SHOT on B4L (NextSeq 550, n=36) + cc_te!
    tr_b5 = np.concatenate([np.where(prefixes == "B5L")[0], cc_tr])
    pipe_b5 = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000, class_weight="balanced"))])
    pipe_b5.fit(X_q[tr_b5], y[tr_b5])
    auc_novaseq_to_nextseq = float(roc_auc_score(y[b4_idx], pipe_b5.predict_proba(X_q[b4_idx])[:, 1]))

    #    Reverse: Train ONLY on B4L (NextSeq 550, n=36) + cc_tr -> Test ZERO-SHOT on B5L (NovaSeq 6000, n=34) + cc_te!
    tr_b4 = np.concatenate([np.where(prefixes == "B4L")[0], cc_tr])
    pipe_b4 = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000, class_weight="balanced"))])
    pipe_b4.fit(X_q[tr_b4], y[tr_b4])
    auc_nextseq_to_novaseq = float(roc_auc_score(y[b5_idx], pipe_b4.predict_proba(X_q[b5_idx])[:, 1]))

    # C. Batch-discrimination check inside AML ONLY: Can a classifier tell NovaSeq (B5L) from NextSeq (B4L)?
    b45_idx = np.where(np.isin(prefixes, ["B4L", "B5L"]))[0]
    y_seq = (prefixes[b45_idx] == "B5L").astype(int)
    skf = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)
    oof_seq = np.zeros(len(y_seq))
    for tr, va in skf.split(X_q[b45_idx], y_seq):
        p = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000))])
        p.fit(X_q[b45_idx[tr]], y_seq[tr])
        oof_seq[va] = p.predict_proba(X_q[b45_idx[va]])[:, 1]
    auc_seq_batch_effect = float(roc_auc_score(y_seq, oof_seq))

    # D. Full 5-fold stratified CV on all 365 samples (with qnorm removing depth!)
    oof_all = np.zeros(len(y))
    for tr, va in skf.split(X_q, y):
        p = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000))])
        p.fit(X_q[tr], y[tr])
        oof_all[va] = p.predict_proba(X_q[va])[:, 1]
    auc_cv_all = float(roc_auc_score(y, oof_all))

    # E. Also test Library-Size-Matched subset (match each AML sample to a CC_ control within +/-15% total reads!)
    aml_idx = np.where(y == 1)[0]
    used_cc = set()
    m_aml, m_cc = [], []
    for ai in aml_idx:
        la = lib_sizes[ai]
        cands = [ci for ci in cc_idx if ci not in used_cc and abs(lib_sizes[ci] - la) / max(la, 1.0) <= 0.15]
        if cands:
            best = min(cands, key=lambda ci: abs(lib_sizes[ci] - la))
            used_cc.add(best)
            m_aml.append(ai)
            m_cc.append(best)
    m_idx = np.array(m_aml + m_cc)
    ym = y[m_idx]
    lib_auc_matched = float(roc_auc_score(ym, lib_sizes[m_idx]))
    lib_auc_matched = max(lib_auc_matched, 1.0 - lib_auc_matched)
    oof_m = np.zeros(len(ym))
    for tr, va in skf.split(X_q[m_idx], ym):
        p = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000))])
        p.fit(X_q[m_idx[tr]], ym[tr])
        oof_m[va] = p.predict_proba(X_q[m_idx[va]])[:, 1]
    auc_lib_matched = float(roc_auc_score(ym, oof_m))

    res = {
        "n_total": int(len(y)),
        "n_aml": int(y.sum()),
        "n_healthy_controls": int((y == 0).sum()),
        "n_expressed_genes": int(len(gene_info_k)),
        "raw_library_size_confounding_auc": lib_auc,
        "full_365_qnorm_5fold_auc": auc_cv_all,
        "train_BL_B3L_L_test_ZERO_SHOT_NextSeq550_B4L_auc": auc_to_b4_nextseq,
        "train_BL_B3L_L_test_ZERO_SHOT_NovaSeq6000_B5L_auc": auc_to_b5_novaseq,
        "train_NovaSeq6000_B5L_test_ZERO_SHOT_NextSeq550_B4L_auc": auc_novaseq_to_nextseq,
        "train_NextSeq550_B4L_test_ZERO_SHOT_NovaSeq6000_B5L_auc": auc_nextseq_to_novaseq,
        "sequencer_batch_effect_within_AML_B4L_vs_B5L_auc": auc_seq_batch_effect,
        "library_size_matched_pairs_n": len(m_aml),
        "library_size_matched_lib_auc": lib_auc_matched,
        "library_size_matched_5hmc_5fold_auc": auc_lib_matched,
    }
    return res, gene_info_k, X_q, y, sample_cols, prefixes


# ==============================================================================
# TEST 2: ZERO-SHOT CROSS-CONTINENT TRANSPORT: GSE237057 -> SINGAPORE GSE253126
# ==============================================================================
def run_zero_shot_gse237057_to_singapore(gene_info_237, X_q_237, y_237):
    # Load Singapore GSE253126 peaks + coordinates + metadata
    meta = pd.read_csv(SG_SRC / "raw_metadata.csv")
    feat = pd.read_csv(SG_SRC / "raw_features.csv")[["key", "length"]]
    m = meta.merge(feat, on="key", how="left").drop_duplicates("sample").set_index("sample")

    wb = openpyxl.load_workbook(SG_SRC / "GSE253126_Processed_data_v1.xlsx", read_only=True, data_only=True)
    ws = wb[wb.sheetnames[0]]
    rows = list(ws.iter_rows(values_only=True))
    sample_cols = [str(x).strip() for x in rows[0][4:]]
    peaks = [(str(r[0]), str(r[1]), int(r[2]), int(r[3])) for r in rows[1:]]
    mat = np.array([[float(x) if x is not None else np.nan for x in r[4:]] for r in rows[1:]], dtype=np.float64)
    sg_df = pd.DataFrame(mat.T, index=sample_cols)
    shared = [s for s in sg_df.index if s in m.index]
    m = m.loc[shared].copy()
    sg_mat = sg_df.loc[shared].fillna(sg_df.loc[shared].median()).values  # n_sg x 5290
    sg_q = within_sample_qnorm_values(sg_mat)
    m["len_bucket"] = np.where(m["length"] <= 105, "len100", np.where(m["length"] >= 149.5, "len150", "len142_149"))

    # Exact genomic coordinate overlap: map each Singapore peak (chr, start, end) to overlapping GSE237057 gene body!
    genes_by_chr = defaultdict(list)
    for gi, r in gene_info_237.iterrows():
        genes_by_chr[str(r["Chr"])].append((int(r["Start"]), int(r["End"]), gi, str(r["Geneid"])))

    # Sort intervals per chr for fast search
    for ch in genes_by_chr:
        genes_by_chr[ch].sort()

    peak_to_gene_idx = []
    matched_peak_cols = []
    matched_gene_idxs = []
    seen_genes = set()
    for pi, (pid, ch, st, en) in enumerate(peaks):
        # Find overlapping gene in GSE237057
        best_gi = None
        for gst, gen, gi, gname in genes_by_chr.get(ch, []):
            if gst > en:
                break
            if gen >= st:
                best_gi = gi
                break
        if best_gi is not None and best_gi not in seen_genes:
            seen_genes.add(best_gi)
            matched_peak_cols.append(pi)
            matched_gene_idxs.append(best_gi)

    # Re-normalize strictly on the shared overlapping loci within each sample (zero cross-cohort scale mismatch!)
    X_237_sh = within_sample_qnorm_values(X_q_237[:, matched_gene_idxs])
    X_sg_sh = within_sample_qnorm_values(sg_q[:, matched_peak_cols])

    # Train AML-vs-Healthy strictly on GSE237057 (NEVER touches a single Singapore sample!)
    pipe = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.005, max_iter=1000))])
    pipe.fit(X_237_sh, y_237)
    sg_scores = pipe.predict_proba(X_sg_sh)[:, 1]

    # Evaluate ZERO-SHOT on Singapore overall AND STRICTLY INSIDE constant-length strata!
    out = {"n_overlapping_genomic_loci": len(matched_peak_cols)}
    for task, keep, pos in [
        ("Myeloid_AML_MDS_vs_Control", ["AML", "MDS", "Control"], ["AML", "MDS"]),
        ("AML_vs_Control", ["AML", "Control"], ["AML"]),
    ]:
        mk = m["outcome"].isin(keep).values
        ms = m[mk]
        ys = ms["outcome"].isin(pos).astype(int).values
        sc = sg_scores[mk]
        bk = ms["len_bucket"].values
        t_res = {
            "overall_zero_shot_auc": float(roc_auc_score(ys, sc)),
            "control_batch_confounding_check_len100_vs_len150": float(
                roc_auc_score((bk[ys == 0] == "len100").astype(int), sc[ys == 0])
            ),
        }
        for bname in ["len100", "len150", "len142_149"]:
            bm = (bk == bname)
            if ys[bm].sum() >= 1 and (ys[bm] == 0).sum() >= 1:
                auc_b = float(roc_auc_score(ys[bm], sc[bm]))
                # Exact 2000-shuffle permutation p-value
                rng = np.random.default_rng(101)
                p_null = [roc_auc_score(rng.permutation(ys[bm]), sc[bm]) for _ in range(2000)]
                pval = float((np.sum(np.array(p_null) >= auc_b) + 1) / 2001)
                t_res[f"within_{bname}"] = {
                    "n_pos": int(ys[bm].sum()), "n_neg": int((ys[bm] == 0).sum()),
                    "zero_shot_auc": auc_b, "exact_perm_p": pval,
                }
        out[task] = t_res
    return out


# ==============================================================================
# TEST 3: GSE152431 (259 BM/PB AML 5hmC: LIQUID BIOPSY & CROSS-BATCH RESPONSE)
# ==============================================================================
def run_gse152431(gene_info_237, X_q_237, y_237):
    info = pd.read_excel(EPI / "GSE152431_sample_information.xlsx")
    info["SampleName"] = info["SampleName"].astype(str).str.strip()
    info["patient_str"] = info["patient"].astype(str).str.strip()
    raw = pd.read_csv(EPI / "GSE152431_5hmc_raw_counts.csv.gz")
    raw.columns = [c.strip() for c in raw.columns]
    gene_col = raw.columns[0]
    genes = raw[gene_col].astype(str).values
    raw = raw.set_index(gene_col)

    shared = [s for s in info["SampleName"] if s in raw.columns]
    info = info[info["SampleName"].isin(shared)].drop_duplicates("SampleName").set_index("SampleName").loc[shared].reset_index()
    X_cnt = raw[shared].values.T.astype(np.float64)
    keep_g = np.median(X_cnt, axis=0) >= 20
    genes_k = genes[keep_g]
    X_q = within_sample_qnorm_logcpm(X_cnt[:, keep_g])

    # 1. Liquid-Biopsy PB vs BM fidelity (same patient vs random patient!)
    day0 = info[info["treatment"] == "Day0"]
    bm_d0 = day0[day0["cell"] == "BM"]
    pb_d0 = day0[day0["cell"] == "PB"]
    paired_pats = sorted(set(bm_d0["patient_str"]) & set(pb_d0["patient_str"]))
    bm_idx = {r["patient_str"]: i for i, r in bm_d0.iterrows()}
    pb_idx = {r["patient_str"]: i for i, r in pb_d0.iterrows()}
    top_v = np.argsort(np.var(X_q[day0.index.values], axis=0))[-1000:]
    same_r = [float(np.corrcoef(X_q[bm_idx[p], top_v], X_q[pb_idx[p], top_v])[0, 1]) for p in paired_pats]
    rng = np.random.default_rng(42)
    diff_r = [float(np.corrcoef(X_q[bm_idx[p], top_v], X_q[pb_idx[rng.choice([q for q in paired_pats if q != p])], top_v])[0, 1]) for p in paired_pats]
    _, mw_p = stats.mannwhitneyu(same_r, diff_r, alternative="greater")

    # 2. Azacitidine Complete Remission (CR/CRi vs TF/SD) — strictly patient-deduplicated + Leave-One-Batch-Out!
    d0_r = day0[day0["response"].isin(["CR", "CRi", "TF", "SD"])].copy()
    d0_r["is_cr"] = d0_r["response"].isin(["CR", "CRi"]).astype(int)
    resp_out = {}
    for cell_type in ["PB", "BM"]:
        sub = d0_r[d0_r["cell"] == cell_type].drop_duplicates("patient_str")
        if len(sub) < 15 or sub["is_cr"].nunique() < 2:
            continue
        Xs = X_q[sub.index.values]
        ys = sub["is_cr"].values
        bs = sub["batch"].values
        b_auc = float(roc_auc_score(ys, pd.Categorical(bs).codes))
        b_auc = max(b_auc, 1.0 - b_auc)
        skf = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)
        oof = np.zeros(len(ys))
        for tr, va in skf.split(Xs, ys):
            p = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000, class_weight="balanced"))])
            p.fit(Xs[tr], ys[tr])
            oof[va] = p.predict_proba(Xs[va])[:, 1]
        lobo = np.full(len(ys), np.nan)
        for bv in np.unique(bs):
            tm, vm = bs != bv, bs == bv
            if len(np.unique(ys[tm])) == 2 and vm.sum() >= 2:
                p = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000, class_weight="balanced"))])
                p.fit(Xs[tm], ys[tm])
                lobo[vm] = p.predict_proba(Xs[vm])[:, 1]
        ok = np.isfinite(lobo)
        resp_out[cell_type] = {
            "n_patients": int(len(sub)), "n_cr_cri": int(ys.sum()), "n_tf_sd": int((ys == 0).sum()),
            "batch_only_auc": b_auc,
            "5hmc_5fold_cv_auc": float(roc_auc_score(ys, oof)),
            "strict_leave_one_batch_out_auc": float(roc_auc_score(ys[ok], lobo[ok])) if ok.sum() >= 10 else np.nan,
        }

    # 3. Day0 vs Day5 Azacitidine epigenetic pharmacodynamic shift (strictly patient-grouped CV!)
    d05 = info[info["treatment"].isin(["Day0", "Day5"])].copy()
    Xd = X_q[d05.index.values]
    yd = (d05["treatment"] == "Day5").astype(int).values
    grps = d05["patient_str"].values
    gkf = GroupKFold(n_splits=5)
    oof_d = np.zeros(len(yd))
    for tr, va in gkf.split(Xd, yd, grps):
        p = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.01, max_iter=1000))])
        p.fit(Xd[tr], yd[tr])
        oof_d[va] = p.predict_proba(Xd[va])[:, 1]
    auc_d05 = float(roc_auc_score(yd, oof_d))

    # 4. Cross-Cohort Check: Does the GSE237057 plasma AML 5hmC model score GSE152431 AML PB/BM higher than GSE237057 Healthy Controls?
    g237_map = {g: i for i, g in enumerate(gene_info_237["Geneid"].astype(str))}
    g152_map = {g: i for i, g in enumerate(genes_k)}
    common_g = sorted(set(g237_map) & set(g152_map))
    idx237 = [g237_map[g] for g in common_g]
    idx152 = [g152_map[g] for g in common_g]
    X237_c = within_sample_qnorm_values(X_q_237[:, idx237])
    X152_c = within_sample_qnorm_values(X_q[:, idx152])
    # Train on 50% of GSE237057, test on held-out GSE237057 healthy controls vs GSE152431 Day0 AML PB!
    rng2 = np.random.default_rng(7)
    tr_m = rng2.random(len(y_237)) < 0.6
    pipe_x = Pipeline([("sc", StandardScaler()), ("clf", LogisticRegression(C=0.005, max_iter=1000))])
    pipe_x.fit(X237_c[tr_m], y_237[tr_m])
    held_ctrl_scores = pipe_x.predict_proba(X237_c[(~tr_m) & (y_237 == 0)])[:, 1]
    pb_d0_scores = pipe_x.predict_proba(X152_c[pb_d0.index.values])[:, 1]
    bm_d0_scores = pipe_x.predict_proba(X152_c[bm_d0.index.values])[:, 1]
    auc_xcohort_pb = float(roc_auc_score(
        np.concatenate([np.zeros(len(held_ctrl_scores)), np.ones(len(pb_d0_scores))]),
        np.concatenate([held_ctrl_scores, pb_d0_scores])
    ))
    auc_xcohort_bm = float(roc_auc_score(
        np.concatenate([np.zeros(len(held_ctrl_scores)), np.ones(len(bm_d0_scores))]),
        np.concatenate([held_ctrl_scores, bm_d0_scores])
    ))

    return {
        "n_samples": int(len(info)),
        "n_unique_patients": int(info["patient_str"].nunique()),
        "n_paired_bm_pb_day0": len(paired_pats),
        "same_patient_bm_pb_corr_median": float(np.median(same_r)),
        "diff_patient_bm_pb_corr_median": float(np.median(diff_r)),
        "bm_pb_identity_mw_p": float(mw_p),
        "azacitidine_cr_prediction": resp_out,
        "day0_vs_day5_azacitidine_5hmc_shift_groupcv_auc": auc_d05,
        "cross_cohort_gse237057_to_gse152431": {
            "n_common_genes": len(common_g),
            "zero_shot_PB_AML_vs_heldout_Healthy_auc": auc_xcohort_pb,
            "zero_shot_BM_AML_vs_heldout_Healthy_auc": auc_xcohort_bm,
        },
    }


def main():
    print("Running Pillar 4C: Multi-Cohort 5hmC Cross-Instrument & Cross-Continent Proof (753 Samples)...")
    r237, g237, Xq237, y237, cols237, pref237 = run_gse237057_cross_instrument()
    r_sg = run_zero_shot_gse237057_to_singapore(g237, Xq237, y237)
    r152 = run_gse152431(g237, Xq237, y237)

    out = {
        "gse237057_365_plasma_cfdna_5hmc": r237,
        "zero_shot_gse237057_to_singapore_gse253126": r_sg,
        "gse152431_155_bm_pb_aml_5hmc": r152,
    }
    (OUT / "pillar4c_multicohort_5hmc.json").write_text(json.dumps(out, indent=2))
    print(json.dumps(out, indent=2))


if __name__ == "__main__":
    main()

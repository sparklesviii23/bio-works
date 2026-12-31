#!/usr/bin/env python3
"""
Module 2: Live 4-Cohort Human Anti-PD-1 / ICI Solid-Tumor Audit (n = 243 biopsies,
3 solid cancer types: Melanoma, NSCLC, Urothelial Bladder).
Tests 6 strictly frozen a-priori biochemical modules (zero fitting to response labels!),
paired Pre->On adaptive remodeling in GSE91061 (Theorem 9), and PFS/TMB stratification
in GSE176307.

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module2_geo4_human_ici_cohorts.json
"""

import gzip
import io
import json
import math
import os
import re
import subprocess
import time
import numpy as np
import pandas as pd
from scipy.stats import mannwhitneyu, wilcoxon, spearmanr

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
GEO_CACHE = os.path.join(STUDY_DIR, ".cache_data", "geo")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module2_geo4_human_ici_cohorts.json")
os.makedirs(GEO_CACHE, exist_ok=True)
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)

# Strictly frozen a-priori biochemical modules (HGNC -> NCBI Entrez Gene ID)
GENE_ENTREZ = {
    "LDHA": "3939", "SLC16A3": "9123", "SLC2A1": "6513", "HK2": "3099", "PFKP": "5214", "GAPDH": "2597", "VEGFA": "7422",
    "IDO1": "3620", "TDO2": "6999", "KYNU": "8942", "AHR": "196",
    "ENTPD1": "953", "NT5E": "4907", "ADORA2A": "135",
    "TGFB1": "7040", "COL1A1": "1277", "COL3A1": "1281", "FAP": "2191", "POSTN": "10631", "ACTA2": "59",
    "TOX": "9760", "HAVCR2": "84868", "LAG3": "3902", "TIGIT": "201633",
    "TCF7": "6932", "SLAMF6": "114836", "CD8A": "925", "GZMB": "3002", "PRF1": "5551", "IFNG": "3458", "CXCL9": "4283", "CXCL10": "3627",
    "PDCD1": "5133", "CD274": "29126", "SLC16A1": "6566",
}

MODULES = {
    "Warburg_Lactate": ["LDHA", "SLC16A3", "SLC2A1", "HK2", "PFKP", "GAPDH", "VEGFA"],
    "Tryptophan_Kyn": ["IDO1", "TDO2", "KYNU", "AHR"],
    "Adenosine_Purinergic": ["ENTPD1", "NT5E", "ADORA2A"],
    "Stroma_TGFB": ["TGFB1", "COL1A1", "COL3A1", "FAP", "POSTN", "ACTA2"],
    "Exhaustion_TOX": ["TOX", "HAVCR2", "LAG3", "TIGIT"],
    "Tpex_Cytolytic": ["TCF7", "SLAMF6", "CD8A", "GZMB", "PRF1", "IFNG", "CXCL9", "CXCL10"],
    "PD1_PDL1_Baseline": ["PDCD1", "CD274"],
}


def _clean(obj):
    if isinstance(obj, (bool, np.bool_)):
        return bool(obj)
    if isinstance(obj, (int, np.integer)):
        return int(obj)
    if isinstance(obj, (float, np.floating)):
        v = float(obj)
        if not math.isfinite(v):
            raise ValueError(f"Non-finite float: {v}")
        return v
    if isinstance(obj, dict):
        return {str(k): _clean(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean(x) for x in obj]
    return obj


def _dl(url, dest, min_bytes=500):
    if os.path.exists(dest) and os.path.getsize(dest) >= min_bytes:
        return dest
    for attempt in range(4):
        r = subprocess.run(["curl", "-sfL", "--max-time", "90", url, "-o", dest], capture_output=True, text=True)
        if r.returncode == 0 and os.path.exists(dest) and os.path.getsize(dest) >= min_bytes:
            return dest
        time.sleep(2 ** attempt)
    raise RuntimeError(f"Failed downloading {url}")


def _parse_series_matrix(gz_path):
    raw = gzip.decompress(open(gz_path, "rb").read()).decode("latin1", errors="ignore")
    titles, gsm_ids = [], []
    chars = []
    for line in raw.splitlines():
        if line.startswith("!Sample_title"):
            titles = [p.strip('"') for p in line.split("\t")[1:]]
        elif line.startswith("!Sample_geo_accession"):
            gsm_ids = [p.strip('"') for p in line.split("\t")[1:]]
        elif line.startswith("!Sample_characteristics_ch1"):
            chars.append([p.strip('"') for p in line.split("\t")[1:]])
    rows = []
    for i in range(len(titles)):
        rec = {"title": titles[i], "gsm": gsm_ids[i] if i < len(gsm_ids) else ""}
        for crow in chars:
            if i < len(crow) and ":" in crow[i]:
                k, v = crow[i].split(":", 1)
                rec[k.strip().lower()] = v.strip()
        rows.append(rec)
    return pd.DataFrame(rows)


def _zscore_rows(df_log):
    # Standardize each gene across samples within cohort (Theorem 10 affine invariance)
    mu = df_log.mean(axis=1)
    sd = df_log.std(axis=1).replace(0.0, 1.0)
    return df_log.sub(mu, axis=0).div(sd, axis=0)


def _auroc_and_stats(scores, y_nonresp):
    # Positive class = Non-Responder (y_nonresp == 1)
    pos = np.asarray(scores[y_nonresp == 1], dtype=float)
    neg = np.asarray(scores[y_nonresp == 0], dtype=float)
    if len(pos) < 2 or len(neg) < 2:
        return None
    u, p_two = mannwhitneyu(pos, neg, alternative="two-sided")
    auc = float(u / (len(pos) * len(neg)))
    pooled_sd = math.sqrt(((len(pos) - 1) * np.var(pos, ddof=1) + (len(neg) - 1) * np.var(neg, ddof=1)) / max(1, len(pos) + len(neg) - 2))
    d = float((np.mean(pos) - np.mean(neg)) / pooled_sd) if pooled_sd > 1e-12 else 0.0
    return {
        "n_nonresponder": int(len(pos)),
        "n_responder": int(len(neg)),
        "auroc_predict_nonresp": auc,
        "mannwhitney_p_two_sided": float(p_two),
        "cohens_d_nonresp_minus_resp": d,
    }


def score_cohort(name, cancer, expr_log, meta, resp_col_fn, extra_fn=None):
    # expr_log: DataFrame indexed by HGNC symbol, columns = matched sample IDs
    genes_present = [g for g in GENE_ENTREZ if g in expr_log.index]
    sub = expr_log.loc[genes_present].copy()
    z = _zscore_rows(sub)

    mod_scores = {}
    for mname, gl in MODULES.items():
        gp = [g for g in gl if g in z.index]
        mod_scores[mname] = z.loc[gp].mean(axis=0).values if gp else np.zeros(z.shape[1])

    # Frozen zero-refit composite MERI resistance score (higher = colder / more resistant)
    meri = (mod_scores["Warburg_Lactate"] + mod_scores["Adenosine_Purinergic"] + mod_scores["Stroma_TGFB"]) / 3.0 - mod_scores["Tpex_Cytolytic"]
    cyto_neg = -mod_scores["Tpex_Cytolytic"]
    pd1_neg = -mod_scores["PD1_PDL1_Baseline"]
    y_nr = np.asarray(resp_col_fn(meta), dtype=int)

    valid = (y_nr == 0) | (y_nr == 1)
    y_v = y_nr[valid]
    mod_stats = {m: _auroc_and_stats(vals[valid], y_v) for m, vals in mod_scores.items()}
    comp_stats = {
        "MERI_frozen_resistance": _auroc_and_stats(meri[valid], y_v),
        "Neg_Tpex_Cytolytic": _auroc_and_stats(cyto_neg[valid], y_v),
        "Neg_PD1_PDL1": _auroc_and_stats(pd1_neg[valid], y_v),
    }

    # Check Theorem 9/3 signatures: IDO1 vs IFNG correlation & TDO2/(IDO1+TDO2) bypass fraction (linear scale)
    ido_ifng = None
    tdo_frac_med = None
    if "IDO1" in sub.index and "IFNG" in sub.index:
        rho, pv = spearmanr(sub.loc["IDO1"].values, sub.loc["IFNG"].values)
        ido_ifng = {"spearman_rho": float(rho), "p_value": float(pv)}
    if "IDO1" in sub.index and "TDO2" in sub.index:
        ido_lin = np.maximum(0.0, np.expm1(sub.loc["IDO1"].values * math.log(2.0)))
        tdo_lin = np.maximum(0.0, np.expm1(sub.loc["TDO2"].values * math.log(2.0)))
        frac = tdo_lin / np.maximum(1e-6, ido_lin + tdo_lin)
        tdo_frac_med = {
            "median_TDO2_fraction": float(np.median(frac)),
            "p25": float(np.percentile(frac, 25)),
            "p75": float(np.percentile(frac, 75)),
            "frac_samples_TDO2_gt_50pct": float(np.mean(frac > 0.50)),
        }

    out = {
        "cohort": name,
        "cancer_type": cancer,
        "n_samples_scored": int(valid.sum()),
        "n_nonresponders": int((y_v == 1).sum()),
        "n_responders": int((y_v == 0).sum()),
        "n_panel_genes_present": len(genes_present),
        "module_stats_nonresp": mod_stats,
        "composite_comparison": comp_stats,
        "IDO1_vs_IFNG_inducible_feedback": ido_ifng,
        "TDO2_parallel_bypass_fraction": tdo_frac_med,
    }
    if extra_fn is not None:
        out["extra"] = extra_fn(sub, mod_scores, meri, meta)
    return out


def run_gse78220():
    xlsx_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE78nnn/GSE78220/suppl/GSE78220_PatientFPKM.xlsx",
                 os.path.join(GEO_CACHE, "GSE78220_PatientFPKM.xlsx"), 50000)
    mat_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE78nnn/GSE78220/matrix/GSE78220_series_matrix.txt.gz",
                os.path.join(GEO_CACHE, "GSE78220_series_matrix.txt.gz"), 2000)
    df = pd.read_excel(xlsx_p)
    df = df.dropna(subset=[df.columns[0]])
    df[df.columns[0]] = df[df.columns[0]].astype(str).str.strip()
    df = df.groupby(df.columns[0]).mean(numeric_only=True)
    # Match baseline columns -> Pt#
    col_map = {c: c.split(".")[0] for c in df.columns}
    df_log = np.log2(np.maximum(0.0, df.rename(columns=col_map)) + 1.0)
    # Keep first if duplicate Pt
    df_log = df_log.loc[:, ~df_log.columns.duplicated()]
    meta = _parse_series_matrix(mat_p)
    common = [p for p in meta["title"] if p in df_log.columns]
    meta_c = meta.set_index("title").loc[common].reset_index()
    expr_c = df_log[common]

    def _resp(m):
        out = []
        for v in m["anti-pd-1 response"].astype(str):
            vl = v.lower()
            if "partial" in vl or "complete" in vl:
                out.append(0)
            elif "progressive" in vl:
                out.append(1)
            else:
                out.append(-1)
        return out

    return score_cohort("GSE78220", "Melanoma (Pembrolizumab)", expr_c, meta_c, _resp)


def run_gse91061():
    fpkm_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE91nnn/GSE91061/suppl/GSE91061_BMS038109Sample.hg19KnownGene.fpkm.csv.gz",
                 os.path.join(GEO_CACHE, "GSE91061_fpkm.csv.gz"), 50000)
    mat_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE91nnn/GSE91061/matrix/GSE91061_series_matrix.txt.gz",
                os.path.join(GEO_CACHE, "GSE91061_series_matrix.txt.gz"), 2000)
    df = pd.read_csv(fpkm_p, index_col=0)
    df.index = df.index.astype(str).str.strip()
    entrez_to_hgnc = {v: k for k, v in GENE_ENTREZ.items()}
    keep = [eid for eid in entrez_to_hgnc if eid in df.index]
    sub = df.loc[keep].copy()
    sub.index = [entrez_to_hgnc[e] for e in sub.index]
    expr_log = np.log2(np.maximum(0.0, sub) + 1.0)
    meta = _parse_series_matrix(mat_p)
    common = [t for t in meta["title"] if t in expr_log.columns]
    meta_c = meta.set_index("title").loc[common].reset_index()

    # Pre-treatment subset for prediction
    pre_mask = meta_c["visit (pre or on treatment)"].str.lower() == "pre"
    meta_pre = meta_c.loc[pre_mask].copy().reset_index(drop=True)
    expr_pre = expr_log[meta_pre["title"].tolist()]

    def _resp(m):
        out = []
        for v in m["response"].astype(str):
            vu = v.strip().upper()
            if vu in ("CR", "PR", "PRCR"):
                out.append(0)
            elif vu in ("PD", "SD"):
                out.append(1)
            else:
                out.append(-1)
        return out

    # Paired Pre -> On adaptive remodeling (Theorem 9!)
    def _paired_extra(sub_pre, mod_pre, meri_pre, m_pre):
        meta_c["pt"] = meta_c["title"].apply(lambda s: s.split("_")[0])
        meta_c["vis"] = meta_c["visit (pre or on treatment)"].str.lower()
        pre_map = dict(zip(meta_c.loc[meta_c["vis"] == "pre", "pt"], meta_c.loc[meta_c["vis"] == "pre", "title"]))
        on_map = dict(zip(meta_c.loc[meta_c["vis"] == "on", "pt"], meta_c.loc[meta_c["vis"] == "on", "title"]))
        pts = sorted(set(pre_map) & set(on_map))
        deltas = []
        for g in ["IFNG", "CXCL9", "IDO1", "TDO2", "PDCD1", "CD274", "TOX", "LDHA", "NT5E", "TGFB1", "CD8A"]:
            if g not in expr_log.index:
                continue
            v_pre = np.array([expr_log.loc[g, pre_map[p]] for p in pts])
            v_on = np.array([expr_log.loc[g, on_map[p]] for p in pts])
            diff = v_on - v_pre
            stat, pv = wilcoxon(diff) if np.any(diff != 0) else (0.0, 1.0)
            deltas.append({
                "gene": g,
                "n_pairs": len(pts),
                "median_delta_log2": float(np.median(diff)),
                "mean_delta_log2": float(np.mean(diff)),
                "wilcoxon_p": float(pv),
            })
        return {"n_paired_patients": len(pts), "paired_pre_to_on_remodeling": deltas}

    res = score_cohort("GSE91061", "Melanoma (Nivolumab, Pre)", expr_pre, meta_pre, _resp, extra_fn=_paired_extra)
    res["total_samples_incl_on_tx"] = int(len(common))
    return res


def run_gse126044():
    cnt_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE126nnn/GSE126044/suppl/GSE126044_counts.txt.gz",
                os.path.join(GEO_CACHE, "GSE126044_counts.txt.gz"), 20000)
    mat_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE126nnn/GSE126044/matrix/GSE126044_series_matrix.txt.gz",
                os.path.join(GEO_CACHE, "GSE126044_series_matrix.txt.gz"), 1500)
    df = pd.read_csv(cnt_p, sep="\t", index_col=0)
    df.index = df.index.astype(str).str.strip()
    lib_sizes = np.maximum(1.0, df.sum(axis=0).values)
    expr_log = np.log2(df.div(lib_sizes, axis=1) * 1e6 + 1.0)
    meta = _parse_series_matrix(mat_p)
    meta["sample_id"] = meta["title"].apply(lambda s: s.replace("RNA-seq_", "").strip())
    common = [s for s in meta["sample_id"] if s in expr_log.columns]
    meta_c = meta.set_index("sample_id").loc[common].reset_index()
    expr_c = expr_log[common]

    def _resp(m):
        return [0 if str(v).strip().lower() == "responder" else (1 if "non-responder" in str(v).strip().lower() else -1) for v in m["patient response"]]

    return score_cohort("GSE126044", "NSCLC (anti-PD-1)", expr_c, meta_c, _resp)


def run_gse176307():
    tpm_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE176nnn/GSE176307/suppl/GSE176307_salmon_tpm_gene.matrix.tsv.gz",
                os.path.join(GEO_CACHE, "GSE176307_tpm.tsv.gz"), 50000)
    key_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE176nnn/GSE176307/suppl/GSE176307_BACI_Omniseq_Sample_Name_Key_submitted_GEO_v2.csv.gz",
                os.path.join(GEO_CACHE, "GSE176307_key.csv.gz"), 500)
    mat_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE176nnn/GSE176307/matrix/GSE176307_series_matrix.txt.gz",
                os.path.join(GEO_CACHE, "GSE176307_series_matrix.txt.gz"), 2000)
    df = pd.read_csv(tpm_p, sep="\t", index_col=0)
    df.index = df.index.astype(str).str.strip()
    key = pd.read_csv(key_p)
    rs_to_baci = dict(zip(key.iloc[:, 1].astype(str).str.strip(), key.iloc[:, 0].astype(str).str.strip()))
    df = df.rename(columns=rs_to_baci)
    expr_log = np.log2(np.maximum(0.0, df) + 1.0)
    expr_log = expr_log.loc[:, ~expr_log.columns.duplicated()]
    meta = _parse_series_matrix(mat_p)
    meta["baci_id"] = meta["title"].apply(lambda s: s.replace("Patient sample ", "").strip())
    common = [b for b in meta["baci_id"] if b in expr_log.columns]
    meta_c = meta.set_index("baci_id").loc[common].reset_index()
    expr_c = expr_log[common]

    def _resp(m):
        out = []
        for v in m["io.response"].astype(str):
            vu = v.strip().upper()
            if vu in ("CR", "PR", "PRCR"):
                out.append(0)
            elif vu in ("PD", "SD"):
                out.append(1)
            else:
                out.append(-1)
        return out

    def _extra(sub, mods, meri, m):
        pfs = pd.to_numeric(m["pfs"], errors="coerce").values
        ok = np.isfinite(pfs)
        rho_m, p_m = spearmanr(meri[ok], pfs[ok])
        rho_c, p_c = spearmanr(mods["Tpex_Cytolytic"][ok], pfs[ok])
        tmb_hi = m["tmb.interpretation"].astype(str).str.lower().values == "high"
        tmb_lo = m["tmb.interpretation"].astype(str).str.lower().values == "low"
        u_tmb, p_tmb = mannwhitneyu(pfs[ok & tmb_hi], pfs[ok & tmb_lo], alternative="two-sided") if ((ok & tmb_hi).sum() > 2 and (ok & tmb_lo).sum() > 2) else (0.0, 1.0)
        return {
            "PFS_vs_MERI_spearman": {"n": int(ok.sum()), "rho": float(rho_m), "p": float(p_m)},
            "PFS_vs_Tpex_Cytolytic_spearman": {"n": int(ok.sum()), "rho": float(rho_c), "p": float(p_c)},
            "TMB_high_vs_low_median_PFS_days": {
                "n_high": int((ok & tmb_hi).sum()),
                "n_low": int((ok & tmb_lo).sum()),
                "median_high": float(np.median(pfs[ok & tmb_hi])) if (ok & tmb_hi).sum() > 0 else 0.0,
                "median_low": float(np.median(pfs[ok & tmb_lo])) if (ok & tmb_lo).sum() > 0 else 0.0,
                "mannwhitney_p": float(p_tmb),
            },
        }

    return score_cohort("GSE176307", "Urothelial Bladder (Atezolizumab/Pembro)", expr_c, meta_c, _resp, extra_fn=_extra)


def main():
    cohorts = [run_gse78220(), run_gse91061(), run_gse126044(), run_gse176307()]
    # Sample-size weighted pooled AUROC across the 4 independent pre-treatment cohorts
    total_n = sum(c["n_samples_scored"] for c in cohorts)
    pooled_comp = {}
    for k in ["MERI_frozen_resistance", "Neg_Tpex_Cytolytic", "Neg_PD1_PDL1"]:
        num = sum(c["n_samples_scored"] * c["composite_comparison"][k]["auroc_predict_nonresp"] for c in cohorts)
        pooled_comp[k] = float(num / total_n)

    pooled_mod = {}
    for m in MODULES:
        num = sum(c["n_samples_scored"] * c["module_stats_nonresp"][m]["auroc_predict_nonresp"] for c in cohorts)
        pooled_mod[m] = float(num / total_n)

    payload = {
        "module": "module2_geo4_human_ici_cohorts",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA]",
        "frozen_modules": MODULES,
        "n_cohorts": len(cohorts),
        "total_pretreatment_patients": total_n,
        "total_biopsies_incl_ontx": int(sum(c.get("total_samples_incl_on_tx", c["n_samples_scored"]) for c in cohorts)),
        "weighted_pooled_composite_auroc_nonresp": pooled_comp,
        "weighted_pooled_module_auroc_nonresp": pooled_mod,
        "cohorts": cohorts,
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)

    print(f"OK: Module 2 saved ({total_n} pre-tx patients, {payload['total_biopsies_incl_ontx']} total biopsies) -> {OUT_PATH}")
    print(f"  Pooled weighted AUROC (Non-Resp): MERI={pooled_comp['MERI_frozen_resistance']:.3f} | Neg_Cyto={pooled_comp['Neg_Tpex_Cytolytic']:.3f} | Neg_PD1/PDL1={pooled_comp['Neg_PD1_PDL1']:.3f}")
    for c in cohorts:
        cc = c["composite_comparison"]
        ido = c["IDO1_vs_IFNG_inducible_feedback"]
        tdo = c["TDO2_parallel_bypass_fraction"]
        print(f"  {c['cohort']} (n={c['n_samples_scored']}, NR={c['n_nonresponders']}/R={c['n_responders']}): MERI={cc['MERI_frozen_resistance']['auroc_predict_nonresp']:.3f} (p={cc['MERI_frozen_resistance']['mannwhitney_p_two_sided']:.3f}) | Neg_Cyto={cc['Neg_Tpex_Cytolytic']['auroc_predict_nonresp']:.3f} | IDO1-IFNG rho={ido['spearman_rho']:.2f} | TDO2 med_frac={tdo['median_TDO2_fraction']:.2f}")
        for m in ["Warburg_Lactate", "Stroma_TGFB", "Adenosine_Purinergic", "Tryptophan_Kyn", "Exhaustion_TOX", "Tpex_Cytolytic"]:
            st = c["module_stats_nonresp"][m]
            print(f"    {m:21s}: AUC={st['auroc_predict_nonresp']:.3f}, d={st['cohens_d_nonresp_minus_resp']:+.2f}, p={st['mannwhitney_p_two_sided']:.3f}")


if __name__ == "__main__":
    main()

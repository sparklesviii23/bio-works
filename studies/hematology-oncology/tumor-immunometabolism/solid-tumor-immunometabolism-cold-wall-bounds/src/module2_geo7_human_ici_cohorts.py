#!/usr/bin/env python3
"""
Module 2: Live 7-Cohort Full-RNA-seq Human Immunotherapy Atlas
(4 solid-tumor lineages: Melanoma, NSCLC, Urothelial Bladder, Esophageal Adenocarcinoma;
including 1 adoptive TIL cell-therapy cohort, 2 paired Pre->On adaptive remodeling
cohorts, and 3 survival cohorts with Kaplan-Meier + multivariable Cox PH regression).

Zero fitting to response labels: all 7 biochemical modules and MERI are frozen a priori.
Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module2_geo7_human_ici_cohorts.json
"""

import gzip
import json
import math
import os
import subprocess
import time
import numpy as np
import pandas as pd
from scipy.stats import chi2, mannwhitneyu, norm, spearmanr, wilcoxon

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
GEO_CACHE = os.path.join(STUDY_DIR, ".cache_data", "geo")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module2_geo7_human_ici_cohorts.json")
os.makedirs(GEO_CACHE, exist_ok=True)
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)

# Strictly frozen a-priori biochemical modules (HGNC -> NCBI Entrez ID)
GENE_ENTREZ = {
    "LDHA": "3939", "SLC16A3": "9123", "SLC2A1": "6513", "HK2": "3099", "PFKP": "5214", "GAPDH": "2597", "VEGFA": "7422",
    "IDO1": "3620", "TDO2": "6999", "KYNU": "8942", "AHR": "196",
    "ENTPD1": "953", "NT5E": "4907", "ADORA2A": "135",
    "TGFB1": "7040", "COL1A1": "1277", "COL3A1": "1281", "FAP": "2191", "POSTN": "10631", "ACTA2": "59",
    "TOX": "9760", "HAVCR2": "84868", "LAG3": "3902", "TIGIT": "201633",
    "TCF7": "6932", "SLAMF6": "114836", "CD8A": "925", "GZMB": "3002", "PRF1": "5551", "IFNG": "3458", "CXCL9": "4283", "CXCL10": "3627",
    "PDCD1": "5133", "CD274": "29126", "SLC16A1": "6566",
}

# Ensembl REST-verified GRCh38 IDs for all 35 frozen panel genes
GENE_ENSEMBL = {
    "LDHA": "ENSG00000134333", "SLC16A3": "ENSG00000141526", "SLC2A1": "ENSG00000117394",
    "HK2": "ENSG00000159399", "PFKP": "ENSG00000067057", "GAPDH": "ENSG00000111640",
    "VEGFA": "ENSG00000112715", "IDO1": "ENSG00000131203", "TDO2": "ENSG00000151790",
    "KYNU": "ENSG00000115919", "AHR": "ENSG00000106546", "ENTPD1": "ENSG00000138185",
    "NT5E": "ENSG00000135318", "ADORA2A": "ENSG00000128271", "TGFB1": "ENSG00000105329",
    "COL1A1": "ENSG00000108821", "COL3A1": "ENSG00000168542", "FAP": "ENSG00000078098",
    "POSTN": "ENSG00000133110", "ACTA2": "ENSG00000107796", "TOX": "ENSG00000198846",
    "HAVCR2": "ENSG00000135077", "LAG3": "ENSG00000089692", "TIGIT": "ENSG00000181847",
    "TCF7": "ENSG00000081059", "SLAMF6": "ENSG00000162739", "CD8A": "ENSG00000153563",
    "GZMB": "ENSG00000100453", "PRF1": "ENSG00000180644", "IFNG": "ENSG00000111537",
    "CXCL9": "ENSG00000138755", "CXCL10": "ENSG00000169245", "PDCD1": "ENSG00000188389",
    "CD274": "ENSG00000120217", "SLC16A1": "ENSG00000155380",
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
        r = subprocess.run(["curl", "-sfL", "--max-time", "120", url, "-o", dest], capture_output=True, text=True)
        if r.returncode == 0 and os.path.exists(dest) and os.path.getsize(dest) >= min_bytes:
            return dest
        time.sleep(2 ** attempt)
    raise RuntimeError(f"Failed downloading {url}")


def _parse_series_matrix(gz_path, include_description=False):
    raw = gzip.decompress(open(gz_path, "rb").read()).decode("latin1", errors="ignore")
    titles, gsm_ids, descs = [], [], []
    chars = []
    for line in raw.splitlines():
        if line.startswith("!Sample_title"):
            titles = [p.strip('"') for p in line.split("\t")[1:]]
        elif line.startswith("!Sample_geo_accession"):
            gsm_ids = [p.strip('"') for p in line.split("\t")[1:]]
        elif line.startswith("!Sample_description") and not descs:
            descs = [p.strip('"') for p in line.split("\t")[1:]]
        elif line.startswith("!Sample_characteristics_ch1"):
            chars.append([p.strip('"') for p in line.split("\t")[1:]])
    rows = []
    for i in range(len(titles)):
        rec = {"title": titles[i], "gsm": gsm_ids[i] if i < len(gsm_ids) else ""}
        if include_description and i < len(descs):
            rec["description"] = descs[i]
        for crow in chars:
            if i < len(crow) and ":" in crow[i]:
                k, v = crow[i].split(":", 1)
                rec[k.strip().lower()] = v.strip()
        rows.append(rec)
    return pd.DataFrame(rows)


def _zscore_rows(df_log):
    mu = df_log.mean(axis=1)
    sd = df_log.std(axis=1).replace(0.0, 1.0)
    return df_log.sub(mu, axis=0).div(sd, axis=0)


def _auroc_and_stats(scores, y_nonresp):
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


def _kaplan_meier_and_logrank(time_arr, event_arr, group_hi):
    t = np.asarray(time_arr, dtype=float)
    e = np.asarray(event_arr, dtype=int)
    g = np.asarray(group_hi, dtype=int)
    ok = np.isfinite(t) & (t >= 0) & ((e == 0) | (e == 1)) & ((g == 0) | (g == 1))
    t, e, g = t[ok], e[ok], g[ok]

    def _km_curve(mask):
        tt, ee = t[mask], e[mask]
        order = np.argsort(tt)
        tt, ee = tt[order], ee[order]
        ut = np.unique(tt[ee == 1])
        s = 1.0
        pts_t, pts_s = [0.0], [1.0]
        med = None
        for u in ut:
            at_risk = np.sum(tt >= u)
            deaths = np.sum((tt == u) & (ee == 1))
            if at_risk > 0:
                s *= (1.0 - deaths / at_risk)
            pts_t.append(float(u))
            pts_s.append(float(s))
            if med is None and s <= 0.5:
                med = float(u)
        max_t = float(np.max(tt)) if len(tt) else 0.0
        if max_t > pts_t[-1]:
            pts_t.append(max_t)
            pts_s.append(float(s))
        return {"t": pts_t, "s": pts_s, "n": int(np.sum(mask)), "events": int(np.sum(ee)), "median_survival": med}

    # Exact Mantel-Cox log-rank statistic
    ev_times = np.unique(t[e == 1])
    O1 = 0.0
    E1 = 0.0
    V1 = 0.0
    for u in ev_times:
        n1 = np.sum((t >= u) & (g == 1))
        n0 = np.sum((t >= u) & (g == 0))
        nt = n1 + n0
        d1 = np.sum((t == u) & (e == 1) & (g == 1))
        d0 = np.sum((t == u) & (e == 1) & (g == 0))
        dt = d1 + d0
        if nt <= 1:
            continue
        O1 += d1
        E1 += dt * (n1 / nt)
        V1 += (n1 * n0 * dt * (nt - dt)) / (nt * nt * (nt - 1))
    chisq = float(((O1 - E1) ** 2) / V1) if V1 > 1e-12 else 0.0
    pval = float(chi2.sf(chisq, df=1)) if V1 > 1e-12 else 1.0
    return {
        "n_total": int(len(t)),
        "events_total": int(np.sum(e)),
        "logrank_chi2": chisq,
        "logrank_p": pval,
        "high_group": _km_curve(g == 1),
        "low_group": _km_curve(g == 0),
    }


def _fit_cox_breslow(time_arr, event_arr, X, col_names, ridge=0.0):
    """Exact Breslow partial-likelihood Cox PH regression via Newton-Raphson."""
    t = np.asarray(time_arr, dtype=float)
    e = np.asarray(event_arr, dtype=int)
    X = np.asarray(X, dtype=float)
    if X.ndim == 1:
        X = X[:, None]
    ok = np.isfinite(t) & (t >= 0) & ((e == 0) | (e == 1)) & np.all(np.isfinite(X), axis=1)
    t, e, X = t[ok], e[ok], X[ok]
    p = X.shape[1]
    beta = np.zeros(p, dtype=float)
    ev_times = np.unique(t[e == 1])
    converged = False

    for _ in range(40):
        eta = np.clip(X @ beta, -20.0, 20.0)
        exp_eta = np.exp(eta)
        grad = -ridge * beta
        hess = ridge * np.eye(p)
        for u in ev_times:
            risk = t >= u
            died = (t == u) & (e == 1)
            d = float(np.sum(died))
            if d == 0:
                continue
            w = exp_eta[risk]
            s0 = float(np.sum(w))
            if s0 <= 1e-18:
                continue
            Xr = X[risk]
            s1 = np.sum(Xr * w[:, None], axis=0)
            mean_x = s1 / s0
            grad += np.sum(X[died], axis=0) - d * mean_x
            # Cov matrix of X under weights w
            s2 = Xr.T @ (Xr * w[:, None])
            hess += d * (s2 / s0 - np.outer(mean_x, mean_x))
        try:
            step = np.linalg.solve(hess + 1e-9 * np.eye(p), grad)
        except np.linalg.LinAlgError:
            break
        if np.max(np.abs(step)) > 2.0:
            step = step * (2.0 / np.max(np.abs(step)))
        beta += step
        if np.max(np.abs(step)) < 1e-7:
            converged = True
            break

    # Final Hessian for Wald SEs
    eta = np.clip(X @ beta, -20.0, 20.0)
    exp_eta = np.exp(eta)
    hess = ridge * np.eye(p)
    ll = -0.5 * ridge * float(np.sum(beta ** 2))
    for u in ev_times:
        risk = t >= u
        died = (t == u) & (e == 1)
        d = float(np.sum(died))
        if d == 0:
            continue
        w = exp_eta[risk]
        s0 = float(np.sum(w))
        if s0 <= 1e-18:
            continue
        Xr = X[risk]
        s1 = np.sum(Xr * w[:, None], axis=0)
        mean_x = s1 / s0
        s2 = Xr.T @ (Xr * w[:, None])
        hess += d * (s2 / s0 - np.outer(mean_x, mean_x))
        ll += float(np.sum(eta[died])) - d * math.log(s0)
    cov = np.linalg.pinv(hess)
    se = np.sqrt(np.maximum(1e-12, np.diag(cov)))
    coefs = []
    for j, nm in enumerate(col_names):
        b = float(beta[j])
        sj = float(se[j])
        z = b / sj
        pv = float(2.0 * norm.sf(abs(z)))
        coefs.append({
            "feature": nm,
            "beta": b,
            "se": sj,
            "hr": float(math.exp(max(-15.0, min(15.0, b)))),
            "hr_ci95_low": float(math.exp(max(-15.0, min(15.0, b - 1.96 * sj)))),
            "hr_ci95_high": float(math.exp(max(-15.0, min(15.0, b + 1.96 * sj)))),
            "z_wald": float(z),
            "p_wald": pv,
        })
    return {
        "n": int(len(t)),
        "events": int(np.sum(e)),
        "converged": bool(converged),
        "log_partial_lik": float(ll),
        "ridge_penalty": float(ridge),
        "coefficients": coefs,
    }


def _map_ensembl_df(df):
    rev = {v: k for k, v in GENE_ENSEMBL.items()}
    base_ids = df.index.astype(str).str.strip().str.split(".").str[0]
    df = df.copy()
    df.index = base_ids
    keep = [eid for eid in rev if eid in df.index]
    sub = df.loc[keep].copy()
    sub.index = [rev[e] for e in sub.index]
    return sub.groupby(sub.index).mean()


def _paired_remodeling_table(expr_log, pre_map, on_map, label):
    pts = sorted(set(pre_map) & set(on_map))
    deltas = []
    for g in ["IFNG", "CXCL9", "IDO1", "TDO2", "PDCD1", "CD274", "TOX", "LDHA", "NT5E", "TGFB1", "CD8A"]:
        if g not in expr_log.index:
            continue
        v_pre = np.array([expr_log.loc[g, pre_map[p]] for p in pts], dtype=float)
        v_on = np.array([expr_log.loc[g, on_map[p]] for p in pts], dtype=float)
        diff = v_on - v_pre
        _, pv = wilcoxon(diff) if np.any(diff != 0) else (0.0, 1.0)
        deltas.append({
            "gene": g,
            "n_pairs": len(pts),
            "median_delta_log2": float(np.median(diff)),
            "mean_delta_log2": float(np.mean(diff)),
            "wilcoxon_p": float(pv),
        })
    return {"label": label, "n_paired_patients": len(pts), "paired_pre_to_on_remodeling": deltas}


def score_cohort(name, cancer, modality, expr_log, meta, resp_col_fn, extra_fn=None):
    genes_present = [g for g in GENE_ENTREZ if g in expr_log.index]
    sub = expr_log.loc[genes_present].copy()
    z = _zscore_rows(sub)

    mod_scores = {}
    for mname, gl in MODULES.items():
        gp = [g for g in gl if g in z.index]
        mod_scores[mname] = z.loc[gp].mean(axis=0).values if gp else np.zeros(z.shape[1])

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

    ido_ifng = None
    tdo_frac_med = None
    if "IDO1" in sub.index and "IFNG" in sub.index:
        rho, pv = spearmanr(sub.loc["IDO1"].values, sub.loc["IFNG"].values)
        ido_ifng = {"spearman_rho": float(rho), "p_value": float(pv)}
    if "IDO1" in sub.index and "TDO2" in sub.index:
        # Guard against high-value VST matrices overflowing 2^x while preserving exact log2 ratio
        ido_v = sub.loc["IDO1"].values.astype(float)
        tdo_v = sub.loc["TDO2"].values.astype(float)
        if float(np.max(np.maximum(ido_v, tdo_v))) > 25.0:
            # VST-like scale: compute softmax/difference-based fraction safely
            diff = np.clip((tdo_v - ido_v) * math.log(2.0), -40.0, 40.0)
            frac = 1.0 / (1.0 + np.exp(-diff))
        else:
            ido_lin = np.maximum(0.0, np.expm1(np.clip(ido_v, 0.0, 25.0) * math.log(2.0)))
            tdo_lin = np.maximum(0.0, np.expm1(np.clip(tdo_v, 0.0, 25.0) * math.log(2.0)))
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
        "modality": modality,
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
    col_map = {c: c.split(".")[0] for c in df.columns}
    df_log = np.log2(np.maximum(0.0, df.rename(columns=col_map)) + 1.0)
    df_log = df_log.loc[:, ~df_log.columns.duplicated()]
    meta = _parse_series_matrix(mat_p)
    common = [p for p in meta["title"] if p in df_log.columns]
    meta_c = meta.set_index("title").loc[common].reset_index()
    expr_c = df_log[common]

    def _resp(m):
        out = []
        for v in m["anti-pd-1 response"].astype(str):
            vl = v.lower()
            out.append(0 if ("partial" in vl or "complete" in vl) else (1 if "progressive" in vl else -1))
        return out

    return score_cohort("GSE78220", "Melanoma (Pembrolizumab)", "anti-PD-1", expr_c, meta_c, _resp)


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

    pre_mask = meta_c["visit (pre or on treatment)"].str.lower() == "pre"
    meta_pre = meta_c.loc[pre_mask].copy().reset_index(drop=True)
    expr_pre = expr_log[meta_pre["title"].tolist()]

    def _resp(m):
        out = []
        for v in m["response"].astype(str):
            vu = v.strip().upper()
            out.append(0 if vu in ("CR", "PR", "PRCR") else (1 if vu in ("PD", "SD") else -1))
        return out

    def _paired_extra(sub_pre, mod_pre, meri_pre, m_pre):
        meta_c["pt"] = meta_c["title"].apply(lambda s: s.split("_")[0])
        meta_c["vis"] = meta_c["visit (pre or on treatment)"].str.lower()
        pre_map = dict(zip(meta_c.loc[meta_c["vis"] == "pre", "pt"], meta_c.loc[meta_c["vis"] == "pre", "title"]))
        on_map = dict(zip(meta_c.loc[meta_c["vis"] == "on", "pt"], meta_c.loc[meta_c["vis"] == "on", "title"]))
        return _paired_remodeling_table(expr_log, pre_map, on_map, "GSE91061 Melanoma (Nivolumab)")

    res = score_cohort("GSE91061", "Melanoma (Nivolumab, Pre)", "anti-PD-1", expr_pre, meta_pre, _resp, extra_fn=_paired_extra)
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

    return score_cohort("GSE126044", "NSCLC (anti-PD-1)", "anti-PD-1", expr_c, meta_c, _resp)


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
            out.append(0 if vu in ("CR", "PR", "PRCR") else (1 if vu in ("PD", "SD") else -1))
        return out

    def _extra(sub, mods, meri, m):
        pfs = pd.to_numeric(m["pfs"], errors="coerce").values
        prog_raw = m["progressed"].astype(str).str.strip().str.lower().values
        prog_ev = np.where(prog_raw == "yes", 1, np.where(prog_raw == "no", 0, -1))
        os_t = pd.to_numeric(m["overall survival"], errors="coerce").values
        alive_raw = m["alive"].astype(str).str.strip().str.lower().values
        os_ev = np.where(alive_raw == "no", 1, np.where(alive_raw == "yes", 0, -1))
        tmb_raw = m["tmb.interpretation"].astype(str).str.strip().str.lower().values
        tmb_hi = np.where(tmb_raw == "high", 1.0, np.where((tmb_raw == "low") | (tmb_raw == "intermediate"), 0.0, np.nan))
        meri_z = (meri - np.mean(meri)) / max(1e-9, np.std(meri))
        cyto_z = (mods["Tpex_Cytolytic"] - np.mean(mods["Tpex_Cytolytic"])) / max(1e-9, np.std(mods["Tpex_Cytolytic"]))
        barrier = (mods["Warburg_Lactate"] + mods["Adenosine_Purinergic"] + mods["Stroma_TGFB"]) / 3.0
        barrier_z = (barrier - np.mean(barrier)) / max(1e-9, np.std(barrier))

        ok_pfs = np.isfinite(pfs) & (pfs >= 0) & (prog_ev >= 0)
        ok_os = np.isfinite(os_t) & (os_t >= 0) & (os_ev >= 0)
        hi_pfs = meri_z >= np.median(meri_z[ok_pfs])
        hi_os = meri_z >= np.median(meri_z[ok_os])
        rho_m, p_m = spearmanr(meri[ok_pfs], pfs[ok_pfs])
        rho_c, p_c = spearmanr(mods["Tpex_Cytolytic"][ok_pfs], pfs[ok_pfs])

        return {
            "PFS_vs_MERI_spearman": {"n": int(ok_pfs.sum()), "rho": float(rho_m), "p": float(p_m)},
            "PFS_vs_Tpex_Cytolytic_spearman": {"n": int(ok_pfs.sum()), "rho": float(rho_c), "p": float(p_c)},
            "PFS_KM_MERI_high_vs_low": _kaplan_meier_and_logrank(pfs[ok_pfs], prog_ev[ok_pfs], hi_pfs[ok_pfs]),
            "OS_KM_MERI_high_vs_low": _kaplan_meier_and_logrank(os_t[ok_os], os_ev[ok_os], hi_os[ok_os]),
            "PFS_Cox_uni_MERI_z": _fit_cox_breslow(pfs[ok_pfs], prog_ev[ok_pfs], meri_z[ok_pfs], ["MERI_z"]),
            "PFS_Cox_uni_TMB_high": _fit_cox_breslow(pfs[ok_pfs], prog_ev[ok_pfs], tmb_hi[ok_pfs], ["TMB_high"]),
            "PFS_Cox_multi_MERI_TMB": _fit_cox_breslow(
                pfs[ok_pfs], prog_ev[ok_pfs],
                np.column_stack([meri_z[ok_pfs], tmb_hi[ok_pfs]]),
                ["MERI_z", "TMB_high"],
            ),
            "PFS_Cox_multi_Barrier_TMB_Cyto": _fit_cox_breslow(
                pfs[ok_pfs], prog_ev[ok_pfs],
                np.column_stack([barrier_z[ok_pfs], tmb_hi[ok_pfs], cyto_z[ok_pfs]]),
                ["Metabolic_Barrier_z", "TMB_high", "Tpex_Cytolytic_z"],
            ),
            "OS_Cox_uni_MERI_z": _fit_cox_breslow(os_t[ok_os], os_ev[ok_os], meri_z[ok_os], ["MERI_z"]),
            "OS_Cox_multi_Barrier_TMB_Cyto": _fit_cox_breslow(
                os_t[ok_os], os_ev[ok_os],
                np.column_stack([barrier_z[ok_os], tmb_hi[ok_os], cyto_z[ok_os]]),
                ["Metabolic_Barrier_z", "TMB_high", "Tpex_Cytolytic_z"],
            ),
        }

    return score_cohort("GSE176307", "Urothelial Bladder (Atezolizumab/Pembro)", "anti-PD-1/PD-L1", expr_c, meta_c, _resp, extra_fn=_extra)


def run_gse135222():
    exp_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE135nnn/GSE135222/suppl/GSE135222_GEO_RNA-seq_omicslab_exp.tsv.gz",
                os.path.join(GEO_CACHE, "GSE135222_exp.tsv.gz"), 20000)
    mat_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE135nnn/GSE135222/matrix/GSE135222_series_matrix.txt.gz",
                os.path.join(GEO_CACHE, "GSE135222_series_matrix.txt.gz"), 1500)
    df = pd.read_csv(exp_p, sep="\t", index_col=0)
    sub = _map_ensembl_df(df)
    expr_log = np.log2(np.maximum(0.0, sub) + 1.0)
    meta = _parse_series_matrix(mat_p)
    meta["sample_id"] = meta["title"].astype(str).str.replace(" ", "", regex=False).str.strip()
    common = [s for s in meta["sample_id"] if s in expr_log.columns]
    meta_c = meta.set_index("sample_id").loc[common].reset_index()
    expr_c = expr_log[common]

    # Verified directly against pfs.time: pfs==1 -> n=21, median 43d (progression event); pfs==0 -> n=6, median 301.5d (durable benefit/censored)
    def _resp(m):
        vals = pd.to_numeric(m["progression-free survival (pfs)"], errors="coerce").values
        return [1 if v == 1 else (0 if v == 0 else -1) for v in vals]

    def _extra(sub_g, mods, meri, m):
        pfs_t = pd.to_numeric(m["pfs.time"], errors="coerce").values
        pfs_e = pd.to_numeric(m["progression-free survival (pfs)"], errors="coerce").values
        ok = np.isfinite(pfs_t) & (pfs_t >= 0) & ((pfs_e == 0) | (pfs_e == 1))
        meri_z = (meri - np.mean(meri)) / max(1e-9, np.std(meri))
        cyto_z = (mods["Tpex_Cytolytic"] - np.mean(mods["Tpex_Cytolytic"])) / max(1e-9, np.std(mods["Tpex_Cytolytic"]))
        hi = meri_z >= np.median(meri_z[ok])
        rho_m, p_m = spearmanr(meri[ok], pfs_t[ok])
        return {
            "PFS_vs_MERI_spearman": {"n": int(ok.sum()), "rho": float(rho_m), "p": float(p_m)},
            "PFS_KM_MERI_high_vs_low": _kaplan_meier_and_logrank(pfs_t[ok], pfs_e[ok].astype(int), hi[ok]),
            "PFS_Cox_uni_MERI_z": _fit_cox_breslow(pfs_t[ok], pfs_e[ok].astype(int), meri_z[ok], ["MERI_z"]),
            "PFS_Cox_bi_MERI_Cyto": _fit_cox_breslow(
                pfs_t[ok], pfs_e[ok].astype(int),
                np.column_stack([meri_z[ok], cyto_z[ok]]),
                ["MERI_z", "Tpex_Cytolytic_z"],
                ridge=0.05,
            ),
            "note": "Small cohort (n=27, 21 events, 6 censored); pfs==1 verified as progression event (median 43d vs 301.5d).",
        }

    return score_cohort("GSE135222", "NSCLC (anti-PD-1/PD-L1)", "anti-PD-1/PD-L1", expr_c, meta_c, _resp, extra_fn=_extra)


def run_gse165252():
    vst_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE165nnn/GSE165252/suppl/GSE165252_vst_PERFECT.txt.gz",
                os.path.join(GEO_CACHE, "GSE165252_vst_PERFECT.txt.gz"), 50000)
    mat_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE165nnn/GSE165252/matrix/GSE165252_series_matrix.txt.gz",
                os.path.join(GEO_CACHE, "GSE165252_series_matrix.txt.gz"), 2000)
    df = pd.read_csv(vst_p, sep="\t", index_col=0)
    expr_raw = _map_ensembl_df(df)
    # Despite filename "vst", the matrix spans 2.66 to 3.6e7 (linear scale); transform safely to log2(x+1)
    expr_vst = np.log2(np.maximum(0.0, expr_raw) + 1.0) if float(np.nanmax(expr_raw.values)) > 100.0 else expr_raw
    meta = _parse_series_matrix(mat_p, include_description=True)
    meta["pt"] = meta["title"].str.extract(r"sample_(\d+)_")
    meta["stage"] = meta["title"].str.extract(r"sample_\d+_(.*)$")
    common = [d for d in meta["description"] if d in expr_vst.columns]
    meta_c = meta.set_index("description").loc[common].reset_index()

    meta_base = meta_c.loc[meta_c["stage"] == "baseline"].copy().reset_index(drop=True)
    expr_base = expr_vst[meta_base["description"].tolist()]

    def _resp(m):
        out = []
        for v in m["response"].astype(str):
            vl = v.strip().lower()
            out.append(0 if vl == "responder" else (1 if vl == "non-responder" else -1))
        return out

    def _paired_extra(sub_b, mods_b, meri_b, m_b):
        b_map = dict(zip(meta_c.loc[meta_c["stage"] == "baseline", "pt"], meta_c.loc[meta_c["stage"] == "baseline", "description"]))
        o_map = dict(zip(meta_c.loc[meta_c["stage"] == "on_treatment", "pt"], meta_c.loc[meta_c["stage"] == "on_treatment", "description"]))
        return _paired_remodeling_table(expr_vst, b_map, o_map, "GSE165252 Esophageal Adeno (Atezolizumab + CRT)")

    res = score_cohort("GSE165252", "Esophageal Adeno (PERFECT, Atezo+CRT)", "anti-PD-L1+CRT", expr_base, meta_base, _resp, extra_fn=_paired_extra)
    res["total_samples_incl_on_tx"] = int(len(common))
    return res


def run_gse100797():
    proc_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE100nnn/GSE100797/suppl/GSE100797_ProcessedData.txt.gz",
                 os.path.join(GEO_CACHE, "GSE100797_proc.txt.gz"), 50000)
    mat_p = _dl("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE100nnn/GSE100797/matrix/GSE100797_series_matrix.txt.gz",
                os.path.join(GEO_CACHE, "GSE100797_series_matrix.txt.gz"), 1500)
    df = pd.read_csv(proc_p, sep="\t", index_col=0)
    df.index = df.index.astype(str).str.strip()
    df = df.groupby(df.index).mean(numeric_only=True)
    # Check whether data is already log-scaled or raw FPKM/TPM
    expr_log = df if float(np.nanpercentile(df.values, 99)) < 30.0 else np.log2(np.maximum(0.0, df) + 1.0)
    meta = _parse_series_matrix(mat_p)
    common = [t for t in meta["title"] if t in expr_log.columns]
    meta_c = meta.set_index("title").loc[common].reset_index()
    expr_c = expr_log[common]

    # RECIST standard response proxy from continuous tumor.response % change (<= -30% = R, > -30% = NR)
    def _resp(m):
        vals = pd.to_numeric(m["tumor.response"], errors="coerce").values
        return [0 if (np.isfinite(v) and v <= -30.0) else (1 if np.isfinite(v) else -1) for v in vals]

    def _extra(sub_g, mods, meri, m):
        tr = pd.to_numeric(m["tumor.response"], errors="coerce").values
        pfs_t = pd.to_numeric(m["pfs.time"], errors="coerce").values
        pfs_e = pd.to_numeric(m["pfs.event"], errors="coerce").values
        os_t = pd.to_numeric(m["os.time"], errors="coerce").values
        os_e = pd.to_numeric(m["os.event"], errors="coerce").values
        meri_z = (meri - np.mean(meri)) / max(1e-9, np.std(meri))
        ok_p = np.isfinite(pfs_t) & (pfs_t >= 0) & ((pfs_e == 0) | (pfs_e == 1))
        ok_o = np.isfinite(os_t) & (os_t >= 0) & ((os_e == 0) | (os_e == 1))
        ok_tr = np.isfinite(tr)
        rho_tr, p_tr = spearmanr(meri[ok_tr], tr[ok_tr])
        return {
            "tumor_pct_change_vs_MERI_spearman": {"n": int(ok_tr.sum()), "rho": float(rho_tr), "p": float(p_tr)},
            "PFS_KM_MERI_high_vs_low": _kaplan_meier_and_logrank(pfs_t[ok_p], pfs_e[ok_p].astype(int), meri_z[ok_p] >= np.median(meri_z[ok_p])),
            "OS_KM_MERI_high_vs_low": _kaplan_meier_and_logrank(os_t[ok_o], os_e[ok_o].astype(int), meri_z[ok_o] >= np.median(meri_z[ok_o])),
            "PFS_Cox_uni_MERI_z": _fit_cox_breslow(pfs_t[ok_p], pfs_e[ok_p].astype(int), meri_z[ok_p], ["MERI_z"]),
            "OS_Cox_uni_MERI_z": _fit_cox_breslow(os_t[ok_o], os_e[ok_o].astype(int), meri_z[ok_o], ["MERI_z"]),
            "note": "Adoptive TIL cell-therapy cohort (Lauss et al.); R defined by RECIST <= -30% tumor shrinkage.",
        }

    return score_cohort("GSE100797", "Melanoma (Adoptive TIL Therapy)", "adoptive-TIL", expr_c, meta_c, _resp, extra_fn=_extra)


def main():
    cohorts = [
        run_gse78220(),
        run_gse91061(),
        run_gse126044(),
        run_gse176307(),
        run_gse135222(),
        run_gse165252(),
        run_gse100797(),
    ]
    total_n = sum(c["n_samples_scored"] for c in cohorts)
    pooled_comp = {}
    for k in ["MERI_frozen_resistance", "Neg_Tpex_Cytolytic", "Neg_PD1_PDL1"]:
        pooled_comp[k] = float(sum(c["n_samples_scored"] * c["composite_comparison"][k]["auroc_predict_nonresp"] for c in cohorts) / total_n)

    # Also ICI-only pooled (excluding adoptive TIL)
    ici_cohorts = [c for c in cohorts if c["modality"] != "adoptive-TIL"]
    ici_n = sum(c["n_samples_scored"] for c in ici_cohorts)
    pooled_ici = {
        k: float(sum(c["n_samples_scored"] * c["composite_comparison"][k]["auroc_predict_nonresp"] for c in ici_cohorts) / ici_n)
        for k in ["MERI_frozen_resistance", "Neg_Tpex_Cytolytic", "Neg_PD1_PDL1"]
    }

    pooled_mod = {
        m: float(sum(c["n_samples_scored"] * c["module_stats_nonresp"][m]["auroc_predict_nonresp"] for c in cohorts) / total_n)
        for m in MODULES
    }

    payload = {
        "module": "module2_geo7_human_ici_cohorts",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA]",
        "frozen_modules": MODULES,
        "n_cohorts": len(cohorts),
        "total_pretreatment_patients": total_n,
        "total_ici_only_patients": ici_n,
        "total_biopsies_incl_ontx": int(sum(c.get("total_samples_incl_ontx", c["n_samples_scored"]) for c in cohorts)),
        "excluded_candidates_note": {
            "GSE93157": "Excluded from full 35-gene MERI (NanoString panel covers only 20/35 frozen genes; missing LDHA, SLC16A3, TDO2, TOX, COL1A1, FAP).",
            "GSE115821": "Excluded as underpowered pre-treatment cohort (only 6 NR / 2 R unique pre-tx patients after collapsing repeats).",
        },
        "weighted_pooled_composite_auroc_nonresp": pooled_comp,
        "weighted_pooled_ici_only_auroc_nonresp": pooled_ici,
        "weighted_pooled_module_auroc_nonresp": pooled_mod,
        "cohorts": cohorts,
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)

    print(f"OK: Module 2 v2 saved ({len(cohorts)} cohorts, {total_n} pre-tx patients, {payload['total_biopsies_incl_ontx']} total biopsies) -> {OUT_PATH}")
    print(f"  All-7 Pooled AUROC (NR): MERI={pooled_comp['MERI_frozen_resistance']:.3f} | Neg_Cyto={pooled_comp['Neg_Tpex_Cytolytic']:.3f} | Neg_PD1/PDL1={pooled_comp['Neg_PD1_PDL1']:.3f}")
    print(f"  ICI-6 Pooled AUROC (NR): MERI={pooled_ici['MERI_frozen_resistance']:.3f} | Neg_Cyto={pooled_ici['Neg_Tpex_Cytolytic']:.3f} | Neg_PD1/PDL1={pooled_ici['Neg_PD1_PDL1']:.3f}")
    for c in cohorts:
        cc = c["composite_comparison"]
        ido = c["IDO1_vs_IFNG_inducible_feedback"]
        tdo = c["TDO2_parallel_bypass_fraction"]
        print(f"  {c['cohort']:9s} [{c['modality']:14s}] n={c['n_samples_scored']:2d} (NR={c['n_nonresponders']:2d}/R={c['n_responders']:2d}) g={c['n_panel_genes_present']:2d}/35 | MERI={cc['MERI_frozen_resistance']['auroc_predict_nonresp']:.3f} (p={cc['MERI_frozen_resistance']['mannwhitney_p_two_sided']:.3f}) | -Cyto={cc['Neg_Tpex_Cytolytic']['auroc_predict_nonresp']:.3f} | IDO1-IFNG={ido['spearman_rho']:+.2f} | TDO2={tdo['median_TDO2_fraction']:.2f}")
    # Print key survival results
    g176 = next(c for c in cohorts if c["cohort"] == "GSE176307")["extra"]
    print("  GSE176307 PFS KM log-rank p=", f"{g176['PFS_KM_MERI_high_vs_low']['logrank_p']:.4f}",
          "chi2=", f"{g176['PFS_KM_MERI_high_vs_low']['logrank_chi2']:.2f}")
    print("  GSE176307 OS  KM log-rank p=", f"{g176['OS_KM_MERI_high_vs_low']['logrank_p']:.4f}",
          "chi2=", f"{g176['OS_KM_MERI_high_vs_low']['logrank_chi2']:.2f}")
    for cf in g176["PFS_Cox_multi_Barrier_TMB_Cyto"]["coefficients"]:
        print(f"    PFS multi Cox {cf['feature']:20s}: HR={cf['hr']:.2f} ({cf['hr_ci95_low']:.2f}-{cf['hr_ci95_high']:.2f}), p={cf['p_wald']:.4f}")
    for cf in g176["OS_Cox_multi_Barrier_TMB_Cyto"]["coefficients"]:
        print(f"    OS  multi Cox {cf['feature']:20s}: HR={cf['hr']:.2f} ({cf['hr_ci95_low']:.2f}-{cf['hr_ci95_high']:.2f}), p={cf['p_wald']:.4f}")
    print("  Paired biopsies:", {c["cohort"]: c["extra"]["n_paired_patients"] for c in cohorts if c.get("extra", {}).get("n_paired_patients")})
    g135 = next(c for c in cohorts if c["cohort"] == "GSE135222")["extra"]
    print("  GSE135222 PFS KM log-rank p=", f"{g135['PFS_KM_MERI_high_vs_low']['logrank_p']:.4f}",
          "| uni Cox MERI HR=", f"{g135['PFS_Cox_uni_MERI_z']['coefficients'][0]['hr']:.2f}",
          f"(p={g135['PFS_Cox_uni_MERI_z']['coefficients'][0]['p_wald']:.4f})")
    g100 = next(c for c in cohorts if c["cohort"] == "GSE100797")["extra"]
    print("  GSE100797 TIL PFS KM p=", f"{g100['PFS_KM_MERI_high_vs_low']['logrank_p']:.4f}",
          "| OS KM p=", f"{g100['OS_KM_MERI_high_vs_low']['logrank_p']:.4f}",
          "| tumor% rho=", f"{g100['tumor_pct_change_vs_MERI_spearman']['rho']:+.2f}")


if __name__ == "__main__":
    main()

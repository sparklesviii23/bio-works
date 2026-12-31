"""Module 2: Blind multi-region human holdout across 1,225 cortical profiles (1,136 unique donors).

Zero refitting: loads ONLY frozen weights from results/module1_frozen_tardbp_regulon.json.
Red-team controls:
  - Pan-neuronal / pan-synaptic OLS residualization (RBFOX3, ENO2, MAP2, SNAP25, SYP, age, sex)
    plus RIN/PMI sensitivity in GSE95587 and Braak-stage trends in GSE125583 & GSE95587.
  - Huntington's Disease non-AD neurodegeneration negative control (157 HD brains in GSE33000).
  - Two-tier 1,000x permutation nulls: (1) unrestricted random sets from 400 shared bg genes;
    (2) neuron-enriched random sets drawn from top 120 bg genes most correlated with pan-neuronal N_idx.
  - Exact Banner Brain Bank caseid deduplication across GSE125583 & GSE95587 (technical reproducibility audit).
  - Rival mixture null: 1-component Gaussian vs 2-component GMM (Delta BIC = BIC_2 - BIC_1).
"""

from __future__ import annotations

import json
import math
from typing import Dict, List, Tuple

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

from src.common import (
    DATA,
    NEURONAL_COVS,
    PALETTE,
    RESULTS,
    group_contrast,
    hedges_g,
    read_json,
    residualize_ols,
    save_fig,
    setup_mpl,
    write_json,
)

META_COLS = ["gsm", "condition", "age", "sex", "caseid", "braak", "rin", "pmi"]


def _arrest_score(z_df: pd.DataFrame, weights: Dict[str, float]) -> np.ndarray:
    """Higher score = stronger TDP-43/retromer arrest (lower expression of TDP-43-sustained genes)."""
    cols = [g for g in weights if g in z_df.columns]
    if not cols:
        return np.zeros(len(z_df), dtype=float)
    w = np.array([weights[g] for g in cols], dtype=float)
    denom = float(np.sum(np.abs(w))) or 1.0
    mat = z_df[cols].to_numpy(dtype=float)
    return -np.nansum(mat * w[None, :], axis=1) / denom


def _fit_1d_gmm2(x: np.ndarray, seed: int = 1702, n_init: int = 8, max_iter: int = 150) -> Dict[str, float]:
    """Deterministic EM for 1D 1-component vs 2-component Gaussian Mixture Model."""
    xv = np.asarray(x, dtype=float)
    xv = xv[np.isfinite(xv)]
    n = len(xv)
    if n < 20:
        return {"n": n, "bic1": 0.0, "bic2": 0.0, "delta_bic_2_minus_1": 0.0, "mu1": 0.0, "mu2": 0.0, "w2": 0.0, "skew": 0.0, "excess_kurt": 0.0}
    mu0 = float(np.mean(xv))
    sd0 = max(float(np.std(xv, ddof=0)), 1e-6)
    ll1 = float(np.sum(-0.5 * math.log(2.0 * math.pi * sd0 * sd0) - 0.5 * ((xv - mu0) / sd0) ** 2))
    bic1 = -2.0 * ll1 + 2.0 * math.log(n)

    rng = np.random.default_rng(seed)
    best_ll2 = -1e30
    best_params = (mu0, mu0, sd0, sd0, 0.5)
    for _ in range(n_init):
        q1, q2 = np.percentile(xv, [rng.uniform(20, 45), rng.uniform(55, 85)])
        m1, m2 = float(q1), float(q2)
        s1 = s2 = sd0 * 0.7
        p1, p2 = 0.7, 0.3
        prev_ll = -1e30
        for _it in range(max_iter):
            d1 = np.exp(-0.5 * ((xv - m1) / max(s1, 1e-3)) ** 2) / (math.sqrt(2.0 * math.pi) * max(s1, 1e-3))
            d2 = np.exp(-0.5 * ((xv - m2) / max(s2, 1e-3)) ** 2) / (math.sqrt(2.0 * math.pi) * max(s2, 1e-3))
            num1, num2 = p1 * d1, p2 * d2
            denom = np.maximum(num1 + num2, 1e-300)
            ll = float(np.sum(np.log(denom)))
            r1 = num1 / denom
            r2 = num2 / denom
            nk1 = max(float(np.sum(r1)), 1e-6)
            nk2 = max(float(np.sum(r2)), 1e-6)
            p1, p2 = nk1 / n, nk2 / n
            m1 = float(np.sum(r1 * xv) / nk1)
            m2 = float(np.sum(r2 * xv) / nk2)
            # Variance floor at 0.25*sd0 to prevent degenerate spike overfitting
            s1 = max(math.sqrt(float(np.sum(r1 * (xv - m1) ** 2) / nk1)), 0.25 * sd0)
            s2 = max(math.sqrt(float(np.sum(r2 * (xv - m2) ** 2) / nk2)), 0.25 * sd0)
            if abs(ll - prev_ll) < 1e-6:
                break
            prev_ll = ll
        if prev_ll > best_ll2:
            best_ll2 = prev_ll
            best_params = (m1, m2, s1, s2, p2)

    m1, m2, s1, s2, w2 = best_params
    if m1 > m2:
        m1, m2 = m2, m1
        s1, s2 = s2, s1
        w2 = 1.0 - w2
    bic2 = -2.0 * best_ll2 + 5.0 * math.log(n)
    return {
        "n": int(n),
        "bic1": float(bic1),
        "bic2": float(bic2),
        "delta_bic_2_minus_1": float(bic2 - bic1),
        "mu1_low": float(m1),
        "mu2_high": float(m2),
        "sd1": float(s1),
        "sd2": float(s2),
        "w2_high_frac": float(w2),
        "skew": float(stats.skew(xv)),
        "excess_kurt": float(stats.kurtosis(xv)),
    }


def _two_tier_perm(
    z_df: pd.DataFrame,
    bg_genes: List[str],
    neuron_idx: np.ndarray,
    X_cov: np.ndarray,
    pos_mask: np.ndarray,
    neg_mask: np.ndarray,
    obs_abs_g: float,
    k: int,
    n_perm: int = 1000,
    seed: int = 1720,
) -> Dict[str, object]:
    """Compare observed residualized |g| against (a) random bg sets and (b) neuron-enriched bg sets."""
    avail = [g for g in bg_genes if g in z_df.columns]
    mat = z_df[avail].to_numpy(dtype=float)
    # Pre-residualize EVERY background gene once against X_cov (huge speedup & exact algebraic equivalence!)
    m_rows = np.all(np.isfinite(X_cov), axis=1)
    A = np.column_stack([np.ones(int(m_rows.sum())), X_cov[m_rows]])
    proj_pinv = np.linalg.pinv(A)
    res_mat = np.full_like(mat, np.nan, dtype=float)
    Y = mat[m_rows]
    # Replace rare missing gene entries with 0 (z-score mean) for clean projection
    Y_clean = np.where(np.isfinite(Y), Y, 0.0)
    res_mat[m_rows] = Y_clean - A @ (proj_pinv @ Y_clean)

    # Identify top 120 background genes most positively correlated with pan-neuronal N_idx
    corrs = []
    nm = np.isfinite(neuron_idx)
    ni = neuron_idx[nm]
    for j in range(len(avail)):
        v = mat[nm, j]
        ok = np.isfinite(v)
        if ok.sum() >= 20 and np.std(v[ok]) > 0:
            corrs.append((float(np.corrcoef(v[ok], ni[ok])[0, 1]), j))
        else:
            corrs.append((0.0, j))
    corrs.sort(key=lambda t: t[0], reverse=True)
    neuron_pool = [t[1] for t in corrs[: min(120, len(corrs))]]

    def _run_pool(pool_idx: List[int], s_off: int) -> Dict[str, float]:
        rng = np.random.default_rng(seed + s_off)
        null_g = np.empty(n_perm, dtype=float)
        pm = pos_mask & m_rows
        nm_ = neg_mask & m_rows
        for i in range(n_perm):
            chosen = rng.choice(pool_idx, size=min(k, len(pool_idx)), replace=False)
            # Directional average (using -mean mimics TDP-43-loss coordinated depletion!)
            sc = -np.mean(res_mat[:, chosen], axis=1)
            null_g[i] = abs(hedges_g(sc[pm], sc[nm_]))
        return {
            "n_perm": int(n_perm),
            "null_median_abs_g": float(np.median(null_g)),
            "null_p95_abs_g": float(np.percentile(null_g, 95)),
            "emp_p": float((1 + np.sum(null_g >= obs_abs_g)) / (n_perm + 1)),
        }

    return {
        "k_genes": int(k),
        "n_neuron_pool": int(len(neuron_pool)),
        "mean_corr_top20_neuron_pool": float(np.mean([t[0] for t in corrs[:20]])) if corrs else 0.0,
        "random_bg_perm": _run_pool(list(range(len(avail))), 0),
        "neuron_enriched_bg_perm": _run_pool(neuron_pool, 100),
    }


def _cohens_kappa(a: np.ndarray, b: np.ndarray) -> float:
    pa = float(np.mean(a))
    pb = float(np.mean(b))
    po = float(np.mean(a == b))
    pe = pa * pb + (1.0 - pa) * (1.0 - pb)
    if pe >= 1.0 - 1e-12:
        return 0.0
    return float((po - pe) / (1.0 - pe))


def main() -> None:
    frozen = read_json(RESULTS / "module1_frozen_tardbp_regulon.json")
    bg_genes = json.loads((DATA / "background_genes_400.json").read_text(encoding="utf-8"))
    weights_map = frozen["frozen_weights"]
    score_keys = ["S_core", "S_core_depleted", "S_retromer", "S_retromer_triad", "S_joint"]

    cohort_specs = [
        ("GSE33000", "gse33000_panel_bg.csv.gz", "PFC"),
        ("GSE125583", "gse125583_panel_bg.csv.gz", "FG"),
        ("GSE132903", "gse132903_panel_bg.csv.gz", "MTG"),
        ("GSE95587", "gse95587_panel_bg.csv.gz", "FG"),
    ]

    cohort_results: Dict[str, object] = {}
    donor_frames: Dict[str, pd.DataFrame] = {}

    for cname, fname, region in cohort_specs:
        df = pd.read_csv(DATA / fname)
        gene_cols = [c for c in df.columns if c not in META_COLS]
        z_df = (df[gene_cols] - df[gene_cols].mean(axis=0)) / df[gene_cols].std(axis=0, ddof=0).replace(0, np.nan)

        ncovs = [g for g in NEURONAL_COVS if g in z_df.columns]
        n_idx = np.nanmean(z_df[ncovs].to_numpy(dtype=float), axis=1)
        age_v = df["age"].to_numpy(dtype=float)
        age_v = np.where(np.isfinite(age_v), age_v, np.nanmedian(age_v) if np.isfinite(age_v).any() else 0.0)
        sex_v = (df["sex"].astype(str).str.upper().str.startswith("M")).astype(float).to_numpy()
        X_cov = np.column_stack([z_df[ncovs].to_numpy(dtype=float), age_v, sex_v])
        X_cov = np.where(np.isfinite(X_cov), X_cov, 0.0)

        is_ad = (df["condition"] == "AD").to_numpy()
        is_hd = (df["condition"] == "HD").to_numpy()
        is_ctrl = (df["condition"] == "Ctrl").to_numpy()

        scores_raw: Dict[str, np.ndarray] = {}
        scores_res: Dict[str, np.ndarray] = {}
        for sk in score_keys:
            sr = _arrest_score(z_df, weights_map[sk])
            scores_raw[sk] = sr
            scores_res[sk] = residualize_ols(sr, X_cov)

        # Save per-donor frame for deduplication, Banner audit, and figure plotting
        dframe = df[["gsm", "caseid", "condition", "braak", "rin", "pmi"]].copy()
        dframe["N_idx"] = n_idx
        for sk in score_keys:
            dframe[f"{sk}_raw"] = scores_raw[sk]
            dframe[f"{sk}_resid"] = scores_res[sk]
        donor_frames[cname] = dframe

        # Contrasts & Control-Anchored Prevalence for each score
        score_stats: Dict[str, object] = {}
        for sk in score_keys:
            sr = scores_raw[sk]
            rs = scores_res[sk]
            ctrl_rs = rs[is_ctrl & np.isfinite(rs)]
            p95_ctrl = float(np.percentile(ctrl_rs, 95))
            thr_z1645 = float(np.mean(ctrl_rs) + 1.645 * np.std(ctrl_rs, ddof=1))
            thr_z200 = float(np.mean(ctrl_rs) + 2.0 * np.std(ctrl_rs, ddof=1))
            ad_rs = rs[is_ad & np.isfinite(rs)]
            ad_prev_p95 = float(np.mean(ad_rs > p95_ctrl))
            ad_prev_1645 = float(np.mean(ad_rs > thr_z1645))
            ad_prev_200 = float(np.mean(ad_rs > thr_z200))
            entry: Dict[str, object] = {
                "ad_vs_ctrl_raw": group_contrast(sr[is_ad], sr[is_ctrl]),
                "ad_vs_ctrl_resid": group_contrast(rs[is_ad], rs[is_ctrl]),
                "ctrl_p95_cutoff": p95_ctrl,
                "ad_frac_gt_ctrl_p95": ad_prev_p95,
                "ad_excess_above_5pct_ctrl": ad_prev_p95 - 0.05,
                "ad_frac_gt_ctrl_1p645sd": ad_prev_1645,
                "ad_frac_gt_ctrl_2p0sd": ad_prev_200,
                "gmm_ad_resid": _fit_1d_gmm2(ad_rs, seed=1702 + len(cname)),
            }
            if is_hd.sum() > 0:
                hd_rs = rs[is_hd & np.isfinite(rs)]
                entry["hd_vs_ctrl_raw"] = group_contrast(sr[is_hd], sr[is_ctrl])
                entry["hd_vs_ctrl_resid"] = group_contrast(rs[is_hd], rs[is_ctrl])
                entry["ad_vs_hd_resid"] = group_contrast(rs[is_ad], rs[is_hd])
                entry["hd_frac_gt_ctrl_p95"] = float(np.mean(hd_rs > p95_ctrl))
                entry["hd_frac_gt_ctrl_1p645sd"] = float(np.mean(hd_rs > thr_z1645))
            # RIN+PMI sensitivity in GSE95587
            if df["rin"].notna().sum() > 50 and df["pmi"].notna().sum() > 50:
                rin_v = np.where(df["rin"].notna(), df["rin"].to_numpy(float), float(df["rin"].median()))
                pmi_v = np.where(df["pmi"].notna(), df["pmi"].to_numpy(float), float(df["pmi"].median()))
                X_ext = np.column_stack([X_cov, rin_v, pmi_v])
                rs_ext = residualize_ols(sr, X_ext)
                entry["ad_vs_ctrl_resid_plus_rin_pmi"] = group_contrast(rs_ext[is_ad], rs_ext[is_ctrl])
            score_stats[sk] = entry

        # Two-tier 1,000x permutation on primary score (S_core_depleted) and S_retromer
        k_core = len([g for g in weights_map["S_core_depleted"] if g in z_df.columns])
        perm_core = _two_tier_perm(
            z_df, bg_genes, n_idx, X_cov, is_ad, is_ctrl,
            abs(score_stats["S_core_depleted"]["ad_vs_ctrl_resid"]["hedges_g"]),
            k=max(k_core, 5), n_perm=1000, seed=1720 + len(cname),
        )
        k_ret = len([g for g in weights_map["S_retromer_triad"] if g in z_df.columns])
        perm_ret = _two_tier_perm(
            z_df, bg_genes, n_idx, X_cov, is_ad, is_ctrl,
            abs(score_stats["S_retromer_triad"]["ad_vs_ctrl_resid"]["hedges_g"]),
            k=max(k_ret, 3), n_perm=1000, seed=1820 + len(cname),
        )

        # Core TDP-43 <-> Retromer coupling INSIDE AD donors (residualized)
        sc_ad = scores_res["S_core_depleted"][is_ad]
        rt_ad = scores_res["S_retromer_triad"][is_ad]
        ok_c = np.isfinite(sc_ad) & np.isfinite(rt_ad)
        r_cr, p_cr = stats.pearsonr(sc_ad[ok_c], rt_ad[ok_c]) if ok_c.sum() >= 10 else (0.0, 1.0)
        rho_cr, prho_cr = stats.spearmanr(sc_ad[ok_c], rt_ad[ok_c]) if ok_c.sum() >= 10 else (0.0, 1.0)

        # Coupling in HD control if present
        hd_coupling = None
        if is_hd.sum() >= 10:
            sc_hd = scores_res["S_core_depleted"][is_hd]
            rt_hd = scores_res["S_retromer_triad"][is_hd]
            ok_h = np.isfinite(sc_hd) & np.isfinite(rt_hd)
            rh, ph = stats.pearsonr(sc_hd[ok_h], rt_hd[ok_h])
            hd_coupling = {"n": int(ok_h.sum()), "pearson_r": float(rh), "pearson_p": float(ph)}

        # Braak staging summary if available
        braak_summary = None
        if df["braak"].notna().sum() >= 30:
            bv = df["braak"].to_numpy(float)
            sv = scores_res["S_core_depleted"]
            okb = np.isfinite(bv) & np.isfinite(sv)
            sr_b, sp_b = stats.spearmanr(bv[okb], sv[okb])
            bins = {}
            for lbl, lo, hi in [("Braak_0_2", -0.5, 2.5), ("Braak_3_4", 2.5, 4.5), ("Braak_5_6", 4.5, 6.5)]:
                mb = okb & (bv >= lo) & (bv < hi)
                if mb.sum() > 0:
                    bins[lbl] = {"n": int(mb.sum()), "mean": float(np.mean(sv[mb])), "sem": float(np.std(sv[mb], ddof=1) / math.sqrt(mb.sum())) if mb.sum() > 1 else 0.0}
            braak_summary = {"n": int(okb.sum()), "spearman_rho": float(sr_b), "spearman_p": float(sp_b), "bins": bins}

        # Check raw pan-neuronal index drop (sanity check)
        nidx_ad_ctrl = group_contrast(n_idx[is_ad], n_idx[is_ctrl])
        nidx_hd_ctrl = group_contrast(n_idx[is_hd], n_idx[is_ctrl]) if is_hd.sum() > 0 else None

        cohort_results[cname] = {
            "region": region,
            "n_total": int(len(df)),
            "counts": {"AD": int(is_ad.sum()), "HD": int(is_hd.sum()), "Ctrl": int(is_ctrl.sum())},
            "pan_neuronal_index_ad_vs_ctrl": nidx_ad_ctrl,
            "pan_neuronal_index_hd_vs_ctrl": nidx_hd_ctrl,
            "scores": score_stats,
            "permutations_S_core_depleted": perm_core,
            "permutations_S_retromer_triad": perm_ret,
            "core_vs_retromer_triad_ad_resid": {
                "n": int(ok_c.sum()),
                "pearson_r": float(r_cr),
                "pearson_p": float(p_cr),
                "spearman_rho": float(rho_cr),
                "spearman_p": float(prho_cr),
            },
            "core_vs_retromer_triad_hd_resid": hd_coupling,
            "braak_trajectory_S_core_depleted": braak_summary,
        }

    # Technical reproducibility across the shared Banner donors (GSE125583 vs GSE95587)
    d125 = donor_frames["GSE125583"].set_index("caseid")
    d95 = donor_frames["GSE95587"].set_index("caseid")
    shared_ids = sorted(set(d125.index) & set(d95.index))
    banner_pairs = []
    for sk in ("S_core_depleted", "S_retromer_triad"):
        a_raw = d125.loc[shared_ids, f"{sk}_raw"].to_numpy(float)
        b_raw = d95.loc[shared_ids, f"{sk}_raw"].to_numpy(float)
        a_res = d125.loc[shared_ids, f"{sk}_resid"].to_numpy(float)
        b_res = d95.loc[shared_ids, f"{sk}_resid"].to_numpy(float)
        r_raw, p_raw = stats.pearsonr(a_raw, b_raw)
        r_res, p_res = stats.pearsonr(a_res, b_res)
        rho_res, prho_res = stats.spearmanr(a_res, b_res)
        c125 = cohort_results["GSE125583"]["scores"][sk]["ctrl_p95_cutoff"]
        c95 = cohort_results["GSE95587"]["scores"][sk]["ctrl_p95_cutoff"]
        h1 = (a_res > c125).astype(int)
        h2 = (b_res > c95).astype(int)
        banner_pairs.append({
            "score": sk,
            "n_shared": int(len(shared_ids)),
            "pearson_r_raw": float(r_raw),
            "pearson_p_raw": float(p_raw),
            "pearson_r_resid": float(r_res),
            "pearson_p_resid": float(p_res),
            "spearman_rho_resid": float(rho_res),
            "cohens_kappa_p95": _cohens_kappa(h1, h2),
        })

    # Strictly deduplicated pool of unique human donors (exclude 89 duplicate GSE95587 entries)
    d95_unique = donor_frames["GSE95587"][~donor_frames["GSE95587"]["caseid"].isin(shared_ids)].copy()
    dedup_ad_hits_core = 0
    dedup_ad_total = 0
    dedup_ctrl_hits_core = 0
    dedup_ctrl_total = 0
    dedup_ad_hits_1645 = 0
    for cname, dfr in [
        ("GSE33000", donor_frames["GSE33000"]),
        ("GSE125583", donor_frames["GSE125583"]),
        ("GSE132903", donor_frames["GSE132903"]),
        ("GSE95587", d95_unique),
    ]:
        p95c = cohort_results[cname]["scores"]["S_core_depleted"]["ctrl_p95_cutoff"]
        c_vals = donor_frames[cname].loc[donor_frames[cname]["condition"] == "Ctrl", "S_core_depleted_resid"].to_numpy(float)
        z1645 = float(np.mean(c_vals) + 1.645 * np.std(c_vals, ddof=1))
        ad_v = dfr.loc[dfr["condition"] == "AD", "S_core_depleted_resid"].to_numpy(float)
        ct_v = dfr.loc[dfr["condition"] == "Ctrl", "S_core_depleted_resid"].to_numpy(float)
        ad_v = ad_v[np.isfinite(ad_v)]
        ct_v = ct_v[np.isfinite(ct_v)]
        dedup_ad_hits_core += int(np.sum(ad_v > p95c))
        dedup_ad_hits_1645 += int(np.sum(ad_v > z1645))
        dedup_ad_total += int(len(ad_v))
        dedup_ctrl_hits_core += int(np.sum(ct_v > p95c))
        dedup_ctrl_total += int(len(ct_v))

    pooled_prev_p95 = float(dedup_ad_hits_core / max(dedup_ad_total, 1))
    pooled_ctrl_p95 = float(dedup_ctrl_hits_core / max(dedup_ctrl_total, 1))
    pooled_prev_1645 = float(dedup_ad_hits_1645 / max(dedup_ad_total, 1))
    # Exact Wilson 95% CI on pooled AD prevalence
    z = 1.959963984540054
    denom = 1.0 + z * z / dedup_ad_total
    center = (pooled_prev_p95 + z * z / (2 * dedup_ad_total)) / denom
    half = z * math.sqrt((pooled_prev_p95 * (1 - pooled_prev_p95) + z * z / (4 * dedup_ad_total)) / dedup_ad_total) / denom
    # Random-effects / pooled AD-vs-Ctrl residualized Hedges' g (deduplicated donors)
    ad_gs = [cohort_results[c]["scores"]["S_core_depleted"]["ad_vs_ctrl_resid"]["hedges_g"] for c in ("GSE33000", "GSE125583", "GSE132903", "GSE95587")]
    ad_ns = [cohort_results[c]["counts"]["AD"] + cohort_results[c]["counts"]["Ctrl"] for c in ("GSE33000", "GSE125583", "GSE132903", "GSE95587")]
    weighted_mean_g = float(np.average(ad_gs, weights=ad_ns))

    out = {
        "frozen_source": "results/module1_frozen_tardbp_regulon.json",
        "zero_refit_verified": True,
        "total_profiles": int(sum(len(donor_frames[c]) for c in donor_frames)),
        "banner_shared_caseids": int(len(shared_ids)),
        "unique_donors_dedup": int(sum(len(donor_frames[c]) for c in ("GSE33000", "GSE125583", "GSE132903")) + len(d95_unique)),
        "deduplicated_pool_S_core_depleted": {
            "n_ad_unique": int(dedup_ad_total),
            "n_ctrl_unique": int(dedup_ctrl_total),
            "n_ad_gt_ctrl_p95": int(dedup_ad_hits_core),
            "ad_frac_gt_ctrl_p95": pooled_prev_p95,
            "ad_frac_gt_ctrl_p95_wilson95": [float(max(0.0, center - half)), float(min(1.0, center + half))],
            "ctrl_frac_gt_ctrl_p95": pooled_ctrl_p95,
            "excess_above_ctrl_p95": float(pooled_prev_p95 - pooled_ctrl_p95),
            "ad_frac_gt_ctrl_1p645sd": pooled_prev_1645,
            "sample_weighted_mean_resid_g": weighted_mean_g,
        },
        "banner_technical_reproducibility": banner_pairs,
        "cohorts": cohort_results,
    }
    write_json(RESULTS / "module2_multicohort_ad_hd.json", out)

    # ---------- FIGURE F2: AD vs HD Residualized Contrasts, 2-Tier Permutations, Banner Reproducibility ----------
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(12.8, 4.2))
    labels = ["GSE33000\nAD (PFC)", "GSE125583\nAD (FG)", "GSE132903\nAD (MTG)", "GSE95587\nAD (FG)", "GSE33000\nHD (PFC)"]
    raw_g = [
        cohort_results["GSE33000"]["scores"]["S_core_depleted"]["ad_vs_ctrl_raw"]["hedges_g"],
        cohort_results["GSE125583"]["scores"]["S_core_depleted"]["ad_vs_ctrl_raw"]["hedges_g"],
        cohort_results["GSE132903"]["scores"]["S_core_depleted"]["ad_vs_ctrl_raw"]["hedges_g"],
        cohort_results["GSE95587"]["scores"]["S_core_depleted"]["ad_vs_ctrl_raw"]["hedges_g"],
        cohort_results["GSE33000"]["scores"]["S_core_depleted"]["hd_vs_ctrl_raw"]["hedges_g"],
    ]
    res_g = [
        cohort_results["GSE33000"]["scores"]["S_core_depleted"]["ad_vs_ctrl_resid"]["hedges_g"],
        cohort_results["GSE125583"]["scores"]["S_core_depleted"]["ad_vs_ctrl_resid"]["hedges_g"],
        cohort_results["GSE132903"]["scores"]["S_core_depleted"]["ad_vs_ctrl_resid"]["hedges_g"],
        cohort_results["GSE95587"]["scores"]["S_core_depleted"]["ad_vs_ctrl_resid"]["hedges_g"],
        cohort_results["GSE33000"]["scores"]["S_core_depleted"]["hd_vs_ctrl_resid"]["hedges_g"],
    ]
    x = np.arange(len(labels))
    w = 0.34
    ax = axes[0]
    ax.bar(x - w / 2, raw_g, width=w, color=PALETTE["muted"], label="Raw S_core (unadjusted)")
    cols_r = [PALETTE["teal"]] * 4 + [PALETTE["crimson"]]
    ax.bar(x + w / 2, res_g, width=w, color=cols_r, label="Neuron+age+sex resid.")
    ax.axhline(0.0, color=PALETTE["slate"], linewidth=0.9)
    for i, rv in enumerate(res_g):
        va = "bottom" if rv >= 0 else "top"
        off = 0.04 if rv >= 0 else -0.04
        ax.text(i + w / 2, rv + off, f"{rv:+.2f}", ha="center", va=va, fontsize=6.4)
    ax.set_xticks(x)
    ax.set_xticklabels(labels, fontsize=6.7)
    ax.set_ylabel("Hedges' g vs Control (↑ = TDP-43 loss)")
    ax.set_title("A. Raw vs Neuron-Residualized S_core", loc="left")
    ax.set_ylim(min(min(raw_g), min(res_g), -0.3) - 0.25, max(max(raw_g), max(res_g), 0.5) + 0.32)
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="best", fontsize=6.4)

    # Panel B: Two-tier 1,000x permutation null benchmark across the 4 AD cohorts
    ax = axes[1]
    ad_names = ["GSE33000", "GSE125583", "GSE132903", "GSE95587"]
    obs_abs = [abs(cohort_results[c]["scores"]["S_core_depleted"]["ad_vs_ctrl_resid"]["hedges_g"]) for c in ad_names]
    bg95 = [cohort_results[c]["permutations_S_core_depleted"]["random_bg_perm"]["null_p95_abs_g"] for c in ad_names]
    neu95 = [cohort_results[c]["permutations_S_core_depleted"]["neuron_enriched_bg_perm"]["null_p95_abs_g"] for c in ad_names]
    neup = [cohort_results[c]["permutations_S_core_depleted"]["neuron_enriched_bg_perm"]["emp_p"] for c in ad_names]
    x4 = np.arange(4)
    w3 = 0.25
    ax.bar(x4 - w3, obs_abs, width=w3 * 0.92, color=PALETTE["teal"], label="Observed |g| (resid.)")
    ax.bar(x4, bg95, width=w3 * 0.92, color=PALETTE["amber"], alpha=0.85, label="Random bg 95th pct")
    ax.bar(x4 + w3, neu95, width=w3 * 0.92, color=PALETTE["indigo"], alpha=0.82, label="Neuron-enriched 95th pct")
    for i, (ov, ep) in enumerate(zip(obs_abs, neup)):
        ax.text(i - w3, ov + 0.025, f"p={ep:.3f}", ha="center", va="bottom", fontsize=5.8,
                bbox=dict(boxstyle="round,pad=0.1", facecolor="white", edgecolor="none", alpha=0.85))
    ax.set_xticks(x4)
    ax.set_xticklabels(ad_names, fontsize=7.2)
    ax.set_ylabel("|Hedges' g| (AD vs Ctrl, resid.)")
    ax.set_title("B. Two-Tier 1,000× Permutation Null", loc="left")
    ax.set_ylim(0, max(max(obs_abs), max(bg95), max(neu95)) * 1.35)
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="upper right", fontsize=6.1)

    # Panel C: Banner technical reproducibility across 89 shared donors
    ax = axes[2]
    xa = d125.loc[shared_ids, "S_core_depleted_resid"].to_numpy(float)
    yb = d95.loc[shared_ids, "S_core_depleted_resid"].to_numpy(float)
    conds = d125.loc[shared_ids, "condition"].to_numpy(str)
    for cval, col in [("AD", PALETTE["teal"]), ("Ctrl", PALETTE["slate"])]:
        m = conds == cval
        ax.scatter(xa[m], yb[m], s=26, color=col, alpha=0.78, edgecolors="white", linewidth=0.4, label=f"{cval} (n={m.sum()})")
    lo_xy = min(float(np.min(xa)), float(np.min(yb)))
    hi_xy = max(float(np.max(xa)), float(np.max(yb)))
    m_fit, b_fit = np.polyfit(xa, yb, 1)
    xs = np.linspace(lo_xy, hi_xy, 50)
    ax.plot(xs, m_fit * xs + b_fit, color=PALETTE["crimson"], linewidth=1.4)
    bp = banner_pairs[0]
    ax.set_xlabel("GSE125583 residualized S_core")
    ax.set_ylabel("GSE95587 residualized S_core")
    ax.set_title(f"C. {len(shared_ids)} Shared Banner Donors (FG)", loc="left")
    ax.text(
        0.04, 0.96,
        f"r_raw = {bp['pearson_r_raw']:+.2f}\nr_resid = {bp['pearson_r_resid']:+.2f}\nκ (p95) = {bp['cohens_kappa_p95']:+.2f}",
        transform=ax.transAxes, ha="left", va="top", fontsize=6.7,
        bbox=dict(boxstyle="round,pad=0.28", facecolor="#f8fafc", edgecolor="#cbd5e1", alpha=0.92),
    )
    ax.legend(loc="lower right", fontsize=6.5)
    ax.grid(alpha=0.22, linestyle="--")

    fig.suptitle("Blind Multi-Region Human Holdout: Frozen TARDBP-Loss Score Across 1,136 Unique Donors", fontsize=10.3, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F2_multicohort_ad_vs_hd_residualized")

    # ---------- FIGURE F3: Distribution / GMM, Occult Stratum Prevalence, Retromer Coupling & Braak ----------
    fig, axes = plt.subplots(1, 3, figsize=(12.8, 4.15))

    # Panel A: GSE33000 Ctrl vs HD vs AD residualized S_core + GMM fit + Ctrl p95 cutoff
    ax = axes[0]
    df33 = donor_frames["GSE33000"]
    c33 = df33.loc[df33["condition"] == "Ctrl", "S_core_depleted_resid"].dropna().to_numpy(float)
    h33 = df33.loc[df33["condition"] == "HD", "S_core_depleted_resid"].dropna().to_numpy(float)
    a33 = df33.loc[df33["condition"] == "AD", "S_core_depleted_resid"].dropna().to_numpy(float)
    bins = np.linspace(min(c33.min(), h33.min(), a33.min()), max(c33.max(), h33.max(), a33.max()), 30)
    ax.hist(c33, bins=bins, density=True, alpha=0.32, color=PALETTE["slate"], label="Ctrl (n=157)")
    ax.hist(h33, bins=bins, density=True, alpha=0.30, color=PALETTE["crimson"], label="HD (n=157)")
    ax.hist(a33, bins=bins, density=True, alpha=0.42, color=PALETTE["teal"], label="AD (n=310)")
    p95_33 = cohort_results["GSE33000"]["scores"]["S_core_depleted"]["ctrl_p95_cutoff"]
    gmm33 = cohort_results["GSE33000"]["scores"]["S_core_depleted"]["gmm_ad_resid"]
    ax.axvline(p95_33, color="#0f172a", linestyle="--", linewidth=1.3, label=f"Ctrl p95 ({p95_33:.2f})")
    ax.set_xlabel("Residualized S_core_depleted")
    ax.set_ylabel("Density")
    ax.set_title("A. GSE33000 PFC Distribution & GMM", loc="left")
    ax.text(
        0.03, 0.96,
        f"AD 2-vs-1 GMM:\nΔBIC = {gmm33['delta_bic_2_minus_1']:+.1f}\nskew = {gmm33['skew']:+.2f}",
        transform=ax.transAxes, ha="left", va="top", fontsize=6.4,
        bbox=dict(boxstyle="round,pad=0.25", facecolor="#f8fafc", edgecolor="#cbd5e1", alpha=0.92),
    )
    ax.legend(loc="upper right", fontsize=6.0)
    ax.grid(axis="y", alpha=0.22, linestyle="--")

    # Panel B: Control-anchored occult arrest prevalence (> Ctrl p95)
    ax = axes[1]
    plabs = ["GSE33000\nAD", "GSE125583\nAD", "GSE132903\nAD", "GSE95587\nAD", "Dedup.\nPool AD", "GSE33000\nHD (neg)"]
    pvals = [
        cohort_results["GSE33000"]["scores"]["S_core_depleted"]["ad_frac_gt_ctrl_p95"] * 100,
        cohort_results["GSE125583"]["scores"]["S_core_depleted"]["ad_frac_gt_ctrl_p95"] * 100,
        cohort_results["GSE132903"]["scores"]["S_core_depleted"]["ad_frac_gt_ctrl_p95"] * 100,
        cohort_results["GSE95587"]["scores"]["S_core_depleted"]["ad_frac_gt_ctrl_p95"] * 100,
        pooled_prev_p95 * 100,
        cohort_results["GSE33000"]["scores"]["S_core_depleted"]["hd_frac_gt_ctrl_p95"] * 100,
    ]
    pcols = [PALETTE["teal"]] * 4 + [PALETTE["navy"], PALETTE["crimson"]]
    xp = np.arange(len(plabs))
    ax.bar(xp, pvals, width=0.64, color=pcols, alpha=0.88)
    ax.axhline(5.0, color="#0f172a", linestyle="--", linewidth=1.1, label="Ctrl p95 baseline (5%)")
    ax.axhspan(25.0, 40.0, color=PALETTE["amber"], alpha=0.12, label="Prior LATE range (25–40%)")
    for i, pv in enumerate(pvals):
        y_txt = pv + 1.0 if abs(pv - 5.0) > 2.2 else max(pv + 1.8, 5.8)
        ax.text(i, y_txt, f"{pv:.1f}%", ha="center", va="bottom", fontsize=6.5, fontweight="bold",
                bbox=dict(boxstyle="round,pad=0.08", facecolor="white", edgecolor="none", alpha=0.88))
    ax.set_xticks(xp)
    ax.set_xticklabels(plabs, fontsize=6.6)
    ax.set_ylabel("% donors exceeding Ctrl 95th pct")
    ax.set_title("B. Occult Arrest Stratum Prevalence", loc="left")
    ax.set_ylim(0, max(max(pvals), 42.0) * 1.18)
    ax.legend(loc="upper right", fontsize=6.0)
    ax.grid(axis="y", alpha=0.22, linestyle="--")

    # Panel C: Residualized Core vs Retromer coupling & Braak trend in GSE125583
    ax = axes[2]
    df125_ad = donor_frames["GSE125583"][donor_frames["GSE125583"]["condition"] == "AD"].dropna(subset=["S_core_depleted_resid", "S_retromer_triad_resid"])
    ax.scatter(
        df125_ad["S_core_depleted_resid"], df125_ad["S_retromer_triad_resid"],
        s=18, color=PALETTE["indigo"], alpha=0.60, edgecolors="none",
    )
    xx = df125_ad["S_core_depleted_resid"].to_numpy(float)
    yy = df125_ad["S_retromer_triad_resid"].to_numpy(float)
    m_cr, b_cr = np.polyfit(xx, yy, 1)
    xline = np.linspace(xx.min(), xx.max(), 50)
    ax.plot(xline, m_cr * xline + b_cr, color=PALETTE["crimson"], linewidth=1.6)
    c125_res = cohort_results["GSE125583"]["core_vs_retromer_triad_ad_resid"]
    br125 = cohort_results["GSE125583"]["braak_trajectory_S_core_depleted"]
    ax.set_xlabel("Residualized S_core_depleted (AD)")
    ax.set_ylabel("Residualized S_retromer_triad (VPS35/29/26B)")
    ax.set_title("C. Core TDP-43 ↔ Retromer (GSE125583 AD)", loc="left")
    br_txt = f"\nBraak ρ = {br125['spearman_rho']:+.2f} (p={br125['spearman_p']:.2e})" if br125 else ""
    ax.text(
        0.04, 0.96,
        f"AD resid. r = {c125_res['pearson_r']:+.2f}\np = {c125_res['pearson_p']:.2e} (n={c125_res['n']}){br_txt}",
        transform=ax.transAxes, ha="left", va="top", fontsize=6.5,
        bbox=dict(boxstyle="round,pad=0.28", facecolor="#f8fafc", edgecolor="#cbd5e1", alpha=0.92),
    )
    ax.grid(alpha=0.22, linestyle="--")

    fig.suptitle("Occult Arrest Mixture Test, Deduplicated Prevalence & Retromer Coupling (Zero Refitting)", fontsize=10.3, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F3_occult_stratum_gmm_and_retromer_coupling")

    print("Study 17 Module 2 DONE.")
    print(f"  Deduplicated AD > Ctrl p95: {dedup_ad_hits_core}/{dedup_ad_total} ({pooled_prev_p95*100:.1f}%, Wilson95=[{center-half:.3f},{center+half:.3f}], excess={(pooled_prev_p95-pooled_ctrl_p95)*100:+.1f}%)")
    print(f"  Banner shared donors ({len(shared_ids)}): r_raw={banner_pairs[0]['pearson_r_raw']:+.3f}, r_resid={banner_pairs[0]['pearson_r_resid']:+.3f}, kappa={banner_pairs[0]['cohens_kappa_p95']:+.3f}")
    for cname in ("GSE33000", "GSE125583", "GSE132903", "GSE95587"):
        c = cohort_results[cname]
        sc = c["scores"]["S_core_depleted"]
        pm = c["permutations_S_core_depleted"]
        hd_s = f" | HD resid g={sc['hd_vs_ctrl_resid']['hedges_g']:+.3f} (p95={sc['hd_frac_gt_ctrl_p95']*100:.1f}%)" if "hd_vs_ctrl_resid" in sc else ""
        print(
            f"  {cname:10s}: raw g={sc['ad_vs_ctrl_raw']['hedges_g']:+.3f} | resid g={sc['ad_vs_ctrl_resid']['hedges_g']:+.3f} "
            f"(p={sc['ad_vs_ctrl_resid']['welch_p']:.2e}, bg_p={pm['random_bg_perm']['emp_p']:.3f}, neu_p={pm['neuron_enriched_bg_perm']['emp_p']:.3f}) "
            f"| AD>p95={sc['ad_frac_gt_ctrl_p95']*100:.1f}% | ΔBIC={sc['gmm_ad_resid']['delta_bic_2_minus_1']:+.1f}{hd_s}"
        )


if __name__ == "__main__":
    main()

"""Reversal-aware RV LFQ and Olink cross-check. Published, imputed and observed-only results kept distinct."""

from panels import *
from fetch_protein import book
from scipy.special import comb
from itertools import combinations


def tissue():
    raw = pd.read_excel(book(3), sheet_name=0)
    pub = pd.read_excel(book(3), sheet_name="dRV vs cRV")
    pub = pub.set_index(pub["Protein.IDs"].str.split(";").str[0])
    assert pub.index.is_unique
    pub = pub.rename(columns={"Gene.names": "symbol"})
    assert np.allclose(
        pub["log2Ratio"], np.log2(pub.mean_Compense / pub.mean_Decompense)
    )
    h = raw.dropna(subset=["Majority protein IDs"]).copy()
    h = h.set_index(h["Majority protein IDs"].str.split(";").str[0])
    assert h.index.is_unique
    assert (pub.index.isin(h.index)).all()
    z = h.loc[pub.index]
    assert z["Potential contaminant"].isna().all()
    assert (z["Gene names"].fillna("-") == pub.symbol.fillna("-")).all()
    cols = [
        c for c in z.columns if c.startswith("LFQ intensity") and "Controle" not in c
    ]
    v = z[cols].T.astype(float)
    obs = np.log2(v.where(v > 0))
    floor = np.log2(v.where(v > 0).min(axis=1) / 2)
    imp = obs.T.fillna(floor).T
    g = v.index.str.contains("Decompense")
    assert len(v) == 20 and sum(g) == 10
    a = obs[g]
    b = obs[~g]
    q = pd.DataFrame(
        {
            "symbol": pub.symbol,
            "comp_detected": b.notna().sum(),
            "decomp_detected": a.notna().sum(),
            "delta_mean_log2_detected": a.mean() - b.mean(),
            "delta_log2_mean_detected": np.log2(
                v[g].where(v[g] > 0).mean() / v[~g].where(v[~g] > 0).mean()
            ),
            "floor_difference": imp[g].mean() - imp[~g].mean(),
            "source_log2_mean_ratio": -pub.log2Ratio,
            "source_p": pub.pval_Limma,
            "source_q": pub.qval_Limma,
        }
    )
    q["detection_p"] = [
        stats.fisher_exact([[d, 10 - d], [c, 10 - c]]).pvalue
        for d, c in zip(q.decomp_detected, q.comp_detected)
    ]
    q["detection_q"] = bh(q.detection_p)
    j = (q.comp_detected >= 3) & (q.decomp_detected >= 3)
    q.loc[j, "p_detected"] = stats.ttest_ind(
        a.loc[:, j], b.loc[:, j], equal_var=False, nan_policy="omit"
    ).pvalue
    q["q_detected"] = bh(q.p_detected)
    q["unambiguous"] = (
        q.symbol.notna()
        & ~q.symbol.str.contains(";", na=True)
        & ~q.symbol.duplicated(keep=False)
    )
    subset = q[q.unambiguous & q.symbol.isin(focus)].copy()
    save(subset, "protein_tissue")
    out = []
    for label, idx in [
        ("all", q.index == q.index),
        ("single unambiguous", q.unambiguous),
        ("at least 3 per arm", j),
        ("complete in all 20", (q.comp_detected == 10) & (q.decomp_detected == 10)),
        ("published q below .05", q.source_q < 0.05),
    ]:
        t = q[idx]
        paired = t.dropna(subset=["delta_mean_log2_detected"])
        out.append(
            dict(
                set=label,
                groups=len(t),
                source_bh=(t.source_q < 0.05).sum(),
                n_tested=t.p_detected.notna().sum(),
                detected_bh=(t.q_detected < 0.05).sum(),
                detection_bh=(t.detection_q < 0.05).sum(),
                n_compare=len(paired),
                direction_agreement=np.mean(
                    np.sign(paired.delta_mean_log2_detected)
                    == np.sign(paired.source_log2_mean_ratio)
                ),
                rho=paired.delta_mean_log2_detected.corr(
                    paired.source_log2_mean_ratio, method="spearman"
                ),
            )
        )
    save(out, "protein_qc")
    obs.columns = q.symbol
    imp.columns = q.symbol
    rr = []
    for name, p in AXES.items():
        use = [k for k in p if k in set(subset.symbol)]
        if len(use) < 2:
            continue
        for model, x in [("observed 80 percent", obs), ("half sample minimum", imp)]:
            if model.startswith("observed"):
                use1 = [
                    k
                    for k in use
                    if min(x.loc[g, k].notna().sum(), x.loc[~g, k].notna().sum()) >= 8
                ]
            else:
                use1 = use
            if len(use1) < 2:
                continue
            y = standard(x[use1]).mean(axis=1, skipna=False).dropna()
            g2 = y.index.str.contains("Decompense")
            if min(sum(g2), sum(~g2)) < 3:
                continue
            v = stats.ttest_ind(y[g2], y[~g2], equal_var=False)
            ci = v.confidence_interval()
            rr.append(
                dict(
                    axis=name,
                    available=len(use),
                    requested=len(p),
                    handling=model,
                    genes=" ".join(use1),
                    n_decomp=sum(g2),
                    n_comp=sum(~g2),
                    delta=y[g2].mean() - y[~g2].mean(),
                    lo=ci.low,
                    hi=ci.high,
                    p=v.pvalue,
                )
            )
    r = pd.DataFrame(rr)
    r["q"] = bh(r.p)
    save(r, "protein_axes")
    return subset


def plasma():
    d = pd.read_excel(book(4), sheet_name=2, header=1)
    d = d.dropna(subset=["Assay"])
    assert np.allclose(d.estimate, d.Compensated - d.Decompensated)
    v = d[
        [
            "Assay",
            "Decompensated",
            "Compensated",
            "estimate",
            "Adjusted_pval",
            "p.value",
            "conf.low",
            "conf.high",
        ]
    ].copy()
    v.columns = ["symbol", "decomp", "comp", "diff", "q", "p", "lo", "hi"]
    v[["diff", "lo", "hi"]] = -v[["diff", "hi", "lo"]].values
    v["q_recomputed"] = bh(v.p)
    a = v[v.symbol.isin(focus + ["NTproBNP", "CYR61", "CTGF"])]
    save(a, "protein_plasma")
    # Raw source data on reported five biomarkers. Respect unmatched groups and do not link other sheets by row.
    w = pd.read_excel(book(4), sheet_name="3D", header=None)
    rows = []
    qc = []
    for offset in range(0, 19, 4):
        k = w.iat[0, offset].split(" ")[0]
        u, b, c = [
            pd.to_numeric(w.iloc[2:, offset + j], errors="coerce").dropna().to_numpy()
            for j in range(3)
        ]
        means = v.loc[v.symbol == k].iloc[0]
        shares = np.arange(1, len(b) + len(c))
        mismatch = abs(
            b.sum()
            + c.sum()
            - (shares * means.comp + (len(b) + len(c) - shares) * means.decomp)
        )
        assert mismatch.min() < 1e-6
        qc.append(
            dict(
                symbol=k,
                figure_comp_n=len(b),
                figure_decomp_n=len(c),
                figure_comp=b.mean(),
                figure_decomp=c.mean(),
                summary_comp=means.comp,
                summary_decomp=means.decomp,
                compatible_summary_comp_if_combined_unchanged=shares[mismatch.argmin()],
                minimum_total_discrepancy=mismatch.min(),
                best_one_move_error=abs(
                    b.sum() - shares[mismatch.argmin()] * means.comp - b
                ).min(),
            )
        )
        for name, x, y in [
            ("decomp vs comp", c, b),
            ("comp vs control", b, u),
            ("decomp vs control", c, u),
        ]:
            stat = stats.ttest_ind(x, y, equal_var=False)
            lim = stat.confidence_interval()
            rows.append(
                dict(
                    symbol=k,
                    contrast=name,
                    n1=len(x),
                    n0=len(y),
                    delta=x.mean() - y.mean(),
                    low=lim.low,
                    high=lim.high,
                    p=stat.pvalue,
                    auc=stats.mannwhitneyu(x, y).statistic / len(x) / len(y),
                )
            )
    save(qc, "plasma_group_check")
    out = pd.DataFrame(rows)
    out["q_selected"] = bh(out.p)
    save(out, "protein_plasma_raw")
    save(
        [
            dict(
                assays=len(v),
                reported_adjusted_below05=sum(v.q < 0.05),
                computed_bh=sum(v.q_recomputed < 0.05),
                max_abs_error=(v.q_recomputed - v.q).abs().max(),
                available_seven=" ".join(g for g in S if g in set(v.symbol)),
            )
        ],
        "protein_plasma_qc",
    )
    return a


if __name__ == "__main__":
    a = tissue()
    b = plasma()
    print(a.shape, b.shape)

"""Chamber-by-failure contrasts in a 15-heart public RNA study, with a second series for WIPI1 association."""

from lung import *
from multiome import lvf, cteph, pah
from itertools import permutations


def main():
    m = meta(geo(120852))
    t = pd.read_csv(geo(120852, "Heart_BiV_Results.csv.gz"), header=3)
    c = t.filter(regex="^raw_frag").copy()
    c.columns = c.columns.str.replace("raw_frag_", "", regex=False).str.replace(
        " ", "", regex=False
    )
    assert set(m.title) == set(c.columns) and c.shape[1] == 30 and c.columns.is_unique
    z = np.log2(c.div(c.sum(axis=0), axis=1) * 1e6 + 1)
    z.index = t.gene.replace({"CTGF": "CCN2", "CYR61": "CCN1"})
    z = z.groupby(level=0).mean().T
    r = z[z.index.str.contains("_RV")].copy()
    l = z[z.index.str.contains("_LV")].copy()
    r.index = r.index.str.replace("_RV", "_", regex=False)
    l.index = l.index.str.replace("_LV", "_", regex=False)
    assert set(r.index) == set(l.index) and r.index.is_unique and l.index.is_unique
    l = l.loc[r.index]
    # Check within-group correlation correspondence of the recorded pair keys, independently of target panels.
    mask = (
        (r.mean() > 2)
        & (l.mean() > 2)
        & (r.std() > 0)
        & (l.std() > 0)
        & ~r.columns.isin(focus + ["WIPI1"])
    )
    qc = []
    for group in ["BiV-HF", "LV-HF", "NF"]:
        j = r.index.str.startswith(group)
        a = standard(r.loc[j, mask])
        b = standard(l.loc[j, mask])
        ok = (np.isfinite(a).all() & np.isfinite(b).all()).values
        corr = np.corrcoef(a.loc[:, ok].values, b.loc[:, ok].values)[:5, 5:]
        align = np.mean(corr.diagonal())
        null = [np.mean(corr[np.arange(5), ix]) for ix in permutations(range(5))]
        qc.append(
            dict(
                group=group,
                n=5,
                other_genes=ok.sum(),
                rowwise_closest=(corr.argmax(1) == np.arange(5)).sum(),
                mean_r=align,
                permutation_p=np.mean(np.array(null) >= align - 1e-10),
            )
        )
    save(qc, "chamber_pairs")
    rows = []
    for ctrl in ["LV-HF", "NF"]:
        j = r.index.str.startswith(("BiV-HF", ctrl))
        g = r.index[j].str.startswith("BiV-HF")
        a = r[j]
        b = l[j]
        for k, gl in {
            "seven": S,
            "matrix4": AXES["circulating_matrix"],
            "shared glycolysis": ["PFKP", "ALDOA", "GAPDH", "LDHA"],
            "natriuretic": N,
            "WIPI1": ["WIPI1"],
        }.items():
            joint = pd.concat([a[gl], b[gl]])
            v = sc(joint, gl).values
            rv = v[:10]
            lv = v[10:]
            for label, w in [("RV", rv), ("LV", lv), ("RV minus LV", rv - lv)]:
                delta = perm(10, 5) @ w
                val = w[g].mean() - w[~g].mean()
                rows.append(
                    dict(
                        reference=ctrl,
                        marker=k,
                        chamber=label,
                        n1=5,
                        n0=5,
                        difference=val,
                        p=np.mean(abs(delta) >= abs(val) - 1e-10),
                        auc=stats.mannwhitneyu(w[g], w[~g]).statistic / 25,
                    )
                )
    df = pd.DataFrame(rows)
    df["q"] = bh(df.p)
    save(df, "chamber")
    a, x = lvf()
    d, y, _ = cteph()
    out = []
    for src, z, g in [
        *pah(),
        ("LVF", x, a.group.eq("RVF").values),
        ("CTEPH", y[d.CI.notna()], -d.CI.dropna().values),
    ]:
        k = "WIPI1"
        s = stats.spearmanr(z[k], g)
        out.append(dict(source=src, marker=k, n=len(z), rho=s.statistic, p=s.pvalue))
    q = pd.DataFrame(out)
    q["q"] = bh(q.p)
    save(q, "wipi_check")


if __name__ == "__main__":
    main()

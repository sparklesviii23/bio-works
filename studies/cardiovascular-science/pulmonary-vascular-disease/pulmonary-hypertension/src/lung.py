"""Fresh bulk PAH lung test and independent donor-level pseudobulk extension."""

from panels import *
from fetch_extension import *
from itertools import combinations
from functools import lru_cache
from scipy.special import gammaln
from scipy.spatial import cKDTree
import tarfile

rng = np.random.default_rng(411988)


def lung():
    d = meta(geo(272776))
    d.index = d.description.str.replace(" ", "_")
    c = pd.read_table(source(272776), low_memory=False)
    assert d.index.is_unique and set(d.index) == set(c.columns[1:17])
    g = d.disease.eq("PAH").values
    assert (d.index.str.startswith("LUN_") == g).all() and len(d) == 16 and g.sum() == 8
    t = c[d.index].astype(float)
    assert (t >= 0).all().all() and np.isfinite(t).all().all()
    t.index = c.gene_name.replace({"CTGF": "CCN2", "CYR61": "CCN1"})
    quality = []
    for i in [True, False]:
        for metric, val in [
            ("FPKM sum", t.sum()),
            ("nonzero", t.gt(0).sum()),
            (
                "mito fraction",
                t.loc[
                    c.gene_chr.astype(str).str.match(r"^(chr)?MT?$", case=False).values
                ].sum()
                / t.sum(),
            ),
            ("top 20 fraction", t.apply(lambda v: v.nlargest(20).sum()) / t.sum()),
        ]:
            a = val[g == i]
            quality.append(
                dict(PAH=i, measure=metric, min=a.min(), median=a.median(), max=a.max())
            )
    save(quality, "lung_library")
    out = []
    for k in S:
        v = t.loc[[k]]
        out.append(
            dict(
                gene=k,
                rows=len(v),
                nonzero=(v > 0).sum().sum(),
                unique=v.mean().nunique(),
                mean_PAH=v.loc[:, g].mean().mean(),
                mean_control=v.loc[:, ~g].mean().mean(),
            )
        )
    save(out, "lung_coverage")
    return np.log2(1 + t).groupby(level=0).mean().T, t.groupby(level=0).mean().T, g


@lru_cache(None)
def perm(n, n1):
    ix = np.array(list(combinations(range(n), n1)))
    matrix = np.zeros((len(ix), n))
    matrix[np.arange(len(ix))[:, None], ix] = 1.0
    return matrix / n1 - (1.0 - matrix) / (n - n1)


def test(x, g, genes, method):
    v = sc(x, genes).values
    n = len(g)
    n1 = sum(g)
    n0 = n - n1
    delta = v[g].mean() - v[~g].mean()
    denom = np.sqrt(
        ((n1 - 1) * v[g].var(ddof=1) + (n0 - 1) * v[~g].var(ddof=1)) / (n - 2)
    )
    t = stats.ttest_ind(v[g], v[~g], equal_var=False)
    ci = t.confidence_interval()
    nu = n - 2
    correction = np.exp(gammaln(nu / 2) - 0.5 * np.log(nu / 2) - gammaln((nu - 1) / 2))
    p = perm(n, n1) @ v
    return dict(
        model=method,
        genes=" ".join(genes),
        n1=n1,
        n0=n0,
        delta=delta,
        low=ci.low,
        high=ci.high,
        g=correction * delta / denom,
        g_approx=(1 - 3 / (4 * nu - 1)) * delta / denom,
        allocations=len(p),
        p=(np.abs(p) >= abs(delta) - 1e-10).mean(),
        **auc_ci(v, g, rng, n=6000),
    )


def matched(x, g, label):
    x = x.loc[:, (x.std() > 1e-6) & x.notna().all()]
    y = standard(x)
    f = standard(
        pd.DataFrame(dict(mu=x.mean(), spread=np.log(x.std()), sparsity=(x > 0).mean()))
    ).fillna(0)
    z = f.drop(S)
    dist, j = cKDTree(z.values).query(f.loc[S], k=80)
    k = y.columns.get_indexer(z.index)[j]
    observed = test(x, g, S, "reference")["g"]
    n = len(g)
    nu = n - 2
    corr = np.exp(gammaln(nu / 2) - 0.5 * np.log(nu / 2) - gammaln((nu - 1) / 2))
    draw = []
    for _ in range(45):
        idx = k[np.arange(len(k))[None, :], rng.integers(80, size=(500, len(k)))]
        idx = idx[(np.diff(np.sort(idx, axis=1), axis=1) != 0).all(axis=1)]
        m = y.values[:, idx].mean(axis=2)
        delta = m[g].mean(axis=0) - m[~g].mean(axis=0)
        s = np.sqrt((m[g].var(axis=0) * g.sum() + m[~g].var(axis=0) * (~g).sum()) / nu)
        draw.extend((corr * delta / s).tolist())
    q = np.array(draw[:20000])
    return dict(
        data=label,
        observed=observed,
        n=len(q),
        median=np.median(q),
        lower=np.quantile(q, 0.025),
        upper=np.quantile(q, 0.975),
        greater=np.mean(q >= observed),
        absolute=np.mean(abs(q) >= abs(observed)),
        max_distance=dist.max(),
    )


def primary():
    x, raw, g = lung()
    p = test(x, g, S, "locked log2")
    rows = [
        p,
        test(raw, g, S, "linear FPKM"),
        test(x.rank(), g, S, "rank"),
        test(
            np.log2(1 + raw.div(raw.sum(axis=1), axis=0) * 1e6),
            g,
            S,
            "TPM from symbol sums",
        ),
    ]
    for gene in S:
        rows.append(test(x, g, [k for k in S if k != gene], "omit " + gene))
    for label, gl in {
        **AXES,
        **{k: [k] for k in S + ["BMPR2", "ACVRL1", "PUS7", "TGFBI", "BIRC3"]},
    }.items():
        if label != "seven" and set(gl) <= set(x.columns) and x[gl].std().min() > 0:
            rows.append(test(x, g, gl, "exploratory " + label))
    df = pd.DataFrame(rows)
    df.loc[df.model.str.startswith("exploratory"), "q"] = bh(
        df.loc[df.model.str.startswith("exploratory"), "p"]
    )
    save(df, "lung_bulk")
    vr = []
    for i in range(len(g)):
        j = np.arange(len(g)) != i
        vr.append(test(x.loc[j], g[j], S, "leave one"))
    save(
        pd.DataFrame(vr)[["delta", "g", "auc", "p"]]
        .agg(["min", "median", "max"])
        .reset_index(names="summary"),
        "lung_delete",
    )
    save([matched(x, g, "GSE272776")], "lung_matched")
    z = sc(x)
    cov = pd.DataFrame(
        {
            k: sc(x, gl)
            for k, gl in [
                ("FB", F),
                ("EC", E),
                ("CM_smooth", ["ACTA2", "TAGLN", "MYH11"]),
                ("immune", ["PTPRC", "CD68", "CD3D"]),
            ]
        }
    )
    save(
        [
            dict(adjust=" ".join(gl) or "unadjusted", **estimate(z, g, cov[gl]))
            for gl in [[], ["FB"], ["EC"], ["CM_smooth"], ["immune"], list(cov)]
        ],
        "lung_markers",
    )
    print(pd.DataFrame(rows[:3]).round(5).to_string(index=False), flush=True)


if __name__ == "__main__":
    primary()

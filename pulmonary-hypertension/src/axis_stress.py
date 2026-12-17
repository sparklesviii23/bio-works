"""Stress-test clinical utility, follow-up site bias and consistency of four published matrix markers."""

from multiome import *
from scipy.spatial import cKDTree


def ge(s):
    d = pd.read_table(next((PR / "p4/data").glob("GSE%d_*" % s)), low_memory=False)
    x = d.iloc[:, 8:]
    x = np.log2(1 + x.div(x.sum(), axis=1) * 1e6)
    x.index = d.iloc[:, 1].replace({"CTGF": "CCN2", "CYR61": "CCN1"})
    return x.groupby(level=0).mean().T


def compare_site():
    patients, pre, post = cteph()
    panels = {
        **AXES,
        "two_collagens": ["COL6A3", "COL18A1"],
        **{s: [s] for s in AXES["circulating_matrix"]},
    }
    ctrl = ge(291508)
    sept = ge(249694)
    mix = ge(249696)
    rows = []
    for name, p in panels.items():

        def changes(x, t):
            z = (x[p] / pre[p].std()).mean(axis=1)
            mask = x.index.str.contains(t)
            z.index = x.index.str.extract(r"(\d+)", expand=False).astype(int)
            return (z[mask] - z[~mask]).dropna()

        co = changes(ctrl, "IVS")
        se = changes(sept, "FU")
        allpairs = changes(mix, "FU")
        restricted = allpairs.loc[post.index]
        assert [len(z) for z in [co, se, allpairs, restricted]] == [10, 3, 22, 21]

        def boot(v):
            return rng.choice(v, size=(12000, len(v))).mean(1)

        for label, samples, ref in [
            ("healthy IVS minus RV", co, None),
            ("disease same septum", se, None),
            ("disease all ID matches", allpairs, None),
            ("disease linked subset", restricted, None),
            ("site adjusted all pairs", allpairs, co),
            ("site adjusted subset", restricted, co),
        ]:
            v = samples.mean() - (ref.mean() if ref is not None else 0)
            z = boot(samples) - (boot(ref) if ref is not None else 0)
            lo, hi = np.quantile(z, [0.025, 0.975])
            rows.append(
                dict(
                    panel=name,
                    comparison=label,
                    n=len(samples),
                    n_ref=len(ref) if ref is not None else 0,
                    estimate=v,
                    lo=lo,
                    hi=hi,
                    sign_p=stats.wilcoxon(samples).pvalue if ref is None else np.nan,
                )
            )
    save(rows, "axis_anatomy")


def clinical_value():
    b, p, _ = cteph()
    a, y = lvf()
    b["female"] = b.sex.eq(3).astype(float)
    b["nt"] = np.log(b.BNP)
    panels = {
        "matrix4": AXES["circulating_matrix"],
        "two_collagens": ["COL6A3", "COL18A1"],
        "seven": S,
        "natriuretic": N,
        "fatty_acid": AXES["fatty_acid"],
    }
    rows = []
    aux = []
    for name, d, x, models in [
        (
            "CTEPH",
            b,
            p,
            [
                ["age", "female", "sPAP"],
                ["age", "female", "sPAP", "nt", "GFR"],
                ["age", "female", "sPAP", "nt", "GFR", "TAPSE", "diam"],
            ],
        ),
        ("LV failure", a, y, [["age", "female", "sPAP"]]),
    ]:
        allcols = models[-1]
        j = d.dropna(subset=allcols + ["CI"]).index
        for cv in models:
            x0 = d.loc[j, cv].values.astype(float)
            z0 = d.loc[j, "CI"].values.astype(float)
            n = len(z0)
            idx = np.arange(n)
            base = np.c_[np.ones(n), x0]
            fm = sm.OLS(z0, base).fit()
            ref = z0 - fm.get_influence().resid_press
            preds = {}
            for lab, genes in panels.items():
                vals = x.loc[j, genes].values
                ys = []
                for i in idx:
                    mask = idx != i
                    score = (
                        (vals - vals[mask].mean(0)) / vals[mask].std(0, ddof=1)
                    ).mean(1)
                    xx = np.c_[base, score]
                    ys.append(
                        xx[i] @ np.linalg.lstsq(xx[mask], z0[mask], rcond=None)[0]
                    )
                u = np.array(ys)
                err = (u - z0) ** 2 - (ref - z0) ** 2
                lo, hi = np.quantile(
                    rng.choice(err, size=(10000, n)).mean(1), [0.025, 0.975]
                )
                est = estimate(z0, sc(x.loc[j], genes), x0)
                rows.append(
                    dict(
                        dataset=name,
                        adjustment=" + ".join(cv),
                        added=lab,
                        ref_rmse=np.mean((ref - z0) ** 2) ** 0.5,
                        added_rmse=np.mean((u - z0) ** 2) ** 0.5,
                        delta_mse=err.mean(),
                        conditional_lo=lo,
                        conditional_hi=hi,
                        **est,
                    )
                )
    df = pd.DataFrame(rows)
    df["q"] = bh(df.p)
    save(df, "axis_ci")


def specificity():
    # Matched genes sampled independently within each data set, endpoints and gene list already known.
    b, p, _ = cteph()
    a, y = lvf()
    sets = [
        *pah(),
        ("CTEPH", p.loc[b.CI.notna()], -b.CI.dropna().values),
        ("LVF", y, a.group.eq("RVF").astype(int).values),
    ]
    rows = []
    for name, x, t in sets:
        x = x.loc[:, (x.std() > 1e-5) & x.notna().all()]
        y = standard(x)
        score = standard(pd.Series(t)).values
        for panel in ["circulating_matrix", "seven", "natriuretic"]:
            target = AXES[panel]
            feats = standard(
                pd.DataFrame(
                    {"mu": x.mean(), "sd": np.log(x.std()), "pos": (x > 0).mean()}
                ).fillna(0)
            ).fillna(0)
            ref = feats.drop(target)
            tree = cKDTree(ref.values)
            dd, idx = tree.query(feats.loc[target], k=100)
            k = y.columns.get_indexer(ref.index)[idx]
            obs = stats.pearsonr(y[target].mean(axis=1), score).statistic
            out = []
            for _ in range(40):
                j = k[np.arange(len(k))[None, :], rng.integers(100, size=(520, len(k)))]
                j = j[(np.diff(np.sort(j, axis=1), axis=1) != 0).all(axis=1)]
                z = y.values[:, j].mean(axis=2)
                vals = (score @ z) / ((len(score) - 1) * z.std(axis=0, ddof=1))
                out.extend(vals.tolist())
            u = np.array(out[:20000])
            rows.append(
                dict(
                    source=name,
                    panel=panel,
                    n=len(x),
                    genes=len(x.columns),
                    random_draws=len(u),
                    pearson=obs,
                    matched_median=np.median(u),
                    frac_ge=np.mean(u >= obs),
                    frac_abs_ge=np.mean(abs(u) >= abs(obs)),
                    max_match_distance=dd.max(),
                )
            )
    save(rows, "axis_specificity")


if __name__ == "__main__":
    compare_site()
    clinical_value()
    specificity()

"""Reanalyse PH-LHD artery expression and an unpaired platelet series, including a provenance negative control."""

from lung import *
from valve import mapexpr, symbols
from lesions import exact
from scipy import stats


def artery():
    d = meta(geo(236251)).set_index("geo_accession")
    with tarfile.open(geo(236251, "RAW.tar")) as f:
        dat = {
            i.name.split("_")[0]: pd.read_table(
                gzip.GzipFile(fileobj=f.extractfile(i)), index_col=0, header=None
            )[1]
            for i in f
        }
    c = pd.DataFrame(dat).T
    assert set(d.index) == set(c.index) and not c.isna().any().any()
    x = mapexpr(np.log2(c.loc[d.index].div(c.sum(axis=1), axis=0) * 1e6 + 1), symbols())
    t = d.disease.str.startswith("pulmonary")
    rows = []
    sens = []
    for group, mask in [
        ("LHD without PH", d.disease.str.startswith("left")),
        ("healthy heart", d.disease.str.startswith("healthy")),
    ]:
        y = x[t | mask]
        g = t[t | mask].values
        for k, gl in {
            **AXES,
            **{v: [v] for v in S + ["ELN", "MMP12", "BMPR2", "TGFBI", "PUS7"]},
        }.items():
            if not set(gl) <= set(y.columns) or y[gl].std().min() == 0:
                continue
            if group == "healthy heart" and k not in [
                "seven",
                "circulating_matrix",
                "ELN",
                "BMPR2",
            ]:
                continue
            r = test(y, g, gl, k)
            rows.append(dict(reference=group, **r))
            if k == "seven":
                v = sc(y, gl)
                b = d.loc[y.index]
                age = pd.to_numeric(b.age, errors="coerce")
                assert age.notna().all()
                adj = pd.DataFrame(
                    {
                        "age": age,
                        "male": b.Sex.eq("M").astype(int),
                        "fb": sc(y, F),
                        "ec": sc(y, E),
                    }
                )
                for cov in [[], ["age", "male"], ["age", "male", "fb", "ec"]]:
                    sens.append(
                        dict(
                            reference=group,
                            adjust=" + ".join(cov),
                            **estimate(v, g, adj[cov]),
                        )
                    )
    da = pd.DataFrame(rows)
    da["q"] = bh(da.p)
    save(da, "artery_lhd")
    save(sens, "artery_lhd_sensitivity")
    print(
        da[da.model == "seven"][["reference", "n1", "n0", "delta", "g", "p"]].to_string(
            index=False
        ),
        flush=True,
    )


def pressure():
    t = pd.read_table(source(317316))
    x = t.iloc[:, 2:]
    x = np.log2(1 + x.div(x.sum(), axis=1) * 1e6)
    x.index = t.gene_sym.replace({"CTGF": "CCN2", "CYR61": "CCN1"})
    x = x.groupby(level=0).mean().T
    g = x.index.str.endswith("HP")
    assert g.sum() == 4 and (x.index[g].str[:-2] == x.index[~g].str[:-2]).all()
    rows = []
    for k, gl in {
        **AXES,
        **{s: [s] for s in S + ["STC1", "TGFBI", "BMPR2", "PUS7"]},
    }.items():
        if not set(gl) <= set(x) or (x[gl].std() == 0).any():
            continue
        v = sc(x, gl)
        delta = v[g].values - v[~g].values
        rows.append(
            dict(
                panel=k,
                n=4,
                delta=delta.mean(),
                positive=sum(delta > 0),
                p_number_paired=exact(delta),
                p_unpaired=test(x, g, gl, k)["p"],
            )
        )
    save(rows, "pressure_cells")


def split_auc(x, y, rng, B=100):
    # Average within-fold AUC. No comparison across different training-set intercepts.
    n = len(x)
    k = min(5, sum(y), sum(~y))
    res = []
    for _ in range(B):
        pos = np.array_split(rng.permutation(np.flatnonzero(y)), k)
        neg = np.array_split(rng.permutation(np.flatnonzero(~y)), k)
        score = 0.0
        pairs = 0
        for ps, ns in zip(pos, neg):
            test = np.r_[ps, ns]
            tr = np.setdiff1d(np.arange(n), test)
            sd = x[tr].std(0, ddof=1)
            sd[sd < 1e-10] = 1.0
            z = (x - x[tr].mean(0)) / sd
            p = z.shape[1]
            # Kernel form of linear ridge with intercept, penalty 0.1 times feature count.
            if p > len(tr):
                G = z[tr] @ z[tr].T / p
                a = np.linalg.solve(
                    G + 0.1 * np.eye(len(tr)), y[tr].astype(float) - y[tr].mean()
                )
                v = z[test] @ z[tr].T @ a / p
            else:
                beta = np.linalg.solve(
                    z[tr].T @ z[tr] + 0.1 * p * np.eye(p),
                    z[tr].T @ (y[tr].astype(float) - y[tr].mean()),
                )
                v = z[test] @ beta
            diff = v[: len(ps), None] - v[None, len(ps) :]
            score += sum((diff > 0).flat) + 0.5 * sum((diff == 0).flat)
            pairs += diff.size
        res.append(score / pairs)
    return dict(
        repeats=B,
        folds=k,
        mean_auc=np.mean(res),
        split_low=np.quantile(res, 0.025),
        split_high=np.quantile(res, 0.975),
        pair_evals_per_repeat=pairs,
    )


def platelets():
    c = pd.read_csv(geo(229083, "count_matrix.txt.gz"), index_col=0, sep=" ").T
    d = meta(geo(229083))
    t = d.title.str.split(" ").str[1]
    assert c.index.is_unique and list(t + "-" + t) == list(c.index)
    assert c.shape == (100, 4279)
    y = d["classification group"].eq("PreCapillary").values
    flag = t.str.startswith("Vumc-").values
    broader = t.str.lower().str.startswith("vumc-").values
    patt = t.str.replace(r"[0-9]+", "n", regex=True)
    most = patt.eq("Vumc-P-PH-n-n-TRn").values
    raw = c.values
    lib = np.c_[np.log2(raw.sum(1)), (raw > 0).mean(1)]
    z = np.log2(1 + c.div(c.sum(axis=1), axis=0) * 1e6)
    smap = mapexpr(z, symbols())
    extra = {}
    for k, gl in AXES.items():
        extra[k] = " ".join(q for q in gl if q in smap.columns)
    coverage = pd.DataFrame(
        [
            dict(panel=k, found=extra[k], n=len(extra[k].split()), requested=len(gl))
            for k, gl in AXES.items()
        ]
    )
    save(coverage, "platelet_coverage")
    rows = []
    qc = []
    for label, idx in [
        ("all", np.ones(len(y), bool)),
        ("case-insensitive prefix", broader),
        ("same prefix and case", flag),
        ("same full naming pattern", most),
    ]:
        g = y[idx]
        baseline = {
            "sample metadata only": flag[:, None].astype(float),
            "filtered library and detection": lib,
            "deposited transcript set": z.values,
        }
        for k in ["seven", "glycolysis", "circulating_matrix"]:
            if len(extra[k].split()) == len(AXES[k]):
                baseline[k] = smap[AXES[k]].values
        qc.append(
            dict(
                scope=label,
                n=len(g),
                pre=sum(g),
                post=sum(~g),
                name_auc=stats.mannwhitneyu(
                    flag[idx][g].astype(int), flag[idx][~g].astype(int)
                ).statistic
                / sum(g)
                / sum(~g),
                pre_median_library=np.median(raw[idx][g].sum(1)),
                post_median_library=np.median(raw[idx][~g].sum(1)),
            )
        )
        for name, x in baseline.items():
            r = split_auc(x[idx], g, np.random.default_rng(763421), B=50)
            rows.append(
                dict(
                    scope=label,
                    predictors=name,
                    features=x.shape[1],
                    n=len(g),
                    pre=sum(g),
                    post=sum(~g),
                    **r,
                )
            )
    save(qc, "platelet_provenance")
    save(rows, "platelet_validation")
    print(
        pd.DataFrame(rows)[["scope", "predictors", "n", "mean_auc"]]
        .round(4)
        .to_string(index=False)
    )


if __name__ == "__main__":
    artery()
    pressure()
    platelets()

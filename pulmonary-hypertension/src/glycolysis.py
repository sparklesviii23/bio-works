"""Look for robust abundance contrasts while keeping enzyme amount separate from metabolic flux."""

from lung import *
from fetch_protein import book
from scipy.optimize import linprog
from itertools import product

GL = ["PFKP", "ALDOA", "GAPDH", "ENO1", "PKM", "LDHA"]
COMMON = ["PFKP", "ALDOA", "GAPDH", "LDHA"]


def select():
    x = pd.read_excel("cache/geo/lung_Table2.xlsx", engine="calamine")
    g = x["Gene Name"]
    u = x[
        g.notna() & ~g.str.contains(";", na=True) & ~g.duplicated(keep=False)
    ].set_index("Gene Name")
    y = u.filter(like="LFQ intensity").T
    yield "lung PAH vs control", y, y.index.str.contains("Lun"), GL
    d = pd.read_excel(book(3), sheet_name=0, engine="calamine")
    g = d["Gene names"]
    u = d[
        d["Potential contaminant"].isna()
        & g.notna()
        & ~g.str.contains(";", na=True)
        & ~g.duplicated(keep=False)
    ].set_index("Gene names")
    y = u.filter(like="LFQ intensity").T
    for target, ref in [
        ("Decompense", "Compense"),
        ("Compense", "Controle"),
        ("Decompense", "Controle"),
    ]:
        z = y.loc[y.index.str.contains(" " + target) | y.index.str.contains(" " + ref)]
        yield (
            "RV " + target + " vs " + ref,
            z,
            z.index.str.contains(" " + target),
            COMMON,
        )


def sets(y, t, g, n=20000):
    z = standard(y)
    q = standard(pd.DataFrame(dict(mu=y.mean(), sd=np.log(y.std()))))
    ref = q.drop(t)
    dist, k = cKDTree(ref.values).query(q.loc[t].values, k=40)
    neigh = y.columns.get_indexer(ref.index)[k]
    score = z[t].mean(axis=1).values

    def eff(v):
        return (v[g].mean(0) - v[~g].mean(0)) / v.std(axis=0, ddof=1)

    v = eff(score)
    out = []
    for _ in range(24):
        j = neigh[np.arange(len(t))[None, :], rng.integers(40, size=(1000, len(t)))]
        j = j[(np.diff(np.sort(j, axis=1), axis=1) != 0).all(axis=1)]
        out.extend(eff(z.values[:, j].mean(axis=2)))
    out = np.array(out[:n])
    assert len(out) == n
    return dict(
        observed=v,
        n=n,
        ge=np.mean(out >= v),
        abs_ge=np.mean(abs(out) >= abs(v)),
        median=np.median(out),
        max_dist=dist.max(),
    )


def check():
    out = []
    mm = []
    quality = []
    for label, raw, g, gl in select():
        x = np.log2(raw.loc[:, (raw > 0).all(axis=0)])
        x = x.loc[:, x.std() > 1e-8]
        assert set(gl) <= set(x)
        s = x.median(axis=1)
        quality.append(
            dict(
                comparison=label,
                complete=x.shape[1],
                eligible=raw.shape[1],
                group1_median_lfq=s[g].median(),
                group0_median_lfq=s[~g].median(),
            )
        )
        y = x.sub(s, axis=0)
        # Permute labels on fixed, label-free transformations.
        panels = [gl] if gl == COMMON else [gl, COMMON]
        for j in panels:
            for name, a in [
                ("log2", x),
                ("median centered", y),
                ("within sample ranks", x.rank(axis=1, pct=True)),
            ]:
                out.append(dict(comparison=label, **test(a, g, j, name)))
                if name != "within sample ranks":
                    mm.append(
                        dict(
                            comparison=label,
                            model=name,
                            genes=" ".join(j),
                            **sets(a, j, g),
                        )
                    )
            for gene in j:
                out.append(
                    dict(
                        comparison=label,
                        **test(
                            y, g, [k for k in j if k != gene], "median omit " + gene
                        ),
                    )
                )
        for k in COMMON:
            out.append(dict(comparison=label, **test(y, g, [k], "median single " + k)))
    q = pd.DataFrame(out)
    q["q_all"] = bh(q.p)
    save(q, "glycolysis_stress")
    save(mm, "glycolysis_match")
    save(quality, "glycolysis_coverage")


def balance():
    # Normalized resource buckets. Units of ATP flux for glycolytic, oxygen per time for respiratory modes.
    keys = [
        "lactate route",
        "carbohydrate O2",
        "fatty acid O2",
        "other O2",
        "non-ATP O2",
    ]
    A = np.array(
        [
            [0, 1, 1, 1, 1],
            [1, 5, 106 / 23, 4, 0],
            [1, 0, 0, 0, 0],
            [0, 1, 0, 0, 0],
            [0, 0, 1, 0, 0],
        ]
    )
    witness = np.array([20.0, 8.0, 5.0, 4.0, 3.0])
    b = A @ witness
    bounds = [(0, 40), (0, 20), (0, 20), (0, 20), (0, 20)]
    out = []
    for m in range(1, 6):
        for i, k in enumerate(keys):
            c = np.eye(5)[i]
            lo = linprog(c, A_eq=A[:m], b_eq=b[:m], bounds=bounds, method="highs")
            hi = linprog(-c, A_eq=A[:m], b_eq=b[:m], bounds=bounds, method="highs")
            assert (
                lo.success
                and hi.success
                and lo.fun <= witness[i] + 1e-7
                and -hi.fun >= witness[i] - 1e-7
            )
            out.append(
                dict(
                    added=[
                        "O2",
                        "ATP",
                        "net lactate in ATP equivalents",
                        "carbohydrate O2 use",
                        "fatty acid O2 use",
                    ][m - 1],
                    equations=m,
                    rank=np.linalg.matrix_rank(A[:m]),
                    component=k,
                    low=lo.fun,
                    high=-hi.fun,
                    witness=witness[i],
                )
            )
    assert np.linalg.matrix_rank(A) == 5
    save(out, "flux_ranges")
    # Protein concentration alone can rise with unchanged, increased or decreased flux.
    ratios = []
    for factor in [1.8, 2.0, 3.0]:
        for theta0, theta1 in product([0.25, 0.5, 0.75], [0.1, 0.25, 0.5, 0.75]):
            ratios.append(
                dict(
                    abundance_ratio=factor,
                    active_fraction0=theta0,
                    active_fraction1=theta1,
                    flux_ratio=factor * theta1 / theta0,
                )
            )
    save(ratios, "flux_witness")


if __name__ == "__main__":
    check()
    balance()

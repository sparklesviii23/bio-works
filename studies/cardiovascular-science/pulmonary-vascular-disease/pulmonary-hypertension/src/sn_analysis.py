"""Patient is the experimental unit. Descriptive single-nucleus and spatial analyses."""

from common import *
from itertools import combinations
from scipy.spatial import cKDTree
import glob


def exact_diff(x, y):
    # absolute difference in means, permutation conditional on group size
    v = np.asarray(x)
    y = np.asarray(y, dtype=bool)

    def dif(m):
        return v[m].mean() - v[~m].mean()

    q = dif(y)
    null = np.array(
        [
            dif(np.isin(np.arange(len(y)), j))
            for j in combinations(range(len(y)), int(y.sum()))
        ]
    )
    return q, (np.abs(null) >= abs(q) - 1e-10).mean()


def nuclei():
    x = pd.concat(
        [pd.read_parquet(f) for f in sorted(glob.glob("cache/sn_*.parquet"))],
        ignore_index=True,
    )
    label = pd.read_parquet("cache/snrna_labels.parquet")
    assert (
        x.patient.nunique() == 11
        and x.cell_id.is_unique
        and x.cell_id.isin(label.cell_id).all()
    )
    label["present"] = label.cell_id.isin(x.cell_id)
    z = label.groupby(["group", "Names"]).present.agg(["size", "sum"]).reset_index()
    z["fraction"] = z["sum"] / z["size"]
    save(z, "sn_coverage")
    check = x.groupby(["group", "patient"]).size().rename("recovered").to_frame()
    check["released"] = label.groupby(["group", "patient"]).size()
    check["fraction"] = check.recovered / check.released
    check["raw_barcodes"] = x.groupby(["group", "patient"]).raw_barcodes.first()
    save(check.reset_index().drop(columns="patient"), "sn_donors")
    genes = [
        c
        for c in x.columns
        if c not in label.columns and c not in ["library", "features", "raw_barcodes"]
    ]
    z = x.groupby(["patient", "group", "Names"])[["library"] + genes].sum()
    cpm = z[genes].div(z.library, axis=0) * 1e6
    counts = x.groupby(["patient", "group", "Names"]).size()
    calls = x[genes].gt(0).groupby([x.patient, x.group, x.Names]).mean()
    cpmout = (
        cpm.reset_index()
        .groupby(["group", "Names"])
        .median(numeric_only=True)
        .drop(columns=["patient"])
    )
    save(cpmout.reset_index(), "sn_cpm")
    save(
        calls.reset_index().groupby(["group", "Names"])[genes].median().reset_index(),
        "sn_detected",
    )
    # Cell class contribution to observed transcripts. Avoid assuming that the number of captured nuclei is abundance.
    contributions = x.groupby(["patient", "Names"])[S].sum()
    fractions = contributions.div(contributions.groupby(level=0).transform("sum"))
    save(fractions.groupby("Names").median().reset_index(), "sn_contribution")
    out = []
    for typ in sorted(x.Names.unique()):
        c = cpm.xs(typ, level="Names")
        n = counts.xs(typ, level="Names")
        keep = (c.index.get_level_values("group") != "NF") & (n.values >= 20)
        c = c.loc[keep]
        if len(c) != 7:
            continue
        y = c.index.get_level_values("group") == "RVF"
        df = np.log2(c + 1)
        for k, gl in {
            **PANELS,
            **{g: [g] for g in S + ["BMPR2", "ACVRL1", "POSTN", "GPX4", "GLS", "NPPB"]},
        }.items():
            if df[gl].std().min() == 0:
                continue
            s = sc(df, gl)
            delta, p = exact_diff(s, y)
            out.append(
                dict(
                    cell=typ,
                    marker=k,
                    min_nuclei=int(n.loc[keep].min()),
                    n_RVF=sum(y),
                    n_pRV=sum(~y),
                    delta=delta,
                    p=p,
                    mean_RVF=s[y].mean(),
                    mean_pRV=s[~y].mean(),
                )
            )
    o = pd.DataFrame(out)
    o["q"] = bh(o.p)
    save(o, "sn_contrasts")
    print(
        o[o.marker == "seven"][["cell", "delta", "p", "q"]]
        .round(4)
        .to_string(index=False),
        flush=True,
    )
    # Exact mixture identity for mean gene CPM, two terms with symmetric ordering.
    # Per donor sum over types of RNA mass share * transcript CPM within type.
    x["broad"] = x.Names.where(x.Names.isin(["CM", "FB", "Myeloid", "EC"]), "other")
    g = x[x.group != "NF"].groupby(["patient", "group", "broad"])[["library"] + S].sum()
    w = g.library / g.library.groupby(level=0).transform("sum")
    r = g[S].div(g.library, axis=0) * 1e6
    data = []
    for a in x.loc[x.group == "RVF", "patient"].unique():
        for b in x.loc[x.group == "pRV", "patient"].unique():
            ar = r.loc[a, "RVF"]
            br = r.loc[b, "pRV"]
            aw = w.loc[a, "RVF"]
            bw = w.loc[b, "pRV"]
            one = (ar - br).mul((aw + bw) / 2, axis=0)
            two = (ar + br).mul((aw - bw) / 2, axis=0)
            direct = ar.mul(aw, axis=0) - br.mul(bw, axis=0)
            assert np.allclose(one + two, direct)
            for cell in one.index:
                for k in S:
                    data.append(
                        dict(
                            cell=cell,
                            gene=k,
                            within=one.at[cell, k],
                            mixture=two.at[cell, k],
                            total=direct.at[cell, k],
                        )
                    )
    v = pd.DataFrame(data).groupby(["cell", "gene"]).mean().reset_index()
    save(v, "sn_decomposition")
    save(
        v.groupby("gene")[["within", "mixture", "total"]].sum().reset_index(),
        "sn_decomposition_totals",
    )
    # Sensitivity to missing labels: eligible RVF/pRV donors, all omitted cells treated in two illustrative scenarios.
    a = (
        label[~label.present]
        .groupby(["patient", "group", "Names"])
        .size()
        .reindex(z.index, fill_value=0)
    )
    missing = []
    for typ in ("CM", "FB", "EC", "Myeloid"):
        u = z.xs(typ, level="Names")
        ix = u.index.get_level_values("group") != "NF"
        u = u[ix]
        prob = u.index.get_level_values("group") == "RVF"
        # Counterfactual missing-cell libraries equal to the donor/class observed mean.
        w = (a / counts).xs(typ, level="Names")[ix]
        for factor in (0, 1, 2):
            c = (
                u[S].div(u.library, axis=0).mul((1 + factor * w) / (1 + w), axis=0)
                * 1e6
            )
            delta, p = exact_diff(sc(np.log2(c + 1)), prob)
            missing.append(
                dict(cell=typ, relative_missing_expression=factor, delta=delta, p=p)
            )
    save(missing, "sn_missing")


def spatial():
    x = pd.read_csv("cache/geo/spatial_compact.csv.gz")
    assert x.patient.nunique() == 9 and len(x) == 568651
    assert not set(S + ["CTGF", "CYR61"]).intersection(
        Path("results/spatial_genes.txt").read_text().splitlines()
    )
    x.rename(columns={"cell_type_rctd_doublet": "cell"}, inplace=True)
    use = ["BMPR2", "NPPA", "NPPB", "DCN", "PDGFRA"]
    t = x.groupby(["patient", "group", "cell"])[["lib"] + use].sum()
    cpm = t[use].div(t.lib, axis=0) * 1e4
    save(cpm.groupby(["group", "cell"]).median().reset_index(), "spatial_cpm10k")
    rng = np.random.default_rng(20261216)
    data = []
    for j, (pat, f) in enumerate(x.groupby("patient")):
        assert f.group.nunique() == 1
        g = f.group.iloc[0]
        f = f.reset_index(drop=True)
        pos = f[["x_centroid", "y_centroid"]].to_numpy()
        types = f.cell.to_numpy()
        cm = (types == "CM") & (f.lib.to_numpy() > 0)
        idcm = np.flatnonzero(cm)
        tree = cKDTree(pos)
        dist, neighbors = tree.query(pos[cm], k=61)
        # Exclude self even for coincident coordinates.
        neighbors = neighbors[neighbors != idcm[:, None]].reshape(len(idcm), 60)
        target = f.loc[cm, ["NPPA", "NPPB"]].sum(axis=1).to_numpy()
        library = f.loc[cm, "lib"].to_numpy()
        response = np.log1p(1e4 * target / library)
        area = f.loc[cm, "cell_area"].to_numpy()

        def adjust(v):
            # Local centering, plus log library size, area and neighborhood radius.
            return v - np.bincount(block, v)[block] / np.bincount(block)[block]

        for k in (15, 30, 60):
            for res in [5, 10, 20] if k == 30 else [10]:
                span = np.ptp(pos, axis=0)
                grid = np.minimum(
                    res - 1, np.floor((pos[cm] - pos.min(axis=0)) / span * res)
                ).astype(int)
                block = grid[:, 0] * res + grid[:, 1]
                W = np.column_stack(
                    [
                        adjust(np.log(library)),
                        adjust(np.log1p(area)),
                        adjust(np.log1p(dist[:, k])),
                    ]
                )
                pr = np.linalg.pinv(W)

                def project(v):
                    v = adjust(v)
                    return v - W @ (pr @ v)

                ry = project(response)
                for cell in ["FB", "Myeloid"]:
                    measure = (types[neighbors[:, :k]] == cell).mean(axis=1)
                    rx = project(measure)
                    corr = rx @ ry / np.sqrt((rx @ rx) * (ry @ ry))
                    data.append(
                        dict(
                            donor=j + 1,
                            group=g,
                            cell=cell,
                            grid=res,
                            k=k,
                            n_cm=len(idcm),
                            corr=corr,
                        )
                    )
    d = pd.DataFrame(data)
    save(d, "spatial_correlations")
    res = []
    # Within-heart block centering does not make cells independent. Test signs across donors.
    for (ct, grid, k), s in d.groupby(["cell", "grid", "k"]):
        hi = s.group == "RVF"
        lo = s.group == "pRV"
        delta, p = exact_diff(s.loc[hi | lo, "corr"], hi[hi | lo])
        res.append(
            dict(
                cell=ct,
                grid=grid,
                k=k,
                n=len(s),
                median=s["corr"].median(),
                positive=(s["corr"] > 0).sum(),
                min=s["corr"].min(),
                max=s["corr"].max(),
                sign_p=stats.binomtest((s["corr"] > 0).sum(), len(s)).pvalue,
                delta=delta,
                p=p,
            )
        )
    q = pd.DataFrame(res)
    q["q_sign"] = bh(np.r_[q.sign_p, q.p])[: len(q)]
    q["q_group"] = bh(np.r_[q.sign_p, q.p])[len(q) :]
    save(q, "spatial_tests")
    print(q[(q.grid == 10) & (q.k == 30)].to_string(index=False))


if __name__ == "__main__":
    nuclei()
    spatial()

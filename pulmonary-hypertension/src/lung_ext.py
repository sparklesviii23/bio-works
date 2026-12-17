"""Sensitivity to RNA composition, public human protein tables and single-cell donor aggregates."""

from lung import *
from scipy import stats
from lungtables import sheets


def normalization():
    x, y, g = lung()
    c = pd.read_table(source(272776), low_memory=False)
    m = meta(geo(272776))
    m.index = m.description.str.replace(" ", "_")
    t = c[m.index]
    sel = c.gene_chr.ne("MT")
    # Relative-expression alternatives, not DESeq applied to noncounts.
    a = t.loc[sel].sum()
    b = t.loc[sel & c.gene_biotype.eq("protein_coding")].sum()
    core = t.loc[sel & (t > 1).all(axis=1)]
    ratio = (core.div(np.exp(np.log(core).mean(axis=1)), axis=0)).median()
    h = t.sum() - t.apply(lambda v: v.nlargest(20).sum())
    rows = []
    for label, tot in [
        ("FPKM sum all rows", t.sum()),
        ("nuclear FPKM sum", a),
        ("protein coding nuclear", b),
        ("trim top 20", h),
        ("median ratio, nonMT common FPKM above 1", ratio),
    ]:
        u = np.log2(1 + t.div(tot, axis=1) * tot.median())
        u.index = c.gene_name.replace({"CTGF": "CCN2", "CYR61": "CCN1"})
        u = u.groupby(level=0).mean().T
        r = test(u, g, S, label)
        r["median_scale_ratio"] = np.median(tot[g]) / np.median(tot[~g])
        rows.append(r)
    save(rows, "lung_normalization")
    # A purely descriptive sequencing composition diagnostic.
    p = (t.loc[~sel].sum() / t.sum()).values
    data = []
    for label, u in [
        ("mitochondrial fraction", p),
        ("log total", np.log2(t.sum().values)),
        ("both", np.c_[p, np.log2(t.sum().values)]),
    ]:
        data.append(dict(adjust=label, **estimate(sc(x), g, u)))
    save(data, "lung_comp_adjust")


def proteins():
    if not Path("cache/geo/lung_Table2.xlsx").exists():
        sheets()
    names = ["TGFBI", "PUS7", "CA1", "TNC", "GDF2", "BMP10", "ID1", "ID2", "ID3"]
    x, y, g = lung()
    d = pd.read_excel("cache/geo/lung_Table2.xlsx", engine="calamine")
    d["symbol"] = d["Gene Name"].replace({"CTGF": "CCN2", "CYR61": "CCN1"})
    d["adjusted"] = bh(d["P value"])
    ok = (
        d.symbol.notna()
        & ~d.symbol.duplicated(keep=False)
        & ~d.symbol.str.contains(";", na=True)
    )
    t = d[ok].set_index("symbol")
    rows = []
    for k in list(dict.fromkeys(names + focus)):
        r = dict(gene=k, RNA=False, protein=False)
        if k in x and x[k].std() > 0:
            z = test(x, g, [k], k)
            r.update(
                RNA=True,
                rna_mean_log_delta=x.loc[g, k].mean() - x.loc[~g, k].mean(),
                rna_perm_p=z["p"],
            )
        if k in t.index:
            a = t.loc[k].filter(like="LFQ intensity Lun").values.astype(float)
            b = t.loc[k].filter(like="LFQ intensity NC").values.astype(float)
            assert len(a) == len(b) == 8
            r.update(
                protein=True,
                protein_ratio=t.at[k, "Lun/NC"],
                reported_p=t.at[k, "P value"],
                q_over_table=t.at[k, "adjusted"],
                detected_pah=(a > 0).sum(),
                detected_control=(b > 0).sum(),
            )
            if np.all(a > 0) and np.all(b > 0):
                z = np.log2(np.r_[a, b])
                z = z - z.mean()
                obs = z[:8].mean() - z[8:].mean()
                r.update(
                    protein_mean_log_delta=obs,
                    protein_perm_p=np.mean(np.abs(perm(16, 8) @ z) >= abs(obs) - 1e-10),
                )
        rows.append(r)
    r = pd.DataFrame(rows)
    r["RNA_q_targets"] = bh(r["rna_perm_p"])
    r["protein_q_targets"] = bh(r["protein_perm_p"])
    save(r, "lung_protein")
    lf = t.filter(like="LFQ intensity").astype(float)
    cols = lf.columns.str.contains("Lun")
    ok = (lf > 0).all(axis=1)
    raw = np.log2(lf.loc[ok].T)
    out = []
    for k, gl in AXES.items():
        use = [g for g in gl if g in raw]
        if len(use) < 2:
            continue
        row = test(raw, cols, use, k)
        row["coverage"] = len(use) / len(gl)
        out.append(row)
    q = pd.DataFrame(out)
    q["q"] = bh(q.p)
    save(q, "lung_protein_axes")
    # Gene-wise direction check across all unambiguous and fully detected features.
    overlap = x.columns.intersection(raw.columns)
    r1 = x.loc[g, overlap].mean() - x.loc[~g, overlap].mean()
    r2 = raw.loc[cols, overlap].mean() - raw.loc[~cols, overlap].mean()
    save(
        [
            dict(
                table_rows=len(d),
                single_gene=len(t),
                complete_quantified=ok.sum(),
                overlap=len(r1),
                direction=(np.sign(r1) == np.sign(r2)).mean(),
                rho=stats.spearmanr(r1, r2).statistic,
            )
        ],
        "lung_omics",
    )


def sparse_sum(f):
    first = f.readline().split()
    assert first[0] == b"%%MatrixMarket" and first[2] == b"coordinate"
    line = f.readline()
    while line.startswith(b"%"):
        line = f.readline()
    r, c, n = map(int, line.split())
    y = np.zeros(r)
    num = np.zeros(r)
    m = 0
    while True:
        s = f.read(4 * 1024 * 1024)
        if not s:
            break
        if not s.endswith(b"\n"):
            s += f.readline()
        v = np.fromstring(s.decode("ascii"), sep=" ", dtype=np.int64).reshape(-1, 3)
        assert (
            v[:, 0].min() >= 1
            and v[:, 0].max() <= r
            and v[:, 1].min() >= 1
            and v[:, 1].max() <= c
            and v[:, 2].min() > 0
        )
        y += np.bincount(v[:, 0] - 1, weights=v[:, 2], minlength=r)
        num += np.bincount(v[:, 0] - 1, minlength=r)
        m += len(v)
    assert m == n
    return y, num, c


def pseudobulk(n=293580):
    x = meta(geo(n)).set_index("geo_accession")
    data = []
    coverage = []
    cell = []
    pool = []
    groups = []
    with tarfile.open(geo(n, "RAW.tar")) as q:
        for i, k in enumerate(x.index):
            names = [a for a in q.getnames() if a.startswith(k + "_")]

            def f(key):
                a = [t for t in names if key in t]
                assert len(a) == 1, (k, key, names)
                return gzip.GzipFile(fileobj=q.extractfile(a[0]))

            with f("features.tsv") as h:
                v = pd.read_table(h, header=None)
                gl = v.iloc[:, 1].replace({"CTGF": "CCN2", "CYR61": "CCN1"})
            with f("matrix.mtx") as h:
                y, nn, c = sparse_sum(h)
            with f("barcodes.tsv") as h:
                assert c == sum(1 for line in h)
            assert len(gl) == len(y)
            df = pd.DataFrame({"gene": gl, "tot": y, "num": nn}).groupby("gene").sum()
            data.append(df.tot)
            grp = x.loc[k, "sample condition" if n == 293580 else "disease state"]
            groups.append(grp)
            bat = names[0].split("_")[1] if n == 293580 else "not reported in file name"
            pool.append(bat)
            cell.append(
                dict(
                    group=grp,
                    pool=bat,
                    cells=c,
                    counts=y.sum(),
                    nnz=nn.sum(),
                    genes=len(gl),
                    n_detected=(y > 0).sum(),
                )
            )
            for gene in list(
                dict.fromkeys(
                    S + ["TGFBI", "PUS7", "BMPR2", "COL6A3", "COL18A1", "LTBP2", "TNC"]
                )
            ):
                if gene in df.index:
                    coverage.append(
                        dict(
                            group=grp,
                            gene=gene,
                            raw=df.at[gene, "tot"],
                            positive=df.at[gene, "num"],
                            cells=c,
                        )
                    )
    lib = pd.DataFrame(data).reset_index(drop=True)
    assert not lib.isna().any().any()
    z = np.log2(1 + lib.div(lib.sum(axis=1), axis=0) * 1e6)
    save(cell, "sc" + str(n) + "_counts")
    cov = (
        pd.DataFrame(coverage)
        .groupby(["group", "gene"])[["raw", "positive", "cells"]]
        .sum()
        .reset_index()
    )
    save(cov, "sc" + str(n) + "_coverage")
    Z = np.array(groups)
    results = []
    delete = []
    ctl = "Failed Donor" if n == 293580 else "healthy"
    cases = ["IPAH", "SSc-PAH", "pooled"] if n == 293580 else ["PF-associated PH"]
    for case in cases:
        sub = (Z == ctl) | (Z == case) if case != "pooled" else np.ones(len(Z), bool)
        g = Z[sub] != ctl
        y = z.loc[sub]
        for name, gg in {
            **AXES,
            **{v: [v] for v in ["TGFBI", "PUS7", "BMPR2", "ACVRL1"] + S},
        }.items():
            miss = [v for v in gg if v not in y or y[v].std() < 1e-12]
            if miss:
                results.append(dict(group=case, model=name, missing=" ".join(miss)))
                continue
            r = test(y, g, gg, name)
            r["group"] = case
            results.append(r)
            if name == "seven":
                for i in range(len(y)):
                    idx = np.arange(len(y)) != i
                    r = test(y.iloc[idx], g[idx], gg, name)
                    delete.append(dict(case=case, delta=r["delta"], g=r["g"], p=r["p"]))
    r = pd.DataFrame(results)
    r["q"] = bh(r.p)
    save(r, "sc" + str(n) + "_panels")
    if delete:
        save(
            pd.DataFrame(delete)
            .groupby("case")
            .agg(
                gmin=("g", "min"),
                gmax=("g", "max"),
                pmin=("p", "min"),
                pmax=("p", "max"),
            )
            .reset_index(),
            "sc" + str(n) + "_omit",
        )
    print(
        n,
        r.loc[
            r.model.isin(["seven", "TGFBI", "PUS7"]), ["group", "model", "delta", "p"]
        ]
        .round(4)
        .to_string(index=False),
    )


if __name__ == "__main__":
    normalization()
    proteins()
    pseudobulk()

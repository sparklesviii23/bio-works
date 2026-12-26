"""Cross-cohort exploratory RNA and protein checks. Same contrast orientation within each pair of measurements."""

from panels import *
from perturb import symbol_map
from clinical import datasets
from geo import geo
from collections import defaultdict
from itertools import product
from lesions import data as lesion_data, exact
import glob

rng = np.random.default_rng(35815399)
look = AXES["circulating_matrix"] + [
    "CA1",
    "NPPB",
    "COL1A1",
    "LOX",
    "LOXL2",
    "YAP1",
    "WWTR1",
    "CCN1",
    "CCN2",
]


def pah():
    mapping = symbol_map()[["ensembl_id", "symbol"]].dropna().drop_duplicates()
    mapping = (
        mapping[~mapping.ensembl_id.duplicated(keep=False)]
        .set_index("ensembl_id")
        .symbol
    )
    for study in ["198618", "240921"]:
        b = pd.read_parquet("cache/" + study + "_symbols.parquet")
        if study == "198618":
            d = pd.read_csv(
                PR / "p4/data/GSE198618_Normalized_Counts_RV_ALL.csv.gz", index_col=0
            )
            x = np.log2(1 + d[b.index])
        else:
            d = pd.read_parquet("cache/240921.parquet")
            x = np.log2(1 + d[b.index].div(d[b.index].sum(), axis=1) * 1e6)
        g = mapping.reindex(x.index)
        x.index = g
        x = x[x.index.notna()].groupby(level=0).mean().T
        assert np.allclose(x[S], np.log2(1 + b[S]) if study == "198618" else b[S])
        yield study, x, b.outcome.to_numpy().astype(bool)


def cteph():
    patients = pd.read_csv(PR / "p4/results/linked.csv").set_index("Patient ID")
    q = pd.read_table(PR / "p4/data/GSE249696_ext395_rnaseq.txt.gz", low_memory=False)
    m = q.iloc[:, 8:]
    x = np.log2(1 + m.div(m.sum(), axis=1) * 1e6)
    x.index = q.iloc[:, 1].replace({"CTGF": "CCN2", "CYR61": "CCN1"})
    x = x.groupby(level=0).mean().T
    pre = x[x.index.str.contains("BL")].copy()
    post = x[x.index.str.contains("FU")].copy()
    for t in (pre, post):
        t.index = t.index.str.extract(r"(\d+)", expand=False).astype(int)
        assert t.index.is_unique
    assert set(pre.index) == set(patients.index) and set(
        patients.index[patients.paired]
    ) <= set(post.index)
    # The published paired tissue indicator restricts the 24 follow-up profiles to 21.
    assert len(post) == 24 and patients.paired.sum() == 21
    post = post.loc[patients.index[patients.paired]]
    pre = pre.loc[patients.index]
    assert np.allclose(pre[S], patients[S])
    return patients, pre, post


def lvf():
    _, a = datasets()
    c = (
        pd.read_csv(geo(345645, "gene_counts.csv.gz"), index_col=0)
        .T.loc[a["sample"]]
        .reset_index(drop=True)
    )
    y = np.log2(1 + c.div(c.sum(axis=1), axis=0) * 1e6)
    return a, y


def compare():
    panels = {**AXES, "two_collagens": ["COL6A3", "COL18A1"], **{s: [s] for s in look}}
    rows = []
    coverage = []
    scores = []

    def series(label, x):
        for name, genes in panels.items():
            missing = [g for g in genes if g not in x or x[g].std() == 0]
            coverage.append(
                dict(
                    source=label,
                    panel=name,
                    n_target=len(genes),
                    missing=" ".join(missing),
                    n_missing=len(missing),
                )
            )
            if missing:
                continue
            yield name, genes, sc(x, genes)

    for study, x, g in pah():
        for k, gl, v in series(study, x):
            test = stats.mannwhitneyu(
                v[g], v[~g], method="exact" if v.nunique() == len(v) else "asymptotic"
            )
            rows.append(
                dict(
                    source=study,
                    contrast="decomp vs comp",
                    panel=k,
                    genes=" ".join(gl),
                    n=len(g),
                    n1=sum(g),
                    beta=v[g].mean() - v[~g].mean(),
                    rho=stats.spearmanr(v, g).statistic,
                    p=test.pvalue,
                    raw_log2_difference=(
                        x.loc[g, gl].mean() - x.loc[~g, gl].mean()
                    ).mean(),
                    **auc_ci(v, g, rng, n=3000),
                )
            )
    a, y = lvf()
    g = a.group.eq("RVF").astype(int)
    t = a["library prep_pool"]
    run = a["sequencing run"]
    X = pd.get_dummies(
        a[["library prep_pool", "sequencing run"]], drop_first=True, dtype=float
    )
    markers = pd.DataFrame(
        {k: sc(y, gs) for k, gs in [("fib", F), ("myo", K), ("endo", E)]}
    )
    for k, gl, v in series("345645", y):
        for label, j, c in [
            ("all", np.ones(len(g), bool), X),
            ("pool A", t == "A", pd.get_dummies(run, drop_first=True, dtype=float)),
            ("pool B", t == "B", pd.get_dummies(run, drop_first=True, dtype=float)),
            ("plus markers", np.ones(len(g), bool), pd.concat([X, markers], axis=1)),
        ]:
            if (
                k in ["fibroblast", "myocyte", "endothelial"]
                and label == "plus markers"
            ):
                continue
            cc = c.loc[j]
            cc = cc.loc[:, cc.std() > 0]
            gj = g.loc[j].astype(bool)
            rows.append(
                dict(
                    source="345645",
                    contrast=label,
                    panel=k,
                    genes=" ".join(gl),
                    n1=gj.sum(),
                    rho=stats.spearmanr(v[j], gj).statistic,
                    raw_log2_difference=(
                        y.loc[g.astype(bool) & j, gl].mean()
                        - y.loc[~g.astype(bool) & j, gl].mean()
                    ).mean(),
                    **estimate(v[j], gj, cc),
                )
            )
    d, pre, post = cteph()
    for k, gl, v in series("249696", pre):
        for term, scale in [("CI", -1), ("mPAP", 1), ("PVR", 1)]:
            j = d[term].notna()
            t = scale * d.loc[j, term]
            u = stats.spearmanr(v[j], t)
            rows.append(
                dict(
                    source="249696",
                    contrast="low CI" if scale < 0 else term,
                    panel=k,
                    genes=" ".join(gl),
                    n=sum(j),
                    rho=u.statistic,
                    p=u.pvalue,
                )
            )
        y2 = ((post[gl] - pre[gl].mean()) / pre[gl].std()).mean(axis=1)
        v2 = y2 - v.loc[y2.index]
        test = stats.wilcoxon(v2)
        rows.append(
            dict(
                source="249696",
                contrast="post septum vs baseline RV",
                panel=k,
                genes=" ".join(gl),
                n=len(v2),
                beta=v2.mean(),
                p=test.pvalue,
                raw_log2_difference=(post[gl] - pre.loc[post.index, gl]).mean().mean(),
            )
        )
    z, e, _ = lesion_data()
    cpm = np.log2(1 + e.div(z.total, axis=0) * 1e6)
    j = z["case"] & ~z.flag & z.region.isin(["Plx", "Intima+Media"])
    d = z[j]
    v = cpm[j].groupby([d.id, d.region]).mean()
    for k, gl, u in series("256539", v):
        delta = u.xs("Plx", level=1) - u.xs("Intima+Media", level=1)
        rows.append(
            dict(
                source="256539",
                contrast="plexiform vs intima/media",
                panel=k,
                genes=" ".join(gl),
                n=len(delta),
                beta=delta.mean(),
                p=exact(delta),
                raw_log2_difference=(
                    v.xs("Plx", level=1)[gl] - v.xs("Intima+Media", level=1)[gl]
                )
                .mean()
                .mean(),
            )
        )
    df = pd.DataFrame(rows)
    df["q_per_contrast"] = df.groupby(["source", "contrast"]).p.transform(bh)
    df["q_all"] = bh(df.p)
    save(df, "axis_results")
    save(coverage, "axis_coverage")
    out = []
    t = pd.read_csv("results/protein_tissue.csv").set_index("symbol")
    p = pd.read_csv("results/protein_plasma.csv").set_index("symbol")
    for s in look:
        item = {"gene": s}
        for source, label, h in [
            ("198618", "decomp vs comp", "PAH1"),
            ("240921", "decomp vs comp", "PAH2"),
            ("345645", "all", "LVF"),
            ("345645", "pool A", "LVF_A"),
            ("345645", "pool B", "LVF_B"),
            ("249696", "low CI", "CTEPH"),
            ("256539", "plexiform vs intima/media", "lesion"),
        ]:
            q = df[(df.panel == s) & (df.source == source) & (df.contrast == label)]
            if len(q) == 1:
                item[h + "_stat"] = q.iloc[0]["rho" if source == "249696" else "beta"]
                item[h + "_p"] = q.iloc[0].p
        if s in t.index:
            item.update(
                tissue_log2=t.at[s, "source_log2_mean_ratio"],
                tissue_q=t.at[s, "source_q"],
                tissue_detected=t.at[s, "delta_mean_log2_detected"],
            )
        if s in p.index:
            item.update(plasma_npx=p.at[s, "diff"], plasma_adjusted=p.at[s, "q"])
        out.append(item)
    save(out, "axis_bridge")
    print(
        df.query("panel=='circulating_matrix'")[
            ["source", "contrast", "beta", "rho", "p", "q_per_contrast"]
        ]
        .round(4)
        .to_string(index=False),
        flush=True,
    )


def lineage():
    x = pd.concat(
        [pd.read_parquet(f) for f in sorted(glob.glob("cache/sn_*.parquet"))],
        ignore_index=True,
    )
    assert x.LTBP2.notna().all() and x.patient.nunique() == 11
    g = [k for k in focus if k in x]
    vals = x.groupby(["patient", "Names"])[g].sum()
    tot = x.groupby("patient")[g].sum()
    a = vals.div(tot, level="patient", axis=0)
    out = []
    for gene in g:
        y = a[gene].unstack()
        for cell, t in y.items():
            out.append(
                dict(
                    gene=gene,
                    lineage=cell,
                    donors=t.notna().sum(),
                    median=t.median(),
                    q25=t.quantile(0.25),
                    q75=t.quantile(0.75),
                    total_raw=tot[gene].sum(),
                )
            )
    df = pd.DataFrame(out)
    save(df, "axis_lineage")


if __name__ == "__main__":
    compare()

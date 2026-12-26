"""Experimental animals are the independent units in GEO GSE42579."""

from panels import *
from perturb import symbol_map
from geo import geo, meta
from pathlib import Path
from itertools import combinations
import urllib.request, gzip, sqlite3
from bioc import db


def agilent():
    out = Path("cache/geo/platform4135.table.gz")
    if not out.exists():
        url = "https://ftp.ncbi.nlm.nih.gov/geo/platforms/GPL4nnn/GPL4135/soft/GPL4135_family.soft.gz"
        alt = out.with_name("GPL4135_family.soft.gz")
        file = (
            alt.open("rb") if alt.exists() else urllib.request.urlopen(url, timeout=140)
        )
        with (
            file,
            gzip.GzipFile(fileobj=file) as f,
            gzip.open(out.with_suffix(".part"), "wb") as h,
        ):
            for l in f:
                if l.startswith(b"!platform_table_begin"):
                    break
            for l in f:
                if l.startswith(b"!platform_table_end"):
                    break
                h.write(l)
            else:
                raise ValueError("incomplete platform")
        out.with_suffix(".part").replace(out)
    return pd.read_table(
        out,
        index_col=0,
        usecols=[
            "ID",
            "GENE",
            "GENE_SYMBOL",
            "REFSEQ",
            "GB_ACC",
            "ENSEMBL_ID",
            "CONTROL_TYPE",
        ],
        dtype={"GENE": str},
        low_memory=False,
    )


def ann():
    d = agilent()
    ref = symbol_map("Rn")
    ref["symbol"] = ref.symbol.str.upper()
    h = ref.drop_duplicates("gene_id").set_index("gene_id").symbol
    with sqlite3.connect(db("org.Rn.eg.db", "3.21.0")) as con:
        q = pd.read_sql(
            "select genes.gene_id,refseq.accession from genes join refseq using (_id)",
            con,
        )
    q = q.drop_duplicates()
    q = q[~q.accession.duplicated(keep=False)].set_index("accession").gene_id.map(h)
    em = ref.dropna().drop_duplicates()
    em = em[~em.ensembl_id.duplicated(keep=False)].set_index("ensembl_id").symbol
    keys = pd.DataFrame(
        {
            "id": d.GENE.map(h),
            "ensembl": d.ENSEMBL_ID.map(em),
            "refseq": d.REFSEQ.str.split(".").str[0].map(q),
        }
    )
    g = keys.bfill(axis=1).iloc[:, 0].copy()
    conflict = (keys.notna() & keys.ne(g, axis=0)).any(axis=1)
    g[conflict | d.CONTROL_TYPE.isin(["pos", "neg"])] = None
    info = d.assign(symbol=g, conflict=conflict)
    save(
        info[
            info.symbol.isin(focus) | info.GENE_SYMBOL.str.upper().isin(focus)
        ].reset_index(),
        "suhx_mapping",
    )
    return g


def arrays(g):
    m = meta(geo(42579)).set_index("geo_accession")
    assert (
        set(m.label_ch1) == {"Cy5"}
        and set(m.label_ch2) == {"Cy3"}
        and m.source_name_ch2.nunique() == 1
    )
    m["arm"] = m.title.str.replace(r" RV Animal.*", "", regex=True)
    m["rat"] = m.source_name_ch1
    assert (
        m.groupby("rat").arm.nunique().max() == 1
        and m.groupby("arm").rat.nunique().eq(6).all()
    )
    raw = pd.read_table(geo(42579), index_col=0, comment="!").loc[:, m.index]
    assert raw.index.is_unique and raw.index.isin(g.index).all()
    x = raw.groupby(g).median().T
    y = x.groupby(m.rat).mean()
    cond = m.groupby("rat").arm.first()
    save(
        [
            dict(
                arm=k,
                arrays=len(v),
                animals=v.rat.nunique(),
                probes=len(raw),
                mapped_probes=g.reindex(raw.index).notna().sum(),
                mapped_genes=len(y.columns),
                complete_genes=y.notna().all().sum(),
            )
            for k, v in m.groupby("arm")
        ],
        "suhx_counts",
    )
    return y.loc[:, y.notna().all()], cond


def assignment(n=12, n1=6):
    groups = np.array(list(combinations(range(n), n1)))
    a = np.full((len(groups), n), -1 / (n - n1))
    a[np.arange(len(groups))[:, None], groups] = 1 / n1
    return a


def run():
    y, arm = arrays(ann())
    rows = []
    coverage = []
    profile = []
    zref = {}
    for name, p in AXES.items():
        coverage.append(
            dict(
                panel=name,
                requested=len(p),
                present=len(set(p) & set(y.columns)),
                missing=" ".join(k for k in p if k not in y),
            )
        )
    save(coverage, "suhx_coverage")
    for a, b in [
        ("SuHx", "Hypoxia"),
        ("SuHx", "Normal"),
        ("Hypoxia", "Normal"),
        ("SuHx Carvedilol", "SuHx"),
    ]:
        x = pd.concat([y[arm == a], y[arm == b]])
        assert len(x) == 12
        z = standard(x)
        z = z.loc[:, z.notna().all()]
        A = assignment()
        for name, p in AXES.items():
            present = [k for k in p if k in z]
            if len(present) < 2:
                continue
            for drop in [""] + (present if name == "seven" else []):
                cols = [k for k in present if k != drop]
                s = z[cols].mean(axis=1).values
                v = A @ s
                rows.append(
                    dict(
                        group1=a,
                        group0=b,
                        panel=name,
                        omitted=drop,
                        genes=" ".join(cols),
                        coverage=len(cols) / len(p),
                        difference=v[0],
                        p=np.mean(np.abs(v) >= abs(v[0]) - 1e-10),
                        auc=stats.mannwhitneyu(s[:6], s[6:]).statistic / 36,
                    )
                )
        zref[a + " vs " + b] = z
    r = pd.DataFrame(rows)
    for (a, b), v in r[r.omitted == ""].groupby(["group1", "group0"]):
        r.loc[v.index, "q"] = bh(v.p)
    save(r, "suhx_panels")
    from multiome import pah
    from scipy.stats import rankdata

    for study, x, high in pah():
        z = standard(x)
        effect = z[high].mean() - z[~high].mean()
        for k, r in zref.items():
            common = r.columns.intersection(effect.dropna().index)
            for panel, genes in [
                ("panel set", focus),
                ("seven", S),
                ("shared symbols", common),
            ]:
                cm = common.intersection(genes)
                if len(cm) < 3:
                    continue
                yi = effect[cm].values
                # Center each gene across animals. Correlate standardized group differences.
                rr = r[cm].to_numpy()
                # With 12 rats there are 924 allocations. Pearson on fixed human vector does not require full B x genes storage.
                yh = yi - yi.mean()
                ss = rr - rr.mean(axis=1, keepdims=True)
                denom = np.sqrt(
                    np.einsum("ij,ij->i", A @ (ss @ ss.T), A)
                ) * np.linalg.norm(yh)
                coef = (A @ (ss @ yh)) / denom
                rho = stats.spearmanr(A[0] @ rr, yi).statistic
                assert np.isclose(coef[0], np.corrcoef(A[0] @ rr, yi)[0, 1])
                profile.append(
                    dict(
                        human=study,
                        rat=k,
                        panel=panel,
                        genes=len(cm),
                        r=coef[0],
                        rho=rho,
                        p=np.mean(abs(coef) >= abs(coef[0]) - 1e-10),
                    )
                )
    u = pd.DataFrame(profile)
    u["q"] = bh(u.p)
    save(u, "suhx_cross")


if __name__ == "__main__":
    run()

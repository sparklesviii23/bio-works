"""Public human cell data and rodent expression transfer. No intervention simulated in people."""

from common import *
from geo import *
from bioc import db
from lesions import exact
from sn_analysis import exact_diff
import sqlite3, io
import re


def symbol_map(organism="Hs"):
    with sqlite3.connect(db(f"org.{organism}.eg.db", "3.21.0")) as con:
        query = "select genes.gene_id,gene_info.symbol,ensembl.ensembl_id from genes join gene_info using (_id) left join ensembl using (_id)"
        return pd.read_sql(query, con).drop_duplicates()


def microarray():
    h = symbol_map().drop_duplicates("gene_id").set_index("gene_id").symbol
    with sqlite3.connect(db("hugene20sttranscriptcluster.db", "8.8.0")) as con:
        d = pd.read_sql("select probe_id,gene_id from probes where is_multiple=0", con)
    d["symbol"] = d.gene_id.map(h)
    d.probe_id = d.probe_id.astype(int)
    d = d.dropna().drop_duplicates("probe_id", keep=False)
    m = meta(geo(75793)).set_index("geo_accession")
    t = pd.read_table(geo(75793), comment="!", index_col=0)
    assert m.index.equals(t.columns)
    h = t.join(d.set_index("probe_id")["symbol"], how="inner")
    raw = h.groupby("symbol").median().T
    save(d[d.symbol.isin(S + ["GLS", "GLS2", "LDHA", "GLUL"])], "paec_probe_map")
    ix = m.title.str.extract(
        r"(siNC|siGLS) on (soft|stiff) matrix, biological replicate (\d)"
    ).set_axis(["treat", "stiff", "rep"], axis=1)
    assert ix.notna().all().all() and not ix.duplicated().any()
    raw.index = pd.MultiIndex.from_frame(ix)
    panels = {
        "seven": S,
        "matrix3": A,
        "CCN": ["CCN1", "CCN2"],
        "metabolic": M,
        "EC": E,
    }
    panels.update({s: [s] for s in S + ["GLS", "GLS2", "LDHA", "GLUL", "HK2"]})
    data = []
    for name, p in panels.items():
        if not set(p) <= set(raw):
            print("omitted", name, set(p) - set(raw))
            continue
        y = (sc(raw, p) if len(p) > 1 else raw[p[0]]).unstack(["treat", "stiff"])
        a = y["siNC", "stiff"] - y["siNC", "soft"]
        b = y["siGLS", "stiff"] - y["siGLS", "soft"]
        for k, r in [
            ("stiffness in control", a),
            ("stiffness in GLS perturbation", b),
            ("interaction", b - a),
            ("GLS perturbation in stiff", y["siGLS", "stiff"] - y["siNC", "stiff"]),
            ("GLS perturbation in soft", y["siGLS", "soft"] - y["siNC", "soft"]),
        ]:
            data.append(
                dict(
                    test=k,
                    marker=name,
                    n=len(r),
                    delta=r.mean(),
                    unit="array value" if len(p) == 1 else "mean z",
                    low=r.min(),
                    high=r.max(),
                    p=exact(r),
                )
            )
    a = pd.DataFrame(data)
    a["q"] = bh(a.p)
    save(a, "paec_stiffness")
    print(
        a[
            a.marker.isin(["seven", "GLS", "CCN"])
            & a.test.isin(
                ["interaction", "stiffness in control", "GLS perturbation in stiff"]
            )
        ][["marker", "test", "delta", "p"]].to_string(index=False),
        flush=True,
    )


def active():
    d = pd.read_excel(
        geo(163456, "YAP_TAZ_processedRNAseqData.xlsx"),
        usecols=[1] + list(range(18, 33)),
        index_col=0,
    )
    d.index = d.index.to_series().replace({"CTGF": "CCN2", "CYR61": "CCN1"})
    x = np.log2(d.div(d.sum(axis=0), axis=1) * 1e6 + 1)
    x = x.loc[~x.index.duplicated(keep=False)].T
    g = x.index.str.rsplit("_", n=1).str[0]
    out = []
    for k, gl in {
        "matrix3": A,
        "CCN": ["CCN1", "CCN2"],
        "EC": E,
        "metabolic": M,
        "seven": S,
        **{j: [j] for j in S + ["GLS", "ID1", "ACVRL1", "BMPR2"]},
    }.items():
        if not set(gl) <= set(x):
            continue
        s = sc(x, gl) if len(gl) > 1 else x[gl[0]]
        for hi in ["YAP", "TAZ"]:
            for lo in ("CTRL", hi + "-dOE"):
                ix = g.isin([hi, lo])
                y = g[ix] == hi
                assert y.sum() == 3 and (~y).sum() == 3
                delta, p = exact_diff(s[ix], y)
                out.append(
                    dict(
                        readout=k,
                        contrast=hi + "-" + lo,
                        unit="log2(CPM+1)" if len(gl) == 1 else "mean z",
                        effect=delta,
                        p=p,
                    )
                )
    o = pd.DataFrame(out)
    o["q"] = bh(o.p)
    save(o, "yap_perturbation")
    print(
        o[o.readout.isin(["matrix3", "CCN"])].round(4).to_string(index=False),
        flush=True,
    )


def carriers():
    with gzip.open(PR / "p3/data/p570.gz", "rt", errors="replace") as f:
        for l in f:
            if l.startswith("!platform_table_begin"):
                break
        info = pd.read_table(f, usecols=[0, 2], nrows=54675, index_col=0)
    ids = info.index[info["Gene symbol"] == "BIRC3"]
    m = meta(geo(10767))
    x = pd.read_table(geo(10767), index_col=0, comment="!").loc[ids, m.geo_accession].T
    assert len(ids) > 0 and x.shape[0] == 7
    g = m.title.str.contains("no clinical disease").values
    o = []
    for k in ids:
        v = np.log2(x[k].values + 1)
        obs, p = exact_diff(v, g)
        o.append(
            dict(
                probe=k,
                n_carrier=int(g.sum()),
                n_affected=int((~g).sum()),
                difference_unaffected_minus_affected=obs,
                descriptive_label_p=p,
            )
        )
    save(o, "birc3_alternate")


def animal():
    a = symbol_map("Rn")
    a.symbol = a.symbol.str.upper()
    a = a[a.symbol.isin(S + N + M)].dropna().drop_duplicates(["symbol", "ensembl_id"])
    save(a, "rat_map")
    data = []
    for i, filename in [
        (240923, "processed-data-mct.xlsx"),
        (242014, "processed-data-pab.xlsx"),
    ]:
        m = meta(geo(i))
        m.index = m.title.str.extract(r"[\[\(]([^\]\)]+)[\]\)]")[0]
        assert m.index.is_unique
        for j in [1, 2] if i == 240923 else [1]:
            c = pd.read_excel(geo(i, filename), sheet_name=j, index_col=0)
            ids = m.index.intersection(c.columns)
            assert len(ids) == c.shape[1], (ids, c.columns)
            q = m.loc[ids].copy()
            labels = (q["condition"] if i == 240923 else q["tissue type"]).str.lower()
            dq = ~labels.str.contains("control")
            if i == 240923 and j == 1:
                dq &= ~labels.str.contains("early")
            g = (labels[dq].str.contains("decomp")).to_numpy()
            assert 0 < g.sum() < len(g)
            y = np.log2(c.div(c.sum(axis=0), axis=1) * 1e6 + 1)
            y = (
                y.loc[y.index.intersection(a.ensembl_id)]
                .rename(index=a.set_index("ensembl_id").symbol.to_dict())
                .T
            )
            assert y.columns.is_unique
            y = y.loc[q[dq].index]
            for k, gl in {
                **{"seven": S, "matrix3": A, "natriuretic": N, "metabolic": M},
                **{g: [g] for g in S},
            }.items():
                if not set(gl) <= set(y):
                    print("omitted", i, j, k, set(gl) - set(y))
                    continue
                v = sc(y, gl)
                p = stats.mannwhitneyu(v[g], v[~g], method="exact").pvalue
                data.append(
                    dict(
                        study=i,
                        batch=j,
                        readout=k,
                        n_decomp=g.sum(),
                        n_comp=(~g).sum(),
                        effect=v[g].mean() - v[~g].mean(),
                        auc=stats.mannwhitneyu(v[g], v[~g]).statistic
                        / (g.sum() * (~g).sum()),
                        p=p,
                    )
                )
    o = pd.DataFrame(data)
    o["q"] = bh(o.p)
    save(o, "rat_transfer")
    print(o[o.readout == "seven"].round(4).to_string(index=False), flush=True)


def catheter():
    ann = symbol_map().drop_duplicates("gene_id")
    ann.gene_id = ann.gene_id.astype(int)
    h = ann.set_index("gene_id").symbol
    m = meta(PR / "p3/data/m243193.gz").set_index("description")
    m["id"] = m.title.str.extract(r"(PAEC_\d+)")[0]
    m["group"] = m["ph group/control"]
    m["cpc"] = m["ph subtype"].eq("CpcPH")
    data = []
    for i in [1, 2]:
        c = pd.read_csv(
            geo(243193, f"PAEC_RNAseq_Counts_GEO{i}.09.11.23.csv.gz"), index_col=0
        )
        cols = c.columns.intersection(m.index)
        y = np.log2(c[cols].div(c[cols].sum(axis=0), axis=1) * 1e6 + 1)
        y.index = h.reindex(y.index).to_numpy()
        y = y[y.index.notna() & ~y.index.duplicated(keep=False)]
        gl = list(
            dict.fromkeys(
                S + E + M + ["ID1", "ID2", "ID3", "ACVRL1", "BMPR2", "ENG", "BIRC3"]
            )
        )
        assert set(S) <= set(y.index)
        data.append(y.reindex(gl).T.assign(source=i))
    d = pd.concat(data)
    assert d.index.is_unique and set(d.index) == set(m.index)
    r = m.join(d)
    assert r.groupby("id").group.nunique().max() == 1
    grouped = r.groupby("id")[gl].mean()
    s = r.groupby("id")[["group", "source", "cpc"]].first()
    grp = s.group.eq("Group 2 PH")
    y = s.cpc.loc[grp].values
    # Blank subtype does not prove IpcPH. Release metadata conflicts with article counts.
    out = []
    for k, genes in {
        "seven": S,
        "matrix3": A,
        "BMP": ["ID1", "ID2", "ID3"],
        "metabolic": M,
        "EC": E,
        **{j: [j] for j in gl},
    }.items():
        if grouped.loc[grp, genes].isna().any().any():
            continue
        v = sc(grouped.loc[grp], genes)
        effect, p = exact_diff(v, y)
        out.append(
            dict(readout=k, n_tagged=y.sum(), n_untyped=(~y).sum(), delta=effect, p=p)
        )
    a = pd.DataFrame(out)
    a["q"] = bh(a.p)
    save(a, "catheter_group2")
    save(
        s.groupby(["group", "source", "cpc"]).size().rename("labels").reset_index(),
        "catheter_counts",
    )
    print(a.head(2).to_string(index=False), flush=True)


if __name__ == "__main__":
    import sys

    for name in sys.argv[1:] or [
        "microarray",
        "active",
        "carriers",
        "animal",
        "catheter",
    ]:
        {
            "microarray": microarray,
            "active": active,
            "carriers": carriers,
            "animal": animal,
            "catheter": catheter,
        }[name]()

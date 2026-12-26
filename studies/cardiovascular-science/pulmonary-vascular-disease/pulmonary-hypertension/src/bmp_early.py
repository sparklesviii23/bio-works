"""Reanalyse paired human PAEC early response. Effects share a PBS reference within each cell line."""

from perturb import symbol_map
from geo import *


def reference():
    url = "https://ftp.ncbi.nlm.nih.gov/geo/platforms/GPL17nnn/GPL17692/soft/GPL17692_family.soft.gz"
    out = Path("cache/geo/platform17692.table.gz")
    if not out.exists():
        active = False
        with (
            urllib.request.urlopen(url, timeout=160) as req,
            gzip.GzipFile(fileobj=req) as g,
            gzip.open(out.with_suffix(".part"), "wb") as h,
        ):
            for line in g:
                if line.startswith(b"!platform_table_begin"):
                    active = True
                if active:
                    h.write(line)
                if line.startswith(b"!platform_table_end"):
                    break
            else:
                raise ValueError("incomplete platform")
        out.with_suffix(".part").replace(out)
    return out


from common import *
from bioc import db
from lesions import exact
from panels import focus
import sqlite3


def mapping():
    h = symbol_map().drop_duplicates("gene_id").set_index("gene_id").symbol
    with sqlite3.connect(db("hugene20sttranscriptcluster.db", "8.8.0")) as con:
        d = pd.read_sql("select probe_id,gene_id from probes where is_multiple=0", con)
    d["symbol"] = d.gene_id.map(h)
    d.probe_id = d.probe_id.astype(int)
    d = d.dropna().drop_duplicates("probe_id", keep=False)
    m = meta(geo(134890)).set_index("geo_accession")
    t = pd.read_table(geo(134890), comment="!", index_col=0)
    assert m.index.equals(t.columns) and d.probe_id.isin(t.index).all()
    # Check Entrez IDs against the exact platform used in this experiment.
    keep = {}
    ids = set(d.loc[d.symbol.isin(focus), "probe_id"])
    with gzip.open(reference(), "rt", errors="replace") as f:
        for line in f:
            if not line.startswith(("!", "#", "^")):
                k = line.split("\t", 1)[0]
                if k.isnumeric() and int(k) in ids:
                    keep[int(k)] = line.split("\t")[7]
    good = []
    for i, rec in d.iterrows():
        if rec.symbol not in focus:
            continue
        row = keep.get(rec.probe_id, "")
        good.append(
            dict(
                probe=rec.probe_id,
                symbol=rec.symbol,
                entrez=rec.gene_id,
                platform_id_present=bool(row),
                platform_entrez=bool(
                    re.search(r"(?<!\d)" + rec.gene_id + r"(?!\d)", row)
                ),
            )
        )
    save(good, "paec_bmp_annotation")
    assert all(
        x["platform_entrez"] for x in good if x["symbol"] in ["ID1", "ID2", "ID3"]
    )
    h = t.join(d.set_index("probe_id")["symbol"], how="inner")
    raw = h.groupby("symbol").median().T
    ix = m.title.str.extract(
        r"(pro-BMP10|pro-BMP9|PBS) treatment, PAEC line (\d)"
    ).set_axis(["treat", "line"], axis=1)
    assert ix.notna().all().all() and not ix.duplicated().any()
    raw.index = pd.MultiIndex.from_frame(ix)
    return raw


def main():
    x = mapping()
    a = x.loc["pro-BMP9"] - x.loc["PBS"]
    b = x.loc["pro-BMP10"] - x.loc["PBS"]
    out = []
    for m, v in [("BMP9 - PBS", a), ("BMP10 - PBS", b), ("BMP9 - BMP10", a - b)]:
        for k in [
            "IDmean",
            "ID1",
            "ID2",
            "ID3",
            "BMPR2",
            "ACVRL1",
            "ENG",
            "CXCL12",
            "SMAD6",
            "SMAD7",
            "CCN1",
            "CCN2",
            "KLF2",
            "CYP1B1",
            "BIRC3",
            "LTBP2",
            "POSTN",
            "LOX",
            "LOXL2",
            "COL1A1",
            "YAP1",
            "WWTR1",
        ]:
            if k not in x and k != "IDmean":
                continue
            u = v[["ID1", "ID2", "ID3"]].mean(axis=1) if k == "IDmean" else v[k]
            ci = stats.ttest_1samp(u, 0).confidence_interval()
            c90 = stats.ttest_1samp(u, 0).confidence_interval(0.9)
            out.append(
                dict(
                    readout=k,
                    contrast=m,
                    n=len(u),
                    log2_change=u.mean(),
                    low=ci.low,
                    high=ci.high,
                    low90=c90.low,
                    high90=c90.high,
                    pos=(u > 0).sum(),
                    min=u.min(),
                    max=u.max(),
                    p=exact(u),
                )
            )
    save(out, "paec_bmp")
    rows = []
    for k, j in [
        ("all", np.ones(x.shape[1], dtype=bool)),
        ("mean > 5", x.mean().values > 5),
        ("exclude ID trio", ~x.columns.isin(["ID1", "ID2", "ID3"])),
    ]:
        for same in [True, False]:
            pairs = [(i, r) for i in range(4) for r in range(4) if (r == i) == same]
            rho = [
                stats.spearmanr(a.iloc[i, j], b.iloc[r, j]).statistic for i, r in pairs
            ]
            pc = [
                stats.pearsonr(a.iloc[i, j], b.iloc[r, j]).statistic for i, r in pairs
            ]
            rows.append(
                dict(
                    set=k,
                    genes=j.sum(),
                    same_line=same,
                    comparisons=len(rho),
                    median_rho=np.median(rho),
                    min_rho=min(rho),
                    max_rho=max(rho),
                    median_pearson=np.median(pc),
                    rho_mean_effect=stats.spearmanr(
                        a.iloc[:, j].mean(), b.iloc[:, j].mean()
                    ).statistic,
                )
            )
    save(rows, "paec_bmp_correlation")
    print(
        pd.DataFrame(out).query("readout == 'IDmean'").round(4).to_string(index=False)
    )


if __name__ == "__main__":
    main()

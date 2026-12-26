"""Rejoin 220 human lung regions to public DCC and count matrix, blinded to effect size."""

from common import *
from bioc import *
from geo import *
from itertools import product
import json, io, zipfile, tarfile, gzip, hashlib


def codebook():
    with tarfile.open(bioc("GeomxTools", "3.12.1", "bioc")) as t:
        z = zipfile.ZipFile(
            io.BytesIO(
                t.extractfile(
                    "GeomxTools/inst/extdata/DSP_Proteogenomics_Example_Data/pkcs.zip"
                ).read()
            )
        )
        b = z.read("pkcs/Hs_R_NGS_WTA_v1.0.pkc")
        assert hashlib.md5(b).hexdigest() == "46ed2c63a88f12c64e9ba6f7841b0d27"
        spec = json.loads(b)["Targets"]
    tab = pd.DataFrame(
        [
            dict(probe=p["RTS_ID"], symbol=a["DisplayName"], category=a["CodeClass"])
            for a in spec
            for p in a["Probes"]
        ]
    ).set_index("probe")
    tab.symbol = tab.symbol.replace({"CTGF": "CCN2", "CYR61": "CCN1"})
    assert tab.index.is_unique
    return tab


def data():
    tb = codebook()
    z = meta(geo(256539))
    z.index = (
        z.supplementary_file.str.split("_DSP-")
        .str[-1]
        .apply(lambda s: "DSP-" + s.removesuffix(".gz"))
    )
    z["id"] = z.individuial
    z["region"] = z.title.str.split("-").str[1]
    z["case"] = z.source_name_ch1.eq("IPAH Lung")
    c = pd.read_table(geo(256539, "matrix_raw.txt.gz"), index_col=0)
    assert c.columns.is_unique and z.index.is_unique and set(c.columns) == set(z.index)
    assert c.index.is_unique and set(tb.index) == set(c.index)
    c = c.loc[tb.index, z.index]
    # Check every raw observation against the DCC release, not only column order.
    seen = set()
    omitted = 0
    with tarfile.open(geo(256539, "RAW.tar")) as t:
        for i in t:
            if not i.name.endswith(".dcc.gz"):
                continue
            k = i.name.split("_", 1)[1].removesuffix(".gz")
            assert k not in seen
            seen.add(k)
            raw = gzip.decompress(t.extractfile(i).read()).decode()
            lines = (
                raw.split("<Code_Summary>")[1]
                .split("</Code_Summary>")[0]
                .strip()
                .splitlines()
            )
            vals = dict(
                (i.strip().split(",")[0], int(i.strip().split(",")[1]))
                for i in lines
                if i.startswith("RTS")
            )
            assert set(vals) <= set(c.index)
            omitted += len(c) - len(vals)
            assert np.array_equal(
                pd.Series(vals).reindex(c.index, fill_value=0).values, c[k].values
            ), k
    assert len(seen) == len(z)
    neg = c[tb.category == "Negative01"].T
    e = c[tb.category == "Endogenous01"].rename(index=tb.symbol.to_dict()).T
    assert e.columns.is_unique
    z["total"] = e.sum(axis=1)
    z["q3"] = e.quantile(0.75, axis=1)
    z["neg"] = neg.mean(axis=1)
    z["neg_sd"] = neg.std(axis=1)
    z["noise"] = z.neg + 2 * z.neg_sd
    z["flag"] = (z.total <= 0) | (z.q3 <= 0)
    a = (
        pd.read_table(geo(256539), comment="!", index_col=0)
        .T.loc[z.geo_accession]
        .copy()
    )
    a.index = e.index
    common = e.columns.intersection(a.columns)
    print(
        c.shape,
        len(common),
        a.columns.intersection(S).tolist(),
        z.flag.sum(),
        z.id.nunique(),
        flush=True,
    )
    # Agreement of raw CPM with released RUVIII for shared genes, diagnostic only.
    v = np.log2(e.div(z.total, axis=0) * 1e6 + 1)
    corr = v[common].corrwith(a[common])
    save(
        [
            dict(
                probes=len(tb),
                endogenous=e.shape[1],
                regions=len(e),
                overlap=len(common),
                median_raw_ruv_correlation=corr.median(),
                raw_ruv_positive=(corr > 0).mean(),
                missing_in_ruv=" ".join(k for k in S if k not in a.columns),
                dcc_missing_filled_zero=omitted,
                all_counts_identical_to_dcc=True,
            )
        ],
        "lesion_qc",
    )
    q = []
    for typ, ix in z.groupby(["case", "region"]).groups.items():
        for k in S:
            q.append(
                dict(
                    case=typ[0],
                    region=typ[1],
                    n=len(ix),
                    donors=z.loc[ix, "id"].nunique(),
                    gene=k,
                    median_counts=e.loc[ix, k].median(),
                    median_noise=z.loc[ix, "noise"].median(),
                    above_noise=(e.loc[ix, k] > z.loc[ix, "noise"]).mean(),
                    raw_vs_released=corr.get(k, np.nan),
                )
            )
    save(q, "lesion_detection")
    return z, e, a


def exact(v):
    v = np.asarray(v)
    perm = np.asarray(list(product([-1, 1], repeat=len(v)))) @ v / len(v)
    return (np.abs(perm) >= abs(v.mean()) - 1e-10).mean()


def main():
    z, e, a = data()
    use = z["case"] & ~z.flag & z.region.ne("Lymph")
    cpm = np.log2(e.div(z.total, axis=0) * 1e6 + 1)
    qnorm = np.log2(e.div(z.q3, axis=0) * z.q3.median() + 1)
    comp = "Intima+Media"
    res = []
    gene_tests = []
    display = []
    panels = {
        **PANELS,
        "immune": ["PTPRC", "CD68", "CD3D"],
        "smooth": ["ACTA2", "TAGLN", "MYH11"],
        "BMP": ["ID1", "ID2", "ID3"],
        "cellcycle": ["MKI67", "TOP2A", "PCNA"],
        "endmt_proxy": ["SNAI1", "SNAI2", "TWIST1", "VIM"],
        "apoptosis": ["BAX", "BCL2", "CASP3"],
        "ECM5": ["POSTN", "FN1", "COL3A1", "COL1A2", "COL5A1"],
    }
    panels.update(
        {
            s: [s]
            for s in S + ["BMPR2", "ACVRL1", "ENG", "BIRC3", "CXCL12", "GLS", "CYP1B1"]
        }
    )

    def one(name, x, j, high, low, gl=S, med=False, gene=False, marker=None):
        d = z.loc[j]
        if not set(gl) <= set(x.columns):
            return
        t = x.loc[j, gl].groupby([d.id, d.region])
        t = t.median() if med else t.mean()
        A = t.xs(high, level=1)
        B = t.xs(low, level=1)
        pairs = A.index.intersection(B.index)
        A = A.loc[pairs]
        B = B.loc[pairs]
        if len(pairs) < 2 or pd.concat([A, B]).std().min() == 0:
            return
        joint = sc(pd.concat([A, B]), gl)
        diff = joint.values[: len(A)] - joint.values[len(A) :]
        tt = stats.ttest_1samp(diff, 0)
        ci = tt.confidence_interval()
        row = dict(
            model=name,
            contrast=high + " - " + low,
            readout=marker or "seven",
            genes=" ".join(gl),
            n=len(pairs),
            delta=np.mean(diff),
            low=ci.low,
            high=ci.high,
            p=exact(diff),
            positive=np.sum(diff > 0),
            min_delta=diff.min(),
            max_delta=diff.max(),
            mean_log_change=float((A - B).mean().mean()),
        )
        (gene_tests if gene else res).append(row)
        if name == "CPM" and high == "Plx" and low == comp and gl == S and not gene:
            for n, (a, b) in enumerate(
                zip(joint.values[: len(A)], joint.values[len(A) :])
            ):
                display.append(
                    dict(pair=n + 1, plexiform=a, intima_media=b, delta=a - b)
                )

    for high, low in [
        ("Plx", comp),
        ("Oblit", comp),
        ("Plx", "Oblit"),
        ("Plx", "Adventitia"),
        ("Adventitia", comp),
    ]:
        one("CPM", cpm, use, high, low)
        one("Q3", qnorm, use, high, low)
        one("medians", cpm, use, high, low, med=True)
        one("high depth", cpm, use & (z.total > z.total[use].quantile(0.10)), high, low)
        common = [k for k in S if k in a]
        one("CPM matching released", cpm, use, high, low, common, marker="common6")
        one("released RUVIII", a, use, high, low, common, marker="common6")
        within = (
            z.loc[use & z.region.isin([high, low])]
            .groupby(["id", "batch"])
            .region.nunique()
        )
        ok = [idx[0] for idx, k in within.items() if k == 2]
        same = use & z.id.isin(ok) & z.groupby("id").batch.transform("nunique").eq(1)
        one("single batch donor", cpm, same, high, low)
        if high == "Plx" and low == comp:
            for g in S:
                one(
                    "omit " + g,
                    cpm,
                    use,
                    high,
                    low,
                    [i for i in S if i != g],
                    marker="six",
                )
        for k, gl in panels.items():
            if k not in ["seven", "myocyte", "natriuretic"]:
                one("CPM", cpm, use, high, low, gl, gene=True, marker=k)
    f = pd.DataFrame(res)
    a1 = pd.DataFrame(gene_tests)
    a1["q"] = bh(a1.p)
    save(f, "lesion_pairs")
    save(a1, "lesion_markers")
    save(display, "lesion_display")
    print(
        f[f.model.isin(["CPM", "Q3", "released RUVIII"])][
            ["model", "contrast", "n", "delta", "p", "positive"]
        ]
        .round(4)
        .to_string(index=False)
    )
    # Between donors, no pairing. Stage and cause are not inferred.
    cross = []
    for r in ["Adventitia", comp]:
        j = z.region.eq(r) & ~z.flag
        h = cpm.loc[j, S].groupby(z.id[j]).mean()
        group = z.loc[j].groupby("id").case.first().loc[h.index]
        from sn_analysis import exact_diff

        score = sc(h)
        diff, p = exact_diff(score, group)
        cross.append(
            dict(
                site=r,
                n_case=int(group.sum()),
                n_control=int((~group).sum()),
                difference=diff,
                p=p,
            )
        )
    save(cross, "lesion_between")


if __name__ == "__main__":
    main()

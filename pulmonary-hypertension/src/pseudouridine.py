"""Donor-level audit of paired assay channels, GSE335339. No sequence design or structure prediction."""

from panels import *
from fetch_extension import *
from lung import perm


def read():
    f = source(335339)
    key = ["chr", "pos", "strand", "type"]
    cache = Path("cache/psi_compact.parquet")
    if not cache.exists():
        a = pd.ExcelFile(f, engine="calamine")
        m = a.parse("profiling", header=8)
        m = m[
            key
            + ["SYMBOL", "region annotation"]
            + ["PH.Treat_gap", "Control.Treat_gap", "PH.Input_gap", "Control.Input_gap"]
        ].copy()
        print("master", len(m), m.duplicated(key).sum(), flush=True)
        for group in ["PH", "Control"]:
            for i in range(1, 6):
                tag = group + str(i)
                d = a.parse(tag)
                assert len(m) == len(d) and (d[key].values == m[key].values).all(), tag
                for c in ["Treat", "Input"]:
                    for s in ["gap", "depth", "fraction"]:
                        m[tag + "_" + c + "_" + s] = pd.to_numeric(
                            d[c + "_" + s], errors="coerce"
                        )
        m.to_parquet(cache, compression="zstd")
    m = pd.read_parquet(cache)
    assert len(m) == 65736
    tags = [group + str(i) for group in ["PH", "Control"] for i in range(1, 6)]
    for group in ["PH", "Control"]:
        for c in ["Treat", "Input"]:
            calc = m[[k + "_" + c + "_gap" for k in tags if k.startswith(group)]].mean(
                axis=1
            )
            assert np.allclose(m[group + "." + c + "_gap"], calc)
    return m, tags


def main():
    m, tags = read()
    assert not m.duplicated(["chr", "pos", "strand"]).any()
    y = {}
    dep = {}
    qc = []
    for c in ["Treat", "Input"]:
        h, d, f = [
            m[[k + "_" + c + "_" + metric for k in tags]].to_numpy(dtype=float)
            for metric in ["gap", "depth", "fraction"]
        ]
        assert (h >= 0).all() and (h <= d).all()
        r = np.divide(h, d, out=np.full_like(d, np.nan), where=d > 0)
        y[c] = r
        dep[c] = d
        for g, idx in [("PH", slice(0, 5)), ("control", slice(5, 10))]:
            x = f[:, idx]
            dd = d[:, idx]
            qc.append(
                dict(
                    group=g,
                    channel=c,
                    candidate_rows=len(d),
                    cells=x.size,
                    depth0=(dd == 0).sum(),
                    depth1_4=((dd > 0) & (dd < 5)).sum(),
                    below0=(x < 0).sum(),
                    above1=(x > 1).sum(),
                    missing=np.isnan(x).sum(),
                    outside_and_depth_pos=(((x < 0) | (x > 1)) & (dd > 0)).sum(),
                    depth_median=np.median(dd),
                )
            )
    save(qc, "psi_qc")
    low = np.minimum(dep["Input"], dep["Treat"])
    dif = y["Treat"] - y["Input"]
    eligible = low.min(axis=1) > 0
    weights = perm(10, 5)
    assert np.allclose(weights[0], [0.2] * 5 + [-0.2] * 5)
    targets = m.SYMBOL.eq("TGFBI").fillna(False).to_numpy(bool)
    print(
        "TGFBI candidate sites",
        targets.sum(),
        "fully observed",
        np.sum(eligible & targets),
        flush=True,
    )
    statsrows = []
    ow = []
    for base, subset in [
        ("TGFBI", targets),
        ("PUS7", m.SYMBOL.eq("PUS7").fillna(False).to_numpy(bool)),
        ("all", np.ones(len(m), bool)),
    ]:
        for floor in [1, 5, 10, 20]:
            take = subset & (low.min(1) >= floor)
            usable = take & (np.nan_to_num(dif.std(axis=1)) > 1e-14)
            row = dict(
                family=base,
                min_depth=floor,
                candidates=sum(subset),
                complete=sum(take),
                variable=sum(usable),
                people=10,
                assignments=len(weights),
            )
            if not any(usable):
                statsrows.append(row)
                continue
            u = dif[usable]
            z = u / u.std(axis=1, ddof=1)[:, None]
            pv = abs(weights @ z.T)
            raw = ((pv + 1e-10) >= pv[0]).mean(0)
            maxima = pv.max(1)
            adjusted = (maxima[:, None] + 1e-10 >= pv[0]).mean(0)
            p = bh(raw)
            row.update(
                raw_below05=(raw < 0.05).sum(),
                bh_below05=(p < 0.05).sum(),
                min_raw=raw.min(),
                min_bh=p.min(),
                max_abs=pv[0].max(),
                maxT_p=adjusted.min(),
                maxT_below05=(adjusted < 0.05).sum(),
            )
            statsrows.append(row)
            if base == "TGFBI" and floor == 1:
                for i, j in enumerate(np.flatnonzero(usable)):
                    original, control = u[i, :5], u[i, 5:]
                    deltas = np.r_[
                        [
                            (np.delete(original, l).mean() - control.mean())
                            for l in range(5)
                        ],
                        [
                            (original.mean() - np.delete(control, l).mean())
                            for l in range(5)
                        ],
                    ]
                    ow.append(
                        dict(
                            candidate_row=j + 10,
                            mean_PH=original.mean(),
                            mean_control=control.mean(),
                            delta=original.mean() - control.mean(),
                            p=raw[i],
                            maxT=adjusted[i],
                            q=p[i],
                            z=pv[0, i],
                            delete_low=min(deltas),
                            delete_high=max(deltas),
                            min_depth=low[j].min(),
                            median_depth=np.median(low[j]),
                            processed_delta=y["Treat"][j] @ weights[0],
                            input_delta=y["Input"][j] @ weights[0],
                        )
                    )
    save(statsrows, "psi_families")
    details = []
    for i in np.flatnonzero(targets):
        v = dif[i]
        mid = np.nansum(v * weights[0])
        margin = np.isnan(v).sum() / 5
        row = dict(
            candidate_row=i + 10,
            region=m.iloc[i]["region annotation"],
            observed_PH=np.isfinite(v[:5]).sum(),
            observed_control=np.isfinite(v[5:]).sum(),
            bound_lower=mid - margin,
            bound_upper=mid + margin,
        )
        details.append(row)
    if details:
        df = pd.DataFrame(details)
        if ow:
            df = df.merge(pd.DataFrame(ow), on="candidate_row", how="left")
        save(df, "psi_tgfbi")
    # Gene-level completeness among named targets. No site coordinates or individual measurements exported.
    out = []
    for k in list(dict.fromkeys(focus + ["PUS7"])):
        ix = m.SYMBOL.eq(k).fillna(False).values
        out.append(
            dict(
                symbol=k,
                candidates=ix.sum(),
                complete=(ix & eligible).sum(),
                depth10=(ix & (low.min(axis=1) >= 10)).sum(),
            )
        )
    save(out, "psi_gene_coverage")
    print(pd.DataFrame(statsrows).iloc[[0, 8]].to_string(index=False), flush=True)


if __name__ == "__main__":
    main()

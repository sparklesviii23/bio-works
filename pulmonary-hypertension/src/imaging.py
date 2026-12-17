"""Reanalyse echo data and a distinct MRI cohort. No pooling of unlike outcomes."""

from common import *
from survival import *
from fetch_outcomes import file
from itertools import combinations

rng = np.random.default_rng(86453359)


def cohorts():
    a = pd.read_excel(file("pah.xlsx")).dropna(subset=["ID"])
    b = pd.read_excel(file("cmr.xlsx"))
    assert a.ID.is_unique and b["Record.ID"].is_unique
    assert a.DCDTXYN.sum() == 42 and b.outcomedifference.sum() == 12
    a = a.rename(
        columns=dict(
            DelaiMois="time",
            DCDTXYN="event",
            SEXE_M="male",
            AGE="age",
            PAPs="spap",
            TAPSE="tapse",
        )
    )
    a["ratio"] = a.tapse / a.spap
    a["ratio_sheet"] = a.TAPSEPAPs
    a["ratio_trv"] = a.tapse / a.TRjVel
    a["fc34"] = (a.NYHA >= 3).astype(float)
    a["compera_high"] = a.Compera_global.map({"int": 0, "high": 1})
    assert np.allclose(a.ratio, a.TAPSEPAPs_calc) and np.allclose(
        a.ratio_trv, a.TAPSETRj
    )
    b = b.drop(columns="event").rename(
        columns=dict(
            differencetime="time",
            outcomedifference="event",
            echopasp="spap",
            cmrirvef="ef",
            rhcpvr="pvr",
        )
    )
    # Echo TAPSE on a cm-like scale in the MRI deposit. Convert to mm. All ranks are scale-invariant.
    b["tapse"] = 10 * b.echotapse
    b["ratio"] = b.tapse / b.spap
    b["sv_esv"] = b.cmrirvsv / b.cmrirvesv
    b["ef_transform"] = b.ef / (100 - b.ef)
    b["pressure_ratio"] = b.tapse / b.rhcpas
    b["male"] = (b.gender == "M").astype(float)
    b["pvr_calc"] = (b.rhcmpap - b.rhcwedge) / b.rhcco
    assert np.allclose(b.sv_esv, b.cmricouple) and np.allclose(
        b.ratio, b.echoratio * 10, equal_nan=True
    )
    return a, b


def audit(a, b):
    rows = []
    for src, name, x, y, tolerance in [
        ("PAH", "TAPSE/sPAP vs sheet calc", a.ratio, a.TAPSEPAPs_calc, 1e-6),
        ("PAH", "TAPSE/sPAP vs alternate", a.ratio, a.ratio_sheet, 1e-6),
        ("PAH", "TAPSE/TRV", a.ratio_trv, a.TAPSETRj, 1e-6),
        ("CMR", "echo ratio", b.ratio, b.echoratio * 10, 1e-6),
        ("CMR", "PVR from pressures and output vs recorded", b.pvr_calc, b.pvr, 0.1),
        ("CMR", "SV vs EDV minus ESV", b.cmrirvsv, b.cmrirvedv - b.cmrirvesv, 2.0),
        ("CMR", "SV/ESV", b.sv_esv, b.cmricouple, 1e-6),
        ("CMR", "SV/ESV vs EF/(1-EF)", b.sv_esv, b.ef_transform, 0.05),
        ("CMR", "MRI RVEF vs SV/EDV (%)", b.ef, 100 * b.cmrirvsv / b.cmrirvedv, 1.0),
    ]:
        d = abs(x - y).dropna()
        rows.append(
            dict(
                group=src,
                comparison=name,
                n=len(d),
                tolerance=tolerance,
                above_tolerance=sum(d > tolerance),
                median_absolute=d.median(),
                max_absolute=d.max(),
                rho=x.corr(y, method="spearman"),
            )
        )
    save(rows, "imaging_qc")


def assoc(a, b):
    rows = []
    for src, d, terms in [
        ("PAH", a, "tapse spap ratio ratio_sheet ratio_trv TRjVel"),
        (
            "CMR",
            b,
            "pvr pvr_calc ef sv_esv tapse spap ratio pressure_ratio basegfr basebnp",
        ),
    ]:
        for k in terms.split():
            d1 = d.dropna(subset=[k])
            v = standard(d1[k].values)
            t = d1.time.values
            e = d1.event.values.astype(int)
            sign = 1 if k in ["pvr", "pvr_calc", "spap", "TRjVel", "basebnp"] else -1
            r, n = cindex(t, e, sign * v)
            beta, _, _, se = fit(v[:, None], t, e, check=True)
            rows.append(
                dict(
                    source=src,
                    marker=k,
                    n=len(e),
                    events=e.sum(),
                    concordance=r,
                    pairs=n,
                    sd=d1[k].std(),
                    hr_per_sd=np.exp(beta[0]),
                    lo=np.exp(beta[0] - 1.96 * se[0]),
                    hi=np.exp(beta[0] + 1.96 * se[0]),
                    p=2 * stats.norm.sf(abs(beta[0] / se[0])),
                )
            )
    dd = pd.DataFrame(rows)
    dd["q_all"] = bh(dd.p)
    save(dd, "imaging_univariate")
    rows = []
    for source, d, x, y in [
        ("CMR", b, "sv_esv", "ratio"),
        ("CMR", b, "sv_esv", "pressure_ratio"),
        ("CMR", b, "sv_esv", "ef"),
        ("CMR", b, "sv_esv", "tapse"),
        ("CMR", b, "spap", "rhcpas"),
        ("CMR", b, "pvr", "sv_esv"),
        ("PAH", a, "ratio", "ratio_trv"),
        ("PAH", a, "ratio", "ratio_sheet"),
    ]:
        z = d[[x, y]].dropna().values
        rho = stats.spearmanr(*z.T)
        zz = z[rng.integers(len(z), size=(4000, len(z)))]
        rx, ry = [stats.rankdata(zz[:, :, k], axis=1) for k in [0, 1]]
        rc = ((rx - rx.mean(1)[:, None]) * (ry - ry.mean(1)[:, None])).mean(1) / (
            rx.std(1) * ry.std(1)
        )
        ix, jx = np.triu_indices(len(z), 1)
        sides = np.prod(z[ix] - z[jx], axis=1)
        rows.append(
            dict(
                source=source,
                x=x,
                y=y,
                n=len(z),
                rho=rho.statistic,
                lo=np.quantile(rc, 0.025),
                hi=np.quantile(rc, 0.975),
                p=rho.pvalue,
                untied=(sides != 0).sum(),
                opposite=(sides < 0).sum(),
                frac_discordant=np.mean(sides[sides != 0] < 0),
            )
        )
    save(rows, "imaging_correlations")


def paired_boot(a, b):
    out = []
    for source, d, terms in [
        ("PAH", a, ["ratio", "tapse", "spap", "ratio_trv", "ratio_sheet"]),
        ("CMR", b, ["sv_esv", "ef", "pvr"]),
        ("CMR_with_echo", b, ["ratio", "sv_esv", "tapse", "spap", "ef"]),
    ]:
        c = d.dropna(subset=terms)
        t = c.time.values
        e = c.event.values
        x = c[terms].values * np.array(
            [1 if k in ["pvr", "spap"] else -1 for k in terms]
        )
        i, j = np.nonzero((t[:, None] < t[None, :]) & (e[:, None] == 1))
        v = (x[i] > x[j]) + 0.5 * (x[i] == x[j])
        scores = v.mean(0)
        vals = []
        for _ in range(50):
            w = rng.multinomial(len(x), np.repeat(1 / len(x), len(x)), size=100)
            pw = w[:, i] * w[:, j]
            vals.append((pw @ v) / pw.sum(1)[:, None])
        vboot = np.concatenate(vals)
        for k, col in enumerate(terms):
            bound = np.quantile(vboot[:, k], [0.025, 0.975])
            delta = np.quantile(vboot[:, 0] - vboot[:, k], [0.025, 0.975])
            out.append(
                dict(
                    sample=source,
                    n=len(x),
                    events=e.sum(),
                    pairs=len(i),
                    term=col,
                    c=scores[k],
                    lo=bound[0],
                    hi=bound[1],
                    reference=terms[0],
                    reference_minus_term=scores[0] - scores[k],
                    diff_lo=delta[0],
                    diff_hi=delta[1],
                )
            )
    save(out, "imaging_concordance")


def leave_pair(source, d, sets):
    names = sorted({k for terms in sets.values() for k in terms})
    x = d.dropna(subset=names)
    t = x.time.values
    e = x.event.values.astype(int)
    i, j = np.nonzero((t[:, None] < t[None, :]) & (e[:, None] == 1))
    v = x[names].values.astype(float)
    out = []
    for model, terms in sets.items():
        z = v[:, [names.index(k) for k in terms]]
        allidx = np.arange(len(t))
        cs = []
        for a, b in zip(i, j):
            idx = allidx[(allidx != a) & (allidx != b)]
            sd = np.std(z[idx], axis=0, ddof=1)
            assert sd.min() > 0
            beta, *_ = fit(z[idx] / sd, t[idx], e[idx], ridge=1.0)
            diff = ((z[a] - z[b]) / sd) @ beta
            cs.append((diff > 0) + 0.5 * (diff == 0))
        out.append(
            dict(
                source=source,
                n=len(t),
                events=e.sum(),
                comparable_pairs=len(i),
                model=model,
                terms=" + ".join(terms),
                c=np.mean(cs),
                change_from_first=np.mean(cs) - out[0]["c"] if out else 0,
            )
        )
    return out


def matching(b):
    out = []
    for dP, dp in [(0.5, 2), (1, 3), (1.5, 5)]:
        d = b.dropna(subset=["pvr", "rhcmpap", "ef"]).copy()
        pairs = [
            (i, j)
            for i, j in combinations(d.index, 2)
            if abs(d.at[i, "pvr"] - d.at[j, "pvr"]) <= dP
            and abs(d.at[i, "rhcmpap"] - d.at[j, "rhcmpap"]) <= dp
        ]
        if not pairs:
            continue
        discrepancies = [abs(d.at[i, "ef"] - d.at[j, "ef"]) for i, j in pairs]
        out.append(
            dict(
                pvr_tolerance=dP,
                mpap_tolerance=dp,
                pairs=len(pairs),
                persons=len(set(sum(pairs, ()))),
                median_ef_difference=np.median(discrepancies),
                max_ef_difference=max(discrepancies),
                different_event_flag=sum(
                    d.at[i, "event"] != d.at[j, "event"] for i, j in pairs
                ),
                different_who=sum(d.at[i, "who"] != d.at[j, "who"] for i, j in pairs),
            )
        )
    save(out, "cmr_pairs")


def main():
    a, b = cohorts()
    audit(a, b)
    assoc(a, b)
    paired_boot(a, b)
    matching(b)
    print("QC and univariate analysis done", flush=True)
    base = ["age", "male", "fc34"]
    xx = leave_pair(
        "PAH",
        a,
        {
            "base": base,
            "tapse": base + ["tapse"],
            "pressure": base + ["spap"],
            "ratio": base + ["ratio"],
            "both terms": base + ["tapse", "spap"],
            "trv ratio": base + ["ratio_trv"],
        },
    )
    xx += leave_pair(
        "PAH_compera",
        a,
        {
            "COMPERA category": ["compera_high"],
            "with ratio": ["compera_high", "ratio"],
            "with TAPSE": ["compera_high", "tapse"],
            "with ratio TRV": ["compera_high", "ratio_trv"],
        },
    )
    xx += leave_pair(
        "CMR",
        b,
        {
            "PVR": ["pvr"],
            "RVEF": ["ef"],
            "PVR plus RVEF": ["pvr", "ef"],
            "PVR plus SV/ESV": ["pvr", "sv_esv"],
        },
    )
    b["log_BNP"] = np.log(b.basebnp)
    xx += leave_pair(
        "CMR_labs",
        b,
        {
            "labs": ["log_BNP", "basegfr"],
            "labs plus RVEF": ["log_BNP", "basegfr", "ef"],
            "RVEF": ["ef"],
            "labs plus PVR": ["log_BNP", "basegfr", "pvr"],
        },
    )
    save(xx, "imaging_leave_pair")
    print(
        pd.DataFrame(xx)[["source", "model", "n", "events", "c"]]
        .round(4)
        .to_string(index=False)
    )


if __name__ == "__main__":
    main()

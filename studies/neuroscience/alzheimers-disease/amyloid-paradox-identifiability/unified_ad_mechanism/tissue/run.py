"""[INFERRED PHYSICAL BOUND] Offline analyses of adult tissue RNA. See PLAN and EXTENSION."""

from pathlib import Path
import hashlib
import numpy as np
import pandas as pd
from scipy import stats

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
OUT = ROOT / "results"
E = "[OBSERVED HUMAN SINGLE-CELL/TISSUE]"
B = "[INFERRED PHYSICAL BOUND]"
KEY = ["donor", "region", "method"]
PANEL = "SLC1A2 SLC1A3 C3 APOE CLU GFAP AQP4 SERPINA3".split()
TARGET = ["ANO3", "ITPR1", "joint"]
PATHO = ["CPS_Global_ABeta", "CPS_Global_pTau"]
BASE = 425021


def check():
    for name in ["PLAN.sha256", "EXTENSION.sha256", "input.sha256"]:
        for line in (ROOT / name).read_text().splitlines():
            target, f = line.split(maxsplit=1)
            assert target == hashlib.sha256((ROOT / f).read_bytes()).hexdigest(), f


def read(name):
    return pd.read_csv(DATA / (name + ".csv.gz")).drop(columns="evidence")


def save(name, rows, tag=B):
    x = pd.DataFrame(rows)
    x.assign(evidence=tag).to_csv(OUT / (name + ".csv"), index=False, float_format="%.10g")
    return x


def bh(p):
    return stats.false_discovery_control(pd.Series(p).fillna(1).to_numpy())


def fit(t, g, predictor, cov):
    s = t[[g, predictor] + cov].dropna()
    y = s[g].to_numpy(float)
    X = np.column_stack([np.ones(len(s)), s[[predictor] + cov].to_numpy(float)])
    if len(y) <= X.shape[1] or np.linalg.matrix_rank(X) < X.shape[1] or y.std() < 1e-12:
        return dict(n=len(y), beta=np.nan, lo=np.nan, hi=np.nan, p=np.nan)
    Q = np.linalg.pinv(X)
    b = Q @ y
    h = (X * Q.T).sum(axis=1)
    if np.max(h) > 1 - 1e-8:
        return dict(n=len(y), beta=b[1], lo=np.nan, hi=np.nan, p=np.nan)
    se = np.linalg.norm(Q[1] * (y - X @ b) / (1 - h))
    df = len(y) - X.shape[1]
    eps = se * stats.t.ppf(0.975, df)
    return dict(
        n=len(y), beta=b[1], lo=b[1] - eps, hi=b[1] + eps, p=2 * stats.t.sf(abs(b[1] / se), df)
    )


def meta():
    m = read("donors").set_index("donor")
    m["female"] = (m.sex == "Female").astype(float)
    m["highV"] = m.ADNC.eq("High") & m.braak.eq("Braak V")
    m["preserved"] = m.cognition.eq("No dementia").astype(float)
    m["e4"] = m.apoe.str.contains("4").astype(float)
    return m


def normalize_ranks(A, labels):
    # Last dimension is subtype. Ranks of individual and average signals are recomputed.
    z = np.zeros_like(A, dtype=float)
    for k in np.unique(labels):
        sel = labels == k
        ranks = stats.rankdata(A[..., sel], axis=-1) / sel.sum()
        z[..., sel] = ranks - ranks.mean(axis=-1, keepdims=True)
    norms = np.linalg.norm(z, axis=-1, keepdims=True)
    return np.divide(z, norms, out=np.full_like(z, np.nan), where=norms > 1e-10)


def subtype_splits(m):
    fine = read("fine")
    n = read("neurons")
    methods = n.groupby(["region", "method"]).size().groupby(level=0).idxmax()
    summaries = []
    subtype = []
    membership = []
    regions = []
    trend = []
    assoc = []
    for key, (region, method) in enumerate(methods.to_list()):
        rng = np.random.default_rng(BASE + key)
        a = (
            n[(n.region == region) & (n.method == method) & (n.nuclei >= 500)]
            .set_index("donor")
            .join(m)
        )
        a = a.sort_values(["CPS_Global", "donor"])
        ref = max(8, len(a) // 4)
        lo, hi = a.iloc[:ref], a.iloc[ref:]
        f = fine[(fine.region == region) & (fine.method == method)]
        for donor in a.index:
            membership.append(
                dict(
                    region=region,
                    method=method,
                    donor=donor,
                    role="reference" if donor in lo.index else "slope",
                )
            )
        for label, s in f.groupby("class_name"):
            s = s.groupby("donor").sum(numeric_only=True)
            s = s[s.nuclei >= 20].join(a[["CPS_Global", "female", "age"]], how="inner")
            for g in ["ANO3", "ITPR1", "ANO6"]:
                s[g] = np.log2(1 + s[g] * 1e6 / s.UMI)
            s["joint"] = (s.ANO3 + s.ITPR1) / 2
            s["halfCPS"] = s.CPS_Global / 0.5
            for g in TARGET + ["ANO6"]:
                trend.append(
                    dict(
                        region=region,
                        pool=label,
                        feature=g,
                        **fit(s, g, "halfCPS", ["age", "female"]),
                    )
                )
        elig = f[f.donor.isin(lo.index)].groupby(["class_name", "type"]).nuclei.agg(["size", "sum"])
        elig = elig[(elig["size"] >= 0.75 * ref) & (elig["sum"] >= 17.5 * ref)]
        labels = elig.index.get_level_values(0).to_numpy()
        types = list(elig.index.get_level_values(1))
        vary = sum((labels == c).sum() for c in np.unique(labels) if (labels == c).sum() > 1)
        regions.append(
            dict(
                region=region,
                method=method,
                n_reference=ref,
                n_slope=len(hi),
                n_types=len(types),
                n_vary=vary,
            )
        )
        if vary < 5 or len(hi) < 10:
            for g in TARGET + ["ANO6"]:
                summaries.append(dict(region=region, feature=g, r=np.nan, p=np.nan))
            continue

        def wide(col, idx):
            return (
                f.pivot(index="donor", columns="type", values=col)
                .reindex(index=idx, columns=types)
                .fillna(0)
                .to_numpy(float)
            )

        # Row zero uses all observed donors once. Subsequent rows are donor bootstrap samples.
        times = 2000
        W1 = np.vstack([np.ones(ref), rng.multinomial(ref, [1 / ref] * ref, size=times)])
        W2 = np.vstack(
            [np.ones(len(hi)), rng.multinomial(len(hi), [1 / len(hi)] * len(hi), size=times)]
        )
        den = W1 @ wide("UMI", lo.index)
        profile = [
            np.log2(
                1
                + np.divide(
                    W1 @ wide(g, lo.index) * 1e6, den, out=np.full_like(den, np.nan), where=den > 0
                )
            )
            for g in ["ANO3", "ITPR1", "ANO6"]
        ]
        profile.insert(2, (profile[0] + profile[1]) / 2)
        vals = np.stack(profile, axis=1)
        ranks = normalize_ranks(vals, labels)
        X = np.column_stack(
            [np.ones(len(hi)), hi.CPS_Global / 0.5, hi.age - hi.age.mean(), hi.female]
        )
        shares = np.log2((wide("nuclei", hi.index) + 0.5) / (hi.nuclei.to_numpy()[:, None] + 0.5))
        Xt = X.T[None, :, :] * W2[:, None, :]
        gram = Xt @ X
        slopes = (np.linalg.pinv(gram)[:, 1:2, :] @ Xt @ shares)[:, 0, :]
        slopes[np.linalg.matrix_rank(gram) < 4] = np.nan
        y = normalize_ranks(-slopes, labels)
        scores = (ranks * y[:, None, :]).sum(axis=2)
        perm = np.empty((19999, len(labels)))
        for c in np.unique(labels):
            sel = labels == c
            perm[:, sel] = y[0, sel][rng.random((len(perm), sel.sum())).argsort(axis=1)]
        p = (1 + (abs(perm @ ranks[0].T) >= abs(scores[0]) - 1e-12).sum(axis=0)) / 20000
        for j, g in enumerate(TARGET + ["ANO6"]):
            qlo, qhi = np.nanquantile(scores[1:, j], [0.025, 0.975])
            summaries.append(
                dict(
                    region=region,
                    feature=g,
                    r=scores[0, j],
                    p=p[j] if np.isfinite(scores[0, j]) else np.nan,
                    boot_lo=qlo,
                    boot_hi=qhi,
                    n_valid=np.isfinite(scores[1:, j]).sum(),
                )
            )
        for j, typ in enumerate(types):
            subtype.append(
                dict(
                    region=region,
                    pool=labels[j],
                    subtype=typ,
                    relative_slope=slopes[0, j],
                    **dict(zip(TARGET + ["ANO6"], vals[0, :, j])),
                )
            )
        # Exploratory single-class sensitivity for comparison with published ROSMAP classifications.
        for c in np.unique(labels):
            sel = labels == c
            if sel.sum() < 5:
                continue
            local = normalize_ranks(vals[0, :, :][:, sel], labels[sel])
            y0 = normalize_ranks(-slopes[0, sel], labels[sel])
            nul = y0[rng.random((9999, sel.sum())).argsort(axis=1)]
            for j, g in enumerate(TARGET):
                r = local[j] @ y0
                pv = (
                    (1 + np.sum(abs(nul @ local[j]) >= abs(r) - 1e-12)) / 10000
                    if np.isfinite(r)
                    else np.nan
                )
                assoc.append(dict(region=region, pool=c, feature=g, n=sel.sum(), r=r, p=pv))
    z = pd.DataFrame(summaries).merge(pd.DataFrame(regions), on="region", validate="m:1")
    z["family"] = np.where(z.feature == "ANO6", "comparator", "primary")
    z["q"] = z.groupby("family").p.transform(bh)
    save("regions", z)
    save("subtypes", subtype)
    save("split", membership, E)
    for name, rows in [("sea_trend", trend), ("class_tests", assoc)]:
        t = pd.DataFrame(rows)
        save(name, t.assign(q=bh(t.p)))


def rosmap():
    d = read("mathys8")
    results = []
    for pool, d0 in d.groupby("population"):
        t = d0.set_index("gene")
        s = np.sign(t.loc["RELN", "effect"])
        assert s == np.sign(t.loc["DAB1", "effect"])
        f = t.reindex(["ANO3", "ITPR1"])
        for gene, r in f.iterrows():
            results.append(
                dict(
                    pool=pool,
                    feature=gene,
                    raw_effect=r.effect,
                    oriented=s * r.effect,
                    p=r.raw_p,
                    published_q=r.source_adj,
                )
            )
        valid = f.raw_p.notna().all()
        p = f.raw_p.max() if (s * f.effect > 0).all() else 1.0
        results.append(dict(pool=pool, feature="conjunction", p=p if valid else np.nan))
    r = pd.DataFrame(results)
    r["q"] = bh(r.p)
    save("rosmap", r)
    t = read("mathys9")
    k = t[
        t["group"].isin(["Ast_Ast", "Mic_Immune_Mic"])
        & (t.region == "allregions")
        & t.path.isin(["nrad", "cogdxad"])
        & t.gene.isin(PANEL)
    ]
    save("rosmap_glia", k, E)


def bulk():
    data = read("gse118553")
    probes = read("geo_probes")
    assert set(TARGET[:2] + PANEL) <= set(probes.gene)
    for gene, s in probes.groupby("gene"):
        data[gene] = data[s.probe].mean(axis=1)
    data["female"] = (data.sex == "FEMALE").astype(float)
    assert data.groupby("donor").condition.nunique().max() == 1
    data["joint"] = (data.ANO3 + data.ITPR1) / 2
    data["neuron"] = data[["SYP", "SNAP25", "MAP2", "NEFL"]].mean(axis=1)
    data = data.groupby(["donor", "region", "condition"], as_index=False).mean(numeric_only=True)
    rows = []
    for region, t in data.groupby("region"):
        for family, first, second, cov, signals in [
            ("depletion", "AD", "control", ["age", "female"], TARGET),
            ("composition", "AD", "control", ["age", "female", "neuron"], TARGET),
            ("asymptomatic", "AsymAD", "AD", ["age", "female"], PANEL),
            (
                "probe",
                "AD",
                "control",
                ["age", "female"],
                list(probes[probes.gene == "ANO3"].probe),
            ),
            ("controls", "AD", "control", ["age", "female"], ["ANO6", "neuron", "GAPDH"]),
        ]:
            w = t[t.condition.isin([first, second])].dropna(subset=["age"]).copy()
            w["contrast"] = w.condition.eq(first).astype(float)
            for gene in signals:
                rows.append(
                    dict(
                        family=family,
                        region=region,
                        feature=gene,
                        first=first,
                        second=second,
                        n_first=int(w.contrast.sum()),
                        n_second=len(w) - int(w.contrast.sum()),
                        **fit(w, gene, "contrast", cov),
                    )
                )
    v = pd.DataFrame(rows)
    v["q"] = v.groupby("family").p.transform(bh)
    save("bulk", v)
    g = read("gtex").pivot(index="tissueSiteDetailId", columns="geneSymbol", values="median")
    assert g.shape == (13, 14)
    save("gtex_tpm", g.reset_index(), E)


def folds(t):
    x = pd.DataFrame(t)
    for k, out in [("beta", "ratio"), ("lo", "lower"), ("hi", "upper")]:
        x[out] = 2 ** x[k]
    return x


def resilience(m):
    markers = PANEL + [
        "ACTB",
        "GAPDH",
        "PVALB",
        "GAD1",
        "SST",
        "TREM2",
        "C1QA",
        "ANO6",
        "ANO3",
        "ITPR1",
    ]
    p = read("pools")
    v = p[(p.method == "10Xv3.1") & (p.nuclei >= 20)].copy()
    v["rin"] = v.RIN_sum / v.RIN_n
    v["depth"] = np.log2(v.UMI / v.nuclei)
    v[markers] = np.log2(1 + 1e6 * v[markers].div(v.UMI, axis=0))
    assert set(v.region) == {"MTG", "DFC", "MEC"}
    std = v.groupby(["pool", "donor"]).filter(lambda t: len(t) == 3)
    avg = std.groupby(["pool", "donor"])[markers + ["rin", "depth"]].mean()
    main = []
    extra = []
    leave = []
    retained = []
    cells = {}
    for pool in sorted(v.pool.unique()):
        d = avg.loc[pool].join(m[m.highV], how="inner")
        cells[pool] = d
        for g in markers:
            r = fit(d, g, "preserved", PATHO)
            row = dict(
                pool=pool,
                feature=g,
                n_preserved=int(d.preserved.sum()),
                n_dementia=int((1 - d.preserved).sum()),
                n_e4_preserved=int(d[d.preserved == 1].e4.sum()),
                n_e4_dementia=int(d[d.preserved == 0].e4.sum()),
                expressing_donors=int((d[g] > 0).sum()),
                **r,
            )
            if g in PANEL:
                main.append(row)
            else:
                retained.append(row)
            if g not in PANEL:
                continue
            for name, col, covs in [
                ("raw", "preserved", []),
                ("e4_adjusted", "preserved", PATHO + ["e4"]),
                ("e4_carrier", "e4", PATHO + ["preserved", "age", "female"]),
                ("age_sex", "preserved", PATHO + ["age", "female"]),
                ("technical", "preserved", PATHO + ["rin", "depth"]),
                ("all", "preserved", PATHO + ["age", "female", "rin", "depth", "e4"]),
            ]:
                extra.append(dict(pool=pool, feature=g, model=name, **fit(d, g, col, covs)))
            if g in ["C3", "SLC1A2", "SLC1A3"] and pool in ["Astrocyte", "Micro-PVM"]:
                loo = [fit(d.drop(i), g, "preserved", PATHO)["beta"] for i in d.index]
                leave.append(
                    dict(
                        pool=pool,
                        feature=g,
                        n=len(d),
                        min_ratio=2 ** min(loo),
                        max_ratio=2 ** max(loo),
                    )
                )
    a = folds(main)
    save("resilience", a.assign(q=bh(a.p)))
    a = folds(retained)
    save("controls", a.assign(q=bh(a.p)))
    a = folds(extra)
    a["q"] = a.groupby("model").p.transform(bh)
    save("sensitivity", a)
    save("leave_out", leave)
    ast, mic = cells["Astrocyte"], cells["Micro-PVM"]
    common = ast.index.intersection(mic.index)
    a = ast.loc[common].copy()
    a["delta"] = mic.loc[common, "C3"] - a.C3
    a["meanC3"] = (mic.loc[common, "C3"] + a.C3) / 2
    a["contrast"] = a.SLC1A2 - a.C3
    rows = []
    for mode, cov in [("base", PATHO), ("apoe", PATHO + ["e4", "age", "female"])]:
        for g in ["delta", "meanC3", "contrast", "SLC1A2", "C3"]:
            row = dict(
                feature=g,
                model=mode,
                n_preserved=int(a.preserved.sum()),
                **fit(a, g, "preserved", cov),
            )
            rows.append(row)
    x = folds(rows)
    save("paired", x.assign(q=bh(x.p)))
    # Exact same-donor analysis of the three postulated group shifts. This cannot measure uptake.
    b = a.assign(Micro_C3=mic.loc[common, "C3"])
    Z = b[["Micro_C3", "C3", "SLC1A2"]].to_numpy()
    X = np.column_stack([np.ones(len(b)), b.preserved, b[PATHO]])
    rng = np.random.default_rng(BASE)
    grp = [np.flatnonzero(b.preserved.to_numpy() == i) for i in [0, 1]]
    ii = np.column_stack([rng.choice(g, size=(5000, len(g))) for g in grp])
    beta = (np.linalg.pinv(X[ii]) @ Z[ii])[:, 1, :]
    first = (beta[:, 0] > 0) & (beta[:, 1] < 0)
    all3 = first & (beta[:, 2] > 0)
    save(
        "joint_direction",
        [
            dict(
                n=len(a),
                n_boot=len(beta),
                micro_up_astro_down=first.mean(),
                also_EAAT2_up=all3.mean(),
                EAAT2_up=(beta[:, 2] > 0).mean(),
                n_preserved=int(b.preserved.sum()),
            )
        ],
    )
    # Is there specific preservation of recovered PV and SST nuclei at the same stage?
    neu = read("neurons")
    r = v[v.pool.isin(["Pvalb", "Sst"])].merge(neu, on=KEY, suffixes=("", "_total"))
    r = r[r.nuclei_total >= 500]
    r["frac"] = np.log2((r.nuclei + 0.5) / (r.nuclei_total + 0.5))
    r = r.groupby(["pool", "donor"]).filter(lambda t: len(t) == 3)
    rows = []
    for pool, u in r.groupby("pool"):
        d = u.groupby("donor").frac.mean().to_frame().join(m[m.highV], how="inner")
        rows.append(
            dict(
                pool=pool, n_preserved=int(d.preserved.sum()), **fit(d, "frac", "preserved", PATHO)
            )
        )
    x = folds(rows)
    save("interneurons", x.assign(q=bh(x.p)))


def sensitivity(m):
    # Secondary checks preserve the frozen splits, including the sparse hippocampal region.
    fine = read("fine")
    n = read("neurons")
    methods = n.groupby(["region", "method"]).size().groupby(level=0).idxmax()
    checks = []
    for key, (region, method) in enumerate(methods.to_list()):
        rng = np.random.default_rng(BASE * 11 + key)
        a = (
            n[(n.region == region) & (n.method == method) & (n.nuclei >= 500)]
            .set_index("donor")
            .join(m)
        )
        a = a.sort_values(["CPS_Global", "donor"])
        ref = max(8, len(a) // 4)
        lo, hi = a.iloc[:ref], a.iloc[ref:]
        f = fine[(fine.region == region) & (fine.method == method)]
        for mode, frac, cut in [("primary", 0.75, 17.5), ("relaxed", 0.5, 4)]:
            elig = (
                f[f.donor.isin(lo.index)]
                .groupby(["class_name", "type"])
                .nuclei.agg(["size", "sum"])
            )
            elig = elig[(elig["size"] >= frac * ref) & (elig["sum"] >= cut * ref)]
            labels = elig.index.get_level_values(0).to_numpy()
            types = list(elig.index.get_level_values(1))
            vary = sum((labels == c).sum() for c in np.unique(labels) if (labels == c).sum() > 1)
            if vary < 5 or len(hi) < 10:
                for gene in TARGET:
                    checks.append(
                        dict(region=region, feature=gene, coverage=mode, n_types=len(types))
                    )
                continue

            def wide(col, idx):
                return (
                    f.pivot(index="donor", columns="type", values=col)
                    .reindex(index=idx, columns=types)
                    .fillna(0)
                    .to_numpy(float)
                )

            u = wide("UMI", lo.index)
            vals = np.stack(
                [
                    np.log2(1 + wide(g, lo.index).sum(axis=0) * 1e6 / u.sum(axis=0))
                    for g in TARGET[:2]
                ]
            )
            vals = np.vstack([vals, vals.mean(axis=0)])
            ranks = normalize_ranks(vals, labels)
            X = np.column_stack(
                [np.ones(len(hi)), hi.CPS_Global / 0.5, hi.age - hi.age.mean(), hi.female]
            )
            shares = np.log2(
                (wide("nuclei", hi.index) + 0.5) / (hi.nuclei.to_numpy()[:, None] + 0.5)
            )
            slope = np.linalg.pinv(X)[1]
            y = normalize_ranks(-slope @ shares, labels)
            obs = y @ ranks.T
            nuisance = X[:, [0, 2, 3]]
            res = shares - nuisance @ np.linalg.pinv(nuisance) @ shares
            # Reassign full donor residual vectors under the age/sex-only model.
            # The fixed slope vector annihilates each nuisance term.
            boot = rng.random((9999, len(hi))).argsort(axis=1)
            draw = normalize_ranks(-slope[boot] @ res, labels)
            pdon = (1 + (abs(draw @ ranks.T) >= abs(obs) - 1e-12).sum(axis=0)) / 10000
            # Increase Monte Carlo precision on the original test. Preserve all original output.
            nt = 0
            extreme = np.zeros(len(obs))
            for _ in range(20 if (mode == "primary" and region == "ITG") else 2):
                size = 10000 if nt else 9999
                random = np.empty((size, len(labels)))
                for c in np.unique(labels):
                    sel = labels == c
                    random[:, sel] = y[sel][rng.random((size, sel.sum())).argsort(axis=1)]
                extreme += (abs(random @ ranks.T) >= abs(obs) - 1e-12).sum(axis=0)
                nt += size
            for j, g in enumerate(TARGET):
                p = (1 + extreme[j]) / (1 + nt)
                ci = stats.binomtest(round(extreme[j]), nt).proportion_ci()
                checks.append(
                    dict(
                        region=region,
                        feature=g,
                        coverage=mode,
                        n_types=len(types),
                        r=obs[j],
                        n_perm=nt,
                        p=p,
                        p_mc_lo=ci.low,
                        p_mc_hi=ci.high,
                        p_donor=pdon[j],
                    )
                )
    c = pd.DataFrame(checks)
    c["q"] = c.groupby("coverage").p.transform(bh)
    c["q_donor"] = c.groupby("coverage").p_donor.transform(bh)
    save("region_checks", c)


def pfc():
    # Exploratory replication with ROSMAP PFC. No access to Braak V clinical labels here.
    t = read("pfc")
    t = t[t.major.isin(["Inh", "Exc"])]
    m = t.groupby("donor")[["age_bin", "msex", "AD"]].first()
    m["neurons"] = t.groupby("donor").nuclei.sum()
    m = m[m.neurons >= 500]
    rng = np.random.default_rng(BASE * 9)
    ref = rng.choice(m.index[m.AD == 0], size=(m.AD == 0).sum() // 2, replace=False)
    test = m.drop(ref)
    assert len(set(test.index) & set(ref)) == 0
    genes = ["ANO3", "ITPR1", "ANO6", "SLC17A7", "GAD1"]
    scores = []
    rows = []
    for (major, typ), sub in t.groupby(["major", "type"]):
        base = sub[sub.donor.isin(ref)]
        if len(base) < len(ref) * 0.5 or base.nuclei.sum() < len(ref) * 4:
            continue
        d = test.copy()
        numerator = sub.set_index("donor").nuclei.reindex(d.index, fill_value=0)
        d["share"] = np.log2((numerator + 0.5) / (d.neurons + 0.5))
        r = fit(d, "share", "AD", ["msex", "age_bin"])
        v = np.log2(1 + base[genes].sum() * 1e6 / base.umi.sum())
        rows.append(
            dict(
                major=major,
                subtype=typ,
                baseline_nuclei=int(base.nuclei.sum()),
                joint=(v.ANO3 + v.ITPR1) / 2,
                **v.to_dict(),
                **r,
            )
        )
    s = pd.DataFrame(rows)
    save("pfc_types", s.assign(q=bh(s.p)))
    for group in ["all", "Exc", "Inh"]:
        d = s if group == "all" else s[s.major == group]
        labels = d.major.to_numpy()
        feat = TARGET + ["ANO6", "SLC17A7", "GAD1"]
        x = normalize_ranks(d[feat].to_numpy().T, labels)
        y = normalize_ranks(-d.beta.to_numpy(), labels)
        r = x @ y
        perm = np.empty((19999, len(d)))
        for c in np.unique(labels):
            sel = labels == c
            perm[:, sel] = y[sel][rng.random((len(perm), sel.sum())).argsort(axis=1)]
        p = (1 + (abs(perm @ x.T) >= abs(r) - 1e-12).sum(axis=0)) / 20000
        for g, r0, p0 in zip(feat, r, p):
            scores.append(
                dict(
                    pool=group,
                    feature=g,
                    n_subtypes=len(d),
                    reference=len(ref),
                    n_nonAD=int((test.AD == 0).sum()),
                    n_AD=int(test.AD.sum()),
                    r=r0,
                    p=p0,
                )
            )
    k = pd.DataFrame(scores)
    save("pfc", k.assign(q=bh(k.p)))


def pfc_stress():
    # Alternative held-out splits on the same donors. Keep the original eligible subtypes fixed.
    d = read("pfc")
    d = d[d.major.isin(["Inh", "Exc"])]
    m = d.groupby("donor")[["age_bin", "msex", "AD"]].first()
    m["neurons"] = d.groupby("donor").nuclei.sum()
    m = m[m.neurons >= 500]
    t = pd.read_csv(OUT / "pfc_types.csv")

    def mat(col):
        return (
            d.pivot(index="donor", columns="type", values=col)
            .reindex(index=m.index, columns=t.subtype)
            .fillna(0)
            .to_numpy(float)
        )

    cols = ["ANO3", "ITPR1", "ANO6"]
    n = mat("nuclei")
    u = mat("umi")
    profiles = np.stack([mat(x) for x in cols], axis=1)
    shares = np.log2((n + 0.5) / (m.neurons.to_numpy()[:, None] + 0.5))
    x = np.column_stack([np.ones(len(m)), m.AD, m.age_bin, m.msex])
    rng = np.random.default_rng(BASE * 9)
    neg = np.flatnonzero(m.AD == 0)
    results = []
    for j in range(200):
        low = rng.choice(neg, len(neg) // 2, replace=False)
        high = np.ones(len(m), dtype=bool)
        high[low] = False
        v = np.log2(1 + 1e6 * profiles[low].sum(axis=0) / u[low].sum(axis=0))
        v = np.vstack([v[:2], v[:2].mean(axis=0), v[2]])
        y = -np.linalg.pinv(x[high])[1] @ shares[high]
        for c in ["all", "Exc", "Inh"]:
            sel = np.ones(len(t), dtype=bool) if c == "all" else t.major.to_numpy() == c
            l = t.major.to_numpy()[sel]
            r = normalize_ranks(v[:, sel], l) @ normalize_ranks(y[sel], l)
            results.extend(
                dict(split=j, pool=c, feature=g, r=score) for g, score in zip(TARGET + ["ANO6"], r)
            )
    a = save("pfc_resplits", results)
    save(
        "pfc_stability",
        a.groupby(["pool", "feature"])
        .r.agg(
            median="median", minimum="min", maximum="max", positive=lambda vals: (vals > 0).mean()
        )
        .reset_index(),
    )


def main():
    OUT.mkdir(exist_ok=True)
    check()
    m = meta()
    subtype_splits(m)
    sensitivity(m)
    rosmap()
    pfc()
    pfc_stress()
    bulk()
    resilience(m)
    print("Regional RNA, independent cohorts and paired glial contrasts complete.")


if __name__ == "__main__":
    main()

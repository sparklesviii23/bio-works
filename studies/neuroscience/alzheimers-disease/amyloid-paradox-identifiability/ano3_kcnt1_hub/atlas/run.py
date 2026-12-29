"""[INFERRED PHYSICAL BOUND] Offline analyses of adult tissue RNA. See PLAN."""

import hashlib
from dataclasses import dataclass
from itertools import permutations

import numpy as np
import pandas as pd
from scipy import stats

from atlas_settings import BOUND as B
from atlas_settings import DATA, GENES, OUT, ROOT
from atlas_settings import OBS as E

PATHO = ["CPS_Global_ABeta", "CPS_Global_pTau"]
BASE = 425021


def check():
    for name in ["PLAN.sha256", "input.sha256"]:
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


PRIMARY = ["ANO3_KCNT1", "decline_KCNT1", "disease_KCNT1"]
CORE = ["ANO3", "KCNT1", "KCNT2", "ATP11A", "ATP11C", "SV2A", "ANO6", "ITPR1"]
POOLS = ["Exc", "Pvalb", "Sst"]


@dataclass
class Study:
    region: str
    method: str
    donors: pd.DataFrame
    fine: pd.DataFrame
    ref: list
    threshold: tuple
    assay: str

    def __post_init__(self):
        self.test = [j for j in self.donors.index if j not in set(self.ref)]
        assert set(self.ref).isdisjoint(self.test)
        assert not self.fine.duplicated(["type", "donor"]).any()
        assert self.fine.groupby("type").parent.nunique().max() == 1
        self.key = dict(region=self.region, method=self.method, study=self.assay)


def rosmap():
    t = read("pfc")
    t = t[t.major.isin(["Inh", "Exc"])].copy()
    m = (
        t.groupby("donor")[["age_bin", "msex", "AD"]]
        .first()
        .rename(columns={"age_bin": "age", "AD": "path"})
    )
    m["female"] = 1 - m.msex
    m["neurons"] = t.groupby("donor").nuclei.sum()
    m = m[m.neurons >= 500]
    ref = np.random.default_rng(BASE * 9).choice(
        m.index[m.path == 0], size=(m.path == 0).sum() // 2, replace=False
    )
    t["pool"] = np.select(
        [t.major.eq("Exc"), t.type.str.contains("PVALB"), t.type.str.contains("SST")],
        POOLS,
        default="other",
    )
    f = t[(t.pool != "other") & t.donor.isin(m.index)].copy()
    f["parent"] = f.pool
    return Study("PFC", "UCSC", m, f.rename(columns={"umi": "UMI"}), list(ref), (0.50, 4), "ROSMAP")


def sea():
    t = read("sea")
    t["pool"] = t.parent.where(t.parent.isin(["Pvalb", "Sst"]), "Exc")
    n = read("neurons").rename(columns={"nuclei": "neurons"})
    m = meta()
    m["path"] = m.CPS_Global / 0.5
    methods = n.groupby(["region", "method"]).size().groupby(level=0).idxmax()
    for r, method in methods:
        v = (
            n[(n.region == r) & (n.method == method) & (n.neurons >= 500)]
            .set_index("donor")
            .join(m)
            .sort_values(["path", "donor"])
        )
        f = t[(t.region == r) & (t.method == method) & t.donor.isin(v.index)]
        yield Study(r, method, v, f, list(v.index[: max(8, len(v) // 4)]), (0.75, 17.5), "SEA-AD")


def subtype(u, pool):
    f = u.fine[u.fine.pool == pool]
    agg = f[f.donor.isin(u.ref)].groupby(["type", "parent"])
    a = agg[["nuclei", "UMI"] + GENES].sum()
    a["coverage"] = agg.size()
    a["eligible"] = (a.nuclei >= len(u.ref) * u.threshold[1]) & (
        a.coverage >= len(u.ref) * u.threshold[0]
    )
    a[GENES] = np.log2(1 + a[GENES].div(a.UMI, axis=0) * 1e6)
    a = a.reset_index().set_index("type")
    count = (
        f.pivot(index="donor", columns="type", values="nuclei")
        .reindex(index=u.test, columns=a.index)
        .fillna(0)
    )
    d = u.donors.loc[u.test].copy()
    # Joint linear contrasts retain the whole vector of within-donor counts.
    X = np.column_stack([np.ones(len(d)), d.path, d.age - d.age.mean(), d.female])
    y = np.log2((count.to_numpy() + 0.5) / (d.neurons.to_numpy()[:, None] + 0.5))
    Q = np.linalg.pinv(X)
    b = Q @ y
    h = (X * Q.T).sum(axis=1)
    se = np.linalg.norm((y - X @ b) * Q[1, :, None] / (1 - h[:, None]), axis=0)
    a["slope"] = b[1]
    a["p"] = 2 * stats.t.sf(np.abs(b[1] / se), len(d) - 4)
    a["lower"] = b[1] - stats.t.ppf(0.975, len(d) - 4) * se
    a["upper"] = 2 * b[1] - a.lower
    a = a.assign(pool=pool, **u.key)
    return a.reset_index()


def restricted_permutation(labels, values, rng, n=19999):
    perm = np.empty((n, len(labels)))
    for group in np.unique(labels):
        sel = labels == group
        perm[:, sel] = values[sel][rng.random((n, sel.sum())).argsort(axis=1)]
    return perm


def donor_check(u, d, x, rng):
    # Freedman–Lane residual permutations under a model containing age and sex only.
    counts = (
        u.fine.pivot(index="donor", columns="type", values="nuclei")
        .reindex(index=u.test, columns=d.type)
        .fillna(0)
    )
    test = u.donors.loc[u.test]
    y = np.log2((counts.to_numpy() + 0.5) / (test.neurons.to_numpy()[:, None] + 0.5))
    Z = np.column_stack([np.ones(len(test)), test.age - test.age.mean(), test.female])
    W = np.column_stack([Z, test.path])
    q = np.linalg.pinv(W)[-1]
    labels = d.parent.to_numpy()
    res = y - Z @ np.linalg.pinv(Z) @ y
    order = rng.random((4999, len(test))).argsort(axis=1)
    sim = normalize_ranks(-q[order] @ res, labels) @ x.T
    obs = normalize_ranks(-d.slope.to_numpy(), labels) @ x.T
    return (1 + (np.abs(sim) >= np.abs(obs) - 1e-12).sum(axis=0)) / 5000


def test_types(u, d, rng, mode="strict"):
    g = GENES + ["ANO3_KCNT1_mean", "ANO3_KCNT2_mean"]
    d = d.copy()
    d["ANO3_KCNT1_mean"] = (d.ANO3 + d.KCNT1) / 2
    d["ANO3_KCNT2_mean"] = (d.ANO3 + d.KCNT2) / 2
    labels = d.parent.to_numpy() if mode != "unstratified" else np.zeros(len(d))
    varying = sum((labels == c).sum() for c in np.unique(labels) if (labels == c).sum() > 1)
    answers = []
    for name in ["ANO3", "decline"]:
        r = p = don = np.full(len(g), np.nan)
        if varying >= 5:
            X = normalize_ranks(d[g].to_numpy().T, labels)
            y = normalize_ranks(
                d.ANO3.to_numpy() if name == "ANO3" else -d.slope.to_numpy(), labels
            )
            r = X @ y
            perm = restricted_permutation(labels, y, rng, n=19999 if mode == "strict" else 4999)
            p = (1 + (abs(perm @ X.T) >= abs(r) - 1e-12).sum(axis=0)) / (len(perm) + 1)
            p[~np.isfinite(r)] = np.nan
            if name == "decline" and mode == "strict":
                don = donor_check(u, d, X, rng)
                don[~np.isfinite(r)] = np.nan
        for j, gene in enumerate(g):
            if name == "ANO3" and (gene == "ANO3" or gene.endswith("_mean")):
                continue
            if mode != "strict" and gene not in ["KCNT1", "KCNT2", "ANO3"]:
                continue
            answers.append(
                dict(
                    feature=gene,
                    axis=name,
                    n_types=len(d),
                    varying=varying,
                    r=r[j],
                    p=p[j],
                    p_donor=don[j],
                )
            )
    return answers


def score_pair(x, y, rng):
    if len(x) < 5 or np.std(x) == 0 or np.std(y) == 0:
        return np.nan, np.nan
    l = np.zeros(len(x))
    xn = normalize_ranks(x, l)
    yn = normalize_ranks(y, l)
    obs = xn @ yn
    if len(x) <= 7:
        null = np.array(list(permutations(yn))) @ xn
        pv = np.mean(abs(null) >= abs(obs) - 1e-12)
    else:
        null = restricted_permutation(l, yn, rng, 9999) @ xn
        pv = (1 + np.sum(abs(null) >= abs(obs) - 1e-12)) / 10000
    return obs, pv


def run_types(studies):
    pair_rng = np.random.default_rng(BASE * 55)
    scores = []
    all_types = []
    chosen = []
    local = read("cps_local").rename(columns={"Cell Type": "type", "Region": "region"})
    for k, u in enumerate(studies):
        for j, pool in enumerate(POOLS):
            t = subtype(u, pool)
            t = t.merge(
                local[["region", "type", "negative", "median"]],
                on=["region", "type"],
                how="left",
                validate="1:1",
            )
            t["declining"] = False
            elig = t.eligible
            # A pre-set rank slice, descriptive only. No absolute death ordering is inferred.
            if elig.sum():
                bottom = t[elig].nsmallest(max(1, int(np.ceil(elig.sum() / 3))), "slope")
                t.loc[bottom.index, "declining"] = True
            all_types.append(t)
            v = t[elig]
            relaxed = t[(t.coverage >= 0.5 * len(u.ref)) & (t.nuclei >= len(u.ref) * 4)]
            for j2, (mode, subset) in enumerate(
                [("strict", v), ("unstratified", v), ("relaxed", relaxed)]
            ):
                rng = np.random.default_rng(BASE + 100 * k + 10 * j + j2)
                for row in test_types(u, subset, rng, mode):
                    scores.append(dict(**u.key, pool=pool, mode=mode, **row))
            for which, sub in [
                ("declining", v[v.declining]),
                ("other", v[~v.declining]),
                ("local_negative", v[v.negative >= 0.8]),
            ]:
                if len(sub) < 1:
                    continue
                for gene in ["KCNT1", "KCNT2"]:
                    r, p = score_pair(sub.ANO3.to_numpy(), sub[gene].to_numpy(), pair_rng)
                    chosen.append(
                        dict(
                            **u.key,
                            pool=pool,
                            group=which,
                            partner=gene,
                            n=len(sub),
                            r=r,
                            p=p,
                            ANO3_median=sub.ANO3.median(),
                            partner_median=sub[gene].median(),
                        )
                    )
    t = pd.concat(all_types, ignore_index=True)
    t["q"] = np.nan
    t.loc[t.eligible, "q"] = bh(t[t.eligible].p)
    save("subtypes", t)
    a = pd.DataFrame(scores)
    a["q_panel"] = a.groupby(["axis", "mode"]).p.transform(bh)
    a["q_donor"] = np.nan
    sel = (a.axis == "decline") & (a["mode"] == "strict")
    a.loc[sel, "q_donor"] = bh(a[sel].p_donor)
    save("rank_tests", a)
    b = pd.DataFrame(chosen)
    save("declining_profiles", b.assign(q=bh(b.p)))
    return t, a


def pools(u):
    v = u.fine.groupby(["donor", "pool"], as_index=False)[["nuclei", "UMI"] + GENES].sum()
    assert v.nuclei.min() > 0 and v.UMI.min() > 0
    v["depth"] = np.log2(v.UMI / v.nuclei)
    v[GENES] = np.log2(1 + v[GENES].div(v.UMI, axis=0) * 1e6)
    if u.assay == "SEA-AD":
        quality = read("quality")
        q = quality[(quality.region == u.region) & (quality.method == u.method)].copy()
        q["pool"] = q.parent.where(q.parent.isin(["Pvalb", "Sst"]), "Exc")
        q = q.groupby(["donor", "pool"], as_index=False)[["RIN_sum", "RIN_n"]].sum()
        q["rin"] = q.RIN_sum / q.RIN_n
        v = v.merge(q, on=["donor", "pool"], validate="1:1")
    v = v[v.nuclei >= 20].join(u.donors, on="donor")
    return v.assign(**u.key)


def partial(d, g, controls):
    # Partial Pearson correlation and two-sided t reference, one row per person.
    v = d[["ANO3", g] + controls].dropna()
    y = v[["ANO3", g]].to_numpy()
    X = np.column_stack([np.ones(len(v)), v[controls].to_numpy(float)])
    z = y - X @ np.linalg.pinv(X) @ y
    den = np.linalg.norm(z, axis=0).prod()
    if den <= 1e-10 or len(v) <= X.shape[1] + 1:
        return dict(n=len(v), r=np.nan, p=np.nan)
    r = z[:, 0] @ z[:, 1] / den
    df = len(v) - np.linalg.matrix_rank(X) - 1
    return dict(n=len(v), r=r, p=2 * stats.t.sf(abs(r) * np.sqrt(df / max(1e-15, 1 - r**2)), df))


def trajectories(all_pools):
    rows = []
    association = []
    for (study, region, pool), d in all_pools.groupby(["study", "region", "pool"]):
        for mode, cs in [
            ("base", ["age", "female"]),
            ("quality", ["age", "female", "depth"] + (["rin", "e4"] if study == "SEA-AD" else [])),
        ]:
            key = dict(study=study, region=region, pool=pool, model=mode)
            for gene in GENES:
                r = fit(d, gene, "path", cs)
                rows.append(dict(**key, feature=gene, **r))
                if gene != "ANO3":
                    association.append(dict(**key, feature=gene, **partial(d, gene, cs + ["path"])))
    a = pd.DataFrame(rows)
    a["q_panel"] = a.groupby("model").p.transform(bh)
    for k, out in [("beta", "ratio"), ("lo", "lower"), ("hi", "upper")]:
        a[out] = 2 ** a[k]
    save("trajectories", a)
    b = pd.DataFrame(association)
    b["q_panel"] = b.groupby("model").p.transform(bh)
    save("donor_correlation", b)
    return a


def resilience(a):
    s = a[(a.method == "10Xv3.1") & a.highV.eq(True)].copy()
    s = s.groupby(["donor", "pool"]).filter(lambda t: len(t) == 3)
    v = s.groupby(["donor", "pool"], as_index=False)[
        GENES + ["rin", "depth", "preserved", "age", "female", "e4"] + PATHO
    ].mean()
    results = []
    for pool, d in v.groupby("pool"):
        for model, controls in [
            ("pathology", PATHO),
            ("full", PATHO + ["age", "female", "e4", "rin", "depth"]),
        ]:
            for gene in GENES:
                fit0 = fit(d, gene, "preserved", controls)
                results.append(
                    dict(
                        pool=pool,
                        feature=gene,
                        model=model,
                        n_no=int(d.preserved.sum()),
                        n_dem=int(len(d) - d.preserved.sum()),
                        **fit0,
                    )
                )
    r = pd.DataFrame(results)
    r["q"] = r.groupby("model").p.transform(bh)
    for k, out in [("beta", "ratio"), ("lo", "lower"), ("hi", "upper")]:
        r[out] = 2 ** r[k]
    save("resilience", r)


def primary(ranks, trend):
    t = ranks[
        (ranks["mode"] == "strict") & (ranks.pool == "Exc") & (ranks.feature == "KCNT1")
    ].copy()
    t["contrast"] = t.axis + "_KCNT1"
    t["estimate"] = t.r
    t["units"] = "centered rank r"
    z = trend[(trend.model == "base") & (trend.pool == "Exc") & (trend.feature == "KCNT1")].copy()
    z["contrast"] = "disease_KCNT1"
    z["estimate"] = z.beta
    z["units"] = np.where(z.study.eq("SEA-AD"), "log2 per 0.5 CPS", "log2 AD vs no pathological AD")
    d = pd.concat([t, z], ignore_index=True)
    assert len(d) == 33 and set(d.contrast) == set(PRIMARY)
    d["q"] = bh(d.p)
    save(
        "primary",
        d[
            [
                "study",
                "region",
                "contrast",
                "estimate",
                "units",
                "p",
                "q",
                "p_donor",
                "n_types",
                "varying",
                "n",
                "lo",
                "hi",
                "ratio",
                "lower",
                "upper",
            ]
        ],
    )


def estimate_mean(x):
    y = np.asarray(x, float)
    if len(y) < 2 or np.std(y) < 1e-12:
        return dict(n=len(y), beta=np.mean(y), lo=np.nan, hi=np.nan, p=np.nan)
    m = y.mean()
    se = stats.sem(y)
    half = stats.t.ppf(0.975, len(y) - 1) * se
    return dict(
        n=len(y), beta=m, lo=m - half, hi=m + half, p=stats.t.sf(abs(m) / se, len(y) - 1) * 2
    )


def codetection(u, types):
    # A and B here count detections in individual nuclei, never pseudo-replicates for inference.
    raw = []
    by_type = []
    selected = types[(types.region == "PFC") & types.eligible]
    for depth in [0, 8]:
        t = read("codetection" + str(depth))
        t = t.merge(
            u.fine[["donor", "type", "pool", "nuclei"]], on=["donor", "type"], validate="m:1"
        )
        assert (t.N == t.nuclei).all()
        t = t.merge(selected[["type", "declining"]], on="type", how="left", validate="m:1")
        for label, sub in [
            ("all", t),
            ("declining", t[t.declining.eq(True)]),
            ("others", t[t.declining.eq(False)]),
        ]:
            for (pool, partner), a in sub.groupby(["pool", "partner"]):
                cols = ["N", "A", "B", "both", "null", "var_null"]
                d = a.groupby("donor")[cols].sum()
                d = d[d.N >= 20].join(u.donors[["path", "age", "female"]])
                d["excess"] = 100 * (d.both - d.null) / d.N
                r = estimate_mean(d.excess)
                disease = fit(d, "excess", "path", ["age", "female"])
                raw.append(
                    dict(
                        depth_bins=depth,
                        pool=pool,
                        subset=label,
                        partner=partner,
                        nuclei=d.N.sum(),
                        ANO3=d.A.sum(),
                        other=d.B.sum(),
                        both=d.both.sum(),
                        expected=d.null.sum(),
                        observed_over_expected=d.both.sum() / d.null.sum(),
                        **r,
                        AD_beta=disease["beta"],
                        AD_p=disease["p"],
                    )
                )
                if depth and label == "all" and partner in ["KCNT1", "KCNT2"]:
                    for typ, z in a.groupby("type"):
                        w = z[z.N >= 20]
                        if len(w) < 10:
                            continue
                        by_type.append(
                            dict(
                                pool=pool,
                                partner=partner,
                                subtype=typ,
                                nuclei=w.N.sum(),
                                both=w.both.sum(),
                                expected=w.null.sum(),
                                **estimate_mean(100 * (w.both - w.null) / w.N),
                            )
                        )
    a = pd.DataFrame(raw)
    a["q"] = a.groupby("depth_bins").p.transform(bh)
    a["AD_q"] = a.groupby("depth_bins").AD_p.transform(bh)
    save("codetection", a)
    t = pd.DataFrame(by_type)
    save("codetection_types", t.assign(q=bh(t.p)))


def within_types(studies, types):
    # Test within-type changes only where at least 20 individual donors contribute >=20 nuclei.
    records = []
    for u in studies:
        f = u.fine[u.fine.nuclei >= 20].copy()
        f[CORE] = np.log2(1 + 1e6 * f[CORE].div(f.UMI, axis=0))
        f["depth"] = np.log2(f.UMI / f.nuclei)
        f = f.join(u.donors[["path", "age", "female"]], on="donor")
        relevant = types[(types.region == u.region) & types.eligible].set_index("type")
        for typ, s in f.groupby("type"):
            if typ not in relevant.index or len(s) < 20:
                continue
            label = relevant.loc[typ]
            cov = ["age", "female", "depth"]
            for gene in ["ANO3", "KCNT1", "KCNT2"]:
                r = fit(s, gene, "path", cov)
                assoc = (
                    partial(s, gene, ["path"] + cov) if gene != "ANO3" else dict(r=np.nan, p=np.nan)
                )
                records.append(
                    dict(
                        region=u.region,
                        study=u.assay,
                        pool=label.pool,
                        type=typ,
                        feature=gene,
                        decline_slope=label.slope,
                        declining=label.declining,
                        local_negative=label.negative,
                        **r,
                        donor_r=assoc["r"],
                        donor_p=assoc["p"],
                    )
                )
    d = pd.DataFrame(records)
    d["q"] = bh(d.p)
    d["donor_q"] = np.nan
    sel = d.feature != "ANO3"
    d.loc[sel, "donor_q"] = bh(d.loc[sel, "donor_p"])
    save("within_type", d)


def gtex():
    g = read("gtex").pivot(index="tissueSiteDetailId", columns="geneSymbol", values="median")
    assert set(GENES) == set(g) and len(g) == 13
    save("gtex_tpm", g.reset_index(), E)
    rows = []
    for g0 in GENES:
        if g0 == "ANO3":
            continue
        r, p = stats.spearmanr(g.ANO3, g[g0])
        loo = [stats.spearmanr(g.drop(i).ANO3, g.drop(i)[g0]).statistic for i in g.index]
        rows.append(dict(feature=g0, r=r, p=p, loo_low=min(loo), loo_high=max(loo)))
    v = pd.DataFrame(rows)
    save("gtex_context", v.assign(q=bh(v.p)))


def mathys():
    d = read("mathys8").set_index(["population", "gene"])
    rows = []
    for pool, sign in [("Exc", -1), ("Inh", 1)]:
        for g in GENES:
            r = d.loc[(pool, g)] if (pool, g) in d.index else None
            row = dict(population=pool, gene=g, available=r is not None)
            if r is not None:
                row.update(
                    dict(
                        effect=r.effect,
                        oriented=sign * r.effect,
                        p=r.raw_p,
                        published_q=r.source_adj,
                    )
                )
            rows.append(row)
    v = pd.DataFrame(rows)
    save("rosmap_table8", v.assign(q=bh(v.p)))
    a = read("mathys9")
    save("rosmap_table9", a[(a.region == "allregions") & a.path.eq("nrad") & a.gene.isin(CORE)], E)


def depth_check(u):
    v = read("depth_checks")
    v = v[v.donor.isin(u.donors.index)]
    v["excess"] = 100 * (v.observed - v.expected) / v.N
    rows = []
    for (g, i, b), a in v.groupby(["partner", "scale", "leave_out"]):
        rows.append(
            dict(
                partner=g,
                scale=i,
                leave_out=b,
                nuclei=a.N.sum(),
                observed=a.observed.sum(),
                expected=a.expected.sum(),
                singletons=a.singleton_n.sum(),
                **estimate_mean(a.excess),
            )
        )
    t = pd.DataFrame(rows)
    save("depth_checks", t.assign(q=bh(t.p)))


def pfc_quality(u):
    # Batch and RNA quality controls for across-person correlations.
    a = read("pfc_batch").merge(
        u.fine[["donor", "type", "pool"]], on=["donor", "type"], validate="m:1"
    )
    b = u.fine.copy()
    rows = []
    for which in ["pool", "type"]:
        for label, s in a.groupby(which):
            if which == "type" and not label.startswith("Exc "):
                continue
            v = b[b[which] == label].groupby("donor")[["nuclei", "UMI"] + CORE].sum()
            batch = s.pivot_table(
                index="donor", columns="batch", values="n", aggfunc="sum", fill_value=0
            )
            assert np.array_equal(batch.sum(axis=1).to_numpy(), v.nuclei.to_numpy())
            batch = batch.div(v.nuclei, axis=0).iloc[:, 1:]
            q = s.groupby("donor")[["mito", "ribo", "n_genes"]].sum().div(v.nuclei, axis=0)
            v = v[v.nuclei >= 20].join(q).join(batch).join(u.donors[["path", "age", "female"]])
            v["depth"] = np.log2(v.UMI / v.nuclei)
            v[CORE] = np.log2(1 + v[CORE].div(v.UMI, axis=0) * 1e6)
            if len(v) < 40:
                continue
            base = ["path", "age", "female", "depth"]
            for name, ctrl in [
                ("base", base),
                ("batch", base + list(batch)),
                ("quality", base + list(batch) + list(q)),
            ]:
                for gene in ["KCNT1", "KCNT2", "SV2A"]:
                    rows.append(
                        dict(
                            level=which,
                            group=label,
                            model=name,
                            feature=gene,
                            **partial(v, gene, ctrl),
                        )
                    )
    t = pd.DataFrame(rows)
    t["q"] = t.groupby("model").p.transform(bh)
    save("pfc_quality", t)


def cluster_fit(s, g, ctrl, weighted=True):
    # Donor-clustered sandwich with CR1 small sample correction and t_{D-1}.
    s = s.dropna(subset=[g] + ctrl)
    R = pd.get_dummies(s.region, drop_first=True, dtype=float)
    X = np.column_stack([np.ones(len(s)), s.path, s[ctrl], R])
    assert np.linalg.matrix_rank(X) == X.shape[1]
    y = s[g].to_numpy()
    idx, ids = pd.factorize(s.donor)
    w = 1 / np.bincount(idx)[idx] if weighted else np.ones(len(s))
    A = np.linalg.solve((X.T * w) @ X, X.T * w)
    beta = A @ y
    scores = np.bincount(idx, weights=A[1] * (y - X @ beta))
    D = len(ids)
    se = np.linalg.norm(scores) * np.sqrt(D / (D - 1) * (len(s) - 1) / (len(s) - X.shape[1]))
    half = stats.t.ppf(0.975, D - 1) * se
    return dict(
        n=D,
        rows=len(s),
        beta=beta[1],
        ratio=2 ** beta[1],
        lower=2 ** (beta[1] - half),
        upper=2 ** (beta[1] + half),
        p=2 * stats.t.sf(abs(beta[1] / se), D - 1),
    )


def pooled(a):
    rows = []
    for group, d in a[a.study == "SEA-AD"].groupby("pool"):
        d = d.copy()
        d["ratio_KCNT1_ANO3"] = d.KCNT1 - d.ANO3
        d["ratio_KCNT1_KCNT2"] = d.KCNT1 - d.KCNT2
        for g in GENES + ["ratio_KCNT1_ANO3", "ratio_KCNT1_KCNT2"]:
            for name, cs in [
                ("base", ["age", "female"]),
                ("quality", ["age", "female", "depth", "rin", "e4"]),
                ("unweighted", ["age", "female"]),
            ]:
                r = cluster_fit(d, g, cs, name != "unweighted")
                rows.append(dict(pool=group, feature=g, model=name, **r))
    z = pd.DataFrame(rows)
    z["q"] = z.groupby("model").p.transform(bh)
    save("pooled", z)


def prior_scope(types):
    # Reproduce the earlier L2/3 IT + Pvalb + Sst design and isolate the excitatory subset.
    records = []
    selected = types[types.eligible & types.study.eq("SEA-AD")]
    for n, region in enumerate(sorted(selected.region.unique())):
        for i, parents in enumerate([["L23-IT", "Pvalb", "Sst"], ["L23-IT"], ["Pvalb"], ["Sst"]]):
            d = selected[(selected.region == region) & selected.parent.isin(parents)]
            labels = d.parent.to_numpy()
            if len(d) < 5:
                continue
            genes = ["ANO3", "KCNT1", "KCNT2", "ITPR1"]
            x = normalize_ranks(d[genes].to_numpy().T, labels)
            for j, axis in enumerate(["ANO3", "decline"]):
                y = x[0] if axis == "ANO3" else normalize_ranks(-d.slope.to_numpy(), labels)
                rng = np.random.default_rng(BASE * 2 + n * 100 + 10 * i + j)
                r = x @ y
                perm = restricted_permutation(labels, y, rng)
                pv = (1 + (abs(perm @ x.T) >= abs(r) - 1e-12).sum(axis=0)) / 20000
                for gene, r0, p0 in zip(genes, r, pv):
                    if gene == axis:
                        continue
                    records.append(
                        dict(
                            region=region,
                            scope="prior" if i == 0 else parents[0],
                            n=len(d),
                            feature=gene,
                            axis=axis,
                            r=r0,
                            p=p0 if np.isfinite(r0) else np.nan,
                        )
                    )
    tab = pd.DataFrame(records)
    save("prior_scope", tab.assign(q=bh(tab.p)))


def baseline_contrasts(studies, types):
    # Compare RNA levels in the lower-pathology donors only. Use types ranked by other donors.
    a = []
    for u in studies:
        for pool in POOLS:
            t = types[(types.region == u.region) & (types.pool == pool) & types.eligible]
            if len(t) < 5:
                continue
            v = u.fine[u.fine.donor.isin(u.ref)].merge(
                t[["type", "declining"]], on="type", validate="m:1"
            )
            g = v.groupby(["donor", "declining"])[["UMI", "nuclei"] + GENES].sum()
            g = g[g.nuclei >= 20]
            if g.index.get_level_values(1).nunique() < 2:
                continue
            log2 = np.log2(1 + g[GENES].div(g.UMI, axis=0) * 1e6)
            delta = (log2.xs(True, level=1) - log2.xs(False, level=1)).dropna()
            if len(delta) < 5:
                continue
            for gene in GENES:
                r = estimate_mean(delta[gene])
                a.append(dict(**u.key, pool=pool, feature=gene, **r))
    t = pd.DataFrame(a)
    for k, out in [("beta", "ratio"), ("lo", "lower"), ("hi", "upper")]:
        t[out] = 2 ** t[k]
    save("baseline_contrast", t.assign(q=bh(t.p)))


def disease_interaction(u):
    # Check differential ANO3-KCNT1 association over pathology. Avoid treating correlated types as iid.
    rows = []
    for study in u:
        pools0 = pools(study)
        for pool in POOLS:
            d = pools0[pools0.pool == pool].copy()
            if len(d) < 20:
                continue
            d["product"] = (d.ANO3 - d.ANO3.mean()) * (d.path - d.path.mean())
            for gene in ["KCNT1", "KCNT2"]:
                r = fit(d, gene, "product", ["path", "ANO3", "age", "female", "depth"])
                rows.append(dict(**study.key, pool=pool, feature=gene, **r))
    t = pd.DataFrame(rows)
    save("interaction", t.assign(q=bh(t.p)))


def main():
    OUT.mkdir(exist_ok=True)
    check()
    studies = [*sea(), rosmap()]
    members = []
    for u in studies:
        members.extend(
            dict(**u.key, donor=j, role="reference" if j in u.ref else "slope")
            for j in u.donors.index
        )
    save("members", members)
    types, ranks = run_types(studies)
    a = pd.concat([pools(u) for u in studies], ignore_index=True)
    trend = trajectories(a)
    primary(ranks, trend)
    resilience(a)
    codetection(studies[-1], types)
    within_types(studies, types)
    prior_scope(types)
    baseline_contrasts(studies, types)
    disease_interaction(studies)
    pooled(a)
    pfc_quality(studies[-1])
    depth_check(studies[-1])
    gtex()
    mathys()
    print("Atlas analyses complete")


if __name__ == "__main__":
    main()

"""Re-estimation from supplied donor tables. Any differences fail loudly."""

from common import *
from scipy.special import gammaln
from itertools import product, permutations
from geo import meta


def hedges(v, g):
    v = np.asarray(v)
    g = np.asarray(g, dtype=bool)
    x = v[g]
    y = v[~g]
    n, m = len(x), len(y)
    df = n + m - 2
    J = np.sqrt(2 / df) * np.exp(gammaln(df / 2) - gammaln((df - 1) / 2))
    sd = np.sqrt(
        ((x - x.mean()) @ (x - x.mean()) + (y - y.mean()) @ (y - y.mean())) / df
    )
    u = J * (x.mean() - y.mean()) / sd
    return dict(n1=n, n0=m, g=u, var=1 / n + 1 / m + u * u / (2 * df))


def pool(t):
    k = len(t)
    e = t["g"].to_numpy()
    v = t["var"].to_numpy()
    a = 1 / v
    Q = a @ ((e - a @ e / a.sum()) ** 2)
    tau = max((Q - (k - 1)) / (a.sum() - a @ a / a.sum()), 0)
    w = 1 / (v + tau)
    u = w @ e / w.sum()
    hk = np.sqrt((w @ (e - u) ** 2) / (w.sum() * (k - 1)))
    mhk = max(hk, w.sum() ** (-0.5))
    crit = stats.t.ppf(0.975, k - 1)
    return dict(
        k=k,
        g=u,
        Q=Q,
        I2=max(0, 1 - (k - 1) / Q) * 100,
        tau_sq=tau,
        HKlow=u - crit * hk,
        HKhigh=u + crit * hk,
        p=2 * stats.t.sf(abs(u / hk), k - 1),
        mHKlow=u - crit * mhk,
        mHKhigh=u + crit * mhk,
        mHKp=2 * stats.t.sf(abs(u / mhk), k - 1),
    )


def tissue():
    w = PR / "wall1/results"
    p = PR / "p3/results"
    a = pd.read_csv(w / "donors.csv")
    data = []
    for study, g in a.groupby("study"):
        if study == 33463:
            continue
        data.append(dict(series="discovery", name=str(study), **hedges(g.lock, g.case)))
    d = pd.concat(
        [pd.read_csv(p / "donors.csv"), pd.read_csv(p / "additional_donors.csv")]
    )
    for name, g in d.groupby("contrast"):
        t = sc(g)
        assert np.allclose(t, g.lock, atol=1e-6), (name, (t - g.lock).abs().max())
        if g.case.nunique() == 2:
            data.append(dict(series="followup", name=name, **hedges(t, g.case)))
    f = pd.DataFrame(data)
    save(f, "tissue_replay")
    a1 = f[f.series == "discovery"]
    a2 = f[f.name.isin(["48149 lung", "130391 artery IPAH", "84538 artery PAH"])]
    assert len(a1) == 5 and len(a2) == 3
    r = [
        dict(comparison="discovery", **pool(a1)),
        dict(comparison="held out mixed", **pool(a2)),
        dict(
            comparison="discovery bulk only",
            **pool(a1[a1.name.isin(["113439", "117261"])]),
        ),
        dict(
            comparison="held out arteries only",
            **pool(a2[a2.name.str.contains("artery")]),
        ),
        dict(
            comparison="mixed plus nonoverlapping PHBI IDs",
            **pool(pd.concat([a2, f[f.name.str.startswith("254617")]])),
        ),
    ]
    for k in a2.name:
        r.append(dict(comparison="omit " + k, **pool(a2[a2.name != k])))
    assert np.isclose(r[0]["g"], 0.83877882625) and np.isclose(
        r[1]["g"], -0.15006848968
    )
    save(r, "tissue_meta")
    print(
        pd.DataFrame(r)[["comparison", "g", "I2", "p", "mHKp"]]
        .round(5)
        .to_string(index=False),
        flush=True,
    )
    b = pd.read_csv(w / "blood.csv")
    q = []
    for k in ["lock", "reserve"]:
        x = b[k]
        y = b[k + "_oof"]
        # Rearrangement theorem: cross-person ranks range from -1 to +1 for tie-free equal-size marginals.
        rho = stats.spearmanr(x, y)
        q.append(
            dict(
                score=k,
                n=len(b),
                r2=1 - ((x - y) ** 2).sum() / ((x - x.mean()) ** 2).sum(),
                oof_rho=rho.statistic,
                p_naive=rho.pvalue,
            )
        )
    save(q, "blood_oof")
    out = []
    for label, mode in [
        ("249696 CTEPH RV", "ordered"),
        ("249696 CTEPH RV", "high risk"),
        ("198618 RV", "decompensated"),
        ("24988 fibrotic lung", "severe"),
    ]:
        u = d[d.contrast == label].copy()
        if "249696" in label:
            y = u.risk if mode == "ordered" else u.risk.eq(2).astype(int)
        else:
            ss = label.partition(" ")[0]
            m = (
                meta(
                    PR
                    / ("p4" if ss == "198618" else "p3")
                    / ("data/m198618.gz" if ss == "198618" else "data/m24988.gz")
                )
                if ss == "198618"
                else meta(next((PR / "p3").rglob("m24988.gz")))
            )
            m = m.set_index("geo_accession")
            u = u[u.case == 1]
            m = m.loc[u.iloc[:, 0]]
            if ss == "198618":
                y = m.title.str.lower().str.contains("decomp").astype(int)
            else:
                print(
                    "fibrotic fields",
                    [
                        (k, m[k].unique()[:4].tolist())
                        for k in m
                        if 1 < m[k].nunique() < 7
                    ][:6],
                    flush=True,
                )
                choices = [
                    k
                    for k in m
                    if m[k].astype(str).str.contains("severe", case=False).sum() == 17
                ]
                if not choices:
                    continue
                y = m[choices[0]].str.contains("severe", case=False).astype(int)
        rho = stats.spearmanr(u.lock, y)
        out.append(
            dict(
                study=label,
                contrast=mode,
                n=len(u),
                rho=rho.statistic,
                p_asymptotic=rho.pvalue,
            )
        )
    save(out, "severity_replay")


def families():
    w = PR / "uni"
    a = (
        pd.read_csv(w / "data/carrier.gz", sep="\t", index_col=0)
        .rename(index={"CYR61": "CCN1", "CTGF": "CCN2"})
        .groupby(level=0)
        .mean()
    )
    prior = pd.read_csv(w / "results/modifiers.csv")
    b = a.loc[prior.gene]
    val = []
    alts = []
    for h in range(1, 4):
        u = b.filter(regex=f"^Fam{h}_(Carrier|HPAH)").copy()
        v = u.to_numpy()
        effects = (v * v.shape[1] - v.sum(axis=1, keepdims=True)) / (v.shape[1] - 1)
        val.append(effects[:, list(u.columns).index(f"Fam{h}_Carrier")])
        alts.append(effects)
    X = np.stack(val, axis=1)
    tests = (
        np.abs(X @ np.array(list(product([-1, 1], repeat=3))).T)
        >= np.abs(X.sum(axis=1, keepdims=True)) - 1e-9
    )
    f = pd.DataFrame(X, columns=["F1", "F2", "F3"])
    f["gene"] = prior.gene
    f["delta"] = X.mean(axis=1)
    f["p_sign"] = tests.mean(axis=1)
    f["q_sign"] = bh(f.p_sign)
    perm = np.stack([sum(v) for v in product(*[list(a.T) for a in alts])], axis=1)
    f["p_exchangeable"] = (
        np.abs(perm) >= np.abs(X.sum(axis=1, keepdims=True)) - 1e-9
    ).mean(axis=1)
    f["q_exchangeable"] = bh(f.p_exchangeable)
    assert (
        np.allclose(f.p_sign, prior.p)
        and np.allclose(f.delta, prior.delta)
        and np.allclose(f.q_sign, prior.q)
    )
    print(f[f.gene == "BIRC3"].to_string(index=False), flush=True)
    save(f, "family_replay")
    z = []
    for mult in [1, 31, 20000]:
        for n in range(2, 1201):
            # Two-sided exact binomial sign-test power for an independent-family direction probability.
            target = 0.05 / (2 * mult)
            critical = stats.binom.ppf(target, n, 0.5)
            if stats.binom.cdf(critical, n, 0.5) > target:
                critical -= 1
            if critical < 0:
                continue
            for prob in [0.6, 0.7, 0.8, 0.9]:
                power = stats.binom.cdf(critical, n, prob) + stats.binom.sf(
                    n - critical - 1, n, prob
                )
                if power >= 0.8 and not any(
                    r["tests"] == mult and r["direction_probability"] == prob for r in z
                ):
                    z.append(
                        dict(
                            tests=mult,
                            direction_probability=prob,
                            first_n=n,
                            actual_power=power,
                            two_sided_floor=2.0 ** (1 - n),
                            min_possible_n=int(np.ceil(1 + np.log2(mult / 0.05))),
                        )
                    )
            if len([r for r in z if r["tests"] == mult]) == 4:
                break
    save(z, "family_design")


if __name__ == "__main__":
    tissue()
    families()

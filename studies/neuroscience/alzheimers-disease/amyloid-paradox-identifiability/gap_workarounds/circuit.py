"""Severity series, published signal checks, and simulated matched-state discrimination."""

from shared import read, write, BOUND
from scipy.stats import norm, rankdata, chi2
import numpy as np
from itertools import combinations


def save(n, x, tag=None):
    if tag:
        return write("circuits/results/" + n, x, tag)
    return write("circuits/results/" + n, x)


def pool(x, s):
    w = 1 / s**2
    m = np.sum(x * w) / sum(w)
    z = 1 / np.sqrt(sum(w))
    return dict(
        mean=m,
        se=z,
        lo=m - 1.96 * z,
        hi=m + 1.96 * z,
        heterogeneity_p=chi2.sf(np.sum(w * (x - m) ** 2), len(x) - 1),
    )


def severity():
    q = read("circuits/data/severity")
    q["se"] = (q.hi - q.lo) / (2 * norm.ppf(0.5 + q.level / 200))
    rows = []
    for drug, g in q[q.source.str.startswith("TA111")].groupby("drug"):
        g = g.set_index("mmse")
        m = g.loc["21+"]
        # Galantamine and rivastigmine already include 10-14 within the 10-20 estimates.
        if "10-20" in g.index:
            a = g.loc["10-20"]
            a_mean, a_se = a.lift, a.se
        else:
            a = g.loc[["10-14", "15-20"]]
            w = a.n / a.n.sum()
            a_mean, a_se = w @ a.lift, np.linalg.norm(w * a.se)
        for label, y, s in [
            ("21+", m.lift, m.se),
            ("10-20", a_mean, a_se),
            ("10-14", g.loc["10-14"].lift, g.loc["10-14"].se),
        ]:
            rows.append(dict(drug=drug, mmse=label, mean=y, se=s, lo=y - 1.96 * s, hi=y + 1.96 * s))
    g = save("strata", rows, BOUND)
    estim = []
    for label, v in g.groupby("mmse"):
        estim.append(dict(contrast=label, **pool(v["mean"], v.se)))
    h = q.query("scope=='severe_series'")
    estim.append(dict(contrast="advanced_SIB", **pool(h.lift, h.se)))
    wide = g.pivot(index="drug", columns="mmse", values=["mean", "se"])
    for j in ["10-20", "10-14"]:
        x = wide["mean"][j] - wide["mean"]["21+"]
        for corr in [-0.5, 0, 0.5]:
            a, b = wide["se"][j], wide["se"]["21+"]
            st = np.sqrt(a * a + b * b - 2 * corr * a * b)
            p = pool(x, st)
            estim.append(
                dict(
                    contrast=j + " minus mild",
                    rho=corr,
                    **p,
                    p_plateau=2 * norm.sf(abs(p["mean"] / p["se"])),
                )
            )
    save("effects", estim, BOUND)
    # Challenge a fixed response ratio for 10-14 relative to mild. No nested data counted twice.
    w = wide["mean"]
    s = wide["se"]
    rows = []
    for ratio in np.round(np.linspace(0, 7, 701), 4):
        cost = (
            (w["10-14"] - ratio * w["21+"]) ** 2 / (s["10-14"] ** 2 + ratio**2 * s["21+"] ** 2)
        ).sum()
        rows.append(dict(ratio=ratio, cost=cost))
    u = save("shape", rows)
    u["in_profile"] = u.cost <= u.cost.min() + chi2.ppf(0.95, 1)
    save("shape", u)


def restoration():
    d = read("circuits/data/repair")
    v = d.pivot(index=["loss_pct", "seed"], columns="condition", values="accuracy")
    rows = []
    for pct, g in v.groupby(level=0):
        for k in ["different_infer", "same_infer", "different_silent"]:
            y = (g[k] - g.damage) * 100
            rows.append(
                dict(
                    loss=pct,
                    regime=k,
                    networks=len(y),
                    lift=y.mean(),
                    lo=y.mean() - 1.96 * y.sem(),
                    hi=y.mean() + 1.96 * y.sem(),
                    baseline=g.damage.mean(),
                    repaired=g[k].mean(),
                )
            )
    save("restoration", rows)


def roc(a, b):
    # Recoverable / preserved is the higher score under the chosen orientation.
    n = a.shape[-1]
    return (
        rankdata(np.concatenate([a, b], axis=-1), axis=-1)[..., :n].sum(axis=-1) - n * (n + 1) / 2
    ) / (n * b.shape[-1])


def response_bounds():
    # Assume greater reduction among responders, no ties and literal overlap of the two ranges.
    rows = []
    for r in read("circuits/data/overlap").itertuples():
        m, n = round(100 * r.r_overlap / r.r_pct), round(100 * r.nr_overlap / r.nr_pct)
        a, b = r.r_overlap, r.nr_overlap
        low = m * n - a * b
        high = m * n - (a + b - 1)
        full = r.r_total * r.nr_total
        rows.append(
            dict(
                measure=r.measure,
                m=m,
                n=n,
                pairs=m * n,
                min_wins=low,
                max_wins=high,
                lo=low / (m * n),
                hi=high / (m * n),
                full_pairs=full,
                full_lo=low / full,
                full_hi=1 - (m * n - high) / full,
            )
        )
    save("response_bounds", rows, BOUND)


def empirical():
    raw = read("circuits/data/p30")
    raw["uv"] = (457.5 - raw.y_px) * 50 / (457.5 - 43)
    save("amplitudes", raw, BOUND)
    tests = []
    for pos in [["control"], ["control", "MCI"], ["MCI"]]:
        x = raw if pos != ["MCI"] else raw[raw.group != "control"]
        y = x.uv.values
        lab = x.group.isin(pos).values
        auc = roc(y[lab], y[~lab])
        ranks = rankdata(y)
        c = sum(lab)
        null = np.array(
            [
                (ranks[list(j)].sum() - c * (c + 1) / 2) / (c * (len(y) - c))
                for j in combinations(range(len(y)), c)
            ]
        )
        rng = np.random.default_rng(42)
        boot = roc(rng.choice(y[lab], (30000, c)), rng.choice(y[~lab], (30000, len(y) - c)))
        tests.append(
            dict(
                higher="+".join(pos),
                auc=auc,
                n1=c,
                n0=len(y) - c,
                p_exact=np.mean(abs(null - 0.5) >= abs(auc - 0.5) - 1.0e-10),
                lo=np.quantile(boot, 0.025),
                hi=np.quantile(boot, 0.975),
            )
        )
    save("diagnosis", tests, BOUND)


def analytical(d, sigma=1, rho=0, n=1):
    return norm.cdf(d / (np.sqrt(2) * sigma * np.sqrt(rho + (1 - rho) / n)))


def benchmark():
    u = read("circuits/data/probes").query("probe=='P30'").set_index("group")
    diff = u.loc["control", "value"] - u.loc["AD", "value"]
    rms = np.sqrt((u.loc["control", "sd"] ** 2 + u.loc["AD", "sd"] ** 2) / 2)
    pc = read("circuits/data/probes").query("probe=='PCI_ST'").set_index("group")
    pc_d = (pc.loc["control", "value"] - pc.loc["AD", "value"]) / np.sqrt(np.mean(pc.sd**2))
    d = dict(P30=diff / rms, PCI=pc_d, acute=read("circuits/data/acute").d.max())
    # Contrast fractions and nuisance correlations are assumptions, not estimated sensitivities.
    g = np.random.default_rng(55019)
    rows = []
    for target in ["memory", "volume"]:
        for probe, z in d.items():
            for f in [-0.25, 0, 0.1, 0.25, 0.5, 1.0]:
                for n, rho, sig in [(1, 0, 1), (4, 0.6, 1), (4, 0, 1), (1, 0, 2)]:
                    scale = sig * np.sqrt(rho + (1 - rho) / n)
                    a = g.normal(z * f / 2, scale, (350, 100))
                    b = g.normal(-z * f / 2, scale, (350, 100))
                    r = roc(a, b)
                    rows.append(
                        dict(
                            target=target,
                            probe=probe,
                            fraction=f,
                            repeats=n,
                            rho=rho,
                            noise=sig,
                            d=z,
                            auc=analytical(z * f, sig, rho, n),
                            mc=r.mean(),
                            lo=np.quantile(r, 0.025),
                            hi=np.quantile(r, 0.975),
                            sensitivity90=norm.cdf(z * f / scale - norm.ppf(0.9)),
                        )
                    )
    save("roc", rows)
    # Approximate finite-source uncertainty under normal sampling, separately from test-set noise.
    uncertain = []
    for probe, source in [("PCI", pc), ("P30", u)]:
        means = []
        variances = []
        for group in ["control", "AD"]:
            r = source.loc[group]
            means.append(g.normal(r.value, r.sd / np.sqrt(r.n), 50000))
            variances.append(r.sd**2 * g.chisquare(r.n - 1, 50000) / (r.n - 1))
        z = (means[0] - means[1]) / np.sqrt(np.mean(variances, axis=0))
        for fraction in [0.1, 0.25, 0.5, 1.0]:
            auc = analytical(z * fraction)
            uncertain.append(
                dict(
                    probe=probe,
                    transfer=fraction,
                    median=np.median(auc),
                    lo=np.quantile(auc, 0.025),
                    hi=np.quantile(auc, 0.975),
                )
            )
    save("source_noise", uncertain)
    # Exact negative, sham artifact, sign reversal, and a state-independent rescue.
    neg = []
    for name, effect, artifact in [
        ("static", 0, 0),
        ("no coupling", 0, 0),
        ("confounded", 0, 0.8),
        ("active", 0.5, 0),
        ("reversed", -0.5, 0),
    ]:
        n = 20000
        label = np.r_[np.ones(n), np.zeros(n)]
        nu = g.normal(0, 0.8, 2 * n) + artifact * label
        active = effect * label + nu + g.normal(size=2 * n)
        sham = nu + g.normal(0, 0.6, size=2 * n)
        for measure, score in [("raw", active), ("sham", sham), ("corrected", active - sham)]:
            neg.append(
                dict(
                    scenario=name,
                    signal=effect,
                    artifact=artifact,
                    test=measure,
                    auc=roc(score[:n], score[n:]),
                )
            )
    save("shams", neg)
    # A clinical MRI volume scale cannot identify response per mL.
    v = read("circuits/data/volume")
    r = []
    for x in v[v.study.isin(["CLARITY", "TRAILBLAZER-ALZ 2"]) & v.low.notna()].itertuples():
        for goal in [0.6, 0.7, 0.8, 0.9]:
            need = norm.ppf(goal) * np.sqrt(2)
            r.append(
                dict(
                    study=x.study,
                    extra_ml=x.excess_loss,
                    goal=goal,
                    d_needed=need,
                    p30_uV=need * rms,
                    required_uV_mL=need * rms / x.excess_loss,
                    low=need * rms / x.high,
                    high=need * rms / x.low,
                    acute_d_multiples=need / d["acute"],
                )
            )
    save("requirements", r, BOUND)


if __name__ == "__main__":
    severity()
    restoration()
    response_bounds()
    empirical()
    benchmark()

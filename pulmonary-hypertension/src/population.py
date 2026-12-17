"""Partial identification of penetrance and the sex pattern. Aggregate targets are from different populations."""

from common import *
from scipy.optimize import brentq, root
from scipy.special import expit
from itertools import product
from survival import fit
from clinical import datasets
from imaging import cohorts
from outcomes import data, pick


def penetrance():
    rows = []
    for p0, p1, v in product(
        [0.14, 0.20, 0.27, 0.42], [0.01, 0.005], [0.0, 0.25, 0.5, 1.0, 2.0, 4.0]
    ):

        def baseline(p):
            return -np.log1p(-p) if v == 0 else np.expm1(-v * np.log1p(-p)) / v

        u = baseline(p1) / baseline(p0)
        q = (
            -np.expm1(-u * baseline(p0))
            if v == 0
            else -np.expm1(-np.log1p(v * u * baseline(p0)) / v)
        )
        assert abs(q - p1) < 1e-10
        rows.append(
            dict(
                start=p0,
                target=p1,
                frailty_var=v,
                multiplicative_hazard_boundary=u,
                barrier=-np.log(u),
                fraction_full_protection_equal_risk=1 - p1 / p0,
            )
        )
    save(rows, "penetrance")
    # DELPHI-2 composite detection, including baseline discoveries.
    tf, tm = 114.4, 101.2
    exact = stats.binomtest(4, 5, tf / (tf + tm))
    l, h = exact.proportion_ci()
    save(
        [
            dict(
                f_detections=4,
                f_years=tf,
                m_detections=1,
                m_years=tm,
                ratio=4 * tm / tf,
                lo=tm / tf * l / (1 - l),
                hi=tm / tf * h / (1 - h),
                p=exact.pvalue,
                estimand="conditional Poisson ratio if all discoveries treated as incident",
            )
        ],
        "carrier_detections",
    )


def selection():
    # Truncated normal at female/male carrier penetrance. Event triggers on U>q. After presentation,
    # hazard conditional on U is exponential in beta*U, no direct sex term needed in one witness.
    probs = np.array([0.42, 0.14])
    q = stats.norm.isf(probs)
    z, w = np.polynomial.legendre.leggauss(200)
    u = q[:, None] + (9 - q[:, None]) * (1 + z) / 2
    weights = stats.norm.pdf(u) * (9 - q[:, None]) * w / 2 / probs[:, None]
    assert np.allclose(weights.sum(axis=1), 1)

    def ratio(b):
        means = stats.norm.sf(q - b) / probs
        return means[1] / means[0]

    target = 1.46
    b0 = brentq(lambda b: ratio(b) - target, 0, 3)

    # Match a 5.5 percentage point female-minus-male RVEF gap, using 40% as illustrative female value.
    def means(ab):
        return (weights * 100 * expit(ab[0] - ab[1] * u)).sum(1)

    result = root(lambda ab: means(ab) - [40.0, 34.5], [0.0, 0.4])
    assert result.success
    ab = result.x
    rr = 100 * expit(ab[0] - ab[1] * u)
    sd = np.sqrt(((rr - means(ab)[:, None]) ** 2 * weights).sum(1))
    # Approximate population Cox coefficient by its score equation with administrative censoring.
    # This is an existence example, not inference from mixed PH and carrier data.
    xt, wt = np.polynomial.legendre.leggauss(90)

    def pop(b, logdirect, H):
        rate = np.exp(b * (u - 1) + np.array([0.0, logdirect])[:, None])

        def curves(grid):
            wt0 = weights[:, :, None] * np.exp(-rate[:, :, None] * grid)
            surv = wt0.sum(1)
            deaths = (wt0 * rate[:, :, None]).sum(1)
            return surv, deaths

        at, density = curves(H * (1 + xt) / 2)
        frac = np.array([0.628, 0.372])[:, None]

        def score(loghr):
            scale = frac * at * np.array([1.0, np.exp(loghr)])[:, None]
            return wt @ (
                frac[1] * density[1]
                - scale[1] / scale.sum(axis=0) * (frac * density).sum(0)
            )

        cox = np.exp(brentq(score, -6, 6))
        surv, d = curves(np.array([0, H]))
        hz = d / surv
        assert np.isclose(hz[1, 0] / hz[0, 0], ratio(b) * np.exp(logdirect), rtol=1e-7)
        return dict(
            pop_cox=cox,
            hr_initial=hz[1, 0] / hz[0, 0],
            hr_final=hz[1, 1] / hz[0, 1],
            survival_f=surv[0, 1],
            survival_m=surv[1, 1],
        )

    out = []
    for H in [0.05, 0.20, 0.50, 1.0]:
        b = brentq(lambda t: pop(t, 0, H)["pop_cox"] - target, 0, 2.0)
        for explanation, bb in [
            ("direct only", 0.0),
            ("combination", 0.5 * b),
            ("selection only", b),
            ("initial match only", b0),
        ]:
            direct = (
                0
                if explanation in ("selection only", "initial match only")
                else brentq(lambda t: pop(bb, t, H)["pop_cox"] - target, -1, 1)
            )
            row = pop(bb, direct, H)
            if explanation != "initial match only":
                assert abs(row["pop_cox"] - target) < 1e-6
            out.append(
                dict(
                    horizon=H,
                    explanation=explanation,
                    carrier_f=probs[0],
                    carrier_m=probs[1],
                    beta=bb,
                    direct_multiplier=np.exp(direct),
                    rvef_intercept=ab[0],
                    rvef_slope=ab[1],
                    rvef_f=means(ab)[0],
                    rvef_m=means(ab)[1],
                    sd_f=sd[0],
                    sd_m=sd[1],
                    **row,
                )
            )
    save(out, "sex_models")
    # Existence boundary for instantaneous hazard ratio under nested thresholds, any positive risk.
    rows = []
    for f, m in [
        (0.42, 0.14),
        (0.28, 0.14),
        (0.2, 0.15),
        (0.10, 0.10),
        (0.10, 0.035),
        (0.035, 0.0099),
    ]:

        def rf(b):
            d = stats.norm.sf(stats.norm.isf([f, m]) - b) / [f, m]
            return d[1] / d[0]

        for tar in [1.07, 1.46, 1.98]:
            rows.append(
                dict(
                    f=f,
                    m=m,
                    target=tar,
                    bound=f / m,
                    attainable=tar < f / m,
                    beta=brentq(lambda b: rf(b) - tar, 0, 10)
                    if tar < f / m
                    else np.nan,
                )
            )
    save(rows, "sex_bounds")


def empirical():
    b, a = datasets()
    p, m = cohorts()
    rows = []
    for source, d in [
        ("ASPIRE train", pick(data("train")[0], "zero")),
        ("ASPIRE test", pick(data("test")[0], "zero")),
        ("Brussels PAH", p),
    ]:
        if source.startswith("ASPIRE"):
            t = d["T"].values
            e = d.D.values
            adj = [
                ["male", "age10"],
                ["male", "age10", "advanced"],
                ["male", "age10", "advanced", "walk0"],
            ]
        else:
            t = d.time.values
            e = d.event.values.astype(int)
            adj = [
                ["male", "age"],
                ["male", "age", "fc34"],
                ["male", "age", "fc34", "ratio"],
            ]
        for x in [["male"]] + adj:
            try:
                beta, _, _, se = fit(d[x].values.astype(float), t, e, check=True)
            except ValueError:
                continue
            rows.append(
                dict(
                    source=source,
                    n=len(d),
                    events=e.sum(),
                    male=d.male.sum(),
                    terms=" + ".join(x),
                    hr_male=np.exp(beta[0]),
                    lo=np.exp(beta[0] - 1.96 * se[0]),
                    hi=np.exp(beta[0] + 1.96 * se[0]),
                    p=2 * stats.norm.sf(abs(beta[0] / se[0])),
                )
            )
    save(rows, "sex_survival")
    rows = []
    for source, d, features, adj in [
        ("CMR mixed", m, ["ef", "sv_esv"], ["age", "pvr", "rhcmpap"]),
        ("Brussels PAH", p, ["tapse"], ["age", "spap"]),
        ("CTEPH", b, ["CI", "TAPSE", "score"], ["age", "PVR", "mPAP"]),
        ("LV failure", a, ["CI", "score"], ["age", "sPAP", "PCWP_mmHg"]),
    ]:
        if "male" not in d:
            d["male"] = 1 - d.female
        for feat in features:
            for cov in [adj[:1], adj]:
                q = d[[feat, "male"] + cov].dropna().astype(float)
                model = sm.OLS(q[feat], sm.add_constant(q[["male"] + cov])).fit(
                    cov_type="HC3", use_t=True
                )
                lo, hi = model.conf_int().loc["male"]
                rows.append(
                    dict(
                        source=source,
                        n=len(q),
                        male=q.male.sum(),
                        outcome=feat,
                        adjust=" + ".join(cov),
                        male_minus_female=model.params["male"],
                        lo=lo,
                        hi=hi,
                        p=model.pvalues["male"],
                    )
                )
    df = pd.DataFrame(rows)
    df["q_all"] = bh(df.p)
    save(df, "sex_phenotypes")


def ancestry():
    # Under a single causal allele, the proxy regression slope is beta*r*sd_causal/sd_proxy.
    out = []
    for c, m, r in product(
        [0.01, 0.12, 0.3], [0.03, 0.12, 0.3], [-0.8, -0.25, 0, 0.25, 0.8, 1.0]
    ):
        q = c * m + r * np.sqrt(c * (1 - c) * m * (1 - m))
        ok = max(c + m - 1, 0) - 1e-12 <= q <= min(c, m) + 1e-12
        if ok:
            out.append(
                dict(
                    causal_af=c,
                    marker_af=m,
                    r=r,
                    shared_haplotype=q,
                    typed_variance_explained=r**2,
                    proxy_per_allele_slope_if_beta1=r
                    * np.sqrt(c * (1 - c) / m / (1 - m)),
                )
            )
    save(out, "proxy_transport")


if __name__ == "__main__":
    penetrance()
    selection()
    empirical()
    ancestry()

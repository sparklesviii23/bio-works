"""Recompute the original dip tests. Contrast them with one continuous latent rate
and with library-size matched simulated populations. Tests against the fitted
distribution are parametric diagnostics, not calibrated evidence for two states."""

from common import *
from scipy.optimize import minimize
from scipy.special import gammaln
from diptest import diptest, dipstat
import warnings

rng = np.random.default_rng(140316)
B = 499


def rate_fit(y, depth):
    mu = depth * y.sum() / depth.sum()
    alpha = max(0.01, np.sum((y - mu) ** 2 - y) / np.sum(mu**2))

    def nll(z):
        rate, k = np.exp(z)
        m = depth * rate
        return -np.sum(
            gammaln(y + k) - gammaln(k) - k * np.log1p(m / k) + y * np.log(m / (k + m))
        ) / len(y)

    z = minimize(
        nll,
        np.log([y.sum() / depth.sum(), 1 / alpha]),
        method="L-BFGS-B",
        bounds=[(-24, 0), (-8, 10)],
        options={"ftol": 1e-12},
    )
    if not z.success:
        z = minimize(nll, z.x, method="Nelder-Mead", bounds=[(-24, 0), (-8, 10)])
    assert z.success
    return np.exp(z.x)


def main():
    c = pd.read_csv(PR / "uni/data/cells.csv.gz")
    assert set(S) == set(c.columns[:7])
    rows = []
    null = []
    sims = []
    for (st, donor, typ), d in c.groupby(["study", "id", "type"]):
        if len(d) < 50:
            continue
        obs = d[S].sum(axis=1).to_numpy()
        depth = d.total.to_numpy()
        if obs.sum() == 0:
            continue
        info = dict(study=st, donor=donor, cell=typ)
        for cond in ["all", "detected"]:
            i = obs >= int(cond == "detected")
            v = np.log1p(1e4 * obs[i] / depth[i])
            if len(v) < 50 or v.std() == 0:
                continue
            t, p = diptest(v)
            rows.append(dict(**info, subset=cond, n=len(v), dip=t, p=p))
        t = dipstat(np.log1p(1e4 * obs / depth))
        r, k = rate_fit(obs, depth)
        zero = (obs == 0).mean()
        prob = k / (k + r * depth)
        test = []
        zz = []
        # Single gamma mixing distribution with one mode (or monotonically decreasing).
        for _ in range(B):
            sim = rng.negative_binomial(k, prob)
            test.append(dipstat(np.log1p(1e4 * sim / depth)))
            zz.append((sim == 0).mean())
        lo, hi = np.quantile(test, [0.025, 0.975])
        null.append(
            dict(
                **info,
                n=len(obs),
                rate=r,
                shape=k,
                zero=zero,
                expected_zero=np.mean(prob**k),
                obs_dip=t,
                median_dip=np.median(test),
                lo=lo,
                hi=hi,
                zero_lo=np.quantile(zz, 0.025),
                zero_hi=np.quantile(zz, 0.975),
                p_disp=(1 + np.sum(np.array(test) >= t - 1e-12)) / (1 + B),
            )
        )
        sims.append(test)
    d = pd.DataFrame(rows)
    d["q"] = bh(d.p)
    a = pd.read_csv(PR / "uni/results/cell_modes.csv")
    check = d.merge(a, on=["study", "donor", "cell", "subset", "n"], validate="1:1")
    assert len(check) == len(d) == len(a) and np.allclose(
        check.dip_x, check.dip_y, atol=1e-7
    )
    assert ((check.q_x < 0.05) == (check.q_y < 0.05)).all()
    save(d.drop(columns="donor"), "zero_replay")
    n = pd.DataFrame(null)
    n["q_disp"] = bh(n.p_disp)
    save(n.drop(columns="donor"), "zero_gamma")
    crit = dip_bound(d[d.subset == "all"].n)
    arr = np.array(sims)
    count = (arr > crit[:, None]).sum(axis=0)
    print(
        "replay",
        d.groupby("subset").q.apply(lambda p: (len(p), sum(p < 0.05))).to_dict(),
    )
    print(
        "single-state raw dip hits median and interval",
        np.quantile(count, [0.025, 0.5, 0.975]),
    )
    print(
        "observed dip within bootstrap interval",
        n.obs_dip.between(n.lo, n.hi).sum(),
        "above",
        sum(n.obs_dip > n.hi),
        "q < .05",
        (n.q_disp < 0.05).sum(),
    )
    save(
        [
            dict(
                groups=len(n),
                B=B,
                nominal_all=int((d.loc[d.subset == "all", "p"] < 0.05).sum()),
                fdr_all=int((d.loc[d.subset == "all", "q"] < 0.05).sum()),
                fdr_detected=int((d.loc[d.subset == "detected", "q"] < 0.05).sum()),
                null_med=np.median(count),
                null_lo=np.quantile(count, 0.025),
                null_hi=np.quantile(count, 0.975),
                in_dip=n.obs_dip.between(n.lo, n.hi).sum(),
                in_zero=n.zero.between(n.zero_lo, n.zero_hi).sum(),
                large=(n.q_disp < 0.05).sum(),
            )
        ],
        "zero_summary",
    )
    power()


def dip_bound(ns):
    # Derive the approximate nominal .05 boundary by the installed diptest interpolation.
    from diptest.consts import Consts
    from scipy.optimize import brentq

    return np.array(
        [
            brentq(
                lambda v: Consts.compute_pval_interpolation(int(n), v) - 0.05,
                1e-12,
                0.4999,
            )
            for n in ns
        ]
    )


def power():
    rows = []
    for depth in [1000, 5000, 20000]:
        for ratio in [1, 2, 5, 10]:
            hits = []
            for _ in range(400):
                t = np.rint(rng.lognormal(np.log(depth), 0.5, 500))
                g = rng.binomial(1, 0.5, len(t))
                y = rng.poisson(t * 0.0004 * (ratio**g))
                x = np.log1p(1e4 * y / t)
                hits.append(
                    [diptest(x)[1] < 0.05, diptest(x[y > 0])[1] < 0.05, (y == 0).mean()]
                )
            a, b, z = np.mean(hits, axis=0)
            rows.append(
                dict(
                    depth=depth,
                    rate_ratio=ratio,
                    all_hits=a,
                    positive_hits=b,
                    zero_fraction=z,
                    repeats=400,
                    n=500,
                )
            )
    save(rows, "zero_power")


if __name__ == "__main__":
    main()

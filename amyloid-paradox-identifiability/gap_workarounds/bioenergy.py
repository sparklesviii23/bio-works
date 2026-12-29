"""ATP stress tests of the exact one-visit symmetry and time-dependent separation."""

import numpy as np
from shared import read, write, BOUND

P = read("energy/data/anchors").set_index("variable").estimate
KM = read("energy/data/kinetics")


def occupancy(a, K):
    return a / (a + K)


def rel(a, K, A0=P.A0):
    return occupancy(a, K) / occupancy(A0, K)


def outer(k, f, t, x0=0):
    u = 2 * k + f
    return x0 * np.exp(-u * t) - k / u * np.expm1(-u * t)


def inverse(x, v):
    # Two distinct starting points determine the intercept k and decay 2k+f.
    slope = (v[0] - v[1]) / (x[1] - x[0])
    k = v[0] + slope * x[0]
    return k, slope - 2 * k


def run():
    k = P.k
    b = P.b
    f0 = np.log(2) / P.WT
    stress = (P.pixel0 - P.pixelAb) / (P.pixel0 - P.pixel100)
    ratio = rel(P.A0 * stress, KM.km_mM)
    z = KM.copy()
    z["atp_ratio"] = stress
    z["scaled_mM"] = stress * P.A0
    z["capacity"] = ratio
    z["ten_pct_mM"] = 0.10 * P.A0 * KM.km_mM / (KM.km_mM + 0.90 * P.A0)
    z["return_half_min"] = P.WT / ratio
    write("energy/results/capacity", z, BOUND)
    prior = []
    for source, half in [("WT", P.WT), ("double knockout", P.DKO)]:
        for t in (1, 4, 10, 15, 30):
            prior.append(
                dict(source=source, t_min=t, eff_rate=np.log(2) / half, remaining=2 ** (-t / half))
            )
    write("energy/results/recovery", prior)
    curves = []
    counter = []
    for p, K in zip(KM.protein, KM.km_mM):
        for r in [1.0, 0.75, 0.50, stress, 0.1, 0.01, 0]:
            f = f0 * rel(P.A0 * r, K)
            for t in [0.1, 0.25, 0.5, 1, 2, 5, 10, 15, 30, 60]:
                sup = outer(b * k, f, t)
                fast = outer(k, f / b, t)
                curves.append(
                    dict(
                        protein=p,
                        atp_fraction=r,
                        t_min=t,
                        slow_out=sup,
                        fast_in=fast,
                        gap_pp=100 * (fast - sup),
                        control=outer(k, f, t),
                    )
                )
            for alt in [K, 0.2, 1.44, 0.267]:
                f_alt = f0 * rel(P.A0 * r, alt)
                counter.append(
                    dict(
                        protein=p,
                        km_alt=alt,
                        atp_fraction=r,
                        gap60=outer(k, f_alt / b, 60) - outer(k * b, f, 60),
                        equal_shape=np.isclose(K, alt),
                        steady_gap=k / (2 * k + f_alt / b) - b * k / (2 * b * k + f),
                    )
                )
    write("energy/results/curves", curves)
    write("energy/results/symmetry", counter)
    times = np.geomspace(0.01, 120, 400)
    powers = []
    for r in [1, stress, 0.1, 0]:
        f = f0 * rel(P.A0 * r, 0.2)
        peak = np.log(1 / b) / ((2 * k * b + f) * (1 / b - 1))
        powers.append(
            dict(
                ATP=r,
                peak_time=peak,
                gap_pp=100 * (outer(k, f / b, peak) - outer(k * b, f, peak)),
                gridpeak=times[np.argmax(outer(k, f / b, times) - outer(k * b, f, times))],
            )
        )
    write("energy/results/peak", powers)
    g = np.random.default_rng(59)
    n = 30000
    K = np.maximum(0.001, g.normal(KM.km_mM, KM.sem_mM, (n, 5)))
    sd = np.sqrt(np.log1p(P.cv**2))
    a0 = g.lognormal(np.log(P.A0) - sd**2 / 2, sd, n)
    r = g.uniform(0.2, 0.6, n)
    w = g.dirichlet(np.ones(3), size=n)
    c = np.sum(w * rel((r * a0)[:, None], K[:, [0, 2, 4]], a0[:, None]), axis=1)
    f = f0 * c
    data = []
    for x0 in [0, 0.03, 0.15]:
        for t in [1, 5, 60]:
            a = outer(b * k, f, t, x0)
            v = outer(k, f / b, t, x0)
            for name, lhs, rhs in [
                ("matched", a, v),
                ("Ca collapse", a, outer(0.12 * k, f / b, t, x0)),
                ("return failure", a, outer(k, 0.04 * f / b, t, x0)),
            ]:
                gap = 100 * (rhs - lhs)
                data.append(
                    dict(
                        x0=x0,
                        t=t,
                        model=name,
                        n=n,
                        q05=np.quantile(gap, 0.05),
                        med=np.median(gap),
                        q95=np.quantile(gap, 0.95),
                        prob_gt_1=(gap > 1).mean(),
                    )
                )
    write("energy/results/uncertainty", data)
    # Demonstrate what measurements recover rates under stable calcium.
    rows = []
    for name, y, factor in [("reduced outward", k * b, 1), ("faster inward", k, 1 / b)]:
        for r in [1, stress, 0.05, 0]:
            f = f0 * rel(P.A0 * r, 1.44) * factor
            for dt in [0.05, 0.25, 1]:
                x = np.array([0.01, 0.20])
                obs = outer(y, f, dt, x)
                q = (obs[1] - obs[0]) / (x[1] - x[0])
                decay = -np.log(q) / dt
                k_hat = (obs[0] - q * x[0]) * decay / (1 - q)
                # Independent 0.3 pp observation error per group mean, initial fractions known.
                raw = obs + g.normal(0, 0.003, (10000, 2))
                rt = (raw[:, 1] - raw[:, 0]) / (x[1] - x[0])
                stable = (rt > 0) & (rt < 1)
                rt = rt[stable]
                lam = -np.log(rt) / dt
                est = (raw[stable, 0] - rt * x[0]) * lam / (1 - rt)
                rows.append(
                    dict(
                        scenario=name,
                        ATP=r,
                        dt=dt,
                        k=y,
                        f=f,
                        khat=k_hat,
                        fhat=decay - 2 * k_hat,
                        valid=stable.mean(),
                        rmse_k=np.sqrt(np.mean((est - y) ** 2)),
                        rmse_f=np.sqrt(np.mean((lam - 2 * est - f) ** 2)),
                    )
                )
    write("energy/results/inversion", rows)


if __name__ == "__main__":
    run()

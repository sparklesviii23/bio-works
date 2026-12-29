"""[IN-SILICO SIMULATION] Joint discrepancy across all products with interval-valued missing inputs."""

from itertools import product

import numpy as np

from common import read, save
from routes import PET, WEEKS, bg, bin_dev, binding, hill, jam, n, names, predict, y


def joint(m, lam, access, transmit, age, fc):
    # Rows 0:4 have paired PET and retention inputs, 4:6 lack comparable PET,
    # 6:8 have blended safety numerators. Neither TRON cohort enters as an active event count.
    lower = np.nan_to_num(PET / 60)
    higher = lower.copy()
    higher[4:6] = 100 / 60
    w = binding()
    wall = np.r_[w / w[2], access, access]
    e = np.ones(8)
    e[5] = fc
    grids = np.array(list(product([0.1, 0.3, 1.0, 3.0, 10.0], repeat=2)))
    ki, kd = grids.T[:, :, None]

    def endpoint(p):
        p = p.copy()
        p[6:] *= transmit
        x = lam * wall + (1 - lam) * p
        z = jam(e * hill(x, ki), kd) if m == "M2" else e * hill(jam(x, kd), ki)
        return z * (WEEKS / 78) ** age

    hz_l, hz_u = endpoint(lower), endpoint(higher)
    v = read("shuttle")
    nt = np.r_[n, [int(z["n_active_baseline"]) for z in v]]
    yt = np.r_[y, [int(z["events_including_placebo"]) for z in v]]
    back = np.r_[bg, 0.0, 0.0]
    target = yt / nt

    # Distance to a set: zero when a missing PET or blinded outcome can absorb a discrepancy.
    def project(s):
        pmin = predict(hz_l, s[:, None], back)
        pmax = predict(hz_u, s[:, None], back)
        p = np.clip(target, pmin, pmax)
        r = np.broadcast_to(target, p.shape).copy()
        r[:, 6:] = np.minimum(target[6:], p[:, 6:])
        return p, r, pmin, pmax

    # Each binomial discrepancy is convex in cumulative-hazard scale outside the feasible interval.
    # Bisection of its sum's slope finds the global optimum for each fixed shape.
    lo = np.zeros(len(grids))
    hi = lo + 1e6
    for _ in range(63):
        s = (lo + hi) / 2
        p, r, pmin, pmax = project(s)
        z = np.where(target < pmin, hz_l, hz_u)
        slope = np.sum(z * nt * (1 - np.divide(r, p, out=np.ones_like(r), where=p > 0)), axis=1)
        lo = np.where(slope < 0, s, lo)
        hi = np.where(slope < 0, hi, s)
    p, r, pmin, pmax = project(s)
    losses = bin_dev(r * nt, nt, p)
    j = losses.sum(1).argmin()
    info = dict(
        model=m,
        wall_weight=lam,
        wall_access=access,
        transmission=transmit,
        duration_exponent=age,
        fc=fc,
        kI=ki[j, 0],
        kD=kd[j, 0],
        scale=s[j],
        measured=losses[j, :4].sum(),
        unknown_pet=losses[j, 4:6].sum(),
        shuttle=losses[j, 6:].sum(),
        total=losses[j].sum(),
    )
    return info, [
        dict(
            **info,
            drug=name,
            fitted_min=pmin[j, i],
            fitted_max=pmax[j, i],
            data_min=target[i] if i < 6 else 0,
            data_max=target[i],
            discrepancy=losses[j, i],
        )
        for i, name in enumerate(names)
    ]


if __name__ == "__main__":
    rows = []
    details = []
    for args in product(
        ["M2", "M3"], [0, 0.25, 0.5, 0.75, 1], [0.05, 0.2, 1.0], [0.1, 1.0], [0, 1], [0.15, 1.0]
    ):
        summary, cell = joint(*args)
        rows.append(summary)
        if args[1] == 0.5 and args[2] == 0.2 and args[4] == 0 and args[5] == 0.15:
            details.extend(cell)
    save("joint", rows)
    save("joint_components", details)

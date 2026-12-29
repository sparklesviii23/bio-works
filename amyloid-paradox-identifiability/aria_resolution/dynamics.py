"""[IN-SILICO SIMULATION] Two finite sources, saturable serial mechanisms and scan dependence."""

from itertools import product

import numpy as np
from scipy.optimize import least_squares
from scipy.signal import lfilter
from scipy.special import xlogy

from common import BOUND, read, save

trial = read("tb6")
ARMS = [x["arm"] for x in trial]
N = np.array([int(x["n"]) for x in trial])
Y = np.array([[int(x["e" + str(t)]) for t in (24, 52, 76)] for x in trial])
C = np.diff(np.c_[np.zeros(4), Y, N], axis=1)
PET = np.array([[-float(x["cl" + str(t)]) for t in (24, 52, 76)] for x in trial])
t = np.arange(0, 76, 2)
u = np.array(
    [[float(r[f"w{x}"]) if x < 24 else float(x % 4 == 0) for x in t] for r in read("schedules")]
)
ix = [11, 25, 37]


def mass(dose, k):
    pool = np.exp(-k * dose.cumsum(-1))
    return np.diff(1 - pool, axis=-1, prepend=0.0)


def fit_pet(j):
    def residual(z):
        return (z[0] * mass(u[j], z[1]).cumsum(1)[:, ix] - PET[j]).ravel()

    return least_squares(residual, [72, 0.35], bounds=([1, 0.01], [150, 2])).x


def hill(x, k):
    return (1 + k * k) * x * x / (k * k + x * x)


def jam(x, k):
    return (1 + k) * x * x / (k + x)


def lag(x, r):
    r = np.asarray(r)
    if r.ndim == 0:
        return lfilter([1.0 - float(r)], [1.0, -float(r)], x, axis=-1)
    y = np.zeros_like(x)
    for i in range(x.shape[-1]):
        y[..., i] = (1 - r) * x[..., i] + r * y[..., i - 1]
    return y


def serial(x, ki, kd, ri, rd, order):
    if order == "M2":
        stage = lag(hill(x, ki), ri)
        return stage, lag(jam(stage, kd), rd)
    if order == "M3":
        stage = lag(jam(x, kd), rd)
        return stage, lag(hill(stage, ki), ri)
    raise ValueError(order)


def upstream(rate, wall_speed=2):
    # Both pools begin at 1. Normalize the source increments before summing.
    p = mass(u, rate)
    a = mass(u, rate * wall_speed)
    return a / (-np.expm1(-rate * wall_speed * 0.5)), p / (-np.expm1(-rate * 0.5))


def detection(life=8, prompt=0.2, terminal=False):
    m = np.zeros((38, 38))
    for j, w in enumerate(t):
        m[j, j] += prompt
        for scan in [4, 12, 24, 52] + ([76] if terminal else []):
            if scan > w:
                m[j, scan // 2 - 1] += (1 - prompt) * 2 ** (-(scan - w - 1) / life)
                break
    return m


def optimize(z, counts):
    d = counts[:, :-1]
    left = counts[:, ::-1].cumsum(axis=1)[:, ::-1][:, 1:]
    lo = np.zeros(len(z))
    hi = np.full(len(z), 1e5)
    for _ in range(53):
        s = (lo + hi) / 2
        q = np.minimum(700, s[:, None, None] * z)
        grad = (d * np.divide(z, np.expm1(q), out=np.zeros_like(q), where=q > 0) - left * z).sum(
            (1, 2)
        )
        lo = np.where(grad > 0, s, lo)
        hi = np.where(grad > 0, hi, s)
    return (hi + lo) / 2


def prob(z, scale):
    surv = np.exp(-np.asarray(scale)[..., None, None] * z.cumsum(-1))
    return -np.diff(surv, axis=-1, prepend=1.0, append=0.0)


def dev(c, p):
    return 2 * (xlogy(c, c / c.sum(-1, keepdims=True)) - c * np.log(np.maximum(p, 1e-100))).sum(
        (-1, -2)
    )


SHAPES = list(
    product([0.3, 1, 3], [0.3, 1, 3], [0, 0.3, 0.6], [0.1, 0.45, 0.75], [0.5, 2], [0, 0.5, 1])
)


def waves(order, k):
    a = np.stack([upstream(k, v)[0] for v in [0.5, 2]])
    p = upstream(k)[1]
    ki, kd, ri, rd, s, l = np.array(SHAPES).T
    x = l[:, None, None] * a[(s > 1).astype(int)] + (1 - l[:, None, None]) * p
    return serial(x, ki[:, None, None], kd[:, None, None], ri[:, None], rd[:, None], order)[1]


def profiles(order, k, setting):
    w = waves(order, k)
    detected = w @ detection(**setting)
    cum = detected.cumsum(-1)
    return np.diff(cum[:, :, ix], axis=2, prepend=0.0), cum


def bounds():
    parts = []
    out = []
    for j, arm in enumerate(ARMS):
        ds = []
        for r in read("curve_readings"):
            if r["study"] != "ALZ6" or r["arm"] != arm:
                continue
            val = (float(r["y_zero"]) - float(r["y_px"])) / float(r["pixels_per_unit"])
            eps = float(r["reading_error"])
            low = int(np.ceil(float(r["at_risk_lower"]) * (val - eps) / (1 - val + eps)))
            high = int(np.floor(N[j] * (val + eps)))
            assert low <= high
            out.append(dict(arm=arm, day=r["day"], low=low, high=high))
            ds.append((low + high) * 0.5)
        parts.append(np.diff([0, *ds, int(read("landmarks")[j]["mri24"])]))
    save("early", out, BOUND)
    return np.array(parts)


SENS = {
    "reference": {},
    "brief": dict(life=4),
    "long": dict(life=16),
    "sparse": dict(prompt=0.05),
    "prompt": dict(prompt=0.5),
    "terminal": dict(terminal=True),
}


def score():
    early = bounds()
    scores = []
    selected = []
    preds = []
    surfaces = []
    full = {}
    train = np.arange(4)
    for case, obs in SENS.items():
        tables = {}
        for omitted in range(-1, 4):
            keep = train != omitted
            L, k = fit_pet(keep)
            for order in ["M2", "M3"]:
                Z, cum = profiles(order, k, obs)
                scales = optimize(Z[:, keep], C[keep])
                pp = prob(Z, scales)
                losses = dev(C[keep], pp[:, keep])
                for source, val in [("both", None), ("wall", 1), ("tissue", 0), ("equal", 0.5)]:
                    subset = np.array([val is None or s[-1] == val for s in SHAPES])
                    j = np.where(subset, losses, np.inf).argmin()
                    s, d, p = scales[j], losses[j], pp[j]
                    ki, kd, ri, rd, speed, lam = SHAPES[j]
                    selected.append(
                        dict(
                            scenario=case,
                            omit=ARMS[omitted] if omitted >= 0 else "none",
                            model=order,
                            source=source,
                            kI=ki,
                            kD=kd,
                            rI=ri,
                            rD=rd,
                            speed=speed,
                            wall_share=lam,
                            scale=s,
                            ceiling=L,
                            release=k,
                            training=d,
                        )
                    )
                    if omitted == -1:
                        tables[order, source] = [d, 0.0, 0.0, 0.0]
                        if case == "reference" and source == "both":
                            full[order] = p
                            for a, b in enumerate(SHAPES):
                                surfaces.append(
                                    dict(
                                        model=order,
                                        ki=b[0],
                                        kd=b[1],
                                        ri=b[2],
                                        rd=b[3],
                                        wall_speed=b[4],
                                        wall_fraction=b[5],
                                        scale=scales[a],
                                        loss=losses[a],
                                    )
                                )
                        continue
                    a = omitted
                    key = (order, source)
                    tables[key][1] += dev(C[[a]], p[[a]])
                    for q, points in enumerate(([2, 8, 11], [1, 5, 11])):
                        risks = -np.expm1(-s * cum[j, a, points])
                        f = np.diff(risks, prepend=0.0) / risks[-1]
                        tables[key][2 + q] += dev(early[[a]], f[None, :])
                    if case == "reference" and source == "both":
                        for j2, tau in enumerate((24, 52, 76)):
                            preds.append(
                                dict(
                                    model=order,
                                    arm=ARMS[a],
                                    week=tau,
                                    heldout_risk=p[a, : j2 + 1].sum(),
                                    observed=Y[a, j2] / N[a],
                                    predicted_CL=L * mass(u[a], k).cumsum()[ix[j2]],
                                    observed_CL=PET[a, j2],
                                )
                            )
        for source in ["both", "wall", "tissue", "equal"]:
            for j, test in enumerate(["in_sample", "heldout", "calendar", "visit"]):
                a, b = [tables[o, source][j] for o in ["M2", "M3"]]
                scores.append(
                    dict(scenario=case, source=source, test=test, M2=a, M3=b, difference=a - b)
                )
    save("scores", scores)
    save("shapes", surfaces)
    save("selected", selected)
    save("predictions", preds)
    return full


def discrimination(full):
    _, k = fit_pet(np.ones(4, bool))
    rng = np.random.default_rng(202612)
    library = {}
    for m in ["M2", "M3"]:
        z, _ = profiles(m, k, {})
        sc = optimize(z, C)
        p = prob(z[None, :, :, :], np.geomspace(0.20, 5, 41)[:, None] * sc)
        library[m] = np.log(np.maximum(1e-100, p.reshape(-1, 16)))
    rows = []
    for m, p in full.items():
        for mult in [1, 10]:
            obs = np.stack(
                [rng.multinomial(int(n * mult), f, size=500) for n, f in zip(N, p)], axis=1
            ).reshape(500, 16)
            a, b = [(obs @ library[j].T).max(1) for j in ("M2", "M3")]
            d = 2 * (b - a)
            rows.append(
                dict(
                    generator=m,
                    sample_factor=mult,
                    replicates=500,
                    prefer_M3=np.mean(d > 1e-8),
                    prefer_M2=np.mean(d < -1e-8),
                    median=np.median(d),
                    q025=np.quantile(d, 0.025),
                    q975=np.quantile(d, 0.975),
                )
            )
    save("recovery", rows)


def witness():
    a, p = upstream(fit_pet(np.ones(4, bool))[1])
    out = []
    for name in ["M2", "M3"]:
        z = 0.5 * a + 0.5 * p
        y, w = serial(z, 1, 1, 0.3, 0.45, name)
        for j, arm in enumerate(ARMS):
            for h in range(38):
                out.append(
                    dict(
                        order=name,
                        arm=arm,
                        week=t[h],
                        wall=a[j, h],
                        tissue=p[j, h],
                        intermediate=y[j, h],
                        driver=w[j, h],
                    )
                )
    save("witness", out)


if __name__ == "__main__":
    witness()
    discrimination(score())

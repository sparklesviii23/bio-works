"""Linked trajectories with a common nonlinear measurement scale and an explicit prior duration."""

import numpy as np

from models import OLE, V, X, rms


def phi(t, l):
    if not l:
        return t * t / 2
    return (np.expm1(l * t) - l * t) / l**2


def latent(x, lam, duration, clearance):
    # Exposure from -D to 0 plus future input from time 0, in 18-month units.
    rate = 1.5 * lam
    v = duration / 1.5 if not rate else np.expm1(lam * duration) / rate
    prev = x if not rate else np.expm1(rate * x) / rate
    p = v * prev + phi(x, rate)
    early = p - clearance * phi(x, rate)
    late = p - clearance * phi(np.maximum(0, x - 1), rate)
    return np.array([p, early, late]) / p[5]


def response(z, power, offset):
    return ((z + offset) ** power - offset**power) / (
        (1 + offset) ** power - offset**power
    )


def joint_screen():
    x = np.r_[X, OLE]
    params = []
    pairs = []
    for lam in [0, 0.15, 0.4, 0.8]:
        for d in [0, 0.01, 0.05, 0.1, 0.25, 0.5, 1, 1.5, 2, 3, 5, 8]:
            for delta in np.arange(1, 21) / 20:
                z = latent(x, lam, d, delta)
                for power in [0.1, 0.25, 0.4, 0.5, 0.6, 0.75, 0.9, 1, 1.2, 1.5, 2, 3]:
                    for off in [0.01, 0.1, 0.5] if power != 1 else [0.1]:
                        pairs.append(response(z, power, off))
                        params.append((lam, d, delta, power, off))
    pars = np.array(params)
    pairs = np.array(pairs)
    y = np.r_[V["p"], V["t"]]
    basis = np.c_[pairs[:, 0, :6], pairs[:, 1, :6]]

    def estimate(mask, keep):
        use = np.flatnonzero(mask)
        z = basis[use][:, keep]
        scale = (z @ y[keep]) / np.sum(z**2, axis=1)
        ss = np.sum((scale[:, None] * z - y[keep]) ** 2, axis=1)
        j = ss.argmin()
        return use[j], scale[j]

    def run(mask):
        j, a = estimate(mask, np.ones(12, dtype=bool))
        co = dict(
            zip(
                ["lambda_year", "prior_years", "fraction_removed", "power", "offset"],
                pars[j],
            )
        )
        p, t, delay = pairs[j] * a
        test = np.zeros(12)
        for i in range(6):
            held = np.arange(12) % 6 == i
            k, w = estimate(mask, ~held)
            test[held] = basis[k, held] * w
        return {
            "choice": co,
            "n_grid": int(mask.sum()),
            "scale": a,
            "placebo": p[:6],
            "treatment": t[:6],
            "gap": p[:6] - t[:6],
            "gap_rmse": rms(p[:6] - t[:6] - V["gap"]),
            "arm_rmse": rms(a * basis[j] - y),
            "arm_loo": rms(test - y),
            "gap_loo": rms(test[:6] - test[6:] - V["gap"]),
            "delayed_minus_early": delay[6:] - t[6:],
        }

    d, p = pars[:, 1], pars[:, 3]
    return {
        key: run(mask)
        for key, mask in {
            "linear": p == 1,
            "convex_reserve": p > 1,
            "compression": p < 1,
            "compression_prior_1y": (p < 1) & (d >= 1),
            "compression_prior_2y": (p < 1) & (d >= 2),
            "linear_prior_2y": (p == 1) & (d >= 2),
        }.items()
    }

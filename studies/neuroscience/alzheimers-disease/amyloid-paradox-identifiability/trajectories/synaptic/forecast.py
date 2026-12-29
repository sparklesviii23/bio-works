"""Simulated forward prediction at a baseline with matched amyloid and tau."""

import numpy as np

from common_study import save
from contrast import MODES, original, simulate, weights


def populations(coef, rel, hidden, noise):
    # Independent standard normals H (observed background risk), U (hidden),
    # V and E. True S=0.4H+0.5U+sqrt(.59)V. Marker M=sqrt(rel)S+sqrt(1-rel)E.
    # Y = .30H + coef*S + hidden*U + noise*epsilon.
    var = 0.3**2 + coef**2 + hidden**2 + noise**2 + 2 * 0.3 * 0.4 * coef + coef * hidden
    base = 0.3 + 0.4 * coef
    xvar = 1 - rel * 0.4**2
    cov = np.sqrt(rel) * (0.84 * coef + 0.5 * hidden)
    slope = cov / xvar
    return {
        "marker_slope": slope,
        "delta_r2": cov * slope / var,
        "base_r2": base**2 / var,
    }


def simulate_trials(coef, rel, hidden, noise, n=520, rep=500, seed=615):
    rng = np.random.default_rng(seed)
    h, u, v, e, eps = rng.standard_normal((5, rep, n))
    s = 0.4 * h + 0.5 * u + np.sqrt(0.59) * v
    x = np.sqrt(rel) * s + np.sqrt(1 - rel) * e

    # Compute OLS per training draw. Evaluate against a fresh population
    # exactly via its independent Gaussian factors, without leaking test rows.
    def center(a):
        return a - a.mean(1, keepdims=True)

    hh = center(h)
    xx = center(x)
    slope = (hh * xx).sum(1) / (hh * hh).sum(1)
    xr = xx - hh * slope[:, None]
    # Broadcast the same train cohorts across the 14 kinetics.
    target = 0.3 * h + hidden * u + noise * eps

    def reg(a):
        return ((a * target).sum(1)[:, None] + (a * s).sum(1)[:, None] * coef) / (
            a * a
        ).sum(1)[:, None]

    base = reg(hh)
    mx = reg(xr)
    full = base - slope[:, None] * mx

    def avg(a):
        return a.mean(1)[:, None]

    my = avg(target) + avg(s) * coef

    def risk(b, c):
        intercept = my - b * avg(h) - c * avg(x)
        delta = coef - c * np.sqrt(rel)
        return (
            intercept**2
            + (0.3 - b + 0.4 * delta) ** 2
            + (hidden + 0.5 * delta) ** 2
            + 0.59 * delta**2
            + c * c * (1 - rel)
            + noise**2
        )

    gains = risk(base, 0) - risk(full, mx)
    return {
        "improvement_fraction": (gains > 0).mean(0),
        "mean_gain_mse": gains.mean(0),
        "median_coef": np.median(mx, axis=0),
    }


def run():
    p = original()
    w = weights(p)
    output = {}
    for mode in MODES:
        sim = simulate(p, w, mode)
        rows = []
        for rel, hidden, noise in [
            (0.70, 0.0, 1.0),
            (0.25, 0.0, 1.0),
            (1.0, 0.0, 1.0),
            (0.70, 0.20, 1.0),
            (0.70, 0.0, 0.50),
        ]:
            row = {"reliability": rel, "hidden": hidden, "noise": noise}
            for k in ["A", "B"]:
                c = sim[k][18]
                values = {
                    **populations(c, rel, hidden, noise),
                    **simulate_trials(c, rel, hidden, noise),
                }
                row[k] = {
                    name: np.percentile(x, [0, 50, 100]) for name, x in values.items()
                }
            rows.append(row)
        output[mode] = rows
    save("forecast", output)


if __name__ == "__main__":
    run()

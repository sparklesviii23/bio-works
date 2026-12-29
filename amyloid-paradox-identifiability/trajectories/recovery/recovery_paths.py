"""Matched recovery experiments using the earlier biological kinetics."""

import json
import sys
from pathlib import Path

import numpy as np
from scipy.integrate import cumulative_simpson, solve_ivp
from scipy.stats import t as tdist

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "results"
OUT.mkdir(exist_ok=True)
sys.path.insert(0, str(ROOT.parent / "synaptic"))
from contrast import IDS, LEVEL, original, simulate, weights


def save(name, v):
    def plain(x):
        if isinstance(x, np.ndarray):
            return x.tolist()
        return x.item()

    (OUT / (name + ".json")).write_text(
        json.dumps(v, allow_nan=False, default=plain, indent=2) + "\n"
    )


def load(name):
    return json.loads((OUT / (name + ".json")).read_text())


def spread(a):
    return np.percentile(a, [0, 50, 100], axis=0)


def pulse(t, shape="single"):
    # Each input integrates to 1.2 dysfunction-unit months.
    schedules = {
        "single": [(0, 12, LEVEL)],
        "short": [(6, 6, 2 * LEVEL)],
        "two": [(0, 6, LEVEL), (12, 6, LEVEL)],
    }
    s = np.zeros_like(t, dtype=float)
    for start, length, amp in schedules[shape]:
        u = (t - start) / length
        s += amp * np.sin(np.pi * u) ** 2 * ((u > 0) & (u < 1))
    return s


def network(half=24, shape="single", end=84, dt=1 / 16):
    t = np.arange(0, end + dt / 2, dt)
    k = np.log(2) / half
    n = np.exp(-k * t) * cumulative_simpson(
        pulse(t, shape) * np.exp(k * t) / 18, x=t, initial=0
    )
    return n[:: round(1 / dt)]


def gain(p):
    # For compact support and negative net growth, all upstream deviations
    # relax. Integrating their derivatives gives an exact terminal ratio.
    g = p["growth"]
    kd = np.log(2) / p["ht"]
    if np.any(g >= 0):
        raise ValueError("Nondecaying tau differences")
    return (1 - p["plaque"]) / (-2 * g) * (1 + kd / (kd - g / 18))


def repairing_tau(p, shape="single", end=84, half=24):
    # Independent integration permits removal of accumulated tau injury.
    n = len(p["growth"])
    kr = np.log(2) / p["hr"]
    kd = np.log(2) / p["ht"]
    g = p["growth"]

    def rate(t, z):
        r, l, d, inj = z.reshape(4, n)
        return np.concatenate(
            [
                kr * ((1 - p["plaque"]) * pulse(t, shape) - r),
                (r + g * l) / 18,
                kd * (l - d) + g * d / 18,
                (l + d) / 36 - inj * np.log(2) / half,
            ]
        )

    sol = solve_ivp(
        rate,
        (0, end),
        np.zeros(4 * n),
        t_eval=np.arange(end + 1),
        rtol=1e-10,
        atol=1e-12,
        max_step=0.25,
    )
    if not sol.success:
        raise RuntimeError(sol.message)
    return sol.y[-n:].T


def matched(p, w, shape="single", end=84, dt=1 / 16):
    z = simulate(
        p, w, shape="pulse", months=end, dt=dt, drive=lambda t: pulse(t, shape)
    )
    t = np.arange(end + 1)
    x = z["IS"][:, 0]
    anchor = 24 if shape == "two" else 18
    cases = {
        key: spread((z[k] / z[k][anchor]).T)
        for k, key in [("IT", "tau"), ("B", "previous_B")]
    }
    repair = repairing_tau(p, shape, end)
    cases["repair"] = spread((repair / repair[anchor]).T)
    net = {
        str(h): network(h, shape, end, dt) for h in [3, 6, 12, 24, 60, 120, 240, 480]
    }
    # Test a simple delay in structural loss after a disruption.
    k = np.log(2) / np.geomspace(0.25, 48, 500)
    grid = np.arange(0, end + dt / 2, dt)
    source = pulse(grid, shape) / 18
    direct = cumulative_simpson(source, x=grid, initial=0)
    # Filter with a one-stage exponential survival kernel, using RK4.
    rem = np.zeros(len(k))
    history = [rem]
    midpoint = pulse(grid[:-1] + dt / 2, shape) / 18
    for j in range(len(grid) - 1):
        a, b = source[j : j + 2]
        c = midpoint[j]
        k1 = a - k * rem
        k2 = c - k * (rem + 0.5 * dt * k1)
        k3 = c - k * (rem + 0.5 * dt * k2)
        k4 = b - k * (rem + dt * k3)
        rem = rem + dt * (k1 + 2 * k2 + 2 * k3 + k4) / 6
        if (j + 1) % round(1 / dt) == 0:
            history.append(rem)
    delayed = direct[:: round(1 / dt), None] - np.array(history)
    delayed /= delayed[anchor]
    target = z["IT"] / z["IT"][anchor]
    # Fit only two post-recovery visits, hold out the following 4 years.
    train = [anchor - 6, anchor + 6]
    err = np.mean((delayed[train, :, None] - target[train, None, :]) ** 2, axis=0)
    winner = np.argmin(err, axis=0)
    chosen = delayed[:, winner]
    test = [anchor + i for i in [12, 18, 30, 42, 54]]
    val = np.sqrt(np.mean((chosen[test] - target[test]) ** 2, axis=0))
    regions = {}
    for key in ["L", "D"]:
        regions[key] = {
            "peak": spread(np.argmax(z[key], axis=0)),
            "fractions": spread((z[key] / np.max(z[key], axis=0)).T),
        }
    return {
        "shape": shape,
        "anchor": anchor,
        "stop": anchor - 6,
        "time": t,
        "input": pulse(t, shape),
        "structure": x / x[anchor],
        "network": {key: a / a[anchor] for key, a in net.items()},
        "cases": cases,
        "delayed": spread(chosen.T),
        "delayed_half": spread(np.log(2) / k[winner]),
        "holdout_months": test,
        "delayed_error": spread(val),
        "regions": regions,
        "scale_A": spread(z["A"][anchor]),
        "scale_B": spread(z["B"][anchor]),
        "R_share_at_recovery": spread(
            w["B"][:, 1] * z["R"][anchor - 6] / z["B"][anchor - 6]
        ),
        "tau_by_draw": target.T,
    }


def run():
    p = original()
    w = weights(p)
    q = gain(p)
    checks = {}
    for s in ("single", "short", "two"):
        z = simulate(p, w, months=240, drive=lambda t, shape=s: pulse(t, shape))
        checks[s] = {
            "max_ratio_error": max(abs(z["IT"][-1] / z["IS"][-1] - q)),
            "frozen_A": spread(z["A"][-1]),
            "frozen_B": spread(z["B"][-1]),
        }
    sims = {s: matched(p, w, s) for s in checks}
    limits = {
        str(n): [-n * np.log(2) / np.log(1 - e) for e in (0.1, 0.05)]
        for n in [12, 24, 48, 72]
    }
    save(
        "paths",
        {
            "ids": IDS,
            "ratio": q,
            "check": checks,
            "half_limits": limits,
            "scenarios": sims,
        },
    )


def human():
    import csv

    rows = []
    for r in csv.DictReader((ROOT / "observations.csv").read_text().splitlines()):
        n, m, sd, n0, m0, sd0 = [
            float(r[k]) for k in ["n", "mean", "sd", "n0", "mean0", "sd0"]
        ]
        v, v0 = sd * sd / n, sd0 * sd0 / n0
        se = np.sqrt(v + v0)
        df = (v + v0) ** 2 / (v**2 / (n - 1) + v0**2 / (n0 - 1))
        rows.append(
            dict(
                **r,
                diff=m - m0,
                se=se,
                interval=m - m0 + se * tdist.ppf([0.025, 0.975], df),
            )
        )
    save("observed", rows)


if __name__ == "__main__":
    human()
    run()

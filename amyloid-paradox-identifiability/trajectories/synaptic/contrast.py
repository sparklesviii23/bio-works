"""Intervene on realized synaptic history in the earlier two clinical models."""

import json
import sys

import numpy as np
from scipy.optimize import linprog

from common_study import ROOT, save, spread

sys.path.insert(0, str(ROOT.parent / "residual"))
from bridge import IDS, ode, original, search, weights

__all__ = [
    "IDS",
    "LEVEL",
    "MODES",
    "SHAPES",
    "deficit",
    "endpoint_counterexample",
    "ode",
    "original",
    "search",
    "simulate",
    "weights",
]

# Differences are oriented as extra dysfunction, pathology and worsening.
# This prescribes S directly, rather than perturbing amyloid to change S.
LEVEL = 0.20
MODES = ("natural", "tau_fixed", "fully_fixed")
SHAPES = ("persistent", "pulse", "late")


def deficit(t, shape):
    if shape == "persistent":
        return np.ones_like(t)
    lo = {"pulse": 0, "late": 6}[shape]
    return np.sin(np.pi * np.clip((t - lo) / 12, 0, 1)) ** 2 * (
        (t > lo) & (t < lo + 12)
    )


def simulate(
    p,
    w,
    mode="natural",
    shape="persistent",
    months=36,
    dt=1 / 16,
    level=LEVEL,
    drive=None,
):
    if mode not in MODES:
        raise ValueError(mode)
    kr = np.log(2) / p["hr"]
    kd = np.log(2) / p["ht"]
    g = p["growth"]
    if drive is None:

        def drive(t):
            return level * deficit(t, shape)

    def rate(z, s):
        r, l, d, _, _ = z
        return np.stack(
            [
                kr * ((1 - p["plaque"]) * s - r) * (mode != "fully_fixed"),
                (r + g * l) / 18 * (mode == "natural"),
                (kd * (l - d) + g * d / 18) * (mode == "natural"),
                s / 18,
                (l + d) / 36,
            ]
        )

    m = round(1 / dt)
    if not np.isclose(m * dt, 1):
        raise ValueError("use a whole number of steps per month")
    t = np.arange(2 * months * m + 1) * dt / 2
    inputs = np.broadcast_to(drive(t[:, None]), (len(t), len(kr)))
    z = np.zeros((5, len(kr)))
    data = [z]
    for j in range(0, len(t) - 1, 2):
        k1 = rate(z, inputs[j])
        k2 = rate(z + dt * k1 / 2, inputs[j + 1])
        k3 = rate(z + dt * k2 / 2, inputs[j + 1])
        k4 = rate(z + dt * k3, inputs[j + 2])
        z = z + dt * (k1 + 2 * k2 + 2 * k3 + k4) / 6
        if ((j // 2 + 1) % m) == 0:
            data.append(z)
    r, l, d, isyn, itau = np.stack(data, axis=1)
    s = inputs[:: 2 * m]

    # Score change from time zero. An immediate level gap at t=0 is subtracted.
    def score(a, y):
        return a[:, 0] * (s - s[0]) + a[:, 1] * y + a[:, 2] * itau

    return {
        "S": s,
        "R": r,
        "L": l,
        "D": d,
        "IS": isyn,
        "IT": itau,
        "A": score(w["A"], isyn),
        "B": score(w["B"], r),
    }


def endpoint_counterexample(p, w, months=36):
    # Find a sign-changing exposure whose downstream states agree at the
    # last visit. Each smooth pulse lasts 3 months and vanishes at both ends.
    # Maximize average synaptic burden without using clinical weights.
    n = months // 3

    def drive(t):
        return (
            LEVEL
            * (np.sin(np.pi * np.clip((t - 3 * np.arange(n)) / 3, 0, 1)) ** 2)
            * ((t > 3 * np.arange(n)) & (t < 3 * np.arange(n) + 3))
        )

    expanded = {
        k: np.repeat(v, n) if isinstance(v, np.ndarray) else v for k, v in p.items()
    }
    co = {k: np.repeat(v, n, axis=0) for k, v in w.items()}
    # Each kinetic setting receives a bank of n unit pulses.
    z = simulate(
        expanded,
        co,
        months=months,
        drive=lambda t: np.tile(drive(t), (1, len(p["hr"]))),
    )
    bank = {k: v.reshape(months + 1, -1, n) for k, v in z.items()}
    solutions = []
    for i in range(len(p["hr"])):
        eq = np.stack([bank[k][-1, i] for k in ["R", "L", "D"]])
        lp = linprog(
            -np.ones(n),
            A_eq=eq / np.max(np.abs(eq), axis=1)[:, None],
            b_eq=np.zeros(3),
            bounds=(-1, 1),
            method="highs",
        )
        if not lp.success:
            raise RuntimeError(lp.message)
        solutions.append(lp.x)
    x = np.array(solutions)
    observed = {k: np.einsum("tin,in->ti", v, x) for k, v in bank.items()}
    assert max(np.max(abs(observed[k][-1])) for k in ["R", "S", "L", "D"]) < 1e-8
    return x, observed


def wider():
    # Keep the entire earlier grid of accepted pairs as sensitivity, including
    # solutions where immediate synaptic weights could be nonzero in B.
    prev = ROOT.parent / "residual/results"
    settings = []
    rho = []
    for ids, row in zip(
        json.loads((prev / "passing.json").read_text()),
        json.loads((prev / "screen.json").read_text())["sweep"],
        strict=True,
    ):
        joint = sorted(set(ids["A"]) & set(ids["B"]))
        settings += joint
        rho += [row["rho"]] * len(joint)
    p = original(np.array(settings)) | {"rho": np.array(rho)}
    w = weights(p)
    return {
        "n": len(settings),
        "unique": len(set(settings)),
        "weights": {k: spread(v) for k, v in w.items()},
        "cases": {
            s: {
                m: {
                    k: spread(arr[18])
                    for k, arr in simulate(p, w, m, s, months=18).items()
                    if k in ["A", "B"]
                }
                for m in MODES
            }
            for s in SHAPES[:2]
        },
    }


def run():
    p = original()
    w = weights(p)
    cases = {}
    for s in SHAPES:
        cases[s] = {}
        for m in MODES:
            z = simulate(p, w, m, s)
            cases[s][m] = {k: spread(v.T) for k, v in z.items()}
    counterexamples = {}
    for mo in [18, 36]:
        coef, q = endpoint_counterexample(p, w, mo)
        counterexamples[str(mo)] = {
            "coef": coef,
            "all": {k: v.T for k, v in q.items()},
            "endpoint": {k: spread(v[-1]) for k, v in q.items()},
        }
    lower = cases["pulse"]["fully_fixed"]["A"][0, 18]
    bounds = []
    for dr in [0, 0.005, 0.01, 0.02]:
        limit = np.min((lower - w["B"][:, 1] * dr) / w["B"][:, 2])
        bounds.append({"R_max": dr, "IT_limit": limit})
    save(
        "contrast",
        {
            "bounds": bounds,
            "ids": IDS,
            "level": LEVEL,
            "weights": w,
            "cases": cases,
            "wider": wider(),
            "snapshots": counterexamples,
        },
    )


if __name__ == "__main__":
    run()

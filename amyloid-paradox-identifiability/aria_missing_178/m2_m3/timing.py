"""[IN-SILICO SIMULATION] Extra time landmarks held out from every fit."""

import sys
from itertools import product
from pathlib import Path

import numpy as np
from scipy.optimize import brentq, minimize_scalar
from scipy.signal import lfilter
from scipy.special import xlogy

from common import BOUND, plotted, read, write

# Use the existing study code directly. No parent script or fitting pipeline is executed.
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kinetics as base

L = read("landmarks")
MRI = np.array([int(r["mri24"]) for r in L])
MRI52 = np.array([int(r["mri52"]) for r in L])
ARMS = base.ARMS
GRID = list(
    product([0.5, 0.75, 1, 1.25, 1.5, 2, 2.5, 3], [0, 0.15, 0.25, 0.4, 0.5, 0.65, 0.8, 0.9])
)
OBSERVATION = {
    "reference": {},
    "brief": {"duration": 4},
    "persistent": {"duration": 16},
    "prompt05": {"prompt": 0.05},
    "prompt50": {"prompt": 0.5},
    "switch_off": {"stop": False},
    "extra_MRI": {"final_scan": 1},
    "additional_loss": {"attrition": 0.35},
}


def km_range(n, r, p, err, scale="risk"):
    """Outer count bounds for a step curve. r is a later at-risk count."""
    lo, hi = p - err, p + err
    if scale == "log":
        lo, hi = -np.expm1(-np.array([lo, hi]))
    if scale == "either":
        lo = -np.expm1(-lo)
    return int(np.ceil(r * lo / (1 - lo))), int(np.floor(n * hi))


def options(scale="risk", err=0.002):
    """Return all locally compatible window counts for each arm separately."""
    alz6 = [r for r in read("curve_readings") if r["study"] == "ALZ6"]
    blocks = []
    summary = []
    for j, arm in enumerate(ARMS):
        pair = [r for r in alz6 if r["arm"] == arm]
        assert [int(r["day"]) for r in pair] == [40, 120]
        bounds = []
        for row in pair:
            lo, hi = km_range(base.N[j], int(row["at_risk_lower"]), plotted(row), err, scale)
            assert lo <= hi
            summary.append(
                dict(
                    scale=scale,
                    tolerance=err,
                    arm=arm,
                    day=int(row["day"]),
                    ordinate=plotted(row),
                    lower=lo,
                    upper=hi,
                )
            )
            bounds.append(range(lo, hi + 1))
        blocks.append(
            np.array([[a, b - a, MRI[j] - b] for a, b in product(*bounds) if 0 <= a <= b <= MRI[j]])
        )
    return blocks, summary


def conditional(cumulative):
    parts = np.diff(np.c_[np.zeros(4), cumulative], axis=1)
    return parts / parts.sum(axis=1, keepdims=True)


def dev(obs, model):
    return float(
        2 * np.sum(xlogy(obs, obs / obs.sum(axis=-1, keepdims=True) / np.maximum(model, 1e-14)))
    )


def get_cuts(cdf, mode):
    # At days 40 and 120 the last included midpoint is week 5 and 17 respectively.
    return cdf[:, [2, 8, 11]] if mode == "calendar" else cdf[:, [1, 5, 11]]


def shared_curves(variant, power, memory, setting):
    """Matched released substrate. Apply the nonlinearity before or after carryover."""
    u = np.vstack((base.U[0], base.U))
    prior = u.cumsum(axis=1) - u
    op = base.observe("pooled", **setting)
    trial = base.observe("tb6", **setting)

    def measured(rate):
        release = np.exp(-rate * prior) * (-np.expm1(-rate * u))

        def smooth(x):
            return lfilter([1], [1, -memory], x, axis=1)

        h = smooth(release**power) if variant == "pulse" else smooth(release) ** power
        return np.vstack([h[0] @ op, h[1:] @ trial])

    def f(rate):
        z = measured(rate)[0]
        return z[:6].sum() / z.sum() - base.A

    if f(1e-6) * f(40) > 0:
        raise ValueError("infeasible calibration")
    rate = brentq(f, 1e-6, 40)
    v = measured(rate)
    return v.cumsum(axis=1) / v[0].sum()


def refit(model, settings):
    """For each arm use only other arms' old 24/52/76 composite data."""
    profiles = []
    for q, r in GRID:
        try:
            if model == "pulse":
                x = shared_curves(model, q, r, settings)
            else:
                _, x = base.clocks(model, q, r, settings)
        except ValueError:
            continue
        profiles.append((q, r, x[1:]))
    params = []
    curves = []
    for i, arm in enumerate(ARMS):
        train = np.arange(4) != i
        choices = []
        for q, r, x in profiles:
            old = x[:, [11, 25, 37]]
            opt = minimize_scalar(
                lambda scale, t=train, o=old: base.deviance(base.stat(o, scale), t),
                bounds=(0.05, 5),
                method="bounded",
            )
            choices.append((opt.fun, q, r, opt.x, x))
        loss, q, r, s, x = min(choices, key=lambda a: a[0])
        curve = base.stat(x, s)
        params.append(
            dict(
                arm=arm,
                power=q,
                memory=r,
                scale=s,
                train_deviance=loss,
                original_test_deviance=base.deviance(curve[:, [11, 25, 37]], [i]),
            )
        )
        curves.append(curve[i])
    return np.array(curves), params


def score_bounds(models, blocks):
    """Min and max paired deviance difference over the SAME count completion."""
    logs = np.log(np.maximum(models[1], 1e-14) / np.maximum(models[0], 1e-14))
    out = [2 * o @ w for o, w in zip(blocks, logs)]
    return sum(a.min() for a in out), sum(a.max() for a in out)


def test_replicates(models, obs, seed=178):
    rng = np.random.default_rng(seed)
    draws = np.stack([rng.multinomial(int(v.sum()), v / v.sum(), 20000) for v in obs], axis=1)
    log_diff = np.log(models[1] / models[0])
    diff = 2 * np.sum(draws * log_diff, axis=(1, 2))
    return np.quantile(diff, [0.025, 0.5, 0.975])


def evaluate():
    blocks, summary = options()
    # A wider outer set permits an alternative vertical scale and +/- 0.4 points.
    wide, ss = options("either", 0.004)
    write("event_bounds", summary + ss, BOUND)
    mid = np.array([o.mean(axis=0) for o in blocks])
    folds = []
    scores = []
    windows = []
    for key, setting in OBSERVATION.items():
        fit = {}
        for model in ["M2", "M3", "pulse"]:
            curve, pars = refit(model, setting)
            folds.extend(dict(setting=key, model=model, **r) for r in pars)
            fit[model] = curve
        for mode in ("calendar", "visit"):
            for first in ["M2", "pulse"]:
                p = [conditional(get_cuts(fit[m], mode)) for m in [first, "M3"]]
                low, high = score_bounds(p, blocks)
                wlo, whi = score_bounds(p, wide)
                d = [dev(mid, x) for x in p]
                scores.append(
                    dict(
                        setting=key,
                        time=mode,
                        versus_M3=first,
                        deviance_first=d[0],
                        deviance_M3=d[1],
                        difference=d[0] - d[1],
                        min_difference=low,
                        max_difference=high,
                        wide_min=wlo,
                        wide_max=whi,
                    )
                )
                if key == "reference":
                    for i, arm in enumerate(ARMS):
                        intervals = ["through_day40", "day41_to120", "rest_to_week24"]
                        for k in range(3):
                            windows.append(
                                dict(
                                    time=mode,
                                    arm=arm,
                                    window=intervals[k],
                                    first=first,
                                    count_min=min(blocks[i][:, k]),
                                    count_max=max(blocks[i][:, k]),
                                    midpoint=mid[i, k],
                                    prediction_first=p[0][i, k] * MRI[i],
                                    prediction_M3=p[1][i, k] * MRI[i],
                                )
                            )
    write("folds", folds)
    write("timing_scores", scores)
    write("early_predictions", windows)
    res = []
    for mode, first in product(["calendar", "visit"], ["M2", "pulse"]):
        rows = [r for r in windows if r["time"] == mode and r["first"] == first]
        preds = [
            np.array([r[k] for r in rows]).reshape(4, 3) / MRI[:, None]
            for k in ["prediction_first", "prediction_M3"]
        ]
        for name, obs in [
            ("center", mid),
            ("low_counts", np.array([r[0] for r in blocks])),
            ("high_counts", np.array([r[-1] for r in blocks])),
        ]:
            lo, md, hi = test_replicates(preds, obs)
            res.append(dict(time=mode, first=first, completion=name, low=lo, median=md, high=hi))
    write("timing_resampling", res)


if __name__ == "__main__":
    evaluate()

"""Reproduce the 13-cell benchmark and bound refinements under odds-spread caps."""

import csv
import json
from collections import defaultdict
from itertools import product
from pathlib import Path

import numpy as np
from scipy.optimize import brentq
from scipy.special import expit, logit
from scipy.stats import fisher_exact

HERE = Path(__file__).resolve().parent
DATA = HERE / "data"
OUT = HERE / "results"
OBS = "[OBSERVED HUMAN TRIAL]"
BOUND = "[INFERRED BOUND]"
SIM = "[IN-SILICO SIMULATION]"
A = 3 / 19
TARGET = 259


def read(name):
    with (DATA / f"baseline_{name}.csv").open() as f:
        return list(csv.DictReader(f))


def cells():
    return [dict(row, n=int(row["n"]), first=int(row["first"])) for row in read("cells")]


def g(p, a=A):
    """First-event probability under a fraction a of cumulative challenge."""
    with np.errstate(divide="ignore"):
        return -np.expm1(a * np.log1p(-np.asarray(p, float)))


def expected(a=A, rows=None):
    rows = cells() if rows is None else rows
    return float(sum(d["n"] * g(d["first"] / d["n"], a) for d in rows if d["n"]))


def recode(coding="original"):
    """Collapse independently entered published counts, omitting empty cells."""
    result = defaultdict(lambda: [0, 0])
    for raw in read("mri"):
        ss = int(raw["siderosis"])
        m = int(raw["microbleeds"])
        group = ("zero", "one", "multiple")[min(m, 2)]
        known = [0, 0]
        for c in ("0", "1", "2", "unknown"):
            if c == "unknown":
                n = int(raw["n_all"]) - known[0]
                f = int(raw["first_all"]) - known[1]
            else:
                n, f = int(raw["n" + c]), int(raw["first" + c])
                known[0] += n
                known[1] += f
            assert 0 <= f <= n
            if n == 0:
                continue
            keys = {
                "pooled": ("any", "all"),
                "APOE": ("any", c),
                "APOE_mCH": (group, c),
                "original": ("ss" if ss else group, c),
                "APOE_mCH_SS": (f"{group}_{ss}", c),
                "unpooled": (f"{m}_{ss}", c),
            }
            key = keys[coding] if c != "unknown" or coding == "pooled" else ("any", c)
            result[key][0] += n
            result[key][1] += f
    return [
        {"mri": mri, "copies": c, "n": n, "first": f, "label": OBS}
        for (mri, c), (n, f) in result.items()
    ]


def chord(p, lo, hi, a):
    """Expectation at two endpoints, matching p exactly."""
    return ((hi - p) * g(lo, a) + (p - lo) * g(hi, a)) / (hi - lo)


def odds_cap(K, a=A, rows=None, grid=8192):
    """Bracket the largest equal-drive prediction over within-cell odds ratios <=K.

    [INFERRED BOUND] Every feasible sub-risk range is inside one candidate
    interval of log-odds width log K containing the cell log odds. Convexity
    yields the chord maximum. Wider brackets on grid segments enclose the
    continuum from above, grid points provide feasible lower witnesses.
    """
    if K < 1 or grid < 1 or not 0 < a < 1:
        raise ValueError("Require K >= 1, grid >= 1 and 0 < a < 1")
    if K == 1:
        return (expected(a, rows),) * 2
    rows = cells() if rows is None else rows
    span = np.log(K)
    offsets = np.linspace(-span, 0, grid + 1)
    lower = upper = 0.0
    for d in rows:
        n = d["n"]
        p = d["first"] / n
        if p in (0.0, 1.0):
            lower += d["first"]
            upper += d["first"]
            continue
        lo = expit(logit(p) + offsets)
        hi = expit(logit(p) + offsets + span)
        lo[-1] = p
        hi[0] = p
        lower += n * chord(p, lo, hi, a).max()
        upper += n * chord(p, lo[:-1], hi[1:], a).max()
    return float(lower), float(upper)


def factors():
    arr = defaultdict(list)
    for row in read("factors"):
        arr[row["factor"]].append(tuple(float(row[k]) for k in ("odds_ratio", "ci_low", "ci_high")))
    return {name: np.asarray([(1.0, 1.0, 1.0)] + values) for name, values in arr.items()}


def profiles():
    shifts = factors()
    keys = list(shifts)
    for keys_used in [[k] for k in keys] + [keys[:3], keys]:
        name = "+".join(keys_used)
        ratios = [shifts[k][:, 0] for k in keys_used]
        points = np.prod([r.max() / r.min() for r in ratios])
        outer = np.prod([shifts[k][:, 2].max() / shifts[k][:, 1].min() for k in keys_used])
        yield name, ratios, points, outer


def mix(ratios, a=A):
    """[IN-SILICO SIMULATION] Independent equiprobable factor levels, calibrated by cell."""
    logor = np.log(np.asarray(list(product(*ratios)))).sum(axis=1)
    total = 0.0
    for row in cells():
        p = row["first"] / row["n"]
        x = brentq(lambda z, p=p: expit(z + logor).mean() - p, -100, 100)
        total += row["n"] * g(expit(x + logor), a).mean()
    return float(total)


def antithrombotic():
    """[IN-SILICO SIMULATION] Descriptive split by Figure 2A medication flag."""
    simple = joint = 0.0
    for row in read("antithrombotic"):
        n_ever, n_never = int(row["ever_n"]), int(row["never_n"])
        k_ever, k_never = int(row["ever_first"]), int(row["never_first"])
        simple += n_ever * g(k_ever / n_ever) + n_never * g(k_never / n_never)
        c = [d for d in cells() if d["copies"] == row["copies"]]
        assert sum(d["n"] for d in c) == n_ever + n_never
        assert sum(d["first"] for d in c) == k_ever + k_never
        w1 = k_ever / (k_ever + k_never)
        w0 = (n_ever - k_ever) / (n_ever + n_never - k_ever - k_never)
        for d in c:
            for case, noncase in [(w1, w0), (1 - w1, 1 - w0)]:
                k = case * d["first"]
                n = k + noncase * (d["n"] - d["first"])
                if n > 0:
                    joint += n * g(k / n)
    return {
        "label": SIM,
        "flag_plus_APOE": float(simple),
        "flag_plus_13_conditional_independence": float(joint),
    }


def fda_check():
    data = read("fda")
    out = {"label": OBS}
    for key in ["controlled", "controlled_homo", "aaci", "aaci_homo"]:
        seq = [int(d[key]) for d in data]
        out[key] = [sum(seq[:3]), sum(seq[:6]), sum(seq)]
    h = out["controlled_homo"]
    pool = out["controlled"]
    rest = [p - x for p, x in zip(pool, h)]
    table = [[h[0], h[-1] - h[0]], [rest[0], rest[-1] - rest[0]]]
    return out, {
        "label": BOUND,
        "conditional_table": table,
        "fisher_two_sided": float(fisher_exact(table).pvalue),
    }


def sampling(B=20000, seed=178):
    """[IN-SILICO SIMULATION] Parametric variation of final fractions within fixed strata."""
    d = cells()
    n = np.array([r["n"] for r in d])
    p = np.array([r["first"] for r in d]) / n
    rg = np.random.default_rng(seed)
    y = rg.binomial(n, p, (B, len(n)))
    estimate = g(y / n) @ n
    # Conditional on each fitted cell's final number of cases.
    simulated = rg.binomial((n * p).round().astype(int), g(p) / p, (B, len(p))).sum(axis=1)

    def qs(x):
        return np.quantile(x, [0.025, 0.5, 0.975]).tolist()

    return {
        "label": SIM,
        "replicates": B,
        "seed": seed,
        "bootstrap_final_risk": qs(estimate),
        "conditional_predictive": qs(simulated),
    }


def profile_table():
    out = []
    base = expected()
    for name, r, K, Kwide in profiles():
        middle = mix(r)
        out.append(
            {
                "label": SIM,
                "profile": name,
                "scenario": "balanced",
                "K": K,
                "expected": middle,
                "additional": middle - base,
                "gap_fraction": (middle - base) / (TARGET - base),
                "numerical_width": 0.0,
            }
        )
        for scenario, cap in [("point_cap", K), ("wide_cap", Kwide)]:
            lower, upper = odds_cap(cap)
            out.append(
                {
                    "label": BOUND,
                    "profile": name,
                    "scenario": scenario,
                    "K": cap,
                    "expected": upper,
                    "additional": upper - base,
                    "gap_fraction": (upper - base) / (TARGET - base),
                    "numerical_width": upper - lower,
                }
            )
    return out


def write_csv(name, rows):
    with (OUT / f"baseline_{name}.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=rows[0].keys())
        w.writeheader()
        w.writerows(rows)


def threshold():
    # Fixed brackets, with witnesses and explicit numerical widths. The bounds
    # are monotone in K and in a, so opposite signs enclose the threshold.
    below = odds_cap(15880, grid=65536)
    above = odds_cap(15890, grid=65536)
    assert below[1] < TARGET < above[0]
    profile = next(t for t in profiles() if t[0] == "MAP+PET+antihypertensive")
    result = {
        "label": BOUND,
        "K_lower": 15880,
        "K_upper": 15890,
        "lower_K_maximum_bracket": below,
        "upper_K_maximum_bracket": above,
    }
    for key, K in [("point", profile[2]), ("wide", profile[3])]:
        interval = [
            brentq(lambda a, K=K, j=j: odds_cap(K, a=a)[j] - TARGET, 0.05, 0.6) for j in (1, 0)
        ]
        result[key] = {"K": float(K), "minimum_effective_share_bracket": interval}
    return result


def h(x, v):
    """Geometric sum generalized to real v > 1, continuous at 1."""
    x = np.asarray(x, float)
    with np.errstate(divide="ignore", invalid="ignore"):
        return np.where(x == 1, v, -np.expm1(v * np.log(x)) / (1 - x))


def geometric_limit(first, middle, c, v):
    """[INFERRED BOUND] Necessary late count for stationary mixed exponentials."""
    ratio = np.asarray(middle) / np.asarray(first)
    if c not in (2, 3) or v < c + 3:
        raise ValueError("Unsupported challenge grid")
    if np.any((ratio > c - 1) | (ratio < 0)):
        raise ValueError("First two blocks already incompatible")
    x = ratio if c == 2 else (np.sqrt(1 + 4 * ratio) - 1) / 2
    return first * h(x, v) - first - middle


def fda_moments(counts, B=20000, seed=42):
    first, by6, total = counts
    middle = by6 - first
    late = total - by6
    sim = np.random.default_rng(seed).multinomial(total, np.array([first, middle, late]) / total, B)
    result = []
    for name, c, v in [("equal", 2, 19 / 3), ("mass", 3, 35 / 3)]:
        floor = geometric_limit(first, middle, c, v)
        x, y, z = sim.T
        ok = (x > 0) & (y <= (c - 1) * x)
        gap = geometric_limit(x[ok], y[ok], c, v) - z[ok]
        result.append(
            {
                "label": BOUND,
                "clock": name,
                "ratio6": c,
                "ratio19": v,
                "required_after6": float(floor),
                "minus_observed": float(floor - late),
                "sampling": {
                    "label": SIM,
                    "seed": seed,
                    "replicates": B,
                    "incompatible": int((~ok).sum()),
                    "gap_percentiles": np.quantile(gap, [0.025, 0.5, 0.975]).tolist(),
                },
            }
        )
    # [IN-SILICO SIMULATION] Witness using the historical mass clock. Select
    # one x value, solve the two conditional moment constraints for the other
    # value and its weight, undo first-window conditioning, add inert mass.
    r = middle / first
    xlo = 0.1
    xstar = (np.sqrt(1 + 4 * r) - 1) / 2

    def w(x):
        return (r + 1 - h(xlo, 3)) / (h(x, 3) - h(xlo, 3))

    def residual(x):
        return (1 - w(x)) * h(xlo, 35 / 3) + w(x) * h(x, 35 / 3) - total / first

    xhi = brentq(residual, xstar, 0.99)
    p1 = first * (1 - w(xhi)) / (984 * (1 - xlo))
    p2 = first * w(xhi) / (984 * (1 - xhi))
    weight = np.array([p1, p2, 1 - p1 - p2])
    hazard = -np.log([xlo, xhi, 1]) / 1.5
    totals = [984 * (1 - np.exp(-hazard * t)) @ weight for t in (1.5, 4.5, 17.5)]
    assert np.min(weight) >= 0 and np.allclose(totals, counts, rtol=0, atol=1e-8)
    result[-1]["witness"] = {
        "label": SIM,
        "weights": weight.tolist(),
        "hazards": hazard.tolist(),
        "cumulative": [float(x) for x in totals],
    }
    return result


def main():
    OUT.mkdir(exist_ok=True)
    order = lambda row: (row["copies"], row["mri"])
    assert sorted(recode(), key=order) == sorted(cells(), key=order)
    write_csv("profiles", profile_table())
    groups = []
    for name in ["pooled", "APOE", "APOE_mCH", "original", "APOE_mCH_SS", "unpooled"]:
        rows = recode(name)
        pred = expected(rows=rows)
        groups.append(
            {
                "label": SIM,
                "coding": name,
                "cells": len(rows),
                "early": pred,
                "gap": TARGET - pred,
                "full_event_cells": sum(1 for r in rows if r["n"] == r["first"]),
            }
        )
    write_csv("encodings", groups)
    fda, timing = fda_check()
    result = {
        "reference": {"label": OBS, "n": 2031, "cases": 444, "early": TARGET},
        "benchmark": {
            "label": SIM,
            "a": A,
            "expected": expected(),
            "gap": TARGET - expected(),
            "required_a": brentq(lambda a: expected(a) - TARGET, 0.0, 1.0),
        },
        "threshold": threshold(),
        "sampling": sampling(),
        "antithrombotic": antithrombotic(),
        "fda_moments": fda_moments(fda["controlled"]),
        "fda_by_3_6_total": fda,
        "fda_conditional_homo_vs_rest": timing,
    }
    (OUT / "baseline.json").write_text(json.dumps(result, indent=2, allow_nan=False) + "\n")
    print(
        f"[IN-SILICO SIMULATION] Equal-challenge reference {expected():.6f}, residual {TARGET - expected():.6f}"
    )


if __name__ == "__main__":
    main()

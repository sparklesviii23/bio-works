"""Cross-trial tests of the biophysics simulator on published human arm means.

Run locally with python compare.py. All data are included or in ../mechanisms.
See METHODS.md for the conditioning assumptions and scope of each comparison.
"""

import csv
import sys
from pathlib import Path

import numpy as np
from scipy.special import ndtr

from early201 import CAPS, CHECK_MONTHS, SCALE

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "biophysics"))
import kinetics as k
import pathways as p


def read(name):
    with (HERE / name).open() as f:
        return list(csv.DictReader(f))


def write(name, rows):
    with (HERE / name).open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        w.writeheader()
        for row in rows:
            w.writerow(
                {
                    key: f"{v:.10g}" if isinstance(v, (float, np.floating)) else v
                    for key, v in row.items()
                }
            )


S201 = {(r["outcome"], int(r["month"]), r["arm"]): r for r in read("study201.csv")}
ARMS = [a for o, m, a in S201 if o == "cdrsb" and m == 18 and a != "placebo"]
FULL = "10q2"
# Phase 3 adjusted benefits at week 79. Never estimate from Study 201.
ANCHOR = {"cdrsb": p.GAP[-1], "adas": 1.442}
MARKERS = {
    r["marker"]: np.fromstring(r["placebo_minus_treated"], sep=" ")
    for r in read("../mechanisms/markers.csv")
}
CSF = {"csf_ptau": "CSF p-tau181", "csf_ttau": "CSF total tau"}
W201 = np.array([53, 79])
MAIN = "small_1_common"
NAMES = [
    "direct",
    "events",
    "soluble",
    "events28",
    "soluble28",
    "stock",
    "level",
    "dose",
]


def observed(o, m):
    r = [S201[o, m, a] for a in ["placebo", *ARMS]]
    u, se = [np.array([float(x[key]) for x in r]) for key in ["mean", "se"]]
    return u[0] - u[1:], np.diag(se[1:] ** 2) + se[0] ** 2


def regimen(ref, dose, days):
    """Superposition on the linear PK states only. Re-solve binding for each arm."""
    if days not in (14, 28):
        raise ValueError(days)
    shift = round(14 / ref["days"][1])
    out = ref.copy()
    for key in ["input1", "input2", "serum", "csf"]:
        a = ref[key]
        if days == 28:
            # Every second dose is removed. q14(t) = q28(t) + q28(t - 14).
            b = a.copy()
            for j in range(shift, len(a), shift):
                end = min(j + shift, len(a))
                b[j:end] -= b[j - shift : end - shift]
            a = b
        out[key] = a * (dose / 10)
    return out


def paths(t, x):
    r = p.RECOVERY
    return {
        "direct": p.smooth(x, t[1], r),
        "events": p.tau(t, x, "events", lag=r),
        "soluble": p.tau(t, x, "soluble", lag=r),
        "events28": p.tau(t, x, "events", delay=28, lag=r),
        "soluble28": p.tau(t, x, "soluble", delay=28, lag=r),
        "stock": p.tau(t, x, "stock", lag=r),
    }


def kinetic_grid(steps=24):
    """One calibrated reference, then five unrefitted arm trajectories per scenario."""
    ref = k.exposure(steps=steps)
    t = ref["days"]
    grid = {}
    for arm in ARMS:
        a = S201["cdrsb", 18, arm]
        dose, interval = float(a["dose_mgkg"]), int(a["interval_days"])
        pk = regimen(ref, dose, interval)
        cases = [
            k.Case(target, access, source)
            for target in ("small", "large")
            for access in (0.3, 1, 3)
            for source in ("common", "replay")
        ]
        y = k.binding(pk, cases)
        intensity = dose / 10 * 14 / interval
        signals = 1 - y["free"] / y["untreated"]
        for j, c in enumerate(cases):
            x = signals[:, j]
            if c.source == "replay":
                # Sensitivity only. Interpolate effect of extra PF supply by dose intensity.
                x = signals[:, j - 1] + intensity * (x - signals[:, j - 1])
            name = f"{c.target}_{c.access}_{c.source}"
            q = paths(t, x)
            curves = {a: p.area(t, b) for a, b in q.items()}
            curves.update(level=q["direct"], dose=t * intensity)
            grid.setdefault(name, {})[arm] = curves
    return t, grid


def integral(t, w, g, early=False):
    """Area under piecewise-linear marker contrast, including a zero at baseline."""
    day = 7 * np.asarray(w)
    z = np.array(g)
    if early:
        day = np.r_[91, day]
        z = np.r_[z[0], z]
    return p.area(t, np.interp(t, np.r_[0, day], np.r_[0, z]))


def proxy_curves(t):
    ref = {}
    arms = {a: {} for a in ARMS}
    for key, label in CSF.items():
        data = np.array([observed(key, m)[0] for m in (12, 18)])
        for early in [False, True]:
            code = key + ("_early" if early else "")
            ref[code] = integral(t, [53, 79], MARKERS[label], early)
            for i, a in enumerate(ARMS):
                arms[a][code] = integral(t, W201, data[:, i], early)
    ref["plasma"] = integral(t, [27, 53, 79], MARKERS["Plasma p-tau181"])
    ref["pet"] = integral(t, [27, 53, 79], MARKERS["Amyloid PET"])
    return ref, arms


def stats(y, cov, a, b):
    """Fixed forecasts a vs b. Positive MSE difference favors a."""
    n = len(a)
    d = a - b
    delta = d @ (2 * y - a - b) / n
    se = 2 * np.sqrt(d @ cov @ d) / n
    dist = np.sqrt(d @ np.linalg.solve(cov, d))
    return {
        "rmse_direct": np.sqrt(np.mean((y - a) ** 2)),
        "rmse_other": np.sqrt(np.mean((y - b) ** 2)),
        "mse_diff": delta,
        "diff_low": delta - 1.96 * se,
        "diff_high": delta + 1.96 * se,
        "max_separation": np.max(abs(d)),
        "distance": dist,
        "ideal_accuracy": ndtr(dist / 2),
    }


def run(t, grid):
    timing = []
    pred = []
    pairs = []
    sensitivity = []
    markers, study = proxy_curves(t)
    for scenario, g in grid.items():
        ref = g[FULL]
        main = scenario == MAIN
        for key, curve in {**ref, **(markers if main else {})}.items():
            c = p.GAP[-1] * curve / curve[-1]
            is_rate = key in NAMES[:-2]
            physical = p.PLACEBO[-1] * curve[-1] / t[-1] if is_rate else None
            # Same inputs with clinical injuries weighted by placebo progression.
            if is_rate:
                # The slope of placebo change is constant within each interval.
                slope = np.diff(np.r_[0, p.PLACEBO]) / np.diff(np.r_[0, p.VISITS])
                weighted = np.cumsum(slope * np.diff(np.r_[0, p.sample(t, curve)]))
            weight_gap = p.GAP[-1] * weighted[1] / weighted[-1] if is_rate else ""
            for i, (w, v) in enumerate(zip(p.VISITS / 7, p.sample(t, c))):
                timing.append(
                    {
                        "scenario": scenario,
                        "model": key,
                        "week": int(w),
                        "observed": p.GAP[i],
                        "low": p.LOW[i],
                        "high": p.HIGH[i],
                        "pred": v,
                        "calibration": int(i == 5),
                        "decline_share79": p.GAP[-1] / physical if is_rate else "",
                        "placebo_weighted27": weight_gap,
                    }
                )
        for o, anchor in ANCHOR.items():
            forecasts = {}
            for arm, curves in g.items():
                for key, curve in {**curves, **(study[arm] if main else {})}.items():
                    denom = (ref if key in ref else markers)[key][-1]
                    forecasts.setdefault(key, []).append(
                        anchor * np.interp(W201 * 7, t, curve) / denom
                    )
            vals = {key: np.array(arr) for key, arr in forecasts.items()}
            both = np.array([observed(o, m)[0] for m in (12, 18)]).T
            for j, m in enumerate([12, 18]):
                y, cov = observed(o, m)
                for key, v in vals.items():
                    if main:
                        for i, arm in enumerate(ARMS):
                            pred.append(
                                {
                                    "outcome": o,
                                    "month": m,
                                    "arm": arm,
                                    "model": key,
                                    "observed": y[i],
                                    "gap_se": np.sqrt(cov[i, i]),
                                    "pred": v[i, j],
                                    "error": v[i, j] - y[i],
                                }
                            )
                    if key != "direct":
                        pairs.append(
                            dict(
                                scenario=scenario,
                                outcome=o,
                                month=m,
                                other=key,
                                **stats(y, cov, vals["direct"][:, j], v[:, j]),
                            )
                        )
            for key, v in vals.items():
                sensitivity.append(
                    {
                        "scenario": scenario,
                        "outcome": o,
                        "model": key,
                        "rmse_all": np.sqrt(np.mean((v - both) ** 2)),
                        "rmse_without_top": np.sqrt(np.mean((v[:-1] - both[:-1]) ** 2)),
                        "rmse_clarity_early": np.sqrt(
                            np.mean(
                                (
                                    p.sample(t, anchor * ref[key] / ref[key][-1])[:-1]
                                    - p.GAP[:-1]
                                )
                                ** 2
                            )
                        )
                        if o == "cdrsb" and key in ref
                        else "",
                    }
                )
    write("timing.csv", timing)
    write("predictions.csv", pred)
    write("paired.csv", pairs)
    write("sensitivity.csv", sensitivity)
    return timing, pred, pairs, sensitivity


def clinical():
    """Gaps in visit-major order and six arm-specific SEs per visit."""
    extra = {(int(r["week"]), r["arm"]): float(r["gap"]) for r in read("early201.csv")}
    y = []
    se = []
    for week in CAPS:
        if week in CHECK_MONTHS:
            m = CHECK_MONTHS[week]
            y.append(observed("cdrsb", m)[0])
            se.append([float(S201["cdrsb", m, a]["se"]) for a in ["placebo", *ARMS]])
        else:
            y.append([extra[week, a] for a in ARMS])
            se.append([(b - a) / (2 * SCALE) for a, b in CAPS[week]])
    return np.array(y), np.array(se)


def covariance(se, rho):
    """First-order serial correlation of arm estimates, shared placebo within and across visits."""
    i = np.arange(len(se))
    R = rho ** np.abs(i[:, None] - i)
    placebo = np.outer(se[:, 0], se[:, 0]) * R
    mat = np.kron(placebo, np.ones((5, 5)))
    for j in range(5):
        mat[j::5, j::5] += np.outer(se[:, j + 1], se[:, j + 1]) * R
    return mat


def joint(t, grid):
    y, se = clinical()
    rows = []
    comparison = []
    for scenario, g in grid.items():
        vs = {
            key: np.stack([p.sample(t, g[a][key]) for a in ARMS], axis=1)
            * p.GAP[-1]
            / g[FULL][key][-1]
            for key in NAMES
        }
        for key, b in vs.items():
            if scenario == MAIN:
                for i, w in enumerate(CAPS):
                    for j, arm in enumerate(ARMS):
                        rows.append(
                            {
                                "week": w,
                                "arm": arm,
                                "source": "table" if w in CHECK_MONTHS else "chart",
                                "observed": y[i, j],
                                "gap_se": np.hypot(se[i, 0], se[i, j + 1]),
                                "model": key,
                                "pred": b[i, j],
                            }
                        )
            a = vs["direct"].ravel()
            for rho in [0, 0.5, 0.9]:
                cov = covariance(se, rho)
                metrics = stats(y.ravel(), cov, a, b.ravel())

                # Log-likelihood ratio for fixed point forecasts, both with the same covariance.
                def chi(mu, cov=cov):
                    z = (y - mu).ravel()
                    return z @ np.linalg.solve(cov, z)

                comparison.append(
                    dict(
                        scenario=scenario,
                        other=key,
                        serial_r=rho,
                        **metrics,
                        fixed_log_ratio_for_direct=(chi(b) - chi(vs["direct"])) / 2,
                        rmse_top=np.sqrt(np.mean((b[:, -1] - y[:, -1]) ** 2)),
                        rmse_other_doses=np.sqrt(np.mean((b[:, :-1] - y[:, :-1]) ** 2)),
                        rmse_at27=np.sqrt(np.mean((b[1] - y[1]) ** 2)),
                    )
                )
    write("clinical201.csv", rows)
    write("joint.csv", comparison)
    return rows, comparison


if __name__ == "__main__":
    t, grid = kinetic_grid()
    timing, pred, pairs, sensitivity = run(t, grid)
    _, joint_scores = joint(t, grid)
    print("All 30 CDR-SB contrasts in Study 201")
    for result in joint_scores:
        if result["scenario"] == MAIN and result["serial_r"] == 0.5:
            print(result["other"], round(result["rmse_other"], 5))
    print("Tabulated 12- and 18-month RMSE, all arms and omitting 10q2")
    for r in sensitivity:
        if r["scenario"] == MAIN:
            print(
                r["model"],
                r["outcome"],
                round(r["rmse_all"], 5),
                round(r["rmse_without_top"], 5),
            )

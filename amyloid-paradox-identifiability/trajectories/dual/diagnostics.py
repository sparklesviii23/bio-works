"""Observational equivalence, uncertainty scenarios and matched virtual experiments."""

import json
from itertools import combinations

import numpy as np

from analysis_dual import OUT, SEED, evaluate, save, scenario, timing
from model import ALL, BASE, CORE, PT, TARGET, V, calibrate, single
from screen import parameters

READOUTS = {"primary": ["S", "IS", "IT"], "stress_tau": ["S", "R", "IT"]}


def experiment(p):
    z = scenario(p)
    out = {"params": p, "markers": timing(z[0]), "models": {}}
    for name, keys in READOUTS.items():
        matrices = [np.stack([v[k][ALL] for k in keys], axis=1) for v in z]
        row = evaluate(*matrices, "full")
        row["terms"] = keys
        row["relative_ole_components"] = (matrices[0][6:9] - matrices[1][6:9]) * row[
            "coefficients"
        ]
        row["off_month36"] = {}
        for wash in [6, 18, 36, 72]:
            s = single(p | {"wash": wash}, stop=18, end=36)
            row["off_month36"][str(wash)] = (
                np.array([s[k][-1] for k in keys]) @ row["coefficients"]
            )
        out["models"][name] = row
    out["paths"] = z
    return out


def perturb_fit(x, ys):
    """Exact NNLS for many group curves at a common fixed design, all active subsets."""
    best = np.zeros((len(ys), 3))
    err = np.sum(ys**2, axis=1)
    for count in range(1, 4):
        for cols in combinations(range(3), count):
            w = x[:, cols]
            coef = ys @ np.linalg.pinv(w).T
            ss = np.sum((ys - coef @ w.T) ** 2, axis=1)
            use = (coef >= 0).all(axis=1) & (ss < err)
            best[use] = 0
            best[np.ix_(use, cols)] = coef[use]
            err[use] = ss[use]
    return best


def noise_check(ex):
    se = (V["high"] - V["low"]) / 3.92
    rng = np.random.default_rng(SEED + 1)
    samples = rng.standard_normal((20000, 6))
    result = {}
    for ar in [0, 0.5, 0.85]:
        idx = np.arange(6)
        cov = ar ** np.abs(idx[:, None] - idx) * np.outer(se, se)
        ys = V["gap"] + samples @ np.linalg.cholesky(cov).T
        fits = {}
        for name, keys in READOUTS.items():
            w = np.stack([ex["paths"][0][k][CORE] for k in keys], axis=1)
            coef = perturb_fit(w, ys)
            tau = coef[:, 2] * w[-1, 2]
            fits[name] = {
                "tau_endpoint_quantiles": np.percentile(tau, [5, 50, 95]),
                "no_tau": np.mean(tau < 1e-8),
            }
        result[str(ar)] = fits
    return result


def ablations(ex):
    # Hold the PET, soluble source, fitted kinetics and clinical conversions fixed.
    out = {}
    for key, change in {
        "intact": {},
        "no_soluble_signal": {"link": 0.0},
        "no_direct_plaque_signal": {"plaque_drive": 0.0},
        "no_synapse_drive_to_R": {"syn_drive": 0.0},
        "no_tau_entry": {"tau_entry": 0.0},
        "no_spread": {"ht": np.inf},
        "no_tau_feedback": {"feedback": 0.0},
        "active_bound": {"rho": 1.0},
        "no_binding": {"capture": 0.0, "eta": 0.0},
        "both_inputs_off": {"link": 0.0, "plaque_drive": 0.0},
    }.items():
        z = scenario(ex["params"] | change)
        out[key] = {}
        for name, keys in READOUTS.items():
            w = ex["models"][name]["coefficients"]
            arr = [np.stack([v[k][ALL] for k in keys], axis=1) for v in z]
            res = evaluate(*arr, "full")
            a, b, c = arr
            out[key][name] = {
                "fixed_core": a[:6] @ w,
                "fixed_ole": (a[6:9] - b[6:9]) @ w,
                "fixed_stop36": c[8] @ w,
                "refit_loo_rmse": res["loo_rmse"],
                "refit_ole_rmse": res["ole_rmse"],
            }
    return out


def calculate():
    a = json.loads((OUT / "screen.json").read_text())
    indices = sorted(
        set(a["primary"]["indices_switch"]) & set(a["stress_tau"]["indices_switch"])
    )
    i = indices[0]
    p = parameters()
    case = calibrate(
        {k: (v[i] if isinstance(v, np.ndarray) else v) for k, v in p.items()}
    )
    ex = experiment(case)
    ref = experiment(calibrate(BASE))
    save("ablations", ablations(ex))
    save(
        "examples",
        {"index": i, "shared_indices": indices, "matched": ex, "reference": ref},
    )
    out = {
        "min_neutralized": 1 - PT / TARGET,
        "max_activity_if_all_bound": PT / TARGET,
        "noise": {"reference": noise_check(ref), "matched": noise_check(ex)},
    }
    df = np.genfromtxt(OUT / "screen.csv", delimiter=",", names=True)[indices]
    for key in ["gap36", "off36", "tau18"]:
        diff = df["stress_tau_" + key] - df["primary_" + key]
        out[key] = {
            "min_median_max": np.percentile(diff, [0, 50, 100]),
            "positive": np.sum(diff > 0),
        }
    save("diagnostics", out)
    return out


if __name__ == "__main__":
    calculate()

"""Fit clinical readouts, evaluate held-out visits and challenge the proposed pathways."""

import csv
import json

import numpy as np
from scipy.optimize import nnls

from model import (
    ALL,
    BASE,
    CAP,
    CORE,
    EXT,
    FU,
    HERE,
    MARKERS,
    OBS,
    PET,
    PET_T,
    TARGET,
    TT,
    V,
    calibrate,
    design,
    rms,
    single,
)

OUT = HERE / "results"
OUT.mkdir(exist_ok=True)
SEED = 480618
MASKS = {
    "full": [0, 1, 2],
    "synaptic": [0, 1],
    "relief": [0],
    "injury": [1],
    "tau": [2],
    "relief_tau": [0, 2],
    "injury_tau": [1, 2],
}


def plain(v):
    if isinstance(v, np.ndarray):
        return v.tolist()
    return v.item()


def save(name, d):
    (OUT / (name + ".json")).write_text(
        json.dumps(d, default=plain, allow_nan=False, indent=2) + "\n"
    )


def estimate(x, y, mode="full"):
    # x is time by three routes, in the unscaled units of the model.
    if isinstance(mode, float):
        if np.any(x[-1] <= 0):
            raise ValueError("Positive endpoint required for fixed shares")
        b = np.array([[1 - mode, 0], [0, 1 - mode], [mode, mode]]) / x[-1, :, None]
    else:
        b = np.eye(3)[:, MASKS[mode]]
    return b @ nnls(x[: len(y)] @ b, y)[0]


def estimate_rows(x, y, mode, keep):
    # For constrained shares the end of the *simulated* curve normalizes the
    # shape, even if the corresponding clinical observation is omitted.
    if isinstance(mode, float):
        b = np.array([[1 - mode, 0], [0, 1 - mode], [mode, mode]]) / x[5, :, None]
    else:
        b = np.eye(3)[:, MASKS[mode]]
    return b @ nnls(x[keep] @ b, y[keep])[0]


def background(b1, b2):
    # b1 and b2 are benefits relative to untreated for early and late arms.
    t = ALL / 18
    groups = np.r_[V["t"], FU["early"][:3], V["p"], FU["delayed"][:3]]
    off = np.r_[b1[:9], b2[:9]]
    out = {}
    for key, col in [("switch", np.maximum(t - 1, 0)), ("smooth", t * t)]:
        base = np.c_[t, col, 1 - np.exp(-12 * np.log(2) * t)]
        z = np.tile(base[:9], (2, 1))
        co = np.linalg.lstsq(z, groups + off, rcond=None)[0]
        fit = z @ co - off
        early = base @ co - b1
        late = base[:9] @ co - b2[:9]
        out[key] = {
            "early": early,
            "late": late,
            "co": co,
            "rmse_0_36": rms(fit - groups),
            "rmse_42_60": rms(early[9:] - FU["early"][3:]),
        }
    # No extension information in this deliberately simple extrapolation.
    slope = CORE @ V["p"] / (CORE @ CORE)
    out["core_linear"] = {
        "early": slope * ALL - b1,
        "late": slope * ALL[:9] - b2[:9],
        "rmse_ole": rms(
            np.r_[
                slope * EXT - b1[6:9] - FU["early"][:3],
                slope * EXT - b2[6:9] - FU["delayed"][:3],
            ]
        ),
    }
    return out


def evaluate(x, late, off, mode, y=V["gap"]):
    """Row order in x/late/off is ALL, including the first six visits."""
    a = x[:6]
    coeff = estimate(a, y, mode)
    pred = x @ coeff
    lag = late @ coeff
    gap = pred[6:9] - lag[6:9]
    loo = np.array(
        [a[i] @ estimate_rows(a, y, mode, np.arange(6) != i) for i in range(6)]
    )
    forward = a[4:] @ estimate_rows(a, y, mode, np.arange(6) < 4)
    return {
        "coefficients": coeff,
        "components": a[-1] * coeff,
        "core": pred[:6],
        "core_rmse": rms(pred[:6] - y),
        "loo": loo,
        "loo_rmse": rms(loo - y),
        "forward": forward,
        "forward_rmse": rms(forward - y[4:]),
        "ole": gap,
        "ole_rmse": rms(gap - OBS),
        "interruption": off @ coeff,
        "early_vs_never": pred,
        "delayed_vs_never": lag,
        "arms": background(pred, lag),
    }


def timing(z):
    # Compare endpoint-scaled ratios only, no fitted sizes for biological outcomes.
    out = {}
    for marker, key in [
        ("CSF neurogranin", "S"),
        ("Plasma p-tau181", "R"),
        ("CSF p-tau181", "R"),
        ("Medial temporal tau PET", "L"),
        ("Temporal tau PET", "T"),
        ("Meta-temporal tau PET", "T"),
    ]:
        month, y = MARKERS[marker]
        pred = z[key][month] / z[key][18]
        out[marker] = {"month": month, "observed": y / y[-1], "modeled": pred}
    return out


def scenario(p):
    z = single(p)
    late = single(p, start=18)
    off = single(p, stop=18)
    return z, late, off


def matrices(sim):
    return [design(v)[ALL] for v in sim]


def core_experiments():
    p = calibrate(BASE)
    sim = scenario(p)
    z, late, off = sim
    m = matrices(sim)
    fits = {k: evaluate(*m, k) for k in MASKS}
    for share in [0.05, 0.1, 0.25, 0.5, 0.75]:
        fits[f"tau_{int(share * 100)}pct"] = evaluate(*m, share)
    # Additional readouts of tau turnover, separate from the main three routes.
    for key in ["R", "L", "T"]:
        mats = [np.c_[v["S"][ALL], v["IS"][ALL], v[key][ALL]] for v in sim]
        fits["level_" + key] = evaluate(*mats, "full")
        fits["only_" + key] = evaluate(*mats, "tau")
    # Alternative where the current mixed stress state R affects function.
    # It could track soluble p-tau, but is not assumed to be a literal biomarker.
    mixed = [np.c_[v["S"][ALL], v["R"][ALL], v["IT"][ALL]] for v in sim]
    fits["stress_tau"] = evaluate(*mixed, "full")
    fits["stress_tau_reduced"] = evaluate(*mixed, "injury_tau")
    line = np.c_[ALL / 18, np.zeros((len(ALL), 2))]
    bench = [line, np.maximum(line - np.array([1.0, 0, 0]), 0), np.minimum(line, 1)]
    fits["rate"] = evaluate(*bench, "relief")
    f = V["week"] / 79 * 18
    fine = single(p, save_every=1 / 8)
    fine_x = np.stack(
        [np.interp(f, fine["time"], fine[k]) for k in ("S", "IS", "IT")], axis=1
    )
    more = {
        "week_clock": evaluate(np.vstack([fine_x, m[0][6:]]), *m[1:], "full"),
        "FDA_FAS_contrast": {
            "comment": "Same randomized trial, overlapping sensitivity population."
        },
    }
    for name in ["full", "rate", "tau"]:
        a = evaluate(
            *(bench if name == "rate" else m),
            "relief" if name == "rate" else name,
            y=V["alt_gap"],
        )
        more["FDA_FAS_contrast"][name] = {
            k: a[k] for k in ["loo_rmse", "coefficients", "core", "components"]
        }
    save("sensitivity", more)
    results = {
        "parameters": p,
        "pet": CAP * z["P"][PET_T],
        "pet_rmse": rms(CAP * z["P"][PET_T] - PET),
        "markers": timing(z),
        "early": z,
        "delayed": late,
        "stop": off,
        "soluble_rmse": rms(z["M"][TT] - TARGET),
    }
    save("states", results)
    save("fits", fits)
    with (OUT / "scores.csv").open("w", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(
            [
                "model",
                "fit_rmse",
                "omitted_visit_rmse",
                "last_two_rmse",
                "ole_gap_rmse",
                "both_fit_rmse_0_36",
                "early_rmse_42_60",
                "month_60",
            ]
            + [f"gap_{t}" for t in ALL[:9]]
        )
        for name, r in fits.items():
            sw = r["arms"]["switch"]
            nums = [
                r[k] for k in ["core_rmse", "loo_rmse", "forward_rmse", "ole_rmse"]
            ] + [
                sw["rmse_0_36"],
                sw["rmse_42_60"],
                sw["early"][-1],
                *r["core"],
                *r["ole"],
            ]
            writer.writerow([name, *np.round(nums, 6)])
    return p, fits, sim


def perturb(p, fits):
    # Hold the reference clinical conversion fixed, and separately allow refitting.
    ref = fits["full"]["coefficients"]
    alt = fits["stress_tau"]["coefficients"]
    changes = {
        "reference": {},
        "no_binding": {"capture": 0, "eta": 0},
        "weak_binding": {"capture": 0.05},
        "no_mobilization": {"m": 0},
        "all_release_free": {"eta": 0},
        "bound_inert": {"rho": 0},
        "bound_half_active": {"rho": 0.5},
        "bound_fully_active": {"rho": 1},
        "no_amyloid_to_synapse": {"link": 0},
        "no_synapse_to_tau": {"plaque": 1},
        "no_plaque_to_tau": {"plaque": 0},
        "feedback": {"feedback": 0.4},
        "slower_spread": {"ht": 36},
        "turnover_3m": {"growth": -18 * np.log(2) / 3},
        "amplification": {"growth": 0.5},
        "continuing_drift": {"after": 1},
        "complex_persists": {"rc": 0.2},
        "no_plaque_clearance": {"kp": 0},
        "no_action": {"capture": 0, "kp": 0},
        "very_fast_synapse": {"hs": 0.25},
    }
    result = {}
    for name, change in changes.items():
        w = p | change
        sim = scenario(w)
        a, b, c = matrices(sim)
        z = sim[0]
        row = evaluate(a, b, c, "full")
        u, v, w = [np.c_[j["S"][ALL], j["R"][ALL], j["IT"][ALL]] for j in sim]
        result[name] = {
            "change": change,
            "mixed_core": u[:6] @ alt,
            "mixed_gap": (u[6:9] - v[6:9]) @ alt,
            "mixed_off": w[8] @ alt,
            "total": z["M"][TT],
            "free": z["F"][TT],
            "bound": z["C"][TT],
            "signal": z["H"][TT],
            "S": z["S"][TT],
            "tau": z["T"][TT],
            "fixed_core": a[:6] @ ref,
            "fixed_gap": (a[6:9] - b[6:9]) @ ref,
            "fixed_off": c[8] @ ref,
            "refit_components": row["components"],
            "refit_loo": row["loo_rmse"],
            "refit_ole": row["ole"],
        }
    save("interventions", result)
    return result


if __name__ == "__main__":
    p, fits, sim = core_experiments()
    perturb(p, fits)

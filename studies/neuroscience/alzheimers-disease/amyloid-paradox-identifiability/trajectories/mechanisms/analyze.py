"""Simulations, sensitivity analyses and evidence ledger for the early-separation study."""

import csv
import json
from itertools import product

import numpy as np

from alternatives import competing, slowing
from beyond import projection
from extended import DELAYED, EARLY, full_fit, portability
from markers import screen
from models import HERE, OLE, PET, V, X, fit, rms, score, shapes
from nonlinear import joint_screen

SEED = 3012026
N = 100000
REPS = 10000


def save(path, data):
    def plain(v):
        if isinstance(v, np.ndarray):
            return v.tolist()
        return v.item()

    path.write_text(json.dumps(data, default=plain, indent=2, allow_nan=False) + "\n")


def covariance(name, alt=False):
    key = "alt_" if alt else ""
    se = (V[key + "high"] - V[key + "low"]) / 3.92
    i = np.arange(6)
    if name.startswith("AR"):
        r = float(name.split("_")[1]) ** abs(i[:, None] - i)
    elif name.startswith("CS"):
        q = float(name.split("_")[1])
        r = q + (1 - q) * np.eye(6)
    elif name == "independent":
        r = np.eye(6)
    elif name == "brownian":
        r = np.sqrt(np.minimum.outer(X, X) / np.maximum.outer(X, X))
    else:
        raise ValueError(name)
    return r * np.outer(se, se)


def diagnostic(alt, name, seed, n=N):
    # Simulate the least-favourable boundary of each five-contrast inequality
    # under an assumed normal sampling law, never participant-level outcomes.
    v = covariance(name, alt)
    rng = np.random.default_rng(seed)
    y = V["alt_gap" if alt else "gap"]
    noise = rng.standard_normal((n, 6)) @ np.linalg.cholesky(v).T
    out = {}
    for k in (1, 2):
        c = np.c_[np.eye(5), -(X[:5] ** k)]
        sd = np.sqrt(np.diag(c @ v @ c.T))
        z = c @ y / sd
        null_z = noise @ c.T / sd
        peak = np.max(null_z, axis=1)
        out[str(k)] = {
            "excess": c @ y,
            "sd": sd,
            "peak_z": max(z),
            "peak_week": V["week"][z.argmax()],
            "one_sided_max_tail": (np.sum(peak >= max(z)) + 1) / (n + 1),
            "lower_simultaneous_95": c @ y - np.quantile(peak, 0.95) * sd,
        }
    prec = np.linalg.inv(v)
    out["GLS"] = {}
    for k, f in shapes().items():
        idx, a, b = fit(f, y, np.ones(6, bool), prec)
        out["GLS"][k] = {
            "grid_choice": f.params[idx],
            "endpoint": a,
            "weighted_ss": (b - y) @ prec @ (b - y),
            "rmse": rms(b - y),
        }
    # How easily can the core data distinguish preselected shapes?
    # All simulations have the same terminal gap. Refit the nonnegative amplitude under
    # each candidate by generalized least squares. No grid re-selection in this check.
    lib = shapes()
    names = ["cascade", "rate", "reversible_36m", "filter_4m"]
    candidates = np.stack(
        [
            lib["cascade"].shape[0],
            X,
            lib["reversible"].shape[-1],
            lib["filter"].shape[
                lib["filter"].params.index({"first_half": 4, "second_half": 4})
            ],
        ]
    )
    norm = np.sqrt(np.sum((candidates @ prec) * candidates, axis=1))
    out["pairwise_confusion"] = {}
    for a, b in [(0, 1), (1, 2), (1, 3), (2, 3)]:
        key = names[a] + " vs " + names[b]
        weights = (candidates @ prec) / norm[:, None]
        # Randomize ties at zero by giving half credit to each.
        rates = []
        for truth, other in [(a, b), (b, a)]:
            sim = noise[: min(n, REPS)] + y[-1] * candidates[truth]
            d = np.maximum(0, sim @ weights[other]) - np.maximum(
                0, sim @ weights[truth]
            )
            rates.append(np.mean((d > 0) + 0.5 * (d == 0)))
        out["pairwise_confusion"][key] = rates
    return out


def profile():
    y = V["gap"]
    # Hold a single half-time fixed and refit only amplitude. Do not select by OLE.
    out = []
    for h in [0.5, 1, 2, 3, 4, 6, 9, 12, 18, 24, 30, 36, 48, 60, 90, 120, 240, 1000]:
        k = 18 * np.log(2) / h
        f = -np.expm1(-k * X) / (-np.expm1(-k))
        a = f @ y / (f @ f)
        out.append(
            {
                "half_months": h,
                "rmse": rms(a * f - y),
                "fit": a * f,
                "endpoint": a,
                "delayed": a * np.exp(-k * (OLE - 1)),
                "off_reversible": a * np.exp(-k * (OLE - 1)),
                "off_avoided": np.full(3, a),
            }
        )
    return out


def more_checks():
    gap = V["gap"]
    # A two-sided level-shift bias or early injury reduction could fill
    # the structural shortfall. Compute the required size without attributing it.
    excess = gap - gap[-1] * X**2
    miss_p = 1 - V["n_p"] / 875
    miss_t = 1 - V["n_t"] / 859
    # 72% and 92% at the first two follow-ups are approximate. Later fractions are a scenario.
    a = shapes()["aria"].shape[0] * (0.126 - 0.017)
    dx = np.r_[X[0], np.diff(X)]
    q = lambda x: np.diff(np.r_[0.0, x]) / dx / 18
    base = PET.copy()
    ranges = []
    for changes in product([-1, 1], repeat=3):
        case = base.copy()
        case[1:4] += changes
        ranges.append(
            [
                score(shapes(pet=case)[k])["loo_rmse"]
                for k in ("pet0", "pet1", "pet2", "pet_hill", "pet_rate_hill")
            ]
        )
    # A mixture of pure cascade and any nondecreasing early component.
    # B_i <= x_i² (B_6 - S_6) + S_6. Plug-in bound, no inference.
    minimum = np.maximum(0, excess[:-1] / (1 - X[:-1] ** 2))
    return {
        "min_other_endpoint_for_exact_means": minimum,
        "min_other_share_for_exact_means": minimum / gap[-1],
        "anchored_quadratic": gap[-1] * X**2,
        "anchored_linear": gap[-1] * X,
        "anchored_PET_double": gap[-1] * shapes()["pet2"].shape[0],
        "anchored_excess": excess,
        "per_month_increments": {k: q(V[k]) for k in ["p", "t", "gap"]},
        "absent_p": miss_p,
        "absent_t": miss_t,
        "treated_only_absent_shift_whole": gap / miss_t,
        "treated_only_absent_shift_excess": excess / miss_t,
        "ARIA_only_offset_whole": gap / a,
        "ARIA_only_offset_excess": excess / a,
        "PET_one_CL_sensitivity": dict(
            zip(
                ("pet0", "pet1", "pet2", "pet_hill", "pet_rate_hill"),
                np.array([np.min(ranges, axis=0), np.max(ranges, axis=0)]).T,
            )
        ),
    }


def competition():
    fits = {k: score(f) for k, f in shapes().items()}
    # Predict both groups after crossover using extrapolated placebo progression.
    # This is intentionally a test of the common trend assumption as well as of B(t).
    # Smooth control model fitted only in the randomized period, normalized to baseline 0.
    post = EARLY
    delayed = DELAYED
    design = np.c_[X, X**2]
    ctl = np.c_[OLE, OLE**2] @ np.linalg.lstsq(design, V["p"], rcond=None)[0]
    ctl_lin = OLE * (X @ V["p"]) / (X @ X)
    for k, f in shapes().items():
        if f.future is None:
            continue
        row = fits[k]
        i, _, _ = fit(f, V["gap"], np.ones(6, bool))
        # Delayed treatment effect uses the same dose-age kernel for 6, 12 and 18
        # months. Reconstruct the late effect explicitly from the matching grid row.
        late = row["endpoint"] * f.late[i]
        early = late + row["ole_if_portable"]
        row["ole_arm_check"] = {}
        for key, base in [("quadratic", ctl), ("linear", ctl_lin)]:
            row["ole_arm_check"][key] = {
                "early": base - early,
                "delayed": base - late,
                "rmse": rms(np.r_[base - early - post, base - late - delayed]),
            }
    return fits


def run():
    out = HERE / "results"
    out.mkdir(exist_ok=True)
    fits = competition()
    alt = {k: score(f, alt=True) for k, f in shapes().items()}
    for label, clock in [
        ("nominal", V["month"] / 18),
        ("elapsed", (V["week"] - 1) / 78),
    ]:
        for k, f in shapes(clock).items():
            fits[k][label + "_loo_rmse"] = score(f, clock)["loo_rmse"]
    save(out / "fits.json", fits)
    save(out / "extended.json", full_fit())
    save(out / "long.json", projection())
    save(out / "alternatives.json", {"signed": competing(), "fractional": slowing()})
    save(out / "portability.json", portability())
    save(out / "sensitivity_population.json", alt)
    save(out / "linked_readout.json", joint_screen())
    save(out / "checks.json", more_checks())
    save(out / "half_time.json", profile())
    save(out / "markers.json", screen())
    sims = {}
    for j, key in enumerate(
        ["independent", "AR_0.3", "AR_0.6", "AR_0.85", "CS_0.5", "CS_0.8", "brownian"]
    ):
        sims[key] = {
            p: diagnostic(p == "FDA_FAS", key, SEED + j)
            for p in ["FAS_plus", "FDA_FAS"]
        }
    save(out / "uncertainty.json", sims)
    with (out / "scores.csv").open("w", newline="") as stream:
        writer = csv.writer(stream)
        keys = [
            "rmse",
            "loo_rmse",
            "forward_rmse",
            "paired_rmse",
            "paired_loo_rmse",
            "adas_shape",
            "adl_shape",
            "ole_rmse",
            "nominal_loo_rmse",
            "elapsed_loo_rmse",
        ]
        writer.writerow(
            [
                "model",
                "interpretation",
                "grid_settings",
                *keys,
                "FDA_FAS_loo_rmse",
                "chosen",
                *[f"pred_w{int(w)}" for w in V["week"]],
            ]
        )
        for k, r in sorted(fits.items(), key=lambda z: z[1]["loo_rmse"]):
            writer.writerow(
                [
                    k,
                    r["label"],
                    r["grid"],
                    *[round(r[l], 6) if r[l] is not None else "" for l in keys],
                    round(alt[k]["loo_rmse"], 6),
                    json.dumps(r["choice"]),
                    *np.round(r["curve"], 6),
                ]
            )


if __name__ == "__main__":
    run()

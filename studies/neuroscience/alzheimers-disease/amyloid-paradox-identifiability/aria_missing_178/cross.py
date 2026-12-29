"""[IN-SILICO SIMULATION] Ecological cross-antibody checks on published summaries."""

import csv
from pathlib import Path

import numpy as np
from scipy.special import expit, logit, xlogy
from scipy.stats import chi2

ROOT = Path(__file__).resolve().parent
RESULTS = ROOT / "results"
BOUND, SIM, OBS = "[INFERRED BOUND]", "[IN-SILICO SIMULATION]", "[OBSERVED HUMAN TRIAL]"


def inputs():
    with (ROOT / "data/antibodies.csv").open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def write(name, rows):
    with (RESULTS / f"cross_{name}.csv").open("w", newline="", encoding="utf-8") as f:
        out = csv.DictWriter(f, fieldnames=list(rows[0]))
        out.writeheader()
        out.writerows(rows)


def wilson(y, n):
    z = 1.959963984540054
    middle = (y + z * z / 2) / (n + z * z)
    half = z * np.sqrt(y * (1 - y / n) + z * z / 4) / (n + z * z)
    return max(0.0, middle - half), min(1.0, middle + half)


def fit(x, y, n):
    """Binomial MLE via Newton scoring. Returns coefficients, covariance, deviance."""
    beta = np.zeros(x.shape[1])
    for _ in range(60):
        p = expit(x @ beta)
        info = x.T @ ((n * p * (1 - p))[:, None] * x)
        step = np.linalg.solve(info, x.T @ (y - n * p))
        if np.max(abs(step)) < 1e-10:
            break
        beta += step
    else:
        raise ArithmeticError("Binomial score equations did not converge")
    deviance = 2 * np.sum(xlogy(y, y / (n * p)) + xlogy(n - y, (n - y) / (n * (1 - p))))
    return beta, np.linalg.inv(info), float(deviance)


def genotype_data(rows):
    eligible = [r for r in rows if r["n0"]]
    antibodies = [r["antibody"] for r in eligible]
    y = np.array([[int(r[f"e{i}"]) for i in range(3)] for r in eligible])
    n = np.array([[int(r[f"n{i}"]) for i in range(3)] for r in eligible])
    return antibodies, y, n


def shared_fit(y, n):
    m = len(y)
    design = np.column_stack((np.eye(m).repeat(3, axis=0), np.tile(np.arange(3), m)))
    return fit(design, y.ravel(), n.ravel())


def held_fit(y, n, j):
    train = np.arange(len(y)) != j
    coeff, cov, _ = shared_fit(y[train], n[train])
    anchor = y[j, 0] / n[j, 0]
    groups = np.arange(3)
    pred = expit(logit(anchor) + groups * coeff[-1])
    # Sampling uncertainty for the estimated mean under a common slope, not a
    # prediction interval for another trial or an individual.
    se = np.sqrt(1 / y[j, 0] + 1 / (n[j, 0] - y[j, 0]) + groups**2 * cov[-1, -1])
    return pred, expit(logit(pred) - 1.96 * se), expit(logit(pred) + 1.96 * se), coeff[-1]


def genotype_models(rows):
    antibodies, y, n = genotype_data(rows)
    out, summaries = [], []
    for rset in ["all", "without_bapineuzumab"]:
        keep = np.array([a != "Bapineuzumab" or rset == "all" for a in antibodies])
        yy, nn = y[keep], n[keep]
        beta, cov, dev = shared_fit(yy, nn)
        se = np.sqrt(cov[-1, -1])
        split_dev = sum(shared_fit(y0[None, :], n0[None, :])[2] for y0, n0 in zip(yy, nn))
        errors = []
        for j, drug in enumerate(np.array(antibodies)[keep]):
            pred, lower, upper, slope = held_fit(yy, nn, j)
            obs = yy[j] / nn[j]
            errors.append([abs(pred[1:] - obs[1:]), abs(obs[0] - obs[1:])])
            if rset == "all":
                for g in range(3):
                    lo, hi = wilson(yy[j, g], nn[j, g])
                    out.append(
                        {
                            "antibody": drug,
                            "copies": g,
                            "events": yy[j, g],
                            "n": nn[j, g],
                            "risk": obs[g],
                            "lo": lo,
                            "hi": hi,
                            "predicted": pred[g],
                            "constant": obs[0],
                            "predicted_lo": lower[g],
                            "predicted_hi": upper[g],
                            "training_odds_ratio": np.exp(slope),
                            "held_out": bool(g),
                            "counts_class": OBS,
                            "interval_class": BOUND,
                            "classification": SIM,
                        }
                    )
        err = np.mean(errors, axis=(0, 2))
        summaries.append(
            {
                "subset": rset,
                "antibodies": len(yy),
                "odds_ratio": np.exp(beta[-1]),
                "lo": np.exp(beta[-1] - 1.96 * se),
                "hi": np.exp(beta[-1] + 1.96 * se),
                "deviance": dev,
                "df": 2 * len(yy) - 1,
                "shared_slope_lr": dev - split_dev,
                "slope_df": len(yy) - 1,
                "slope_p": chi2.sf(dev - split_dev, len(yy) - 1),
                "carrier_mae": err[0],
                "no_gradient_mae": err[1],
                "classification": SIM,
            }
        )
    return out, summaries


def incidence(rows):
    out = []
    for r in rows:
        y, n = int(r["events"]), int(r["n"])
        lo, hi = wilson(y, n)
        result = {
            "antibody": r["antibody"],
            "group": r["group"],
            "events": y,
            "n": n,
            "risk": y / n,
            "lo": lo,
            "hi": hi,
            "placebo_risk": "",
            "difference": "",
            "difference_lo": "",
            "difference_hi": "",
            "counts_class": OBS,
            "classification": BOUND,
        }
        if r["placebo_n"]:
            a, b = int(r["placebo_events"]), int(r["placebo_n"])
            low, high = wilson(a, b)
            d = y / n - a / b
            result.update(
                placebo_risk=a / b,
                difference=d,
                difference_lo=d - np.hypot(y / n - lo, high - a / b),
                difference_hi=d + np.hypot(hi - y / n, a / b - low),
            )
        out.append(result)
    return out


def ecological(rows):
    """[IN-SILICO SIMULATION] Endpoint PET proxy versus flat IgG1 contrast."""
    core = [r for r in rows if r["pet_reduction_cl_1"]]
    delta = np.array(
        [
            int(r["events"]) / int(r["n"]) - int(r["placebo_events"]) / int(r["placebo_n"])
            for r in core
        ]
    )
    out = []
    for assumption, fun in [("mean", np.mean), ("minimum", np.min), ("maximum", np.max)]:
        plaque = np.array(
            [
                fun([float(r[k]) for k in ("pet_reduction_cl_1", "pet_reduction_cl_2") if r[k]])
                for r in core
            ]
        )
        for j, r in enumerate(core):
            train = np.arange(len(core)) != j
            # Proportional through origin with nonnegative coefficient, one training
            # observation per antibody. Avoid extrapolating a free intercept on n=3.
            slope = max(0.0, plaque[train] @ delta[train] / (plaque[train] @ plaque[train]))
            flat = delta[train].mean()
            out.append(
                {
                    "antibody": r["antibody"],
                    "PET_summary": assumption,
                    "CL": plaque[j],
                    "difference": delta[j],
                    "flat": flat,
                    "proportional": slope * plaque[j],
                    "flat_abs_error": abs(delta[j] - flat),
                    "proportional_abs_error": abs(delta[j] - slope * plaque[j]),
                    "classification": SIM,
                }
            )
    return out


def main():
    RESULTS.mkdir(exist_ok=True)
    data = inputs()
    gen, stats = genotype_models(data)
    write("genotype", gen)
    write("fit", stats)
    write("incidence", incidence(data))
    write("pet", ecological(data))
    print(SIM, "Cross-antibody calculations complete.")


if __name__ == "__main__":
    main()

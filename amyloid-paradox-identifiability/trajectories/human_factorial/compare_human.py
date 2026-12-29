"""Reanalyse published four-cell means with the existing paired-brain simulator.
All inputs are local aggregate measurements. No data fetching or human record access.
"""

import csv
import itertools
import sys
from pathlib import Path

import numpy as np
from scipy.stats import t as student

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "factorial"))
from model import Brain, Design, four, sample

OUT = HERE / "results"


def read(path):
    with (HERE / path).open() as f:
        return list(csv.DictReader(f))


def save(name, rows):
    OUT.mkdir(exist_ok=True)
    with (OUT / name).open("w", newline="") as stream:
        w = csv.DictWriter(stream, fieldnames=list(rows[0]), lineterminator="\n")
        w.writeheader()
        for row in rows:
            w.writerow(
                {
                    k: f"{v:.9g}" if isinstance(v, (float, np.floating)) else v
                    for k, v in row.items()
                }
            )


def engine():
    """Only transport the dimensionless response ratio. No PK timescale for cultured cells."""
    b = Brain()
    rows = []
    for label, d, ws in [
        (
            "fixed_tau",
            Design(pathway="matched", overlap="clamp"),
            [0, 0.25, 0.5, 0.75, 1],
        ),
        ("original", Design(), [0, 0.5, 1]),
        ("weak_block", Design(efficacy=0.4), [1]),
        ("response_ceiling", Design(ceiling=0.4), [0]),
        ("shared_response", Design(pathway="matched", interference=1), [0]),
        ("shared_response_tau", Design(pathway="matched"), [1]),
    ]:
        for w in ws:
            b0, b1, _ = four(sample(b.run(d, w), "ng", 84 * b.steps))
            rows.append(
                {
                    "world": label,
                    "w": w,
                    "model_X": b0,
                    "model_Y": b1,
                    "retained": b1 / b0,
                }
            )
    save("simulator.csv", rows)
    return rows


def cells():
    data = read("neurons.csv")
    pairs = {}
    for v in data:
        pairs.setdefault((v["figure"], v["measure"], v["state"]), {})[
            v["condition"]
        ] = v
    effects = {}
    rows = []
    for (fig, metric, state), data in pairs.items():
        a, b = ("control", "amyloid") if "control" in data else ("depleted", "whole")
        # In N3B and N5B take increases in normalized activity and CC3, respectively.
        factor = -1 if fig in ("N3B", "N5B") else (100 if fig.startswith("N7") else 1)
        means = np.array([float(data[s]["mean"]) for s in (a, b)])
        se = np.array([float(data[s]["sem"] or np.nan) for s in (a, b)])
        effect = factor * (means[0] - means[1])
        effects[fig, metric, state] = effect, se * abs(factor)
        rows.append(
            {
                "figure": fig,
                "readout": metric,
                "state": state,
                "reference": means[0],
                "amyloid": means[1],
                "amyloid_effect": effect,
                "se_independent": np.linalg.norm(se) * abs(factor)
                if np.isfinite(se).all()
                else "",
            }
        )
    save("effects.csv", rows)
    return effects


def uncertainty(x, y, s, r=1.0):
    # Analytic uncertainty of Y - r X. Assumes independent group means for se.
    # An upper bound from unknown PSD covariance is the sum of absolute contributions.
    c = np.array([-r, r, 1.0, -1.0])
    diff = y - r * x
    se = np.linalg.norm(c * s)
    largest = abs(c) @ s
    return diff, se, largest


def comparisons(effects, models):
    pairs = []
    for fig, metric, state in effects:
        if state == "WT":
            continue
        pairs.append((fig, metric, "WT", state))
    # Add-back comparisons in the direction "tau present" to "tau absent".
    for fig, metric, state in effects:
        if fig == "B5BC" and state not in ["WT", "KO_GFP"]:
            pairs.append((fig, metric, state, "KO_GFP"))
    rows = []
    fits = []
    for f, m, st, st_low in pairs:
        x, sx = effects[f, m, st]
        y, sy = effects[f, m, st_low]
        s = np.r_[sx, sy]
        _, se, bound = uncertainty(x, y, s)
        digits = np.all(np.isfinite(s))
        key = f + "_" + m + "_" + st + "_" + st_low
        # The denominator is small, reversed or noisy for many endpoints.
        # Only report retained fractions for clearly positive reference responses.
        resolved = digits and x > 1.96 * np.linalg.norm(sx)
        rows.append(
            {
                "comparison": key,
                "X": x,
                "Y": y,
                "X_minus_Y": x - y,
                "retained_if_X_resolved": y / x if resolved else "",
                "se_independent": se if digits else "",
                "normal_low": x - y - 1.96 * se if digits else "",
                "normal_high": x - y + 1.96 * se if digits else "",
                "max_se": bound if digits else "",
            }
        )
        if key.startswith("N5B_") or key in [
            "B4E_active_pct_WT_KO",
            "B5BC_active_pct_1N4R_KO_GFP",
            "N7D_exon4_WT_KO",
            "B5BC_active_pct_WT_KO_GFP",
        ]:
            for prediction in models:
                r = prediction["retained"]
                residual, sd, maxsd = uncertainty(x, y, s, r)
                fits.append(
                    {
                        "comparison": key,
                        "world": prediction["world"],
                        "w": prediction["w"],
                        "r": r,
                        "X": x,
                        "Y": y,
                        "predicted_Y": r * x,
                        "residual": residual,
                        "se_independent": sd,
                        "residual_over_se": residual / sd,
                        "se_upper": maxsd,
                    }
                )
    save("cell_contrasts.csv", rows)
    save("predictions.csv", fits)
    return rows


def sensitivity(effects):
    x, sx = effects["B4E", "active_pct", "WT"]
    y, sy = effects["B4E", "active_pct", "KO"]
    s = np.r_[sx, sy]
    rows = []
    for rho in (-0.5, 0, 0.5):
        for kind, mult in [
            ("normal", 1.96),
            ("t3", student.ppf(0.975, 3)),
            ("t2", student.ppf(0.975, 2)),
        ]:
            # Same correlation for a within-genotype treatment pair, independent genotypes.
            vx = s[0] ** 2 + s[1] ** 2 - 2 * rho * s[0] * s[1]
            vy = s[2] ** 2 + s[3] ** 2 - 2 * rho * s[2] * s[3]
            se = np.sqrt(vx + vy)
            # Invert linear contrasts Y-rX without ever dividing by a simulated noisy X.
            r = np.linspace(0, 1, 10001)
            selected = r[abs(y - r * x) <= mult * np.sqrt(vy + r * r * vx)]
            rows.append(
                {
                    "critical": kind,
                    "rho": rho,
                    "effect": x - y,
                    "se": se,
                    "low": x - y - mult * se,
                    "high": x - y + mult * se,
                    "min_compatible_r": min(selected),
                    "max_compatible_r": max(selected),
                }
            )
    save("sensitivity.csv", rows)


def response_scale():
    """Does the activity result depend on using percentage points?"""
    groups = read("neurons.csv")
    p = np.array(
        [
            [
                float(
                    next(
                        v["mean"]
                        for v in groups
                        if v["figure"] == "B4E"
                        and v["state"] == st
                        and v["condition"] == a
                    )
                )
                / 100
                for a in ("control", "amyloid")
            ]
            for st in ("WT", "KO")
        ]
    )
    scales = {
        "percentage_points": 100 * (p[:, 0] - p[:, 1]),
        "loss_relative_to_control": 1 - p[:, 1] / p[:, 0],
        "log_odds_drop": np.log(p[:, 0] / (1 - p[:, 0]))
        - np.log(p[:, 1] / (1 - p[:, 1])),
    }
    rows = [
        {"scale": key, "WT": x, "KO": y, "retained": y / x}
        for key, (x, y) in scales.items()
    ]
    save("scales.csv", rows)
    return rows


def symbols():
    # Pair identifiers unavailable. Consider all possible deletions and, separately,
    # possible pairings if the 4 condition summaries arose from 4 common batches.
    symbols = read("symbols.csv")
    v = np.array(
        [
            [
                float(z["active_pct"])
                for z in symbols
                if z["state"] == st and z["condition"] == a
            ]
            for st in ("WT", "KO")
            for a in ("control", "amyloid")
        ]
    )
    sign = np.array([1, -1, -1, 1])
    leave = [
        sign @ ((v.sum(axis=1) - v[np.arange(4), i]) / 3)
        for i in itertools.product(range(4), repeat=4)
    ]
    orders = list(itertools.permutations(range(4)))
    batch_se = []
    for j, k, h in itertools.product(orders, repeat=3):
        batch_se.append(
            (v[0] - v[1, list(j)] - v[2, list(k)] + v[3, list(h)]).std(ddof=1) / 2
        )
    rows = []
    for key, vals in [
        ("drop_one_from_each_group", leave),
        ("possible_paired_sem", batch_se),
    ]:
        rows.append(
            {
                "check": key,
                "configurations": len(vals),
                "min": min(vals),
                "max": max(vals),
            }
        )
    save("symbols_check.csv", rows)
    return rows


def patient_data():
    by_group = {}
    for a in read("patients.csv"):
        key = a["cohort"], a["marker"]
        by_group.setdefault(key, {})[a["amyloid"] + a["tau"]] = [
            float(a[k]) for k in ("mean", "sd", "n")
        ]
    rows = []
    for (cohort, marker), g in by_group.items():
        cases = {
            "amyloid_in_Tneg": {"10": 1, "00": -1},
            "tau_in_Apos": {"11": 1, "10": -1},
        }
        if "01" in g:
            cases.update(
                {
                    "amyloid_in_Tpos": {"11": 1, "01": -1},
                    "tau_in_Aneg": {"01": 1, "00": -1},
                    "interaction": {"11": 1, "01": -1, "10": -1, "00": 1},
                }
            )
        for label, h in cases.items():
            means, sd, n = np.array([g[k] for k in h]).T
            c = np.array(list(h.values()))
            gap = c @ means
            v = (c * sd) ** 2 / n
            se = np.sqrt(v.sum())
            df = v.sum() ** 2 / np.sum(v * v / (n - 1))
            radius = student.ppf(0.975, df) * se
            rows.append(
                {
                    "cohort": cohort,
                    "marker": marker,
                    "contrast": label,
                    "gap": gap,
                    "se": se,
                    "df": df,
                    "low": gap - radius,
                    "high": gap + radius,
                }
            )
    save("observed_groups.csv", rows)
    return rows


def trials():
    data = read("trials.csv")
    results = []
    for drug in ("lecanemab", "donanemab"):
        lo, hi = [
            next(a for a in data if a["drug"] == drug and a["baseline_tau"] == k)
            for k in ("lower", "higher")
        ]
        x, y = float(lo["benefit"]), float(hi["benefit"])
        se1, se2 = [(float(v["ci_high"]) - float(v["ci_low"])) / 3.92 for v in (lo, hi)]
        for rho in (-0.3, 0, 0.3):
            se = np.sqrt(se1**2 + se2**2 - 2 * rho * se1 * se2)
            results.append(
                {
                    "drug": drug,
                    "rho": rho,
                    "lower_tau_benefit": x,
                    "higher_tau_benefit": y,
                    "difference": x - y,
                    "se": se,
                    "low": x - y - 1.96 * se,
                    "high": x - y + 1.96 * se,
                }
            )
    save("clinical.csv", results)
    return results


if __name__ == "__main__":
    models = engine()
    eff = cells()
    r = comparisons(eff, models)
    sensitivity(eff)
    response_scale()
    symbols()
    print(
        len(r),
        "cell contrasts",
        len(patient_data()),
        "cohort contrasts",
        len(trials()),
        "subgroup checks",
    )

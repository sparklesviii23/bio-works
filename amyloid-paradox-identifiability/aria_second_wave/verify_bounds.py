"""Numerically check sharp matched-replay bounds with finite moment LPs.

Usage from aria_second_wave with Python 3.10+, NumPy and SciPy (HiGHS):
    python3 -m pip install numpy scipy
    python3 verify_bounds.py

Run "node analyze.js" first if results/matched_replay_bounds.csv is missing or
the data or theory changed. The check writes results/lp.csv only after success.

First solve on a log-spaced hazard grid independent of the analytic witnesses.
Then add the two finite extremal hazards reported by theory.js to remove grid
discretization error. Both grids include zero and the infinite-hazard limit.
The check concerns a mathematical model. It does not validate the assumptions
against actual rechallenges or prove sharpness in the continuum.
"""

import csv
import json
from pathlib import Path

import numpy as np
from scipy.optimize import linprog

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results"
GRID = np.r_[0.0, np.geomspace(1e-4, 5000, 7000), np.inf]


def solve(hazard, a, p, early, lower):
    """Minimize or maximize recurrence among first-course cases.

    Each weight is the population mass at a possible cumulative hazard h.
    Conditional on h, full-course and replay event probabilities are 1-exp(-h)
    and 1-exp(-a*h). Their product gives the joint probability under independent
    replay with persistent frailty. Divide by the observed first-course rate p.
    """
    full_survival = np.exp(-hazard)
    early_survival = np.exp(-a * hazard)
    moments = np.vstack((np.ones_like(hazard), full_survival, early_survival))
    target = np.array([1.0, 1.0 - p, 1.0 - early])
    replay = 1.0 - early_survival
    case = (1.0 - full_survival) * replay / p
    free = full_survival * replay / (1.0 - p)
    solution = linprog(
        case if lower else -case,
        A_eq=moments,
        b_eq=target,
        bounds=(0, 1),
        method="highs",
        options={"dual_feasibility_tolerance": 1e-9, "primal_feasibility_tolerance": 1e-9},
    )
    if not solution.success:
        raise RuntimeError(f"LP failed at a={a}: {solution.message}")
    weights = solution.x
    residual = float(np.max(np.abs(moments @ weights - target)))
    if not (residual <= 1e-8 and np.min(weights) >= -1e-8):
        raise ArithmeticError(f"Infeasible weights at a={a}, residual={residual}")
    # Since p*case + (1-p)*free equals the fixed early event probability,
    # minimizing recurrence among cases maximizes risk among event-free people.
    return float(case @ weights), float(free @ weights), residual


def verify(row, p, early):
    a = float(row["a"])
    output = {"a": a}
    augmented = np.r_[GRID, float(row["upperWitnessHazard"]), float(row["lowerWitnessFiniteHazard"])]
    for name, grid, tolerance in (("grid", GRID, 1e-5), ("augmented", augmented, 1e-7)):
        low, free_high, res1 = solve(grid, a, p, early, True)
        high, free_low, res2 = solve(grid, a, p, early, False)
        estimates = {
            "caseLower": low,
            "caseUpper": high,
            "noEventLower": free_low,
            "noEventUpper": free_high,
            "minimumDifference": low - free_high,
        }
        error = max(abs(value - float(row[key])) for key, value in estimates.items())
        if not (error <= tolerance and low <= high + tolerance and free_low <= free_high + tolerance):
            raise ArithmeticError(f"{name} LP disagrees at a={a}, maximum absolute error={error}")
        output.update({f"{name}_{key}": value for key, value in estimates.items()})
        output[f"{name}_maxAbsError"] = error
        output[f"{name}_maxMomentResidual"] = max(res1, res2)
    return output


def main():
    zimmer = json.loads((HERE / "evidence.json").read_text(encoding="utf-8"))["zimmer"]
    p = zimmer["first"] / zimmer["n"]
    early = zimmer["byThird"] / zimmer["n"]
    with (RESULTS / "matched_replay_bounds.csv").open(newline="", encoding="utf-8") as file:
        rows = [verify(row, p, early) for row in csv.DictReader(file)]
    fractions = {row["a"] for row in rows}
    if len(fractions) < 5 or not any(abs(a - 3 / 19) < 1e-9 for a in fractions):
        raise ValueError("Expected multiple early fractions including 3/19. Rerun node analyze.js.")
    with (RESULTS / "lp.csv").open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=list(rows[0]), lineterminator="\n")
        writer.writeheader()
        for row in rows:
            writer.writerow({key: format(value, ".12g") for key, value in row.items()})
    print(f"Verified both bounds for {len(fractions)} fractions.")
    for name in ("grid", "augmented"):
        print(name, "maximum absolute error", max(row[f"{name}_maxAbsError"] for row in rows))


if __name__ == "__main__":
    main()

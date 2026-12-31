"""Finite counterexample to a distribution-independent sample-size switch."""

from __future__ import annotations

import numpy as np
import sympy as sp

from src.common import RESULTS, write_json


def risk_switch(transfer_gain: float, variance: float):
    """For a known additive anchor and fixed linear transfer of unbiased estimates."""
    if variance <= 0 or not np.isfinite([transfer_gain, variance]).all():
        raise ValueError("Require finite gain and strictly positive variance")
    return variance / transfer_gain if transfer_gain > 0 else None


def example(grid, draws=50000, seed=2701):
    """One training law, multiple equally strong unseen responses. Positive loss gap favors additive."""
    m, c = sp.symbols("m c", positive=True)
    # E||b+noise-u||² - ||u||² for b=(1,0) and u=(c,sqrt(1-c²)).
    gap = sp.simplify((1-c)**2 + (1-c**2) + 1/m - 1)
    if sp.simplify(gap - (1/m + 1 - 2*c)) != 0:
        raise ArithmeticError("Threshold identity failed")

    rng = np.random.default_rng(seed)
    b = np.array([1., 0.])
    directions = {"aligned": 1., "partial": .55, "weak_alignment": .505,
                  "boundary": .5, "orthogonal": 0., "reversed": -1.}
    out = {}
    for key, cos in directions.items():
        out[key] = {"cosine": cos, "switch": risk_switch(2*cos-1, 1.), "curve": []}
    for size in grid:
        # Exact Gaussian training means. Every world receives the same draws.
        estimate = b + rng.normal(size=(draws, 2)) / np.sqrt(2 * size)
        for key, cos in directions.items():
            target = np.array([cos, np.sqrt(1-cos*cos)])
            loss = np.sum((estimate-target)**2, axis=1) - np.sum(target**2)
            se = float(loss.std(ddof=1)/np.sqrt(draws))
            predicted = 1/size + 1 - 2*cos
            if abs(loss.mean() - predicted) > 6*se:
                raise ArithmeticError("Simulation disagrees with direct loss")
            out[key]["curve"].append(dict(m=size, expected=predicted, simulated=loss.mean(), se=se))
    return dict(seed=seed, draws_per_size=draws, gap=str(gap), variance_trace=1.,
                direction_examples=out, units="expected squared error of correction minus additive")


def main():
    report = example([1, 2, 5, 10, 20, 50, 100, 200, 500, 1000])
    write_json(RESULTS / "module7_threshold.json", report)
    print("Module 7. Same training law, switch for each direction:",
          {k: v["switch"] for k, v in report["direction_examples"].items()})


if __name__ == "__main__":
    main()

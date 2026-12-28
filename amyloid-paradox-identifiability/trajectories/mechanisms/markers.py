"""Exploratory timing transfer from the PMDA Study 301 biomarker tables."""

import csv

import numpy as np

from models import HERE, PET, V, X, pet_kernels, rms


def inputs():
    with (HERE / "markers.csv").open(newline="") as src:
        for row in csv.DictReader(src):
            yield (
                row["marker"],
                row["table"],
                np.fromstring(row["months"], sep=" "),
                np.fromstring(row["placebo_minus_treated"], sep=" "),
            )


def screen():
    # Keep FDA week labels where possible. Month 13 falls between weeks 53 and 65.
    result = {}
    for name, _, months, values in inputs():
        knots = np.interp(months, V["month"], X)
        if name == "Amyloid PET":
            knots = np.r_[X[0], knots]
            values = np.r_[PET[1], values]
        # Unknown first interval. Vary time of reaching the first observed level.
        data = {}
        for onset in [1.0, 0.5, 0.1]:
            times = np.r_[0.0, knots]
            points = np.r_[0.0, values]
            if onset < 1:
                times = np.insert(times, 1, onset * knots[0])
                points = np.insert(points, 1, values[0])
            level, area, _ = pet_kernels(X, times, points)
            data[str(onset)] = {}
            for kind, f in [("level", level), ("integral", area)]:
                pred = V["gap"][-1] * f / f[-1]
                data[str(onset)][kind] = {
                    "anchored": pred,
                    "error_pre_endpoint": rms(pred[:-1] - V["gap"][:-1]),
                }
        result[name] = data
    return result

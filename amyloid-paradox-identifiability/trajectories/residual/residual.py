"""Quantify the mixture effect and its implications for the earlier clinical screen."""

import csv

import numpy as np

from bridge import ASSAYS, IDS, KEYS, OUT, matrix, ode, original, save, search


def remaining(a):
    c, y, b = [float(a[k]) for k in ("control", "amyloid", "with_antibody")]
    return (c - b) / (c - y)


HIGH = remaining(ASSAYS[1])


def assay_analysis():
    # Assume R=[1-b(1-rho)]**h. b weights the share of initial activity captured.
    # This is deliberately separate from the human simulation.
    low = remaining(ASSAYS[0])
    table = []
    for row in ASSAYS:
        r = remaining(row)
        table.append({**row, "remaining": r, "rescued": 1 - r})
    assumptions = {}
    for h in [0.5, 1, 1.5, 2]:
        ceil = HIGH ** (1 / h)
        cases = []
        for rho in [0, 0.10, 0.20, 0.30, 0.40, 0.50]:
            if rho <= ceil:
                cases.append(
                    {
                        "rho": rho,
                        "lower_bound_share": (1 - low ** (1 / h)) / (1 - rho),
                        "higher_bound_share": (1 - ceil) / (1 - rho),
                    }
                )
        assumptions[str(h)] = {"ceiling": ceil, "cases": cases}
    # Sensitivity only, two readings cannot identify three parameters. Fix the
    # Hill slope, infer the compatible maximum loss reduction, no concentration fit.
    occ = []
    for k in [0.5, 0.75, 1, 1.5, 2]:
        ratio = (1 - HIGH) / (1 - low)
        saturation = (10**k - ratio) / (10**k - 1)
        rho = 1 - (1 - HIGH) / saturation
        occ.append({"slope": k, "residual": rho, "high_capture": saturation})
    save(
        "assays.json",
        {"assays": table, "assumptions": assumptions, "occupancy_sensitivity": occ},
    )
    return table


def ratio_error(z):
    ratios = []
    for key, name in (
        ("S", "CSF neurogranin"),
        ("R", "Plasma p-tau181"),
        ("R", "CSF p-tau181"),
        ("L", "Medial temporal tau PET"),
        ("T", "Meta-temporal tau PET"),
    ):
        t, y = ode.MARKERS[name]
        denom = np.where(z[key][18] > 0, z[key][18], 1.0)
        err = ode.rms(z[key][t[:-1]] / denom - y[:-1, None] / y[-1], 0)
        ratios.append(np.where(z[key][18] > 0, err, 10.0))
    return ode.rms(np.stack(ratios), 0)


def basis(p):
    # For fixed kinetics every downstream contrast is affine in residual activity.
    return [
        [ode.run(p | {"rho": r}, start=s, end=end) for r in [0.0, 1.0]]
        for s, end in [(0, 60), (18, 36)]
    ]


def evaluate(base, rho, passing=None):
    z, d = [
        {
            key: u[key] + rho * (v[key] - u[key])
            for key in ["H", "M", "S", "R", "T", "IS", "IT", "L"]
        }
        for u, v in base
    ]
    keep = (ode.rms(z["M"][ode.TT] - ode.TARGET[:, None], 0) <= 0.05) & (
        z["H"][ode.TT] > 0
    ).all(axis=0)
    for k in ["S", "R", "T"]:
        keep &= z[k][18] > 0
    markers = ratio_error(z)
    results = {"eligible": int(keep.sum())}
    hits = []
    for name in KEYS:
        x = matrix(z, ode.ALL, name)
        lag = matrix(d, ode.ALL[:9], name)
        v = search.profile(x, lag, x[:, 5])
        clinical = (v["loo"] <= 0.05) & (v["extension"] <= 0.10) & keep
        marker = clinical & (markers <= 0.20)
        complete = marker & (v["switch_arms"] <= 0.06) & (v["switch_long"] <= 0.25)
        relaxed = (
            (v["loo"] <= 0.07)
            & (v["extension"] <= 0.15)
            & keep
            & (markers <= 0.25)
            & (v["switch_arms"] <= 0.06)
            & (v["switch_long"] <= 0.25)
        )
        hits.append(complete)
        results.update(
            {
                name + "_clinical": int(clinical.sum()),
                name + "_markers": int(marker.sum()),
                name + "_all": int(complete.sum()),
                name + "_relaxed": int(relaxed.sum()),
            }
        )
    if passing is not None:
        passing.append({k: np.flatnonzero(h) for k, h in zip(KEYS, hits)})
    joint = np.flatnonzero(hits[0] & hits[1])
    results.update(shared=len(joint), original_14=int(np.isin(joint, IDS).sum()))
    return results, joint


def scan():
    p = original(slice(None))
    # Limit memory to the states used by the original screens.
    base = basis(p)
    check, joint = evaluate(base, p["rho"])
    if not np.array_equal(joint, IDS):
        raise AssertionError("Previous model screen changed")
    rows = []
    passing = []
    for rho in sorted([*np.arange(21) / 20, HIGH]):
        counts, _ = evaluate(base, rho, passing)
        rows.append({"rho": rho, **counts})
    save("screen.json", {"reproduction": check, "sweep": rows})
    save("passing.json", passing)
    with (OUT / "screen.csv").open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    assay_analysis()
    scan()

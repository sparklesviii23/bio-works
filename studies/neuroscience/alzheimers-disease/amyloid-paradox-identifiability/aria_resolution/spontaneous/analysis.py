"""[INFERRED PHYSICAL BOUND] Sharp count constraints for spontaneous CAA-ri."""

import csv
from math import sqrt
from pathlib import Path

from scipy.stats import fisher_exact

HERE = Path(__file__).resolve().parent
BOUND = "[INFERRED PHYSICAL BOUND]"


def evidence():
    with (HERE / "evidence.csv").open(encoding="utf-8", newline="") as stream:
        rows = list(csv.DictReader(stream))
    ledger = {r["key"]: r for r in rows}
    assert len(rows) == len(ledger)
    return ledger


def totals(ledger, *keys):
    """Sum only disjoint groups using the identical outcome definition."""
    rows = [ledger[key] for key in keys]
    assert len({r["measure"] for r in rows}) == 1
    return tuple(sum(int(r[col]) for r in rows) for col in ("value", "denominator", "eligible"))


def overlap(n, *counts):
    """Bounds on the intersection size of features on the same n units."""
    if not counts or not all(0 <= k <= n for k in counts):
        raise ValueError("Counts outside cohort")
    return max(0, sum(counts) - (len(counts) - 1) * n), min(counts)


def prevalence_difference(first, second):
    """Observed risk difference and extrema under arbitrary missing outcomes."""
    a, n, N = first
    b, m, M = second
    return a / n - b / m, a / N - (b + M - m) / M, (a + N - n) / N - b / M


def effect_bounds(first, second):
    """No ignorability. Binary outcomes with missing data in either group."""
    a, n, N = first
    b, m, M = second
    return a / n - b / m, (a - b - (M - m) - N) / (N + M), (a + (N - n) + M - b) / (N + M)


def arm_interaction(ledger):
    """Excess absolute ARIA-E risks for homozygotes versus noncarriers."""
    diff = variance = 0
    for sign, key in [(1, "don2"), (-1, "placebo2"), (-1, "don0"), (1, "placebo0")]:
        n, N, _ = totals(ledger, key)
        p = n / N
        diff += sign * p
        variance += p * (1 - p) / N
    margin = 1.96 * sqrt(variance)
    return diff, diff - margin, diff + margin


def calculate():
    ledger = evidence()
    rows = []

    def result(key, bounds, kind, units, inputs, point="", fisher_p=""):
        lo, hi = bounds
        rows.append(
            dict(
                label=BOUND,
                key=key,
                estimate=point,
                low=lo,
                high=hi,
                type=kind,
                unit=units,
                two_sided_complete_case_fisher_p=fisher_p,
                inputs=inputs,
            )
        )

    for features in [
        ("clear", "vessel"),
        ("phago", "vessel"),
        ("clear", "cap"),
        ("vessel", "cap"),
        ("clear", "vessel", "cap"),
        ("phago", "vessel", "cap"),
    ]:
        keys = ["ri_" + k for k in features]
        margins = [totals(ledger, k) for k in keys]
        n = margins[0][1]
        assert all(m == t == n for _, m, t in margins)
        result(
            "overlap_" + "_".join(features),
            overlap(n, *(k for k, _, _ in margins)),
            "sharp intersection from published margins",
            "biopsies",
            " ".join(keys),
        )

    for features in [("clear", "vessel"), ("clear", "vessel", "cap")]:
        # Keep each control group separate so its marginals constrain its intersection.
        keys = []
        bounds = []
        for g in ("ri", "control1", "control2"):
            selected = [g + "_" + f for f in features]
            keys.extend(selected)
            counts = [totals(ledger, k) for k in selected]
            N = counts[0][2]
            assert all(t == N for _, _, t in counts)
            lo = overlap(N, *(k for k, _, _ in counts))[0]
            hi = overlap(N, *(k + N - n for k, n, _ in counts))[1]
            bounds.append((lo, hi, N))
        a, b, n = bounds[0]
        c = sum(lo for lo, _, _ in bounds[1:])
        d = sum(hi for _, hi, _ in bounds[1:])
        m = sum(size for _, _, size in bounds[1:])
        result(
            "gap_" + "_".join(features),
            (a / n - d / m, b / n - c / m),
            "intersection difference including unmeasured cases",
            "proportion difference",
            " ".join(keys),
        )

    for suffix in ["e44", "cap", "clear", "vessel", "phago", "throm"]:
        keys = [g + "_" + suffix for g in ["ri", "control1", "control2"]]
        group1, group2 = totals(ledger, keys[0]), totals(ledger, *keys[1:])
        a, n, _ = group1
        b, m, _ = group2
        test = fisher_exact([[a, n - a], [b, m - b]], alternative="two-sided")
        point, lo, hi = prevalence_difference(group1, group2)
        result(
            "difference_" + suffix,
            (lo, hi),
            "all completions of unmeasured cases",
            "proportion difference",
            " ".join(keys),
            point,
            test.pvalue,
        )

    for suffix in ["clinical", "mri"]:
        keys = ["given_" + suffix, "none_" + suffix]
        point, lo, hi = effect_bounds(*(totals(ledger, k) for k in keys))
        result(
            "improvement_" + suffix,
            (lo, hi),
            "causal envelope under consistency alone",
            "proportion difference",
            " ".join(keys),
            point,
        )

    point, lo, hi = arm_interaction(ledger)
    result(
        "don_interaction",
        (lo, hi),
        "approximate 95% plug-in Wald interval",
        "difference of absolute risk differences",
        "don2 placebo2 don0 placebo0",
        point,
    )
    return rows


if __name__ == "__main__":
    rows = calculate()
    with (HERE / "bounds.csv").open("w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0])
        writer.writeheader()
        writer.writerows(rows)
    print(BOUND, len(rows), "comparisons and bounds")
    if __package__:
        from .pathology_figure import render
    else:
        from pathology_figure import render

    render(HERE, evidence(), rows, totals)

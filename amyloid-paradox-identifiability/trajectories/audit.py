"""Local-only coverage audit of a normalized, approved longitudinal export."""

import argparse
import csv
import json
from collections import Counter, defaultdict
from itertools import product
from math import isfinite

FIELDS = ["study", "person", "arm", "day", "kind", "series", "value"]
KINDS = {"amyloid_pet", "tau_pet", "memory", "clinical"}


def audit(rows, window=180, span=365):
    """Two visits using the same measurement definitions, never borrowing across people."""
    if not (0 <= window < span):
        raise ValueError("Require 0 <= window < span")
    people, arms = {}, {}
    for i, row in enumerate(rows, 2):
        if set(row) != set(FIELDS) or not all((row[k] or "").strip() for k in FIELDS):
            raise ValueError(f"Bad or missing field at line {i}")
        study, pid, arm, rel, kind, series, value = (row[k].strip() for k in FIELDS)
        key = study, pid
        if arms.setdefault(key, arm) != arm:
            raise ValueError(f"Inconsistent arm at line {i}")
        if kind not in KINDS or not isfinite(float(value)):
            raise ValueError(f"Invalid observation at line {i}")
        days = people.setdefault(key, defaultdict(lambda: defaultdict(set)))[kind][
            series
        ]
        day = int(rel)
        if day in days:
            raise ValueError(f"Duplicate series/day at line {i}")
        days.add(day)

    def repeated(days):
        return max(days) - min(days) >= span

    def aligned(tracks):
        # A scan can belong to several candidate windows, but only two distinct
        # triples, >= span days apart on every measure, can qualify.
        visits = [v for v in product(*tracks) if max(v) - min(v) <= window]
        return any(
            all(b - a >= span for a, b in zip(v1, v2)) for v1 in visits for v2 in visits
        )

    counts = defaultdict(Counter)
    for (study, pid), obs in people.items():
        stats = counts[(study, arms[study, pid])]
        stats["people_with_any_observation"] += 1
        for kind in sorted(KINDS):
            stats[kind + "_repeated"] += any(repeated(d) for d in obs[kind].values())
        for end in ("memory", "clinical"):
            options = [
                [days for days in obs[k].values() if repeated(days)]
                for k in ("amyloid_pet", "tau_pet", end)
            ]
            stats[end + "_three_repeated"] += all(options)
            stats[end + "_two_aligned_triples"] += any(
                aligned(c) for c in product(*options)
            )
    return {
        "window_days": window,
        "min_span_days": span,
        "groups": [
            {"study": st, "arm": arm, **c} for (st, arm), c in sorted(counts.items())
        ],
    }


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("file")
    cli.add_argument("--window", type=int, default=180)
    cli.add_argument("--span", type=int, default=365)
    args = cli.parse_args()
    with open(args.file, encoding="utf-8-sig", newline="") as stream:
        reader = csv.DictReader(stream)
        if reader.fieldnames != FIELDS:
            cli.error("Required columns in order: " + ",".join(FIELDS))
        print(json.dumps(audit(reader, args.window, args.span), indent=2))

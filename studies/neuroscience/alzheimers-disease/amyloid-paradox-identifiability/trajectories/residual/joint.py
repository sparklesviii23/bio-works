"""Recheck the transfer for models passing the screen at each fixed activity."""

import json

import numpy as np

from bridge import KEYS, OUT, original, save, weights
from dynamics import comparison, stats, study201


def run():
    screen = json.loads((OUT / "screen.json").read_text())
    ids = json.loads((OUT / "passing.json").read_text())
    rows = []
    for row, passing in zip(screen["sweep"], ids, strict=True):
        rho = row["rho"]
        # Bring every accepted kinetic setting into phase 2 at that same rho.
        union = np.union1d(passing["A"], passing["B"]).astype(int)
        if not len(union):
            continue
        p = original(union) | {"rho": rho}
        case = study201(p, weights(p), wash=158)
        result = {"rho": rho}
        common = set(passing["A"]) & set(passing["B"])
        shared = np.isin(union, sorted(common))
        for name in KEYS:
            take = np.isin(union, passing[name])
            assert take.sum() == row[name + "_all"]
            if take.any():
                result[name] = {
                    metric: stats(case[name][metric][take])
                    for metric in ("anchor_error", "raw_error")
                }
        assert shared.sum() == row["shared"]
        if common:
            paired = {
                name: {k: v[shared] for k, v in case[name].items()} for name in KEYS
            }
            result["shared_n"] = len(common)
            result["paired"] = {
                m: comparison(paired, m) for m in ["anchor_error", "raw_error"]
            }
        rows.append(result)
    save("joint.json", rows)


if __name__ == "__main__":
    run()

"""Follow-up after inspecting the main panel. Local prediction and strength controls on fresh seeds."""

import json

import numpy as np

from circuit import A, B, Circuit, matrix, predict
from restoration_study import OUT, pair, summary

GAINS = [0, 0.125, 0.25, 0.5, 1.0, 2.0]
REPEATS = 128


def two_step(survive, observed, load):
    # Average products through surviving common neighbors, shrunk for low sample counts.
    m = matrix(survive)
    w = matrix(np.where(survive, observed, 0.0))
    return ((w @ w) / (m @ m + load - 1))[A, B]


def run():
    output = {}
    for loss in [25, 50, 60, 75, 90]:
        rows = {k: [] for k in ("global", "local", "blind")}
        quality = {k: [] for k in rows}
        for seed in range(71000, 71000 + REPEATS):
            c = Circuit(seed).lesion(loss / 100)
            idx, _ = c.fill(None)
            for k, fn in [("local", two_step), ("global", predict), ("blind", None)]:
                est = fn(c.survive, c.observed, c.load) if fn else c.blind
                q = est[idx]
                true = c.signal[idx]
                quality[k].append(
                    [
                        np.mean(q != 0),
                        np.sqrt(np.mean(q * q)),
                        (q @ true) / (np.linalg.norm(q) * np.linalg.norm(true)),
                    ]
                )
                scores = []
                for gain in GAINS:
                    w = c.observed.copy()
                    w[idx] = gain * q
                    scores.append(c.probe.test(matrix(w)).mean())
                rows[k].append(scores)
        output[loss] = {}
        for k, r in rows.items():
            vals = np.array(r).T
            output[loss][k] = {
                "quality": np.mean(quality[k], axis=0).tolist(),
                "gain": [
                    {"accuracy": summary(x), "change": pair(x, vals[0])} for x in vals
                ],
            }
    (OUT / "local.json").write_text(
        json.dumps(
            {"gains": GAINS, "n": REPEATS, "results": output}, indent=2, allow_nan=False
        )
        + "\n"
    )


if __name__ == "__main__":
    run()

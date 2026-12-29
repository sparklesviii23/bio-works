"""Which part of the bound activity effect actually depends on a synapse to tau link?"""

import numpy as np

from bridge import KEYS, ode, original, save, weights
from dynamics import hitting, readout, stats


def perturb(p, w, change, dt=1 / 16):
    adjusted = p | change
    low, high = [
        ode.run(adjusted | {"rho": r}, end=18, dt=dt, save_every=dt) for r in [0, 0.10]
    ]
    row = {}
    for k in ["S", "R", "L", "D"]:
        loss = low[k] - high[k]
        time = low["time"]
        if np.all(loss[-1] > 0):
            mid = stats(hitting(time, loss, 0.5))
        else:
            assert np.all(loss == 0)
            mid = None
        row[k] = {
            "t50": mid,
            "loss": stats(loss[-1]),
            "proportion": stats(loss[-1] / low[k][-1]),
        }
    for k in KEYS:
        row[k] = stats(readout(low, w[k], k)[-1] - readout(high, w[k], k)[-1])
    return row


def main():
    p = original()
    w = weights(p)
    variants = {
        "original": {},
        "no_synaptic_drive": {"syn_drive": 0.0},
        "no_feedback": {"feedback": 0.0},
        "fast_transfer": {"ht": p["ht"] / 2},
        "slow_transfer": {"ht": p["ht"] * 2},
    }
    save("coupling.json", {k: perturb(p, w, v) for k, v in variants.items()})


if __name__ == "__main__":
    main()

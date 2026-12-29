"""Model uncertainty checks. No extra clinical visit is used to tune exposure rates."""

import json

import numpy as np

from bridge import KEYS, OBS, OUT, SE, ode, original, save
from dynamics import lag, stats


def run():
    # Earlier sampling frame for the calibrated kinetics, without using PET,
    # clinical score or extension screening. Contrasts only, not disease ages.
    x = np.genfromtxt(
        OUT.parent.parent / "dual/results/screen.csv", delimiter=",", names=True
    )
    mask = x["eligible"] == 1
    # Compute timing in subsets to cap peak memory.
    pools = {}
    for ids in np.array_split(np.flatnonzero(mask), 7):
        a = lag(original(ids), dt=1 / 8)
        for k, r in a.items():
            for j in ("t50", "pulse_peak"):
                pools.setdefault(k + "_" + j, []).append(r[j])
    times = {}
    for k, ls in pools.items():
        v = np.concatenate(ls)
        times[k] = {
            "p05_median_p95": np.percentile(v, [5, 50, 95]),
            "boundary_peak": int((v >= 24).sum()),
        }
    # Check whether a model's off-course agreement beats a constant gap.
    phases = json.loads((OUT / "phase2.json").read_text())
    bench = ode.rms(OBS[1:] - OBS[0])
    rows = {}
    for k in ["24_36", "24_158", "24_923"]:
        q = phases["cases"][k]
        info = {}
        for name in KEYS:
            e = np.array(q[name]["anchor_error"])
            info[name] = {"beats_constant": int((e < bench).sum()), "range": stats(e)}
        rows[k] = info
    # The simulation's biology is identical for the paired models. Only the
    # downstream conversion changes. If an observed contrast had known SE and
    # fixed Gaussian predictions, plug-in equal-prior decision accuracy is
    # Phi(|A-B| / (2*SE)). This is an oracle upper benchmark, not trial power.
    from scipy.special import ndtr

    oracle = {}
    for case in ["24_36", "24_158", "24_923"]:
        q = phases["cases"][case]
        sep = np.abs(np.array(q["A"]["anchored"]) - q["B"]["anchored"])
        oracle[case] = {
            "median_abs_separation": np.median(sep, axis=0),
            "illustrative_accuracy": np.median(ndtr(sep / (2 * SE)), axis=0),
        }
    save(
        "challenges.json",
        {
            "wider_n": mask.sum(),
            "times": times,
            "constant_rmse": bench,
            "vs_constant": rows,
            "oracle": oracle,
        },
    )


if __name__ == "__main__":
    run()

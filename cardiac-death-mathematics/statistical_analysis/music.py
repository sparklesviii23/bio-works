"""Public MUSIC 1.0.1. No participant-level output or local cache."""

import csv
import hashlib
import io
import itertools
import json
import os
import subprocess
from functools import lru_cache
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
BASE = "https://physionet.org/files/music-sudden-cardiac-death/1.0.1/"
HASH = "dae6975035fbc38e36bb57305021b31205f62e4e7af4b213cceeb781367fdd45"
HORIZONS = (365.25, 1095.75)
SEED = 20261227
B = 2000


@lru_cache(maxsize=1)
def load():
    src = os.environ.get("MUSIC_CSV")
    raw = (
        Path(src).read_bytes()
        if src
        else subprocess.check_output(
            [
                "curl",
                "-fsSL",
                "--retry",
                "3",
                "--max-time",
                "90",
                BASE + "subject-info.csv",
            ]
        )
    )
    if hashlib.sha256(raw).hexdigest() != HASH:
        raise ValueError("MUSIC input does not match PhysioNet v1.0.1 SHA256SUMS.txt")
    h, *data = csv.reader(io.StringIO(raw.decode("latin1")), delimiter=";")
    if not (
        len(data) == len(set(row[0] for row in data)) == 992
        and all(len(row) == len(h) and row[0] for row in data)
    ):
        raise ValueError("Bad rows or duplicate person")
    if [h[i] for i in [1, 3, 4, 19, 51]] != [
        "Follow-up period from enrollment (days)",
        "Exit of the study",
        "Cause of death",
        "Prior implantable device",
        "LVEF (%)",
    ]:
        raise ValueError("Schema mismatch")
    capped = [(int(r[1]), int(r[2])) for r in data]
    if not all(min(t, 1460) == z for t, z in capped):
        raise ValueError("Follow-up disagreement beyond simple cap")
    rows = []
    for row in data:
        time, exit_code, cause, device, ef, age, sex = (
            90 if i == 5 and row[i] == ">89" else int(row[i] or 0)
            for i in (1, 3, 4, 19, 51, 5, 6)
        )
        if not (
            time > 0
            and exit_code in range(4)
            and cause in (0, 1, 3, 6, 7)
            and (exit_code == 3) == (cause != 0)
            and (not row[51] or 0 < ef <= 100)
            and device in (0, 1, 2, 3, 4, 5, 6, 8)
            and sex in (0, 1)
            and age > 0
        ):
            raise ValueError("Invalid code or inconsistent exit")
        # 0 administrative, 1 SCD, 2 other death, 3 transplant, 4 loss
        kind = {0: 0, 1: 4, 2: 3, 3: 1 if cause == 3 else 2}[exit_code]
        rows.append((time, kind, ef, device, age, sex, cause))
    a = np.array(rows)
    if sum(not row[3] for row in data) != 695 or sum(a[:, 1] == 0) != 695:
        raise ValueError("Recheck survivor coding")
    a.setflags(write=False)
    return a


def aj(t, k, h):
    """Return all three competing CIFs at h. Tied event increments use Y just prior."""
    if (
        len(t) == 0
        or len(t) != len(k)
        or np.any(t < 0)
        or not np.isin(k, [0, 1, 2, 3, 4]).all()
    ):
        raise ValueError("Bad risk set")
    if max(t) < h and np.any((t == max(t)) & np.isin(k, [0, 4])):
        raise ValueError("No support")
    u, g, n = np.unique(t, return_inverse=True, return_counts=True)
    y = n[::-1].cumsum()[::-1]
    d = np.array(
        [np.bincount(g, weights=(k == j), minlength=len(u)) for j in (1, 2, 3)]
    )
    surv = np.r_[1, np.cumprod(1 - d.sum(axis=0) / y)[:-1]]
    return ((d / y) * surv * (u <= h)).sum(axis=1)


def calc(a, h, cut=35):
    t, k, ef = a[:, :3].T
    H = ef <= cut
    p = H.mean()
    hi = aj(t[H], k[H], h)[0]
    lo = aj(t[~H], k[~H], h)[0]
    combined = p * hi + (1 - p) * lo
    if not hi * lo:
        raise ValueError("Zero risk, cannot compute all contrasts")
    s = (1 - p) * lo / combined
    equal = lo / (hi + lo)
    return dict(
        prevalence_H=p,
        H=hi,
        L=lo,
        ratio_H_L=hi / lo,
        difference_H_L=hi - lo,
        combined=combined,
        share_L=s,
        share_equal=equal,
        composition_delta=s - equal,
        prevalence_tie=equal,
    )


def summary(a, h):
    t, k = a[:, :2].T
    scd, other, tx = aj(t, k, h)
    events = [int(sum((k == i) & (t <= h))) for i in range(5)]
    return dict(
        n=len(a),
        risk_before=int(sum(t >= h)),
        admin=events[0],
        scd=events[1],
        other_death=events[2],
        transplant=events[3],
        lost=events[4],
        CIF_scd=scd,
        CIF_other_death=other,
        CIF_transplant=tx,
        unrestricted_risk=[
            events[1] / len(a),
            (events[1] + events[0] + events[4]) / len(a),
        ],
    )


def split(a):
    high = a[:, 2] <= 35
    return {
        "H": a[high],
        "L": a[~high],
        "36_49": a[(~high) & (a[:, 2] < 50)],
        "ge50": a[a[:, 2] >= 50],
    }


def orders(m12, m36):
    # From a balanced 12-month reference to the empirical mix at 36 months.
    c1 = m12["composition_delta"]
    c2 = m36["composition_delta"]
    d = m36["share_L"] - m12["share_equal"]
    return dict(
        total=d,
        composition_first=c1,
        risk_second=d - c1,
        risk_first=d - c2,
        composition_second=c2,
        composition_average=(c1 + c2) / 2,
        risk_average=d - (c1 + c2) / 2,
    )


def run():
    data = load()
    t, k, ef, dev, age, sex, cause = data.T
    a = data[ef > 0]
    flow = dict(
        people=len(data),
        missing_EF=int(sum(ef == 0)),
        analysed=len(a),
        age_range=[int(min(age)), ">89" if max(age) == 90 else int(max(age))],
        men=int(sum(sex)),
        prior_ICD=int(sum(dev == 5)),
        device_unknown=int(sum(dev == 6)),
        days_median=float(np.median(t)),
        days_max=int(max(t)),
        days_over_1460=int(sum(t > 1460)),
        ef_35=int(sum(ef == 35)),
        scd=int(sum(k == 1)),
        pump_death=int(sum(cause >= 6)),
        noncardiac=int(sum(cause == 1)),
        lost=int(sum(k == 4)),
        transplant=int(sum(k == 3)),
        survivors=int(sum(k == 0)),
        no_prior_device=int(sum(dev == 0)),
        no_device_with_ef=int(sum((dev == 0) & (ef > 0))),
    )
    points = [calc(a, h) for h in HORIZONS]
    rng = np.random.default_rng(SEED)
    boot = [[], [], []]
    for _ in range(B):
        sample = a[rng.integers(len(a), size=len(a))]
        first, last = [calc(sample, h) for h in HORIZONS]
        for values, x in zip(boot, [first, last, orders(first, last)]):
            values.append(x)

    def interval(point, sims):
        return {
            key: [value, *np.percentile([s[key] for s in sims], [2.5, 97.5]).tolist()]
            for key, value in point.items()
        }

    out = dict(
        study="MUSIC 1.0.1",
        doi="10.13026/z3m7-rf58",
        sha256=HASH,
        kind="public human participant analysis",
        flow=flow,
        bootstrap=dict(B=B, seed=SEED, format="point, lower, upper percentile 95%"),
        decomposition=interval(orders(*points), boot[2]),
    )
    for i, (label, h) in enumerate(zip(["12m", "36m"], HORIZONS)):
        groups = {name: summary(x, h) for name, x in split(a).items()}
        H, L = [groups[z] for z in ("H", "L")]
        l, u = L["scd"], L["scd"] + L["lost"] + L["admin"]
        x, y = H["scd"], H["scd"] + H["lost"] + H["admin"]
        b = a.copy()
        b[b[:, 1] == 3, 1] = 0
        shares = []
        for assign in itertools.product((35, 36), repeat=flow["missing_EF"]):
            complete = data.copy()
            complete[ef == 0, 2] = assign
            shares.append(calc(complete, h)["share_L"])
        out[label] = dict(
            days=h,
            groups=groups,
            bootstrap=interval(points[i], boot[i]),
            no_prior_device=calc(a[a[:, 3] == 0], h),
            transplant_censored=calc(b, h),
            threshold={str(cut): calc(a, h, cut) for cut in (30, 34, 40)},
            missing_ef_extremes=[min(shares), max(shares)],
            unrestricted_censor_share=[l / (l + y), u / (u + x)],
        )
    out["full_followup"] = {
        key: {
            "n": len(x),
            "scd": int(sum(x[:, 1] == 1)),
            "other_death": int(sum(x[:, 1] == 2)),
            "transplants": int(sum(x[:, 1] == 3)),
            "lost": int(sum(x[:, 1] == 4)),
            "median_days": float(np.median(x[:, 0])),
        }
        for key, x in split(a).items()
    }
    (HERE / "music.json").write_text(json.dumps(out, indent=2, allow_nan=False) + "\n")
    print(flow)
    for h in ["12m", "36m"]:
        print(h, out[h]["bootstrap"])
    return out


if __name__ == "__main__":
    run()

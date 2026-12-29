"""Exploratory group contrasts. All times in months. No patient-level inference."""

import csv
from pathlib import Path

import numpy as np
from scipy.optimize import least_squares

HERE = Path(__file__).resolve().parent
OLD = HERE.parent / "mechanisms"


def read(file):
    return np.genfromtxt(
        file, names=True, delimiter=",", encoding="utf-8", usecols=None
    )


V = read(OLD / "visits.csv")
FU = np.genfromtxt(HERE / "followup.csv", names=True, delimiter=",", usecols=(0, 1, 2))
SOL = read(HERE / "soluble.csv")
with (OLD / "markers.csv").open() as f:
    MARKERS = {
        row["marker"]: (
            np.fromstring(row["months"], sep=" ", dtype=int),
            np.fromstring(row["placebo_minus_treated"], sep=" "),
        )
        for row in csv.DictReader(f)
    }

CORE = V["month"].astype(int)
ALL = np.r_[CORE, FU["month"].astype(int)]
EXT = FU["month"][:3].astype(int)
OBS = FU["delayed"][:3] - FU["early"][:3]
TT = SOL["month"].astype(int)
TARGET = 1 + SOL["treated_percent"] / 100
PT = 1 + SOL["placebo_percent"] / 100
PET_T = np.r_[3, MARKERS["Amyloid PET"][0]]
PET = np.r_[21.2, MARKERS["Amyloid PET"][1]]
CAP, KP = least_squares(
    lambda v: v[0] * (-np.expm1(-v[1] * PET_T)) - PET, [65, 0.13], bounds=(0, np.inf)
).x
SLOPE = (PT[-1] - 1) / 18
# Illustrative constants, not human biochemical rate estimates.
BASE = {
    "rf": 0.5,
    "rc": 0.5,
    "capture": 1.5,
    "release": 0.1,
    "eta": 1.0,
    "rho": 0.1,
    "hs": 0.75,
    "hr": 3.0,
    "ht": 9.0,
    "plaque": 0.5,
    "growth": 0.0,
    "feedback": 0.0,
    "after": 0.0,
    "wash": 36.0,
    "link": 1.0,
    "kp": KP,
}
DT = 1 / 8
STATE = ("P", "F", "C", "S", "R", "L", "D", "IS", "IT")
LOG2 = np.log(2.0)


def control(t, p):
    return 1 + SLOPE * (np.minimum(t, 18) + p["after"] * np.maximum(0, t - 18))


def rhs(t, z, on, p):
    """P is fraction of accessible plaque removed. S,R,L,D are reductions vs untreated."""
    P, F, C, S, R, L, D, _, _ = z
    U = control(t, p)
    dep = p["kp"] * on * (1 - P)
    restore = (1 - on) * P * LOG2 / p["wash"]
    transfer = on * p["capture"] * F - p["release"] * C
    mobil = p["m"] * dep
    # F receives dU/dt through an exact drift increment in step().
    f = p["rf"] * (U - F) - transfer + (1 - p["eta"]) * mobil
    c = transfer - p["rc"] * C + p["eta"] * mobil
    T = (L + D) / 2
    benefit = p["link"] * (U - F - p["rho"] * C)
    syn = LOG2 / p["hs"] * (benefit + p["feedback"] * T - S)
    ptau = (
        LOG2
        / p["hr"]
        * (
            (1 - p["plaque"]) * S * p.get("syn_drive", 1.0)
            + p["plaque"] * P * p.get("plaque_drive", 1.0)
            - R
        )
    )
    local = (p.get("tau_entry", 1.0) * R + p["growth"] * L) / 18
    distal = LOG2 / p["ht"] * (L - D) + p["growth"] * D / 18
    return np.stack((dep - restore, f, c, syn, ptau, local, distal, S / 18, T / 18))


def step(t, z, on, p, dt):
    # The control curve is linear inside each step, with its kink on a step boundary.
    drift = control(t + dt, p) - control(t, p)

    def inc(time, values):
        k = rhs(time, values, on, p) * dt
        k[1] += drift
        return k

    a = inc(t, z)
    b = inc(t + dt / 2, z + a / 2)
    c = inc(t + dt / 2, z + b / 2)
    d = inc(t + dt, z + c)
    return z + (a + 2 * b + 2 * c + d) / 6


def run(p, start=0, stop=99, end=60, dt=DT, save_every=1):
    """Return each stored time by parameter draw. All switch times are step boundaries."""
    for x in [start, stop, end, save_every, 18]:
        if not np.isclose(x / dt, round(x / dt)):
            raise ValueError("Switch or sample off grid")
    n = max(np.size(v) for v in p.values())
    z = np.zeros((len(STATE), n))
    z[1] = 1.0
    values = [z]
    for i in range(round(end / dt)):
        t = i * dt
        z = step(t, z, int(start <= t < stop), p, dt)
        if (i + 1) % round(save_every / dt) == 0:
            values.append(z)
    data = dict(zip(STATE, np.stack(values, axis=1)))
    data["time"] = np.arange(len(values)) * save_every
    data["U"] = control(data["time"][:, None], p) + np.zeros(n)
    data["M"] = data["F"] + data["C"]
    data["H"] = data["U"] - data["F"] - p["rho"] * data["C"]
    data["T"] = (data["L"] + data["D"]) / 2
    return data


def calibrate(p):
    """The ODE is affine in the source multiplier. Project onto its nonnegative ray."""
    base = run(dict(p, m=0.0), end=18)["M"][TT]
    unit = run(dict(p, m=1.0), end=18)["M"][TT] - base
    m = np.maximum(
        0, np.sum(unit * (TARGET[:, None] - base), axis=0) / np.sum(unit * unit, axis=0)
    )
    return dict(p, m=float(m[0]) if m.size == 1 else m)


def single(p, **kwargs):
    return {k: v.ravel() for k, v in run(p, **kwargs).items()}


def design(z):
    return np.stack([z[k] for k in ("S", "IS", "IT")], axis=-1)


def rms(x, axis=None):
    return np.sqrt(np.mean(np.square(x), axis=axis))

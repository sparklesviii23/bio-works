"""Lecanemab exposure and finite-capacity binding. Time in days unless marked."""

from dataclasses import dataclass
from functools import lru_cache

import numpy as np
from scipy.linalg import expm
from scipy.optimize import brentq

END = 79 * 7
DAY6 = 27 * 7
MW = 150_000.0  # g/mol
# Majid Table 1, reference Process A. Serum concentrations in mg/L = µg/mL.
CL, V1, V2, Q = 0.0154, 3.24, 2.00, 0.00718  # clearance and exchange in L/hour
GAMMA = 1 - np.sqrt(0.5)  # two-stage, stiffly accurate SDIRK
KF = 0.053 * 24  # human soluble Aβ42 fractional clearance proxy, per day


@dataclass(frozen=True)
class Assay:
    label: str
    on: float  # /M/s
    off: float  # /s
    pg_ml: float  # baseline immunoreactivity
    mass: float  # g/mol, hypothetical particle, one accessible unit
    pf: bool

    @property
    def kd(self):
        return 1e9 * self.off / self.on  # nM, ratio of the two rate constants


TARGETS = {
    "small": Assay("Small protofibril", 5.3e5, 4.5e-4, 0.110, 100000, True),
    "large": Assay("Large protofibril", 7.6e5, 1.1e-4, 0.110, 500000, True),
    "dimer": Assay("Stabilized Aβ40 dimer", 2.28e6, 3.25e-3, 1.52, 8660, False),
}
# PMDA equilibrium-only measurements. Borrowing kon is an explicit scenario.
for name, label, kd, size in [
    ("low", "Aβ42 dimer–trimer", 270.0, 2.5),
    ("mid", "Aβ42 hexamer–octamer", 67.3, 7),
    ("high", "Aβ42 octamer–dodecamer", 29.1, 10),
]:
    TARGETS[name] = Assay(label, 5.3e5, kd * 5.3e-4, 1.52, 4514 * size, False)


@dataclass(frozen=True)
class Case:
    target: str = "small"
    access: float = 1.0  # site equilibrium input relative to CSF proxy
    source: str = "replay"  # equal-clearance total CSF scenario, PF only
    load: float = 1.0  # multiplier on assay-equivalent binding sites
    clearance: float = KF  # free antigen, /day
    ratio: float = 1.0  # bound/free clearance rate
    on_scale: float = 1.0  # multiply both rates at fixed KD

    def __post_init__(self):
        if self.source not in ("replay", "common", "early", "late"):
            raise ValueError("unknown source trajectory")
        if self.source != "common" and not TARGETS[self.target].pf:
            raise ValueError("CSF PF trends cannot be assigned to other oligomers")
        if (
            min(self.access, self.ratio) < 0
            or min(self.load, self.clearance, self.on_scale) <= 0
        ):
            raise ValueError("invalid physical parameter")


def _matrix(half, gain):
    """State: central mg, peripheral mg, predicted CSF ng/mL, infusion mg/h."""
    k = np.log(2) / (24 * half)
    return np.array(
        [
            [-(CL + Q) / V1, Q / V2, 0.0, 1.0],
            [Q / V1, -Q / V2, 0.0, 0.0],
            [k * gain * 1000 / V1, 0.0, -k, 0.0],
            [0.0, 0.0, 0.0, 0.0],
        ]
    )


def phase1(half, gain):
    """Study 101 mean sampling times. No infusion after the last scheduled dose."""
    matrix = _matrix(half, gain)
    infusion = expm(matrix)

    def sample(mgkg, n, interval, hours):
        vec = np.zeros(4)
        between = expm(matrix * (interval * 24 - 1))
        for i in range(n):
            vec[3] = 72 * mgkg
            vec = infusion @ vec
            vec[3] = 0
            vec = (between if i < n - 1 else expm(matrix * (hours - 1))) @ vec
        return [vec[0] / V1, vec[2]]

    return np.array(
        [
            sample(10, 7, 14, 24),
            sample(10, 7, 14, 336),
            sample(15, 1, 28, 24),
            sample(3, 4, 28, 24),
        ]
    )


@lru_cache
def calibration():
    """Solve two MAD4 constraints with two free quantities. Check other doses separately."""

    def residual(half):
        y1, y14 = phase1(half, 0.001)[:2, 1]
        return y1 / y14 - 263 / 116

    half = brentq(residual, 0.1, 8)
    return half, 0.001 * 263 / phase1(half, 0.001)[0, 1]


def exposure(steps=24, half=None, gain=None, until=END):
    """Exact linear propagator including the 1-hour infusion and interior SDIRK nodes."""
    if steps % 24 or steps < 24:
        raise ValueError("use an integer number of steps per hour")
    h0, r0 = calibration()
    half = half if half is not None else h0
    gain = gain if gain is not None else r0
    mat = _matrix(half, gain)
    move = expm(24 / steps * mat)
    inner = expm(GAMMA * 24 / steps * mat)[0]
    t = np.arange(until * steps + 1) / steps
    vec = np.zeros((len(t), 4))
    internal = np.zeros(len(t) - 1)
    for i in range(len(t) - 1):
        vec[i, 3] = 720.0 if i % (14 * steps) < steps // 24 else 0.0
        internal[i] = inner @ vec[i]
        vec[i + 1] = move @ vec[i]
    serum = vec[:, 0] / V1
    # mg/L times 10^6 / MW gives nM. ng/mL times 10^3 / MW gives nM.
    return {
        "days": t,
        "serum": serum,
        "csf": vec[:, 2] * 1e3 / MW,
        "half": half,
        "gain": gain,
        "input1": internal / V1 * gain * 1e6 / MW,
        "input2": serum[1:] * gain * 1e6 / MW,
    }


def trends(days):
    """Placebo PF (U), and reference total drives, relative to each arm at baseline."""
    u = np.interp(days, [0, 371, END], [1.0, 1.19, 1.29])
    return {
        "u": u,
        "flat": np.ones_like(days),
        "common": u,
        "replay": u + np.interp(days, [0, 371, END], [0.0, 0.4, 0.16]),
        "early": u + np.interp(days, [0, 91, 371, END], [0.0, 0.4, 0.4, 0.16]),
        "late": u + np.interp(days, [0, DAY6, 371, END], [0.0, 0.0, 0.4, 0.16]),
    }


def binding(pk, cases):
    """Run independent alternatives in parallel. F, C are in multiples of baseline."""
    t = pk["days"]
    dt = t[1]
    h = GAMMA * dt
    speed = np.log(2) / pk["half"]
    targets = [TARGETS[c.target] for c in cases]
    sites = np.array([a.pg_ml / a.mass * c.load for c, a in zip(cases, targets)])
    ka = np.array([a.on * 86400e-9 * c.on_scale for c, a in zip(cases, targets)])
    kd = np.array([a.off * 86400 * c.on_scale for c, a in zip(cases, targets)])
    kf = np.array([c.clearance for c in cases])
    kc = kf * np.array([c.ratio for c in cases])
    access = np.array([c.access for c in cases])
    curves = trends(t)
    keys = [c.source if a.pf else "flat" for c, a in zip(cases, targets)]
    ref = np.column_stack([curves[key] for key in keys])
    base = np.column_stack([curves["u" if a.pf else "flat"] for a in targets])
    slope = np.diff(ref, axis=0) / dt
    if np.min(slope + kf * np.minimum(ref[:-1], ref[1:])) < 0:
        raise ValueError("source ramp requires negative production")
    # Backward stage eliminates D,F by adding their respective balances to C's.
    # D=a-v*C, F=b-w*C. Use the smaller root without subtractive cancellation.
    v = sites * (1 + h * kc) / (1 + h * speed)
    w = (1 + h * kc) / (1 + h * kf)

    def stage(previous, drug_in, antigen_in):
        d, f, c = previous
        a = (d + h * speed * access * drug_in + sites * c) / (1 + h * speed)
        b = (f + h * antigen_in + c) / (1 + h * kf)
        lin = 1 + h * (kd + kc) + h * ka * (a * w + b * v)
        rhs = c + h * ka * a * b
        complex_ = 2 * rhs / (lin + np.sqrt(lin**2 - 4 * h * ka * v * w * rhs))
        return np.array([a - v * complex_, b - w * complex_, complex_])

    y = np.zeros((len(t), 3, len(cases)))
    y[0, 1] = 1.0
    for i in range(len(t) - 1):
        first = stage(y[i], pk["input1"][i], slope[i] + kf * (ref[i] + h * slope[i]))
        pred = y[i] + ((1 - GAMMA) / GAMMA) * (first - y[i])
        y[i + 1] = stage(pred, pk["input2"][i], slope[i] + kf * ref[i + 1])
    if not np.all(np.isfinite(y)) or np.min(y) < -1e-9:
        raise ArithmeticError("nonphysical state, refine time grid")
    return {
        "drug": y[:, 0],
        "free": y[:, 1],
        "bound": y[:, 2],
        "untreated": base,
        "sites": sites,
    }

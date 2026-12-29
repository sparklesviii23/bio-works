"""Exploratory binding and washout model. Trial summaries are never patient records."""

import csv
from dataclasses import dataclass
from pathlib import Path

import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import least_squares

HERE = Path(__file__).resolve().parent


def read_rows(path):
    with (HERE / path).open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


PF = read_rows("../dual/soluble.csv")
PET = next(
    r for r in read_rows("../mechanisms/markers.csv") if r["marker"] == "Amyloid PET"
)
PET_TIME = np.fromstring(PET["months"], sep=" ")
PET_CL = np.fromstring(PET["placebo_minus_treated"], sep=" ")
VISITS = np.array([int(r["month"]) for r in PF])
PLACEBO = 1 + np.array([float(r["placebo_percent"]) for r in PF]) / 100
DRUG = 1 + np.array([float(r["treated_percent"]) for r in PF]) / 100


def plaque_fit(times=PET_TIME, contrast=PET_CL):
    """Two descriptive parameters of a PET contrast, not plaque mass."""
    fit = least_squares(
        lambda x: x[0] * (-np.expm1(-times * x[1])) - contrast,
        [65, 0.13],
        bounds=(0, np.inf),
        gtol=1e-12,
        xtol=1e-13,
    )
    if not fit.success:
        raise ArithmeticError(fit.message)
    return tuple(fit.x)


CAP, KP = plaque_fit()


def activity_ratio(r, bound, eta, recovery=1.0, scale=1.0):
    """Single-class effect ratio given measured signal ratio and recovery of bound units."""
    if not (0 <= bound <= 1 and eta >= 0 and recovery > 0 and r > 0 and scale > 0):
        raise ValueError(
            "Check fraction, residual activity, recovery and positive ratios"
        )
    return scale * r * (1 - (1 - eta) * bound) / (1 + (recovery - 1) * bound)


def min_duration(b, c, s, eta=0.0):
    """Strictly exceed pretreatment activity after this many free lifetimes, or never."""
    if min(b, c, s) < 0 or not 0 <= eta <= 1:
        raise ValueError("Bad pulse parameters")
    u = (1 + eta * b) / (1 + b)
    v = (1 + eta * b) * s / (1 + c * b)
    if v <= 1 + 8 * np.finfo(float).eps:
        return np.inf
    return (1 + b) / (1 + c * b) * np.log1p((1 - u) / (v - 1))


def pulse(t, b=2.0, c=0.2, source=3.0, duration=2.0, eta=0.1):
    """Post-step response. t and duration in free lifetimes, c is bound/free loss."""
    t = np.asarray(t, dtype=float)
    if min(b, c, source, duration) < 0 or np.any(t < 0) or not 0 <= eta <= 1:
        raise ValueError("Bad pulse parameters")
    rate = (1 + c * b) / (1 + b)
    steady = 1 / (1 + c * b)
    on = source * steady + (1 / (1 + b) - source * steady) * np.exp(
        -rate * np.minimum(t, duration)
    )
    free = steady + (on - steady) * np.exp(-rate * np.maximum(t - duration, 0))
    return free, (1 + eta * b) * free


def finite_pulse(t, off, b=2.0, c=0.2, source=3.0, duration=2.0, eta=0.1):
    """Finite binding with fixed A/Kd, same units as pulse(). Start with no complexes."""
    from scipy.linalg import expm

    if (
        off <= 0
        or min(b, c, source, duration) < 0
        or not 0 <= eta <= 1
        or np.any(np.asarray(t) < 0)
    ):
        raise ValueError("Bad pulse parameters")

    def move(y, dt, g):
        m = np.array([[-1 - b * off, off, g], [b * off, -off - c, 0], [0, 0, 0]])
        return expm(dt * m) @ y

    y0 = np.array([1.0, 0.0, 1.0])
    end = move(y0, duration, source)
    y = np.array(
        [
            move(y0, v, source) if v <= duration else move(end, v - duration, 1)
            for v in t
        ]
    )
    return y[:, 0], y[:, 0] + eta * y[:, 1]


def filtered_exp(t, rate, decay):
    """Convolution of exp(-decay*t) with exp(-rate*t), including equal rates."""
    d = abs(rate - decay)
    integral = t if d == 0 else -np.expm1(-d * t) / d
    return np.exp(-min(rate, decay) * t) * integral


def basis(t, rate=0.5, alpha=2 / 3, placebo=PLACEBO, cap=CAP, kp=KP):
    """Exact response to PET contrast rate, loss of catalytic surface, and placebo."""
    t = np.asarray(t, dtype=float)
    if rate <= 0 or alpha <= 0 or np.any((t < 0) | (t > VISITS[-1])):
        raise ValueError("Check positive rates, surface power or time range")
    u = np.interp(t, [0, *VISITS], [1, *placebo])
    slope1, slope2 = np.diff(np.r_[1, placebo]) / np.diff(np.r_[0, VISITS])
    const = filtered_exp(t, rate, 0)
    ramp = (t - const) / rate
    late = np.maximum(0, t - VISITS[0])
    extra = (late - filtered_exp(late, rate, 0)) / rate
    return u, np.stack(
        [
            cap * kp * filtered_exp(t, rate, kp),
            filtered_exp(t, rate, kp * alpha) - const,
            const + slope1 * ramp + (slope2 - slope1) * extra,
        ],
        axis=-1,
    )


@dataclass(frozen=True)
class Case:
    label: str
    b: float  # free antibody / effective Kd
    k: float  # free washout, per month
    c: float  # complex washout, per month
    yield_pf: float  # baseline PF signal units / CL
    g: float  # baseline surface-generated PF input / month

    @property
    def rate(self):
        return (self.k + self.b * self.c) / (1 + self.b)

    @property
    def admissible(self):
        return (
            self.b >= 0
            and self.k > 0
            and self.c >= 0
            and self.yield_pf >= 0
            and 0 <= self.g <= self.k
        )

    def path(self, t, eta=0.1, **kwargs):
        u, m = basis(t, self.rate, **kwargs)
        total = u + m @ [self.yield_pf, self.g, self.k - self.rate]
        free = total / (1 + self.b)
        return {
            "placebo": u,
            "total": total,
            "free": free,
            "bound": self.b * free,
            "activity": (1 + eta * self.b) * free,
        }


def calibrate(label, b, release, rate=0.5, placebo=PLACEBO, treated=DRUG, **kwargs):
    """Two unknowns for two PF points. Inspect admissible before interpreting."""
    if b <= 0:
        raise ValueError("Positive binding required for calibration")
    u, m = basis(VISITS, rate, placebo=placebo, **kwargs)
    if release:
        y, g = np.linalg.solve(m[:, :2], treated - u)
        k = c = rate
    else:
        g, delta = np.linalg.solve(m[:, 1:], treated - u)
        k, c, y = rate + delta, rate - delta / b, 0.0
    return Case(label, b, k, c, y, g)


def examples():
    return [
        calibrate("Release, weak binding", 0.1, True),
        calibrate("Release, strong binding", 4, True),
        calibrate("No PF release, slower complex loss", 4, False),
    ]


def oligomers(
    t,
    amplitude,
    lag=0.3,
    b=2.0,
    c=0.2,
    eta=0.1,
    lifetime=0.1,
    width=0.2,
    surface_share=0.5,
    alpha=2 / 3,
    kp=KP,
):
    """A distinct assembly with negligible PF signal. CSF is a lagged observation."""
    t = np.asarray(t, dtype=float)
    if (
        min(lag, lifetime, width, alpha, kp) <= 0
        or min(amplitude, b, c) < 0
        or not 0 <= surface_share <= 1
        or t[0] < 0
        or t[-1] <= 0
    ):
        raise ValueError("Bad time, rate or source parameter")

    def rhs(x, z):
        free, csf = z
        s = (
            1
            - surface_share * (1 - np.exp(-alpha * kp * x))
            + amplitude * np.exp(-(kp + 1 / width) * x)
        )
        return [(s - (1 + c * b) * free) / ((1 + b) * lifetime), (free - csf) / lag]

    ans = solve_ivp(
        rhs,
        [0, t[-1]],
        [1 / (1 + b), 1.0],
        t_eval=t,
        method="DOP853",
        atol=1e-12,
        rtol=2e-11,
    )
    if not ans.success:
        raise ArithmeticError(ans.message)
    free, csf = ans.y
    return {
        "local_free": free,
        "local_activity": (1 + eta * b) * free,
        "lagged_free": csf,
    }


def monomer_ratio(b, c, fraction, order, independent=0.0):
    """Steady monomer with fixed inflow, linear other losses and power-law conversion."""
    from scipy.optimize import brentq

    if min(b, c) < 0 or order <= 0 or not (0 <= independent <= 1 and 0 <= fraction < 1):
        raise ValueError("Bad monomer parameters")
    x = brentq(
        lambda m: (1 - fraction) * (1 + c * b) * m + fraction * m**order - 1, 0, 1
    )
    return x, independent + (1 - independent) * x**order

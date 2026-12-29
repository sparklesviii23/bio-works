"""Mechanisms, explicit clinical assumptions and model-conditional capacity checks."""

import csv
from pathlib import Path

import numpy as np
from scipy.integrate import cumulative_trapezoid
from scipy.optimize import brentq
from scipy.signal import lfilter

from kinetics import DAY6

HERE = Path(__file__).resolve().parent
with (HERE.parent / "mechanisms/visits.csv").open() as f:
    DATA = list(csv.DictReader(f))


def column(key):
    return np.array([float(row[key]) for row in DATA])


VISITS = column("week") * 7
GAP, LOW, HIGH, PLACEBO = map(column, ["gap", "low", "high", "p"])
# 5 d recovery of rat spine counts in Shankar et al. Figure 1.
RECOVERY = -5 / np.log((0.75 - 0.60) / (0.75 - 0.26))
YEAR = 365.25
SV_RATE = -np.log(0.94) / (2 * YEAR)  # hippocampal SV2A tracer loss proxy


def smooth(x, dt, mean):
    """First-order lag, zero initial state, linear input interpolation."""
    if mean == 0:
        return x
    z = dt / mean
    decay = np.exp(-z)
    b = -np.expm1(-z) / z
    # Cancel the initial feedthrough to keep y(0)=0 even for a step input.
    return lfilter([1 - b, b - decay], [1.0, -decay], x, zi=[-(1 - b) * x[0]])[0]


def area(t, q):
    return cumulative_trapezoid(q, t, initial=0.0)


def budget(t, q, placebo=PLACEBO):
    """Integral of fractional injury reduction against piecewise placebo worsening."""
    p = np.interp(t, np.r_[0.0, VISITS], np.r_[0.0, placebo])
    return np.r_[0.0, np.cumsum(np.diff(p) * (q[1:] + q[:-1]) / 2)]


def sample(t, x):
    return np.interp(VISITS, t, x)


def direct(t, free, bound, untreated, residual=0.0, lag=RECOVERY):
    return smooth(1 - (free + residual * bound) / untreated, t[1], lag)


def attachment(t, drug, ic50=8.2, hill=1.0, lag=RECOVERY):
    """Independent rat-spine attachment scenario. Do not multiply by SPR binding."""
    return smooth(drug**hill / (drug**hill + ic50**hill), t[1], lag)


def tau(
    t, signal=None, mechanism="stock", growth=0.14, delay=0.0, lag=0.0, coupling=1.0
):
    """Shift the amyloid effect in time. 'None' means full suppression at time zero.

    growth is the blockable gross rate per year. It equals the human fitted net
    rate only in the special case without offsetting clearance.
    """
    if delay < 0 or growth < 0 or not 0 <= coupling <= 1:
        raise ValueError("invalid tau parameter")
    if signal is None:
        g = (t >= delay).astype(float) * coupling
        blocked = np.maximum(0.0, t - delay) * coupling
    else:
        g = np.interp(t - delay, t, signal, left=0.0) * coupling
        blocked = area(t, g)
    stock = -np.expm1(-growth * blocked / YEAR)
    if mechanism == "stock":
        q = stock
    elif mechanism == "events":
        q = g + (1.0 - g) * stock
    elif mechanism == "soluble":
        q = smooth(g, t[1], 23.0 / np.log(2))
    else:
        raise ValueError("unknown mediator")
    return smooth(q, t[1], lag)


def threshold(t, level=GAP[1], delay=0.0, lag=0.0):
    short = t[t <= DAY6]

    def discrepancy(k):
        q = tau(short, growth=k, delay=delay, lag=lag)
        return budget(short, q)[-1] - level

    return brentq(discrepancy, 0.0, 1e4) if discrepancy(1e4) > 0 else None


def required(amount, cap):
    return float(amount / cap) if cap > 0 else None


def summarize(t, q):
    """Point comparisons and marginal interval overlap. No fitted cognitive coefficient."""
    idx = np.searchsorted(t, DAY6)
    caps = sample(t, budget(t, q))
    # Intersection of the six *marginal* interval constraints with a common f in [0,1].
    lo, hi = 0.0, 1.0
    for left, right, cap in zip(LOW, HIGH, caps):
        if abs(cap) < 1e-12:
            if not left <= 0 <= right:
                hi = -1.0
            continue
        a, b = sorted([left / cap, right / cap])
        lo, hi = max(lo, a), min(hi, b)
    scaled = required(GAP[-1], caps[-1])
    integrated = np.trapezoid(q[: idx + 1], t[: idx + 1])
    return {
        "cap27": caps[1],
        "cap79": caps[-1],
        "fraction27": required(GAP[1], caps[1]),
        "fraction79": scaled,
        "week27_scaled_to_79": scaled * caps[1] if scaled is not None else None,
        "feasible_low": lo if hi >= lo else None,
        "feasible_high": hi if hi >= lo else None,
        "cap27_flat_rate": PLACEBO[1] * integrated / DAY6,
        "sv2a_preserved_pp": 100
        * np.exp(-SV_RATE * DAY6)
        * np.expm1(SV_RATE * integrated),
        "reversible_points_needed": required(GAP[1], q[idx]),
    }


def gross_rate_bound(t):
    """Compare assumed blockable rates to the turnover needed to hit the contrast."""
    k = threshold(t)
    return {
        "gross_per_year": k,
        "net_per_year": 0.14,
        "ratio": k / 0.14,
        "offset_clearance_half_life_days": np.log(2) * YEAR / (k - 0.14),
        "gross_at_lower": threshold(t, LOW[1]),
        "gross_at_upper": threshold(t, HIGH[1]),
        "gross_after_28d": threshold(t, delay=28.0),
        "gross_after_10mm_and_28d": threshold(t, delay=10 / 0.3 + 28.0),
        "untreated_marker_loss_pp": 100 * -np.expm1(-SV_RATE * DAY6),
        "needed_marker_preservation_pp": 100
        * np.exp(-SV_RATE * DAY6)
        * np.expm1(SV_RATE * DAY6 * GAP[1] / PLACEBO[1]),
    }

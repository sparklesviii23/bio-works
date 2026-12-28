"""Two in silico identifiability experiments. No subject records or fitted patient parameters."""

import math
from collections import Counter

from evidence import save, trial_data


def pairings():
    """Equal arm distributions with very different individual effects (integer hundredths)."""
    weights = (6, 6, 11, 11, 11)
    control = (105, 150, 135, 180, 225)
    constant = tuple(v - 45 for v in control)
    mixed = (105, 60, 135, 180, 90)

    def histogram(values):
        h = Counter()
        for v, w in zip(values, weights):
            h[v] += w
        return h

    if histogram(constant) != histogram(mixed):
        raise ValueError("Treatment distributions differ")

    def mean(values):
        return sum(v * w for v, w in zip(values, weights)) / (100 * sum(weights))

    return {
        "label": "SYNTHETIC_CONTINUOUS_OUTCOMES_NOT_HUMAN_DATA",
        "weight": weights,
        "control": [x / 100 for x in control],
        "constant": [x / 100 for x in constant],
        "mixed": [x / 100 for x in mixed],
        "control_mean": mean(control),
        "treated_mean": mean(constant),
        "fraction_60pct_in_mixed": sum(
            w for w, v, t in zip(weights, control, mixed) if 5 * t == 2 * v
        )
        / sum(weights),
    }


def integral_exp(rate, t):
    return math.expm1(rate * t) / rate if rate else t


def dynamics(t, D, lam=0.15, half=0.25, direct=0, background=0, alpha=1):
    """Time in years. half=0 is instantaneous. T(-D)=0, A=1 until treatment."""
    if min(D, lam, half, direct, background) < 0 or t <= 0 or alpha <= 0:
        raise ValueError(
            "Nonnegative parameters and positive time and coupling required"
        )
    f = integral_exp(lam, t)
    t0 = alpha * integral_exp(lam, D)
    prior = t0 * f
    z = lam * t
    new = t * t * (0.5 + z / 6 + z * z / 24 + z**3 / 120) if z < 1e-4 else (f - t) / lam
    tau0 = t0 * math.exp(z) + alpha * f
    untreated = prior + alpha * new + (direct + background) * t
    if half:
        k = math.log(2) / half
        exposure = integral_exp(-k, t)
        added = (f - exposure) / (lam + k)
        tau1 = t0 * math.exp(z) + alpha * (math.exp(z) - math.exp(-k * t)) / (lam + k)
    else:
        exposure = added = 0.0
        tau1 = t0 * math.exp(z)
    treated = prior + alpha * added + direct * exposure + background * t
    return {
        "control": untreated,
        "intervention": treated,
        "absolute": untreated - treated,
        "relative": 1 - treated / untreated,
        "tau_baseline": t0,
        "tau_control": tau0,
        "tau_intervention": tau1,
    }


def matched():
    """Illustrative calibrations to one published ratio only, never independent predictions."""
    trial = trial_data()["CLARITY_AD"]
    target = -trial["diff"] / trial["placebo_change"]
    end = trial["duration_yr"]

    def fit(vary_d):
        lo, hi = 0.0, 10.0
        for _ in range(70):
            q = (lo + hi) / 2
            r = dynamics(end, q if vary_d else 2, direct=0 if vary_d else q)
            if (r["relative"] > target) == vary_d:
                lo = q
            else:
                hi = q
        return {
            "D": q if vary_d else 2.0,
            "direct": 0.0 if vary_d else q,
            "half": 0.25,
            "lam": 0.15,
            "alpha": 1.0,
            "background": 0.0,
        }

    out = {
        "label": "SYNTHETIC_MECHANISMS_NOT_HUMAN_DATA",
        "ratio_target": target,
        "target_doi": trial["doi"],
        "target_years": end,
    }
    for model, p in [("cascade", fit(True)), ("direct_plus_cascade", fit(False))]:
        visits = {str(m): dynamics(m / 12, **p) for m in (3, 6, 12, 18, 24)}
        if abs(visits["18"]["relative"] - target) > 1e-10:
            raise ValueError("Target not bracketed")
        out[model] = {"parameters": p, "months": visits}
    return out


if __name__ == "__main__":
    save("simulated.json", {"pairings": pairings(), "kinetics": matched()})

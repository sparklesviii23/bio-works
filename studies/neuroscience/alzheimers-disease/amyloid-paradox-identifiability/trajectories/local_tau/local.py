"""Minute-scale tau hypotheses, using the existing simulator's time filters and readout.
All molecular state variables are normalized. No fitted tissue concentration or live dosing.
"""

import csv
import itertools
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import brentq, minimize_scalar
from scipy.special import betaincinv
from scipy.stats import binom

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "tau_state"))
import compare as prior
from model import Brain, Design, four, p, sample

LN2 = np.log(2)
OUT = HERE / "results"


def read(file):
    with (HERE / file).open() as f:
        return list(csv.DictReader(f))


def save(name, rows):
    OUT.mkdir(exist_ok=True)
    with (OUT / name).open("w", newline="") as f:
        wr = csv.DictWriter(f, fieldnames=rows[0], lineterminator="\n")
        wr.writeheader()
        for row in rows:
            wr.writerow(
                {
                    k: f"{v:.10g}" if isinstance(v, (float, np.floating)) else v
                    for k, v in row.items()
                }
            )
    return rows


E = {r["key"]: float(r["value"]) for r in read("evidence.csv")}
T = E["exposure"]
PEAK = E["peak"]


def calibration(values):
    c, z, lo, hi = values
    residual = lo - hi
    gap = c - z - residual
    return {
        "baseline": c,
        "WT_loss": c - z,
        "KO_loss": residual,
        "excess": gap,
        "headroom": c - residual,
        "required": gap / (c - residual),
    }


ARMS = list(itertools.product(("WT", "KO"), ("control", "amyloid")))


def target():
    rows = prior.read("../human_factorial/neurons.csv")
    return calibration(
        [
            float(
                next(
                    r["mean"]
                    for r in rows
                    if r["figure"] == "B4E" and r["state"] == s and r["condition"] == a
                )
            )
            for s, a in ARMS
        ]
    )


def human():
    v = target()
    dots = prior.read("../human_factorial/symbols.csv")
    arms = [
        [
            float(r["active_pct"])
            for r in dots
            if r["state"] == s and r["condition"] == a
        ]
        for s, a in ARMS
    ]
    leave = [
        calibration(q)["required"]
        for q in itertools.product(
            *[[np.mean(j) for j in itertools.combinations(g, 3)] for g in arms]
        )
    ]
    v.update(
        omit_min=min(leave),
        omit_max=max(leave),
        omit_n=len(leave),
        fraction_WT_control=v["excess"] / v["baseline"],
        replacement_in_hour=-np.expm1(-LN2 * T / (E["tau_half"] * 24 * 60)),
    )
    save("target.csv", [v])
    return v


def original():
    # With whole tau suppression, susceptibility and induced activity give identical
    # trajectories in the fully matched model. A selective intervention separates them.
    b = Brain()
    r = []
    for kind, w in [("permissive", 0), ("induced", 1)]:
        sim = b.run(Design(pathway="matched", interference=1 - w), w)
        x, y, _ = four(sample(sim, "ng", 84 * b.steps))
        separate = prior.selective(b, 0.8, w)
        a, z, _ = four(separate[:, 84 * b.steps])
        r.append(
            {"mechanism": kind, "retained_whole": y / x, "retained_selective": z / a}
        )
    return save("earlier_brain.csv", r)


# Each half-time is in minutes. Steady activation and cellular readout are
# consecutive first-order filters. Limit cases handle equal or zero half-times.
def step(t, h1, h2):
    t = max(0.0, t)
    if t == 0:
        return 0.0
    if min(h1, h2) == 0:
        return -np.expm1(-LN2 * t / max(h1, h2)) if max(h1, h2) else 1.0
    if abs(h1 - h2) < 1e-6 * max(h1, h2):
        z = LN2 * t / ((h1 + h2) / 2)
        return 1 - (1 + z) * np.exp(-z)
    return 1 - (h1 * 2 ** (-t / h1) - h2 * 2 ** (-t / h2)) / (h1 - h2)


def pulse(t, decay, response, peak=PEAK):
    # Linear rise from zero to one at peak, exponential decay thereafter.
    if t <= 0:
        return 0.0
    if response == 0:
        return t / peak if t <= peak else 2 ** (-(t - peak) / decay)
    k = LN2 / response
    u = min(t, peak)
    y = (u + np.expm1(-k * u) / k) / peak
    if t <= peak:
        return y
    d = t - peak
    a = LN2 / decay
    if abs(a - k) < 1e-7 * max(a, k):
        return (y + k * d) * np.exp(-k * d)
    return y * np.exp(-k * d) + k * (np.exp(-a * d) - np.exp(-k * d)) / (k - a)


def optimize_pulse(t, h):
    opt = minimize_scalar(
        lambda x: -pulse(t, h, np.exp(x)),
        bounds=(-8, 10),
        method="bounded",
        options={"xatol": 1e-9},
    )
    return max((pulse(t, h, 0), 0), (-opt.fun, np.exp(opt.x)))


def capability(req, full):
    if full <= req:
        return 0.0
    return brentq(lambda x: step(T, x, x) - req / full, 1e-4, 10000)


def reach(v):
    rows = []
    for q in [v["omit_min"], v["required"], v["omit_max"]]:
        for cap in [0.25, 0.5, 0.75, 1]:
            for latency in [0, 5, 15, 30]:
                for when in [T, T + E["staining"]]:
                    if q >= cap:
                        limit = single = ""
                    else:
                        limit = capability(q, cap) * (when - latency) / T
                        single = -(when - latency) * LN2 / np.log1p(-q / cap)
                    rows.append(
                        {
                            "required": q,
                            "capacity": cap,
                            "onset_delay": latency,
                            "readout": when,
                            "max_equal_half_min": limit,
                            "max_single_half_min": single,
                        }
                    )
    save("limits.csv", rows)
    rows = []
    for when in [T, T + E["staining"]]:
        for decay in [1, 2, 5, 10, 15, 20, 30, 60]:
            best, h = optimize_pulse(when, decay)
            rows.append(
                {
                    "readout": when,
                    "signal_half_min": decay,
                    "peak_min": PEAK,
                    "best_response_half_min": h,
                    "max_fraction_at_readout": best,
                    "max_excess_pp": best * v["headroom"],
                    "capacity_needed": v["required"] / best,
                }
            )
    save("pulses.csv", rows)
    rows = []
    for when in [T, T + E["staining"]]:
        for cap in [0.25, 0.5, 1.0]:
            for q in [v["omit_min"], v["required"], v["omit_max"]]:
                if q < cap:
                    low = brentq(
                        lambda d, when=when, cap=cap, q=q: (
                            optimize_pulse(when, d)[0] * cap - q
                        ),
                        0.01,
                        1.0e5,
                    )
                else:
                    low = ""
                rows.append(
                    {
                        "required": q,
                        "capacity": cap,
                        "readout": when,
                        "min_signal_half_min": low,
                    }
                )
    save("pulse_limits.csv", rows)


def contacts(v):
    # Hypothetical critical contacts. Availability does not imply a causal state.
    pre = E["pre_only"] + E["both"]
    post = E["post_only"] + E["both"]
    scenarios = {
        "fast_15_15": step(T, 15, 15),
        "slow_60_60": step(T, 60, 60),
        "pulse_5_best": optimize_pulse(T, 5)[0],
        "pulse_5_response_15": pulse(T, 5, 15),
        "pulse_15_best": optimize_pulse(T, 15)[0],
    }
    rows = []
    for (state, r), (label, av), (n, k) in itertools.product(
        scenarios.items(),
        [
            ("either", E["any"]),
            ("presynaptic", pre),
            ("postsynaptic", post),
            ("both_sides", E["both"]),
            ("all", 1.0),
        ],
        [(1, 1), (3, 1), (10, 1), (10, 3), (10, 5)],
    ):
        effect = binom.sf(k - 1, n, av * r)
        eta = betaincinv(k, n - k + 1, v["required"]) / (av * r)
        rows.append(
            {
                "state": state,
                "signal": r,
                "location": label,
                "available": av,
                "contacts": n,
                "threshold": k,
                "max_response": effect,
                "max_excess_pp": effect * v["headroom"],
                "efficacy_needed": eta,
                "compatible": bool(eta <= 1),
            }
        )
    save("contacts.csv", rows)


def latched(t, decay, k):
    # Persistent change after a short signal. k is hazard per peak-equivalent minute.
    area = min(t, PEAK) ** 2 / (2 * PEAK) + decay / LN2 * (
        -np.expm1(-max(0, t - PEAK) * LN2 / decay)
    )
    return -np.expm1(-k * area)


def simulate(v):
    # Use existing time filters at 0.01 min. Turn off sustained input at 60 min
    # in one sensitivity scenario. For a pulse, peak data fix timing alone.
    dt = 0.01
    t = np.arange(0, 12001) * dt
    ix = round(T / dt)
    rows = []
    history = []
    for typ, h1, h2 in [
        ("permissive", 0, 15),
        ("sustained", 5, 15),
        ("sustained", 15, 15),
        ("sustained", 30, 30),
        ("sustained", 60, 60),
        ("sustained", 15, 60),
        ("transient", 5, 15),
        ("transient", 15, 15),
        ("transient", 30, 15),
        ("persistent_effect", 5, 0),
    ]:
        if typ in ("permissive", "sustained"):
            m = p.smooth(np.ones_like(t), dt, h1 / LN2)
            after = m.copy()
            after[ix + 1 :] = m[ix] * np.exp(-LN2 * (t[ix + 1 :] - T) / h1) if h1 else 0
            y = p.smooth(m, dt, h2 / LN2)
            z = p.smooth(after, dt, h2 / LN2)
            np.testing.assert_allclose(y[ix], step(T, h1, h2), atol=2e-7)
        elif typ == "transient":
            m = np.minimum(t / PEAK, 1) * np.exp2(-np.maximum(t - PEAK, 0) / h1)
            z = y = p.smooth(m, dt, h2 / LN2)
            np.testing.assert_allclose(y[ix], pulse(T, h1, h2), atol=2e-7)
        else:
            m = np.minimum(t / PEAK, 1) * np.exp2(-np.maximum(t - PEAK, 0) / h1)
            # Example hazard only. See persistence.csv for inverse solutions.
            z = y = -np.expm1(-0.10 * p.area(t, m))
        cap = v["required"] / y[ix]
        rows.append(
            {
                "model": typ,
                "state_half": h1,
                "response_half": h2,
                "signal60": m[ix],
                "response60": y[ix],
                "max_excess60_pp": y[ix] * v["headroom"],
                "capacity_needed60": cap,
                "capacity_needed80": v["required"] / y[8000],
                "capacity_after_stop80": v["required"] / z[8000],
                "compatible60": bool(cap <= 1),
            }
        )
        for i in range(0, len(t), 100):
            history.append(
                {
                    "model": typ,
                    "state_half": h1,
                    "response_half": h2,
                    "minute": t[i],
                    "driver": m[i],
                    "response": y[i],
                    "response_after_stop": z[i],
                    "excess_at_half_capacity_pp": y[i] * v["headroom"] * 0.5,
                }
            )
    save("scenarios.csv", rows)
    save("traces.csv", history)
    out = []
    for decay in [1, 2, 5, 10, 15]:
        for cap in [0.25, 0.5, 1]:
            if v["required"] >= cap:
                continue
            k = brentq(
                lambda k, decay=decay, cap=cap: (
                    latched(T, decay, k) * cap - v["required"]
                ),
                0,
                10,
            )
            out.append(
                {
                    "signal_half": decay,
                    "capacity": cap,
                    "persistent_hazard_per_minute": k,
                    "half_minutes_at_peak": LN2 / k,
                }
            )
    save("persistence.csv", out)


def recovering(t, decay, k, recovery, dt=0.025):
    if k == 0 or t == 0:
        return 0.0
    # Midpoint piecewise-constant drive. Analytic integrating factor within each step.
    n = round(t / dt)
    dt = t / n
    x = (np.arange(n) + 0.5) * dt
    drive = np.minimum(x / PEAK, 1) * np.exp2(-np.maximum(x - PEAK, 0) / decay)
    a = drive * k
    rate = a + (LN2 / recovery if np.isfinite(recovery) else 0)
    increments = -np.expm1(-rate * dt) * (a / rate)
    survival = np.exp(-np.r_[np.cumsum(rate[:0:-1])[::-1], 0] * dt)
    return increments @ survival


def extra(v):
    out = []
    for recovery in [10, 15, 30, 60, 120, np.inf]:
        for cap in [0.5, 1.0]:
            required = v["required"] / cap
            k = brentq(
                lambda r, recovery=recovery, required=required: (
                    recovering(T, 5, r, recovery) - required
                ),
                0,
                5000,
            )
            out.append(
                {
                    "signal_half": 5,
                    "capacity": cap,
                    "recovery_half": recovery,
                    "threshold_hazard_per_minute": k,
                    "half_minutes_at_peak_without_recovery": LN2 / k,
                    "excess_pp_if_k_0_1": cap
                    * v["headroom"]
                    * recovering(T, 5, 0.1, recovery),
                }
            )
    save("recovery.csv", out)
    # Calibration of three example histories to the *same* single endpoint.
    r = []
    k = brentq(lambda r: recovering(T, 5, r, 60) * 0.5 - v["required"], 0, 5000)
    for t in (1, 2, 5, 10, 15, 30, 45, 60):
        for key, half in [
            ("permissive", 0),
            ("sustained", 15),
            ("brief_with_persistence", 5),
        ]:
            if key == "brief_with_persistence":
                cap = 0.5
                y = recovering(t, 5, k, 60)
            else:
                cap = v["required"] / step(T, half, 15)
                y = step(t, half, 15)
            r.append(
                {
                    "mechanism": key,
                    "minute": t,
                    "capacity": cap,
                    "excess_pp": y * cap * v["headroom"],
                }
            )
    save("matched.csv", r)
    # An idealized switch setting the induced toxic action to zero after
    # t_stop. Existing downstream dysfunction recovers by its own kinetic law.
    rows = []
    for t_stop in [0, 5, 15, 30, 45, 60]:
        for key in ("permissive", "sustained", "brief_with_persistence"):
            if key == "permissive":
                excess = v["excess"]
            elif key == "sustained":
                excess = (
                    v["excess"]
                    * step(t_stop, 15, 15)
                    / step(T, 15, 15)
                    * 2 ** (-(T - t_stop) / 15)
                )
            else:
                excess = (
                    0.5
                    * v["headroom"]
                    * recovering(t_stop, 5, k, 60)
                    * 2 ** (-(T - t_stop) / 60)
                )
            rows.append(
                {
                    "mechanism": key,
                    "block_from_minute": t_stop,
                    "excess_at_60": excess,
                    "full_loss_at_60": excess + v["KO_loss"],
                }
            )
    save("interruption.csv", rows)
    observed = read("human_synapses.csv")
    out = []
    for name in ["frontal", "hippocampal"]:
        ctl, a, t, b = [float(q["value"]) for q in observed if q["panel"] == name]
        out.append(
            {
                "region": name,
                "amyloid_change_from_control": a - ctl,
                "tau_change_from_control": t - ctl,
                "both_change_from_control": b - ctl,
                "amyloid_change_with_added_tau": b - t,
            }
        )
    save("synaptic_assay.csv", out)
    save(
        "enrichment.csv",
        [
            {
                "illustrative_fold": E["pTau_amyloid_example"] / E["pTau_all_example"],
                "pre": E["pre_only"] + E["both"],
                "post": E["post_only"] + E["both"],
                "any": E["any"],
            }
        ],
    )


if __name__ == "__main__":
    original()
    v = human()
    extra(v)
    reach(v)
    simulate(v)
    contacts(v)
    print(
        "Excess loss {:.2f} pp, required fraction {:.3f}".format(
            v["excess"], v["required"]
        )
    )

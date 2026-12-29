"""First-hour tau site comparison using the existing local_tau and tau_state simulator."""

import csv
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "local_tau"))
import local as sim

OUT = HERE / "results"


def read(name):
    with (HERE / name).open() as f:
        return list(csv.DictReader(f))


def save(name, rows):
    OUT.mkdir(exist_ok=True)
    with (OUT / name).open("w") as f:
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


V = sim.target()
E = {r["key"]: float(r["value"]) for r in read("inputs.csv")}
Q = V["required"]
H = V["headroom"]
T = int(sim.T)
ENDPOINTS = (T, T + int(sim.E["staining"]))
Y18 = ("pY18_monomer", "pY18_filament")


def human_tissue():
    rows = []
    for r in read("horie.csv"):
        ad = float(r["AD_pct"])
        c = r["control_pct"]
        rows.append(dict(**r, delta_pp=ad - float(c) if c != "NQ" else "NQ"))
    return save("tissue.csv", rows)


def turnover():
    # Keep baseline synthesis, halt ALL clearance of a steady-state first-order pool.
    rows = []
    for key, h in {
        **{k: E[k] for k in ("tau25", "tau260", "tau4r", "bulk")},
        "CNS": sim.E["tau_half"],
    }.items():
        for t in ENDPOINTS:
            growth = sim.LN2 * t / (1440 * h)
            rows.append(
                {
                    "pool": key,
                    "half_days": h,
                    "min": t,
                    "max_growth_pct": growth * 100,
                    "unit_gain_pp": growth * H,
                    "gain_needed": Q / growth,
                }
            )
    return save("turnover.csv", rows)


def kinetics():
    # The capacity test is shared across candidates. A normalized drive is not occupancy.
    rows = []
    for t in ENDPOINTS:

        def add(model, shape, lag, response, out, t=t):
            rows.append(
                {
                    "endpoint_min": t,
                    "model": model,
                    "shape_half_min": shape,
                    "onset_min": lag,
                    "response_half_min": response,
                    "unit_drive_fraction": out,
                    "max_loss_pp": H * out,
                    "needed_scale": Q / out if out > 0 else "unreachable",
                    "feasible_unit": int(out >= Q - 1e-10),
                }
            )

        for d in (1, 2, 5, 10, 15, 20, 30, 60):
            out, h = sim.optimize_pulse(t, d)
            add("pY29-like pulse, optimized lag", d, 0, h, out)
            for h in (0, 5, 15, 30, 60):
                add("pY29-like pulse", d, 0, h, sim.pulse(t, d, h))
        for key in Y18:
            for h in (0, 5, 15, 30, 60):
                add(key, E[key], 0, h, sim.step(t, E[key], h))
        for lag in (0, 10, 15, 20, 30, 40, 45, 50, 55, 60, 70):
            for rise in (0, 5, 15, 30, 60):
                for h in (5, 15, 30, 60):
                    add("generic sustained", rise, lag, h, sim.step(t - lag, rise, h))
    return save("kinetics.csv", rows)


def limits():
    rows = []
    for t in ENDPOINTS:
        for scale in (1, 0.75, 0.5, 0.3):
            decay = brentq(
                lambda d, t=t, scale=scale: sim.optimize_pulse(t, d)[0] * scale - Q,
                0.1,
                1000,
            )
            for h in (5, 10, 15, 20, 30, 60):
                time = brentq(
                    lambda elapsed, h=h, scale=scale: (
                        sim.step(elapsed, h, h) * scale - Q
                    ),
                    0,
                    5000,
                )
                rows.append(
                    {
                        "endpoint": t,
                        "scale": scale,
                        "min_pulse_decay_half": decay,
                        "common_half_min": h,
                        "required_min": time,
                        "latest_onset_min": t - time,
                    }
                )
    return save("limits.csv", rows)


def isoforms():
    a = {
        (r["state"], r["condition"]): float(r["mean"])
        for r in read("../human_factorial/neurons.csv")
        if r["figure"] == "B5BC"
    }
    g = a["KO_GFP", "control"] - a["KO_GFP", "amyloid"]
    rows = []
    for r in read("../tau_state/buchholz.csv"):
        label = r["group"]
        if r["readout"] != "pS262" or label == "WT":
            continue
        c = a[label, "control"]
        rows.append(
            {
                "form": label,
                "x": float(r["fold"]),
                "se_x": float(r["se"]),
                "ctrl": c,
                "loss": c - a[label, "amyloid"],
                "available": c - g,
            }
        )
    return rows, g


def cross_validate():
    data, g = isoforms()
    x, y, a = np.array([[r["x"], r["loss"], r["available"]] for r in data]).T
    # Hold out a whole isoform, not individual cells. GFP fixes the shared background.
    rows = []
    for label, drive in [
        ("GFP background", np.zeros(len(x))),
        ("constant fraction", np.ones(len(x))),
        ("proportional", x),
        ("above WT floor", np.maximum(x - 1, 0)),
        ("saturating K=3", x / (3 + x)),
    ]:
        for i, r in enumerate(data):
            d = a * drive
            use = np.arange(len(x)) != i
            slope = (
                0
                if not d.any()
                else np.clip(
                    (d[use] @ (y[use] - g)) / (d[use] @ d[use]), 0, 1 / max(drive)
                )
            )
            pred = g + slope * d[i]
            rows.append(
                {
                    "model": label,
                    "held_out": r["form"],
                    "basal": r["x"],
                    "measured_pp": r["loss"],
                    "predicted_pp": pred,
                    "error_pp": pred - y[i],
                    "slope": slope,
                }
            )
    metrics = []
    for key in dict.fromkeys(r["model"] for r in rows):
        err = np.array([r["error_pp"] for r in rows if r["model"] == key])
        metrics.append(
            {
                "model": key,
                "RMSE_pp": np.sqrt(np.mean(err**2)),
                "MAE_pp": np.mean(abs(err)),
            }
        )
    save("validation.csv", metrics)
    return save("holdout.csv", rows)


def lower_bound(inputs, floor):
    # For any increasing concave response through zero, f(b)/f(a) >= b/a if b < a.
    c1, z1, c2, z2, gc, gz, x1, x2 = inputs
    g = gc - gz
    pred = g + (c2 - g) * (c1 - z1 - g) / (c1 - g) * (x2 - floor) / (x1 - floor)
    return np.array([pred, pred - (c2 - z2)])


def paired():
    data, g = isoforms()
    rows = []
    a = {
        (r["state"], r["condition"]): [float(r[k]) for k in ("mean", "sem")]
        for r in read("../human_factorial/neurons.csv")
        if r["figure"] == "B5BC"
    }
    d = {r["form"]: r for r in data}
    values = [
        a[s, c] for s in ("1N4R", "2N4R", "KO_GFP") for c in ("control", "amyloid")
    ]
    values.extend([d[s]["x"], d[s]["se_x"]] for s in ("1N4R", "2N4R"))
    mu, se = np.array(values).T
    for floor in (0, 1):
        pred, diff = lower_bound(mu, floor)
        eps = 1e-5
        grad = np.array(
            [
                (lower_bound(mu + v, floor) - lower_bound(mu - v, floor)) / (2 * eps)
                for v in np.eye(8) * eps
            ]
        )[:, 1]
        for rho in (-0.5, 0, 0.5):
            cov = np.diag(se**2)
            for i in (0, 2, 4):
                cov[i, i + 1] = cov[i + 1, i] = se[i] * se[i + 1] * rho
            rows.append(
                {
                    "floor": floor,
                    "rho": rho,
                    "gfp_loss": g,
                    "predicted_min_2N4R_pp": pred,
                    "observed_2N4R_pp": d["2N4R"]["loss"],
                    "gap_pp": diff,
                    "approx_se_gap": np.sqrt(grad @ cov @ grad),
                }
            )
    return save("priming.csv", rows)


PROFILES = ("pulse", "immediate", "delayed", "primed")


def drive(x, mode, pulse_half=5, rise=15, lag=30):
    if mode == "pulse":
        return np.minimum(x / sim.PEAK, 1) * np.exp2(
            -np.maximum(x - sim.PEAK, 0) / pulse_half
        )
    if mode in ("immediate", "delayed"):
        return -np.expm1(
            -sim.LN2 * np.maximum(x - (lag if mode == "delayed" else 0), 0) / rise
        )
    if mode == "primed":
        return np.ones_like(x)
    raise ValueError(mode)


def trajectory(mode, rate, recovery, dt=0.025, pulse_half=5, rise=15, lag=30, end=T):
    # Same state equation as sim.recovering, generalized to different onset profiles.
    # Midpoint piecewise-constant drive. Store all minute boundaries.
    n = round(1 / dt)
    t = (np.arange(end * n) + 0.5) / n
    forward = rate * drive(t, mode, pulse_half, rise, lag)
    total = forward + sim.LN2 / recovery
    a = np.exp(-total / n)
    b = -np.expm1(-total / n) * forward / total
    out = np.empty_like(a)
    x = 0.0
    for i, (survive, enter) in enumerate(zip(a, b)):
        x = survive * x + enter
        out[i] = x
    return np.r_[0.0, out[n - 1 :: n]]


def match(mode, recovery=120, **kwargs):
    def score(k):
        return trajectory(mode, k, recovery, **kwargs)[-1] - Q

    high = 1.0
    while score(high) < 0 and high < 1e5:
        high *= 2
    rate = brentq(score, 0.0, high)
    return rate, trajectory(mode, rate, recovery, **kwargs)


def residual(mode, state, m, recovery):
    # Idealized removal of induced excess only. The pre-existing permissive state remains.
    if mode == "primed":
        return state[-1]
    return state[m] * np.exp2(-(len(state) - 1 - m) / recovery)


def counterfactuals():
    rows = []
    for end in ENDPOINTS:
        for mode in PROFILES:
            for recovery in (30, 60, 120, 240):
                for shape in (
                    (2, 5, 10)
                    if mode == "pulse"
                    else (5, 15, 30)
                    if mode in ("immediate", "delayed")
                    else (0,)
                ):
                    rate, state = match(
                        mode, recovery, end=end, pulse_half=shape, rise=shape
                    )
                    for m, level in enumerate(state):
                        remaining = H * residual(mode, state, m, recovery)
                        rows.append(
                            {
                                "mode": mode,
                                "end_min": end,
                                "input_half": shape,
                                "recovery_half": recovery,
                                "effective_rate_per_min": rate,
                                "minute": m,
                                "loss_now_pp": H * level,
                                "loss_at_end_if_suppressed_pp": remaining,
                                "rescue_pp": H * state[-1] - remaining,
                                "reference": int(
                                    shape in (0, 5 if mode == "pulse" else 15)
                                    and recovery == 120
                                    and end == T
                                ),
                            }
                        )
    save("scenarios.csv", rows)
    timing(rows)
    summary = []
    for m in (0, 5, 10, 15, 30, 45, 60):
        for mode in PROFILES:
            s = [
                r
                for r in rows
                if r["end_min"] == T and r["mode"] == mode and r["minute"] == m
            ]
            ex = next(r for r in s if r["reference"])
            rescues = [r["rescue_pp"] for r in s]
            summary.append(
                {
                    "mode": mode,
                    "minute": m,
                    "loss_now_pp": ex["loss_now_pp"],
                    "rescue_pp": ex["rescue_pp"],
                    "min_rescue_pp": min(rescues),
                    "max_rescue_pp": max(rescues),
                }
            )
    return save("windows.csv", summary)


def timing(rows):
    # A model design calculation, no noise model and no inferential intervals.
    out = []
    for end in ENDPOINTS:
        for response in ("loss_now_pp", "rescue_pp"):
            for m in range(T + 1):
                group = [r for r in rows if r["end_min"] == end and r["minute"] == m]
                intervals = []
                for mode in PROFILES:
                    v = [r[response] for r in group if r["mode"] == mode]
                    intervals.append((min(v), max(v)))

                def separation(left, right):
                    return max(0, left[0] - right[1], right[0] - left[1])

                smallest = min(
                    separation(a, b)
                    for i, a in enumerate(intervals)
                    for b in intervals[:i]
                )
                out.append(
                    {
                        "end_min": end,
                        "response": response,
                        "minute": m,
                        "min_pairwise_gap_pp": smallest,
                        "pulse_vs_immediate_gap_pp": separation(
                            intervals[0], intervals[1]
                        ),
                    }
                )
    return save("timing.csv", out)


def main():
    save("target.csv", [V])
    for fn in (
        human_tissue,
        turnover,
        kinetics,
        limits,
        cross_validate,
        paired,
        counterfactuals,
    ):
        print(fn.__name__, len(fn()))
    print("Target loss", V["excess"], "percentage points")


if __name__ == "__main__":
    main()

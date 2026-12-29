"""Simulate changes in residual activity and transfer the frozen models to Study 201."""

import numpy as np

from bridge import IDS, KEYS, OBS, OUT, SE, ode, original, save, weights
from residual import HIGH


def stats(v):
    return np.percentile(v, [0, 50, 100], axis=0)


def trajectory(p, times, exposure, residual=None, dt=1 / 8):
    # Supports interruptions and restart. Exposure and residual activity can
    # switch at grid-aligned times. All values are hidden states or contrasts.
    n = np.size(p["rf"])
    z = np.zeros((len(ode.STATE), n))
    z[1] = 1.0
    steps = np.rint(times / dt).astype(int)
    if not np.allclose(steps * dt, times) or np.any(np.diff(steps) <= 0):
        raise ValueError("use unique ordered sample times on the integration grid")
    rows = []
    for j in range(steps[-1] + 1):
        if j == steps[len(rows)]:
            rows.append(z)
        if j == steps[-1]:
            break
        t = j * dt
        q = p if residual is None else p | {"rho": residual(t)}
        z = ode.step(t, z, exposure(t), q, dt)
    return dict(zip(ode.STATE, np.stack(rows, axis=1)))


def readout(z, coef, model):
    return np.einsum("tnd,nd->tn", np.stack([z[k] for k in KEYS[model]], axis=-1), coef)


def hitting(t, y, frac):
    # First crossing interpolated in time. All selected responses are positive
    # at 18 months. This is a relative timing measure, not first causal onset.
    y = y / y[-1]
    j = np.argmax(y >= frac, axis=0)
    i = np.arange(y.shape[1])
    v = y[j - 1, i]
    return t[j - 1] + (frac - v) / (y[j, i] - v) * (t[j] - t[j - 1])


def lag(p, dt=1 / 16):
    t = np.arange(0, 30 + dt / 2, dt)
    always = lambda _: 1
    zero = trajectory(p, t, always, lambda _: 0, dt)
    sustained = trajectory(p, t, always, lambda _: 1, dt)
    pulse = trajectory(p, t, always, lambda x: float(6 <= x < 7), dt)
    at18 = round(18 / dt)
    res = {}
    for k in ["S", "R", "L", "D"]:
        full = zero[k] - sustained[k]
        impulse = zero[k] - pulse[k]
        v = full[: at18 + 1]
        if not (v[-1] > 0).all():
            raise ValueError("Nonpositive loss at 18 months")
        peak = t[np.argmax(impulse, axis=0)] - 6
        res[k] = {
            "t10": hitting(t, v, 0.1),
            "t50": hitting(t, v, 0.5),
            "pulse_peak": peak,
            "sustained_fraction": (v / v[-1])[:: round(0.25 / dt)].T,
            "pulse_fraction": (impulse / np.max(impulse, axis=0))[
                :: round(0.25 / dt)
            ].T,
            "delta18": v[-1],
            "original18": zero[k][at18],
        }
    return res


def study201(p, w, gap=24, wash=36, dt=1 / 8):
    # Original lecanemab arm is off and then resumes. Prior placebo starts at restart.
    restart = 18 + gap
    t = np.r_[18, 21, restart, restart + 6, restart + 12, restart + 18]
    q = p | {"wash": wash}
    early = trajectory(q, t, lambda t: int(t < 18 or t >= restart), dt=dt)
    late = trajectory(q, t, lambda t: int(t >= restart), dt=dt)
    diff = {k: early[k] - late[k] for k in early}
    curves = {}
    for name in KEYS:
        raw = readout(diff, w[name], name).T
        anchored = OBS[0] * (raw / raw[:, :1])
        # Comparison is over the post-core visits. Include an alternative
        # fit of a single scale to all six, clearly separate from the forecast.
        scale = (raw @ OBS) / np.sum(raw**2, axis=1)
        curves[name] = {
            "raw": raw,
            "anchored": anchored,
            "anchor_error": ode.rms(anchored[:, 1:] - OBS[1:], axis=1),
            "change_error": ode.rms(
                raw[:, 1:] - raw[:, :1] - (OBS[1:] - OBS[0]), axis=1
            ),
            "raw_error": ode.rms(raw[:, 1:] - OBS[1:], axis=1),
            "all_scale_error": ode.rms(scale[:, None] * raw - OBS, axis=1),
            "fig7_error": ode.rms(
                0.84 * raw[:, 1:3] / raw[:, :1] - [0.83, 0.66], axis=1
            ),
        }
    return dict(
        months=t,
        plaque_retained=diff["P"][2, 0] / diff["P"][0, 0],
        R_retained=diff["R"][2] / diff["R"][0],
        **curves,
    )


def comparison(row, metric="anchor_error"):
    a, b = row["A"][metric], row["B"][metric]
    return {
        "a": stats(a),
        "b": stats(b),
        "closer_A": int(sum(a < b)),
        "closer_B": int(sum(b < a)),
    }


def noise(ex):
    # Sensitivity to plausible sampling error in the Phase 2 *target*, not
    # inference on kinetic parameters. Preserve common baseline anchoring.
    rng = np.random.default_rng(2026611)
    out = {}
    for corr in [0.0, 0.5, 0.85]:
        idx = np.arange(len(SE))
        cov = np.outer(SE, SE) * corr ** np.abs(idx - idx[:, None])
        target = OBS + rng.normal(size=(20000, len(SE))) @ np.linalg.cholesky(cov).T
        errors = []
        for k in KEYS:
            ratios = ex[k]["anchored"][:, 1:] / OBS[0]
            pred = target[:, None, :1] * ratios
            errors.append(ode.rms(pred - target[:, None, 1:], axis=2))
        d = np.median(errors[0], axis=1) - np.median(errors[1], axis=1)
        out[str(corr)] = {
            "lower_error_A": np.mean(d < 0),
            "lower_error_B": np.mean(d > 0),
            "difference_p05_p50_p95": np.percentile(d, [5, 50, 95]),
        }
    return out


def main():
    p = original()
    w = weights(p)
    times = lag(p)
    compact = {
        k: {s: stats(q[s]) for s in ["t10", "t50", "pulse_peak"]}
        for k, q in times.items()
    }
    save("timing.json", {"indices": IDS, "times": times, "summaries": compact})
    baseline = ode.run(p | {"rho": 0.0}, end=18)
    hi = ode.run(p | {"rho": 1.0}, end=18)
    channels = {}
    for model in KEYS:
        a = readout(baseline, w[model], model)
        b = readout(hi, w[model], model)
        channels[model] = {
            "zero": a.T,
            "full": b.T,
            "change_per_10pp": stats(0.10 * (a[-1] - b[-1])),
            "at_high_limit": stats(a[-1] + HIGH * (b[-1] - a[-1])),
        }
    save("amplitude.json", dict(rho=p["rho"], **channels))
    cases = {}
    for g in [9, 18, 24, 36, 59]:
        for wash in [6, 18, 36, 72, 158, 923]:
            r = study201(p, w, g, wash)
            cases[f"{g}_{wash}"] = dict(
                gap=g,
                wash=wash,
                **r,
                scores={
                    m: comparison(r, m)
                    for m in [
                        "anchor_error",
                        "raw_error",
                        "change_error",
                        "all_scale_error",
                        "fig7_error",
                    ]
                },
            )
    save(
        "phase2.json",
        {
            "indices": IDS,
            "observed": OBS,
            "se": SE,
            "cases": cases,
            "uncertainty": {k: noise(cases[k]) for k in ["24_36", "24_158", "24_923"]},
        },
    )
    rows = []
    for q in cases.values():
        for i, k in enumerate(IDS):
            rows.append(
                [
                    k,
                    q["gap"],
                    q["wash"],
                    q["plaque_retained"],
                    *[
                        n
                        for model in KEYS
                        for n in [
                            q[model]["anchor_error"][i],
                            *q[model]["anchored"][i, 1:],
                        ]
                    ],
                ]
            )
    np.savetxt(
        OUT / "gap_tests.csv",
        rows,
        delimiter=",",
        fmt="%.8g",
        comments="",
        header="index,off_months,plaque_return_half_months,plaque_retained,A_RMSE,A_off3,A_restart,A_restart6,A_restart12,A_restart18,B_RMSE,B_off3,B_restart,B_restart6,B_restart12,B_restart18",
    )


if __name__ == "__main__":
    main()

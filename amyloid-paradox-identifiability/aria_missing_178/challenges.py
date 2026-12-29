"""[INFERRED BOUND] Stationary pulse limits and selected-returner envelopes.
[IN-SILICO SIMULATION] Deliberately interchangeable transient-response models.
"""

import csv
from itertools import product

import numpy as np
from scipy.optimize import brentq, minimize_scalar
from scipy.signal import lfilter
from scipy.stats import chi2_contingency, fisher_exact

from kinetics import (
    ARMS,
    BOUND,
    DEFAULT,
    HUMAN,
    OUT,
    TB,
    A,
    C,
    G,
    H,
    K,
    N,
    T,
    U,
    Y,
    cell_risk,
    clocks,
    deviance,
    observe,
    read,
    stat,
    write,
)


def shared_observation():
    """[IN-SILICO SIMULATION] Same time profile for E and H in the FDA controlled pool."""
    e = np.cumsum([int(r["controlled"]) for r in read("baseline_fda")])
    h = np.cumsum([int(r["controlled_h"]) for r in read("fda_h")])
    risk_set = 984

    def profile(y):
        return np.log1p(-y / risk_set) / np.log1p(-y[-1] / risk_set)

    a_e, a_h = profile(e), profile(h)
    yhat = -risk_set * np.expm1(a_h * np.log1p(-e[-1] / risk_set))
    write(
        "shared_observation",
        [
            {
                "visit": j + 1,
                "recorded_E": e[j],
                "recorded_H": h[j],
                "observed_label": HUMAN,
                "E_clock": a_e[j],
                "H_clock": a_h[j],
                "expected_E_from_H": yhat[j],
            }
            for j in range(len(h))
        ],
    )


def clinical_checks():
    rows = []
    for j, w in enumerate([24, 52, 76]):
        obs = Y[:, j] / N
        omnibus = chi2_contingency(np.stack([Y[:, j], N - Y[:, j]]))
        rr = obs[1] / obs[0]
        se = np.sqrt(np.sum(1 / Y[:2, j] - 1 / N[:2]))
        limit = (w / 4 - 1) / (w / 4)
        rows.append(
            {
                "week": w,
                "rr": rr,
                "rr_lo": rr * np.exp(-1.96 * se),
                "rr_hi": rr * np.exp(1.96 * se),
                "absolute_rd": obs[1] - obs[0],
                "pulse_lower_limit": limit,
                "any_arm_p": omnibus.pvalue,
                "exploratory_pair_p": fisher_exact(np.stack([Y[:2, j], N[:2] - Y[:2, j]])).pvalue,
            }
        )
    write("schedule_bounds", rows, BOUND)
    # Trial summaries are not joint records. The same-MRI endpoint is given explicitly.
    cov = []
    for i, t in enumerate(TB):
        e, h, union, both, css, mch = [
            int(t[k]) for k in ("e76", "h76", "union76", "concurrent76", "css76", "mch76")
        ]
        cov.append(
            {
                "arm": t["arm"],
                "n": N[i],
                "both_any_time": e + h - union,
                "concurrent_mri": both,
                "observed_label": HUMAN,
                "concurrent_per_all": both / N[i],
                "css_per_all": css / N[i],
                "mch_per_all": mch / N[i],
                "h_without_e": (union - e) / N[i],
                "e_and_css_lower": max(0, css - (union - e)),
                "e_and_css_upper": min(e, css, e + h - union),
            }
        )
    write("cooccurrence", cov, BOUND)
    comparisons = []
    data = read("recurrence_symptoms")
    for endpoint in ["returned", "any_second", "symptomatic_second"]:
        den = "first" if endpoint == "returned" else "returned"
        n = np.array([int(t[den]) for t in data])
        y = np.array(
            [
                int(t[endpoint])
                if endpoint != "any_second"
                else int(t["symptomatic_second"]) + int(t["asymptomatic_second"])
                for t in data
            ]
        )
        rr = (y[1] / n[1]) / (y[0] / n[0])
        se = np.sqrt(np.sum(1 / y - 1 / n))
        comparisons.append(
            {
                "endpoint": endpoint,
                "risk_initial_asymptomatic": y[0] / n[0],
                "risk_initial_symptomatic": y[1] / n[1],
                "rr": rr,
                "lo": rr * np.exp(-1.96 * se),
                "hi": rr * np.exp(1.96 * se),
                "fisher_p": fisher_exact([y, n - y]).pvalue,
            }
        )
    write("return_symptoms", comparisons, BOUND)


def replay_risk(D, b):
    # Cell hazard R ~ Gamma(H/log(1+D), scale D). b is a fraction of a
    # whole first-course effective challenge, not a fraction of a drug amount.
    if D == 0:
        return cell_risk(b)

    def logS(t):
        return -H * np.log1p(t * D) / np.log1p(D)

    return 1 - np.exp(logS(b)) * (-np.expm1(logS(1 + b) - logS(b))) / (K / C)


def selection_envelope(D, b):
    r = replay_risk(D, b)
    estim = []
    for i, g in enumerate(read("recurrence")[:3]):
        mask = G == str(i)
        m = int(g["returned"])
        v = np.sort(np.repeat(r[mask], K[mask]))
        estim.append([v[:m].mean(), v.mean(), v[-m:].mean()])
    return np.array(estim)


RET = np.array([int(t["returned"]) for t in read("recurrence")[:3]])
REC = np.array([int(t["recurrence"]) for t in read("recurrence")[:3]])


def recurrence():
    D1 = clocks("M1")[0]
    rows = []
    for D in [0, 0.5, 1, 2, 4, 8, 16, 32, D1]:

        def weighted(b, D=D):
            return RET @ selection_envelope(D, b)[:, 1]

        b = brentq(lambda b: weighted(b) - REC.sum(), 0, 10)
        values = selection_envelope(D, b)
        bounds = selection_envelope(D, 1)
        for group in range(3):
            mask = np.arange(3) != group
            bx = brentq(
                lambda b, mask=mask, D=D: (
                    RET[mask] @ selection_envelope(D, b)[mask, 1] - REC[mask].sum()
                ),
                0,
                10,
            )
            pred = selection_envelope(D, bx)[group, 1]
            rows.append(
                {
                    "D": D,
                    "genotype": group,
                    "full_min": bounds[group, 0],
                    "full_random": bounds[group, 1],
                    "full_max": bounds[group, 2],
                    "required_effective_repeat": b,
                    "calibrated": values[group, 1],
                    "leave_group_out_b": bx,
                    "held_prediction": pred,
                    "recorded": REC[group] / RET[group],
                    "observed_label": HUMAN,
                }
            )
    write("return", rows)
    # Sampling sensitivity at the homogeneous end. The cell composition of first
    # cases stays fixed. Vary only the binomial cell risks via independent Jeffreys draws.
    rng = np.random.default_rng(413)
    risks = rng.beta(K + 0.5, C - K + 0.5, size=(20000, len(K)))
    summary = []
    for i in range(3):
        mask = G == str(i)
        x = risks[:, mask]
        order = np.argsort(-x, axis=1)
        weights = K[mask][order]
        filled = np.clip(RET[i] - (np.cumsum(weights, axis=1) - weights), 0, weights)
        vals = np.sum(filled * np.take_along_axis(x, order, axis=1), axis=1) / RET[i]
        counts = np.sum(rng.binomial(filled, np.take_along_axis(x, order, axis=1)), axis=1)
        q = np.quantile(vals, [0.025, 0.5, 0.975])
        summary.append(
            {
                "genotype": i,
                "lo": q[0],
                "median": q[1],
                "hi": q[2],
                "tail_at_observed": np.mean(counts >= REC[i]),
            }
        )
    write("return_sensitivity", summary)


def hybrid_raw(D, window, order, carry):
    """Common first-course impulse and lag. Immune activation vs drainage load
    can produce exactly this readout. Select calendar decay solely on pooled timing."""

    def shape(x):
        return np.log1p(D * x) / np.log1p(D) if D else x

    Z = np.vstack([U[0], U])
    cumulative = np.cumsum(Z, axis=1) - Z
    mix = window * T / 4 + (1 - window) * cumulative

    # parameter controls effective source depletion, not amyloid clearance in CL.
    def calc(rate):
        excited = Z**order * np.exp(-rate * mix)
        lag = lfilter([1 - carry], [1, -carry], excited, axis=1)
        q = np.vstack((lag[0] @ observe(), lag[1:] @ observe("tb6")))
        return shape(np.cumsum(q, axis=1) / q[0].sum())

    def error(rate):
        return calc(rate)[0, 5] - A

    if error(0) > 1e-10 or error(40) < 0:
        return None
    r = 0 if abs(error(0)) < 1e-10 else brentq(error, 0, 40)
    return r, calc(r)


def grid_fit():
    # A joint stress test with bounded residual frailty and a common pulse-response.
    d1 = clocks("M1")[0]
    states = []
    for D, window, order, carry in product(
        [0, 1, 4, 16, 32, d1], [0, 0.5, 1], [0.5, 1, 1.5, 2, 3], [0, 0.4, 0.7, 0.85]
    ):
        fit = hybrid_raw(D, window, order, carry)
        if fit is None:
            continue
        rate, x = fit
        xs = x[1:][:, [11, 25, 37]]
        probs = stat(xs)
        case6 = (C @ cell_risk(x[0, 11])) / K.sum()
        states.append(
            (
                {
                    "D": D,
                    "calendar": window,
                    "power": order,
                    "memory": carry,
                    "rate": rate,
                    "fraction_by6": case6,
                    "rd24": probs[1, 0] - probs[0, 0],
                    "deviance": deviance(probs, slice(None)),
                    "full_max": RET @ selection_envelope(D, 1)[:, 2] / RET.sum(),
                },
                xs,
            )
        )
    write("hybrid_grid", [s[0] for s in states])
    rows = []
    for i, held in enumerate(ARMS):
        mask = np.arange(4) != i
        options = []
        for info, xs in states:
            opt = minimize_scalar(
                lambda b, xs=xs, mask=mask: deviance(stat(xs, b), mask),
                bounds=(0.05, 5),
                method="bounded",
            )
            options.append((opt.fun, opt.x, info, xs))
        loss, b, info, xs = min(options, key=lambda item: item[0])
        pp = stat(xs, b)
        rows.append(
            dict(
                **info,
                held=held,
                train_deviance=loss,
                scale=b,
                test_deviance=deviance(pp, [i]),
                p24=pp[i, 0],
                p52=pp[i, 1],
                p76=pp[i, 2],
                rmse=np.sqrt(np.mean((pp[i] - Y[i] / N[i]) ** 2)),
            )
        )
    write("hybrid_loo", rows)


def bootstrap():
    # Paired resampling of the four independent arms. Fixed predictions only.
    rng = np.random.default_rng(178)
    from kinetics import COUNTS

    draws = np.stack([rng.multinomial(n, obs / n, 10000) for n, obs in zip(N, COUNTS)], axis=1)
    scores = {}
    for m, (q, r) in DEFAULT.items():
        _, x = clocks(m, q, r)
        p = stat(x[1:][:, [11, 25, 37]])
        pr = np.diff(np.c_[np.zeros(4), p, np.ones(4)], axis=1)
        scores[m] = -2 * np.sum(draws * np.log(np.maximum(1e-15, pr)), axis=(1, 2))
    arr = np.array(list(scores.values()))
    report = []
    for i, (m, d) in enumerate(scores.items()):
        ci = np.quantile(d - scores["M3"], [0.025, 0.5, 0.975])
        report.append(
            {
                "model": m,
                "lowest_fraction": np.mean(arr.argmin(0) == i),
                "vs_M3_low": ci[0],
                "vs_M3_median": ci[1],
                "vs_M3_high": ci[2],
            }
        )
    write("paired_resampling", report)

    # Aggregate fit summaries and sensitivity.
    def records(name):
        with (OUT / (name + ".csv")).open() as f:
            return list(csv.DictReader(f))

    summary = []
    for m in list(DEFAULT) + ["Hybrid"]:
        grid = (
            [r for r in records("model_grid") if r["model"] == m]
            if m != "Hybrid"
            else records("hybrid_grid")
        )
        folds = (
            [r for r in records("model_loo") if r["model"] == m]
            if m != "Hybrid"
            else records("hybrid_loo")
        )
        rd = np.array([float(r["rd24"]) for r in grid])
        summary.append(
            {
                "model": m,
                "held_deviance": sum(float(f["test_deviance"]) for f in folds),
                "held_rmse": np.sqrt(np.mean([float(f["rmse"]) ** 2 for f in folds])),
                "range_rd24_low": rd.min(),
                "range_rd24_high": rd.max(),
                "opportunities": len(grid),
                "best_in_sample_deviance": min(float(r["deviance"]) for r in grid),
            }
        )
    write("model_summary", summary)


if __name__ == "__main__":
    shared_observation()
    clinical_checks()
    recurrence()
    grid_fit()
    bootstrap()

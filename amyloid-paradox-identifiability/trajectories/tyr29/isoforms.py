"""Profile the effective response ratio and test what could identify a Tyr29 effect."""

import csv
import itertools
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import brentq, minimize, minimize_scalar
from scipy.stats import chi2

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "tau_pair"))
import pair as p

OUT = HERE / "results"
A, B, G = "1N4R", "2N4R", "KO_GFP"
S = p.gate(B)
L = p.gate(B, "location")
REF = p.invert(p.Q[A])
CUTOFF = chi2.ppf(0.95, 1)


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


POINTS = read("points.csv")


def points(form, cond):
    return np.array(
        [
            float(r["value"])
            for r in POINTS
            if r["form"] == form and r["condition"] == cond
        ]
    )


def check_symbols():
    rows = []
    for group in (A, B, G, "WT", "0N4R", "1N3R", "2N3R", "0N3R"):
        for cond in ("control", "amyloid", "basal"):
            v = points(group, cond)
            if not len(v):
                continue
            mu, se = (
                (p.MARKER[group], p.SEMARKER[group])
                if cond == "basal"
                else p.ACT["B5BC", group, cond]
            )
            rows.append(
                {
                    "group": group,
                    "condition": cond,
                    "symbols": len(v),
                    "symbol_mean": v.mean(),
                    "symbol_sem": v.std(ddof=1) / np.sqrt(len(v)),
                    "bar_mean": mu,
                    "bar_sem": se,
                    "min_symbol": v.min(),
                    "max_symbol": v.max(),
                }
            )
    return save("symbols.csv", rows)


def delete():
    groups = [points(g, c) for g in (A, B) for c in ("control", "amyloid")]
    rows = []
    for case in ("one per arm", "one 2N4R control", "one anywhere"):
        if case == "one anywhere":
            choices = [
                tuple(j if i == n else None for i in range(4))
                for n, g in enumerate(groups)
                for j in range(len(g))
            ]
        else:
            choices = itertools.product(
                *[
                    range(len(g)) if case == "one per arm" or i == 2 else (None,)
                    for i, g in enumerate(groups)
                ]
            )
        for omit in choices:
            vals = [
                np.delete(g, j).mean() if j is not None else g.mean()
                for g, j in zip(groups, omit)
            ]
            a, b, c, d = vals
            rows.append(
                {
                    "scenario": case,
                    "omitted": " ".join("-" if j is None else str(j + 1) for j in omit),
                    "loss_1N4R": a - b,
                    "loss_2N4R": c - d,
                    "gap_pp": a - b - c + d,
                }
            )
    return save("deletions.csv", rows)


def difference():
    rows = []
    for rho in (-0.5, 0, 0.5):
        for label, groups, w in [
            ("4R", [A, B], [1, -1]),
            ("3R", ["1N3R", "2N3R"], [1, -1]),
            ("4R minus 3R", [A, B, "1N3R", "2N3R"], [1, -1, -1, 1]),
        ]:
            effects = np.array([p.loss(i) for i in groups])
            ses = np.array([p.values(i)[2:] for i in groups])
            se = np.sqrt(np.sum(ses**2) - 2 * rho * np.prod(ses, axis=1).sum())
            rows.append(
                {
                    "comparison": label,
                    "rho": rho,
                    "gap_pp": effects @ w,
                    "approx_se_pp": se,
                }
            )
    return save("contrasts.csv", rows)


def loss_score(x1, x2, rho=0, use_gfp=True):
    # Profile the two true baseline means and optionally a shared background loss.
    # Given the simulator response X, mean exposed activity is (C-g)*(1-X).
    # Observed residual A-(C-g)*(1-X) has variance based on plotted SEMs.
    va, vb = 1 - x1, 1 - x2
    c, a, sc, sa = p.values(A)
    d, b, sd, sb = p.values(B)
    e1 = a - va * (c - p.G)
    e2 = b - vb * (d - p.G)
    w1 = 1 / (sa * sa + va * va * sc * sc - 2 * rho * va * sc * sa)
    w2 = 1 / (sb * sb + vb * vb * sd * sd - 2 * rho * vb * sd * sb)
    sg, sh = p.values(G)[2:]
    var = sg * sg + sh * sh - 2 * rho * sg * sh
    delta = (
        -(e1 * w1 * va + e2 * w2 * vb) / (va * va * w1 + vb * vb * w2 + 1 / var)
        if use_gfp
        else 0
    )
    return (e1 + va * delta) ** 2 * w1 + (
        e2 + vb * delta
    ) ** 2 * w2 + delta**2 / var, p.G + delta


def score(rate, ratio, gate=S, rho=0, decay=5, recovery=120, time=60, use_gfp=True):
    one = p.response(rate, "pulse", decay, recovery, time)
    two = p.response(rate * gate * ratio, "pulse", decay, recovery, time)
    return loss_score(one, two, rho, use_gfp)[0]


def fit(ratio, gate=S, rho=0, decay=5, recovery=120, time=60, use_gfp=True):
    # Search on a common rate scale so fast-decay cases with high rates remain possible.
    args = (ratio, gate, rho, decay, recovery, time, use_gfp)

    def objective(logk):
        return score(np.exp(logk), *args)

    result = minimize_scalar(
        objective, bounds=(-18, 9), method="bounded", options={"xatol": 2e-7}
    )
    k = np.exp(result.x)
    if score(0, *args) < result.fun:
        k = 0.0
    one = p.response(k, "pulse", decay, recovery, time)
    two = p.response(k * gate * ratio, "pulse", decay, recovery, time)
    q, g = loss_score(one, two, rho, use_gfp)
    return {
        "ratio": ratio,
        "score": q,
        "k1": k,
        "k2": k * gate * ratio,
        "background_pp": g,
        "one_fraction": one,
        "two_fraction": two,
    }


def marker_score(gate):
    return (p.MARKER[B] - gate * p.MARKER[A]) ** 2 / (
        p.SEMARKER[B] ** 2 + gate**2 * p.SEMARKER[A] ** 2
    )


def relaxed(ratio):
    # Profile the basal signal ratio using its own two observed means and SEMs.
    def objective(gate):
        return fit(ratio, gate=gate)["score"] + marker_score(gate)

    opt = minimize_scalar(objective, bounds=(0.05, 1.8), method="bounded")
    result = fit(ratio, gate=opt.x)
    result["score"] = opt.fun
    return result


def free_fit(rho=0, use_gfp=True):
    # Compare with separately optimized nonnegative functional effects. The
    # effects need no kinetic assumptions until converted into forward rates.
    result = minimize(
        lambda v: loss_score(v[0], v[1], rho, use_gfp)[0],
        (0.15, 0.12),
        bounds=((0, 0.999), (0, 0.999)),
        method="L-BFGS-B",
        tol=1e-12,
    )
    if not result.success:
        raise RuntimeError(result.message)
    return result.x, result.fun


def profiles():
    scenarios = [
        ("reference", {}),
        ("with location", {"gate": S * L}),
        ("equal susceptibility", {"gate": 1.0}),
        ("negative correlation", {"rho": -0.5}),
        ("positive correlation", {"rho": 0.5}),
        ("fixed background", {"use_gfp": False}),
        ("marker uncertainty", {}),
        ("less precise summaries", {}),
    ]
    rows = []
    for name, args in scenarios:
        calculate = relaxed if name == "marker uncertainty" else fit
        factor = 2 if name == "less precise summaries" else 1
        best, minimum = free_fit(args.get("rho", 0), args.get("use_gfp", True))
        best_ratio = p.invert(best[1]) / (p.invert(best[0]) * args.get("gate", S))
        ref = calculate(best_ratio, **args)
        if abs(ref["score"] - minimum) > 1e-6:
            raise RuntimeError("Independent rates and profile minimum differ")
        equal = calculate(1, **args)

        def distance(r, calculate=calculate, args=args, ref=ref, factor=factor):
            return (calculate(r, **args)["score"] - ref["score"]) / factor - CUTOFF

        high = 1.0
        while distance(high) < 0 and high < 64:
            high *= 2
        upper = brentq(distance, 0, high, xtol=1e-6) if distance(high) >= 0 else "open"
        rows.append(
            {
                "scenario": name,
                "ratio_best": best_ratio,
                "score_best": ref["score"] / factor,
                "score_equal": equal["score"] / factor,
                "increase_equal": (equal["score"] - ref["score"]) / factor,
                "ratio_upper": upper,
                "reference_cutoff": CUTOFF,
                "includes_equal": int(distance(1) <= 0),
            }
        )
    save("bounds.csv", rows)
    curves = []
    for label, gate in [
        ("reference", S),
        ("with location", S * L),
        ("equal susceptibility", 1.0),
    ]:
        q0 = fit(0, gate=gate)["score"]
        for r in np.linspace(0, 2, 101):
            item = fit(r, gate=gate)
            curves.append(dict(scenario=label, **item, increase=item["score"] - q0))
    return save("profile.csv", curves)


def time_sensitivity():
    rows = []
    for time in (60, 80):
        for d in (2, 5, 10, 20):
            for h in (30, 60, 120, 240):
                args = {"time": time, "decay": d, "recovery": h}
                null = fit(0, **args)
                equal = fit(1, **args)
                rows.append(
                    {
                        "time": time,
                        "decay": d,
                        "recovery": h,
                        "rate_zero": null["k1"],
                        "rate_equal": equal["k1"],
                        "score_zero": null["score"],
                        "score_equal": equal["score"],
                        "difference": equal["score"] - null["score"],
                    }
                )
    return save("timing.csv", rows)


def pulse_at(m, amplitude, half):
    return (
        amplitude * min(m / p.sim.PEAK, 1.0) * np.exp2(-max(m - p.sim.PEAK, 0) / half)
    )


def alternatives(extra=2.0):
    # This numerical witness is conditional on the prior 2 pp illustration.
    # It is kept separate from the fit above, which uses the observed means.
    g = p.G
    ratio = p.invert(extra / p.H[B]) / (REF * S)
    exponent = 1 + np.log(ratio) / np.log(S)
    duration = brentq(lambda d: p.H[B] * p.response(REF * S, decay=d) - extra, 0.02, 5)
    models = [
        ("1N4R reference", A, 1.0, 1.0, 5.0, 1.0),
        ("shared peak and duration", B, 1.0, 1.0, 5.0, 1.0),
        ("smaller peak", B, ratio, 1.0, 5.0, 1.0),
        ("weaker coupling", B, 1.0, ratio, 5.0, 1.0),
        ("shorter duration", B, 1.0, 1.0, duration, 1.0),
        ("steeper Ser262 dependence", B, 1.0, 1.0, 5.0, exponent),
    ]
    rows = []
    traces = []
    for label, group, amp, gain, half, power in models:
        k = REF * p.gate(group) ** power * gain * amp
        tseries = p.sites.trajectory("pulse", k, 120, pulse_half=half)
        predicted = g + p.H[group] * tseries[-1]
        swap = g + p.H[group] * p.response(REF * p.gate(group) ** power * gain)
        rows.append(
            {
                "scenario": label,
                "form": group,
                "relative_peak": amp,
                "relative_coupling": gain,
                "decay_half_min": half,
                "Ser262_power": power,
                "loss_pp": predicted,
                "observed_pp": p.loss(group),
                "gap_to_reference_pp": p.loss(A) - predicted,
                "loss_with_reference_pulse_pp": swap,
                "change_on_equalizing_pulse_pp": swap - predicted,
            }
        )
        for m, x in enumerate(tseries):
            traces.append(
                {
                    "scenario": label,
                    "form": group,
                    "minute": m,
                    "relative_pY29": pulse_at(m, amp, half),
                    "extra_loss_pp": p.H[group] * x,
                }
            )
    save("traces.csv", traces)
    return save("alternatives.csv", rows)


def estimate_gap():
    # Matched 1N4R mean with a fixed GFP background. This forward calculation
    # retains the observed baseline activity in each arm.
    rows = []
    for rule in ("constant", "Ser262", "Ser262/location"):
        for r in (
            0.0,
            0.1,
            p.invert(2 / p.H[B]) / (REF * S),
            0.2,
            0.25,
            0.5,
            0.75,
            1.0,
            1.5,
            2.0,
        ):
            pred = p.G + p.H[B] * p.response(REF * p.gate(B, rule) * r)
            rows.append(
                {
                    "gate": rule,
                    "relative_effective_trigger": r,
                    "loss_1N4R": p.loss(A),
                    "loss_2N4R": pred,
                    "predicted_gap_pp": p.loss(A) - pred,
                    "observed_gap_pp": p.loss(A) - p.loss(B),
                }
            )
    return save("gap.csv", rows)


def ratios():
    # Rescaling a pulse by an isoform-specific downstream multiplier has an
    # exactly equivalent response at every time. Check this over a large grid.
    rows = []
    for r in (0.05, 0.1, 0.25, 0.5, 1.0, 1.5):
        for d in (2, 5, 10, 20):
            for h in (30, 60, 120, 240):
                k = p.invert(p.Q[A], "pulse", d, h)
                times = np.array([1, 2, 5, 10, 15, 30, 45, 60])
                x = np.array(
                    [p.response(k * S * r, "pulse", d, h, float(m)) for m in times]
                )
                # Independent implementation with the change in coupling
                # applied first and a unit-height input.
                y = p.sites.trajectory("pulse", k * r * S, h, pulse_half=d)[times]
                rows.append(
                    {
                        "effective_ratio": r,
                        "decay": d,
                        "recovery": h,
                        "peak_ratio_model1": r,
                        "peak_ratio_model2": 1.0,
                        "sensitivity_ratio_model1": 1.0,
                        "sensitivity_ratio_model2": r,
                        "max_activity_difference_pp": p.H[B] * np.max(np.abs(x - y)),
                    }
                )
    return save("equivalence.csv", rows)


def main():
    for run in (
        check_symbols,
        delete,
        difference,
        profiles,
        time_sensitivity,
        alternatives,
        estimate_gap,
        ratios,
    ):
        print(run.__name__, len(run()))


if __name__ == "__main__":
    main()

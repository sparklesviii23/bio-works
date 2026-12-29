"""[IN-SILICO SIMULATION] Exposure, detection, frailty, immune and drainage clocks."""

import csv
from functools import lru_cache
from itertools import product
from pathlib import Path

import numpy as np
from scipy.optimize import brentq, minimize_scalar
from scipy.signal import lfilter
from scipy.special import xlogy

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "results"
OUT.mkdir(exist_ok=True)
SIM, BOUND, HUMAN = "[IN-SILICO SIMULATION]", "[INFERRED BOUND]", "[OBSERVED HUMAN TRIAL]"


def read(name):
    with (ROOT / "data" / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


def write(name, rows, label=SIM):
    records = [{"label": label, **r} for r in rows]
    with (OUT / (name + ".csv")).open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=records[0])
        w.writeheader()
        w.writerows(records)


TB = read("tb6")
ARMS = [r["arm"] for r in TB]
N = np.array([int(r["n"]) for r in TB])
Y = np.array([[int(r[f"e{w}"]) for w in [24, 52, 76]] for r in TB])
COUNTS = np.diff(np.c_[np.zeros(4), Y, N], axis=1)
CELLS = read("baseline_cells")
C = np.array([int(r["n"]) for r in CELLS])
K = np.array([int(r["first"]) for r in CELLS])
H = -np.log1p(-K / C)
EARLY = 259
A = brentq(lambda a: C @ (-np.expm1(-a * H)) - EARLY, 0, 1)
T = np.arange(0, 76, 2)
PROTOCOL = read("schedules")
U = np.array([[float(r[f"w{t}"]) if t < 24 else float(t % 4 == 0) for t in T] for r in PROTOCOL])
G = np.array([r["copies"] for r in CELLS])


# Transport the conditional MRI distribution, using known allele counts in each arm.
def weights():
    w = np.zeros((4, len(C)))
    for i, r in enumerate(TB):
        missing = N[i]
        for j in range(3):
            mask = G == str(j)
            n = int(r[f"g{j}"])
            w[i, mask] = n * C[mask] / C[mask].sum()
            missing -= n
        w[i] += missing * C / C.sum()
    return w


W = weights()


def cell_risk(clock, scale=1.0):
    return -np.expm1(-H * np.asarray(clock)[..., None] * scale)


def stat(clock, scale=1.0):
    return np.einsum("atc,ac->at", cell_risk(clock, scale), W) / N[:, None]


def hazard(z, model, rate=0.0, power=1.0, memory=0.0):
    """Two-week grid. A single physical release signal feeds distinct nonlinearities."""
    prior = np.cumsum(z, axis=-1) - z
    if model in ["M1", "M4", "M4x"]:
        return z.copy()
    if model == "M2":
        active_epitope = np.exp(-rate * prior)
        stimulus = active_epitope * z**power
        return lfilter([1 - memory], [1, -memory], stimulus, axis=-1)
    if model == "M3":
        released = np.exp(-rate * prior) * (-np.expm1(-rate * z))
        burden = lfilter([1], [1, -memory], released, axis=-1)
        return burden**power
    raise ValueError(model)


@lru_cache(maxsize=256)
def observe(
    study="pooled",
    duration=58 / 7,
    prompt=0.2,
    week4=None,
    stop=True,
    attrition=0.0,
    final_scan=None,
):
    """[IN-SILICO SIMULATION] Upper triangular onset-to-scan operator.

    Detection at a prompt unscheduled visit or at first accessible scheduled scan.
    Onset is placed one week into each two-week bin. PET switch eligibility thins
    future onset intensity. It is not applied a second time at detection.
    """
    if week4 is None:
        week4 = 0.16 if study == "pooled" else 1.0
    if final_scan is None:
        final_scan = 1.0 if study == "pooled" else 0.0
    m = np.zeros((38, 38))
    for j, t in enumerate(T):
        reach = (1 - attrition) ** (t / 76)
        if stop:
            reach *= 1 if t < 24 else 0.83 if t < 52 else 0.53
        m[j, j] = reach * prompt
        waiting = reach * (1 - prompt)
        for visit, prob in [(4, week4), (12, 1.0), (24, 1.0), (52, 1.0), (76, final_scan)]:
            if visit <= t:
                continue
            persist = 2 ** (-(visit - (t + 1)) / duration)
            m[j, visit // 2 - 1] += waiting * prob * persist
            waiting *= 1 - prob
    return m


def operator(study, setting):
    return np.eye(38) if setting == "complete" else observe(study, **setting)


def clocks(model, power=1.0, memory=0.0, setting=None, arms=U):
    """Calibrate only against pooled timing. No ALZ 6 event or PET readout used."""
    if setting is None:
        setting = {}
    z = np.vstack([U[0], arms])
    pool, trial = operator("pooled", setting), operator("tb6", setting)

    def measured(rate):
        h = hazard(z, model, rate, power, memory)
        return np.vstack([h[0] @ pool, h[1:] @ trial])

    def frac(rate):
        a = measured(rate)[0]
        return a[:6].sum() / a.sum()

    if model in ["M2", "M3"]:
        lo, hi = 1e-6, 40.0
        if (frac(lo) - A) * (frac(hi) - A) > 0:
            raise ValueError("early landmark outside reachable range")
        rate = brentq(lambda d: frac(d) - A, lo, hi)
    else:
        rate = 0.0
    q = measured(rate)
    a = q[0, :6].sum() / q[0].sum()
    if model == "M4x":
        rate = a * (1 - A) / (A * (1 - a))
        q[:, 6:] *= rate
    x = np.cumsum(q, axis=1) / q[0].sum()
    if model == "M1":
        # Gamma Laplace transform with cell-specific shape and common scale.
        if a >= A:
            raise ValueError("too many early detections for gamma enrichment")
        logd = brentq(lambda logd: np.log1p(np.exp(logd) * a) / np.log1p(np.exp(logd)) - A, -25, 40)
        rate = np.exp(logd)
        x = np.log1p(rate * x) / np.log1p(rate)
    return rate, x


def deviance(probs, subset):
    """Multinomial first-event bins plus no recorded event, in fixed safety sets."""
    pr = np.diff(np.c_[np.zeros(4), probs, np.ones(4)], axis=1)
    if np.min(pr) < -1e-11:
        raise ValueError("invalid probabilities")
    return 2 * np.sum(xlogy(COUNTS, COUNTS / N[:, None] / np.maximum(pr, 1e-15))[subset])


def summarize(model, q, r, setting=None):
    rate, x = clocks(model, q, r, setting)
    p = cell_risk(x[0]) @ C
    clocks_tb = x[1:][:, [11, 25, 37]]
    fitted = stat(clocks_tb)
    return {
        "model": model,
        "power": q,
        "memory": r,
        "parameter": rate,
        "early": p[5],
        "six": p[11],
        "thirteen": p[25],
        "standard24": fitted[0, 0],
        "modified24": fitted[1, 0],
        "skipping24": fitted[2, 0],
        "cmax24": fitted[3, 0],
        "rd24": fitted[1, 0] - fitted[0, 0],
        "deviance": deviance(fitted, slice(None)),
        "rmse": np.sqrt(np.mean((Y / N[:, None] - fitted) ** 2)),
    }, clocks_tb


DEFAULT = {
    "M1": (1.0, 0.0),
    "M2": (1.5, 0.25),
    "M3": (2.0, 0.5),
    "M4": (1.0, 0.0),
    "M4x": (1.0, 0.0),
}


def evaluate():
    predictions = []
    timing = []
    grid = []
    valid = []
    loo = []
    summary = []
    genotypes = []
    for model, (q0, r0) in DEFAULT.items():
        row, xx = summarize(model, q0, r0)
        summary.append(row)
        f = stat(xx)
        for i, arm in enumerate(ARMS):
            for j, week in enumerate([24, 52, 76]):
                predictions.append(
                    {
                        "model": model,
                        "arm": arm,
                        "week": week,
                        "predicted": f[i, j],
                        "observed": Y[i, j] / N[i],
                        "observed_label": HUMAN,
                    }
                )
            for g in range(3):
                mask = G == str(g)
                pred = cell_risk(xx[i, -1])[mask] @ C[mask] / C[mask].sum()
                genotypes.append(
                    {
                        "model": model,
                        "arm": arm,
                        "copies": g,
                        "predicted": pred,
                        "observed_label": HUMAN,
                        "reported_n": TB[i]["g" + str(g)],
                        "reported_events": TB[i]["e" + str(g)],
                    }
                )
        _, x = clocks(model, q0, r0)
        for idx in range(19):
            timing.append(
                {
                    "model": model,
                    "interval": idx + 1,
                    "expected_cases": cell_risk(x[0, idx * 2 + 1]) @ C,
                }
            )
        settings = (
            list(
                product(
                    [0.5, 0.75, 1, 1.25, 1.5, 2, 2.5, 3], [0, 0.15, 0.25, 0.4, 0.5, 0.65, 0.8, 0.9]
                )
            )
            if model in ["M2", "M3"]
            else [(1.0, 0.0)]
        )
        profiles = []
        for q, r in settings:
            try:
                result, xx = summarize(model, q, r)
            except ValueError:
                valid.append({"model": model, "power": q, "memory": r, "feasible": 0})
                continue
            grid.append(result)
            valid.append({"model": model, "power": q, "memory": r, "feasible": 1})
            profiles.append((q, r, xx))
        for i, arm in enumerate(ARMS):
            train = np.arange(4) != i
            choices = []
            for q, r, xx in profiles:
                opt = minimize_scalar(
                    lambda b, xx=xx, train=train: deviance(stat(xx, b), train),
                    bounds=(0.05, 5),
                    method="bounded",
                )
                choices.append((opt.fun, q, r, opt.x, xx))
            d, q, r, b, xx = min(choices, key=lambda a: a[0])
            fit = stat(xx, b)
            loo.append(
                {
                    "model": model,
                    "held": arm,
                    "power": q,
                    "memory": r,
                    "scale": b,
                    "train_deviance": d,
                    "test_deviance": deviance(fit, [i]),
                    "p24": fit[i, 0],
                    "p52": fit[i, 1],
                    "p76": fit[i, 2],
                    "rmse": np.sqrt(np.mean((fit[i] - Y[i] / N[i]) ** 2)),
                }
            )
    for file, rows in [
        ("model_primary", summary),
        ("model_predictions", predictions),
        ("model_genotypes", genotypes),
        ("model_timing", timing),
        ("model_grid", grid),
        ("model_feasible", valid),
        ("model_loo", loo),
    ]:
        write(file, rows)
    return summary


def surveillance():
    rows = []
    grid = []
    stress = []

    def add(name, h):
        a = h[:6].sum() / h.sum()
        early = C @ cell_risk(a)
        rows.append(
            {
                "scenario": name,
                "early_share_drive": a,
                "expected_cases": early,
                "remaining": EARLY - early,
                "late_multiplier_required": a * (1 - A) / ((1 - a) * A),
            }
        )

    eq = (T % 4 == 0).astype(float)
    add("Equal challenges", eq)
    add("Standard nominal mass", U[0])
    add("PET stopping proxy only", U[0] @ observe(prompt=1))
    add("Scan proxy only", U[0] @ observe(stop=False))
    add("Both proxies", U[0] @ observe())
    add("Equal plus both proxies", eq @ observe())
    add("All stop after interval 6", U[0] * (T < 24))
    for w4, dm, prompt, attr, stop in product(
        [0, 0.16, 0.5, 1], [2, 4, 58 / 7, 12, 24], [0, 0.2, 0.5, 1], [0, 0.15, 0.35], [False, True]
    ):
        s = {"week4": w4, "duration": dm, "prompt": prompt, "attrition": attr, "stop": stop}
        for name, h in [("mass", U[0]), ("equal", eq)]:
            v = h @ observe(**s)
            a = v[:6].sum() / v.sum()
            grid.append(
                dict(
                    drive=name,
                    **s,
                    a=a,
                    expected=C @ cell_risk(a),
                    implied_late_multiplier=a * (1 - A) / ((1 - a) * A),
                )
            )
    for scenario, setting in [
        ("default", {}),
        ("full", "complete"),
        ("no_switch", {"stop": False}),
        ("short_visibility", {"duration": 4}),
        ("long_visibility", {"duration": 16}),
        ("final_mri", {"final_scan": 1}),
        ("all_week4", {"week4": 1}),
        ("extra_loss", {"attrition": 0.35}),
    ]:
        for model, (q, r) in DEFAULT.items():
            try:
                result, _ = summarize(model, q, r, setting)
            except ValueError:
                continue
            stress.append({"observation": scenario, **result})
    write("surveillance", rows)
    write("surveillance_grid", grid)
    write("observation_sensitivity", stress)


if __name__ == "__main__":
    evaluate()
    surveillance()

"""Descriptive comparison of group contrast shapes. No patient-level inference."""

import csv
from dataclasses import replace
from itertools import product
from pathlib import Path

import numpy as np

from model import SV, Case, paired

ROOT = Path(__file__).parent
OBS = "[OBSERVED HUMAN TRIAL]"
SIM = "[IN-SILICO SIMULATION]"
BOUND = "[INFERRED BOUND]"
CLIN = ["CDR-SB", "ADAS-Cog14"]
NG = "CSF_neurogranin"
OUTCOMES = CLIN + [NG]


def read(name, folder="data"):
    with (ROOT / folder / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


def write(name, rows, label=SIM):
    def fmt(x):
        return f"{x:.10g}" if isinstance(x, (float, np.floating)) else x

    with (ROOT / "results" / (name + ".csv")).open("w") as f:
        writer = csv.DictWriter(f, fieldnames=["evidence", *rows[0]], lineterminator="\n")
        writer.writeheader()
        for row in rows:
            writer.writerow({"evidence": label, **{k: fmt(v) for k, v in row.items()}})


DATA = read("trial")
DAYS = np.unique([int(r["week"]) * 7 for r in DATA])
REF = [Case(bridge=i) for i in [1, 2, 3]]


def observed(ep):
    rows = [r for r in DATA if r["endpoint"] == ep]

    def field(name):
        return np.array([float(r[name]) for r in rows])

    se = np.array(
        [
            (float(r["hi"]) - float(r["lo"])) / 3.92
            if r["hi"]
            else np.hypot(float(r["se_placebo"]), float(r["se_treated"]))
            for r in rows
        ]
    )
    return {
        "y": field("gap"),
        "se": se,
        "index": np.searchsorted(DAYS, field("week") * 7),
        "months": field("month").astype(int),
        "weeks": field("week").astype(int),
        "control": field("placebo"),
    }


def regression(x, y, se, rho=0.0, train=None, limit=np.inf):
    """Generalized least squares with nonnegative scale and no intercept."""
    if train is None:
        train = np.ones(len(y), bool)
    cov = (
        se[:, None]
        * se[None, :]
        * rho ** np.abs(np.subtract.outer(np.arange(len(y)), np.arange(len(y))))
    )
    W = np.linalg.inv(cov[np.ix_(train, train)])
    z = x[:, train]
    beta = (z @ (W @ y[train])) / np.maximum((z @ W * z).sum(1), 1e-22)
    beta = np.clip(beta, 0.0, limit)
    fitted = beta[:, None] * x
    e = (fitted - y)[:, train]
    return beta, fitted, (e @ W * e).sum(1)


def fit(cases, d, marker="injury", rho=0.0, omit=(), cap=True):
    """Return scores and predictions. Omit whole nominal visits across endpoints."""
    scores = np.zeros(len(cases))
    out = {}
    for ep in OUTCOMES:
        obs = observed(ep)
        x = d[marker if ep == NG else "active"][:, obs["index"]]
        limit = np.inf
        if cap and ep in CLIN:
            starting = np.array([c.reserve * (1 - c.r0) for c in cases])
            last = np.flatnonzero(~np.isin(obs["months"], omit))[-1]
            loss = starting - d["placebo"]["A"][:, obs["index"][last]]
            limit = obs["control"][last] / loss
        keep = ~np.isin(obs["months"], omit)
        beta, pred, error = regression(x, obs["y"], obs["se"], rho, keep, limit)
        scores += error
        out[ep] = {
            "pred": pred,
            "beta": beta,
            "error": error,
            "z": (pred - obs["y"]) / obs["se"],
            "cap": limit,
        }
    return scores, out


def grid():
    # Separate targeted checks below vary recovery, structural rate and queue length.
    cases = []
    for b in (1, 2, 3):
        for on, r, u, s in product(
            [0.1, 0.25, 0.5, 1, 1.5, 2, 3, 4, 6, 9, 12],
            [0.0005, 0.002, 0.005, 0.01, 0.02, 0.04, 0.08] if b != 2 else [0.01],
            [0.3, 0.6, 0.9],
            [0.35, 0.65, 0.95],
        ):
            cases.append(Case(bridge=b, onset=on, r=r, relief=u, removable=s))
    return cases


def descriptor(c):
    return {
        "bridge": c.bridge,
        "onset_months": c.onset,
        "initial_stalled": c.r0,
        "relief": c.relief,
        "removable": c.removable,
    }


def selected(cases, score, b):
    idx = np.array([i for i, c in enumerate(cases) if c.bridge == b])
    return idx[score[idx].argmin()]


def summarize(cases, d, marker, rho, cap, s, f, idx):
    return [
        dict(
            **descriptor(cases[i]),
            marker=marker,
            rho=rho,
            capped=int(cap),
            score=s[i],
            cdr_score=f[CLIN[0]]["error"][i],
            adas_score=f[CLIN[1]]["error"][i],
            ng_score=f[NG]["error"][i],
            cdr_scale=f[CLIN[0]]["beta"][i],
            adas_scale=f[CLIN[1]]["beta"][i],
            ng_scale=f[NG]["beta"][i],
            composition_share_18=d["composition"][i, -1] / d["active"][i, -1],
            sv2a_gap_18_pp=100 * d["structural"][i, -1],
            peak_abs_z=max(abs(f[ep]["z"][i]).max() for ep in OUTCOMES),
        )
        for i in idx
    ]


def trials():
    cases = grid()
    d = paired(cases, DAYS)
    a = paired(REF, DAYS)
    scores, profiles, held, predictions, best, chosen = [], [], [], [], [], {}
    early = []
    for marker in ("injury", "structural"):
        s, f = fit(cases, d, marker)
        early_ids = [
            selected(cases, np.where([c.onset <= 2 for c in cases], s, np.inf), b)
            for b in (1, 2, 3)
        ]
        early.extend(summarize(cases, d, marker, 0.0, True, s, f, early_ids))
        scores.extend(summarize(cases, d, marker, 0.0, True, s, f, range(len(cases))))
        for rho, cap in [(0.0, True), (0.5, True), (0.85, True), (0.0, False)]:
            sm, fm = fit(cases, d, marker, rho, cap=cap)
            ids = [selected(cases, sm, b) for b in [1, 2, 3]]
            best.extend(summarize(cases, d, marker, rho, cap, sm, fm, ids))
        sr, fr = fit(REF, a, marker)
        profiles.extend(summarize(REF, a, marker, 0.0, True, sr, fr, range(3)))
        for b in (1, 2, 3):
            i = selected(cases, s, b)
            if marker == "injury":
                chosen[b] = cases[i]
            for label, ix, fitdata in [("reference", b - 1, fr), ("grid", i, f)]:
                for ep in OUTCOMES:
                    obs = observed(ep)
                    for k, mo in enumerate(obs["months"]):
                        predictions.append(
                            {
                                "model": label,
                                "bridge": b,
                                "marker": marker,
                                "endpoint": ep,
                                "month": mo,
                                "week": obs["weeks"][k],
                                "predicted_gap": fitdata[ep]["pred"][ix, k],
                                "working_se": obs["se"][k],
                                "standardized_error": fitdata[ep]["z"][ix, k],
                            }
                        )
        for month in range(3, 19, 3):
            sc, ff = fit(cases, d, marker, omit=[month])
            for b in (1, 2, 3):
                i = selected(cases, sc, b)
                for ep in OUTCOMES:
                    for k in np.flatnonzero(observed(ep)["months"] == month):
                        held.append(
                            dict(
                                **descriptor(cases[i]),
                                marker=marker,
                                month=month,
                                endpoint=ep,
                                prediction=ff[ep]["pred"][i, k],
                                z=ff[ep]["z"][i, k],
                            )
                        )
    for name, result in [
        ("grid", scores),
        ("reference", profiles),
        ("held_out", held),
        ("fitted", predictions),
        ("best", best),
    ]:
        write(name, result)
    cv = []
    for b, marker in product([1, 2, 3], ["injury", "structural"]):
        vals = [r for r in held if r["bridge"] == b and r["marker"] == marker]
        cv.append(
            dict(
                bridge=b,
                marker=marker,
                held_out_sum_z2=sum(r["z"] ** 2 for r in vals),
                **{
                    ep + "_rmse": np.sqrt(
                        np.mean(
                            [
                                (r["z"] * se) ** 2
                                for r, se in zip(
                                    [r for r in vals if r["endpoint"] == ep],
                                    observed(ep)["se"],
                                    strict=True,
                                )
                            ]
                        )
                    )
                    for ep in OUTCOMES
                },
            )
        )
    write("validation", cv)
    write("early", early)
    return chosen


def controls():
    rows = []
    # Common treatment scaling for independent marker shape checks at observed visits only.
    d = paired(REF, DAYS)
    for ep in ["CSF_p-tau181", "plasma_p-tau181", "plasma_GFAP", NG]:
        obs = observed(ep)
        for link, x in [
            ("input", d["treated"]["relief"][0]),
            ("rate", d["injury"][0]),
            ("stock", d["structural"][0]),
        ]:
            share = x[obs["index"]]
            pred = obs["y"][-1] * share / share[-1]
            for k, mo in enumerate(obs["months"]):
                rows.append(
                    {
                        "endpoint": ep,
                        "link": link,
                        "month": mo,
                        "anchored": mo == 18,
                        "prediction": pred[k],
                        "residual": pred[k] - obs["y"][k],
                    }
                )
    write("marker_checks", rows)
    # A curvature contrast retaining the FDA week spacing, in points per 13 weeks.
    c = observed(CLIN[0])
    w = np.array([0, 0, -13 / 14, 13 / 14 + 13 / 26, 0, -13 / 26])
    curves = []
    for rho in [0, 0.5, 0.85, 0.95]:
        v = w * c["se"]
        se = np.sqrt(v @ (rho ** abs(np.subtract.outer(np.arange(6), np.arange(6)))) @ v)
        curves.append({"rho": rho, "bend": w @ c["y"], "working_se": se, "z": w @ c["y"] / se})
    write("bend", curves, BOUND)
    # Day-one arrest of growth with no removal of existing aggregates.
    rows = []
    t = np.r_[0, c["weeks"]] * 7 / 365.25
    for g in [0.08, 0.14, 0.22]:
        protection = 1 - (np.exp(-g * t[:-1]) - np.exp(-g * t[1:])) / (g * np.diff(t))
        bound = np.cumsum(protection * np.diff(np.r_[0, c["control"]]))
        for mo, q in zip(c["months"], bound):
            rows.append({"growth": g, "month": mo, "full_share": q})
    write("tau_arrest", rows, BOUND)
    cases = []
    for c in REF:
        for v in [0.25, 1, 24, 168] if c.bridge != 2 else [0.25, 3, 30, 180]:
            for rate, g in product(
                [-np.log(0.944) / 2, SV, -np.log(0.928) / 2], [0.08, 0.14, 0.22]
            ):
                cases.append(
                    replace(
                        c,
                        rate=rate,
                        growth=g,
                        **({"recovery_h": v} if c.bridge != 2 else {"residence_d": v}),
                    )
                )
    d = paired(cases, DAYS)
    s, f = fit(cases, d)
    checks = summarize(cases, d, "injury", 0.0, True, s, f, range(len(cases)))
    for c, row in zip(cases, checks):
        row.update(
            rate=c.rate,
            growth=c.growth,
            recovery_h=c.recovery_h if c.bridge != 2 else "",
            queue_days=c.residence_d if c.bridge == 2 else "",
        )
    write("sensitivity", checks)
    d = paired([REF[1]], DAYS, downstream_only=True)
    write(
        "downstream_only",
        [
            {"day": day, "active_gap": d["active"][0, i], "structural_gap": d["structural"][0, i]}
            for i, day in enumerate(DAYS)
        ],
    )

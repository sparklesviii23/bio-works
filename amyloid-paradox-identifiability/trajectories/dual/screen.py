"""Sensitivity over alternative kinetics. The draws are design points, not simulated people."""

from itertools import combinations

import numpy as np

from analysis_dual import OUT, SEED, save
from model import (
    ALL,
    BASE,
    FU,
    MARKERS,
    OBS,
    TARGET,
    TT,
    V,
    calibrate,
    rms,
    run,
)

N = 4096


def parameters(n=N):
    rng = np.random.default_rng(SEED)

    def log(low, high):
        return np.exp(rng.uniform(np.log(low), np.log(high), n))

    def lin(low, high):
        return rng.uniform(low, high, n)

    # First half has equal turnover. Second half relaxes this assumption.
    rf = log(0.15, 1.0)
    rc = log(0.1, 1.2)
    rc[: n // 2] = rf[: n // 2]
    return dict(
        BASE,
        rf=rf,
        rc=rc,
        capture=log(0.05, 4.0),
        release=log(0.02, 0.5),
        eta=lin(0, 1),
        rho=lin(0, 1),
        hs=log(0.25, 6),
        hr=log(0.5, 8),
        ht=log(2, 24),
        plaque=lin(0, 1),
        growth=lin(-5, 0.6),
        feedback=lin(0, 0.35),
    )


def solve(x, y):
    # Enumerate active sets of 2 or 3 columns in a batched nonnegative regression.
    # Shape [draw, time, feature]. Keep zero if every coefficient would be negative.
    n, _, d = x.shape
    best = np.zeros((n, d))
    err = np.full(n, float(y @ y))
    for j in range(1, d + 1):
        for cols in combinations(range(d), j):
            w = x[:, :, cols]
            coef = np.linalg.pinv(w, rcond=1e-10) @ y
            score = np.sum((np.einsum("ntd,nd->nt", w, coef) - y) ** 2, axis=1)
            use = (score < err) & (coef >= 0).all(axis=1)
            err[use] = score[use]
            best[use] = 0
            best[np.ix_(use, cols)] = coef[use]
    return best


def long_check(e, l):
    # e,l have shape [draw, month]. Fit a common untreated background only through 36.
    t = ALL / 18
    groups = np.r_[V["t"], FU["early"][:3], V["p"], FU["delayed"][:3]]
    target = groups + np.c_[e[:, :9], l[:, :9]]
    out = {}
    for name, c in [("switch", np.maximum(t - 1, 0)), ("smooth", t * t)]:
        base = np.c_[t, c, -np.expm1(-12 * np.log(2) * t)]
        z = np.tile(base[:9], (2, 1))
        co = target @ np.linalg.pinv(z).T
        pred = co @ base[9:].T - e[:, 9:]
        out[name + "_arms"] = rms(co @ z.T - target, 1)
        out[name + "_long"] = rms(pred - FU["early"][3:], 1)
        out[name + "_60"] = pred[:, -1]
    return out


def profile(x, d, off):
    y = V["gap"]
    b = solve(x[:, :6], y)
    core = np.einsum("ntd,nd->nt", x[:, :6], b)
    early = np.einsum("ntd,nd->nt", x, b)
    late = np.einsum("ntd,nd->nt", d, b)
    after = early[:, 6:9] - late[:, 6:9]
    stopped = np.einsum("nd,nd->n", off, b)
    loo = np.zeros_like(core)
    for i in range(6):
        use = np.arange(6) != i
        held = solve(x[:, :6][:, use], y[use])
        loo[:, i] = np.sum(x[:, i] * held, axis=1)
    return dict(
        fit=rms(core - y, 1),
        loo=rms(loo - y, 1),
        extension=rms(after - OBS, 1),
        tau18=x[:, 5, -1] * b[:, -1],
        gap36=after[:, -1],
        off36=stopped,
        **long_check(early, late),
    )


def quant(a, use):
    return np.percentile(a[use], [5, 50, 95]) if use.any() else None


def result(n=N):
    p = calibrate(parameters(n))
    z = run(p, end=60)
    d = run(p, start=18, end=36)
    stop = run(p, stop=18, end=36)
    sol = rms(z["M"][TT] - TARGET[:, None], axis=0)
    share = z["C"][12] / z["M"][12]
    positive = (z["H"][12] > 0) & (z["H"][18] > 0)
    # Ratios at observed visits from independent markers. Denominators must be positive.
    bio = {}
    for key, marker in (
        ("S", "CSF neurogranin"),
        ("R", "Plasma p-tau181"),
        ("R", "CSF p-tau181"),
        ("L", "Medial temporal tau PET"),
        ("T", "Meta-temporal tau PET"),
    ):
        t, y = MARKERS[marker]
        err = rms(z[key][t[:-1]] / z[key][18] - y[:-1, None] / y[-1], 0)
        bio[marker] = np.where(z[key][18] > 0, err, 10.0)
    marker_score = np.sqrt(np.mean(np.stack(list(bio.values())) ** 2, axis=0))
    fluid_score = np.sqrt(np.mean(np.stack(list(bio.values())[:3]) ** 2, axis=0))
    keep = (
        (sol <= 0.05)
        & positive
        & (z["S"][18] > 0)
        & (z["R"][18] > 0)
        & (z["T"][18] > 0)
    )
    info = {
        "soluble_rmse": sol,
        "bound_share_12": share,
        "free_12": z["F"][12],
        "signal_12": z["H"][12],
        "signal_18": z["H"][18],
        "marker_ratio_error": marker_score,
        "eligible": keep,
    }
    out = {
        "n": n,
        "soluble": int(np.sum(sol <= 0.05)),
        "eligible": int(keep.sum()),
        "positive": int(positive.sum()),
        "free_12_in_soluble_band": quant(z["F"][12], sol <= 0.05),
        "H_12_in_soluble_band": quant(z["H"][12], sol <= 0.05),
    }
    metrics = {}
    for name, keys in [
        ("primary", ["S", "IS", "IT"]),
        ("stress_tau", ["S", "R", "IT"]),
        ("tau_only", ["IT"]),
    ]:

        def mat(states, times, keys=keys):
            return np.stack([states[k][times].T for k in keys], axis=-1)

        x = mat(z, ALL)
        v = profile(x, mat(d, ALL[:9]), mat(stop, 36))
        metrics[name] = v
        info.update({name + "_" + k: y for k, y in v.items()})
        med = (v["loo"] <= 0.05) & (v["extension"] <= 0.10) & keep
        close = med & (marker_score <= 0.20)
        switch = (v["switch_arms"] <= 0.06) & (v["switch_long"] <= 0.25)
        smooth = (v["smooth_arms"] <= 0.06) & (v["smooth_long"] <= 0.25)
        out[name] = {
            "additional": {
                "fluid_only": int(np.sum(med & (fluid_score <= 0.20))),
                "fluid_only_nonnegative_growth": int(
                    np.sum(med & (fluid_score <= 0.20) & (p["growth"] >= 0))
                ),
                "switch": int(np.sum(close & switch)),
                "smooth": int(np.sum(close & smooth)),
                "either": int(np.sum(close & (smooth | switch))),
                "both": int(np.sum(close & smooth & switch)),
                "best_marker_error_clinical": float(np.min(marker_score[med]))
                if med.any()
                else None,
            }
        }
        out[name]["indices_switch"] = np.flatnonzero(close & switch)
        for threshold, ct, et, bt in [
            ("eligible", np.inf, np.inf, np.inf),
            ("clinical", 0.05, 0.10, np.inf),
            ("plus_markers", 0.05, 0.10, 0.20),
            ("looser", 0.07, 0.15, 0.25),
            ("tighter", 0.04, 0.08, 0.15),
        ]:
            use = (
                keep & (v["loo"] <= ct) & (v["extension"] <= et) & (marker_score <= bt)
            )
            out[name][threshold] = {
                "count": int(use.sum()),
                "with_tau_005": int(np.sum(use & (v["tau18"] >= 0.05))),
                "with_tau_010": int(np.sum(use & (v["tau18"] >= 0.10))),
                "nonnegative_growth": int(np.sum(use & (p["growth"] >= 0))),
                "quantiles": {
                    k: quant(a, use)
                    for k, a in {
                        **v,
                        "free": z["F"][12],
                        "rho": p["rho"],
                        "bound_share": share,
                        "growth": p["growth"],
                        "marker_error": marker_score,
                    }.items()
                },
            }
            if use.any() and threshold == "plus_markers":
                out[name]["example_index"] = int(np.flatnonzero(use)[0])
    deriv = {k: a for k, a in p.items() if isinstance(a, np.ndarray)}
    fields = {"index": np.arange(n), **deriv, **info}
    np.savetxt(
        OUT / "screen.csv",
        np.column_stack(list(fields.values())),
        fmt="%.9g",
        delimiter=",",
        comments="",
        header=",".join(fields),
    )
    save("screen", out)
    return out


if __name__ == "__main__":
    result()

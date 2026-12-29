"""Aggregate time series. Closed three-state reduction, rival clocks and constructive witnesses."""

import numpy as np
import pandas as pd
from shared import read, write, SIM, BOUND
from itertools import product

H = -np.log1p(-read("dynamics/data/pet").decline[0]) / 24
BASE = 0.05
HALF = [0.25, 0.5, 1.5, 3, 4.5, 6, 9, 12, 18, 24, 48]
OFF = [0.25, 0.5, 1, 1.5, 3, 6, 12, 24, 48, 120, np.inf]
F = np.linspace(0, 1, 101)
CLIN = ["CDR-SB", "ADCOMS", "ADAS-Cog14"]


def save(key, d, tag=SIM):
    return write("dynamics/results/" + key, d, tag)


def schedule(q, pause=24, early=12):
    on = q.month.to_numpy().copy()
    off = np.zeros_like(on)
    restart = off.copy()
    for i, r in enumerate(q.itertuples()):
        if r.study.startswith("S201"):
            if r.phase == "off":
                on[i] = 18
                off[i] = pause if r.visit == "OLE" else 3.0
            if r.phase == "restart":
                on[i] = 18
                off[i] = pause
                restart[i] = r.month
        elif r.study.startswith("TB1_stop") and r.phase == "off":
            on[i] = 24 * 12 / 52
            off[i] = (r.week - 24) * 12 / 52
        elif r.study == "TB2_early":
            on[i] = min(r.month, early)
            off[i] = max(0, r.month - early)
        elif r.study == "GENERATION" and r.phase == "off":
            on[i] = 7
            off[i] = 3.5
    return on, off, restart


def integrate(t, half):
    # Integral of exp(-a*time). Infinite half life is exact.
    a = np.log(2) / half
    return -np.expm1(-a * t) / np.where(a == 0, 1, a) + t * (a == 0)


def drive(sched, rise, fall):
    o, d, r = sched
    a = np.log(2) / rise
    b = np.log(2) / fall
    peak = -np.expm1(-a * o)
    end = peak * np.exp(-b * d)
    UC = -np.expm1(-a * r)
    JC = r - integrate(r, rise)
    UT = UC + end * np.exp(-a * r)
    JT = o - integrate(o, rise) + peak * integrate(d, fall) + JC + end * integrate(r, rise)
    return o + d + r, UT, UC, JT, JC


def weights(frac, rise, h=H):
    p = 0.5 * (1 - frac)
    _, u, _, J, _ = drive((18.0, 0.0, 0.0), rise, 1.0)
    # Choose w so f is the share of the 18-month healthy contrast.
    z = h * p * J
    w = (
        (1 - BASE)
        * frac
        * 0.5
        * h
        * J
        / (BASE * u)
        * np.where(z == 0, 1, -np.expm1(-z) / np.where(z == 0, 1, z))
    )
    return p, w


def components(sched, rise, fall, frac, h=H):
    t, ut, uc, jt, jc = drive(sched, rise, fall)
    p, w = weights(frac, rise, h)
    nt = np.exp(-h * (t - p * jt))
    nc = np.exp(-h * (t - p * jc))
    return BASE * w * (ut * nt - uc * nc), (1 - BASE) * (nt - nc)


def group_cost(q, x, rho=0):
    # Profile one nonnegative gain per study/population/assay. q and x columns aligned.
    predictions = np.zeros_like(x)
    cost = np.zeros(len(x))
    for ix in q.groupby(["study", "endpoint"]).indices.values():
        sub = q.iloc[ix]
        y = sub.gap.to_numpy()
        s = sub.se.to_numpy()
        d = x[:, ix]
        W = np.linalg.inv((np.eye(len(ix)) * (1 - rho) + rho) * np.outer(s, s))
        gain = np.maximum(0, (d @ (W @ y)) / np.maximum(1e-40, ((d @ W) * d).sum(1)))
        predictions[:, ix] = d * gain[:, None]
        err = predictions[:, ix] - y
        cost += ((err @ W) * err).sum(1)
    return cost, predictions


def data(raw=False, nonE=False):
    a = read("pauses/results/observations")
    keep = (
        ["CLARITY", "TB2_early"]
        + (["S201"] if raw else ["S201_adj", "S201_bio"])
        + [s + ("_noE" if nonE else "") for s in ["TB1_stop", "TB1_continue"]]
    )
    return a[
        a.study.isin(keep)
        | ((a.family == "bace") & (a.comparison == "placebo") & (a.visit != "paired"))
    ].reset_index(drop=True)


def fit(q, rho=0, pause=24, early=12, h=H):
    # Two independent pharmacological branches. Reversal of BACE harm can inform an
    # antibody clock only in an explicitly restricted transfer sensitivity.
    aux = q[q.family == "bace"]
    clinical = q[q.endpoint.isin(CLIN) & (q.family != "bace")]
    assays = q[~q.endpoint.isin(CLIN) & (q.family != "bace")]
    r, d = np.array(list(product(HALF, OFF))).T
    bdrive = drive(schedule(aux), r[:, None], d[:, None])
    bc, bpred = group_cost(aux, -bdrive[1] * np.exp(-h * bdrive[0]), rho)
    bio = drive(schedule(assays, pause, early), r[:, None], d[:, None])
    ac, apred = group_cost(assays, bio[1] - bio[2], rho)
    # Loss contributions to inspect dependence on the external comparator.
    f = np.repeat(F, len(r))
    rr = np.tile(r, len(F))
    dd = np.tile(d, len(F))
    wake, saved = components(
        schedule(clinical, pause, early), rr[:, None], dd[:, None], f[:, None], h
    )
    xx = wake + saved
    costs = {}
    for group, idx in [
        ("C", clinical.study == "CLARITY"),
        ("S", clinical.family == "study201"),
        ("T", clinical.study == "TB2_early"),
    ]:
        costs[group] = group_cost(clinical[idx], xx[:, idx], rho)[0]
    cc = sum(costs.values())
    ci = cc.reshape(len(F), -1)
    bi = bc.argmin()
    clocks = dict(
        linked=ci + ac + bc.min(),
        separate=ci + ac.min() + bc.min(),
        randomized_only=costs["C"].reshape(len(F), -1) + ac.min() + bc.min(),
        no_external=ci - costs["T"].reshape(len(F), -1) + ac.min() + bc.min(),
        fast_reset=ci + np.where(d <= 1, 0, np.inf) + ac.min() + bc.min(),
        borrowed_BACE=ci + np.where(d == d[bi], 0, np.inf) + ac.min() + bc.min(),
        common_wash=ci + ac + np.array([bc[d == u].min() for u in d]),
    )
    clocks["fast_no_external"] = clocks["no_external"] + np.where(d <= 1, 0, np.inf)
    u6, v6 = components((6.0, 0.0, 0.0), rr, dd, f, h)
    f6grid = (u6 / (u6 + v6)).reshape(len(F), -1)
    profile = []
    best = []
    fits = []
    for name, obj in clocks.items():
        ind = np.argmin(obj, axis=1)
        val = obj[np.arange(len(F)), ind]
        ar, ad = r[ind], d[ind]
        w6, s6 = components((6.0, 0.0, 0.0), ar, ad, F, h)
        z = pd.DataFrame(
            dict(
                model=name,
                f18=F,
                f6=w6 / (w6 + s6),
                rise=ar,
                fall=ad,
                score=val,
                delta=val - val.min(),
                supported=(val - val.min()) <= 3.84,
            )
        )
        for t in (3, 24):
            w, s = components((18.0, float(t), 0.0), ar, ad, F, h)
            w0, s0 = components((18.0, 0.0, 0.0), ar, ad, F, h)
            z["off" + str(t)] = (w + s) / (w0 + s0)
        profile.append(z)
        i = val.argmin()
        j = ind[i]
        ix = i * len(r) + j
        sub = z[z.supported]
        valid = f6grid[obj <= obj.min() + 3.84]
        n = (
            len(q)
            - (len(clinical[clinical.family == "study201"]) if name == "randomized_only" else 0)
            - (5 if name in ["no_external", "fast_no_external", "randomized_only"] else 0)
        )
        ba = j if name in ["linked", "common_wash"] else ac.argmin()
        bb = np.where(d == d[j], bc, np.inf).argmin() if name == "common_wash" else bi
        best.append(
            dict(
                model=name,
                n=n,
                min_score=val[i],
                f6=z.f6[i],
                f6_lo=valid.min(),
                f6_hi=valid.max(),
                f18=F[i],
                f18_lo=sub.f18.min(),
                f18_hi=sub.f18.max(),
                pure_saved_delta=val[0] - val[i],
                pure_wake_delta=val[-1] - val[i],
                rise=r[j],
                fall=d[j],
                C=costs["C"][ix],
                S=0 if name == "randomized_only" else costs["S"][ix],
                T=0
                if name in ["randomized_only", "no_external", "fast_no_external"]
                else costs["T"][ix],
                assays=ac[ba],
                BACE=bc[bb],
                assay_rise=r[ba],
                assay_fall=d[ba],
                BACE_rise=r[bb],
                BACE_fall=d[bb],
            )
        )
        if name in ["linked", "separate", "common_wash", "fast_reset"]:
            cp = group_cost(clinical, xx[[ix]], rho)[1][0]
            y = pd.concat([clinical, assays, aux])[
                ["family", "study", "endpoint", "visit", "gap", "se", "unit"]
            ].copy()
            y["model"] = name
            y["pred"] = np.r_[cp, apred[ba], bpred[bb]]
            y["z"] = (y.pred - y.gap) / y.se
            fits.append(y)
    return pd.concat(profile), pd.DataFrame(best), pd.concat(fits)


def witness():
    # Allow piecewise nonnegative flows, fixed gain and changing recoverability.
    q = read("pauses/results/observations")
    g = 200.0
    rows = []
    for study in ["CLARITY", "S201_adj", "S201", "TB2_early"]:
        sub = q[(q.study == study) & (q.endpoint == "CDR-SB")]
        t = sum(schedule(sub))
        for f6, f18 in product([0.0, 0.5, 1.0], repeat=2):
            f = np.interp(t, [6, 18], [f6, f18])
            y = sub.gap.to_numpy()
            nc = np.exp(-H * t)
            nt = nc + (1 - f) * y / (g * (1 - BASE))
            st = nt * BASE - f * y / g
            ht = nt - st
            for i, v in enumerate(sub.visit):
                rows.append(
                    dict(
                        study=study,
                        visit=v,
                        t=t[i],
                        f6=f6,
                        f18=f18,
                        target=y[i],
                        Hc=nc[i] * (1 - BASE),
                        Sc=nc[i] * BASE,
                        Pc=1 - nc[i],
                        Ht=ht[i],
                        St=st[i],
                        Pt=1 - nt[i],
                        reconstructed=g * (ht[i] - nc[i] * (1 - BASE)),
                    )
                )
    return save("witnesses", rows)


def rounded():
    a = data()
    x = (a.study == "CLARITY") & (a.endpoint == "Ab42/40")
    a.loc[x, "se"] = np.hypot(a.loc[x, "se"], 0.001 / np.sqrt(12))
    return a


def extra():
    a = read("dynamics/data/appendix")
    z = a.tick / (a.y0 - a.ytick)
    a["graph_gap"] = a.sign * (a.placebo - a.treated) * z
    a["pixel_bound"] = 4 * z.abs()
    v = (
        read("pauses/results/observations")
        .query("study=='CLARITY' and visit=='W27'")
        .set_index("endpoint")
    )
    a["extraction"] = a.endpoint.map(v.gap)
    save("appendix", a, BOUND)
    # Conditional two-component bounds, isolating the strength of the off-drug contrast itself.
    q = read("pauses/results/retention").query("endpoint=='CDR-SB'")
    rows = []
    for r in q.itertuples():
        for remaining in [0, 0.10, 0.25, 0.5, 0.75, 0.9]:
            lo = max(0, (1 - r.ratio_upper) / (1 - remaining))
            hi = min(1, (1 - r.ratio_lower) / (1 - remaining))
            rows.append(
                dict(
                    visit=r.visit,
                    rho=r.rho,
                    remaining=remaining,
                    f18_exact=(1 - r.ratio) / (1 - remaining),
                    lo=lo,
                    hi=hi,
                )
            )
    save("conditional", rows, BOUND)


def run():
    extra()
    a, b, c = fit(data())
    save("profile", a)
    save("best", b)
    save("fitted", c)
    witness()
    stress = []
    for name, q, kw in [
        ("primary", data(), {}),
        ("reporting_precision", rounded(), {}),
        ("unadjusted", data(True), {}),
        ("exclude_E", data(nonE=True), {}),
        ("gap_min", data(), dict(pause=9)),
        ("gap_max", data(), dict(pause=59)),
        ("switch24", data(), dict(early=24 * 12 / 52)),
        ("correlated", data(), dict(rho=0.5)),
        ("slow_loss", data(), dict(h=H / 2)),
        ("fast_loss", data(), dict(h=2 * H)),
    ]:
        res = fit(q, **kw)[1]
        res["scenario"] = name
        stress.append(res)
    save("stress", pd.concat(stress))


if __name__ == "__main__":
    run()

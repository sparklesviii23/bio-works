"""[IN-SILICO SIMULATION] Compare wall and tissue sources independently of the order of response."""

from itertools import product

import numpy as np
from scipy.special import xlogy
from scipy.stats import beta, binom, fisher_exact

from common import BOUND, read, save
from dynamics import hill, jam

T = read("trials")
names = [r["antibody"] for r in T[:6]] + ["Shuttle 3", "Shuttle 4"]
n = np.array([int(r["n"]) for r in T[:6]])
y = np.array([int(r["events"]) for r in T[:6]])
bg = np.array([float(r["placebo_events"]) / int(r["placebo_n"]) for r in T[:6]])
X = read("pet")
WEEKS = np.array([float(r["week"] or 60.35) for r in X])
PET = np.array(
    [
        np.mean([float(r[k]) for k in ["decline1", "decline2"] if r[k]])
        if r["decline1"]
        else np.nan
        for r in X
    ]
)


def binding(retained=True, omit=None):
    v = []
    for drug in names[:6]:
        a = [
            float(z["bound_RU"] or 0) * (float(z["remaining_pct"] or 0) / 100 if retained else 1.0)
            for z in read("binding")
            if z["drug"] == drug and z["sample"] != omit
        ]
        v.append(np.mean(a))
    return np.array(v)


def drive(x, mode, ki, kd):
    if mode == "M2":
        return jam(hill(x, ki), kd)
    if mode == "M3":
        return hill(jam(x, kd), ki)
    return x


def bin_dev(y, n, p):
    p = np.clip(p, 1e-12, 1 - 1e-12)
    return 2 * (xlogy(y, y / (n * p)) + xlogy(n - y, (n - y) / (n * (1 - p))))


def predict(z, scale, b):
    return 1 - (1 - b) * np.exp(-scale * z)


def fit(z, ii):
    a = z[:, ii]
    b = bg[ii]
    lo = np.zeros(len(a))
    hi = np.full(len(a), 1.0e6)
    for _ in range(60):
        s = (lo + hi) / 2
        f = predict(a, s[:, None], b)
        g = (a * (y[ii] / f - n[ii])).sum(1)
        lo = np.where(g > 0, s, lo)
        hi = np.where(g > 0, hi, s)
    p = predict(z[:, :6], s[:, None], bg)
    losses = bin_dev(y[ii], n[ii], p[:, ii]).sum(1)
    j = losses.argmin()
    return j, s[j], losses[j], p[j]


def scenario(source, order, keep, retained=True, omit=None, shuttle=0.2, shape=0, cl=PET, fc=0.15):
    # Unit wall cue = gantenerumab. Unit tissue cue = 60 CL over a study or per 78 weeks.
    w = binding(retained, omit)
    w = np.r_[w / w[2], shuttle, shuttle]
    pk = np.nan_to_num(cl / 60) * (78 / WEEKS if source == "rate" else 1.0)
    lam = {"wall": 1.0, "tissue": 0.0, "rate": 0.0, "mixed": 0.5}[source]
    if lam < 1 and np.any(~np.isfinite(cl[keep])):
        raise ValueError("Tissue proxy unavailable for a fitted antibody")
    z = lam * w + (1 - lam) * pk
    if order == "linear":
        grid = [(1, 1)]
    else:
        grid = list(product([0.1, 0.3, 1.0, 3.0, 10.0], repeat=2))
    ki, kd = np.array(grid).T
    # Fc amplitude multiplier on immune-stage output. Crenezumab is zero in the SPR wall proxy.
    e = np.ones(8)
    e[5] = fc
    if order == "M2":
        h = jam(hill(z, ki[:, None]) * e, kd[:, None])
    elif order == "M3":
        h = hill(jam(z, kd[:, None]), ki[:, None]) * e
    else:
        h = z[None, :]
    h *= (WEEKS / 78) ** shape
    j, s, loss, p = fit(h, keep)
    cv = []
    for i in keep:
        _, _, _, pp = fit(h, keep[keep != i])
        cv.append(pp[i])
    return (
        dict(
            order=order,
            source=source,
            used=len(keep),
            kI=ki[j],
            kD=kd[j],
            scale=s,
            train=loss,
            heldout=sum(bin_dev(y[keep], n[keep], np.array(cv))),
            MAE=np.mean(abs(np.array(cv) - y[keep] / n[keep])),
        ),
        cv,
        p,
        h[j, 6:] * s,
    )


def model():
    scores = []
    preds = []
    tor = []
    stress = []
    for a in range(6):
        preds.append(
            dict(
                drug=names[a],
                mean_bound=binding(False)[a],
                mean_retained=binding()[a],
                active_risk=y[a] / n[a],
                placebo_risk=bg[a],
            )
        )
    save("biochemistry_summary", preds, BOUND)
    preds = []
    for m in ["linear", "M2", "M3"]:
        for source in ["wall", "tissue", "mixed", "rate"]:
            for size in [4, 6] if source == "wall" else [4]:
                ii = np.arange(size)
                stats, cv, p, h = scenario(source, m, ii)
                scores.append(stats)
                for j, i in enumerate(ii):
                    preds.append(
                        dict(
                            model=m,
                            source=source,
                            number=size,
                            drug=names[i],
                            actual=y[i] / n[i],
                            fitted=p[i],
                            heldout=cv[j],
                        )
                    )
                for rho in [0.05, 0.1, 0.2, 0.4, 1.0] if source in ["wall", "mixed"] else [0.2]:
                    hz = scenario(source, m, ii, shuttle=rho)[3]
                    for i, q in enumerate(-np.expm1(-hz)):
                        v = read("shuttle")[i]
                        # Conservative assumed zero background for shuttle.
                        tor.append(
                            dict(
                                model=m,
                                source=source,
                                number=size,
                                cohort=v["cohort"],
                                rho=rho,
                                predicted=q,
                                probability_at_most_blinded_total=binom.cdf(
                                    int(v["events_including_placebo"]),
                                    int(v["n_active_baseline"]),
                                    q,
                                ),
                            )
                        )
        for omit, ret, shape in product(
            [None, "AD009", "AD062", "AD090", "AD021"], [True, False], [0, 1]
        ):
            a = scenario("wall", m, np.arange(6), retained=ret, omit=omit, shape=shape)[0]
            stress.append(
                dict(
                    donor_left_out=omit or "none",
                    measure="retained" if ret else "raw",
                    duration_exponent=shape,
                    **a,
                )
            )
    save("cross_scores", scores)
    save("cross_predictions", preds)
    save("shuttle_predictions", tor)
    save("binding_sensitivity", stress)


def envelope():
    # Allow every possible allocation of the blinded safety total in each cohort.
    out = []
    tests = []
    p0 = 49 / 207
    for v in read("shuttle"):
        b, na, alln = [
            int(v[k]) for k in ["events_including_placebo", "n_active_baseline", "n_all"]
        ]
        for j in range(max(0, b + na - alln), min(b, na) + 1):
            out.append(
                dict(
                    cohort=v["cohort"],
                    active_count=j,
                    n=na,
                    placebo_count=b - j,
                    placebo_n=alln - na,
                    risk=j / na,
                    cp_lower=0 if j == 0 else beta.ppf(0.025, j, na - j + 1),
                    cp_upper=beta.ppf(0.975, j + 1, na - j),
                    fisher_vs_alz6_one_sided=fisher_exact(
                        [[j, na - j], [49, 207 - 49]], "less"
                    ).pvalue,
                )
            )
        for nmin in [na, int(v["n_pet"])]:
            ratio = (b / nmin) / p0
            tests.append(
                dict(
                    cohort=v["cohort"],
                    denominator_floor=nmin,
                    risk_upper=b / nmin,
                    max_relative_detection=ratio,
                    min_missing_fraction=1 - ratio,
                    upper_per_CL=(-np.log1p(-b / nmin) / -np.log1p(-p0))
                    * 58.8
                    / PET[int(v["cohort"]) + 3],
                )
            )
    save("shuttle_allocations", out, BOUND)
    save("shuttle_limits", tests, BOUND)
    aa = read("natural_alz4")
    p = [
        (float(v["y_zero"]) - float(v["y_px"])) / float(v["pixels_per_unit"])
        for v in read("curve_readings")
        if v["study"] == "ALZ4" and v["day"] == "168"
    ]
    R = float(aa[0]["cl24"]) / float(aa[1]["cl24"])
    save(
        "alz4",
        [
            dict(
                donanemab=p[0],
                aducanumab=p[1],
                CL_ratio=R,
                gain_per_CL=np.log1p(-p[0]) / np.log1p(-p[1]) / R,
                pred_linear=1 - (1 - p[1]) ** R,
            )
        ],
        BOUND,
    )


if __name__ == "__main__":
    model()
    envelope()

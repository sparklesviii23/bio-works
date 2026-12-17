"""Patient-split survival evaluation in ASPIRE. No re-identification or individual output."""

from common import *
from survival import *
from fetch_outcomes import file
import hashlib
from collections import Counter
import warnings

rng = np.random.default_rng(85544817)
BASE = ["age10", "male", "advanced"]
MODELS = {
    "clinical": BASE,
    "baseline": BASE + ["walk0"],
    "recent": BASE + ["walk1"],
    "both": BASE + ["walk1", "walk0"],
    "walk_only": ["walk0"],
    "without_FC": ["age10", "male", "walk0"],
}
METRICS = "brier auc mean_pred km_event_rate calibration_diff censor_survival".split()


def data(part):
    d = pd.read_csv(file("aspire_" + part + ".csv"))
    assert not d.isna().any().any()
    assert d.dx.nunique() == 1
    assert (d.time <= d.EvTime).all()
    g = d.groupby("id")
    assert (
        (g[["EvTime", "event", "baseAge", "isMale", "whoFC3_4"]].nunique() == 1)
        .all()
        .all()
    )
    # Numeric representation is canonical across floats and ints. ID has local scope only.
    hs = Counter(
        hashlib.sha256(
            v.sort_values(["time", "y"])
            .drop(columns=["id", "dx"])
            .to_numpy(dtype="float64")
            .tobytes()
        ).hexdigest()
        for _, v in g
    )
    b = g.first()[["EvTime", "event", "baseAge", "isMale", "whoFC3_4"]]
    b["age10"] = b.baseAge / 10
    b = b.rename(
        columns={"isMale": "male", "whoFC3_4": "advanced", "EvTime": "T", "event": "D"}
    )
    walk = d.groupby(["id", "time"]).y.mean().reset_index()
    b["first"] = g.time.min()
    b["first_walk"] = walk.groupby("id").y.first() / 100
    b["walk0"] = walk[walk.time == 0].set_index("id").y / 100
    b["n0"] = d[d.time == 0].groupby("id").size()
    a = walk[walk.time.between(1, 12)].groupby("id").last()
    b["walk1"] = a.y / 100
    b["latest"] = a.time
    b["nvisit"] = walk[walk.time <= 12].groupby("id").size()
    b["months_since"] = 12 - b.latest
    return (
        b,
        hs,
        dict(
            part=part,
            measurements=len(d),
            patients=len(b),
            deaths=b.D.sum(),
            ties=d.duplicated(["id", "time"]).sum(),
            unique_histories=len(hs),
            baseline=b.walk0.notna().sum(),
            at12=sum((b["T"] > 12) & b.walk0.notna()),
            retest12=sum((b["T"] > 12) & b.walk0.notna() & b.walk1.notna()),
            median_latest=b.loc[(b["T"] > 12) & b.walk0.notna(), "latest"].median(),
            same_month_origin_end=(b["T"] == b["first"]).sum(),
        ),
    )


def pick(d, scenario):
    if scenario == "first_rebased":
        x = d[d["T"] > d["first"]].copy()
        x["T"] -= x["first"]
        x["walk0"] = x.first_walk
    else:
        x = d[d.walk0.notna()].copy()
        if scenario.startswith("landmark"):
            x = x[(x["T"] > 12) & x.walk1.notna()].copy()
            if scenario == "landmark6to12":
                x = x[x.latest >= 6].copy()
        if scenario == "unique0":
            x = x[x.n0 == 1].copy()
        if scenario == "censor_inclusive":
            x.loc[(x["T"] == 36) & (x.D == 0), "T"] = 37
        if scenario == "selected_only":
            x = x[(x["T"] > 12) & x.walk1.notna()].copy()
    return x


def ci(v):
    return tuple(np.nanquantile(v, [0.025, 0.975]))


def evaluation(train, test, scenario, n=1600, refit=True, H=36):
    tr = pick(train, scenario)
    te = pick(test, scenario)
    t, e = tr["T"].values, tr.D.values
    u, f = te["T"].values, te.D.values
    models = (
        ["clinical", "baseline", "recent", "both"]
        if scenario.startswith("landmark")
        else ["clinical", "baseline"]
    )
    if scenario == "zero":
        models += ["walk_only", "without_FC"]
    pairs = [("clinical", "baseline")]
    if scenario.startswith("landmark"):
        pairs += [("baseline", "recent"), ("recent", "both"), ("baseline", "both")]
    idx = {m: i for i, m in enumerate(models)}
    score = []
    xx = []
    yy = []
    coeff = []
    sub = []
    cal = []
    for m in models:
        x = tr[MODELS[m]].values.astype(float)
        y = te[MODELS[m]].values.astype(float)
        xx.append(x)
        yy.append(y)
        fm = fit(x, t, e, H, check=True)
        for k, b, se in zip(MODELS[m], fm[0], fm[3]):
            coeff.append(
                dict(
                    sample=scenario,
                    model=m,
                    predictor=k,
                    n=len(tr),
                    events=e.sum(),
                    hr=np.exp(b),
                    lo=np.exp(b - 1.96 * se),
                    hi=np.exp(b + 1.96 * se),
                    p=2 * stats.norm.sf(abs(b / se)),
                )
            )
        p = pred(fm, y)
        score.append(p)
        if scenario not in ("zero", "landmark"):
            continue
        for g in [0, 1]:
            j = te.male.values == g
            vals = assess(u[j], f[j], p[j], H)
            sub.append(
                dict(
                    sample=scenario,
                    model=m,
                    sex=["female", "male"][g],
                    n=j.sum(),
                    events=sum(f[j] * (u[j] <= H)),
                    **dict(zip(METRICS, vals)),
                )
            )
        for j, inds in enumerate(np.array_split(np.argsort(p), 4)):
            vals = assess(u[inds], f[inds], p[inds], H)
            cal.append(
                dict(
                    sample=scenario,
                    model=m,
                    quartile=j + 1,
                    n=len(inds),
                    deaths_to_horizon=sum(f[inds] * (u[inds] <= H)),
                    **dict(zip(METRICS, vals)),
                )
            )
    obs = np.array([assess(u, f, p, H) for p in score])
    events = sum(f * (u <= H))
    # Checks against definitions with direct enumeration.
    z, w, kmhat, gh = km(u, f, H)
    np.testing.assert_allclose(w.mean(), 1, atol=1e-8)
    np.testing.assert_allclose((z * w).mean(), kmhat, atol=1e-8)
    for i, p in enumerate(score):
        mass = w[:, None] * z[:, None] * w[None, :] * (1 - z[None, :])
        np.testing.assert_allclose(
            obs[i, 1],
            (
                mass * ((p[:, None] > p[None, :]) + 0.5 * (p[:, None] == p[None, :]))
            ).sum()
            / mass.sum(),
        )
    draws = []
    new = []
    for j in range(n):
        k = rng.integers(len(te), size=len(te))
        draws.append([assess(u[k], f[k], p[k], H) for p in score])
        if refit:
            a = rng.integers(len(tr), size=len(tr))
            try:
                px = [pred(fit(x[a], t[a], e[a], H), y[k]) for x, y in zip(xx, yy)]
                new.append([assess(u[k], f[k], p, H) for p in px])
            except (ValueError, np.linalg.LinAlgError):
                continue
    draws = np.array(draws)
    new = np.array(new)
    out = []
    delta = []
    common = dict(
        sample=scenario,
        horizon=H,
        train=len(tr),
        test=len(te),
        train_any_death=e.sum(),
        test_death=events,
        test_control=sum(u > H),
        test_censored=sum((u <= H) & (f == 0)),
        resamples=n,
        refits=len(new),
    )
    for i, m in enumerate(models):
        d = dict(**common, model=m, **dict(zip(METRICS, obs[i])))
        for j, k in enumerate(METRICS[:5]):
            d[k + "_lo"], d[k + "_hi"] = ci(draws[:, i, j])
        out.append(d)
    for a, b in pairs:
        i, j = idx[a], idx[b]
        d = dict(**common, reference=a, alternative=b)
        for l, k in enumerate(METRICS[:2]):
            d["delta_" + k] = obs[j, l] - obs[i, l]
            d[k + "_lo"], d[k + "_hi"] = ci(draws[:, j, l] - draws[:, i, l])
            if len(new):
                d[k + "_refit_lo"], d[k + "_refit_hi"] = ci(new[:, j, l] - new[:, i, l])
        # Exact worst-case unweighted delta in empirical Brier score over all unobserved horizon outcomes.
        known = (u > H) | (f == 1)
        v0 = score[j] ** 2 - score[i] ** 2
        v1 = (1 - score[j]) ** 2 - (1 - score[i]) ** 2
        fixed = np.where(z > 0, v1, v0)[known].sum()
        d["brier_censor_lower"] = (fixed + np.minimum(v0, v1)[~known].sum()) / len(te)
        d["brier_censor_upper"] = (fixed + np.maximum(v0, v1)[~known].sum()) / len(te)
        delta.append(d)
    return out, delta, coeff, sub, cal


def main():
    train, h1, q1 = data("train")
    test, h2, q2 = data("test")
    for q in (q1, q2):
        q.update(
            overlap_complete_history=sum((h1 & h2).values()),
            reused_local_ids=len(train.index.intersection(test.index)),
        )
    save([q1, q2], "aspire_qc")
    assert q1["patients"] == 773 and q2["patients"] == 332
    assert q1["deaths"] + q2["deaths"] == 376 and sum((h1 & h2).values()) == 0
    tables = [[] for _ in range(5)]
    for scn in [
        "zero",
        "landmark",
        "unique0",
        "first_rebased",
        "landmark6to12",
        "censor_inclusive",
    ]:
        primary = scn in ["zero", "landmark"]
        z = evaluation(train, test, scn, n=2000 if primary else 800, refit=primary)
        for tab, v in zip(tables, z):
            tab.extend(v)
        print(
            scn,
            z[0][0]["test"],
            z[0][0]["test_death"],
            [
                tuple(
                    round(row[k], 5)
                    for k in ("delta_brier", "brier_lo", "brier_hi", "delta_auc")
                )
                for row in z[1]
            ],
            flush=True,
        )
    for tab, nm in zip(
        tables, ["predictions", "differences", "coefficients", "sex", "calibration"]
    ):
        save(tab, "aspire_" + nm)


if __name__ == "__main__":
    main()

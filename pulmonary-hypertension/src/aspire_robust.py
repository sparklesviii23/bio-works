"""Follow-up to a near-zero upper bound on the risk-score contrast in a fixed test set."""

from outcomes import *
from scipy.optimize import minimize


def risk_bounds(p0, p1, t, e, h=36):
    known = (t > h) | (e == 1)
    z = ((t <= h) & (e == 1)).astype(float)

    def loss(y):
        return (y - p1) ** 2 - (y - p0) ** 2

    v = loss(z)
    lo = loss(np.where(known, z, (p1 > p0).astype(float)))
    hi = loss(np.where(known, z, (p1 < p0).astype(float)))
    np.testing.assert_allclose(hi[~known], np.maximum(loss(0), loss(1))[~known])
    np.testing.assert_allclose(lo[~known], np.minimum(loss(0), loss(1))[~known])
    benefit_hi = (loss(1 - z) - v)[known]
    drop1 = (hi.sum() - hi.min()) / (len(hi) - 1)
    return dict(
        bound_lo=lo.mean(),
        bound_hi=hi.mean(),
        worst_drop1=drop1,
        worst_flip1=hi.mean() + max(0.0, max(benefit_hi)) / len(z),
        improving_observed=(v[known] < 0).sum(),
        worsening_observed=(v[known] > 0).sum(),
        known=known.sum(),
        upper_if_no_censored_deaths=loss(z).mean(),
        upper_if_all_censored_die=loss(z + (~known)).mean(),
    )


def run():
    rng = np.random.default_rng(746352)
    train = data("train")[0]
    test = data("test")[0]
    rows = []
    bnds = []
    h = []
    for scn in ["zero", "landmark", "landmark6to12"]:
        tr = pick(train, scn)
        te = pick(test, scn)
        t, e = tr["T"].values, tr.D.values
        u, f = te["T"].values, te.D.values
        for feat, pen in [
            ("clinical", 0.0),
            ("clinical", 0.25),
            ("age_sex", 0.0),
            ("clinical", 1.0),
            ("timing", 0.25),
        ]:
            if scn == "zero" and feat == "timing":
                continue
            base = BASE[:-1] if feat == "age_sex" else BASE
            if feat == "timing":
                base = base + ["months_since", "nvisit"]
            a, b = (
                (base + ["walk0"], base + ["walk1"])
                if scn != "zero"
                else (base, base + ["walk0"])
            )
            X = [tr[cols].values.astype(float) for cols in (a, b)]
            Y = [te[cols].values.astype(float) for cols in (a, b)]
            mods = [fit(x, t, e, ridge=pen) for x in X]
            p = [pred(m, y) for m, y in zip(mods, Y)]
            common = dict(
                sample=scn,
                model=feat,
                ridge=pen,
                n_train=len(t),
                test=len(u),
                low_fc_train=sum(tr.advanced == 0),
                low_fc_train_deaths=e[tr.advanced == 0].sum(),
            )
            bnds.append(dict(**common, **risk_bounds(*p, u, f)))
            obs = assess(u, f, p[1], 36) - assess(u, f, p[0], 36)
            if pen == 0.0 and feat == "clinical":
                for H in (18, 24, 30, 36, 42, 48, 60):
                    ph = [pred(fit(x, t, e, H), y) for x, y in zip(X, Y)]
                    d = assess(u, f, ph[1], H) - assess(u, f, ph[0], H)
                    h.append(
                        dict(
                            sample=scn,
                            horizon=H,
                            deaths=sum((u <= H) & (f == 1)),
                            known_controls=sum(u > H),
                            delta_brier=d[0],
                            delta_auc=d[1],
                            **risk_bounds(*ph, u, f, H),
                        )
                    )
                continue
            if scn == "landmark6to12" or pen == 1.0:
                continue
            v = []
            uh = []
            for _ in range(1500):
                j = rng.integers(len(t), size=len(t))
                k = rng.integers(len(u), size=len(u))
                px = [pred(fit(x[j], t[j], e[j], ridge=pen), y) for x, y in zip(X, Y)]
                v.append(
                    assess(u[k], f[k], px[1][k], 36) - assess(u[k], f[k], px[0][k], 36)
                )
                # Fix test set, allow refit on each resample, then impute censoring adversarially.
                uh.append(risk_bounds(*px, u, f)["bound_hi"])
            v = np.array(v)
            rows.append(
                dict(
                    **common,
                    refits=len(v),
                    delta=obs[0],
                    lo=ci(v[:, 0])[0],
                    hi=ci(v[:, 0])[1],
                    delta_auc=obs[1],
                    auc_lo=ci(v[:, 1])[0],
                    auc_hi=ci(v[:, 1])[1],
                    frac_train_resamples_upper_lt_zero=np.mean(np.array(uh) < 0),
                )
            )
    save(rows, "aspire_refit")
    save(bnds, "aspire_bounds")
    save(h, "aspire_horizons")
    # Correctness tests using deterministic artificial data with tied censorings.
    t = np.array([1, 1, 1, 2, 2, 3])
    e = np.array([1, 0, 0, 1, 0, 1])
    z, w, r, g = km(t, e, 2)
    assert (
        np.isclose(r, 1 - 5 / 6 * 2 / 3)
        and np.isclose(g, 0.3)
        and np.isclose(w.mean(), 1.0)
    )
    print(
        pd.DataFrame(rows)[
            [
                "sample",
                "model",
                "delta",
                "lo",
                "hi",
                "frac_train_resamples_upper_lt_zero",
            ]
        ]
        .round(5)
        .to_string(index=False)
    )


if __name__ == "__main__":
    run()

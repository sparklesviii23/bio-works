"""Small-parameter Cox partial likelihood and assessment, with independent checks in outcomes.py."""

import numpy as np
from scipy import stats
from statsmodels.duration.hazard_regression import PHReg


def fit(x, t, e, horizon=36, check=False, ridge=0.0):
    """Breslow all follow-up for beta. First moments, second moments by reverse cumulative sums."""
    order = np.argsort(t, kind="stable")
    x, t, e = x[order], t[order], e[order]
    center = x.mean(0)
    x = x - center
    tm, first = np.unique(t, return_index=True)
    count = np.add.reduceat(e, first)
    b = np.zeros(x.shape[1])
    xe = e @ x

    def likelihood(b):
        u = x @ b
        if u.max() > 500 or u.min() < -500:
            return (-np.inf, None, None, None)
        w = np.exp(u)

        def risk(a):
            return a[::-1].cumsum(axis=0)[::-1][first]

        rs = risk(w)
        mu = risk(w[:, None] * x) / rs[:, None]
        v = (
            risk(x[:, :, None] * (w[:, None] * x)[:, None, :]) / rs[:, None, None]
            - mu[:, :, None] * mu[:, None, :]
        )
        return (
            xe @ b - count @ np.log(rs) - ridge * (b @ b) * 0.5,
            xe - count @ mu - ridge * b,
            np.einsum("t,tij->ij", count, v) + np.eye(len(b)) * ridge,
            (count / rs)[tm <= horizon].sum(),
        )

    for _ in range(45):
        ll, g, info, hh = likelihood(b)
        if abs(g).max() < 2e-7:
            break
        diff = np.linalg.solve(info, g)
        while likelihood(b + diff)[0] < ll - 1e-10:
            diff = diff / 2
            if abs(diff).max() < 1e-13:
                raise ValueError("cox_step")
        b = b + diff
    if abs(g).max() >= 2e-7 or (abs(b) > 18).any() or np.linalg.cond(info) > 1e8:
        raise ValueError("unstable_cox")
    se = np.sqrt(np.diag(np.linalg.inv(info)))
    if check and ridge == 0:
        m = PHReg(t, x, status=e, ties="breslow").fit()
        np.testing.assert_allclose(m.params, b, atol=2e-6)
        np.testing.assert_allclose(m.bse, se, atol=2e-6)
    return b, center, hh, se


def pred(model, x):
    b, center, hh, se = model
    return -np.expm1(-hh * np.exp((x - center) @ b))


def km(t, e, H):
    order = np.argsort(t)
    tm, first = np.unique(t[order], return_index=True)
    rs = len(t) - first
    deaths = np.add.reduceat(e[order], first)
    cens = np.add.reduceat((1 - e)[order], first)
    # When time is coarsened, deaths precede tied censorings.
    G = np.r_[1.0, np.cumprod(1 - cens / np.maximum(rs - deaths, 1))]
    gLeft = G[np.searchsorted(tm, t, side="left")]
    gh = G[np.searchsorted(tm, H, side="right")]
    failure = ((t <= H) & (e == 1)).astype(float)
    controls = t > H
    if gh <= 0:
        raise ValueError("cannot identify risk at horizon")
    weights = failure / gLeft + controls / gh
    risk = 1 - np.prod(1 - deaths[tm <= H] / rs[tm <= H])
    return failure, weights, risk, gh


def assess(t, e, p, H):
    z, w, r, g = km(t, e, H)
    brier = ((z - p) ** 2 * w).mean()
    o = np.argsort(p)
    _, idx = np.unique(p[o], return_index=True)
    a = np.add.reduceat((w * z)[o], idx)
    b = np.add.reduceat((w * (1 - z))[o], idx)
    auc = (
        a @ (b.cumsum() - 0.5 * b) / (a.sum() * b.sum())
        if (a.sum() * b.sum()) > 0
        else np.nan
    )
    return np.array([brier, auc, p.mean(), r, p.mean() - r, g])


def cindex(t, e, score):
    """Harrell C with strictly later controls, half credit for tied scores."""
    ix, jx = np.nonzero((t[:, None] < t[None, :]) & (e[:, None] == 1))
    v = score[ix] - score[jx]
    return np.mean((v > 0) + 0.5 * (v == 0)), len(ix)

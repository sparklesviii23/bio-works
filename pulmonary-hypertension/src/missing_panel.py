"""Partial identification of a standardized panel when a gene is absent.
Rank bounds by order cones with Lipschitz certificates. These are sample bounds.
"""

from suhx import agilent, ann, assignment
from geo import geo, meta
from common import *
from scipy.optimize import isotonic_regression
import math


def data():
    g = ann()
    m = meta(geo(42579)).set_index("geo_accession")
    m["arm"] = m.title.str.replace(r" RV Animal.*", "", regex=True)
    m["rat"] = m.source_name_ch1
    raw = pd.read_table(geo(42579), index_col=0, comment="!").loc[:, m.index]
    y = raw.groupby(g).median().T.groupby(m.rat).mean()
    cond = m.groupby("rat").arm.first()
    return pd.concat([y[cond == "SuHx"], y[cond == "Hypoxia"]]).reindex(columns=S)


def sphere(x):
    # All standardized completions of one missing entry lie on an open semicircle.
    n = len(x)
    idx = np.where(np.isnan(x))[0]
    assert len(idx) == 1
    a = x.copy()
    a[idx] = np.nanmean(x)
    a -= a.mean()
    b = np.zeros_like(x)
    b[idx] = 1
    b -= b.mean()
    assert abs(a @ b) < 1e-10
    return (np.sqrt(n - 1) / np.linalg.norm(a)) * a, (
        np.sqrt(n - 1) / np.linalg.norm(b)
    ) * b


def support(d, u, v):
    # support of the closed semicircle in direction d
    a, b = d @ u, d @ v
    return np.hypot(np.maximum(a, 0), b)


def bounds(y, c, u, v, r):
    m0 = c @ y
    low = m0 - support(-c, u, v) - r * np.linalg.norm(c)
    high = m0 + support(c, u, v) + r * np.linalg.norm(c)
    return low, high


def ranking(n):
    from itertools import combinations

    seq = np.zeros((math.comb(2 * n, n), 2 * n), bool)
    seq[np.arange(len(seq))[:, None], np.array(list(combinations(range(2 * n), n)))] = 1
    # position of a case minus its within-case rank counts the controls it exceeds.
    wins = (np.nonzero(seq)[1].reshape(-1, n) - np.arange(n)).sum(1)
    ids = np.where(seq, seq.cumsum(1) - 1, n + (~seq).cumsum(1) - 1)
    return ids, wins


def distances(y, ids):
    # For an ordering of group labels, rearrangement minimizes distance at sorted within-group scores.
    n = len(y) // 2
    ordered = np.r_[np.sort(y[:n]), np.sort(y[n:])][ids]
    return np.array([np.linalg.norm(x - isotonic_regression(x).x) for x in ordered])


def rank_bounds(y, u, v, r, partial, tlo=-np.pi / 2, thi=np.pi / 2):
    ids, w = ranking(len(y) // 2)
    for count in [32, 128, 512, 2048] if partial else [1]:
        if not partial:
            ds = distances(y, ids)
            err = 0
        else:
            thetas = (np.arange(count) + 0.5) * (thi - tlo) / count + tlo
            ds = np.full(len(ids), np.inf)
            # Ignore inner orders once a witness gives a stricter threshold.
            for th in thetas:
                good = ds < r - 1e-9
                candidate = (
                    np.ones(len(ids), bool)
                    if not good.any()
                    else ((w < w[good].min()) | (w > w[good].max()))
                )
                if not candidate.any():
                    break
                z = y + u * np.cos(th) + v * np.sin(th)
                ds[candidate] = np.minimum(ds[candidate], distances(z, ids[candidate]))
            err = np.linalg.norm(u) * (thi - tlo) / (2 * count)
        good = ds < r - 1e-9
        lo, hi = w[good].min(), w[good].max()
        outside = (w < lo) | (w > hi)
        margin = ds[outside].min() - r - err if outside.any() else np.inf
        if margin > 1e-8:
            return dict(
                min_auc=lo / 36,
                max_auc=hi / 36,
                lowest_wins=lo,
                highest_wins=hi,
                certified_error=err,
                strict_exclusion_margin=margin,
                grid=count,
            )
    raise RuntimeError("uncertified rank result")


def pchecks(y, u, v, r, A, tlo=-np.pi / 2, thi=np.pi / 2):
    c = A[0]
    rng = np.random.default_rng(1168)
    theta = np.linspace(tlo + 1e-6, thi - 1e-6, 75)
    # Construct explicit completions. Their p values are witnesses, not a simultaneous sharp p interval.
    out = []
    best = [2, -1]
    for th in theta:
        z = y + np.cos(th) * u + np.sin(th) * v
        # adversarial label contrast and all pair contrasts, plus homogeneous random directions
        t = np.r_[A, np.eye(len(y)), -np.eye(len(y)), rng.normal(size=(500, len(y)))]
        t = t - t.mean(1)[:, None]
        t *= r / np.linalg.norm(t, axis=1)[:, None]
        sc = z + t
        test = abs(A @ sc.T)
        p = (test >= test[0] - 1e-10).mean(0)
        for k, j in enumerate([p.argmin(), p.argmax()]):
            if (k == 0 and p[j] < best[k]) or (k == 1 and p[j] > best[k]):
                best[k] = p[j]
                out.append(
                    dict(
                        search="lower" if k == 0 else "upper",
                        theta=th,
                        p=p[j],
                        delta=c @ sc[j] / 7,
                        auc=stats.mannwhitneyu(sc[j, :6], sc[j, 6:]).statistic / 36,
                        unmeasured_standardized_witness=" ".join(
                            f"{q:.16g}" for q in t[j]
                        ),
                    )
                )
    return pd.DataFrame(out).groupby("search", as_index=False).tail(1)


def main():
    x = data()
    assert x.YAP1.isna().all() and x.WWTR1.isna().sum() == 1
    b = standard(x.drop(columns=["YAP1", "WWTR1"]))
    assert b.notna().all().all()
    y = b.sum(axis=1).to_numpy()
    n = len(y)
    r = np.sqrt(n - 1)
    u, v = sphere(x.WWTR1.to_numpy())
    A = assignment()
    c = A[0]
    obs = c @ y
    maximum = r * np.linalg.norm(c)
    old = pd.read_csv(R / "suhx_panels.csv").iloc[0]
    assert np.isclose(obs / 5, old.difference)
    entries = []
    for name, l, h in [
        ("both discarded", obs - 2 * maximum, obs + 2 * maximum),
        ("all observed measurements retained", *bounds(y, c, u, v, r)),
    ]:
        rank = rank_bounds(
            y, u, v, r if name.startswith("all") else 2 * r, name.startswith("all")
        )
        entries.append(
            dict(
                assumption=name,
                known_delta=obs / 5,
                full_min=l / 7,
                full_max=h / 7,
                **rank,
            )
        )
    # Verify a finite grid against the analytic envelope and external PAVA.
    q = x.WWTR1.to_numpy()
    for val in [-1e6, -100, -10, -1, 0, 1, 1e2, 1e6]:
        g = np.where(np.isfinite(q), q, val)
        f = (g - g.mean()) / g.std(ddof=1)
        assert np.isclose(np.hypot(u @ f, v @ f), r**2)
        assert entries[1]["full_min"] <= ((y + f) @ c - maximum) / 7 + 1e-10
        assert entries[1]["full_max"] >= ((y + f) @ c + maximum) / 7 - 1e-10

    # Sensitivity analysis constraining the missing WWTR1 reading to the observed range.
    def angle(val):
        g = np.where(np.isfinite(q), q, val)
        f = (g - g.mean()) / g.std(ddof=1)
        return np.arctan2(v @ f, u @ f)

    lo, hi = angle(np.nanmin(q)), angle(np.nanmax(q))
    candidate = [lo, hi]
    phi = np.arctan2(v @ c, u @ c)
    for k in range(-2, 3):
        if lo <= phi + k * np.pi <= hi:
            candidate.append(phi + k * np.pi)
    extremes = np.cos(candidate) * (u @ c) + np.sin(candidate) * (v @ c)
    rank = rank_bounds(y, u, v, r, True, lo, hi)
    entries.append(
        dict(
            assumption="WWTR1 within measured range",
            known_delta=obs / 5,
            full_min=(obs + min(extremes) - maximum) / 7,
            full_max=(obs + max(extremes) + maximum) / 7,
            **rank,
        )
    )
    save(entries, "suhx_bounds")
    cases = [
        pchecks(y, u, v, r, A).assign(restriction="none"),
        pchecks(y, u, v, r, A, lo, hi).assign(restriction="within range"),
    ]
    proofs = pd.concat(cases)
    for _, row in proofs.iterrows():
        missing = np.fromstring(row.unmeasured_standardized_witness, sep=" ")
        assert np.isclose(missing.std(ddof=1), 1) and abs(missing.sum()) < 1e-9
        s = y + missing + u * np.cos(row.theta) + v * np.sin(row.theta)
        assert np.isclose(row.p, (abs(A @ s) >= abs(c @ s) - 1e-10).mean())
    save(proofs, "suhx_witnesses")


if __name__ == "__main__":
    main()

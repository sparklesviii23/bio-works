"""Recompute aggregate statistics from Oh et al. 2025, Fig 4b/c and ST6/7.
Only aggregate results leave memory. No participant-level clinical files are used.
"""

import hashlib
import subprocess

import numpy as np
from scipy.optimize import linear_sum_assignment
from scipy.stats import binomtest, norm, t

from common_study import CACHE, save

BASE = "https://pmc-oa-opendata.s3.amazonaws.com/PMC12092275.1/"
ASSETS = {
    "OH.pdf": (
        "PMC12092275.1.pdf",
        "291038feca151d6805a8c40f72018f4e3a5e0b3d057d02f4aa05f9bc278e2549",
    ),
    "synapse.xlsx": (
        "41591_2025_3565_MOESM3_ESM.xlsx",
        "78224d4fa36f96a0c121df3d476625146895698d43a9234e550a18182a7f97fb",
    ),
}


def asset(name):
    url, digest = ASSETS[name]
    CACHE.mkdir(mode=0o700, exist_ok=True)
    file = CACHE / name
    source = (
        file.read_bytes()
        if file.exists()
        else subprocess.check_output(["curl", "-fsSL", "--retry", "2", BASE + url])
    )
    if hashlib.sha256(source).hexdigest() != digest:
        raise ValueError("Check upstream publication revision")
    if not file.exists():
        file.write_bytes(source)
    return file


def figure():
    import pymupdf

    # Calibrated from vector axis ticks on p. 6. X and Y in PDF points.
    left = []
    right = []
    with pymupdf.open(asset("OH.pdf")) as article:
        for drawing in article[5].get_drawings():
            rect = drawing["rect"]
            if not drawing["fill"] or not (
                3.4 < rect.width < 3.6 and 3.4 < rect.height < 3.6
            ):
                continue
            x = (rect.x0 + rect.x1) / 2
            y = (rect.y0 + rect.y1) / 2
            group = {0.678: -1, 0.961: 0, 0.863: 1}[round(drawing["fill"][0], 3)]
            if 60 <= y < 126 and 204 < x < 269:
                left.append([group, (115.088 - y) / 122.18, (x - 211.042) / 0.27999])
            if 60 <= y < 126 and 391 < x < 457:
                right.append([group, (x - 406.950) / 79.772, (118.626 - y) / 27.0575])
    a, b = map(np.asarray, (left, right))
    # These are plots of overlapping samples. Accept only unique matches in
    # the same color group, never use cognition to resolve a possible tie.
    distances = np.where(
        a[None, :, 0] == b[:, None, 0], abs(a[None, :, 1] - b[:, None, 1]), np.inf
    )
    ids = np.argmin(distances, axis=1)
    near = np.sort(distances, axis=1)
    if (
        len(set(ids)) != 70
        or len(b) != 70
        or not np.all((distances < 1e-5).sum(axis=1) == 1)
    ):
        raise ValueError("Ambiguous correspondence between panels")
    # Column order: amyloid Centiloids, tau SUVR, marker group, ADAS13.
    data = np.c_[a[ids, 2], 10 ** b[:, 1], b[:, 0], 10 ** b[:, 2]]
    assert np.min(data[:, 0]) > 21 and np.max(np.delete(a[:, 2], ids)) < 22
    audit = {
        "b_points": len(a),
        "c_points": len(b),
        "matches": len(ids),
        "max_error": near[:, 0].max(),
        "nearest_alternative": near[:, 1].min(),
        "min_centiloids": data[:, 0].min(),
        "max_unmatched": np.delete(a[:, 2], ids).max(),
        "counts_low_mid_high": np.bincount(b[:, 0].astype(int) + 1),
    }
    return data, audit


def match(data, cl=10, tau=0.05, low_only=False):
    a = data[data[:, 2] == 1]
    b = data[data[:, 2] == -1] if low_only else data[data[:, 2] != 1]
    diff = (a[:, None, :2] - b[None, :, :2]) / [cl, tau]
    valid = (abs(diff) <= 1).all(axis=2)
    # First maximize number inside both calipers, then minimize total distance.
    cost = np.where(valid, np.sum(diff**2, axis=2), 1000.0)
    i, j = linear_sum_assignment(cost)
    use = valid[i, j]
    return a[i[use]], b[j[use]]


def bounds(data, cl, tau, low_only):
    # Sensitivity only. Vary over all maximum-cardinality pairings without
    # treating the resulting extrema as estimates. Primary pairing ignores y.
    a = data[data[:, 2] == 1]
    b = data[data[:, 2] == -1] if low_only else data[data[:, 2] != 1]
    diff = (a[:, None, :2] - b[None, :, :2]) / [cl, tau]
    valid = (abs(diff) <= 1).all(axis=2)
    d = a[:, None, -1] - b[None, :, -1]
    out = {}
    for name, obj in [("mean_range", d), ("wins_range", (d > 0).astype(float))]:
        vals = []
        for sign in [1, -1]:
            i, j = linear_sum_assignment(np.where(valid, sign * obj, 1e6))
            score = obj[i, j][valid[i, j]]
            vals.append(score.mean() if name == "mean_range" else int(score.sum()))
        out[name] = vals
    return out


def summarize_match(data, cl, tau, low_only=False):
    a, b = match(data, cl, tau, low_only)
    n = len(a)
    out = {"cl": cl, "tau": tau, "low_only": low_only, "n": n}
    if n == 0:
        return out
    out.update(bounds(data, cl, tau, low_only))
    d = a - b
    y = d[:, -1]
    count = int((y > 0).sum())
    ties = int((y == 0).sum())
    out.update(
        mean=y.mean(),
        median=np.median(y),
        higher=count,
        ties=ties,
        sign_p=binomtest(count, n - ties).pvalue if n > ties else None,
        pet_mean=d[:, :2].mean(0),
        abs_pet=np.abs(d[:, :2]).mean(0),
    )
    if n > 1:
        out["paired_ci"] = y.mean() + np.array([-1, 1]) * t.ppf(0.975, n - 1) * y.std(
            ddof=1
        ) / np.sqrt(n)
    return out


def regression(data, mode="linear", log=False):
    cl, tau, group, y = data.T
    # Everything is computed within this cross-section. PET was measured at outcome.
    if log:
        y = np.log10(y)
    c = (cl - 80) / 50
    u = (tau - 1.2) / 0.3
    x = np.c_[np.ones(len(c)), c, u]
    if mode == "curved":
        x = np.c_[x, c * c, u * u, c * u]
    if mode == "log_tau":
        x[:, 2] = np.log10(tau)
    high = (group == 1).astype(float)
    z = np.c_[x, high]

    def fit(w):
        inv = np.linalg.pinv(w)
        coef = inv @ y
        e = y - w @ coef
        leverage = (w * inv.T).sum(1)
        deleted = e / (1 - leverage)
        hc3 = np.sqrt(np.sum((inv * deleted) ** 2, axis=1))
        return (
            coef,
            hc3,
            1 - e @ e / np.sum((y - y.mean()) ** 2),
            np.sqrt(np.mean(deleted**2)),
            1 - deleted @ deleted / np.sum((y - y.mean()) ** 2),
        )

    _, _, r0, m0, o0 = fit(x)
    co, se, r1, m1, o1 = fit(z)
    df = len(y) - z.shape[1]
    return {
        "n": len(y),
        "coefficient": co[-1],
        "ci": co[-1] + np.array([-1, 1]) * se[-1] * t.ppf(0.975, df),
        "hc3": se[-1],
        "r2": [r0, r1],
        "delta_r2": r1 - r0,
        "loo_rmse": [m0, m1],
        "loo_r2": [o0, o1],
        "loo_delta": o1 - o0,
    }


def pool(beta, s):
    w = 1 / s**2
    b = np.average(beta, weights=w)
    se = 1 / np.sqrt(w.sum())
    q = np.sum(w * (beta - b) ** 2)
    return {
        "hr": np.exp(b),
        "ci": np.exp(b + norm.ppf([0.025, 0.975]) * se),
        "I2": max(0, 1 - (len(s) - 1) / q) if q > 0 else 0,
    }


def progress():
    import openpyxl

    book = openpyxl.load_workbook(asset("synapse.xlsx"), read_only=True, data_only=True)
    output = {}
    for name in ["ST6", "ST7"]:
        values = list(book[name].values)[1:]
        beta, se = np.array([[r[3], r[5]] for r in values[:-1]]).T
        total = pool(beta, se)
        assert np.isclose(total["hr"], values[-1][9], rtol=1e-6)
        sub = [
            {
                "cohort": r[0],
                "n": r[12] + r[13],
                "events": r[12],
                "hr": r[9],
                "ci": list(r[10:12]),
            }
            for r in values[:-1]
        ]
        output[name] = dict(
            **total,
            by_cohort=sub,
            n=values[-1][12] + values[-1][13],
            events=values[-1][12],
        )
        if name == "ST6":
            output[name]["without_stanford"] = pool(beta[:2], se[:2])
    book.close()
    return output


def jitter(data):
    rng = np.random.default_rng(77)
    rows = []
    for widths in [(0.05, 0.0001, 0.02), (2, 0.02, 0.1), (5, 0.03, 0.1)]:
        out = []
        for _ in range(2000):
            x = data.copy()
            x[:, [0, 1, 3]] += rng.uniform(-1, 1, (len(x), 3)) * widths
            a, b = match(x)
            y = a[:, 3] - b[:, 3]
            out.append([len(y), y.mean(), (y > 0).mean()])
        rows.append(
            {"widths": widths, "p05_med_p95": np.percentile(out, [5, 50, 95], axis=0)}
        )
    return rows


def main():
    data, audit = figure()
    fit = {m: regression(data, m) for m in ["linear", "curved", "log_tau"]}
    fit["log_outcome"] = regression(data, log=True)
    fit["overlap"] = regression(data[data[:, 1] <= np.max(data[data[:, 2] != 1, 1])])
    fits = [
        summarize_match(data, a, b, low)
        for low in [False, True]
        for a, b in [(5, 0.025), (10, 0.05), (20, 0.10)]
    ]
    save(
        "human",
        {
            "audit": audit,
            "matches": fits,
            "jitter": jitter(data),
            "adjusted": fit,
            "progression": progress(),
        },
    )


if __name__ == "__main__":
    main()

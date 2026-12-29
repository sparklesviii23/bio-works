"""Cross-intervention restrictions on observable tau proxies, independent of kinetic curve scoring."""

import numpy as np

from compare import ARMS, MARKERS, S201, integral, k, observed, p, read, write

DAYS = np.arange(k.END * 24 + 1) / 24
TAU_BASE = {"ptau": 92.081, "ttau": 615.216}
# Adjusted placebo-minus-active changes (PMDA 55) with lower and upper 95% limits.
CSF = {
    "ptau": np.array([[22.135, 28.464], [17.112, 22.451], [27.158, 34.477]]),
    "ttau": np.array([[110.536, 124.929], [71.323, 80.796], [149.749, 169.062]]),
}


def reference(marker, shape, limits=0):
    """Same units as the source, before optional rescaling to fractions."""
    g = CSF[marker][limits]
    if shape == "instant":
        return np.trapezoid(np.interp(DAYS, [0, 371, 553], g[[0, 0, 1]]), DAYS)
    return integral(DAYS, [53, 79], g, early=shape == "early")[-1]


def biomarker_prediction(marker, weeks, values, w, fractional=False):
    """Fixed clinical conversion from CLARITY. Estimates are conditional on marker readouts."""
    area = np.interp(w * 7, DAYS, integral(DAYS, weeks, values))
    if fractional:
        area *= TAU_BASE[marker]
    out = {
        s: p.GAP[-1] * area / reference(marker, s)
        for s in ("linear", "early", "instant")
    }
    out["low_gain"] = p.LOW[-1] * area / reference(marker, "instant", 2)
    out["high_gain"] = p.HIGH[-1] * area / reference(marker, "linear", 1)
    # Alternative where a small reduction suffices. K is an illustrative sensitivity.
    z = np.interp(DAYS, np.r_[0, 7 * np.asarray(weeks)], np.r_[0, values])
    if not fractional:
        z /= TAU_BASE[marker]
    ref = np.interp(DAYS, [0, 371, 553], np.r_[0, CSF[marker][0]]) / TAU_BASE[marker]
    for half in (0.02, 0.1):
        a = p.area(DAYS, z / (z + half))
        b = p.area(DAYS, ref / (ref + half))
        out[f"saturating_{int(100 * half)}pct"] = (
            p.GAP[-1] * np.interp(w * 7, DAYS, a) / b[-1]
        )
    return out


def transfer():
    rows = []
    # TANGO Fig 3. Approximate week 48, published week 76; hold two weeks.
    for marker, values in [
        ("ptau", [14.5, 26.52 - 1.05]),
        ("ttau", [82.0, 97.46 + 37.21]),
    ]:
        rows.append(
            dict(
                study="TANGO",
                arm="high",
                week=78,
                marker=marker,
                units="pg/mL",
                last_marker_gap=values[-1],
                observed=0.01,
                approx_se=np.hypot((2.21 - 1.48) / 3.92, (2.22 - 1.48) / 3.92),
                **biomarker_prediction(marker, [48, 76], values, 78),
            )
        )
    # CELIA: reported ratios to baseline, compared as placebo ratio minus treated.
    control, *treated = read("celia.csv")
    for a in treated:

        def diff(key, a=a):
            return float(control[key]) - float(a[key])

        weeks = np.arange(12, 73, 12)
        g = [diff(f"tau{w}") for w in weeks]
        for w in [24, 48, 76]:
            rows.append(
                dict(
                    study="CELIA",
                    arm=a["arm"],
                    week=w,
                    marker="ttau",
                    units="fraction",
                    last_marker_gap=np.interp(w, weeks, g),
                    observed=diff(f"cdr{w}") if w != 76 else float(a["gap76"]),
                    approx_se=np.hypot(float(control[f"se{w}"]), float(a[f"se{w}"])),
                    **biomarker_prediction("ttau", weeks, g, w, True),
                )
            )
    return rows


def together():
    """Assume fractional PET slowing equals mean suppression of harmful incident events."""
    out = []
    for r in read("timing.csv"):
        if r["week"] != "79" or r["model"] != "events":
            continue
        share = float(r["decline_share79"])
        for mg, y, lo, hi in [(45, -0.04, -0.47, 0.40), (90, -0.34, -0.78, 0.09)]:
            for fraction in [0.33, 0.58]:
                expected = share * 1.81 * fraction
                anchor_se = (p.HIGH[-1] - p.LOW[-1]) / 3.92
                se = np.hypot((hi - lo) / 3.92, expected * anchor_se / p.GAP[-1])
                out.append(
                    {
                        "scenario": r["scenario"],
                        "dose": mg,
                        "observed": y,
                        "low": lo,
                        "high": hi,
                        "pet_slowing": fraction,
                        "share": share,
                        "predicted": expected,
                        "relative_coupling_at_upper": hi / expected,
                        "shortfall": expected - y,
                        "shortfall_lo": expected - y - 1.96 * se,
                        "shortfall_hi": expected - y + 1.96 * se,
                    }
                )
    return out


def active_contrasts():
    """High frequency vs low frequency 10 mg/kg. The shared control cancels."""
    rows = []
    for m in (12, 18):
        for key in ["cdrsb", "adas", "pet", "csf_ptau", "csf_ttau"]:
            gap, cov = observed(key, m)
            h = np.array([int(a == "10q2") - int(a == "10q4") for a in ARMS])
            se = np.sqrt(h @ cov @ h)
            d = h @ gap
            rows.append(
                {
                    "month": m,
                    "measure": key,
                    "q2advantage": d,
                    "se": se,
                    "low": d - 1.96 * se,
                    "high": d + 1.96 * se,
                }
            )
    return rows


def early_uncertainty():
    """Early residual against the shared endpoint, allow different visit correlations."""
    rows = []
    for r in read("timing.csv"):
        if r["week"] != "27":
            continue
        mult = float(r["pred"]) / p.GAP[-1]
        m = p.GAP[1] - mult * p.GAP[-1]
        a, b = ((p.HIGH - p.LOW) / 3.92)[[1, -1]]
        for rho in [0, 0.5, 0.9]:
            se = np.sqrt(a * a + (mult * b) ** 2 - 2 * rho * mult * a * b)
            rows.append(
                {
                    "scenario": r["scenario"],
                    "model": r["model"],
                    "correlation": rho,
                    "observed_minus_predicted": m,
                    "se": se,
                    "low": m - 1.96 * se,
                    "high": m + 1.96 * se,
                }
            )
    return rows


def proxy_noise():
    """Conditional Gaussian sensitivity for the measured CSF rule at 18 months."""
    weights = np.array([553 / 2, (553 - 371) / 2])
    A = p.GAP[-1]
    direct = [
        float(r["pred"])
        for r in read("predictions.csv")
        if r["model"] == "direct" and r["month"] == "18" and r["outcome"] == "cdrsb"
    ]
    groups = ["placebo", *ARMS]
    keys = ["cdrsb", "csf_ptau", "csf_ttau"]

    def fetch(k):
        return np.array(
            [
                [[float(S201[o, m, a][k]) for a in groups] for m in (12, 18)]
                for o in keys
            ]
        )

    means, ses = fetch("mean"), fetch("se")
    rng = np.random.default_rng(815)
    n = 40000
    sim = rng.standard_normal((n, 3, 2, 6))
    rows = []
    for visit in [0, 0.7]:
        u = sim.copy()
        u[:, :, 1, :] = (
            visit * sim[:, :, 0, :] + np.sqrt(1 - visit**2) * sim[:, :, 1, :]
        )
        for cross in [-0.5, 0, 0.5]:
            z = u.copy()
            z[:, 1:] = cross * u[:, 0:1] + np.sqrt(1 - cross**2) * u[:, 1:]
            values = means + ses * z
            gaps = values[:, :, :, :1] - values[:, :, :, 1:]
            y = gaps[:, 0, 1]
            for i, marker in enumerate(("ptau", "ttau"), 1):
                assert np.allclose(
                    MARKERS["CSF p-tau181" if i == 1 else "CSF total tau"],
                    CSF[marker][0],
                )
                proxy = (
                    A
                    * np.einsum("ntg,t->ng", gaps[:, i], weights)
                    / reference(marker, "linear")
                )
                differences = np.mean((proxy - y) ** 2 - (direct - y) ** 2, axis=1)
                low, mid, high = np.quantile(differences, [0.025, 0.5, 0.975])
                rows.append(
                    {
                        "marker": marker,
                        "visit_r": visit,
                        "cross_r": cross,
                        "simulations": n,
                        "difference_p025": low,
                        "median": mid,
                        "difference_p975": high,
                    }
                )
    return rows


if __name__ == "__main__":
    for name, fn in [
        ("transfer", transfer),
        ("together", together),
        ("active", active_contrasts),
        ("early_residuals", early_uncertainty),
        ("proxy_noise", proxy_noise),
    ]:
        rows = fn()
        write(name + ".csv", rows)
        print(name, len(rows))

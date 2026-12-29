"""Cross-checks that change the clinical readout or use unused biomarker means."""

import csv
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

import kinetics as k
import pathways as p


def access_thresholds():
    """Bisection over local supply in the full finite-load model. No clinical fitting of rates."""
    pk = k.exposure(until=k.DAY6)
    t = pk["days"]
    rows = [
        (target, share, rho)
        for target in ["small", "large", "dimer", "high", "mid", "low"]
        for share in [1.0, 0.5]
        for rho in [0.0, 0.3]
    ]
    lo, hi = np.zeros(len(rows)), np.full(len(rows), 8.0)
    for _ in range(18):
        mid = (lo + hi) / 2
        y = k.binding(
            pk,
            [
                k.Case(a, access=x, source=("replay" if k.TARGETS[a].pf else "common"))
                for (a, _, _), x in zip(rows, mid)
            ],
        )
        passed = []
        for j, (_, share, rho) in enumerate(rows):
            q = p.direct(
                t, y["free"][:, j], y["bound"][:, j], y["untreated"][:, j], rho
            )
            passed.append(share * p.budget(t, q)[-1] >= p.GAP[1])
        hi = np.where(passed, mid, hi)
        lo = np.where(passed, lo, mid)
    return [
        {
            "target": a,
            "share": share,
            "residual": rho,
            "min_access": upper if upper < 8 else None,
            "lo": lower,
            "hi": upper,
        }
        for (a, share, rho), lower, upper in zip(rows, lo, hi)
    ]


def crosscheck(t, inputs):
    # Timing without intermediate placebo scores. Linear response to cumulative
    # avoided absolute burden, in arbitrary biochemical units. Fit week 79 only.
    out = {}
    U = k.trends(t)["u"]
    stock = np.exp(0.14 * t / p.YEAR)
    for name, g in inputs.items():
        q = p.tau(t, g, "stock")
        delta = stock * q
        out["stock_" + name] = p.area(t, delta)
        if name in ("small", "large"):
            out["direct_" + name] = p.area(t, p.smooth(U * g, t[1], p.RECOVERY))
    pred = {
        name: (p.GAP[-1] * p.sample(t, y) / y[-1]).tolist() for name, y in out.items()
    }
    with (Path(__file__).parent.parent / "mechanisms" / "markers.csv").open() as stream:
        obs = {
            r["marker"]: list(map(float, r["placebo_minus_treated"].split()))
            for r in csv.DictReader(stream)
        }
    plasma = obs["Plasma p-tau181"]
    biomarker = {
        "observed_plasma_ptau181_gap_pg_ml": plasma,
        "observed_meta_temporal_pet_gap_suvr_13_18": obs["Meta-temporal tau PET"],
        "observed_csf_neurogranin_gap_pg_ml_12_18": obs["CSF neurogranin"],
    }
    for name, g in inputs.items():
        sol = p.tau(t, g, "soluble")
        biomarker[name + "_plasma_if_linear"] = (
            plasma[-1] * p.sample(t, sol)[[1, 3, 5]] / sol[-1]
        ).tolist()
        # PET month 13 is not a clinical visit. Use nominal month/18 time scaling.
        delta = stock * p.tau(t, g)
        biomarker[name + "_pet_if_linear"] = float(
            obs["Meta-temporal tau PET"][-1]
            * np.interp(k.END * 13 / 18, t, delta)
            / delta[-1]
        )
    direct = p.smooth(inputs["small"], t[1], p.RECOVERY)
    ng = obs["CSF neurogranin"][-1]
    biomarker["neurogranin12_if_direct_current"] = (
        ng * p.sample(t, direct)[3] / direct[-1]
    )
    accum = p.area(t, direct)
    biomarker["neurogranin12_if_direct_cumulative"] = (
        ng * p.sample(t, accum)[3] / accum[-1]
    )
    # If injury tracks plasma concentration literally, interpolating the arm means.
    placebo = np.interp(
        t, [0, 189, 371, 553], [3.740, 3.740 + 0.230, 3.740 + 0.278, 3.740 + 0.201]
    )
    gap = np.interp(t, [0, 189, 371, 553], [0, *plasma])
    biomarker["capacity27_if_plasma_is_toxic_level"] = p.summarize(t, gap / placebo)[
        "cap27"
    ]
    # For q=1[t>=delay], the fraction attainable is exactly the late placebo increment.
    latest = np.interp(p.PLACEBO[1] - p.GAP[1], np.r_[0, p.PLACEBO], np.r_[0, p.VISITS])
    return {
        "week79_only_scaling": pred,
        "markers": biomarker,
        "latest_delay_full_event_block": latest,
        "rate_required_flat_worsening": brentq(
            lambda v: p.summarize(t, p.tau(t, growth=v))["cap27_flat_rate"] - p.GAP[1],
            0.1,
            10.0,
        ),
    }


def within_visit_bounds():
    """Sharp timing bounds for monotone placebo worsening given two interval totals."""
    results = []
    for gross in [0.08, 0.14, 0.22]:
        t = np.r_[0.0, p.VISITS[:2]]
        q = -np.expm1(-gross * t / p.YEAR)
        a, b = 1 - np.diff(q) / np.diff(t) * p.YEAR / gross
        weights = np.diff(np.r_[0.0, p.PLACEBO[:2]])
        cap = weights @ np.r_[a, b]
        # All worsening at each interval end maximizes protection. The last
        # instant of the full period gives a looser bound without week 13.
        se_max = (
            (p.HIGH[1] - p.LOW[1]) / 3.92
            + (b - a) * p.column("p_se")[0]
            + b * p.column("p_se")[1]
        )
        results.append(
            {
                "gross": gross,
                "piecewise_linear": cap,
                "early_in_each_interval": weights @ q[:-1],
                "late_in_each_interval": weights @ q[1:],
                "late_without_week13": q[-1] * p.PLACEBO[1],
                "max_se_by_triangle": se_max,
                "approx_low_contrast_minus_linear_cap": p.GAP[1] - cap - 1.96 * se_max,
            }
        )
    return results

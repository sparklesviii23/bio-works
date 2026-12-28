"""Reanalyse one open, de-identified figure worksheet and published trial contrasts."""

import csv
import hashlib
import json
import math
import re
import subprocess
from pathlib import Path

import numpy as np
from openpyxl import load_workbook

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results"
URL = "https://ndownloader.figshare.com/files/43520430"
DOI = "10.6084/m9.figshare.23905410.v1"
SHA = "60700e395c19a907b8753354c16fea83339584514afbc75d34912cc44ea2ba21"
BOOK = HERE / "private/gap.xlsx"
SHEET = "Fig2, Fig3B-E"
REPS = 10000
SEED = 23905410


def load():
    """Only use columns on the same row of the same sheet. No cross-sheet joins."""
    if not BOOK.exists():
        BOOK.parent.mkdir(mode=0o700, exist_ok=True)
        payload = subprocess.check_output(
            ["curl", "-fsSL", "--retry", "2", "--max-time", "60", URL]
        )
        if hashlib.sha256(payload).hexdigest() != SHA:
            raise ValueError(
                "Unexpected Figshare download. Inspect version before analysis."
            )
        BOOK.write_bytes(payload)
    if hashlib.sha256(BOOK.read_bytes()).hexdigest() != SHA:
        raise ValueError("Workbook changed")
    wb = load_workbook(BOOK, read_only=True, data_only=True)
    try:
        cols, *rows = wb[SHEET].values
    finally:
        wb.close()
    expected = (
        "centiloid",
        "tau_global.ROC",
        "tau_temporal_meta.ROC",
        "GAP_43_bin",
        *(f"tau_Q{i}.ROC" for i in range(1, 5)),
    )
    if cols != expected or len(rows) != 93:
        raise ValueError("Unexpected worksheet layout")
    if any(r[3] not in ("<median", ">median") for r in rows):
        raise ValueError("Missing or unknown GAP-43 category")
    a = np.array([r[0] for r in rows], dtype=float)
    g = np.array([r[3] == ">median" for r in rows])
    y = np.array([r[1:3] + r[4:] for r in rows], dtype=float)
    if not np.isfinite(a).all() or not np.isfinite(y).all():
        raise ValueError("Missing or non-finite value")
    return a, g, y


def design(a, g):
    x = (a - 50) / 50
    return np.column_stack([np.ones(len(x)), x, g, x * g])


def ols(x, y):
    b, _, rank, _ = np.linalg.lstsq(x, y, rcond=None)
    if rank != x.shape[1]:
        raise ValueError("Rank deficient fit")
    return b


def predict_check(x, y):
    # Refit explicitly. The source slopes and GAP bin were derived upstream, so
    # this checks regression stability only, not out-of-cohort performance.
    idx = np.arange(len(y))
    e = np.array([y[i] - x[i] @ ols(x[idx != i], y[idx != i]) for i in idx])
    return {"rmse": float(np.sqrt(np.mean(e**2))), "mae": float(np.abs(e).mean())}


def analyze(a, g, rates):
    y = np.column_stack([rates, rates[:, 2] - rates[:, 5]])
    x = design(a, g)
    b = ols(x, y)
    # Check whether shared curvature alone accounts for the estimated interaction.
    curved = np.column_stack([x, x[:, 1] ** 2])
    curve_difference = ols(curved, y)[3]
    rng = np.random.default_rng(SEED)

    def resample():
        # Keep each participant's regions together. Condition on published group sizes.
        for _ in range(REPS):
            ii = np.concatenate(
                [rng.choice(np.flatnonzero(z), size=z.sum()) for z in (~g, g)]
            )
            yield ols(x[ii], y[ii])[3]

    ci = np.percentile(np.array(list(resample())), [2.5, 97.5], axis=0)
    influence = np.array(
        [ols(np.delete(x, i, 0), np.delete(y, i, 0))[3] for i in range(len(x))]
    )
    common = [float(max(a[g].min(), a[~g].min())), float(min(a[g].max(), a[~g].max()))]
    keep = (a >= common[0]) & (a <= common[1])
    restricted = ols(x[keep], y[keep])[3]
    out = {
        "label": "PUBLISHED_PARTICIPANT_DERIVED_RATES_NO_TREATMENT_OR_COGNITION",
        "source": DOI,
        "sheet": SHEET,
        "sha256": SHA,
        "n": len(a),
        "n_lower": int((~g).sum()),
        "n_upper": int(g.sum()),
        "overlap_CL": common,
        "overlap_n": int(keep.sum()),
        "bootstrap": {
            "method": "within-bin row percentile",
            "replicates": REPS,
            "seed": SEED,
        },
        "units": "slope per 50 baseline Centiloids, tau PET SUVR/year",
        "outcomes": {},
    }
    for j, name in enumerate(
        ["global", "temporal", "Q1", "Q2", "Q3", "Q4", "Q1_minus_Q4"]
    ):
        z = y[:, j]
        out["outcomes"][name] = {
            "lower_at_50": b[0, j],
            "upper_at_50": b[0, j] + b[2, j],
            "lower_slope": b[1, j],
            "upper_slope": b[1, j] + b[3, j],
            "slope_difference": b[3, j],
            "bootstrap_95": ci[:, j].tolist(),
            "within_overlap_difference": restricted[j],
            "difference_with_shared_quadratic": curve_difference[j],
            "delete_one_range": [influence[:, j].min(), influence[:, j].max()],
            "rate_quantiles_10_50_90": np.percentile(z, [10, 50, 90]).tolist(),
            "leave_one_out": {
                label: predict_check(x[:, :p], z)
                for p, label in enumerate(
                    ["mean", "amyloid", "add_bin", "interaction"], 1
                )
            },
        }
    return out


def volume_check():
    """Decompose a published product, conditional on the authors using the stated volume."""
    with open(HERE / "cases.csv", newline="") as stream:
        visits = {
            r["visit"]: r
            for r in csv.DictReader(stream)
            if r["report"] == "Wang" and r["case"] == "S1"
        }
    result = {
        "label": "SINGLE_CASE_PUBLISHED_ROUNDED_DERIVATION",
        "doi": visits["baseline"]["doi"],
        "case": "S1",
    }
    for kind in ("amyloid_pet", "tau_pet"):
        pre, post = (visits[v][kind] for v in ("baseline", "2 months"))
        a, b = [float(re.search(r"volume ([0-9.]+)", v).group(1)) for v in (pre, post)]
        c = float(re.search(r"TLG ([+-][0-9.]+)%", post).group(1))

        def uptake(v0, v1, pct):
            return 100 * ((1 + pct / 100) * v0 / v1 - 1)

        result[kind] = {
            "volume_cm3": [a, b],
            "product_change_pct": c,
            "volume_change_pct": 100 * (b / a - 1),
            "implied_mean_SUV_change_pct": uptake(a, b, c),
            "rounding_range_pct": [
                uptake(a - 0.05, b + 0.05, c - 0.05),
                uptake(a + 0.05, b - 0.05, c + 0.05),
            ],
        }
    return result


def trial_data():
    base = json.loads((HERE.parent / "data/published_trials.json").read_text())
    return {t["id"]: t for t in base["trials"]}


def trial_contrasts():
    t = trial_data()
    lm = t["TRAILBLAZER_LM"]
    # Sims et al. JAMA 2023, Results, post hoc high tau population (not the combined arm).
    high = {"n": 552, "diff": -0.69, "ci_low": -1.19, "ci_high": -0.20}
    delta = lm["diff"] - high["diff"]
    half_width = math.hypot(
        *[(arm["ci_high"] - arm["ci_low"]) / 2 for arm in [lm, high]]
    )
    return {
        "label": "PUBLISHED_SUMMARY_APPROXIMATION",
        "doi": lm["doi"],
        "week": 76,
        "contrast": "donanemab minus placebo CDR-SB, low/medium minus high",
        "low_medium": {k: lm[k] for k in high},
        "high_post_hoc": high,
        "effect_difference": round(delta, 4),
        "approximate_95_assuming_independent_normal_estimates": [
            round(delta + s * half_width, 4) for s in (-1, 1)
        ],
    }


def save(name, value):
    RESULTS.mkdir(exist_ok=True)
    (RESULTS / name).write_text(json.dumps(value, indent=2, allow_nan=False) + "\n")


if __name__ == "__main__":
    save("observed.json", analyze(*load()))
    save("trial.json", trial_contrasts())
    save("case_check.json", volume_check())

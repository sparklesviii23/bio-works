"""[IN-SILICO SIMULATION] Mechanism aliases and a conditional measurement design.

No individual data. All marker loadings, pulse durations and noise levels are
hypotheses. The only observed input here is the published pooled MRI count set.
"""

import csv
import json
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

OUT = Path(__file__).resolve().parent / "results"
SIM = "[IN-SILICO SIMULATION]"
BOUND = "[INFERRED BOUND]"
OBS = "[OBSERVED HUMAN TRIAL]"
SEED = 17841
N, CASES, EARLY = 2031, 444, 259
NAMES = ("baseline", "complement", "systemic", "total", "bound", "schedule", "reference")
NUISANCE = ("systemic_shift", "bound_shift", "reference_offset")
RHO = 0.30


def equivalent_courses(retention=0.15):
    """[INFERRED BOUND] Exact matched first-event laws under four generators."""
    k = np.arange(20)
    end, early = -np.log1p(-np.array([CASES, EARLY]) / N)
    scale = brentq(
        lambda x: np.log1p(3 * x) / np.log1p(19 * x) - early / end, 1e-8, 1e3, xtol=1e-13
    )
    shape = end / np.log1p(19 * scale)
    # M1. Poisson rate drawn once from Gamma(shape, scale).
    survival = (1 + k * scale) ** (-shape)
    # M2. Epitope E(t) = (1 + scale*t)^(-1). Integrated burst over each bin.
    flash = shape * np.diff(np.log1p(k * scale))
    # M3. Positive retained backlog plus nonnegative, freely shaped input.
    inflow = flash - retention * np.r_[0.0, flash[:-1]]
    if np.min(inflow) < -1e-12 or not 0 <= retention <= 1:
        raise ValueError("This constant retention would require negative input")
    backlog = np.empty_like(inflow)
    prev = 0.0
    for i, u in enumerate(inflow):
        prev = retention * prev + u
        backlog[i] = prev
    # M4. Extreme observation alias with independent thinning of Poisson episodes.
    seen = flash / flash[0]
    cdf = lambda rates: -np.expm1(-np.cumsum(rates))
    fitted = np.column_stack([1 - survival[1:], cdf(flash), cdf(backlog), cdf(flash[0] * seen)])
    rows = [
        dict(
            label=SIM,
            interval=i + 1,
            flash=flash[i],
            backlog=backlog[i],
            input=inflow[i],
            detect=seen[i],
            **{f"cum_M{j + 1}": v for j, v in enumerate(row)},
        )
        for i, row in enumerate(fitted)
    ]
    details = {
        "label": BOUND,
        "shape": shape,
        "scale": scale,
        "m3_retention": retention,
        "max_retention": float(np.min(flash[1:] / flash[:-1])),
        "anchors_only_late_early_detection_ratio": float((end - early) / 16 / (early / 3)),
        "anchors_only_min_latent_incidence": float(-np.expm1(-19 * early / 3)),
        "m4_max_last_detection": float(seen[-1]),
        "m4_min_latent_incidence": float(-np.expm1(-19 * flash[0])),
        "max_cdf_discrepancy": float(np.max(np.ptp(fitted, axis=1))),
    }
    return rows, details


def matrix(rho=RHO, beta=1.0, cross=0.20):
    """[IN-SILICO SIMULATION] Rows B, C-C0, T-R, X-X0. Columns M1 through M4."""
    return np.array(
        [[beta, cross, cross, 0], [cross, 1.0, rho, 0], [cross, rho, 1.0, 0], [0, 0, 0, 1.0]]
    )


def raw_panel(**options):
    """[IN-SILICO SIMULATION] Four mechanisms plus three unknown offsets."""
    mat = np.zeros((7, 7))
    mat[[0, 1, 3, 5], :4] = matrix(**options)
    for j in range(3):
        mat[1 + 2 * j : 3 + 2 * j, 4 + j] = 1
    return mat


def quotient(raw):
    """[INFERRED BOUND] Remove only directions spanned by unknown offsets."""
    signal, nuisance = raw[:, :4], raw[:, 4:]
    return signal - nuisance @ np.linalg.pinv(nuisance) @ signal


def metrics(mat):
    s = np.linalg.svd(mat, compute_uv=False)
    rank = int(np.sum(s > 1e-10))
    return {
        "rank": rank,
        "smallest_singular": float(s[-1]) if rank == 4 else 0.0,
        "condition": float(s[0] / s[-1]) if rank == 4 else None,
    }


def ablations():
    rows = []
    for name in ("complete", *NAMES):
        m = raw_panel()
        if name != "complete":
            m = np.delete(m, NAMES.index(name), axis=0)
        rows.append(dict(label=BOUND, omitted=name, **metrics(quotient(m))))
    return rows


def simulate(n=10000, seed=SEED):
    """[IN-SILICO SIMULATION] Invert normalized contrasts, without simplex prior."""
    rng = np.random.default_rng(seed)
    truth = rng.dirichlet(np.ones(4), size=n)
    noise = rng.normal(size=truth.shape)
    rows = []
    for rho in [0.0, 0.3, 0.6, 0.8, 0.9, 0.95, 0.99, 1.0]:
        actual = matrix(rho=rho)
        for sigma in [0.0, 0.02, 0.05, 0.1, 0.2]:
            observed = truth @ actual.T + sigma * noise
            for scenario, assumed in (("known", actual), ("fixed_at_0.30", matrix())):
                # The pseudoinverse is just a tie convention at rank deficiency.
                estimate = observed @ np.linalg.pinv(assumed).T
                # Credit split among numerical ties rather than column order.
                maxima = np.isclose(
                    estimate, estimate.max(axis=1, keepdims=True), rtol=0.0, atol=1e-12
                )
                correct = (maxima[np.arange(n), truth.argmax(axis=1)] / maxima.sum(axis=1)).mean()
                rows.append(
                    dict(
                        label=SIM,
                        rho=rho,
                        sigma=sigma,
                        scenario=scenario,
                        **metrics(actual),
                        rmse=float(np.sqrt(np.mean((estimate - truth) ** 2))),
                        dominant_accuracy=float(correct),
                    )
                )
    return rows


def unknown_loading_attack():
    """[INFERRED BOUND] Two nonnegative signatures at full rank with the same data."""
    x = np.array([0.10, 0.45, 0.35, 0.10])
    y = x[[0, 2, 1, 3]]
    m1 = matrix()
    m1[1, 2], m1[2, 1] = 2 / 7, 4 / 9
    m2 = m1.T
    return {
        "label": BOUND,
        "first": x.tolist(),
        "second": y.tolist(),
        "calibration1": m1.tolist(),
        "calibration2": m2.tolist(),
        "full_rank_both": bool(metrics(m1)["rank"] == metrics(m2)["rank"] == 4),
        "contrast": (m1 @ x).tolist(),
        "max_difference": float(np.max(np.abs(m1 @ x - m2 @ y))),
    }


def dominant_pair(immune, solute, coupling_cap, error):
    """[INFERRED BOUND] Certify a larger component under bounded cross-effects."""
    if not (0 <= coupling_cap < 1 and error >= 0 and min(immune, solute) >= 0):
        raise ValueError("Require nonnegative features and errors and a cap below one.")
    if immune - error > (1 + coupling_cap) * (solute + error):
        return "immune"
    if solute - error > (1 + coupling_cap) * (immune + error):
        return "drainage"
    return "unresolved"


def write(rows, filename):
    with (OUT / filename).open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)


def main():
    OUT.mkdir(exist_ok=True)
    courses, alias = equivalent_courses()
    write(courses, "panel_alias.csv")
    write(ablations(), "panel_ablations.csv")
    write(simulate(), "panel_noise.csv")
    result = {
        "observed": {
            "label": OBS,
            "n": N,
            "cases": CASES,
            "early": EARLY,
            "source": "https://doi.org/10.1001/jamaneurol.2025.0065",
        },
        "aliases": alias,
        "calibration_attack": unknown_loading_attack(),
        "bounded_examples": [
            {
                "label": SIM,
                "immune": u,
                "solute": v,
                "coupling_cap": 0.5,
                "error": 0.02,
                "result": dominant_pair(u, v, 0.5, 0.02),
            }
            for u, v in ((0.55, 0.55), (0.8, 0.4), (0.4, 0.8))
        ],
        "design": {
            "label": SIM,
            "seed": SEED,
            "n": 10000,
            "raw_rows": NAMES,
            "nuisance": NUISANCE,
            "raw_default": raw_panel().tolist(),
            "corrected_default": matrix().tolist(),
        },
    }
    (OUT / "panel_summary.json").write_text(json.dumps(result, indent=2, allow_nan=False) + "\n")
    print(SIM, "Wrote panel aliases, ablations and noise sensitivities.")


if __name__ == "__main__":
    main()

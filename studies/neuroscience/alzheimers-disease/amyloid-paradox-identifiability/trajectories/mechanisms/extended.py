"""Descriptive fit through month 36. Separate from randomized-only parameter selection."""

import numpy as np

from models import DELAY, OLE, V, X, fit, rms, shapes

EARLY = np.array([1.85, 2.46, 3.09])
DELAYED = EARLY + DELAY


def full_fit():
    # Assume same untreated trajectory, plus a shared early saturating shift
    # (half-time 1.5 months, fixed) and gradual acceleration. Infer the required
    # background curve from both groups; no observed placebo exists after 18 months.
    # Treatment shape AND amplitude frozen at randomized-only fit.
    groups = np.r_[V["p"], DELAYED, V["t"], EARLY]
    t = np.r_[X, OLE]
    out = {}
    for k, f in shapes().items():
        if f.future is None:
            continue
        i, a, gap = fit(f, V["gap"], np.ones(6, bool))
        off = np.r_[np.zeros(6), a * f.late[i], gap, a * (f.late[i] + f.future[i])]
        out[k] = {}
        for terms in [2, 3]:
            base = np.c_[t, t**2, -np.expm1(-np.log(2) * 12 * t)][:, :terms]
            design = np.tile(base, (2, 1))
            pred = np.zeros_like(groups)
            for j in range(9):
                exclude = np.arange(18) % 9 == j
                b = np.linalg.lstsq(
                    design[~exclude], (groups + off)[~exclude], rcond=None
                )[0]
                pred[exclude] = design[exclude] @ b - off[exclude]
            beta = np.linalg.lstsq(design, groups + off, rcond=None)[0]
            paths = design @ beta - off
            out[k][str(terms)] = {
                "coefs": beta,
                "both_arm_rmse": rms(paths - groups),
                "largest_error": max(abs(paths - groups)),
                "background_only_loo": rms(pred - groups),
                "first_placebo": paths[:9],
                "first_treated": paths[9:],
                "monotonic_at_visits": bool(
                    np.all(np.diff(np.c_[np.zeros(2), paths.reshape(2, 9)]) >= 0)
                ),
            }
    return out


def portability():
    # Sensitivity to a different clinical response magnitude in the delayed group.
    results = {}
    for k, f in shapes().items():
        if f.future is None:
            continue
        i, a, _ = fit(f, V["gap"], np.ones(6, bool))
        late = a * f.late[i]
        early = a * f.future[i] + late
        # The scalar required to explain the entire observed OLE by an altered
        # response in the delayed group. Descriptive only, uses the observed gap.
        q = (early - DELAY) @ late / (late @ late)
        results[k] = {
            "late_scale_to_match_36": (early[-1] - DELAY[-1]) / late[-1],
            "late_scale_best_three": q,
            "error_after_rescale": rms(early - q * late - DELAY),
            "at_36_for_scale_80_100_120": [
                float(early[-1] - b * late[-1]) for b in [0.8, 1, 1.2]
            ],
        }
    return results

"""Mechanisms with opposite signs, partial rating bias and a disease-time model."""

import numpy as np

from extended import DELAYED, EARLY
from models import OLE, V, X, fit, rms, shapes


def competing():
    # A randomized antibody assignment need not implement a plaque-only intervention.
    # Keep one signed effect fixed, and fit exactly one other component.
    lib = shapes()
    y = V["gap"]
    cases = {}
    for fixed, other, values in [
        ("pet2", "rate", [-0.2, -0.1, -0.05, 0, 0.05, 0.1, 0.2]),
        ("pet0", "rate", [-0.2, -0.1, -0.05, 0, 0.05, 0.1, 0.2]),
        ("aria", "cascade", [0, 0.045, 0.1125, 0.225]),
        ("aria", "pet2", [0, 0.045, 0.1125, 0.225]),
        ("aria", "rate", [0, 0.045, 0.1125, 0.225]),
    ]:
        grid = []
        for d in values:
            known = d * lib[fixed].shape[0]
            target = y - known
            f = lib[other]
            _, a, curve = fit(f, target, np.ones(6, bool))
            held = [fit(f, target, np.arange(6) != j)[2][j] for j in range(6)]
            delayed = None
            if lib[fixed].future is not None:
                delayed = d * lib[fixed].future[0] + a * f.future[0]
            grid.append(
                {
                    "fixed_endpoint": d,
                    "fitted_endpoint": a,
                    "combined": known + curve,
                    "rmse": rms(curve - target),
                    "gap_loo": rms(held - target),
                    "extension": delayed,
                }
            )
        cases[fixed + " plus " + other] = grid
    # Positive observed gaps and nonnegative plaque response imply that the
    # constrained optimum over a harmful plaque-only model is the zero effect.
    cases["isolated_sink"] = {
        str(val): rms(-val * lib["pet0"].shape[0] - y) for val in [0, 0.05, 0.1, 0.2]
    }
    return cases


def slowing():
    # Two distinct ways to define percent slowing. Fit baseline trend and
    # fraction to both arms, then test on both outcomes at the held-out visit.
    t = np.r_[X, OLE]
    y = np.r_[V["t"], V["p"]]
    result = {}
    for family in ["speed", "proportion"]:
        paths = []
        rates = np.arange(0, 81) / 100
        for frac in rates:
            ages = np.array([t, np.maximum(0, t - 1)])
            if family == "speed":
                u = t - frac * ages
                base = np.stack([u, u * u], axis=-1)
            else:

                def trend(s):
                    return np.stack([s, s * s], axis=-1)

                # Reduce each subsequent untreated increment by a constant fraction.
                base = (1 - frac) * trend(t) + frac * trend(t - ages)
            paths.append(base)
        paths = np.array(paths)
        design = paths[:, :, :6].reshape(len(rates), 12, 2)

        def solve(mask, design=design):
            z = design[:, mask, :]
            co = np.linalg.pinv(z) @ y[mask]
            pred = np.einsum("ijk,ik->ij", design, co)
            index = rms_by_row(pred[:, mask] - y[mask]).argmin()
            return index, co[index], pred[index]

        full, beta, pred = solve(np.ones(12, bool))
        held = np.zeros(12)
        for j in range(6):
            use = np.arange(12) % 6 == j
            held[use] = solve(~use)[2][use]
        early, late = paths[full] @ beta
        # Freeze the fitted fractional effect, allow shared curvature to
        # refit through month 36. This is purely descriptive.
        joined = np.r_[V["t"], EARLY, V["p"], DELAYED]
        z = paths[full].reshape(18, 2)
        joint = z @ np.linalg.lstsq(z, joined, rcond=None)[0]
        result[family] = {
            "fraction": rates[full],
            "base_coefficients": beta,
            "paired_rmse": rms(pred - y),
            "gap_loo": rms(held[6:] - held[:6] - V["gap"]),
            "both_loo": rms(held - y),
            "projected_delayed_minus_early": late[6:] - early[6:],
            "predicted_both_rmse_ole": rms(
                np.r_[early[6:] - EARLY, late[6:] - DELAYED]
            ),
            "refitted_background_rmse": rms(joint - joined),
            "refitted_extension_gap": joint[-3:] - joint[6:9],
        }
    return result


def rms_by_row(y):
    return np.sqrt(np.mean(y**2, axis=1))

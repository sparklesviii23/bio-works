"""Stress-test the absolute treated trajectory against the later CTAD 2026 figure."""

import numpy as np

from extended import DELAYED, EARLY
from models import OLE, V, X, fit, rms, shapes

MONTHS = np.array([42, 48, 54, 60])
LONG = np.array([3.53, 4.14, 4.78, 5.39])


def projection():
    # Keep the 2025 paired data cut through month 36. Only compare to the 2026
    # release for the four additional early-start visits. Never splice in ADNI.
    t = np.r_[X, OLE, MONTHS / 18]
    bases = {
        "smooth": np.c_[t, t * t, -np.expm1(-12 * np.log(2) * t)],
        "slope_change": np.c_[t, np.maximum(t - 1, 0), -np.expm1(-12 * np.log(2) * t)],
    }
    groups = np.r_[V["p"], DELAYED, V["t"], EARLY]
    out = {}
    for k, f in shapes(follow=np.r_[OLE, MONTHS / 18]).items():
        if f.future is None:
            continue
        i, a, gap = fit(f, V["gap"], np.ones(6, bool))
        late = a * f.late[i]
        early = a * (f.late[i] + f.future[i])
        offset = np.r_[np.zeros(6), late[:3], gap, early[:3]]
        out[k] = {}
        for label, base in bases.items():
            design = np.tile(base[:9], (2, 1))
            coeff = np.linalg.lstsq(design, groups + offset, rcond=None)[0]
            paths = design @ coeff - offset
            proj = base[9:] @ coeff - early[3:]
            out[k][label] = {
                "coefs": coeff,
                "fit_both_rmse": rms(paths - groups),
                "delayed": paths[:9],
                "early": paths[9:],
                "projection": proj,
                "rmse_42_60": rms(proj - LONG),
            }
    return out

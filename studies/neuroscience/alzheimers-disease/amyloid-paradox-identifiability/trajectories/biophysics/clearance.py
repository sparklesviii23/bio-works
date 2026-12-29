"""PET-calibrated clearance and two sensitivity signals. See CLEARANCE.md."""

import numpy as np
from scipy.optimize import least_squares
from scipy.signal import lfilter

PET_DAYS = np.array([91.0, 189.0, 371.0, 553.0])
PET_CL = np.array([21.2, 36.214, 52.014, 59.118])
FIBRIL_KD_NM = 1.8


def _survival_integral(age):
    """Integral of unresolved probability from detection to age, zero before."""
    # 60/111 resolved by 90 days and 90/111 by 120 days (Honig et al.).
    k1 = np.log(111 / 51) / 90
    k2 = np.log(51 / 21) / 30
    first = np.clip(age, 0, 90)
    later = np.maximum(age - 90, 0)
    return -np.expm1(-k1 * first) / k1 - (51 / 111) * np.expm1(-k2 * later) / k2


def _active_aria(days):
    """Convolve the trial's treated onset template with resolution survival."""
    edges = [0.0, 91.0, 189.0, 553.0]
    incidence = (113 / 898) * np.diff([0.0, 0.71, 0.92, 1.0])
    active = np.zeros_like(days, dtype=float)
    for left, right, mass in zip(edges[:-1], edges[1:], incidence):
        area = _survival_integral(days - left) - _survival_integral(days - right)
        active += mass * area / (right - left)
    return active


def _activated_exposure(drug_nm, dt, activation_days):
    """Integrated activation, in days, with interval-constant mean coating."""
    coating = drug_nm / (drug_nm + FIBRIL_KD_NM)
    drive = (coating[:-1] + coating[1:]) / 2
    if activation_days == 0:
        mean = drive
    else:
        x = dt / activation_days
        b = -np.expm1(-x)
        # A' = (drive - A) / activation_days, A(0) = 0. Integrate exactly
        # within each step, using the activation at the start of the step.
        start = lfilter([b], [1.0, -np.exp(-x)], np.r_[0.0, drive[:-1]])
        mean = (b / x) * start + (1 - b / x) * drive
    return np.r_[0.0, np.cumsum(dt * mean)]


def simulate(days, drug_nm, activation_days=3.0, recovery_days=28.0):
    """Refit the PET curve for this exposure and return treated sensitivity signals.

    The uniform grid must start at zero and cover day 553. The ARIA-E template
    is independent of drug concentration and is never a placebo prediction.
    """
    days, drug_nm = np.asarray(days, float), np.asarray(drug_nm, float)
    if (
        days.ndim != 1
        or days.shape != drug_nm.shape
        or days.size < 2
        or not np.isfinite(days).all()
        or days[0] != 0
        or days[-1] < PET_DAYS[-1] - 1e-9
        or days[1] <= 0
        or not np.allclose(np.diff(days), days[1], rtol=1e-8, atol=1e-10)
    ):
        raise ValueError(
            "Supply a uniform time grid from day 0 through 553 and matching concentrations"
        )
    if (
        not np.isfinite(drug_nm).all()
        or np.any(drug_nm < 0)
        or not np.isfinite([activation_days, recovery_days]).all()
        or activation_days < 0
        or recovery_days <= 0
    ):
        raise ValueError(
            "Require finite nonnegative exposure and activation time, positive recovery time"
        )

    dt = days[1]
    exposure = _activated_exposure(drug_nm, dt, activation_days)
    at_visit = np.interp(PET_DAYS, days, exposure)
    if at_visit[-1] == 0:
        # No information about clearance kinetics. Both zeros are sentinels.
        cap = rate = 0.0
    else:
        # Normalize exposure to keep both fit parameters well scaled.
        fraction = at_visit / at_visit[-1]
        fit = least_squares(
            lambda p: -p[0] * np.expm1(-p[1] * fraction) - PET_CL,
            [65.0, 2.4],
            bounds=(0.0, np.inf),
        )
        if not fit.success:
            raise RuntimeError(fit.message)
        cap, rate = float(fit.x[0]), float(fit.x[1] / at_visit[-1])

    depleted = -np.expm1(-rate * exposure)
    pet = cap * depleted
    residual = -cap * np.expm1(-rate * at_visit) - PET_CL
    # Z' = (PET/cap)' - Z/recovery_days. Spread each increment uniformly
    # through its interval and integrate exponential recovery within it.
    x = dt / recovery_days
    micro = lfilter(
        [-np.expm1(-x) / x], [1.0, -np.exp(-x)], np.diff(depleted, prepend=0.0)
    )
    return {
        "pet": pet,
        "micro": micro,
        "aria": _active_aria(days),
        "cap": cap,
        "rate": rate,
        "rmse": float(np.sqrt(np.mean(residual**2))),
    }

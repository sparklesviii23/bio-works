"""Aggregate timing experiments. No simulated clinical records. Time is in core trial units."""

import itertools
from dataclasses import dataclass
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
V = np.genfromtxt(HERE / "visits.csv", names=True, delimiter=",")
X = V["week"] / 79
OLE = np.array([4 / 3, 5 / 3, 2.0])
PET = np.array(
    [0.0, 21.2, 36.214, 52.014, 59.118]
)  # CO-21 at month 3, PMDA Table 52 thereafter
ADAS = np.array([0.396, 0.641, 1.126, 1.356, 1.597, 1.442])
ADL = np.array([0.81, 1.55, 2.016])
DELAY = np.array([0.35, 0.39, 0.38])  # approximate early vs delayed, not ADNI


@dataclass
class Family:
    name: str
    label: str
    note: str
    shape: np.ndarray
    params: list
    future: np.ndarray | None = None
    late: np.ndarray | None = None


def pet_kernels(s, knots, levels):
    """Piecewise linear PET contrast, held level beyond final measurement."""
    # Sum of changes of slope times positive-part basis and its first two integrals.
    jump = np.diff(np.r_[0.0, np.diff(levels) / np.diff(knots), 0.0])
    positive = np.maximum(s[:, None] - knots, 0.0)
    return [positive @ jump, positive**2 @ jump / 2, positive**3 @ jump / 6]


def shapes(x=X, pet=PET, follow=OLE):
    # Evaluate at the masked visits, then at 24/30/36 months, then at 6/12/18
    # months after delayed initiation. No OLE outcomes used in model fitting.
    s = np.r_[x, follow, follow - 1]
    stop = 6 + len(follow)
    out = {}

    def add(key, label, desc, y, params=None, forecast=True):
        a = np.atleast_2d(y)
        a = a / a[:, 5:6]
        out[key] = Family(
            key,
            label,
            desc,
            a[:, :6],
            params if params is not None else [{}],
            a[:, 6:stop] - a[:, stop:] if forecast else None,
            a[:, stop:] if forecast else None,
        )

    level, once, twice = pet_kernels(s, np.r_[0.0, x[[0, 1, 3, 5]]], pet / pet[-1])
    add(
        "null",
        "No separation",
        "No treatment or differential measurement effect.",
        np.ones(6),
        forecast=False,
    )
    out["null"].shape[:] = 0
    add(
        "cascade",
        "Original cascade boundary",
        "Immediate sustained input removal, no tau amplification. Earliest possible normalized pure cascade.",
        s**2,
    )
    rates = [0.05, 0.15, 0.3, 0.6, 1.0]

    def boosted(r):
        z = 1.5 * r * s
        return np.expm1(z) - z

    add(
        "amplify",
        "Self-amplifying tau",
        "Immediate removal with continuing positive autonomous tau growth.",
        [boosted(r) for r in rates],
        [{"lambda_per_year": r} for r in rates],
    )
    add(
        "pet2",
        "Plaque → tau → decline",
        "Measured PET gap integrated twice. The slower input further delays separation.",
        twice,
    )
    add(
        "pet1",
        "Plaque → injury rate",
        "Measured PET gap integrated once. Plaque removal immediately changes the rate of injury.",
        once,
    )
    add(
        "pet0",
        "Plaque-linked state",
        "Clinical level follows current PET separation with no cumulative memory.",
        level,
    )
    # Nonlinear translation of measured plaque gap into a level or rate.
    options = [
        (n, ec)
        for n in (1, 2, 3, 4, 6, 8)
        for ec in (0.05, 0.1, 0.25, 0.5, 0.75, 1, 1.5, 2)
    ]

    def hill(z, n, ec):
        a = np.maximum(z, 0) ** n
        return a / (a + ec**n)

    hp = [{"Hill_n": n, "threshold": ec} for n, ec in options]
    add(
        "pet_hill",
        "Thresholded plaque response",
        "A nonlinear instantaneous clinical readout of the measured PET gap, with the half-response point in units of the final plaque gap.",
        [hill(level, n, ec) for n, ec in options],
        hp,
    )
    # Gaussian quadrature separately over each PET interval.
    nodes, weights = np.polynomial.legendre.leggauss(40)

    def accumulated(n, ec):
        total = np.zeros_like(s)
        bins = np.r_[0.0, x[[0, 1, 3, 5]], s.max()]
        for a, b in itertools.pairwise(bins):
            width = np.clip(s - a, 0, b - a)
            eta = a + np.outer(width, (nodes + 1) / 2)
            signal = np.interp(eta, bins[:-1], pet / pet[-1])
            total += width * (hill(signal, n, ec) @ weights) / 2
        return total

    add(
        "pet_rate_hill",
        "Saturating plaque → injury rate",
        "A small fraction of total PET separation can give most of the modeled rate change. The clinical difference then accumulates.",
        [accumulated(n, ec) for n, ec in options],
        hp,
    )
    add(
        "rate",
        "Constant rate reduction",
        "A sustained decrease in the rate of worsening. A timing benchmark with no molecular label.",
        s,
    )
    # Half-times are illustrative, not estimates of antibody pharmacokinetics.
    half = [0.25, 0.5, 1, 2, 3, 4, 6, 9, 12, 18, 24, 36]
    h = np.array(half)[:, None]
    k = 18 * np.log(2) / h
    relief = -np.expm1(-k * s)
    hp = [{"half_months": v} for v in half]
    add(
        "fast",
        "Rapid suppression of injury",
        "A soluble driver is suppressed progressively. Each interval of prevented injury adds to the gap.",
        s - relief / k,
        hp,
    )
    add(
        "pulse",
        "Transient soluble input → tau",
        "A short-lived reduction of tau input leaves a lasting tau gap even after that input returns. For a single start it generates the same curve as rapid suppression.",
        s - relief / k,
        hp,
    )
    add(
        "turnover",
        "Fast turnover of a downstream state",
        "Removal is immediate but the downstream difference relaxes to a plateau before it affects the rate of decline. Exactly the same curve as rapid suppression.",
        s - relief / k,
        hp,
    )
    add(
        "reversible",
        "Reversible functional relief",
        "Clinical level responds with a first-order delay to a sustained input. Its advantage decays after abrupt withdrawal.",
        relief,
        hp,
    )
    add(
        "waning",
        "Waning reduction in injury",
        "The rate advantage wanes exponentially but avoided injury remains avoided. Identical during treatment to reversible relief.",
        relief,
        hp,
    )
    add(
        "lag",
        "Delayed rate reduction",
        "A fixed waiting period precedes a constant rate advantage.",
        [np.maximum(s - v / 18, 0) for v in (1, 2, 3, 4, 6)],
        [{"lag_months": v} for v in (1, 2, 3, 4, 6)],
    )
    add(
        "level",
        "Immediate rating or symptom shift",
        "A one-time, persistent offset after treatment begins. The same shape could reflect perception or improved function.",
        np.ones_like(s),
    )
    # A two-step state response is a filter, not an integral of cumulative loss.
    p = [
        (a, b)
        for a in (0.25, 1, 2, 3, 4, 6, 9, 12)
        for b in (0.25, 1, 2, 3, 4, 6, 9, 12)
        if a <= b
    ]

    def delayed(a, b):
        u, v = 18 * np.log(2) / a, 18 * np.log(2) / b
        if a == b:
            return 1 - (1 + u * s) * np.exp(-u * s)
        return 1 - (v * np.exp(-u * s) - u * np.exp(-v * s)) / (v - u)

    add(
        "filter",
        "Two-stage reversible response",
        "Two sequential relaxing states produce a delayed, saturating clinical shift.",
        [delayed(a, b) for a, b in p],
        [{"first_half": a, "second_half": b} for a, b in p],
    )
    add(
        "acute",
        "Fast reversible response",
        "An acute reversible effect reaches at least half its plateau within three months.",
        relief[:5],
        hp[:5],
    )

    # Time-dependent direct suppression of the rate plus PET-mediated slower tau effects.
    def mix(key, label, note, early, late):
        # Shares refer to the end of the randomized period, not to composition of patients.
        f = early / early[:, 5:6]
        g = late / late[5]
        pairs = [(i, w / 20) for i in range(len(half)) for w in range(1, 20)]
        add(
            key,
            label,
            note,
            [w * f[i] + (1 - w) * g for i, w in pairs],
            [{"half_months": half[i], "early_share": w} for i, w in pairs],
        )

    mix(
        "two",
        "Reversible relief + cascade",
        "A reversible shift plus cumulative plaque-mediated tau prevention.",
        relief,
        twice,
    )
    mix(
        "two_rate",
        "Rapid rate change + cascade",
        "Two cumulative mechanisms, one with fast suppression and one tracking the double integral of PET.",
        s - relief / k,
        twice,
    )
    mix(
        "memory",
        "Reversible relief + rate reduction",
        "A temporary level response and accumulated prevention both contribute.",
        relief,
        s,
    )
    weights = np.arange(21) / 20
    add(
        "state_rate",
        "Plaque-linked state + rate reduction",
        "Part of the difference follows current plaque separation. A second part accumulates at a steady rate and persists after delayed initiation.",
        [w * level + (1 - w) * s for w in weights],
        [{"level_share": w} for w in weights],
    )
    # Study artefact scenarios. Observed counts cannot identify missing outcomes.
    add(
        "aria",
        "ARIA-E-linked rating offset",
        "Persistent bias in the fraction unblinded. Approximate cumulative event timing, with 72% by the first follow-up and 92% by the second.",
        np.array([0.72, 0.92, 0.94, 0.96, 0.98, 1.0]),
        forecast=False,
    )
    add(
        "missing",
        "Differential absence",
        "Same constant penalty among absent participants in both arms. Uses the excess fraction absent from the analysis set.",
        V["n_p"] / 875 - V["n_t"] / 859,
        forecast=False,
    )
    add(
        "missing_t",
        "Selective absence on treatment",
        "Only absent treated patients have extra decline. The analysis already handles missingness under assumptions.",
        1 - V["n_t"] / 859,
        forecast=False,
    )
    # Clinical expression of different rates of injury for an early and a late disease stage.
    add(
        "stage",
        "Stage-dependent loss of benefit",
        "A constant advantage fades after a fraction of susceptible patients progress out of the sensitive stage.",
        [np.minimum(s, v / 18) for v in (3, 6, 9, 12, 15)],
        [{"stop_month": v} for v in (3, 6, 9, 12, 15)],
        forecast=False,
    )
    return out


def rms(z):
    return float(np.sqrt(np.mean(np.square(z))))


def fit(family, gap, keep, precision=None):
    f = family.shape[:, keep]
    y = gap[keep]
    w = np.eye(len(y)) if precision is None else precision
    num = f @ w @ y
    den = np.sum((f @ w) * f, axis=1)
    a = np.maximum(0, np.divide(num, den, out=np.zeros_like(num), where=den > 0))
    i = int(np.argmax(a * num))
    return i, float(a[i]), a[i] * family.shape[i]


def joint(family, p, t, x, keep):
    """Symmetric mean of the arms has its own common linear + quadratic trend."""
    co = np.linalg.lstsq(np.c_[x, x * x][keep], ((p + t) / 2)[keep], rcond=None)[0]
    middle = np.c_[x, x * x] @ co
    _, _, b = fit(family, p - t, keep)
    return middle + b / 2, middle - b / 2


def score(family, x=X, alt=False):
    key = "alt_" if alt else ""
    b, p, t = [V[key + v] for v in ("gap", "p", "t")]
    allrows = np.ones(6, dtype=bool)
    idx, a, f = fit(family, b, allrows)
    pred, pc, tc = [], [], []
    for i in range(6):
        keep = np.arange(6) != i
        pred.append(fit(family, b, keep)[2][i])
        pp, tt = joint(family, p, t, x, keep)
        pc.append(pp[i])
        tc.append(tt[i])
    pp, tt = joint(family, p, t, x, allrows)
    early = fit(family, b, np.arange(6) < 4)[2]

    def transfer(observed, pattern):
        if not pattern[-1]:
            return None
        return rms(observed[:-1] / observed[-1] - pattern[:-1] / pattern[-1])

    delay = a * family.future[idx] if family.future is not None else None
    return {
        "label": family.label,
        "note": family.note,
        "grid": len(family.params),
        "choice": family.params[idx],
        "endpoint": a,
        "curve": f,
        "rmse": rms(f - b),
        "max_error": max(abs(f - b)),
        "loo": pred,
        "loo_rmse": rms(pred - b),
        "forward": early[4:],
        "forward_rmse": rms(early[4:] - b[4:]),
        "paired_p": pp,
        "paired_t": tt,
        "paired_rmse": rms(np.r_[p - pp, t - tt]),
        "paired_loo_rmse": rms(np.r_[p - pc, t - tc]),
        "adas_shape": transfer(ADAS, f),
        "adl_shape": transfer(ADL, f[[1, 3, 5]]),
        "ole_if_portable": delay,
        "ole_rmse": rms(delay - DELAY) if delay is not None else None,
    }

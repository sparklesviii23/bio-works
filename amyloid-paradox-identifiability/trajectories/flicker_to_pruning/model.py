"""Three-state kinetic model. All outputs are [IN-SILICO SIMULATION]."""

from dataclasses import dataclass

import numpy as np

YEAR = 365.25  # internal time in days
MONTH = YEAR / 12
STOP = 79 * 7
LN2 = np.log(2)
SV = -np.log(0.94) / 2  # conditional two-year tracer proxy, per year


@dataclass(frozen=True)
class Case:
    bridge: int = 1
    r: float = 0.01  # fraction stalled among survivors before relief
    recovery_h: float = 1.0  # half-time for an isolated stall to reverse
    residence_d: float = 3.0  # B2 mean time from commitment to removal
    removable: float = 0.65  # share of two-year proxy log loss
    rate: float = SV
    growth: float = 0.14  # autonomous growth per year
    relief: float = 0.6  # asymptotic fractional reduction in target stalls
    onset: float = 1.5  # months, relief half-rise
    wash: float = 0.5  # months, post-stop relief half-decay
    residual: float = 0.0  # persistent fraction of relief
    stop: float = STOP
    fatigue: float = 0.0  # prior-stall memory half-time (months), only B3
    reserve: float = 1.0  # starting structural fraction
    stage_tau: float = 1.0  # multiplies autonomous hazard only
    stage_input: float = 1.0  # multiplies susceptible hazard and initial stalled fraction

    def __post_init__(self):
        if self.fatigue < 0 or (self.fatigue > 0 and self.bridge != 3):
            raise ValueError("Fatigue applies to B3 only")
        if (
            self.bridge not in (1, 2, 3)
            or min(
                self.residence_d,
                self.recovery_h,
                self.onset,
                self.wash,
                self.rate,
                self.stage_input,
                self.reserve,
            )
            <= 0
        ):
            raise ValueError("Check bridge and positive kinetics")
        if not (
            0 < self.removable <= 1
            and 0 <= self.relief <= 1
            and 0 <= self.residual <= 1
            and 0 < self.r0 < 1
            and 0 <= self.stage_tau
            and self.reserve <= 1
            and self.stop >= 0
        ):
            raise ValueError("Outside model domain")

    @property
    def j(self):
        return self.rate * self.removable * self.stage_input / YEAR

    @property
    def r0(self):
        return self.j * self.residence_d if self.bridge == 2 else self.r * self.stage_input


def step(A, R, on, off, cut, background, dt):
    """Exact exponential of the transient 2x2 generator, scalar or batched.

    The slow eigenvalue uses the determinant to avoid subtracting close roots.
    The equal-root limit includes the Jordan term.
    """
    s = on + off + cut
    diff = np.sqrt((on - cut) ** 2 + off * (off + 2 * (on + cut)))
    fast = (s + diff) * 0.5
    slow = on * cut / np.where(fast == 0, 1, fast)
    w = np.exp(-(slow + background) * dt)
    c = -np.expm1(-diff * dt) / np.where(diff == 0, 1, diff)
    c = np.where(diff == 0, dt, c)
    return (
        w * (A + c * ((slow - on) * A + off * R)),
        w * (R + c * (on * A + (slow - off - cut) * R)),
    )


def growth_mean(z):
    """Integral mean of exp over [0,z]."""
    return np.where(z == 0, 1.0, np.expm1(z) / np.where(z == 0, 1.0, z))


def simulate(cases, days, max_step=0.125, downstream_only=False, block_glia=0.0):
    """Batched arms starting at day zero. Outputs shaped (case, visit).

    B1 and B3 use the same generator, with different causes assigned to cut.
    B2 prevents entry into a terminal stall. The downstream-only control
    suppresses exit to L instead. A glial block acts on cut, never on B3.
    """
    days = np.asarray(days, float)
    if days.ndim != 1 or len(days) == 0 or days[0] < 0 or np.any(np.diff(days) <= 0):
        raise ValueError("Use distinct, increasing nonnegative days")
    if not cases or max_step <= 0 or not 0 <= block_glia <= 1:
        raise ValueError("Invalid simulation options")

    def vec(name):
        return np.array([getattr(c, name) for c in cases], float)

    b, x, j, reserve = map(vec, ("bridge", "r0", "j", "reserve"))
    off = np.where(b == 2, 0.0, 24 * LN2 / vec("recovery_h"))
    cut = j / x * np.where(b == 3, 1.0, 1 - block_glia)
    g = vec("growth") / YEAR
    tau = (
        vec("rate")
        * (1 - vec("removable"))
        * vec("stage_tau")
        / (YEAR * growth_mean(g * (2 * YEAR)))
    )
    v, top, stop = LN2 / (MONTH * vec("onset")), vec("relief"), vec("stop")
    k, floor = LN2 / (MONTH * vec("wash")), vec("residual")

    def signal(t):
        return (
            -top
            * np.expm1(-v * np.minimum(t, stop))
            * (floor + (1 - floor) * np.exp(-k * np.maximum(t - stop, 0)))
        )

    A, R = reserve * (1 - x), reserve * x
    fatigued = vec("fatigue") > 0
    history = np.ones_like(x)
    memory_rate = LN2 / (MONTH * np.where(fatigued, vec("fatigue"), 1))
    use_memory = fatigued.any()
    t = 0.0
    records = []
    # Include every switch point even for non-integer step lengths.
    knots = np.union1d(days, stop[(stop > 0) & (stop < days[-1])])
    requested = set(days)
    for end in knots:
        n = max(1, int(np.ceil((end - t) / max_step)))
        dt = (end - t) / n
        for i in range(n):
            mid = t + (i + 0.5) * dt
            u = signal(mid)
            a = 1.0 if downstream_only else (1 - u)
            on = j * a + off * x * a / (1 - x * a)
            removal = cut * (1 - u) if downstream_only else cut
            if use_memory:
                # A higher history of stalled occupancy increases the intrinsic
                # probability of failure during each new stall (B3 variant).
                decay = np.exp(-memory_rate * dt / 2)
                avg = (1 - u) + (history - (1 - u)) * decay
                history = (1 - u) + (avg - (1 - u)) * decay
                removal = removal * np.where(fatigued, avg, 1.0)
            h = tau * np.exp(g * mid)
            A, R = step(A, R, on, off, removal, h, dt)
        t = end
        if t in requested:
            u = signal(t)
            p = cut * R * ((1 - u) if downstream_only else 1.0)
            if use_memory:
                p = p * np.where(fatigued, history, 1.0)
            h = tau * np.exp(g * t)
            records.append(
                {
                    "A": A,
                    "R": R,
                    "L": 1 - A - R,
                    "N": A + R,
                    "stalled": R / (A + R),
                    "relief": u,
                    "cut": p * YEAR,
                    "tau": h * (A + R) * YEAR,
                    "glia": np.where(b == 3, 0.0, p * YEAR),
                    "intrinsic": np.where(b == 3, p * YEAR, 0.0),
                }
            )
    return {key: np.stack([r[key] for r in records], axis=1) for key in records[0]}


def placebo(cases, days):
    """Analytic unperturbed solution at constant conditional stall fraction."""

    def col(name):
        return np.array([getattr(c, name) for c in cases])[:, None]

    y = np.asarray(days)[None, :] / YEAR
    x, j, g = col("r0"), col("j") * YEAR, col("growth")
    tau = col("rate") * (1 - col("removable")) * col("stage_tau") / growth_mean(2 * g)
    N = col("reserve") * np.exp(-j * y - tau * y * growth_mean(g * y))
    return {
        "A": N * (1 - x),
        "R": N * x,
        "L": 1 - N,
        "N": N,
        "stalled": x + 0 * N,
        "cut": N * j,
        "tau": N * tau * np.exp(g * y),
        "relief": N * 0,
        "glia": np.where(col("bridge") == 3, 0.0, N * j),
        "intrinsic": np.where(col("bridge") == 3, N * j, 0.0),
    }


def paired(cases, days, **options):
    p, t = placebo(cases, days), simulate(cases, days, **options)
    structure = t["N"] - p["N"]
    active = t["A"] - p["A"]
    # The B2 terminal queue can change size even without any recovery.
    composition = t["N"] * (p["stalled"] - t["stalled"])
    return {
        "active": active,
        "structural": structure,
        "composition": composition,
        "injury": p["cut"] - t["cut"] + p["tau"] - t["tau"],
        "glia": p["glia"] - t["glia"],
        "cut": p["cut"] - t["cut"],
        "placebo": p,
        "treated": t,
    }

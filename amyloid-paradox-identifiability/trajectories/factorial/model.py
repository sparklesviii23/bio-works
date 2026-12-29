"""Matched potential outcomes for two independent perturbations of one reference state.

Time is in days. Benefits are relative to the untreated trajectory. This is a
counterfactual model, with no person-specific claims or real tau dose mapping.
"""

import csv
import sys
from dataclasses import dataclass
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "biophysics"))
import kinetics as k
import pathways as p

OUT = HERE / "results"
ARMS = ("neither", "amyloid", "tau", "both")
OUTCOMES = ("injury", "ng", "cdr", "sv2a")
VISITS = (7, 14, 28, 42, 56, 70, 84, 91, 112, 140, 154, 168, 189, 273, 371, 455, 553)
SCHEDULES = {"continuous": (0, None), "pulse": (56, 140), "late": (84, None)}


def save(name, rows):
    OUT.mkdir(exist_ok=True)
    with (OUT / name).open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0], lineterminator="\n")
        writer.writeheader()
        for row in rows:
            writer.writerow(
                {
                    key: f"{v:.10g}" if isinstance(v, (float, np.floating)) else v
                    for key, v in row.items()
                }
            )


def window(t, x, width=14):
    """Mean over preceding days. Before baseline treatment effect was zero."""
    a = p.area(t, x)
    return (a - np.interp(t - width, t, a, left=0)) / width


def blockade(t, start, stop, half):
    """Unit-strength hypothetical suppression, identical kinetic law in T and AT."""
    if half <= 0 or start < 0 or (stop is not None and stop <= start):
        raise ValueError("invalid switch timing")
    rate = np.log(2) / half
    on = -np.expm1(-rate * np.maximum(t - start, 0))
    if stop is not None:
        on -= -np.expm1(-rate * np.maximum(t - stop, 0))
    return on


@dataclass(frozen=True)
class Design:
    efficacy: float = 0.80
    schedule: str = "continuous"
    half: float = 7
    pathway: str = "events"
    access: float = 1.0
    combo_access: float | None = None
    overlap: str = "fractional"
    ceiling: float = 1.0
    # An additional interaction outside tau, in units of the A-driven direct response.
    interference: float = 0.0

    def __post_init__(self):
        if not (
            0 <= self.efficacy <= 1
            and 0 < self.ceiling <= 1
            and 0 <= self.interference <= 1
            and self.half > 0
        ):
            raise ValueError("invalid fraction or half-life")
        if self.schedule not in SCHEDULES or self.overlap not in (
            "fractional",
            "clamp",
        ):
            raise ValueError("invalid design")


class Brain:
    def __init__(self, steps=24):
        pk = k.exposure(steps=steps)
        self.t = pk["days"]
        self.dt = self.t[1]
        self.steps = steps
        self.tau_lag = p.RECOVERY
        self.access = (1.0, 0.5, 0.25)
        b = k.binding(
            pk, [k.Case("small", access=r, source="common") for r in self.access]
        )
        self.untreated = b["untreated"][:, 0]
        self.x = {
            r: 1 - b["free"][:, j] / self.untreated for j, r in enumerate(self.access)
        }
        self.bound = {r: b["bound"][:, j] for j, r in enumerate(self.access)}
        self.zero = np.zeros_like(self.t)
        self.mean_rate = p.PLACEBO[-1] / k.END
        self.fd = self.share(self.x[1.0])
        # A-only Clarity AD CSF neurogranin anchor. Use ONE mapping throughout.
        with (HERE.parent / "mechanisms/markers.csv").open() as f:
            ng = next(r for r in csv.DictReader(f) if r["marker"] == "CSF neurogranin")
        self.ng_data = np.fromstring(ng["placebo_minus_treated"], sep=" ")
        self.ng_gain = (
            self.ng_data[-1] / window(self.t, self.fd * self.H(self.x[1.0]))[-1]
        )

    def H(self, x):
        return p.smooth(x, self.dt, self.tau_lag)

    def share(self, x):
        # The same uniform-injury scale as ../discrimination/compare.py.
        return p.GAP[-1] / (self.mean_rate * np.trapezoid(self.H(x), self.t))

    def event(self, x, kind):
        if kind == "matched":
            return x
        if kind not in ("soluble", "events"):
            raise ValueError("unknown tau response")
        return p.tau(self.t, x, kind)

    def run(self, d=Design(), w=1.0):
        """w is the fraction of A's calibrated endpoint benefit routed through tau.

        Common upstream states are computed for all arms before any outcome is read.
        Direct and mediated worlds both permit a tau main effect of the same size.
        """
        if not 0 <= w <= 1:
            raise ValueError("invalid mediated fraction")
        t = self.t
        z = d.efficacy * blockade(t, *SCHEDULES[d.schedule], d.half)
        fe = self.share(self.event(self.x[1.0], d.pathway))
        if self.fd + fe > 1:
            raise ValueError("independent injury components exceed total")
        result = {}
        for arm in ARMS:
            has_a = arm in ("amyloid", "both")
            has_t = arm in ("tau", "both")
            access = (
                d.combo_access
                if arm == "both" and d.combo_access is not None
                else d.access
            )
            x = self.x[access] if has_a else self.zero
            b = self.bound[access] if has_a else self.zero
            u = z if has_t else self.zero
            e = self.event(x, d.pathway)
            # True tau event suppression from both independent interventions.
            # A clamp fixes the absolute trajectory, even if it restores activity.
            q = u if d.overlap == "clamp" and has_t else 1 - (1 - u) * (1 - e)
            independent = self.fd * x * (1 - d.interference * u) + fe * u
            mediated = fe * q
            raw = (1 - w) * independent + w * mediated
            prevent = self.H(np.minimum(raw, d.ceiling))
            a = p.area(t, prevent)
            survival = np.exp(-p.SV_RATE * t)
            result[arm] = {
                "free": self.untreated * (1 - x),
                "bound": b,
                "amyloid_block": 100 * x,
                "tau_block": 100 * u,
                "tau_activity": 100 * (1 - q),
                "injury": 100 * prevent,
                "ng": self.ng_gain * window(t, prevent),
                "cdr": self.mean_rate * a,
                "sv2a": 100 * survival * np.expm1(p.SV_RATE * a),
            }
        return result


def four(values):
    """Compute benefits and a signed difference in differences on any one scale."""
    control, a, t, at = values
    before = a - control
    after = at - t
    return before, after, before - after


def sample(result, key, i):
    return [result[arm][key][i] for arm in ARMS]

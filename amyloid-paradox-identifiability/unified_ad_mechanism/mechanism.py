"""Linked counterfactual model. Parameters without a measured counterpart are scenarios."""

from dataclasses import dataclass, replace
from math import exp, log, sqrt
import numpy as np
import pandas as pd
from common import V, ROOT, data


@dataclass(frozen=True)
class Case:
    psen: str = "control"
    po: float = -1
    iso: float = 1.0
    ano: float = 1.0
    route: str = "lipid"
    ip: float = 1.0
    eaat: float = 0.68
    c3: float = 1.0
    apo: str = "E3"
    ambient: float = 300.0
    oligomer: float = 24.0
    r47: int = 0
    ps_factor: float = 2.0
    overlap: float = 0.0
    gate: float = 1.0
    brake: float = 0.0
    clearance: float = 0.0
    activity: float = 1.0
    release: float = 0.36
    template: float = 0.17
    uptake: float = 1.0
    coupling: str = "assist"
    assay: str = "field"
    loss: float = 0.75
    archive: float = 0.50
    neural: float = 0.5
    khalf: float = 1.1
    recovery: float = 4.0
    efficacy: float = 1.0
    tax: float = 0.03
    stress: float = 1.0


def environment():
    mem = data("memory")
    m = mem.query(
        "species=='human' and lesion=='random' and method in ('core','silent','copies','tags') and eligible>=20"
    )
    curves = {
        k: b.sort_values("loss")[["loss", "fraction"]].values.tolist()
        for k, b in m.groupby("method")
    }
    potentials = pd.read_csv(ROOT / "interfaces/results/apo_potential.csv")
    r = potentials.query("code=='1NFN' and salt_M==0.15").iloc[0]
    aff = pd.read_csv(ROOT / "interfaces/results/apo_assay_challenges.csv").query(
        "site=='helix' and salt_scenario_M==.15"
    )
    ratios = dict(zip(aff.method, aff.ratio_Ch_E3))
    ratios["field"] = float(r.monoanion_Kd_ratio_at_mean)
    return dict(
        v=V,
        helix=ratios["field"],
        ratios=ratios,
        mem=curves,
        placebo=data("clarity").placebo.tolist(),
        volume=data("volume").query("study=='CLARITY'").excess_loss.tolist(),
    )


ENV = environment()


def binding(p, ps):
    # PS is an effective membrane activity. At overlap=0 the protein site remains independent of PS.
    kd = V["kd4"] if p.apo == "E4" else V["kd3"]
    e = p.ambient / (kd * (V["kd4h"] / V["kd4"] if p.r47 else 1))
    a = p.oligomer * (1 - p.clearance) / V["kda"]
    s = 24 * ps / (p.ps_factor if p.r47 else 1)
    w = 1 - p.overlap
    z = 1 + e + a + s + w * (e + a) * s
    return dict(
        ps_occ=s * (1 + w * (e + a)) / z,
        apo_occ=e * (1 + w * s) / z,
        ab_occ=a * (1 + w * s) / z,
        dual=w * (e + a) * s / z,
        empty=1 / z,
        logZ=log(z),
    )


def spine(p, trace=False, step=2):
    # Driven, linearized uptake and ER pool, with nonlinear channel opening and lipid exchange.
    g = ip = c = x = avg = integral = peak = crest = 0.0
    er = 1.0
    drive = p.stress * (1 - p.clearance) * p.iso
    po = V[p.psen] if p.po < 0 else p.po
    ca_gain = p.ano if p.route == "calcium" else 1.0
    scram = 0.18 * (0.46 + 0.54 * p.ano if p.route == "lipid" else 1.0)
    flip = log(2) / p.recovery
    rows = []
    for t in range(0, 3600, step):
        burst = 1 if t % 120 < 12 else 0.04
        g0 = drive * (0.25 + 0.75 * p.activity) * (1 - 0.55 * p.brake) * burst
        g += (g0 / p.eaat - g) * (1 - exp(-step * p.eaat / 4))
        ip += (g * g / (0.36 + g * g) - ip) * (1 - exp(-step / 10))
        o = po * p.ip * ip
        flux = 0.012 * o * ca_gain * er
        er += (1 - er) * (1 - exp(-step / 40)) - step * flux
        # The calcium variable represents local excess over baseline in micromolar.
        c += (0.32 * g / (0.65 + g) + 520 * flux - c) * (1 - exp(-step / 3))
        k = scram * c / (p.khalf + c)
        x += (k / (2 * k + flip) - x) * (1 - exp(-(2 * k + flip) * step / 60))
        avg += x * step / 3600
        integral += c * step / 3600
        peak = max(peak, x)
        crest = max(crest, c)
        if trace and (t + step) % 10 == 0:
            rows.append(dict(sec=t + step, glutamate=g, ip3=ip, open=o, store=er, ca=c, ps=x))
    return dict(ps=avg, ca=integral, ca_peak=crest, ps_peak=peak, er=er), rows


def circuit(p, trace=False, step=2):
    s, events = spine(p, trace, step)
    b = binding(p, s["ps"])
    h, q, x, lq, lx, e, area = 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0
    removal = p.gate * (0.76 * b["ps_occ"] + 0.24 * p.c3 * s["ps"] / (s["ps"] + 0.06))
    gain = (1 - p.brake) * p.activity
    lines = []
    for i in range(96):
        excess = gain * max(0, (4 * x - 0.86 * q) / (h + q + x) + 0.40 * e)
        area += excess / 96
        e += (excess / (1 + excess) - e) * (1 - exp(-0.5 / 14))
        attack = 0.24 * s["ca"] * (1 + 0.35 * excess)
        hit = h * (1 - exp(-0.5 * attack))
        noisy = min(0.85, 0.18 + 0.22 * gain + 0.09 * excess)
        glia = 0.27 * removal * (1 - exp(-max(0, 0.5 * i - 15) / 7))
        rq = 0.042
        rx = 0.013 + 0.048 * p.efficacy * p.brake
        dq = 0.0018 + 0.2 * glia
        dx = 0.0018 + glia
        leaveq = q * (1 - exp(-0.5 * (rq + dq)))
        leavex = x * (1 - exp(-0.5 * (rx + dx)))
        h += -hit + leaveq * rq / (rq + dq) + leavex * rx / (rx + dx)
        q += hit * (1 - noisy) - leaveq
        x += hit * noisy - leavex
        lq += leaveq * dq / (rq + dq)
        lx += leavex * dx / (rx + dx)
        if trace:
            lines.append(
                dict(
                    hour=(i + 1) / 2,
                    healthy=h,
                    quiet=q,
                    noisy=x,
                    removed=lq + lx,
                    activity_start=excess,
                )
            )
    z = gain * max(0, (4 * x - 0.86 * q) / (h + q + x) + 0.40 * e)
    return (
        dict(
            **s,
            **b,
            healthy=h,
            quiet=q,
            noisy=x,
            loss_q=lq,
            loss_x=lx,
            excess=z,
            mean_excess=area,
            useful=h * (1 - p.brake * p.tax),
            signal=removal,
        ),
        events,
        lines,
    )


def growth(p, d):
    a = 1 / ENV["ratios"][p.assay] if p.apo == "Ch" else 1.0
    # Alternative assumptions about the direction in which HSPG binding affects neuronal entry.
    if p.coupling == "compete":
        a = 1 / a
    if p.coupling == "null":
        a = 1.0
    u = 0.96 * p.uptake * (0.4 + 0.6 * a)
    clear = log(2) * 365 / V["ext"]
    # r includes a downstream successful templating yield, per template-year.
    r = 22 * p.release * (1 + 0.8 * d["mean_excess"])
    decay = 0.55
    r0 = (p.template + r * u / (clear + u)) / decay
    b = p.template - decay
    lam = 0.5 * (b - clear - u + sqrt((b + clear + u) ** 2 + 4 * r * u))
    return dict(
        r0=r0,
        unforced=(p.template + 22 * p.release * u / (clear + u)) / decay,
        growth=lam,
        entry=u,
        release_flux=r,
        clear=clear,
    )


def burden(p, d, k):
    # Total seed approximation for a homogeneous, mass-conserving network, low burden.
    t = 0.10
    free = 0.0
    hist = []
    for i in range(1, 541):
        birth = (p.template * t + k["entry"] * free + 0.18 * d["ca"]) * (1 - t)
        t += (birth - 0.55 * t) / 360
        free += (k["release_flux"] * t - (k["entry"] + k["clear"]) * free) / 360
        if i % 90 == 0:
            hist.append(t)
    return hist


def recover(p):
    def f(name):
        x, y = np.array(ENV["mem"][name]).T
        return float(np.interp(p.loss, x, y))

    return f("silent") * p.archive + f("core") * (1 - p.archive)


def solve(p=Case()):
    d, _, _ = circuit(p)
    k = growth(p, d)
    t = burden(p, d, k)
    return {
        **d,
        **k,
        "recover": recover(p),
        "t": t,
        "t18": t[-1],
        "neural_ml": ENV["volume"][-1] * p.neural,
    }


def cost(p, z, i):
    # Composite impairment index. Cost penalizes suppressing otherwise useful transmission.
    return (
        0.28 * z["ca"]
        + 0.23 * (1 - z["useful"])
        + 0.17 * z["mean_excess"]
        + 0.32 * z["t"][i]
        + p.tax * p.brake * (1 - min(1, p.activity * 0.5))
    )


def calibration():
    p = Case()
    a = solve(p)
    b = solve(replace(p, clearance=0.4))
    return 0.451 / 1.663 / (1 - cost(p, b, 5) / cost(p, a, 5))


SCALE = calibration()


def compare(p, reference=None):
    if reference is None:
        reference = replace(p, brake=0.0, clearance=0.0)
    a = solve(reference)
    z = solve(p)
    scale = 1 + z["recover"]
    refscale = 1 + recover(Case())
    # Normalize to the reference memory mixture at the single calibration point.
    mult = scale * SCALE / refscale
    frac = [mult * (1 - cost(p, z, i) / max(1e-10, cost(reference, a, i))) for i in range(6)]
    return dict(**z, slow=frac[-1], cdr=[v * (1 - f) for v, f in zip(ENV["placebo"], frac)])

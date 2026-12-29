"""Vectorized HH soma, spine and local Na model. Rates use ms, mV, mM and pA per pF."""

from pathlib import Path
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent
DATA, OUT = ROOT / "data", ROOT / "results"
SIM = "[IN-SILICO SIMULATION]"
BOUND = "[INFERRED PHYSICAL BOUND]"
PRE = "[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL]"
HUM = "[OBSERVED HUMAN SINGLE-CELL/TISSUE]"
T = pd.read_csv(DATA / "huang.csv").set_index("endpoint")


def write(name, d, tag=SIM):
    q = pd.DataFrame(d)
    q["evidence"] = tag
    q.to_csv(OUT / (name + ".csv"), index=False, float_format="%.10g")
    return q


# All parameters besides explicitly transferred measurements are modeling assumptions.
B = dict(
    gn=45.0,
    gk=7.0,
    gl=0.14,
    ga=0.15,
    na0=13.0,
    naref=30.0,
    nafactor=0.025,
    ts=6.0,
    hill=2.4,
    gh=1.0,
    pulse=36.0,
    tonic=7.0,
    rate=1.0,
    activation=-21.0,
    amyloid=1.0,
    brake=0.0,
    block=0.0,
    coupling=1.0,
    a=1.0,
    kc=1.0,
    transient=1.0,
    sk=0.0,
    kmax=0.16,
    flip=4.0,
    er=0.10,
    ec0=T.loc["ec50", "control"],
    ec1=T.loc["ec50", "loss"],
    i0=T.loc["current", "control"],
    i1=T.loc["current", "loss"],
)


def pars(x):
    return {k: np.asarray([row.get(k, v) for row in x], float) for k, v in B.items()}


def sig(x):
    return 1 / (1 + np.exp(-x))


def run(cases, dt=0.025, end=480.0, keep=0):
    """Single 2 ms pulse at t=10 and step with periodic synaptic drive from 100 ms."""
    p = pars(cases)
    n = len(cases)
    a = p["a"]
    u = p["coupling"] * (1 - a)
    ec = p["ec0"] * (1 - u) + p["ec1"] * u

    def hill(x):
        return 1 / (1 + (ec / x) ** p["hill"])

    rect = lambda v: 0.12 + 0.88 * sig((v + 18) / 23)
    g0 = p["i0"] / 145 * (1 + (p["ec0"] / p["naref"]) ** p["hill"]) / rect(60.0)
    g1 = p["i1"] / 145 * (1 + (p["ec1"] / p["naref"]) ** p["hill"]) / rect(60.0)
    g = (g0 * (1 - u) + g1 * u) * p["kc"] * (1 - p["block"])
    clamp = g * 145 * rect(60.0) * hill(p["naref"])
    v = np.full(n, -60.0)
    w = v.copy()
    na = p["na0"].copy()

    def minf(v):
        return sig((v - p["activation"]) / 6)

    hinf = lambda v: sig((-v - 41) / 6)
    ninf = lambda v: sig((v + 22) / 10)
    mp = lambda v: sig((v + 35) / 5)
    m = minf(v)
    h = hinf(v)
    d = ninf(v)
    s = hill(na)
    sk = np.zeros(n)
    prev = np.zeros(n)
    vl = v.copy()
    ikna = g * s * rect(v) * (v + 85)
    hold = (
        (p["gn"] * m**3 * h + 0.05 * mp(v)) * (v - 55)
        + p["gk"] * d**4 * (v + 85)
        + p["gl"] * (v + 60)
        + ikna
    )
    ca = np.zeros(n)
    peak = ca.copy()
    spikes = ca.copy()
    caarea = ca.copy()
    caocc = ca.copy()
    avgi = ca.copy()
    low = np.full(n, 1e3)
    high = np.full(n, -1e3)
    first = np.full(n, np.nan)
    last = first.copy()
    threshold = first.copy()
    trace = []
    N = round(end / dt)
    for i in range(N):
        t = i * dt
        m += (minf(v) - m) * (1 - np.exp(-dt / (0.11 + 0.17 * sig((-v - 25) / 9))))
        h += (hinf(v) - h) * (1 - np.exp(-dt / (p["gh"] * (1.9 + 6 * sig((-v - 27) / 8)))))
        d += (ninf(v) - d) * (1 - np.exp(-dt / (p["gh"] * (3.7 + 4 * sig((-v - 25) / 8)))))
        s += (hill(na) - s) * (1 - np.exp(-dt / p["ts"]))
        gna = p["gn"] * m**3 * h
        gp = 0.05 * mp(v)
        gnapt = gp * (55 - v) - 0.05 * mp(-60.0) * 115
        gi = gna + gp
        kn = g * s * rect(v)
        sk += (ca / (0.55 + ca) - sk) * (1 - np.exp(-dt / 35))
        ko = p["gk"] * d**4 + kn + p["sk"] * sk
        kcur = kn * (v + 85)
        gap = 0.018
        gt = gi + ko + p["gl"] + gap
        ext = (
            p["pulse"] if 10 <= t < 12 else p["tonic"] * (1 - 0.45 * p["brake"]) if t >= 100 else 0
        )
        target = (hold + ext + 55 * gi - 85 * ko - 60 * p["gl"] + gap * w) / gt
        vn = v + (target - v) * (1 - np.exp(-gt * dt))
        if t >= 100:
            phase = ((t - 100) * p["rate"]) % 50
            syn = p["amyloid"] * (1 - p["brake"]) * (0.02 + 0.7 * np.exp(-phase / 5))
        else:
            syn = 0.0
        nm = 1 / (1 + 0.28 * np.exp(-0.062 * w))
        r = 1.8 + p["ga"] + syn * (0.36 + nm)
        wn = w + ((1.8 * v - 60 * p["ga"]) / r - w) * (1 - np.exp(-dt * r))
        na += (p["na0"] - na) * (1 - np.exp(-dt / 65)) + dt * p["nafactor"] * (
            p["transient"] * gna * (55 - v) + 2 * gnapt
        )
        if 10 <= t < 90:
            high = np.maximum(high, vn)
            rising = (v < 0) & (vn >= 0) & np.isnan(first)
            falling = (v >= 0) & (vn < 0) & np.isnan(last)
            crossing = t - dt * v / np.where(v == vn, 1, vn - v)
            first = np.where(rising, crossing, first)
            last = np.where(falling, crossing, last)
            slope = (vn - v) / dt - ext
            cross = (20 - prev) / np.where(slope == prev, 1, slope - prev)
            threshold = np.where(
                np.isnan(threshold) & (slope >= 20), vl + (v - vl) * cross, threshold
            )
            prev = slope
            vl = v
            if t >= 20:
                low = np.minimum(low, vn)
        if t >= 100:
            spikes += (v < 0) & (vn >= 0)
            # Local calcium transients, including receptor and voltage-dependent influx.
            ctarget = 16 * sig((w + 15) / 5) + 2 * syn * nm + p["er"] * p["amyloid"]
            ca += (ctarget - ca) * (1 - np.exp(-dt / 35))
            caarea += ca * dt
            caocc += ca / (1.1 + ca) * dt
            avgi += kcur * dt
            peak = np.maximum(peak, ca)
        v, w = vn, wn
        if keep and i % keep == 0:
            trace.append(np.stack([v, w, na, s, kcur, ca], axis=-1))
    window = max(end - 100, dt)
    metrics = dict(
        clamp=clamp,
        width=last - first,
        threshold=threshold,
        peak=high,
        ahp=-60 - low,
        spikes=spikes,
        rate=spikes * 1000 / window,
        ca=caarea / window,
        ca_peak=peak,
        occ=caocc / window,
        ik=avgi / window,
    )
    return pd.DataFrame(metrics), np.array(trace)

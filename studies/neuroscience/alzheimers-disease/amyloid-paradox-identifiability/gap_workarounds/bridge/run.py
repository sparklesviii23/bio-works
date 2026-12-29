"""ALZ 6 transport model. Offline calculations on frozen public summaries only."""

from pathlib import Path
import numpy as np
from scipy.special import expit
import pandas as pd

ROOT = Path(__file__).resolve().parent
D = ROOT / "data"
O = ROOT / "results"
O.mkdir(exist_ok=True)
TRIAL = "[OBSERVED HUMAN TRIAL]"
SIM = "[IN-SILICO SIMULATION]"
BOUND = "[INFERRED PHYSICAL BOUND]"
WEEKS = 76
YR = 365.25 / 7
G = pd.read_csv(D / "arms.csv")
A = pd.read_csv(D / "anchors.csv").set_index("measure")
V = A.value
ARMS = G.arm.tolist()
CW = np.array([0, 24, 52, 76])
PW = np.array([0, 4, 8, 12, 24, 36, 52, 64, 76])
N = 8192


def write(name, data, tag=SIM):
    z = pd.DataFrame(data).copy()
    z["evidence"] = tag
    z.to_csv(O / (name + ".csv"), index=False, float_format="%.10g")
    return z


def curves():
    t = pd.read_csv(D / "table2.csv")
    v = pd.read_csv(D / "vectors.csv")
    v["ptau_fig"] = (v.zero - v.y) * v.unit / (v.end - v.zero)
    v["ptau_se_fig"] = (v.yhi - v.ylo) * v.unit / (v.end - v.zero) / 2
    wide = t.pivot(index=["arm", "week"], columns="outcome", values=["mean", "se"])
    wide.columns = [b + ("_se" if a == "se" else "") for a, b in wide.columns]
    out = []
    for arm in ARMS:
        u = v[(v.arm == arm) & (v.lock == "final")].set_index("week")
        prev = v[(v.arm == arm) & (v.lock == "interim")].set_index("week")
        for wk in PW:
            row = dict(
                arm=arm,
                week=wk,
                ptau_source=("Table 2" if wk in CW[1:] else "Fig 1E") if wk else "definition",
            )
            if wk in CW[1:]:
                row.update(wide.loc[(arm, wk)].to_dict())
            if not wk:
                row.update({k: 0 for k in wide.columns})
            if wk:
                for k in ["ptau", "ptau_se"]:
                    row[k + "_fig"] = u.at[wk, k + "_fig"]
                    row.setdefault(k, row[k + "_fig"])
                    if wk <= 24:
                        row[k + "_interim"] = prev.at[wk, k + "_fig"]
            out.append(row)
    q = write("curves", out, TRIAL)
    z = []
    for w in [12, 24, 52, 76]:
        for m in ["cl", "ptau", "gfap"]:
            pair = q.query("week==@w and arm in ['Standard','Modified']").set_index("arm")
            val = pair.loc["Modified", m] - pair.loc["Standard", m]
            if np.isnan(val):
                continue
            se = pair[m + "_se"]
            for corr in [0, -0.5, 0.5]:
                sd = np.sqrt((se**2).sum() - 2 * corr * se.prod())
                z.append(
                    dict(
                        week=w,
                        endpoint=m,
                        correlation=corr,
                        delta=val,
                        lo=val - 1.96 * sd,
                        hi=val + 1.96 * sd,
                    )
                )
    write("contrasts", z, BOUND)
    return q


def deciles():
    t = pd.read_csv(D / "decile_pixels.csv")
    # Pixel calibrations from tick centers in original 3892 px JPEG files.
    t["cl"] = ((t.iadrs_x - 374) + (t.cdr_x - 2374) + (t.ptau_x - 449)) / 3 / 9.01
    t["cdr"] = 1 + (t.cdr_y - 194) / 510
    t["iadrs"] = -8 - (t.iadrs_y - 194) / 127.5
    t["ptau"] = -0.3 + (t.ptau_y - 194) / 2550
    t["share"] = t.treated / t.n
    write("deciles", t, TRIAL)

    def fit(sub, k, adjust):
        x = np.column_stack([np.ones(len(sub)), sub.cl] + ([sub.share] if adjust else []))
        y = sub[k].values
        b = np.linalg.lstsq(x, y, rcond=None)[0]
        return b[1], 1 - np.var(y - x @ b) / np.var(y)

    z = []
    for field in ["cdr", "iadrs", "ptau", "share"]:
        for adj in [False, True] if field != "share" else [False]:
            slope, r2 = fit(t, field, adj)
            loo = [fit(t.drop(j), field, adj)[0] for j in t.index]
            z.append(
                dict(
                    outcome=field,
                    adjust_treatment_fraction=adj,
                    slope=slope,
                    r2=r2,
                    loo_min=min(loo),
                    loo_max=max(loo),
                )
            )
    write("ecological", z, BOUND)
    return t


def mat(q, field, grid):
    return q.pivot(index="arm", columns="week", values=field).loc[ARMS, grid].values


def draw_field(q, f, grid, n, g, rho=0.55):
    mu, se = mat(q, f, grid), mat(q, f + "_se", grid)
    shape = (n, *mu.shape)
    z = g.normal(size=shape) * np.sqrt(1 - rho) + g.normal(size=(*shape[:-1], 1)) * np.sqrt(rho)
    return -(mu + se * z)


def interp(x, grid, t, shape=1.0):
    idx = np.searchsorted(grid, t, side="right") - 1
    u = (t - grid[idx]) / (grid[idx + 1] - grid[idx])
    return x[..., idx] + (x[..., idx + 1] - x[..., idx]) * u**shape


def hsp(u, r=0.01, f=0.65, half=1.0, dt=0.5):
    """Exact exponential within each piece, slow and fast eigenmodes, rates in years."""
    j = -np.log(0.94) / 2 * f
    b = np.log(2) * YR * 168 / half
    c = j / r
    H = np.ones(u.shape[:-1]) * (1 - r)
    S = np.ones(u.shape[:-1]) * r
    for z in np.moveaxis(u, -1, 0):
        r1 = r * (1 - z)
        a = j * (1 - z) + b * r1 / (1 - r1)
        total = a + b + c
        fast = 0.5 * (total + np.sqrt(np.maximum(0, total**2 - 4 * a * c)))
        slow = a * c / fast
        ef = np.exp(-fast * dt / YR)
        es = np.exp(-slow * dt / YR)
        fac = (es - ef) / (fast - slow)
        H, S = es * H + fac * ((slow - a) * H + b * S), es * S + fac * (a * H + (slow - b - c) * S)
    common = np.exp(-(1 - f) * (-np.log(0.94) / 2) * 2 * np.expm1(0.14 * 76 / YR) / np.expm1(0.28))
    return H * common, S * common


def normalize(x):
    return x / x[..., 0:1]


def cascade(x, t, g=0.14, dt=0.5):
    return np.sum(x * np.expm1((76 - t) * g / YR) / g, axis=-1) * dt / YR


def models(q, n, g, rho=0.55, fixed=False, interim=False, dt=0.5):
    # All radiotracer and blood changes are relative to the arm's own baseline.
    t = np.arange(dt / 2, 76, dt)

    def choice(values, ref):
        return ref if fixed else g.choice(values, size=(n, 1))

    cl = draw_field(q, "cl", CW, n, g, rho) if not fixed else -mat(q, "cl", CW)[None]
    p = draw_field(q, "ptau", PW, n, g, rho) if not fixed else -mat(q, "ptau", PW)[None]
    if interim:
        cl[..., 1] = -G.cl24_interim.values
        cl[..., 2] = -G.cl52_interim.values
        p[..., 1:5] = -mat(q, "ptau_interim", PW[1:5])
    # Shapes are nuisance parameters. Differences in the timing of the unobserved PET response are shared only partly.
    power = (
        1
        if fixed
        else np.exp(g.uniform(-0.45, 0.45, (n, 1, 1)) + g.uniform(-0.22, 0.22, (n, 4, 1)))
    )
    pix = interp(cl, CW, t, power)
    tau = interp(p, PW, t)
    am1 = normalize(cascade(pix, t, np.asarray(choice([0.02, 0.14, 0.5], 0.14))[..., None], dt))
    # A monotone proxy for free toxic species is imposed. No assay observes them directly.
    plaque = pix / 85
    tau_signal = (1 - 10 ** (-tau)) / 0.5
    w = np.asarray(choice([0.0, 0.25, 0.5, 0.75, 1.0], 0.5))[..., None]
    mixed = np.clip(w * tau_signal + (1 - w) * plaque, 0, 1.1)
    proxy = mixed ** np.asarray(choice([0.5, 1.0, 2.0], 1.0))[..., None]
    endpoint = choice([0, 0.5, 1], 0.5)
    am9 = normalize(
        (1 - endpoint) * np.mean(proxy, axis=-1) + endpoint * np.mean(proxy[..., t >= 72], axis=-1)
    )
    r = choice([0.0005, 0.002, 0.01, 0.04, 0.08], 0.01)
    f = choice([0.35, 0.65, 0.95], 0.65)
    u = choice([0.3, 0.6, 0.9], 0.6)
    half = choice([0.25, 1, 24, 168], 1)
    H, S = hsp(mixed * np.asarray(u)[..., None], r, f, half, dt)
    H0, S0 = hsp(np.zeros_like(mixed[..., :1, :]), r, f, half, dt)
    state = normalize(H - H0)
    return dict(AM1=am1, AM9=am9, HSP=state)


# Normalized pulse weights encode only comparative trial timing. No absolute dosing.
PULSES = np.array(
    [
        [0.5, 0, 0.5, 0, 0.5, 0, 1, 0],
        [0.25, 0, 0.5, 0, 0.75, 0, 1, 0],
        [0.5, 0, 0, 0, 1, 0, 1, 0],
        [0.25] * 6 + [0.5, 0.5],
    ]
)


def pk(stop=76, dt=1 / 16, early=False, titer=1):
    """Two-compartment concentration profile, calibrated to aggregate PK, optional constant ADA titer."""
    t = np.arange(dt / 2, 76, dt)
    k10, k12, k21 = (
        V.clearance * (1 + V.titer_factor * np.log(titer)) / V.V1,
        V.Q / V.V1,
        V.Q / V.V2,
    )
    s = k10 + k12 + k21
    alpha = (s + np.sqrt(s * s - 4 * k10 * k21)) / 2
    beta = k10 * k21 / alpha
    frac = (alpha - k21) / (alpha - beta)
    z = np.arange(0, 76, 2)
    weights = np.broadcast_to((z % 4 == 0).astype(float), (4, len(z))).copy()
    weights[:, :8] = PULSES
    weights[:, z >= stop] = 0
    age = (t[None, :] - z[:, None]) * 168
    x = np.maximum(age, 0)
    kernel = (frac * np.exp(-alpha * x) + (1 - frac) * np.exp(-beta * x)) * (age >= 0)
    initial = weights[:, :6] @ kernel[:6]
    auc = np.sum(initial[:, t < 12], axis=1) * dt * 168
    aucs, aucm = (V.auc0_s, V.auc0_m) if early else (V.auc_s, V.auc_m)
    initial *= np.array([aucs / auc[0], aucm / auc[1], aucs / auc[0], aucs / auc[0]])[:, None]
    steady = np.array([V.ss_s, V.ss_m, V.ss_s, V.ss_s]) * 672 / (frac / alpha + (1 - frac) / beta)
    return t, initial + (weights[:, 6:] @ kernel[6:]) * steady[:, None]


def normal(k, n, rng, fixed):
    sd = (A.upper[k] - A.lower[k]) / 3.92
    return np.full((n, 1), V[k]) if fixed else rng.normal(V[k], sd, (n, 1))


def fda(
    n,
    rng,
    fixed=False,
    outcome="cdr",
    threshold=None,
    lag=4,
    early=False,
    nostop=False,
    dt=1 / 16,
    scale_sd=0.04,
    missing=None,
    titer=1,
):
    """Reduced FDA-style threshold law. No participant-level PK or baseline covariates."""

    def parameter(name):
        return normal(outcome + "_" + name, n, rng, fixed)

    logit = parameter("logit")
    rate = np.exp(parameter("rate"))
    effect = np.clip(parameter("effect"), 0, 1)
    if threshold is None:
        threshold = V[outcome + "_threshold"] / 1000

    def prop(week):
        n1 = G["stop" + str(week)].values
        n2 = G["n" + str(week)].values
        if missing is not None:
            n1 = n1 + missing * (G.treated.values - n2)
            n2 = G.treated.values
        return n1 / n2 if fixed else rng.beta(n1 + 0.5, n2 - n1 + 0.5, (n, 4))

    p24 = prop(24)
    p52 = np.maximum(prop(52), p24)
    if nostop:
        p24 = p52 = np.zeros(4)
    if fixed:
        levels = np.ones((1, 4)) * threshold
    else:
        levels = threshold * np.exp(rng.normal(0, scale_sd, (n, 4)))
    score = np.zeros((n, 4))
    for w, p in [(24 + lag, p24), (52 + lag, p52 - p24), (76, 1 - p52)]:
        t, exposure = pk(w, dt, early, titer)
        above = (
            np.array(
                [
                    len(t) - np.searchsorted(np.sort(e), cut, side="right")
                    for e, cut in zip(exposure, levels.T)
                ]
            ).T
            * dt
        )
        score += p * (expit(logit + 76 * rate) - expit(logit + (76 - effect * above) * rate))
    return normalize(score)


def envelope(x, cap=np.inf, shape="AM1"):
    """Sharp marginal limits on a positive-kernel integral, fixing the exact PET visit means."""
    from scipy.integrate import quad

    if np.any(np.diff(x) < 0) or np.any(np.diff(x) > cap * np.diff(CW)):
        raise ValueError("incompatible visit means")
    bounds = np.zeros(2)
    for a, b, y, z in zip(CW[:-1], CW[1:], x[:-1], x[1:]):

        def weight(t):
            return np.expm1(0.14 * (76 - t) / YR) / 0.14 if shape == "AM1" else 1

        if np.isfinite(cap):
            bounds[0] += quad(
                lambda t: max(y, z - (b - t) * cap) * weight(t), a, b, points=[b - (z - y) / cap]
            )[0]
            bounds[1] += quad(
                lambda t: min(z, y + (t - a) * cap) * weight(t), a, b, points=[a + (z - y) / cap]
            )[0]
        else:
            bounds += np.array([y, z]) * quad(weight, a, b)[0]
    return bounds / YR


def bounds(q):
    z = []
    for law in ["AM1", "mean_clearance"]:
        for cap in [np.inf, 5, 3, 2.5]:
            x = -mat(q, "cl", CW)
            limits = np.array([envelope(row, cap, law) for row in x])
            for i, arm in enumerate(ARMS[1:], 1):
                lo, hi = limits[i] / limits[0, ::-1]
                z.append(
                    dict(
                        law=law,
                        cap=cap,
                        arm=arm,
                        lo=lo,
                        hi=hi,
                        lost_lo=(1 - hi) * V.cdr,
                        lost_hi=(1 - lo) * V.cdr,
                    )
                )
    return write("bounds", z, BOUND)


def summary(q, n=N):
    rng = np.random.default_rng(57638486)
    ref = dict(FDA=fda(1, rng, True), **models(q, 1, rng, fixed=True))
    mc = dict(FDA=fda(n, rng), **models(q, n, rng))
    ir = fda(1, rng, True, outcome="iadrs")
    im = fda(n, rng, outcome="iadrs")
    cdr = normal("cdr", n, rng, False)
    iadrs = normal("iadrs", n, rng, False)
    z = []
    for model, r0 in ref.items():
        r = mc[model]
        i0, ii = (ir, im) if model == "FDA" else (r0, r)
        for j, arm in enumerate(ARMS):
            row = dict(model=model, arm=arm)
            for k, central, draws in [
                ("ratio", r0, r),
                ("cdr", V.cdr * r0, cdr * r),
                ("lost", V.cdr * (1 - r0), cdr * (1 - r)),
                ("iadrs", V.iadrs * i0, iadrs * ii),
            ]:
                row[k] = central[0, j]
                (
                    row["lo" if k == "ratio" else k + "_lo"],
                    row["hi" if k == "ratio" else k + "_hi"],
                ) = np.quantile(draws[:, j], [0.025, 0.975])
            z.append(row)
    # For any unknown nonnegative mixture weighted by standard-arm contributions,
    # every ratio lies between the smallest and largest component ratio per draw.
    combined = []
    for j, arm in enumerate(ARMS):
        ratios = np.column_stack([x[:, j] for x in mc.values()])
        baseline = [x[0, j] for x in ref.values()]
        points = ratios * cdr
        loss = (1 - ratios) * cdr
        row = dict(arm=arm, minimum=min(baseline), maximum=max(baseline))
        for name, xx in [("ratio", ratios), ("cdr", points), ("lost", loss)]:
            row[name + "_lo"] = np.quantile(xx.min(axis=1), 0.025)
            row[name + "_hi"] = np.quantile(xx.max(axis=1), 0.975)
        combined.append(row)
    write("mixtures", combined)
    return write("retention", z)


def stresses(q, n=2048):
    g = np.random.default_rng(1001)
    z = []

    def record(label, estimates):
        for model, x in estimates.items():
            lo, mid, hi = np.quantile(x[:, 1], [0.025, 0.5, 0.975])
            z.append(dict(model=model, test=label, ratio=mid, lo=lo, hi=hi, draws=len(x)))

    record("earlier data lock splice", models(q, 1, g, fixed=True, interim=True))
    record("fine step", models(q, 1, g, fixed=True, dt=0.125))
    for rho in [0, 0.9]:
        record("serial correlation " + str(rho), models(q, n, g, rho=rho))
    z0 = q.copy()
    for c in ["cl", "ptau"]:
        z0[c] = np.tile(mat(q, c, PW)[0], 4)
    record("identical biomarker sham", models(z0, 1, g, fixed=True))
    for label, kwargs in [
        ("earlier PK", dict(early=True)),
        ("no lag", dict(lag=0)),
        ("no early stops", dict(nostop=True)),
        ("fine step", dict(dt=1 / 64)),
        ("low threshold", dict(threshold=0.02)),
        ("high threshold", dict(threshold=2)),
        ("plaque threshold substituted", dict(threshold=V.plaque_threshold)),
        ("typical maximum titer constant", dict(titer=V.titer_typical)),
        ("missing PET all ineligible", dict(missing=0)),
        ("opposite missingness", dict(missing=np.array([1, 0, 1, 0]))),
        ("reverse missingness", dict(missing=np.array([0, 1, 0, 1]))),
    ]:
        record(label, dict(FDA=fda(1, g, True, **kwargs)))
    record("exposure stress", dict(FDA=fda(n, g, scale_sd=0.31)))
    # Alternate amyloid-threshold gates for both endpoints. These are nominated sensitivity thresholds.
    t = np.arange(1 / 64, 76, 1 / 32)
    removal = interp(-mat(q, "cl", CW), CW, t)
    for threshold in [25, 50, 60, 70]:
        active = (removal > threshold).mean(-1)
        record("PET removal gate " + str(threshold), dict(PET=normalize(active[None])))
    return write("stress", z)


def reference_bounds(q, previous):
    """Fixed-law conditional limits. No sampling uncertainty. Half-week steps divide all visits."""
    out = []

    def add(model, condition, lo, hi):
        out.append(
            dict(
                model=model,
                condition=condition,
                lo=lo,
                hi=hi,
                lost_lo=(1 - hi) * V.cdr,
                lost_hi=(1 - lo) * V.cdr,
            )
        )

    rate = previous.query("arm=='Modified' and law=='AM1'").iloc[0]
    add("AM1", "monotone between visits", rate.lo, rate.hi)

    # A nonnegative clearance at each date, only constrained by adjacent visit extrema.
    def extremes(field, grid):
        x = -mat(q, field, grid)
        x0 = np.minimum(x[:, 1:], x[:, :-1])
        x1 = np.maximum(x[:, 1:], x[:, :-1])
        return np.repeat(np.stack([x0, x1]), np.diff(grid) * 2, axis=-1)

    cl, p = extremes("cl", CW), extremes("ptau", PW)
    signal = np.clip(0.5 * cl / 85 + (1 - 10 ** (-p)), 0, 1.1)

    def limits(model, y):
        add(model, "no intervisit overshoot", y[0, 1] / y[1, 0], y[1, 1] / y[0, 0])

    limits("AM9", 0.5 * signal.mean(-1) + 0.5 * signal[..., -8:].mean(-1))
    limits("HSP", hsp(0.6 * signal)[0] - hsp(np.zeros_like(signal))[0])

    def at(miss):
        return fda(1, None, True, missing=np.array(miss))[0, 1]

    add("FDA", "scan eligibility missingness only", at([0, 1, 0, 1]), at([1, 0, 1, 0]))
    # Unrestricted clinical endpoints under a transported benefit anchor and common placebo.
    # For 0<=Y_placebo-Y_standard=.70, Y_placebo in [.70,18]. Y_modified in [0,18].
    add("none", "transported anchor only", 1 - 18 / V.cdr, 18 / V.cdr)
    return write("reference_bounds", out, BOUND)


def main():
    q = curves()
    deciles()
    reference_bounds(q, bounds(q))
    r = summary(q)
    stresses(q)
    t, c = pk()
    write(
        "pk",
        dict(
            arm=ARMS,
            auc=(c[:, t < 12].mean(-1) * 12 * 168),
            steady=c[:, t > 72].mean(-1),
            trough=c[:, -1],
        ),
    )
    print(
        SIM,
        r.loc[r.arm == "Modified", ["model", "ratio", "lo", "hi", "cdr", "lost"]].to_string(
            index=False
        ),
    )


if __name__ == "__main__":
    main()

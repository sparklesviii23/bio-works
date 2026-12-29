"""[INFERRED PHYSICAL BOUND] Recurrence limits with hidden heterogeneity and selection."""

import csv
from pathlib import Path

import matplotlib
import numpy as np
from scipy.optimize import brentq, linprog, root
from scipy.special import gammaln, xlogy
from scipy.stats import beta, binom

matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
OUT = ROOT / "results"
FIG = ROOT / "figures"
for p in (OUT, FIG):
    p.mkdir(exist_ok=True)
BOUND = "[INFERRED PHYSICAL BOUND]"
TRIAL = "[OBSERVED HUMAN TRIAL]"
SIM = "[IN-SILICO SIMULATION]"


def read(name, folder=DATA):
    with (folder / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


def write(name, rows, tag=BOUND):
    with (OUT / (name + ".csv")).open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["label", *rows[0]])
        w.writeheader()
        for row in rows:
            w.writerow({"label": tag, **row})


groups = read("groups")
mri = read("mri")
selection = read("selection")
timing = read("first_detection")
names = [r["group"] for r in groups]
C = np.array([[int(r[k]) for k in names] for r in timing])
# Columns N, first, early, returns and non-recurrent returns
G = np.array(
    [
        [
            int(r["n"]),
            int(r["first"]),
            C[:3, i].sum(),
            int(r["returned"]),
            int(r["returned"]) - int(r["second"]),
        ]
        for i, r in enumerate(groups)
    ]
)
pool = G.sum(0)
N, F, E, R, Q = pool.tolist()
B = C[3:6].sum()
a = 3 / 19


def g(t, m):
    """(1−t^m)/(1−t), continuously extended."""
    t = np.asarray(t, dtype=float)
    with np.errstate(divide="ignore", invalid="ignore"):
        return np.where(t == 1, m, -np.expm1(m * np.log(t)) / (1 - t))


def block_bounds(n, f, e, b, a0):
    t = brentq(lambda v: g(v, 1 / a0) - f / e, 0.0, 1.0)
    lower = a0 * np.log1p(-(1 + b / e) * (1 - t)) / np.log(t)
    upper = a0 + (1 - a0) * np.log((n - e - b) / (n - e)) / np.log((n - f) / (n - e))
    return lower, upper


def equal_block_tail(n=F, e=E, b=B, grid=3000):
    """Numerical upper bound on the conditional tail over the entire null.
    Monotonicity in the split of the remainder, unimodality of the binomial mass.
    Grid boxes are enlarged, not evaluated solely at their medians.
    """
    counts = np.arange(n + 1)

    def at(k):
        if k <= n * a:
            return k
        return k * brentq(lambda t: k * g(t, 1 / a) - n, 0, 1)

    max_b = np.array([at(j) for j in counts])
    threshold = b - max_b[e]
    needed = np.ceil(max_b + threshold - 1e-8).astype(int)

    def value(p, q):
        return (binom.pmf(counts, n, p) * binom.sf(needed - 1, n - counts, q)).sum()

    # t=1 is a limit point. t=0 uses the continuous conditional limit.
    t = np.linspace(1.0, 0.0, grid + 1)
    p = 1 / g(t, 1 / a)
    q = 1 / g(t, 1 / a - 1)
    lower = max(value(p[i], q[i]) for i in [0, -1])
    top = 0.0
    lg = gammaln(n + 1) - gammaln(counts + 1) - gammaln(n - counts + 1)
    for start in range(0, grid, 250):
        stop = min(grid, start + 250)
        bestp = np.clip(counts / n, p[start:stop, None], p[start + 1 : stop + 1, None])
        pmf = np.exp(lg + xlogy(counts, bestp) + xlogy(n - counts, 1 - bestp))
        tail = binom.sf(needed - 1, n - counts, q[start + 1 : stop + 1, None])
        top = max(top, float(np.max((pmf * tail).sum(axis=1))))
    return max_b[e], threshold, lower, top


def clocks():
    r = B / E
    max_b, score, lo, hi = equal_block_tail()
    rows = []
    for name, t in [("equal_opportunity", a), ("scheduled_mass", 1.5 / 17.5)]:
        c, d = block_bounds(N, F, E, B, t)
        rows.append(
            dict(
                first_block_clock=name,
                first_share=t,
                minimum_second_share=c - t,
                maximum_second_share=d - t,
                second_to_first_min=(c - t) / t,
                second_to_first_max=(d - t) / t,
            )
        )
    write("clock_limits", rows)
    row = dict(
        first=E,
        second=B,
        last=F - E - B,
        min_total_given_first_two=E * g(r, 1 / a),
        min_each_if_first_two_equal=np.log(r) / np.log1p(-F / E * (1 - r)),
        max_second_given_first_and_total=max_b,
        excess=score,
        tail_sup_lower=lo,
        tail_sup_upper=hi,
    )
    write("timing_test", [row])
    dh = -np.diff(np.log(N - np.r_[0, np.cumsum(C.sum(axis=1))]))
    out = []
    for j, h in enumerate(dh):
        out.append(
            dict(
                dose=j + 1,
                constant_risk_clock_share=h / dh.sum(),
                minimum_increment_ratio_to_prior=h / dh[j - 1]
                if j and dh[j - 1] > 0
                else ("unbounded" if j and h > 0 else ""),
            )
        )
    write("clock_spikes", out)
    return row


def jensen(data, b, a0=a):
    """Upper bound on selected repeat-free count, valid for a<=b<=1."""
    n, f, e, r, q = data
    y = ((n - f) / (n - e)) ** (1 / (1 - a0))
    k = (n - f) * (1 / y - 1)
    return y, k, k * y**b


def frontier():
    rows = []
    for name, a0 in [("equal_opportunity", a), ("scheduled_mass", 1.5 / 17.5)]:
        for b in sorted(set([a0, 0.25, 0.5, 0.75, 1.0, *np.linspace(a0, 1, 71)])):
            cases = 0
            for label, x in zip(["pooled", *names[:3]], [pool, *G[:3]]):
                n, f, e, r, q = x
                y, k, qmax = jensen(x, b, a0)
                assert k <= r + 1e-7
                if label != "pooled":
                    cases += r - qmax
                rows.append(
                    dict(
                        clock=name,
                        group=label,
                        early_share=a0,
                        repeat_share=b,
                        y=y,
                        low_risk_cases=k,
                        upper_repeat_free=qmax,
                        lower_recurring=r - qmax,
                        minimum_risk=1 - qmax / r,
                        gap_expected_minus_recorded=q - qmax,
                    )
                )
            rows.append(
                dict(
                    clock=name,
                    group="stratified",
                    early_share=a0,
                    repeat_share=b,
                    y="",
                    low_risk_cases="",
                    upper_repeat_free=R - cases,
                    lower_recurring=cases,
                    minimum_risk=cases / R,
                    gap_expected_minus_recorded=Q - (R - cases),
                )
            )
    write("frontier", rows)
    return rows


def metrics(z):
    y = np.exp(-z)
    return np.array([1.0, y / (1 - y), (y**a - y) / (1 - y)])


def dual_system(x):
    # Unknowns are the high and low cumulative hazard, low case mass,
    # common challenge b and multipliers for return, capacity and late cases.
    h, l, k, b, *w = x
    n, f, e, r, q = G[0]
    y = np.exp(-np.array([h, l]))

    def gap(z):
        t = np.exp(-z)
        p = w[0] * (1 - t) + w[1] * t + w[2] * (t**a - t) - t**b * (1 - t)
        dp = -w[0] * t + w[1] * t + w[2] * (a * t**a - t) - b * t**b + (1 + b) * t ** (1 + b)
        return [p, dp]

    return np.r_[
        gap(h),
        gap(l),
        ((r - k) * metrics(h) + k * metrics(l) - [r, n - f, f - e])[1:] / [n - f, f - e],
        ((r - k) * y[0] ** b + k * y[1] ** b - q) / r,
    ]


def threshold():
    # At b<a, two positive double-contact points certify the continuous optimum.
    h, l, k, b, w0, w1, w2 = x = root(
        dual_system, [12.95, 0.0527, 32.25, 0.13491, 0.025, 0.000157, 1.15], tol=1e-11
    ).x
    assert max(abs(dual_system(x))) < 1e-9 and 0 < l < h and min(w0, w1, w2) > 0 and 0 < b < a
    n, f, e, r, q = G[0]
    assert abs(r * w0 + (n - f) * w1 + (f - e) * w2 - q) < 1e-7
    write(
        "dual",
        [
            dict(
                z_high=h,
                z_low=l,
                low_return_mass=k,
                high_return_mass=r - k,
                b=b,
                w_return=w0,
                w_capacity=w1,
                w_late=w2,
                upper_Q=r * w0 + (n - f) * w1 + (f - e) * w2,
                residual=max(abs(dual_system(x))),
            )
        ],
    )
    result = []
    for label, data in zip(["pooled", *names[:3]], [pool, *G[:3]]):
        n, f, e, r, q = data
        y, kl, _ = jensen(data, a)
        limit = b if label == "noncarrier" else np.log(q / kl) / np.log(y)
        result.append(
            dict(
                group=label,
                largest_compatible_b=limit,
                if_full_nominal_min_effective_attenuation=1 - limit,
                if_short_nominal_min_effective_attenuation=max(0, 1 - limit / a),
            )
        )
    write("thresholds", result)
    return x


def verify_envelope(data, b, grid):
    """Independent gridded primal LP at one repeat horizon."""
    n, f, e, r, q = data
    z = np.r_[np.geomspace(0.008, 1.0, grid), np.geomspace(1.0, 140.0, grid)[1:], np.inf]
    s = np.exp(-z)
    res = linprog(
        -np.exp(-b * z),
        A_ub=np.stack([s / (1 - s), (s**a - s) / (1 - s)]),
        b_ub=[n - f, f - e],
        A_eq=[np.ones(len(z))],
        b_eq=[r],
        bounds=(0, None),
        options=dict(primal_feasibility_tolerance=1e-9, dual_feasibility_tolerance=1e-9),
    )
    assert res.success
    return -res.fun


def allocation(s, case):
    """Allocate return risk types across both clinical marginal tables.
    variable 0 is mass and variable 1 the mass marked symptomatic if recurrent."""
    mat = []
    rhs = []
    shape = (3, 6, 2, 2)
    grid = np.indices(shape)
    gg, grade, typ, what = grid
    survival = s[gg, typ]

    def add(mask, r, q, sy):
        for weight, total in zip(
            [what == 0, (what == 0) * survival, (what == 1) * (1 - survival)], [r, q, sy]
        ):
            mat.append((mask * weight).reshape(-1))
            rhs.append(total)

    for g0, z in enumerate(groups[:3]):
        r = int(z["returned_first_sym"])
        q = r - int(z["second_first_sym"])
        sy = int(z["second_sym_first_sym"])
        add((gg == g0) & (grade >= 3), r, q, sy)
        add((gg == g0) & (grade < 3), G[g0, 3] - r, G[g0, 4] - q, int(z["second_sym"]) - sy)
    for j, z in enumerate(selection):
        add(
            grade == j,
            int(z["returned"]),
            int(z["free"]),
            sum(int(z[k]) for k in ["sym_mild", "sym_moderate", "sym_severe"]),
        )
    ub = np.kron(np.eye(np.prod(shape[:-1])), np.array([[-1.0, 1.0]]))
    sol = linprog(
        np.zeros(np.prod(shape)),
        A_eq=mat,
        b_eq=rhs,
        A_ub=ub,
        b_ub=np.zeros(len(ub)),
        bounds=(0, None),
    )
    assert sol.success, sol.message
    allocation = sol.x.reshape(shape)
    assert np.allclose(allocation[:, :, :, 0].sum(axis=1), case, atol=1e-6)
    out = []
    for i, j, k in np.ndindex(3, 6, 2):
        r, u = allocation[i, j, k]
        out.append(
            dict(
                group=names[i],
                first_sym=j >= 3,
                first_grade=selection[j]["first_grade"],
                latent=["low", "high"][k],
                returned=r,
                free=r * s[i, k],
                symptomatic_repeat=u * (1 - s[i, k]),
                asymptomatic_repeat=(r - u) * (1 - s[i, k]),
            )
        )
    return out


def construct(dual, finite=False):
    """Feasible latent types. No change in hazard after the first event."""
    rows = []
    cells = []
    times = []
    case = []
    sf = []
    b = 0.07 if finite else dual[3]
    for i, (n, f, e, r, q) in enumerate(G[:3]):
        if finite:
            high = 22.5
            nh = lambda z: (f - n * (-np.expm1(-z))) / (np.exp(-z) - np.exp(-high))
            lo = brentq(
                lambda z: n - (n - nh(z)) * np.exp(-z * a) - nh(z) * np.exp(-high * a) - e,
                0,
                -np.log(1 - f / n),
            )
            z = np.array([lo, high])
            mass = np.array([n - nh(lo), nh(lo)])
        elif i == 0:
            lo, high = dual[1], dual[0]
            z = np.array([lo, high, np.inf])
            mass = np.array([dual[2] / (-np.expm1(-lo)), (r - dual[2]) / (-np.expm1(-high)), f - r])
        else:
            y, k, _ = jensen(G[i], a)
            z = np.array([-np.log(y), np.inf])
            mass = np.array([(n - f) / y, f - k])
        y = np.exp(-z)
        assert abs(mass.sum() - n) < 1e-6
        assert abs(mass @ (1 - y) - f) < 1e-6
        assert abs(mass @ (1 - y**a) - e) < 1e-6
        p = y[:2] ** b
        low_selected = (q - r * p[1]) / (p[0] - p[1])
        selected = np.r_[low_selected, r - low_selected, np.zeros(len(mass) - 2)]
        assert np.all(selected <= mass * (1 - y) + 1e-6) and selected.min() > -1e-8
        sf.append(p)
        case.append(selected[:2])
        for j, m in enumerate(mass):
            rows.append(
                dict(
                    group=names[i],
                    type=j,
                    z=z[j],
                    n=m,
                    first=m * (1 - y[j]),
                    early=m * (1 - y[j] ** a),
                    returned=selected[j],
                    b=b,
                    repeat_free=selected[j] * y[j] ** b,
                )
            )
        for cell in [w for w in mri if w["copies"] == str(i)]:
            nc, fc = int(cell["n"]), int(cell["first"])
            if finite:
                l = (nc - fc - nc * y[1]) / (y[0] - y[1])
                mc = np.r_[l, nc - l]
            else:
                mc = mass * ((nc - fc) / (n - f))
                mc[-1] += nc - mc.sum()
            assert np.all(mc >= -1e-7) and abs(mc @ y - (nc - fc)) < 1e-6
            for j, m in enumerate(mc):
                cells.append(
                    dict(group=names[i], mri=cell["mri"], type=j, n=m, first=m * (1 - y[j]))
                )
        if finite:
            # This illustrative selection excludes all first detections after infusion 13.
            last = 0.0
            for j, count in enumerate(np.cumsum(C[:, i])):
                t = brentq(lambda v: mass @ (-np.expm1(-v * z)) - count, 0.0, 1.0 + 1e-10)
                times.append(
                    dict(
                        group=names[i],
                        dose=j + 1,
                        cumulative_clock=t,
                        increment=t - last,
                        predicted_cumulative=mass @ (-np.expm1(-t * z)),
                    )
                )
                if j == 12:
                    assert np.all(mass * (-np.expm1(-t * z)) >= selected)
                last = t
        assert np.all((mass * (1 - y)) >= selected - 1e-6)
    title = "finite" if finite else "boundary"
    write(title + "_types", rows, SIM)
    write(title + "_cells", cells, SIM)
    write(title + "_return_selection", allocation(np.array(sf), np.array(case)), SIM)
    if finite:
        write("finite_clock", times, SIM)


def sensitivity():
    # Unknown overlap between early cases and no-repeat returns, conditional on initial cases.
    # Exact interior gradients in (F,E,Q), including denominator sampling at fixed N.
    rows = []
    for label, (n, f, e, r, q) in zip(["pooled", *names[:3]], [pool, *G[:3]]):
        ci = beta.ppf([0.025, 0.975], [r - q, r - q + 1], [q + 1, q])
        for b in [a, 1.0]:
            y, k, cap = jensen([n, f, e, r, q], b)
            t = (b - 1 - y / (1 - y)) / (1 - a)
            # gap = Q - (n-F)*y**(b-1)*(1-y)
            grad = np.array([cap * (1 + t) / (n - f), -cap * t / (n - e), 1.0])
            for x in [max(0, q + e - f), min(q, e)]:
                vals = np.array([[1, 1, 1], [1, 1, 0], [1, 0, 1], [1, 0, 0], [0, 0, 0]]) @ grad
                count = np.array([x, e - x, q - x, f - e - q + x, n - f])
                se = np.sqrt(count @ (vals - (count @ vals) / n) ** 2)
                rows.append(
                    dict(
                        group=label,
                        b=b,
                        overlap=x,
                        gap=q - cap,
                        delta_se=se,
                        low=q - cap - 1.96 * se,
                        high=q - cap + 1.96 * se,
                        recurrence_cp_lo=ci[0],
                        recurrence_cp_hi=ci[1],
                    )
                )
    write("uncertainty", rows)


def external():
    le = next(u for u in read("cohorts") if u["study"] == "Clarity 301 core")
    # Restricted subset, 0 or 1 epsilon4, pp. 328. First case totals by genotype
    # in Honig et al. Table 2, which also supplies recurrent event counts.
    rh = int(le["post_resolution_or_continued"]) - 59
    eh = int(le["recurrent"]) - 8
    assert eh == 20
    low = max(1, 59 - 52)
    high = min(15, 59 - 7)
    rows = []
    for group, lo, hi, e in zip(names[:3], [low, 59 - high, rh], [high, 59 - low, rh], [1, 7, eh]):
        rows.append(
            dict(
                group=group,
                minimum_returned=lo,
                maximum_returned=hi,
                recurrent=e,
                min_risk=e / hi,
                max_risk=e / lo,
            )
        )
    write("clarity", rows)
    rows = []
    for symptom, grade in [("all", k) for k in ["mild", "moderate", "severe"]] + [
        (k, "all") for k in [0, 1]
    ]:
        rr = [
            x
            for x in selection
            if (x["first_grade"] == grade or grade == "all")
            and (x["first_sym"] == str(symptom) or symptom == "all")
        ]
        n, r, q, sy = [
            sum(int(x[field]) for x in rr for field in fields)
            for fields in [
                ["first"],
                ["returned"],
                ["free"],
                ["sym_mild", "sym_moderate", "sym_severe"],
            ]
        ]
        rows.append(
            dict(
                first_sym=symptom,
                first_grade=grade,
                first=n,
                returned=r,
                return_fraction=r / n,
                recurrence=r - q,
                risk=(r - q) / r,
                symptomatic_recurrence=sy,
            )
        )
    write("selection", rows)


def plot(row, front):
    ink = "#142E43"
    blue = "#285890"
    orange = "#BB4C24"
    teal = "#08786E"
    light = "#D8E2E7"
    plt.rcParams.update(
        {
            "font.size": 10,
            "font.family": "DejaVu Sans",
            "axes.labelcolor": ink,
            "text.color": ink,
            "axes.edgecolor": light,
            "axes.titleweight": "bold",
            "axes.titlepad": 13,
            "axes.spines.top": False,
            "axes.spines.left": False,
            "axes.spines.right": False,
            "xtick.color": ink,
            "ytick.color": ink,
            "xtick.major.size": 0,
            "ytick.major.size": 0,
            "axes.axisbelow": True,
            "pdf.fonttype": 42,
        }
    )
    fig = plt.figure(figsize=(12, 6.45), facecolor="white")
    fig.text(
        0.05,
        0.926,
        "DONANEMAB    /    FIRST AND REPEAT EPISODES       " + BOUND,
        weight="bold",
        color=teal,
        fontsize=9,
    )
    fig.text(
        0.05,
        0.849,
        "The equal-exposure assumption fails a first-course check",
        weight="bold",
        fontsize=18,
    )
    fig.text(
        0.05,
        0.79,
        "A persistent-risk model fitted to the early and final totals allows fewer detections in the middle window.",
        fontsize=11,
    )
    ax = fig.add_axes([0.09, 0.255, 0.364, 0.416])
    ax.set_title("First MRI detections by infusion", loc="left")
    n = C.sum(1)
    for lower, upper, co in [(1, 3, blue), (4, 6, orange), (7, 19, teal)]:
        x = np.arange(lower, upper + 1)
        ax.bar(x, n[x - 1], width=0.76, color=co)
    for i in [3, 6, 13]:
        ax.text(i, n[i - 1] + 6, str(n[i - 1]), ha="center", weight="bold")
    ax.text(8.15, 168, "Infusions 4–6", weight="bold")
    ax.text(8.15, 143, "136 observed", color=orange, weight="bold")
    ax.text(
        8.15,
        120,
        f"≤ {row['max_second_given_first_and_total']:.1f} expected",
        color=ink,
        weight="bold",
    )
    ax.set_xticks([1, 3, 6, 9, 13, 16, 19])
    ax.set_ylim(0, 218)
    ax.set_xlim(0.2, 19.8)
    ax.set_xlabel("Infusions before detection")
    ax.set_ylabel("People")
    ax.grid(axis="y", color=light)
    ax = fig.add_axes([0.581, 0.255, 0.353, 0.416])
    ax.set_title("Repeat risk among 315 returners", loc="left")
    ax.axhline(100 * (R - Q) / R, color=ink, linestyle="--", linewidth=1.1)
    for group, color, txt in [
        ("stratified", teal, "Genotype-specific floor"),
        ("pooled", blue, "Pooled floor"),
    ]:
        data = [x for x in front if x["group"] == group and x["clock"] == "equal_opportunity"]
        ax.plot(
            [x["repeat_share"] * 100 for x in data],
            [x["minimum_risk"] * 100 for x in data],
            color=color,
            lw=2.5,
            label=txt,
        )
        for i in [0, -1]:
            x, y = data[i]["repeat_share"] * 100, data[i]["minimum_risk"] * 100
            ax.scatter([x], [y], c=color, s=28, zorder=3)
            if i == -1:
                ax.text(x + 1.6, y, f"{y:.1f}%", color=color, va="center", weight="bold")
    ax.set_ylabel("Recurrence (%)")
    ax.set_xlim(12, 115)
    ax.set_ylim(28, 43)
    ax.set_yticks([28, 32, 36, 40])
    ax.set_xticks([100 * a, 25, 50, 75, 100], ["15.8", "25", "50", "75", "100"])
    ax.set_xlabel("Assumed minimum repeat challenge (% of first course)")
    ax.text(64, 29.9, "99/315 · 31.4% observed", ha="center", weight="bold")
    ax.grid(axis="y", color=light)
    ax.legend(frameon=False, loc="upper left", fontsize=9)
    fig.text(
        0.05,
        0.122,
        TRIAL
        + "  Zimmer et al., eFigure 4 and eTable 13. An MRI detection can follow biological onset by weeks.",
        fontsize=9,
    )
    fig.text(
        0.05,
        0.078,
        BOUND
        + "  Left uses 19 equal increments. Right fixes only the first three at 3/19 in total.",
        fontsize=9,
    )
    fig.text(
        0.05,
        0.039,
        BOUND
        + "  The curves are conditional expectation bounds. Actual repeat challenge was unreported.",
        fontsize=9,
    )
    for suffix in ["png", "pdf"]:
        fig.savefig(FIG / ("recurrence." + suffix), dpi=220)
    (ROOT / "tmp").mkdir(exist_ok=True)
    fig.savefig(ROOT / "tmp/preview.png", dpi=92)
    plt.close(fig)


def main():
    row = clocks()
    front = frontier()
    x = threshold()
    verify = []
    for grid in [600, 1400]:
        for label, group in zip(names[:3], G[:3]):
            for b in sorted(set([a, 1.0] + ([x[3]] if label == "noncarrier" else []))):
                cap = jensen(group, b)[2] if b >= a else group[4]
                check = verify_envelope(group, b, grid)
                assert abs(cap - check) < 0.002
                verify.append(
                    dict(
                        group=label,
                        grid_each=grid,
                        b=b,
                        upper_Q=cap,
                        LP_check=check,
                        absolute_error=abs(cap - check),
                    )
                )
    write("primal_check", verify, SIM)
    construct(x)
    construct(x, True)
    external()
    sensitivity()
    plot(row, front)
    print(
        BOUND,
        "Restricted timing tail between",
        round(row["tail_sup_lower"], 6),
        "and",
        round(row["tail_sup_upper"], 6),
    )
    print(BOUND, "Maximum common repeat challenge at the coarse-margin frontier", round(x[3], 7))


if __name__ == "__main__":
    main()

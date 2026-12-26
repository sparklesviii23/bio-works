"""Model witnesses for vascular material ambiguity, RV reserve, and history dependence."""

from common import *
from scipy.optimize import brentq
from scipy.integrate import solve_ivp, quad
from scipy.special import expit
from scipy.stats import norm
from itertools import product


def material():
    # r,E,h in normalized units. Membrane metric, bending and imaging surrogate.
    rows = []
    for t in np.linspace(0, 2, 21):
        a, b = 1 + 0.8 * t, 1 + 0.2 * t
        for model, factor in [("original", 1.0), ("scaled", np.exp(-0.6 * t))]:
            E = a * factor
            h = b / factor
            rows.append(
                dict(t=t, model=model, E=E, h=h, membrane=E * h, bending=E * h**3)
            )
    d = pd.DataFrame(rows)
    assert d.groupby("t").membrane.std().max() < 1e-12
    save(d, "material_twins")
    # Log observables, independent Gaussian fractional errors treated as log SDs.
    out = []
    for name, power, s0, s1 in product(
        ["second membrane", "thickness", "bending", "other"],
        [1.1, 1.5, 2.0],
        [0.03, 0.10],
        [0.03, 0.10, 0.25],
    ):
        if name != "other" and power != 1.1:
            continue
        row = {
            "thickness": [0, 1],
            "bending": [1, 3],
            "second membrane": [1, 1],
            "other": [1, power],
        }[name]
        mat = np.array([[1.0, 1.0], row]) / np.array([s0, s1])[:, None]
        rank = np.linalg.matrix_rank(mat)
        inv = np.linalg.inv(mat.T @ mat) if rank == 2 else np.full((2, 2), np.nan)
        out.append(
            dict(
                extra=name,
                alpha=row[0],
                beta=row[1],
                sd1=s0,
                sd2=s1,
                rank=rank,
                condition=np.linalg.cond(mat) if rank == 2 else np.nan,
                sd_logE=np.sqrt(inv[0, 0]),
                sd_logh=np.sqrt(inv[1, 1]),
            )
        )
    save(out, "material_rank")


def clocks():
    tx, tz = 0.8, 5.0
    F = lambda z: 0.15 + 0.7 * expit((z - 0.5) * 8)

    def solve(tx, tz, x0):
        s = solve_ivp(
            lambda t, y: [(F(y[1]) - y[0]) / tx, (y[0] - y[1]) / tz],
            [0, 30],
            [x0, 0.3],
            rtol=3e-11,
            atol=1e-12,
            t_eval=np.arange(0.0, 30.01, 0.05),
        )
        assert np.all((s.y >= 0) & (s.y <= 1))
        return s.t, *s.y

    t, x, z = solve(tx, tz, 0.70)
    _, x2, z2 = solve(tz, tx, 0.30 + tx * (0.70 - 0.30) / tz)
    assert abs(z - z2).max() < 2e-10
    v = (x - z) / tz
    assert np.max(abs(x - x2 - (tz - tx) * v)) < 2e-10
    dd = ((F(z) - x) / tx - v) / tz
    mat = np.c_[-v, F(z) - z]
    a, b = np.linalg.lstsq(mat, dd, rcond=None)[0]
    assert np.allclose(np.sort(np.roots([1, -a, b])), [1 / tz, 1 / tx])
    save(
        pd.DataFrame(dict(time=t, x=x, z=z, alternative_x=x2, alternative_z=z2, v=v)),
        "clock_twins",
    )
    # With known alternatives and independent Gaussian measurement X errors.
    rows = []
    for error in [0.025, 0.05, 0.1, 0.2]:
        sep = np.abs(x - x2)
        for earliest in [0.0, 1.0, 2.0, 5.0, 10.0]:
            k = np.where(t >= earliest)[0]
            idx = k[np.argmax(sep[k])]
            rows.append(
                dict(
                    x_sd=error,
                    earliest=earliest,
                    best_grid_time=t[idx],
                    separation=sep[idx],
                    wrong_label_probability=norm.cdf(-sep[idx] / (2 * error)),
                    repeats_to_5pct=int(
                        np.ceil((2 * error * norm.isf(0.05) / sep[idx]) ** 2)
                    ),
                )
            )
    save(rows, "clock_design")


def coupling():
    # Start at observed geometrical SV/ESV of .6. End-systolic pressure is illustrative.
    rows = []
    for v0, rg, w, shorten in product(
        [-0.25, 0, 0.25, 0.5], [0, 0.2, 0.4], [0, 0.25, 0.5], [0.6, 1.0]
    ):
        # Ea defined on forward flow with either full end-systolic pressure or transpulmonary gradient.
        obs = 0.6
        true0 = obs * (1 - rg) / (1 - v0)
        gradient = true0 / (1 - w)
        rows.append(
            dict(
                V0_over_ESV=v0,
                regurgitant_fraction=rg,
                wedge_over_Pes=w,
                longitudinal_factor=shorten,
                SVgeom_ESV=obs,
                coupling_pressure=true0,
                coupling_gradient=gradient,
                relative_tapse_ratio=shorten,
            )
        )
    save(rows, "coupling_definitions")
    # Pressure-volume line fits can identify Ees and V0 under invariance, and get unstable as span shrinks.
    rng = np.random.default_rng(763984)
    rows = []
    for n, w, s in product([2, 3, 6, 12], [2.0, 10.0, 30.0, 50.0], [1.0, 3.0]):
        V = 100 + np.linspace(-w / 2, w / 2, n)
        P = 0.6 * (V - 20)
        Ehat = (
            (P[None, :] + rng.normal(0, s, (10000, n)))
            @ (V - 100)
            / np.sum((V - 100) ** 2)
        )
        exact = s / np.sqrt(np.sum((V - 100) ** 2))
        rows.append(
            dict(
                beats=n,
                volume_span=w,
                pressure_sd=s,
                theory_sd=exact,
                simulation_sd=Ehat.std(),
                fraction_nonpositive=np.mean(Ehat <= 0),
                theory_nonpositive=norm.cdf(-0.6 / exact),
            )
        )
    save(rows, "elastance_precision")


def folds(g):
    if g <= 8 * np.sqrt(3) / 9:
        return []
    q = lambda d: 2 * g * d / (1 + d * d) ** 2 - 1
    crit = [brentq(q, 0, 1 / np.sqrt(3)), brentq(q, 1 / np.sqrt(3), 1 + 2 * g)]
    return sorted([d - g * d * d / (1 + d * d) for d in crit])


def equilibrium(a, g):
    r = np.roots([1, -(a + g), 1, -a])
    return np.sort(r.real[(abs(r.imag) < 1e-7) & (r.real > 0)])


def shock():
    """Positive feedback between dilation D and loss of perfusion reserve P in scaled time."""
    bands = []
    for g in [1.2, 1.54, 1.6, 1.7, 1.8, 1.9, 2.0, 2.2]:
        b = folds(g)
        bands.append(
            dict(
                gain=g,
                folds=len(b),
                lower=b[0] if b else np.nan,
                upper=b[-1] if b else np.nan,
            )
        )
    save(bands, "reserve_folds")
    rows = []
    for g in [1.65, 1.8, 1.95]:
        lower, upper = folds(g)
        a = (lower + upper) / 2
        lo, mid, hi = equilibrium(a, g)
        for extra in [0.03, 0.12, 0.4]:
            high = upper + extra
            v = lambda x: high + g * x**2 / (1 + x * x) - x
            duration = quad(lambda x: 1 / v(x), lo, mid, epsabs=1e-12)[0]
            for tau in [0.0, 0.05, 0.5, 2.0, 5.0]:
                if tau == 0.0:
                    tc = duration
                    below = lo
                    above = hi
                else:

                    def rhs(a):
                        # use loss L=1-P to make monotonicity manifest
                        return lambda t, y: np.array(
                            [
                                a + g * y[1] - y[0],
                                (y[0] ** 2 / (1 + y[0] ** 2) - y[1]) / tau,
                            ]
                        )

                    def point(x):
                        return np.array([x, x * x / (1 + x * x)])

                    smid = point(mid)
                    # Integrate the stable manifold backward. Its first intersection with
                    # the increasing pulse trajectory is the pulse-duration boundary.
                    J = np.array(
                        [[-1, g], [2 * mid / (1 + mid**2) ** 2 / tau, -1 / tau]]
                    )
                    lam, vec = np.linalg.eig(J)
                    assert lam.min() < 0 < lam.max()
                    v0 = np.real_if_close(vec[:, np.argmin(lam)])
                    if v0[0] < 0:
                        v0 = -v0
                    assert v0[0] > 0 > v0[1]
                    stop = lambda t, y: y[1] - point(lo)[1] + 0.00001
                    stop.terminal = True
                    rev = solve_ivp(
                        rhs(a),
                        (0, -300),
                        smid + 1e-8 * v0,
                        rtol=2e-10,
                        atol=2e-12,
                        method="DOP853",
                        dense_output=True,
                        events=stop,
                    )
                    assert rev.t_events[0].size

                    def interp(d):
                        if d <= rev.y[0, 0]:
                            return smid[1] + (d - mid) * v0[1] / v0[0]
                        return rev.sol(
                            brentq(lambda t: rev.sol(t)[0] - d, rev.t[-1], 0)
                        )[1]

                    sol = solve_ivp(
                        rhs(high),
                        (0, 100),
                        point(lo),
                        dense_output=True,
                        rtol=2e-10,
                        atol=2e-12,
                        method="DOP853",
                    )
                    t0 = brentq(lambda t: sol.sol(t)[0] - mid, 0, 100)
                    t1 = brentq(lambda t: sol.sol(t)[1] - smid[1], 0, 100)

                    def h(t):
                        d, l = sol.sol(t)
                        if d > rev.y[0, -1]:
                            return l - rev.y[1, -1]
                        return l - interp(max(d, mid))

                    tc = brentq(h, t0, t1)

                    # Verify directions dynamically. Enter an order interval around a stable root.
                    def verify(mult):
                        def reached(t, y):
                            x = y - smid
                            return (
                                min(x[0], x[1]) - 0.001
                                if mult > 1
                                else max(x[0], x[1]) + 0.001
                            )

                        reached.terminal = True
                        y0 = sol.sol(tc * mult)
                        if (mult > 1 and reached(0, y0) >= 0) or (
                            mult < 1 and reached(0, y0) <= 0
                        ):
                            return y0[0]
                        z = solve_ivp(
                            rhs(a),
                            [0, 1800],
                            y0,
                            events=reached,
                            method="LSODA",
                            rtol=1e-10,
                            atol=1e-12,
                        )
                        assert len(z.t_events[0]) > 0, (g, extra, tau, mult)
                        return z.y[0, -1]

                    below = verify(0.995)
                    above = verify(1.005)
                    assert below < mid < above
                rows.append(
                    dict(
                        gain=g,
                        background=a,
                        pulse_drive=high,
                        perfusion_time=tau,
                        low=lo,
                        saddle=mid,
                        high=hi,
                        critical_time=tc,
                        fast_limit=duration,
                        lower_check=below,
                        upper_check=above,
                    )
                )
    save(rows, "reserve_impulses")


if __name__ == "__main__":
    material()
    clocks()
    coupling()
    shock()

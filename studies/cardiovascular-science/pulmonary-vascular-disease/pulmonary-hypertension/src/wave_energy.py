"""Sharp bounds for gradient power given a two-element circuit and observable pressure summaries."""

from wave import envelope, pulse, witness
from common import *
from scipy.optimize import linprog, brentq
from scipy.integrate import quad, solve_ivp
from imaging import cohorts
from itertools import product


def moments(a, b, H):
    assert H > a > b > 0
    L = np.log(a / b)
    U = np.log1p((a - b) / (H - a))
    return np.array([L + U, H * U, H * (H * U - a + b)])


def energy(a, b, m, H, k):
    base = moments(a, b, H)
    mass = 1 - k * base[0]
    mu = m - k * base[1]
    m2 = k * base[2]
    assert mass >= -1e-10 and b * mass - 1e-8 <= mu <= a * mass + 1e-8
    if mass < 1e-11:
        assert abs(mu) < 1e-7
        return m2 / m**2, m2 / m**2, m
    c = np.clip(mu / mass, b, a)
    low = (m2 + mass * c * c) / m**2
    high = (m2 + (a + b) * mu - a * b * mass) / m**2
    assert 1 - 1e-10 <= low <= high + 1e-10
    return low, high, c


def inverse(a, b, m, H, ratio):
    # For exact gradient power supplied, identify the largest feasible k.
    top = envelope(a, b, m, H)[0]
    lo = energy(a, b, m, H, 0)
    up = energy(a, b, m, H, top)
    assert lo[0] <= ratio + 1e-9 and ratio <= lo[1] + 1e-9 and abs(up[0] - up[1]) < 1e-7
    if abs(ratio - up[0]) < 1e-9:
        return top
    if ratio > up[0]:
        return top * (lo[1] - ratio) / (lo[1] - up[1])
    return brentq(lambda k: energy(a, b, m, H, k)[0] - ratio, 0, top)


def check():
    rng = np.random.default_rng(128137)
    checks = []
    for i in range(90):
        a, b = np.sort(rng.uniform(4, 75, 2))[::-1]
        m = rng.uniform(b + 0.08 * (a - b), a - 0.08 * (a - b))
        H = rng.uniform(1.02, 6) * a
        cap = envelope(a, b, m, H)[0]
        k = cap * rng.uniform(0.005, 0.999)
        l, h, c = energy(a, b, m, H, k)
        w, tu, td, high, low = witness(a, b, m, H, k)
        assert np.isclose(h, w)
        arc = moments(a, b, H)
        integrals = [
            quad(lambda x: x**j * (1 / x + 1 / (H - x)), b, a, epsabs=1e-11)[0]
            for j in range(3)
        ]
        assert np.allclose(arc, integrals)
        # Solve the residual moment LP on a support including b, c and a.
        grid = np.unique(np.r_[np.linspace(b, a, 51), c])
        eq = np.vstack((np.ones(len(grid)), grid / m))
        rhs = np.array([1, m]) - k * arc[:2]
        rhs[1] /= m
        err = []
        for sign, wanted in [(1, l), (-1, h)]:
            p = linprog(sign * (grid / m) ** 2, A_eq=eq, b_eq=rhs, method="highs")
            assert p.success
            err.append(abs(sign * p.fun + k * arc[2] / m**2 - wanted))
        # Verify the low and high witnesses directly using pressure dynamics and power integral.
        tau = k * np.log((H - b) / (H - c))
        lower = [(H, tau), (c, 1 - tu - td), (H, tu - tau), (0, td)]
        upper = [(H, tu), (a, high), (0, td), (b, low)]
        enerr = 0
        for path, goal in [(lower, l), (upper, h)]:
            state = np.array([b, 0.0, 0.0])
            for u, dt in path:
                if dt > 1e-13:
                    sol = solve_ivp(
                        lambda t, y: [(u - y[0]) / k, y[0], y[0] * u],
                        [0, dt],
                        state,
                        method="DOP853",
                        rtol=1e-11,
                        atol=2e-12,
                    )
                    assert sol.success
                    state = sol.y[:, -1]
            assert np.isclose(state[0], b) and np.isclose(state[1], m)
            enerr = max(enerr, abs(state[-1] / m**2 - goal))
        ie = max(abs(inverse(a, b, m, H, q) - k) for q in (l, h))
        assert np.max([*err, enerr, ie]) < 1e-6, (i, err, enerr, ie)
        checks.append([*err, enerr, ie])
    save(
        [
            dict(
                draws=len(checks),
                **dict(
                    zip(["LP_low", "LP_high", "ode", "inverse"], np.max(checks, axis=0))
                ),
            )
        ],
        "power_verification",
    )


def main():
    check()
    _, x = cohorts()
    rows = []
    ex = []
    for a, b, m in [(60.0, 15.0, 30.0), (50.0, 12.0, 32.0)]:
        H = 4 * m
        cap = envelope(a, b, m, H)[0]
        for frac in [0, 0.25, 0.5, 0.75, 0.9, 1]:
            k = cap * frac
            l, h, c = energy(a, b, m, H, k)
            ex.append(
                dict(
                    peak=a,
                    trough=b,
                    mean=m,
                    H=H,
                    cap=cap,
                    k=k,
                    min_power_ratio=l,
                    max_power_ratio=h,
                    hold_for_minimum=c,
                    inverse_mid=inverse(a, b, m, H, (l + h) / 2),
                )
            )
    save(ex, "power_examples")
    for shift, ratio, D in product(
        [-2.0, 0.0, 2.0], [3.0, 4.0, 5.0], [0.0, 0.4, 0.5, 0.6]
    ):
        A = x.rhcpas - x.rhcwedge - shift
        B = x.rhcpad - x.rhcwedge - shift
        M = x.rhcmpap - x.rhcwedge - shift
        ok = (A > M) & (M > B) & (B > 0) & (x.rhcco > 0)
        data = []
        for a, b, m in zip(A[ok], B[ok], M[ok]):
            H = ratio * m
            r = envelope(a, b, m, H)
            if r is None:
                continue
            k0 = D / np.log(a / b)
            if k0 > r[0]:
                continue
            lo, hi, c = energy(a, b, m, H, k0)
            data.append([lo - 1, hi - 1, hi - lo, r[0] - k0])
        if not data:
            continue
        ld, hd, width, krange = np.array(data).T
        rows.append(
            dict(
                wedge_shift=shift,
                eligible=ok.sum(),
                peak_to_mean_flow=ratio,
                min_no_flow=D,
                feasible=len(data),
                median_lower_excess=np.median(ld),
                median_upper_excess=np.median(hd),
                median_interval_width=np.median(width),
                median_k_width=np.median(krange),
                lower_above_10pct=(ld > 0.10).sum(),
                upper_below_10pct=(hd < 0.10).sum(),
            )
        )
    save(rows, "power_patient_bounds")


if __name__ == "__main__":
    main()

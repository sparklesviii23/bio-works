"""Model tests for a two-element pulmonary Windkessel. Pressure above fixed downstream, time in cycles."""

from common import *
from scipy.optimize import brentq
from scipy.integrate import solve_ivp
from itertools import product
from imaging import cohorts


def pulse(R, C, Q, HR, f, wedge):
    # WU x 60/1000 -> mmHg s/mL. C in mL/mmHg. Time measured in cycles.
    T = 60 / HR
    k = R * 0.06 * C / T
    mean = R * Q
    h = mean / f
    a = np.exp(-f / k)
    b = np.exp(-(1 - f) / k)
    peak = h * (1 - a) / (1 - a * b)
    low = b * peak
    sys = h + (low - h) * k * (1 - a) / f
    dia = peak * k * (1 - b) / (1 - f)
    assert np.isclose(f * sys + (1 - f) * dia, mean)
    return dict(
        R=R,
        C=C,
        CO=Q,
        HR=HR,
        f=f,
        PAWP=wedge,
        tau_over_period=k,
        mPAP=wedge + mean,
        sPAP=wedge + peak,
        dPAP=wedge + low,
        pulse_pressure=peak - low,
        extra_fraction=sys / mean - 1,
        gradient_power_W=Q * sys * 133.322e-3 / 60,
        steady_power_W=Q * mean * 133.322e-3 / 60,
    )


def square(a, b):
    # Mean residual pressure for a rectangular ejection with unknown fractional duration f.
    log = np.log(a / b)

    def mean(f):
        if f <= 0:
            return (a - b) / log
        if f >= 1:
            return a
        exponent = f * log / (1 - f)
        return f * (a + ((a - b) / np.expm1(exponent) if exponent < 600 else 0))

    return mean


def envelope(a, b, m, H=np.inf):
    """Sharp bound on RC/T. H is R*maximum flow. Accepts arbitrary nonnegative flow under the cap."""
    assert a > m > b > 0
    if H <= a:
        return None
    d = np.log(a / b)
    if np.isfinite(H):
        u = np.log1p((a - b) / (H - a))
        lower = (H - b) * u - b * d
        upper = a * d - (H - a) * u
    else:
        u = 0
        lower = a - b - b * d
        upper = a * d - (a - b)
    assert min(lower, upper) > 0 and np.isclose(lower + upper, (a - b) * (d + u))
    k = min(1 / (u + d), (m - b) / lower, (a - m) / upper)
    low_preview = b + k * lower
    n_high = (m - low_preview) / (a - b)
    n_low = 1 - (u + d) * k - n_high
    assert min(n_high, n_low) > -1e-10
    return k, n_high, n_low, u, d


def witness(a, b, m, H, k):
    """Show feasibility by explicit pressure path with two saturated arcs and two holds."""
    kmax, _, _, u, d = envelope(a, b, m, H)
    tu, td = k * u, k * d
    high = (m - (b + k * ((H - b) * u - b * d))) / (a - b)
    low = 1 - tu - td - high
    assert min(low, high) > -1e-10
    # Analytic moments of p and ∫p qR from exponential arcs.
    up = H * tu - k * (a - b)
    down = k * (a - b)
    assert np.isclose(high * a + low * b + up + down, m)
    assert np.isclose(high * a + low * b + tu * H, m)
    powratio = (H * up + high * a * a + low * b * b) / m**2
    assert powratio >= 1 - 1e-9
    return powratio, tu, td, high, low


def numerics():
    rng = np.random.default_rng(328027)
    errors = []
    for j in range(60):
        b = rng.uniform(1, 30)
        a = b + rng.uniform(3, 60)
        m = rng.uniform(b + 0.02 * (a - b), a - 0.02 * (a - b))
        H = rng.uniform(a * 1.01, 4 * a)
        kmax, *_ = envelope(a, b, m, H)
        ratio, tu, td, hi, lo = witness(a, b, m, H, kmax * rng.uniform(0.05, 1))
        k = tu / np.log((H - b) / (H - a))
        z = np.array([b, 0.0, 0.0])
        for duration, input_ in [(tu, H), (hi, a), (td, 0.0), (lo, b)]:
            if duration < 1e-10:
                continue
            z = solve_ivp(
                lambda t, z: [(input_ - z[0]) / k, z[0], input_ * z[0]],
                [0, duration],
                z,
                rtol=1e-10,
                atol=1e-11,
                method="DOP853",
            ).y[:, -1]
        errors.append([abs(z[0] - b), abs(z[1] - m), abs(z[2] / m**2 - ratio)])
    errors = np.array(errors)
    assert errors.max() < 1e-7
    save(
        [
            dict(
                draws=len(errors),
                max_cycle_error=errors[:, 0].max(),
                max_mean_error=errors[:, 1].max(),
                max_power_ratio_error=errors[:, 2].max(),
            )
        ],
        "wave_verification",
    )


def human():
    _, x = cohorts()
    rows = []
    env = []
    summ = []
    for shift in [-2, 0, 2]:
        A = x.rhcpas - x.rhcwedge - shift
        B = x.rhcpad - x.rhcwedge - shift
        M = x.rhcmpap - x.rhcwedge - shift
        ok = (A > M) & (M > B) & (B > 0) & (x.rhcco > 0)
        data = []
        for a, b, m in zip(A[ok], B[ok], M[ok]):
            mean = square(a, b)
            gap = m - mean(0)
            if gap > 1e-12:
                f = brentq(lambda f: mean(f) - m, 0.0, 1.0)
                k = (1 - f) / np.log(a / b)
                assert abs(mean(f) - m) < 1e-7
            else:
                f = k = np.nan
            data.append([a, b, m, gap, f, k, mean(0.2) - m, mean(0.5) - m])
        z = pd.DataFrame(data, columns="peak low mean gap duty k gap20 gap50".split())
        for err in (0.0, 1.0, 2.0, 3.0):
            rows.append(
                dict(
                    wedge_shift=shift,
                    eligible=len(z),
                    total=len(x),
                    mPAP_absolute_tolerance=err,
                    impossible_any_duty=sum(z.gap <= -err),
                    impossible_duty20_to50=sum((z.gap20 > err) | (z.gap50 < -err)),
                    median_duty_if_exact=z.duty.median(),
                    median_k_if_exact=z.k.median(),
                    max_deficit=-z.gap.min(),
                )
            )
        for ratio in [2, 3, 4, 5, 8, np.inf]:
            samples = []
            for a, b, m in z[["peak", "low", "mean"]].values:
                H = ratio * m
                res = envelope(a, b, m, H)
                if res is None:
                    continue
                k = res[0]
                d1 = d2 = np.nan
                if np.isfinite(H):
                    d1 = witness(a, b, m, H, 0.25 * k)[0]
                    d2 = witness(a, b, m, H, 0.95 * k)[0]
                samples.append([k, d1, d2, np.log(a / b)])
            v = pd.DataFrame(samples, columns=["k", "power_slow", "power_fast", "L"])
            for minimum_no_flow in [0.0, 0.40, 0.50, 0.60, 0.65, 0.70]:
                klow = minimum_no_flow / v.L
                use = v.k >= klow
                summ.append(
                    dict(
                        wedge_shift=shift,
                        eligible=len(z),
                        peak_to_mean_flow=ratio,
                        zero_flow_min_period=minimum_no_flow,
                        feasible=use.sum(),
                        median_width=(v.k - klow)[use].median(),
                        median_klo=klow[use].median(),
                        median_khi=v.k[use].median(),
                    )
                )
            env.append(
                dict(
                    wedge_shift=shift,
                    eligible=len(z),
                    peak_to_mean_flow=ratio,
                    feasible=len(v),
                    k_max_q25=v.k.quantile(0.25),
                    k_max_median=v.k.median(),
                    k_max_q75=v.k.quantile(0.75),
                    k_max_below_half_cycle=(v.k < 0.5).sum(),
                    median_excess_power_k25=(v.power_slow - 1).median()
                    if np.isfinite(ratio)
                    else None,
                    median_excess_power_k95=(v.power_fast - 1).median()
                    if np.isfinite(ratio)
                    else None,
                )
            )
    save(rows, "wave_square_test")
    save(env, "wave_bounds")
    save(summ, "wave_diastole")


def main():
    save(
        [
            pulse(5, C, 5, hr, f, 10)
            for C, hr, f in product(
                [1.0, 2.0, 4.0, 6.0], [60, 75, 90], [0.25, 0.35, 0.45]
            )
        ],
        "wave_twins",
    )
    # Two explicitly solved families with identical extrema, mean and resistance, different compliance.
    rows = []
    for a, b, m in [(60.0, 15.0, 30.0), (50.0, 12.0, 32.0)]:
        H = 4 * m
        kmax, *_ = envelope(a, b, m, H)
        for frac in [0.25, 0.5, 0.75, 0.95, 1.0]:
            k = kmax * frac
            val, tu, td, hi, lo = witness(a, b, m, H, k)
            rows.append(
                dict(
                    peak=a,
                    trough=b,
                    mean=m,
                    flow_upper_times_R=H,
                    cap=kmax,
                    RC_over_T=k,
                    up=tu,
                    down=td,
                    hold_high=hi,
                    hold_low=lo,
                    power_ratio=val,
                )
            )
    save(rows, "wave_witness")
    numerics()
    human()


if __name__ == "__main__":
    main()

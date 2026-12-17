"""Model boundaries for PH due to left heart disease, gas exchange, venous disease and CTEPH."""

from common import *
from itertools import product
from scipy.optimize import linprog
from scipy.special import ndtr
from imaging import cohorts


def pump(R, f, Q, B, S, u, v, da=0.0, dl=0.0):
    # B: magnitude of falling RV head vs Q. S: slope of rising wedge vs Q.
    assert 0 <= u <= R * (1 - f) + 1e-10 and 0 <= v <= R * f + 1e-10 and u + v < R
    ds = R - u - v + B + S
    dq = (Q * (u + v) + da - dl) / ds
    dp = da - B * dq
    dw = dl + S * dq
    dc = dw + (f * R - v) * dq - Q * v
    assert np.isclose(dp - dw, (R - u - v) * (Q + dq) - Q * R)
    assert np.isclose(dc, dp - ((1 - f) * R - u) * dq + Q * u)
    threshold = (R * f + S) / (R + B + S)
    if da == 0 and dl == 0 and u + v > 0:
        assert np.isclose(
            dc, Q * (u + v) * (R + B + S) / ds * (threshold - v / (u + v))
        )
    return dict(
        R=R,
        downstream_fraction=f,
        Q0=Q,
        B=B,
        S=S,
        up_reduction=u,
        down_reduction=v,
        delta_pump=da,
        delta_left=dl,
        break_even_fraction_if_offsets_zero=threshold,
        dQ=dq,
        dmPAP=dp,
        dwedge=dw,
        dinterface=dc,
    )


def venous():
    o = []
    for f, B, S, total, share in product(
        [0.05, 0.2, 0.4, 0.6, 0.8],
        [0.0, 2.0, 5.0],
        [0.0, 1.0, 3.0, 5.0],
        [0.5, 1.5, 2.5],
        [0, 0.25, 0.5, 0.75, 1.0],
    ):
        R = 5.0
        Q = 4.5
        u = total * (1 - share)
        v = total * share
        if u > R * (1 - f) + 1e-10 or v > R * f + 1e-10:
            continue
        row = pump(R, f, Q, B, S, u, v)
        pc = 20 + Q * R * f
        o.append(dict(**row, interface_0=pc, interface_1=pc + row["dinterface"]))
    save(o, "group2_bounds")
    # Deliberately retain PAH calibration summary as PAH. No Group 2 transfer.
    o = []
    for f, B, S, Q in product([0.23, 0.39, 0.55], [0, 2, 5, 8], [0, 1, 3], [3, 4.5, 6]):
        d = pump(8, f, Q, B, S, 2, 1)
        # Exact left intercept needed to match a reported mean change in the illustrative model.
        c = pump(8, f, Q, B, S, 2, 1, dl=1)["dinterface"] - d["dinterface"]
        dl = (-3.8 - d["dinterface"]) / c
        result = pump(8, f, Q, B, S, 2, 1, dl=dl)
        assert np.isclose(result["dinterface"], -3.8)
        o.append(
            dict(
                **d,
                delta_left_for_mean=dl,
                implied_Q1=result["dQ"] + Q,
                mean_compatible_with_zero_offsets=abs(d["dinterface"] + 3.8) < 0.1,
                inside_reported_ci=-5.9 <= d["dinterface"] <= -1.6,
            )
        )
    save(o, "pah_partition_stress")
    # Linearised fluid reserve model, integrated response to a rectangular perturbation in pressure.
    rows = []
    for multiple, tau in product(
        [-0.5, 0.5, 0.9, 1.0, 1.1, 1.5, 2, 4], [0.5, 1.0, 4.0]
    ):
        first = -tau * np.log1p(-1 / multiple) if multiple > 1 else np.nan
        if multiple > 1:
            assert np.isclose(multiple * (-np.expm1(-first / tau)), 1.0)
        rows.append(
            dict(
                pressure_increment_over_margin=multiple,
                time_constant=tau,
                crossing=np.isfinite(first),
                first_time=first,
                relative_excess_at_one=multiple * (-np.expm1(-1 / tau)),
            )
        )
    save(rows, "fluid_reserve")
    # Possible interface for identical mean PA and wedge pressures but variable downstream split.
    save(
        [
            dict(
                wedge=10,
                mPAP=40,
                Q=5,
                PVR=6,
                downstream_fraction=f,
                interface=10 + 30 * f,
            )
            for f in [0, 0.05, 0.2, 0.4, 0.6, 0.8, 0.95, 1]
        ],
        "pvod_twins",
    )


def drift():
    # Test-retest threshold crossing under literally no physiological change.
    out = []
    for cutoff, delta, err in product(
        [2.0, 3.0], [-0.75, -0.5, -0.25, 0.0, 0.25], [0.10, 0.25, 0.5, 0.75]
    ):
        p = ndtr(delta / err)
        out.append(
            dict(
                threshold=cutoff,
                constant_true_pvr=cutoff + delta,
                measurement_sd=err,
                prob_first_below=1 - p,
                conditional_crossing_if_below=p,
                unconditional_crossing=(1 - p) * p,
            )
        )
    save(out, "transition_noise")
    n = 153
    k = 50
    l, h = stats.binomtest(k, n).proportion_ci()
    out = []
    for ratio in [0.25, 0.5, 1, 2, 4]:
        f = lambda t: t / (ratio * (1 - t) + t)
        out.append(
            dict(
                repeated=n,
                crossed=k,
                definition_WU=3,
                observed=k / n,
                lo=l,
                hi=h,
                relative_retest_chance_progressors=ratio,
                compatible_marginal_fraction=f(k / n),
                lo_if_assumed_ratio=f(l),
                hi_if_assumed_ratio=f(h),
            )
        )
    save(out, "transition_selection")
    _, x = cohorts()
    v = x[(x.rhcmpap > 20) & (x.rhcwedge > 15) & x.rhcco.gt(0)].copy()
    out = []
    for m, w, e in product([0.0, 1.0, 2.0], [0.0, 1.0, 2.0], [0.0, 0.05, 0.10]):
        low = (v.rhcmpap - m - v.rhcwedge - w) / (v.rhcco * (1 + e))
        high = (v.rhcmpap + m - v.rhcwedge + w) / (v.rhcco * (1 - e))
        ok = (v.rhcmpap - m > 20) & (v.rhcwedge - w > 15)
        out.append(
            dict(
                m_error=m,
                wedge_error=w,
                relative_flow_error=e,
                central_postcap=len(v),
                postcap_stable=ok.sum(),
                cpc_stable=(ok & (low > 2)).sum(),
                ipc_stable=(ok & (high <= 2)).sum(),
                straddles=(ok & (high > 2) & (low <= 2)).sum(),
            )
        )
    save(out, "cmr_definition_sensitivity")


def exchange():
    # Units Q [L/min], oxygen content mL/dL, oxygen use mL/min.
    rows = []
    for g1, g2, Q, f in product(
        [0.3, 1.0, 2.0], [6.0, 12.0], [4.0, 5.0, 6.0], np.arange(0.05, 0.81, 0.025)
    ):
        G = np.array([g1, g2])
        q = Q * np.array([f, 1 - f])
        m = 250.0
        ce = 20.0
        U = (q * (-np.expm1(-G / q))).sum()
        optimum = Q * (-np.expm1(-G.sum() / Q))
        cv = ce - m / (10 * U)
        ci = ce - (ce - cv) * np.exp(-G / q)
        ca = ci @ q / Q
        assert np.isclose(10 * Q * (ca - cv), m) and U <= optimum + 1e-10
        # Derivative w.r.t. low-capacity region's fraction of total flow.
        z = G / q
        slope = Q * np.diff((1 + z) * np.exp(-z))[0]
        if abs(f - g1 / (g1 + g2)) > 1e-9:
            assert np.sign(slope) == np.sign(g1 / (g1 + g2) - f)
        rows.append(
            dict(
                G_low=g1,
                G_high=g2,
                Q=Q,
                flow_fraction_low=f,
                best_fraction=g1 / (g1 + g2),
                U=U,
                upper=optimum,
                venous=cv,
                arterial=ca,
                delivery=10 * Q * ca,
                slope_U=slope,
                physical=cv >= 0,
            )
        )
    df = pd.DataFrame(rows)
    save(df, "gas_exchange")
    rows = []
    for g1, g2 in product([0.3, 1.0, 2.0], [6.0, 12.0]):
        sub = df[(df.G_low == g1) & (df.G_high == g2) & df.physical]
        base = sub[(sub.Q == 5) & np.isclose(sub.flow_fraction_low, 0.2)].iloc[0]
        for q in [4.0, 5.0, 6.0]:
            c = sub[sub.Q == q]
            rows.append(
                dict(
                    G_low=g1,
                    G_high=g2,
                    Q=q,
                    reference_Q=5,
                    reference_low=0.2,
                    reference_Ca=base.arterial,
                    reference_delivery=base.delivery,
                    n=len(c),
                    decrease_Ca_increase_delivery=(
                        (c.arterial < base.arterial) & (c.delivery > base.delivery)
                    ).sum(),
                    min_Ca=c.arterial.min(),
                    max_Ca=c.arterial.max(),
                )
            )
    save(rows, "gas_tradeoff")


def cteph():
    d = pd.read_csv(PR / "p4/results/linked.csv")
    w = pd.read_excel(PR / "p4/data/tables4.xlsx", sheet_name=9).set_index("Patient ID")
    w = w[w.index.notna()].reindex(d["Patient ID"])
    for k, j in [
        ("postPVR", 46),
        ("postmPAP", 47),
        ("postCI", 43),
        ("postsPAP", 50),
        ("postTAPSE", 39),
    ]:
        assert np.allclose(d[k], w.iloc[:, j], equal_nan=True), (k, j, w.columns[j])
    out = []
    for name, q in [("all", d), ("RNA paired", d[d.paired])]:
        z = q.dropna(subset=["TAPSE", "sPAP", "postTAPSE", "postsPAP"])
        u = z.postTAPSE / z.postsPAP > z.TAPSE / z.sPAP
        a = q.dropna(subset=["PVR", "postPVR"])
        delta = a.PVR - a.postPVR
        b = q.dropna(subset=["mPAP", "postmPAP", "CI", "postCI"])
        out.append(
            dict(
                set=name,
                eligible=len(q),
                echo_pairs=len(z),
                ratio_up=u.sum(),
                ratio_up_tapse_not_up=(u & (z.postTAPSE <= z.TAPSE)).sum(),
                resistance_pairs=len(a),
                pvr_fall=(delta > 0).sum(),
                pvr_fall_median=delta.median(),
                pvr_rise=(delta < 0).sum(),
                pressure_flow_pairs=len(b),
                pressure_down=(b.postmPAP < b.mPAP).sum(),
                pressure_down_CI_not_up=(
                    (b.postmPAP < b.mPAP) & (b.postCI <= b.CI)
                ).sum(),
            )
        )
    save(out, "cteph_paired")
    # Additive stylised whole-tree load with fraction of removable obstruction cleared.
    p = d.dropna(subset=["PVR", "postPVR"])
    rows = []
    for Rb, f, tol in product([0.0, 1.0, 1.5], [0.5, 0.75, 0.9, 1.0], [0.0, 0.5, 1.5]):
        lo = []
        hi = []
        for x, y in p[["PVR", "postPVR"]].values:
            delta = x - y
            # Variables M, removed load C, distal change = C - delta.
            A = np.array([[-1, 1], [f, -1], [0, 1], [0, -1], [1, -1]])
            b = np.array([0, 0, delta + tol, tol - delta, y - Rb])
            l = max(0.0, delta - tol)
            h = min(x - Rb, (delta + tol) / f)
            if x < Rb or y < Rb or h < l - 1e-10:
                continue
            for sign, target in [(1, l), (-1, h)]:
                opt = linprog(
                    [sign, 0],
                    A_ub=A,
                    b_ub=b,
                    bounds=[(0, x - Rb), (0, None)],
                    method="highs",
                )
                assert opt.success and np.isclose(opt.x[0], target)
            lo.append(x - Rb - h)
            hi.append(x - Rb - l)
        rows.append(
            dict(
                baseline_R=Rb,
                min_clearance=f,
                max_distal_change=tol,
                paired=len(p),
                compatible=len(lo),
                incompatible=len(p) - len(lo),
                forced_distal_above0=sum(np.array(lo) > 1e-8),
                forced_distal_above1=sum(np.array(lo) > 1),
                median_distal_min=np.median(lo),
                median_distal_max=np.median(hi),
            )
        )
    save(rows, "cteph_load_bounds")


if __name__ == "__main__":
    venous()
    drift()
    exchange()
    cteph()

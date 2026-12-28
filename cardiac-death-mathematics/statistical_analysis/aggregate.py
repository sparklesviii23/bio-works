"""Recompute published summaries using counts, never simulated participants."""

import json
import math
from pathlib import Path

import numpy as np
from scipy.optimize import brentq
from scipy.special import expit, logit
from scipy.stats import beta, t

HERE = Path(__file__).resolve().parent
SRC = HERE.parent / "epidemiology" / "inputs.json"


def share(p, h, l):
    if not all(0 <= v <= 1 for v in (p, h, l)):
        raise ValueError("not probabilities")
    den = p * h + (1 - p) * l
    return (1 - p) * l / den if den else None


def ppv(p, se, sp):
    return share(1 - p, 1 - sp, se)


def cp(k, n, alpha=0.05):
    if not 0 <= k <= n or n == 0:
        raise ValueError("invalid binomial")
    return [
        beta.ppf(alpha / 2, k, n - k + 1) if k else 0.0,
        beta.isf(alpha / 2, k + 1, n - k) if k < n else 1.0,
    ]


def bounds(n, m, a):
    if not 0 <= a <= m <= n or n == 0:
        raise ValueError("bad flow")
    return [a / n, (a + n - m) / n]


def selection(n, m, a):
    # a counts low EF among m measured. b counts >35.
    H = bounds(n, m, a)
    b = m - a
    L = bounds(n, m, b)
    out = dict(
        H=H,
        L=L,
        q=m / n,
        q_CI=cp(m, n),
        L_region95=[cp(b, n)[0], 1 - cp(a, n)[0]],
        H_region95=[cp(a, n)[0], 1 - cp(b, n)[0]],
    )
    if not m:
        return out
    out.update(
        measured_L=b / m,
        measured_L_CI=cp(b, m),
        measured_H=a / m,
        measured_H_CI=cp(a, m),
        missing_H_not_higher_L=[b / m, L[1]],
        missing_H_not_lower_L=[L[0], b / m],
    )
    if n == m or not a * b:
        return out
    z = (n / 2 - a) / (n - m)
    out.update(
        missing_H_at_equality=z,
        first_missing_H_to_end_L_majority=math.ceil(n / 2) - a,
        first_missing_H_for_H_majority=n // 2 + 1 - a,
        odds_tipping=z * b / ((1 - z) * a) if 0 < z < 1 else None,
    )
    out["sensitivity"] = []
    for se, sp in [(1, 1), (0.90, 0.99), (0.98, 0.90), (0.80, 0.98)]:
        true = (a / m + sp - 1) / (se + sp - 1)
        if not 0 <= true <= 1:
            raise ValueError("incompatible error model")
        for ratio in [0.25, 0.5, 1, 2, 4, 8, 16]:
            missing = ratio * true / (1 - true + ratio * true)
            out["sensitivity"].append(
                dict(
                    sensitivity=se,
                    specificity=sp,
                    odds_H_missing_vs_measured=ratio,
                    adjusted_H_measured=true,
                    H_missing=missing,
                    L=1 - (m * true + (n - m) * missing) / n,
                )
            )
    return out


def profid(p):
    nh, xh, fh = p["phase1"]["H"]
    nl, xl, fl = p["phase1"]["L"]
    crude = dict(
        n=nh + nl,
        recorded=xh + xl,
        pi=nh / (nh + nl),
        H=xh / nh,
        L=xl / nl,
        ratio=(xh / nh) / (xl / nl),
        L_share=xl / (xh + xl),
        L_share_binomial_CI=cp(xl, xh + xl),
        means_months=[fh, fl],
        same_horizon=False,
    )
    fixed = {}
    for phase, rows in p["cif_percent_with_CI"].items():
        n = {
            k: (p[phase][k][0] if phase == "phase1" else p[phase][k])
            for k in ("H", "L")
        }
        pi = n["H"] / sum(n.values())
        for month, rr in rows.items():
            (h, hl, hu), (l, ll, lu) = [np.array(rr[k]) / 100 for k in ("H", "L")]
            if not (0 < hl < h < hu < 1 and 0 < ll < l < lu < 1):
                raise ValueError("bad source CI")
            # Delta method on log-risk contrast, fixed baseline mix.
            sh, sl = [math.log(v / u) / 3.92 for u, v in [(hl, hu), (ll, lu)]]
            sensitivities = []
            for rho in (-1, -0.5, 0, 0.5, 1):
                se = math.sqrt(max(0, sh**2 + sl**2 - 2 * rho * sh * sl))
                limits = [(h / l) * math.exp(i * 1.96 * se) for i in (-1, 1)]
                sensitivities.append(
                    dict(
                        rho=rho,
                        ratio_approx95=limits,
                        share_approx95=[
                            1 / (1 + v * pi / (1 - pi)) for v in limits[::-1]
                        ],
                    )
                )
            fixed[phase + "_" + month] = dict(
                H=h,
                L=l,
                pi=pi,
                ratio=h / l,
                difference=h - l,
                tie_pi=l / (h + l),
                conditional_share=share(pi, h, l),
                marginal_rectangle=[share(pi, hu, ll), share(pi, hl, lu)],
                rounded_input_range=[
                    share(pi, h + 0.00005, l - 0.00005),
                    share(pi, h - 0.00005, l + 0.00005),
                ],
                by_correlation=sensitivities,
                stipulated_mix={str(v): share(v, h, l) for v in (0.1, 0.2, 0.3, 0.5)},
            )
    return dict(observed_unequal_followup=crude, conditional_reconstructions=fixed)


def audit_meta(pairs, scale="logit", method="DL"):
    if len(pairs) < 2 or any(not 0 < x < n for x, n in pairs):
        raise ValueError("requires at least two interior estimates")
    x, n = np.array(pairs, dtype=float).T
    p = x / n
    y, v, inv = {
        "logit": (logit(p), 1 / x + 1 / (n - x), expit),
        "identity": (p, p * (1 - p) / n, lambda a: a),
        "arcsine": (np.arcsin(np.sqrt(p)), 0.25 / n, lambda a: np.sin(a) ** 2),
    }[scale]
    df = len(p) - 1

    def q(tau):
        w = 1 / (v + tau)
        return sum(w * (y - np.average(y, weights=w)) ** 2)

    Q = q(0)
    w = 1 / v
    if method == "DL":
        tau = max(0, (Q - df) / (sum(w) - sum(w * w) / sum(w)))
    elif method == "PM":
        tau = brentq(lambda a: q(a) - df, 0, 1e4) if Q > df else 0.0
    else:
        raise ValueError("unknown tau")
    w = 1 / (v + tau)
    mu = np.average(y, weights=w)

    def interval(d):
        ab = mu + np.array([-d, d])
        if scale == "arcsine":
            ab = ab.clip(0, np.pi / 2)
        return inv(ab).tolist()

    return dict(
        scale=scale,
        method=method,
        estimate=inv(mu),
        Q=Q,
        I2=max(0, 1 - df / Q) if Q else 0.0,
        tau2=tau,
        normal95=interval(1.96 / math.sqrt(sum(w))),
        modified_HK95=interval(
            t.ppf(0.975, df) * math.sqrt(max(1, q(tau) / df) / sum(w))
        ),
    )


def ranks(table):
    # Average ranks for both ordered categories. Increasing EF vs increasing fibrosis severity.
    r, c = table.sum(axis=1), table.sum(axis=0)
    x = np.cumsum(c) - c / 2 - table.sum() / 2
    y = -(np.cumsum(r) - r / 2 - table.sum() / 2)
    return (y @ table @ x) / math.sqrt((x * x @ c) * (y * y @ r))


def run():
    data = json.loads(SRC.read_text())
    if data["kind"] != "published human aggregates":
        raise ValueError("wrong provenance")
    cases = {}
    pairs = []
    for name, row in data["cases"].items():
        n, m = row["n"], row["measured"]
        if m != sum(row["bins"]):
            raise ValueError("bins")
        cases[name] = selection(n, m, row["bins"][0])
        pairs.append((sum(row["bins"][1:]), m))
    prof = profid(data["PROFID"])
    pairs.append(
        (
            data["PROFID"]["phase1"]["L"][1],
            prof["observed_unequal_followup"]["recorded"],
        )
    )
    f = data["cases"]["Fingesture"][
        "fibrosis_rows_substantial_moderate_mild_none_by_ef_ascending"
    ]
    table = np.array(f["ischaemic"]) + np.array(f["nonischaemic"])
    if not np.array_equal(table, np.array(f["men"]) + np.array(f["women"])):
        raise ValueError("cross-table discrepancy")
    m = data["Maastricht"]
    ma = {}
    for name in ["all_echo_cases", "period_echo_cases"]:
        a, b, c, d = m[name]
        ma[name] = [(c + d) / (a + b + c + d), (b + c + d) / (a + b + c + d)]
    ma["all_registry"] = [
        sum(m["all_echo_cases"][2:]) / m["n"],
        1 - m["all_echo_cases"][0] / m["n"],
    ]
    community = {}
    for name in ["ARIC", "CHS"]:
        n, events, normal, reduced, cut, years = data["community_echo"][name]
        community[name] = dict(
            n=n,
            events=events,
            ef_unclassified=events - normal - reduced,
            threshold=cut,
            median_followup_years=years,
            above35_min=normal / events,
            above35_max=1,
            normal_CI=cp(normal, events),
            normal_share_among_classified=normal / (normal + reduced),
        )
    orow = data["cases"]["Oregon"]
    recent = orow["within_2y"]
    cases["Oregon"]["dated_recent_L_bounds"] = [
        max(0, recent - orow["bins"][0]) / recent,
        min(1, sum(orow["bins"][1:]) / recent),
    ]
    post = data["POST"]
    out = dict(
        community=community,
        cases=cases,
        PROFID=prof,
        Maastricht_share_bounds=ma,
        POST_arrhythmic=[
            post["arrhythmic"] / post["autopsies"],
            *cp(post["arrhythmic"], post["autopsies"]),
        ],
        Fingesture=dict(
            table=table.tolist(),
            rho_ascending_EF_vs_severity=ranks(table),
            rho_by_group={key: ranks(np.array(v)) for key, v in f.items()},
        ),
        historical_audit_only=[
            audit_meta(pairs, s, m)
            for s in ("logit", "identity", "arcsine")
            for m in ("DL", "PM")
        ],
        DL_leave_out={
            key: audit_meta(pairs[:i] + pairs[i + 1 :])["estimate"]
            for i, key in enumerate([*cases, "PROFID"])
        },
        hypothetical_ppv=[
            dict(p=p, se=se, sp=sp, value=ppv(p, se, sp), max_over_se=ppv(p, 1, sp))
            for p in [0.0001, 0.00054, 0.001, 0.01, 0.05]
            for se in [0.8, 0.9, 1]
            for sp in [0.9, 0.95, 0.99, 0.999, 0.9999]
        ],
    )
    (HERE / "aggregates.json").write_text(
        json.dumps(out, indent=2, allow_nan=False) + "\n"
    )
    return out


if __name__ == "__main__":
    run()

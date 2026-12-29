"""Conditional post-withdrawal experiments, paired markers and noise stress tests."""

from dataclasses import replace

import numpy as np

from fit import CLIN, DAYS, NG, REF, fit, grid, observed, read, write
from model import LN2, STOP, YEAR, paired

VISITS = {
    0: "M0",
    91: "M3",
    189: "M6",
    273: "M9",
    371: "M12",
    455: "M15",
    539: "M18_fluid",
    553: "M18_stop",
    560: "D7",
    567: "D14",
    583: "D30",
    613: "D60",
    643: "D90",
    736: "D183",
    918: "D365",
    1283: "D730",
}
PANEL = list(VISITS)
SCHEDULE = [(0.5, 0.0), (3.0, 0.0), (12.0, 0.0), (0.5, 0.5), (0.5, 1.0)]


def filters(z, half=30):
    """First-order proxy response to daily input samples."""
    decay = np.exp(-LN2 / half)
    y = np.zeros_like(z)
    for i in range(1, z.shape[1]):
        y[:, i] = decay * y[:, i - 1] + (1 - decay) * 0.5 * (z[:, i - 1] + z[:, i])
    return y


def anchored(d, days):
    """Scale to the three final contrasts only. No scaling for structural PET."""
    stop = np.searchsorted(days, STOP)
    fluid = np.searchsorted(days, 539)
    a = d["active"] / d["active"][:, [stop]]

    def final(ep):
        return observed(ep)["y"][-1]

    return {
        "cdr": a * final(CLIN[0]),
        "adas": a * final(CLIN[1]),
        "ng_rate": final(NG) * d["injury"] / d["injury"][:, [fluid]],
        "ng_stock": final(NG) * d["structural"] / d["structural"][:, [fluid]],
        "sv2a_pp": 100 * d["structural"],
        "retention": a,
        "ywhag_stock": d["structural"] / d["placebo"]["L"][:, [stop]],
        "ywhag_rate": d["injury"] / (d["placebo"]["cut"] + d["placebo"]["tau"]),
    }


def forecast(chosen):
    cases, labels = [], []
    for name, group in [("reference", REF), ("grid_rate", list(chosen.values()))]:
        for c in group:
            for w, f in SCHEDULE:
                labels.append((name, "stop"))
                cases.append(replace(c, wash=w, residual=f))
            labels.append((name, "continue"))
            cases.append(replace(c, stop=np.inf))
    days = np.arange(max(PANEL) + 1)
    d = paired(cases, days)
    p = anchored(d, days)
    # Normalize glial components by untreated susceptible loss rate, including in B3.
    u = d["treated"]["relief"]
    direct = np.array([c.bridge != 3 for c in cases])[:, None]
    reactive = d["cut"] / d["placebo"]["cut"]
    p.update(
        c1q_direct=direct * u,
        strem2_direct=filters(direct * reactive),
        c1q_reactive=u,
        strem2_reactive=filters(reactive),
        input_relief=u,
        composition_gap_pp=100 * d["composition"],
        active_gap_pp=100 * d["active"],
    )
    records, states, summary = [], [], []
    for i, c in enumerate(cases):
        label, arm = labels[i]
        j = labels.index((label, "continue"), i)
        spec = {
            "model": label,
            "bridge": c.bridge,
            "arm": arm,
            "half_months": c.wash if arm == "stop" else "",
            "residual": c.residual if arm == "stop" else "",
        }
        for day in np.union1d(PANEL, np.arange(0, days[-1] + 1, 7)):
            row = dict(
                **spec,
                day=day,
                visit=VISITS.get(day, ""),
                days_from_stop=day - STOP,
                **{name: value[i, day] for name, value in p.items()},
                cdr_continue_minus_stop=p["cdr"][j, day] - p["cdr"][i, day],
                sv2a_continue_minus_stop_pp=p["sv2a_pp"][j, day] - p["sv2a_pp"][i, day],
            )
            records.append(row)
            if day in VISITS and arm == "stop" and c.wash == 0.5 and c.residual == 0:
                summary.append(row)
                for side in ["placebo", "treated"]:
                    states.append(
                        dict(
                            model=label,
                            bridge=c.bridge,
                            day=day,
                            arm=side,
                            **{k: v[i, day] for k, v in d[side].items()},
                        )
                    )
    write("withdrawal", records)
    write("panel", summary)
    write("states", states)
    transport(cases, labels, p)
    return p


def transport(cases, labels, p):
    rows = []
    for ep in CLIN:
        source = [r for r in read("gap") if r["endpoint"] == ep]
        baseline = source[0]

        def contrast(r):
            return float(r["placebo"]) - float(r["treated"])

        def var(r):
            return float(r["se_placebo"]) ** 2 + float(r["se_treated"]) ** 2

        for obs, after in zip(source[1:], [90, 730], strict=True):
            for i, c in enumerate(cases):
                if labels[i][1] != "stop":
                    continue
                q = p["retention"][i, STOP + after]
                pred = contrast(baseline) * q
                for rho in [0.0, 0.5, 0.9]:
                    # Illustrative covariance of two *contrasts*, not arm-specific correlations.
                    se = np.sqrt(
                        var(obs)
                        + q * q * var(baseline)
                        - 2 * rho * q * np.sqrt(var(obs) * var(baseline))
                    )
                    rows.append(
                        {
                            "model": labels[i][0],
                            "bridge": c.bridge,
                            "wash": c.wash,
                            "residual": c.residual,
                            "endpoint": ep,
                            "visit": obs["visit"],
                            "proxy_days": after,
                            "retention": q,
                            "transported_gap": pred,
                            "rho": rho,
                            "residual_gap": contrast(obs) - pred,
                            "working_se": se,
                            "z": (contrast(obs) - pred) / se,
                        }
                    )
    write("gap_check", rows)


def envelopes():
    """Enumerate retained shapes, no probability weights or likelihood cutoff."""
    cases = grid()
    d = paired(cases, DAYS)
    fits = [fit(cases, d, marker)[1] for marker in ("injury", "structural")]
    keep = []
    for f in fits:
        keep.append(np.max(np.abs(np.hstack([e["z"] for e in f.values()])), axis=1) <= 1.96)
    rows = []
    persistence = []
    for w, floor in SCHEDULE:
        test = [replace(c, wash=w, residual=floor) for c in cases]
        days = [91, 189, 539, STOP, STOP + 30, STOP + 90, STOP + 183, STOP + 730]
        pair = paired(test, days)
        predicted = anchored(pair, days)
        for idx, c in enumerate(test):
            if keep[0][idx] and w in (0.5, 3) and floor == 0:
                persistence.append(
                    {
                        "bridge": c.bridge,
                        "grid_index": idx,
                        "wash": w,
                        "composition": pair["composition"][idx, 3] / pair["active"][idx, 3],
                        "day90": predicted["retention"][idx, 5],
                    }
                )
        for k, marker in enumerate(("injury", "structural")):
            predicted["ng"] = pair[marker] * fits[k][NG]["beta"][:, None]
            for b in (1, 2, 3):
                mask = keep[k] & np.array([c.bridge == b for c in cases])
                for i, day in enumerate(days):
                    row = {
                        "bridge": b,
                        "marker": marker,
                        "wash": w,
                        "residual": floor,
                        "n_shapes": mask.sum(),
                        "visit": VISITS[day],
                    }
                    for name in ["retention", "sv2a_pp", "ng"]:
                        vals = predicted[name][mask, i]
                        key = "ng" if name.startswith("ng_") else name
                        row[key + "_min"] = np.min(vals)
                        row[key + "_max"] = np.max(vals)
                    frac = pair["composition"][mask, 3] / pair["active"][mask, 3]
                    row.update(composition_18_min=frac.min(), composition_18_max=frac.max())
                    rows.append(row)
    write("ranges", rows)
    write("persistence", persistence)


def discriminability():
    """Precision of a paired activity versus structure residual and a negative control."""
    cases = [replace(c, wash=w) for w in [0.5, 3.0, 12.0] for c in REF]
    cases.extend(replace(REF[1], residence_d=delay) for delay in (0.25, 30, 180))
    days = [STOP, STOP + 30, STOP + 90, STOP + 183]
    d = paired(cases, days)
    results = []
    for i, c in enumerate(cases):
        for j in [1, 2, 3]:
            # Equivalent to a two-time residual, in percentage points of starting stock.
            dN = 100 * (d["structural"][i, 0] - d["structural"][i, j])
            dA = 100 * (d["active"][i, 0] - d["active"][i, j])
            for error in [-0.25, 0.0, 0.25]:
                signal = dA - (1 - c.r0) * (1 + error) * dN
                for se in [0.1, 0.25, 0.5]:
                    results.append(
                        {
                            "bridge": c.bridge,
                            "wash": c.wash,
                            "after": days[j] - STOP,
                            "queue_days": c.residence_d if c.bridge == 2 else "",
                            "structural_scale_bias": error,
                            "residual_pp": signal,
                            "assumed_residual_se_pp": se,
                            "normal_z": signal / se,
                            "lower": signal - 1.96 * se,
                            "upper": signal + 1.96 * se,
                        }
                    )
    write("discriminator", results)


def loss_bound():
    """Sharp no-catch-up lower bound for clinical gap retention under B2."""
    days = np.array([STOP, STOP + 7, STOP + 30, STOP + 90, STOP + 183, STOP + 365, STOP + 730])
    d = paired(REF, days)
    p = d["placebo"]["A"][1]
    # At stop, H is the integrated difference in active-exit hazards.
    H = np.log(d["treated"]["A"][1, 0] / p[0])
    rows = []
    for i, day in enumerate(days[1:], 1):
        survival = p[i] / p[0]
        goal = d["active"][0, i] / d["active"][0, 0]
        # An alternative irreversible process with faster post-stop loss can mimic B1.
        excess = H - np.log1p(np.expm1(H) * goal / survival)
        rows.append(
            {
                "after": day - STOP,
                "b2_retention_floor": survival,
                "cdr_floor": observed("CDR-SB")["y"][-1] * survival,
                "b1_retention": goal,
                "required_extra_hazard_per_year": excess * YEAR / (day - STOP),
                "extra_log_loss": excess,
                "log_advantage_at_stop": H,
            }
        )
    write("loss_bound", rows, "[INFERRED BOUND]")

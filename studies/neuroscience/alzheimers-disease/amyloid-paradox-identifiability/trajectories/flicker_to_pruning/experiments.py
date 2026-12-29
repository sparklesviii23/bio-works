"""Mechanism controls and transport checks. See METHODS.md for assumptions."""

from dataclasses import replace
from itertools import product

import numpy as np

from fit import BOUND, CLIN, DAYS, REF, fit, read, write
from model import LN2, STOP, YEAR, paired, step


def activity_target():
    y = {
        (r["state"], r["condition"]): float(r["mean"])
        for r in read("activity")
        if r["figure"] == "B4E"
    }
    wt, ko = [y[g, "control"] - y[g, "amyloid"] for g in ("WT", "KO")]
    q = (wt - ko) / (y["WT", "control"] - ko)
    return {
        "wt_loss_pp": wt,
        "ko_loss_pp": ko,
        "excess_pp": wt - ko,
        "fraction_of_wt_loss": 1 - ko / wt,
        "conditional_target": q,
    }


def challenge():
    a = activity_target()
    write("activity_target", [a], BOUND)
    target = a["conditional_target"]
    # Assume the normalized calcium loss equals the unavailable fraction
    # (R+L). The adult reference cut rate is carried through for illustration.
    rows, race = [], []
    for r, h in product([0.002, 0.01, 0.04], [0.25, 1, 6, 24]):
        j = REF[0].j / 24
        cut = j / r
        off = LN2 / h
        lo, hi = 0.0, 100.0
        for _ in range(60):
            mid = (lo + hi) * 0.5
            A, R = step(1.0, 0.0, mid, off, cut, 0.0, 1.0)
            if 1 - A < target:
                lo = mid
            else:
                hi = mid
        for minutes in (0, 1, 5, 15, 30, 60, 70, 80, 120, 240, 360, 1440, 4320):
            A, R = step(1.0, 0.0, hi, off, cut, 0.0, min(minutes, 60) / 60)
            A, R = step(A, R, 0.0, off, cut, 0.0, max(minutes - 60, 0) / 60)
            rows.append(
                {
                    "r0": r,
                    "recovery_half_h": h,
                    "minute": minutes,
                    "on_per_h": hi,
                    "chronic_on_per_h": j + off * r / (1 - r),
                    "A": A,
                    "R": R,
                    "L": 1 - A - R,
                }
            )
        # Equal-time serial tagging race, conditional on entry into R.
        required = cut / (cut + off)
        for mean_h in (0.25, 1, 6, 12, 24, 48, 72):
            q = (1 / (1 + off * mean_h)) ** 3
            race.append(
                {
                    "r0": r,
                    "recovery_half_h": h,
                    "mean_per_step_h": mean_h,
                    "p_required": required,
                    "p_complete_before_recovery": q,
                    "success_fraction_required": required / q,
                    "max_mean_per_step_h": (required ** (-1 / 3) - 1) / off,
                    "fixed_total_limit_h": -np.log(required) / off,
                    "chronic_on_over_challenge": (j + off * r / (1 - r)) / hi,
                }
            )
    write("challenge", rows)
    write("tag_race", race, BOUND)
    first_spell({r["recovery_half_h"]: r["on_per_h"] for r in rows if r["r0"] == REF[0].r0})


def first_spell(challenge_rates):
    """Probability and turnover checks separating prevalence from original membership."""
    rows = []
    q = activity_target()["conditional_target"]
    for half_h in [0.25, 1, 6, 24, 168]:
        c = replace(REF[0], recovery_h=half_h)
        b = LN2 / half_h
        j = c.j / 24
        pending = j / c.r0
        # Both routes compete with recovery. Omitting background gives an upper limit.
        baseline_on = j + b * c.r0 / (1 - c.r0)
        for day in [1, 7, 91, 189, 553]:
            rows.append(
                {
                    "recovery_half_h": half_h,
                    "day": day,
                    "log10_first_spell_survival_upper": -(b + pending) * day * 24 / np.log(10),
                    "untreated_entries_per_survivor_year": (1 - c.r0) * baseline_on * 24 * YEAR,
                    "entry_risk": pending / (pending + b),
                    "hour_acute_to_chronic_on": challenge_rates[half_h] / baseline_on
                    if half_h in challenge_rates
                    else "",
                    "b2_single_hit_population_limit": (1 - np.exp(-2 * c.rate)) / q,
                    "b2_challenge_on_per_h": -np.log1p(-q),
                    "b2_chronic_on_per_h": j,
                }
            )
    write("first_spell", rows, BOUND)


def stages():
    cases, labels = [], []
    # These are hypothetical multipliers. No PET-to-Braak mapping is imposed.
    for ref in REF:
        for name, remaining, autonomous, susceptible in [
            ("preclinical_like", 1.0, 0.2, 0.35),
            ("early", 1.0, 1.0, 1.0),
            ("late_tau_only", 1.0, 7.0, 1.0),
            ("late_depleted", 0.55, 7.0, 0.4),
            ("late_same_mix", 0.55, 1.0, 1.0),
        ]:
            labels.append(name)
            cases.append(
                replace(ref, reserve=remaining, stage_tau=autonomous, stage_input=susceptible)
            )
    d = paired(cases, DAYS)
    _, f = fit(REF, paired(REF, DAYS))
    rows = []
    for i, c in enumerate(cases):
        decline = c.reserve * (1 - c.r0) - d["placebo"]["A"][i, -1]
        rows.append(
            {
                "bridge": c.bridge,
                "scenario": labels[i],
                "reserve": c.reserve,
                "tau_factor": c.stage_tau,
                "input_factor": c.stage_input,
                "placebo_active_loss": decline,
                "active_gap": d["active"][i, -1],
                "fraction_averted": d["active"][i, -1] / decline,
                "cdr_gap": f[CLIN[0]]["beta"][c.bridge - 1] * d["active"][i, -1],
            }
        )
    write("stages", rows)
    group = read("stage_trial")
    tau = read("tau_strata")
    summary = []
    for k, data in [("MCI_minus_mild", group), ("lower_minus_higher_PET", tau)]:
        if data == group:
            pts = [float(r["gap"]) for r in data]
            se = [np.hypot(float(r["se_placebo"]), float(r["se_treated"])) for r in data]
        else:
            pts = [float(r["benefit"]) for r in data]
            se = [(float(r["ci_high"]) - float(r["ci_low"])) / 3.92 for r in data]
        margin = 1.96 * np.hypot(*se)
        delta = pts[0] - pts[1]
        summary.append(
            {
                "comparison": k,
                "difference": delta,
                "working_low": delta - margin,
                "working_high": delta + margin,
            }
        )
    write("stage_contrasts", summary, BOUND)
    # Transfer the MCI effect under two clinical-scale assumptions.
    transfer = []
    row = group[1]
    scale = float(row["placebo"]) / float(group[0]["placebo"])
    for mode in ("constant_points", "constant_fraction"):
        gap = float(group[0]["gap"]) * (1 if mode == "constant_points" else scale)
        transfer.append(
            {"mode": mode, "stage": row["stage"], "from_MCI": gap, "error": gap - float(row["gap"])}
        )
    write("stage_transfer", transfer, BOUND)


def tissue():
    values = {
        (r["id"], r["group"]): float(r["value"])
        for r in read("pruning")
        if r["id"] in ["mature_density", "micro_mature", "astro_mature"]
    }
    ratio = values["mature_density", "dementia"] / values["mature_density", "resilient"]
    rows = []
    j = REF[0].j * YEAR
    for years, marker in product([2, 5, 10, 15, 20, 30], ["micro_mature", "astro_mature"]):
        scale = values[marker, "resilient"] / values[marker, "dementia"]
        for multiplier in [0.8, 1.0, 1.2]:
            # Unknown starting density ratio, common other hazards cancel.
            delta = np.log(multiplier / ratio) / years
            rows.append(
                {
                    "years": years,
                    "assumed_start_ratio": multiplier,
                    "channel": marker,
                    "proxy_R_over_D": scale,
                    "target_D_over_R": ratio,
                    "excess_hazard_y": delta,
                    "implied_D_hazard_y": delta / (1 - scale),
                    "implied_R_hazard_y": scale * delta / (1 - scale),
                    "proxy_if_effective_commitment_differs_B1_B2": multiplier
                    * np.exp(-years * j * (1 - scale)),
                    "predicted_if_only_glia_differs_B3": multiplier,
                    "predicted_if_susceptibility_differs_B3": multiplier
                    * np.exp(-years * j * (1 - scale)),
                    "years_if_D_at_reference": np.log(multiplier / ratio) / (j * (1 - scale)),
                }
            )
    write("resilience", rows, BOUND)
    # Glia-specific perturbation with no change in input. All cases start from usual baseline.
    d = paired([replace(c, relief=0) for c in REF], DAYS, block_glia=0.8)
    write(
        "glial_control",
        [
            {
                "bridge": b,
                "day": day,
                "structural_gap": d["structural"][b - 1, i],
                "active_gap": d["active"][b - 1, i],
            }
            for b in (1, 2, 3)
            for i, day in enumerate(DAYS)
        ],
    )


def readout_control():
    """Equal final benefit, isolate the shapes of the functional and structural terms."""
    rows = []
    for onset in [0.1, 1.5, 6, 12]:
        x = paired([replace(REF[0], onset=onset)], DAYS)
        for term in ("composition", "structural", "active"):
            y = x[term][0]
            for w, gap in zip(DAYS / 7, 0.451 * y / y[-1]):
                rows.append({"onset_months": onset, "term": term, "week": int(w), "gap": gap})
    write("shape_controls", rows)


def fatigue():
    cases = [replace(REF[2], fatigue=m) for m in [0, 0.5, 3, 12, 48]]
    d = paired(cases, DAYS)
    rows = []
    x = paired(cases, [STOP, STOP + 90, STOP + 365])
    for marker in ("injury", "structural"):
        scores, f = fit(cases, d, marker)
        for i, c in enumerate(cases):
            rows.append(
                {
                    "memory_months": c.fatigue,
                    "marker": marker,
                    "score": scores[i],
                    "cdr_6": f["CDR-SB"]["pred"][i, 1],
                    "cdr_18": f["CDR-SB"]["pred"][i, -1],
                    "sv2a_gap_18_pp": 100 * x["structural"][i, 0],
                    "retention_90": x["active"][i, 1] / x["active"][i, 0],
                    "retention_365": x["active"][i, 2] / x["active"][i, 0],
                }
            )
    write("fatigue", rows)

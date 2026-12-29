"""Generate study outputs. All concentrations derived from group changes are illustrative."""

import csv
import json
from dataclasses import asdict
from itertools import product
from statistics import NormalDist

import numpy as np

import model as m

OUT = m.HERE / "results"


def write_table(name, rows):
    with (OUT / name).open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=rows[0], lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def sensitivity_data():
    rows = m.read_rows("supplementary.csv")
    if [int(row["month"]) for row in rows] != m.VISITS.tolist():
        raise ValueError("Check supplementary visit alignment")
    return [
        ("conference", m.DRUG, m.PLACEBO),
        (
            "patent",
            *(
                1 + np.array([float(row[k]) for row in rows]) / 100
                for k in ("treated_percent", "placebo_percent")
            ),
        ),
    ]


def human():
    rows, sensitivity = [], []
    for source, treated, placebo in sensitivity_data():
        for month, t, p in zip(m.VISITS, treated, placebo):
            rows.append(
                {
                    "input": source,
                    "month": month,
                    "treated": t,
                    "placebo": p,
                    "ratio": t / p,
                    "bound_if_inert_vs_baseline": 1 - 1 / t,
                    "bound_if_inert_vs_placebo": 1 - p / t,
                    "b_if_inert_vs_placebo": t / p - 1,
                }
            )
            for eta, recovery, scale in product(
                [0.0, 0.1, 0.5, 0.8], [0.8, 1.0, 1.2], [0.9, 1.0, 1.1]
            ):
                # Here scale*t/p > 1 in every row. The sign of activity - 1
                # is the sign of an affine numerator in the bound fraction.
                r = scale * t / p
                if r <= 1:
                    raise ValueError(
                        "This threshold grid assumes elevated measured total"
                    )
                cut = (
                    "impossible"
                    if r * eta >= recovery
                    else (r - 1) / (r * (1 - eta) + recovery - 1)
                )
                sensitivity.append(
                    {
                        "input": source,
                        "month": month,
                        "eta": eta,
                        "recovery": recovery,
                        "scale": scale,
                        "required_bound_fraction_strict": cut,
                    }
                )
    write_table("thresholds.csv", rows)
    write_table("assay_sensitivity.csv", sensitivity)
    corr = []
    for row in m.read_rows("correlations.csv"):
        n_p, n_t = int(m.PF[1]["n_placebo"]), int(m.PF[1]["n_treated"])
        d = np.arctanh(float(row["placebo_r"])) - np.arctanh(float(row["treated_r"]))
        z = d / np.sqrt(1 / (n_p - 3) + 1 / (n_t - 3))
        corr.append(
            {
                **row,
                "n_placebo_ceiling": n_p,
                "n_treated_ceiling": n_t,
                "fisher_z_ceiling_abs": abs(z),
                "z_using_all_followup_ceiling_abs": abs(d) / np.sqrt(1 / 124 + 1 / 123),
            }
        )
    write_table("association_check.csv", corr)


def flux_check():
    inc = np.diff(np.r_[0, m.PET_CL])
    delta = m.DRUG - m.PLACEBO
    q = np.exp(-6 * m.KP)
    z = np.array([NormalDist().inv_cdf(1 - float(r["p_value"]) / 2) for r in m.PF])
    se = delta / z
    contrast = delta[1] - q * delta[0]
    # Reverse-engineered normal scales, not trial-reported SEs or a formal test.
    worst = abs(se[1] - q * se[0])
    rows = []
    for rate in [0.05, 0.1, 0.25, 0.5, 1.0, 3.0, 10.0, 30.0]:
        u, mat = m.basis(m.VISITS, rate)
        y = delta[0] / mat[0, 0]
        rows.append(
            {
                "rate": rate,
                "yield_fit_at_12": y,
                "held_18_total": u[1] + y * mat[1, 0],
                "observed_18": m.DRUG[1],
                "excess_ratio": mat[1, 0] / mat[0, 0],
            }
        )
    write_table("one_visit_calibration.csv", rows)
    return {
        "pet_cap_CL": m.CAP,
        "decay_per_month": m.KP,
        "pet_fitted_CL": (m.CAP * (1 - np.exp(-m.KP * m.PET_TIME))).tolist(),
        "excess_ratio": delta[1] / delta[0],
        "smooth_lower_ratio": q,
        "uniform_bin_lower_ratio": min(inc[1:] / inc[:-1]),
        "rounded_ratio_range": [
            (delta[1] - 0.01) / (delta[0] + 0.01),
            (delta[1] + 0.01) / (delta[0] - 0.01),
        ],
        "lower_excess_at_18": q * delta[0],
        "difference_from_boundary": contrast,
        "approximate_se": se.tolist(),
        "smallest_approx_se_fixed_pet": worst,
        "max_standardized_miss_fixed_pet": abs(contrast) / worst,
    }


def cases():
    cases = m.examples()
    diagnostics = []
    ts = np.linspace(0, 18, 1801)
    series = []
    for c in cases:
        vals = c.path(ts)
        series.extend(
            dict(case=c.label, month=round(t, 3), **{k: v[j] for k, v in vals.items()})
            for j, t in enumerate(ts)
            if j % 10 == 0
        )
    write_table("pf_trajectories.csv", series)
    for (source, treated, placebo), alpha, rate, release in product(
        sensitivity_data(),
        [0.5, 2 / 3, 1.0],
        [0.1, 0.25, 0.5, 1.0, 3.0, 10.0, 30.0],
        [True, False],
    ):
        c = m.calibrate(
            "release" if release else "no PF release",
            4,
            release,
            rate=rate,
            alpha=alpha,
            treated=treated,
            placebo=placebo,
        )
        diagnostics.append(
            dict(
                input=source,
                alpha=alpha,
                rate=rate,
                **asdict(c),
                share_surface=c.g / c.k,
                admissible=bool(c.admissible),
            )
        )
    write_table("calibration_grid.csv", diagnostics)
    a, b, d = [c.path(ts) for c in cases]
    return {
        "examples": [asdict(c) for c in cases],
        "identical_total_max_gap": max(abs(a["total"] - b["total"])),
        "max_release_vs_no_release_gap": max(abs(b["total"] - d["total"])),
        "fits_both_visits_max_error": max(
            np.max(abs(c.path(m.VISITS)["total"] - m.DRUG)) for c in cases
        ),
        "admissible_by_input_and_model": {
            f"{src} / {label}": sum(
                x["admissible"]
                for x in diagnostics
                if x["input"] == src and x["label"] == label
            )
            for src, label in product(
                ["conference", "patent"], ["release", "no PF release"]
            )
        },
    }


def pulse_checks():
    lag_grid, series = [], []
    t = np.linspace(0, 18, 18001)
    for a, lag in product([0.0, 2.0, 3.0], [0.03, 0.3, 1.0]):
        x = m.oligomers(t, a, lag=lag)
        for key, vals in x.items():
            j = np.argmax(vals)
            lag_grid.append(
                {
                    "amplitude": a,
                    "lag_months": lag,
                    "signal": key,
                    "maximum": vals[j],
                    "peak_month": t[j],
                    "above_baseline_months_estimate": 0.001 * np.sum(vals > 1),
                    "month_1": vals[1000],
                    "month_12": vals[12000],
                    "month_18": vals[-1],
                }
            )
        if lag == 0.3:
            series.extend(
                dict(
                    amplitude=a, month=round(t[j], 3), **{k: v[j] for k, v in x.items()}
                )
                for j in range(0, 2001, 10)
            )
    write_table("hidden_assembly.csv", lag_grid)
    write_table("early_paths.csv", series)
    rates = []
    for duration, off in product([0.5, 2.0], [0.05, 1.0, 10.0, 100.0, 10000.0]):
        free, activity = m.finite_pulse([duration], off, duration=duration)
        eq, harm = m.pulse(duration, duration=duration)
        rates.append(
            {
                "duration": duration,
                "off_per_lifetime": off,
                "free_at_end": free[0],
                "activity_at_end": activity[0],
                "equilibrium_free": eq,
                "equilibrium_activity": harm,
            }
        )
    write_table("finite_rates.csv", rates)
    monomers = []
    for b, c, frac, independent in product(
        [1.0, 4.0], [0.0, 0.01, 0.1, 1.0], [0.1, 0.5], [0.0, 0.8]
    ):
        x, s = m.monomer_ratio(b, c, frac, 2.0, independent)
        monomers.append(
            {
                "b": b,
                "bound_loss_ratio": c,
                "converted": frac,
                "independent": independent,
                "free_monomer": x,
                "total_monomer": x * (1 + b),
                "assembly_source": s,
            }
        )
    write_table("monomer.csv", monomers)
    return {
        "free_crossing": m.min_duration(2, 0.2, 3),
        "activity_crossing": m.min_duration(2, 0.2, 3, 0.1),
        "free_at_end": m.pulse(2)[0],
        "activity_at_end": m.pulse(2)[1],
    }


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    human()
    output = {
        "flux": flux_check(),
        "calibration": cases(),
        "rectangular_pulse": pulse_checks(),
    }
    report = json.dumps(output, indent=2, allow_nan=False)
    (OUT / "summary.json").write_text(report + "\n", encoding="utf-8")
    print(report)

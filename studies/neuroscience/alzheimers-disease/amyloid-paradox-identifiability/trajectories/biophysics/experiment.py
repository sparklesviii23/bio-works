"""Generate reproducible visit comparisons, sensitivity tables and offline lab."""

import csv
import json
from dataclasses import asdict, replace
from itertools import product
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

import challenges
import clearance
import kinetics as k
import pathways as p

BASE = Path(__file__).resolve().parent
OUT = BASE / "results"
ACCESS = (0.03, 0.1, 0.3, 1, 3)
SOURCES = ("replay", "early", "late", "common")
MODES = ("stock", "events", "soluble")
PK_VARIANTS = {"fit": None, "slow": 3.0, "bulk": np.log(2) / 1.2}
STEPS = 24


def grid():
    for target, assay in k.TARGETS.items():
        for access, source in product(ACCESS, SOURCES if assay.pf else ("common",)):
            yield k.Case(target, access, source)
        c = k.Case(target, source="common")
        for load in [1e3, 1e5, 1e6]:
            yield replace(c, load=load)
        for rate in [0.01, 0.1, 10.0]:
            yield replace(c, on_scale=rate)
        for rate, ratio in product([0.05, 0.25, k.KF, 0.076 * 24], [0.1, 1.0, 3.0]):
            if rate != k.KF or ratio != 1.0:
                yield replace(c, clearance=rate, ratio=ratio)


def write_csv(name, rows):
    with (OUT / name).open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)


def measured(t, x):
    return np.round(p.sample(t, x), 9).tolist()


def pkcheck(pk):
    t = pk["days"]
    i = np.searchsorted(t, k.DAY6)
    window = slice(np.searchsorted(t, 84.0), np.searchsorted(t, 98.0) + 1)
    return {
        "half_days": pk["half"],
        "gain": pk["gain"],
        "serum_csf": k.phase1(pk["half"], pk["gain"]).tolist(),
        "serum_auc_7": np.trapezoid(pk["serum"][window], t[window]) * 24,
        "mean_csf_nm": np.trapezoid(pk["csf"][: i + 1], t[: i + 1]) / k.DAY6,
        "peak_csf_nm": pk["csf"][: i + 1].max(),
        "spent_at_or_above_2nm": np.mean(pk["csf"][1 : i + 1] >= 2.0),
        "first_cycle_nm": pk["csf"][: 14 * STEPS + 1].max(),
    }


def run():
    OUT.mkdir(exist_ok=True)
    cases = list(grid())
    report = {
        "pk": {},
        "reference": {},
        "threshold": {},
        "clearance": {},
        "coupled": {},
    }
    ui = {
        "week": p.column("week").tolist(),
        "gap": p.GAP.tolist(),
        "lo": p.LOW.tolist(),
        "hi": p.HIGH.tolist(),
        "pk": {},
        "pathways": {},
        "tau": {},
    }
    screen, tau_rows, visits, bio, fee, timing = [], [], [], [], [], []

    def record(label, q):
        stats = p.summarize(t, q)
        report["reference"][label] = stats
        cap = p.sample(t, p.budget(t, q))
        share = stats["fraction79"]
        rev = p.sample(t, q)
        alt = p.sample(t, p.budget(t, q, p.column("alt_p")))
        for m, row in enumerate(p.DATA):
            visits.append(
                {
                    "model": label,
                    "week": row["week"],
                    "gap": p.GAP[m],
                    "low": p.LOW[m],
                    "high": p.HIGH[m],
                    "full_capacity": cap[m],
                    "scaled_to_79": share * cap[m]
                    if share is not None and share <= 1
                    else None,
                    "reversible_scaled_to_79": p.GAP[-1] * rev[m] / rev[-1]
                    if rev[-1] > 0
                    else None,
                    "alt_gap": row["alt_gap"],
                    "alt_capacity": alt[m],
                }
            )

    for variant, half in PK_VARIANTS.items():
        pk = k.exposure(steps=STEPS, half=half)
        t = pk["days"]
        i = k.DAY6 * STEPS
        report["pk"][variant] = pkcheck(pk)
        # Reuse the same CNS exposure proxy for the plaque and attachment scenarios.
        # Neither counterfactual is a second sink in the soluble mass balance.
        plate = clearance.simulate(t, pk["csf"])
        ui["pk"][variant] = {
            "csf": pk["csf"][: i + 1 : STEPS].round(5).tolist(),
            "micro": measured(t, plate["micro"]),
            "aria": measured(t, plate["aria"]),
            "pet": measured(t, plate["pet"]),
        }
        if variant == "fit":
            report["threshold"] = p.gross_rate_bound(t)
            report["timing_limits"] = challenges.within_visit_bounds()
            report["clearance"] = {
                "cap": plate["cap"],
                "rate": plate["rate"],
                "rmse": plate["rmse"],
                "at27_micro": plate["micro"][i],
                "at27_aria": plate["aria"][i],
                "aria_points_per_active_case": p.GAP[1] / plate["aria"][i],
                "micro_points_per_unit": p.GAP[1] / plate["micro"][i],
            }
            for activation, recovery in product([0.0, 3.0, 14.0], [7.0, 28.0, 90.0]):
                result = clearance.simulate(t, pk["csf"], activation, recovery)
                fee.append(
                    {
                        "activation_days": activation,
                        "recovery_days": recovery,
                        "rmse": result["rmse"],
                        "micro27": result["micro"][i],
                        "aria27": result["aria"][i],
                        "micro_peak": result["micro"].max(),
                        "peak_day": t[np.argmax(result["micro"])],
                        "penalty_half_point_per_unit": 0.5 * result["micro"][i],
                        "penalty_one_point_per_active_case": result["aria"][i],
                    }
                )
        y = k.binding(pk, cases)
        tau_ref = p.tau(t)
        for j, c in enumerate(cases):
            f, b, u, d = (
                y[key][:, j] for key in ["free", "bound", "untreated", "drug"]
            )
            capture = b / (f + b)
            is_reference = c == k.Case(
                c.target, source="replay" if k.TARGETS[c.target].pf else "common"
            )
            capset = []
            for rho in [0.0, 0.3, 0.5, 1.0]:
                q = p.direct(t, f, b, u, rho)
                metrics = p.summarize(t, q)
                screen.append(
                    dict(
                        pk=variant,
                        **asdict(c),
                        residual=rho,
                        kd_nm=k.TARGETS[c.target].kd,
                        sites_nm=y["sites"][j],
                        mean_site_nm=np.trapezoid(d[: i + 1], t[: i + 1]) / k.DAY6,
                        mean_bound_fraction=np.trapezoid(capture[: i + 1], t[: i + 1])
                        / k.DAY6,
                        free27_vs_placebo=f[i] / u[i],
                        total53=(f + b)[371 * STEPS],
                        total79=f[-1] + b[-1],
                        **metrics,
                    )
                )
                if variant == "fit" and is_reference and rho == 0:
                    record(c.target, q)
                if rho in (0.0, 1.0):
                    capset.append(measured(t, p.budget(t, q)))
            if c == k.Case(c.target, c.access, c.source):
                key = f"{variant}|{c.target}|{c.access}|{c.source}"
                ui["pathways"][key] = {
                    "caps": capset,
                    "bound": screen[-1]["mean_bound_fraction"],
                    "free": f[i] / u[i],
                    "nm": screen[-1]["mean_site_nm"],
                }
            if is_reference and variant == "fit":
                for lag in (0.0, p.RECOVERY, 14.0, 28.0, 90.0):
                    timing.append(
                        dict(
                            model=c.target,
                            response_days=lag,
                            **p.summarize(t, p.direct(t, f, b, u, lag=lag)),
                        )
                    )
                if k.TARGETS[c.target].pf:
                    # Solve for residual activity beyond which even f=1 misses the mean.
                    report["threshold"][c.target + "_max_residual"] = (
                        capset[0][1] - p.GAP[1]
                    ) / (capset[0][1] - capset[1][1])
                    for day in [
                        1,
                        7,
                        14,
                        28,
                        30,
                        56,
                        84,
                        85,
                        91,
                        98,
                        126,
                        168,
                        182,
                        189,
                        273,
                        371,
                        455,
                        553,
                    ]:
                        m = day * STEPS
                        bio.append(
                            {
                                "target": c.target,
                                "day": day,
                                "serum_ug_ml": pk["serum"][m],
                                "csf_nm": pk["csf"][m],
                                "site_nm": d[m],
                                "free_over_placebo": f[m] / u[m],
                                "bound_over_placebo": b[m] / u[m],
                                "bound_fraction": capture[m],
                                "total_over_baseline": f[m] + b[m],
                                "treated_free_pg_ml": f[m] * 0.110,
                                "tau_stock_relief": tau_ref[m],
                                "pet_cl": plate["pet"][m],
                                "micro": plate["micro"][m],
                                "active_aria": plate["aria"][m],
                            }
                        )
        for access, ic50 in product(ACCESS, [2.3, 8.2, 30]):
            for hill in (0.5, 1.0, 2.0):
                q = p.attachment(t, pk["csf"] * access, ic50, hill)
                timing.append(
                    dict(
                        model=f"spine-{variant}-{access}-IC{ic50}-h{hill}",
                        response_days=p.RECOVERY,
                        **p.summarize(t, q),
                    )
                )
                if hill == 1:
                    cap = measured(t, p.budget(t, q))
                    ui["pathways"][f"{variant}|spine{ic50}|{access}|common"] = {
                        "caps": [cap, cap],
                        "bound": None,
                        "free": None,
                        "nm": report["pk"][variant]["mean_csf_nm"] * access,
                    }
                    if access == 1 and variant == "fit":
                        record(f"attachment_{ic50}", q)
        if variant == "fit":
            for frac in [1.0, 0.5]:

                def diff(mult, t=t, pk=pk, frac=frac, i=i):
                    q = p.attachment(t, pk["csf"] * mult)
                    return frac * p.budget(t, q)[i] - p.GAP[1]

                mult = brentq(diff, 0.0, 1e3)
                report["threshold"][f"spine_exposure_multiple_f{frac}"] = mult
                report["threshold"][f"spine_ic50_nm_f{frac}"] = 8.2 / mult
            inputs = {"instant": None, "plaque": plate["pet"] / plate["cap"]}
            for target in ["small", "large"]:
                ix = cases.index(k.Case(target))
                inputs[target] = 1 - y["free"][:, ix] / y["untreated"][:, ix]
            report["crosscheck"] = challenges.crosscheck(t, inputs)
            for label, signal in inputs.items():
                for mode in MODES:
                    for delay in [0.0, 10.0, 28.0, 10 / 0.3 + 28.0, 50 / 0.3 + 28.0]:
                        for growth in (
                            [0.08, 0.14, 0.22] if mode != "soluble" else [0.14]
                        ):
                            q = p.tau(t, signal, mode, growth, delay)
                            ui["tau"][f"{label}|{mode}|{growth}|{round(delay)}"] = (
                                measured(t, p.budget(t, q))
                            )
                            if growth == 0.14 and delay in [0.0, 28.0]:
                                record(f"tau_{label}_{mode}_{int(delay)}", q)
            # Stress test delays independent of which cargo actually transports.
            for length in (0.0, 10.0, 50.0, 100.0):
                for v, lag, growth, mode in product(
                    ([0.2, 0.3, 0.4] if length else [0.3]),
                    (0.0, 10.0, 28.0),
                    (0.08, 0.14, 0.22),
                    ("stock", "events"),
                ):
                    delay = length / v + lag
                    q = p.tau(t, mechanism=mode, growth=growth, delay=delay)
                    tau_rows.append(
                        dict(
                            length_mm=length,
                            speed_mm_d=v,
                            cellular_d=lag,
                            delay_d=delay,
                            rate_y=growth,
                            mechanism=mode,
                            **p.summarize(t, q),
                        )
                    )
            # The same upstream small-PF signal can drive either pathway.
            # Simultaneously solve for nonnegative shares at the two point targets.
            for mode in MODES:
                for lag in [0.0, 28.0]:
                    a = p.sample(
                        t, p.budget(t, p.smooth(inputs["small"], t[1], p.RECOVERY))
                    )
                    b = p.sample(
                        t, p.budget(t, p.tau(t, inputs["small"], mode, delay=lag))
                    )
                    X = np.column_stack([a, b])
                    weights = np.linalg.solve(X[[1, -1]], p.GAP[[1, -1]])
                    report["coupled"][f"{mode}_{int(lag)}"] = {
                        "direct": weights[0],
                        "tau": weights[1],
                        "within_budget": bool(min(weights) >= 0 and sum(weights) <= 1),
                        "contrasts": (X @ weights).tolist(),
                    }
        del y
    write_csv("access.csv", challenges.access_thresholds())
    for name, rows in [
        ("binding.csv", screen),
        ("tau.csv", tau_rows),
        ("visits.csv", visits),
        ("predictions.csv", bio),
        ("clearance.csv", fee),
        ("response.csv", timing),
    ]:
        write_csv(name, rows)
    report["n_binding_rows"] = len(screen)
    report["n_tau_rows"] = len(tau_rows)
    (OUT / "summary.json").write_text(
        json.dumps(report, indent=2, allow_nan=False) + "\n"
    )
    template = BASE / "template.html"
    if template.exists():
        (BASE / "lab.html").write_text(
            template.read_text().replace(
                "/*DATA*/", json.dumps(ui, separators=(",", ":"), allow_nan=False)
            )
        )
    return report


if __name__ == "__main__":
    result = run()
    print("Week 27 CDR-SB capacities under the unit-share assumption")
    for name, stats in result["reference"].items():
        print(f"{name:30s} {stats['cap27']:.5f}")

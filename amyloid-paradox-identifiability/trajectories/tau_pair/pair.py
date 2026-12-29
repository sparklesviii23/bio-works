"""Cross-isoform and virtual intervention tests of a basal gate and a transient trigger."""

import csv
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "tau_sites"))
import candidates as sites

sim = sites.sim
OUT = HERE / "results"
T = sites.T
REF = "1N4R"
FORMS = ("0N3R", "1N3R", "2N3R", "0N4R", "2N4R", "1N4R")
GROUPS = FORMS + ("WT",)
PROFILES = {
    "joint": ("pulse", "Ser262"),
    "Ser262 only": ("primed", "Ser262"),
    "Y29 only": ("pulse", "constant"),
    "other tau": ("primed", "constant"),
    "joint with location": ("pulse", "Ser262/location"),
    "location only": ("primed", "location"),
}


def read(name):
    with (HERE / name).open() as f:
        return list(csv.DictReader(f))


def save(name, rows):
    OUT.mkdir(exist_ok=True)
    with (OUT / name).open("w") as f:
        writer = csv.DictWriter(f, fieldnames=rows[0], lineterminator="\n")
        writer.writeheader()
        for row in rows:
            writer.writerow(
                {
                    k: f"{v:.10g}" if isinstance(v, (float, np.floating)) else v
                    for k, v in row.items()
                }
            )
    return rows


DATA = read("human.csv")
MARKER = {
    r["group"]: float(r["fold"])
    for r in sites.read("../tau_state/buchholz.csv")
    if r["readout"] == "pS262"
}
SEMARKER = {
    r["group"]: float(r["se"])
    for r in sites.read("../tau_state/buchholz.csv")
    if r["readout"] == "pS262"
}
AXON = {r["form"]: float(r["value"]) for r in DATA if r["panel"] == "B3B"}
ACT = {
    (r["figure"], r["state"], r["condition"]): (float(r["mean"]), float(r["sem"]))
    for r in sites.read("../human_factorial/neurons.csv")
    if r["figure"] in ("B4E", "B5BC")
}


def values(group, fig="B5BC"):
    ctrl, sec = ACT[fig, group, "control"]
    amy, sea = ACT[fig, group, "amyloid"]
    return ctrl, amy, sec, sea


def loss(group):
    c, a, _, _ = values(group)
    return c - a


G = loss("KO_GFP")
H = {i: values(i)[0] - G for i in GROUPS}
Q = {i: (loss(i) - G) / H[i] for i in GROUPS}


def gate(group, rule="Ser262"):
    if rule == "constant":
        return 1.0
    s = MARKER[group] / MARKER[REF]
    if rule == "Ser262":
        return s
    loc = AXON[REF] / AXON[group]
    return s * loc if rule == "Ser262/location" else loc


def response(k, mode="pulse", decay=5, recovery=120, t=T):
    if mode == "pulse":
        return sim.recovering(t, decay, k, recovery)
    if mode != "primed":
        raise ValueError(mode)
    total = k + sim.LN2 / recovery
    return -np.expm1(-total * t) * k / total


def invert(q, mode="pulse", decay=5, recovery=120, t=T):
    if q == 0:
        return 0.0
    if not 0 < q < 1:
        raise ValueError(q)

    def score(k):
        return response(k, mode, decay, recovery, t) - q

    hi = 1.0
    while score(hi) < 0 and hi < 1e6:
        hi *= 2
    return brentq(score, 0.0, hi)


def prediction(i, model, how="fraction", decay=5, recovery=120, t=T):
    mode, rule = PROFILES[model]
    k = invert(Q[REF], mode, decay, recovery, t)
    s = gate(i, rule)
    if how == "fraction":
        f = s * response(k, mode, decay, recovery, t)
    elif how == "rate":
        f = response(s * k, mode, decay, recovery, t)
    else:
        raise ValueError(how)
    return G + H[i] * f


def anchor():
    rows = []
    for group in GROUPS:
        for model, (_, rule) in PROFILES.items():
            if "location" in rule and group == "WT":
                continue
            for how in ("fraction", "rate"):
                pred = prediction(group, model, how)
                rows.append(
                    {
                        "group": group,
                        "model": model,
                        "gate_placement": how,
                        "relative_S262": MARKER[group],
                        "axonal_center": AXON.get(group, "NA"),
                        "risk_weight": gate(group, rule),
                        "observed_pp": loss(group),
                        "predicted_pp": pred,
                        "error_pp": pred - loss(group),
                        "observed_fraction": Q[group],
                    }
                )
    return save("anchor.csv", rows)


def validate():
    # One free end fraction per fit. Under the separable gate the two input histories
    # cover the same end fractions. Recompute the rate for each history explicitly.
    rows = []
    summary = []
    for model, (mode, rule) in PROFILES.items():
        errors = []
        for test in FORMS:
            train = [i for i in FORMS if i != test]
            x = np.array([H[i] * gate(i, rule) for i in train])
            y = np.array([loss(i) - G for i in train])
            slope = np.clip((x @ y) / (x @ x), 0, 1 - 1e-8)
            k = invert(slope, mode)
            pred = G + H[test] * gate(test, rule) * response(k, mode)
            errors.append(pred - loss(test))
            rows.append(
                {
                    "model": model,
                    "omitted": test,
                    "fitted_fraction": slope,
                    "rate": k,
                    "predicted_pp": pred,
                    "observed_pp": loss(test),
                    "error_pp": errors[-1],
                }
            )
        differences = np.array(
            [prediction(i, model) - loss(i) for i in FORMS if i != REF]
        )
        summary.append(
            {
                "model": model,
                "holdout_RMSE_pp": np.sqrt(np.mean(np.square(errors))),
                "holdout_MAE_pp": np.mean(np.abs(errors)),
                "anchor_other5_RMSE_pp": np.sqrt(np.mean(differences**2)),
            }
        )
    save("validation.csv", summary)
    return save("holdout.csv", rows)


def sensitivity():
    rows = []
    for endpoint in (60, 80):
        for d in (2, 5, 10, 20):
            for recovery in (30, 60, 120, 240):
                for i in ("2N4R", "WT"):
                    for how in ("fraction", "rate"):
                        for model in (
                            ["joint", "joint with location"]
                            if i == "2N4R"
                            else ["joint"]
                        ):
                            pred = prediction(i, model, how, d, recovery, endpoint)
                            rows.append(
                                {
                                    "endpoint": endpoint,
                                    "decay": d,
                                    "recovery": recovery,
                                    "group": i,
                                    "model": model,
                                    "gate_placement": how,
                                    "predicted_pp": pred,
                                    "error_pp": pred - loss(i),
                                }
                            )
    return save("sensitivity.csv", rows)


def summary_uncertainty():
    rows = []
    for other in ("2N4R", "WT"):
        a, b, ea, eb = values(REF)
        c, d, ec, ed = values(other)
        g, h, eg, eh = values("KO_GFP")
        x = np.array([a, b, c, d, g, h, MARKER[REF], MARKER[other]])
        se = np.array([ea, eb, ec, ed, eg, eh, SEMARKER[REF], SEMARKER[other]])
        for rule in ["Ser262", "Ser262/location"] if other == "2N4R" else ["Ser262"]:
            location = AXON[REF] / AXON[other] if "location" in rule else 1

            def gap(data, location=location):
                a, b, c, d, g, h, u, v = data
                back = g - h
                return (
                    back
                    + (c - back) * (a - b - back) / (a - back) * v / u * location
                    - (c - d)
                )

            eps = 1.0e-5
            gradient = np.array(
                [(gap(x + y) - gap(x - y)) / (2 * eps) for y in np.eye(8) * eps]
            )
            for rho in (-0.5, 0, 0.5):
                cov = np.diag(se**2)
                for j in (0, 2, 4):
                    cov[j, j + 1] = cov[j + 1, j] = rho * se[j] * se[j + 1]
                err = np.sqrt(gradient @ cov @ gradient)
                rows.append(
                    {
                        "group": other,
                        "rule": rule,
                        "correlation": rho,
                        "error_pp": gap(x),
                        "approximate_SE_pp": err,
                        "error_over_SE": gap(x) / err,
                    }
                )
    return save("uncertainty.csv", rows)


def required_trigger():
    rows = []
    # Invert the response at fixed basal signal. Negative excess means cannot define
    # a positive injurious rate. Also ask how weak the response has to be to
    # produce a loss of only 1, 2, 4 or 8 pp above the tau-free background.
    for i in GROUPS:
        for rule in ["Ser262", "Ser262/location"] if i in FORMS else ["Ser262"]:
            s = gate(i, rule)
            for target in ["observed", 1, 2, 4, 8]:
                extra = loss(i) - G if target == "observed" else target
                for how in ("rate", "fraction"):
                    q = extra / H[i]
                    if how == "fraction":
                        q = q / s
                    feasible = 0 <= q < 1
                    gain = (
                        invert(q) / invert(Q[REF]) / (s if how == "rate" else 1)
                        if feasible
                        else "out of range"
                    )
                    rows.append(
                        {
                            "group": i,
                            "gate": rule,
                            "placement": how,
                            "target": target,
                            "target_above_GFP_pp": extra,
                            "relative_effective_trigger": gain,
                            "feasible": int(feasible),
                        }
                    )
    return save("trigger_requirements.csv", rows)


def rate_shape():
    # A steeper gate can accommodate one outlier. Compare against a WT transfer
    # check without using WT as a single-isoform training example.
    rows = []
    for power in (0, 1, 2, 4, 6, 8, 12, 20):
        errors = []
        preds = {}
        for i in GROUPS:
            pred = G + H[i] * Q[REF] * gate(i) ** power
            preds[i] = pred
            if i in FORMS and i != REF:
                errors.append(pred - loss(i))
        rows.append(
            {
                "power": power,
                "WT_pp": preds["WT"],
                "twoN4R_pp": preds["2N4R"],
                "other5_RMSE_pp": np.sqrt(np.mean(np.square(errors))),
            }
        )
    return save("threshold.csv", rows)


def observables():
    rows = []
    for fig, groups in [("B4E", ("WT", "KO")), ("B5BC", (REF, "KO_GFP"))]:
        for group in groups:
            c, a, sec, sea = values(group, fig)
            for label in ("active_pct", "peaks_min", "peak_height"):
                if label == "active_pct":
                    y, z, ey, ez = c, a, sec, sea
                else:
                    vals = [
                        r
                        for r in DATA
                        if r["measurement"] == label and r["form"] == group
                    ]
                    (y, ey), (z, ez) = [
                        (float(v["value"]), float(v["sem"])) for v in vals
                    ]
                rows.append(
                    {
                        "experiment": fig,
                        "form": group,
                        "measure": label,
                        "control": y,
                        "amyloid": z,
                        "change": z - y,
                        "change_se_if_independent": np.hypot(ey, ez),
                        "percent_change": 100 * (z / y - 1),
                    }
                )
    return save("phenotype.csv", rows)


def dynamic_tests():
    # Calibrate each model once for each endpoint in the WT/KO experiment.
    # An interruption erases excess trigger drive going forward, but the
    # already-disturbed fraction continues to recover at its original rate.
    rows = []
    for t in (60, 80):
        for d in (2, 5, 10, 20):
            for r in (30, 60, 120, 240):
                k = invert(sites.Q, "pulse", d, r, t)
                ks = invert(sites.Q, "primed", d, r, t)
                for m in (0, 1, 2, 5, 10, 15, 20, 30, 45, 60):
                    early = response(k, "pulse", d, r, m)
                    remaining = early * np.exp2(-(t - m) / r)
                    rescue = sites.H * (sites.Q - remaining)
                    rows.append(
                        {
                            "readout": t,
                            "decay": d,
                            "recovery": r,
                            "minute": m,
                            "pulse_rate": k,
                            "pulse_now_pp": sites.H * early,
                            "basal_only_now_pp": sites.H
                            * response(ks, "primed", d, r, m),
                            "trigger_interruption_rescue_pp": rescue,
                            "reference": int(d == 5 and r == 120 and t == 60),
                        }
                    )
    return save("interruption.csv", rows)


def factorial():
    # Factor 1 changes basal susceptibility prior to exposure. Factor 2 reduces
    # effective evoked pulse input for the entire exposure. The measured WT/KO
    # contrast sets the ceiling. None of the four site arms are human trial arms.
    rows = []
    contrasts = []
    for t in (60, 80):
        for d in (2, 5, 10, 20):
            for r in (30, 60, 120, 240):
                k = invert(sites.Q, "pulse", d, r, t)
                for reduction in (0.5, 0.8, 1.0):
                    intermediate = response(k * (1 - reduction), "pulse", d, r, t)
                    for model in (
                        "joint",
                        "Ser262 only",
                        "Y29 only",
                        "other tau",
                        "half parallel",
                        "joint rate",
                    ):
                        loss_map = {}
                        pars = {
                            "readout": t,
                            "decay": d,
                            "recovery": r,
                            "reduction": reduction,
                            "model": model,
                        }
                        for s, y in ((0, 0), (1, 0), (0, 1), (1, 1)):
                            factor = 1 - reduction * s
                            pulse = intermediate if y else sites.Q
                            if model == "joint rate":
                                frac = response(
                                    k * factor * (1 - reduction * y), "pulse", d, r, t
                                )
                            else:
                                frac = {
                                    "joint": factor * pulse,
                                    "Ser262 only": factor * sites.Q,
                                    "Y29 only": pulse,
                                    "other tau": sites.Q,
                                    "half parallel": 0.5 * (factor * sites.Q + pulse),
                                }[model]
                            loss_map[s, y] = loss_pp = sites.H * frac
                            rows.append(
                                dict(
                                    **pars,
                                    reduce_basal=s,
                                    reduce_pulse=y,
                                    excess_loss_pp=loss_pp,
                                    active_pct=sites.H - loss_pp,
                                    rescue_pp=sites.V["excess"] - loss_pp,
                                )
                            )
                        no, s_only, y_only, both = loss_map.values()
                        contrasts.append(
                            dict(
                                **pars,
                                rescue_S=no - s_only,
                                rescue_Y=no - y_only,
                                rescue_both=no - both,
                                overlap_pp=no - s_only - y_only + both,
                            )
                        )
    save("interaction.csv", contrasts)
    return save("factorial.csv", rows)


def trigger_grid():
    # Invert the effective rate for each shape, with the same shape across forms.
    rows = []
    for t in (60, 80):
        for d in (2, 5, 10, 20):
            for r in (30, 60, 120, 240):
                k0 = invert(Q[REF], "pulse", d, r, t)
                for limit in (1, 2, 4, 8):
                    small = invert(limit / H["2N4R"], "pulse", d, r, t)
                    kwt = invert(Q["WT"], "pulse", d, r, t)
                    rows.append(
                        {
                            "endpoint": t,
                            "decay": d,
                            "recovery": r,
                            "limit_pp": limit,
                            "ref_rate": k0,
                            "WT_relative": kwt / k0 / gate("WT"),
                            "twoN4R_max_relative": small / k0 / gate("2N4R"),
                            "twoN4R_location_max_relative": small
                            / k0
                            / gate("2N4R", "Ser262/location"),
                        }
                    )
    return save("trigger_grid.csv", rows)


def direct_contrasts():
    # Allow for alternative background conventions and covariances.
    rows = []
    for group in ("2N4R", "WT"):
        c, a, sec, sea = values(group)
        ca, aa, s1, s2 = values(REF)
        for back in (G, 0.0, sites.V["KO_loss"]):
            base = (ca - aa - back) / (ca - back)
            expected = back + (c - back) * base * gate(group)
            for rho in (-0.5, 0, 0.5):
                se = np.sqrt(
                    sec**2 + sea**2 + s1**2 + s2**2 - 2 * rho * (sec * sea + s1 * s2)
                )
                rows.append(
                    {
                        "group": group,
                        "background": back,
                        "rho": rho,
                        "predicted_pp": expected,
                        "observed_pp": c - a,
                        "raw_difference_pp": ca - aa - c + a,
                        "approx_raw_difference_SE": se,
                    }
                )
    return save("contrasts.csv", rows)


def curve():
    rows = []
    i = "2N4R"
    rates = {
        (d, r): invert(Q[REF], "pulse", d, r, T)
        for d in (2, 5, 10, 20)
        for r in (30, 60, 120, 240)
    }
    for mode in ("Ser262", "Ser262/location"):
        for ratio in np.linspace(0, 1.5, 151):
            predictions = []
            for d in (2, 5, 10, 20):
                for r in (30, 60, 120, 240):
                    rate = rates[d, r] * gate(i, mode) * ratio
                    pred = G + H[i] * response(rate, "pulse", d, r, T)
                    predictions.append(pred)
                    if d == 5 and r == 120:
                        example = pred
            rows.append(
                {
                    "rule": mode,
                    "relative_trigger": ratio,
                    "reference_loss_pp": example,
                    "min_loss_pp": min(predictions),
                    "max_loss_pp": max(predictions),
                }
            )
    return save("trigger_curve.csv", rows)


def main():
    save(
        "target.csv",
        [
            {
                **sites.V,
                "gfp_background": G,
                "oneN4R_excess": loss(REF) - G,
                "oneN4R_fraction": Q[REF],
                "wt5_fraction": Q["WT"],
            }
        ],
    )
    for fn in (
        anchor,
        validate,
        sensitivity,
        summary_uncertainty,
        required_trigger,
        rate_shape,
        observables,
        dynamic_tests,
        factorial,
        trigger_grid,
        direct_contrasts,
        curve,
    ):
        print(fn.__name__, len(fn()))


if __name__ == "__main__":
    main()

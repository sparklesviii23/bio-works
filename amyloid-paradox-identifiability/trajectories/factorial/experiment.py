"""Numerical perturbation study, stress tests and precision calculations."""

import json
from dataclasses import replace

import numpy as np
from scipy.special import ndtr, ndtri

from model import ARMS, OUT, OUTCOMES, VISITS, Brain, Design, four, p, sample, save

W = (0.0, 0.5, 1.0)
Z = ndtri(0.975)
DRAWS = 50000
SEED = 27609


def implied_sd(width, n0, n1):
    return width / (2 * Z) / np.sqrt(1 / n0 + 1 / n1)


# Trial-derived *effective* variation. Not raw within-person or assay SD.
SD_NG = implied_sd(128.258 - 51.061, 97, 104)
SD_NG_12 = implied_sd(89.414 - 37.118, 127, 130)
SD_SV = 8.5
SD_CDR = {
    int(t): implied_sd(float(r["high"]) - float(r["low"]), int(r["n_p"]), int(r["n_t"]))
    for t, r in zip(p.VISITS, p.DATA, strict=True)
}


def summary(b, w, day, values, key):
    vals = sample(values, key, day * b.steps)
    before, after, interaction = four(vals)
    return {
        "day": day,
        "w": w,
        "readout": key,
        **dict(zip(ARMS, vals, strict=True)),
        "amyloid_added_alone": before,
        "amyloid_added_on_tau": after,
        "lost_benefit": interaction,
        "retained": after / before if abs(before) > 1e-10 else "",
    }


def mechanisms(b):
    ref = Design()
    scenarios = {
        "base": ref,
        "pulse": replace(ref, schedule="pulse"),
        "start_day84": replace(ref, schedule="late"),
        "matched": replace(ref, pathway="matched"),
        "soluble": replace(ref, pathway="soluble"),
        "fixed_tau": replace(ref, overlap="clamp"),
        "ineffective": replace(ref, efficacy=0),
        "slow_onset": replace(ref, half=42),
        "reduced_access": replace(ref, combo_access=0.25),
        "ceiling": replace(ref, ceiling=0.40),
        "shared_downstream": replace(ref, pathway="matched", interference=1),
    }
    out = []
    states = []
    for name, d in scenarios.items():
        for w in W:
            r = b.run(d, w)
            for day in VISITS:
                for key in OUTCOMES:
                    out.append({"scenario": name, **summary(b, w, day, r, key)})
                for arm in ARMS:
                    states.append(
                        {
                            "scenario": name,
                            "day": day,
                            "w": w,
                            "arm": arm,
                            **{
                                key: vals[day * b.steps] for key, vals in r[arm].items()
                            },
                        }
                    )
    save("contrasts.csv", out)
    save("states.csv", states)


def screen(b):
    rows = []
    for path in ("matched", "events", "soluble"):
        for half in (1, 7, 21, 42):
            for efficacy in (0, 0.2, 0.4, 0.6, 0.8, 1.0):
                d = Design(pathway=path, half=half, efficacy=efficacy)
                for w in W:
                    r = b.run(d, w)
                    for key in ("ng", "cdr"):
                        for day in (28, 56, 84, 189, 553):
                            v = summary(b, w, day, r, key)
                            rows.append(
                                {
                                    "path": path,
                                    "half": half,
                                    "target": efficacy,
                                    "effective_block": r["tau"]["tau_block"][
                                        day * b.steps
                                    ]
                                    / 100,
                                    **v,
                                }
                            )
    save("screen.csv", rows)


def power(displacement, se):
    z = abs(displacement) / se
    return ndtr(z - Z) + ndtr(-z - Z)


def need(delta, sd):
    return (
        int(np.ceil(((Z + ndtri(0.8)) * sd / abs(delta)) ** 2))
        if abs(delta) > 1e-9
        else ""
    )


def measurements(b):
    """Compare an additive null to the simulated fully mediated relative response."""
    base = Design()
    outcomes = [b.run(base, w) for w in W]
    rows = []
    for day in (14, 28, 42, 56, 84, 91, 112, 140, 189, 273, 371, 455, 553):
        for key in ("ng", "cdr", "sv2a"):
            if key == "cdr" and day not in SD_CDR:
                continue
            sd = {"ng": SD_NG, "cdr": SD_CDR.get(day), "sv2a": SD_SV}[key]
            v = [four(sample(r, key, b.steps * day)) for r in outcomes]
            r0 = v[0][1] / v[0][0]
            r1 = v[-1][1] / v[-1][0]
            # In independent arms X=A−control and Y=AT−T each have variance 2 SD²/n.
            dt = abs(v[-1][1] - r0 * v[-1][0])
            dd = abs(v[0][1] - r1 * v[0][0])
            sd_t = sd * np.sqrt(2 * (1 + r0**2))
            sd_d = sd * np.sqrt(2 * (1 + r1**2))
            rows.append(
                {
                    "day": day,
                    "readout": key,
                    "assumed_sd": sd,
                    "ratio_direct": r0,
                    "ratio_tau": r1,
                    "lost_direct": v[0][2],
                    "lost_mixed": v[1][2],
                    "lost_tau": v[-1][2],
                    "n_per_arm_reject_direct_if_tau": need(dt, sd_t),
                    "n_per_arm_reject_tau_if_direct": need(dd, sd_d),
                    "power_reject_direct_if_tau_n100": power(dt, sd_t / 10),
                    "power_reject_tau_if_direct_n100": power(dd, sd_d / 10),
                    "power_reject_direct_if_tau_n200": power(dt, sd_t / np.sqrt(200)),
                }
            )
    save("measurements.csv", rows)


def mock_replicates(b):
    """Classify neither, one or both simple models as incompatible with the synthetic observations."""
    rng = np.random.default_rng(SEED)
    z = rng.standard_normal((DRAWS, 4))
    rows = []
    for key, day, sd in [
        ("ng", 84, SD_NG),
        ("cdr", 189, SD_CDR[189]),
        ("cdr", 553, SD_CDR[553]),
    ]:
        v = [sample(b.run(w=w), key, b.steps * day) for w in W]
        rel = [four(a)[1] / four(a)[0] for a in v]
        for n in (50, 100, 200, 400, 800):
            for w, means in zip(W, v, strict=True):
                vals = means + sd * z / np.sqrt(n)
                X, Y, _ = four(vals.T)

                def reject(r, sd=sd, n=n, X=X, Y=Y):
                    return np.abs(Y - r * X) > Z * sd * np.sqrt(2 * (1 + r * r) / n)

                no_direct = reject(rel[0])
                no_tau = reject(rel[-1])
                rows.append(
                    {
                        "readout": key,
                        "day": day,
                        "n_per_arm": n,
                        "truth": w,
                        "trials": DRAWS,
                        "direct_only": np.mean(no_tau & ~no_direct),
                        "tau_only": np.mean(no_direct & ~no_tau),
                        "both_fit": np.mean(~no_direct & ~no_tau),
                        "both_rejected": np.mean(no_direct & no_tau),
                    }
                )
    save("replicates.csv", rows)


def marker_sensitivity(b):
    """Change the link between the latent process and the measured marker."""
    base = Design()
    rows = []
    for half in (7, 21, 42):
        for eff in (0.2, 0.4, 0.6, 0.8, 1.0):
            for driver in ("events", "soluble"):
                r = b.run(replace(base, half=half, efficacy=eff, pathway=driver), 1.0)
                for lag in (0, 30, 90):
                    m = [p.smooth(r[a]["ng"], b.dt, lag) for a in ARMS]
                    for days in [(28,), (56,), (84,), (189,), (56, 84, 112)]:
                        for corr in (0, 0.5, 0.9) if len(days) > 1 else (0,):
                            for sd in (SD_NG_12, SD_NG, 2 * SD_NG):
                                idx = np.asarray(days) * b.steps
                                _, _, loss = four([np.mean(a[idx]) for a in m])
                                sdmean = sd * np.sqrt(
                                    (1 + (len(days) - 1) * corr) / len(days)
                                )
                                rows.append(
                                    {
                                        "tau": driver,
                                        "half": half,
                                        "engagement": eff,
                                        "extra_marker_lag": lag,
                                        "days": "+".join(map(str, days)),
                                        "visit_r": corr,
                                        "sd": sd,
                                        "lost_ng": loss,
                                        "n_per_arm": need(loss, 2 * sdmean),
                                        "n_if_half_amplitude": need(
                                            loss / 2, 2 * sdmean
                                        ),
                                        "power_n200": power(
                                            loss, 2 * sdmean / np.sqrt(200)
                                        ),
                                    }
                                )
    save("marker_sensitivity.csv", rows)


def confounds(b):
    ref = Design()
    states = []
    for access in (0.25, 0.5, 1.0):
        for name, w, d in [
            ("direct", 0, ref),
            ("tau", 1, ref),
            ("mixed", 0.5, ref),
            ("ceiling_direct", 0, replace(ref, ceiling=0.4)),
            ("matched_tau", 1, replace(ref, pathway="matched")),
            ("shared_direct", 0, replace(ref, pathway="matched", interference=1)),
        ]:
            for strength in (0, 0.2, 0.4, 0.6, 0.8, 1.0):
                scenario = replace(d, access=access, efficacy=strength)
                r = b.run(scenario, w)
                state = summary(b, w, 84, r, "ng")
                states.append(
                    {
                        "scenario": name,
                        "access": access,
                        "tau_strength": strength,
                        **state,
                    }
                )
    save("confounds.csv", states)


def pulse_precision(b):
    """Within-arm repeated-measure contrast, with carryover in each time series."""
    rows = []
    for half in (7, 42):
        for lag in (0, 30, 90):
            for w in W:
                values = b.run(Design(schedule="pulse", half=half), w)
                ix = np.array([56, 140, 189]) * b.steps
                z = [p.smooth(values[arm]["ng"], b.dt, lag)[ix] for arm in ARMS]
                X, Y, I = four(z)
                signal = I[1] - 0.5 * (I[0] + I[2])
                for corr in (0, 0.5, 0.9):
                    sd = 2 * SD_NG * np.sqrt(1.5 * (1 - corr))
                    rows.append(
                        {
                            "half": half,
                            "lag": lag,
                            "w": w,
                            "corr": corr,
                            "retained_before": Y[0] / X[0],
                            "retained_during": Y[1] / X[1],
                            "retained_after": Y[2] / X[2],
                            "pulse_contrast": signal,
                            "sd_contrast": sd,
                            "power_n200": power(signal, sd / np.sqrt(200)),
                            "n_per_arm": need(signal, sd),
                        }
                    )
    save("pulse.csv", rows)


def lab_data(b):
    """Linear basis for the lab. Only the SV2A readout needs a nonlinear transform."""
    paths = {}
    for access in (1.0, 0.5, 0.25):
        for path in ("events", "soluble", "matched"):
            source = {}
            for sched in ("continuous", "pulse", "late"):
                for half in (7, 42):
                    d = Design(
                        pathway=path,
                        schedule=sched,
                        half=half,
                        efficacy=1.0,
                        access=access,
                    )
                    runs = [b.run(d, w) for w in (0.0, 1.0)]

                    def arr(a, b=b):
                        return np.round(a[:: b.steps], 8).tolist()

                    series = {}
                    for key in ("injury", "ng", "cdr"):
                        direct, mediated = runs
                        series[key] = [
                            arr(direct["amyloid"][key]),
                            arr(mediated["amyloid"][key]),
                            arr(mediated["tau"][key]),
                            arr(four(sample(mediated, key, slice(None)))[2]),
                        ]
                    series["block"] = arr(runs[0]["tau"]["tau_block"])
                    series["x"] = arr(runs[0]["amyloid"]["amyloid_block"])
                    source[f"{sched}_{half}"] = series
            paths[path + "_" + str(int(100 * access))] = source
    import csv

    with (OUT / "confounds.csv").open() as f:
        caps = [
            r
            for r in csv.DictReader(f)
            if r["scenario"] in ("tau", "ceiling_direct", "direct")
        ]
    payload = {
        "caps": caps,
        "series": paths,
        "sdNg": SD_NG,
        "cdr": SD_CDR,
        "sdSv": SD_SV,
        "svRate": p.SV_RATE,
        "clock": b.mean_rate,
        "measurements": OUTCOMES,
    }
    html = (
        (bpath / "template.html")
        .read_text()
        .replace("__PRECOMPUTED__", json.dumps(payload, separators=(",", ":")))
    )
    (bpath / "lab.html").write_text(html)


bpath = OUT.parent
if __name__ == "__main__":
    brain = Brain()
    mechanisms(brain)
    screen(brain)
    confounds(brain)
    measurements(brain)
    pulse_precision(brain)
    mock_replicates(brain)
    marker_sensitivity(brain)
    lab_data(brain)
    print("Clinical effective SDs", SD_CDR)
    print("Neurogranin effective SDs", SD_NG, SD_NG_12)

"""INTERCEPT-AD phase 1 timing experiment using the existing synaptic and tau filters."""

import argparse
import csv
import hashlib
import sys
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

import numpy as np
from scipy.stats import t as student

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "biophysics"))
import pathways as p

sys.path.pop(0)

# Cline et al., supplemental Table 6. Means are within-arm percent changes.
with (HERE / "intercept_inputs.csv").open() as stream:
    OBS = {}
    for row in csv.DictReader(stream):
        OBS.setdefault(row["marker"], {})[row["arm"]] = (
            int(row["n"]),
            float(row["mean_change_pct"]),
            float(row["sd_change_pct"]),
        )

# Siemers et al. Table 3 and §3.6. Times from first infusion (SAD day 1, MAD day 0).
# (time at CSF draw, dosing interval, median CSF ng/mL, single-dose terminal h, AUC3/AUC1)
ARMS = {
    "SAD_60": (20, 0, 282.7, 391.4, None),
    "MAD_25": (35, 14, 869.8, 283.1, 1.32),
    "MAD_60": (63, 28, 1161.6, 391.4, 1.25),
}
EC50 = 136.0  # ng/mL, sponsor Emax model of CSF antibody–oligomer complexes
PATHS = ("direct", "soluble", "events")
SUPPLIES = ("pulse", "saturated", "terminal", "slow_entry", "weak", "strong")
# Table 9 individual CSF engagement correlations (not group causal effects).
CORRELATIONS = {
    "Neurogranin": (34, -0.432631),
    "VAMP2": (33, -0.24006),
    "pTau181": (33, -0.324575),
    "pTau217": (31, -0.345142),
}


def verify():
    """Optional offline verification against the published cached DOCX."""
    source = HERE.parent / "private" / "disc_sabir_supp.docx"
    if hashlib.sha256(source.read_bytes()).hexdigest() != (
        "2cc89148eec269a70bf9660b481c3efc9f1aecbecf0025629100e7a9bc3b70ab"
    ):
        raise ValueError("Check version of Cline et al. supplemental material")
    with zipfile.ZipFile(source) as archive:
        tables = ET.fromstring(archive.read("word/document.xml")).findall(".//{*}tbl")

    def get_table(number):
        return [
            [
                "".join(q.text or "" for q in c.findall(".//{*}t"))
                for c in r.findall("./{*}tc")
            ]
            for r in tables[number - 1].findall("./{*}tr")
        ]

    rows = get_table(6)
    for marker, groups in OBS.items():
        i = next(i for i, r in enumerate(rows) if r[0] == marker + " % Change from BL")
        for arm, col in zip(
            ("SAD_control", "SAD_60", "MAD_control", "MAD_25", "MAD_60"),
            (1, 5, 6, 8, 9),
        ):
            np.testing.assert_allclose(
                groups[arm], [float(rows[i + m][col]) for m in [1, 2, 3]]
            )
    for marker, values in CORRELATIONS.items():
        row = next(row for row in get_table(9) if row[0] == marker)
        np.testing.assert_allclose(values, [float(row[1]), float(row[2])])
    print("INTERCEPT-AD supplement verified: 20 arm summaries and 4 correlations.")


def effect_input(arm, supply="pulse", steps=24, draw=None):
    """Endpoint-anchored saturation sensitivities, not a population PK fit."""
    if supply not in SUPPLIES:
        raise ValueError("unknown supply scenario")
    end, interval, median, terminal, accum = ARMS[arm]
    t = np.arange(steps * max(end, draw or end) + 1) / steps
    if supply == "saturated":
        return t, np.ones_like(t)
    # Convolution of exponential input pulses with first-order CSF equilibration.
    # AUC3/AUC1=1+x+x^2 with x=exp(−k interval) in a one-compartment approximation.
    if interval and supply != "terminal":
        k = -np.log((np.sqrt(4 * accum - 3) - 1) / 2) / interval
    else:
        k = np.log(2) * 24 / terminal
    h = np.log(2) / (3 if supply == "slow_entry" else 1)
    concentration = np.zeros_like(t)
    for onset in [0, interval, 2 * interval] if interval else [0]:
        elapsed = np.maximum(t - onset, 0.0)
        concentration += (np.exp(-k * elapsed) - np.exp(-h * elapsed)) * h / (h - k)
    concentration *= median / concentration[steps * end]
    ec = EC50 * {"weak": 3.0, "strong": 1 / 3}.get(supply, 1.0)
    return t, concentration / (concentration + ec)


def response(
    arm, path, supply="pulse", delay=0, synaptic_mean=p.RECOVERY, steps=24, draw=None
):
    """Construct independent histories from first treatment for each arm."""
    if delay < 0:
        raise ValueError("delay must be nonnegative")
    if draw is None:
        draw = ARMS[arm][0]
    t, driver = effect_input(arm, supply, steps, draw)
    # Evaluate the unshifted trajectory earlier. This implements an exact fixed delay.
    index = round((draw - delay) * steps)
    if index <= 0:
        return 0.0
    if path == "direct":
        q = p.smooth(driver, t[1], synaptic_mean)
    elif path in ("soluble", "events"):
        q = p.tau(t, driver, mechanism=path, lag=synaptic_mean)
    else:
        raise ValueError("unknown response path")
    return float(q[index])


def contrast(marker, arm, ratio):
    """Test early gap minus ratio times late gap. Treat the shared control once."""
    if arm not in ("SAD_60", "MAD_25"):
        raise ValueError("choose a single or multiple early arm")
    control = "MAD_control" if arm == "MAD_25" else "SAD_control"
    weights = {arm: -1.0, "MAD_60": ratio, "MAD_control": -ratio}
    weights[control] = weights.get(control, 0.0) + 1.0
    n, means, sd = np.array([OBS[marker][key] for key in weights]).T
    coeffs = np.array(list(weights.values()))
    var = coeffs**2 * sd**2 / n
    se = np.sqrt(var.sum())
    df = var.sum() ** 2 / np.sum(var**2 / (n - 1))
    diff = coeffs @ means
    radius = student.ppf(0.975, df) * se
    obs = OBS[marker]
    early = obs[control][1] - obs[arm][1]
    late = obs["MAD_control"][1] - obs["MAD_60"][1]
    return {
        "early_arm": arm,
        "marker": marker,
        "early_gap_pp": early,
        "late_gap_pp": late,
        "ratio": ratio,
        "predicted_early_pp": ratio * late,
        "residual_pp": diff,
        "se": se,
        "df": df,
        "low95": diff - radius,
        "high95": diff + radius,
        "nominal_p": 2 * student.sf(abs(diff / se), df),
    }


def run(output=HERE / "intercept_results.csv"):
    report = []
    for supply in SUPPLIES:
        for tau_s in (p.RECOVERY, 14.0, 28.0):
            for delay in (0, 28):
                for path in PATHS:
                    z = {a: response(a, path, supply, delay, tau_s) for a in ARMS}
                    for arm in ("MAD_25", "SAD_60"):
                        for marker in ("Neurogranin", "VAMP2"):
                            row = {
                                "supply": supply,
                                "synaptic_mean_d": tau_s,
                                "delay_d": delay,
                                "path": path,
                                **contrast(marker, arm, z[arm] / z["MAD_60"]),
                            }
                            report.append(row)
    write_rows(output, report)
    return report


def vary_draw(output=HERE / "intercept_timing.csv"):
    """Vary sampling dates over Cline et al. §2.2 ranges, fixing nominal infusion times."""
    report = []
    for early_draw in (30, 35, 47):
        for late_draw in (62, 63, 92):
            for delay in (0, 28):
                for path in PATHS:
                    early = response("MAD_25", path, delay=delay, draw=early_draw)
                    late = response("MAD_60", path, delay=delay, draw=late_draw)
                    for marker in ("Neurogranin", "VAMP2"):
                        row = {
                            "early_draw_d": early_draw,
                            "late_draw_d": late_draw,
                            "delay_d": delay,
                            "path": path,
                            **contrast(marker, "MAD_25", early / late),
                        }
                        report.append(row)
    write_rows(output, report)
    return report


def write_rows(output, report):
    with output.open("w", newline="") as stream:
        writer = csv.DictWriter(
            stream, fieldnames=report[0].keys(), lineterminator="\n"
        )
        writer.writeheader()
        writer.writerows(report)


if __name__ == "__main__":
    cmd = argparse.ArgumentParser(description=__doc__)
    cmd.add_argument(
        "--verify", action="store_true", help="also check cached Table 6 and 9 inputs"
    )
    if cmd.parse_args().verify:
        verify()
    rows = run()
    timing = vary_draw()
    print(
        f"Generated {len(rows)} INTERCEPT-AD checks and {len(timing)} draw-time sensitivities."
    )

"""Reanalyse previously reported group summaries and the existing four-arm simulator."""

import csv
import itertools
import sys
from pathlib import Path

import numpy as np
from scipy.stats import t as student

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "factorial"))
from model import Brain, Design, blockade, four, sample, window

OUT = HERE / "results"


def read(name):
    with (HERE / name).open() as stream:
        return list(csv.DictReader(stream))


def save(name, rows):
    OUT.mkdir(exist_ok=True)
    with (OUT / name).open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0], lineterminator="\n")
        writer.writeheader()
        for row in rows:
            writer.writerow(
                {
                    k: f"{v:.9g}" if isinstance(v, (float, np.floating)) else v
                    for k, v in row.items()
                }
            )
    return rows


def selective(b, efficacy, w, ordinary=0):
    # The same exposure, calibration, response filter, and time-dependent target
    # engagement as in Brain.run(). Only the A-linked part of injury is needed.
    ramp = blockade(b.t, 0, None, 7)
    s = efficacy * ramp
    normal = 1 - ordinary * ramp
    remaining = normal * ((1 - w) + w * (1 - s))
    rows = []
    for a, tau in [(0, 0), (1, 0), (0, 1), (1, 1)]:
        harm = (1 - a * b.x[1.0]) * (remaining if tau else 1)
        saved = b.H(b.fd * (1 - harm))
        rows.append(b.ng_gain * window(b.t, saved))
    return np.array(rows)


def run_brain():
    b = Brain()
    rows = []
    # Confirm old equivalence across all arms. Ordinary tau was necessary for both
    # candidate pathways. Clinical independent benefits of T alone cancel in ratios.
    idx = 84 * b.steps
    gate = b.run(Design(pathway="matched", interference=1), 0)
    induced = b.run(Design(pathway="matched"), 1)
    for arm in gate:
        for key in ("ng", "cdr", "injury", "sv2a"):
            np.testing.assert_allclose(gate[arm][key], induced[arm][key], atol=1.0e-9)
    cohort = read("../human_factorial/neurons.csv")

    def drop(group):
        ctl, ab = [
            float(k["mean"])
            for k in cohort
            if k["figure"] == "B4E" and k["state"] == group
        ]
        return ctl - ab

    x0, base = drop("WT"), drop("KO")
    for name, ordinary, eff in [
        ("ordinary_removed", 0.8, 0),
        ("selective_40", 0, 0.4),
        ("selective_80", 0, 0.8),
        ("selective_100", 0, 1),
        ("also_affects_ordinary", 0.3, 0.8),
    ]:
        for w in [0, 0.5, 1.0]:
            y = selective(b, eff, w, ordinary)
            x, zt, _ = four(y[:, idx])
            if name == "ordinary_removed":
                assert np.isclose(zt, four(sample(gate, "ng", idx))[1])
            if name == "selective_80" and w == 1:
                np.testing.assert_allclose(y[3], induced["both"]["ng"], atol=1.0e-9)
            rows.append(
                {
                    "intervention": name,
                    "w": w,
                    "ordinary_block": ordinary,
                    "induced_block": eff,
                    "added_amyloid_alone": x,
                    "added_amyloid_on_top": zt,
                    "week12_retained": zt / x,
                    "predicted_1h_loss_if_at_target": base
                    + (x0 - base) * (1 - ordinary) * (1 - w * eff),
                }
            )
    save("brain.csv", rows)
    return x0, base


def matched_forms():
    data = read("../human_factorial/neurons.csv")
    rows = []
    for r in read("buchholz.csv"):
        if r["readout"] != "pS262":
            continue
        label = r["group"]
        a, b = [i for i in data if i["figure"] == "B5BC" and i["state"] == label]
        loss = float(a["mean"]) - float(b["mean"])
        rows.append(
            {
                "form": label,
                "basal_pS262": float(r["fold"]),
                "se_basal": float(r["se"]),
                "loss": loss,
                "se_loss": np.hypot(float(a["sem"]), float(b["sem"])),
            }
        )
    save("forms.csv", rows)
    # Is the association across the re-expressed forms stable to one deletion?
    r = []
    for removed in ["none"] + [z["form"] for z in rows[1:]]:
        subset = [z for z in rows[1:] if z["form"] != removed]
        x, y = np.array([[z["basal_pS262"], z["loss"]] for z in subset]).T
        r.append({"omitted": removed, "n": len(y), "pearson": np.corrcoef(x, y)[0, 1]})
    save("influence.csv", r)


def clinical_contrasts():
    rows = []
    for r in read("patients.csv"):
        if r["arm_mg"] == "placebo":
            continue
        m = r["measure"]
        placebo = next(
            q
            for q in read("patients.csv")
            if q["measure"] == m and q["arm_mg"] == "placebo"
        )
        if m == "free_p217":
            # These are descriptive *changes*. The registry gives no adjusted biomarker contrast.
            u = float(r["sd"]) ** 2 / int(r["n"])
            v = float(placebo["sd"]) ** 2 / int(placebo["n"])
            df = (u + v) ** 2 / (
                u * u / (int(r["n"]) - 1) + v * v / (int(placebo["n"]) - 1)
            )
            d = float(r["change"]) - float(placebo["change"])
            rad = student.ppf(0.975, df) * np.sqrt(u + v)
            lo, hi = d - rad, d + rad
        else:
            d, lo, hi = [float(r[k]) for k in ["adjusted_difference", "low", "high"]]
            if m == "CDR_SB":
                d, lo, hi = -d, -hi, -lo
        rows.append(
            {
                "outcome": m,
                "dose": r["arm_mg"],
                "treated_n": r["n"],
                "placebo_n": placebo["n"],
                "contrast": "change_treated_minus_placebo_ng_L"
                if m == "free_p217"
                else "adjusted_benefit_points",
                "estimate": d,
                "low": lo,
                "high": hi,
            }
        )
    save("patients.csv", rows)


def experiments():
    data = read("al_kabbani.csv")
    markers = ["somatic_tau", "Homer1", "polyE"]
    arms = ["control", "amyloid", "TTLL1", "TTLL4", "TTLL6"]
    indexed = np.array(
        [
            [
                [float(z["fold"]) for z in data if z["marker"] == m and z["arm"] == a]
                for a in arms
            ]
            for m in markers
        ]
    )
    indexed[:, 0, :] = 1  # normalized vehicle plotted at 1
    v = indexed.mean(axis=2)
    se = indexed.std(axis=2, ddof=1) / np.sqrt(3)
    tau, homer, poly = v
    A = 1 - homer[1]
    out = []
    for j, g in enumerate(arms):
        out.append(
            {
                "arm": g,
                "somatic_tau": tau[j],
                "tau_se": se[0, j],
                "Homer1": homer[j],
                "Homer1_se": se[1, j],
                "polyE": poly[j],
                "polyE_se": se[2, j],
                "loss": 1 - homer[j],
                "fraction_remaining": (1 - homer[j]) / A,
            }
        )
    save("markers.csv", out)
    # Blind predictions of arm means from reference contrast. No fit to TTLL outcomes.
    # The basal gate row assumes no action of TTLL except via induced tau.
    pred = []
    for name, m in [("ordinary_only", None), ("somatic_tau", tau), ("polyE", poly)]:
        for mode in ("bounded", "above_baseline", "linear"):
            f = np.ones(5) if m is None else (m - 1) / (m[1] - 1)
            if mode == "bounded":
                f = f.clip(0, 1)
            if mode == "above_baseline":
                f = f.clip(0)
            for j in range(2, 5):
                pred.append(
                    {
                        "model": name,
                        "scale": mode,
                        "arm": arms[j],
                        "predicted": 1 - A * f[j],
                        "observed": homer[j],
                        "error": (1 - A * f[j]) - homer[j],
                    }
                )
    save("predictions.csv", pred)
    checks = []
    for row in pred:
        if row["arm"] != "TTLL1":
            continue
        for omit in ["none", *arms[2:]]:
            segment = [
                z["error"]
                for z in pred
                if z["model"] == row["model"]
                and z["scale"] == row["scale"]
                and z["arm"] != omit
            ]
            checks.append(
                {
                    "model": row["model"],
                    "scale": row["scale"],
                    "omit": omit,
                    "RMSE": np.mean(np.square(segment)) ** 0.5,
                }
            )
    save("errors.csv", checks)
    # Explore uncertainty in a 3-replicate experiment. Latent cross-panel
    # correspondence unknown. Paired assignments of the Homer1 dots give bounds.
    uncertainty = []
    for j in (2, 3, 4):
        se_diff = np.hypot(se[1, j], se[1, 1])
        gap = homer[j] - homer[1]
        pair = [
            (np.array(order) - indexed[1, 1]).std(ddof=1) / 3**0.5
            for order in itertools.permutations(indexed[1, j])
        ]
        fractions = [
            (1 - np.mean(x)) / (1 - np.mean(y))
            for x in itertools.combinations(indexed[1, j], 2)
            for y in itertools.combinations(indexed[1, 1], 2)
        ]
        uncertainty.append(
            {
                "arm": arms[j],
                "restored": gap,
                "se_independent": se_diff,
                "t2_low": gap - student.ppf(0.975, 2) * se_diff,
                "t2_high": gap + student.ppf(0.975, 2) * se_diff,
                "min_paired_se": min(pair),
                "max_paired_se": max(pair),
                "leave_one_min": min(fractions),
                "leave_one_max": max(fractions),
                "no_rescue_required_baseline": homer[j] + A,
                "complete_rescue_required_baseline": homer[j],
            }
        )
    save("uncertainty.csv", uncertainty)
    # Models with a free direct TTLL -> synapse effect fit identically.
    # Check compatibility when missing baseline shifts and marker effects vary.
    grid = []
    for shift in (-0.2, -0.1, 0, 0.1, 0.2):
        for j in (2, 3, 4):
            grid.append(
                {
                    "arm": arms[j],
                    "assumed_untreated_Homer1": 1 + shift,
                    "residual_fraction": (1 + shift - homer[j]) / A,
                }
            )
    save("baselines.csv", grid)
    # Random sensitivity to unknown experiment means, not model probabilities.
    rng = np.random.default_rng(907)
    sim = []
    for law in ("normal", "t2"):
        noise = (
            rng.normal(size=(50000, 3, 4))
            if law == "normal"
            else rng.standard_t(2, size=(50000, 3, 4))
        )
        tt, hh, pp = np.moveaxis(v[:, 1:] + noise * se[:, 1:], 1, 0)
        valid = (
            (tt[:, 0] > 1)
            & (hh[:, 0] < 1)
            & (pp[:, 0] > 1)
            & (hh > 0).all(axis=1)
            & (tt > 0).all(axis=1)
            & (pp > 0).all(axis=1)
        )
        for key, m in [("ordinary_only", None), ("somatic_tau", tt), ("polyE", pp)]:
            r = 1 if m is None else np.clip((m[:, 1:] - 1) / (m[:, 0:1] - 1), 0, 1)
            err = np.sqrt(
                np.mean((hh[:, 1:] - (1 - (1 - hh[:, 0:1]) * r)) ** 2, axis=1)
            )
            lo, med, hi = np.quantile(err[valid], [0.025, 0.5, 0.975])
            sim.append(
                {
                    "law": law,
                    "model": key,
                    "total": len(valid),
                    "valid": int(valid.sum()),
                    "q025": lo,
                    "median": med,
                    "q975": hi,
                }
            )
    save("sensitivity.csv", sim)


def filter_state(t, drive, half_days):
    # First-order lag of a piecewise linear trajectory between visits.
    if half_days == 0:
        return drive.copy()
    s = np.zeros(len(t))
    for i, dt in enumerate(np.diff(t), 1):
        z = dt * np.log(2) / half_days
        decay = np.exp(-z)
        b = -np.expm1(-z) / z
        s[i] = s[i - 1] * decay + (b - decay) * drive[i - 1] + (1 - b) * drive[i]
    return s


def time_course():
    raw = read("bassil.csv")
    out = []
    for flagged in [False, True]:
        means = {}
        for r in raw:
            day, dose = int(r["day"]), float(r["label_uM"])
            # Day 1 p-tau readings are exactly repeated at day 3. Use only day 3.
            if day == 1:
                continue
            cells = [r["well" + str(j)] for j in range(1, 5)]
            values = [
                float(x.rstrip("*"))
                for x in cells
                if x and (flagged or not x.endswith("*"))
            ]
            if values:
                means[(r["marker"], dose, day)] = (
                    np.mean(values),
                    np.std(values, ddof=1) / np.sqrt(len(values)),
                    len(values),
                )
        for dose in [0, 0.32, 0.6, 1.25, 2.5, 5]:
            for day in [0, 3, 7, 10, 14, 21]:
                rec = {"include_starred": int(flagged), "label_uM": dose, "day": day}
                for m in ["p396_404", "synapsin", "CUX2", "MAP2", "NFL"]:
                    v = means.get((m, dose, day), ("", "", 0))
                    rec.update({m: v[0], m + "_se": v[1], m + "_n": v[2]})
                out.append(rec)
    save("series.csv", out)
    # Leave one synapsin visit out at a time for each low exposure. Use no other
    # endpoints for fitting. The proxy model may see the measured p-tau at that visit.
    rows = []
    for flagged in (0, 1, 2):
        data = {
            (v["label_uM"], v["day"]): v
            for v in out
            if v["include_starred"] == int(flagged == 1)
        }
        for dose in (0.32, 0.6, 1.25):
            t = np.array(
                [
                    d
                    for d in (0, 3, 7, 10, 14, 21)
                    if data[dose, d]["p396_404"] != "" and (flagged != 2 or d != 3)
                ]
            )
            y = np.array([100 - data[dose, i]["synapsin"] for i in t])
            p = np.maximum(
                [
                    0 if i == 0 else data[dose, i]["p396_404"] - data[0, i]["p396_404"]
                    for i in t
                ],
                0.0,
            )
            drives = {
                "steady": np.ones(len(y)),
                "p396_404": p,
                "saturate_0.25": p / (p + 0.25),
                "saturate_1": p / (p + 1),
                "saturate_4": p / (p + 4),
            }
            for key, drive in drives.items():
                for half in [0, 1, 3, 7, 14, 30]:
                    h = filter_state(t, drive, half)
                    for idx in range(1, len(t)):
                        train = (t > 0) & (t != t[idx])
                        coef = max(
                            0, (h[train] @ y[train]) / max(1e-12, h[train] @ h[train])
                        )
                        guess = np.clip(coef * h[idx], 0, 100)
                        rows.append(
                            {
                                "sensitivity": flagged,
                                "label_uM": dose,
                                "day": t[idx],
                                "drive": key,
                                "half_days": half,
                                "gain": coef,
                                "loss": y[idx],
                                "predicted": guess,
                                "error": guess - y[idx],
                            }
                        )
    save("held_out.csv", rows)
    scores = []
    for flagged, key, half in itertools.product(
        (0, 1, 2), drives, [0, 1, 3, 7, 14, 30]
    ):
        for dose in ("all", 0.32, 0.6, 1.25):
            err = np.array(
                [
                    z["error"]
                    for z in rows
                    if z["sensitivity"] == flagged
                    and z["drive"] == key
                    and z["half_days"] == half
                    and (dose == "all" or dose == z["label_uM"])
                ]
            )
            scores.append(
                {
                    "sensitivity": flagged,
                    "drive": key,
                    "half_days": half,
                    "exposure": dose,
                    "n": len(err),
                    "MAE": np.mean(abs(err)),
                    "RMSE": np.mean(err**2) ** 0.5,
                }
            )
    save("timing.csv", scores)


if __name__ == "__main__":
    print("Intact and knockout responses", run_brain())
    matched_forms()
    experiments()
    time_course()
    clinical_contrasts()
    print("Rebuilt", len(list(OUT.glob("*.csv"))), "tables")

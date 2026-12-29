"""Stress-test synapse and genotype interpretations independently of the point calibration."""

import warnings
import openpyxl

from scipy.optimize import brentq
import numpy as np
import pandas as pd
from common import DATA, ROOT, BOUND, write
from mechanism import Case, solve, growth, spine, compare
from diagnostic import auc


def barcode():
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UserWarning)
        t = openpyxl.load_workbook(DATA / "2E-F.xlsx", data_only=True)["Figure 2F"]
    obs = []
    for i, letters in enumerate(("BC", "EF", "HI")):
        for pos, c in enumerate(letters):
            for cell in t[c][2:82]:
                if cell.value is not None:
                    obs.append(dict(block=i + 1, ps=pos, events=float(cell.value)))
    obs = write("spine_events", obs, "[OBSERVED BIOCHEMISTRY/PRECLINICAL]")
    rows = []
    for block in (1, 2, 3):
        q = obs[obs.block == block]
        train = obs[(obs.block != block) & (obs.ps == 0)]
        cut = train.events.quantile(0.9)
        for tag in [0, 1]:
            z = q[q.ps == tag].events
            rows.append(
                dict(
                    block=block,
                    ps=tag,
                    n=len(z),
                    silent=(z == 0).sum(),
                    active=(z > 0).sum(),
                    cut=cut,
                    high=(z > cut).sum(),
                    frac_high=(z > cut).mean(),
                    auc_for_ps=auc(q.ps.values, q.events.values),
                )
            )
    write("barcode_mouse", rows, BOUND)
    # Sensitivity to burstiness, spontaneous events alone versus repeated evoked responses.
    rng = np.random.default_rng(855)
    records = []
    for scenario in ["tonic", "bursty", "indistinguishable", "reversed"]:
        for duration in [1, 5, 15]:
            n = 10000
            noisy = np.tile([0, 1], n // 2)
            frailty = rng.lognormal(-0.5 * 0.85**2, 0.85, n)
            ability = np.where(noisy, 0.26, 0.56)
            rate = frailty * np.where(noisy, 9.0, 1.0)
            if scenario == "bursty":
                rate *= np.where((noisy == 1) & (rng.random(n) < 0.45), 0.06, 1)
            if scenario == "indistinguishable":
                rate = 3 * frailty
                ability = np.full(n, 0.4)
            if scenario == "reversed":
                ability = 1 - ability
            count = rng.poisson(rate * duration)
            evoked = rng.binomial(12, ability)
            score = np.log1p(count / duration) - 3 * evoked / 12
            records.append(
                dict(
                    scenario=scenario,
                    minutes=duration,
                    event_auc=auc(noisy, count),
                    combined_auc=auc(noisy, score),
                    noisy_zero=(count[noisy == 1] == 0).mean(),
                )
            )
    write("barcode_sensitivity", records)


def bridge():
    rows = []
    q = (
        pd.read_csv(ROOT / "channel/results/tau_summary.csv")
        .query("species=='human'")
        .set_index("form")
    )
    factor = q.contact_P216["2N4R"] / q.contact_P216["1N4R"]
    for label, gain in [
        ("no_change", 1),
        ("contact_facilitates", factor),
        ("contact_sequesters", 1 / factor),
    ]:
        for clock in ("control", "M146L", "N141I"):
            z = compare(Case(iso=gain, psen=clock), Case())
            rows.append(
                dict(
                    law=label,
                    gain=gain,
                    opening=clock,
                    **{k: z[k] for k in ("ca", "ps", "healthy", "r0", "slow")},
                )
            )
    write("tau_transfer", rows)
    rows = []
    a = pd.read_csv(ROOT / "interfaces/results/apo_assay_challenges.csv").query(
        "salt_scenario_M==.15 and site=='helix'"
    )
    factors = {
        "charge_proxy": a.monoanion_ratio.iloc[0],
        "null": 1.0,
        **dict(zip(a.method, a.ratio_Ch_E3)),
    }
    for label, ratio in factors.items():
        for route in ["assist", "compete"]:
            for activity in [0, solve(Case())["mean_excess"]]:
                mult = 1 / ratio if route == "assist" else ratio
                res = growth(Case(uptake=0.4 + 0.6 * mult), dict(mean_excess=activity))
                rows.append(dict(law=label, ratio=ratio, route=route, activity=activity, **res))
    write("apo_transfer", rows)
    # Operational oscillator threshold for the chosen repeated-pulse pattern.
    rows = []
    for kind in ["control", "M146L", "A246E", "N141I"]:
        for route in ["lipid", "calcium", "null"]:
            for ano in (0, 1):
                f = lambda k: (
                    spine(Case(ano=ano, route=route, psen=kind, stress=k))[0]["ps_peak"] - 0.10
                )
                rows.append(
                    dict(
                        kind=kind,
                        route=route,
                        ano=ano,
                        stress_cross=brentq(f, 0, 8) if f(8) > 0 else np.nan,
                    )
                )
    write("recognition_threshold", rows)
    # The reference combination effect is compared to the residual-risk product rule.
    rows = []
    for activity in [0.2, 0.7, 1.0, 1.4]:
        for tax in [0.03, 0.25]:
            for brake in [0.1, 0.2, 0.4]:
                a, b, c = [
                    compare(Case(activity=activity, tax=tax, brake=x, clearance=y))["slow"]
                    for x, y in [(0, 0.4), (brake, 0), (brake, 0.4)]
                ]
                rows.append(
                    dict(
                        activity=activity,
                        tax=tax,
                        brake=brake,
                        clear=a,
                        braking=b,
                        combo=c,
                        independent=a + b - a * b,
                        interaction=c - a - b + a * b,
                    )
                )
    write("interactions", rows)


if __name__ == "__main__":
    barcode()
    bridge()

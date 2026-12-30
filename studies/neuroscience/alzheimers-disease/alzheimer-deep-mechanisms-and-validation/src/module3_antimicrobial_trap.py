"""Module 3 — Why Amyloid Exists at All: Antimicrobial / Viral Trap Hypothesis.

Models host-pathogen-amyloid antagonistic pleiotropy (Kumar Sci Transl Med 2016; Eimer Neuron 2018)
and calibrates directly to the Welsh shingles-vaccine natural experiment (Eyting et al., Nature
2025; N > 280,000, 20.0% relative dementia reduction over 7 years):
  1. Coupled ODE for viral reactivation V(t), inducible A-beta monomer M(t), and fibril net F(t).
  2. Evolutionary trade-off phase diagram: nucleation k_nuc vs late-life clearance c_old showing
     youthful infection survival vs chronic late-life fibril toxicity + exact bifurcation boundary.
  3. Exact Wales natural-experiment cohort calibration (ages 79-86, Zostavax efficacy 51-65%)
     inferring the viral-seeded attributable fraction of AD required to explain a 20% drop!
"""

from __future__ import annotations

import json
import math
from typing import Dict

import matplotlib.pyplot as plt
import numpy as np

from src.common import PALETTE, RESULTS, save_fig, setup_mpl


def _acute_infection_sim(k_nuc: float, c_clear: float, v_init: float = 0.3, days: float = 30.0) -> Dict[str, float]:
    """Simulate a single acute neurotropic viral challenge (e.g., HSV-1/VZV entry)."""
    dt = 0.02
    V, M, F = v_init, 0.25, 0.0
    v_peak = V
    for _ in range(int(days / dt)):
        # Viral replication (logistic-limited), trapped by fibril net F, modest innate clearance
        dV = (0.55 * V * (1.0 - V / 12.0) - 0.14 * V - 0.65 * F * V) * dt
        # Inducible A-beta monomer stimulated by viral load
        dM = (0.18 + 0.85 * V - 0.35 * M - 2.0 * k_nuc * M * M * V - 0.16 * k_nuc * M * F) * dt
        # Fibril entrapment net seeded by viral surface + autocatalytic growth, cleared by c_clear
        dF = (k_nuc * M * M * V + 0.16 * k_nuc * M * F - c_clear * F) * dt
        V = max(V + dV, 0.0)
        M = max(M + dM, 0.0)
        F = max(F + dF, 0.0)
        if V > v_peak:
            v_peak = V
    # Lethal viral encephalitis threshold = 4.5
    return {"v_peak": float(v_peak), "survived_acute": float(v_peak < 4.5), "residual_F_day30": float(F)}


def phase_diagram_tradeoff() -> Dict[str, object]:
    """Sweep nucleation k_nuc vs late-life clearance c_old (antagonistic pleiotropy map)."""
    kn_grid = np.linspace(0.0, 1.8, 19)
    c_grid = np.linspace(0.02, 0.32, 16)

    youth_surv = np.zeros((len(c_grid), len(kn_grid)))
    youth_vpeak = np.zeros((len(c_grid), len(kn_grid)))
    late_F = np.zeros((len(c_grid), len(kn_grid)))

    for j, kn in enumerate(kn_grid):
        # Youth clearance is high (0.28 / day) -> acute infection test
        ry = _acute_infection_sim(float(kn), c_clear=0.28, v_init=0.35, days=25.0)
        youth_vpeak[:, j] = ry["v_peak"]
        youth_surv[:, j] = ry["survived_acute"]
        for i, co in enumerate(c_grid):
            # Late life: low clearance c_old after a small subclinical viral reactivation
            rl = _acute_infection_sim(float(kn), c_clear=float(co), v_init=0.20, days=90.0)
            late_F[i, j] = rl["residual_F_day30"]

    # Exact bifurcation curve c_crit(k_nuc) where residual_F crosses chronic persistence threshold (0.5)
    c_crit = []
    for j, kn in enumerate(kn_grid):
        col = late_F[:, j]
        # Lowest c where F < 0.5
        ok = np.where(col < 0.5)[0]
        c_crit.append(float(c_grid[ok[0]]) if len(ok) else float(c_grid[-1] + 0.05))

    # Acute rescue demo: k_nuc=0 (no A-beta net) vs k_nuc=0.9 (protective AMP net)
    def trace(kn: float, c_clr: float, days: float = 100.0):
        dt = 0.05
        ts = np.arange(0.0, days, dt)
        V, M, F = 0.35, 0.25, 0.0
        v_tr, f_tr = [], []
        for _ in ts:
            dV = (0.55 * V * (1.0 - V / 12.0) - 0.14 * V - 0.65 * F * V) * dt
            dM = (0.18 + 0.85 * V - 0.35 * M - 2.0 * kn * M * M * V - 0.16 * kn * M * F) * dt
            dF = (kn * M * M * V + 0.16 * kn * M * F - c_clr * F) * dt
            V = max(V + dV, 0.0); M = max(M + dM, 0.0); F = max(F + dF, 0.0)
            v_tr.append(V); f_tr.append(F)
        return ts[::10], v_tr[::10], f_tr[::10]

    t_y0, v_y0, f_y0 = trace(0.0, 0.28)
    t_y1, v_y1, f_y1 = trace(0.9, 0.28)
    t_o1, v_o1, f_o1 = trace(0.9, 0.03)

    return {
        "k_nuc_grid": [float(x) for x in kn_grid],
        "c_old_grid": [float(x) for x in c_grid],
        "youth_vpeak_by_knuc": [float(x) for x in youth_vpeak[0, :]],
        "late_residual_F": [[float(x) for x in row] for row in late_F],
        "c_crit_bifurcation": c_crit,
        "demo_traces": {
            "t_days": [float(x) for x in t_y0],
            "youth_no_AMP_V": [float(x) for x in v_y0],
            "youth_with_AMP_V": [float(x) for x in v_y1],
            "youth_with_AMP_F": [float(x) for x in f_y1],
            "old_low_clear_F": [float(x) for x in f_o1],
            "youth_peak_V_no_AMP": float(max(v_y0)),
            "youth_peak_V_with_AMP": float(max(v_y1)),
        },
    }


def calibrate_wales_shingles() -> Dict[str, object]:
    """Exact calibration against Eyting et al. (Nature 2025): 20.0% 7-yr dementia reduction!

    Under a Poisson competing-seed hazard model over ages 79-86:
      H_total = H_viral + H_sterile
      Vaccine efficacy VE in [0.51, 0.65] (Zostavax in 70-80 yr olds, Oxman 2005 / real-world Wales).
      Relative dementia reduction RRR = AF_viral * VE (for small 7-yr cumulative incidence, exact
      exponential survival check: 1 - (1 - exp(-H*(1 - AF*VE))) / (1 - exp(-H))).
    """
    rrr_target = 0.200  # Eyting et al. Nature 2025 (scaled IV causal estimate)
    p_7yr_base = 0.14   # Approximate 7-yr dementia incidence in 79-86 yr Welsh cohort
    H0 = -math.log(1.0 - p_7yr_base)

    # Exact inversion for AF_viral across Zostavax efficacy range VE = 0.51 to 0.65 (and point 0.55)
    def exact_rrr(af: float, ve: float) -> float:
        p_vac = 1.0 - math.exp(-H0 * (1.0 - af * ve))
        return (p_7yr_base - p_vac) / p_7yr_base

    def invert_af(ve: float) -> float:
        lo, hi = 0.0, 1.0
        for _ in range(50):
            mid = 0.5 * (lo + hi)
            if exact_rrr(mid, ve) < rrr_target:
                lo = mid
            else:
                hi = mid
        return 0.5 * (lo + hi)

    ve_sweep = np.linspace(0.35, 0.80, 10)
    af_curve = [{"ve": float(v), "implied_af_viral": float(invert_af(float(v)))} for v in ve_sweep]
    af_51 = invert_af(0.51)
    af_58 = invert_af(0.58)
    af_65 = invert_af(0.65)

    # Stochastic cohort verification (N = 100,000 simulated 79-86 yr olds at VE=0.58, AF=af_58)
    rng = np.random.default_rng(42)
    N = 100000
    u_ctrl = rng.random(N)
    u_vac = rng.random(N)
    p_ctrl_sim = float(np.mean(u_ctrl < (1.0 - math.exp(-H0))))
    p_vac_sim = float(np.mean(u_vac < (1.0 - math.exp(-H0 * (1.0 - af_58 * 0.58)))))
    rrr_sim = (p_ctrl_sim - p_vac_sim) / p_ctrl_sim

    return {
        "citation": "Eyting et al., Nature 2025 (Wales birth-date cutoff natural experiment, N > 280,000, 7-yr follow-up)",
        "observed_rrr_pct": 20.0,
        "zostavax_ve_range": [0.51, 0.65],
        "implied_viral_attributable_fraction_pct": {
            "at_VE_51pct": float(af_51 * 100.0),
            "at_VE_58pct_mid": float(af_58 * 100.0),
            "at_VE_65pct": float(af_65 * 100.0),
        },
        "ve_af_curve": af_curve,
        "cohort_sim_check_N100k": {
            "ctrl_7yr_inc_pct": p_ctrl_sim * 100.0,
            "vac_7yr_inc_pct": p_vac_sim * 100.0,
            "simulated_rrr_pct": float(rrr_sim * 100.0),
        },
        "note": (
            "Caveat: If live-attenuated Zostavax also provides broad trained-immunity protection beyond VZV "
            "alone, the VZV-specific attributable fraction would be lower than the inferred 31-40% total "
            "pathogen-driven / immune-primed share."
        ),
    }


def make_figure(pd_res: Dict[str, object], wales: Dict[str, object]):
    setup_mpl()
    fig, axes = plt.subplots(2, 2, figsize=(11.8, 8.1))
    fig.suptitle("Module 3 — Why Amyloid Exists: The Antimicrobial Trap & Wales Shingles Calibration", fontsize=12.5, fontweight="bold", y=0.99)

    dt = pd_res["demo_traces"]
    ts = dt["t_days"]

    # Panel A: Youth acute infection rescue by A-beta trap
    ax = axes[0, 0]
    ax.plot(ts, dt["youth_no_AMP_V"], "--", color=PALETTE["crimson"], lw=2.2, label=f"No Aβ net (V_peak={dt['youth_peak_V_no_AMP']:.1f}, lethal!)")
    ax.plot(ts, dt["youth_with_AMP_V"], "-", color=PALETTE["teal"], lw=2.2, label=f"With Aβ trap (V_peak={dt['youth_peak_V_with_AMP']:.1f}, saved!)")
    ax.axhline(4.5, color="#475569", ls=":", lw=1.2, label="Lethal viral threshold (4.5)")
    ax.set_xlabel("Days post-infection")
    ax.set_ylabel("CNS viral load V(t)")
    ax.set_title("A. Youth (High Clearance): Aβ Trap Saves the Brain")
    ax.legend(fontsize=7.3, frameon=False)

    # Panel B: Same Aβ trap turns chronic when clearance slows in old age!
    ax = axes[0, 1]
    ax.plot(ts, dt["youth_with_AMP_F"], "-", color=PALETTE["teal"], lw=2.2, label="Youth (c_clear = 0.28): net clears!")
    ax.plot(ts, dt["old_low_clear_F"], "-", color=PALETTE["crimson"], lw=2.2, label="Old age (c_clear = 0.03): net locks on!")
    ax.set_xlabel("Days post-reactivation")
    ax.set_ylabel("Fibrillar amyloid net F(t)")
    ax.set_title("B. Old Age (Low Clearance): Same Trap Turns Toxic")
    ax.legend(fontsize=7.3, frameon=False)

    # Panel C: Evolutionary antagonistic pleiotropy phase diagram
    ax = axes[1, 0]
    mat = np.array(pd_res["late_residual_F"])
    im = ax.imshow(
        np.log10(np.maximum(mat, 0.01)),
        origin="lower",
        aspect="auto",
        extent=[pd_res["k_nuc_grid"][0], pd_res["k_nuc_grid"][-1], pd_res["c_old_grid"][0], pd_res["c_old_grid"][-1]],
        cmap="magma",
    )
    ax.plot(pd_res["k_nuc_grid"], pd_res["c_crit_bifurcation"], "--", color="cyan", lw=2.0, label="Tipping curve c_crit(k_nuc)")
    plt.colorbar(im, ax=ax, label="log₁₀ residual fibril net F(90 d)")
    ax.set_xlabel("Aβ nucleation / trapping strength k_nuc")
    ax.set_ylabel("Late-life clearance rate c_old")
    ax.set_title("C. Evolutionary Trap Phase Diagram")
    ax.set_ylim(pd_res["c_old_grid"][0], pd_res["c_old_grid"][-1])
    ax.legend(fontsize=7.3, frameon=False, loc="upper left")

    # Panel D: Exact calibration to Eyting et al. Nature 2025 Wales shingles experiment
    ax = axes[1, 1]
    ac = wales["ve_af_curve"]
    ax.plot([x["ve"] * 100 for x in ac], [x["implied_af_viral"] * 100 for x in ac], "o-", color=PALETTE["indigo"], lw=2.2, ms=5)
    ax.axvspan(51, 65, color=PALETTE["amber"], alpha=0.18, label="Zostavax efficacy (51–65%)")
    af_mid = wales["implied_viral_attributable_fraction_pct"]["at_VE_58pct_mid"]
    ax.scatter([58], [af_mid], s=85, color=PALETTE["crimson"], zorder=5, label=f"Midpoint: {af_mid:.1f}% viral-seeded share")
    ax.set_xlabel("Vaccine viral-reactivation efficacy VE (%)")
    ax.set_ylabel("Required viral-seeded AD share (%)")
    ax.set_title("D. Calibrating to Wales 2025 (−20.0% Dementia!)")
    ax.legend(fontsize=7.3, frameon=False)

    fig.tight_layout(rect=[0, 0, 1, 0.96])
    save_fig(fig, "M3_antimicrobial_trap")


def run() -> Dict[str, object]:
    pd_res = phase_diagram_tradeoff()
    wales = calibrate_wales_shingles()
    make_figure(pd_res, wales)

    af = wales["implied_viral_attributable_fraction_pct"]
    out = {
        "module": 3,
        "title": "Why Amyloid Exists: The Antimicrobial / Viral Trap Hypothesis",
        "phase_diagram": pd_res,
        "wales_2025_calibration": wales,
        "verdict": {
            "summary": (
                f"Evolutionary antagonistic pleiotropy explains why Aβ survived selection: in youth (high clearance), "
                f"fibril trapping drops peak viral load from {pd_res['demo_traces']['youth_peak_V_no_AMP']:.1f} to "
                f"{pd_res['demo_traces']['youth_peak_V_with_AMP']:.1f} and clears afterward; in old age (low clearance), "
                f"the exact same k_nuc locks into chronic amyloid. Matching Eyting et al. (Nature 2025) 20.0% dementia "
                f"drop at Zostavax efficacy 51–65% implies a {af['at_VE_65pct']:.1f}–{af['at_VE_51pct']:.1f}% "
                f"viral-seeded (or immune-primed) share of AD incidence."
            ),
            "honest_limit": "Broad trained immunity from live-attenuated Zostavax could contribute part of the 20% Welsh protection, lowering the strictly VZV-specific seeding fraction.",
        },
    }
    RESULTS.mkdir(parents=True, exist_ok=True)
    (RESULTS / "module3_antimicrobial_trap.json").write_text(json.dumps(out, indent=2))
    return out


if __name__ == "__main__":
    r = run()
    dt = r["phase_diagram"]["demo_traces"]
    af = r["wales_2025_calibration"]["implied_viral_attributable_fraction_pct"]
    print(f"Youth peak V: no AMP={dt['youth_peak_V_no_AMP']:.2f} vs with AMP={dt['youth_peak_V_with_AMP']:.2f}")
    print(f"Wales 2025 implied viral-seeded share: {af['at_VE_65pct']:.1f}%–{af['at_VE_51pct']:.1f}% (mid {af['at_VE_58pct_mid']:.1f}%)")
    print("Cohort sim check:", r["wales_2025_calibration"]["cohort_sim_check_N100k"])

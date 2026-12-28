#!/usr/bin/env python3
"""
IN_SILICO_DIGITAL_PATIENT_THEORY_REQUIRES_CLINICAL_VALIDATION

Nonlinear 4-Region Braak Connectome Digital Brain Simulator & Virtual Patient Laboratory.
Tests four neurobiological extensions beyond the straight-line AM1-AM8 cascade:
  1. Direct soluble A-beta oligomer synaptotoxicity (Theorem AM9)
  2. Logistic regional tau carrying-capacity saturation (Theorem AM10)
  3. 4-region Braak anatomical network propagation delay (Theorem AM11)
  4. Nonlinear Hill cognitive-reserve tipping point (Theorem AM12)

IMPORTANT: All virtual patient trajectories and intervention outcomes generated here
are IN SILICO THEORETICAL SIMULATIONS grounded in published neurobiology structure
(Braak 1991, Shankar 2008, Stern 2012, Vogel 2020) and require prospective clinical
validation in real human longitudinal cohorts.
"""

from __future__ import annotations

import json
import math
from dataclasses import dataclass
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
RESULTS_PATH = ROOT / "results" / "digital_brain_results.json"
FIG_DIR = ROOT / "figures"
FIG_DIR.mkdir(parents=True, exist_ok=True)
RESULTS_PATH.parent.mkdir(parents=True, exist_ok=True)


@dataclass
class BrainParams:
    """Parameters for the 4-region Braak connectome digital patient."""
    alpha_seed: float = 0.085       # Amyloid -> Entorhinal (Braak I-II) tau seeding rate (1/yr)
    alpha_cortical: float = 0.0     # Amyloid facilitation of Braak III-V cortical tau spread (1/yr)
    lam_tau: tuple[float, float, float, float] = (0.14, 0.16, 0.16, 0.14)  # Local autonomous tau amplification
    c_relay: tuple[float, float, float] = (0.24, 0.22, 0.20)               # Connectome relay I->II, II->III, III->IV
    w_cog: tuple[float, float, float, float] = (0.10, 0.25, 0.35, 0.30)    # Regional weights on neural damage
    beta_damage: float = 0.28       # Tau -> cumulative neural damage rate
    gamma_direct: float = 0.0       # Direct soluble Abeta oligomer synaptotoxicity
    other_drift: float = 0.0        # Non-AD co-pathology damage drift (e.g., vascular/TDP-43)
    reserve_R: float = 1.15         # Cognitive reserve inflection point R
    hill_n: float = 3.0             # Steepness of cognitive-reserve tipping cliff
    cdrsb_max: float = 18.0         # Maximum CDR-SB score


def hill_cdrsb(L: float, R: float, n: float = 3.0, cmax: float = 18.0) -> float:
    """AM12 nonlinear cognitive-reserve mapping from cumulative damage L to CDR-SB (0-18)."""
    if L <= 0.0:
        return 0.0
    ln = L ** n
    return cmax * ln / (R ** n + ln)


def simulate_patient(
    p: BrainParams,
    t_total: float = 22.0,
    dt: float = 0.02,
    t_treat: float | None = None,
    kappa_amyloid: float = 0.0,
    tau_suppression: float = 0.0,
) -> dict[str, np.ndarray]:
    """
    RK4 integration of a single in-silico digital patient over [0, t_total].
    State y = [A, T1, T2, T3, T4, L_damage].
    At t >= t_treat:
      - Amyloid decays at rate kappa_amyloid (rapid plaque clearance).
      - Local tau amplification & relay reduced by fraction tau_suppression.
    """
    n_steps = int(round(t_total / dt))
    t_arr = np.linspace(0.0, t_total, n_steps + 1)
    y = np.zeros((n_steps + 1, 6), dtype=float)
    y[0, 0] = 1.0  # Normalized amyloid-positive burden A(0) = 1.0

    def deriv(t: float, s: np.ndarray) -> np.ndarray:
        A, T1, T2, T3, T4, L = s
        treating = (t_treat is not None) and (t >= t_treat)
        dA = -kappa_amyloid * A if treating else 0.0
        tau_scale = (1.0 - tau_suppression) if treating else 1.0

        l1, l2, l3, l4 = [tau_scale * x for x in p.lam_tau]
        c12, c23, c34 = [tau_scale * x for x in p.c_relay]

        # Logistic carrying-capacity saturation (K_i = 1.0) in each Braak compartment (AM10 + AM11)
        dT1 = (p.alpha_seed * A + l1 * T1) * max(0.0, 1.0 - T1)
        dT2 = (c12 * T1 + (l2 + p.alpha_cortical * A) * T2) * max(0.0, 1.0 - T2)
        dT3 = (c23 * T2 + (l3 + p.alpha_cortical * A) * T3) * max(0.0, 1.0 - T3)
        dT4 = (c34 * T3 + l4 * T4) * max(0.0, 1.0 - T4)

        w1, w2, w3, w4 = p.w_cog
        tau_weighted = w1 * T1 + w2 * T2 + w3 * T3 + w4 * T4
        dL = p.beta_damage * tau_weighted + p.gamma_direct * A + p.other_drift
        return np.array([dA, dT1, dT2, dT3, dT4, dL], dtype=float)

    for i in range(n_steps):
        ti = t_arr[i]
        si = y[i]
        k1 = deriv(ti, si)
        k2 = deriv(ti + 0.5 * dt, si + 0.5 * dt * k1)
        k3 = deriv(ti + 0.5 * dt, si + 0.5 * dt * k2)
        k4 = deriv(ti + dt, si + dt * k3)
        y[i + 1] = np.clip(si + (dt / 6.0) * (k1 + 2.0 * k2 + 2.0 * k3 + k4), 0.0, 100.0)

    cdrsb = np.array([hill_cdrsb(L, p.reserve_R, p.hill_n, p.cdrsb_max) for L in y[:, 5]])
    return {
        "t": t_arr,
        "A": y[:, 0],
        "T1": y[:, 1],
        "T2": y[:, 2],
        "T3": y[:, 3],
        "T4": y[:, 4],
        "L": y[:, 5],
        "cdrsb": cdrsb,
    }


def run_trial_comparison(
    p: BrainParams,
    t_entry: float,
    tau_dur: float = 1.5,
    kappa_amyloid: float = 4.0,
    tau_suppression: float = 0.0,
    dt: float = 0.02,
) -> dict[str, float]:
    """Compare placebo vs treated digital twin over [t_entry, t_entry + tau_dur]."""
    t_end = t_entry + tau_dur
    plac = simulate_patient(p, t_total=t_end, dt=dt, t_treat=None)
    tr = simulate_patient(
        p, t_total=t_end, dt=dt, t_treat=t_entry,
        kappa_amyloid=kappa_amyloid, tau_suppression=tau_suppression,
    )
    i0 = int(round(t_entry / dt))
    i_6m = int(round((t_entry + 0.5) / dt))
    i1 = len(plac["t"]) - 1

    base_cdrsb = float(plac["cdrsb"][i0])
    d_plac = float(plac["cdrsb"][i1] - plac["cdrsb"][i0])
    d_tr = float(tr["cdrsb"][i1] - tr["cdrsb"][i0])
    d_plac_6m = float(plac["cdrsb"][i_6m] - plac["cdrsb"][i0])
    d_tr_6m = float(tr["cdrsb"][i_6m] - tr["cdrsb"][i0])

    rcs_18m = (1.0 - d_tr / d_plac) if d_plac > 1e-6 else 0.0
    rcs_6m = (1.0 - d_tr_6m / d_plac_6m) if d_plac_6m > 1e-6 else 0.0
    return {
        "t_entry": round(t_entry, 2),
        "baseline_cdrsb": round(base_cdrsb, 3),
        "baseline_T1": round(float(plac["T1"][i0]), 3),
        "baseline_T3": round(float(plac["T3"][i0]), 3),
        "placebo_delta_cdrsb": round(d_plac, 3),
        "treated_delta_cdrsb": round(d_tr, 3),
        "abs_benefit_cdrsb": round(d_plac - d_tr, 3),
        "rcs_18m": round(rcs_18m, 4),
        "rcs_6m": round(rcs_6m, 4),
    }


def main() -> None:
    base_p = BrainParams()

    # Find canonical early-symptomatic entry time where baseline CDR-SB ~ 3.2 (matching CLARITY AD)
    ref_traj = simulate_patient(base_p, t_total=20.0, dt=0.02)
    idx_early = int(np.argmin(np.abs(ref_traj["cdrsb"] - 3.2)))
    t_early = float(ref_traj["t"][idx_early])

    # -----------------------------------------------------------------------
    # EXPERIMENT 1: Direct Amyloid Synaptotoxicity Sweep (AM9 vs AM11)
    # -----------------------------------------------------------------------
    gamma_grid = [0.0, 0.02, 0.05, 0.10, 0.18, 0.30]
    exp1_rows = []
    for g in gamma_grid:
        pg = BrainParams(gamma_direct=g)
        # Match entry at baseline CDR-SB ~ 3.2 for fair clinical comparison
        tr_g = simulate_patient(pg, t_total=20.0, dt=0.02)
        t_ent = float(tr_g["t"][int(np.argmin(np.abs(tr_g["cdrsb"] - 3.2)))])
        res = run_trial_comparison(pg, t_entry=t_ent, tau_dur=1.5, kappa_amyloid=4.0)
        res["gamma_direct"] = g
        exp1_rows.append(res)

    # -----------------------------------------------------------------------
    # Calibrated Proximal-Amyloid Connectome (Model II):
    # Pure Braak-I trigger (gamma=0, alpha_cortical=0) collapses to 0.13% at CDR-SB=3.2!
    # Adding modest cortical Abeta facilitation (alpha_cortical=0.12) + modest direct
    # synaptotoxicity (gamma_direct=0.05) reproduces CLARITY AD (~28% at CDR-SB=3.2).
    # -----------------------------------------------------------------------
    prox_p = BrainParams(alpha_cortical=0.12, gamma_direct=0.05)
    prox_traj = simulate_patient(prox_p, t_total=20.0, dt=0.02)
    t_early_prox = float(prox_traj["t"][int(np.argmin(np.abs(prox_traj["cdrsb"] - 3.2)))])

    # -----------------------------------------------------------------------
    # EXPERIMENT 2: Virtual Patient Cohort (N = 1,000 in-silico digital twins, Model II)
    # -----------------------------------------------------------------------
    rng = np.random.default_rng(20261228)
    n_virtual = 1000
    cohort_entry_times = rng.uniform(2.0, 12.5, size=n_virtual)
    cohort_reserves = rng.lognormal(mean=math.log(1.15), sigma=0.22, size=n_virtual)
    cohort_other = rng.uniform(0.0, 0.10, size=n_virtual)

    cohort_base_cdrsb = np.zeros(n_virtual)
    cohort_abs_ben = np.zeros(n_virtual)
    cohort_rcs = np.zeros(n_virtual)
    cohort_stage = []

    for i in range(n_virtual):
        pi = BrainParams(
            alpha_cortical=0.12,
            gamma_direct=0.05,
            reserve_R=float(cohort_reserves[i]),
            other_drift=float(cohort_other[i]),
        )
        out_i = run_trial_comparison(pi, t_entry=float(cohort_entry_times[i]), tau_dur=1.5, kappa_amyloid=4.0, dt=0.05)
        cohort_base_cdrsb[i] = out_i["baseline_cdrsb"]
        cohort_abs_ben[i] = out_i["abs_benefit_cdrsb"]
        cohort_rcs[i] = out_i["rcs_18m"]
        if out_i["baseline_cdrsb"] < 0.5:
            cohort_stage.append("Preclinical (Braak I-II)")
        elif out_i["baseline_cdrsb"] < 4.5:
            cohort_stage.append("Early Symptomatic (Braak III-IV)")
        else:
            cohort_stage.append("Moderate-Late (Braak V-VI)")

    stage_summary = {}
    for st in ["Preclinical (Braak I-II)", "Early Symptomatic (Braak III-IV)", "Moderate-Late (Braak V-VI)"]:
        mask = np.array([s == st for s in cohort_stage])
        stage_summary[st] = {
            "n_virtual": int(np.sum(mask)),
            "median_rcs": round(float(np.median(cohort_rcs[mask])), 4),
            "iqr_rcs": [round(float(np.percentile(cohort_rcs[mask], 25)), 4),
                        round(float(np.percentile(cohort_rcs[mask], 75)), 4)],
            "median_abs_benefit_cdrsb": round(float(np.median(cohort_abs_ben[mask])), 3),
            "p90_rcs": round(float(np.percentile(cohort_rcs[mask], 90)), 4),
            "p10_rcs": round(float(np.percentile(cohort_rcs[mask], 10)), 4),
        }

    # -----------------------------------------------------------------------
    # EXPERIMENT 3: Digital Combination Therapy Lab at Early Symptomatic Entry
    # -----------------------------------------------------------------------
    combo_arms = {
        "pure_braak1_trigger_amyloid_only": run_trial_comparison(
            base_p, t_entry=t_early, kappa_amyloid=4.0, tau_suppression=0.0
        ),
        "anti_amyloid_only": run_trial_comparison(
            prox_p, t_entry=t_early_prox, kappa_amyloid=4.0, tau_suppression=0.0
        ),
        "anti_tau_50pct_only": run_trial_comparison(
            prox_p, t_entry=t_early_prox, kappa_amyloid=0.0, tau_suppression=0.50
        ),
        "dual_amyloid_plus_tau": run_trial_comparison(
            prox_p, t_entry=t_early_prox, kappa_amyloid=4.0, tau_suppression=0.50
        ),
        "dual_with_rosmap_copathology": run_trial_comparison(
            BrainParams(alpha_cortical=0.12, gamma_direct=0.05, other_drift=0.09),
            t_entry=t_early_prox, kappa_amyloid=4.0, tau_suppression=0.50,
        ),
    }

    results = {
        "label": "IN_SILICO_DIGITAL_PATIENT_THEORY_REQUIRES_CLINICAL_VALIDATION",
        "canonical_early_symptomatic_entry_yr_pure_braak1": round(t_early, 2),
        "canonical_early_symptomatic_entry_yr_proximal_model": round(t_early_prox, 2),
        "experiment_1_direct_toxicity_sweep": exp1_rows,
        "experiment_2_virtual_cohort_summary": {
            "n_virtual_patients": n_virtual,
            "seed": 20261228,
            "stages": stage_summary,
        },
        "experiment_3_combination_therapy_early_ad": combo_arms,
    }
    with open(RESULTS_PATH, "w", encoding="utf-8") as f:
        json.dump(results, f, indent=2)

    # -----------------------------------------------------------------------
    # Figures 4, 5, 6 (publication-quality vector PDF + PNG)
    # -----------------------------------------------------------------------
    plt.rcParams.update({
        "font.family": "serif",
        "font.size": 9.5,
        "axes.titlesize": 10.2,
        "axes.labelsize": 9.3,
        "legend.fontsize": 8.0,
        "axes.spines.top": False,
        "axes.spines.right": False,
    })

    # FIGURE 4: AM9 Direct Toxicity vs AM1 vs AM11 Anatomical Network Relay Ceiling
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.1), dpi=300)
    D_vals = np.linspace(0.3, 6.0, 200)
    tau = 1.5
    am1_c = [100 * tau / (2 * d + tau) for d in D_vals]
    am11_c = [100 * (tau ** 2) / (3 * d ** 2 + 3 * d * tau + tau ** 2) for d in D_vals]
    am9_mod = [100 * (0.5 * tau ** 2 + 0.5 * tau) / (d * tau + 0.5 * tau ** 2 + 0.5 * tau) for d in D_vals]
    am9_hi = [100 * (0.5 * tau ** 2 + 1.5 * tau) / (d * tau + 0.5 * tau ** 2 + 1.5 * tau) for d in D_vals]

    ax1.plot(D_vals, am9_hi, color="#922b21", lw=2.0, ls="-.", label=r"AM9 strong direct A$\beta$ toxicity")
    ax1.plot(D_vals, am9_mod, color="#e67e22", lw=1.9, ls="--", label=r"AM9 moderate direct A$\beta$ toxicity")
    ax1.plot(D_vals, am1_c, color="#1b4f72", lw=2.2, label=r"AM1 1-region ceiling: $\tau/(2D+\tau)$")
    ax1.plot(D_vals, am11_c, color="#196f3d", lw=2.1, ls=":", label=r"AM11 2-region relay: $\tau^2/(3D^2+3D\tau+\tau^2)$")
    ax1.axhspan(27.1, 35.6, color="#d6eaf8", alpha=0.45, label="CLARITY AD – TRAILBLAZER-ALZ 2 (27–36%)")
    ax1.set_xlabel("Preclinical tau-accumulation duration $D$ (years)")
    ax1.set_ylabel("18-month relative clinical slowing (%)")
    ax1.set_title("A. Direct Toxicity (AM9) vs. Network Relay (AM11)")
    ax1.set_xlim(0.3, 6.0)
    ax1.set_ylim(0, 88)
    ax1.legend(loc="upper right", frameon=True, framealpha=0.93)
    ax1.grid(alpha=0.22)

    # Panel B: Digital brain Experiment 1 (6-month vs 18-month slowing across gamma_direct)
    gs = [r["gamma_direct"] for r in exp1_rows]
    r18 = [100 * r["rcs_18m"] for r in exp1_rows]
    r6 = [100 * r["rcs_6m"] for r in exp1_rows]
    ax2.plot(gs, r18, "o-", color="#1b4f72", lw=2.1, ms=6, label="18-month slowing (in silico)")
    ax2.plot(gs, r6, "s--", color="#b03a2e", lw=1.9, ms=5.5, label="6-month slowing (early-separation signature)")
    ax2.set_xlabel(r"Direct soluble A$\beta$ synaptotoxicity weight $\gamma$")
    ax2.set_ylabel("Simulated relative clinical slowing (%)")
    ax2.set_title("B. Testable Signature of Direct A$\\beta$ Toxicity (In Silico)")
    ax2.set_ylim(0, 88)
    ax2.legend(loc="upper left", frameon=True, framealpha=0.93)
    ax2.grid(alpha=0.22)

    fig.tight_layout()
    fig.savefig(FIG_DIR / "fig4_direct_toxicity_and_network_ceiling.pdf", bbox_inches="tight")
    fig.savefig(FIG_DIR / "fig4_direct_toxicity_and_network_ceiling.png", bbox_inches="tight", dpi=240)
    plt.close(fig)

    # FIGURE 5: 4-Region Braak Connectome Trajectories & Nonlinear Reserve Cliff (AM10, AM11, AM12)
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.1), dpi=300)
    t_grid = ref_traj["t"]
    ax1.plot(t_grid, ref_traj["T1"], color="#1b4f72", lw=2.1, label="Braak I–II (Entorhinal / MTL)")
    ax1.plot(t_grid, ref_traj["T2"], color="#2e86c1", lw=2.0, label="Braak III–IV (Limbic / Inf. Temp.)")
    ax1.plot(t_grid, ref_traj["T3"], color="#e67e22", lw=2.0, label="Braak V (Association Cortex)")
    ax1.plot(t_grid, ref_traj["T4"], color="#922b21", lw=2.0, label="Braak VI (Global Neocortex)")
    ax1.axhline(1.0, color="#555555", ls=":", lw=1.0)
    ax1.axvline(t_early, color="#5b2c6f", ls="--", lw=1.2)
    ax1.text(t_early + 0.25, 0.12, f"Early AD entry\n(t = {t_early:.1f} yr)", fontsize=7.8, color="#5b2c6f")
    ax1.set_xlabel("Years since amyloid positivity")
    ax1.set_ylabel("Regional tau burden (fraction of capacity $K_i$)")
    ax1.set_title("A. 4-Region Braak Connectome & Saturation (In Silico)")
    ax1.set_xlim(0, 20)
    ax1.set_ylim(0, 1.08)
    ax1.legend(loc="upper left", frameon=True, framealpha=0.93)
    ax1.grid(alpha=0.22)

    # Panel B: Cognitive-reserve tipping cliff (Low vs Medium vs High Reserve)
    for R_val, col, lbl in [
        (0.85, "#922b21", "Low reserve ($R = 0.85$)"),
        (1.15, "#1b4f72", "Median reserve ($R = 1.15$)"),
        (1.55, "#196f3d", "High reserve ($R = 1.55$)"),
    ]:
        tr_r = simulate_patient(BrainParams(reserve_R=R_val), t_total=20.0, dt=0.02)
        ax2.plot(tr_r["t"], tr_r["cdrsb"], color=col, lw=2.1, label=lbl)
    ax2.axhspan(0, 0.5, color="#eafaf1", alpha=0.6, label="Silent compensation plateau")
    ax2.set_xlabel("Years since amyloid positivity")
    ax2.set_ylabel("Virtual CDR-SB impairment (0–18)")
    ax2.set_title("B. Nonlinear Cognitive-Reserve Tipping Cliff (AM12)")
    ax2.set_xlim(0, 20)
    ax2.set_ylim(0, 18.2)
    ax2.legend(loc="upper left", frameon=True, framealpha=0.93)
    ax2.grid(alpha=0.22)

    fig.tight_layout()
    fig.savefig(FIG_DIR / "fig5_digital_patient_trajectories_and_cliff.pdf", bbox_inches="tight")
    fig.savefig(FIG_DIR / "fig5_digital_patient_trajectories_and_cliff.png", bbox_inches="tight", dpi=240)
    plt.close(fig)

    # FIGURE 6: Virtual Cohort (N=1,000) Heterogeneity & Digital Combination Therapy Lab
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.1), dpi=300)
    sc = ax1.scatter(cohort_base_cdrsb, cohort_abs_ben, c=100 * cohort_rcs,
                     cmap="viridis", s=12, alpha=0.65, edgecolors="none", vmin=0, vmax=60)
    cbar = fig.colorbar(sc, ax=ax1, pad=0.02)
    cbar.set_label("Individual 18-mo relative slowing (%)")
    ax1.set_xlabel("Baseline virtual CDR-SB at trial entry")
    ax1.set_ylabel("Individual 18-month CDR-SB saved")
    ax1.set_title("A. Inverted-U Benefit Across 1,000 Digital Patients (In Silico)")
    ax1.set_xlim(0, 14)
    ax1.grid(alpha=0.22)

    # Panel B: Digital combination therapy comparison
    arm_labels = [
        "Pure Braak-I\nTrigger Only",
        "Anti-Amyloid\n(Proximal)",
        "Anti-Tau (50%)\nOnly",
        "Dual Amyloid\n+ Anti-Tau",
        "Dual + ROSMAP\nCo-Pathology",
    ]
    arm_keys = [
        "pure_braak1_trigger_amyloid_only",
        "anti_amyloid_only",
        "anti_tau_50pct_only",
        "dual_amyloid_plus_tau",
        "dual_with_rosmap_copathology",
    ]
    arm_vals = [100 * combo_arms[k]["rcs_18m"] for k in arm_keys]
    arm_cols = ["#922b21", "#2e86c1", "#e67e22", "#196f3d", "#7f8c8d"]
    x_a = np.arange(len(arm_labels))
    ax2.bar(x_a, arm_vals, color=arm_cols, width=0.58, edgecolor="white")
    ax2.set_xticks(x_a)
    ax2.set_xticklabels(arm_labels, fontsize=7.6)
    ax2.set_ylabel("Simulated 18-month CDR-SB slowing (%)")
    ax2.set_title("B. In-Silico Intervention Lab (Early AD, CDR-SB ~ 3.2)")
    ax2.set_ylim(0, 52)
    for i, v in enumerate(arm_vals):
        ax2.text(i, v + 1.8, f"{v:.1f}%", ha="center", va="bottom", fontsize=8.5, fontweight="bold")
    ax2.grid(axis="y", alpha=0.22)

    fig.tight_layout()
    fig.savefig(FIG_DIR / "fig6_virtual_cohort_stage_and_combo.pdf", bbox_inches="tight")
    fig.savefig(FIG_DIR / "fig6_virtual_cohort_stage_and_combo.png", bbox_inches="tight", dpi=240)
    plt.close(fig)

    print("Saved digital brain results:", RESULTS_PATH)
    print("Generated figures 4-6 in:", FIG_DIR)


if __name__ == "__main__":
    main()

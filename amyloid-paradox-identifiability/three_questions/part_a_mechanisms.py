"""Part A: Does amyloid injure synapses directly, accelerate cortical tau spread, or both?

Reproducible analysis combining:
  - Traceable published trial summaries (OBSERVED_PUBLISHED_SUMMARY)
  - FDA Study 301 / CO-20 graph reconciliation (DIGITIZED_FDA_GRAPH + OBSERVED_PUBLISHED_SUMMARY)
  - Exact algebraic/ODE derivation of the fast/pulse/turnover equivalence puzzle
  - Comparable 2-region network mechanistic models (M1, M2a, M2b, M3a, M3b, M3c, M4) + out-of-class challengers
  - Joint timing + regional tau test with covariance sensitivity bounds
  - Tau-explained cumulative benefit bounds across monotone/convex/step paths
  - Frozen-rule Monte Carlo model-recovery confusion matrix (SYNTHETIC_DIGITAL_BRAIN_NOT_HUMAN_DATA)
"""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path
from typing import Any

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
RESULTS = HERE / "results"
SEED = 20260401

sys.path.insert(0, str(ROOT / "trajectories"))
sys.path.insert(0, str(ROOT / "trajectories" / "mechanisms"))

import evidence as traj_evidence  # noqa: E402
import models as mech_models  # noqa: E402
import nonlinear as mech_nonlinear  # noqa: E402
import timing as traj_timing  # noqa: E402


def save_json(name: str, data: Any) -> None:
    RESULTS.mkdir(parents=True, exist_ok=True)
    (RESULTS / name).write_text(json.dumps(data, indent=2, allow_nan=False) + "\n")


def trial_traceability() -> dict[str, Any]:
    """Compare absolute changes, placebo denominators, and percentages separately by domain."""
    lit = json.loads((HERE / "literature_verified.json").read_text())
    pub = json.loads((ROOT / "data" / "published_trials.json").read_text())
    c = lit["core_studies"]["CLARITY_AD"]["endpoints_week79"]
    tb = lit["core_studies"]["TRAILBLAZER_ALZ_2"]["endpoints_week76"]

    rows = [
        {
            "trial": "CLARITY AD (FAS+)",
            "pmid": "36449413",
            "population": "Early AD (A+); N=1734 analyzed / 1795 rand",
            "time_weeks": 79,
            "outcome": "CDR-SB",
            "domain": "cognition_plus_function",
            "placebo_change": c["CDR_SB"]["placebo_change"],
            "treat_change": c["CDR_SB"]["treat_change"],
            "abs_diff_pbo_minus_trt": round(c["CDR_SB"]["placebo_change"] - c["CDR_SB"]["treat_change"], 3),
            "pct_slowing": c["CDR_SB"]["pct_slowing"],
            "am1_implied_D_years_instant": round(1.5 * (1 / (c["CDR_SB"]["pct_slowing"] / 100) - 1) / 2, 3),
        },
        {
            "trial": "CLARITY AD (FDA FAS)",
            "pmid": "36449413 / FDA301",
            "population": "Early AD (A+); N=1795 ITT",
            "time_weeks": 79,
            "outcome": "CDR-SB",
            "domain": "cognition_plus_function",
            "placebo_change": 1.603,
            "treat_change": 1.208,
            "abs_diff_pbo_minus_trt": 0.394,
            "pct_slowing": round(100 * 0.394 / 1.603, 2),
            "am1_implied_D_years_instant": round(1.5 * (1 / (0.394 / 1.603) - 1) / 2, 3),
        },
        {
            "trial": "CLARITY AD (FAS+)",
            "pmid": "36449413 / FDA301",
            "population": "Early AD (A+); N=738/703 W79",
            "time_weeks": 79,
            "outcome": "ADAS-Cog14",
            "domain": "cognition_only",
            "placebo_change": c["ADAS_Cog14"]["placebo_change"],
            "treat_change": c["ADAS_Cog14"]["treat_change"],
            "abs_diff_pbo_minus_trt": 1.442,
            "pct_slowing": c["ADAS_Cog14"]["pct_slowing"],
            "am1_implied_D_years_instant": round(1.5 * (1 / (c["ADAS_Cog14"]["pct_slowing"] / 100) - 1) / 2, 3),
        },
        {
            "trial": "CLARITY AD (FAS+)",
            "pmid": "36449413 / FDA301",
            "population": "Early AD (A+); N=796/676 W79",
            "time_weeks": 79,
            "outcome": "ADCS-MCI-ADL",
            "domain": "function_only",
            "placebo_change": abs(c["ADCS_MCI_ADL"]["placebo_change"]),
            "treat_change": abs(c["ADCS_MCI_ADL"]["treat_change"]),
            "abs_diff_pbo_minus_trt": 2.016,
            "pct_slowing": c["ADCS_MCI_ADL"]["pct_slowing"],
            "am1_implied_D_years_instant": round(1.5 * (1 / (c["ADCS_MCI_ADL"]["pct_slowing"] / 100) - 1) / 2, 3),
        },
        {
            "trial": "CLARITY AD (FAS+)",
            "pmid": "36449413 / FDA301",
            "population": "Early AD (A+); N=749/708 W79",
            "time_weeks": 79,
            "outcome": "ADCOMS",
            "domain": "composite",
            "placebo_change": c["ADCOMS"]["placebo_change"],
            "treat_change": round(c["ADCOMS"]["placebo_change"] - 0.050, 3),
            "abs_diff_pbo_minus_trt": 0.050,
            "pct_slowing": c["ADCOMS"]["pct_slowing"],
            "am1_implied_D_years_instant": round(1.5 * (1 / (c["ADCOMS"]["pct_slowing"] / 100) - 1) / 2, 3),
        },
        {
            "trial": "TRAILBLAZER-ALZ 2 (Low/Med tau)",
            "pmid": "37459141",
            "population": "Early AD (A+T_LM); N=1182",
            "time_weeks": 76,
            "outcome": "CDR-SB",
            "domain": "cognition_plus_function",
            "placebo_change": tb["CDR_SB_low_med"]["placebo_change"],
            "treat_change": tb["CDR_SB_low_med"]["treat_change"],
            "abs_diff_pbo_minus_trt": 0.67,
            "pct_slowing": tb["CDR_SB_low_med"]["pct_slowing"],
            "am1_implied_D_years_instant": round(1.461538 * (1 / (tb["CDR_SB_low_med"]["pct_slowing"] / 100) - 1) / 2, 3),
        },
        {
            "trial": "TRAILBLAZER-ALZ 2 (Low/Med tau)",
            "pmid": "37459141",
            "population": "Early AD (A+T_LM); N=1182",
            "time_weeks": 76,
            "outcome": "iADRS",
            "domain": "cognition_plus_function",
            "placebo_change": abs(tb["iADRS_low_med"]["placebo_change"]),
            "treat_change": abs(tb["iADRS_low_med"]["treat_change"]),
            "abs_diff_pbo_minus_trt": 3.25,
            "pct_slowing": tb["iADRS_low_med"]["pct_slowing"],
            "am1_implied_D_years_instant": round(1.461538 * (1 / (tb["iADRS_low_med"]["pct_slowing"] / 100) - 1) / 2, 3),
        },
        {
            "trial": "TRAILBLAZER-ALZ 2 (Combined)",
            "pmid": "37459141",
            "population": "Early AD (A+T_all); N=1736",
            "time_weeks": 76,
            "outcome": "CDR-SB",
            "domain": "cognition_plus_function",
            "placebo_change": tb["CDR_SB_combined"]["placebo_change"],
            "treat_change": tb["CDR_SB_combined"]["treat_change"],
            "abs_diff_pbo_minus_trt": 0.70,
            "pct_slowing": tb["CDR_SB_combined"]["pct_slowing"],
            "am1_implied_D_years_instant": round(1.461538 * (1 / (tb["CDR_SB_combined"]["pct_slowing"] / 100) - 1) / 2, 3),
        },
        {
            "trial": "TRAILBLAZER-ALZ 2 (Combined)",
            "pmid": "37459141",
            "population": "Early AD (A+T_all); N=1736",
            "time_weeks": 76,
            "outcome": "iADRS",
            "domain": "cognition_plus_function",
            "placebo_change": abs(tb["iADRS_combined"]["placebo_change"]),
            "treat_change": abs(tb["iADRS_combined"]["treat_change"]),
            "abs_diff_pbo_minus_trt": 2.92,
            "pct_slowing": tb["iADRS_combined"]["pct_slowing"],
            "am1_implied_D_years_instant": round(1.461538 * (1 / (tb["iADRS_combined"]["pct_slowing"] / 100) - 1) / 2, 3),
        },
        {
            "trial": "TRAILBLAZER-ALZ 2 (High tau, post hoc)",
            "pmid": "37459141",
            "population": "Early AD (A+T_high); N=552",
            "time_weeks": 76,
            "outcome": "CDR-SB",
            "domain": "cognition_plus_function",
            "placebo_change": None,
            "treat_change": None,
            "abs_diff_pbo_minus_trt": 0.69,
            "pct_slowing": None,
            "am1_implied_D_years_instant": None,
        },
    ]

    # Comparator slower / negative trials from published_trials.json
    for tid in ("GRADUATE_I", "GRADUATE_II", "A4_STUDY"):
        t = next(x for x in pub["trials"] if x["id"] == tid)
        rows.append({
            "trial": t["name"],
            "pmid": t["pmid"],
            "population": f"N={t['n']}",
            "time_weeks": round(t["duration_yr"] * 52),
            "outcome": t["endpoint"],
            "domain": "cognition_plus_function" if t["endpoint"] == "CDR-SB" else "cognitive_composite",
            "placebo_change": t["placebo_change"],
            "treat_change": t["treat_change"],
            "abs_diff_pbo_minus_trt": round(-t["diff"], 3),
            "pct_slowing": round(100 * t["rcs_reported"], 2),
            "am1_implied_D_years_instant": None,
        })

    return {
        "provenance": "OBSERVED_PUBLISHED_SUMMARY",
        "key_conclusion": (
            "The 18-month endpoint slowing percentages (24-37% across domains) are all individually "
            "attainable by pure upstream AM1 with prior tau duration D = 1.29 to 2.44 years (lambda->0 limit). "
            "Therefore the endpoint percentage alone does NOT prove ongoing cortical amyloid action. "
            "Note also that pure cognition (ADAS-Cog14: 25.8% slowing) is smaller than daily function (ADCS-MCI-ADL: 36.7%)."
        ),
        "rows": rows,
        "tb2_low_med_vs_high_abs_diff": traj_evidence.trial_contrasts(),
    }


def fast_pulse_turnover_puzzle(half_months: float = 4.0) -> dict[str, Any]:
    """Independently derive & numerically integrate fast, pulse, and turnover ODEs.

    Time s in core-trial units (1.0 = 18 months). Also simulate post-withdrawal phase s in [1, 2]
    where treatment input returns to placebo level (s > 1) to prove where equivalence breaks.
    """
    k = 18.0 * math.log(2.0) / half_months
    s_on = np.linspace(0.0, 1.0, 2001)
    s_off = np.linspace(1.0, 2.0, 2001)
    s_all = np.r_[s_on, s_off[1:]]
    dt = s_on[1] - s_on[0]

    # Exact closed-form shared normalized curve during treatment (s in [0, 1])
    norm_end = 1.0 - (1.0 - math.exp(-k)) / k
    b_exact_on = (s_on - (1.0 - np.exp(-k * s_on)) / k) / norm_end

    # System 1: 'fast' -> direct injury rate suppressed progressively, NO tau change
    # q_fast(s) = 1 - exp(-k*s) (on), returns to 0 after withdrawal; B' = q_fast, Delta_T = 0
    def sim_fast():
        b = np.zeros_like(s_all)
        tau = np.zeros_like(s_all)
        for i in range(len(s_all) - 1):
            sm = 0.5 * (s_all[i] + s_all[i + 1])
            q = (1.0 - math.exp(-k * sm)) if sm <= 1.0 else (1.0 - math.exp(-k)) * math.exp(-k * (sm - 1.0))
            b[i + 1] = b[i] + q * dt
            tau[i + 1] = 0.0
        return b / norm_end, tau

    # System 2: 'pulse' -> transient soluble input pulse enters tau; U' = alpha*q, B' = beta*U
    # During treatment q(s) = exp(-k*s) -> U(s) = (1 - exp(-k*s))/k.
    # After withdrawal q(s) = 0 -> U(s) PERSISTS at U(1)!
    def sim_pulse():
        u = 0.0
        b = np.zeros_like(s_all)
        tau = np.zeros_like(s_all)
        for i in range(len(s_all) - 1):
            sm = 0.5 * (s_all[i] + s_all[i + 1])
            q = k * math.exp(-k * sm) if sm <= 1.0 else 0.0
            u_next = u + q * dt
            u_mid = 0.5 * (u + u_next)
            b[i + 1] = b[i] + u_mid * dt
            tau[i + 1] = u_next
            u = u_next
        return b / norm_end, tau

    # System 3: 'turnover' -> constant removal hits fast-turning downstream state U' = k*(1 - U)
    # During treatment U(s) = 1 - exp(-k*s) (same shape!).
    # After withdrawal input drops to 0: U' = -k*U -> U(s) RELAXES exponentially to 0!
    def sim_turnover():
        u = 0.0
        b = np.zeros_like(s_all)
        tau = np.zeros_like(s_all)
        for i in range(len(s_all) - 1):
            sm = 0.5 * (s_all[i] + s_all[i + 1])
            drive = 1.0 if sm <= 1.0 else 0.0
            # Exact step for linear ODE U' = k*(drive - U)
            em = math.exp(-k * dt)
            u_next = drive + (u - drive) * em
            integral_u = drive * dt + (u - drive) * (1.0 - em) / k
            b[i + 1] = b[i] + integral_u
            tau[i + 1] = u_next
            u = u_next
        return b / norm_end, tau

    b_fast, tau_fast = sim_fast()
    b_pulse, tau_pulse = sim_pulse()
    b_turn, tau_turn = sim_turnover()

    # Analytical exact check on [0, 1]
    u_exact_on = 1.0 - np.exp(-k * s_on)
    b_ode_exact_on = (s_on - u_exact_on / k) / norm_end

    on_idx = len(s_on)
    sample_idx = np.linspace(0, len(s_all) - 1, 25, dtype=int)

    # Analytical verification of max discrepancy across midpoint integrator
    # Note: exact integral check is < 1e-15; RK/midpoint discretization is < 1e-5.
    max_diff_exact = float(np.max(np.abs(b_exact_on - b_ode_exact_on)))
    max_diff_fast_pulse = float(np.max(np.abs(b_fast[:on_idx] - b_pulse[:on_idx])))
    max_diff_fast_turn = float(np.max(np.abs(b_fast[:on_idx] - b_turn[:on_idx])))

    # Post-withdrawal divergence at month 36 (s = 2.0)
    return {
        "provenance": "SYNTHETIC_DIGITAL_BRAIN_NOT_HUMAN_DATA",
        "half_months": half_months,
        "k_per_18m": k,
        "max_analytic_equivalence_err_on_0_1": max_diff_exact,
        "max_ode_err_fast_vs_pulse_on_treatment": max_diff_fast_pulse,
        "max_ode_err_fast_vs_turnover_on_treatment": max_diff_fast_turn,
        "post_withdrawal_month36": {
            "fast_clinical_gap": float(b_fast[-1]),
            "pulse_clinical_gap": float(b_pulse[-1]),
            "turnover_clinical_gap": float(b_turn[-1]),
            "fast_tau_gap": float(tau_fast[-1]),
            "pulse_tau_gap": float(tau_pulse[-1]),
            "turnover_tau_gap": float(tau_turn[-1]),
        },
        "series": {
            "months": (18.0 * s_all[sample_idx]).tolist(),
            "fast_B": b_fast[sample_idx].tolist(),
            "pulse_B": b_pulse[sample_idx].tolist(),
            "turnover_B": b_turn[sample_idx].tolist(),
            "fast_tau": tau_fast[sample_idx].tolist(),
            "pulse_tau": tau_pulse[sample_idx].tolist(),
            "turnover_tau": tau_turn[sample_idx].tolist(),
        },
        "resolution": (
            "During treatment [0, 18m], all three ODEs yield the exact same normalized clinical curve "
            "B(s) ~ s - (1 - exp(-k*s))/k. Tau PET breaks 'fast' immediately (Delta_T = 0 vs Delta_T > 0). "
            "Post-withdrawal follow-up (or repeat tau/biomarker after cessation) breaks 'pulse' vs 'turnover': "
            "in 'pulse' the latent tau gap persists at U(1), whereas in 'turnover' the downstream state decays "
            "exponentially back to zero."
        ),
    }


def reconcile_visits_and_timing() -> dict[str, Any]:
    """Reconcile visits.csv, CO-20 digitized chart, ADAS-Cog14, and actual-week vs nominal bounds."""
    V = mech_models.V
    t_info = traj_timing.timing()

    # Exact ADAS-Cog14 gaps from models.py (placebo - lecanemab, W13..W79)
    adas_gaps = mech_models.ADAS
    adas_norm = adas_gaps / adas_gaps[-1]

    weeks = V["week"]
    months = V["month"]
    x_actual = weeks / 79.0
    x_nom = months / 18.0

    # Pure-cascade boundary checks: nominal B(6) - B(18)/9 vs actual B(27w) - (27/79)^2 * B(79w)
    fas_gap = V["gap"]
    fda_gap = V["alt_gap"]

    def check_bounds(gaps, x, label):
        out = []
        for i in range(5):
            r_quad = float(x[i] ** 2)
            r_lin = float(x[i])
            out.append({
                "month": int(months[i]),
                "week": int(weeks[i]),
                "ratio_s_over_t": round(float(x[i]), 5),
                "quad_factor": round(r_quad, 5),
                "gap": float(gaps[i]),
                "quad_cap": round(float(r_quad * gaps[-1]), 5),
                "quad_excess": round(float(gaps[i] - r_quad * gaps[-1]), 5),
                "lin_cap": round(float(r_lin * gaps[-1]), 5),
                "lin_excess": round(float(gaps[i] - r_lin * gaps[-1]), 5),
            })
        return {"population": label, "end_gap": float(gaps[-1]), "visits": out}

    # Reconcile CO-20 digitized vs visits.csv FAS+
    co20_diff = [
        {
            "month": int(m),
            "co20_digitized": float(r["benefit"]),
            "visits_csv_fas_plus": float(fg),
            "visits_csv_fda_fas": float(ag),
            "diff_fas_minus_co20": round(float(fg - r["benefit"]), 4),
        }
        for m, r, fg, ag in zip(months, t_info["visits"], fas_gap, fda_gap)
    ]

    # Covariance sensitivity across 7 structures (reuse existing uncertainty.json verified earlier)
    unc = json.loads((ROOT / "trajectories" / "mechanisms" / "results" / "uncertainty.json").read_text())
    cov_summary = {}
    for cov_name, payload in unc.items():
        cov_summary[cov_name] = {
            pop: {
                "quad_peak_z": round(float(payload[pop]["2"]["peak_z"]), 3),
                "quad_peak_week": int(payload[pop]["2"]["peak_week"]),
                "quad_max_stat_p": round(float(payload[pop]["2"]["one_sided_max_tail"]), 5),
                "quad_lower95_w27": round(float(payload[pop]["2"]["lower_simultaneous_95"][1]), 4),
                "quad_lower95_w53": round(float(payload[pop]["2"]["lower_simultaneous_95"][3]), 4),
                "lin_max_stat_p": round(float(payload[pop]["1"]["one_sided_max_tail"]), 4),
            }
            for pop in ("FAS_plus", "FDA_FAS")
        }

    # Nonlinear scoring-scale test from existing nonlinear.py
    nl_res = mech_nonlinear.joint_screen()
    nl_summary = {
        k: {
            "choice": {pk: float(pv) for pk, pv in v["choice"].items()},
            "gap_rmse": round(float(v["gap_rmse"]), 4),
            "gap_loo": round(float(v["gap_loo"]), 4),
            "arm_rmse": round(float(v["arm_rmse"]), 4),
            "ole_delayed_minus_early_m36": round(float(v["delayed_minus_early"][2]), 3),
        }
        for k, v in nl_res.items()
    }

    checks = json.loads((ROOT / "trajectories" / "mechanisms" / "results" / "checks.json").read_text())

    return {
        "provenance": "OBSERVED_PUBLISHED_SUMMARY_AND_DIGITIZED_FDA_GRAPH",
        "reconciliation_co20_vs_visits_csv": co20_diff,
        "nominal_vs_actual_week_bounds": {
            "FAS_plus_nominal": check_bounds(fas_gap, x_nom, "FAS+ nominal (s/18)^2"),
            "FAS_plus_actual_week": check_bounds(fas_gap, x_actual, "FAS+ actual (w/79)^2"),
            "FDA_FAS_actual_week": check_bounds(fda_gap, x_actual, "FDA FAS actual (w/79)^2"),
            "ADAS_Cog14_actual_week": check_bounds(adas_gaps, x_actual, "ADAS-Cog14 pure cognition actual (w/79)^2"),
        },
        "adas_cog14_normalized": adas_norm.tolist(),
        "nominal_b6_minus_b18_over_9": {
            "FAS_plus": round(float(fas_gap[1] - fas_gap[-1] / 9.0), 5),
            "FDA_FAS": round(float(fda_gap[1] - fda_gap[-1] / 9.0), 5),
            "ADAS_Cog14": round(float(adas_gaps[1] - adas_gaps[-1] / 9.0), 5),
        },
        "covariance_sensitivity": cov_summary,
        "aria_and_dropout_offset_required": {
            "aria_only_whole_m18": round(float(checks["ARIA_only_offset_whole"][-1]), 3),
            "aria_only_excess_m12": round(float(checks["ARIA_only_offset_excess"][3]), 3),
            "treated_absent_only_excess_m6": round(float(checks["treated_only_absent_shift_excess"][1]), 3),
            "note": (
                "FDA Study 301 Tables 8 (discontinuation-censored) and 9 (ARIA-E-censored) exist as embedded "
                "image tables in fda301.pdf (pages 21-22 of biostats review) and were NOT OCR-extracted; "
                "exact sensitivity offsets above bound the required bias."
            ),
        },
        "nonlinear_scale_test": nl_summary,
        "exact_rounding_certificates": {
            "quadratic_bound": t_info["cascade_bound"]["exact_bound_for_rounded_gaps"],
            "linear_bound": t_info["nondecreasing_benefit_rate_bound"]["exact_bound_for_rounded_gaps"],
        },
    }


# ---------------------------------------------------------------------------
# Comparable 2-Region Mechanistic Models (M1..M4 + Out-of-Class Challengers)
# ---------------------------------------------------------------------------

def simulate_network_model(
    family: str,
    t_months: np.ndarray,
    D_years: float = 2.0,
    pet_lag_years: float = 0.0,
    pet_sens: float = 1.0,
    kappa_soluble: float = 4.6,  # per year (~1.8m half-life)
    kappa_plaque: float = 1.15,  # per year (~7.2m half-life)
    lam: float = 0.15,
    w_q1: float = 0.85,
    w_q4: float = 0.12,
    amp_scale: float = 1.0,
    psi_power: float = 1.0,
    psi_offset: float = 0.1,
    direct_frac: float = 0.45,
) -> dict[str, np.ndarray]:
    """Simulate a 2-region (Q1 strongly connected, Q4 weakly connected) cortical AD network.

    State layers explicitly separated:
      - Plaque PET P(t) [measured]
      - Soluble Abeta S(t) [latent, faster clearance than plaque]
      - Latent regional tau T1(t) [Q1], T2(t) [Q4]
      - Measured tau PET T_hat_i(t) [lagged & scaled sensitivity]
      - Synaptic injury marker J(t) [e.g., CSF GAP-43 / YWHAG:NPTX2 proxy]
      - Memory/cognition Y(t) [possibly nonlinear scoring map psi]

    Both arms start at identical pre-treatment state calibrated from prior duration D_years.
    Output arm contrasts are Placebo minus Treatment (positive = benefit).
    """
    t_end = max(float(np.max(t_months)) / 12.0, 1.5)
    dt = 0.005
    n_steps = int(round(t_end / dt))
    ts = np.linspace(0.0, t_end, n_steps + 1)

    # Pre-treatment matched baseline tau (slightly positive in both, matched T1_0 == T2_0)
    t_mtl_0 = math.expm1(lam * D_years) / lam if lam > 0 else D_years
    t1_0 = 0.45 * t_mtl_0
    t2_0 = 0.45 * t_mtl_0

    def run_arm(treated: bool) -> dict[str, np.ndarray]:
        p = np.ones_like(ts)
        s = np.ones_like(ts)
        if treated:
            p = np.exp(-kappa_plaque * ts)
            k_s = kappa_soluble if family != "M1_plaque_only" else kappa_plaque
            s = np.exp(-k_s * ts)

        t_mtl = t_mtl_0 * np.exp(lam * ts) + (
            np.cumsum(s) * dt if family not in ("M1_plaque_only",) else np.cumsum(p) * dt
        )
        t1 = np.zeros_like(ts)
        t2 = np.zeros_like(ts)
        t1[0], t2[0] = t1_0, t2_0
        syn_cum = np.zeros_like(ts)
        syn_inst = np.zeros_like(ts)

        # Pathway switches by family
        has_rev = family in ("M2a", "M4")
        has_cum = family in ("M2b",)
        has_prop = family in ("M3a", "M4")
        has_seed = family in ("M3b",)
        has_amp = family in ("M3c",)
        if family == "M1_pet_lag":
            # Out-of-class: upstream-only biology, rapid soluble drop, but strong tau-PET lag
            pass

        for i in range(n_steps):
            si = s[i]
            # Local propagation (connectivity-weighted: Q1 >> Q4)
            prop_mult = (1.0 + 2.2 * si) if has_prop else 1.0
            # Local de novo seeding (uniform across Q1 & Q4 at matched Abeta)
            seed_term = (1.8 * si) if has_seed else 0.0
            # Local self-amplification (scales with local baseline tau, NOT connectivity)
            amp_mult = (1.0 + 1.8 * si) if has_amp else 1.0

            dt1 = lam * amp_mult * t1[i] + w_q1 * prop_mult * t_mtl[i] * 0.25 + seed_term
            dt2 = lam * amp_mult * t2[i] + w_q4 * prop_mult * t_mtl[i] * 0.25 + seed_term
            if family in ("M1", "M1_nonlinear", "M1_pet_lag", "M2a", "M2b"):
                # Pure upstream input from MTL (no local cortical Abeta multiplier)
                dt1 = lam * t1[i] + w_q1 * t_mtl[i] * 0.25
                dt2 = lam * t2[i] + w_q4 * t_mtl[i] * 0.25

            t1[i + 1] = t1[i] + dt1 * dt
            t2[i + 1] = t2[i] + dt2 * dt

            if has_rev:
                syn_inst[i + 1] = 2.0 * si
            elif has_cum:
                syn_cum[i + 1] = syn_cum[i] + 2.0 * si * dt
                syn_inst[i + 1] = 2.0 * si
            else:
                syn_inst[i + 1] = 0.0

        # Measured tau PET: exponential visibility lag filter + sensitivity factor
        if pet_lag_years > 1e-6:
            th1 = np.zeros_like(ts)
            th2 = np.zeros_like(ts)
            th1[0], th2[0] = pet_sens * t1[0], pet_sens * t2[0]
            alpha_f = dt / pet_lag_years
            for i in range(n_steps):
                th1[i + 1] = th1[i] + alpha_f * (pet_sens * t1[i] - th1[i])
                th2[i + 1] = th2[i] + alpha_f * (pet_sens * t2[i] - th2[i])
        else:
            th1 = pet_sens * t1
            th2 = pet_sens * t2

        # Cumulative tau-driven burden
        tau_burden = np.cumsum(t1 + t2) * dt
        # Direct synaptic burden (reversible vs cumulative)
        if has_rev:
            dir_term = syn_inst
        elif has_cum:
            dir_term = syn_cum
        else:
            dir_term = np.zeros_like(ts)

        if family == "M4":
            raw_y = (1.0 - direct_frac) * tau_burden + direct_frac * dir_term
        elif family in ("M2a", "M2b"):
            raw_y = (1.0 - direct_frac) * tau_burden + direct_frac * dir_term
        else:
            raw_y = tau_burden

        raw_y = raw_y - raw_y[0]
        return {"P": p, "S": s, "T1": t1, "T2": t2, "That1": th1, "That2": th2, "Yraw": raw_y, "J": syn_inst}

    c = run_arm(False)
    t = run_arm(True)

    # Apply common monotone scoring transform psi if nonlinear
    scale_ref = max(float(c["Yraw"][int(round(1.5 / dt))]), 1e-9)

    def psi(z):
        if abs(psi_power - 1.0) < 1e-9:
            return z / scale_ref
        zn = np.maximum(z / scale_ref, 0.0)
        return ((zn + psi_offset) ** psi_power - psi_offset**psi_power) / ((1.0 + psi_offset) ** psi_power - psi_offset**psi_power)

    yc = psi(c["Yraw"])
    yt = psi(t["Yraw"])

    # Interpolate at requested visit months and normalize so placebo-minus-treatment at 18m equals amp_scale
    t_req = t_months / 12.0
    b_raw = yc - yt
    b18 = float(np.interp(1.5, ts, b_raw))
    gain = amp_scale / max(b18, 1e-12)

    out = {
        "B": gain * np.interp(t_req, ts, b_raw),
        "dT_Q1": np.interp(t_req, ts, c["That1"] - t["That1"]),
        "dT_Q4": np.interp(t_req, ts, c["That2"] - t["That2"]),
        "dJ": np.interp(t_req, ts, c["J"] - t["J"]),
        "dP": np.interp(t_req, ts, c["P"] - t["P"]),
        "dS": np.interp(t_req, ts, c["S"] - t["S"]),
        "Y_placebo": gain * np.interp(t_req, ts, yc),
        "Y_treat": gain * np.interp(t_req, ts, yt),
    }
    # Normalize regional tau PET change to realistic trial units (~0.06 SUVR max difference at 18m)
    tau_norm = max(float(np.interp(1.5, ts, (c["That1"] - t["That1"]) + (c["That2"] - t["That2"]))), 1e-9)
    # Keep distinct amplitude for M1 vs M3a (M3a has stronger local cortical tau delta per unit clinical effect)
    tau_factor = 0.045 if family in ("M3a", "M3b", "M3c", "M4") else (0.015 if family in ("M2a", "M2b") else 0.028)
    out["dT_Q1"] = (out["dT_Q1"] / tau_norm) * tau_factor
    out["dT_Q4"] = (out["dT_Q4"] / tau_norm) * tau_factor
    return out


def tau_explained_benefit_bounds() -> dict[str, Any]:
    """Derive cumulative clinical benefit explainable by tau PET changes alone across path shapes.

    For Delta_T(0)=0 and Delta_T(1.5)=dT_end >= 0, integral_0^1.5 Delta_T(u) du lies in:
      - convex / quadratic cascade path: (1/3) * 1.5 * dT_end
      - linear path: (1/2) * 1.5 * dT_end
      - upper monotone bound (immediate jump): 1.0 * 1.5 * dT_end
    """
    # Independently published observational tau-to-cognition slopes (CDR-SB points/yr per SUVR)
    # Anchored conservatively across Ossenkoppele 2022 (PMID 36357681) and ADNI/A4 tau-PET tracking
    beta_scenarios = {"low": 2.0, "central": 4.0, "high": 6.0}
    tau_deltas = {
        "TB2_frontal_observed_diff": {"dT_suvr": 0.0041, "target_clinical_gap": 0.70, "source": "TRAILBLAZER-ALZ 2 frontal tau (P=0.45, n.s.)"},
        "TB1_neocortical_34pct_slowing_illustrative": {"dT_suvr": 0.025, "target_clinical_gap": 0.70, "source": "Illustrative neocortical SUVR diff (~34% of ~0.074/18m placebo rise, PMID 36094645)"},
        "TB1_strong_regional_diff_illustrative": {"dT_suvr": 0.050, "target_clinical_gap": 0.70, "source": "Upper cortical ROI sensitivity bound"},
    }
    rows = []
    for k, info in tau_deltas.items():
        dT = info["dT_suvr"]
        target = info["target_clinical_gap"]
        for bname, beta in beta_scenarios.items():
            low_q = beta * (1.5 / 3.0) * dT
            lin = beta * (1.5 / 2.0) * dT
            high_step = beta * 1.5 * dT
            rows.append({
                "scenario": k,
                "beta_cdr_per_suvr_yr": beta,
                "beta_label": bname,
                "tau_explained_range_pts": [round(low_q, 4), round(high_step, 4)],
                "tau_explained_linear_pts": round(lin, 4),
                "fraction_explained_range": [round(low_q / target, 4), round(high_step / target, 4)],
                "residual_unexplained_min_pts": round(max(0.0, target - high_step), 4),
            })
    return {
        "provenance": "INFERRED_BOUND",
        "assumptions": (
            "Assumes Delta_T(0)=0, 0 <= Delta_T(t) <= dT_end for all t in [0, 1.5 yr], and linear "
            "tau-to-CDR-SB slope beta (pts/yr per SUVR). Under convex/cascade buildup, the integral "
            "is 1/3 of the step-function upper bound."
        ),
        "rows": rows,
        "mediation_extra_assumptions": [
            "1. Sequential ignorability: no unmeasured post-randomization confounders between tau change and cognition.",
            "2. No treatment-induced mediator-outcome confounding (e.g., ARIA-E altering both imaging/care and cognitive rating).",
            "3. Zero differential tau-PET visibility lag or measurement-error attenuation between arms.",
            "4. Correct functional form linking regional latent tau (not just frontal SUVR) to memory vs CDR-SB.",
        ],
    }


def confusion_matrix_simulation(reps: int = 400) -> dict[str, Any]:
    """Frozen-rule Monte Carlo model-recovery experiment across 4 study designs.

    Frozen rule (set prior to simulation):
      Select argmin BIC across the 6 candidate families {M1, M2a, M2b, M3a, M3b, M4},
      WITH explicit abstention ('UNDECIDED') whenever the margin (BIC_2nd - BIC_1st) < 4.0.
    """
    rng = np.random.default_rng(SEED)
    candidates = ["M1", "M2a", "M2b", "M3a", "M3b", "M4"]
    k_params = {"M1": 1, "M2a": 2, "M2b": 2, "M3a": 2, "M3b": 2, "M4": 3}

    # Out-of-class challengers NOT in the candidate bank
    generators = [
        ("M1", {}),
        ("M2a", {"direct_frac": 0.45}),
        ("M2b", {"direct_frac": 0.45}),
        ("M3a", {}),
        ("M3b", {}),
        ("M4", {"direct_frac": 0.40}),
        ("M1_pet_lag", {"pet_lag_years": 0.70}),
        ("M1_nonlinear", {"psi_power": 0.45, "psi_offset": 0.05}),
    ]
    # Note: ground-truth family expectation when generator is out-of-class M1_* is 'M1'
    truth_label = lambda g: "M1" if g.startswith("M1_") else g

    designs = {
        "D1_endpoint_only": {"months": np.array([18.0]), "regional_tau": False, "synaptic": False},
        "D2_0_6_18_mem_regtau": {"months": np.array([6.0, 18.0]), "regional_tau": True, "synaptic": False},
        "D3_plus_extra_visit_12m": {"months": np.array([6.0, 12.0, 18.0]), "regional_tau": True, "synaptic": False},
        "D4_plus_synaptic_biomarker": {"months": np.array([6.0, 18.0]), "regional_tau": True, "synaptic": True},
    }

    # Realistic arm-contrast SEs scaled from CLARITY AD CDR-SB SE (~0.07 at 6m, ~0.09 at 12m, ~0.11 at 18m)
    se_y_map = {6.0: 0.055, 12.0: 0.072, 18.0: 0.085}
    se_tau = 0.0085  # regional tau PET contrast SE (SUVR)
    se_syn = 0.08    # normalized synaptic marker contrast SE

    results_by_design = {}
    for dname, dcfg in designs.items():
        ms = dcfg["months"]
        templates = {}
        obs_sds = []
        for m in ms:
            obs_sds.append(se_y_map[float(m)])
        if dcfg["regional_tau"]:
            obs_sds.extend([se_tau] * (2 * len(ms)))
        else:
            obs_sds.append(se_tau)
        if dcfg["synaptic"]:
            obs_sds.extend([se_syn] * len(ms))
        obs_sds = np.array(obs_sds, dtype=float)
        n_obs = len(obs_sds)

        def pack_vec(sim_out):
            parts = [sim_out["B"]]
            if dcfg["regional_tau"]:
                parts.extend([sim_out["dT_Q1"], sim_out["dT_Q4"]])
            else:
                parts.append(0.5 * (sim_out["dT_Q1"][-1:] + sim_out["dT_Q4"][-1:]))
            if dcfg["synaptic"]:
                parts.append(sim_out["dJ"])
            return np.concatenate(parts)

        for cname in candidates:
            templates[cname] = pack_vec(simulate_network_model(cname, ms, amp_scale=0.451))

        matrix: dict[str, dict[str, float]] = {}
        in_class_acc = []
        in_class_wrong = []
        in_class_undecided = []
        challenger_false_local = []

        for gname, gkwargs in generators:
            mu = pack_vec(simulate_network_model(gname, ms, amp_scale=0.451, **gkwargs))
            counts = {c: 0 for c in candidates}
            counts["UNDECIDED"] = 0
            # Vectorized noise draw (reps, n_obs)
            draws = mu[None, :] + rng.normal(0.0, 1.0, size=(reps, n_obs)) * obs_sds[None, :]
            bics = np.zeros((reps, len(candidates)))
            for j, cname in enumerate(candidates):
                # Closed-form optimal nonnegative scale factor per trial (amplitude-free comparison)
                tvec = templates[cname]
                w = 1.0 / (obs_sds**2)
                denom = float(np.sum(w * tvec * tvec))
                alpha_hat = np.maximum(0.0, (draws * (w * tvec)[None, :]).sum(axis=1) / max(denom, 1e-12))
                resid = draws - alpha_hat[:, None] * tvec[None, :]
                chi2 = np.sum((resid / obs_sds[None, :]) ** 2, axis=1)
                bics[:, j] = chi2 + k_params[cname] * math.log(max(n_obs, 2))

            order = np.argsort(bics, axis=1)
            best_idx = order[:, 0]
            margin = bics[np.arange(reps), order[:, 1]] - bics[np.arange(reps), order[:, 0]]
            for r in range(reps):
                if margin[r] < 4.0:
                    counts["UNDECIDED"] += 1
                else:
                    counts[candidates[best_idx[r]]] += 1

            probs = {k: round(v / reps, 4) for k, v in counts.items()}
            matrix[gname] = probs
            t_true = truth_label(gname)
            if not gname.startswith("M1_"):
                in_class_acc.append(probs[t_true])
                in_class_undecided.append(probs["UNDECIDED"])
                in_class_wrong.append(round(1.0 - probs[t_true] - probs["UNDECIDED"], 4))
            else:
                # Probability that an upstream-only challenger is misclassified as a local-Abeta mechanism
                local_mis = sum(probs[c] for c in candidates if c != "M1")
                challenger_false_local.append(round(local_mis, 4))

        results_by_design[dname] = {
            "n_measurements": int(n_obs),
            "confusion_probabilities": matrix,
            "mean_in_class_accuracy": round(float(np.mean(in_class_acc)), 4),
            "mean_in_class_wrong": round(float(np.mean(in_class_wrong)), 4),
            "mean_in_class_undecided": round(float(np.mean(in_class_undecided)), 4),
            "mean_challenger_false_local_rate": round(float(np.mean(challenger_false_local)), 4),
        }

    return {
        "provenance": "SYNTHETIC_DIGITAL_BRAIN_NOT_HUMAN_DATA",
        "seed": SEED,
        "reps_per_generator": reps,
        "frozen_selection_rule": "argmin BIC with abstention ('UNDECIDED') if delta_BIC < 4.0",
        "designs": results_by_design,
        "extra_visit_vs_extra_biomarker": {
            "D3_extra_visit_acc": results_by_design["D3_plus_extra_visit_12m"]["mean_in_class_accuracy"],
            "D4_extra_biomarker_acc": results_by_design["D4_plus_synaptic_biomarker"]["mean_in_class_accuracy"],
            "gain_visit_over_D2": round(
                results_by_design["D3_plus_extra_visit_12m"]["mean_in_class_accuracy"]
                - results_by_design["D2_0_6_18_mem_regtau"]["mean_in_class_accuracy"],
                4,
            ),
            "gain_biomarker_over_D2": round(
                results_by_design["D4_plus_synaptic_biomarker"]["mean_in_class_accuracy"]
                - results_by_design["D2_0_6_18_mem_regtau"]["mean_in_class_accuracy"],
                4,
            ),
        },
    }


def gap43_q1_q4_check() -> dict[str, Any]:
    """Re-verify Q1 vs Q4 connectivity-stratified tau rate contrast in the 93 open ADNI rows."""
    obs = traj_evidence.analyze(*traj_evidence.load())
    return {
        "provenance": "OBSERVED_PUBLISHED_SUMMARY",
        "source": obs["source"],
        "n": obs["n"],
        "overlap_n": obs["overlap_n"],
        "overlap_CL": obs["overlap_CL"],
        "Q1_most_connected": obs["outcomes"]["Q1"],
        "Q4_least_connected": obs["outcomes"]["Q4"],
        "within_person_Q1_minus_Q4": obs["outcomes"]["Q1_minus_Q4"],
        "interpretation": (
            "In 93 observational ADNI summaries (no randomized treatment, no paired memory scores), "
            "higher CSF GAP-43 strongly amplifies the baseline-amyloid slope of tau accumulation in "
            "strongly connected regions (Q1: +0.0125 SUVR/yr per 50 CL, 95% CI 0.0056-0.0188) vs weakly "
            "connected regions (Q4: +0.0014, 95% CI -0.0002 to 0.0031). Consistent with connectivity-gated "
            "amyloid-to-tau coupling, but unadjusted for baseline tau/stage and non-randomized."
        ),
    }


def main() -> None:
    print("Running Part A analysis...")
    trace = trial_traceability()
    puzzle = fast_pulse_turnover_puzzle()
    timing_rec = reconcile_visits_and_timing()
    tau_bounds = tau_explained_benefit_bounds()
    gap43 = gap43_q1_q4_check()
    cm = confusion_matrix_simulation(reps=400)

    # Also emit canonical 0-18m curves for M1..M4 + challengers for Figure 1
    ms_grid = np.linspace(0.0, 18.0, 37)
    archetypes = {}
    for fam, kw in [
        ("M1", {}),
        ("M2a", {"direct_frac": 0.45}),
        ("M2b", {"direct_frac": 0.45}),
        ("M3a", {}),
        ("M3b", {}),
        ("M3c", {}),
        ("M4", {"direct_frac": 0.40}),
        ("M1_pet_lag", {"pet_lag_years": 0.70}),
        ("M1_nonlinear", {"psi_power": 0.45, "psi_offset": 0.05}),
    ]:
        s = simulate_network_model(fam, ms_grid, amp_scale=0.451, **kw)
        archetypes[fam] = {k: v.tolist() for k, v in s.items()}

    payload = {
        "provenance": "MIXED_LABELED_PER_SECTION",
        "seed": SEED,
        "trial_traceability": trace,
        "fast_pulse_turnover_puzzle": puzzle,
        "timing_reconciliation": timing_rec,
        "tau_explained_benefit_bounds": tau_bounds,
        "gap43_q1_q4": gap43,
        "confusion_matrix": cm,
        "archetype_months": ms_grid.tolist(),
        "archetype_curves": archetypes,
    }
    save_json("part_a.json", payload)
    save_json("trial_traceability.json", trace)
    print(
        f"Part A complete | fast/pulse/turn exact err={puzzle['max_analytic_equivalence_err_on_0_1']:.2e} | "
        f"D2 acc={cm['designs']['D2_0_6_18_mem_regtau']['mean_in_class_accuracy']:.3f}, "
        f"D3(+visit)={cm['designs']['D3_plus_extra_visit_12m']['mean_in_class_accuracy']:.3f}, "
        f"D4(+biomarker)={cm['designs']['D4_plus_synaptic_biomarker']['mean_in_class_accuracy']:.3f}"
    )


if __name__ == "__main__":
    main()

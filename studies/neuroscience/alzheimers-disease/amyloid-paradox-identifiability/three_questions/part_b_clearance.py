"""Part B: Is there a best theoretical speed of amyloid clearance?

Strictly conceptual, population-level, dimensionless analysis on normalized time t in [0, 1].
Contains ZERO drug doses, infusion schedules, or personal safety thresholds.

Sections:
  1. Exact closed-form calculus-of-variations Pareto frontier for linear benefit
     J(u) = int_0^1 (1-t) u(t) dt subject to int_0^1 u(t) dt = Q, u >= 0, int_0^1 u(t)^2 dt <= R,
     verified against direct convex optimization (scipy.optimize.minimize).
  2. Biophysical two-compartment parenchymal (A_p) + vascular (A_v) amyloid and healing model:
     dA_p/dt = -u(t), dA_v/dt = -eta_v A_v u(t), dV/dt = chi_CAA A_v u(t) - rho V(t).
     Demonstrates why optimal shape REVERSES from front-loaded (under static int u^2 risk) to
     gradual ramp-up (under vascular depletion + finite endothelial healing).
  3. Separate co-occurring safety outcomes (ARIA-E, ARIA-H, symptomatic ARIA-E, major hemorrhage)
     anchored to Zimmer et al. 2025 (PMID 40063015 / PMC11894547).
  4. Comparison across surviving Part A benefit models (M1, M2a, M2b, M3a) and 3 CAA strata.
  5. Randomized contrast check against TRAILBLAZER-ALZ 6 (PMID 40172303, 40619285).
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any

import numpy as np
from scipy.optimize import minimize

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results"
SEED = 20260402


def save_json(name: str, data: Any) -> None:
    RESULTS.mkdir(parents=True, exist_ok=True)
    (RESULTS / name).write_text(json.dumps(data, indent=2, allow_nan=False) + "\n")


# ---------------------------------------------------------------------------
# 1. Exact Analytical Calculus-of-Variations Solution & Verification
# ---------------------------------------------------------------------------

def exact_pareto_linear(Q: float, R: float) -> dict[str, Any]:
    """Closed-form solution of max int_0^1 (1-t) u(t) dt s.t. int u = Q, u >= 0, int u^2 <= R."""
    r_min = Q * Q
    if R < r_min - 1e-12:
        return {"feasible": False, "regime": "infeasible", "J_star": None, "t_cut": None}
    R = max(R, r_min)
    r_split = (4.0 / 3.0) * Q * Q
    if R <= r_split:
        slope = math.sqrt(12.0 * (R - Q * Q))
        j_star = 0.5 * Q + math.sqrt((R - Q * Q) / 12.0)
        regime = "unique_interior_front_loaded_ramp"
        t_cut = 1.0
    else:
        t_cut = (4.0 * Q * Q) / (3.0 * R)
        j_star = Q - (4.0 * Q**3) / (9.0 * R)
        regime = "unique_truncated_front_loaded_ramp"
    return {"feasible": True, "regime": regime, "J_star": float(j_star), "t_cut": float(t_cut)}


def exact_profile(t: np.ndarray, Q: float, R: float) -> np.ndarray:
    """Evaluate exact optimal u*(t) on grid t in [0, 1]."""
    r_split = (4.0 / 3.0) * Q * Q
    if R <= r_split:
        return Q + math.sqrt(12.0 * max(0.0, R - Q * Q)) * (0.5 - t)
    t0 = (4.0 * Q * Q) / (3.0 * R)
    return (2.0 * Q / t0) * np.maximum(0.0, 1.0 - t / t0)


def numerical_pareto_check(Q: float = 1.0, kernel_power: int = 1, n_grid: int = 120) -> list[dict[str, Any]]:
    """Verify analytical frontier against direct discretized SLSQP optimization."""
    dt = 1.0 / n_grid
    t = (np.arange(n_grid) + 0.5) * dt
    w = (1.0 - t) ** kernel_power

    r_values = [0.85, 1.0, 1.05, 1.15, 1.3333, 1.6, 2.2, 3.0]
    rows = []
    for R in r_values:
        ana = exact_pareto_linear(Q, R) if kernel_power == 1 else {"feasible": R >= Q * Q}
        if R < Q * Q - 1e-9:
            rows.append({
                "R_limit": R,
                "feasible": False,
                "analytical_J": None,
                "numerical_J": None,
                "abs_error": None,
                "regime": "infeasible",
            })
            continue
        cons = [
            {"type": "eq", "fun": lambda u: np.sum(u) * dt - Q, "jac": lambda u: np.full(n_grid, dt)},
            {"type": "ineq", "fun": lambda u, lim=R: lim - np.sum(u * u) * dt, "jac": lambda u: -2.0 * dt * u},
        ]
        u0 = np.full(n_grid, Q)
        res = minimize(
            lambda u: -float(np.sum(w * u) * dt),
            u0,
            jac=lambda u: -w * dt,
            bounds=[(0.0, None)] * n_grid,
            constraints=cons,
            method="SLSQP",
            options={"ftol": 1e-12, "maxiter": 600},
        )
        num_j = float(-res.fun)
        ana_j = ana.get("J_star")
        err = abs(num_j - ana_j) if ana_j is not None else None
        rows.append({
            "R_limit": R,
            "feasible": True,
            "analytical_J": round(ana_j, 7) if ana_j is not None else None,
            "numerical_J": round(num_j, 7),
            "abs_error": float(err) if err is not None else None,
            "regime": ana.get("regime", "cascade_weighted_unique_optimum"),
            "u_at_0": round(float(res.x[0]), 4),
            "u_at_end": round(float(res.x[-1]), 4),
        })
    return rows


# ---------------------------------------------------------------------------
# 2. Canonical Curves & Two-Compartment Vascular-Healing Model
# ---------------------------------------------------------------------------

def canonical_curves(t: np.ndarray, Q: float = 1.0) -> dict[str, np.ndarray]:
    """Four dimensionless clearance trajectories with IDENTICAL total clearance Q by t=1."""
    raw = {
        "constant": np.ones_like(t),
        "early_front_loaded": np.exp(-3.2 * t),
        "gradual_ramp_up": (1.0 - np.exp(-4.5 * t)) ** 2,
        "delayed_back_loaded": t**3.0,
        "sigmoidal_gentle": 1.0 / (1.0 + np.exp(-8.0 * (t - 0.35))),
    }
    out = {}
    for name, vec in raw.items():
        integ = float(np.trapezoid(vec, t))
        out[name] = Q * vec / integ
    return out


def benefit_under_models(t: np.ndarray, u: np.ndarray) -> dict[str, float]:
    """Normalized cognitive benefit (relative to constant clearance = 1.0) under Part A families."""
    # M1 pure cascade: weight ~ (1 - t)^2 (double integral of input reduction)
    # M2a rapidly reversible direct: depends ONLY on current cumulative clearance at endpoint (1 - t)^0!
    # M2b cumulative direct: weight ~ (1 - t)
    # M3a accelerated tau propagation: intermediate convex kernel (1 - t)^1.55
    b_m1 = float(np.trapezoid(((1.0 - t) ** 2) * u, t))
    b_m2a = float(np.trapezoid(u, t))  # endpoint total only -> FLAT optimum across all curves with same Q!
    b_m2b = float(np.trapezoid((1.0 - t) * u, t))
    b_m3a = float(np.trapezoid(((1.0 - t) ** 1.55) * u, t))
    # Normalized to constant u=1 references: 1/3, 1, 1/2, 1/2.55
    return {
        "M1_cascade": b_m1 / (1.0 / 3.0),
        "M2a_reversible": b_m2a / 1.0,
        "M2b_cumulative_direct": b_m2b / 0.5,
        "M3a_propagation": b_m3a / (1.0 / 2.55),
        "raw_linear_J": b_m2b,
        "raw_cascade_J": b_m1,
    }


def simulate_vascular_model(
    t: np.ndarray,
    u: np.ndarray,
    eta_vasc: float = 2.6,
    rho_heal: float = 6.5,
    chi_caa: float = 1.0,
    v_threshold: float = 0.22,
) -> dict[str, Any]:
    """Simulate parenchymal A_p, vascular A_v, and vessel-wall stress V(t) with healing rate rho."""
    dt = float(t[1] - t[0])
    a_p = np.zeros_like(t)
    a_v = np.zeros_like(t)
    v = np.zeros_like(t)
    a_p[0] = 1.0
    a_v[0] = 1.0

    for i in range(len(t) - 1):
        ui = 0.5 * (u[i] + u[i + 1])
        a_p[i + 1] = max(0.0, a_p[i] - ui * dt)
        # Vascular amyloid depletes proportionally to current A_v and clearance flux u(t)
        av_next = a_v[i] * math.exp(-eta_vasc * ui * dt)
        av_mid = 0.5 * (a_v[i] + av_next)
        a_v[i + 1] = av_next
        # Linear healing ODE exact step: dV/dt = chi * av_mid * ui - rho * V
        drive = chi_caa * av_mid * ui
        em = math.exp(-rho_heal * dt)
        v[i + 1] = v[i] * em + (drive / rho_heal) * (1.0 - em)

    peak_v = float(np.max(v))
    peak_t = float(t[int(np.argmax(v))])
    static_u2 = float(np.trapezoid(u * u, t))
    exceed_threshold = bool(peak_v > v_threshold)

    # Distinct, co-occurring safety probabilities (calibrated qualitatively to PMC11894547:
    # placebo ARIA-E 1.9%, ARIA-H 13.0%; donanemab std ARIA-E 24.4%, symp 5.8%, ARIA-H 31.3%, ICH 0.3%)
    def logistic(x):
        return 1.0 / (1.0 + math.exp(-max(-20.0, min(20.0, x))))

    # Calibrated on standard curve (peak_v ~ 0.165 at chi=1.0 -> ~24% ARIA-E)
    p_aria_e = 0.019 + 0.65 * logistic(22.0 * (peak_v - 0.195))
    # Symptomatic ARIA-E is ~24% of ARIA-E at typical severity, higher when peak_v spikes sharply
    symp_frac = 0.14 + 0.30 * logistic(25.0 * (peak_v - 0.21))
    p_symp_aria_e = p_aria_e * symp_frac
    # ARIA-H combines spontaneous baseline (13%) + vascular fragility linked to total vascular flux & peak
    p_aria_h = min(0.85, 0.13 + 0.42 * logistic(14.0 * (peak_v - 0.20)) + 0.06 * (1.0 - float(a_v[-1])))
    # Co-occurrence exceeds independence because both depend on latent CAA susceptibility chi_caa
    p_concurrent_e_h = min(p_aria_e, p_aria_h) * (0.45 + 0.35 * logistic(18.0 * (peak_v - 0.20)))
    # Major hemorrhage (>= 1 cm): rare nonlinear tail event strongly gated by severe stress/CAA
    p_macro_ich = min(0.08, 0.002 + 0.018 * logistic(30.0 * (peak_v - 0.33)))

    return {
        "t": t,
        "A_p": a_p,
        "A_v": a_v,
        "V": v,
        "peak_V": peak_v,
        "peak_V_time": peak_t,
        "static_int_u2": static_u2,
        "exceeds_threshold": exceed_threshold,
        "p_ARIA_E": round(p_aria_e, 4),
        "p_symptomatic_ARIA_E": round(p_symp_aria_e, 4),
        "p_ARIA_H": round(p_aria_h, 4),
        "p_concurrent_E_H": round(p_concurrent_e_h, 4),
        "p_major_hemorrhage": round(p_macro_ich, 5),
    }


def optimize_dynamic_vascular_curve(
    t: np.ndarray,
    v_limit: float,
    chi_caa: float = 1.0,
    Q: float = 1.0,
    kernel_power: int = 1,
    n_knots: int = 20,
) -> dict[str, Any]:
    """Optimize a smooth nonnegative clearance trajectory u(t) maximizing benefit s.t. max V(t) <= v_limit."""
    knots = np.linspace(0.0, 1.0, n_knots)

    def eval_curve(x):
        ux = np.interp(t, knots, np.maximum(0.0, x))
        integ = float(np.trapezoid(ux, t))
        if integ <= 1e-12:
            return ux, 0.0, 1e9
        ux = Q * ux / integ
        sim = simulate_vascular_model(t, ux, chi_caa=chi_caa)
        ben = float(np.trapezoid(((1.0 - t) ** kernel_power) * ux, t))
        return ux, ben, sim["peak_V"]

    # Check minimum achievable peak_V across simple monotone-ramp family to detect infeasibility
    best_min_v = 1e9
    best_init = np.ones(n_knots)
    for alpha in np.linspace(0.0, 4.0, 17):
        cand = (0.05 + knots) ** alpha
        _, _, pv = eval_curve(cand)
        if pv < best_min_v:
            best_min_v = pv
            best_init = cand

    if best_min_v > v_limit + 1e-4:
        return {"feasible": False, "min_achievable_peak_V": round(best_min_v, 4), "benefit": None}

    def obj(x):
        _, ben, pv = eval_curve(x)
        pen = 200.0 * max(0.0, pv - v_limit) ** 2 + 1e-3 * float(np.mean(np.diff(x) ** 2))
        return -ben + pen

    res = minimize(
        obj,
        best_init,
        bounds=[(0.0, 4.0)] * n_knots,
        method="L-BFGS-B",
        options={"maxiter": 160},
    )
    ux, ben, pv = eval_curve(res.x)
    ref = 1.0 / (kernel_power + 1.0)
    return {
        "feasible": pv <= v_limit + 0.005,
        "peak_V": round(pv, 4),
        "benefit_normalized": round(ben / ref, 4),
        "benefit_raw": round(ben, 4),
        "u_initial": round(float(ux[0]), 3),
        "u_peak_time": round(float(t[int(np.argmax(ux))]), 3),
        "u_final": round(float(ux[-1]), 3),
    }


def trailblazer_alz6_comparison() -> dict[str, Any]:
    """Test qualitative & quantitative predictions against randomized TRAILBLAZER-ALZ 6 (N=843)."""
    lit = json.loads((HERE / "literature_verified.json").read_text())["core_studies"]["TRAILBLAZER_ALZ_6"]
    t = np.linspace(0.0, 1.0, 301)

    # Dimensionless early-phase clearance shapes representing the 4 arms (normalized to equal endpoint Q=1.0)
    # NOT doses or schedules — purely normalized clearance-rate shapes for model testing.
    arm_shapes = {
        "standard": np.exp(-2.1 * t),
        "modified_titration": (0.25 + 1.8 * t) * np.exp(-1.7 * t),
        "dose_skipping": 1.0 - 0.35 * np.exp(-((t - 0.20) / 0.07) ** 2),
        "Cmax_attenuated": np.minimum(1.0, 0.72 + 0.28 * t) * np.exp(-1.4 * t),
    }
    norm_arms = {k: v / float(np.trapezoid(v, t)) for k, v in arm_shapes.items()}

    comparison = []
    for arm_key, obs_key in [
        ("standard", "standard"),
        ("modified_titration", "modified_titration"),
        ("dose_skipping", "dose_skipping"),
        ("Cmax_attenuated", "Cmax"),
    ]:
        u = norm_arms[arm_key]
        sim = simulate_vascular_model(t, u, chi_caa=1.0)
        ben = benefit_under_models(t, u)
        comparison.append({
            "arm": obs_key,
            "model_peak_V": round(sim["peak_V"], 4),
            "model_static_u2": round(sim["static_int_u2"], 4),
            "model_p_ARIA_E": sim["p_ARIA_E"],
            "model_rel_benefit_M1": round(ben["M1_cascade"], 4),
            "model_rel_benefit_M2a": round(ben["M2a_reversible"], 4),
            "model_rel_benefit_M2b": round(ben["M2b_cumulative_direct"], 4),
            "observed_ARIA_E_24w": lit["week_24"]["ARIA_E"][obs_key],
            "observed_ARIA_E_76w": lit["week_76"]["ARIA_E"][obs_key],
            "observed_symptomatic_ARIA_E_76w": lit["week_76"]["symptomatic_ARIA_E"][obs_key],
            "observed_ARIA_H_76w": lit["week_76"]["ARIA_H"][obs_key],
            "observed_concurrent_E_H_76w": lit["week_76"]["concurrent_ARIA_E_and_H"][obs_key],
            "observed_macrohemorrhage_76w": lit["week_76"]["macrohemorrhage"][obs_key],
            "observed_amyloid_change_24w_CL": lit["week_24"]["amyloid_change_CL"][obs_key],
            "observed_amyloid_change_76w_CL": lit["week_76"]["amyloid_change_CL"][obs_key],
            "observed_ptau217_76w_log10": lit["week_76"]["plasma_ptau217_log10"][obs_key],
        })

    # Compute implied maximum cognitive difference between standard and modified titration
    std_row = comparison[0]
    mod_row = comparison[1]
    return {
        "provenance": "OBSERVED_PUBLISHED_SUMMARY_VS_SYNTHETIC_DIMENSIONLESS_MODEL",
        "arms": comparison,
        "key_findings": {
            "observed_ARIA_E_RRR_mod_vs_std_24w": round(1 - 0.137 / 0.237, 3),
            "observed_ARIA_E_RRR_mod_vs_std_76w": lit["week_76"]["ARIA_E_RRR_mod_vs_std"]["posterior_mean"],
            "observed_24w_amyloid_gap_CL": round(-59.1 - (-57.0), 1),
            "observed_76w_amyloid_gap_CL": round(-72.1 - (-70.9), 1),
            "model_predicted_cog_diff_pct_M1": round(100 * (mod_row["model_rel_benefit_M1"] / std_row["model_rel_benefit_M1"] - 1), 2),
            "model_predicted_cog_diff_pct_M2a": 0.0,
            "model_predicted_cog_diff_pct_M2b": round(100 * (mod_row["model_rel_benefit_M2b"] / std_row["model_rel_benefit_M2b"] - 1), 2),
            "caution": (
                "TRAILBLAZER-ALZ 6 did NOT report clinical cognitive endpoints (CDR-SB, iADRS, or ADAS-Cog). "
                "Similar endpoint plaque reduction alone cannot prove equal cognitive benefit if early-window "
                "cumulative injury matters (M1/M2b/M3a). Furthermore, randomized regimen != achieved individual clearance speed."
            ),
        },
    }


def main() -> None:
    print("Running Part B analysis...")
    t = np.linspace(0.0, 1.0, 301)

    # 1. Analytical vs numerical verification
    pareto_linear = numerical_pareto_check(Q=1.0, kernel_power=1, n_grid=120)
    pareto_cascade = numerical_pareto_check(Q=1.0, kernel_power=2, n_grid=120)
    max_ana_err = max(r["abs_error"] for r in pareto_linear if r["abs_error"] is not None)

    # 2. Canonical curves across static vs dynamic vascular-healing risk & 3 CAA strata
    curves = canonical_curves(t, Q=1.0)
    curve_summary = {}
    for cname, u in curves.items():
        ben = benefit_under_models(t, u)
        strata = {}
        for sname, chi in [("low_CAA", 0.65), ("moderate_CAA", 1.0), ("high_CAA", 1.65)]:
            sim = simulate_vascular_model(t, u, chi_caa=chi)
            strata[sname] = {k: v for k, v in sim.items() if k not in ("t", "A_p", "A_v", "V")}
        curve_summary[cname] = {
            "u_samples": np.interp(np.linspace(0, 1, 21), t, u).tolist(),
            "benefits": {k: round(v, 4) for k, v in ben.items()},
            "static_int_u2": round(float(np.trapezoid(u * u, t)), 4),
            "vascular_strata": strata,
        }

    # Dynamic vascular profiles for Figure 2 Panel B (early vs constant vs gradual)
    sample_idx = np.linspace(0, len(t) - 1, 61, dtype=int)
    dyn_profiles = {}
    for cname in ("early_front_loaded", "constant", "gradual_ramp_up", "delayed_back_loaded"):
        sim = simulate_vascular_model(t, curves[cname], chi_caa=1.0)
        dyn_profiles[cname] = {
            "t": t[sample_idx].tolist(),
            "u": curves[cname][sample_idx].tolist(),
            "A_p": sim["A_p"][sample_idx].tolist(),
            "A_v": sim["A_v"][sample_idx].tolist(),
            "V": sim["V"][sample_idx].tolist(),
            "peak_V": sim["peak_V"],
            "peak_V_time": sim["peak_V_time"],
        }

    # 3. Dynamic risk-limit Pareto sweep (illustrating infeasible -> ramp-up -> flat/front-loaded)
    v_limits = [0.07, 0.09, 0.11, 0.13, 0.15, 0.18, 0.22, 0.28]
    dyn_sweep = []
    for vl in v_limits:
        row = {"v_limit": vl}
        for sname, chi in [("moderate_CAA", 1.0), ("high_CAA", 1.65)]:
            row[sname] = optimize_dynamic_vascular_curve(t, v_limit=vl, chi_caa=chi, kernel_power=1)
        dyn_sweep.append(row)

    # 4. Regime classification table
    regimes = [
        {"condition": "Static risk int u^2 < Q^2", "classification": "infeasible", "optimal_shape": "none"},
        {"condition": "Static risk int u^2 in [Q^2, 4/3 Q^2] + M1/M2b/M3a", "classification": "unique_optimum", "optimal_shape": "front_loaded_linear_ramp"},
        {"condition": "Static risk int u^2 > 4/3 Q^2 + M1/M2b/M3a", "classification": "unique_optimum", "optimal_shape": "truncated_front_loaded_ramp"},
        {"condition": "Any risk limit >= minimum + M2a (pure reversible)", "classification": "shared_flat_optimum", "optimal_shape": "any_feasible_curve_with_same_Q"},
        {"condition": "Dynamic vascular A_v depletion + healing rho > 0 (tight V limit)", "classification": "assumption_reversed_unique", "optimal_shape": "gradual_ramp_up_then_accelerate"},
        {"condition": "High CAA + strict threshold V_crit < min achievable V", "classification": "infeasible", "optimal_shape": "none_without_reducing_Q"},
    ]

    # 5. TRAILBLAZER-ALZ 6 comparison
    tb6 = trailblazer_alz6_comparison()

    payload = {
        "provenance": "DIMENSIONLESS_THEORETICAL_MODEL_PLUS_OBSERVED_TRAILBLAZER_ALZ_6",
        "seed": SEED,
        "max_analytical_vs_numerical_error": float(max_ana_err),
        "static_pareto_linear": pareto_linear,
        "static_pareto_cascade": pareto_cascade,
        "canonical_curves": curve_summary,
        "dynamic_profiles_for_plot": dyn_profiles,
        "dynamic_vascular_pareto_sweep": dyn_sweep,
        "regime_classifications": regimes,
        "trailblazer_alz6_test": tb6,
    }
    save_json("part_b.json", payload)
    print(
        f"Part B complete | analytical-vs-numerical max err={max_ana_err:.2e} | "
        f"peak V early={curve_summary['early_front_loaded']['vascular_strata']['moderate_CAA']['peak_V']:.3f} vs "
        f"gradual={curve_summary['gradual_ramp_up']['vascular_strata']['moderate_CAA']['peak_V']:.3f}"
    )


if __name__ == "__main__":
    main()

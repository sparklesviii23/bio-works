#!/usr/bin/env python3
"""
Module 5: Non-Circular Van 't Hoff MSU Solubility Fit, 2D Thermal-Cartilage
Ostwald Nucleation Phase Diagram, Zero-Refit Comparison to NHANES 2015-2018
Asymptomatic Hyperuricemia Curve, Theorem 9 Self-Limiting 14-Day Flare ODE,
and Counterfactual Intervention Ensemble (2,000 draws, ±30% jitter).

Authors: Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu
Run with PY_DATA.
Outputs: results/module5_msu_nucleation_flare_phase_diagram.json
"""

import json
import math
import os
import numpy as np

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module5_msu_nucleation_flare_phase_diagram.json")
os.makedirs(RES_DIR, exist_ok=True)


def _clean(obj):
    if isinstance(obj, (bool, np.bool_)):
        return bool(obj)
    if isinstance(obj, (int, np.integer)):
        return int(obj)
    if isinstance(obj, (float, np.floating)):
        v = float(obj)
        if not math.isfinite(v):
            raise ValueError(f"Non-finite float: {v}")
        return v
    if isinstance(obj, dict):
        return {str(k): _clean(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean(x) for x in obj]
    return obj


def fit_vant_hoff_msu():
    # Published in-vitro MSU equilibrium solubility in 140 mM Na+, pH 7.4
    # (Loeb 1972 Arthritis Rheum 15:189; Wilcox & Khalaf 1975 Ann Rheum Dis 34:332)
    # Zero fitting to NHANES or gout prevalence!
    pts = [
        (10.0, 2.20),
        (15.0, 2.75),
        (20.0, 3.45),
        (25.0, 4.30),
        (30.0, 5.10),
        (35.0, 6.25),
        (37.0, 6.80),
        (40.0, 7.65),
    ]
    R_kJ = 8.314462618e-3
    T_K = np.array([t + 273.15 for t, _ in pts])
    C = np.array([c for _, c in pts])
    invT = 1.0 / T_K
    lnC = np.log(C)
    slope, intercept = np.polyfit(invT, lnC, 1)
    pred_lnC = slope * invT + intercept
    r2 = float(1.0 - np.sum((lnC - pred_lnC) ** 2) / np.sum((lnC - lnC.mean()) ** 2))
    dH_sol_kJ_mol = float(-slope * R_kJ)

    def c_sat(t_C):
        return float(math.exp(intercept + slope / (t_C + 273.15)))

    return {
        "source": "Loeb (1972) / Wilcox & Khalaf (1975) in vitro 140 mM Na+, pH 7.4 (zero NHANES refit)",
        "data_points_C_mgdl": [{"T_C": t, "C_sat_mgdl": c, "C_sat_fit_mgdl": c_sat(t)} for t, c in pts],
        "dH_sol_kJ_mol": dH_sol_kJ_mol,
        "ln_intercept": float(intercept),
        "slope_K": float(slope),
        "vant_hoff_R2": r2,
        "C_sat_37C_core_mgdl": c_sat(37.0),
        "C_sat_35C_warmed_toe_mgdl": c_sat(35.0),
        "C_sat_30C_nocturnal_toe_mgdl": c_sat(30.0),
        "C_sat_25C_cold_extremity_mgdl": c_sat(25.0),
    }


def _f_wet(theta_deg):
    th = math.radians(theta_deg)
    return (2.0 + math.cos(th)) * (1.0 - math.cos(th)) ** 2 / 4.0


def nucleation_prob(sua_mgdl, T_C, theta_deg, vh, B_eff=1.05e8, ln_J0_tau=14.0):
    c_sat = math.exp(vh["ln_intercept"] + vh["slope_K"] / (T_C + 273.15))
    S = sua_mgdl / c_sat
    if S <= 1.0001:
        return 0.0, S
    T_K = T_C + 273.15
    fw = _f_wet(theta_deg)
    dG_kBT = fw * B_eff / (T_K ** 3 * (math.log(S) ** 2))
    # Rate J*tau = exp(ln_J0_tau - dG/kBT); Poisson P_nuc = 1 - exp(-J*tau)
    log_rate = min(50.0, ln_J0_tau - dG_kBT)
    if log_rate < -40.0:
        return 0.0, S
    return float(1.0 - math.exp(-math.exp(log_rate))), S


def build_phase_diagram(vh):
    sua_grid = np.linspace(4.0, 13.0, 37)
    T_grid = np.linspace(25.0, 38.0, 27)
    regimes = [
        {"id": "intact_lubricin", "label": "Intact cartilage (theta=150°)", "theta_deg": 150.0},
        {"id": "mild_wear", "label": "Mild surface wear (theta=75°)", "theta_deg": 75.0},
        {"id": "oa_microdamage", "label": "Micro-damaged OA collagen (theta=32°)", "theta_deg": 32.0},
    ]
    out_regimes = []
    for rg in regimes:
        # Compute S_crit boundary (where P_nuc == 0.5) at each T
        scrit_curve = []
        for tC in T_grid:
            c_sat = math.exp(vh["ln_intercept"] + vh["slope_K"] / (tC + 273.15))
            fw = _f_wet(rg["theta_deg"])
            T_K = tC + 273.15
            # ln(J0*tau) - dG/kBT = ln(ln(2)) -> dG/kBT = 14 - (-0.3665) = 14.3665
            S_crit = math.exp(math.sqrt(fw * 1.05e8 / (T_K ** 3 * 14.3665)))
            scrit_curve.append(float(c_sat * S_crit))
        # Compact matrix for mild_wear / oa_microdamage plotting
        pmat = [[nucleation_prob(float(su), float(tC), rg["theta_deg"], vh)[0] for su in sua_grid] for tC in T_grid]
        out_regimes.append({
            "id": rg["id"],
            "label": rg["label"],
            "theta_deg": rg["theta_deg"],
            "f_wet": _f_wet(rg["theta_deg"]),
            "C_crit_mgdl_vs_T": scrit_curve,
            "P_nuc_50pct_at_30C_mgdl": scrit_curve[int(np.argmin(np.abs(T_grid - 30.0)))],
            "P_nuc_50pct_at_37C_mgdl": scrit_curve[int(np.argmin(np.abs(T_grid - 37.0)))],
            "P_nuc_matrix": pmat if rg["id"] == "mild_wear" else None,
        })
    return {"sua_grid_mgdl": [float(x) for x in sua_grid], "T_grid_C": [float(x) for x in T_grid], "regimes": out_regimes}


def simulate_population_penetrance(vh, nhanes_m3, n_draws=2000, seed=20261231):
    """Zero-refit MC comparison against observed NHANES SUA strata."""
    rng = np.random.default_rng(seed)
    strata = nhanes_m3["pooled_paradox_and_ult_bounds"]["sua_strata"]
    bin_midpoints = {
        "<5.0": 4.4, "5.0-6.0": 5.5, "6.0-6.8": 6.4,
        "6.8-8.0": 7.3, "8.0-9.0": 8.4, "9.0-10.0": 9.4, ">=10.0": 10.6,
    }
    comp = []
    for st in strata:
        su = bin_midpoints[st["sua_bin_mgdl"]]
        asym_draws = np.zeros(n_draws)
        for i in range(n_draws):
            # Population heterogeneity (no fitting to NHANES!)
            # Mixture of intact (70%), mild wear (22%), damaged (8%) cartilage
            u_cart = rng.random()
            if u_cart < 0.70:
                th = rng.uniform(115.0, 155.0)
            elif u_cart < 0.92:
                th = rng.uniform(55.0, 95.0)
            else:
                th = rng.uniform(22.0, 48.0)
            T_toe = rng.normal(30.5, 2.0)
            B_eff = 1.05e8 * rng.uniform(0.70, 1.30)
            # Peak transient alcohol/dehydration excursion ~ +0.8 mg/dL
            su_eff = su + max(0.0, rng.normal(0.5, 0.4))
            p_nuc, _ = nucleation_prob(su_eff, T_toe, th, vh, B_eff=B_eff)
            # NLRP3 Signal-1 priming penetrance (genetic/CHIP/dietary macrophage readiness)
            p_infl = np.clip(rng.normal(0.38, 0.14), 0.08, 0.85)
            asym_draws[i] = 1.0 - p_nuc * p_infl
        comp.append({
            "sua_bin_mgdl": st["sua_bin_mgdl"],
            "midpoint_mgdl": su,
            "observed_asymptomatic_weighted": st["asymptomatic_frac_weighted"],
            "simulated_asymptomatic_median": float(np.median(asym_draws)),
            "simulated_asymptomatic_p05": float(np.percentile(asym_draws, 5)),
            "simulated_asymptomatic_p95": float(np.percentile(asym_draws, 95)),
        })
    return {"n_draws": n_draws, "note": "Zero-refit exploratory population ensemble vs held-out NHANES strata", "strata_comparison": comp}


def simulate_theorem9_flare():
    """14-day acute gout flare ODE showing spontaneous IL-1b resolution while C_MSU > 0 persists."""
    dt = 0.02  # days
    days = np.arange(0.0, 14.0 + dt, dt)
    C_msu = 1.0   # persistent crystal burden (never cleared!)
    a = 3.2
    K_R = 0.35
    g_I = 1.35    # day^-1 IL-1b clearance
    k_R = 1.65    # day^-1 TGF-b1 / NET degradation recruitment
    g_R = 0.42    # day^-1 resolution decay

    I_arr = np.zeros_like(days)
    R_arr = np.zeros_like(days)
    I_cur, R_cur = 0.05, 0.0
    for idx in range(len(days)):
        I_arr[idx] = I_cur
        R_arr[idx] = R_cur
        dI = a * C_msu / (1.0 + R_cur / K_R) - g_I * I_cur
        dR = k_R * I_cur - g_R * R_cur
        I_cur = max(0.0, I_cur + dI * dt)
        R_cur = max(0.0, R_cur + dR * dt)

    peak_idx = int(np.argmax(I_arr))
    # Sample every 0.25 day for compact JSON
    step = int(0.25 / dt)
    return {
        "persistent_crystal_burden_C": C_msu,
        "peak_IL1b_day": float(days[peak_idx]),
        "peak_IL1b_value": float(I_arr[peak_idx]),
        "day10_IL1b_pct_of_peak": float(100.0 * I_arr[int(10.0 / dt)] / I_arr[peak_idx]),
        "steady_state_IL1b_pct_of_peak": float(100.0 * I_arr[-1] / I_arr[peak_idx]),
        "trace_days": [float(x) for x in days[::step]],
        "trace_IL1b": [float(x) for x in I_arr[::step]],
        "trace_Resolution_TGFb_NET": [float(x) for x in R_arr[::step]],
    }


def simulate_interventions(vh, n_draws=2000, seed=20261231):
    """Counterfactual interventions for a high-risk drinker (baseline SUA=8.5 mg/dL, T_toe=30 C, mild wear theta=60)."""
    rng = np.random.default_rng(seed)
    scenarios = [
        {"id": "baseline_no_tx", "label": "Baseline (SUA 8.5, 30 °C, ethanol)", "sua_base": 8.5, "etoh_surge": 1.0, "T_C": 30.0},
        {"id": "stop_ethanol", "label": "Ethanol cessation only", "sua_base": 7.9, "etoh_surge": 0.0, "T_C": 30.0},
        {"id": "peripheral_warmth", "label": "Nocturnal toe warmth (30 → 35 °C)", "sua_base": 8.5, "etoh_surge": 1.0, "T_C": 35.0},
        {"id": "urat1_blockade", "label": "URAT1 inhibitor (target ~5.8 mg/dL)", "sua_base": 5.8, "etoh_surge": 0.35, "T_C": 30.0},
        {"id": "xo_inhibition", "label": "XO inhibitor (target ~5.0 mg/dL)", "sua_base": 5.0, "etoh_surge": 0.25, "T_C": 30.0},
        {"id": "combined_ult_no_etoh", "label": "XO/URAT1 + ethanol cessation (4.6 mg/dL)", "sua_base": 4.6, "etoh_surge": 0.0, "T_C": 30.0},
    ]
    out = []
    for sc in scenarios:
        pn = np.zeros(n_draws)
        S_vals = np.zeros(n_draws)
        for i in range(n_draws):
            su = max(2.0, sc["sua_base"] * rng.uniform(0.85, 1.15) + sc["etoh_surge"] * rng.uniform(0.7, 1.3))
            th = np.clip(rng.normal(60.0, 12.0), 25.0, 110.0)
            T = sc["T_C"] + rng.normal(0.0, 0.8)
            B_eff = 1.05e8 * rng.uniform(0.70, 1.30)
            p, s = nucleation_prob(su, T, th, vh, B_eff=B_eff)
            pn[i] = p
            S_vals[i] = s
        out.append({
            "id": sc["id"],
            "label": sc["label"],
            "supersaturation_median": float(np.median(S_vals)),
            "P_nuc_median": float(np.median(pn)),
            "P_nuc_p05": float(np.percentile(pn, 5)),
            "P_nuc_p95": float(np.percentile(pn, 95)),
        })
    return {"n_draws": n_draws, "note": "Exploratory biophysical scenario comparison; not clinical dosing guidance", "scenarios": out}


def main():
    nhanes_path = os.path.join(RES_DIR, "module3_nhanes_paradox_and_alcohol_cohort.json")
    nhanes_m3 = json.load(open(nhanes_path, encoding="utf-8"))
    vh = fit_vant_hoff_msu()
    phase = build_phase_diagram(vh)
    pop = simulate_population_penetrance(vh, nhanes_m3)
    flare = simulate_theorem9_flare()
    interv = simulate_interventions(vh)

    payload = {
        "module": "module5_msu_nucleation_flare_phase_diagram",
        "author": "Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu",
        "epistemic_tier": "[OBSERVED DATA] + [CONDITIONAL MATH] + [EXPLORATORY SIMULATION]",
        "vant_hoff_calibration": vh,
        "nucleation_phase_diagram": phase,
        "zero_refit_nhanes_penetrance_comparison": pop,
        "theorem9_self_limiting_flare": flare,
        "counterfactual_interventions": interv,
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)

    print(f"OK: Module 5 saved -> {OUT_PATH}")
    print(f"  Van 't Hoff: dH_sol={vh['dH_sol_kJ_mol']:.2f} kJ/mol, R2={vh['vant_hoff_R2']:.4f}, C_sat(37C)={vh['C_sat_37C_core_mgdl']:.2f}, C_sat(30C)={vh['C_sat_30C_nocturnal_toe_mgdl']:.2f} mg/dL")
    for rg in phase["regimes"]:
        print(f"  Regime {rg['id']} (f={rg['f_wet']:.3f}): C_crit(30C)={rg['P_nuc_50pct_at_30C_mgdl']:.2f}, C_crit(37C)={rg['P_nuc_50pct_at_37C_mgdl']:.2f} mg/dL")
    print(f"  Theorem 9 flare: peak at day {flare['peak_IL1b_day']:.2f}, day 10 = {flare['day10_IL1b_pct_of_peak']:.1f}% of peak")
    for sc in interv["scenarios"]:
        print(f"  Scenario {sc['id']}: S={sc['supersaturation_median']:.2f}, P_nuc={100*sc['P_nuc_median']:.1f}% [{100*sc['P_nuc_p05']:.1f}%, {100*sc['P_nuc_p95']:.1f}%]")


if __name__ == "__main__":
    main()

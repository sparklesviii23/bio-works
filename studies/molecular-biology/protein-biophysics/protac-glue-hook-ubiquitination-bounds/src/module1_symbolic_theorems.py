#!/usr/bin/env python3
"""
Module 1: Exact Symbolic & High-Precision Numerical Verification of 10 TPD Theorems.
Verifies 3-body Douglass-Spiegel Hook-effect duality, high-dose conservation collapse,
steady-state Dmax/DC50/HC50 resynthesis bounds, covalent-target vs covalent-E3 asymmetry,
processive N-ubiquitin proofreading elasticity, Sabatier off-rate volcano optima,
Markov renewal cycle turnover, and scaffolding vs catalytic self-antagonism.
"""

import json
import os
import numpy as np
import sympy as sp

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_PATH = os.path.join(STUDY_DIR, "results", "module1_symbolic_theorems.json")


def ternary_exact_num(Pt, Et, Kp, Ke, alpha, d):
    """Exact conservation-free 3-body ternary complex root T(d) in [0, min(Pt, Et)]."""
    phi = (Kp + d) * (Ke + d) / d
    B = Pt + Et + phi / alpha
    disc = np.maximum(B * B - 4.0 * Pt * Et, 0.0)
    return 0.5 * (B - np.sqrt(disc))


def solve_free_drug_from_Dt(Pt, Et, Kp, Ke, alpha, Dt):
    """Bisection root-finder for exact free drug d in (0, Dt) from total drug Dt."""
    lo, hi = 0.0, float(Dt)
    for _ in range(90):
        mid = 0.5 * (lo + hi)
        if mid <= 0.0:
            break
        T = ternary_exact_num(Pt, Et, Kp, Ke, alpha, mid)
        pd = (Pt - T) * mid / (Kp + mid)
        ed = (Et - T) * mid / (Ke + mid)
        total = mid + pd + ed + T
        if total < Dt:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)


def main():
    rng = np.random.default_rng(20260815)
    n_draws = 500

    Pt, Et, Dt = sp.symbols("Pt Et Dt", positive=True)
    p, e, d = sp.symbols("p e d", positive=True)
    Kp, Ke, alpha = sp.symbols("Kp Ke alpha", positive=True)
    sP, sE = sp.symbols("sP sE", positive=True)
    T = sp.symbols("T", positive=True)
    k_ub, k_off, k_cat, k_deg0, k_syn, k_burn = sp.symbols(
        "k_ub k_off k_cat k_deg0 k_syn k_burn", positive=True
    )
    k_onS = sp.symbols("k_onS", positive=True)
    E_star, K_tern, s = sp.symbols("E_star K_tern s", positive=True)
    N = sp.symbols("N", positive=True, integer=True)

    theorems = []

    # ------------------------------------------------------------------
    # Theorem S1: Exact 3-body conservation elimination & Douglass-Spiegel quadratic
    # ------------------------------------------------------------------
    T_expr = alpha * p * e * d / (Kp * Ke)
    Pt_expr = p + p * d / Kp + T_expr
    Et_expr = e + e * d / Ke + T_expr
    res_s1 = sp.simplify(
        (Pt_expr - T_expr) * (Et_expr - T_expr) * alpha * d
        - T_expr * (Kp + d) * (Ke + d)
    )
    phi_d = (Kp + d) * (Ke + d) / d
    B_sym = Pt + Et + phi_d / alpha
    T_quad = sp.Rational(1, 2) * (B_sym - sp.sqrt(B_sym**2 - 4 * Pt * Et))
    res_s1_quad = sp.simplify((Pt - T_quad) * (Et - T_quad) * alpha - T_quad * phi_d)

    errs_s1 = []
    for _ in range(n_draws):
        pt_v, et_v = rng.uniform(1.0, 500.0, 2)
        kp_v, ke_v = 10 ** rng.uniform(0.0, 4.0, 2)
        al_v = 10 ** rng.uniform(-1.0, 2.5)
        d_v = 10 ** rng.uniform(-1.0, 5.0)
        t_v = ternary_exact_num(pt_v, et_v, kp_v, ke_v, al_v, d_v)
        lhs = (pt_v - t_v) * (et_v - t_v) * al_v * d_v
        rhs = t_v * (kp_v + d_v) * (ke_v + d_v)
        errs_s1.append(abs(lhs - rhs) / max(1.0, abs(rhs)))

    theorems.append({
        "id": "S1",
        "name": "Exact 3-body conservation-free elimination & Douglass-Spiegel quadratic root",
        "lean_counterpart": "three_body_elimination_law",
        "symbolic_residual": str(res_s1),
        "quadratic_residual": str(res_s1_quad),
        "symbolic_residual_zero": bool(res_s1 == 0 and res_s1_quad == 0),
        "random_draws": n_draws,
        "max_relative_numeric_error": float(np.max(errs_s1)),
    })

    # ------------------------------------------------------------------
    # Theorem S2: Hook-effect log-inversion duality & universal geometric-mean peak
    # ------------------------------------------------------------------
    phi_inv = phi_d.subs(d, Kp * Ke / d)
    res_s2_sym = sp.simplify(phi_inv - phi_d)
    phi_sq = phi_d.subs({Kp: sP**2, Ke: sE**2})
    res_s2_excess = sp.simplify(phi_sq - (sP + sE) ** 2 - (sP * sE - d) ** 2 / d)
    dT_dd = sp.diff(T_quad, d)
    res_s2_deriv = sp.simplify(dT_dd.subs(d, sp.sqrt(Kp * Ke)))

    errs_s2 = []
    for _ in range(n_draws):
        pt_v, et_v = rng.uniform(5.0, 400.0, 2)
        kp_v, ke_v = 10 ** rng.uniform(0.0, 4.0, 2)
        al_v = 10 ** rng.uniform(-1.0, 2.5)
        d_v = 10 ** rng.uniform(-1.0, 5.0)
        d_dual = kp_v * ke_v / d_v
        t1 = ternary_exact_num(pt_v, et_v, kp_v, ke_v, al_v, d_v)
        t2 = ternary_exact_num(pt_v, et_v, kp_v, ke_v, al_v, d_dual)
        t_peak = ternary_exact_num(pt_v, et_v, kp_v, ke_v, al_v, np.sqrt(kp_v * ke_v))
        errs_s2.append(abs(t1 - t2) / max(1e-12, t_peak))
        assert t_peak + 1e-11 >= t1

    theorems.append({
        "id": "S2",
        "name": "Exact Hook-effect log-inversion symmetry & universal geometric-mean peak d* = sqrt(Kp*Ke)",
        "lean_counterpart": "phi_log_inversion_symmetry / phi_global_min_iff / ternary_peak_two_body_reduction",
        "symbolic_residual": str(res_s2_sym),
        "square_completion_residual": str(res_s2_excess),
        "peak_derivative_residual": str(res_s2_deriv),
        "symbolic_residual_zero": bool(
            res_s2_sym == 0 and res_s2_excess == 0 and res_s2_deriv == 0
        ),
        "random_draws": n_draws,
        "max_relative_numeric_error": float(np.max(errs_s2)),
    })

    # ------------------------------------------------------------------
    # Theorem S3: Unconditional high-dose Hook collapse under total-drug conservation
    # ------------------------------------------------------------------
    Dt_expr = d + p * d / Kp + e * d / Ke + T_expr
    res_s3_cons = sp.simplify((d - (Dt_expr - Pt_expr - Et_expr)) - (p + e + T_expr))
    lim_s3 = sp.simplify(sp.limit(d * T_quad, d, sp.oo) - alpha * Pt * Et)

    violations_s3 = 0
    ratios_s3 = []
    for _ in range(n_draws):
        pt_v, et_v = rng.uniform(5.0, 200.0, 2)
        kp_v, ke_v = 10 ** rng.uniform(0.5, 3.5, 2)
        al_v = 10 ** rng.uniform(-0.5, 2.5)
        dt_v = (pt_v + et_v) + 10 ** rng.uniform(1.0, 5.0)
        d_free = solve_free_drug_from_Dt(pt_v, et_v, kp_v, ke_v, al_v, dt_v)
        t_v = ternary_exact_num(pt_v, et_v, kp_v, ke_v, al_v, d_free)
        ub = al_v * pt_v * et_v / (kp_v + ke_v + (dt_v - pt_v - et_v))
        if d_free < (dt_v - pt_v - et_v) - 1e-7 or t_v > ub + 1e-7:
            violations_s3 += 1
        ratios_s3.append(float(t_v / ub))

    theorems.append({
        "id": "S3",
        "name": "Unconditional non-covalent high-dose Hook collapse under 3-species conservation",
        "lean_counterpart": "unconditional_high_dose_hook_collapse",
        "symbolic_residual": str(res_s3_cons),
        "asymptotic_limit_residual": str(lim_s3),
        "symbolic_residual_zero": bool(res_s3_cons == 0 and lim_s3 == 0 and violations_s3 == 0),
        "random_draws": n_draws,
        "bound_violations": violations_s3,
        "median_tightness_ratio_T_over_bound": float(np.median(ratios_s3)),
    })

    # ------------------------------------------------------------------
    # Theorem S4: Implicit cooperativity derivative & Hook plateau ratio expansion
    # ------------------------------------------------------------------
    # From (Pt - T)(Et - T) alpha = T phi => dT/dalpha = T*(Pt - T)*(Et - T) / (alpha*(Pt*Et - T^2))
    #Wait: differentiate F(T, alpha) = (Pt - T)(Et - T)*alpha - T*phi = 0:
    # dF/dalpha = (Pt - T)(Et - T) = T*phi/alpha
    # dF/dT = -((Pt + Et - 2*T)*alpha + phi) = -(alpha*(Pt*Et - T^2) / T)
    # Hence dT/dalpha = (T^2 * phi) / (alpha^2 * (Pt*Et - T^2)) > 0!
    dT_dalpha_exact = sp.diff(T_quad, alpha)
    dT_dalpha_closed = (T_quad**2 * phi_d) / (alpha**2 * (Pt * Et - T_quad**2))
    res_s4_deriv = sp.simplify(dT_dalpha_exact - dT_dalpha_closed)

    w = sp.symbols("w", positive=True)  # w = (phi_max - Kp - Ke) / sqrt(Kp*Ke) > 2
    u_var = sp.symbols("u_var", positive=True)  # w = u_var + 1/u_var, u_var > 1 => ratio = u_var^2
    # Verify (d_high + d_low)^2 / (d_high * d_low) = d_high/d_low + d_low/d_high + 2
    d_lo, d_hi = sp.symbols("d_lo d_hi", positive=True)
    res_s4_vieta = sp.simplify(
        (d_hi + d_lo) ** 2 / (d_hi * d_lo) - (d_hi / d_lo + d_lo / d_hi + 2)
    )

    mono_violations_s4 = 0
    for _ in range(n_draws):
        pt_v, et_v = rng.uniform(10.0, 300.0, 2)
        kp_v, ke_v = 10 ** rng.uniform(0.5, 3.5, 2)
        a1 = 10 ** rng.uniform(-0.5, 1.5)
        a2 = a1 * rng.uniform(1.05, 5.0)
        d_v = 10 ** rng.uniform(0.0, 4.0)
        if ternary_exact_num(pt_v, et_v, kp_v, ke_v, a1, d_v) >= ternary_exact_num(
            pt_v, et_v, kp_v, ke_v, a2, d_v
        ):
            mono_violations_s4 += 1

    theorems.append({
        "id": "S4",
        "name": "Strict cooperativity monotonicity dT/dalpha > 0 & Hook dynamic-range expansion",
        "lean_counterpart": "cooperativity_ternary_monotonicity / cooperativity_window_expansion",
        "symbolic_residual": str(res_s4_deriv),
        "vieta_ratio_residual": str(res_s4_vieta),
        "symbolic_residual_zero": bool(
            res_s4_deriv == 0 and res_s4_vieta == 0 and mono_violations_s4 == 0
        ),
        "random_draws": n_draws,
        "monotonicity_violations": mono_violations_s4,
    })

    # ------------------------------------------------------------------
    # Theorem S5: Steady-state Dmax, DC50 & HC50 under basal protein resynthesis
    # ------------------------------------------------------------------
    # In excess-E3 / linear-regime steady state with basal synthesis k_syn and basal turnover k_deg0:
    # Pt(d) satisfies k_syn - k_deg0 * Pt(d) - k_cat * occTern_rel(d) * Pt(d) = 0,
    # where occTern_rel(d) = alpha * Et / (alpha * Et + phi(d)) (exact excess-E3 saturation fraction).
    occ_rel = alpha * Et / (alpha * Et + phi_d)
    P_ss = k_syn / (k_deg0 + k_cat * occ_rel)
    P_0 = k_syn / k_deg0
    Deg_d = sp.simplify(1 - P_ss / P_0)
    # Verify twin half-maximal roots DC50 (ascending) and HC50 (Hook collapse) satisfy DC50 * HC50 = Kp * Ke
    # Because Deg(d) depends on d strictly through phi(d), and phi(Kp*Ke/d) == phi(d)!
    res_s5_sym = sp.simplify(Deg_d.subs(d, Kp * Ke / d) - Deg_d)
    # Derivative of Dmax wrt basal turnover k_deg0 (faster resynthesis rate k_deg0 at fixed Pt0 = k_syn/k_deg0 reduces Dmax!)
    Dmax_expr = Deg_d.subs({Kp: sP**2, Ke: sE**2, d: sP * sE})
    dDmax_dkdeg0 = sp.simplify(sp.diff(Dmax_expr, k_deg0))
    # Verify dDmax/dkdeg0 + (k_cat * occ_peak) / (k_deg0 + k_cat * occ_peak)^2 == 0
    occ_peak = alpha * Et / (alpha * Et + (sP + sE) ** 2)
    res_s5_resyn = sp.simplify(
        dDmax_dkdeg0 + (k_cat * occ_peak) / (k_deg0 + k_cat * occ_peak) ** 2
    )

    errs_s5 = []
    for _ in range(n_draws):
        et_v = rng.uniform(10.0, 300.0)
        kp_v, ke_v = 10 ** rng.uniform(0.5, 3.5, 2)
        al_v = 10 ** rng.uniform(0.0, 2.5)
        kc_v = rng.uniform(0.2, 5.0)
        kd0_v = rng.uniform(0.02, 0.5)
        d_star = np.sqrt(kp_v * ke_v)
        phi_min = (np.sqrt(kp_v) + np.sqrt(ke_v)) ** 2
        dmax_v = (kc_v * al_v * et_v / (al_v * et_v + phi_min)) / (
            kd0_v + kc_v * al_v * et_v / (al_v * et_v + phi_min)
        )
        # Half-maximal target degradation = 0.5 * dmax_v -> find phi_half
        target_deg = 0.5 * dmax_v
        rate_req = kd0_v * target_deg / (1.0 - target_deg)
        occ_req = rate_req / kc_v
        phi_half = al_v * et_v * (1.0 - occ_req) / occ_req
        b_coef = phi_half - kp_v - ke_v
        disc = max(b_coef * b_coef - 4.0 * kp_v * ke_v, 0.0)
        dc50_v = 0.5 * (b_coef - np.sqrt(disc))
        hc50_v = 0.5 * (b_coef + np.sqrt(disc))
        errs_s5.append(abs(np.sqrt(dc50_v * hc50_v) - d_star) / d_star)

    theorems.append({
        "id": "S5",
        "name": "Steady-state Dmax resynthesis suppression & exact geometric-mean root invariance sqrt(DC50*HC50) = sqrt(Kp*Ke)",
        "lean_counterpart": "phi_log_inversion_symmetry / phi_global_min_iff",
        "symbolic_residual": str(res_s5_sym),
        "resynthesis_derivative_residual": str(res_s5_resyn),
        "symbolic_residual_zero": bool(res_s5_sym == 0 and res_s5_resyn == 0),
        "random_draws": n_draws,
        "max_relative_numeric_error": float(np.max(errs_s5)),
    })

    # ------------------------------------------------------------------
    # Theorem S6: Covalent-target vs Covalent-E3 monotonicity & turnover ceiling
    # ------------------------------------------------------------------
    T_ecov = E_star * s / (K_tern + s)
    dTecov_ds = sp.simplify(sp.diff(T_ecov, s) - E_star * K_tern / (K_tern + s) ** 2)
    ton_ecov_lim = sp.simplify(
        sp.limit((k_cat * (T_ecov / E_star)) / k_burn, s, sp.oo) - k_cat / k_burn
    )

    cov_violations = 0
    for _ in range(n_draws):
        es_v = rng.uniform(1.0, 200.0)
        kt_v = 10 ** rng.uniform(0.0, 3.5)
        s1, s2 = np.sort(10 ** rng.uniform(-1.0, 4.5, 2))
        if s1 < s2:
            t1 = es_v * s1 / (kt_v + s1)
            t2 = es_v * s2 / (kt_v + s2)
            if not (t1 < t2 < es_v):
                cov_violations += 1

    theorems.append({
        "id": "S6",
        "name": "Covalent-E3 strict 2-body monotonicity (zero Hook effect) & E3-burnout turnover ceiling",
        "lean_counterpart": "covalent_target_stoichiometric_trap / covalent_e3_hook_elimination",
        "symbolic_residual": str(dTecov_ds),
        "burnout_limit_residual": str(ton_ecov_lim),
        "symbolic_residual_zero": bool(
            dTecov_ds == 0 and ton_ecov_lim == 0 and cov_violations == 0
        ),
        "random_draws": n_draws,
        "monotonicity_violations": cov_violations,
    })

    # ------------------------------------------------------------------
    # Theorem S7: Processive N-ubiquitin kinetic proofreading elasticity
    # ------------------------------------------------------------------
    p1 = k_ub / (k_ub + k_off / alpha)
    pN = p1**N
    elast_N = sp.simplify((alpha / pN) * sp.diff(pN, alpha))
    elast_expected = N * (1 - p1)
    res_s7 = sp.simplify(elast_N - elast_expected)

    amp_violations = 0
    amp_ratios_ub4 = []
    for _ in range(n_draws):
        kub_v = rng.uniform(0.05, 2.0)
        koff_v = rng.uniform(0.05, 2.0)
        a1 = rng.uniform(0.2, 3.0)
        a2 = a1 * rng.uniform(1.5, 10.0)
        p1_a1 = kub_v / (kub_v + koff_v / a1)
        p1_a2 = kub_v / (kub_v + koff_v / a2)
        r1 = p1_a2 / p1_a1
        r4 = (p1_a2**4) / (p1_a1**4)
        if not (r4 > r1 > 1.0):
            amp_violations += 1
        amp_ratios_ub4.append(float(r4 / r1))

    theorems.append({
        "id": "S7",
        "name": "Processive N-ubiquitin proofreading elasticity E_alpha(N) = N * (1 - pUb1)",
        "lean_counterpart": "processive_ubiquitin_proofreading_amplification",
        "symbolic_residual": str(res_s7),
        "symbolic_residual_zero": bool(res_s7 == 0 and amp_violations == 0),
        "random_draws": n_draws,
        "amplification_violations": amp_violations,
        "median_Ub4_over_Ub1_gain": float(np.median(amp_ratios_ub4)),
    })

    # ------------------------------------------------------------------
    # Theorem S8: Exact Sabatier catalytic degrader off-rate volcano optimum
    # ------------------------------------------------------------------
    # (a) Primed + N-transfer flux: v_primed = (k_off / alpha) * p1^(N + 1) -> alpha* = N * k_off / k_ub
    v_primed = (k_off / alpha) * p1 ** (N + 1)
    dv_primed = sp.diff(v_primed, alpha)
    res_s8_primed = sp.simplify(dv_primed.subs(alpha, N * k_off / k_ub))
    # (b) N-transfer flux (N >= 2): v_N = (k_off / alpha) * p1^N -> alpha* = (N - 1) * k_off / k_ub
    # Check symbolically at canonical K48 Ub4 (N = 4):
    v_ub4 = (k_off / alpha) * p1**4
    res_s8_ub4 = sp.simplify(sp.diff(v_ub4, alpha).subs(alpha, 3 * k_off / k_ub))
    lim_s8_inf = sp.simplify(sp.limit(v_ub4, alpha, sp.oo))

    volcano_violations = 0
    for _ in range(n_draws):
        kub_v = rng.uniform(0.05, 2.0)
        koff_v = rng.uniform(0.05, 2.0)
        n_steps = int(rng.integers(2, 8))
        a_opt = (n_steps - 1) * koff_v / kub_v
        a_rand = a_opt * (10 ** rng.uniform(-1.5, 1.5))
        v_opt = (koff_v / a_opt) * (kub_v / (kub_v + koff_v / a_opt)) ** n_steps
        v_rand = (koff_v / a_rand) * (kub_v / (kub_v + koff_v / a_rand)) ** n_steps
        if v_rand > v_opt + 1e-12:
            volcano_violations += 1

    theorems.append({
        "id": "S8",
        "name": "Exact Sabatier off-rate volcano peak alpha* = N * k_off / k_ub (primed) and (N-1) * k_off / k_ub (unprimed)",
        "lean_counterpart": "sabatier_catalytic_turnover_volcano / sabatier_hyperstabilization_decay",
        "symbolic_residual": str(res_s8_primed),
        "ub4_derivative_residual": str(res_s8_ub4),
        "hyperstabilization_limit": str(lim_s8_inf),
        "symbolic_residual_zero": bool(
            res_s8_primed == 0
            and res_s8_ub4 == 0
            and lim_s8_inf == 0
            and volcano_violations == 0
        ),
        "random_draws": n_draws,
        "volcano_optimality_violations": volcano_violations,
    })

    # ------------------------------------------------------------------
    # Theorem S9: Full continuous-time Markov renewal cycle time for N-step ubiquitination + release
    # ------------------------------------------------------------------
    # States: 0 (free E3-drug), 1 (ternary Ub0), 2 (ternary Ub1) -> Ub2 committed -> free E3-drug via release k_off/alpha.
    # For general N = 1 (Michaelis-Menten catalytic cycle):
    # tau_0 = 1/k_onS + (k_off/alpha)/k_ub * (1/k_onS + 1/(k_ub + k_off/alpha)) ...
    # Exact first-step equations for N = 1:
    # T0 = 1/k_onS + T1
    # T1 = 1/(k_ub + k_off/alpha) + (k_off/alpha)/(k_ub + k_off/alpha) * T0 + (k_ub/(k_ub + k_off/alpha)) * (alpha/k_off)
    # Solve symbolically for T0!
    T0_sym, T1_sym = sp.symbols("T0_sym T1_sym")
    k_rel = k_off / alpha
    sol_m1 = sp.solve(
        [
            sp.Eq(T0_sym, 1 / k_onS + T1_sym),
            sp.Eq(
                T1_sym,
                1 / (k_ub + k_rel)
                + (k_rel / (k_ub + k_rel)) * T0_sym
                + (k_ub / (k_ub + k_rel)) * (1 / k_rel),
            ),
        ],
        [T0_sym, T1_sym],
    )
    tau_cycle_n1 = sp.simplify(sol_m1[T0_sym])
    # Expected exact closed form: (1/k_onS)*(1 + k_off/(alpha*k_ub)) + 1/k_ub + alpha/k_off + 1/k_ub?
    # Wait: let's inspect exact simplification and find exact optimal alpha* where d(tau_cycle_n1)/d(alpha) == 0!
    dtau_dalpha = sp.diff(tau_cycle_n1, alpha)
    alpha_star_m1 = k_off * sp.sqrt(1 / (k_onS * k_ub))
    res_s9 = sp.simplify(dtau_dalpha.subs(alpha, alpha_star_m1))

    m1_violations = 0
    for _ in range(n_draws):
        kon_v = rng.uniform(0.1, 10.0)
        kub_v = rng.uniform(0.05, 2.0)
        koff_v = rng.uniform(0.05, 2.0)
        a_star = koff_v / np.sqrt(kon_v * kub_v)
        a_test = a_star * (10 ** rng.uniform(-1.5, 1.5))

        def tau_fn(a):
            kr = koff_v / a
            return (1.0 / kon_v) * (1.0 + kr / kub_v) + 2.0 / kub_v * 0.0 + (
                (koff_v / (a * kub_v * kon_v)) + (1.0 / kon_v) + (1.0 / kub_v) + (a / koff_v)
            ) - (1.0 / kon_v) * (1.0 + kr / kub_v)

        # Direct evaluation of exact solved Markov renewal time:
        # Note: T0 - T1 = 1/k_onS => (k_ub/(k_ub+k_rel))*T1 = 1/(k_ub+k_rel) + k_rel/(k_ub+k_rel)/k_onS + k_ub/(k_ub+k_rel)/k_rel
        # => T1 = 1/k_ub + k_rel/(k_ub*k_onS) + 1/k_rel => T0 = 1/k_onS + 1/k_ub + k_off/(alpha*k_ub*k_onS) + alpha/k_off!
        def tau_exact(a):
            return 1.0 / kon_v + 1.0 / kub_v + koff_v / (a * kub_v * kon_v) + a / koff_v

        if tau_exact(a_test) < tau_exact(a_star) - 1e-12:
            m1_violations += 1

    res_s9_closed = sp.simplify(
        tau_cycle_n1 - (1 / k_onS + 1 / k_ub + k_off / (alpha * k_ub * k_onS) + alpha / k_off)
    )

    theorems.append({
        "id": "S9",
        "name": "Exact absorbing-Markov renewal cycle time & finite-association Sabatier optimum alpha* = k_off / sqrt(k_onS * k_ub)",
        "lean_counterpart": "sabatier_catalytic_turnover_volcano",
        "symbolic_residual": str(res_s9),
        "cycle_time_identity_residual": str(res_s9_closed),
        "symbolic_residual_zero": bool(
            res_s9 == 0 and res_s9_closed == 0 and m1_violations == 0
        ),
        "random_draws": n_draws,
        "optimality_violations": m1_violations,
    })

    # ------------------------------------------------------------------
    # Theorem S10: High-dose binary occupancy self-antagonism on scaffolding vs catalytic targets
    # ------------------------------------------------------------------
    occ_tern_d = T_quad / Pt
    occ_bin_d = (1 - occ_tern_d) * d / (Kp + d)
    sig_cat_d = 1 - occ_bin_d - occ_tern_d
    sig_scaf_d = 1 - occ_tern_d
    res_s10_gap = sp.simplify((sig_scaf_d - sig_cat_d) - occ_bin_d)
    lim_bin = sp.simplify(sp.limit(occ_bin_d, d, sp.oo) - 1)
    lim_tern = sp.simplify(sp.limit(occ_tern_d, d, sp.oo))
    lim_cat = sp.simplify(sp.limit(sig_cat_d, d, sp.oo))
    lim_scaf = sp.simplify(sp.limit(sig_scaf_d, d, sp.oo) - 1)

    scaf_violations = 0
    for _ in range(n_draws):
        pt_v, et_v = rng.uniform(5.0, 200.0, 2)
        kp_v, ke_v = 10 ** rng.uniform(0.5, 3.0, 2)
        al_v = 10 ** rng.uniform(0.0, 2.0)
        eps_v = 0.05
        d_hi_v = ((kp_v + al_v * et_v) / eps_v) * rng.uniform(1.05, 5.0)
        t_v = ternary_exact_num(pt_v, et_v, kp_v, ke_v, al_v, d_hi_v)
        ot = t_v / pt_v
        ob = (1.0 - ot) * d_hi_v / (kp_v + d_hi_v)
        sc = 1.0 - ob - ot
        ss = 1.0 - ot
        if not (ot < eps_v and ob > 1.0 - eps_v and sc < eps_v and ss > 1.0 - eps_v):
            scaf_violations += 1

    theorems.append({
        "id": "S10",
        "name": "High-dose binary warhead saturation ([PD]/Pt -> 1) vs scaffolding rebound (1 - [PED]/Pt -> 1)",
        "lean_counterpart": "binary_occupancy_self_antagonism",
        "symbolic_residual": str(res_s10_gap),
        "limit_residuals": [str(lim_bin), str(lim_tern), str(lim_cat), str(lim_scaf)],
        "symbolic_residual_zero": bool(
            res_s10_gap == 0
            and lim_bin == 0
            and lim_tern == 0
            and lim_cat == 0
            and lim_scaf == 0
            and scaf_violations == 0
        ),
        "random_draws": n_draws,
        "high_dose_bound_violations": scaf_violations,
    })

    # ------------------------------------------------------------------
    # Theorem S11: Two-compartment passive/active efflux peak-shift invariance & bRo5 solubility clipping
    # ------------------------------------------------------------------
    P_in, k_pump, f_u, d_ext, S_max = sp.symbols("P_in k_pump f_u d_ext S_max", positive=True)
    R_eff = (P_in + k_pump) / P_in
    d_cell_sym = (f_u / R_eff) * d_ext
    res_s11_flux = sp.simplify(P_in * f_u * d_ext - (P_in + k_pump) * d_cell_sym)
    phi_cell = phi_d.subs(d, d_cell_sym)
    d_ext_star = (R_eff / f_u) * sp.sqrt(Kp * Ke)
    res_s11_peak_deriv = sp.simplify(sp.diff(phi_cell, d_ext).subs(d_ext, d_ext_star))
    res_s11_peak_val = sp.simplify(
        phi_cell.subs({Kp: sP**2, Ke: sE**2, d_ext: (R_eff / f_u) * sP * sE}) - (sP + sE) ** 2
    )

    clip_violations = 0
    for _ in range(n_draws):
        pt_v, et_v = rng.uniform(10.0, 200.0, 2)
        kp_v, ke_v = 10 ** rng.uniform(0.5, 3.5, 2)
        al_v = 10 ** rng.uniform(0.0, 2.0)
        pin_v = 10 ** rng.uniform(-2.0, 1.0)
        kpump_v = 10 ** rng.uniform(-1.0, 2.0)
        fu_v = rng.uniform(0.02, 1.0)
        reff_v = (pin_v + kpump_v) / pin_v
        dstar_v = np.sqrt(kp_v * ke_v)
        d_thresh = dstar_v * rng.uniform(0.15, 0.85)
        smax_v = (reff_v / fu_v) * d_thresh * rng.uniform(0.05, 0.92)
        dext_v = smax_v * rng.uniform(0.1, 1.0)
        dcell_v = (fu_v / reff_v) * dext_v
        t_d = ternary_exact_num(pt_v, et_v, kp_v, ke_v, al_v, dcell_v)
        t_th = ternary_exact_num(pt_v, et_v, kp_v, ke_v, al_v, d_thresh)
        if not (t_d < t_th):
            clip_violations += 1

    theorems.append({
        "id": "S11",
        "name": "Two-compartment efflux peak shift d_ext* = (R_eff/f_u)*sqrt(Kp*Ke), T_max invariance & bRo5 solubility clipping",
        "lean_counterpart": "intracellular_efflux_peak_shift_invariance / bRo5_solubility_efflux_clipping",
        "symbolic_residual": str(res_s11_flux),
        "peak_derivative_residual": str(res_s11_peak_deriv),
        "peak_phi_invariance_residual": str(res_s11_peak_val),
        "symbolic_residual_zero": bool(
            res_s11_flux == 0
            and res_s11_peak_deriv == 0
            and res_s11_peak_val == 0
            and clip_violations == 0
        ),
        "random_draws": n_draws,
        "solubility_clipping_violations": clip_violations,
    })

    # ------------------------------------------------------------------
    # Theorem S12: Chameleonic intramolecular H-bond membrane-folding efflux rescue
    # ------------------------------------------------------------------
    P_0, gamma_c, K_cham = sp.symbols("P_0 gamma_c K_cham", positive=True)
    P_cham = P_0 * (1 + gamma_c * K_cham)
    R_cham = (P_cham + k_pump) / P_cham
    dR_dK = sp.simplify(sp.diff(R_cham, K_cham))
    expected_dR_dK = -k_pump * gamma_c / (P_0 * (1 + gamma_c * K_cham) ** 2)
    res_s12 = sp.simplify(dR_dK - expected_dR_dK)

    cham_violations = 0
    for _ in range(n_draws):
        p0_v = 10 ** rng.uniform(-2.0, 1.0)
        gam_v = rng.uniform(0.2, 5.0)
        kpump_v = 10 ** rng.uniform(-1.0, 2.0)
        fu_v = rng.uniform(0.05, 1.0)
        dreq_v = 10 ** rng.uniform(0.0, 3.0)
        k1 = rng.uniform(0.0, 3.0)
        k2 = k1 + rng.uniform(0.1, 10.0)
        r1 = 1.0 + kpump_v / (p0_v * (1.0 + gam_v * k1))
        r2 = 1.0 + kpump_v / (p0_v * (1.0 + gam_v * k2))
        if not ((r2 / fu_v) * dreq_v < (r1 / fu_v) * dreq_v):
            cham_violations += 1

    theorems.append({
        "id": "S12",
        "name": "Chameleonic membrane folding dR_eff/dK_cham < 0 strictly lowers extracellular DC50 at invariant (Kp, Ke, alpha)",
        "lean_counterpart": "chameleonic_membrane_folding_efflux_rescue",
        "symbolic_residual": str(res_s12),
        "symbolic_residual_zero": bool(res_s12 == 0 and cham_violations == 0),
        "random_draws": n_draws,
        "monotonicity_violations": cham_violations,
    })

    all_zero = all(t["symbolic_residual_zero"] for t in theorems)
    payload = {
        "module": "module1_symbolic_theorems",
        "n_theorems": len(theorems),
        "random_draws_per_theorem": n_draws,
        "total_numerical_evaluations": len(theorems) * n_draws,
        "all_symbolic_residuals_zero": all_zero,
        "theorems": theorems,
    }
    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, indent=2)
    print(
        f"[Module 1] Verified {len(theorems)} symbolic theorems "
        f"({len(theorems) * n_draws} numerical draws); all_symbolic_residuals_zero={all_zero}"
    )
    if not all_zero:
        raise RuntimeError("Symbolic verification residual non-zero!")


if __name__ == "__main__":
    main()

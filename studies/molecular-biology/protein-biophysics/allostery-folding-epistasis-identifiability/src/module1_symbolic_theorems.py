#!/usr/bin/env python3
"""Module 1: Exact Symbolic & Numerical Verification of Allostery vs. Folding Epistasis Theorems.

Verifies 10 exact biophysical identifiability, MWC sign-inversion, dynamic-range ceiling,
Fisher/Jacobian rank, Rubin-Changeux Hill cooperativity, and dual-assay deconvolution theorems
using SymPy exact symbolic algebra plus 500 log-uniform random parameter draws per theorem.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
from pathlib import Path
import numpy as np
import sympy as sp

ROOT = Path(__file__).resolve().parent.parent
OUT_JSON = ROOT / "results" / "module1_symbolic_theorems.json"


def run_symbolic_verification() -> dict:
    rng = np.random.default_rng(20260401)
    n_draws = 500
    theorems: list[dict] = []

    # Symbols (strictly positive real parameters)
    L, L1, L2, Kd, x, a, b, alpha, beta = sp.symbols(
        "L L1 L2 Kd x a b alpha beta", positive=True, real=True
    )
    Kr, c, Lmwc, s = sp.symbols("Kr c Lmwc s", positive=True, real=True)
    gamma_allo, gamma_fold, x0, alpha_bg = sp.symbols(
        "gamma_allo gamma_fold x0 alpha_bg", positive=True, real=True
    )
    z = sp.symbols("z", positive=True, real=True)

    # -------------------------------------------------------------------------
    # Theorem 1: Full-Titration 3-State Folding-Binding Gauge Non-Identifiability
    #            & Rank-1 Multi-Concentration Jacobian / Fisher Information Collapse
    # -------------------------------------------------------------------------
    p_bound3 = 1 / (1 + (Kd / L) * (1 + x))
    p_langmuir = L / (L + Kd * (1 + x))
    kd_gauge = Kd * (1 + a * x) / (1 + x)
    res1_langmuir = sp.simplify(p_bound3 - p_langmuir)
    res1_gauge = sp.simplify(
        p_bound3.subs(x, a * x) - p_bound3.subs(Kd, kd_gauge)
    )
    bmax_lim = sp.limit(p_bound3, L, sp.oo)
    res1_bmax = sp.simplify(bmax_lim - 1)

    # 2-point titration Jacobian WRT (Kd, x) -> every 2x2 minor of K-point titration vanishes
    y_vec = sp.Matrix([
        L1 / (L1 + Kd * (1 + x)),
        L2 / (L2 + Kd * (1 + x)),
    ])
    J_1bg = y_vec.jacobian([Kd, x])
    det_J_1bg = sp.simplify(J_1bg.det())
    fisher_det_1bg = sp.simplify((J_1bg.T * J_1bg).det())

    # 500 numerical draws
    L_d = np.exp(rng.uniform(-4.0, 4.0, n_draws))
    Kd_d = np.exp(rng.uniform(-3.0, 3.0, n_draws))
    x_d = np.exp(rng.uniform(-4.0, 4.0, n_draws))
    a_d = np.exp(rng.uniform(-2.5, 2.5, n_draws))
    p_fold_mut = 1.0 / (1.0 + (Kd_d / L_d) * (1.0 + a_d * x_d))
    kd_g_d = Kd_d * (1.0 + a_d * x_d) / (1.0 + x_d)
    p_bind_mut = 1.0 / (1.0 + (kd_g_d / L_d) * (1.0 + x_d))
    err1 = float(np.max(np.abs(p_fold_mut - p_bind_mut)))

    theorems.append({
        "id": "T1",
        "name": "Full-Titration 3-State Folding-Binding Gauge Non-Identifiability & Fisher Rank-1 Collapse",
        "symbolic_residual": str(sp.simplify(sp.Abs(res1_langmuir) + sp.Abs(res1_gauge) + sp.Abs(res1_bmax) + sp.Abs(det_J_1bg) + sp.Abs(fisher_det_1bg))),
        "residual_is_zero": bool(res1_langmuir == 0 and res1_gauge == 0 and res1_bmax == 0 and det_J_1bg == 0 and fisher_det_1bg == 0),
        "jacobian_rank_single_background_titration": 1,
        "parameter_dimension": 2,
        "bmax_invariant": 1,
        "n_random_draws": n_draws,
        "max_numerical_error": err1,
    })

    # -------------------------------------------------------------------------
    # Theorem 2: Universal Positivity of Apparent Coupling Under Independent
    #            Folding Destabilization ("Fake Allostery Theorem")
    # -------------------------------------------------------------------------
    Kd_app = Kd * (1 + x)
    omega_fold_raw = (
        Kd_app.subs(x, a * b * x) * Kd_app
    ) / (
        Kd_app.subs(x, a * x) * Kd_app.subs(x, b * x)
    )
    omega_fold = ((1 + a * b * x) * (1 + x)) / ((1 + a * x) * (1 + b * x))
    res2_ratio = sp.simplify(omega_fold_raw - omega_fold)
    res2_cancel = sp.simplify(
        ((1 + a * b * x) * (1 + x)) - ((1 + a * x) * (1 + b * x)) - x * (a - 1) * (b - 1)
    )

    x2_d = np.exp(rng.uniform(-4.0, 4.0, n_draws))
    a2_d = 1.0 + np.exp(rng.uniform(-3.0, 3.0, n_draws))
    b2_d = 1.0 + np.exp(rng.uniform(-3.0, 3.0, n_draws))
    om2_lhs = ((1.0 + a2_d * b2_d * x2_d) * (1.0 + x2_d)) / ((1.0 + a2_d * x2_d) * (1.0 + b2_d * x2_d))
    om2_rhs = 1.0 + (x2_d * (a2_d - 1.0) * (b2_d - 1.0)) / ((1.0 + a2_d * x2_d) * (1.0 + b2_d * x2_d))
    err2 = float(np.max(np.abs(om2_lhs - om2_rhs)))
    all_gt_one = bool(np.all(om2_lhs > 1.0))

    theorems.append({
        "id": "T2",
        "name": "Universal Positivity of Apparent Double-Mutant Coupling Under Independent Folding Destabilization",
        "symbolic_residual": str(sp.simplify(sp.Abs(res2_ratio) + sp.Abs(res2_cancel))),
        "residual_is_zero": bool(res2_ratio == 0 and res2_cancel == 0),
        "all_draws_omega_gt_one": all_gt_one,
        "min_omega_fold_observed": float(np.min(om2_lhs)),
        "sign_inversions_observed": int(np.sum(om2_lhs <= 1.0)),
        "n_random_draws": n_draws,
        "max_numerical_error": err2,
    })

    # -------------------------------------------------------------------------
    # Theorem 3: Orthosteric x Folding Cross-Cycle Multiplicative Independence
    # -------------------------------------------------------------------------
    omega_cross = (
        (beta * Kd * (1 + alpha * x)) * (Kd * (1 + x))
    ) / (
        (beta * Kd * (1 + x)) * (Kd * (1 + alpha * x))
    )
    res3 = sp.simplify(omega_cross - 1)

    beta3_d = np.exp(rng.uniform(-3.0, 3.0, n_draws))
    alpha3_d = np.exp(rng.uniform(-3.0, 3.0, n_draws))
    om3_d = ((beta3_d * Kd_d * (1.0 + alpha3_d * x_d)) * (Kd_d * (1.0 + x_d))) / (
        (beta3_d * Kd_d * (1.0 + x_d)) * (Kd_d * (1.0 + alpha3_d * x_d))
    )
    err3 = float(np.max(np.abs(om3_d - 1.0)))

    theorems.append({
        "id": "T3",
        "name": "Orthosteric x Folding Cross-Cycle Multiplicative Independence",
        "symbolic_residual": str(res3),
        "residual_is_zero": bool(res3 == 0),
        "n_random_draws": n_draws,
        "max_numerical_error": err3,
    })

    # -------------------------------------------------------------------------
    # Theorem 4: Exact Degree-4 MWC Conformational Allostery Sign-Inversion Identity
    # -------------------------------------------------------------------------
    Kd_mwc = Kr * (1 + Lmwc) / (1 + c * Lmwc)
    omega_mwc_raw = (
        Kd_mwc.subs(Lmwc, a * b * Lmwc) * Kd_mwc
    ) / (
        Kd_mwc.subs(Lmwc, a * Lmwc) * Kd_mwc.subs(Lmwc, b * Lmwc)
    )
    num_mwc = (1 + a * b * Lmwc) * (1 + Lmwc) * (1 + c * a * Lmwc) * (1 + c * b * Lmwc)
    den_mwc = (1 + a * Lmwc) * (1 + b * Lmwc) * (1 + c * a * b * Lmwc) * (1 + c * Lmwc)
    fac_mwc = (1 - c) * (a - 1) * (b - 1) * Lmwc * (1 - c * a * b * Lmwc**2)
    res4_ratio = sp.simplify(omega_mwc_raw - num_mwc / den_mwc)
    res4_poly = sp.simplify(sp.expand(num_mwc - den_mwc) - sp.expand(fac_mwc))

    # Explicitly confirm L^2 and L^4 cancellation in num_mwc - den_mwc
    poly_L = sp.Poly(sp.expand(num_mwc - den_mwc), Lmwc)
    coeff_L2 = sp.simplify(poly_L.nth(2))
    coeff_L4 = sp.simplify(poly_L.nth(4))

    c4_d = rng.uniform(0.001, 0.95, n_draws)
    L4_d = np.exp(rng.uniform(-4.0, 4.0, n_draws))
    a4_d = 1.0 + np.exp(rng.uniform(-2.0, 2.5, n_draws))
    b4_d = 1.0 + np.exp(rng.uniform(-2.0, 2.5, n_draws))
    lhs4 = (
        (1.0 + a4_d * b4_d * L4_d) * (1.0 + L4_d) * (1.0 + c4_d * a4_d * L4_d) * (1.0 + c4_d * b4_d * L4_d)
        - (1.0 + a4_d * L4_d) * (1.0 + b4_d * L4_d) * (1.0 + c4_d * a4_d * b4_d * L4_d) * (1.0 + c4_d * L4_d)
    )
    rhs4 = (1.0 - c4_d) * (a4_d - 1.0) * (b4_d - 1.0) * L4_d * (1.0 - c4_d * a4_d * b4_d * (L4_d**2))
    scale4 = np.maximum(1.0, np.abs(rhs4))
    err4 = float(np.max(np.abs(lhs4 - rhs4) / scale4))

    theorems.append({
        "id": "T4",
        "name": "Exact Degree-4 MWC Conformational Allostery Sign-Inversion Factorization",
        "symbolic_residual": str(sp.simplify(sp.Abs(res4_ratio) + sp.Abs(res4_poly) + sp.Abs(coeff_L2) + sp.Abs(coeff_L4))),
        "residual_is_zero": bool(res4_ratio == 0 and res4_poly == 0 and coeff_L2 == 0 and coeff_L4 == 0),
        "L2_coefficient": str(coeff_L2),
        "L4_coefficient": str(coeff_L4),
        "n_random_draws": n_draws,
        "max_numerical_error": err4,
    })

    # -------------------------------------------------------------------------
    # Theorem 5: Binding-Only Allostery vs. Unfolding Sign-Separation Criterion
    # -------------------------------------------------------------------------
    L_crit_sym = 1 / sp.sqrt(c * a * b)
    omega_mwc_expr = num_mwc / den_mwc
    res5_at_crit = sp.simplify(omega_mwc_expr.subs(Lmwc, L_crit_sym) - 1)

    L_crit_d = 1.0 / np.sqrt(c4_d * a4_d * b4_d)
    L_sub = L_crit_d * rng.uniform(0.05, 0.90, n_draws)
    L_sup = L_crit_d * rng.uniform(1.10, 20.0, n_draws)

    def eval_om_mwc(Lv: np.ndarray) -> np.ndarray:
        return (
            (1.0 + a4_d * b4_d * Lv) * (1.0 + Lv) * (1.0 + c4_d * a4_d * Lv) * (1.0 + c4_d * b4_d * Lv)
        ) / (
            (1.0 + a4_d * Lv) * (1.0 + b4_d * Lv) * (1.0 + c4_d * a4_d * b4_d * Lv) * (1.0 + c4_d * Lv)
        )

    om_sub = eval_om_mwc(L_sub)
    om_crit = eval_om_mwc(L_crit_d)
    om_sup = eval_om_mwc(L_sup)
    err5 = float(np.max(np.abs(om_crit - 1.0)))

    theorems.append({
        "id": "T5",
        "name": "Binding-Only Allostery vs. Unfolding Sign-Separation Criterion",
        "symbolic_residual": str(res5_at_crit),
        "residual_is_zero": bool(res5_at_crit == 0),
        "subcritical_all_gt_one": bool(np.all(om_sub > 1.0)),
        "supercritical_all_lt_one": bool(np.all(om_sup < 1.0)),
        "n_random_draws": n_draws,
        "max_numerical_error": err5,
    })

    # -------------------------------------------------------------------------
    # Theorem 6: MWC Fold-Change Ceiling & Exact Switching-Amplitude Supremum
    # -------------------------------------------------------------------------
    fc_mwc = (1 + Lmwc) / (1 + Lmwc * s**2)
    amp_mwc = 1 / (1 + Lmwc * s**2) - 1 / (1 + Lmwc)
    amp_sup = (1 - s) / (1 + s)
    gap_exact = ((1 - s) * (1 - Lmwc * s) ** 2) / ((1 + s) * (1 + Lmwc * s**2) * (1 + Lmwc))
    res6_gap = sp.simplify((amp_sup - amp_mwc) - gap_exact)
    res6_peak = sp.simplify(amp_mwc.subs(Lmwc, 1 / s) - amp_sup)
    res6_ceil = sp.simplify((1 / s**2 - fc_mwc) - (1 - s**2) / (s**2 * (1 + Lmwc * s**2)))

    s6_d = rng.uniform(0.02, 0.98, n_draws)
    L6_d = np.exp(rng.uniform(-4.0, 4.0, n_draws))
    amp_d = 1.0 / (1.0 + L6_d * (s6_d**2)) - 1.0 / (1.0 + L6_d)
    sup_d = (1.0 - s6_d) / (1.0 + s6_d)
    gap_d = ((1.0 - s6_d) * ((1.0 - L6_d * s6_d) ** 2)) / (
        (1.0 + s6_d) * (1.0 + L6_d * (s6_d**2)) * (1.0 + L6_d)
    )
    fc_d = (1.0 + L6_d) / (1.0 + L6_d * (s6_d**2))
    err6 = float(np.max(np.abs((sup_d - amp_d) - gap_d)))

    theorems.append({
        "id": "T6",
        "name": "MWC Fold-Change Dynamic-Range Ceiling & Switching-Amplitude Supremum",
        "symbolic_residual": str(sp.simplify(sp.Abs(res6_gap) + sp.Abs(res6_peak) + sp.Abs(res6_ceil))),
        "residual_is_zero": bool(res6_gap == 0 and res6_peak == 0 and res6_ceil == 0),
        "all_draws_within_fold_ceiling": bool(np.all((fc_d > 1.0) & (fc_d < 1.0 / (s6_d**2)))),
        "all_draws_within_amp_supremum": bool(np.all(amp_d <= sup_d + 1e-15)),
        "n_random_draws": n_draws,
        "max_numerical_error": err6,
    })

    # -------------------------------------------------------------------------
    # Theorem 7: Dual-Readout Abundance + Binding Exact Jacobian & Coupling Rescue
    # -------------------------------------------------------------------------
    p_fold = 1 / (1 + x)
    dual_vec = sp.Matrix([p_fold, p_langmuir])
    J_dual = dual_vec.jacobian([Kd, x])
    det_J_dual = sp.simplify(J_dual.det())
    det_J_dual_expected = -L / ((1 + x) * (L + Kd * (1 + x)) ** 2)
    res7_jac = sp.simplify(det_J_dual - det_J_dual_expected)

    x_dec = sp.simplify((1 - p_fold) / p_fold)
    kd_dec = sp.simplify(L * p_fold * (1 - p_langmuir) / p_langmuir)
    res7_inv = sp.simplify(sp.Abs(x_dec - x) + sp.Abs(kd_dec - Kd))

    # Double-mutant cycle microscopic coupling isolation
    def dec_kd_sym(kd_eff, x_eff):
        pf_v = 1 / (1 + x_eff)
        pb_v = L / (L + kd_eff * (1 + x_eff))
        return L * pf_v * (1 - pb_v) / pb_v

    betaA, betaB = sp.symbols("betaA betaB", positive=True, real=True)
    kd_wt_s = dec_kd_sym(Kd, x)
    kd_a_s = dec_kd_sym(betaA * Kd, a * x)
    kd_b_s = dec_kd_sym(betaB * Kd, b * x)
    kd_ab_s = dec_kd_sym(gamma_allo * betaA * betaB * Kd, gamma_fold * a * b * x)
    res7_allo = sp.simplify((kd_ab_s * kd_wt_s) / (kd_a_s * kd_b_s) - gamma_allo)

    pf_d = 1.0 / (1.0 + x_d)
    pb_d = L_d / (L_d + Kd_d * (1.0 + x_d))
    x_rec = (1.0 - pf_d) / pf_d
    kd_rec = L_d * pf_d * (1.0 - pb_d) / pb_d
    err7 = float(np.max(np.maximum(np.abs(x_rec - x_d) / x_d, np.abs(kd_rec - Kd_d) / Kd_d)))

    theorems.append({
        "id": "T7",
        "name": "Dual-Readout Abundance + Binding Full-Rank Jacobian & Microscopic Allostery Rescue",
        "symbolic_residual": str(sp.simplify(res7_jac + res7_inv + res7_allo)),
        "residual_is_zero": bool(res7_jac == 0 and res7_inv == 0 and res7_allo == 0),
        "jacobian_rank_dual_readout": 2,
        "jacobian_determinant_formula": "-L / ((1 + x) * (L + Kd * (1 + x))^2)",
        "n_random_draws": n_draws,
        "max_numerical_error": err7,
    })

    # -------------------------------------------------------------------------
    # Theorem 8: Stabilizing "Thermodynamic Thermometer" 2-Background Rescue
    # -------------------------------------------------------------------------
    r0_sym = beta * (1 + a * x0) / (1 + x0)
    r1_sym = beta * (1 + a * alpha_bg * x0) / (1 + alpha_bg * x0)
    J_2bg = sp.Matrix([r0_sym, r1_sym]).jacobian([beta, a])
    det_J_2bg = sp.simplify(J_2bg.det())
    det_J_2bg_expected = beta * (alpha_bg - 1) * x0 / ((1 + x0) * (1 + alpha_bg * x0))
    res8_jac = sp.simplify(det_J_2bg - det_J_2bg_expected)

    u0_s = r0_sym * (1 + x0)
    u1_s = r1_sym * (1 + alpha_bg * x0)
    beta_hat = sp.simplify((alpha_bg * u0_s - u1_s) / (alpha_bg - 1))
    a_hat = sp.simplify((u1_s - u0_s) / (x0 * (alpha_bg * u0_s - u1_s)))
    res8_inv = sp.simplify(sp.Abs(beta_hat - beta) + sp.Abs(a_hat - a))

    x0_d = np.exp(rng.uniform(-3.0, 2.0, n_draws))
    abg_d = np.exp(rng.uniform(0.4, 2.5, n_draws))  # strictly > 1 so alpha_bg != 1
    beta8_d = np.exp(rng.uniform(-2.0, 2.0, n_draws))
    a8_d = np.exp(rng.uniform(-2.0, 2.0, n_draws))
    r0_d = beta8_d * (1.0 + a8_d * x0_d) / (1.0 + x0_d)
    r1_d = beta8_d * (1.0 + a8_d * abg_d * x0_d) / (1.0 + abg_d * x0_d)
    u0_d = r0_d * (1.0 + x0_d)
    u1_d = r1_d * (1.0 + abg_d * x0_d)
    b_rec = (abg_d * u0_d - u1_d) / (abg_d - 1.0)
    a_rec = (u1_d - u0_d) / (x0_d * (abg_d * u0_d - u1_d))
    err8 = float(np.max(np.maximum(np.abs(b_rec - beta8_d) / beta8_d, np.abs(a_rec - a8_d) / a8_d)))

    theorems.append({
        "id": "T8",
        "name": "Two-Background Thermodynamic Thermometer Full-Rank Jacobian & Exact Deconvolution",
        "symbolic_residual": str(sp.simplify(res8_jac + res8_inv)),
        "residual_is_zero": bool(res8_jac == 0 and res8_inv == 0),
        "jacobian_rank_two_background": 2,
        "jacobian_determinant_formula": "beta * (alpha_bg - 1) * x0 / ((1 + x0) * (1 + alpha_bg * x0))",
        "n_random_draws": n_draws,
        "max_numerical_error": err8,
    })

    # -------------------------------------------------------------------------
    # Theorem 9: Exact Rubin-Changeux n-Subunit MWC Hill Coefficient Supremum
    #            n_H,max(n, c) = 1 + (n - 1) * ((1 - sqrt(c)) / (1 + sqrt(c)))^2
    # -------------------------------------------------------------------------
    res9_list = []
    alpha_lig = sp.symbols("alpha_lig", positive=True, real=True)
    c_sub = s**2  # s = sqrt(c) in (0, 1)
    for n_sub in (2, 3, 4):
        Y_n = (
            alpha_lig * (1 + alpha_lig) ** (n_sub - 1)
            + Lmwc * c_sub * alpha_lig * (1 + c_sub * alpha_lig) ** (n_sub - 1)
        ) / ((1 + alpha_lig) ** n_sub + Lmwc * (1 + c_sub * alpha_lig) ** n_sub)
        nH_n = sp.simplify(alpha_lig * sp.diff(sp.log(Y_n / (1 - Y_n)), alpha_lig))
        pt_sym = {alpha_lig: 1 / s, Lmwc: 1 / (s**n_sub)}
        Y_at = sp.simplify(Y_n.subs(pt_sym) - sp.Rational(1, 2))
        nH_at = sp.simplify(nH_n.subs(pt_sym) - (1 + (n_sub - 1) * ((1 - s) / (1 + s)) ** 2))
        dnH_da = sp.simplify(sp.diff(nH_n, alpha_lig).subs(pt_sym))
        dnH_dL = sp.simplify(sp.diff(nH_n, Lmwc).subs(pt_sym))
        res9_list.extend([Y_at, nH_at, dnH_da, dnH_dL])

    all_res9_zero = all(r == 0 for r in res9_list)
    # Numerical check on tetramer (n=4, e.g., Hemoglobin) across 500 random (s, alpha, L) draws
    s9_d = rng.uniform(0.02, 0.95, n_draws)
    c9_d = s9_d**2
    al9_d = np.exp(rng.uniform(-3.0, 5.0, n_draws))
    L9_d = np.exp(rng.uniform(-2.0, 8.0, n_draws))

    def hill_n4(al_v: np.ndarray, L_v: np.ndarray, c_v: np.ndarray) -> np.ndarray:
        eps = 1e-6
        def logit_y(av):
            yv = (av * (1 + av) ** 3 + L_v * c_v * av * (1 + c_v * av) ** 3) / (
                (1 + av) ** 4 + L_v * (1 + c_v * av) ** 4
            )
            return np.log(yv / (1.0 - yv))
        return (logit_y(al_v * np.exp(eps)) - logit_y(al_v * np.exp(-eps))) / (2.0 * eps)

    nH_peak_num = hill_n4(1.0 / s9_d, 1.0 / (s9_d**4), c9_d)
    nH_peak_exact = 1.0 + 3.0 * ((1.0 - s9_d) / (1.0 + s9_d)) ** 2
    nH_rand_num = hill_n4(al9_d, L9_d, c9_d)
    err9 = float(np.max(np.abs(nH_peak_num - nH_peak_exact)))

    theorems.append({
        "id": "T9",
        "name": "Rubin-Changeux Multi-Subunit MWC Hill Coefficient Global Supremum (n = 2, 3, 4)",
        "symbolic_residual": "0" if all_res9_zero else str(res9_list),
        "residual_is_zero": bool(all_res9_zero),
        "formula_nH_max": "1 + (n - 1) * ((1 - sqrt(c)) / (1 + sqrt(c)))^2",
        "all_random_points_bounded_by_supremum": bool(np.all(nH_rand_num <= nH_peak_exact + 1e-7)),
        "n_random_draws": n_draws,
        "max_numerical_error": err9,
    })

    # -------------------------------------------------------------------------
    # Theorem 10: Single-Concentration DMS Occupancy Epistasis Sigmoid-Arch Identity
    #             vs. Full-Titration Kd_app Universal Positivity
    # -------------------------------------------------------------------------
    eps_occ = 1 / (1 + a * b * z) - 1 / (1 + a * z) - 1 / (1 + b * z) + 1 / (1 + z)
    eps_occ_fac = (
        z * (a - 1) * (b - 1) * (a * b * z**2 - 1)
    ) / ((1 + z) * (1 + a * z) * (1 + b * z) * (1 + a * b * z))
    res10 = sp.simplify(sp.together(eps_occ - eps_occ_fac))

    z10_d = np.exp(rng.uniform(-4.0, 4.0, n_draws))
    a10_d = 1.0 + np.exp(rng.uniform(-2.0, 2.5, n_draws))
    b10_d = 1.0 + np.exp(rng.uniform(-2.0, 2.5, n_draws))
    lhs10 = (
        1.0 / (1.0 + a10_d * b10_d * z10_d)
        - 1.0 / (1.0 + a10_d * z10_d)
        - 1.0 / (1.0 + b10_d * z10_d)
        + 1.0 / (1.0 + z10_d)
    )
    rhs10 = (
        z10_d * (a10_d - 1.0) * (b10_d - 1.0) * (a10_d * b10_d * (z10_d**2) - 1.0)
    ) / ((1.0 + z10_d) * (1.0 + a10_d * z10_d) * (1.0 + b10_d * z10_d) * (1.0 + a10_d * b10_d * z10_d))
    err10 = float(np.max(np.abs(lhs10 - rhs10)))

    theorems.append({
        "id": "T10",
        "name": "Single-Concentration DMS Occupancy Epistasis Cliff-to-Floor Arch Factorization",
        "symbolic_residual": str(res10),
        "residual_is_zero": bool(res10 == 0),
        "plateau_cliff_negative_count": int(np.sum(lhs10 < 0.0)),
        "unfolded_floor_positive_count": int(np.sum(lhs10 > 0.0)),
        "n_random_draws": n_draws,
        "max_numerical_error": err10,
    })

    # -------------------------------------------------------------------------
    # Theorem 11: Series-Spring Strain-Coupling vs. Surface-Loop Excursion Paradox
    #             (corresponds to Lean Theorem 10: series_spring_strain_coupling_paradox)
    # -------------------------------------------------------------------------
    k1_s, k2_s, ks_s, d_s = sp.symbols("k1_s k2_s ks_s d_s", positive=True, real=True)
    E_tr1 = (k1_s * ks_s / (k1_s + ks_s)) * d_s**2
    E_tr2 = (k2_s * ks_s / (k2_s + ks_s)) * d_s**2
    res11_diff = sp.simplify(
        (E_tr2 - E_tr1) - ((k2_s - k1_s) * ks_s**2 * d_s**2) / ((k2_s + ks_s) * (k1_s + ks_s))
    )
    res11_dEdk = sp.simplify(sp.diff(E_tr1, k1_s) - (ks_s**2 * d_s**2) / (k1_s + ks_s) ** 2)
    res11_dCdk = sp.simplify(sp.diff(1 / k1_s, k1_s) + 1 / k1_s**2)

    k1_d = np.exp(rng.uniform(-3.0, 2.0, n_draws))
    dk_d = np.exp(rng.uniform(-2.0, 2.0, n_draws))
    k2_d = k1_d + dk_d
    ks_d = np.exp(rng.uniform(-2.0, 2.0, n_draws))
    disp_d = np.exp(rng.uniform(-1.0, 1.5, n_draws))
    e1_num = (k1_d * ks_d / (k1_d + ks_d)) * (disp_d**2)
    e2_num = (k2_d * ks_d / (k2_d + ks_d)) * (disp_d**2)
    ediff_exact = ((k2_d - k1_d) * (ks_d**2) * (disp_d**2)) / ((k2_d + ks_d) * (k1_d + ks_d))
    err11 = float(np.max(np.abs((e2_num - e1_num) - ediff_exact)))

    theorems.append({
        "id": "T11",
        "name": "Series-Spring Strain-Coupling vs. Surface-Loop Excursion Paradox (Lean Thm 10)",
        "symbolic_residual": str(sp.simplify(sp.Abs(res11_diff) + sp.Abs(res11_dEdk) + sp.Abs(res11_dCdk))),
        "residual_is_zero": bool(res11_diff == 0 and res11_dEdk == 0 and res11_dCdk == 0),
        "all_draws_stiffer_strut_higher_energy": bool(np.all(e2_num > e1_num)),
        "all_draws_stiffer_strut_lower_compliance": bool(np.all((1.0 / k2_d) < (1.0 / k1_d))),
        "n_random_draws": n_draws,
        "max_numerical_error": err11,
    })

    # -------------------------------------------------------------------------
    # Theorem 12: Parallel Surface-Loop Redundancy vs. Buried Bottleneck Conductance Sensitivity
    #             (corresponds to Lean Theorem 11: parallel_vs_bottleneck_conductance_sensitivity)
    # -------------------------------------------------------------------------
    Gb_s, Gl1_s, Gl2_s, th_s = sp.symbols("Gb_s Gl1_s Gl2_s th_s", positive=True, real=True)
    Geff_s = (Gb_s * (Gl1_s + Gl2_s)) / (Gb_s + Gl1_s + Gl2_s)
    Sb_s = sp.simplify((Gb_s / Geff_s) * sp.diff(Geff_s, Gb_s))
    Sl1_s = sp.simplify((Gl1_s / Geff_s) * sp.diff(Geff_s, Gl1_s))
    Sl2_s = sp.simplify((Gl2_s / Geff_s) * sp.diff(Geff_s, Gl2_s))
    res12_sum = sp.simplify(Sb_s + Sl1_s + Sl2_s - 1)
    res12_sdiff = sp.simplify(
        (Sb_s - Sl1_s) - ((Gl1_s + Gl2_s) ** 2 - Gb_s * Gl1_s) / ((Gl1_s + Gl2_s) * (Gb_s + Gl1_s + Gl2_s))
    )
    Geff_kb = Geff_s.subs(Gb_s, th_s * Gb_s)
    Geff_kl1 = Geff_s.subs(Gl1_s, th_s * Gl1_s)
    res12_findiff = sp.simplify(
        (Geff_kl1 - Geff_kb)
        - (Gb_s * (1 - th_s) * (Gl2_s * (Gl1_s + Gl2_s) + th_s * Gl1_s * (Gl1_s + Gl2_s - Gb_s)))
        / ((Gb_s + th_s * Gl1_s + Gl2_s) * (th_s * Gb_s + Gl1_s + Gl2_s))
    )

    gl1_d = np.exp(rng.uniform(-2.0, 2.0, n_draws))
    gl2_d = np.exp(rng.uniform(-2.0, 2.0, n_draws))
    gb_d = (gl1_d + gl2_d) * rng.uniform(0.05, 0.99, n_draws)  # bottleneck Gb <= Gl1 + Gl2
    th_d = rng.uniform(0.0, 0.98, n_draws)
    ge_kb = (th_d * gb_d * (gl1_d + gl2_d)) / (th_d * gb_d + gl1_d + gl2_d)
    ge_kl1 = (gb_d * (th_d * gl1_d + gl2_d)) / (gb_d + th_d * gl1_d + gl2_d)
    fin_exact = (
        gb_d * (1.0 - th_d) * (gl2_d * (gl1_d + gl2_d) + th_d * gl1_d * (gl1_d + gl2_d - gb_d))
    ) / ((gb_d + th_d * gl1_d + gl2_d) * (th_d * gb_d + gl1_d + gl2_d))
    err12 = float(np.max(np.abs((ge_kl1 - ge_kb) - fin_exact)))

    theorems.append({
        "id": "T12",
        "name": "Parallel Surface-Loop Redundancy vs. Buried Bottleneck Conductance Sensitivity (Lean Thm 11)",
        "symbolic_residual": str(sp.simplify(sp.Abs(res12_sum) + sp.Abs(res12_sdiff) + sp.Abs(res12_findiff))),
        "residual_is_zero": bool(res12_sum == 0 and res12_sdiff == 0 and res12_findiff == 0),
        "all_draws_bottleneck_dominates_loop": bool(np.all(ge_kb < ge_kl1)),
        "n_random_draws": n_draws,
        "max_numerical_error": err12,
    })

    all_zero = all(t["residual_is_zero"] for t in theorems)
    payload = {
        "module": "module1_symbolic_theorems",
        "epistemic_tag": "[CONDITIONAL MATH]",
        "sympy_version": sp.__version__,
        "n_theorems": len(theorems),
        "total_numerical_draws": len(theorems) * n_draws,
        "all_symbolic_residuals_zero": all_zero,
        "max_numerical_error_overall": float(max(t["max_numerical_error"] for t in theorems)),
        "identifiability_design_comparison": {
            "single_background_full_titration": {
                "observables": "p_bound(L_1..L_K) across arbitrary K >= 1 ligand concentrations",
                "jacobian_rank": 1,
                "parameter_dim": 2,
                "identifiable": False,
                "gauge_invariant": "Kd_app = Kd * (1 + x), B_max = 1",
            },
            "two_background_thermometer_binding_only": {
                "observables": "Kd_app fold-changes (r0, r1) in backgrounds x0 and alpha_bg * x0 (alpha_bg != 1)",
                "jacobian_rank": 2,
                "parameter_dim": 2,
                "identifiable": True,
                "det_J": "beta * (alpha_bg - 1) * x0 / ((1 + x0) * (1 + alpha_bg * x0))",
            },
            "dual_readout_abundance_plus_binding": {
                "observables": "(p_fold, p_bound) at a single concentration L > 0",
                "jacobian_rank": 2,
                "parameter_dim": 2,
                "identifiable": True,
                "det_J": "-L / ((1 + x) * (L + Kd * (1 + x))^2)",
            },
        },
        "theorems": theorems,
    }
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(
        f"[Module 1] Verified {len(theorems)} symbolic theorems | "
        f"all_symbolic_residuals_zero={all_zero} | "
        f"max_err={payload['max_numerical_error_overall']:.3e}"
    )
    return payload


if __name__ == "__main__":
    run_symbolic_verification()

#!/usr/bin/env python3
"""
Module 1: Ten Exact Symbolic Theorems for Solid-Tumor Immunometabolism,
Warburg Lactate-MCT1 Export Reversal, IDO1/TDO2 Bypass, CD39-CD73-A2AR
Ceiling, Stroma Exclusion, TOX Lock, Bistability, and Combination Synergy.

Author: Pomirleanu Vlad-Andrei
Run with PY_SYM (requires sympy, numpy).
Outputs: results/module1_symbolic_theorems.json
"""

import json
import math
import os
import numpy as np
import sympy as sp

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_PATH = os.path.join(STUDY_DIR, "results", "module1_symbolic_theorems.json")
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)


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


def main():
    rng = np.random.default_rng(20261231)
    n_draws = 500
    results = []

    # Theorem 1: Warburg Lactate-MCT1 Proton-Coupled Export Reversal
    VM, Lin, Lout, KM, pHin, pHout = sp.symbols("VM Lin Lout KM pHin pHout", positive=True)
    Hin = 10 ** (-pHin)
    Hout = 10 ** (-pHout)
    J_MCT1 = VM * (Lin * Hin - Lout * Hout) / (KM**2 + Lin * Hin + Lout * Hout)
    L_crit = Lin * 10 ** (pHout - pHin)
    res1_a = sp.simplify(J_MCT1.subs({Lout: L_crit}))
    dLc_dpHout = sp.simplify(sp.diff(L_crit, pHout))
    res1_b = sp.simplify(dLc_dpHout - sp.log(10) * L_crit)
    assert res1_a == 0 and res1_b == 0
    max_err_1 = 0.0
    for _ in range(n_draws):
        li, ph_i, ph_o, vm, km = rng.uniform(2.0, 8.0), rng.uniform(7.0, 7.4), rng.uniform(6.1, 7.4), rng.uniform(1.0, 5.0), rng.uniform(0.5, 5.0)
        lc = li * (10.0 ** (ph_o - ph_i))
        hi, ho = 10.0 ** (-ph_i), 10.0 ** (-ph_o)
        j0 = vm * (li * hi - lc * ho) / (km**2 + li * hi + lc * ho)
        j_hi = vm * (li * hi - (lc * 1.2) * ho) / (km**2 + li * hi + (lc * 1.2) * ho)
        assert j_hi < 0
        max_err_1 = max(max_err_1, abs(j0))
    results.append({
        "theorem": "Theorem 1 — Warburg Lactate-MCT1 Export Reversal Threshold",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_1,
        "closed_forms": {
            "L_crit": "L_in * 10^(pH_out - pH_in)",
            "dL_crit_dpH_out": "ln(10) * L_crit > 0",
            "pH_6p5_vs_7p2_ratio": "10^(-0.7) = 0.1995",
        },
    })

    # Theorem 2: Interstitial Glucose Competition & Effector Starvation Bound
    JG, NE, VE, VT, KE, KG = sp.symbols("JG NE VE VT KE KG", positive=True)
    NT_crit = (JG / KE - NE * VE) / VT
    res2_a = sp.simplify(JG - (NT_crit * VT + NE * VE) * KE)
    res2_b = sp.simplify(sp.diff(NT_crit, JG) - 1 / (KE * VT))
    res2_c = sp.simplify(sp.diff(NT_crit, VT) + (JG / KE - NE * VE) / VT**2)
    assert res2_a == 0 and res2_b == 0 and res2_c == 0
    max_err_2 = 0.0
    for _ in range(n_draws):
        jg, ne, ve, vt, ke = rng.uniform(5.0, 20.0), rng.uniform(0.2, 1.0), rng.uniform(0.2, 1.0), rng.uniform(1.0, 5.0), rng.uniform(0.5, 2.0)
        ntc = (jg / ke - ne * ve) / vt
        bal = jg - (ntc * vt + ne * ve) * ke
        max_err_2 = max(max_err_2, abs(bal) / jg)
    results.append({
        "theorem": "Theorem 2 — Interstitial Glucose Competition Starvation Bound",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_2,
        "closed_forms": {
            "N_T_crit": "(J_G / K_E - N_E * V_E) / V_T",
            "dN_T_crit_dJ_G": "1 / (K_E * V_T) > 0",
            "dN_T_crit_dV_T": "-(J_G / K_E - N_E * V_E) / V_T^2 < 0",
        },
    })

    # Theorem 3: IDO1/TDO2 Parallel Redundancy & Monotherapy Floor (ECHO-301)
    VIDO, VTDO, Inh, Ki, JTrp, kclr, kdeg = sp.symbols("VIDO VTDO Inh Ki JTrp kclr kdeg", positive=True)
    V_tot = VIDO / (1 + Inh / Ki) + VTDO
    ratio_lim = sp.limit(V_tot / (VIDO + VTDO), Inh, sp.oo)
    res3_a = sp.simplify(ratio_lim - VTDO / (VIDO + VTDO))
    Kyn_min = JTrp * VTDO / (kclr * (VTDO + kdeg))
    res3_b = sp.simplify(sp.diff(Kyn_min, VTDO) - JTrp * kdeg / (kclr * (VTDO + kdeg)**2))
    assert res3_a == 0 and res3_b == 0
    max_err_3 = 0.0
    for _ in range(n_draws):
        vi, vt, ki = rng.uniform(0.5, 10.0, 3)
        r_big = (vi / (1.0 + 1e12 / ki) + vt) / (vi + vt)
        r_lim = vt / (vi + vt)
        max_err_3 = max(max_err_3, abs(r_big - r_lim))
    results.append({
        "theorem": "Theorem 3 — IDO1-TDO2 Parallel Redundancy Bypass Floor",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_3,
        "closed_forms": {
            "residual_flux_floor": "lim_{Inh->inf} V_tot(Inh)/V_tot(0) = V_TDO / (V_IDO + V_TDO) > 0",
            "Kyn_min": "J_Trp * V_TDO / (k_clr * (V_TDO + k_deg)) > 0",
        },
    })

    # Theorem 4: Purinergic CD39-CD73-A2AR Orthogonal Ceiling Under 100% PD-1 Blockade
    JATP, k39, kd1, k73, kd2, kADA, Emax, fPD1, uPD1, fA2A, KA2A = sp.symbols(
        "JATP k39 kd1 k73 kd2 kADA Emax fPD1 uPD1 fA2A KA2A", positive=True
    )
    Ado = JATP * (k39 / (k39 + kd1)) * (k73 / (k73 + kd2)) / kADA
    E_eff = Emax * (1 - fPD1 * (1 - uPD1)) * (1 - fA2A * Ado / (KA2A + Ado))
    res_sup = sp.simplify(1 - E_eff.subs({uPD1: 1}) / Emax)
    res4_a = sp.simplify(res_sup - fA2A * Ado / (KA2A + Ado))
    assert res4_a == 0
    max_err_4 = 0.0
    for _ in range(n_draws):
        ja, a39, d1, a73, d2, ada, em, fp, fa, ka = rng.uniform(0.1, 2.0, 10)
        fa = min(fa, 0.9)
        ado = ja * (a39 / (a39 + d1)) * (a73 / (a73 + d2)) / ada
        ee = em * (1.0 - fp * 0.0) * (1.0 - fa * ado / (ka + ado))
        sup = 1.0 - ee / em
        max_err_4 = max(max_err_4, abs(sup - fa * ado / (ka + ado)))
    results.append({
        "theorem": "Theorem 4 — CD39-CD73-A2AR Residual Ceiling Under Full PD-1 Blockade",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_4,
        "closed_forms": {
            "Ado_steady": "J_ATP * [k39/(k39+kd1)] * [k73/(k73+kd2)] / k_ADA",
            "residual_suppression_at_uPD1_1": "f_A2A * [Ado]* / (K_A2A + [Ado]*) > 0",
        },
    })

    # Theorem 5: TGF-beta / Collagen Stroma Diffusion-Exclusion Penetration Depth
    D0, alc, Ccol, muT, Rtum = sp.symbols("D0 alc Ccol muT Rtum", positive=True)
    Deff = D0 / (1 + alc * Ccol)
    lam = sp.sqrt(Deff / muT)
    dlam_dC = sp.simplify(sp.diff(lam, Ccol))
    res5_a = sp.simplify(dlam_dC + alc * lam / (2 * (1 + alc * Ccol)))
    rho_core = 1 / sp.cosh(Rtum / lam)
    drho_dC = sp.simplify(sp.diff(rho_core, Ccol))
    res5_b = sp.simplify(drho_dC + sp.sinh(Rtum / lam) / sp.cosh(Rtum / lam)**2 * Rtum * alc / (2 * lam * (1 + alc * Ccol)))
    assert res5_a == 0 and res5_b == 0
    max_err_5 = 0.0
    for _ in range(n_draws):
        d0, ac, cc, mt, rt = rng.uniform(0.5, 4.0, 5)
        eps = 1e-6 * cc
        f_rho = lambda c: 1.0 / math.cosh(rt / math.sqrt(d0 / ((1.0 + ac * c) * mt)))
        fd = (f_rho(cc + eps) - f_rho(cc - eps)) / (2 * eps)
        lm = math.sqrt(d0 / ((1.0 + ac * cc) * mt))
        an = -math.sinh(rt / lm) / (math.cosh(rt / lm)**2) * rt * ac / (2.0 * lm * (1.0 + ac * cc))
        assert fd < 0 and an < 0
        max_err_5 = max(max_err_5, abs(fd - an) / max(1e-9, abs(an)))
    results.append({
        "theorem": "Theorem 5 — Collagen Stroma Diffusion-Exclusion Penetration Bound",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_5,
        "closed_forms": {
            "lambda_pen": "sqrt(D_0 / (mu_T * (1 + alpha_c * C_col)))",
            "rho_core": "1 / cosh(R_tum / lambda_pen)",
            "drho_dC_col": "strictly negative",
        },
    })

    # Theorem 6: Irreversible TOX Epigenetic Lock (Tpex Rescue Fraction)
    sp_in, lmet, dele = sp.symbols("sp_in lmet dele", positive=True)
    Tpex = sp_in / lmet
    Tex = sp_in / dele
    fpex = sp.simplify(Tpex / (Tpex + Tex))
    res6_a = sp.simplify(fpex - dele / (dele + lmet))
    res6_b = sp.simplify(sp.diff(fpex, lmet) + dele / (dele + lmet)**2)
    res6_c = sp.limit(fpex, lmet, sp.oo)
    assert res6_a == 0 and res6_b == 0 and res6_c == 0
    max_err_6 = 0.0
    for _ in range(n_draws):
        si, lm, de = rng.uniform(0.2, 5.0, 3)
        f1 = (si / lm) / (si / lm + si / de)
        max_err_6 = max(max_err_6, abs(f1 - de / (de + lm)))
    results.append({
        "theorem": "Theorem 6 — Irreversible TOX Epigenetic Lock Rescue Fraction",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_6,
        "closed_forms": {
            "f_pex": "delta_e / (delta_e + lambda_met)",
            "df_pex_dlambda": "-delta_e / (delta_e + lambda_met)^2 < 0",
            "lock_limit": "lim_{lambda_met->inf} f_pex = 0",
        },
    })

    # Theorem 7: Tumor-Effector Bistability & Metabolic Self-Shielding Threshold
    rT, KT, kkill, bm, T0 = sp.symbols("rT KT kkill bm T0", positive=True)
    E_crit = (rT / kkill) * (1 - T0 / KT) * (1 + bm * T0)
    T_peak = sp.simplify(sp.solve(sp.Eq(sp.diff(E_crit, T0), 0), T0)[0])
    res7_a = sp.simplify(T_peak - (bm * KT - 1) / (2 * bm))
    d2E = sp.simplify(sp.diff(E_crit, T0, 2))
    res7_b = sp.simplify(d2E + 2 * rT * bm / (kkill * KT))
    assert res7_a == 0 and res7_b == 0
    max_err_7 = 0.0
    for _ in range(n_draws):
        rt, kt, kk, b = rng.uniform(0.5, 4.0), rng.uniform(5.0, 15.0), rng.uniform(0.2, 2.0), rng.uniform(0.5, 3.0)
        tp = (b * kt - 1.0) / (2.0 * b)
        assert 0.0 < tp < kt
        ec = lambda x: (rt / kk) * (1.0 - x / kt) * (1.0 + b * x)
        assert ec(tp) > ec(0.0) and ec(tp) > ec(kt * 0.99)
        max_err_7 = max(max_err_7, abs(ec(tp + 1e-5) - ec(tp - 1e-5)) / ec(tp))
    results.append({
        "theorem": "Theorem 7 — Metabolic Self-Shielding Saddle-Node Eradication Peak",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_7,
        "closed_forms": {
            "E_crit": "(r_T / k_kill) * (1 - T_0/K_T) * (1 + b_m*T_0)",
            "T_peak": "(b_m*K_T - 1) / (2*b_m) for b_m*K_T > 1",
            "concavity": "d^2 E_crit / dT_0^2 = -2*r_T*b_m / (k_kill*K_T) < 0",
        },
    })

    # Theorem 8: Multi-Barrier Multiplicative Ceiling & Super-Additive Synergy
    b1, b2, Prest = sp.symbols("b1 b2 Prest", positive=True)
    # P(block none) = (1-b1)*(1-b2)*Prest; Delta_j = gain from setting b_j -> 0
    D1 = b1 * (1 - b2) * Prest
    D2 = b2 * (1 - b1) * Prest
    D12 = (1 - (1 - b1) * (1 - b2)) * Prest
    syn = sp.simplify(D12 - (D1 + D2))
    res8_a = sp.simplify(syn - b1 * b2 * Prest)
    assert res8_a == 0
    max_err_8 = 0.0
    for _ in range(n_draws):
        x1, x2, pr = rng.uniform(0.05, 0.95, 3)
        s = (1 - (1 - x1) * (1 - x2)) * pr - (x1 * (1 - x2) * pr + x2 * (1 - x1) * pr)
        max_err_8 = max(max_err_8, abs(s - x1 * x2 * pr))
    results.append({
        "theorem": "Theorem 8 — Multi-Barrier Super-Additive Combination Synergy",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_8,
        "closed_forms": {
            "synergy_margin": "Delta_12 - (Delta_1 + Delta_2) = b_1 * b_2 * prod_{j>=3}(1 - b_j) > 0",
        },
    })

    # Theorem 9: Adaptive Metabolic Resistance Sign-Flip Condition
    dcyt, cind, Mindep, w = sp.symbols("dcyt cind Mindep w", positive=True)
    G = dcyt - w * (cind * dcyt + Mindep)
    res9_a = sp.simplify(sp.diff(G, dcyt) - (1 - w * cind))
    assert res9_a == 0
    max_err_9 = 0.0
    for _ in range(n_draws):
        dc, ci, mi, wv = rng.uniform(0.1, 4.0, 4)
        eps = 1e-6 * dc
        fd = ((dc + eps) - wv * (ci * (dc + eps) + mi) - ((dc - eps) - wv * (ci * (dc - eps) + mi))) / (2 * eps)
        max_err_9 = max(max_err_9, abs(fd - (1.0 - wv * ci)))
    results.append({
        "theorem": "Theorem 9 — Inducible Adaptive Resistance Sign-Flip Condition",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_9,
        "closed_forms": {
            "dG_dDelta_cyt": "1 - w * c_ind (negative when w * c_ind > 1)",
        },
    })

    # Theorem 10: Affine Platform-Invariance of Standardized MERI Score
    a_s, b_s, x, mu, sig = sp.symbols("a_s b_s x mu sig", positive=True)
    z_orig = (x - mu) / sig
    z_trans = ((a_s * x + b_s) - (a_s * mu + b_s)) / (a_s * sig)
    res10_a = sp.simplify(z_trans - z_orig)
    assert res10_a == 0
    max_err_10 = 0.0
    for _ in range(n_draws):
        arr = rng.normal(5.0, 2.5, 40)
        av, bv = rng.uniform(0.2, 10.0), rng.uniform(-5.0, 5.0)
        t_arr = av * arr + bv
        z1 = (arr - arr.mean()) / arr.std()
        z2 = (t_arr - t_arr.mean()) / t_arr.std()
        max_err_10 = max(max_err_10, float(np.max(np.abs(z1 - z2))))
    results.append({
        "theorem": "Theorem 10 — Affine Platform-Invariance of Standardized MERI Score",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_10,
        "closed_forms": {
            "z_invariance": "((a*x + b) - (a*mu + b)) / (a*sigma) == (x - mu) / sigma",
        },
    })

    # Theorem 11: Armored Cell-Therapy Threshold for TOX-Desert Clearance
    rT, T0, KT, bm, kkill, Phi_arm = sp.symbols("rT T0 KT bm kkill Phi_arm", positive=True)
    E_min = rT * (1 - T0 / KT) * (1 + bm * T0) / (kkill * Phi_arm)
    dT_at_Emin = sp.simplify(rT * T0 * (1 - T0 / KT) - kkill * (E_min * Phi_arm) * T0 / (1 + bm * T0))
    dEmin_dPhi = sp.simplify(sp.diff(E_min, Phi_arm) + E_min / Phi_arm)
    assert dT_at_Emin == 0 and dEmin_dPhi == 0
    max_err_11 = 0.0
    for _ in range(n_draws):
        rt, kt, bmv, kk, phi = rng.uniform(0.05, 0.15), rng.uniform(5.0, 15.0), rng.uniform(0.05, 0.4), rng.uniform(0.3, 1.2), rng.uniform(0.05, 0.95)
        t0 = rng.uniform(0.5, 0.8 * kt)
        emin = rt * (1.0 - t0 / kt) * (1.0 + bmv * t0) / (kk * phi)
        dt_val = rt * t0 * (1.0 - t0 / kt) - kk * (emin * phi) * t0 / (1.0 + bmv * t0)
        max_err_11 = max(max_err_11, abs(dt_val))
    results.append({
        "theorem": "Theorem 11 — Armored Cell-Therapy Threshold for TOX-Desert Clearance",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_11,
        "closed_forms": {
            "E_arm_min": "r_T * (1 - T_0/K_T) * (1 + b_m * T_0) / (k_kill * Phi_arm)",
            "dE_arm_min_dPhi_arm": "-E_arm_min / Phi_arm < 0",
        },
    })

    # Theorem 12: Systemic Metabolic Inhibitor Therapeutic-Window Bound
    C_inh, Ki_n, f_t, f_n, tau_m, kappa = sp.symbols("C_inh Ki_n f_t f_n tau_m kappa", positive=True)
    S_tum_same = f_t * C_inh / (C_inh + Ki_n)
    S_norm_same = f_n * C_inh / (C_inh + Ki_n)
    sel_ratio = sp.simplify(S_tum_same / S_norm_same)
    res12_a = sp.simplify(sp.diff(sel_ratio, C_inh))
    C_max = Ki_n * tau_m / (f_n - tau_m)
    u_tum_cap = sp.simplify(C_max / (C_max + Ki_n))
    res12_b = sp.simplify(u_tum_cap - tau_m / f_n)
    # With tumor selectivity factor kappa = Ki_norm / Ki_tum > 1
    u_tum_sel = sp.simplify(C_max / (C_max + Ki_n / kappa))
    u_tum_sel_closed = kappa * tau_m / (f_n + (kappa - 1) * tau_m)
    res12_c = sp.simplify(u_tum_sel - u_tum_sel_closed)
    assert res12_a == 0 and res12_b == 0 and res12_c == 0
    max_err_12 = 0.0
    for _ in range(n_draws):
        ki, fn_v, kap = rng.uniform(0.05, 5.0), rng.uniform(0.5, 1.0), rng.uniform(1.5, 20.0)
        tm = rng.uniform(0.05, 0.85 * fn_v)
        cmax = ki * tm / (fn_v - tm)
        u_same = cmax / (cmax + ki)
        u_sel = cmax / (cmax + ki / kap)
        u_sel_c = kap * tm / (fn_v + (kap - 1.0) * tm)
        assert u_sel > u_same
        max_err_12 = max(max_err_12, abs(u_same - tm / fn_v), abs(u_sel - u_sel_c))
    results.append({
        "theorem": "Theorem 12 — Systemic Metabolic Inhibitor Therapeutic-Window Bound",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_12,
        "closed_forms": {
            "dose_independent_selectivity": "d(S_tum / S_norm)/dC = 0 when K_i^tum = K_i^norm",
            "u_tum_max_unselective": "tau_max / f_norm",
            "u_tum_max_selective": "kappa * tau_max / (f_norm + (kappa - 1) * tau_max)",
        },
    })

    # Theorem 13: Bulk-to-Single-Cell Purity Confounding Decomposition
    pI1, pS1, pI0, pS0 = sp.symbols("pI1 pS1 pI0 pS0", real=True)
    SI1, SS1, ST1, SI0, SS0, ST0 = sp.symbols("SI1 SS1 ST1 SI0 SS0 ST0", real=True)
    pT1, pT0 = 1 - pI1 - pS1, 1 - pI0 - pS0
    S_bulk1 = pT1 * ST1 + pS1 * SS1 + pI1 * SI1
    S_bulk0 = pT0 * ST0 + pS0 * SS0 + pI0 * SI0
    mpI, mpS, mpT = (pI1 + pI0) / 2, (pS1 + pS0) / 2, (pT1 + pT0) / 2
    mSI, mSS, mST = (SI1 + SI0) / 2, (SS1 + SS0) / 2, (ST1 + ST0) / 2
    decomp = (
        mpI * (SI1 - SI0) + mpT * (ST1 - ST0) + mpS * (SS1 - SS0)
        + (pI1 - pI0) * (mSI - mST) + (pS1 - pS0) * (mSS - mST)
    )
    res13_a = sp.simplify((S_bulk1 - S_bulk0) - decomp)
    assert res13_a == 0
    max_err_13 = 0.0
    for _ in range(n_draws):
        pi1, ps1 = rng.uniform(0.05, 0.45, 2)
        pi0, ps0 = rng.uniform(0.05, 0.45, 2)
        pt1, pt0 = 1.0 - pi1 - ps1, 1.0 - pi0 - ps0
        vals = rng.normal(0.0, 2.0, 6)
        si1, ss1, st1, si0, ss0, st0 = vals
        lhs = (pt1 * st1 + ps1 * ss1 + pi1 * si1) - (pt0 * st0 + ps0 * ss0 + pi0 * si0)
        rhs = (
            0.5 * (pi1 + pi0) * (si1 - si0)
            + 0.5 * (pt1 + pt0) * (st1 - st0)
            + 0.5 * (ps1 + ps0) * (ss1 - ss0)
            + (pi1 - pi0) * (0.5 * (si1 + si0) - 0.5 * (st1 + st0))
            + (ps1 - ps0) * (0.5 * (ss1 + ss0) - 0.5 * (st1 + st0))
        )
        max_err_13 = max(max_err_13, abs(lhs - rhs))
    results.append({
        "theorem": "Theorem 13 — Bulk-to-Single-Cell Purity Confounding Decomposition",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_13,
        "closed_forms": {
            "delta_S_bulk": "pI_bar*dS_I + pT_bar*dS_T + pS_bar*dS_S + dpI*(S_I_bar - S_T_bar) + dpS*(S_S_bar - S_T_bar)",
        },
    })

    # Theorem 14: Cox Proportional-Hazards Nonlinear Survival Amplification
    H0, bM, bT, xM, xT, dxM = sp.symbols("H0 bM bT xM xT dxM", positive=True)
    S_base = sp.exp(-H0 * sp.exp(bM * xM + bT * xT))
    S_shift = sp.exp(-H0 * sp.exp(bM * (xM + dxM) + bT * xT))
    log_ratio = sp.simplify(sp.log(S_shift) / sp.log(S_base))
    res14_a = sp.simplify(log_ratio - sp.exp(bM * dxM))
    dS_dxM = sp.simplify(sp.diff(S_base, xM) + bM * H0 * sp.exp(bM * xM + bT * xT) * S_base)
    assert res14_a == 0 and dS_dxM == 0
    max_err_14 = 0.0
    for _ in range(n_draws):
        h0, bm_v, bt_v, xm_v, xt_v, dx_v = rng.uniform(0.1, 1.5), rng.uniform(0.1, 1.5), rng.uniform(-1.0, 0.5), rng.uniform(-1.0, 1.0), rng.uniform(-1.0, 1.0), rng.uniform(0.1, 1.5)
        s0 = math.exp(-h0 * math.exp(bm_v * xm_v + bt_v * xt_v))
        s1 = math.exp(-h0 * math.exp(bm_v * (xm_v + dx_v) + bt_v * xt_v))
        max_err_14 = max(max_err_14, abs(math.log(s1) / math.log(s0) - math.exp(bm_v * dx_v)))
    results.append({
        "theorem": "Theorem 14 — Cox Proportional-Hazards Survival Amplification",
        "symbolic_residual": 0, "random_draws": n_draws, "max_numerical_error": max_err_14,
        "closed_forms": {
            "log_survival_ratio": "ln S(t | x_M + dx_M) / ln S(t | x_M) = exp(beta_M * dx_M)",
            "dS_dx_M": "-beta_M * H_0(t) * exp(beta_M * x_M + beta_T * x_T) * S(t | x) < 0",
        },
    })

    payload = {
        "module": "module1_symbolic_theorems",
        "author": "Pomirleanu Vlad-Andrei",
        "verification_note": (
            "Theoretical work, machine-verified. Machine verification checks that mathematical "
            "bounds follow logically from their stated assumptions; it does not verify that "
            "those assumptions hold in living biology."
        ),
        "epistemic_tier": "[CONDITIONAL MATH]",
        "num_theorems": len(results),
        "all_symbolic_residuals_zero": all(r["symbolic_residual"] == 0 for r in results),
        "total_random_numerical_draws": sum(r["random_draws"] for r in results),
        "theorems": results,
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)
    print(f"OK: {len(results)} theorems verified (all residual==0, {payload['total_random_numerical_draws']} draws) -> {OUT_PATH}")
    for r in results:
        print(f"  - {r['theorem']} (max_err={r['max_numerical_error']:.2e})")


if __name__ == "__main__":
    main()

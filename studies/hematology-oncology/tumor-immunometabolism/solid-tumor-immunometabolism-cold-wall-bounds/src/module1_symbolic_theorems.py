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

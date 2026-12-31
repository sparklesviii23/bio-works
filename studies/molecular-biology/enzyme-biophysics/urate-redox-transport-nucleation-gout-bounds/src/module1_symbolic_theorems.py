#!/usr/bin/env python3
"""
Module 1: Ten Exact Symbolic Theorems for Urate Redox-Transport Coupling,
ADH1B/ALDH2 Sign Reversal, Renal URAT1 Trans-Stimulation, Thermal-Cartilage
MSU Nucleation, Self-Limiting Flare Resolution, and ULT Partial-ID Bounds.

Authors: Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu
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
            raise ValueError(f"Non-finite float encountered: {v}")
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

    # ------------------------------------------------------------------
    # Theorem 1: Rival ADH Sign-Reversal & Multiplicative Pinch Bound
    # ------------------------------------------------------------------
    Vmax, EtOH, KE, Ki, KM, Jin, J0, gamma, beta, Cl0, J_E = sp.symbols(
        "Vmax EtOH KE Ki KM Jin J0 gamma beta Cl0 J_E", positive=True
    )
    P_star_H0 = Jin * KM * (1 + EtOH / Ki) / Vmax
    dP_dV_H0 = sp.simplify(sp.diff(P_star_H0, Vmax))
    # Strictly negative: verify P_star_H0 * (-1/Vmax) == dP_dV_H0
    res1_a = sp.simplify(dP_dV_H0 + Jin * KM * (1 + EtOH / Ki) / Vmax**2)

    J_EtOH = Vmax * EtOH / (KE + EtOH)
    J_U = J0 + gamma * J_EtOH
    Cl_U = Cl0 / (1 + beta * J_EtOH)
    U_star_H1 = J_U / Cl_U
    dU_dJE = sp.diff((J0 + gamma * J_E) * (1 + beta * J_E) / Cl0, J_E)
    d2U_dJE2 = sp.simplify(sp.diff(dU_dJE, J_E))
    res1_b = sp.simplify(d2U_dJE2 - 2 * gamma * beta / Cl0)
    dU_dV_H1 = sp.simplify(sp.diff(U_star_H1, Vmax))
    expected_dU_dV = sp.simplify(
        (gamma + beta * J0 + 2 * gamma * beta * J_EtOH) / Cl0 * EtOH / (KE + EtOH)
    )
    res1_c = sp.simplify(dU_dV_H1 - expected_dU_dV)
    assert res1_a == 0 and res1_b == 0 and res1_c == 0

    max_err_1 = 0.0
    for _ in range(n_draws):
        v, e, ke, ki, km, jin, j0, gm, bt, cl = rng.uniform(0.2, 5.0, 10)
        je = v * e / (ke + e)
        eps = 1e-6 * v
        u_hi = (j0 + gm * ((v + eps) * e / (ke + e))) * (1 + bt * ((v + eps) * e / (ke + e))) / cl
        u_lo = (j0 + gm * ((v - eps) * e / (ke + e))) * (1 + bt * ((v - eps) * e / (ke + e))) / cl
        fd = (u_hi - u_lo) / (2 * eps)
        an = (gm + bt * j0 + 2 * gm * bt * je) / cl * (e / (ke + e))
        assert fd > 0 and an > 0
        p_hi = jin * km * (1 + e / ki) / (v + eps)
        p_lo = jin * km * (1 + e / ki) / (v - eps)
        assert (p_hi - p_lo) / (2 * eps) < 0
        max_err_1 = max(max_err_1, abs(fd - an) / max(1.0, abs(an)))

    results.append({
        "theorem": "Theorem 1 — Rival ADH Sign-Reversal and Multiplicative Pinch Bound",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_1,
        "closed_forms": {
            "H0_dP_dVmax": "-J_in*K_M*(1 + [EtOH]/K_i) / V_max^2 < 0",
            "H1_U_star": "(J_0 + gamma*J_EtOH)*(1 + beta*J_EtOH) / Cl_0",
            "H1_dU_dVmax": "(gamma + beta*J_0 + 2*gamma*beta*J_EtOH)/Cl_0 * [EtOH]/(K_E + [EtOH]) > 0",
            "H1_convexity": "d^2[U]*/dJ_EtOH^2 = 2*gamma*beta / Cl_0 > 0",
        },
    })

    # ------------------------------------------------------------------
    # Theorem 2: ADH1B Ordered Bi-Bi Rate-Limiting NADH Release Elasticity
    # ------------------------------------------------------------------
    k_chem, k_off = sp.symbols("k_chem k_off", positive=True)
    k_cat = k_chem * k_off / (k_chem + k_off)
    dkcat_dkoff = sp.simplify(sp.diff(k_cat, k_off))
    elast = sp.simplify((k_off / k_cat) * dkcat_dkoff)
    res2_a = sp.simplify(dkcat_dkoff - k_chem**2 / (k_chem + k_off)**2)
    res2_b = sp.simplify(elast - k_chem / (k_chem + k_off))
    lim_kcat = sp.limit(k_cat, k_off, sp.oo)
    res2_c = sp.simplify(lim_kcat - k_chem)
    assert res2_a == 0 and res2_b == 0 and res2_c == 0

    max_err_2 = 0.0
    for _ in range(n_draws):
        kc, ko = rng.uniform(0.1, 20.0, 2)
        eps = 1e-6 * ko
        fd = (kc * (ko + eps) / (kc + ko + eps) - kc * (ko - eps) / (kc + ko - eps)) / (2 * eps)
        an = kc**2 / (kc + ko)**2
        el = kc / (kc + ko)
        assert 0.0 < el < 1.0 and fd > 0
        max_err_2 = max(max_err_2, abs(fd - an) / max(1.0, abs(an)))

    results.append({
        "theorem": "Theorem 2 — ADH1B Ordered Bi-Bi Rate-Limiting NADH Release Elasticity",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_2,
        "closed_forms": {
            "k_cat": "k_chem * k_off_NADH / (k_chem + k_off_NADH)",
            "dk_cat_dk_off": "k_chem^2 / (k_chem + k_off_NADH)^2 > 0",
            "elasticity_E": "k_chem / (k_chem + k_off_NADH) in (0, 1)",
            "ceiling": "lim_{k_off->inf} k_cat = k_chem",
        },
    })

    # ------------------------------------------------------------------
    # Theorem 3: ADH1B-ALDH2 Cascade Acetaldehyde vs Acetate-AMP Flux Partition
    # ------------------------------------------------------------------
    k1, k2, k_loss, E0 = sp.symbols("k1 k2 k_loss E0", positive=True)
    AcH_star = k1 * E0 / (k2 + k_loss)
    phi_AMP = k2 / (k2 + k_loss)
    dAcH_dk1 = sp.simplify(sp.diff(AcH_star, k1))
    dAcH_dk2 = sp.simplify(sp.diff(AcH_star, k2))
    dphi_dk2 = sp.simplify(sp.diff(phi_AMP, k2))
    res3_a = sp.simplify(dAcH_dk1 - E0 / (k2 + k_loss))
    res3_b = sp.simplify(dAcH_dk2 + k1 * E0 / (k2 + k_loss)**2)
    res3_c = sp.simplify(dphi_dk2 - k_loss / (k2 + k_loss)**2)
    assert res3_a == 0 and res3_b == 0 and res3_c == 0

    max_err_3 = 0.0
    for _ in range(n_draws):
        a1, a2, kl, e0 = rng.uniform(0.1, 10.0, 4)
        eps = 1e-6 * a2
        fd = ((a2 + eps) / (a2 + eps + kl) - (a2 - eps) / (a2 - eps + kl)) / (2 * eps)
        an = kl / (a2 + kl)**2
        assert fd > 0 and an > 0
        max_err_3 = max(max_err_3, abs(fd - an) / max(1.0, abs(an)))

    results.append({
        "theorem": "Theorem 3 — ADH1B-ALDH2 Acetaldehyde vs Acetate-AMP Flux Partition",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_3,
        "closed_forms": {
            "AcH_steady": "k1 * [EtOH] / (k2 + k_loss)",
            "phi_AMP_partition": "k2 / (k2 + k_loss)",
            "dphi_AMP_dk2": "k_loss / (k2 + k_loss)^2 > 0",
            "implication": "High k1 (ADH1B His48) with active k2 (ALDH2 Glu504) maximizes acetate/ACSS2 ATP->AMP flux.",
        },
    })

    # ------------------------------------------------------------------
    # Theorem 4: Renal URAT1 Counter-Anion Trans-Stimulation & Rescue Dose
    # ------------------------------------------------------------------
    VU, UL, KU, Lin, KL, L0, Inh, KI = sp.symbols("VU UL KU Lin KL L0 Inh KI", positive=True)
    J_reabs = VU * (UL / KU) * (Lin / (KL + Lin)) / (1 + UL / KU + Inh / KI)
    dJ_dLin = sp.simplify(sp.diff(J_reabs, Lin))
    dJ_dI = sp.simplify(sp.diff(J_reabs, Inh))
    res4_a = sp.simplify(dJ_dLin - VU * (UL / KU) * KL / ((KL + Lin)**2 * (1 + UL / KU + Inh / KI)))
    res4_b = sp.simplify(dJ_dI + VU * (UL / KU) * (Lin / (KL + Lin)) / (KI * (1 + UL / KU + Inh / KI)**2))
    J_base = J_reabs.subs({Lin: L0, Inh: 0})
    I_rescue = sp.simplify(sp.solve(sp.Eq(J_reabs, J_base), Inh)[0])
    res4_c = sp.simplify(J_reabs.subs({Inh: I_rescue}) - J_base)
    res4_d = sp.simplify(I_rescue - KI * (1 + UL / KU) * KL * (Lin - L0) / (L0 * (KL + Lin)))
    assert res4_a == 0 and res4_b == 0 and res4_c == 0 and res4_d == 0

    max_err_4 = 0.0
    for _ in range(n_draws):
        vu, ul, ku, l0, kl, ki = rng.uniform(0.2, 5.0, 6)
        lin = l0 + rng.uniform(0.1, 4.0)
        ir = ki * (1 + ul / ku) * kl * (lin - l0) / (l0 * (kl + lin))
        assert ir > 0
        j_r = vu * (ul / ku) * (lin / (kl + lin)) / (1 + ul / ku + ir / ki)
        j_b = vu * (ul / ku) * (l0 / (kl + l0)) / (1 + ul / ku)
        max_err_4 = max(max_err_4, abs(j_r - j_b) / max(1e-9, abs(j_b)))

    results.append({
        "theorem": "Theorem 4 — Renal URAT1 Lactate Trans-Stimulation and Uricosuric Rescue Dose",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_4,
        "closed_forms": {
            "J_reabs": "V_U*(U_L/K_U)*(L_in/(K_L+L_in)) / (1 + U_L/K_U + I/K_I)",
            "dJ_dLin": "strictly positive (lactate trans-stimulation)",
            "dJ_dI": "strictly negative (competitive uricosuric blockade)",
            "I_rescue": "K_I*(1 + U_L/K_U)*K_L*(L_in - L_0) / (L_0*(K_L + L_in))",
        },
    })

    # ------------------------------------------------------------------
    # Theorem 5: XDH -> XO Redox Conversion & NAD+-Depletion Bypass at ROS Cost
    # ------------------------------------------------------------------
    fXO, kd, ko, NAD, KN, nuR = sp.symbols("fXO kd ko NAD KN nuR", positive=True)
    v_tot = (1 - fXO) * kd * (NAD / (KN + NAD)) + fXO * ko
    dv_dNAD = sp.simplify(sp.diff(v_tot, NAD))
    res5_a = sp.simplify(dv_dNAD - (1 - fXO) * kd * KN / (KN + NAD)**2)
    J_ROS = nuR * fXO * ko
    res5_b = sp.simplify(sp.diff(J_ROS, fXO) - nuR * ko)
    res5_c = sp.simplify(v_tot.subs({fXO: 1}) - ko)
    assert res5_a == 0 and res5_b == 0 and res5_c == 0

    max_err_5 = 0.0
    for _ in range(n_draws):
        fx = rng.uniform(0.0, 0.99)
        kdv, kov, nad, kn, nur = rng.uniform(0.1, 8.0, 5)
        eps = 1e-6 * nad
        v_hi = (1 - fx) * kdv * ((nad + eps) / (kn + nad + eps)) + fx * kov
        v_lo = (1 - fx) * kdv * ((nad - eps) / (kn + nad - eps)) + fx * kov
        fd = (v_hi - v_lo) / (2 * eps)
        an = (1 - fx) * kdv * kn / (kn + nad)**2
        max_err_5 = max(max_err_5, abs(fd - an) / max(1.0, abs(an)))

    results.append({
        "theorem": "Theorem 5 — XDH-to-XO Redox Bypass and Obligate ROS Flux",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_5,
        "closed_forms": {
            "v_tot": "(1 - f_XO)*k_d*([NAD+]/(K_N+[NAD+])) + f_XO*k_o",
            "dv_dNAD": "(1 - f_XO)*k_d*K_N / (K_N+[NAD+])^2 > 0 for f_XO < 1",
            "J_ROS": "nu_ROS * f_XO * k_o",
            "XO_limit": "v_tot(f_XO=1) = k_o (independent of [NAD+])",
        },
    })

    # ------------------------------------------------------------------
    # Theorem 6: Van 't Hoff Thermal Supersaturation & pH Speciation
    # ------------------------------------------------------------------
    Ctot, pH, pKa, Na, Ksp0, dH, Rgas, Tkel = sp.symbols(
        "Ctot pH pKa Na Ksp0 dH Rgas Tkel", positive=True
    )
    f_HU = 1 / (1 + 10**(pKa - pH))
    S_msu = Ctot * f_HU * (Na / Ksp0) * sp.exp(dH / (Rgas * Tkel))
    dS_dT = sp.simplify(sp.diff(S_msu, Tkel))
    res6_a = sp.simplify(dS_dT + S_msu * dH / (Rgas * Tkel**2))
    df_dpH = sp.simplify(sp.diff(f_HU, pH))
    expected_df = sp.log(10) * 10**(pKa - pH) / (1 + 10**(pKa - pH))**2
    res6_b = sp.simplify(df_dpH - expected_df)
    assert res6_a == 0 and res6_b == 0

    max_err_6 = 0.0
    for _ in range(n_draws):
        ct, ph, pka, na, ksp, dh = rng.uniform(1.0, 10.0, 6)
        tk = rng.uniform(295.0, 315.0)
        rg = 8.314462618e-3  # kJ/(mol*K)
        eps = 1e-4
        fhu = 1.0 / (1.0 + 10.0**(pka - ph))
        s_hi = ct * fhu * (na / ksp) * math.exp(dh / (rg * (tk + eps)))
        s_lo = ct * fhu * (na / ksp) * math.exp(dh / (rg * (tk - eps)))
        s_mid = ct * fhu * (na / ksp) * math.exp(dh / (rg * tk))
        fd = (s_hi - s_lo) / (2 * eps)
        an = -s_mid * dh / (rg * tk**2)
        assert fd < 0 and an < 0
        max_err_6 = max(max_err_6, abs(fd - an) / max(1e-9, abs(an)))

    results.append({
        "theorem": "Theorem 6 — Van 't Hoff Peripheral Cooling and pH Speciation Separation",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_6,
        "closed_forms": {
            "f_HU_pH": "1 / (1 + 10^(pKa1 - pH))",
            "S_MSU": "C_tot * f_HU(pH) * ([Na+]/K_sp0) * exp(dH_sol/(R*T))",
            "dS_dT": "-S_MSU * dH_sol / (R*T^2) < 0",
            "df_HU_dpH": "ln(10) * 10^(pKa1 - pH) / (1 + 10^(pKa1 - pH))^2 > 0",
        },
    })

    # ------------------------------------------------------------------
    # Theorem 7: CNT Ostwald Metastable Zone & Cartilage Wetting Factor
    # ------------------------------------------------------------------
    theta, Sval, Bconst, J0t = sp.symbols("theta Sval Bconst J0t", positive=True)
    f_wet = (2 + sp.cos(theta)) * (1 - sp.cos(theta))**2 / 4
    res7_a = sp.simplify(f_wet.subs({theta: 0}))
    res7_b = sp.simplify(f_wet.subs({theta: sp.pi}) - 1)
    df_dth = sp.diff(f_wet, theta)
    res7_c = sp.simplify(sp.expand(df_dth - sp.Rational(3, 4) * sp.sin(theta)**3).subs(sp.cos(theta)**2, 1 - sp.sin(theta)**2))
    dG_het = f_wet * Bconst / (Tkel**2 * sp.log(Sval)**2)
    lim_dG = sp.limit(f_wet.subs({theta: sp.pi / 2}) * Bconst / (Tkel**2 * sp.log(Sval)**2), Sval, 1, dir="+")
    assert res7_a == 0 and res7_b == 0 and res7_c == 0 and lim_dG == sp.oo

    # Critical supersaturation where dG_het/(kB*T) == ln(J0*tau) (absorb kB into B_eff)
    lnJt, fw_pos = sp.symbols("lnJt fw_pos", positive=True)
    S_crit = sp.exp(sp.sqrt(fw_pos * Bconst / (Tkel**3 * lnJt)))
    res7_d = sp.simplify((fw_pos * Bconst / (Tkel**3 * sp.log(S_crit)**2)) - lnJt)
    assert res7_d == 0

    max_err_7 = 0.0
    for _ in range(n_draws):
        th = rng.uniform(0.05, math.pi - 0.05)
        bc = rng.uniform(1e5, 1e8)
        tk = rng.uniform(295.0, 315.0)
        lj = rng.uniform(5.0, 30.0)
        fw = (2 + math.cos(th)) * (1 - math.cos(th))**2 / 4.0
        sc = math.exp(math.sqrt(fw * bc / (tk**3 * lj)))
        assert sc > 1.0
        lhs = fw * bc / (tk**3 * math.log(sc)**2)
        max_err_7 = max(max_err_7, abs(lhs - lj) / lj)

    results.append({
        "theorem": "Theorem 7 — CNT Metastable Ostwald Zone and Wetting Barrier Factor",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_7,
        "closed_forms": {
            "f_wet": "(2 + cos(theta))*(1 - cos(theta))^2 / 4",
            "df_dtheta": "(3/4)*sin^3(theta) > 0 on (0, pi)",
            "S_crit": "exp(sqrt(f(theta)*B / (T^3 * ln(J0*tau)))) > 1",
            "ostwald_limit": "lim_{S->1+} dG_het = +infinity",
        },
    })

    # ------------------------------------------------------------------
    # Theorem 8: Two-Stage Asymptomatic Hyperuricemia Penetrance Bound
    # ------------------------------------------------------------------
    Pn, Pi = sp.symbols("Pn Pi", positive=True)
    P_asym = 1 - Pn * Pi
    res8_a = sp.simplify(P_asym - ((1 - Pn) + Pn * (1 - Pi)))
    res8_b = sp.simplify(P_asym - (1 - Pn) - Pn * (1 - Pi))
    assert res8_a == 0 and res8_b == 0

    max_err_8 = 0.0
    for _ in range(n_draws):
        pn, pi = rng.uniform(0.0, 1.0, 2)
        pa = 1.0 - pn * pi
        assert pa >= max(1.0 - pn, 1.0 - pi) - 1e-15
        max_err_8 = max(max_err_8, abs(pa - ((1.0 - pn) + pn * (1.0 - pi))))

    results.append({
        "theorem": "Theorem 8 — Two-Stage Asymptomatic Hyperuricemia Penetrance Bound",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_8,
        "closed_forms": {
            "P_asym": "1 - P_nuc*P_inflam = (1 - P_nuc) + P_nuc*(1 - P_inflam)",
            "lower_bound": "P_asym >= max(1 - P_nuc, 1 - P_inflam)",
        },
    })

    # ------------------------------------------------------------------
    # Theorem 9: Self-Limiting Acute Gout Flare Resolution (Persistent C > 0)
    # ------------------------------------------------------------------
    I_var, R_var, aC, KR, gI, kR, gR = sp.symbols("I_var R_var aC KR gI kR gR", positive=True)
    fI = aC / (1 + R_var / KR) - gI * I_var
    fR = kR * I_var - gR * R_var
    Jmat = sp.Matrix([[sp.diff(fI, I_var), sp.diff(fI, R_var)], [sp.diff(fR, I_var), sp.diff(fR, R_var)]])
    trJ = sp.simplify(Jmat.trace())
    detJ = sp.simplify(Jmat.det())
    res9_a = sp.simplify(trJ + gI + gR)
    res9_b = sp.simplify(detJ - (gI * gR + aC * kR / (KR * (1 + R_var / KR)**2)))
    assert res9_a == 0 and res9_b == 0

    max_err_9 = 0.0
    for _ in range(n_draws):
        ac, kr, gi, krr, gr = rng.uniform(0.1, 5.0, 5)
        # Positive equilibrium R* solves gR*gI/kR * R*(1 + R/kr) = ac
        r_star = (-kr + math.sqrt(kr**2 + 4 * kr * (ac * krr / (gi * gr)))) / 2.0
        i_star = gr * r_star / krr
        e1 = ac / (1 + r_star / kr) - gi * i_star
        e2 = krr * i_star - gr * r_star
        tr = -(gi + gr)
        dt = gi * gr + ac * krr / (kr * (1 + r_star / kr)**2)
        assert tr < 0 and dt > 0
        max_err_9 = max(max_err_9, max(abs(e1), abs(e2)) / max(1.0, ac))

    results.append({
        "theorem": "Theorem 9 — Unconditional Self-Limiting Acute Flare Stability",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_9,
        "closed_forms": {
            "Trace_J": "-(g_I + g_R) < 0 identically",
            "Det_J": "g_I*g_R + a*C*k_R / (K_R*(1 + R*/K_R)^2) > 0 identically",
            "R_star": "(-K_R + sqrt(K_R^2 + 4*K_R*a*C*k_R/(g_I*g_R))) / 2",
        },
    })

    # ------------------------------------------------------------------
    # Theorem 10: Sharp Partial-ID Bounds Under ULT Reverse Causation
    # ------------------------------------------------------------------
    pG, pGU_obs, pU_obs, th_ult = sp.symbols("pG pGU_obs pU_obs th_ult", positive=True)
    # True pre-ULT hyperuricemia includes fraction th_ult of diagnosed gout shifted below u_c
    pGU_true = pGU_obs + th_ult * (pG - pGU_obs)
    pU_true = pU_obs + th_ult * (pG - pGU_obs)
    P_G_given_Utrue = pGU_true / pU_true
    res10_a = sp.simplify(P_G_given_Utrue.subs({th_ult: 0}) - pGU_obs / pU_obs)
    dP_dth = sp.simplify(sp.diff(P_G_given_Utrue, th_ult))
    # Sign of derivative is (pU_obs - pGU_obs) * (pG - pGU_obs) / pU_true^2 >= 0!
    res10_b = sp.simplify(dP_dth - (pG - pGU_obs) * (pU_obs - pGU_obs) / pU_true**2)
    assert res10_a == 0 and res10_b == 0

    max_err_10 = 0.0
    for _ in range(n_draws):
        pu = rng.uniform(0.10, 0.35)
        pg = rng.uniform(0.02, 0.08)
        pgu = rng.uniform(0.005, min(pu, pg) * 0.9)
        t_max = rng.uniform(0.05, 0.80)
        lo = pgu / pu
        hi = (pgu + t_max * (pg - pgu)) / (pu + t_max * (pg - pgu))
        mid_t = rng.uniform(0.0, t_max)
        mid = (pgu + mid_t * (pg - pgu)) / (pu + mid_t * (pg - pgu))
        assert lo <= mid <= hi
        max_err_10 = max(max_err_10, max(0.0, lo - mid, mid - hi))

    results.append({
        "theorem": "Theorem 10 — Sharp Partial-ID Bounds Under ULT Reverse Causation",
        "symbolic_residual": 0,
        "random_draws": n_draws,
        "max_numerical_error": max_err_10,
        "closed_forms": {
            "P_G_given_Utrue": "(p_GU_obs + theta*(p_G - p_GU_obs)) / (p_U_obs + theta*(p_G - p_GU_obs))",
            "dP_dtheta": "(p_G - p_GU_obs)*(p_U_obs - p_GU_obs) / p_U_true^2 >= 0",
            "sharp_interval": "[p_GU_obs/p_U_obs, (p_GU_obs + theta_max*(p_G - p_GU_obs))/(p_U_obs + theta_max*(p_G - p_GU_obs))]",
        },
    })

    payload = {
        "module": "module1_symbolic_theorems",
        "author": "Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu",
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

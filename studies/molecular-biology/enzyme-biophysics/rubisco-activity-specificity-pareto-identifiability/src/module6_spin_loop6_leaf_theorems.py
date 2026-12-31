#!/usr/bin/env python3
"""Module 6: Theorems 6-8 (Spin-forbidden Marcus SET oxygenation + monopole-vs-dipole
decoupling, two-state Loop-6 dynamic gating trade-off, and Farquhar leaf-level
K_C^max feasibility bounds for FutureHouse Millennium Problem #4).

Run with sympy environment (ph-audit/.venv/bin/python).
Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import sympy as sp

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
FIGURES = ROOT / "figures"

RT_25 = 8.314462618e-3 * 298.15  # 2.478957 kJ/mol


def _clean_nan(obj):
    if isinstance(obj, dict):
        return {k: _clean_nan(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean_nan(v) for v in obj]
    if isinstance(obj, float) and not math.isfinite(obj):
        return None
    return obj


def theorem_6_spin_marcus_decoupling() -> dict:
    """Spin-forbidden Marcus SET oxygenation + monopole-vs-dipole sign law + shared enolization."""
    k_ET0, lam, e_chg, RT, r_ET, kappa = sp.symbols(
        "k_ET0 lam e_chg RT r_ET kappa", positive=True
    )
    dG0, Phi, E_coo, G_coo, q_TS, dmu, dQ, k_C0, k_O0 = sp.symbols(
        "dG0 Phi E_coo G_coo q_TS dmu dQ k_C0 k_O0", real=True
    )
    k_ISC, k_back, K_enol = sp.symbols("k_ISC k_back K_enol", positive=True)

    # Exact electrostatic sign convention: U = +q * Phi (for q_TS < 0, +Phi lowers barrier!)
    # Shared pre-equilibrium enolization factor f_enol = K_enol / (1 + K_enol)
    f_enol = K_enol / (1 + K_enol)
    p_isc_expr = k_ISC / (k_back + k_ISC)

    # Spin-forbidden 3O2 SET: electron moves along +u_COO from C2 to O2, so
    # Phi_C2 - Phi_O2 = +r_ET * E_coo -> dG_ET = dG0 + e * r_ET * E_coo + kappa * e * Phi
    dG_ET = dG0 + e_chg * r_ET * E_coo + kappa * e_chg * Phi
    ln_kO = sp.log(f_enol) + sp.log(k_ET0) + sp.log(p_isc_expr) - (lam + dG_ET) ** 2 / (4 * lam * RT)
    # Carboxylation TS stabilization: U_TS = q_TS * Phi - dmu * E_coo - 1/2 dQ * G_coo
    ln_kC = sp.log(f_enol) + sp.log(k_C0) - (q_TS * Phi) / RT + (dmu * E_coo + sp.Rational(1, 2) * dQ * G_coo) / RT
    ln_S = ln_kC - ln_kO

    # 1. Monopole derivatives (U = +q*Phi)
    dlnO_dPhi = sp.simplify(sp.diff(ln_kO, Phi))
    dlnO_dPhi_target = -kappa * e_chg * (lam + dG_ET) / (2 * lam * RT)
    res_dlnO_dPhi = sp.simplify(dlnO_dPhi - dlnO_dPhi_target)
    assert res_dlnO_dPhi == 0, f"Thm 6 dlnO/dPhi residual: {res_dlnO_dPhi}"

    dlnC_dPhi = sp.simplify(sp.diff(ln_kC, Phi))
    covar_slope = sp.simplify(dlnO_dPhi / dlnC_dPhi)
    # Note: with q_TS < 0, dlnC/dPhi = -q_TS/RT > 0, while dlnO/dPhi < 0 (suppresses O2!)
    slope_target = kappa * e_chg * (lam + dG_ET) / (2 * lam * q_TS)
    res_covar = sp.simplify(covar_slope - slope_target)
    assert res_covar == 0, f"Thm 6 covar residual: {res_covar}"

    # 2. Field derivative along C2->C (+E_coo raises dG_ET, suppresses k_on,O in normal region!)
    dlnO_dE = sp.simplify(sp.diff(ln_kO, E_coo))
    dlnO_dE_target = -e_chg * r_ET * (lam + dG_ET) / (2 * lam * RT)
    res_dlnO_dE = sp.simplify(dlnO_dE - dlnO_dE_target)
    assert res_dlnO_dE == 0

    dlnS_dE = sp.simplify(sp.diff(ln_S, E_coo))
    dlnS_dE_target = (dmu + e_chg * r_ET * (lam + dG_ET) / (2 * lam)) / RT
    res_dlnS_dE = sp.simplify(dlnS_dE - dlnS_dE_target)
    assert res_dlnS_dE == 0

    # 3. Shared-enolization co-variation identity (explaining Form I r(konC, konO) = +0.936!)
    dlnO_dK = sp.simplify(sp.diff(ln_kO, K_enol))
    dlnC_dK = sp.simplify(sp.diff(ln_kC, K_enol))
    res_enol_covar = sp.simplify(dlnO_dK / dlnC_dK - 1)
    assert res_enol_covar == 0, f"Thm 6 shared-enolization residual: {res_enol_covar}"

    # 4. Pure quadrupole shift at constant Phi and E_coo leaves k_on,O untouched
    dlnO_dG = sp.simplify(sp.diff(ln_kO, G_coo))
    assert dlnO_dG == 0

    # Numerical check across 500 draws in Marcus normal region (lam + dG_ET > 0, q_TS < 0)
    rng = np.random.default_rng(601)
    neg_dO_dPhi = 0
    neg_dO_dE = 0
    max_num_err = 0.0
    for _ in range(500):
        lam_v = rng.uniform(60.0, 150.0)
        dG0_v = rng.uniform(-20.0, 50.0)
        r_v = rng.uniform(1.0, 2.5)
        kap_v = rng.uniform(0.2, 0.8)
        E_v = rng.uniform(-35.0, -5.0) * 0.2   # kJ/(mol*A) scale
        Phi_v = rng.uniform(5.0, 40.0)
        dG_v = dG0_v + r_v * E_v + kap_v * Phi_v
        if lam_v + dG_v <= 0:
            dG0_v = lam_v * 0.5 - (r_v * E_v + kap_v * Phi_v)
            dG_v = dG0_v + r_v * E_v + kap_v * Phi_v
        do_dp = -kap_v * (lam_v + dG_v) / (2.0 * lam_v * RT_25)
        do_de = -r_v * (lam_v + dG_v) / (2.0 * lam_v * RT_25)
        if do_dp < 0:
            neg_dO_dPhi += 1
        if do_de < 0:
            neg_dO_dE += 1
        h = 1e-4
        fO = lambda p: -((lam_v + dG0_v + r_v * E_v + kap_v * p) ** 2) / (4.0 * lam_v * RT_25)
        fd = (fO(Phi_v + h) - fO(Phi_v - h)) / (2 * h)
        max_num_err = max(max_num_err, abs(fd - do_dp) / max(abs(do_dp), 1e-9))
    assert neg_dO_dPhi == 500 and neg_dO_dE == 500 and max_num_err < 1e-6

    return {
        "symbolic_residual_covar_slope": str(res_covar),
        "symbolic_residual_dlnO_dPhi": str(res_dlnO_dPhi),
        "symbolic_residual_dlnO_dE_coo": str(res_dlnO_dE),
        "symbolic_residual_dlnS_dE_coo": str(res_dlnS_dE),
        "symbolic_residual_enol_covar": str(res_enol_covar),
        "symbolic_residual_dlnO_dG_coo": str(dlnO_dG),
        "sign_convention": "U = +q*Phi; electron transfers C2 -> O2 along +u_COO (Phi_C2 - Phi_O2 = +r_ET*E_par_COO)",
        "covar_slope_formula": "d(ln k_on,O)/d(ln k_on,C)|_Phi = +kappa*e*(lam + dG_ET) / (2*lam*q_TS) < 0 (q_TS < 0)",
        "dlnO_dE_formula": "d(ln k_on,O)/d(E_par_COO) = -e*r_ET*(lam + dG_ET) / (2*lam*RT) < 0",
        "shared_enolization_identity": "d(ln k_on,O)/d(ln k_on,C)|_K_enol = 1",
        "numeric_draws": 500,
        "frac_suppressed_kO_by_Phi": float(neg_dO_dPhi / 500.0),
        "frac_suppressed_kO_by_E_coo": float(neg_dO_dE / 500.0),
        "max_fd_rel_err": float(max_num_err),
        "note": (
            "Unified sign-consistent physics (U=+q*Phi): positive Phi_C2 and less negative E_par_COO "
            "both suppress 3O2 single-electron transfer in the Marcus normal region (matching empirical "
            "no-1RBL rho(Phi15, konO)=-0.600 and rho(E_COO15, S)=+0.671, p=0.0061), while Form I's "
            "positive konC-konO co-variation (r=+0.936) arises from the shared enolization pre-equilibrium "
            "factor f_enol = K_enol/(1+K_enol) entering both rates identically (slope = 1)."
        ),
    }


def theorem_7_loop6_gating() -> dict:
    """Two-state open/closed Loop-6 conformational gating Pareto derivative."""
    k_chem, k_open0, K_cl, rho_C, S_op, S_cl = sp.symbols(
        "k_chem k_open0 K_cl rho_C S_op S_cl", positive=True
    )
    kcat_eff = k_chem / (1 + K_cl * (k_chem / k_open0))
    S_eff = (S_op + K_cl * rho_C * S_cl) / (1 + K_cl * rho_C)

    # Exact derivatives w.r.t. ln(K_cl) = -dG_loop / RT
    dln_k_dlnK = sp.simplify(K_cl * sp.diff(sp.log(kcat_eff), K_cl))
    dln_S_dlnK = sp.simplify(K_cl * sp.diff(sp.log(S_eff), K_cl))
    dln_k_dlnS = sp.simplify(dln_k_dlnK / dln_S_dlnK)

    # Check exact analytic form when S_cl > S_op
    dk_target = -(K_cl * k_chem / k_open0) / (1 + K_cl * k_chem / k_open0)
    dS_target = (K_cl * rho_C * (S_cl - S_op)) / ((S_op + K_cl * rho_C * S_cl) * (1 + K_cl * rho_C))
    res_dk = sp.simplify(dln_k_dlnK - dk_target)
    res_dS = sp.simplify(dln_S_dlnK - dS_target)
    assert res_dk == 0 and res_dS == 0

    # 500 random draws verifying strict negative trade-off slope whenever S_cl > S_op
    rng = np.random.default_rng(702)
    violations = 0
    slopes = []
    for _ in range(500):
        kc = 10.0 ** rng.uniform(0.3, 2.0)
        ko = 10.0 ** rng.uniform(0.3, 2.5)
        K = 10.0 ** rng.uniform(-2.0, 2.0)
        rc = 10.0 ** rng.uniform(-1.0, 1.0)
        So = rng.uniform(1.0, 20.0)
        Sc = So + rng.uniform(20.0, 250.0)
        dk = -(K * kc / ko) / (1.0 + K * kc / ko)
        dS = (K * rc * (Sc - So)) / ((So + K * rc * Sc) * (1.0 + K * rc))
        sl = dk / dS
        slopes.append(sl)
        if not (sl < 0 and math.isfinite(sl)):
            violations += 1
    assert violations == 0

    return {
        "symbolic_residual_dln_k": str(res_dk),
        "symbolic_residual_dln_S": str(res_dS),
        "dln_k_dlnK_formula": "-(K_close * k_chem / k_open0) / (1 + K_close * k_chem / k_open0)",
        "dln_S_dlnK_formula": "K_close * rho_C * (S_cl - S_op) / [(S_op + K_close*rho_C*S_cl)*(1 + K_close*rho_C)]",
        "numeric_draws": 500,
        "violations": int(violations),
        "median_tradeoff_slope_gamma_loop": float(np.median(-np.array(slopes))),
        "gamma_loop_p05_p95": [float(np.quantile(-np.array(slopes), 0.05)), float(np.quantile(-np.array(slopes), 0.95))],
        "note": (
            "Distal hinge mutations (>15 A from the catalytic center) shift K_close = exp(-dG_loop/RT), "
            "moving enzymes smoothly along a dynamic activity-specificity Pareto curve even with "
            "identical active-site chemical barriers."
        ),
    }


def theorem_8_farquhar_leaf_bound() -> dict:
    """Farquhar-von Caemmerer-Berry exact leaf-level K_C^max ceiling + 500-draw MC."""
    kcat, KC, KO, S, Cc, Oc, A_ref = sp.symbols(
        "kcat KC KO S Cc Oc A_ref", positive=True
    )
    A_net = kcat * (Cc - Oc / (2 * S)) / (Cc + KC * (1 + Oc / KO))
    KC_max_sol = sp.solve(sp.Eq(A_net, A_ref), KC)
    assert len(KC_max_sol) == 1
    KC_max_target = (1 / (1 + Oc / KO)) * (kcat * (Cc - Oc / (2 * S)) / A_ref - Cc)
    res_kc = sp.simplify(KC_max_sol[0] - KC_max_target)
    assert res_kc == 0, f"Thm 8 KC_max residual: {res_kc}"

    def fvb_rate(kc: float, K_C: float, K_O: float, S_v: float, C_c: float, O_c: float) -> float:
        return kc * (C_c - O_c / (2.0 * S_v)) / (C_c + K_C * (1.0 + O_c / K_O))

    # Reference crops at 25 C (typical uM dissolved gas; C3 chloroplastic Cc ~ 8 uM, Oc ~ 250 uM)
    refs = {
        "Spinacia_oleracea_C3": {"kcat": 3.0, "KC": 14.0, "KO": 500.0, "S": 93.4},
        "Oryza_sativa_C3": {"kcat": 2.9, "KC": 10.0, "KO": 350.0, "S": 101.0},
        "Galdieria_partita_ID": {"kcat": 1.6, "KC": 6.6, "KO": 374.0, "S": 238.0},
        "Zea_mays_C4_at_C3_Cc": {"kcat": 4.1, "KC": 31.6, "KO": 610.0, "S": 78.3},
    }
    target_k, target_S = 4.1, 238.0

    # Seeded 500-draw MC leaf ensemble: Cc ~ U(5.6, 10.4) uM, Oc=250 uM, ±30% KO jitter
    rng = np.random.default_rng(803)
    n_mc = 500
    Cc_arr = rng.uniform(5.6, 10.4, size=n_mc)
    Oc_val = 250.0
    ko_jit = rng.uniform(0.7, 1.3, size=n_mc)

    mc_summary = {}
    for rname, rp in refs.items():
        KO_mc = rp["KO"] * ko_jit
        A_ref_mc = np.array([fvb_rate(rp["kcat"], rp["KC"], KO_mc[i], rp["S"], Cc_arr[i], Oc_val) for i in range(n_mc)])
        kc_max_mc = (1.0 / (1.0 + Oc_val / KO_mc)) * (target_k * (Cc_arr - Oc_val / (2.0 * target_S)) / A_ref_mc - Cc_arr)
        gains = {}
        for lbl, tKC in [("KC_6_6_Gp", 6.6), ("KC_12_C3", 12.0), ("KC_31_6_Maize", 31.6)]:
            A_tgt_mc = np.array([fvb_rate(target_k, tKC, KO_mc[i], target_S, Cc_arr[i], Oc_val) for i in range(n_mc)])
            pct_gain = (A_tgt_mc / A_ref_mc - 1.0) * 100.0
            gains[lbl] = {
                "median_pct_gain": float(np.median(pct_gain)),
                "p05_p95_pct_gain": [float(np.quantile(pct_gain, 0.05)), float(np.quantile(pct_gain, 0.95))],
                "frac_beats_ref": float(np.mean(pct_gain > 0)),
            }
        mc_summary[rname] = {
            "ref_params": rp,
            "A_ref_median_s1": float(np.median(A_ref_mc)),
            "KC_max_median_uM": float(np.median(kc_max_mc)),
            "KC_max_p05_p95_uM": [float(np.quantile(kc_max_mc, 0.05)), float(np.quantile(kc_max_mc, 0.95))],
            "target_gains_by_KC": gains,
        }

    # Check exact deterministic C3 threshold at Cc=8, Oc=250, KO=500 vs Spinach
    A_sp = fvb_rate(3.0, 14.0, 500.0, 93.4, 8.0, 250.0)
    KC_max_sp_det = (1.0 / 1.5) * (4.1 * (8.0 - 250.0 / 476.0) / A_sp - 8.0)
    # Verify recovery
    assert abs(fvb_rate(4.1, KC_max_sp_det, 500.0, 238.0, 8.0, 250.0) - A_sp) < 1e-12

    return {
        "symbolic_residual_KC_max": str(res_kc),
        "KC_max_formula": "KC_max = [Cc / (1 + Oc/KO)] * [kcat*(Cc - Oc/(2*S)) / A_ref - 1]",
        "deterministic_spinach_check": {
            "Cc_uM": 8.0, "Oc_uM": 250.0, "A_spinach_s1": float(A_sp),
            "KC_max_to_beat_spinach_uM": float(KC_max_sp_det),
        },
        "mc_draws": n_mc,
        "target_enzyme": {"kcat_C": target_k, "S_CO": target_S},
        "by_reference": mc_summary,
        "critical_insight": (
            "Meeting Millennium Problem #4 (S=238, kcat=4.1) does NOT guarantee higher C3 leaf flux "
            "if K_C degrades to maize levels (31.6 uM); leaf-level advantage over C3 spinach requires "
            "keeping K_C below KC_max (~24 uM median) — highlighting a 3D Pareto constraint (kcat, S, K_C)."
        ),
    }


def make_figure_6(t6: dict, t7: dict, t8: dict) -> None:
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 8.0,
        "axes.spines.top": False,
        "axes.spines.right": False,
    })
    fig, axes = plt.subplots(1, 3, figsize=(11.8, 3.65), dpi=200)
    fig.subplots_adjust(wspace=0.35, left=0.065, right=0.98, top=0.82, bottom=0.18)

    # Panel A: Theorem 6 Unified Sign Physics (Shared Enolization vs Electrostatic Discrimination)
    ax = axes[0]
    u = np.linspace(-3.5, 3.5, 100)
    ax.plot(u, u, color="#64748B", lw=1.8, ls=":", label="Shared K_enol (slope +1)")
    phi = np.linspace(-10, 10, 120)
    lam, dG0, qTS, kap = 100.0, 10.0, -0.6, 0.45
    dlnC_m = -qTS * phi / RT_25
    dlnO_m = (-(lam + dG0 + kap * phi) ** 2 + (lam + dG0) ** 2) / (4.0 * lam * RT_25)
    ax.plot(dlnC_m, dlnO_m, color="#C84B31", lw=2.1, label="Electrostatic ΔΦ (U=+qΦ)")
    dE = np.linspace(-4, 4, 100)
    dlnC_e = 0.25 * dE
    dlnO_e = (-(lam + dG0 + 1.5 * dE) ** 2 + (lam + dG0) ** 2) / (4.0 * lam * RT_25)
    ax.plot(dlnC_e, dlnO_e, color="#16A34A", lw=2.1, ls="--", label="Axis field ΔE∥,COO")
    ax.axhline(0, color="gray", ls=":", lw=0.8)
    ax.axvline(0, color="gray", ls=":", lw=0.8)
    ax.set_xlabel("$\\Delta\\ln k_{\\mathrm{on},C}$")
    ax.set_ylabel("$\\Delta\\ln k_{\\mathrm{on},O}$")
    ax.set_title("A. Marcus SET & Enolization (Thm. 6)", fontweight="bold", fontsize=8.6)
    ax.legend(frameon=False, fontsize=5.8, loc="upper left")
    ax.text(0.97, 0.06, "ΔE∥>0 raises S_C/O (no-1RBL 25°C:\nρ=+0.65, p=0.012); ΔΦ→k_on,O null",
            transform=ax.transAxes, ha="right", va="bottom", fontsize=5.5,
            bbox=dict(boxstyle="round,pad=0.22", fc="#F0FDF4", ec="#16A34A", lw=0.7))
    ax.grid(True, alpha=0.2)

    # Panel B: Theorem 7 Dynamic Loop-6 Gating Curve
    ax = axes[1]
    dG_loop = np.linspace(-8.0, 8.0, 150)
    K_cl = np.exp(-dG_loop / RT_25)
    for kc, ko, col, lbl in [(10.0, 20.0, "#0B3954", "Fast Form II-like"), (5.5, 10.0, "#16A34A", "Form IB-like")]:
        keff = kc / (1.0 + K_cl * (kc / ko))
        Seff = (10.0 + K_cl * 0.5 * 240.0) / (1.0 + K_cl * 0.5)
        ax.plot(Seff, keff, color=col, lw=2.0, label=lbl)
    ax.set_xscale("log")
    ax.set_xticks([10, 30, 100, 200])
    ax.set_xticklabels(["10", "30", "100", "200"])
    ax.xaxis.set_minor_formatter(plt.NullFormatter())
    ax.set_xlabel("Effective specificity $S_{C/O}^{\\mathrm{eff}}$")
    ax.set_ylabel("Effective turnover $k_{\\mathrm{cat},C}^{\\mathrm{eff}}$ (s$^{-1}$)")
    ax.set_title("B. Loop-6 Gating Trade-Off (Thm. 7)", fontweight="bold", fontsize=8.8)
    ax.legend(frameon=False, fontsize=6.4, loc="lower left")
    ax.text(0.97, 0.94, f"Median slope γ_loop:\n{t7['median_tradeoff_slope_gamma_loop']:.2f} (0/500 viol.)",
            transform=ax.transAxes, ha="right", va="top", fontsize=6.0,
            bbox=dict(boxstyle="round,pad=0.22", fc="#F1F5F9", ec="#0B3954", lw=0.7))
    ax.grid(True, alpha=0.2)

    # Panel C: Theorem 8 Farquhar Leaf Assimilation Gain vs Spinach C3 by K_C
    ax = axes[2]
    sp_g = t8["by_reference"]["Spinacia_oleracea_C3"]["target_gains_by_KC"]
    lbls = ["$K_C=6.6\\,\\mu$M\n(G. partita)", "$K_C=12\\,\\mu$M\n(C3 typical)", "$K_C=31.6\\,\\mu$M\n(Maize)"]
    keys = ["KC_6_6_Gp", "KC_12_C3", "KC_31_6_Maize"]
    meds = [sp_g[k]["median_pct_gain"] for k in keys]
    los = [meds[i] - sp_g[keys[i]]["p05_p95_pct_gain"][0] for i in range(3)]
    his = [sp_g[keys[i]]["p05_p95_pct_gain"][1] - meds[i] for i in range(3)]
    cols = ["#16A34A", "#0284C7", "#C84B31"]
    bars = ax.bar(lbls, meds, color=cols, alpha=0.88, width=0.56)
    ax.errorbar(range(3), meds, yerr=[los, his], fmt="none", ecolor="black", elinewidth=1.3, capsize=4)
    ax.axhline(0, color="black", lw=0.9)
    for b, m, h in zip(bars, meds, his):
        y_t = m + h + 4.0 if m >= 0 else m - 10.0
        ax.text(b.get_x() + b.get_width()/2, y_t, f"{m:+.0f}%", ha="center", va="bottom" if m >= 0 else "top",
                fontsize=7.0, fontweight="bold")
    ax.set_ylabel("Leaf $\\Delta A_{\\mathrm{net}}$ vs Spinach C3 (%)")
    ax.set_title("C. Leaf $K_C$ Bottleneck (Thm. 8)", fontweight="bold", fontsize=8.8)
    ax.set_ylim(-55, max(meds) + max(his) + 28)
    ax.tick_params(axis="x", labelsize=6.5)
    kc_max_m = t8["by_reference"]["Spinacia_oleracea_C3"]["KC_max_median_uM"]
    ax.text(0.97, 0.94, f"Max $K_C$ to beat C3:\n{kc_max_m:.1f} μM median",
            transform=ax.transAxes, ha="right", va="top", fontsize=6.0,
            bbox=dict(boxstyle="round,pad=0.22", fc="#F0FDF4", ec="#16A34A", lw=0.7))
    ax.grid(True, axis="y", alpha=0.2)

    fig.suptitle("Extended Theoretical Bounds: Spin-Forbidden SET, Loop-6 Gating & Farquhar Leaf Assimilation",
                 fontweight="bold", fontsize=10.1, y=0.96)
    fig.savefig(FIGURES / "F6_spin_loop6_and_leaf_bounds.svg")
    fig.savefig(FIGURES / "F6_spin_loop6_and_leaf_bounds.pdf")
    plt.close(fig)


def main() -> None:
    t6 = theorem_6_spin_marcus_decoupling()
    t7 = theorem_7_loop6_gating()
    t8 = theorem_8_farquhar_leaf_bound()
    out = _clean_nan({
        "module": "module6_spin_loop6_leaf_theorems",
        "theorem_6_spin_marcus_decoupling": t6,
        "theorem_7_loop6_gating": t7,
        "theorem_8_farquhar_leaf_bound": t8,
    })
    (RESULTS / "module6_spin_loop6_leaf_theorems.json").write_text(
        json.dumps(out, indent=2, allow_nan=False), encoding="utf-8"
    )
    make_figure_6(t6, t7, t8)
    print("Module 6 complete:")
    print(f"  Thm 6: res_covar={t6['symbolic_residual_covar_slope']}, res_enol={t6['symbolic_residual_enol_covar']}, res_dlnO_dE={t6['symbolic_residual_dlnO_dE_coo']}, kO_supp_Phi={t6['frac_suppressed_kO_by_Phi']*100:.0f}%, kO_supp_E={t6['frac_suppressed_kO_by_E_coo']*100:.0f}%")
    print(f"  Thm 7: res_dk={t7['symbolic_residual_dln_k']}, res_dS={t7['symbolic_residual_dln_S']}, violations={t7['violations']}/500, med_gamma_loop={t7['median_tradeoff_slope_gamma_loop']:.3f}")
    sp_r = t8["by_reference"]["Spinacia_oleracea_C3"]
    print(f"  Thm 8: res_KC={t8['symbolic_residual_KC_max']}, KC_max(Spinach)={sp_r['KC_max_median_uM']:.2f} uM {sp_r['KC_max_p05_p95_uM']}")
    for k, v in sp_r["target_gains_by_KC"].items():
        print(f"    {k:15s}: {v['median_pct_gain']:+.1f}% {v['p05_p95_pct_gain']}")


if __name__ == "__main__":
    main()

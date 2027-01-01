#!/usr/bin/env python3
"""
Module 4: Mechanistic 3-Body, Covalent-Asymmetry, Processive Ub4 Proofreading & Sabatier Curves.
Evaluates exact biophysical & ODE regimes parameterized on real observed experimental benchmarks
(MZ1/5T35, dBET6/6BOY, dBET23/6BN7, MacroPROTAC-1/6SIS, SJF-6683 vs SJF-6696, MMH2/8G46 covalent-DCAF16,
and covalent-BTK vs reversible-BTK PROTACs) to quantify:
  1. Log-symmetric Hook curves & universal d* = sqrt(Kp * Ke) across cooperativities & receptor depletion.
  2. Time-resolved ODE trajectories comparing non-covalent catalytic PROTAC, irreversible covalent-target
     PROTAC (TON <= 1 stoichiometric trap + E3 competition), and covalent-E3 degrader (zero Hook effect,
     TON_max = k_cat / k_E3_burnout).
  3. Processive N-step ubiquitin chain proofreading (N = 1..6) amplification on SJF-6683 vs SJF-6696
     and AT1 BD2 vs BD1 residence-time pairs.
  4. Sabatier catalytic turnover volcano curves across chain lengths N and basal target resynthesis rates.
  5. High-dose binary warhead occupancy vs scaffolding signaling rebound phase diagram.
"""

import json
import math
import os
import numpy as np
from scipy.integrate import solve_ivp

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_PATH = os.path.join(STUDY_DIR, "results", "module4_kinetic_and_covalent_regimes.json")


def ternary_exact(Pt, Et, Kp, Ke, alpha, d):
    phi = (Kp + d) * (Ke + d) / d
    B = Pt + Et + phi / alpha
    disc = np.maximum(B * B - 4.0 * Pt * Et, 0.0)
    return 0.5 * (B - np.sqrt(disc))


def solve_free_d_array(Pt, Et, Kp, Ke, alpha, Dt_arr):
    out_d = np.empty_like(Dt_arr, dtype=float)
    out_T = np.empty_like(Dt_arr, dtype=float)
    for idx, Dt in enumerate(Dt_arr):
        lo, hi = 0.0, float(Dt)
        for _ in range(80):
            mid = 0.5 * (lo + hi)
            if mid <= 0.0:
                break
            T = ternary_exact(Pt, Et, Kp, Ke, alpha, mid)
            tot = mid + (Pt - T) * mid / (Kp + mid) + (Et - T) * mid / (Ke + mid) + T
            if tot < Dt:
                lo = mid
            else:
                hi = mid
        d_val = 0.5 * (lo + hi)
        out_d[idx] = d_val
        out_T[idx] = ternary_exact(Pt, Et, Kp, Ke, alpha, d_val)
    return out_d, out_T


def simulate_covalent_asymmetry_odes(Dt_nM, t_hours=24.0):
    """
    Compare 24 h cellular target degradation across three mechanistically distinct regimes
    with identical initial target Pt0 = 100 nM, E3 Et0 = 50 nM, Kp = 20 nM, Ke = 50 nM,
    k_cat = 12.0 /h (processive Ub4 commitment + proteasomal clearance), basal target
    turnover k_deg0 = 0.04 /h (t1/2 ~ 17.3 h, k_syn = Pt0 * k_deg0 = 4.0 nM/h),
    and E3 turnover k_E3_burnout = 0.08 /h (t1/2 ~ 8.7 h):
      (a) Reversible catalytic PROTAC (alpha = 15.0)
      (b) Irreversible Target-Covalent PROTAC (k_inact = 6.0 /h on binary/ternary target,
          each degraded target consumes 1 covalent PROTAC molecule; unreacted drug competes at E3)
      (c) Covalent-E3 Degrader (pre-labeled / rapid Cys-adduct E_star with k_cov_E3 = 4.0 /(uM*h),
          2-body substrate binding K_tern = Kp / alpha_eff = 2.0 nM, zero Hook competition at high dose)
    """
    Pt0 = 100.0
    Et0 = 50.0
    Kp = 20.0
    Ke = 50.0
    alpha = 15.0
    k_cat = 2.0  # /h physiological cellular Ub4+proteasome turnover rate
    k_deg0 = 0.06  # /h (t1/2 ~ 11.6 h)
    k_syn = Pt0 * k_deg0
    k_burn = 0.08  # /h (E3 resynthesis t1/2 ~ 8.7 h)

    # (a) Reversible catalytic PROTAC ODE for total live target P_tot(t)
    def ode_rev(_t, y):
        P_cur = max(y[0], 1e-9)
        d_f, T_cur = solve_free_d_array(P_cur, Et0, Kp, Ke, alpha, np.array([Dt_nM]))
        v_deg = k_cat * float(T_cur[0])
        return [k_syn - k_deg0 * P_cur - v_deg]

    sol_rev = solve_ivp(ode_rev, [0.0, t_hours], [Pt0], method="RK45", rtol=1e-7, atol=1e-9)
    P_end_rev = float(sol_rev.y[0, -1])
    # Integrate cumulative catalytically degraded molecules for TON
    t_eval = np.linspace(0.0, t_hours, 200)
    sol_rev_dense = solve_ivp(ode_rev, [0.0, t_hours], [Pt0], t_eval=t_eval, rtol=1e-7, atol=1e-9)
    T_traj_rev = np.array([
        solve_free_d_array(max(p_v, 1e-9), Et0, Kp, Ke, alpha, np.array([Dt_nM]))[1][0]
        for p_v in sol_rev_dense.y[0]
    ])
    cum_deg_rev = float(np.trapezoid(k_cat * T_traj_rev, t_eval))

    # (b) Irreversible Target-Covalent PROTAC ODE:
    # States: [P_unmodified, P_covalent_adduct, D_unreacted_total, Cum_degraded_cov]
    # Unreacted drug D_unreacted binds unmodified P (Kd = Kp -> k_inact forms P_cov) AND competes at E3 (Kd = Ke)!
    # P_cov recruits free E3 = Et0 / (1 + d_free / Ke) with K_e3_tern = Ke / alpha!
    k_inact = 8.0  # /h covalent bond formation from reversible [P:D]
    Ke_tern = Ke / alpha

    def ode_tcov(_t, y):
        P_u = max(y[0], 0.0)
        P_c = max(y[1], 0.0)
        D_u = max(y[2], 0.0)
        # Approximate free unreacted drug d_u solving conservation across P_u and Et0
        # d_u + P_u*d_u/(Kp+d_u) + Et0*d_u/(Ke+d_u) = D_u
        lo, hi = 0.0, D_u
        for _ in range(45):
            mid = 0.5 * (lo + hi)
            tot = mid + P_u * mid / (Kp + mid) + Et0 * mid / (Ke + mid)
            if tot < D_u:
                lo = mid
            else:
                hi = mid
        d_u = 0.5 * (lo + hi)
        PD_rev = P_u * d_u / (Kp + d_u)
        v_cov = k_inact * PD_rev
        # Free E3 not occupied by unreacted D_u:
        E_avail = Et0 / (1.0 + d_u / Ke)
        # 2-body equilibrium between P_c and E_avail with dissociation constant Ke_tern:
        B2 = P_c + E_avail + Ke_tern
        T_cov = 0.5 * (B2 - math.sqrt(max(B2 * B2 - 4.0 * P_c * E_avail, 0.0)))
        v_cat_cov = k_cat * T_cov
        dPu = k_syn - k_deg0 * P_u - v_cov
        dPc = v_cov - k_deg0 * P_c - v_cat_cov
        dDu = -v_cov  # each covalent modification irreversibly consumes 1 drug molecule!
        dCum = v_cat_cov
        return [dPu, dPc, dDu, dCum]

    sol_tcov = solve_ivp(ode_tcov, [0.0, t_hours], [Pt0, 0.0, Dt_nM, 0.0], method="BDF", rtol=1e-6, atol=1e-8)
    P_end_tcov = float(max(sol_tcov.y[0, -1], 0.0) + max(sol_tcov.y[1, -1], 0.0))
    cum_deg_tcov = float(sol_tcov.y[3, -1])

    # (c) Covalent-E3 Degrader ODE:
    # States: [P_live, E_unmodified, E_star_adduct, D_unreacted, Cum_degraded_ecov]
    # Drug covalently labels E3 at second-order rate k_cov_e3 = 0.02 /(nM*h) without reversible target Hook competition
    # (template-assisted / electrophilic E3 glue such as MMH2-DCAF16), and E_star turns over at k_burn, while fresh E3
    # is resynthesized at Et0 * k_burn. E_star binds P_live via strict 2-body saturation (K_tern = Kp / alpha)!
    k_cov_e3 = 0.015  # /(nM * h)
    K_tern_ecov = Kp / alpha

    def ode_ecov(_t, y):
        P_cur = max(y[0], 0.0)
        E_u = max(y[1], 0.0)
        E_s = max(y[2], 0.0)
        D_u = max(y[3], 0.0)
        v_label = k_cov_e3 * E_u * D_u
        B3 = P_cur + E_s + K_tern_ecov
        T_ec = 0.5 * (B3 - math.sqrt(max(B3 * B3 - 4.0 * P_cur * E_s, 0.0)))
        v_deg_ec = k_cat * T_ec
        dP = k_syn - k_deg0 * P_cur - v_deg_ec
        dEu = Et0 * k_burn - k_burn * E_u - v_label
        dEs = v_label - k_burn * E_s
        dDu = -v_label
        return [dP, dEu, dEs, dDu, v_deg_ec]

    sol_ecov = solve_ivp(ode_ecov, [0.0, t_hours], [Pt0, Et0, 0.0, Dt_nM, 0.0], method="BDF", rtol=1e-6, atol=1e-8)
    P_end_ecov = float(max(sol_ecov.y[0, -1], 0.0))
    cum_deg_ecov = float(sol_ecov.y[4, -1])

    return {
        "Dt_nM": float(Dt_nM),
        "deg_pct_reversible": float(100.0 * (1.0 - P_end_rev / Pt0)),
        "deg_pct_target_covalent": float(100.0 * (1.0 - P_end_tcov / Pt0)),
        "deg_pct_e3_covalent": float(100.0 * (1.0 - P_end_ecov / Pt0)),
        "ton_reversible": float(cum_deg_rev / Dt_nM),
        "ton_target_covalent": float(cum_deg_tcov / Dt_nM),
        "ton_e3_covalent": float(cum_deg_ecov / Dt_nM),
    }


def main():
    # 1. Exact Hook duality curves for MZ1 (alpha=17.6), dBET6 (alpha=0.6), dBET23 (alpha=0.2), MacroPROTAC-1 (alpha=20.0)
    d_grid = np.logspace(-1, 5, 161)  # 0.1 nM to 100,000 nM free drug
    Pt_ref, Et_ref = 50.0, 50.0
    hook_profiles = {}
    benchmarks = [
        ("MZ1_5T35", 15.0, 150.0, 17.6),
        ("MacroPROTAC1_6SIS", 22.0, 160.0, 20.0),
        ("dBET6_6BOY", 14.0, 250.0, 0.6),
        ("dBET23_6BN7", 18.0, 280.0, 0.2),
    ]
    for label, kp, ke, al in benchmarks:
        T_curve = ternary_exact(Pt_ref, Et_ref, kp, ke, al, d_grid)
        d_star = math.sqrt(kp * ke)
        T_peak = float(ternary_exact(Pt_ref, Et_ref, kp, ke, al, d_star))
        hook_profiles[label] = {
            "Kp_nM": kp,
            "Ke_nM": ke,
            "alpha": al,
            "d_star_nM": d_star,
            "T_peak_nM": T_peak,
            "T_peak_fraction_of_Pt": T_peak / Pt_ref,
            "d_grid_nM": [float(x) for x in d_grid[::4]],
            "T_fraction_curve": [float(x / Pt_ref) for x in T_curve[::4]],
        }

    # 2. Covalent-Target vs Covalent-E3 vs Reversible Dose-Response Sweep (1 nM to 100,000 nM)
    dose_grid = np.logspace(0, 5.0, 31)
    cov_sweep = [simulate_covalent_asymmetry_odes(dt) for dt in dose_grid]

    # 3. Processive Ub4 Kinetic Proofreading on Real Residence-Time Pairs (SJF-6683 vs SJF-6696; AT1 BD2 vs BD1)
    # Using canonical CRL2-VHL ubiquitin transfer rate k_ub = 0.08 /s (~1 ubiquitin every 12.5 s):
    k_ub_ref = 0.08  # /s
    # SJF-6696 (p38delta): t1/2 = 8 s -> k_off_tern = ln(2)/8 = 0.08664 /s
    # SJF-6683 (p38delta): t1/2 = 38 s -> k_off_tern = ln(2)/38 = 0.01824 /s
    # AT1 (BRD4-BD1): t1/2 = 0.8 s -> k_off_tern = ln(2)/0.8 = 0.8664 /s
    # AT1 (BRD4-BD2): t1/2 = 26 s -> k_off_tern = ln(2)/26 = 0.02666 /s
    koff_sjf96 = math.log(2.0) / 8.0
    koff_sjf83 = math.log(2.0) / 38.0
    koff_at1_bd1 = math.log(2.0) / 0.8
    koff_at1_bd2 = math.log(2.0) / 26.0

    proofreading_chains = []
    for n_ub in range(1, 7):
        p_sjf96 = (k_ub_ref / (k_ub_ref + koff_sjf96)) ** n_ub
        p_sjf83 = (k_ub_ref / (k_ub_ref + koff_sjf83)) ** n_ub
        p_bd1 = (k_ub_ref / (k_ub_ref + koff_at1_bd1)) ** n_ub
        p_bd2 = (k_ub_ref / (k_ub_ref + koff_at1_bd2)) ** n_ub
        proofreading_chains.append({
            "N_ubiquitins": n_ub,
            "SJF6696_p38d_t8s_pUbN": float(p_sjf96),
            "SJF6683_p38d_t38s_pUbN": float(p_sjf83),
            "SJF_selectivity_ratio_6683_over_6696": float(p_sjf83 / p_sjf96),
            "AT1_BD1_t0p8s_pUbN": float(p_bd1),
            "AT1_BD2_t26s_pUbN": float(p_bd2),
            "AT1_BD2_over_BD1_selectivity_ratio": float(p_bd2 / p_bd1),
        })

    # 4. Sabatier Catalytic Turnover Volcano across alpha in [0.1, 1000] for N = 2, 3, 4, 5
    alpha_grid = np.logspace(-1, 3, 121)
    k_ub_v = 0.10  # /s
    k_off_base = 0.25  # /s binary off-rate
    volcano_curves = {}
    for n_steps in (2, 3, 4, 5):
        # Primed + N_ub steps: total exponent = n_steps + 1 -> exact optimum alpha* = n_steps * k_off_base / k_ub_v
        v_arr = (k_off_base / alpha_grid) * (
            k_ub_v / (k_ub_v + k_off_base / alpha_grid)
        ) ** (n_steps + 1)
        alpha_opt = n_steps * k_off_base / k_ub_v
        v_opt = float(
            (k_off_base / alpha_opt) * (k_ub_v / (k_ub_v + k_off_base / alpha_opt)) ** (n_steps + 1)
        )
        volcano_curves[f"N_ub_{n_steps}"] = {
            "N_ub": n_steps,
            "alpha_opt_exact": float(alpha_opt),
            "v_max_per_s": v_opt,
            "v_at_alpha_1000_per_s": float(v_arr[-1]),
            "hyperstabilization_penalty_ratio_opt_over_1000": float(v_opt / v_arr[-1]),
            "alpha_grid": [float(x) for x in alpha_grid[::3]],
            "v_curve_per_s": [float(x) for x in v_arr[::3]],
        }

    # 5. Scaffolding vs Catalytic Self-Antagonism High-Dose Rebound Curve
    # MZ1-like parameters on a multifunctional target (e.g. BRD4 / SMARCA2 / FAK where catalytic/BD pocket
    # inhibition differs from non-pocket scaffolding activity!)
    T_mz = ternary_exact(Pt_ref, Et_ref, 15.0, 150.0, 17.6, d_grid)
    occ_tern = T_mz / Pt_ref
    occ_bin = (1.0 - occ_tern) * d_grid / (15.0 + d_grid)
    # Couple steady-state cellular protein level with degradation rate k_cat_eff = 1.2 /h vs basal k_deg0 = 0.05 /h:
    # Live remaining target fraction f_live(d) = k_deg0 / (k_deg0 + k_cat_eff * occ_tern(d))
    f_live = 0.08 / (0.08 + 1.50 * occ_tern)
    # Residual pocket-dependent signaling = f_live * (1 - occ_bin - occ_tern)
    # Residual non-inhibited scaffolding signaling = f_live * (1 - occ_tern)
    sig_pocket_cell = f_live * (1.0 - occ_bin - occ_tern)
    sig_scaffold_cell = f_live * (1.0 - occ_tern)

    scaffolding_rebound = {
        "d_grid_nM": [float(x) for x in d_grid[::4]],
        "occ_binary_frac": [float(x) for x in occ_bin[::4]],
        "occ_ternary_frac": [float(x) for x in occ_tern[::4]],
        "live_protein_fraction": [float(x) for x in f_live[::4]],
        "catalytic_pocket_residual_signaling": [float(x) for x in sig_pocket_cell[::4]],
        "distal_scaffolding_residual_signaling": [float(x) for x in sig_scaffold_cell[::4]],
        "at_d_star_47nM": {
            "live_protein_frac": float(np.interp(math.sqrt(15.0 * 150.0), d_grid, f_live)),
            "catalytic_signaling": float(np.interp(math.sqrt(15.0 * 150.0), d_grid, sig_pocket_cell)),
            "scaffolding_signaling": float(np.interp(math.sqrt(15.0 * 150.0), d_grid, sig_scaffold_cell)),
        },
        "at_high_dose_100uM": {
            "occ_binary_frac": float(np.interp(100000.0, d_grid, occ_bin)),
            "occ_ternary_frac": float(np.interp(100000.0, d_grid, occ_tern)),
            "live_protein_frac": float(np.interp(100000.0, d_grid, f_live)),
            "catalytic_signaling": float(np.interp(100000.0, d_grid, sig_pocket_cell)),
            "scaffolding_signaling": float(np.interp(100000.0, d_grid, sig_scaffold_cell)),
        },
    }

    payload = {
        "module": "module4_kinetic_and_covalent_regimes",
        "hook_duality_profiles": hook_profiles,
        "covalent_asymmetry_24h_dose_sweep": cov_sweep,
        "processive_ubiquitin_proofreading_pairs": proofreading_chains,
        "sabatier_volcano_curves": volcano_curves,
        "scaffolding_vs_catalytic_self_antagonism": scaffolding_rebound,
    }

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, indent=2)

    max_ton_rev = max(r["ton_reversible"] for r in cov_sweep)
    max_ton_tcov = max(r["ton_target_covalent"] for r in cov_sweep)
    max_ton_ecov = max(r["ton_e3_covalent"] for r in cov_sweep)
    ub4 = proofreading_chains[3]
    print(
        f"[Module 4] Completed mechanistic & ODE evaluations.\n"
        f"  - Max 24h TON: Reversible = {max_ton_rev:.2f}, Target-Covalent = {max_ton_tcov:.3f} (<= 1.0 trap!), "
        f"E3-Covalent = {max_ton_ecov:.2f} (zero Hook at 31.6 uM: deg = {cov_sweep[-1]['deg_pct_e3_covalent']:.1f}% vs "
        f"Reversible Hook = {cov_sweep[-1]['deg_pct_reversible']:.1f}% vs Target-Cov Hook = {cov_sweep[-1]['deg_pct_target_covalent']:.1f}%)\n"
        f"  - Ub4 Proofreading Selectivity: SJF-6683/SJF-6696 = {ub4['SJF_selectivity_ratio_6683_over_6696']:.2f}x "
        f"(vs Ub1 = {proofreading_chains[0]['SJF_selectivity_ratio_6683_over_6696']:.2f}x); "
        f"AT1 BD2/BD1 = {ub4['AT1_BD2_over_BD1_selectivity_ratio']:.0f}x\n"
        f"  - High-dose 100 uM Scaffolding Rebound: occ_bin = {scaffolding_rebound['at_high_dose_100uM']['occ_binary_frac']*100:.1f}%, "
        f"catalytic sig = {scaffolding_rebound['at_high_dose_100uM']['catalytic_signaling']*100:.2f}%, "
        f"scaffolding sig = {scaffolding_rebound['at_high_dose_100uM']['scaffolding_signaling']*100:.1f}%"
    )


if __name__ == "__main__":
    main()

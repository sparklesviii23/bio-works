#!/usr/bin/env python3
"""
Module 4: Non-Circular Enzyme Kinetics Evaluation & ECHO-301 (IDO1) Negative-Trial
Audit integrating published human kinetic constants (K_M, k_cat, K_i, K_d) with
live GEO transcriptomic TDO2/(IDO1+TDO2) bypass fractions and IDO1-IFNG feedback.

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module4_tme_enzyme_kinetics_and_echo301.json
"""

import json
import math
import os
import numpy as np

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
OUT_PATH = os.path.join(RES_DIR, "module4_tme_enzyme_kinetics_and_echo301.json")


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
    m2 = json.load(open(os.path.join(RES_DIR, "module2_geo4_human_ici_cohorts.json"), encoding="utf-8"))

    # 1. Warburg MCT1 export-reversal phase diagram (Theorem 1; non-circular physical chemistry)
    pH_out_grid = [float(x) for x in np.round(np.linspace(6.2, 7.4, 25), 2)]
    L_in_vals = [2.0, 4.0, 6.0, 8.0]
    pH_in = 7.2
    mct1_curves = []
    for li in L_in_vals:
        l_crits = [float(li * (10.0 ** (po - pH_in))) for po in pH_out_grid]
        mct1_curves.append({
            "L_in_mM": li,
            "L_crit_mM_vs_pH_out": l_crits,
            "L_crit_at_pH_6p5": float(li * (10.0 ** (6.5 - pH_in))),
            "L_crit_at_pH_7p4": float(li * (10.0 ** (7.4 - pH_in))),
        })
    # Typical solid-tumor interstitial window: pH 6.4-6.8, lactate 10-30 mM
    mct1_matrix_stall = []
    L_out_grid = [float(x) for x in np.linspace(1.0, 30.0, 30)]
    for po in pH_out_grid:
        lc = 4.0 * (10.0 ** (po - pH_in))
        mct1_matrix_stall.append([float(1.0 if lo > lc else 0.0) for lo in L_out_grid])

    # 2. ECHO-301 (Epacadostat + Pembrolizumab) kinetic + GEO transcriptomic bypass audit (Theorem 3)
    # Published enzyme constants (non-circular): IDO1 K_M ~ 20 uM, TDO2 K_M ~ 190 uM, epacadostat Ki ~ 10 nM
    # [Trp] ~ 60 uM (normal) / 25 uM (depleted TME)
    epac_conc_nM = [0.1, 1.0, 10.0, 50.0, 100.0, 500.0, 1000.0]
    Ki_nM = 10.0
    echo_cohort_summary = []
    for c in m2["cohorts"]:
        tdo_med = c["TDO2_parallel_bypass_fraction"]["median_TDO2_fraction"]
        ido_ifng = c["IDO1_vs_IFNG_inducible_feedback"]
        # Effective residual Trp->Kyn flux under saturating epacadostat (1 uM >> Ki = 10 nM)
        ido_rem = 1.0 / (1.0 + 1000.0 / Ki_nM)
        # Weight by relative Trp saturation (Vmax proxy ~ expr, Km_IDO=20 uM, Km_TDO=190 uM at [Trp]=60 uM)
        f_sat_ido = 60.0 / (20.0 + 60.0)
        f_sat_tdo = 60.0 / (190.0 + 60.0)
        v_ido0 = (1.0 - tdo_med) * f_sat_ido
        v_tdo0 = tdo_med * f_sat_tdo
        res_flux_sat = (v_ido0 * ido_rem + v_tdo0) / max(1e-9, v_ido0 + v_tdo0)
        echo_cohort_summary.append({
            "cohort": c["cohort"],
            "cancer_type": c["cancer_type"],
            "median_TDO2_expr_fraction": tdo_med,
            "frac_samples_TDO2_gt_50pct": c["TDO2_parallel_bypass_fraction"]["frac_samples_TDO2_gt_50pct"],
            "kinetic_residual_Kyn_flux_at_1uM_epac": float(res_flux_sat),
            "IDO1_vs_IFNG_spearman_rho": ido_ifng["spearman_rho"],
            "IDO1_vs_IFNG_p": ido_ifng["p_value"],
        })

    # Flux curve for representative TDO2 fractions (0.0, 0.25, 0.50, 0.75)
    tdo_flux_curves = []
    for tf in [0.0, 0.25, 0.50, 0.75]:
        v_i = (1.0 - tf) * (60.0 / 80.0)
        v_t = tf * (60.0 / 250.0)
        vals = [float((v_i / (1.0 + ec / Ki_nM) + v_t) / (v_i + v_t)) for ec in epac_conc_nM]
        tdo_flux_curves.append({"TDO2_expr_fraction": tf, "residual_flux_vs_epac_nM": vals})

    # 3. CD39-CD73-A2AR Adenosine residual suppression curve under 100% PD-1 blockade (Theorem 4)
    ado_grid_uM = [0.02, 0.05, 0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 10.0, 20.0]
    K_A2A_uM = 0.70
    f_A2A_max = 0.72
    ado_curves = []
    for u_a2a, lbl in [(0.0, "100% PD-1 blockade only"), (0.50, "PD-1 + 50% A2AR blockade"), (0.90, "PD-1 + 90% A2AR blockade")]:
        supp = [float(f_A2A_max * (1.0 - u_a2a) * a / (K_A2A_uM + a)) for a in ado_grid_uM]
        ado_curves.append({"label": lbl, "u_A2A": u_a2a, "residual_Tcell_suppression": supp})

    payload = {
        "module": "module4_tme_enzyme_kinetics_and_echo301",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA] + [CONDITIONAL MATH]",
        "mct1_warburg_reversal": {
            "pH_in": pH_in,
            "pH_out_grid": pH_out_grid,
            "L_out_grid_mM": L_out_grid,
            "curves_by_L_in": mct1_curves,
            "stall_matrix_L_in_4mM": mct1_matrix_stall,
        },
        "echo301_ido1_tdo2_audit": {
            "epacadostat_Ki_nM": Ki_nM,
            "IDO1_KM_uM": 20.0,
            "TDO2_KM_uM": 190.0,
            "epacadostat_conc_nM": epac_conc_nM,
            "tdo2_flux_curves": tdo_flux_curves,
            "cohort_bypass_audit": echo_cohort_summary,
        },
        "adenosine_cd73_a2ar_ceiling": {
            "K_A2A_uM": K_A2A_uM,
            "f_A2A_max": f_A2A_max,
            "ado_grid_uM": ado_grid_uM,
            "curves": ado_curves,
        },
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)

    print(f"OK: Module 4 saved -> {OUT_PATH}")
    print(f"  MCT1 L_crit (L_in=4 mM): pH 6.5={mct1_curves[1]['L_crit_at_pH_6p5']:.2f} mM vs pH 7.4={mct1_curves[1]['L_crit_at_pH_7p4']:.2f} mM")
    for ec in echo_cohort_summary:
        print(f"  ECHO-301 {ec['cohort']}: TDO2 med={ec['median_TDO2_expr_fraction']:.2f}, res_flux={100*ec['kinetic_residual_Kyn_flux_at_1uM_epac']:.1f}%, IDO1-IFNG rho={ec['IDO1_vs_IFNG_spearman_rho']:.2f}")
    print(f"  A2AR ceiling at 5 uM Ado (100% PD-1 block): {100*ado_curves[0]['residual_Tcell_suppression'][7]:.1f}% residual suppression")


if __name__ == "__main__":
    main()

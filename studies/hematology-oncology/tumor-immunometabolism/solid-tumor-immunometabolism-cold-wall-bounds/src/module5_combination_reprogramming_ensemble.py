#!/usr/bin/env python3
"""
Module 5 (v2): 2,000-Draw Monte Carlo Cold-to-Hot Reprogramming ODE Ensemble
Across 4 Solid-Tumor Biochemical Archetypes x 9 Therapeutic Regimens
(including Theorem 12 toxicity-capped systemic triplet and Theorem 11
metabolically/stromally armored CAR-T cells breaking the TOX-desert wall).
Also emits quantitative Theorem 11 dose-barrier phase boundary and Theorem 12
therapeutic-window curve data for plotting.

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module5_combination_reprogramming_ensemble.json
"""

import json
import math
import os
import numpy as np

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_PATH = os.path.join(STUDY_DIR, "results", "module5_combination_reprogramming_ensemble.json")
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
    n_draws = 2000

    archetypes = [
        {"id": "hot_tpex", "label": "Hot Tpex-Rich", "b_pd1": 0.62, "b_lac": 0.14, "b_ado": 0.14, "b_ido": 0.22, "b_str": 0.12, "b_tox": 0.15, "tdo_bypass": 0.20, "Tpex0": 1.6},
        {"id": "warburg_acid", "label": "Warburg Lactate-Acidotic", "b_pd1": 0.55, "b_lac": 0.72, "b_ado": 0.25, "b_ido": 0.20, "b_str": 0.28, "b_tox": 0.30, "tdo_bypass": 0.45, "Tpex0": 1.0},
        {"id": "ado_stroma", "label": "Adenosine/Stroma-Excluded", "b_pd1": 0.50, "b_lac": 0.32, "b_ado": 0.70, "b_ido": 0.18, "b_str": 0.68, "b_tox": 0.35, "tdo_bypass": 0.55, "Tpex0": 0.8},
        {"id": "tox_desert", "label": "TOX-Locked Cold Desert", "b_pd1": 0.45, "b_lac": 0.55, "b_ado": 0.58, "b_ido": 0.22, "b_str": 0.62, "b_tox": 0.78, "tdo_bypass": 0.60, "Tpex0": 0.35},
    ]

    regimens = [
        {"id": "untreated", "label": "Untreated", "u_pd1": 0.0, "u_ido": 0.0, "u_lac": 0.0, "u_ado": 0.0, "u_str": 0.0, "kind": "none"},
        {"id": "pd1_mono", "label": "Anti-PD-1 mono", "u_pd1": 0.88, "u_ido": 0.0, "u_lac": 0.0, "u_ado": 0.0, "u_str": 0.0, "kind": "systemic"},
        {"id": "pd1_ido1", "label": "PD-1 + IDO1i (ECHO-301)", "u_pd1": 0.88, "u_ido": 0.90, "u_lac": 0.0, "u_ado": 0.0, "u_str": 0.0, "kind": "systemic"},
        {"id": "pd1_lac", "label": "PD-1 + Lactate/MCT1", "u_pd1": 0.88, "u_ido": 0.0, "u_lac": 0.78, "u_ado": 0.0, "u_str": 0.0, "kind": "systemic"},
        {"id": "pd1_ado", "label": "PD-1 + CD73/A2AR", "u_pd1": 0.88, "u_ido": 0.0, "u_lac": 0.0, "u_ado": 0.82, "u_str": 0.0, "kind": "systemic"},
        {"id": "triplet", "label": "Triplet (unconstrained)", "u_pd1": 0.88, "u_ido": 0.0, "u_lac": 0.78, "u_ado": 0.82, "u_str": 0.65, "kind": "systemic"},
        {"id": "sys_triplet_toxcap", "label": "Triplet (Thm 12 tox-cap)", "u_pd1": 0.88, "u_ido": 0.0, "u_lac": 0.40, "u_ado": 0.82, "u_str": 0.65, "kind": "systemic_capped"},
        {"id": "armored_cart_metabolic", "label": "Armored CAR-T (no stroma)", "u_pd1": 0.92, "u_ido": 0.0, "u_lac": 0.88, "u_ado": 0.92, "u_str": 0.0, "kind": "cart_metabolic"},
        {"id": "armored_cart_full", "label": "Armored CAR-T (+stroma)", "u_pd1": 0.92, "u_ido": 0.0, "u_lac": 0.88, "u_ado": 0.92, "u_str": 0.75, "kind": "cart_full"},
    ]

    dt = 0.5
    steps = 120

    grid_results = []
    for arch in archetypes:
        arch_rows = []
        for reg in regimens:
            t_final_ratio = np.zeros(n_draws)
            for i in range(n_draws):
                jit = lambda x: float(np.clip(x * rng.uniform(0.70, 1.30), 0.02, 0.96))
                bp = jit(arch["b_pd1"])
                bl = jit(arch["b_lac"])
                ba = jit(arch["b_ado"])
                bi = jit(arch["b_ido"])
                bs = jit(arch["b_str"])
                bt = jit(arch["b_tox"])
                tdo_b = float(np.clip(arch["tdo_bypass"] * rng.uniform(0.70, 1.30), 0.05, 0.95))

                eff_p = bp * (1.0 - reg["u_pd1"])
                eff_l = bl * (1.0 - reg["u_lac"])
                eff_a = ba * (1.0 - reg["u_ado"])
                eff_i = bi * (1.0 - reg["u_ido"] * (1.0 - tdo_b))
                eff_s = bs * (1.0 - reg["u_str"])

                if reg["kind"] in ("cart_metabolic", "cart_full"):
                    # Fresh TCF7+/c-Jun engineered infusion resets endogenous TOX lock
                    eff_t = 0.12 * rng.uniform(0.70, 1.30)
                    # Engineered effector influx is independent of endogenous Tpex depletion
                    e_pool = max(arch["Tpex0"], 1.15) * rng.uniform(0.70, 1.30)
                    # Metabolic armoring also shields against IDO1/Trp arrest via intrinsic pathways
                    eff_i *= 0.45
                else:
                    eff_t = bt
                    e_pool = arch["Tpex0"] * rng.uniform(0.70, 1.30)

                e_frac = (1.0 - eff_p) * (1.0 - eff_l) * (1.0 - eff_a) * (1.0 - eff_i) * (1.0 - eff_s) * (1.0 - eff_t)

                r_T = 0.085 * rng.uniform(0.70, 1.30)
                K_T = 10.0
                k_kill = 0.65 * rng.uniform(0.70, 1.30)
                b_m = 0.18 * rng.uniform(0.70, 1.30)
                T = 1.0
                E_eff = e_pool * e_frac

                for _ in range(steps):
                    dT = r_T * T * (1.0 - T / K_T) - k_kill * E_eff * T / (1.0 + b_m * T)
                    T = float(np.clip(T + dT * dt, 1e-4, K_T))

                t_final_ratio[i] = T

            p_reg = float(np.mean(t_final_ratio <= 0.70))
            arch_rows.append({
                "regimen_id": reg["id"],
                "regimen_label": reg["label"],
                "kind": reg["kind"],
                "regression_prob_60d": p_reg,
                "final_volume_median": float(np.median(t_final_ratio)),
                "final_volume_p05": float(np.percentile(t_final_ratio, 5)),
                "final_volume_p95": float(np.percentile(t_final_ratio, 95)),
            })

        b1, b2 = arch["b_pd1"], arch["b_lac"]
        prest = (1.0 - arch["b_ado"]) * (1.0 - arch["b_str"]) * (1.0 - arch["b_tox"])
        syn_lac = float(b1 * b2 * prest)
        grid_results.append({
            "archetype_id": arch["id"],
            "archetype_label": arch["label"],
            "theorem8_pd1_lac_synergy_margin": syn_lac,
            "regimens": arch_rows,
        })

    # Theorem 12 therapeutic-window curve: u_tum_max(kappa) for tau_max / f_norm in [0.25, 0.40, 0.55]
    kappas = [1.0, 2.0, 3.0, 5.0, 8.0, 12.0, 20.0]
    thm12_curves = []
    for cap in [0.25, 0.40, 0.55]:
        pts = []
        for kap in kappas:
            # u_tum_max = kappa * cap / (1 + (kappa - 1) * cap)
            u_max = (kap * cap) / (1.0 + (kap - 1.0) * cap)
            pts.append({"kappa": kap, "u_tum_max": float(u_max)})
        thm12_curves.append({"tau_over_f_norm": cap, "points": pts})

    # Theorem 11 armored CAR-T clearance boundary E_arm_min vs stromal barrier b_str
    rT, T0, KT, bm, kk = 0.085, 1.0, 10.0, 0.18, 0.65
    base_num = rT * (1.0 - T0 / KT) * (1.0 + bm * T0) / kk
    b_str_grid = [0.0, 0.15, 0.30, 0.45, 0.60, 0.70, 0.80, 0.88]
    thm11_boundary = []
    for bs in b_str_grid:
        phi_unarm = (1.0 - 0.55) * (1.0 - 0.58) * (1.0 - bs) * (1.0 - 0.78) * (1.0 - 0.45)
        phi_met_only = (1.0 - 0.066) * (1.0 - 0.046) * (1.0 - bs) * (1.0 - 0.12)
        phi_full_str = (1.0 - 0.066) * (1.0 - 0.046) * (1.0 - bs * 0.25) * (1.0 - 0.12)
        thm11_boundary.append({
            "b_stroma": bs,
            "E_min_endogenous_TOX": float(base_num / max(1e-6, phi_unarm)),
            "E_min_armored_metabolic_only": float(base_num / max(1e-6, phi_met_only)),
            "E_min_armored_plus_stroma": float(base_num / max(1e-6, phi_full_str)),
        })

    payload = {
        "module": "module5_combination_reprogramming_ensemble",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[EXPLORATORY SIMULATION]",
        "note": "Parameterized ODE scenario ensemble (±30% jitter); not clinical predictions or dosing guidance.",
        "n_draws": n_draws,
        "horizon_days": 60,
        "n_regimens": len(regimens),
        "archetypes": grid_results,
        "theorem12_therapeutic_window_curves": thm12_curves,
        "theorem11_armored_cart_clearance_boundary": thm11_boundary,
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)

    print(f"OK: Module 5 v2 saved ({n_draws} draws x 4 archetypes x {len(regimens)} regimens) -> {OUT_PATH}")
    for a in grid_results:
        line = " | ".join(f"{r['regimen_id']}={100*r['regression_prob_60d']:.1f}%" for r in a["regimens"])
        print(f"  {a['archetype_id']:14s}: {line}")


if __name__ == "__main__":
    main()

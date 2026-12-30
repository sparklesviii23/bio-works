"""Unified Whole-Brain Master Synthesis integrating all 7 Alzheimer's Mysteries.

Couples:
  - Mystery 1: Haldane clearance-saturation saddle-node trigger (A)
  - Mystery 2: APOE genotype 4-arm shifts (e2/e2, e3/e3, e3/e4, e4/e4, APOE3ch)
  - Mystery 3/4: Connectome tau spectral-radius wave (MTL -> Neocortex, T_mtl / T_neo)
  - Mystery 5: Resilience slope-decoupling shield (sigma)
  - Mystery 6: Co-pathology burden (TDP-43 / vascular / Lewy, C_copath)
  - Mystery 7: Sleep/glymphatic + BBB + myelin reserve factor (W)

Simulates ages 40 -> 95 and evaluates a 6-strategy x 3-entry-age (55, 65, 75)
intervention matrix to quantify EXACTLY which strategies work when — and which
are mathematically capped. Writes `results/master_verdicts.json` and
`results/unified_synthesis.json`.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Dict, List

import numpy as np
from scipy.integrate import solve_ivp

from src.mystery1_trigger import KI, KM, K_ENZ, P_BASE, clearance_rate, find_critical_V

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"


def simulate_lifespan(
    apoe: str = "e3/e3",
    shield_sigma: float = 0.0,
    copath_rate: float = 0.026,
    intervention: str = "none",
    start_age: float = 65.0,
) -> Dict[str, object]:
    """Unified lifespan ODE from age 40 to 95:
      y = [A (amyloid), T_mtl (MTL tau), T_neo (neocortical tau),
           W (BBB/myelin/glymphatic damage), D_cog (cumulative cognitive loss SD)]
    """
    vc = find_critical_V()["V_c"]
    # Genotype baseline parameters (anchored to M2 published priors)
    apoe_cfg = {
        "e2/e2": {"V0_mult": 1.62, "dec": 0.011, "mg_mult": 0.65, "w_dec": 0.008, "e2_shield": 0.45},
        "e3/e3": {"V0_mult": 1.38, "dec": 0.014, "mg_mult": 1.00, "w_dec": 0.012, "e2_shield": 0.0},
        "e3/e4": {"V0_mult": 1.24, "dec": 0.017, "mg_mult": 1.48, "w_dec": 0.017, "e2_shield": 0.0},
        "e4/e4": {"V0_mult": 1.12, "dec": 0.020, "mg_mult": 2.05, "w_dec": 0.022, "e2_shield": 0.0},
        "APOE3ch_hom": {"V0_mult": 1.38, "dec": 0.014, "mg_mult": 0.28, "w_dec": 0.010, "e2_shield": 0.72},
    }[apoe]

    V0 = apoe_cfg["V0_mult"] * vc
    eff_shield = 1.0 - (1.0 - shield_sigma) * (1.0 - apoe_cfg["e2_shield"])

    def rhs(age: float, y: np.ndarray) -> List[float]:
        A, Tm, Tn, W, D = [max(0.0, float(v)) for v in y]
        on = age >= start_age
        # Intervention levers
        a_clear_drug = 1.65 if (on and intervention in ("anti_amyloid", "amyloid_plus_tau", "triple_combo")) else 0.0
        sleep_bbb_boost = 0.22 if (on and intervention in ("sleep_bbb_myelin", "triple_combo")) else 0.0
        tau_brake = 0.62 if (on and intervention in ("tau_brake", "amyloid_plus_tau", "triple_combo")) else 0.0
        copath_brake = 0.50 if (on and intervention in ("copath_shield", "triple_combo")) else 0.0

        # Effective clearance declines with age & wildcard damage W
        V_age = max(0.35 * vc, V0 * math.exp(-apoe_cfg["dec"] * (age - 40.0)))
        V_eff = V_age * (1.0 - 0.28 * min(1.0, W)) * (1.0 + sleep_bbb_boost)

        # Mystery 1: Amyloid Haldane clearance-saturation ODE
        dA = P_BASE - float(clearance_rate(A, V_eff, KM, KI, K_ENZ)) - a_clear_drug * A
        A_norm = min(1.0, A / 8.0)

        # Mystery 4: PART -> AD tau spectral invasion (MTL -> Neocortex)
        r_mtl = 0.14 * (1.0 + 0.5 * A_norm) * (1.0 - 0.5 * tau_brake)
        dTm = r_mtl * Tm * (1.0 - Tm / 1.5) - 0.06 * Tm
        # Neocortical invasion switches ON when A_norm crosses A* ~ 0.29!
        a_gate = max(0.0, A_norm - 0.26)
        inv_rate = 0.42 * a_gate * apoe_cfg["mg_mult"] * (1.0 + 0.6 * W) * (1.0 - tau_brake)
        self_rate = 0.12 * apoe_cfg["mg_mult"] * a_gate * (1.0 - tau_brake)
        dTn = (inv_rate * Tm + self_rate * Tn) * (1.0 - Tn / 1.5) - (0.08 + 0.06 * tau_brake) * Tn

        # Mystery 7: Bidirectional wildcard damage W (age + A + T feedback)
        dW = (apoe_cfg["w_dec"] * (1.0 - 0.65 * sleep_bbb_boost) + 0.045 * A_norm + 0.03 * Tn) * (1.0 - W) - 0.02 * W
        if on and intervention in ("sleep_bbb_myelin", "triple_combo"):
            dW -= 0.04 * W

        # Mystery 5 & 6: Cumulative cognitive loss (AD pathology x (1 - shield) + non-AD co-pathology)
        ad_vel = (0.04 * Tm + 0.22 * Tn + 0.03 * A_norm) * (1.0 - eff_shield)
        cp_vel = copath_rate * (1.0 if age >= 62.0 else 0.20) * (1.0 + 0.7 * W) * (1.0 - copath_brake)
        dD = ad_vel + cp_vel
        return [dA, dTm, dTn, dW, dD]

    t_eval = np.linspace(40.0, 95.0, 221)  # 0.25 yr steps
    sol = solve_ivp(rhs, (40.0, 95.0), [0.35, 0.08, 0.002, 0.03, 0.0],
                    t_eval=t_eval, method="Radau", rtol=1e-7, atol=1e-9)
    ages = sol.t
    D_cog = sol.y[4]
    # Dementia threshold: 1.5 SD cumulative loss
    idx_dem = np.where(D_cog >= 1.5)[0]
    age_dem = float(ages[idx_dem[0]]) if len(idx_dem) else None
    return {
        "apoe": apoe,
        "intervention": intervention,
        "start_age": start_age,
        "age_dementia_15SD": age_dem,
        "cog_loss_at_85": float(np.interp(85.0, ages, D_cog)),
        "cog_loss_at_90": float(np.interp(90.0, ages, D_cog)),
        "final_A": float(sol.y[0, -1]),
        "final_Tneo": float(sol.y[2, -1]),
        "final_W": float(sol.y[3, -1]),
        "ages": [float(x) for x in ages[::4]],
        "A": [float(x) for x in sol.y[0, ::4]],
        "Tneo": [float(x) for x in sol.y[2, ::4]],
        "W": [float(x) for x in sol.y[3, ::4]],
        "D_cog": [float(x) for x in D_cog[::4]],
    }


def _mc_intervention_sensitivity(n_draws: int = 300, seed: int = 42) -> Dict[str, object]:
    """300-draw multiplicative ±35% parameter uncertainty ensemble for APOE e3/e4 triple_combo.

    Separates the robust qualitative TIMING PRINCIPLE (earlier > later) from uncertain point-year
    predictions (which span a wide 5th–95th percentile interval).
    """
    rng = np.random.default_rng(seed)
    vc = find_critical_V()["V_c"]
    ages_check = [55.0, 65.0, 75.0]
    delays: Dict[float, List[float]] = {a: [] for a in ages_check}
    reds: Dict[float, List[float]] = {a: [] for a in ages_check}
    rank_ok = 0

    for _ in range(n_draws):
        m_dec = float(rng.uniform(0.65, 1.35))
        m_tau = float(rng.uniform(0.65, 1.35))
        m_w = float(rng.uniform(0.65, 1.35))
        m_cp = float(rng.uniform(0.65, 1.35))
        m_tx = float(rng.uniform(0.65, 1.35))

        def sim_draw(start_age: float, treated: bool) -> Dict[str, float]:
            V0 = 1.24 * vc
            def rhs_d(age: float, y: np.ndarray) -> List[float]:
                A, Tm, Tn, W, D = [max(0.0, float(v)) for v in y]
                on = treated and (age >= start_age)
                a_clear = 1.65 * m_tx if on else 0.0
                sleep_b = min(0.50, 0.22 * m_tx) if on else 0.0
                tau_b = min(0.85, 0.62 * m_tx) if on else 0.0
                cp_b = min(0.80, 0.50 * m_tx) if on else 0.0
                V_age = max(0.35 * vc, V0 * math.exp(-0.017 * m_dec * (age - 40.0)))
                V_eff = V_age * (1.0 - 0.28 * min(1.0, W)) * (1.0 + sleep_b)
                dA = P_BASE - float(clearance_rate(A, V_eff, KM, KI, K_ENZ)) - a_clear * A
                A_norm = min(1.0, A / 8.0)
                r_mtl = 0.14 * m_tau * (1.0 + 0.5 * A_norm) * (1.0 - 0.5 * tau_b)
                dTm = r_mtl * Tm * (1.0 - Tm / 1.5) - 0.06 * Tm
                a_gate = max(0.0, A_norm - 0.26)
                inv = 0.42 * m_tau * a_gate * 1.48 * (1.0 + 0.6 * W) * (1.0 - tau_b)
                self_r = 0.12 * m_tau * a_gate * 1.48 * (1.0 - tau_b)
                dTn = (inv * Tm + self_r * Tn) * (1.0 - Tn / 1.5) - (0.08 + 0.06 * tau_b) * Tn
                dW = (0.017 * m_w * (1.0 - 0.65 * sleep_b) + 0.045 * A_norm + 0.03 * Tn) * (1.0 - W) - 0.02 * W
                if on:
                    dW -= 0.04 * W
                dD = (0.04 * Tm + 0.22 * Tn + 0.03 * A_norm) + 0.026 * m_cp * (1.0 if age >= 62.0 else 0.20) * (1.0 + 0.7 * W) * (1.0 - cp_b)
                return [dA, dTm, dTn, dW, dD]
            te = np.linspace(40.0, 95.0, 111)  # 0.5 yr steps for fast MC
            sol = solve_ivp(rhs_d, (40.0, 95.0), [0.35, 0.08, 0.002, 0.03, 0.0], t_eval=te, method="Radau", rtol=1e-5, atol=1e-7)
            dc = sol.y[4]
            idx = np.where(dc >= 1.5)[0]
            age_dem = float(sol.t[idx[0]]) if len(idx) else 95.0
            return {"age_dem": age_dem, "loss85": float(np.interp(85.0, sol.t, dc))}

        base = sim_draw(99.0, False)
        r_vals = []
        for ea in ages_check:
            tx = sim_draw(ea, True)
            delays[ea].append(tx["age_dem"] - base["age_dem"])
            red = 100.0 * (1.0 - tx["loss85"] / max(base["loss85"], 1e-6))
            reds[ea].append(red)
            r_vals.append(red)
        if r_vals[0] > r_vals[1] > r_vals[2]:
            rank_ok += 1

    summary = {}
    for ea in ages_check:
        summary[f"age_{int(ea)}"] = {
            "delay_yr_median": float(np.median(delays[ea])),
            "delay_yr_p05_p95": [float(np.quantile(delays[ea], 0.05)), float(np.quantile(delays[ea], 0.95))],
            "loss85_red_pct_median": float(np.median(reds[ea])),
            "loss85_red_pct_p05_p95": [float(np.quantile(reds[ea], 0.05)), float(np.quantile(reds[ea], 0.95))],
        }
    return {
        "n_draws": n_draws,
        "perturbation": "±35% independent uniform multiplicative jitter on decay, tau spread, wildcard damage, co-pathology, and treatment effect",
        "timing_rank_order_55_gt_65_gt_75_fraction": float(rank_ok / n_draws),
        "by_start_age": summary,
        "caveat": "Absolute delay years depend heavily on unvalidated scenario parameters; only the monotonic earlier-intervention ordering is robust across draws.",
    }


def run() -> Dict[str, object]:
    # 1. Genotype lifespan trajectories (no treatment)
    genotypes = {}
    for g in ("e2/e2", "e3/e3", "e3/e4", "e4/e4", "APOE3ch_hom"):
        genotypes[g] = simulate_lifespan(apoe=g, intervention="none")

    # 2. Intervention x Entry-Age Matrix on e3/e4 (high-risk representative patient)
    strategies = [
        "none",
        "anti_amyloid",
        "sleep_bbb_myelin",
        "tau_brake",
        "copath_shield",
        "amyloid_plus_tau",
        "triple_combo",
    ]
    entry_ages = [55.0, 65.0, 75.0]
    matrix = []
    for st in strategies:
        base_map = {}
        for ea in entry_ages:
            sim_no = simulate_lifespan(apoe="e3/e4", intervention="none", start_age=ea)
            sim_tx = simulate_lifespan(apoe="e3/e4", intervention=st, start_age=ea)
            delay_yr = (
                (sim_tx["age_dementia_15SD"] if sim_tx["age_dementia_15SD"] is not None else 95.0)
                - (sim_no["age_dementia_15SD"] if sim_no["age_dementia_15SD"] is not None else 95.0)
            )
            rel_red_85 = 100.0 * (1.0 - sim_tx["cog_loss_at_85"] / max(sim_no["cog_loss_at_85"], 1e-6))
            matrix.append({
                "strategy": st,
                "start_age": ea,
                "age_dementia_treated": sim_tx["age_dementia_15SD"],
                "dementia_delay_yr_capped95": float(delay_yr),
                "cog_loss_85_reduction_pct": float(rel_red_85),
                "cog_loss_at_85": float(sim_tx["cog_loss_at_85"]),
            })

    # 3. Collect master verdicts from all 7 mystery JSONs
    verdicts = []
    for i, fn in enumerate([
        "mystery1_trigger.json",
        "mystery2_apoe4.json",
        "mystery3_vulnerability.json",
        "mystery4_tau_spread.json",
        "mystery5_resilience.json",
        "mystery6_copathology.json",
        "mystery7_wildcards.json",
    ], start=1):
        d = json.loads((RESULTS / fn).read_text())
        verdicts.append({
            "mystery": i,
            "title": d["title"],
            "file": fn,
            "verdicts": d["verdicts"],
        })

    # Clean compact synthesis JSON (+ 300-draw Monte Carlo sensitivity ensemble)
    mc_sens = _mc_intervention_sensitivity(n_draws=300, seed=42)
    syn = {
        "genotype_trajectories": genotypes,
        "intervention_matrix_e3e4": matrix,
        "mc_sensitivity_e3e4_triple_combo": mc_sens,
        "strategies": strategies,
        "entry_ages": entry_ages,
    }
    (RESULTS / "unified_synthesis.json").write_text(json.dumps(syn, indent=2))
    (RESULTS / "master_verdicts.json").write_text(json.dumps({"mysteries": verdicts}, indent=2))
    return {"synthesis": syn, "verdicts": verdicts}


if __name__ == "__main__":
    out = run()
    print("=== GENOTYPE DEMENTIA AGES (1.5 SD) ===")
    for g, d in out["synthesis"]["genotype_trajectories"].items():
        print(f"  {g:12s}: onset={d['age_dementia_15SD']}, loss@85={d['cog_loss_at_85']:.2f} SD, final_Tneo={d['final_Tneo']:.2f}")
    print("=== e3/e4 INTERVENTION DELAY (yr, capped 95) ===")
    for r in out["synthesis"]["intervention_matrix_e3e4"]:
        if r["strategy"] != "none":
            print(f"  {r['strategy']:18s} @ {int(r['start_age'])}: +{r['dementia_delay_yr_capped95']:.1f} yr  (loss@85 -{r['cog_loss_85_reduction_pct']:.1f}%)")

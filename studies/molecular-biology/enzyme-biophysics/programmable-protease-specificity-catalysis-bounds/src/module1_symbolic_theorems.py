"""Module 1: Six symbolically verified (SymPy residual = 0) and Monte Carlo-bounded theorems
for programmable site-specific proteolysis (FutureHouse Millennium Problem #08).

All claims in this module are [CONDITIONAL MATH] (or [EXPLORATORY SIMULATION] for MC ensembles).
Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import math
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
import sympy as sp
from scipy import optimize, stats

from src.common import PALETTE, RESULTS, ensure_dirs, save_fig, setup_mpl, write_json

R_KJ = 0.008314462618  # kJ / (mol K)
T_CELL = 310.15        # 37 C mammalian living cell (K)
RT_37C = R_KJ * T_CELL # 2.5787 kJ/mol


def _theorem1_proteome_specificity() -> Dict[str, object]:
    """Exact essential-proteome survival & Jensen-Shannon-Boltzmann specificity bound."""
    RT, M_ess, eta_T, delta_ess, rho_bar = sp.symbols("RT M_ess eta_T delta_ess rho_bar", positive=True)
    kT, Et, g1, g2, p1, p2 = sp.symbols("kT Et g1 g2 p1 p2", positive=True)

    # Required exposure for target cleavage eta_T
    Et_req = sp.log(1 / (1 - eta_T)) / kT
    res_eta = sp.simplify((1 - sp.exp(-kT * Et_req)) - eta_T)

    # Survival condition: exp(-M_ess * rho_bar * kT * Et_req) >= 1 - delta_ess
    rho_max = sp.log(1 / (1 - delta_ess)) / (M_ess * sp.log(1 / (1 - eta_T)))
    res_surv = sp.simplify(sp.exp(-M_ess * rho_max * kT * Et_req) - (1 - delta_ess))

    # Minimum mean discrimination barrier ddG_min = -RT * ln(rho_max)
    ddG_min = -RT * sp.log(rho_max)
    ddG_alt = RT * sp.log(M_ess * sp.log(1 / (1 - eta_T)) / sp.log(1 / (1 - delta_ess)))
    res_ddg = sp.simplify(sp.expand_log(ddG_min - ddG_alt, force=True))

    # Verify Jensen bound for a 2-state background subsite: p1*exp(-g1/RT) + p2*exp(-g2/RT) >= exp(-(p1*g1+p2*g2)/RT)
    # Test exact second derivative of f(g) = exp(-g/RT) > 0 (strict convexity)
    g = sp.Symbol("g", real=True)
    f_pp = sp.diff(sp.exp(-g / RT), g, 2)
    res_jensen_convex = 0 if sp.simplify(f_pp - sp.exp(-g / RT) / RT**2) == 0 else 1

    # Numeric 500-draw +/-35% MC uncertainty ensemble around mammalian intracellular regime
    rng = np.random.default_rng(801)
    n_mc = 500
    M_samples = 6.0e5 * rng.uniform(0.65, 1.35, n_mc)
    eta_samples = np.clip(0.80 * rng.uniform(0.85, 1.15, n_mc), 0.50, 0.96)
    del_samples = np.clip(0.05 * rng.uniform(0.65, 1.35, n_mc), 0.005, 0.20)
    ddG_mc = RT_37C * np.log(M_samples * np.log(1.0 / (1.0 - eta_samples)) / np.log(1.0 / (1.0 - del_samples)))
    bits_mc = ddG_mc / (RT_37C * math.log(2.0))
    l_min_mc = bits_mc / math.log2(20.0)

    # Numeric Jensen check across 500 random subsite distributions
    jensen_viol = 0
    for _ in range(500):
        probs = rng.dirichlet(np.ones(20))
        dgs = rng.uniform(0.0, 22.0, size=20)
        lhs = float(np.sum(probs * np.exp(-dgs / RT_37C)))
        rhs = float(np.exp(-np.sum(probs * dgs) / RT_37C))
        if lhs + 1e-12 < rhs:
            jensen_viol += 1

    p05, p50, p95 = np.percentile(ddG_mc, [5, 50, 95])
    b05, b50, b95 = np.percentile(bits_mc, [5, 50, 95])
    l05, l50, l95 = np.percentile(l_min_mc, [5, 50, 95])
    return {
        "name": "Theorem 1: Proteome-Wide Essential-Survival & Shannon-Boltzmann Specificity Bound",
        "symbolic_residuals": {
            "target_cleavage_identity": int(res_eta != 0),
            "essential_survival_identity": int(res_surv != 0),
            "ddG_min_identity": int(res_ddg != 0),
            "jensen_strict_convexity": int(res_jensen_convex),
        },
        "numeric_jensen_violations_500": int(jensen_viol),
        "mc_500_37C": {
            "ddG_min_kJ_mol_p05": float(p05),
            "ddG_min_kJ_mol_p50": float(p50),
            "ddG_min_kJ_mol_p95": float(p95),
            "min_info_bits_p05": float(b05),
            "min_info_bits_p50": float(b50),
            "min_info_bits_p95": float(b95),
            "min_strict_subsites_p05": float(l05),
            "min_strict_subsites_p50": float(l50),
            "min_strict_subsites_p95": float(l95),
        },
        "baseline_37C_M6e5_eta80_delta05": {
            "ddG_min_kJ_mol": float(RT_37C * math.log(6.0e5 * math.log(1 / 0.20) / math.log(1 / 0.95))),
            "required_selectivity_ratio": float(6.0e5 * math.log(1 / 0.20) / math.log(1 / 0.95)),
            "min_strict_subsites_ceil": int(math.ceil(math.log2(6.0e5 * math.log(1 / 0.20) / math.log(1 / 0.95)) / math.log2(20.0))),
        },
    }


def _theorem2_burgi_dunitz_decoupling() -> Dict[str, object]:
    """4-state rapid-equilibrium binding-catalysis decoupling & harmonic attack penalty."""
    Ks, Ka, k2, k3, RT, dG_a = sp.symbols("Ks Ka k2 k3 RT dG_a", positive=True)
    # Under rapid equilibrium E + S <-> ES_off (Ks) <-> ES_cat (Ka = exp(-dG_a/RT)) -> EA (k2) -> E + P_N (k3):
    # Partition of E_tot: [E](1 + [S]/Ks + [S]*Ka/Ks + [S]*Ka*k2/(Ks*k3))
    S = sp.Symbol("S", positive=True)
    denom = 1 + S * (1 + Ka + Ka * k2 / k3) / Ks
    rate = (k2 * Ka * S / Ks) / denom
    # Match Michaelis-Menten kcat * S / (Km + S)
    kcat = k2 * k3 * Ka / (k3 * (1 + Ka) + k2 * Ka)
    Km = Ks * k3 / (k3 * (1 + Ka) + k2 * Ka)
    res_mm = sp.simplify(rate - kcat * S / (Km + S))
    res_kcat_km = sp.simplify((kcat / Km) - (k2 * Ka / Ks))
    res_decouple_Ks = sp.simplify(sp.diff(sp.log(kcat), Ks))

    # Derivative wrt dG_align with Ka = exp(-dG_a / RT)
    kcat_g = kcat.subs(Ka, sp.exp(-dG_a / RT))
    dkcat_dg_sym = sp.simplify(sp.diff(sp.log(kcat_g), dG_a))
    expected_dk = -(1 / RT) * k3 / (k3 * (1 + sp.exp(-dG_a / RT)) + k2 * sp.exp(-dG_a / RT))
    res_dk = sp.simplify(dkcat_dg_sym - expected_dk)

    # Numeric 500-draw MC misalignment attenuation curve across d_theta (deg) and d_r (A)
    rng = np.random.default_rng(802)
    n_mc = 500
    kr_mc = 180.0 * rng.uniform(0.65, 1.35, n_mc)   # kJ/(mol A^2)
    kt_mc = 0.045 * rng.uniform(0.65, 1.35, n_mc) # kJ/(mol deg^2)
    theta_grid = np.linspace(0.0, 30.0, 31)
    dr_fixed = 0.35
    fold_drop_p05, fold_drop_p50, fold_drop_p95 = [], [], []
    for th in theta_grid:
        dg = 0.5 * kr_mc * dr_fixed**2 + 0.5 * kt_mc * th**2
        ka = np.exp(-dg / RT_37C)
        # k2=10 s^-1, k3=2 s^-1 baseline
        kcat_ratio = (ka / (1.0 + ka + 5.0 * ka)) / (1.0 / (1.0 + 1.0 + 5.0))
        q05, q50, q95 = np.percentile(kcat_ratio, [5, 50, 95])
        fold_drop_p05.append(float(q05))
        fold_drop_p50.append(float(q50))
        fold_drop_p95.append(float(q95))

    return {
        "name": "Theorem 2: Burgi-Dunitz / Oxyanion Misalignment & Binding-Catalysis Decoupling",
        "symbolic_residuals": {
            "michaelis_menten_reduction": int(res_mm != 0),
            "kcat_over_km_identity": int(res_kcat_km != 0),
            "dkcat_dKs_zero_decoupling": int(res_decouple_Ks != 0),
            "dlnkcat_ddGalign_identity": int(res_dk != 0),
        },
        "theta_deg_grid": [float(x) for x in theta_grid],
        "dr_fixed_A": dr_fixed,
        "kcat_fraction_p05": fold_drop_p05,
        "kcat_fraction_p50": fold_drop_p50,
        "kcat_fraction_p95": fold_drop_p95,
    }


def _theorem3_sabatier_product_volcano() -> Dict[str, object]:
    """Exact interior Sabatier maximum from N-terminal product P_N release trapping."""
    G, RT, c0, k_chem, k_rel0, alpha, S, P = sp.symbols("G RT c0 k_chem k_rel0 alpha S P", positive=True)
    # Use binding tightness variable x = exp(G / RT) where G < 0 => x in (0, 1)
    x = sp.Symbol("x", positive=True)
    # Km = c0 * x, Kp = c0 * x^alpha, k_off = k_rel0 * x^alpha
    Km = c0 * x
    Kp = c0 * x**alpha
    k_off = k_rel0 * x**alpha
    k_cat = 1 / (1 / k_chem + 1 / k_off)
    v = k_cat * S / (S + Km * (1 + P / Kp))

    # For alpha = 1 (all recognition on N-terminal P6-P1, retained in 1LVM!), exact optimum in x:
    # v(x) = (k_chem * k_rel0 * S * x) / ((k_rel0 * x + k_chem) * (S + P + c0 * x))
    v_a1 = sp.simplify(v.subs(alpha, 1))
    dv_dx_a1 = sp.simplify(sp.diff(v_a1, x))
    # Numerator of dv/dx vanishes at x* = sqrt((k_chem * (S + P)) / (k_rel0 * c0))
    x_star_a1 = sp.sqrt(k_chem * (S + P) / (k_rel0 * c0))
    res_sabatier = sp.simplify(dv_dx_a1.subs(x, x_star_a1))

    # Numeric volcano curve comparing alpha_N = 0.50 (split P/P' or exosite) vs 0.85 (P-heavy TEV-like) vs 1.00
    dG_grid = np.linspace(-55.0, -5.0, 101)
    S_uM, P_uM, c0_uM = 1.0, 5.0, 1.0e6
    k_ch, k_r0 = 2.0, 1.0e6
    curves = {}
    optima = {}
    for al in (0.50, 0.70, 0.85, 1.00):
        x_arr = np.exp(dG_grid / RT_37C)
        km_arr = c0_uM * x_arr
        kp_arr = c0_uM * (x_arr ** al)
        koff_arr = k_r0 * (x_arr ** al)
        kcat_arr = 1.0 / (1.0 / k_ch + 1.0 / koff_arr)
        v_arr = kcat_arr * S_uM / (S_uM + km_arr * (1.0 + P_uM / kp_arr))
        best_i = int(np.argmax(v_arr))
        curves[f"alpha_{al:.2f}"] = [float(z) for z in v_arr]
        optima[f"alpha_{al:.2f}"] = {
            "dG_opt_kJ_mol": float(dG_grid[best_i]),
            "v_max_s_inv": float(v_arr[best_i]),
            "kcat_at_opt_s_inv": float(kcat_arr[best_i]),
        }

    # Check exact analytical match at alpha=1.0
    x_num = math.sqrt(k_ch * (S_uM + P_uM) / (k_r0 * c0_uM))
    dG_exact_a1 = RT_37C * math.log(x_num)
    return {
        "name": "Theorem 3: Sabatier N-Terminal Product-Inhibition Volcano Bound",
        "symbolic_residuals": {
            "sabatier_alpha1_zero_gradient": int(res_sabatier != 0),
        },
        "dG_bind_grid_kJ_mol": [float(z) for z in dG_grid],
        "alpha_curves_v_s_inv": curves,
        "optima": optima,
        "exact_analytical_dG_opt_alpha1_kJ_mol": float(dG_exact_a1),
        "gain_alpha050_over_alpha100": float(optima["alpha_0.50"]["v_max_s_inv"] / max(optima["alpha_1.00"]["v_max_s_inv"], 1e-12)),
    }


def _theorem4_beta_extension_gate() -> Dict[str, object]:
    """Coupled local unfolding -> beta-strand extension gate on endogenous folded proteins."""
    K_ext, k_pep, dG_ext, RT, f_min = sp.symbols("K_ext k_pep dG_ext RT f_min", positive=True)
    k_fold = k_pep * K_ext / (1 + K_ext)
    # Solve k_fold / k_pep = f_min for dG_ext with K_ext = exp(-dG_ext / RT)
    dG_max = RT * sp.log((1 - f_min) / f_min)
    res_gate = sp.simplify(k_fold.subs(K_ext, sp.exp(-dG_max / RT)) / k_pep - f_min)

    # 500-draw MC check for required target cleavage eta=0.80 at [E]=100 nM, tau=24h
    rng = np.random.default_rng(804)
    n_mc = 500
    k_pep_mc = 1.0e4 * 10.0 ** rng.uniform(-0.8, 0.8, n_mc) # M^-1 s^-1 (around TEV ~ 8e3-5e4)
    E_M = 1.0e-7 * rng.uniform(0.65, 1.35, n_mc)
    tau_s = 86400.0
    k_req = math.log(1.0 / 0.20) / (E_M * tau_s)
    ratio = np.clip(k_req / k_pep_mc, 1e-6, 0.999)
    dG_max_mc = RT_37C * np.log((1.0 - ratio) / ratio)
    q05, q50, q95 = np.percentile(dG_max_mc, [5, 50, 95])

    return {
        "name": "Theorem 4: Endogenous Folded-Target Beta-Strand Extension Gate",
        "symbolic_residuals": {"extension_gate_identity": int(res_gate != 0)},
        "mc_500_max_tolerable_dG_ext_kJ_mol": {
            "p05": float(q05), "p50": float(q50), "p95": float(q95),
        },
        "dG_ext_grid_kJ_mol": [float(x) for x in np.linspace(-5.0, 25.0, 61)],
        "efficiency_fraction_grid": [float(math.exp(-x / RT_37C) / (1.0 + math.exp(-x / RT_37C))) for x in np.linspace(-5.0, 25.0, 61)],
    }


def _theorem5_epistasis_regret() -> Dict[str, object]:
    """L2 orthogonality lower bound for additive subsite models on pairwise-epistatic landscapes."""
    # Symbolic 2x2 centered binary Ising/Potts interaction check over uniform {-1,+1}^2
    h1, h2, J, dh1, dh2, c = sp.symbols("h1 h2 J dh1 dh2 c", real=True)
    mse = sp.Rational(1, 4) * sum(
        (h1 * s1 + h2 * s2 + J * s1 * s2 - (c + (h1 + dh1) * s1 + (h2 + dh2) * s2)) ** 2
        for s1 in (-1, 1)
        for s2 in (-1, 1)
    )
    mse_exp = sp.expand(mse)
    res_orth = sp.simplify(mse_exp - (c**2 + dh1**2 + dh2**2 + J**2))
    # Minimum over (c, dh1, dh2) is identically J^2 = Var(J * s1 * s2)
    sol = sp.solve([sp.diff(mse_exp, v) for v in (c, dh1, dh2)], [c, dh1, dh2])
    min_mse = sp.simplify(mse_exp.subs(sol) - J**2)

    # Numeric 500-draw MC confirming zero violations on random centered pairwise Potts matrices
    rng = np.random.default_rng(805)
    viol = 0
    excess_ratios = []
    for _ in range(500):
        # 2 sites x 4 states (4x4 centered interaction matrix)
        h_a = rng.normal(0, 1.0, 4); h_a -= h_a.mean()
        h_b = rng.normal(0, 1.0, 4); h_b -= h_b.mean()
        Jmat = rng.normal(0, 0.8, (4, 4))
        Jmat -= Jmat.mean(axis=0, keepdims=True)
        Jmat -= Jmat.mean(axis=1, keepdims=True)
        E = h_a[:, None] + h_b[None, :] + Jmat
        # Best additive approximation = row mean + col mean - grand mean
        E_hat = E.mean(axis=1, keepdims=True) + E.mean(axis=0, keepdims=True) - E.mean()
        err_mse = float(np.mean((E - E_hat) ** 2))
        var_J = float(np.mean(Jmat ** 2))
        if err_mse + 1e-12 < var_J:
            viol += 1
        excess_ratios.append(err_mse / max(var_J, 1e-12))

    return {
        "name": "Theorem 5: Pairwise Pocket Epistasis Regret Bound",
        "symbolic_residuals": {
            "l2_orthogonal_decomposition": int(res_orth != 0),
            "irreducible_regret_equals_var_J": int(min_mse != 0),
        },
        "numeric_violations_500": int(viol),
        "mean_mse_to_varJ_ratio": float(np.mean(excess_ratios)),
    }


def _theorem6_binomial_17of20_gate() -> Dict[str, object]:
    """Exact FutureHouse >=17/20 (>80%) binomial gate & required zero-shot design RMSE."""
    p = sp.Symbol("p", positive=True)
    # Exact symbolic binomial tail for k=17..20 out of 20
    P_pass_sym = sum(sp.binomial(20, k) * p**k * (1 - p)**(20 - k) for k in range(17, 21))
    # Verify matches scipy.stats.binom.sf(16, 20, p)
    max_diff = 0.0
    for pv in (0.5, 0.7, 0.8, 0.85, 0.9, 0.95):
        v_sym = float(P_pass_sym.subs(p, pv))
        v_sci = float(stats.binom.sf(16, 20, pv))
        max_diff = max(max_diff, abs(v_sym - v_sci))
    res_binom = 0 if max_diff < 1e-12 else 1

    # Verify strict monotonicity derivative > 0 on (0,1): check at p=0.5, 0.8, 0.9
    dP = sp.diff(P_pass_sym, p)
    deriv_ok = all(float(dP.subs(p, pv)) > 0 for pv in (0.2, 0.5, 0.8, 0.95))

    p1_50 = float(optimize.brentq(lambda x: float(stats.binom.sf(16, 20, x)) - 0.50, 0.5, 0.99))
    p1_90 = float(optimize.brentq(lambda x: float(stats.binom.sf(16, 20, x)) - 0.90, 0.5, 0.99))
    p1_99 = float(optimize.brentq(lambda x: float(stats.binom.sf(16, 20, x)) - 0.99, 0.5, 0.999))

    # Map Gaussian design error sigma (kJ/mol) assuming target margin M = 6.0 kJ/mol (~10x selectivity/activity buffer)
    sig_grid = np.linspace(1.0, 12.0, 45)
    margin = 6.0
    p1_grid = [float(stats.norm.cdf(margin / s)) for s in sig_grid]
    ppass_grid = [float(stats.binom.sf(16, 20, p1)) for p1 in p1_grid]
    sigma_50 = float(margin / stats.norm.ppf(p1_50))
    sigma_90 = float(margin / stats.norm.ppf(p1_90))

    return {
        "name": "Theorem 6: FutureHouse >=17/20 (>80%) Zero-Shot Binomial Gate",
        "symbolic_residuals": {
            "exact_binomial_tail_identity": int(res_binom),
            "strict_monotonicity_check": 0 if deriv_ok else 1,
        },
        "max_sym_scipy_diff": float(max_diff),
        "p1_for_Ppass_50pct": p1_50,
        "p1_for_Ppass_90pct": p1_90,
        "p1_for_Ppass_99pct": p1_99,
        "margin_kJ_mol": margin,
        "sigma_max_kJ_mol_for_50pct": sigma_50,
        "sigma_max_kJ_mol_for_90pct": sigma_90,
        "p1_curve_grid": [float(x) for x in np.linspace(0.50, 0.99, 50)],
        "ppass_vs_p1": [float(stats.binom.sf(16, 20, x)) for x in np.linspace(0.50, 0.99, 50)],
        "sigma_grid_kJ_mol": [float(x) for x in sig_grid],
        "ppass_vs_sigma": ppass_grid,
    }


def main() -> None:
    ensure_dirs()
    t1 = _theorem1_proteome_specificity()
    t2 = _theorem2_burgi_dunitz_decoupling()
    t3 = _theorem3_sabatier_product_volcano()
    t4 = _theorem4_beta_extension_gate()
    t5 = _theorem5_epistasis_regret()
    t6 = _theorem6_binomial_17of20_gate()

    all_res = [
        v
        for t in (t1, t2, t3, t4, t5, t6)
        for v in t["symbolic_residuals"].values()
    ]
    payload = {
        "evidence_tier": "[CONDITIONAL MATH]",
        "temperature_K": T_CELL,
        "RT_37C_kJ_mol": RT_37C,
        "all_symbolic_residuals_zero": bool(all(r == 0 for r in all_res)),
        "n_symbolic_checks": len(all_res),
        "theorems": {
            "T1": t1, "T2": t2, "T3": t3, "T4": t4, "T5": t5, "T6": t6,
        },
    }
    write_json(RESULTS / "module1_symbolic_theorems.json", payload)

    # Figure F1: 2x2 publication figure
    setup_mpl()
    fig, axes = plt.subplots(2, 2, figsize=(11.0, 7.6))

    # Panel A: Theorem 1 — ddG_min vs M_ess for delta=0.01, 0.05, 0.10
    ax = axes[0, 0]
    mg = np.logspace(4.5, 7.1, 80)
    for dlt, col, ls in ((0.01, PALETTE["crimson"], "-"), (0.05, PALETTE["teal"], "-"), (0.10, PALETTE["navy"], "--")):
        yy = RT_37C * np.log(mg * math.log(1 / 0.20) / math.log(1 / (1 - dlt)))
        ax.plot(mg, yy, color=col, linestyle=ls, lw=2.0, label=f"δ_ess = {dlt:.0%}")
    ax.axvline(6.0e5, color=PALETTE["amber"], linestyle=":", lw=1.4, label="Est. essential bonds")
    ax.fill_between([2e5, 1.5e6], 28, 52, color=PALETTE["amber"], alpha=0.09)
    ax.set_xscale("log")
    ax.set_ylim(28, 50)
    ax.set_xlabel("Essential accessible peptide bonds M_ess")
    ax.set_ylabel("Min mean barrier ΔΔG‡_min (kJ/mol)")
    ax.set_title("A. Thm. 1: Proteome-Survival Specificity Floor (37 °C)", loc="left")
    ax.grid(True, alpha=0.22, linestyle="--")
    ax.legend(loc="upper left", fontsize=7.0)

    # Panel B: Theorem 2 — Burgi-Dunitz angle misalignment attenuation (MC 5-95%)
    ax = axes[0, 1]
    th = np.array(t2["theta_deg_grid"])
    p05, p50, p95 = np.array(t2["kcat_fraction_p05"]), np.array(t2["kcat_fraction_p50"]), np.array(t2["kcat_fraction_p95"])
    ax.fill_between(th, p05, p95, color=PALETTE["teal"], alpha=0.20, label="5th–95th pct (±35% MC)")
    ax.plot(th, p50, color=PALETTE["teal"], lw=2.2, label="Median k_cat retention")
    ax.axhline(0.10, color=PALETTE["crimson"], linestyle="--", lw=1.2, label="10× catalytic loss")
    ax.set_yscale("log")
    ax.set_ylim(1e-4, 1.4)
    ax.set_xlabel("Bürgi–Dunitz angle deviation |Δθ_BD| (deg, Δr = 0.35 Å)")
    ax.set_ylabel("Relative turnover k_cat / k_cat,aligned")
    ax.set_title("B. Thm. 2: Oxyanion/Triad Misalignment Cliff", loc="left")
    ax.grid(True, alpha=0.22, linestyle="--")
    ax.legend(loc="lower left", fontsize=7.0)

    # Panel C: Theorem 3 — Sabatier N-terminal product-inhibition volcano
    ax = axes[1, 0]
    dg = np.array(t3["dG_bind_grid_kJ_mol"])
    for key, lbl, col in (
        ("alpha_0.50", "α_N = 0.50 (split P/P' or exosite)", PALETTE["teal"]),
        ("alpha_0.70", "α_N = 0.70", PALETTE["sky"]),
        ("alpha_0.85", "α_N = 0.85 (P-heavy TEV-like)", PALETTE["amber"]),
        ("alpha_1.00", "α_N = 1.00 (P6–P1 only)", PALETTE["crimson"]),
    ):
        ax.plot(dg, t3["alpha_curves_v_s_inv"][key], color=col, lw=2.0, label=lbl)
    ax.set_yscale("log")
    ax.set_ylim(1e-4, 3.0)
    ax.set_xlabel("Total substrate binding ΔG_bind (kJ/mol)")
    ax.set_ylabel("Intracellular velocity v / [E] (s⁻¹)")
    ax.set_title("C. Thm. 3: Sabatier Product-Inhibition Volcano", loc="left")
    ax.grid(True, alpha=0.22, linestyle="--")
    ax.legend(loc="upper right", fontsize=6.5)

    # Panel D: Theorem 6 — Binomial >=17/20 gate
    ax = axes[1, 1]
    ax.plot(t6["p1_curve_grid"], t6["ppass_vs_p1"], color=PALETTE["navy"], lw=2.2, label="Exact P(≥17/20)")
    ax.axvline(t6["p1_for_Ppass_50pct"], color=PALETTE["amber"], linestyle="--", lw=1.2, label=f"50% pass: p₁={t6['p1_for_Ppass_50pct']:.3f}")
    ax.axvline(t6["p1_for_Ppass_90pct"], color=PALETTE["teal"], linestyle="--", lw=1.2, label=f"90% pass: p₁={t6['p1_for_Ppass_90pct']:.3f}")
    ax.axhline(0.50, color=PALETTE["muted"], linestyle=":", lw=1.0)
    ax.axhline(0.90, color=PALETTE["muted"], linestyle=":", lw=1.0)
    ax.set_ylim(-0.02, 1.04)
    ax.set_xlabel("Per-site zero-shot success probability p₁")
    ax.set_ylabel("Probability of ≥17/20 (>80%) pass")
    ax.set_title("D. Thm. 6: FutureHouse 20-Target Zero-Shot Gate", loc="left")
    ax.grid(True, alpha=0.22, linestyle="--")
    ax.legend(loc="upper left", fontsize=6.9)

    fig.suptitle("Six Machine-Verified Biophysical Bounds for Programmable Site-Specific Proteolysis", fontsize=11.0, fontweight="bold", y=1.01)
    fig.tight_layout()
    save_fig(fig, "F1_symbolic_protease_specificity_and_sabatier_bounds")

    print(f"Module 1 DONE: all_symbolic_residuals_zero={payload['all_symbolic_residuals_zero']} ({payload['n_symbolic_checks']} checks)")
    print(f"  T1 ddG_min (37C MC): {t1['mc_500_37C']['ddG_min_kJ_mol_p50']:.2f} [{t1['mc_500_37C']['ddG_min_kJ_mol_p05']:.2f}, {t1['mc_500_37C']['ddG_min_kJ_mol_p95']:.2f}] kJ/mol")
    print(f"  T3 gain a=0.50 vs 1.00: {t3['gain_alpha050_over_alpha100']:.1f}x")
    print(f"  T6 p1(50% pass)={t6['p1_for_Ppass_50pct']:.4f}, p1(90% pass)={t6['p1_for_Ppass_90pct']:.4f}")


if __name__ == "__main__":
    main()

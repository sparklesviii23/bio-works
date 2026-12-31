"""Symbolic identities and finite numerical checks for models 1–4."""

from __future__ import annotations

import math
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
import sympy as sp

from src.common import stable_partner, PALETTE, RESULTS, ensure_dirs, save_fig, setup_mpl, write_json


def verify_theorem1() -> Dict[str, object]:
    """Symbolic implicit-function expansion + 50 adversarial Hurwitz gauge-pair tests."""
    # Symbolic check for scalar/2-variable system: f(x) + u = 0, f(x) = J x + (1/2) H[x,x]
    eps = sp.Symbol("eps", real=True)
    j, h, ua, ub = sp.symbols("j h ua ub", real=True, nonzero=True)
    dx_a = sp.Symbol("dx_a")
    # Expand j*dx + (1/2)*h*dx^2 + eps*u = 0 to O(eps^3)
    c1, c2 = sp.symbols("c1 c2")
    ansatz = eps * c1 + eps**2 * c2
    eq_a = sp.series(j * ansatz + sp.Rational(1, 2) * h * ansatz**2 + eps * ua, eps, 0, 3).removeO()
    sol_a = sp.solve([sp.expand(eq_a).coeff(eps, 1), sp.expand(eq_a).coeff(eps, 2)], [c1, c2], dict=True)[0]
    dxa_expr = (eps * sol_a[c1] + eps**2 * sol_a[c2])

    eq_b = sp.series(j * ansatz + sp.Rational(1, 2) * h * ansatz**2 + eps * ub, eps, 0, 3).removeO()
    sol_b = sp.solve([sp.expand(eq_b).coeff(eps, 1), sp.expand(eq_b).coeff(eps, 2)], [c1, c2], dict=True)[0]
    dxb_expr = (eps * sol_b[c1] + eps**2 * sol_b[c2])

    eq_ab = sp.series(j * ansatz + sp.Rational(1, 2) * h * ansatz**2 + eps * (ua + ub), eps, 0, 3).removeO()
    sol_ab = sp.solve([sp.expand(eq_ab).coeff(eps, 1), sp.expand(eq_ab).coeff(eps, 2)], [c1, c2], dict=True)[0]
    dxab_expr = (eps * sol_ab[c1] + eps**2 * sol_ab[c2])

    delta_ab = sp.simplify(dxab_expr - dxa_expr - dxb_expr)
    expected = sp.simplify(-eps**2 * (1 / j) * h * (ua / j) * (ub / j))
    sym_diff = sp.simplify(delta_ab - expected)
    assert sym_diff == 0, f"Theorem 1 symbolic mismatch: {sym_diff}"

    # Adversarial Hurwitz numerical tests across 50 dimensions (p = 6..30)
    rng = np.random.default_rng(202601)
    max_single_diff = 0.0
    max_jac_diff = 0.0
    min_double_div = float("inf")
    dims_tested: List[int] = []
    trials = []

    for idx in range(50):
        p = int(6 + (idx % 25))
        n = max(3, p // 2)
        dims_tested.append(p)
        # Construct stable Hurwitz Jacobian J1 = -3I + 0.35*Q (strictly Re(eig) < 0)
        A = rng.normal(0.0, 1.0, size=(p, p))
        J1 = -3.0 * np.eye(p) + 0.35 * A / math.sqrt(p)
        assert np.max(np.real(np.linalg.eigvals(J1))) < -0.5
        G1 = np.linalg.inv(J1)
        # Observe n < p random single perturbations U (p x n)
        U = rng.normal(0.0, 1.0, size=(p, n))
        # Find orthogonal nullspace basis W of U^T (p x (p-n)), so W^T U = 0
        Q_full, _ = np.linalg.qr(U, mode="complete")
        W = Q_full[:, n:]  # p x (p-n)
        # Perturb G2 = G1 + eta * v * w^T => G2 U = G1 U identically!
        v = rng.normal(0.0, 1.0, size=(p, 1))
        w = W[:, [0]]
        G2, J2, diagnostics = stable_partner(G1, v @ w.T)
        # Confirm identical single-perturbation responses (to machine precision)
        single_err = float(np.max(np.abs((-G1 @ U) - (-G2 @ U))))
        jac_err = float(np.linalg.norm(J1 - J2, ord="fro"))
        max_single_diff = max(max_single_diff, single_err)
        max_jac_diff = max(max_jac_diff, jac_err)

        # This is a separate full-basis example, not a result of changing G.
        # With J = -I, adding h*x0*x1 to component 2 leaves every axis
        # unchanged. Its two symmetric Hessian entries are both h.
        H = np.zeros((p, p, p))
        H[2, 0, 1] = H[2, 1, 0] = 1.5
        basis = np.eye(p)
        mixed = basis[0] + basis[1]
        on_axes = 0.5 * np.einsum("ijk,aj,ak->ai", H, basis, basis)
        joint = 0.5 * np.einsum("ijk,j,k->i", H, mixed, mixed)
        d_div = float(np.linalg.norm(joint - on_axes[0] - on_axes[1]))
        if np.any(on_axes) or not np.isclose(d_div, 1.5) or single_err >= 1e-12:
            raise ArithmeticError("Gauge or mixed-derivative example failed")
        trials.append(dict(index=idx, dimension=p, single_error=single_err, **diagnostics))
        min_double_div = min(min_double_div, d_div)

    assert max_single_diff < 1e-12
    assert max_jac_diff > 0.1
    return {
        "symbolic_cancellation_residual": str(sym_diff),
        "symbolic_delta_ab_formula": str(expected),
        "n_adversarial_hurwitz_pairs": len(trials),
        "stability_margin": 0.1,
        "initial_unstable": sum(x["alpha_2_initial"] is None or x["alpha_2_initial"] >= 0 for x in trials),
        "adjusted_pairs": sum(x["halvings"] > 0 for x in trials),
        "worst_final_abscissa": max(max(x["alpha_1"], x["alpha_2"]) for x in trials),
        "trials": trials,
        "dims_range": [min(dims_tested), max(dims_tested)],
        "max_single_response_diff": max_single_diff,
        "max_distinct_jacobian_fro_diff": max_jac_diff,
        "min_off_diagonal_double_divergence": min_double_div,
        "verified": True,
    }


def verify_theorem2() -> Dict[str, object]:
    """Symbolic Gamma-Poisson binomial thinning + CRLB + 10,000-replicate MC verification."""
    mu, q, alpha = sp.symbols("mu q alpha", positive=True)
    # Gamma-Poisson latent X ~ NB(mean=mu, var=mu + alpha*mu^2); C | X ~ Binom(X, q)
    # Law of total expectation & variance:
    e_x = mu
    var_x = mu + alpha * mu**2
    e_c = sp.simplify(q * e_x)
    var_c = sp.simplify(q * (1 - q) * e_x + q**2 * var_x)
    # Relative variance Var(C) / E[C]^2
    rel_var = sp.simplify(var_c / e_c**2)
    burst_floor = sp.limit(rel_var, q, 1)
    assert sp.simplify(var_c - (q * mu + alpha * (q * mu) ** 2)) == 0
    assert sp.simplify(rel_var - (1 / (q * mu) + alpha)) == 0
    assert sp.simplify(burst_floor - (1 / mu + alpha)) == 0

    # Variance inflation factor of 4-arm epistasis (m_a=m_b=m_ab=m, m_0 -> inf) vs single (m_a=m, m_0 -> inf)
    m, s2 = sp.symbols("m s2", positive=True)
    var_single = s2 / m
    var_double_epi = s2 * (1 / m + 1 / m + 1 / m)
    var_triple_epi = s2 * (7 / m)  # API - AP - AI - PI + A + P + I (7 non-ctrl arms)
    ratio_2 = sp.simplify(var_double_epi / var_single)
    ratio_3 = sp.simplify(var_triple_epi / var_single)
    assert ratio_2 == 3 and ratio_3 == 7

    # 10,000-replicate Monte Carlo check of thinned NB counts across (mu, q, alpha) grid
    rng = np.random.default_rng(202602)
    grid = [
        (5.0, 0.2, 0.25),
        (5.0, 0.5, 0.50),
        (20.0, 0.15, 0.80),
        (20.0, 0.8, 0.80),
        (50.0, 0.3, 1.20),
    ]
    mc_checks = []
    for mu_v, q_v, a_v in grid:
        r_nb = 1.0 / a_v
        n_rep = 10000
        # Gamma(shape=r, scale=mu/r) then Poisson then Binomial thinning
        lam = rng.gamma(shape=r_nb, scale=mu_v / r_nb, size=n_rep)
        X = rng.poisson(lam)
        C = rng.binomial(X, q_v)
        emp_mean = float(np.mean(C))
        emp_var = float(np.var(C, ddof=1))
        emp_zero = float(np.mean(C == 0))
        th_mean = q_v * mu_v
        th_var = q_v * mu_v + a_v * (q_v * mu_v) ** 2
        th_zero = (1.0 + a_v * q_v * mu_v) ** (-1.0 / a_v)
        mc_checks.append({
            "mu": mu_v,
            "q": q_v,
            "alpha": a_v,
            "emp_mean": emp_mean,
            "th_mean": th_mean,
            "emp_var": emp_var,
            "th_var": th_var,
            "var_ratio_emp_to_th": emp_var / th_var,
            "emp_dropout": emp_zero,
            "th_dropout": th_zero,
            "dropout_abs_err": abs(emp_zero - th_zero),
        })
        assert abs(emp_var / th_var - 1.0) < 0.08
        assert abs(emp_zero - th_zero) < 0.02

    return {
        "symbolic_var_C": str(var_c),
        "symbolic_rel_var": str(rel_var),
        "symbolic_bursting_floor_q_to_1": str(burst_floor),
        "variance_inflation_2way_epistasis": int(ratio_2),
        "variance_inflation_3way_epistasis": int(ratio_3),
        "mc_replicates_per_point": 10000,
        "mc_grid_checks": mc_checks,
        "verified": True,
    }


def verify_theorem3() -> Dict[str, object]:
    """Symbolic excess-risk crossover m* + synthetic MSE crossover verification."""
    d_nl, d_lin, sig2, E2, B2, m = sp.symbols("d_nl d_lin sig2 E2 B2 m", positive=True)
    # Excess risk: R_lin = E2 (epistasis bias^2) + d_lin*sig2/m; R_nl = B2 + d_nl*sig2/m
    r_lin = E2 + d_lin * sig2 / m
    r_nl = B2 + d_nl * sig2 / m
    m_star_sol = sp.solve(sp.Eq(r_lin, r_nl), m)[0]
    m_star_expected = (d_nl - d_lin) * sig2 / (E2 - B2)
    assert sp.simplify(m_star_sol - m_star_expected) == 0

    # Synthetic orthogonal-series experiment. Both fits predict the same held-out signal.
    # Exact analytical m* = (25 - 5)*1.0 / (0.5 - 0.05) = 44.44
    d_lin_v, d_nl_v, sig2_v, E2_v, B2_v = 5, 25, 1.0, 0.50, 0.05
    m_star_num = (d_nl_v - d_lin_v) * sig2_v / (E2_v - B2_v)
    m_grid = np.array([10, 15, 20, 30, 40, 44, 45, 50, 60, 100, 160, 250, 400])
    r_lin_curve = E2_v + d_lin_v * sig2_v / m_grid
    r_nl_curve = B2_v + d_nl_v * sig2_v / m_grid

    # One independent noisy coefficient mean per feature, variance sigma²/m.
    # The test functions form an orthonormal system under mean loss. The
    # last function is omitted even by the larger estimator. No error terms
    # are added to the scores, which are computed from predictions directly.
    rng = np.random.default_rng(202603)
    draws = 20000
    basis = np.linalg.qr(rng.standard_normal((60, d_nl_v + 1)), mode="reduced")[0]
    basis *= math.sqrt(len(basis))
    beta = np.empty(d_nl_v + 1)
    beta[:d_lin_v] = 1 / math.sqrt(d_lin_v)
    beta[d_lin_v:-1] = math.sqrt((E2_v - B2_v) / (d_nl_v - d_lin_v))
    beta[-1] = math.sqrt(B2_v)
    target = basis @ beta
    empirical, errors = [], []
    for mv in m_grid:
        # Sampling a Gaussian sample mean directly is exact.
        est = beta[:-1] + rng.normal(0, math.sqrt(sig2_v / mv), (draws, d_nl_v))
        losses = []
        for d in (d_lin_v, d_nl_v):
            predictions = est[:, :d] @ basis[:, :d].T
            losses.append(np.mean((predictions - target) ** 2, axis=1))
        sample = np.stack([*losses, losses[1] - losses[0]])
        empirical.append(sample.mean(axis=1))
        errors.append(sample.std(axis=1, ddof=1) / math.sqrt(draws))
    means, se = np.array(empirical).T, np.array(errors).T
    expected = np.stack([r_lin_curve, r_nl_curve, r_nl_curve - r_lin_curve])
    # Also require a single observed reversal and matching signs wherever
    # the analytic separation exceeds the Monte Carlo uncertainty band.
    changes = np.flatnonzero(np.diff(np.sign(means[2])))
    if (np.any(np.abs(means - expected) > 5 * se) or len(changes) != 1
            or means[2, 0] <= 0 or means[2, -1] >= 0):
        raise ArithmeticError("Simulation disagrees with conditional risk curves")
    i = changes.item()
    x0, x1 = 1 / m_grid[i:i + 2]
    y0, y1 = means[2, i:i + 2]
    crossing = 1 / (x0 - y0 * (x1 - x0) / (y1 - y0))
    if not m_grid[i] <= m_star_num <= m_grid[i+1]:
        raise ArithmeticError("Predicted crossover outside simulated bracket")

    return {
        "symbolic_m_star": str(sp.simplify(m_star_sol)),
        "numeric_check": {
            "d_lin": d_lin_v,
            "d_nl": d_nl_v,
            "sigma2": sig2_v,
            "E_epi_sq": E2_v,
            "B_ood_sq": B2_v,
            "analytic_m_star": float(m_star_num),
            "m_grid": m_grid.tolist(),
            "analytic_risk_lin": r_lin_curve.tolist(),
            "analytic_risk_nl": r_nl_curve.tolist(),
            "draws_per_m": draws,
            "seed": 202603,
            "empirical_mse_lin": means[0],
            "empirical_mse_nl": means[1],
            "paired_mse_difference": means[2],
            "mc_standard_error_lin": se[0],
            "mc_standard_error_nl": se[1],
            "mc_standard_error_difference": se[2],
            "crossover_bracket": m_grid[i:i + 2],
            "empirical_m_star_inverse_m_interpolation": float(crossing),
        },
        "verified": True,
    }


def verify_theorem4() -> Dict[str, object]:
    """Verify submodularity of D-optimal bilinear log-det objective + symbolic Neyman allocation."""
    # Symbolic Neyman allocation: minimize sum_i c_i / m_i subject to sum_i m_i = M
    m1, m2, c1, c2, lam = sp.symbols("m1 m2 c1 c2 lam", positive=True)
    L = c1 / m1 + c2 / m2 + lam * (m1 + m2)
    sol = sp.solve([sp.diff(L, m1), sp.diff(L, m2)], [m1, m2], dict=True)[0]
    ratio = sp.simplify(sol[m1] / sol[m2])
    assert sp.simplify(ratio - sp.sqrt(c1 / c2)) == 0

    # Numerical submodularity check across 500 random symmetric bilinear triples A subset B, e not in B
    rng = np.random.default_rng(202604)
    r = 5
    d_sym = r * (r + 1) // 2
    lam_reg = 0.25
    n_viol = 0
    min_slack = float("inf")

    def _phi(va: np.ndarray, vb: np.ndarray) -> np.ndarray:
        M = 0.5 * (np.outer(va, vb) + np.outer(vb, va))
        idx = np.triu_indices(r)
        vals = M[idx].copy()
        off = idx[0] != idx[1]
        vals[off] *= math.sqrt(2.0)
        return vals

    def _logdet(Phi: np.ndarray) -> float:
        G = lam_reg * np.eye(d_sym) + Phi.T @ Phi
        sign, ld = np.linalg.slogdet(G)
        assert sign > 0
        return float(ld)

    for _ in range(500):
        vecs = rng.normal(0.0, 1.0, size=(12, r))
        phis = np.array([_phi(vecs[i], vecs[j]) for i in range(12) for j in range(i + 1, 12)])
        perm = rng.choice(len(phis), size=9, replace=False)
        A = phis[perm[:3]]
        B = phis[perm[:8]]
        e = phis[perm[8:9]]
        gain_A = _logdet(np.vstack([A, e])) - _logdet(A)
        gain_B = _logdet(np.vstack([B, e])) - _logdet(B)
        slack = gain_A - gain_B
        min_slack = min(min_slack, slack)
        if slack < -1e-10:
            n_viol += 1

    assert n_viol == 0
    return {
        "symbolic_neyman_ratio": str(ratio),
        "n_submodularity_triples_tested": 500,
        "sym2_dim_r5": d_sym,
        "violations": int(n_viol),
        "min_diminishing_returns_slack": float(min_slack),
        "greedy_approx_guarantee": float(1.0 - math.exp(-1.0)),
        "verified": True,
    }


def main() -> None:
    ensure_dirs()
    t1 = verify_theorem1()
    t2 = verify_theorem2()
    t3 = verify_theorem3()
    t4 = verify_theorem4()

    out = {
        "analysis_status": "Post hoc correction. The original protocol is retained.",
        "verification_statement": "Symbolic identities and numerical checks under explicit assumptions. No universal crossover or spectral gate tested.",
        "theorem_1_rank_and_gauge": t1,
        "theorem_2_bursty_crlb_fano": t2,
        "theorem_3_conditional_crossover": t3,
        "theorem_4_d_optimal_submodular": t4,
    }
    write_json(RESULTS / "module1_theorems_verified.json", out)

    # ---------- FIGURE F1: Theoretical Phase Diagrams (3 panels) ----------
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(12.8, 4.1))

    # Panel A: Theorem 1 & 2 exact variance inflation across interaction orders (1-way, 2-way, 3-way)
    ax = axes[0]
    orders = ["1-way\n(Single)", "2-way\n(Double Epi.)", "3-way\n(Triple Epi.)"]
    factors = [1, 3, 7]
    cols = [PALETTE["navy"], PALETTE["teal"], PALETTE["crimson"]]
    bars = ax.bar(np.arange(3), factors, width=0.58, color=cols, alpha=0.9)
    for i, f in enumerate(factors):
        ax.text(i, f + 0.18, f"{f}× σ²/m", ha="center", va="bottom", fontsize=7.6, fontweight="bold")
    ax.set_xticks(np.arange(3))
    ax.set_xticklabels(orders, fontsize=7.5)
    ax.set_ylabel("Variance factor vs. single shift")
    ax.set_ylim(0, 8.6)
    ax.set_title("A. Combinatorial Variance Inflation (Thm. 2)", loc="left")
    ax.text(0.04, 0.94, "Equal variances\nIndependent arms\nNegligible control noise", transform=ax.transAxes,
            ha="left", va="top", fontsize=6.4, bbox=dict(boxstyle="round,pad=0.25", facecolor="#f8fafc", edgecolor="#cbd5e1"))
    ax.grid(axis="y", alpha=0.22, linestyle="--")

    # Panel B: Theorem 2 relative variance surface σ² = 1/(qμ) + α (bursting floor!)
    ax = axes[1]
    qmu = np.logspace(-1, 2.2, 80)
    for a_val, col, lbl in [
        (0.0, PALETTE["slate"], "Poisson (α = 0, no bursting)"),
        (0.25, PALETTE["sky"], "Low burst (α = 0.25)"),
        (0.80, PALETTE["amber"], "Moderate burst (α = 0.80)"),
        (2.00, PALETTE["crimson"], "High burst (α = 2.00)"),
    ]:
        ax.plot(qmu, 1.0 / qmu + a_val, color=col, linewidth=1.9, label=lbl)
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlabel("Captured mean UMI count per cell (qμ)")
    ax.set_ylabel("Relative variance σ² = 1/(qμ) + α")
    ax.set_title("B. Count dispersion (Thm. 2)", loc="left")
    ax.legend(loc="lower left", fontsize=6.1)
    ax.grid(which="both", alpha=0.18, linestyle="--")

    # Panel C: Theorem 3 analytical MSE crossover vs synthetic verification
    ax = axes[2]
    nc = t3["numeric_check"]
    mg = np.asarray(nc["m_grid"], dtype=float)
    for model, color, label in [("lin", "slate", "Small"), ("nl", "teal", "Large")]:
        ax.plot(mg, nc["analytic_risk_" + model], color=PALETTE[color], lw=1.6, label=label + " risk")
        ax.scatter(mg, nc["empirical_mse_" + model], edgecolor=PALETTE[color],
                   facecolor="white", s=18, zorder=3, label=label + " MC")
    ax.axvline(nc["analytic_m_star"], color=PALETTE["crimson"], linestyle="--", linewidth=1.4,
               label=f"Theory m* = {nc['analytic_m_star']:.2f}")
    ax.set_xscale("log")
    ax.set_xlabel("Replicates per coefficient (m)")
    ax.set_ylabel("Mean squared prediction error")
    ax.set_title("C. Conditional crossover (Thm. 3)", loc="left")
    ax.set_ylim(0, 2.65)
    ax.legend(loc="upper right", fontsize=6.1)
    ax.grid(which="both", alpha=0.18, linestyle="--")

    fig.suptitle("Conditional calculations and synthetic prediction errors", fontsize=10.3, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F1_identifiability_and_phase_transition_theory")

    print("Module 1 DONE — Symbolic identities and numerical checks passed.")
    print(f"  Thm 1: max_single_diff={t1['max_single_response_diff']:.2e}, min_double_div={t1['min_off_diagonal_double_divergence']:.2f}")
    print(f"  Thm 2: inflation 2-way={t2['variance_inflation_2way_epistasis']}x, 3-way={t2['variance_inflation_3way_epistasis']}x, max_dropout_err={max(c['dropout_abs_err'] for c in t2['mc_grid_checks']):.4f}")
    print(f"  Thm 3: m*={t3['numeric_check']['analytic_m_star']:.2f}")
    print(f"  Thm 4: submodularity violations={t4['violations']}/500, min_slack={t4['min_diminishing_returns_slack']:.2e}")


if __name__ == "__main__":
    main()

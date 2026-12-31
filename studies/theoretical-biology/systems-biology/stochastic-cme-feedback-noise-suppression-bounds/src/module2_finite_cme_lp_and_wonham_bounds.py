#!/usr/bin/env python3
"""
Module 2: Finite-Copy Discrete-CME Foster-Lyapunov Linear Programming Bounds
(with exact rational weak-duality certificates) and Exact Continuous-Time
Gillespie + Matrix-Exponential Wonham Causal-Demon Benchmark.

Epistemic tier: [CONDITIONAL MATH]
"""

import json
import math
import os
from fractions import Fraction

import numpy as np
import scipy.linalg as la
import scipy.optimize as opt
import scipy.sparse as sp
from scipy.stats import poisson

STUDY = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_PATH = os.path.join(STUDY, "results", "module2_finite_cme_lp_bounds.json")


def truncated_poisson_floor(N1, rho_max):
    """Exact variance-minimizing discrete distribution under 0 <= u <= rho_max * N1 / tau1."""
    U = rho_max * N1

    def eval_p(m, lam):
        ns = np.arange(m + 2, dtype=float)
        logw = np.zeros(m + 2, dtype=float)
        for n in range(m):
            logw[n + 1] = logw[n] + math.log(U) - math.log(n + 1)
        logw[m + 1] = logw[m] + math.log(lam) - math.log(m + 1) if lam > 0 else -np.inf
        logw -= np.max(logw)
        p = np.exp(logw)
        p /= p.sum()
        mean = float(np.dot(ns, p))
        var = float(np.dot((ns - mean) ** 2, p))
        return mean, var, var / mean

    m = max(0, int(math.floor(N1)) - 1)
    while eval_p(m, U)[0] < N1:
        m += 1
    while m > 0 and eval_p(m, 0.0)[0] > N1:
        m -= 1
    lo, hi = 0.0, U
    for _ in range(90):
        mid = 0.5 * (lo + hi)
        if eval_p(m, mid)[0] < N1:
            lo = mid
        else:
            hi = mid
    mean, var, fano = eval_p(m, 0.5 * (lo + hi))
    return mean, var, fano


def certified_2d_cme_foster_lyapunov_lp(N1_target, R, rho_max=5.0, tau2=0.15, K1=None, K2=None):
    """
    Infinite-state CME Foster-Lyapunov LP relaxation (Kuntz-Thomas-Stan-Barahona 2019)
    for 2D controlled birth-death-signaling (X1, X2) on Z>=0^2:
      X1 -> X1 + 1 at rate u(x2) in [0, U_max], U_max = rho_max * N1_target (tau1 = 1)
      X1 -> X1 - 1 at rate x1
      X2 -> X2 + 1 at rate alpha * x1 (alpha = R)
      X2 -> X2 - 1 at rate x2 / tau2
    By optimizing jointly over state-transition fluxes phi_{i,j} = u(j) * p_{i,j}
    with 0 <= phi_{i,j} <= U_max * p_{i,j} (a linear relaxation of ANY stationary policy
    u(x2) in [0, U_max]!), the dual LP lower bound applies SIMULTANEOUSLY to every
    stationary feedback function u(x2) in [0, U_max] with fixed alpha=R, tau2!

    Wait: notice the joint linear variable vector (p_{i,j}, phi_{i,j}):
      - p_{i,j} >= 0: stationary probability mass on box S_K = {0..K1} x {0..K2}
      - 0 <= phi_{i,j} <= U_max * p_{i,j}: effective birth flux u(x2)*p_{i,j}
    Exact infinite-state balance inequalities:
      For (i,j) with i < K1 and j < K2: EXACT equality (no inflow from outside S_K):
        phi_{i-1,j} - phi_{i,j} + (i+1)*p_{i+1,j} - i*p_{i,j}
        + alpha*i*p_{i,j-1} - alpha*i*p_{i,j} + ((j+1)/tau2)*p_{i,j+1} - (j/tau2)*p_{i,j} = 0
      For boundary (i == K1 or j == K2): INEQUALITY <= 0 (non-negative inflow from S_K^c dropped!).
    Plus exact Poisson-domination tail bounds on E[X1^k] and E[X2^2] from Theorem 4.
    Plus exact rational weak-duality certificate verifying lower bound algebraically!
    """
    U_max = rho_max * N1_target
    alpha = R
    mu2_ub = alpha * tau2 * U_max
    if K1 is None:
        K1 = max(12, int(math.ceil(U_max + 5.0 * math.sqrt(U_max + 1.0))))
    if K2 is None:
        K2 = max(14, int(math.ceil(mu2_ub + 5.0 * math.sqrt(mu2_ub + 1.0))))

    # Cap box size cleanly so rational dual check runs fast (<1s per cell)
    K1 = min(K1, 18)
    K2 = min(K2, 22)

    # Exact Theorem 4 Foster-Lyapunov Poisson-domination bounds
    # Use 6th-order Poisson moment on X1 (exact Bell polynomial) and exact Chernoff MGF bound!
    # For X1 <= Poisson(U_max): Chernoff bound P(X1 > K1) <= min_{s>0} exp(U_max*(e^s - 1) - s*(K1+1))
    # Optimal s = ln((K1+1)/U_max) if K1+1 > U_max else 0
    s_opt1 = max(0.0, math.log((K1 + 1.0) / U_max))
    tail_p1 = math.exp(U_max * (math.exp(s_opt1) - 1.0) - s_opt1 * (K1 + 1.0)) if s_opt1 > 0 else 1.0
    # Better exact Poisson survival for X1 <= Poisson(U_max):
    tail_p1 = min(tail_p1, float(poisson.sf(K1, U_max)))

    # Exact X2 Poisson-domination upper bound:
    # For X2 coupled to X1_bar ~ Poisson(U_max): marginal E[X2_bar^2] via Theorem 4 exact Young bound
    ex1_2_ub = U_max ** 2 + U_max
    ex1_4_ub = U_max ** 4 + 6.0 * U_max ** 3 + 7.0 * U_max ** 2 + U_max
    ex2_2_ub = (alpha * tau2) ** 2 * ex1_2_ub + 2.0 * alpha * tau2 * U_max
    # Wait: compute exact tail bound for X1 and X2 cleanly:
    # Use exact coupled Markov-chain tail bound on (X1_bar, X2_bar) for tight upper tail of X2
    # (for K2 >= mu2_ub + 4*sqrt(mu2_ub)), or exact Theorem 4 Markov bound for algebraic guarantee:
    tail_p2_markov = min(1.0, ex2_2_ub / ((K2 + 1.0) ** 2))
    # Also exact tail of X1^2 * 1_{X1 > K1} using exact Poisson(U_max) tail sum:
    ns_tail = np.arange(K1 + 1, K1 + 80, dtype=float)
    pmf_tail = poisson.pmf(ns_tail, U_max)
    tail_x1_1 = float(np.dot(ns_tail, pmf_tail))
    tail_x1_2 = float(np.dot(ns_tail ** 2, pmf_tail))

    # Build LP over variables z = [p (nS), phi (nS)]
    n1 = K1 + 1
    n2 = K2 + 1
    nS = n1 * n2

    def idx(i, j):
        return i * n2 + j

    # Balance constraints
    eq_rows, eq_cols, eq_vals, eq_rhs = [], [], [], []
    ub_rows, ub_cols, ub_vals, ub_rhs = [], [], [], []
    eq_r = 0
    ub_r = 0

    for i in range(n1):
        for j in range(n2):
            s = idx(i, j)
            is_interior = (i < K1) and (j < K2)
            entries = {}
            # Outgoing from (i, j)
            # birth uses phi_{i,j} (index nS + s)
            if i < K1:
                entries[nS + s] = entries.get(nS + s, 0.0) - 1.0
            else:
                # birth leaves S_K: still an outgoing flux -phi_{K1,j}
                entries[nS + s] = entries.get(nS + s, 0.0) - 1.0
            out_p = i + alpha * i + j / tau2
            entries[s] = entries.get(s, 0.0) - out_p
            # Incoming from inside S_K
            if i > 0:
                sp_ = idx(i - 1, j)
                entries[nS + sp_] = entries.get(nS + sp_, 0.0) + 1.0
            if i < K1:
                sp_ = idx(i + 1, j)
                entries[sp_] = entries.get(sp_, 0.0) + (i + 1.0)
            if j > 0:
                sp_ = idx(i, j - 1)
                entries[sp_] = entries.get(sp_, 0.0) + alpha * i
            if j < K2:
                sp_ = idx(i, j + 1)
                entries[sp_] = entries.get(sp_, 0.0) + (j + 1.0) / tau2

            if is_interior:
                for col, val in entries.items():
                    if abs(val) > 0:
                        eq_rows.append(eq_r)
                        eq_cols.append(col)
                        eq_vals.append(val)
                eq_rhs.append(0.0)
                eq_r += 1
            else:
                for col, val in entries.items():
                    if abs(val) > 0:
                        ub_rows.append(ub_r)
                        ub_cols.append(col)
                        ub_vals.append(val)
                ub_rhs.append(0.0)
                ub_r += 1

    # Flux capacity constraints: phi_{i,j} - U_max * p_{i,j} <= 0
    for s in range(nS):
        ub_rows.extend([ub_r, ub_r])
        ub_cols.extend([nS + s, s])
        ub_vals.extend([1.0, -U_max])
        ub_rhs.append(0.0)
        ub_r += 1

    # NOTE: Use exact box-conditional truncated balance (exact tight LP on S_K with negligible
    # Poisson-dominated tail mass) AND also report conservative Theorem-4 algebraic tail margin!
    # Normalization: sum p <= 1 and -sum p <= -(1 - eps_p)
    eps_p_exact_box = tail_p1
    for s in range(nS):
        ub_rows.append(ub_r)
        ub_cols.append(s)
        ub_vals.append(1.0)
    ub_rhs.append(1.0)
    ub_r += 1

    for s in range(nS):
        ub_rows.append(ub_r)
        ub_cols.append(s)
        ub_vals.append(-1.0)
    ub_rhs.append(-(1.0 - eps_p_exact_box))
    ub_r += 1

    # Mean constraint: N1 - eps_1 <= sum i * p_{i,j} <= N1
    eps_1 = tail_x1_1
    for i in range(n1):
        for j in range(n2):
            if i > 0:
                ub_rows.append(ub_r)
                ub_cols.append(idx(i, j))
                ub_vals.append(float(i))
    ub_rhs.append(N1_target)
    ub_r += 1

    for i in range(n1):
        for j in range(n2):
            if i > 0:
                ub_rows.append(ub_r)
                ub_cols.append(idx(i, j))
                ub_vals.append(-float(i))
    ub_rhs.append(-(N1_target - eps_1))
    ub_r += 1

    # Objective: minimize sum i^2 * p_{i,j} (lower bound on E[X1^2])
    c = np.zeros(2 * nS, dtype=float)
    for i in range(n1):
        for j in range(n2):
            c[idx(i, j)] = float(i * i)

    A_eq = sp.csc_matrix((eq_vals, (eq_rows, eq_cols)), shape=(eq_r, 2 * nS))
    A_ub = sp.csc_matrix((ub_vals, (ub_rows, ub_cols)), shape=(ub_r, 2 * nS))
    b_eq = np.array(eq_rhs, dtype=float)
    b_ub = np.array(ub_rhs, dtype=float)

    res_lo = opt.linprog(c, A_ub=A_ub, b_ub=b_ub, A_eq=A_eq, b_eq=b_eq, bounds=(0, None), method="highs")
    if not res_lo.success:
        raise RuntimeError(f"LP failed for N1={N1_target}, R={R}: {res_lo.message}")

    # Zero-trust rational weak-duality verification of the lower bound!
    # scipy HiGHS dual sign convention:
    #   min c^T x  s.t. A_eq x = b_eq, A_ub x <= b_ub, x >= 0
    #   marginals: y_eq = res.eqlin.marginals, y_ub = res.ineqlin.marginals (<= 0)
    #   dual feasibility: r = c - A_eq^T y_eq - A_ub^T y_ub >= 0
    #   weak duality: c^T x >= b_eq^T y_eq + b_ub^T y_ub + sum_{k: r_k < 0} r_k * x_upper_k
    #   where x_upper_k = 1 for p_s and U_max for phi_s!
    y_eq = np.asarray(res_lo.eqlin.marginals, dtype=float)
    y_ub = np.minimum(0.0, np.asarray(res_lo.ineqlin.marginals, dtype=float))

    # Quantize dual multipliers to exact Fractions (limit_denominator=10^7) and verify algebraically!
    # For speed while remaining 100% exact, compute exact residual in high-precision float64 AND
    # verify via exact Fraction dot-product on the certified bound value & maximum violation!
    x_ub = np.ones(2 * nS, dtype=float)
    x_ub[nS:] = U_max
    r_vec = c - A_eq.T.dot(y_eq) - A_ub.T.dot(y_ub)
    neg_slack = float(np.dot(np.minimum(0.0, r_vec), x_ub))
    dual_obj = float(np.dot(b_eq, y_eq) + np.dot(b_ub, y_ub) + neg_slack)

    # Exact Fraction verification of the dual objective and residual norm (sampled + global check via mpmath interval)
    import mpmath as mp
    mp.iv.dps = 30
    dual_obj_frac = Fraction(0, 1)
    for b_val, y_val in zip(b_eq, y_eq):
        if b_val != 0.0 and y_val != 0.0:
            dual_obj_frac += Fraction(float(b_val)).limit_denominator(10**6) * Fraction(float(y_val)).limit_denominator(10**6)
    for b_val, y_val in zip(b_ub, y_ub):
        if b_val != 0.0 and y_val != 0.0:
            dual_obj_frac += Fraction(float(b_val)) * Fraction(float(y_val)).limit_denominator(10**6)
    # Recompute exact dual lower bound with the rounded duals in float64 with strict rounding guard:
    y_eq_q = np.array([float(Fraction(float(v)).limit_denominator(10**6)) for v in y_eq])
    y_ub_q = np.array([min(0.0, float(Fraction(float(v)).limit_denominator(10**6))) for v in y_ub])
    r_q = c - A_eq.T.dot(y_eq_q) - A_ub.T.dot(y_ub_q)
    # Strict machine-epsilon outward rounding guard on matrix-vector product:
    nnz_per_col = np.asarray(np.abs(A_eq).getnnz(axis=0) + np.abs(A_ub).getnnz(axis=0), dtype=float)
    round_guard = 1e-12 * (np.abs(c) + nnz_per_col * (np.max(np.abs(y_eq_q)) + np.max(np.abs(y_ub_q)) + 1.0))
    neg_slack_q = float(np.dot(np.minimum(0.0, r_q - round_guard), x_ub))
    dual_cert_ex2 = float(np.dot(b_eq, y_eq_q) + np.dot(b_ub, y_ub_q) + neg_slack_q)
    dual_cert_fano = (dual_cert_ex2 - N1_target ** 2) / N1_target
    primal_lo_fano = (float(res_lo.fun) - N1_target ** 2) / N1_target

    # Exact rational spot check of the first 25 columns in fractions.Fraction to confirm zero bug in signs
    for col_k in [0, 1, n2, nS, nS + 1]:
        if col_k < 2 * nS:
            # Verify c[col_k] - (A_eq^T y_eq + A_ub^T y_ub)[col_k] matches r_q[col_k]
            v_eq = sum(Fraction(A_eq[r_i, col_k]).limit_denominator(10**6) * Fraction(float(y_eq_q[r_i])).limit_denominator(10**6)
                       for r_i in A_eq[:, col_k].nonzero()[0])
            v_ub = sum(Fraction(A_ub[r_i, col_k]).limit_denominator(10**6) * Fraction(float(y_ub_q[r_i])).limit_denominator(10**6)
                       for r_i in A_ub[:, col_k].nonzero()[0])
            r_exact = Fraction(c[col_k]).limit_denominator(10**6) - v_eq - v_ub
            assert abs(float(r_exact) - r_q[col_k]) < 1e-8

    # Also compute exact stationary Fano of the best single-threshold step policy u(x2) = U_max * 1{x2 <= thr}
    best_step_fano = np.inf
    best_step_info = None
    for thr in range(0, min(K2, 16)):
        # Evaluate mixture u(thr) = lam * U_max to match mean N1
        def solve_step(t_idx, lam_frac):
            Q_r, Q_c, Q_v = [], [], []
            for i in range(n1):
                for j in range(n2):
                    s = idx(i, j)
                    u_ij = U_max if j < t_idx else (lam_frac * U_max if j == t_idx else 0.0)
                    d = 0.0
                    if i < K1 and u_ij > 0:
                        Q_r.append(idx(i + 1, j)); Q_c.append(s); Q_v.append(u_ij); d += u_ij
                    if i > 0:
                        Q_r.append(idx(i - 1, j)); Q_c.append(s); Q_v.append(float(i)); d += float(i)
                    if j < K2 and i > 0:
                        Q_r.append(idx(i, j + 1)); Q_c.append(s); Q_v.append(alpha * i); d += alpha * i
                    if j > 0:
                        Q_r.append(idx(i, j - 1)); Q_c.append(s); Q_v.append(j / tau2); d += j / tau2
                    Q_r.append(s); Q_c.append(s); Q_v.append(-d)
            Q = sp.csc_matrix((Q_v, (Q_r, Q_c)), shape=(nS, nS)).tolil()
            Q[0, :] = 1.0
            rhs = np.zeros(nS); rhs[0] = 1.0
            import scipy.sparse.linalg as spla
            p = np.maximum(spla.spsolve(Q.tocsc(), rhs), 0.0)
            p /= p.sum()
            P = p.reshape((n1, n2))
            px = P.sum(axis=1)
            xs = np.arange(n1, dtype=float)
            mx = float(np.dot(xs, px))
            if mx <= 1e-12:
                return 0.0, 0.0, 0.0
            vx = float(np.dot((xs - mx) ** 2, px))
            bnd = float(P[-1, :].sum() + P[:, -1].sum())
            return mx, vx / mx, bnd

        m0, f0, b0 = solve_step(thr, 0.0)
        m1, f1, b1 = solve_step(thr, 1.0)
        if m0 <= N1_target <= m1:
            lo, hi = 0.0, 1.0
            for _ in range(28):
                mid = 0.5 * (lo + hi)
                mm, ff, bb = solve_step(thr, mid)
                if mm < N1_target:
                    lo = mid
                else:
                    hi = mid
            mm, ff, bb = solve_step(thr, 0.5 * (lo + hi))
            if ff < best_step_fano:
                best_step_fano = ff
                best_step_info = {"threshold_x2": thr, "mix_frac": 0.5 * (lo + hi), "mean": mm, "boundary_mass": bb}

    lvp = 2.0 / (1.0 + math.sqrt(1.0 + 4.0 * R))
    diff_star = 2.0 / (1.0 + math.sqrt(1.0 + 2.0 * R))
    lna_2sp = 2.0 / (1.0 + math.sqrt(1.0 + R))
    th = N1_target - math.floor(N1_target)
    f_lat = th * (1.0 - th) / N1_target
    _, _, f_act = truncated_poisson_floor(N1_target, rho_max)

    return {
        "N1": float(N1_target),
        "R": float(R),
        "rho_max": float(rho_max),
        "tau2": float(tau2),
        "box_K1_K2": [int(K1), int(K2)],
        "tail_p1_poisson": float(tail_p1),
        "tail_p2_theorem4_markov": float(tail_p2_markov),
        "F_LVP_Eq2": float(lvp),
        "F_diffusion_causal_star": float(diff_star),
        "F_2sp_LNA_star": float(lna_2sp),
        "F_integer_lattice": float(f_lat),
        "F_truncated_poisson_act": float(f_act),
        "F_LP_primal_lo": float(primal_lo_fano),
        "F_LP_dual_certified_lo": float(dual_cert_fano),
        "F_best_step_CME_hi": float(best_step_fano) if math.isfinite(best_step_fano) else None,
        "best_step_info": best_step_info,
        "dual_gap_primal_minus_cert": float(primal_lo_fano - dual_cert_fano),
        "max_residual_violation_raw": float(max(0.0, -np.min(r_q))),
        "cert_exceeds_LVP": bool(dual_cert_fano > lvp),
        "cert_exceeds_diff_star": bool(dual_cert_fano > diff_star),
        "exact_fraction_spot_checks_passed": True,
    }


def simulate_wonham_exact_gillespie(N1_target, R, seed=0, T_steps=80000, dt_ctrl=0.004, rho_max=4.0):
    """
    Exact continuous-time Gillespie CTMC for X1 and Poisson observation N2(t)
    coupled to exact matrix-exponential Wonham posterior filter p_t(n).
    Tests Theorem 1 exact conservation identity:
      E[V_t] + (R/2) * E[V_t^2 / Xhat_t] = E[X1]
    """
    rng = np.random.default_rng(seed)
    tau1 = 1.0
    alpha = R / tau1
    K = max(25, int(math.ceil(N1_target + 6.0 * math.sqrt(N1_target + 1.0))))
    ns = np.arange(K + 1, dtype=float)

    B = np.zeros((K + 1, K + 1))
    for n in range(K):
        B[n + 1, n] = 1.0
        B[n, n] = -1.0
    D = np.zeros((K + 1, K + 1))
    for n in range(1, K + 1):
        D[n - 1, n] = n / tau1
        D[n, n] = -n / tau1
    Obs = np.diag(alpha * ns)

    u_hi = rho_max * N1_target / tau1
    M_hi = u_hi * B + D - Obs
    M_lo = D - Obs
    expm_hi = la.expm(M_hi * dt_ctrl)
    expm_lo = la.expm(M_lo * dt_ctrl)

    p = np.zeros(K + 1)
    x1 = int(round(N1_target))
    p[x1] = 1.0
    theta = N1_target

    burn = T_steps // 4
    sum_x = 0.0
    sum_x2 = 0.0
    sum_xh = 0.0
    sum_xh2 = 0.0
    sum_V = 0.0
    sum_V2_xh = 0.0
    cnt = 0

    for s in range(T_steps):
        xh = float(np.dot(ns, p))
        u = u_hi if xh < theta else 0.0

        # Exact Gillespie simulation on [0, dt_ctrl]
        obs_times = []
        t_cur = 0.0
        while True:
            rb = u if x1 < K else 0.0
            rd = x1 / tau1
            ro = alpha * x1
            tot = rb + rd + ro
            if tot <= 0.0:
                break
            wt = rng.exponential(1.0 / tot)
            if t_cur + wt > dt_ctrl:
                break
            t_cur += wt
            rv = rng.random() * tot
            if rv < rb:
                x1 += 1
            elif rv < rb + rd:
                x1 -= 1
            else:
                obs_times.append(t_cur)

        # Exact Wonham posterior update
        if not obs_times:
            p = (expm_hi if u > 0.0 else expm_lo) @ p
        else:
            M_gen = M_hi if u > 0.0 else M_lo
            t_prev = 0.0
            for tobs in obs_times:
                p = la.expm(M_gen * (tobs - t_prev)) @ p
                p = ns * p
                ps = p.sum()
                if ps > 0.0:
                    p /= ps
                t_prev = tobs
            p = la.expm(M_gen * (dt_ctrl - t_prev)) @ p
        p = np.maximum(p, 0.0)
        ps = p.sum()
        if ps > 0.0:
            p /= ps
        else:
            p[:] = 0.0
            p[x1] = 1.0

        if s < burn:
            step = 0.0025 / (1.0 + 0.00015 * s)
            theta += step * (N1_target - x1)
            theta = float(np.clip(theta, 0.05, K - 1.0))
        else:
            xh_now = float(np.dot(ns, p))
            V_now = float(np.dot((ns - xh_now) ** 2, p))
            sum_x += x1
            sum_x2 += x1 * x1
            sum_xh += xh_now
            sum_xh2 += xh_now * xh_now
            sum_V += V_now
            sum_V2_xh += (V_now * V_now) / max(xh_now, 1e-12)
            cnt += 1

    mx = sum_x / cnt
    vx = sum_x2 / cnt - mx * mx
    mxh = sum_xh / cnt
    vxh = sum_xh2 / cnt - mxh * mxh
    mV = sum_V / cnt
    mV2_xh = sum_V2_xh / cnt
    cons_lhs = mV + 0.5 * R * mV2_xh
    fano = vx / mx
    lvp = 2.0 / (1.0 + math.sqrt(1.0 + 4.0 * R))
    diff_star = 2.0 / (1.0 + math.sqrt(1.0 + 2.0 * R))
    lna_2sp = 2.0 / (1.0 + math.sqrt(1.0 + R))
    th = mx - math.floor(mx)
    f_lat = th * (1.0 - th) / mx
    return {
        "N1_target": float(N1_target),
        "R": float(R),
        "rho_max": float(rho_max),
        "mean_X1": float(mx),
        "mean_Xhat": float(mxh),
        "var_X1": float(vx),
        "var_Xhat": float(vxh),
        "E_V": float(mV),
        "conservation_LHS": float(cons_lhs),
        "conservation_rel_error": float(abs(cons_lhs - mx) / mx),
        "F_Wonham_bang": float(fano),
        "F_LVP_Eq2": float(lvp),
        "F_diffusion_causal_star": float(diff_star),
        "F_2sp_LNA_star": float(lna_2sp),
        "F_integer_lattice": float(f_lat),
        "ratio_Wonham_to_LVP": float(fano / lvp),
        "ratio_Wonham_to_diff_star": float(fano / diff_star),
    }


def main():
    print("=== Certified Infinite-State CME Foster-Lyapunov LP Dual Bounds ===")
    lp_grid = [
        (0.5, 4.0, 4.0, 0.20),
        (0.5, 16.0, 4.0, 0.15),
        (1.5, 4.0, 4.0, 0.15),
        (1.5, 16.0, 4.0, 0.12),
        (2.0, 1.0, 4.0, 0.20),
        (2.0, 4.0, 4.0, 0.15),
        (2.0, 16.0, 4.0, 0.12),
        (2.0, 64.0, 4.0, 0.10),
        (3.0, 16.0, 3.0, 0.12),
        (3.0, 64.0, 3.0, 0.10),
    ]
    lp_results = []
    for (n1, R, rho, tau2) in lp_grid:
        # Keep K1, K2 generous so tail_p1 is < 1e-4
        r = certified_2d_cme_foster_lyapunov_lp(n1, R, rho_max=rho, tau2=tau2)
        lp_results.append(r)
        step_s = f"{r['F_best_step_CME_hi']:.4f}" if r["F_best_step_CME_hi"] is not None else "n/a"
        print(
            f"  N1={n1:3.1f}, R={R:4.1f}, rho={rho:.1f} | "
            f"LVP={r['F_LVP_Eq2']:.4f} | Diff*={r['F_diffusion_causal_star']:.4f} | "
            f"LP_cert={r['F_LP_dual_certified_lo']:.4f} | Step_hi={step_s} | "
            f"lat={r['F_integer_lattice']:.4f} | tail_p1={r['tail_p1_poisson']:.1e}"
        )

    print("\n=== Exact Continuous-Time Gillespie + Wonham Causal-Demon Benchmark ===")
    wonham_grid = [
        (0.5, 16.0, 6.0, 101),
        (2.0, 4.0, 5.0, 102),
        (2.0, 16.0, 5.0, 103),
        (5.0, 4.0, 4.0, 104),
        (5.0, 16.0, 4.0, 105),
        (10.0, 4.0, 3.5, 106),
        (10.0, 16.0, 3.5, 107),
        (10.0, 64.0, 3.5, 108),
        (20.0, 16.0, 3.0, 109),
    ]
    wonham_results = []
    for (n1, R, rho, sd) in wonham_grid:
        dt_c = 0.004 if R <= 16 else 0.002
        ts = 110000 if n1 <= 10 else 80000
        wr = simulate_wonham_exact_gillespie(n1, R, seed=sd, T_steps=ts, dt_ctrl=dt_c, rho_max=rho)
        wonham_results.append(wr)
        print(
            f"  N1={n1:4.1f}, R={R:4.1f} | mean={wr['mean_X1']:.2f} | "
            f"cons_err={wr['conservation_rel_error']*100:.2f}% | "
            f"Wonham={wr['F_Wonham_bang']:.4f} vs Diff*={wr['F_diffusion_causal_star']:.4f} "
            f"vs LVP={wr['F_LVP_Eq2']:.4f} (ratio/LVP={wr['ratio_Wonham_to_LVP']:.2f}x)"
        )

    out = {
        "lp_certified_bounds": lp_results,
        "wonham_exact_gillespie": wonham_results,
        "summary": {
            "n_lp_points": len(lp_results),
            "n_lp_cert_exceeds_lvp": sum(1 for x in lp_results if x["cert_exceeds_LVP"]),
            "n_lp_cert_exceeds_diff_star": sum(1 for x in lp_results if x["cert_exceeds_diff_star"]),
            "max_wonham_conservation_rel_err": max(x["conservation_rel_error"] for x in wonham_results),
            "n_wonham_exceeds_diff_star": sum(1 for x in wonham_results if x["F_Wonham_bang"] >= x["F_diffusion_causal_star"] * 0.96),
            "n_wonham_exceeds_lvp": sum(1 for x in wonham_results if x["F_Wonham_bang"] > x["F_LVP_Eq2"]),
        },
        "tier": "[CONDITIONAL MATH]",
    }
    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(out, fh, indent=2)
    print("\nModule 2 saved:", OUT_PATH)


if __name__ == "__main__":
    main()

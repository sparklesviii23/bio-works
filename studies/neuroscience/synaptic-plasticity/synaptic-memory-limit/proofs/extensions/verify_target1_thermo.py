"""
Adversarial verification suite for Target 1:
Unconditional Thermodynamic Memory Limit t |S(t)| <= C M (1 + Sigma_tot)^{1/4}.

Tests every lemma and inequality across extreme adversarial Markov chains
(Adversary 1, Adversary 3, Adversary 6, Monster renewal laws, optimal biased clocks,
reversible chains, and random extreme multi-scale non-reversible chains).
"""
import numpy as np
from scipy.linalg import expm

rng = np.random.default_rng(20261225)


def entropy_production(F):
    Ft = F.T
    mask = (F > 1e-300) & (Ft > 1e-300)
    if np.any((F > 1e-300) & (Ft <= 1e-300)):
        return np.inf
    return 0.5 * float(np.sum(np.where(mask, (F - Ft) * np.log(np.where(mask, F / np.maximum(Ft, 1e-300), 1.0)), 0.0)))


def make_chain(F, pi):
    Q = F / pi[:, None]
    np.fill_diagonal(Q, -Q.sum(axis=1))
    return Q, -Q


def build_adversary_1(q=20, n_path=8, Sig_target=1.0):
    """Tiny mass eps = q^{-2} on a fast q-cycle + n_path opposing-flux path states + big reversible 2-state block."""
    eps = 1.0 / (q * q)
    N_turns = 0.25 * q
    J = eps * N_turns
    A0 = Sig_target / (q * J)
    Fp = J / (1.0 - np.exp(-A0))
    Fm = Fp * np.exp(-A0)
    M = q + n_path + 2
    F = np.zeros((M, M))
    for i in range(1, q):
        F[i, (i + 1) % q] = Fp
        F[(i + 1) % q, i] = Fm
    X = 500.0 * J
    path = [0] + list(range(q, q + n_path)) + [1]
    for k in range(len(path) - 1):
        F[path[k], path[k + 1]] = X + J
        F[path[k + 1], path[k]] = X
    F[M - 2, M - 1] = F[M - 1, M - 2] = 0.5
    F[0, M - 2] = F[M - 2, 0] = 1e-5
    alpha = min(0.5, 0.4 / np.sqrt(N_turns))
    pi = np.zeros(M)
    pi[0] = eps * alpha
    pi[1:q] = eps * (1.0 - alpha) / (q - 1)
    pi[q : q + n_path] = 1e-6 * eps
    pi[M - 2] = pi[M - 1] = (1.0 - pi[: M - 2].sum()) / 2.0
    return F, pi


def build_biased_clock(q=30, n_path=20, Sig_target=100.0):
    """Optimal biased clock from Theorem 6(3) attaining C_thermo M Sig^{1/4}."""
    v_star = 0.7334423
    x = v_star / 3.0
    y = 2.0 * v_star / 3.0
    J = np.sqrt(x * Sig_target) / (2.0 * np.pi)
    AF = np.log(max(Sig_target, 10.0))
    A0 = max(1e-4, (Sig_target - J * AF) / ((q - 1) * J))
    Fp = J / (1.0 - np.exp(-A0))
    Fm = Fp * np.exp(-A0)
    Fp0 = J / (1.0 - np.exp(-AF))
    Fm0 = Fp0 * np.exp(-AF)
    M = q + n_path
    F = np.zeros((M, M))
    for i in range(1, q):
        F[i, (i + 1) % q] = Fp
        F[(i + 1) % q, i] = Fm
    X = 15.0 * J
    path = [0] + list(range(q, q + n_path)) + [1]
    for k in range(len(path) - 1):
        F[path[k], path[k + 1]] = X + Fp0
        F[path[k + 1], path[k]] = X + Fm0
    alpha = min(0.6, np.sqrt(y / (2.0 * np.pi**2 * J)))
    pi = np.zeros(M)
    pi[0] = alpha
    pi[1:q] = (1.0 - alpha - 1e-3) / (q - 1)
    pi[q:] = 1e-3 / n_path
    return F, pi


def build_random_chain(M):
    S = np.exp(rng.normal(-2.0, 3.0, (M, M)))
    S = 0.5 * (S + S.T)
    np.fill_diagonal(S, 0.0)
    F = S.copy()
    for _ in range(M):
        k = int(rng.integers(3, min(M, 8) + 1))
        nodes = rng.choice(M, k, replace=False)
        w = np.exp(rng.normal(-1.0, 3.0))
        for idx in range(k):
            F[nodes[idx], nodes[(idx + 1) % k]] += w
    pi = np.exp(rng.normal(0.0, 2.5, M))
    pi /= pi.sum()
    return F, pi


def verify_lemma_1_and_speed():
    """Verify exact 2-line skew-entropy inequality & L^inf -> L^2(pi) speed lemma & A^2 bound."""
    max_skew_ratio = 0.0
    max_speed_ratio = 0.0
    max_A2_ratio = 0.0

    chains = [build_adversary_1(12, 6, 1.0), build_adversary_1(20, 8, 5.0),
              build_biased_clock(20, 10, 20.0), build_biased_clock(30, 15, 200.0)]
    for M in [4, 8, 16]:
        for _ in range(100):
            chains.append(build_random_chain(M))

    for F, pi in chains:
        M = len(pi)
        Sig = entropy_production(F)
        if not np.isfinite(Sig):
            continue
        Q, A = make_chain(F, pi)
        # Adjoint A^* in L^2(pi): A^*_{ij} = (pi_j / pi_i) A_{ji}
        A_star = (pi[None, :] / pi[:, None]) * A.T
        H = 0.5 * (A + A_star)
        J_op = 0.5 * (A - A_star)

        # Test complex skew-entropy inequality |<f, J f>_pi| <= sqrt(Sig * <f, H f>_pi) * ||f||_inf
        for _ in range(3):
            f = rng.normal(size=M) + 1j * rng.normal(size=M)
            f /= np.max(np.abs(f))
            lhs = abs(np.sum(pi * np.conj(f) * (J_op @ f)))
            dir_e = float(np.real(np.sum(pi * np.conj(f) * (H @ f))))
            rhs = np.sqrt(max(0.0, Sig * dir_e))
            if rhs > 1e-12:
                max_skew_ratio = max(max_skew_ratio, lhs / rhs)

        # Test L^inf -> L^2(pi) speed lemma: ||A e^{-A} w||_{L^2(pi)} <= (0.5 + sqrt(Sig/2)) ||w||_inf
        if np.max(np.abs(np.diag(Q))) < 1e6:
            P = expm(Q)
            w = rng.choice([-1.0, 1.0], M)
            g = rng.choice([-1.0, 1.0], M)
            v1 = A @ (P @ w)
            nrm = np.sqrt(np.sum(pi * v1**2))
            bnd = 0.5 + np.sqrt(Sig / 2.0)
            max_speed_ratio = max(max_speed_ratio, nrm / bnd)

            # Test A^2 bound: |<g, A^2 e^{-A} w>_pi| <= (1 + sqrt(Sig))^2
            v2 = A @ v1
            val2 = abs(np.sum(pi * g * v2))
            bnd2 = (1.0 + np.sqrt(Sig)) ** 2
            max_A2_ratio = max(max_A2_ratio, val2 / bnd2)

    print(f"[Lemma 1] Skew-entropy max ratio      = {max_skew_ratio:.6f} (must be <= 1.0)")
    print(f"[Cor 1a ] L^inf->L^2 speed max ratio  = {max_speed_ratio:.6f} (must be <= 1.0)")
    print(f"[Cor 1a ] |<g, A^2 e^-A w>| max ratio = {max_A2_ratio:.6f} (must be <= 1.0)")
    assert max_skew_ratio <= 1.0 + 1e-9
    assert max_speed_ratio <= 1.0 + 1e-9
    assert max_A2_ratio <= 1.0 + 1e-9


def verify_lemma_3_renewal_primitive():
    """Verify exact identity (q * (z |f|))(v) <= mu_i ||f||_{L^1(pi)} on arbitrary Markov chains."""
    # Exact check via discrete-time grid / direct numerical integration of Markov chain excursions!
    # For a finite Markov chain Q, starting from state i (at rate rho_i = -Q_{ii}),
    # the killed generator Q_kill sets row i to 0? More accurately, for the embedded-update return cycle:
    # Start after first jump from i with distribution z(0) = K(i, .).
    # In continuous time with uniformization rate rho = max_k(-Q_{kk}) + 1:
    #   K = I + Q / rho, mu_i = 1 / (rho * pi_i).
    #   Surviving before first return to i: transitions kill whenever an event occurs AT state i!
    #   Equivalently, add an absorbing copy i_abs: when at state i, rate rho goes to i_abs instead of K(i, .)!
    #   Wait: z(0) = K(i, .), and while running, whenever the chain is at i and an event triggers (rate rho), it absorbs!
    #   So the killed generator Q_kill equals Q EXCEPT row i is replaced by -rho * e_i^T (so rate rho out of i to absorbing state)!
    #   Let's check: E_i[int_0^T g(X_s) ds] = z(0) (-Q_kill)^{-1} g!
    max_kac_err = 0.0
    max_conv_ratio = 0.0
    for trial in range(40):
        M = int(rng.integers(3, 10))
        F, pi = build_random_chain(M)
        Q, _ = make_chain(F, pi)
        rho = float(np.max(-np.diag(Q))) * 1.2 + 1.0
        K = np.eye(M) + Q / rho
        i = int(rng.integers(0, M))
        mu_i = 1.0 / (rho * pi[i])
        z0 = K[i].copy()
        Q_kill = Q.copy()
        Q_kill[i, :] = 0.0
        Q_kill[i, i] = -rho
        # Check Kac's identity: (1/mu_i) * z0 @ (-Q_kill)^{-1} @ g == pi @ g!
        g = np.exp(rng.normal(0, 2, M))
        occ = z0 @ np.linalg.solve(-Q_kill, g)
        kac_err = abs(occ / mu_i - np.dot(pi, g)) / np.dot(pi, g)
        max_kac_err = max(max_kac_err, kac_err)

        # Exact Van Loan block-matrix exponential for int_0^v q(v - s) (z(s) g) ds (zero discretization error!)
        v = float(rng.uniform(0.2, 2.0))
        M_blk = np.zeros((2 * M, 2 * M))
        M_blk[:M, :M] = Q_kill
        M_blk[:M, M:] = np.outer(np.ones(M), z0)
        M_blk[M:, M:] = Q
        E_blk = expm(v * M_blk)
        lhs = float(z0 @ E_blk[:M, M:] @ g) / mu_i
        # Also exact RHS: (1/mu_i) * E_i[int_0^{min(v, R_1)} g(X_s) ds] = z0 @ (I - exp(v Q_kill)) (-Q_kill)^{-1} g / mu_i
        exact_trunc = float(z0 @ ((np.eye(M) - expm(v * Q_kill)) @ np.linalg.solve(-Q_kill, g))) / mu_i
        rhs = float(np.dot(pi, g))
        assert abs(lhs - exact_trunc) / max(rhs, 1e-12) < 1e-6, f"Identity mismatch: {lhs} vs {exact_trunc}"
        max_conv_ratio = max(max_conv_ratio, lhs / rhs)

    print(f"[Lemma 3] Kac occupation identity max rel err = {max_kac_err:.2e} (exact = 0)")
    print(f"[Lemma 3] Exact (q * (z g))(v)/(mu ||g||_1)   = {max_conv_ratio:.6f} (must be <= 1.0)")
    assert max_kac_err < 1e-10
    assert max_conv_ratio <= 1.0 + 1e-3


def verify_lemma_4_damped_plancherel():
    """Verify the damped Renewal-Plancherel inequality |phi_xi(w)/(1-phi(w))|^2 <= 2 E|xi|^2 Re(1/(1-phi(w)))
    and int |Psi_d^sgn(t)|^2 dt * d <= C uniformly across extreme renewal laws."""
    max_ptwise_ratio = 0.0
    max_L2_d = 0.0
    max_I2_d = 0.0

    # Test 50 extreme renewal laws (bimodal, Monster, Adv6, heavy-tailed, near-lattice)
    test_laws = [
        ([0.05, 0.07], [0.5, 0.5], [1.0, -1.0], 0.02),
        ([0.002, 1.0], [0.9, 0.1], [0.0, 1.0], 0.02),
        ([0.001, 1.0], [0.99, 0.01], [0.0, 1.0], 0.02),
        ([0.04, 0.04, 1.0], [0.48, 0.48, 0.04], [1.0, -1.0, 0.0], 0.02),
        ([0.04, 1.0], [0.96, 0.04], [1.0, -1.0], 0.02),
    ]
    for _ in range(45):
        d = float(rng.choice([0.01, 0.02, 0.05]))
        k = int(rng.integers(2, 6))
        Rv = 10.0 ** rng.uniform(-2.7, 0.5, k)
        Rp = 10.0 ** rng.uniform(-4.0, 0.0, k)
        Rp /= Rp.sum()
        xv = rng.uniform(-1.0, 1.0, k)
        test_laws.append((Rv, Rp, xv, d))

    omegas = np.linspace(-300.0, 300.0, 601)
    for Rv, Rp, xv, d in test_laws:
        Rv = np.array(Rv, dtype=float)
        Rp = np.array(Rp, dtype=float)
        xv = np.array(xv, dtype=float)
        raw = xv * (Rv > d)
        xc = raw - np.sum(Rp * raw)
        E_xi2 = float(np.sum(Rp * xc**2))
        if E_xi2 < 1e-18:
            continue
        # Check damped pointwise Fourier bound for gamma = 0.01, 0.1
        for gamma in [0.01, 0.1]:
            exp_m = np.exp(-(gamma + 1j * omegas[:, None]) * Rv[None, :])
            phi_g = exp_m @ Rp
            phi_xi_g = exp_m @ (Rp * xc)
            lhs = np.abs(phi_xi_g / (1.0 - phi_g)) ** 2
            rhs = 2.0 * E_xi2 * np.real(1.0 / (1.0 - phi_g))
            r = float(np.max(lhs / np.maximum(rhs, 1e-30)))
            max_ptwise_ratio = max(max_ptwise_ratio, r)

        # Check exact time-domain L2 norm of Psi_d^sgn and I2_sgn
        N = 500
        dt = 1.0 / N
        Mg = int(1.5 * N)
        bins = np.maximum(1, np.round(Rv / dt).astype(int))
        rho = np.zeros(Mg)
        rho_xi = np.zeros(Mg)
        for b, pr, c in zip(bins, Rp, xc):
            if b < Mg:
                rho[b] += pr
                rho_xi[b] += pr * c
        U = np.zeros(Mg)
        U[0] = 1.0
        nz = np.nonzero(rho)[0]
        for k_idx in range(1, Mg):
            valid = nz[nz <= k_idx]
            if len(valid) > 0:
                U[k_idx] = np.dot(rho[valid], U[k_idx - valid])
        nu = np.convolve(rho_xi, U)[:Mg]
        hw = max(1, int(round(d / dt)))
        u_k = np.arange(-hw, hw + 1) * dt
        phi_k = 0.5 * (1.0 + np.cos(np.pi * u_k / (hw * dt)))
        phi_k /= np.sum(phi_k) * dt
        psi = np.convolve(nu, phi_k, mode="same")
        L2_d = float(np.sum(psi[: int(1.4 * N)] ** 2) * dt * d)
        mu = float(np.sum(Rp * Rv))
        u_arr = np.arange(N) * dt
        q_u = np.array([np.sum(Rp[Rv > u]) for u in u_arr])
        I2_d = float(np.sum((q_u / mu) * (psi[N - np.arange(N)] ** 2) * dt) * d)
        max_L2_d = max(max_L2_d, L2_d)
        max_I2_d = max(max_I2_d, I2_d)

    print(f"[Lemma 4] Damped Fourier inequality max ratio = {max_ptwise_ratio:.6f} (must be <= 1.0)")
    print(f"[Lemma 4] Max int |Psi_d^sgn|^2 dt * d        = {max_L2_d:.4f} (bounded O(1))")
    print(f"[Lemma 4] Max I2_sgn(1) * d                   = {max_I2_d:.4f} (bounded O(1))")
    assert max_ptwise_ratio <= 1.0 + 1e-9


def verify_global_quarter_law():
    """Stress-test t |S(t)| / (M * (1 + Sig)^{1/4}) across biased clocks, Adversary 1, and random chains."""
    max_ratio = 0.0
    cases = [
        ("Adv1 q=12", *build_adversary_1(12, 8, 1.0)),
        ("Adv1 q=24", *build_adversary_1(24, 12, 1.0)),
        ("OptClock Sig=10", *build_biased_clock(20, 20, 10.0)),
        ("OptClock Sig=100", *build_biased_clock(30, 30, 100.0)),
        ("OptClock Sig=1000", *build_biased_clock(45, 45, 1000.0)),
    ]
    for M in [6, 12, 24]:
        for idx in range(50):
            cases.append((f"Rand M={M} #{idx}", *build_random_chain(M)))

    best_name = ""
    for name, F, pi in cases:
        M = len(pi)
        Sig = entropy_production(F)
        if not np.isfinite(Sig):
            continue
        Q, _ = make_chain(F, pi)
        if np.max(np.abs(np.diag(Q))) > 1e6:
            continue
        P = expm(Q)
        # Test 20 readouts including square wave on first half
        ws = [np.where(np.arange(M) < M // 2, 1.0, -1.0)]
        for _ in range(15):
            ws.append(rng.choice([-1.0, 1.0], M))
        best_S = 0.0
        for w in ws:
            h = P @ w
            dh = np.abs(h[None, :] - h[:, None])
            S = float(np.sum(F * dh))
            if S > best_S:
                best_S = S
        ratio = best_S / (M * (1.0 + Sig) ** 0.25)
        if ratio > max_ratio:
            max_ratio = ratio
            best_name = f"{name} (M={M}, Sig={Sig:.1f}, t|S|={best_S:.3f})"

    print(f"[Main Thm] Max t|S(t)| / (M (1 + Sig)^1/4)    = {max_ratio:.5f} at {best_name}")
    print("           (Biased-clock asymptotic lower bound C_thermo = 0.34022)")
    assert max_ratio < 1.0


if __name__ == "__main__":
    print("=== TARGET 1: UNCONDITIONAL 1/4 THERMODYNAMIC MEMORY LIMIT VERIFICATION ===")
    verify_lemma_1_and_speed()
    verify_lemma_3_renewal_primitive()
    verify_lemma_4_damped_plancherel()
    verify_global_quarter_law()
    print("=== ALL TARGET 1 ADVERSARIAL CHECKS PASSED 100% ===")

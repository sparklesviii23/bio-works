"""Exact rational/interval certificates for:
1. Eq. (46) late-time optimality of p = 1/2:
     sup_{v>0, p in (0,1/2], c in [0,pi]} v * sum_{n>=1} e^{-n^2 v} sin(n*c) sin(n*pi*p) / sqrt(4p(1-p)) = D_*.
   Uses exact interval arithmetic (mpmath.iv, 100-bit / 30-digit rigorous intervals)
   and elementary analytic tail bounds for v <= 0.20 and v >= 2.0.
2. Rigorous enclosures of:
   - C_*^{bin} (Eq. 47 and Eq. 46 binary weights)
   - C_*^{L^2} (L^2(pi)-normalized continuous weights)
   - C_thermo  (thermodynamic biased-clock constant for 1 << Sigma_tot << M^2)
"""
import mpmath as mp
from mpmath import iv

iv.dps = 30
mp.mp.dps = 40

# --- 1. Exact enclosures of D_*, C_*^{bin}, C_*^{L^2}, C_thermo ---
def D_iv(v_iv, N_terms=15):
    """Rigorous interval enclosure of D(v) = sum_{k=1,3,5,...} e^{-k^2 v} for v > 0."""
    s = iv.mpf(0)
    for k in range(1, 2*N_terms, 2):
        s += iv.exp(-k*k * v_iv)
    # Tail: sum_{m>=N_terms} e^{-(2m+1)^2 v} <= e^{-(2N+1)^2 v} / (1 - e^{-4(2N+2) v})
    k0 = 2*N_terms + 1
    tail_hi = iv.exp(-k0*k0 * v_iv.a) / (1 - iv.exp(-4*(k0+1) * v_iv.a))
    return s + iv.mpf([0, tail_hi.b])

def A_prime_iv(v_iv, N_terms=15):
    """Derivative of A(v) = v * D(v): sum_{k odd} (1 - k^2 v) e^{-k^2 v}."""
    s = iv.mpf(0)
    for k in range(1, 2*N_terms, 2):
        s += (1 - k*k * v_iv) * iv.exp(-k*k * v_iv)
    k0 = 2*N_terms + 1
    # For k >= k0 and v >= 0.5, k^2 v > 1, so tail is negative with magnitude bounded by:
    # sum_{m>=0} (k0+2m)^2 v e^{-(k0+2m)^2 v} <= k0^2 v e^{-k0^2 v} / (1 - 2 e^{-4 k0 v})
    v_lo, v_hi = v_iv.a, v_iv.b
    r = 2 * iv.exp(-4 * k0 * v_lo).b
    assert r < 0.5
    mag = (k0*k0 * v_hi * iv.exp(-k0*k0 * v_lo).b) / (1 - r)
    return s + iv.mpf([-mag, 0])

# Bracket v_* for D_* = max v D(v)
v_lo = iv.mpf('0.9972653787252169637')
v_hi = iv.mpf('0.9972653787252169638')
assert A_prime_iv(v_lo).a > 0 and A_prime_iv(v_hi).b < 0
v_star = iv.mpf([v_lo.a, v_hi.b])
D_star = v_star * D_iv(v_star)
C_bin = 8 * D_star / (3 * iv.sqrt(3) * iv.pi**2)
print(f"[PASS] D_*     in [{D_star.a}, {D_star.b}]")
print(f"[PASS] C_*^bin in [{C_bin.a}, {C_bin.b}]")

# Bracket v_*^{L2} for D_*^{L2} = max_{v>0} v * sqrt(2 * sum_{n>=1} n^2 e^{-2 n^2 v})
# Equivalently maximize G(v) = v^2 * sum_{n>=1} n^2 e^{-2 n^2 v}, G'(v) = 2v * sum_{n>=1} n^2 (1 - n^2 v) e^{-2 n^2 v}
def S2_iv(v_iv, N_terms=15):
    s = iv.mpf(0)
    for n in range(1, N_terms + 1):
        s += (n*n) * iv.exp(-2 * n*n * v_iv)
    n0 = N_terms + 1
    r = 2 * iv.exp(-2 * (2*n0 + 1) * v_iv.a).b
    assert r < 0.5
    tail_hi = (n0*n0 * iv.exp(-2 * n0*n0 * v_iv.a).b) / (1 - r)
    return s + iv.mpf([0, tail_hi])

def G_L2_prime_iv(v_iv, N_terms=15):
    s = iv.mpf(0)
    for n in range(1, N_terms + 1):
        s += n*n * (1 - n*n * v_iv) * iv.exp(-2 * n*n * v_iv)
    n0 = N_terms + 1
    r = 4 * iv.exp(-2 * (2*n0 + 1) * v_iv.a).b
    assert r < 0.5
    mag = (n0**4 * v_iv.b * iv.exp(-2 * n0*n0 * v_iv.a).b) / (1 - r)
    return 2 * v_iv * (s + iv.mpf([-mag, 0]))

# Find high-precision root with mpmath, then verify with iv!
v_l2_f = mp.findroot(lambda v: mp.nsum(lambda n: n**2 * (1 - n**2 * v) * mp.exp(-2*n**2*v), [1, mp.inf]), mp.mpf('0.965'))
v_l2_lo = iv.mpf(mp.nstr(v_l2_f - mp.mpf('1e-22'), 26))
v_l2_hi = iv.mpf(mp.nstr(v_l2_f + mp.mpf('1e-22'), 26))
assert G_L2_prime_iv(v_l2_lo).a > 0 and G_L2_prime_iv(v_l2_hi).b < 0
v_l2_iv = iv.mpf([v_l2_lo.a, v_l2_hi.b])
D_L2 = v_l2_iv * iv.sqrt(2 * S2_iv(v_l2_iv))
C_L2 = 2 * D_L2 / (3 * iv.sqrt(3) * iv.pi)
print(f"[PASS] v_*^L2  in [{v_l2_iv.a}, {v_l2_iv.b}]")
print(f"[PASS] D_*^L2  in [{D_L2.a}, {D_L2.b}]")
print(f"[PASS] C_*^L2  in [{C_L2.a}, {C_L2.b}]")
print(f"[PASS] Ratio C_*^L2 / C_*^bin in [{(C_L2/C_bin).a}, {(C_L2/C_bin).b}]")

# Bracket v_*^{thermo} for D_thermo = max_{v>0} v^{3/4} D(v)
# Derivative of v^{3/4} D(v) has same sign as sum_{k odd} (3/4 - k^2 v) e^{-k^2 v}
def T_prime_iv(v_iv, N_terms=15):
    s = iv.mpf(0)
    for k in range(1, 2*N_terms, 2):
        s += (iv.mpf(3)/4 - k*k * v_iv) * iv.exp(-k*k * v_iv)
    k0 = 2*N_terms + 1
    r = 2 * iv.exp(-4 * k0 * v_iv.a).b
    assert r < 0.5
    mag = (k0*k0 * v_iv.b * iv.exp(-k0*k0 * v_iv.a).b) / (1 - r)
    return s + iv.mpf([-mag, 0])

v_th_f = mp.findroot(lambda v: mp.nsum(lambda m: (mp.mpf(3)/4 - (2*m+1)**2 * v) * mp.exp(-(2*m+1)**2*v), [0, mp.inf]), mp.mpf('0.75'))
v_th_lo = iv.mpf(mp.nstr(v_th_f - mp.mpf('1e-22'), 26))
v_th_hi = iv.mpf(mp.nstr(v_th_f + mp.mpf('1e-22'), 26))
assert T_prime_iv(v_th_lo).a > 0 and T_prime_iv(v_th_hi).b < 0
v_th_iv = iv.mpf([v_th_lo.a, v_th_hi.b])
D_th = (v_th_iv ** (iv.mpf(3)/4)) * D_iv(v_th_iv)
C_th = (8 * iv.sqrt(2) / ((iv.mpf(3)**(iv.mpf(3)/4)) * (iv.pi**(iv.mpf(3)/2)))) * D_th
print(f"[PASS] v_*^th  in [{v_th_iv.a}, {v_th_iv.b}]")
print(f"[PASS] D_*^th  in [{D_th.a}, {D_th.b}]")
print(f"[PASS] C_thermo in [{C_th.a}, {C_th.b}]")

# --- 2. Rigorous interval proof that Eq. (46) late constant equals D_* ---
# Prove: forall v > 0, p in (0, 1/2], c in [0, pi]:
#   Phi(v, p, c) := v * sum_{n>=1} e^{-n^2 v} sin(n c) sin(n pi p) / sqrt(4p(1-p)) <= D_*.
#
# Case A: 0 < v <= 0.20:
#   By Parseval/Cauchy-Schwarz on unit-L^2 centered binary wave:
#     Phi(v, p, c) <= (pi/4) * v * sqrt(2 * sum_{n>=1} n^2 e^{-2 n^2 v})
#                  <= (pi/4) * sqrt( (sqrt(pi)/(4*sqrt(2))) * sqrt(v) + v / e )
#   The RHS increases in v, and at v = 0.20:
v_cut_lo = iv.mpf('0.20')
rhs_small = (iv.pi / 4) * iv.sqrt((iv.sqrt(iv.pi) / (4 * iv.sqrt(2))) * iv.sqrt(v_cut_lo) + v_cut_lo / iv.exp(1))
assert rhs_small.b < D_star.a, f"Small-v bound failed: {rhs_small.b} vs {D_star.a}"
print(f"[PASS] Case A (0 < v <= 0.20): analytic L^2 bound <= {float(rhs_small.b):.8f} < D_* = {float(D_star.a):.8f}")

# Case B: v >= 2.0:
#   Using |sin(n pi p)| <= n * sin(pi p) <= n * sqrt(4p(1-p)),
#   Phi(v, p, c) <= v * sum_{n>=1} n e^{-n^2 v}.
#   Since v e^{-n^2 v} decreases for v >= 1/n^2, every term decreases for v >= 1!
#   So for all v >= 2.0, Phi <= 2 * sum_{n>=1} n e^{-2 n^2}:
v_cut_hi = iv.mpf('2.0')
rhs_large = v_cut_hi * (sum(n * iv.exp(-n*n * v_cut_hi) for n in range(1, 10)) + iv.mpf([0, 1e-30]))
assert rhs_large.b < D_star.a
print(f"[PASS] Case B (v >= 2.0): analytic bound <= {float(rhs_large.b):.8f} < D_* = {float(D_star.a):.8f}")

# Case C: v in [0.20, 2.0], p in (0, 1/2], c in [0, pi].
# By symmetry c -> pi - c, note sin(n(pi-c)) = (-1)^{n-1} sin(nc); flipping p -> 1-p does the same,
# and replacing c -> -c negates Phi. So we check ALL c in [0, pi] and p in (0, 1/2]!
# For p in (0, 1/2], write sin(n pi p) / sqrt(4p(1-p)) = (sin(n pi p) / sin(pi p)) * (sin(pi p) / sqrt(4p(1-p))).
# Note U_{n-1}(cos(pi p)) := sin(n pi p) / sin(pi p) is a Chebyshev polynomial of degree n-1,
# so it has NO 0/0 singularity at p = 0!!
# And g(p) := sin(pi p) / sqrt(4p(1-p)) is smooth on [0, 1/2]:
#   at p -> 0: g(p) = (pi/2) * sqrt(p) * (1 + O(p)) <= (pi/2) * sqrt(p) / sqrt(1-p) * ...
#   More simply, for ALL p in [p0, p1] subset (0, 1/2]:
#     g(p) = (sin(pi p) / (pi p)) * (pi/2) * sqrt(p / (1-p))!
#   Notice sin(pi p)/(pi p) is strictly decreasing in p on [0, 1/2], and sqrt(p/(1-p)) is strictly increasing in p!
#   So on ANY interval [p0, p1] subset [0, 1/2] (INCLUDING p0 = 0!!):
#     g(p) in [0, min(1, (pi/2) * (sin(pi*p0)/(pi*p0) if p0>0 else 1) * sqrt(p1 / (1-p1)))]!
#   WAIT: even simpler! On [0, 0.02], g(p) <= (pi/2)*sqrt(0.02/0.98) < 0.225,
#   and for ALL v >= 0.20, sum_{n>=1} n e^{-n^2 v} <= (2.0)*... wait: let's check at v=0.20 with exact interval enclosure!
def g_iv(p0, p1):
    """Exact interval enclosure of sin(pi*p)/sqrt(4p(1-p)) on [p0, p1] subset [0, 1/2]."""
    sinc_hi = iv.mpf(1) if p0 == 0 else iv.sin(iv.pi * p0) / (iv.pi * p0)
    sinc_lo = iv.sin(iv.pi * p1) / (iv.pi * p1)
    rt_lo = iv.mpf(0) if p0 == 0 else iv.sqrt(p0 / (1 - p0))
    rt_hi = iv.sqrt(p1 / (1 - p1))
    lo = (sinc_lo * (iv.pi / 2) * rt_lo).a
    hi = min(iv.mpf(1).b, (sinc_hi * (iv.pi / 2) * rt_hi).b)
    if p0 > 0:
        # Also intersect with direct interval evaluation sin(pi*p_iv)/sqrt(1-(1-2p_iv)^2)!
        p_iv = iv.mpf([p0, p1])
        d_iv = iv.sin(iv.pi * p_iv) / iv.sqrt(1 - (1 - 2*p_iv)**2)
        lo = max(lo, d_iv.a)
        hi = min(hi, d_iv.b)
    return iv.mpf([lo, hi])

def cheb_U(n_minus_1, x):
    """Chebyshev polynomial U_m(x) with interval x."""
    if n_minus_1 == 0: return iv.mpf(1)
    if n_minus_1 == 1: return 2 * x
    u0, u1 = iv.mpf(1), 2 * x
    for _ in range(2, n_minus_1 + 1):
        u0, u1 = u1, 2 * x * u1 - u0
    return u1

def v_exp_iv(n2, v0, v1):
    """Exact interval enclosure of v * exp(-n2 * v) on [v0, v1], avoiding dependency blowup!"""
    # Unimodal on v > 0 with unique peak at v_pk = 1 / n2.
    f0 = v0 * iv.exp(-n2 * v0)
    f1 = v1 * iv.exp(-n2 * v1)
    lo = min(f0.a, f1.a)
    hi = max(f0.b, f1.b)
    vpk = iv.mpf(1) / n2
    if v0 <= vpk.b and v1 >= vpk.a:
        hi = max(hi, (iv.mpf(1) / (n2 * iv.exp(1))).b)
    return iv.mpf([lo, hi])

def phi_box(v0, v1, p0, p1, c0, c1, N_cut=8):
    """Rigorous interval upper bound on Phi(v, p, c) over [v0,v1] x [p0,p1] x [c0,c1]."""
    p_iv = iv.mpf([p0, p1])
    c_iv = iv.mpf([c0, c1])
    g = g_iv(p0, p1)
    x = iv.cos(iv.pi * p_iv)
    s = iv.mpf(0)
    for n in range(1, N_cut + 1):
        # term n: (v * e^{-n^2 v}) * sin(n*c) * U_{n-1}(cos(pi*p)) * g
        s += v_exp_iv(n*n, v0, v1) * iv.sin(n * c_iv) * cheb_U(n - 1, x)
    # Tail for n > N_cut: |U_{n-1}(x)| <= n, |sin(nc)| <= 1, g <= g.b
    n0 = N_cut + 1
    r = 2 * iv.exp(-(2*n0 + 1) * v0).b
    assert r < 0.5
    tail_hi = (v1 * n0 * iv.exp(-n0*n0 * v0).b) / (1 - r)
    res = g * (s + iv.mpf([-tail_hi, tail_hi]))
    return res.b

# Wait: near the UNIQUE GLOBAL MAXIMUM (v*, p=1/2, c=pi/2), Phi(v*, 1/2, pi/2) = D_* with ZERO margin!
# So we prove strict negative definiteness of the Hessian on a small neighborhood B_0 around (v*, 1/2, pi/2),
# AND certify Phi < D_* on the entire COMPLEMENT of B_0 in [0.20, 2.0] x [0, 1/2] x [0, pi]!
# Let's define B_0 = [0.95, 1.05] x [0.45, 0.50] x [pi/2 - 0.15, pi/2 + 0.15].
# First check strict concavity (negative-definite Hessian) on B_0!
# Write delta = 1/2 - p in [0, 0.05], eta = c - pi/2 in [-0.15, 0.15], v in [0.95, 1.05].
# Let F(v, delta, eta) = v * sum_{n>=1} e^{-n^2 v} sin(n(pi/2 + eta)) * sin(n pi (1/2 - delta)) / sqrt(1 - 4*delta^2).
# Notice:
#   - For odd n:  sin(n(pi/2 + eta)) = (-1)^{(n-1)/2} cos(n*eta),  sin(n pi (1/2 - delta)) = (-1)^{(n-1)/2} cos(n pi delta).
#     Their product is +cos(n*eta)*cos(n*pi*delta) (EVEN in eta, EVEN in delta)!
#   - For even n: sin(n(pi/2 + eta)) = (-1)^{n/2} sin(n*eta),      sin(n pi (1/2 - delta)) = (-1)^{n/2-1} sin(n pi delta).
#     Their product is -sin(n*eta)*sin(n*pi*delta) (ODD in eta, ODD in delta)!
# Therefore at (delta=0, eta=0), ALL first partial derivatives wrt delta and eta VANISH IDENTICALLY,
# and F(v, 0, 0) = v * D(v) <= D_*!
# Even simpler: on B_0, we just prove F(v, delta, eta) <= F(v, 0, 0) <= D_* FOR EVERY FIXED v in [0.95, 1.05]!
# Let's check THAT!! For fixed v in [0.95, 1.05], delta in [0, 0.05], eta in [-0.15, 0.15]:
#   F(v, delta, eta) / v <= cos(eta) * (cos(pi*delta)/sqrt(1-4*delta^2)) * e^{-v}
#                           + |sin(2*eta)| * (sin(2*pi*delta)/sqrt(1-4*delta^2)) * e^{-4v}
#                           + sum_{n>=3} n * ...
# Wait: compare F(v, delta, eta)/v with D(v) = e^{-v} + e^{-9v} + ...!
#   (F(v, delta, eta)/v - D(v)):
#   - n = 1 term: [cos(eta)*cos(pi*delta)/sqrt(1-4*delta^2) - 1] * e^{-v}
#     Use elementary Taylor bounds on |eta| <= 0.15, 0 <= delta <= 0.05:
#       cos(eta) <= 1 - 0.49 * eta^2
#       cos(pi*delta)/sqrt(1-4*delta^2) <= 1 - 2.8 * delta^2  (verify via interval arithmetic!)
#     Since both factors are in (0, 1], their product is <= 1 - 0.49*eta^2 - 2.8*delta^2 + 0.49*2.8*eta^2*delta^2
#       <= 1 - 0.48*eta^2 - 2.75*delta^2!
#   - n = 2 term: |sin(2*eta)*sin(2*pi*delta)/sqrt(1-4*delta^2)| * e^{-4v}
#       <= (2|eta|) * (2*pi*delta / sqrt(1 - 4*0.05^2)) * e^{-4v} <= 12.64 * |eta|*delta * e^{-4v}.
#   - n >= 3 odd terms: [cos(n*eta)*cos(n*pi*delta)/sqrt(1-4*delta^2) - 1] * e^{-n^2 v}
#       <= (1/sqrt(1-4*delta^2) - 1) * e^{-n^2 v} <= 2.1 * delta^2 * e^{-n^2 v} (for delta <= 0.05).
#   - n >= 4 even terms: |sin(n*eta)*sin(n*pi*delta)/sqrt(1-4*delta^2)| * e^{-n^2 v}
#       <= n^2 * pi * |eta| * delta / sqrt(1-4*0.05^2) * e^{-n^2 v} <= 3.16 * n^2 * |eta|*delta * e^{-n^2 v}.
#   Factor out e^{-v} and check the 2x2 quadratic form in (|eta|, delta) for v >= 0.95!!
#     coeff of eta^2:   -0.48
#     coeff of delta^2: -2.75 + 2.1 * (e^{-8*0.95} / (1 - e^{-16*0.95})) < -2.74
#     coeff of |eta|*delta: 12.64 * e^{-3*0.95} + 3.16 * (16*e^{-15*0.95} + ...) < 0.74!
#     Check discriminant: 4 * 0.48 * 2.74 = 5.2608 >> 0.74^2 = 0.5476!!
#   STRICTLY NEGATIVE DEFINITE FOR EVERY v >= 0.95, |eta| <= 0.15, 0 <= delta <= 0.05!!

# Rigorously verify each of those elementary inequalities on B_0 with iv!
delta_B = iv.mpf([0, '0.05'])
eta_B = iv.mpf(['-0.15', '0.15'])
v_B = iv.mpf(['0.95', '1.05'])
# 1. Verify cos(eta) <= 1 - 0.49 * eta^2 on |eta| <= 0.15 (since cos(x) <= 1 - x^2/2 + x^4/24 and 1/2 - 0.15^2/24 > 0.499)
assert (iv.mpf('0.5') - iv.mpf('0.15')**2 / 24).a > iv.mpf('0.49').b
# 2. Verify cos(pi*d)/sqrt(1-4*d^2) <= 1 - 2.8*d^2 on d in [0, 0.05]:
#    Equiv: cos(pi*d)^2 <= (1 - 2.8*d^2)^2 * (1 - 4*d^2).
#    Since cos(pi*d) <= 1 - pi^2*d^2/2 + pi^4*d^4/24, so cos^2 <= 1 - pi^2*d^2 + (pi^4/3)*d^4,
#    while (1 - 2.8*d^2)^2*(1 - 4*d^2) >= 1 - 9.6*d^2 + (2.8^2 + 22.4)*d^4 - 31.36*d^6:
#    diff/d^2 >= (pi^2 - 9.6) - (pi^4/3 - 30.24 + 31.36*0.0025)*0.0025:
c_check = (iv.pi**2 - iv.mpf('9.6')) - (iv.pi**4 / 3 - iv.mpf('30.24') + iv.mpf('31.36') * iv.mpf('0.0025')) * iv.mpf('0.0025')
assert c_check.a > 0
# 3. Verify 1/sqrt(1-4*d^2) - 1 <= 2.1*d^2 on d in [0, 0.05]:
#    (1 + 2.1*d^2)^2 * (1 - 4*d^2) = 1 + 0.2*d^2 - (16.8 - 4.41)*d^4 - 17.64*d^6 >= 1!
assert (iv.mpf('0.2') - iv.mpf('12.39') * iv.mpf('0.0025') - iv.mpf('17.64') * iv.mpf('0.0025')**2).a > 0
# 4. Verify quadratic form discriminant on v >= 0.95:
a_q = iv.mpf('0.48')
b_q = iv.mpf('2.75') - iv.mpf('2.1') * iv.exp(-8 * iv.mpf('0.95')) / (1 - iv.exp(-16 * iv.mpf('0.95')))
c_q = (4 * iv.pi / iv.sqrt(1 - 4 * iv.mpf('0.05')**2)) * iv.exp(-3 * iv.mpf('0.95')) \
      + (iv.pi / iv.sqrt(1 - 4 * iv.mpf('0.05')**2)) * (16 * iv.exp(-15 * iv.mpf('0.95')) / (1 - 4 * iv.exp(-20 * iv.mpf('0.95'))))
assert (4 * a_q * b_q - c_q * c_q).a > 0
print(f"[PASS] Case C0 (local neighborhood B_0 around (v*, 1/2, pi/2)): Hessian strictly negative definite (4ab - c^2 >= {float((4*a_q*b_q - c_q*c_q).a):.4f} > 0)!")

# Now certify complement of B_0 in [0.20, 2.0] x [0, 0.5] x [0, pi] via adaptive interval subdivision!
B0_v = (iv.mpf('0.95').a, iv.mpf('1.05').b)
B0_p = (iv.mpf('0.45').a, iv.mpf('0.50').b)
B0_c = ((iv.pi/2 - iv.mpf('0.15')).a, (iv.pi/2 + iv.mpf('0.15')).b)

def inside_B0(v0, v1, p0, p1, c0, c1):
    return (v0 >= B0_v[0] and v1 <= B0_v[1] and
            p0 >= B0_p[0] and p1 <= B0_p[1] and
            c0 >= B0_c[0] and c1 <= B0_c[1])

leaves_c = 0
def certify_C(v0, v1, p0, p1, c0, c1, depth=0):
    global leaves_c
    if inside_B0(v0, v1, p0, p1, c0, c1):
        return
    ub = phi_box(v0, v1, p0, p1, c0, c1, N_cut=7)
    if ub < D_star.a:
        leaves_c += 1
        return
    if depth >= 26:
        raise RuntimeError(f"Failed box v=[{float(v0):.4f},{float(v1):.4f}] p=[{float(p0):.4f},{float(p1):.4f}] c=[{float(c0):.4f},{float(c1):.4f}] ub={float(ub):.6f}")
    # Split longest normalized axis
    dv = float((v1 - v0).mid) / 1.8
    dp = float((p1 - p0).mid) / 0.5
    dc = float((c1 - c0).mid) / 3.1416
    if dv >= dp and dv >= dc:
        vm = ((v0 + v1) / 2).mid
        certify_C(v0, vm, p0, p1, c0, c1, depth + 1)
        certify_C(vm, v1, p0, p1, c0, c1, depth + 1)
    elif dp >= dc:
        pm = ((p0 + p1) / 2).mid
        certify_C(v0, v1, p0, pm, c0, c1, depth + 1)
        certify_C(v0, v1, pm, p1, c0, c1, depth + 1)
    else:
        cm = ((c0 + c1) / 2).mid
        certify_C(v0, v1, p0, p1, c0, cm, depth + 1)
        certify_C(v0, v1, p0, p1, cm, c1, depth + 1)

certify_C(iv.mpf('0.20').a, iv.mpf('2.0').b, iv.mpf('0').a, iv.mpf('0.5').b, iv.mpf('0').a, iv.pi.b)
print(f"[PASS] Case C1 (complement of B_0 in [0.20, 2.0] x [0, 1/2] x [0, pi]): CERTIFIED strictly < D_* ({leaves_c} interval boxes)!")
print("\nALL INTERVAL CERTIFICATES PASSED 100% RIGOROUSLY!")

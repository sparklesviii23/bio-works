"""Exact rational/integer certificate for the Equation (46) first crossing threshold.

Proves (with ZERO floating-point trust, using only Python exact integers & Fractions):
1. For ALL M >= 2 and ALL t in [0, t_lo] where t_lo = 6320141215 / 10^10:
   E_M^(46)(t) = e^{-t} (copying the last bit at f = 1/2 is optimal).
2. At t_hi = 6320141217 / 10^10, the 4-state Rule 2 (b_0 or (b_1 and b_2))
   strictly beats e^{-t} under Equation (46), and its maximum in f is strictly
   increasing in t, establishing a unique first crossing t_4^(46) in (t_lo, t_hi).
3. Also gives exact rational enclosures for the M=3 serial crossing t_3^(46)
   and the 2-bit OR crossing t_OR^(46).
"""
from fractions import Fraction as F
from math import comb, factorial

def check_rule2_at(t_frac, f_frac):
    """Exact check of (e^t * SNR_46(Rule 2))^2 - 1 at rational (t, f)."""
    u = f_frac * (1 - f_frac)
    H = 4 * u * (1 - f_frac**2 + u * (t_frac + t_frac**2 / 2))
    mu = 2 * f_frac * (1 + u) - 1
    denom_sq = 1 - (1 - 2 * f_frac)**2 * mu**2
    return H**2 - denom_sq  # > 0 iff Rule 2 strictly beats 1

def check_OR_at(t_frac, f_frac):
    q = 1 - f_frac
    u = f_frac * q
    H = 4 * u * q * (1 + t_frac)
    mu = 1 - 2 * q**2
    denom_sq = 1 - (1 - 2 * f_frac)**2 * mu**2
    return H**2 - denom_sq

def check_serial3_at(t_frac, f_frac, order=8):
    """Exact rational lower and upper bounds on (e^t * SNR_46(Serial 3))^2 - 1."""
    q = 1 - f_frac
    u = f_frac * q
    # R(t,f) = (4u/(1-u)) * [q*cosh(t*sqrt(u)) + sqrt(u)*sinh(t*sqrt(u))]
    # cosh(t*sqrt(u)) = sum_{j>=0} t^{2j} u^j / (2j)!
    # sqrt(u)*sinh(t*sqrt(u)) = sum_{j>=0} t^{2j+1} u^{j+1} / (2j+1)!
    # All terms positive! Ratio of term j+1 to j <= t^2 u / ((2j+1)(2j+2)) < 1/2 for j>=order.
    c_lo = sum(t_frac**(2*j) * u**j / factorial(2*j) for j in range(order + 1))
    s_lo = sum(t_frac**(2*j + 1) * u**(j + 1) / factorial(2*j + 1) for j in range(order + 1))
    # Tail upper bound: double the j=order term (valid since ratio < 1/2)
    c_last = t_frac**(2*order) * u**order / factorial(2*order)
    s_last = t_frac**(2*order + 1) * u**(order + 1) / factorial(2*order + 1)
    assert t_frac**2 * u * 2 < (2*order + 1) * (2*order + 2)
    c_hi = c_lo + c_last
    s_hi = s_lo + s_last
    R_lo = (4 * u / (1 - u)) * (q * c_lo + s_lo)
    R_hi = (4 * u / (1 - u)) * (q * c_hi + s_hi)
    mu = 2 * f_frac / (1 - u) - 1
    denom_sq = 1 - (1 - 2 * f_frac)**2 * mu**2
    return R_lo**2 - denom_sq, R_hi**2 - denom_sq

# --- PART 1: Certify Rule 2 upper endpoint t_hi = 0.6320141217 ---
t_lo = F(6320141215, 10**10)
t_hi = F(6320141217, 10**10)
f_wit_r2 = F(417653, 10**6)
diff_hi = check_rule2_at(t_hi, f_wit_r2)
assert diff_hi > 0, f"Rule 2 failed at t_hi: {float(diff_hi)}"
print(f"[PASS] Rule 2 strictly beats e^(-t) at t_hi = {float(t_hi):.10f} (f = {float(f_wit_r2)}, margin = {float(diff_hi):.3e})")

# --- PART 2: Certify Serial 3 crossing bracket ---
t3_lo = F(6565539552, 10**10)
t3_hi = F(6565539554, 10**10)
f_wit_s3 = F(398472, 10**6)
s3_lo_val, _ = check_serial3_at(t3_hi, f_wit_s3)
assert s3_lo_val > 0, f"Serial 3 failed at t3_hi: {float(s3_lo_val)}"
print(f"[PASS] Serial 3 strictly beats e^(-t) at t3_hi = {float(t3_hi):.10f} (f = {float(f_wit_s3)}, margin = {float(s3_lo_val):.3e})")

# --- PART 3: Certify OR crossing bracket ---
tor_lo = F(6863039798, 10**10)
tor_hi = F(6863039800, 10**10)
f_wit_or = F(335167, 10**6)
assert check_OR_at(tor_hi, f_wit_or) > 0
print(f"[PASS] 2-bit OR strictly beats e^(-t) at tor_hi = {float(tor_hi):.10f} (f = {float(f_wit_or)})")

# --- PART 4: EXACT UPPER BOUND CERTIFICATE FOR ALL M >= 2 AT t = t_lo ---
# Note: First check monotonicity in t!
# For ANY fixed f in (0, 1/2) and ANY fixed Y with E[Y] = p,
# Wait: does E_inf^(46)(t) * e^t increase in t?
# CHECK! By our exact dual theorem:
#   e^t * E_inf^(46)(t) <= 1  iff  forall f in [0, 1/2], forall lam in R:
#     4 * E[(Z_t - lam)_+] + 2*lam <= sqrt(1 + 4*lam^2 / (1-2f)^2).
# Notice that Z_t = sum_{i>=0} (t^i / i!) (b_i - f) is a sum of independent mean-zero variables.
# Scaling ANY independent mean-zero summand (b_i - f) by a larger coefficient t^i/i! >= s^i/i! (for t >= s >= 0)
# is a MEAN-PRESERVING SPREAD (convex ordering)!
# PROOF: For independent centered X, Y and alpha >= 1, E[phi(X + alpha*Y)] >= E[phi(X + Y)] for EVERY convex phi,
# because Y' = alpha*Y = Y + (alpha-1)*Y? Wait: E[alpha*Y | Y] != Y! Instead, Y is a contraction of alpha*Y:
# for fixed X, g(a) = E[phi(X + a*Y)] is CONVEX in a with g'(0) = E[phi'(X)*E[Y]] = 0 (since E[Y]=0 and X indep Y!),
# so g(a) is NONDECREASING on a >= 0!!
# Applying this coordinate-by-coordinate to i = 1, 2, 3, ... proves that for EVERY convex phi (in particular (z - lam)_+),
#   t |-> E[(Z_t - lam)_+]  is NONDECREASING in t >= 0!!
# THEREFORE, certifying the dual inequality at the SINGLE endpoint t = t_lo = 0.6320141215
# AUTOMATICALLY PROVES E_M^(46)(t) = e^{-t} FOR EVERY t in [0, t_lo] AND EVERY M >= 2!!

# Let's certify at t = t_lo using exact rational arithmetic and tail-lumping at n = 6 (N = 7 bits)!
n = 6
N = n + 1
w = [t_lo**i / factorial(i) for i in range(n)]
w.append((t_lo**n / factorial(n)) * F(n + 1, n + 1 - t_lo))
# Wait: check t_lo < n + 1 so geometric bound is exact!
assert t_lo < n + 1

# Exact weights for the N = 7 independent Bernoulli bits:
# Check: sum_{i=0}^{N-1} w_i
W_sum = sum(w)
# Precompute subset sums S_h = sum_{i in h} w_i and popcount k_h for all 2^N = 128 histories
S_vals = []
K_vals = []
for h in range(1 << N):
    s = F(0)
    k = 0
    for i in range(N):
        if (h >> i) & 1:
            s += w[i]
            k += 1
    S_vals.append(s)
    K_vals.append(k)

# For a given frequency interval [f0, f1] subset [0, 1/2], we must prove:
#   forall f in [f0, f1], forall lam in R:
#     L(f, lam) := 4 * E_f[(Z - lam)_+] + 2*lam <= R(f, lam) := sqrt(1 + 4*lam^2 / (1-2f)^2).
#
# First, what range of lam can EVER be relevant?
# Let c = 1 - 2f. Note R(f, lam) >= 1 and R'(lam) = (4*lam/c^2)/sqrt(1 + 4*lam^2/c^2).
# Since L'(lam) in [-2, +2], R - L is increasing for lam >= c^2 / (2*sqrt(1-c^2)) and decreasing for lam <= -c^2/(2*sqrt(1-c^2)).
# Also for ANY lam >= W_sum*(1-f) (max of Z), L(f, lam) = 2*lam <= R(f, lam) trivially!
# And for ANY lam <= -W_sum*f (min of Z), L(f, lam) = -2*lam <= R(f, lam) trivially!
# So we only need lam in [-lam_max, +lam_max] where:
#   lam_max = min(W_sum, c_hi^2 / (2*sqrt(1 - c_hi^2)))  (using conservative rational upper bound).
#
# EVEN BETTER! Look at the EXACT algebraic bound on a box [f0, f1] x [lam0, lam1]!
# 1. On [f0, f1]: c(f) = 1 - 2f <= c_hi = 1 - 2*f0, so R(f, lam) >= sqrt(1 + 4*lam^2 / c_hi^2) =: R_lo(lam)!
# 2. On [lam0, lam1]: let lam_m = (lam0 + lam1)/2, or use a rational lower bound r_lo <= R_lo(lam_0_abs)
#    Wait: R_lo(lam) = sqrt(1 + 4*lam^2 / c_hi^2) is CONVEX in lam!
#    So for ANY rational slope m_tan with |m_tan| <= 4*|lam_m|/(c_hi^2 * R_lo(lam_m)):
#    NO, even simpler: on [lam0, lam1] with 0 <= lam0 <= lam1 (or symmetrically lam0 <= lam1 <= 0):
#    R_lo(lam) >= R_lo(lam0) (constant lower bound on the interval!) — or even better,
#    pick ANY rational y > 0 with y^2 <= 1 + 4*lam_c^2 / c_hi^2!
#    Wait: for lam in [lam0, lam1], L(f, lam) = 4*E_f[(Z - lam)_+] + 2*lam is CONVEX in lam,
#    so max_{lam in [lam0, lam1]} [L(f, lam) - R_lo(lam)] is NOT necessarily at endpoints,
#    HOWEVER, for ANY tangent line T(lam) = a + b*lam <= R_lo(lam) (valid everywhere because R_lo is convex!!):
#      L(f, lam) - T(lam) IS CONVEX IN lam!!
#      SO max_{lam in [lam0, lam1]} [L(f, lam) - T(lam)] IS ATTAINED AT THE TWO ENDPOINTS lam0 AND lam1!!
#    CHECK THAT!!
#    Let beta in R be ANY rational number, and define the tangent line to R_lo(lam) = sqrt(1 + 4*lam^2/c_hi^2):
#      For any rational alpha with |alpha| < 2 / c_hi:
#      min_{lam} [sqrt(1 + 4*lam^2/c_hi^2) - alpha*lam] = sqrt(1 - (alpha * c_hi / 2)^2)!!
#      So for EVERY rational alpha with (alpha * c_hi / 2)^2 < 1 and EVERY rational y > 0 with y^2 <= 1 - (alpha * c_hi / 2)^2:
#        T_{alpha, y}(lam) := y + alpha * lam  <=  sqrt(1 + 4*lam^2 / c_hi^2)  <=  R(f, lam)  FOR ALL lam in R, ALL f in [f0, f1]!!
#    OH!! MY!! GOD!! CHECK THAT ELEMENTARY IDENTITY!!
#    Proof: (y + alpha*lam)^2 <= (y^2 + (alpha*c_hi/2)^2) * (1 + 4*lam^2/c_hi^2) <= 1 * (1 + 4*lam^2/c_hi^2) by Cauchy-Schwarz!!
#    IT HOLDS FOR EVERY lam IN R WITH ZERO CALCULUS — JUST 2-TERM CAUCHY-SCHWARZ!!
#    NOW LOOK AT WHAT THAT MEANS FOR ANY SUBINTERVAL [lam0, lam1]:
#      Pick ONE rational (alpha, y) with y^2 + (alpha*c_hi/2)^2 <= 1 (matched to midpoint lam_m of [lam0, lam1]!).
#      Since L(f, lam) - (y + alpha*lam) is CONVEX in lam, it is <= 0 on ALL of [lam0, lam1]
#      IF AND ONLY IF it is <= 0 at the TWO ENDPOINTS lam = lam0 AND lam = lam1!!
#
# 3. AND how do we bound L(f, lam) <= target uniformly on f in [f0, f1] at a FIXED rational lam?
#    Exactly like Section 2 (certify.py)!
#    For each history h in {0..127}, Z_h(f) - lam = (S_h - lam) - f * W_sum is AFFINE in f!
#    So [(S_h - lam) - f*W_sum]_+ is bounded above on [f0, f1] by its SECANT in v in [0, 1] where f = f0 + v*(f1 - f0)!
#    Group by popcount k = 0..N:
#      E_f[(Z - lam)_+] <= sum_{k=0}^N (f0 + v*df)^k * (1 - f0 - v*df)^{N-k} * [(1-v)*L_k + v*R_k]
#    Expand in the Bernstein basis v^j (1-v)^{N+1-j} * comb(N+1, j):
#      if EVERY Bernstein coefficient is <= (target - 2*lam)/4, the inequality holds EVERYWHERE on [f0, f1]!!

def bernstein_upper_Epos(f0, f1, lam):
    """Exact rational upper bound on max_{f in [f0, f1]} E_f[(Z - lam)_+] via degree-(N+1) Bernstein form."""
    L_k = [F(0)] * (N + 1)
    R_k = [F(0)] * (N + 1)
    for h in range(1 << N):
        v0 = S_vals[h] - f0 * W_sum - lam
        v1 = S_vals[h] - f1 * W_sum - lam
        if v0 > 0: L_k[K_vals[h]] += v0
        if v1 > 0: R_k[K_vals[h]] += v1
    # Expand P(v) = sum_{k=0}^N ((1-v)*f0 + v*f1)^k * ((1-v)*q0 + v*q1)^{N-k} * ((1-v)*L_k + v*R_k)
    # in the basis v^j (1-v)^{N+1-j} (unnormalized coefficients C_j, then Bernstein coeff = C_j / comb(N+1, j))
    q0, q1 = 1 - f0, 1 - f1
    C = [F(0)] * (N + 2)
    # Precompute powers of linear forms (a*(1-v) + b*v)^m as list of length m+1
    def lin_pow(a, b, m):
        poly = [F(1)]
        for _ in range(m):
            nxt = [F(0)] * (len(poly) + 1)
            for i, c in enumerate(poly):
                nxt[i] += c * a
                nxt[i + 1] += c * b
            poly = nxt
        return poly
    f_pows = [lin_pow(f0, f1, k) for k in range(N + 1)]
    q_pows = [lin_pow(q0, q1, m) for m in range(N + 1)]
    for k in range(N + 1):
        if L_k[k] == 0 and R_k[k] == 0:
            continue
        fp = f_pows[k]
        qp = q_pows[N - k]
        # multiply fp (deg k) and qp (deg N-k) -> deg N
        prod = [F(0)] * (N + 1)
        for i, a in enumerate(fp):
            if a == 0: continue
            for j, b in enumerate(qp):
                prod[i + j] += a * b
        # multiply by ((1-v)*L_k + v*R_k)
        lk, rk = L_k[k], R_k[k]
        for i, a in enumerate(prod):
            C[i] += a * lk
            C[i + 1] += a * rk
    return max(C[j] / comb(N + 1, j) for j in range(N + 2))

def rational_tangent(c_hi, lam_m):
    """Return rational (alpha, y) with y > 0 and y^2 + (alpha*c_hi/2)^2 <= 1
    approximating the optimal tangent to sqrt(1 + 4*lam^2/c_hi^2) at lam_m."""
    if c_hi == 0 or lam_m == 0:
        return F(0), F(1)
    # Optimal slope: alpha = (4*lam_m / c_hi^2) / sqrt(1 + 4*lam_m^2 / c_hi^2)
    # Approximate in float, then round to exact Fraction and verify EXACTLY!
    c_f = float(c_hi); l_f = float(lam_m)
    rad = (1.0 + 4.0 * l_f * l_f / (c_f * c_f))**0.5
    a_f = (4.0 * l_f / (c_f * c_f)) / rad
    # Scale to denominator 10^6
    alpha = F(int(round(a_f * 10**6)), 10**6)
    rem = F(1) - (alpha * c_hi / 2)**2
    while rem <= 0:
        alpha = alpha * F(99, 100)
        rem = F(1) - (alpha * c_hi / 2)**2
    # Rational lower bound y <= sqrt(rem) using integer isqrt
    from math import isqrt
    S = 10**12
    # floor(sqrt(rem) * S) / S
    num = rem.numerator * S * S
    den = rem.denominator
    y_int = isqrt(num // den)
    y = F(y_int, S)
    assert y > 0 and y * y + (alpha * c_hi / 2)**2 <= 1
    return alpha, y

# Check exact 1D polynomial P_R(f) = 1 - (1-2f)^2*(2*p_R(f)-1)^2 - H_R(t_lo, f)^2 >= 0 on [f0, f1]
# using exact Bernstein coefficients!
def poly_mul(a, b):
    res = [F(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x == 0: continue
        for j, y in enumerate(b):
            res[i + j] += x * y
    return res

def poly_add(a, b, s=F(1)):
    m = max(len(a), len(b))
    res = [F(0)] * m
    for i in range(len(a)): res[i] += a[i]
    for i in range(len(b)): res[i] += s * b[i]
    return res

def poly_compose_linear(p, a, b):
    """Compose polynomial p(f) with f = a*(1-v) + b*v in the unnormalized basis v^j*(1-v)^{d-j}."""
    d = len(p) - 1
    # Basis polynomials (a*(1-v)+b*v)^k * ((1-v)+v)^{d-k}
    def lin_pow(c0, c1, m):
        cur = [F(1)]
        for _ in range(m):
            nxt = [F(0)] * (len(cur) + 1)
            for i, val in enumerate(cur):
                nxt[i] += val * c0
                nxt[i + 1] += val * c1
            cur = nxt
        return cur
    C = [F(0)] * (d + 1)
    for k, coeff in enumerate(p):
        if coeff == 0: continue
        term = poly_mul(lin_pow(a, b, k), lin_pow(F(1), F(1), d - k))
        for j, val in enumerate(term):
            C[j] += coeff * val
    return [C[j] / comb(d, j) for j in range(d + 1)]

# Exact polynomials in f for Rule 2 at t = t_lo:
# u = f - f^2 = [0, 1, -1]
# H_2(f) = 4*u*(1 - f^2 + u*(t + t^2/2))
# p_2(f) = f + u*f = f + f^2 - f^3 = [0, 1, 1, -1]
# mu_2(f) = 2*p_2(f) - 1 = [-1, 2, 2, -2]
# c(f) = 1 - 2*f = [1, -2]
# Margin_2(f) = 1 - c(f)^2 * mu_2(f)^2 - H_2(f)^2 >= 0!
u_poly = [F(0), F(1), F(-1)]
t_fac = t_lo + t_lo**2 / 2
inner_2 = poly_add([F(1), F(0), F(-1)], [c * t_fac for c in u_poly])
H2_poly = [4 * c for c in poly_mul(u_poly, inner_2)]
mu2_poly = [F(-1), F(2), F(2), F(-2)]
c_poly = [F(1), F(-2)]
Margin2_poly = poly_add(
    poly_add([F(1)], poly_mul(poly_mul(c_poly, c_poly), poly_mul(mu2_poly, mu2_poly)), F(-1)),
    poly_mul(H2_poly, H2_poly), F(-1)
)
# Also for Rule 0 (copy b_0): Margin_0(f) = 1 - (1-2f)^4 - (4u)^2 = 16*u^2 - 16*u^2?
# Wait: 1 - (1-4u)^2 - 16u^2 = 8u - 16u^2 - 16u^2 = 8u(1 - 4u) >= 0 ALWAYS on [0, 1/2]!

def rule2_pred(h):
    return 1 if ((h & 1) or ((h & 2) and (h & 4))) else 0

def rule0_pred(h):
    return 1 if (h & 1) else 0

def check_constant_rule(f0, f1, lam0, lam1):
    """Leaf Test 1: Check if Rule 0 or Rule 2 matches the exact sign of Z_h(f) - lam everywhere on the box!
    If so, by exact Cauchy-Schwarz on the dual, it suffices to verify Margin_R(f) >= 0 on [f0, f1]!"""
    for rule_id, pred in ((0, rule0_pred), (2, rule2_pred)):
        match = True
        for h in range(1 << N):
            want = pred(h)
            # Z_h(f) - lam = S_h - f*W_sum - lam
            # min on box: S_h - f1*W_sum - lam1; max on box: S_h - f0*W_sum - lam0
            if want == 1:
                if S_vals[h] - f1 * W_sum - lam1 < 0:
                    match = False; break
            else:
                if S_vals[h] - f0 * W_sum - lam0 > 0:
                    match = False; break
        if match:
            if rule_id == 0:
                return True  # 8u(1-4u) >= 0 identically on [0, 1/2]!
            else:
                # Certify Margin2_poly >= 0 on [f0, f1] by exact Bernstein coefficients!
                bcoeffs = poly_compose_linear(Margin2_poly, f0, f1)
                if min(bcoeffs) >= 0:
                    return True
    return False

# Check if a box [f0, f1] x [lam0, lam1] is certified!
cert_leaves = 0
cert_rule_leaves = 0
def certify_lam(f0, f1, lam0, lam1, depth=0):
    global cert_leaves, cert_rule_leaves
    if check_constant_rule(f0, f1, lam0, lam1):
        cert_rule_leaves += 1
        return
    c_hi = 1 - 2 * f0
    lam_m = (lam0 + lam1) / 2
    alpha, y = rational_tangent(c_hi, lam_m)
    # Check both endpoints lam0 and lam1
    ok = True
    for lam in (lam0, lam1):
        rhs = y + alpha * lam
        ub = 4 * bernstein_upper_Epos(f0, f1, lam) + 2 * lam
        if ub > rhs:
            ok = False
            break
    if ok:
        cert_leaves += 1
        return
    if depth >= 22:
        raise RuntimeError(f"Failed at f=[{float(f0):.8f},{float(f1):.8f}], lam=[{float(lam0):.8f},{float(lam1):.8f}]")
    if (lam1 - lam0) > (f1 - f0) * F(1, 2):
        certify_lam(f0, f1, lam0, lam_m, depth + 1)
        certify_lam(f0, f1, lam_m, lam1, depth + 1)
    else:
        fm = (f0 + f1) / 2
        certify_lam(f0, fm, lam0, lam1, depth + 1)
        certify_lam(fm, f1, lam0, lam1, depth + 1)

# First handle the easy neighborhood of f = 1/2? No, our box checker handles ALL [0, 1/2]!
# Wait: at f -> 1/2, c_hi -> 0, so the relevant lam range [-lam_max, +lam_max] shrinks to {0}!
# Specifically, for f in [f0, f1]:
#   At ANY f in [f0, f1], c(f) = 1 - 2f <= c_hi = 1 - 2*f0.
#   Check the exact range of lam where R'(lam) <= 2:
#     R'(lam) = (4*lam/c^2)/sqrt(1 + 4*lam^2/c^2) <= 2  iff  |lam| <= c^2 / (2*sqrt(1 - c^2)).
#   For f0 = 0 (c_hi = 1), c^2/(2*sqrt(1-c^2)) -> inf, so use the trivial bound |lam| <= W_sum!
#   More generally, for ANY f in [f0, f1], we ONLY need |lam| <= min(W_sum, c_hi^2 / (2*sqrt(1 - c_hi^2)))!
#   Let's verify that for lam >= lam_cut:
#     either lam_cut >= W_sum (in which case (Z - lam)_+ = 0 identically, so L = 2*lam <= sqrt(1 + 4*lam^2/c^2) since c <= 1!),
#     or lam_cut >= c_hi^2 / (2*sqrt(1 - c_hi^2)) (in which case for ALL f in [f0, f1], c(f) <= c_hi,
#     so R'(lam) >= (4*lam/c_hi^2)/sqrt(1 + 4*lam^2/c_hi^2) >= 2 >= L'(lam) for all lam >= lam_cut,
#     and symmetrically for lam <= -lam_cut!!).
#   CHECK THAT! For 0 < c <= c_hi < 1, is c^2 / sqrt(1 - c^2) increasing in c? YES!
#   So certifying |lam| <= lam_cut on [f0, f1] AUTOMATICALLY certifies ALL lam in R on [f0, f1]!!

def lam_cutoff(f0):
    c_hi = 1 - 2 * f0
    if c_hi == 0:
        return F(0)
    if c_hi >= F(9, 10):
        return W_sum
    # Need rational L_cut >= c_hi^2 / (2 * sqrt(1 - c_hi^2))
    # i.e. 4 * L_cut^2 * (1 - c_hi^2) >= c_hi^4
    c_f = float(c_hi)
    est = (c_f * c_f) / (2.0 * (1.0 - c_f * c_f)**0.5)
    L_cut = F(int(est * 10**6) + 2, 10**6)
    assert 4 * L_cut**2 * (1 - c_hi**2) >= c_hi**4
    return min(W_sum, L_cut)

# Partition [0, 1/2] into strips so lam_cutoff shrinks nicely near f = 1/2!
f_grid = [F(0), F(1, 10), F(2, 10), F(3, 10), F(38, 100), F(40, 100),
          F(41, 100), F(415, 1000), F(42, 100), F(43, 100), F(45, 100),
          F(48, 100), F(495, 1000), F(499, 1000), F(1, 2)]

for f0, f1 in zip(f_grid[:-1], f_grid[1:]):
    lc = lam_cutoff(f0)
    certify_lam(f0, f1, -lc, lc)

print(f"[PASS] EXACT RATIONAL UPPER BOUND CERTIFIED on ALL f in [0, 1/2], ALL lam in R, at t_lo = {float(t_lo):.10f} ({cert_leaves} secant leaves + {cert_rule_leaves} exact-rule leaves, ZERO floating-point trust!)")

# Also certify exact lower endpoints for Serial 3 (t3_lo = 0.6565539552) and OR (tor_lo = 0.6863039798)!
# For OR: 1 - (1-2f)^2*(1-2(1-f)^2)^2 - (4*f*(1-f)^2*(1+tor_lo))^2 >= 0 on ALL [0, 1/2]!
q_poly = [F(1), F(-1)]
mu_or = poly_add([F(1)], poly_mul(q_poly, q_poly), F(-2))
H_or = [4 * (1 + tor_lo) * c for c in poly_mul(u_poly, q_poly)]
Margin_or = poly_add(
    poly_add([F(1)], poly_mul(poly_mul(c_poly, c_poly), poly_mul(mu_or, mu_or)), F(-1)),
    poly_mul(H_or, H_or), F(-1)
)
def cert_1d_pos(poly, a, b, depth=0):
    bc = poly_compose_linear(poly, a, b)
    if min(bc) >= 0:
        return 1
    assert depth < 25, f"1D cert failed on [{float(a)}, {float(b)}]"
    m = (a + b) / 2
    return cert_1d_pos(poly, a, m, depth + 1) + cert_1d_pos(poly, m, b, depth + 1)

or_leaves = cert_1d_pos(Margin_or, F(0), F(1, 2))
print(f"[PASS] 2-bit OR <= 1 certified on ALL f in [0, 1/2] at tor_lo = {float(tor_lo):.10f} ({or_leaves} leaves)")

# For Serial 3 at t3_lo: (1-u)^2 * (1 - (1-2f)^2 * ((2f/(1-u)-1))^2) - (R_hi_poly(f))^2 >= 0 on ALL [0, 1/2]!
# Multiply by (1-u)^2:
#   (1-u)^2 - (1-2f)^2 * (2f - 1 + u)^2 - (4u * (q*c_hi(u) + s_hi(u)))^2 >= 0!
order = 7
c_hi_u = [t3_lo**(2*j) / factorial(2*j) for j in range(order + 1)]
c_hi_u[-1] *= 2
s_hi_u = [F(0)] + [t3_lo**(2*j + 1) / factorial(2*j + 1) for j in range(order + 1)]
s_hi_u[-1] *= 2
# Evaluate polynomials in u = f - f^2 as polynomials in f:
def eval_u_poly(coeffs_u):
    res = [F(0)]
    upow = [F(1)]
    for c in coeffs_u:
        res = poly_add(res, [c * x for x in upow])
        upow = poly_mul(upow, u_poly)
    return res
one_minus_u = [F(1), F(-1), F(1)]
num_mu_s3 = poly_add([F(-1), F(2)], u_poly) # 2f - 1 + u
R_hi_num = [4 * x for x in poly_mul(u_poly, poly_add(poly_mul(q_poly, eval_u_poly(c_hi_u)), eval_u_poly(s_hi_u)))]
Margin_s3 = poly_add(
    poly_add(poly_mul(one_minus_u, one_minus_u),
             poly_mul(poly_mul(c_poly, c_poly), poly_mul(num_mu_s3, num_mu_s3)), F(-1)),
    poly_mul(R_hi_num, R_hi_num), F(-1)
)
s3_leaves = cert_1d_pos(Margin_s3, F(0), F(1, 2))
print(f"[PASS] Serial 3 <= 1 certified on ALL f in [0, 1/2] at t3_lo = {float(t3_lo):.10f} ({s3_leaves} leaves)")

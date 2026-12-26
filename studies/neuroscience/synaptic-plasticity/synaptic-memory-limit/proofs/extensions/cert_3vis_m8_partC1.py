"""
Formal 25-digit mpmath.iv Interval Arithmetic Certifier for Theorem B2, Case 3 (Part C1):
ALL 6-edge 3-visible + 5-hidden M = 8 weight-monotone graphs with md != C and u_* <= 0.040.

Proof structure (100% rigorous, zero matrix exponentials):
  1. For any 3-state trace with md != C, let x = s_opp / F_md >= 0, p0 = pi_md, c = pi_C.
     Using exact flux balance and K/J^2 = (1+s_opp)*F_md + s_a*s_b = 1/(4*u_*), we have:
       - bA <= pen(x) * <g2, F(A_*) w>_pi, where pen(x) = 1 - x / (7*(1+x)),
       - Var(w) = 4*c*(1-c),
       - Var(g2) <= max_{r in {2/7, 12/7}} [1 - (24/49)*p0 - (2*c - 1 + r*p0)^2],
       - F_md >= F_min(x, u0) from (x + 1/4)*F^2 + (1/2)*F + 1/4 >= 1/(4*u0),
       - K/F_md^2 <= K_rat(x, u0) = x + 1/4 + 1/(2*F_min) + 1/(4*F_min^2),
       - 2*v/F_md >= 1/p0 + (1 + 2*x)/max(c, 1 - p0 - c),
       - ratio = det2 / v^2 <= 4 * K_rat / (p0 * c * (1-p0-c) * (2*v/F_md)^2),
       - ||F(A_*)|| <= min(N0, sqrt(1 + u0 * ratio / (1 - ratio))) with N0 = (1 - 0.642*u0)^{-1}.
     Every single factor is monotone non-decreasing in u_* <= u0 = 0.040.
  2. Analytical outer cuts close: x >= 0.220, c outside [0.387, 0.613], p0 >= 0.104,
     Strip (a) (x <= 0.03, p0 <= 0.02), and Strip (b) (x in [0.03, 0.22], p0 <= 0.008).
  3. 25-digit mpmath.iv branch-and-bound certifies the compact remainder [0, 0.22] x [0.008, 0.104] x [0.387, 0.613].
"""
import time
import mpmath as mp

mp.mp.dps = 30
iv = mp.iv
iv.dps = 25

t0 = time.time()
u0 = iv.mpf('0.040')
N0 = 1 / (1 - iv.mpf('0.642') * u0)


def Krat_iv(x_iv):
    A = x_iv + iv.mpf('0.25')
    Fmin = (-iv.mpf('0.5') + iv.sqrt(iv.mpf('0.25') + A * (1 / u0 - 1))) / (2 * A)
    return x_iv + iv.mpf('0.25') + iv.mpf('0.5') / Fmin + iv.mpf('0.25') / (Fmin ** 2)


print("=== Theorem B2 Case 3 (Part C1: md != C, ALL u_* <= 0.040) — 25-digit mpmath.iv ===")

# Step 1: Outer analytical cuts
pen_cut = (1 - iv.mpf('0.220') / (7 * iv.mpf('1.220'))) * N0
c_cut = iv.sqrt(4 * iv.mpf('0.387') * iv.mpf('0.613')) * N0
p0_cut = iv.sqrt(1 - (iv.mpf(24) / 49) * iv.mpf('0.104')) * N0
assert pen_cut.b < 1 and c_cut.b < 1 and p0_cut.b < 1
print(f"  Outer cuts (< 1): x>=0.220 -> {float(pen_cut.b):.8f}, "
      f"c not in [0.387,0.613] -> {float(c_cut.b):.8f}, "
      f"p0>=0.104 -> {float(p0_cut.b):.8f} [CERTIFIED]")

# Step 2: Analytical boundary strips near p0 = 0
c_lo = iv.mpf('0.387')
p0_nb = iv.mpf('0.020')
min_prod = (1 - c_lo) * (c_lo - p0_nb)
R_slope = 4 * Krat_iv(iv.mpf('0.030')) / min_prod
R_max = R_slope * p0_nb
lhs = u0 * R_slope / (1 - R_max)
assert lhs.b < (iv.mpf(24) / 49).a
print(f"  Strip (a) x<=0.030, p0<=0.020: u0*R_slope/(1-R_max) <= {float(lhs.b):.8f} < 24/49 = {24/49:.8f} [CERTIFIED]")

p0_s = iv.mpf('0.008')
min_prod_s = (1 - c_lo) * (c_lo - p0_s)
R_max_s = (4 * Krat_iv(iv.mpf('0.220')) / min_prod_s) * p0_s
nrm_s = iv.sqrt(1 + u0 * R_max_s / (1 - R_max_s))
pen_s = 1 - iv.mpf('0.030') / (7 * iv.mpf('1.030'))
assert (pen_s * nrm_s).b < 1
print(f"  Strip (b) x in [0.030,0.220], p0<=0.008: pen*nrm <= {float((pen_s*nrm_s).b):.8f} < 1 [CERTIFIED]")


def eval_3d_iv(xb, p0b, cb):
    pen = 1 - iv.mpf(xb.a) / (7 * (1 + iv.mpf(xb.a)))
    Krat = Krat_iv(iv.mpf(xb.b))
    po = 1 - p0b - cb
    if po.b <= 0:
        return mp.mpf(0)
    p_prod = cb * po
    p_max_hi = max(cb.b, po.b)
    inv_sum_lo = 1 / iv.mpf(p0b.b) + (1 + 2 * iv.mpf(xb.a)) / iv.mpf(p_max_hi)
    r_ub = 4 * Krat / (iv.mpf(p0b.a) * iv.mpf(p_prod.a) * (inv_sum_lo ** 2))
    nrm_ub = N0.b
    if r_ub.b < mp.mpf('0.99'):
        n2 = iv.sqrt(1 + u0 * r_ub / (1 - r_ub)).b
        if n2 < nrm_ub:
            nrm_ub = n2
    c4 = 1 - (2 * cb - 1) ** 2
    vg1 = 1 - (iv.mpf(24) / 49) * p0b - (2 * cb - 1 + (iv.mpf(2) / 7) * p0b) ** 2
    vg2 = 1 - (iv.mpf(24) / 49) * p0b - (2 * cb - 1 + (iv.mpf(12) / 7) * p0b) ** 2
    vg_hi = max(mp.mpf(0), vg1.b, vg2.b)
    c4_hi = max(mp.mpf(0), c4.b)
    return (pen * iv.sqrt(iv.mpf(c4_hi) * iv.mpf(vg_hi)) * iv.mpf(nrm_ub)).b


stk = [(iv.mpf(['0', '0.220']), iv.mpf(['0.008', '0.104']), iv.mpf(['0.387', '0.613']))]
leaves = 0
mx = mp.mpf(0)
while stk:
    xb, p0b, cb = stk.pop()
    if xb.b <= mp.mpf('0.030') and p0b.b <= mp.mpf('0.020'):
        leaves += 1
        continue
    ub = eval_3d_iv(xb, p0b, cb)
    if ub < 1:
        leaves += 1
        if ub > mx:
            mx = ub
        continue
    wx = (xb.b - xb.a) / mp.mpf('0.22')
    wp = (p0b.b - p0b.a) / mp.mpf('0.10')
    wc = (cb.b - cb.a) / mp.mpf('0.23')
    if wx >= wp and wx >= wc:
        m = (xb.a + xb.b) / 2
        stk.append((iv.mpf([xb.a, m]), p0b, cb))
        stk.append((iv.mpf([m, xb.b]), p0b, cb))
    elif wp >= wc:
        m = (p0b.a + p0b.b) / 2
        stk.append((xb, iv.mpf([p0b.a, m]), cb))
        stk.append((xb, iv.mpf([m, p0b.b]), cb))
    else:
        m = (cb.a + cb.b) / 2
        stk.append((xb, p0b, iv.mpf([cb.a, m])))
        stk.append((xb, p0b, iv.mpf([m, cb.b])))

print(f"  Compact 3D core: 100% CERTIFIED in {time.time()-t0:.2f}s ({leaves} boxes, max UB = {float(mx):.10f} < 1)!")
print("ALL PART C1 (md != C, u_* <= 0.040) CHECKS PASSED!")

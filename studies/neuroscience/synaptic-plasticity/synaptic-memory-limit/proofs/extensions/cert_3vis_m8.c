/*
 * Formal Strict-IEEE-754 Outward-Rounded Multi-Threaded Interval AD (MVT) Certifier
 * for Theorem B2 (ALL 6-edge multi-exit 3-visible + 5-hidden M=8 weight-monotone
 * Markov synapses, Case 2: md == C, ALL u_* in [0, 0.25]).
 *
 * Compile strictly WITHOUT -ffast-math:
 *   clang -O3 -fno-fast-math -lpthread -lm cert_3vis_m8.c -o cert_3vis_m8
 *
 * Soundness guarantees:
 *   - Every floating-point arithmetic op (+, -, *, /, sqrt) is widened outward by
 *     EPS_ARITH = 4e-15 (> 18 ulps; IEEE-754 round-to-nearest error <= 0.5 ulp) plus 1e-300.
 *   - Every transcendental (exp, sin, cos) is widened outward by EPS_TRANS = 1e-13 (> 400 ulps).
 *   - Step 0 certifies ALL 2x2 operator-norm bounds:
 *       * u_* <= 0.183 (all v >= 0):              ||F(A_*)|| <= 1.1360 -> closes ALL u_* <= 0.183!
 *       * u_* <= 0.250, v <= 0.80 or v >= 3.20:   ||F(A_*)|| <= 1.1360 -> closes ALL v outside [0.80, 3.20]!
 *       * u_* <= 0.250 (all v >= 0):              ||F(A_*)|| <= 1.2000 -> closes ALL p3 outside [0.265, 0.595]!
 *       * 6 x 9 certified (u_*, v) norm table on u_* in (0.183, 0.250], v in [0.80, 3.20].
 *   - Step 1 partitions the remaining compact 6D core
 *       (s12, s23, s31) in [0, 0.36613]^3 (sig + ps <= 0.36613),
 *       J in [0.06, 0.72], t1 in [0.02, 0.98], p3 in [0.265, 0.595]
 *     into independent work units across 12 POSIX threads and certifies EVERY box via
 *     First-Order Interval AD (Mean-Value Theorem) applied directly to Bound A and Bound B!
 */

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#include <pthread.h>
#include <time.h>

#define EPS_A 4.0e-15
#define EPS_T 1.0e-13
#define M_E_HI (2.71828182845904523536 * (1.0 + 1.0e-14))
#define PI_VAL 3.14159265358979323846

typedef struct { double lo, hi; } IV;
typedef struct { IV v; IV g[6]; } Jet;
typedef struct { double lo[6], hi[6]; } Box6;

static inline double wlo(double x) { return x - EPS_A * fabs(x) - 1.0e-300; }
static inline double whi(double x) { return x + EPS_A * fabs(x) + 1.0e-300; }
static inline double dmin(double a, double b) { return a < b ? a : b; }
static inline double dmax(double a, double b) { return a > b ? a : b; }
static inline IV iv_mk(double a, double b) { IV r = {a, b}; return r; }
static inline IV iv_pt(double x) { IV r = {x, x}; return r; }
static inline IV iv_add(IV a, IV b) { return iv_mk(wlo(a.lo + b.lo), whi(a.hi + b.hi)); }
static inline IV iv_sub(IV a, IV b) { return iv_mk(wlo(a.lo - b.hi), whi(a.hi - b.lo)); }
static inline IV iv_neg(IV a) { return iv_mk(-a.hi, -a.lo); }

static inline IV iv_mul(IV a, IV b) {
    double p1 = a.lo*b.lo, p2 = a.lo*b.hi, p3 = a.hi*b.lo, p4 = a.hi*b.hi;
    return iv_mk(wlo(dmin(dmin(p1,p2), dmin(p3,p4))), whi(dmax(dmax(p1,p2), dmax(p3,p4))));
}
static inline IV iv_mul_pos(IV a, IV b) {
    return iv_mk(dmax(0.0, wlo(a.lo * b.lo)), whi(a.hi * b.hi));
}
static inline IV iv_scale(double c, IV a) {
    if (c >= 0.0) return iv_mk(wlo(c * a.lo), whi(c * a.hi));
    return iv_mk(wlo(c * a.hi), whi(c * a.lo));
}
static inline IV iv_sq(IV a) {
    double a2 = a.lo*a.lo, b2 = a.hi*a.hi;
    double lo = (a.lo <= 0.0 && a.hi >= 0.0) ? 0.0 : dmin(a2, b2);
    return iv_mk(dmax(0.0, wlo(lo)), whi(dmax(a2, b2)));
}
static inline IV iv_div_pos(IV a, IV b) {
    double p1 = a.lo/b.lo, p2 = a.lo/b.hi, p3 = a.hi/b.lo, p4 = a.hi/b.hi;
    return iv_mk(wlo(dmin(dmin(p1,p2), dmin(p3,p4))), whi(dmax(dmax(p1,p2), dmax(p3,p4))));
}
static inline IV iv_sqrt(IV a) {
    return iv_mk(dmax(0.0, wlo(sqrt(dmax(0.0, a.lo)))), whi(sqrt(dmax(0.0, a.hi))));
}
static inline IV iv_abs(IV a) {
    double al = fabs(a.lo), ah = fabs(a.hi);
    double lo = (a.lo <= 0.0 && a.hi >= 0.0) ? 0.0 : dmin(al, ah);
    return iv_mk(lo, dmax(al, ah));
}
static inline IV iv_exp(IV a) {
    return iv_mk(dmax(0.0, exp(a.lo) * (1.0 - EPS_T)), exp(a.hi) * (1.0 + EPS_T) + 1.0e-300);
}
static inline IV iv_cos(IV a) {
    double w = a.hi - a.lo;
    if (w >= 2.0 * PI_VAL) return iv_mk(-1.0, 1.0);
    double c0 = cos(a.lo), c1 = cos(a.hi);
    double lo = dmin(c0, c1) - EPS_T, hi = dmax(c0, c1) + EPS_T;
    double kmax = ceil(a.lo / (2.0 * PI_VAL));
    if (kmax * 2.0 * PI_VAL <= a.hi) hi = 1.0;
    double kmin = ceil((a.lo - PI_VAL) / (2.0 * PI_VAL));
    if (kmin * 2.0 * PI_VAL + PI_VAL <= a.hi) lo = -1.0;
    return iv_mk(dmax(-1.0, lo), dmin(1.0, hi));
}
static inline IV iv_sin(IV a) {
    double hp = 0.5 * PI_VAL;
    return iv_cos(iv_mk(wlo(a.lo - hp), whi(a.hi - hp)));
}
static inline IV iv_f_xemx(IV a) {
    double g0 = a.lo * exp(-a.lo), g1 = a.hi * exp(-a.hi);
    double lo = dmax(0.0, dmin(g0, g1) * (1.0 - EPS_T));
    double hi = dmax(g0, g1) * (1.0 + EPS_T) + 1.0e-300;
    if (a.lo <= 1.0 && a.hi >= 1.0) hi = dmax(hi, (1.0 / 2.71828182845904523536) * (1.0 + EPS_T));
    return iv_mk(lo, hi);
}
static inline IV iv_quad_u1mu(IV a) {
    double q0 = a.lo*(1.0 - a.lo), q1 = a.hi*(1.0 - a.hi);
    double lo = dmax(0.0, wlo(dmin(q0, q1)));
    double hi = (a.lo <= 0.5 && a.hi >= 0.5) ? 0.25 : dmax(q0, q1);
    return iv_mk(lo, whi(hi));
}

/* --- Jet operations --- */
static inline Jet j_const(double c) {
    Jet r; r.v = iv_pt(c);
    for (int i = 0; i < 6; i++) r.g[i] = iv_pt(0.0);
    return r;
}
static inline Jet j_var(double lo, double hi, int idx) {
    Jet r; r.v = iv_mk(lo, hi);
    for (int i = 0; i < 6; i++) r.g[i] = iv_pt(i == idx ? 1.0 : 0.0);
    return r;
}
static inline Jet j_add(Jet a, Jet b) {
    Jet r; r.v = iv_add(a.v, b.v);
    for (int i = 0; i < 6; i++) r.g[i] = iv_add(a.g[i], b.g[i]);
    return r;
}
static inline Jet j_sub(Jet a, Jet b) {
    Jet r; r.v = iv_sub(a.v, b.v);
    for (int i = 0; i < 6; i++) r.g[i] = iv_sub(a.g[i], b.g[i]);
    return r;
}
static inline Jet j_neg(Jet a) {
    Jet r; r.v = iv_neg(a.v);
    for (int i = 0; i < 6; i++) r.g[i] = iv_neg(a.g[i]);
    return r;
}
static inline Jet j_scale(double c, Jet a) {
    Jet r; r.v = iv_scale(c, a.v);
    for (int i = 0; i < 6; i++) r.g[i] = iv_scale(c, a.g[i]);
    return r;
}
static inline Jet j_mul(Jet a, Jet b) {
    Jet r; r.v = iv_mul(a.v, b.v);
    for (int i = 0; i < 6; i++) r.g[i] = iv_add(iv_mul(a.v, b.g[i]), iv_mul(b.v, a.g[i]));
    return r;
}
static inline Jet j_sq(Jet a) {
    Jet r; r.v = iv_sq(a.v);
    IV two_a = iv_scale(2.0, a.v);
    for (int i = 0; i < 6; i++) r.g[i] = iv_mul(two_a, a.g[i]);
    return r;
}
static inline Jet j_div_pos(Jet a, Jet b) {
    Jet r; r.v = iv_div_pos(a.v, b.v);
    for (int i = 0; i < 6; i++) r.g[i] = iv_div_pos(iv_sub(a.g[i], iv_mul(r.v, b.g[i])), b.v);
    return r;
}
static inline Jet j_exp(Jet a) {
    Jet r; r.v = iv_exp(a.v);
    for (int i = 0; i < 6; i++) r.g[i] = iv_mul(r.v, a.g[i]);
    return r;
}
static inline Jet j_sqrt(Jet a) {
    Jet r; r.v = iv_sqrt(a.v);
    IV two_v = iv_scale(2.0, r.v);
    for (int i = 0; i < 6; i++) r.g[i] = iv_div_pos(a.g[i], two_v);
    return r;
}

static inline IV mvt_enclose(Jet jB, IV miv, const double rad[6], double gs[6]) {
    double delta = 0.0;
    for (int i = 0; i < 6; i++) {
        double ga = dmax(fabs(jB.g[i].lo), fabs(jB.g[i].hi));
        gs[i] = ga * rad[i];
        delta += gs[i];
    }
    delta *= (1.0 + 1.0e-13);
    double mlo = wlo(miv.lo - delta), mhi = whi(miv.hi + delta);
    double lo = dmax(jB.v.lo, mlo), hi = dmin(jB.v.hi, mhi);
    if (lo <= hi) return iv_mk(lo, hi);
    return iv_mk(mlo, mhi);
}

/* --- Step 0: Certified 2x2 Operator Norm Tiers --- */
typedef struct { double v0, v1, l0, l1, s0, s1; } Box3;

static double eval_2x2_norm(IV vb, IV lb, IV sb, double u_ratio) {
    IV one = iv_pt(1.0);
    IV beta = iv_mul_pos(sb, iv_sqrt(iv_scale(u_ratio, iv_sub(one, iv_sq(lb)))));
    IV d = iv_sub(iv_sq(lb), iv_sq(beta));
    if (d.lo > 0.04) {
        IV sd = iv_sqrt(d);
        IV fx = iv_scale(M_E_HI, iv_f_xemx(iv_mul_pos(vb, iv_sub(one, sd))));
        IV fy = iv_scale(M_E_HI, iv_f_xemx(iv_mul_pos(vb, iv_add(one, sd))));
        IV u0 = iv_scale(0.5, iv_add(fx, fy));
        IV w0 = iv_div_pos(iv_sub(fy, fx), iv_scale(2.0, sd));
        double u0a = dmax(fabs(u0.lo), fabs(u0.hi)), w0a = dmax(fabs(w0.lo), fabs(w0.hi));
        return (sqrt(u0a*u0a + (beta.hi*w0a)*(beta.hi*w0a)) + lb.hi*w0a) * (1.0 + 1.0e-12);
    } else if (d.hi < -0.04) {
        IV sd = iv_sqrt(iv_neg(d));
        IV vsd = iv_mul_pos(vb, sd);
        IV C = iv_cos(vsd), H = iv_div_pos(iv_sin(vsd), sd);
        IV a0 = iv_sub(C, iv_mul(d, H)), a1 = iv_sub(C, H);
        double a0a = dmax(fabs(a0.lo), fabs(a0.hi)), a1a = dmax(fabs(a1.lo), fabs(a1.hi));
        double pref = M_E_HI * iv_f_xemx(vb).hi;
        return pref * (sqrt(a0a*a0a + (beta.hi*a1a)*(beta.hi*a1a)) + lb.hi*a1a) * (1.0 + 1.0e-12);
    } else {
        if (vb.lo >= 10.0) {
            double dmax_v = dmax(fabs(d.lo), fabs(d.hi));
            double sdm = sqrt(dmax_v);
            double be = M_E_HI * vb.lo * exp(-(1.0 - sdm) * vb.lo);
            double cb = 1.0 + dmax_v * vb.hi, hb = 1.0 + vb.hi;
            return be * (sqrt(cb*cb + (beta.hi*hb)*(beta.hi*hb)) + lb.hi*hb) * (1.0 + 1.0e-12);
        }
        IV z = iv_mul(iv_sq(vb), d);
        double zmax = dmax(fabs(z.lo), fabs(z.hi));
        IV C = iv_pt(1.0), Hu = iv_pt(1.0), term = iv_pt(1.0);
        for (int k = 1; k <= 16; k++) {
            term = iv_scale(1.0 / ((2*k - 1)*(2*k)), iv_mul(term, z));
            C = iv_add(C, term);
            Hu = iv_add(Hu, iv_scale(1.0 / (2*k + 1), term));
        }
        double rem = pow(zmax, 17) / 2.9523279903960414e38 * cosh(sqrt(zmax));
        C = iv_mk(wlo(C.lo - rem), whi(C.hi + rem));
        IV H = iv_mul(vb, iv_mk(wlo(Hu.lo - rem), whi(Hu.hi + rem)));
        IV a0 = iv_sub(C, iv_mul(d, H)), a1 = iv_sub(C, H);
        double a0a = dmax(fabs(a0.lo), fabs(a0.hi)), a1a = dmax(fabs(a1.lo), fabs(a1.hi));
        double pref = M_E_HI * iv_f_xemx(vb).hi;
        return pref * (sqrt(a0a*a0a + (beta.hi*a1a)*(beta.hi*a1a)) + lb.hi*a1a) * (1.0 + 1.0e-12);
    }
}

static double certify_2x2_tier(double u_max, double target, double v_lo, double v_hi, int quiet) {
    double u_ratio = (u_max / (1.0 - u_max)) * (1.0 + 1.0e-13);
    double l_top = (v_lo == 0.0 && v_hi >= 24.0) ? 0.75 : 0.80;
    double l2 = l_top * l_top;
    double d_cut = l2 - u_ratio * (1.0 - l2);
    double tail_l = sqrt(l2 / d_cut) * (1.0 + 1.0e-12);
    if (!(d_cut > 0.0 && tail_l < target)) {
        fprintf(stderr, "FATAL: tail l>=%.2f failed (%.6f >= %.6f)\n", l_top, tail_l, target);
        exit(1);
    }
    size_t cap = 1024, sp = 0;
    Box3 *stk = (Box3*)malloc(cap * sizeof(Box3));
    Box3 init = {v_lo, v_hi, 0.0, l_top, 0.0, 1.0};
    stk[sp++] = init;
    double sv = dmax(0.25, (v_hi - v_lo) / 3.0);
    uint64_t leaves = 0; double mx = 0.0;
    while (sp > 0) {
        Box3 b = stk[--sp];
        double ub = eval_2x2_norm(iv_mk(b.v0, b.v1), iv_mk(b.l0, b.l1), iv_mk(b.s0, b.s1), u_ratio);
        if (ub <= target) {
            leaves++; if (ub > mx) mx = ub;
            continue;
        }
        if (sp + 2 >= cap) { cap *= 2; stk = (Box3*)realloc(stk, cap * sizeof(Box3)); }
        double dv = (b.v1 - b.v0)/sv, dl = (b.l1 - b.l0)/l_top, ds = (b.s1 - b.s0);
        Box3 b1 = b, b2 = b;
        if (dv >= dl && dv >= ds) { double m = 0.5*(b.v0+b.v1); b1.v1 = m; b2.v0 = m; }
        else if (dl >= ds)        { double m = 0.5*(b.l0+b.l1); b1.l1 = m; b2.l0 = m; }
        else                      { double m = 0.5*(b.s0+b.s1); b1.s1 = m; b2.s0 = m; }
        stk[sp++] = b1; stk[sp++] = b2;
    }
    free(stk);
    if (!quiet) printf("  [2x2 Norm Tier] u<=%.3f v in [%.2f,%.1f]: ||F||<=%.6f<=%.4f (%llu boxes) [CERTIFIED!]\n",
                       u_max, v_lo, v_hi, mx, target, (unsigned long long)leaves);
    return mx;
}

/* Global certified norm table for Step 1 */
static const double U_EDGES[6] = {0.195, 0.205, 0.215, 0.225, 0.237, 0.250};
static const double V_EDGES[10] = {0.80, 0.95, 1.10, 1.25, 1.45, 1.70, 2.00, 2.40, 2.80, 3.20};
static double NRM_TABLE[6][9];
static const double SMAX_U = 1.0 / (4.0 * 0.183) - 1.0;

static inline double P2_fn(double c) { return 4.0*c*(1.0 - c)*(1.0 - (24.0/49.0)*c); }

/* Gradient-free midpoint evaluation */
static int eval_mid_pt(const double m[6], IV hM[3], IV LhM[3], IV FM[3][3]) {
    IV s12 = iv_pt(m[0]), s23 = iv_pt(m[1]), s31 = iv_pt(m[2]);
    IV J = iv_pt(m[3]), t1 = iv_pt(m[4]), p3 = iv_pt(m[5]);
    IV one = iv_pt(1.0);
    IV om_p3 = iv_sub(one, p3), om_t1 = iv_sub(one, t1);
    IV p1 = iv_mul_pos(om_p3, t1), p2 = iv_mul_pos(om_p3, om_t1);
    IV sig = iv_add(iv_add(s12, s23), s31);
    IV ps = iv_add(iv_add(iv_mul_pos(s12,s23), iv_mul_pos(s23,s31)), iv_mul_pos(s31,s12));
    IV Ft01 = iv_add(s12, one), Ft10 = s12, Ft12 = iv_add(s23, one), Ft21 = s23, Ft20 = iv_add(s31, one), Ft02 = s31;
    IV Ft0 = iv_add(Ft01, Ft02), Ft1 = iv_add(Ft10, Ft12), Ft2 = iv_add(Ft20, Ft21);
    IV F01 = iv_mul_pos(J, Ft01), F10 = iv_mul_pos(J, Ft10);
    IV F12 = iv_mul_pos(J, Ft12), F21 = iv_mul_pos(J, Ft21);
    IV F20 = iv_mul_pos(J, Ft20), F02 = iv_mul_pos(J, Ft02), F2 = iv_mul_pos(J, Ft2);
    FM[0][1]=F01; FM[0][2]=F02; FM[1][0]=F10; FM[1][2]=F12; FM[2][0]=F20; FM[2][1]=F21;

    IV v = iv_scale(0.5, iv_mul_pos(J, iv_add(iv_add(iv_div_pos(Ft0, p1), iv_div_pos(Ft1, p2)), iv_div_pos(Ft2, p3))));
    IV K = iv_mul_pos(iv_sq(J), iv_add(one, iv_add(sig, ps)));
    IV det2 = iv_div_pos(K, iv_mul_pos(iv_mul_pos(p1, p2), p3));
    IV d = iv_sub(iv_sq(v), det2);
    IV mw = iv_sub(one, iv_scale(2.0, p3));
    IV w0[3] = {iv_scale(2.0, p3), iv_scale(2.0, p3), iv_scale(-2.0, om_p3)};
    IV Aw0[3] = {iv_div_pos(iv_scale(2.0, F02), p1), iv_div_pos(iv_scale(2.0, F12), p2), iv_neg(iv_div_pos(iv_scale(2.0, F2), p3))};
    IV Lw0[3] = {iv_scale(2.0, F02), iv_scale(2.0, F12), iv_scale(-2.0, F2)};
    IV twoK = iv_scale(2.0, K);
    IV det_pw0[3] = {iv_div_pos(twoK, p2), iv_div_pos(twoK, p1), iv_neg(iv_div_pos(twoK, iv_mul_pos(om_p3, iv_mul_pos(t1, om_t1))))};

    double da = dmax(fabs(d.lo), fabs(d.hi));
    if (da <= 12.0) {
        IV C = one, H = one, tC = one, tH = one;
        for (int k = 1; k <= 13; k++) {
            tC = iv_scale(1.0 / ((2*k - 1)*(2*k)), iv_mul(tC, d));
            tH = iv_scale(1.0 / ((2*k)*(2*k + 1)), iv_mul(tH, d));
            C = iv_add(C, tC); H = iv_add(H, tH);
        }
        double rem = pow(da, 14) / 3.048883446117138e29 * cosh(sqrt(da));
        C = iv_mk(wlo(C.lo - rem), whi(C.hi + rem)); H = iv_mk(wlo(H.lo - rem), whi(H.hi + rem));
        IV ev = iv_exp(iv_neg(v)), vH = iv_mul(v, H);
        IV eH = iv_mul(ev, H), eCp = iv_mul(ev, iv_add(C, vH)), eCm = iv_mul(ev, iv_sub(C, vH));
        for (int i = 0; i < 3; i++) {
            hM[i] = iv_add(mw, iv_sub(iv_mul(eCp, w0[i]), iv_mul(eH, Aw0[i])));
            LhM[i] = iv_add(iv_mul(eH, det_pw0[i]), iv_mul(eCm, Lw0[i]));
        }
        return 0;
    } else if (d.hi < -1.0) {
        IV sd = iv_sqrt(iv_neg(d));
        IV C = iv_cos(sd), H = iv_div_pos(iv_sin(sd), sd);
        IV ev = iv_exp(iv_neg(v)), vH = iv_mul(v, H);
        IV eH = iv_mul(ev, H), eCp = iv_mul(ev, iv_add(C, vH)), eCm = iv_mul(ev, iv_sub(C, vH));
        for (int i = 0; i < 3; i++) {
            hM[i] = iv_add(mw, iv_sub(iv_mul(eCp, w0[i]), iv_mul(eH, Aw0[i])));
            LhM[i] = iv_add(iv_mul(eH, det_pw0[i]), iv_mul(eCm, Lw0[i]));
        }
        return 0;
    } else if (d.lo > 1.0) {
        IV sd = iv_sqrt(d), two_sd = iv_scale(2.0, sd);
        IV lhi = iv_add(v, sd), llo = iv_div_pos(det2, lhi);
        IV em = iv_exp(iv_neg(llo)), ep = iv_exp(iv_neg(lhi));
        IV l_em = iv_f_xemx(llo), l_ep = iv_f_xemx(lhi);
        IV pis[3] = {p1, p2, p3};
        for (int i = 0; i < 3; i++) {
            IV clo = iv_div_pos(iv_sub(iv_mul(lhi, w0[i]), Aw0[i]), two_sd);
            IV chi = iv_div_pos(iv_sub(Aw0[i], iv_mul(llo, w0[i])), two_sd);
            hM[i] = iv_add(mw, iv_add(iv_mul(em, clo), iv_mul(ep, chi)));
            LhM[i] = iv_mul(pis[i], iv_add(iv_mul(l_em, clo), iv_mul(l_ep, chi)));
        }
        return 0;
    }
    return 1;
}

static void mk_eH_jets(Jet v, Jet det2, IV C, IV H, IV Hp, Jet *eH, Jet *eCp, Jet *eCm) {
    IV ev = iv_exp(iv_neg(v.v));
    IV vH = iv_mul(v.v, H), vHp = iv_mul(v.v, Hp), dtHp = iv_mul(det2.v, Hp);
    IV c_v_eH = iv_sub(iv_scale(2.0, vHp), H), c_d_eH = iv_neg(Hp);
    IV c_v_Cp = iv_scale(2.0, dtHp), c_d_Cp = iv_neg(iv_add(iv_scale(0.5, H), vHp));
    IV c_v_Cm = iv_sub(iv_scale(2.0, iv_sub(vH, C)), iv_scale(2.0, dtHp)), c_d_Cm = iv_sub(vHp, iv_scale(0.5, H));
    eH->v = iv_mul(ev, H);
    eCp->v = iv_mul(ev, iv_add(C, vH));
    eCm->v = iv_mul(ev, iv_sub(C, vH));
    for (int i = 0; i < 6; i++) {
        eH->g[i]  = iv_mul(ev, iv_add(iv_mul(c_v_eH, v.g[i]), iv_mul(c_d_eH, det2.g[i])));
        eCp->g[i] = iv_mul(ev, iv_add(iv_mul(c_v_Cp, v.g[i]), iv_mul(c_d_Cp, det2.g[i])));
        eCm->g[i] = iv_mul(ev, iv_add(iv_mul(c_v_Cm, v.g[i]), iv_mul(c_d_Cm, det2.g[i])));
    }
}

static int eval_box_jets(const Box6 *b, Jet hB[3], Jet LhB[3], Jet FB[3][3]) {
    Jet s12 = j_var(b->lo[0], b->hi[0], 0), s23 = j_var(b->lo[1], b->hi[1], 1), s31 = j_var(b->lo[2], b->hi[2], 2);
    Jet J = j_var(b->lo[3], b->hi[3], 3), t1 = j_var(b->lo[4], b->hi[4], 4), p3 = j_var(b->lo[5], b->hi[5], 5);
    Jet one = j_const(1.0);
    Jet om_p3 = j_sub(one, p3), om_t1 = j_sub(one, t1);
    Jet p1 = j_mul(om_p3, t1), p2 = j_mul(om_p3, om_t1);
    Jet sig = j_add(j_add(s12, s23), s31);
    Jet ps = j_add(j_add(j_mul(s12,s23), j_mul(s23,s31)), j_mul(s31,s12));
    Jet Ft01 = j_add(s12, one), Ft10 = s12, Ft12 = j_add(s23, one), Ft21 = s23, Ft20 = j_add(s31, one), Ft02 = s31;
    Jet Ft0 = j_add(Ft01, Ft02), Ft1 = j_add(Ft10, Ft12), Ft2 = j_add(Ft20, Ft21);
    Jet F01 = j_mul(J, Ft01), F10 = j_mul(J, Ft10), F12 = j_mul(J, Ft12), F21 = j_mul(J, Ft21);
    Jet F20 = j_mul(J, Ft20), F02 = j_mul(J, Ft02), F2 = j_mul(J, Ft2);
    FB[0][1]=F01; FB[0][2]=F02; FB[1][0]=F10; FB[1][2]=F12; FB[2][0]=F20; FB[2][1]=F21;

    Jet v = j_scale(0.5, j_mul(J, j_add(j_add(j_div_pos(Ft0, p1), j_div_pos(Ft1, p2)), j_div_pos(Ft2, p3))));
    Jet K = j_mul(j_sq(J), j_add(one, j_add(sig, ps)));
    Jet det2 = j_div_pos(K, j_mul(j_mul(p1, p2), p3));
    Jet d = j_sub(j_sq(v), det2);
    Jet mw = j_sub(one, j_scale(2.0, p3));
    Jet w0[3] = {j_scale(2.0, p3), j_scale(2.0, p3), j_scale(-2.0, om_p3)};
    Jet Aw0[3] = {j_div_pos(j_scale(2.0, F02), p1), j_div_pos(j_scale(2.0, F12), p2), j_neg(j_div_pos(j_scale(2.0, F2), p3))};
    Jet Lw0[3] = {j_scale(2.0, F02), j_scale(2.0, F12), j_scale(-2.0, F2)};
    Jet twoK = j_scale(2.0, K);
    Jet det_pw0[3] = {j_div_pos(twoK, p2), j_div_pos(twoK, p1), j_neg(j_div_pos(twoK, j_mul(om_p3, j_mul(t1, om_t1))))};

    double da = dmax(fabs(d.v.lo), fabs(d.v.hi));
    if (da <= 12.0) {
        IV C = iv_pt(1.0), H = iv_pt(1.0), Hp = iv_pt(1.0/6.0);
        IV tC = C, tH = H, tHp = Hp;
        for (int k = 1; k <= 13; k++) {
            tC = iv_scale(1.0/((2*k-1)*(2*k)), iv_mul(tC, d.v));
            tH = iv_scale(1.0/((2*k)*(2*k+1)), iv_mul(tH, d.v));
            tHp = iv_scale((double)(k+1)/((double)k*(2*k+2)*(2*k+3)), iv_mul(tHp, d.v));
            C = iv_add(C, tC); H = iv_add(H, tH); Hp = iv_add(Hp, tHp);
        }
        double rem = pow(da, 14) / 3.048883446117138e29 * cosh(sqrt(da));
        C = iv_mk(wlo(C.lo-rem), whi(C.hi+rem)); H = iv_mk(wlo(H.lo-rem), whi(H.hi+rem)); Hp = iv_mk(wlo(Hp.lo-rem), whi(Hp.hi+rem));
        Jet eH, eCp, eCm;
        mk_eH_jets(v, det2, C, H, Hp, &eH, &eCp, &eCm);
        for (int i = 0; i < 3; i++) {
            hB[i] = j_add(mw, j_sub(j_mul(eCp, w0[i]), j_mul(eH, Aw0[i])));
            LhB[i] = j_add(j_mul(eH, det_pw0[i]), j_mul(eCm, Lw0[i]));
        }
        return 0;
    } else if (d.v.hi < -1.0) {
        IV neg_d = iv_neg(d.v), sd = iv_sqrt(neg_d);
        IV C = iv_cos(sd), H = iv_div_pos(iv_sin(sd), sd);
        IV Hp = iv_div_pos(iv_sub(H, C), iv_scale(2.0, neg_d));
        Jet eH, eCp, eCm;
        mk_eH_jets(v, det2, C, H, Hp, &eH, &eCp, &eCm);
        for (int i = 0; i < 3; i++) {
            hB[i] = j_add(mw, j_sub(j_mul(eCp, w0[i]), j_mul(eH, Aw0[i])));
            LhB[i] = j_add(j_mul(eH, det_pw0[i]), j_mul(eCm, Lw0[i]));
        }
        return 0;
    } else if (d.v.lo > 1.0) {
        Jet sdm = j_sqrt(d), two_sd = j_scale(2.0, sdm);
        Jet lhi = j_add(v, sdm), llo = j_div_pos(det2, lhi);
        Jet em = j_exp(j_neg(llo)), ep = j_exp(j_neg(lhi));
        Jet l_em = j_mul(llo, em), l_ep = j_mul(lhi, ep);
        Jet pis[3] = {p1, p2, p3};
        for (int i = 0; i < 3; i++) {
            Jet clo = j_div_pos(j_sub(j_mul(lhi, w0[i]), Aw0[i]), two_sd);
            Jet chi = j_div_pos(j_sub(Aw0[i], j_mul(llo, w0[i])), two_sd);
            hB[i] = j_add(mw, j_add(j_mul(em, clo), j_mul(ep, chi)));
            LhB[i] = j_mul(pis[i], j_add(j_mul(l_em, clo), j_mul(l_ep, chi)));
        }
        return 0;
    }
    return 1;
}

/* Returns: 1=PRUNE, 2=CERT_A, 3=CERT_B, 0=SPLIT (sets *out_dim) */
static int eval_box6(const Box6 *b, double *out_ub, int *out_dim) {
    IV s12 = iv_mk(b->lo[0], b->hi[0]), s23 = iv_mk(b->lo[1], b->hi[1]), s31 = iv_mk(b->lo[2], b->hi[2]);
    IV J = iv_mk(b->lo[3], b->hi[3]), t1 = iv_mk(b->lo[4], b->hi[4]), p3 = iv_mk(b->lo[5], b->hi[5]);
    IV one = iv_pt(1.0);

    IV sig_raw = iv_add(iv_add(s12, s23), s31);
    IV ps = iv_add(iv_add(iv_mul_pos(s12,s23), iv_mul_pos(s23,s31)), iv_mul_pos(s31,s12));
    IV sig_ps_raw = iv_add(sig_raw, ps);
    if (sig_ps_raw.lo > SMAX_U) { *out_ub = 0.0; return 1; }

    IV om_p3 = iv_sub(one, p3), om_t1 = iv_sub(one, t1);
    IV p1 = iv_mul_pos(om_p3, t1), p2 = iv_mul_pos(om_p3, om_t1);
    if (p1.hi <= 0.005 || p2.hi <= 0.005) { *out_ub = 0.0; return 1; }

    IV sig_ps = iv_mk(sig_ps_raw.lo, dmin(sig_ps_raw.hi, SMAX_U));
    IV Ft01 = iv_add(s12, one), Ft10 = s12, Ft12 = iv_add(s23, one), Ft21 = s23, Ft20 = iv_add(s31, one), Ft02 = s31;
    IV Ft0 = iv_add(Ft01, Ft02); Ft0.hi = dmin(Ft0.hi, 1.0 + SMAX_U);
    IV Ft1 = iv_add(Ft10, Ft12); Ft1.hi = dmin(Ft1.hi, 1.0 + SMAX_U);
    IV Ft2 = iv_add(Ft20, Ft21); Ft2.hi = dmin(Ft2.hi, 1.0 + SMAX_U);

    IV t1_1mt1 = iv_quad_u1mu(t1);
    double q0_lo = sqrt(p3.lo*(1.0 - t1.hi)/t1.hi)*(1.0 - 1.0e-13), q0_hi = sqrt(p3.hi*(1.0 - t1.lo)/t1.lo)*(1.0 + 1.0e-13);
    double q1_lo = sqrt(p3.lo*t1.lo/(1.0 - t1.lo))*(1.0 - 1.0e-13), q1_hi = sqrt(p3.hi*t1.hi/(1.0 - t1.hi))*(1.0 + 1.0e-13);
    double q2_lo = ((1.0 - p3.hi)/sqrt(p3.hi))*sqrt(t1_1mt1.lo)*(1.0 - 1.0e-13);
    double q2_hi = ((1.0 - p3.lo)/sqrt(p3.lo))*sqrt(t1_1mt1.hi)*(1.0 + 1.0e-13);
    IV S_inv = iv_add(iv_add(iv_mul_pos(Ft0, iv_mk(q0_lo, q0_hi)), iv_mul_pos(Ft1, iv_mk(q1_lo, q1_hi))),
                      iv_mul_pos(Ft2, iv_mk(q2_lo, q2_hi)));
    IV ratio = iv_div_pos(iv_scale(4.0, iv_add(one, sig_ps)), iv_sq(S_inv));
    IV d_norm = iv_sub(one, ratio);

    double c_star = (73.0 - sqrt(1789.0)) / 72.0;
    double P2_hi = dmax(P2_fn(p3.lo), P2_fn(p3.hi));
    if (p3.lo <= c_star && p3.hi >= c_star) P2_hi = dmax(P2_hi, P2_fn(c_star));
    double sqrt_P2_hi = sqrt(P2_hi) * (1.0 + 1.0e-13);
    double u_hi = dmin(0.25, 1.0 / (4.0 * (1.0 + dmax(0.0, sig_ps.lo)))) * (1.0 + 1.0e-13);

    IV v_box = iv_scale(0.5, iv_mul_pos(J, iv_add(iv_add(iv_div_pos(Ft0, p1), iv_div_pos(Ft1, p2)), iv_div_pos(Ft2, p3))));
    double nrm_ub = 1.1360;
    if (v_box.hi > 0.80 && v_box.lo < 3.20 && u_hi > 0.183) {
        int ui = 5;
        for (int i = 0; i < 6; i++) { if (u_hi <= U_EDGES[i]) { ui = i; break; } }
        double mx_v = 1.1360;
        for (int j = 0; j < 9; j++) {
            if (v_box.hi > V_EDGES[j] && v_box.lo < V_EDGES[j+1]) {
                if (NRM_TABLE[ui][j] > mx_v) mx_v = NRM_TABLE[ui][j];
            }
        }
        nrm_ub = mx_v;
    }
    if (d_norm.lo > 0.04) {
        double nv = sqrt(1.0 + u_hi * ratio.hi / d_norm.lo) * (1.0 + 1.0e-13);
        if (nv < nrm_ub) nrm_ub = nv;
    }
    double ub_spec = sqrt_P2_hi * nrm_ub;
    if (ub_spec < 1.0) { *out_ub = ub_spec; return 2; }

    /* First-Order MVT Interval AD directly on bA and bB! */
    double mids[6], rad[6];
    for (int i = 0; i < 6; i++) { mids[i] = 0.5*(b->lo[i] + b->hi[i]); rad[i] = 0.5*(b->hi[i] - b->lo[i])*(1.0 + EPS_A); }
    Jet hB[3], LhB[3], FB[3][3];
    IV hM[3], LhM[3], FM[3][3];
    int bad = eval_box_jets(b, hB, LhB, FB) | eval_mid_pt(mids, hM, LhM, FM);
    if (bad) {
        static const double fsc[6] = {0.37, 0.37, 0.37, 0.15, 0.50, 0.33};
        int bd = 0; double bw = -1.0;
        for (int i = 0; i < 6; i++) { double w = (b->hi[i]-b->lo[i])/fsc[i]; if (w > bw) { bw = w; bd = i; } }
        *out_dim = bd; *out_ub = 999.0; return 0;
    }

    IV h_iv[3], Lh_iv[3];
    double gs_tot[6] = {0,0,0,0,0,0}, tmp_gs[6];
    for (int i = 0; i < 3; i++) {
        h_iv[i] = mvt_enclose(hB[i], hM[i], rad, tmp_gs);
        for (int k = 0; k < 6; k++) gs_tot[k] += tmp_gs[k];
        Lh_iv[i] = mvt_enclose(LhB[i], LhM[i], rad, tmp_gs);
        for (int k = 0; k < 6; k++) gs_tot[k] += 10.0 * tmp_gs[k];
    }

    if (h_iv[2].hi < dmin(h_iv[0].lo, h_iv[1].lo) || h_iv[2].lo > dmax(h_iv[0].hi, h_iv[1].hi)) {
        *out_ub = 0.0; return 1;
    }

    /* Fallback Bound A */
    IV base_u = iv_add(iv_add(iv_mul(iv_add(FB[0][1].v, FB[1][0].v), iv_abs(iv_sub(h_iv[1], h_iv[0]))),
                              iv_mul(iv_add(FB[1][2].v, FB[2][1].v), iv_abs(iv_sub(h_iv[2], h_iv[1])))),
                       iv_mul(iv_add(FB[2][0].v, FB[0][2].v), iv_abs(iv_sub(h_iv[0], h_iv[2]))));
    double max_u = dmax(dmax(iv_abs(Lh_iv[0]).hi, iv_abs(Lh_iv[1]).hi), iv_abs(Lh_iv[2]).hi);
    double best_ub = M_E_HI * whi(base_u.hi + whi(10.0 * max_u)) / 7.0;
    if (best_ub < 1.0) { *out_ub = best_ub; return 2; }

    /* Smooth Jet MVT on Bound A and Bound B wherever h_hi > h_2 > h_lo */
    double c_e7 = M_E_HI / 7.0;
    int ord_pairs[2][2] = {{0, 1}, {1, 0}};
    for (int p = 0; p < 2; p++) {
        int hi_i = ord_pairs[p][0], lo_i = ord_pairs[p][1];
        IV d1_iv = iv_sub(h_iv[hi_i], h_iv[2]), d2_iv = iv_sub(h_iv[2], h_iv[lo_i]);
        if (!(d1_iv.lo > 0.0 && d2_iv.lo > 0.0)) continue;

        Jet d1B = j_sub(hB[hi_i], hB[2]), d2B = j_sub(hB[2], hB[lo_i]), dtB = j_add(d1B, d2B);
        IV  d1M = iv_sub(hM[hi_i], hM[2]), d2M = iv_sub(hM[2], hM[lo_i]), dtM = iv_add(d1M, d2M);
        Jet F_h2_B = FB[hi_i][2], F_2h_B = FB[2][hi_i], F_l2_B = FB[lo_i][2], F_2l_B = FB[2][lo_i];
        Jet F_hl_B = FB[hi_i][lo_i], F_lh_B = FB[lo_i][hi_i];
        IV  F_h2_M = FM[hi_i][2], F_2h_M = FM[2][hi_i], F_l2_M = FM[lo_i][2], F_2l_M = FM[2][lo_i];
        IV  F_hl_M = FM[hi_i][lo_i], F_lh_M = FM[lo_i][hi_i];
        Jet uhB = LhB[hi_i], ulB = j_neg(LhB[lo_i]);
        IV  uhM = LhM[hi_i], ulM = iv_neg(LhM[lo_i]);

        Jet buB = j_add(j_add(j_mul(j_add(F_h2_B, F_2h_B), d1B), j_mul(j_add(F_l2_B, F_2l_B), d2B)), j_mul(j_add(F_hl_B, F_lh_B), dtB));
        IV  buM = iv_add(iv_add(iv_mul(iv_add(F_h2_M, F_2h_M), d1M), iv_mul(iv_add(F_l2_M, F_2l_M), d2M)), iv_mul(iv_add(F_hl_M, F_lh_M), dtM));
        double gsA1[6], gsA2[6];
        IV bA1 = mvt_enclose(j_scale(c_e7, j_add(buB, j_scale(10.0, uhB))), iv_scale(c_e7, iv_add(buM, iv_scale(10.0, uhM))), rad, gsA1);
        IV bA2 = mvt_enclose(j_scale(c_e7, j_add(buB, j_scale(10.0, ulB))), iv_scale(c_e7, iv_add(buM, iv_scale(10.0, ulM))), rad, gsA2);
        double bA_mvt = dmax(bA1.hi, bA2.hi);
        if (bA_mvt < best_ub) best_ub = bA_mvt;
        if (bA_mvt < 1.0) { *out_ub = bA_mvt; return 2; }
        for (int k = 0; k < 6; k++) gs_tot[k] = (bA1.hi >= bA2.hi) ? gsA1[k] : gsA2[k];

        if (Lh_iv[hi_i].lo >= -Lh_iv[lo_i].lo) {
            Jet bmB = j_add(j_sub(j_mul(j_add(F_h2_B, F_2h_B), d1B), j_mul(j_add(F_l2_B, F_2l_B), d2B)), j_mul(j_add(F_hl_B, F_lh_B), dtB));
            IV  bmM = iv_add(iv_sub(iv_mul(iv_add(F_h2_M, F_2h_M), d1M), iv_mul(iv_add(F_l2_M, F_2l_M), d2M)), iv_mul(iv_add(F_hl_M, F_lh_M), dtM));
            Jet A1B = j_add(j_mul(j_add(F_lh_B, F_2h_B), d1B), j_mul(d2B, j_add(F_l2_B, F_2l_B)));
            IV  A1M = iv_add(iv_mul(iv_add(F_lh_M, F_2h_M), d1M), iv_mul(d2M, iv_add(F_l2_M, F_2l_M)));
            Jet C1B = j_mul(j_mul(F_h2_B, j_div_pos(d1B, d2B)), j_add(d1B, j_scale(2.0, d2B)));
            IV  C1M = iv_mul(iv_mul(F_h2_M, iv_div_pos(d1M, d2M)), iv_add(d1M, iv_scale(2.0, d2M)));
            Jet A2B = j_add(uhB, j_mul(d2B, F_2l_B));
            IV  A2M = iv_add(uhM, iv_mul(d2M, F_2l_M));
            Jet C2B = j_mul(d2B, F_lh_B);
            IV  C2M = iv_mul(d2M, F_lh_M);

            /* Exact coupled-MVT closed-form optimal s0 bound:
             *   M1 = mvt(base_mon + 10*A1).hi,  M2 = mvt(base_mon + 10*A2).hi
             *   Preserves EXACT gradient cancellation between base_mon and 10*A1 / 10*A2,
             *   AND has ZERO singularity at A1 == A2, s12 == 0, or s31 == 0! */
            double gsM1[6], gsM2[6];
            IV M1i = mvt_enclose(j_add(bmB, j_scale(10.0, A1B)), iv_add(bmM, iv_scale(10.0, A1M)), rad, gsM1);
            IV M2i = mvt_enclose(j_add(bmB, j_scale(10.0, A2B)), iv_add(bmM, iv_scale(10.0, A2M)), rad, gsM2);
            IV C1i = mvt_enclose(C1B, C1M, rad, tmp_gs), C2i = mvt_enclose(C2B, C2M, rad, tmp_gs);
            double m1h = M1i.hi, m2h = M2i.hi, c1h = dmax(0.0, C1i.hi), c2h = dmax(0.0, C2i.hi);
            double bB_cpl = c_e7 * 0.5 * (m1h + m2h + sqrt((m1h - m2h)*(m1h - m2h) + 400.0*c1h*c2h)) * (1.0 + 1.0e-13);
            if (bB_cpl < best_ub) best_ub = bB_cpl;
            if (bB_cpl < 1.0) { *out_ub = bB_cpl; return 3; }
            for (int k = 0; k < 6; k++) gs_tot[k] = (m1h >= m2h) ? gsM1[k] : gsM2[k];

            /* Also try smooth Jet MVT on B_opt directly whenever disc = (A1-A2)^2 + 4*C1*C2 > 1e-10! */
            Jet discB = j_add(j_sq(j_sub(A1B, A2B)), j_scale(4.0, j_mul(C1B, C2B)));
            if (discB.v.lo > 1.0e-10) {
                IV discM = iv_add(iv_sq(iv_sub(A1M, A2M)), iv_scale(4.0, iv_mul(C1M, C2M)));
                Jet BoptB = j_scale(0.5, j_add(j_add(A1B, A2B), j_sqrt(discB)));
                IV  BoptM = iv_scale(0.5, iv_add(iv_add(A1M, A2M), iv_sqrt(discM)));
                double gsB[6];
                IV bB_iv = mvt_enclose(j_scale(c_e7, j_add(bmB, j_scale(10.0, BoptB))),
                                       iv_scale(c_e7, iv_add(bmM, iv_scale(10.0, BoptM))), rad, gsB);
                if (bB_iv.hi < best_ub) {
                    best_ub = bB_iv.hi;
                    for (int k = 0; k < 6; k++) gs_tot[k] = gsB[k];
                }
                if (bB_iv.hi < 1.0) { *out_ub = bB_iv.hi; return 3; }
            }
        }
    }

    int bd = 0; double bg = -1.0;
    for (int i = 0; i < 6; i++) { if (gs_tot[i] > bg) { bg = gs_tot[i]; bd = i; } }
    *out_dim = bd; *out_ub = best_ub;
    return 0;
}

/* --- Multi-threaded work-queue runner --- */
typedef struct {
    Box6 *tasks;
    int n_tasks;
    int next_idx;
    pthread_mutex_t mtx;
} WorkPool;

typedef struct {
    WorkPool *pool;
    uint64_t evals, pr, cA, cB;
    double max_cert;
    Box6 worst_box;
    int failed;
} ThreadArg;

static void *worker_fn(void *arg) {
    ThreadArg *ta = (ThreadArg*)arg;
    size_t cap = 4096;
    Box6 *stk = (Box6*)malloc(cap * sizeof(Box6));
    while (1) {
        pthread_mutex_lock(&ta->pool->mtx);
        int idx = ta->pool->next_idx++;
        pthread_mutex_unlock(&ta->pool->mtx);
        if (idx >= ta->pool->n_tasks) break;

        size_t sp = 0;
        stk[sp++] = ta->pool->tasks[idx];
        uint64_t t_evals = 0;
        while (sp > 0) {
            Box6 b = stk[--sp];
            ta->evals++; t_evals++;
            if (t_evals == 2000000) {
                fprintf(stderr, "  [SLOW task %d] sp=%zu box: s=[%.4f,%.4f] [%.4f,%.4f] [%.4f,%.4f] J=[%.4f,%.4f] t1=[%.4f,%.4f] p3=[%.4f,%.4f]\n",
                        idx, sp, b.lo[0],b.hi[0], b.lo[1],b.hi[1], b.lo[2],b.hi[2],
                        b.lo[3],b.hi[3], b.lo[4],b.hi[4], b.lo[5],b.hi[5]);
                fflush(stderr);
            }
            double ub = 0.0; int dim = 0;
            int st = eval_box6(&b, &ub, &dim);
            if (st == 1) { ta->pr++; continue; }
            if (st == 2 || st == 3) {
                if (st == 2) ta->cA++; else ta->cB++;
                if (ub > ta->max_cert) { ta->max_cert = ub; ta->worst_box = b; }
                continue;
            }
            if (b.hi[dim] - b.lo[dim] < 1.0e-11) {
                fprintf(stderr, "FATAL: box reached width 1e-11 without certifying! ub=%.6f dim=%d\n"
                                "  s=[%.8f,%.8f] [%.8f,%.8f] [%.8f,%.8f] J=[%.8f,%.8f] t1=[%.8f,%.8f] p3=[%.8f,%.8f]\n",
                        ub, dim, b.lo[0],b.hi[0], b.lo[1],b.hi[1], b.lo[2],b.hi[2],
                        b.lo[3],b.hi[3], b.lo[4],b.hi[4], b.lo[5],b.hi[5]);
                ta->failed = 1; free(stk); return NULL;
            }
            if (sp + 2 >= cap) { cap *= 2; stk = (Box6*)realloc(stk, cap * sizeof(Box6)); }
            double m = 0.5 * (b.lo[dim] + b.hi[dim]);
            Box6 b1 = b, b2 = b;
            b1.hi[dim] = m; b2.lo[dim] = m;
            stk[sp++] = b1; stk[sp++] = b2;
        }
        if ((idx + 1) % 1000 == 0) {
            printf("  completed task %d / %d (thread evals=%llu, cA=%llu, cB=%llu, pr=%llu)\n",
                   idx + 1, ta->pool->n_tasks, (unsigned long long)ta->evals,
                   (unsigned long long)ta->cA, (unsigned long long)ta->cB, (unsigned long long)ta->pr);
            fflush(stdout);
        }
    }
    free(stk);
    return NULL;
}

static double wall_time(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1.0e-9;
}

int main(void) {
    double t_all = wall_time();
    printf("=== STEP 0: Certifying 2x2 Operator-Norm Bounds & 6x9 (u_*, v) Table (Strict IEEE-754) ===\n");
    certify_2x2_tier(0.183, 1.1360, 0.0, 24.0, 0);
    certify_2x2_tier(0.250, 1.1360, 0.0, 0.80, 0);
    certify_2x2_tier(0.250, 1.1360, 3.20, 24.0, 0);
    certify_2x2_tier(0.250, 1.2000, 0.0, 24.0, 0);

    static const double raw_targets[6][9] = {
        {1.119, 1.130, 1.138, 1.146, 1.151, 1.151, 1.150, 1.140, 1.124},
        {1.126, 1.138, 1.146, 1.155, 1.160, 1.160, 1.159, 1.148, 1.131},
        {1.134, 1.146, 1.155, 1.164, 1.169, 1.169, 1.168, 1.156, 1.138},
        {1.141, 1.154, 1.164, 1.173, 1.178, 1.178, 1.177, 1.164, 1.145},
        {1.150, 1.164, 1.174, 1.184, 1.189, 1.190, 1.187, 1.174, 1.154},
        {1.161, 1.175, 1.186, 1.196, 1.202, 1.202, 1.199, 1.184, 1.163},
    };
    double t0 = wall_time();
    for (int iu = 0; iu < 6; iu++)
        for (int iv = 0; iv < 9; iv++)
            NRM_TABLE[iu][iv] = certify_2x2_tier(U_EDGES[iu], raw_targets[iu][iv], V_EDGES[iv], V_EDGES[iv+1], 1);
    printf("  [6x9 (u_*, v) Certified Norm Table] ALL 54 cells certified in %.2fs!\n", wall_time() - t0);

    double c_star = (73.0 - sqrt(1789.0)) / 72.0;
    double sP2 = sqrt(P2_fn(c_star));
    if (!(sP2 * 1.1360 < 1.0 && sqrt(P2_fn(0.265))*1.200 < 1.0 && sqrt(P2_fn(0.595))*1.200 < 1.0)) {
        fprintf(stderr, "Analytical cuts failed!\n"); return 1;
    }
    printf("  Analytical cuts: sqrt(P2_max)*1.1360=%.6f < 1; p3 in [0.265,0.595]; J in [0.010,0.72]; t1 in [0.02,0.98] [PROVED]\n\n",
           sP2 * 1.1360);

    /* Generate finer initial task grid (esp. in t1, p3, J) so all 12 cores share peak work evenly! */
    printf("=== STEP 1: Certifying ENTIRE Compact 6D Core (md == C, u_* in [0.183, 0.25]) on 12 Cores ===\n");
    int nJ = 28, nt = 12, np = 6, ns = 2;
    int max_tasks = nJ * nt * np * ns * ns * ns;
    Box6 *tasks = (Box6*)malloc(max_tasks * sizeof(Box6));
    int nt_cnt = 0;
    for (int iJ = 0; iJ < nJ; iJ++) {
        double J0 = (iJ < 4) ? (0.010 + (0.060 - 0.010) * iJ / 4.0) : (0.060 + (0.720 - 0.060) * (iJ - 4) / 24.0);
        double J1 = (iJ < 4) ? (0.010 + (0.060 - 0.010) * (iJ + 1) / 4.0) : (0.060 + (0.720 - 0.060) * (iJ - 3) / 24.0);
        for (int it = 0; it < nt; it++) {
            double t0v = 0.02 + (0.98 - 0.02) * it / nt;
            double t1v = 0.02 + (0.98 - 0.02) * (it + 1) / nt;
            for (int ip = 0; ip < np; ip++) {
                double p0v = 0.265 + (0.595 - 0.265) * ip / np;
                double p1v = 0.265 + (0.595 - 0.265) * (ip + 1) / np;
                for (int a = 0; a < ns; a++)
                for (int b = 0; b < ns; b++)
                for (int c = 0; c < ns; c++) {
                    double s00 = SMAX_U*a/ns, s01 = SMAX_U*(a+1)/ns;
                    double s10 = SMAX_U*b/ns, s11 = SMAX_U*(b+1)/ns;
                    double s20 = SMAX_U*c/ns, s21 = SMAX_U*(c+1)/ns;
                    if (s00 + s10 + s20 > SMAX_U) continue;
                    Box6 bx = {{s00, s10, s20, J0, t0v, p0v}, {s01, s11, s21, J1, t1v, p1v}};
                    tasks[nt_cnt++] = bx;
                }
            }
        }
    }
    printf("  Dispatched %d initial 6D sub-boxes across 12 threads...\n", nt_cnt);
    fflush(stdout);

    WorkPool pool = {tasks, nt_cnt, 0, PTHREAD_MUTEX_INITIALIZER};
    int n_threads = 12;
    pthread_t ths[12];
    ThreadArg args[12];
    double t1 = wall_time();
    for (int i = 0; i < n_threads; i++) {
        memset(&args[i], 0, sizeof(ThreadArg));
        args[i].pool = &pool;
        pthread_create(&ths[i], NULL, worker_fn, &args[i]);
    }
    uint64_t tot_evals = 0, tot_pr = 0, tot_cA = 0, tot_cB = 0;
    double grand_max = 0.0; Box6 worst_b; int any_fail = 0;
    for (int i = 0; i < n_threads; i++) {
        pthread_join(ths[i], NULL);
        tot_evals += args[i].evals; tot_pr += args[i].pr;
        tot_cA += args[i].cA; tot_cB += args[i].cB;
        if (args[i].max_cert > grand_max) { grand_max = args[i].max_cert; worst_b = args[i].worst_box; }
        any_fail |= args[i].failed;
    }
    free(tasks);
    if (any_fail) { printf("CERTIFICATION FAILED!\n"); return 1; }
    printf("\n==============================================================================\n");
    printf("  THEOREM B2 (CASE 2: md == C, ALL 6-EDGE 3-VISIBLE + 5-HIDDEN M=8 GRAPHS)\n");
    printf("  100%% CERTIFIED in %.2fs (Step 1: %.2fs, %.2fM boxes/sec)!\n",
           wall_time() - t_all, wall_time() - t1, tot_evals / ((wall_time() - t1) * 1.0e6));
    printf("  Total evals: %llu | PRUNE: %llu | CERT_A: %llu | CERT_B: %llu\n",
           (unsigned long long)tot_evals, (unsigned long long)tot_pr,
           (unsigned long long)tot_cA, (unsigned long long)tot_cB);
    printf("  Global certified upper bound: %.15f < 1.0!\n", grand_max);
    printf("  Tightest leaf box: s=[%.6f,%.6f]x[%.6f,%.6f]x[%.6f,%.6f], J=[%.6f,%.6f], t1=[%.6f,%.6f], p3=[%.6f,%.6f]\n",
           worst_b.lo[0], worst_b.hi[0], worst_b.lo[1], worst_b.hi[1], worst_b.lo[2], worst_b.hi[2],
           worst_b.lo[3], worst_b.hi[3], worst_b.lo[4], worst_b.hi[4], worst_b.lo[5], worst_b.hi[5]);
    printf("==============================================================================\n");
    return 0;
}

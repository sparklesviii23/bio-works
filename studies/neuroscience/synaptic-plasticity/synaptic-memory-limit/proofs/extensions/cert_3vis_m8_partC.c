/*
 * Formal Strict-IEEE-754 Outward-Rounded Multi-Threaded Interval AD (MVT) Certifier
 * for Theorem B2 (ALL 6-edge multi-exit 3-visible + 5-hidden M=8 weight-monotone
 * Markov synapses, Case 3: md != C, ALL u_* in [0.040, 0.250]).
 *
 * Uses:
 *   - Step 0: Certified 8-tier u_* norm bounds + 6x9 (u_*, v) norm table + v<=0.80/v>=3.20 tiers.
 *   - Analytical outer cuts: sig+ps <= 5.25, p3 in [0.223, 0.777], J in [0.014, 2.40].
 *   - Exact singularity-free p1-cancelled (t1 <= 0.0002) and p2-cancelled (t1 >= 0.9998)
 *     eigenmode MVT with dynamic fast-mode remainder bounds (ZERO division by p1 or p2!).
 *   - Exact grouped (AC*C(d) + AH*H(d))*exp(-v) cancelled gradient using 2*d*H'(d) = C(d) - H(d)
 *     and exact J-homogeneity (eliminates 5x gradient wrapping!).
 *
 * Compile strictly WITHOUT -ffast-math:
 *   clang -O3 -fno-fast-math -Wall -lpthread -lm cert_3vis_m8_partC.c -o cert_3vis_m8_partC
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
#define SMAX_C 5.25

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

/* Exact cancelled gradient of f = exp(-v) * (AC * C(d) + AH * H(d))
 * where AC is homogeneous of degree 1 in J, AH degree 2 in J, v degree 1 in J, d degree 2 in J!
 * Uses 2*d*H'(d) = C(d) - H(d) identically for ALL d in R (both d >= 0 and d < 0!). */
static inline Jet combine_CH_expv(Jet AC, Jet AH, Jet v, Jet d, IV C, IV H, IV Hp, IV ev, IV Jv) {
    Jet r;
    r.v = iv_mul(ev, iv_add(iv_mul(AC.v, C), iv_mul(AH.v, H)));
    IV one_mv = iv_sub(iv_pt(1.0), v.v);
    IV halfH = iv_scale(0.5, H);
    IV c_d = iv_add(iv_mul(halfH, AC.v), iv_mul(Hp, AH.v));
    for (int i = 0; i < 6; i++) {
        if (i == 3) {
            IV cC = iv_add(iv_mul(AC.v, one_mv), AH.v);
            IV cH = iv_add(iv_mul(AH.v, one_mv), iv_mul(AC.v, d.v));
            r.g[3] = iv_div_pos(iv_mul(ev, iv_add(iv_mul(cC, C), iv_mul(cH, H))), Jv);
        } else {
            IV cC = iv_sub(AC.g[i], iv_mul(AC.v, v.g[i]));
            IV cH = iv_sub(AH.g[i], iv_mul(AH.v, v.g[i]));
            r.g[i] = iv_mul(ev, iv_add(iv_add(iv_mul(cC, C), iv_mul(cH, H)), iv_mul(c_d, d.g[i])));
        }
    }
    return r;
}

/* Same cancelled gradient when AC is homogeneous of degree 0 in J and AH degree 1 in J (for h_i - h_j):
 * J * d_J[exp(-v)*(AC*C + AH*H)] = exp(-v)*[ (-v*AC + AH)*C + (AC*d - v*AH)*H ]! */
static inline Jet combine_CH_expv_deg0(Jet AC, Jet AH, Jet v, Jet d, IV C, IV H, IV Hp, IV ev, IV Jv) {
    Jet r;
    r.v = iv_mul(ev, iv_add(iv_mul(AC.v, C), iv_mul(AH.v, H)));
    IV halfH = iv_scale(0.5, H);
    IV c_d = iv_add(iv_mul(halfH, AC.v), iv_mul(Hp, AH.v));
    for (int i = 0; i < 6; i++) {
        if (i == 3) {
            IV cC = iv_sub(AH.v, iv_mul(AC.v, v.v));
            IV cH = iv_sub(iv_mul(AC.v, d.v), iv_mul(AH.v, v.v));
            r.g[3] = iv_div_pos(iv_mul(ev, iv_add(iv_mul(cC, C), iv_mul(cH, H))), Jv);
        } else {
            IV cC = iv_sub(AC.g[i], iv_mul(AC.v, v.g[i]));
            IV cH = iv_sub(AH.g[i], iv_mul(AH.v, v.g[i]));
            r.g[i] = iv_mul(ev, iv_add(iv_add(iv_mul(cC, C), iv_mul(cH, H)), iv_mul(c_d, d.g[i])));
        }
    }
    return r;
}

/* --- Step 0: Certified 2x2 Operator Norm Tiers & (u_*, v) Table --- */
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

static double certify_2x2_box(double u_max, double target, double v_lo, double v_hi, int quiet) {
    double u_ratio = (u_max / (1.0 - u_max)) * (1.0 + 1.0e-13);
    double l_top = 0.75;
    double l2 = l_top * l_top;
    double d_cut = l2 - u_ratio * (1.0 - l2);
    double tail_l = sqrt(l2 / d_cut) * (1.0 + 1.0e-12);
    if (!(d_cut > 0.0 && tail_l < target)) {
        l_top = 0.90; l2 = l_top * l_top; d_cut = l2 - u_ratio * (1.0 - l2);
        tail_l = sqrt(l2 / d_cut) * (1.0 + 1.0e-12);
        if (!(d_cut > 0.0 && tail_l < target)) {
            fprintf(stderr, "FATAL: tail l>=%.2f failed (%.6f >= %.6f)\n", l_top, tail_l, target);
            exit(1);
        }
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
        if (ub <= target) { leaves++; if (ub > mx) mx = ub; continue; }
        if (sp + 2 >= cap) { cap *= 2; stk = (Box3*)realloc(stk, cap * sizeof(Box3)); }
        double dv = (b.v1 - b.v0)/sv, dl = (b.l1 - b.l0)/l_top, ds = (b.s1 - b.s0);
        Box3 b1 = b, b2 = b;
        if (dv >= dl && dv >= ds) { double m = 0.5*(b.v0+b.v1); b1.v1 = m; b2.v0 = m; }
        else if (dl >= ds)        { double m = 0.5*(b.l0+b.l1); b1.l1 = m; b2.l0 = m; }
        else                      { double m = 0.5*(b.s0+b.s1); b1.s1 = m; b2.s0 = m; }
        stk[sp++] = b1; stk[sp++] = b2;
    }
    free(stk);
    if (!quiet) printf("  [2x2 Norm] u <= %.3f v in [%.2f,%.1f]: ||F|| <= %.6f <= %.4f (%llu boxes) [CERTIFIED!]\n",
                       u_max, v_lo, v_hi, mx, target, (unsigned long long)leaves);
    return mx;
}

/* Certifies ||F(A_*)|| <= target for ALL u_* <= u_max and ALL A_* with min Re(lam) >= lam0!
 * Analytical tails:
 *   - l >= 0.85: d >= 0.85^2 - (1-0.85^2)/3 = 0.630 > 0, x >= lam0 >= 2.4 =>
 *     ||F|| <= (1 + (1/sqrt(3)+1)/(2*sqrt(0.63))) * e*lam0*exp(-lam0) <= 0.82 < target.
 *   - l <= 0.85, v >= 30.0:
 *     * d >= 0.04 => x >= 30*(1-0.85) = 4.5 => ||F|| <= (1 + (1/sqrt(3)+1)/0.4)*e*4.5*exp(-4.5) = 0.67 < target.
 *     * d <= 0.04 => ||F|| <= e*30*exp(-0.8*30)*(sqrt((1+10)^2 + (31)^2/3) + 31) < 1e-6 < target. */
static double certify_2x2_lam(double u_max, double lam0, double target) {
    double u_ratio = (u_max / (1.0 - u_max)) * (1.0 + 1.0e-13);
    double l_top = 0.88;
    double d_ltop = l_top*l_top - u_ratio*(1.0 - l_top*l_top);
    double f_l0 = M_E_HI * lam0 * exp(-lam0) * (1.0 + EPS_T);
    double tail_l = dmin((1.0 + (1.0/sqrt(3.0) + 1.0)/(2.0*sqrt(d_ltop))) * f_l0,
                         sqrt(l_top*l_top / d_ltop)) * (1.0 + 1.0e-12);
    double f_v38 = M_E_HI * (38.0*(1.0 - l_top)) * exp(-38.0*(1.0 - l_top)) * (1.0 + EPS_T);
    double tail_v = (1.0 + (1.0/sqrt(3.0) + 1.0)/0.4) * f_v38 * (1.0 + 1.0e-12);
    if (!(d_ltop > 0.0 && tail_l < target && tail_v < target)) {
        fprintf(stderr, "FATAL: lam tail failed (tail_l=%.6f, tail_v=%.6f, target=%.6f)\n", tail_l, tail_v, target);
        exit(1);
    }
    size_t cap = 1024, sp = 0;
    Box3 *stk = (Box3*)malloc(cap * sizeof(Box3));
    Box3 init = {lam0, 38.0, 0.0, l_top, 0.0, 1.0};
    stk[sp++] = init;
    uint64_t leaves = 0; double mx = 0.0;
    while (sp > 0) {
        Box3 b = stk[--sp];
        /* Prune if min Re(lam) < lam0 everywhere on box! */
        IV lb = iv_mk(b.l0, b.l1), sb = iv_mk(b.s0, b.s1);
        IV beta = iv_mul_pos(sb, iv_sqrt(iv_scale(u_ratio, iv_sub(iv_pt(1.0), iv_sq(lb)))));
        IV d = iv_sub(iv_sq(lb), iv_sq(beta));
        if (d.lo > 0.0) {
            double max_x = b.v1 * (1.0 - sqrt(d.lo)) * (1.0 + 1.0e-13);
            if (max_x < lam0) continue;
        }
        double ub = eval_2x2_norm(iv_mk(b.v0, b.v1), lb, sb, u_ratio);
        if (ub <= target) { leaves++; if (ub > mx) mx = ub; continue; }
        if (sp + 2 >= cap) { cap *= 2; stk = (Box3*)realloc(stk, cap * sizeof(Box3)); }
        double dv = (b.v1 - b.v0)/8.0, dl = (b.l1 - b.l0)/l_top, ds = (b.s1 - b.s0);
        Box3 b1 = b, b2 = b;
        if (dv >= dl && dv >= ds) { double m = 0.5*(b.v0+b.v1); b1.v1 = m; b2.v0 = m; }
        else if (dl >= ds)        { double m = 0.5*(b.l0+b.l1); b1.l1 = m; b2.l0 = m; }
        else                      { double m = 0.5*(b.s0+b.s1); b1.s1 = m; b2.s0 = m; }
        stk[sp++] = b1; stk[sp++] = b2;
    }
    free(stk);
    printf("  [2x2 Lam] u <= %.3f, min Re(lam) >= %.2f: ||F|| <= %.6f <= %.4f (%llu boxes) [CERTIFIED!]\n",
           u_max, lam0, mx, target, (unsigned long long)leaves);
    return mx;
}

static double NRM_LAM30 = 0.990, NRM_LAM27 = 1.070, NRM_LAM24 = 1.135;

#define NU_TIERS 8
static const double U_TIERS[NU_TIERS]   = {0.055, 0.075, 0.095, 0.120, 0.150, 0.183, 0.215, 0.250};
static const double U_TARGETS[NU_TIERS] = {1.040, 1.055, 1.070, 1.090, 1.114, 1.136, 1.168, 1.200};
static double NRM_U[NU_TIERS];

/* Certified 6x9 (u_*, v) norm table for u_* in (0.183, 0.250], v in [0.80, 3.20] */
static const double U_EDGES[6]  = {0.195, 0.205, 0.215, 0.225, 0.237, 0.250};
static const double V_EDGES[10] = {0.80, 0.95, 1.10, 1.25, 1.45, 1.70, 2.00, 2.40, 2.80, 3.20};
static double NRM_TABLE[6][9];

static double spectral_ub_for_md(IV s_opp, IV Ft_md, IV p_md, IV p3, double nrm_ub) {
    double x_lo = dmax(0.0, wlo(s_opp.lo / Ft_md.hi));
    double pen_hi = whi(1.0 - wlo(x_lo / whi(7.0 * whi(1.0 + x_lo))));
    IV c4 = iv_scale(4.0, iv_quad_u1mu(p3));
    IV one = iv_pt(1.0);
    IV base_vg = iv_sub(one, iv_scale(24.0 / 49.0, p_md));
    IV two_p3_m1 = iv_sub(iv_scale(2.0, p3), one);
    IV vg1 = iv_sub(base_vg, iv_sq(iv_add(two_p3_m1, iv_scale(2.0 / 7.0, p_md))));
    IV vg2 = iv_sub(base_vg, iv_sq(iv_add(two_p3_m1, iv_scale(12.0 / 7.0, p_md))));
    double vg_hi = dmax(0.0, dmax(vg1.hi, vg2.hi));
    double prod_hi = whi(c4.hi * vg_hi);
    return whi(whi(pen_hi * sqrt(dmax(0.0, prod_hi))) * nrm_ub);
}

/* --- Singular-free p1-cancelled (side==0, t1 <= 0.0002) and p2-cancelled (side==1, t1 >= 0.9998) evaluation --- */
static int eval_boundary_side(const Box6 *b, int side, double *out_ub, int *out_dim) {
    Jet s12 = j_var(b->lo[0], b->hi[0], 0), s23 = j_var(b->lo[1], b->hi[1], 1), s31 = j_var(b->lo[2], b->hi[2], 2);
    Jet J = j_var(b->lo[3], b->hi[3], 3), t1 = j_var(b->lo[4], b->hi[4], 4), p3 = j_var(b->lo[5], b->hi[5], 5);
    Jet one = j_const(1.0);
    Jet om_p3 = j_sub(one, p3), om_t1 = j_sub(one, t1);
    Jet p1 = j_mul(om_p3, t1), p2 = j_mul(om_p3, om_t1);
    Jet sig = j_add(j_add(s12, s23), s31);
    Jet ps = j_add(j_add(j_mul(s12,s23), j_mul(s23,s31)), j_mul(s31,s12));
    Jet F01 = j_mul(J, j_add(s12, one)), F10 = j_mul(J, s12);
    Jet F12 = j_mul(J, j_add(s23, one)), F21 = j_mul(J, s23);
    Jet F20 = j_mul(J, j_add(s31, one)), F02 = j_mul(J, s31);
    Jet F0 = j_add(F01, F02), F1 = j_add(F10, F12), F2 = j_add(F20, F21);
    Jet K = j_mul(j_sq(J), j_add(one, j_add(sig, ps)));
    Jet mw = j_sub(one, j_scale(2.0, p3));
    Jet w0[3] = {j_scale(2.0, p3), j_scale(2.0, p3), j_scale(-2.0, om_p3)};

    double mids[6], rad[6];
    for (int i = 0; i < 6; i++) { mids[i] = 0.5*(b->lo[i] + b->hi[i]); rad[i] = 0.5*(b->hi[i] - b->lo[i])*(1.0 + EPS_A); }

    Jet vt, dt, sdt, lhi_ps, llo, em, pAw0[3];
    double lhi_lo = 0.0;
    if (side == 0) {
        vt = j_scale(0.5, j_add(F0, j_mul(p1, j_add(j_div_pos(F1, p2), j_div_pos(F2, p3)))));
        Jet K23 = j_div_pos(K, j_mul(p2, p3));
        dt = j_sub(j_sq(vt), j_mul(p1, K23));
        if (dt.v.lo <= 1.0e-12) { *out_dim = 4; *out_ub = 999.0; return 0; }
        sdt = j_sqrt(dt); lhi_ps = j_add(vt, sdt);
        lhi_lo = (p1.v.hi > 0.0) ? (lhi_ps.v.lo / p1.v.hi) : 1.0e9;
        if (lhi_lo < 50.0) { *out_dim = 4; *out_ub = 999.0; return 0; }
        llo = j_div_pos(K23, lhi_ps); em = j_exp(j_neg(llo));
        pAw0[0] = j_scale(2.0, F02);
        pAw0[1] = j_mul(p1, j_div_pos(j_scale(2.0, F12), p2));
        pAw0[2] = j_neg(j_mul(p1, j_div_pos(j_scale(2.0, F2), p3)));
    } else {
        vt = j_scale(0.5, j_add(F1, j_mul(p2, j_add(j_div_pos(F0, p1), j_div_pos(F2, p3)))));
        Jet K13 = j_div_pos(K, j_mul(p1, p3));
        dt = j_sub(j_sq(vt), j_mul(p2, K13));
        if (dt.v.lo <= 1.0e-12) { *out_dim = 4; *out_ub = 999.0; return 0; }
        sdt = j_sqrt(dt); lhi_ps = j_add(vt, sdt);
        lhi_lo = (p2.v.hi > 0.0) ? (lhi_ps.v.lo / p2.v.hi) : 1.0e9;
        if (lhi_lo < 50.0) { *out_dim = 4; *out_ub = 999.0; return 0; }
        llo = j_div_pos(K13, lhi_ps); em = j_exp(j_neg(llo));
        pAw0[0] = j_mul(p2, j_div_pos(j_scale(2.0, F02), p1));
        pAw0[1] = j_scale(2.0, F12);
        pAw0[2] = j_neg(j_mul(p2, j_div_pos(j_scale(2.0, F2), p3)));
    }
    Jet two_sdt = j_scale(2.0, sdt);
    Jet pis[3] = {p1, p2, p3}, hB[3], LhB[3];
    for (int i = 0; i < 3; i++) {
        Jet clo = j_div_pos(j_sub(j_mul(lhi_ps, w0[i]), pAw0[i]), two_sdt);
        hB[i] = j_add(mw, j_mul(em, clo));
        LhB[i] = j_mul(pis[i], j_mul(llo, j_mul(em, clo)));
    }
    if (sdt.v.lo < 1.0e-5) { *out_dim = 3; *out_ub = 999.0; return 0; }
    double ep_hi = exp(-lhi_lo) * (1.0 + EPS_T);
    double Fsum_hi = whi(F0.v.hi + F1.v.hi + F2.v.hi);
    double pmin_other = (side == 0) ? dmin(p2.v.lo, p3.v.lo) : dmin(p1.v.lo, p3.v.lo);
    double chi_ub = whi((2.0 * Fsum_hi / pmin_other + 2.0 * llo.v.hi) / (2.0 * sdt.v.lo));
    double eps_h  = whi(ep_hi * chi_ub);
    double eps_Lh = whi(ep_hi * lhi_ps.v.hi * chi_ub);

    IV ms12=iv_pt(mids[0]), ms23=iv_pt(mids[1]), ms31=iv_pt(mids[2]), mJ=iv_pt(mids[3]), mt1=iv_pt(mids[4]), mp3=iv_pt(mids[5]);
    IV m1=iv_pt(1.0), mom_p3=iv_sub(m1,mp3), mom_t1=iv_sub(m1,mt1);
    IV mp1=iv_mul_pos(mom_p3,mt1), mp2=iv_mul_pos(mom_p3,mom_t1);
    IV msig=iv_add(iv_add(ms12,ms23),ms31), mps=iv_add(iv_add(iv_mul_pos(ms12,ms23),iv_mul_pos(ms23,ms31)),iv_mul_pos(ms31,ms12));
    IV mF01=iv_mul_pos(mJ,iv_add(ms12,m1)), mF10=iv_mul_pos(mJ,ms12);
    IV mF12=iv_mul_pos(mJ,iv_add(ms23,m1)), mF21=iv_mul_pos(mJ,ms23);
    IV mF20=iv_mul_pos(mJ,iv_add(ms31,m1)), mF02=iv_mul_pos(mJ,ms31);
    IV mF0=iv_add(mF01,mF02), mF1=iv_add(mF10,mF12), mF2=iv_add(mF20,mF21);
    IV mK=iv_mul_pos(iv_sq(mJ), iv_add(m1, iv_add(msig, mps)));
    IV mmw=iv_sub(m1, iv_scale(2.0, mp3));
    IV mw0[3]={iv_scale(2.0,mp3), iv_scale(2.0,mp3), iv_scale(-2.0,mom_p3)};
    IV mvt, mdt, msdt, mlhi_ps, mllo, mem, mpAw0[3];
    if (side == 0) {
        mvt = iv_scale(0.5, iv_add(mF0, iv_mul_pos(mp1, iv_add(iv_div_pos(mF1,mp2), iv_div_pos(mF2,mp3)))));
        IV mK23 = iv_div_pos(mK, iv_mul_pos(mp2,mp3));
        mdt = iv_sub(iv_sq(mvt), iv_mul_pos(mp1, mK23));
        msdt = iv_sqrt(mdt); mlhi_ps = iv_add(mvt, msdt);
        mllo = iv_div_pos(mK23, mlhi_ps); mem = iv_exp(iv_neg(mllo));
        mpAw0[0]=iv_scale(2.0,mF02); mpAw0[1]=iv_mul_pos(mp1,iv_div_pos(iv_scale(2.0,mF12),mp2)); mpAw0[2]=iv_neg(iv_mul_pos(mp1,iv_div_pos(iv_scale(2.0,mF2),mp3)));
    } else {
        mvt = iv_scale(0.5, iv_add(mF1, iv_mul_pos(mp2, iv_add(iv_div_pos(mF0,mp1), iv_div_pos(mF2,mp3)))));
        IV mK13 = iv_div_pos(mK, iv_mul_pos(mp1,mp3));
        mdt = iv_sub(iv_sq(mvt), iv_mul_pos(mp2, mK13));
        msdt = iv_sqrt(mdt); mlhi_ps = iv_add(mvt, msdt);
        mllo = iv_div_pos(mK13, mlhi_ps); mem = iv_exp(iv_neg(mllo));
        mpAw0[0]=iv_mul_pos(mp2,iv_div_pos(iv_scale(2.0,mF02),mp1)); mpAw0[1]=iv_scale(2.0,mF12); mpAw0[2]=iv_neg(iv_mul_pos(mp2,iv_div_pos(iv_scale(2.0,mF2),mp3)));
    }
    IV m2sdt = iv_scale(2.0, msdt), mpis[3]={mp1,mp2,mp3};
    IV hM[3], LhM[3], h_iv[3], Lh_iv[3];
    double gs_tot[6]={0,0,0,0,0,0}, tmp_gs[6];
    for (int i = 0; i < 3; i++) {
        IV mclo = iv_div_pos(iv_sub(iv_mul(mlhi_ps, mw0[i]), mpAw0[i]), m2sdt);
        hM[i] = iv_add(mmw, iv_mul(mem, mclo));
        LhM[i] = iv_mul(mpis[i], iv_mul(mllo, iv_mul(mem, mclo)));
        IV hi_s = mvt_enclose(hB[i], hM[i], rad, tmp_gs);
        h_iv[i] = iv_mk(hi_s.lo - eps_h, hi_s.hi + eps_h);
        for (int k = 0; k < 6; k++) gs_tot[k] += tmp_gs[k];
        IV li_s = mvt_enclose(LhB[i], LhM[i], rad, tmp_gs);
        Lh_iv[i] = iv_mk(li_s.lo - eps_Lh, li_s.hi + eps_Lh);
        for (int k = 0; k < 6; k++) gs_tot[k] += 10.0 * tmp_gs[k];
    }

    if (h_iv[2].lo > dmin(h_iv[0].hi, h_iv[1].hi) && h_iv[2].hi < dmax(h_iv[0].lo, h_iv[1].lo)) {
        *out_ub = 0.0; return 1;
    }

    IV bu = iv_add(iv_add(iv_mul(iv_add(F01.v, F10.v), iv_abs(iv_sub(h_iv[1], h_iv[0]))),
                          iv_mul(iv_add(F12.v, F21.v), iv_abs(iv_sub(h_iv[2], h_iv[1])))),
                   iv_mul(iv_add(F20.v, F02.v), iv_abs(iv_sub(h_iv[0], h_iv[2]))));
    double max_u = dmax(dmax(iv_abs(Lh_iv[0]).hi, iv_abs(Lh_iv[1]).hi), iv_abs(Lh_iv[2]).hi);
    double c_e7 = M_E_HI / 7.0;
    double best_ub = c_e7 * whi(bu.hi + whi(10.0 * max_u));
    if (best_ub < 1.0) { *out_ub = best_ub; return 2; }

    int hi_i = 1 - side, md_i = side, lo_i = 2;
    if (h_iv[hi_i].lo >= h_iv[md_i].hi && h_iv[md_i].lo >= h_iv[lo_i].hi) {
        Jet FB[3][3], d1B = j_sub(hB[hi_i], hB[md_i]), d2B = j_sub(hB[md_i], hB[lo_i]), dtB = j_add(d1B, d2B);
        IV FM[3][3], d1M = iv_sub(hM[hi_i], hM[md_i]), d2M = iv_sub(hM[md_i], hM[lo_i]), dtM = iv_add(d1M, d2M);
        FB[0][1]=F01; FB[1][0]=F10; FB[1][2]=F12; FB[2][1]=F21; FB[2][0]=F20; FB[0][2]=F02;
        FM[0][1]=mF01; FM[1][0]=mF10; FM[1][2]=mF12; FM[2][1]=mF21; FM[2][0]=mF20; FM[0][2]=mF02;
        Jet buB = j_add(j_add(j_mul(j_add(FB[hi_i][md_i], FB[md_i][hi_i]), d1B),
                              j_mul(j_add(FB[lo_i][md_i], FB[md_i][lo_i]), d2B)),
                        j_mul(j_add(FB[hi_i][lo_i], FB[lo_i][hi_i]), dtB));
        IV  buM = iv_add(iv_add(iv_mul(iv_add(FM[hi_i][md_i], FM[md_i][hi_i]), d1M),
                                iv_mul(iv_add(FM[lo_i][md_i], FM[md_i][lo_i]), d2M)),
                         iv_mul(iv_add(FM[hi_i][lo_i], FM[lo_i][hi_i]), dtM));
        double rem_bA = c_e7 * whi(whi(4.0 * Fsum_hi * eps_h) + whi(10.0 * eps_Lh));
        double gsA1[6], gsA2[6];
        IV bA1 = mvt_enclose(j_scale(c_e7, j_add(buB, j_scale(10.0, LhB[hi_i]))),
                             iv_scale(c_e7, iv_add(buM, iv_scale(10.0, LhM[hi_i]))), rad, gsA1);
        IV bA2 = mvt_enclose(j_scale(c_e7, j_add(buB, j_scale(10.0, j_neg(LhB[lo_i])))),
                             iv_scale(c_e7, iv_add(buM, iv_scale(10.0, iv_neg(LhM[lo_i])))), rad, gsA2);
        double ub_mvt = dmax(bA1.hi, bA2.hi) + rem_bA;
        if (ub_mvt < best_ub) best_ub = ub_mvt;
        if (ub_mvt < 1.0) { *out_ub = ub_mvt; return 2; }
        for (int k = 0; k < 6; k++) gs_tot[k] = (bA1.hi >= bA2.hi) ? gsA1[k] : gsA2[k];
    }

    int bd = 0; double bg = -1.0;
    for (int i = 0; i < 6; i++) { if (gs_tot[i] > bg) { bg = gs_tot[i]; bd = i; } }
    *out_dim = bd; *out_ub = best_ub;
    return 0;
}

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

/* Returns: 1=PRUNE, 2=CERT, 0=SPLIT */
static int eval_box6_partC(const Box6 *b, double *out_ub, int *out_dim) {
    IV s12 = iv_mk(b->lo[0], b->hi[0]), s23 = iv_mk(b->lo[1], b->hi[1]), s31 = iv_mk(b->lo[2], b->hi[2]);
    IV J = iv_mk(b->lo[3], b->hi[3]), t1 = iv_mk(b->lo[4], b->hi[4]), p3 = iv_mk(b->lo[5], b->hi[5]);
    IV one = iv_pt(1.0);

    IV sig_raw = iv_add(iv_add(s12, s23), s31);
    IV ps = iv_add(iv_add(iv_mul_pos(s12,s23), iv_mul_pos(s23,s31)), iv_mul_pos(s31,s12));
    IV sig_ps_raw = iv_add(sig_raw, ps);
    if (sig_ps_raw.lo > SMAX_C) { *out_ub = 0.0; return 1; }
    IV sig_ps = iv_mk(sig_ps_raw.lo, dmin(sig_ps_raw.hi, SMAX_C));

    IV om_p3 = iv_sub(one, p3), om_t1 = iv_sub(one, t1);
    IV p1 = iv_mul_pos(om_p3, t1), p2 = iv_mul_pos(om_p3, om_t1);
    IV Ft0 = iv_add(one, iv_add(s12, s31)); Ft0.hi = dmin(Ft0.hi, 1.0 + SMAX_C);
    IV Ft1 = iv_add(one, iv_add(s12, s23)); Ft1.hi = dmin(Ft1.hi, 1.0 + SMAX_C);
    IV Ft2 = iv_add(one, iv_add(s23, s31)); Ft2.hi = dmin(Ft2.hi, 1.0 + SMAX_C);

    double fmax_hi = dmax(Ft0.hi, dmax(Ft1.hi, Ft2.hi));
    double ub_smallJ = whi(4.0 * M_E_HI * fmax_hi * J.hi);
    if (ub_smallJ < 1.0) { *out_ub = ub_smallJ; return 2; }

    double u_hi = dmin(0.25, 1.0 / (4.0 * (1.0 + dmax(0.0, sig_ps.lo)))) * (1.0 + 1.0e-13);
    double nrm_ub = NRM_U[NU_TIERS - 1];
    for (int i = 0; i < NU_TIERS; i++) {
        if (u_hi <= U_TIERS[i]) { nrm_ub = NRM_U[i]; break; }
    }

    /* Universal min Re(lam) >= det2/(2v) decay cut (valid for ALL d and ALL t1 in [0, 1]!) */
    double denom_hi_u = whi(Ft0.hi*p2.hi*p3.hi + Ft1.hi*p1.hi*p3.hi + Ft2.hi*p1.hi*p2.hi);
    double llo_lo_u = wlo(J.lo * wlo(1.0 + sig_ps.lo) / denom_hi_u);
    if (llo_lo_u >= 3.0) { *out_ub = NRM_LAM30; return 2; }
    if (llo_lo_u >= 2.7 && NRM_LAM27 < nrm_ub) nrm_ub = NRM_LAM27;
    if (llo_lo_u >= 2.4 && NRM_LAM24 < nrm_ub) nrm_ub = NRM_LAM24;

    if (t1.lo > 0.0 && t1.hi < 1.0) {
        IV v_box = iv_scale(0.5, iv_mul_pos(J, iv_add(iv_add(iv_div_pos(Ft0, p1), iv_div_pos(Ft1, p2)), iv_div_pos(Ft2, p3))));
        if (u_hi > 0.183) {
            if (v_box.hi <= 0.80 || v_box.lo >= 3.20) {
                if (1.1360 < nrm_ub) nrm_ub = 1.1360;
            } else {
                int ui = 5;
                for (int i = 0; i < 6; i++) { if (u_hi <= U_EDGES[i]) { ui = i; break; } }
                double mx_v = 1.1360;
                for (int j = 0; j < 9; j++) {
                    if (v_box.hi > V_EDGES[j] && v_box.lo < V_EDGES[j+1]) {
                        if (NRM_TABLE[ui][j] > mx_v) mx_v = NRM_TABLE[ui][j];
                    }
                }
                if (mx_v < nrm_ub) nrm_ub = mx_v;
            }
        }
        IV t1_1mt1 = iv_quad_u1mu(t1);
        double q0_lo = sqrt(p3.lo*(1.0 - t1.hi)/t1.hi)*(1.0 - 1.0e-13), q0_hi = sqrt(p3.hi*(1.0 - t1.lo)/t1.lo)*(1.0 + 1.0e-13);
        double q1_lo = sqrt(p3.lo*t1.lo/(1.0 - t1.lo))*(1.0 - 1.0e-13), q1_hi = sqrt(p3.hi*t1.hi/(1.0 - t1.hi))*(1.0 + 1.0e-13);
        double q2_lo = ((1.0 - p3.hi)/sqrt(p3.hi))*sqrt(t1_1mt1.lo)*(1.0 - 1.0e-13);
        double q2_hi = ((1.0 - p3.lo)/sqrt(p3.lo))*sqrt(t1_1mt1.hi)*(1.0 + 1.0e-13);
        double S_inv_lo = wlo(wlo(Ft0.lo*q0_lo) + wlo(Ft1.lo*q1_lo) + wlo(Ft2.lo*q2_lo));
        double S_inv_hi = whi(whi(Ft0.hi*q0_hi) + whi(Ft1.hi*q1_hi) + whi(Ft2.hi*q2_hi));
        double ratio_lo = dmax(0.0, wlo(4.0 * wlo(1.0 + sig_ps.lo) / whi(S_inv_hi * S_inv_hi)));
        double ratio_hi = whi(4.0 * whi(1.0 + sig_ps.hi) / wlo(S_inv_lo * S_inv_lo));
        double d_norm_lo = wlo(1.0 - ratio_hi);
        double d_norm_hi = whi(1.0 - ratio_lo);
        if (d_norm_lo > 0.04) {
            double nv = sqrt(1.0 + u_hi * ratio_hi / d_norm_lo) * (1.0 + 1.0e-13);
            if (nv < nrm_ub) nrm_ub = nv;
            /* Exact box-local 2x2 operator norm formula directly on (v_box, d_norm, u_hi)! */
            IV sd_iv = iv_sqrt(iv_mk(d_norm_lo, dmax(d_norm_lo, d_norm_hi)));
            IV x_iv = iv_mul_pos(v_box, iv_sub(one, sd_iv));
            if (llo_lo_u > x_iv.lo && llo_lo_u <= x_iv.hi) x_iv.lo = llo_lo_u;
            IV y_iv = iv_mul_pos(v_box, iv_add(one, sd_iv));
            IV fx = iv_scale(M_E_HI, iv_f_xemx(x_iv));
            IV fy = iv_scale(M_E_HI, iv_f_xemx(y_iv));
            IV u0 = iv_scale(0.5, iv_add(fx, fy));
            IV w0 = iv_div_pos(iv_sub(fy, fx), iv_scale(2.0, sd_iv));
            double u0a = dmax(fabs(u0.lo), fabs(u0.hi)), w0a = dmax(fabs(w0.lo), fabs(w0.hi));
            double beta_hi = sqrt(dmax(0.0, whi(u_hi * ratio_hi))) * (1.0 + 1.0e-13);
            double l_hi = dmin(1.0, sqrt(dmax(0.0, whi(d_norm_hi + whi(u_hi * ratio_hi)))) * (1.0 + 1.0e-13));
            double n_exact = (sqrt(u0a*u0a + (beta_hi*w0a)*(beta_hi*w0a)) + l_hi*w0a) * (1.0 + 1.0e-12);
            if (n_exact < nrm_ub) nrm_ub = n_exact;
        } else if (d_norm_hi < -0.04) {
            IV neg_dn = iv_mk(dmax(0.04, -d_norm_hi), dmax(0.04, -d_norm_lo));
            IV sd_iv = iv_sqrt(neg_dn);
            IV vsd = iv_mul_pos(v_box, sd_iv);
            IV C = iv_cos(vsd), H = iv_div_pos(iv_sin(vsd), sd_iv);
            IV dn_iv = iv_mk(d_norm_lo, d_norm_hi);
            IV a0 = iv_sub(C, iv_mul(dn_iv, H)), a1 = iv_sub(C, H);
            double a0a = dmax(fabs(a0.lo), fabs(a0.hi)), a1a = dmax(fabs(a1.lo), fabs(a1.hi));
            double pref = M_E_HI * iv_f_xemx(v_box).hi;
            double beta_hi = sqrt(dmax(0.0, whi(u_hi * ratio_hi))) * (1.0 + 1.0e-13);
            double l_hi = dmin(1.0, sqrt(dmax(0.0, whi(d_norm_hi + whi(u_hi * ratio_hi)))) * (1.0 + 1.0e-13));
            double n_exact = pref * (sqrt(a0a*a0a + (beta_hi*a1a)*(beta_hi*a1a)) + l_hi*a1a) * (1.0 + 1.0e-12);
            if (n_exact < nrm_ub) nrm_ub = n_exact;
        }
    } else {
        double denom_hi = whi(Ft0.hi*p2.hi*p3.hi + Ft1.hi*p1.hi*p3.hi + Ft2.hi*p1.hi*p2.hi);
        double llo_lo = wlo(J.lo * wlo(1.0 + sig_ps.lo) / denom_hi);
        double p_s = (t1.lo == 0.0) ? p1.hi : p2.hi;
        double F_s = (t1.lo == 0.0) ? Ft0.lo : Ft1.lo;
        double prod_lo = (t1.lo == 0.0) ? wlo(p2.lo * p3.lo) : wlo(p1.lo * p3.lo);
        double ratio_hi = whi(4.0 * whi(1.0 + sig_ps.hi) * p_s / wlo(F_s * F_s * prod_lo));
        double d_norm_lo = wlo(1.0 - ratio_hi);
        if (d_norm_lo > 0.04) {
            double nv = sqrt(1.0 + u_hi * ratio_hi / d_norm_lo) * (1.0 + 1.0e-13);
            if (nv < nrm_ub) nrm_ub = nv;
            if (llo_lo >= 1.5) {
                double f0 = M_E_HI * llo_lo * exp(-llo_lo) * (1.0 + EPS_T);
                double n_eig = (1.0 + (1.0/sqrt(3.0) + 1.0)/(2.0*sqrt(d_norm_lo))) * f0 * (1.0 + 1.0e-12);
                if (n_eig < nrm_ub) nrm_ub = n_eig;
            }
        }
    }

    double ub_spec_0 = spectral_ub_for_md(s23, Ft0, p1, p3, nrm_ub);
    double ub_spec_1 = spectral_ub_for_md(s31, Ft1, p2, p3, nrm_ub);
    double ub_spec = dmax(ub_spec_0, ub_spec_1);
    if (ub_spec < 1.0) { *out_ub = ub_spec; return 2; }

    if (b->hi[4] <= 0.0002) return eval_boundary_side(b, 0, out_ub, out_dim);
    if (b->lo[4] >= 0.9998) return eval_boundary_side(b, 1, out_ub, out_dim);
    if (b->lo[4] < 0.0002 && b->hi[4] > 0.0002) { *out_dim = 4; *out_ub = ub_spec; return 0; }
    if (b->lo[4] < 0.9998 && b->hi[4] > 0.9998) { *out_dim = 4; *out_ub = ub_spec; return 0; }

    /* Interior MVT Interval AD using exact cancelled combine_CH_expv for |d| <= 12 & d < -1,
     * and real eigenmode decomposition for d > 1! */
    double mids[6], rad[6];
    for (int i = 0; i < 6; i++) { mids[i] = 0.5*(b->lo[i] + b->hi[i]); rad[i] = 0.5*(b->hi[i] - b->lo[i])*(1.0 + EPS_A); }
    IV hM[3], LhM[3], FM[3][3];
    if (eval_mid_pt(mids, hM, LhM, FM)) {
        static const double fsc[6] = {5.25, 5.25, 5.25, 0.50, 0.50, 0.55};
        int bd = 0; double bw = -1.0;
        for (int i = 0; i < 6; i++) { double w = (b->hi[i]-b->lo[i])/fsc[i]; if (w > bw) { bw = w; bd = i; } }
        *out_dim = bd; *out_ub = 999.0; return 0;
    }

    Jet js12 = j_var(b->lo[0], b->hi[0], 0), js23 = j_var(b->lo[1], b->hi[1], 1), js31 = j_var(b->lo[2], b->hi[2], 2);
    Jet jJ = j_var(b->lo[3], b->hi[3], 3), jt1 = j_var(b->lo[4], b->hi[4], 4), jp3 = j_var(b->lo[5], b->hi[5], 5);
    Jet j1 = j_const(1.0), jom_p3 = j_sub(j1, jp3), jom_t1 = j_sub(j1, jt1);
    Jet jp1 = j_mul(jom_p3, jt1), jp2 = j_mul(jom_p3, jom_t1);
    Jet jsig = j_add(j_add(js12, js23), js31);
    Jet jps = j_add(j_add(j_mul(js12,js23), j_mul(js23,js31)), j_mul(js31,js12));
    Jet jFt01 = j_add(js12, j1), jFt10 = js12, jFt12 = j_add(js23, j1), jFt21 = js23, jFt20 = j_add(js31, j1), jFt02 = js31;
    Jet jFt0 = j_add(jFt01, jFt02), jFt1 = j_add(jFt10, jFt12), jFt2 = j_add(jFt20, jFt21);
    Jet Ktilde = j_add(j1, j_add(jsig, jps));
    Jet vtilde = j_scale(0.5, j_add(j_add(j_div_pos(jFt0, jp1), j_div_pos(jFt1, jp2)), j_div_pos(jFt2, jp3)));
    Jet jv = j_mul(jJ, vtilde);
    Jet jK = j_mul(j_sq(jJ), Ktilde);
    Jet jd = j_mul(j_sq(jJ), j_sub(j_sq(vtilde), j_div_pos(Ktilde, j_mul(j_mul(jp1, jp2), jp3))));

    double da = dmax(fabs(jd.v.lo), fabs(jd.v.hi));
    double c_e7 = M_E_HI / 7.0;
    double gs_tot[6] = {0,0,0,0,0,0}, tmp_gs[6];

    /* Use p_s-cancelled real eigenmode branch whenever d > 1.0 (or d > 0.25 when t1 <= 0.20 or t1 >= 0.80)!
     * Multiplying by p1 (when t1 <= 0.5) or p2 (when t1 >= 0.5) cancels ALL 1/p1 or 1/p2 blowups! */
    int use_eig = (da > 12.0 && jd.v.lo > 1.0);
    if (!use_eig && (da <= 12.0 || jd.v.hi < -1.0)) {
        IV C, H, Hp;
        if (da <= 12.0) {
            C = iv_pt(1.0); H = iv_pt(1.0); Hp = iv_pt(1.0/6.0);
            IV tC = C, tH = H, tHp = Hp;
            for (int k = 1; k <= 13; k++) {
                tC = iv_scale(1.0/((2*k-1)*(2*k)), iv_mul(tC, jd.v));
                tH = iv_scale(1.0/((2*k)*(2*k+1)), iv_mul(tH, jd.v));
                tHp = iv_scale((double)(k+1)/((double)k*(2*k+2)*(2*k+3)), iv_mul(tHp, jd.v));
                C = iv_add(C, tC); H = iv_add(H, tH); Hp = iv_add(Hp, tHp);
            }
            double rem = pow(da, 14) / 3.048883446117138e29 * cosh(sqrt(da));
            C = iv_mk(wlo(C.lo-rem), whi(C.hi+rem)); H = iv_mk(wlo(H.lo-rem), whi(H.hi+rem)); Hp = iv_mk(wlo(Hp.lo-rem), whi(Hp.hi+rem));
        } else {
            IV neg_d = iv_neg(jd.v), sd = iv_sqrt(neg_d);
            C = iv_cos(sd); H = iv_div_pos(iv_sin(sd), sd);
            Hp = iv_div_pos(iv_sub(H, C), iv_scale(2.0, neg_d));
        }
        IV ev = iv_exp(iv_neg(jv.v));

        Jet zeroJ = j_const(0.0);
        Jet h01_H = j_scale(-2.0, j_mul(jJ, j_sub(j_div_pos(js31, jp1), j_div_pos(jFt12, jp2))));
        Jet h02_C = j_const(2.0);
        Jet h02_H = j_mul(jJ, j_add(j_sub(j_div_pos(j_sub(jFt01, js31), jp1), j_div_pos(jFt2, jp3)), j_div_pos(jFt1, jp2)));
        Jet h12_C = j_const(2.0);
        Jet h12_H = j_mul(jJ, j_add(j_sub(j_div_pos(j_sub(js12, jFt12), jp2), j_div_pos(jFt2, jp3)), j_div_pos(jFt0, jp1)));

        IV hd01 = mvt_enclose(combine_CH_expv_deg0(zeroJ, h01_H, jv, jd, C, H, Hp, ev, jJ.v), iv_sub(hM[0], hM[1]), rad, tmp_gs);
        for (int k=0;k<6;k++) gs_tot[k] += tmp_gs[k];
        IV hd02 = mvt_enclose(combine_CH_expv_deg0(h02_C, h02_H, jv, jd, C, H, Hp, ev, jJ.v), iv_sub(hM[0], hM[2]), rad, tmp_gs);
        for (int k=0;k<6;k++) gs_tot[k] += tmp_gs[k];
        IV hd12 = mvt_enclose(combine_CH_expv_deg0(h12_C, h12_H, jv, jd, C, H, Hp, ev, jJ.v), iv_sub(hM[1], hM[2]), rad, tmp_gs);
        for (int k=0;k<6;k++) gs_tot[k] += tmp_gs[k];

        /* Prune md == 2 strictly */
        if ((hd02.lo > 0.0 && hd12.hi < 0.0) || (hd12.lo > 0.0 && hd02.hi < 0.0)) { *out_ub = 0.0; return 1; }
        /* Check single-md spectral cuts */
        int md0_imp = (hd01.lo > 0.0 && hd02.lo > 0.0) || (hd01.hi < 0.0 && hd02.hi < 0.0);
        int md1_imp = (hd01.hi < 0.0 && hd12.lo > 0.0) || (hd01.lo > 0.0 && hd12.hi < 0.0);
        if (md0_imp && md1_imp) { *out_ub = 0.0; return 1; }
        if (md0_imp && ub_spec_1 < 1.0) { *out_ub = ub_spec_1; return 2; }
        if (md1_imp && ub_spec_0 < 1.0) { *out_ub = ub_spec_0; return 2; }

        Jet L_C[3] = { j_scale(2.0, j_mul(jJ, js31)), j_scale(2.0, j_mul(jJ, jFt12)), j_scale(-2.0, j_mul(jJ, jFt2)) };
        Jet L_H[3] = {
            j_scale(2.0, j_mul(j_sq(jJ), j_sub(j_div_pos(Ktilde, jp2), j_mul(vtilde, js31)))),
            j_scale(2.0, j_mul(j_sq(jJ), j_sub(j_div_pos(Ktilde, jp1), j_mul(vtilde, jFt12)))),
            j_scale(-2.0, j_mul(j_sq(jJ), j_sub(j_div_pos(Ktilde, j_mul(jom_p3, j_mul(jt1, jom_t1))), j_mul(vtilde, jFt2))))
        };

        /* Check fallback Bound A */
        IV Lh_iv[3];
        for (int i = 0; i < 3; i++) {
            Lh_iv[i] = mvt_enclose(combine_CH_expv(L_C[i], L_H[i], jv, jd, C, H, Hp, ev, jJ.v), LhM[i], rad, tmp_gs);
            for (int k=0;k<6;k++) gs_tot[k] += 10.0 * tmp_gs[k];
        }
        IV w01_v = iv_mul_pos(J, iv_add(iv_add(s12, one), s12));
        IV w12_v = iv_mul_pos(J, iv_add(iv_add(s23, one), s23));
        IV w02_v = iv_mul_pos(J, iv_add(iv_add(s31, one), s31));
        IV base_u = iv_add(iv_add(iv_mul(w01_v, iv_abs(hd01)), iv_mul(w12_v, iv_abs(hd12))), iv_mul(w02_v, iv_abs(hd02)));
        double max_u = dmax(dmax(iv_abs(Lh_iv[0]).hi, iv_abs(Lh_iv[1]).hi), iv_abs(Lh_iv[2]).hi);
        double best_ub = c_e7 * whi(base_u.hi + whi(10.0 * max_u));
        if (best_ub < 1.0) { *out_ub = best_ub; return 2; }

        int s01 = (hd01.lo >= 0.0) ? 1 : (hd01.hi <= 0.0 ? -1 : 0);
        int s02 = (hd02.lo >= 0.0) ? 1 : (hd02.hi <= 0.0 ? -1 : 0);
        int sgn12 = (hd12.lo >= 0.0) ? 1 : (hd12.hi <= 0.0 ? -1 : 0);
        int hi_i = -1, lo_i = -1;
        if (s01 > 0 && sgn12 > 0) { hi_i = 0; lo_i = 2; }
        else if (s01 < 0 && s02 > 0) { hi_i = 1; lo_i = 2; }
        else if (s02 < 0 && s01 > 0) { hi_i = 2; lo_i = 1; }
        else if (sgn12 < 0 && s01 < 0) { hi_i = 2; lo_i = 0; }
        if (hi_i >= 0) {
            Jet w01 = j_mul(jJ, j_add(jFt01, jFt10)), w12 = j_mul(jJ, j_add(jFt12, jFt21)), w02 = j_mul(jJ, j_add(jFt20, jFt02));
            Jet bu_C = j_add(j_scale((double)sgn12, j_mul(w12, h12_C)), j_scale((double)s02, j_mul(w02, h02_C)));
            Jet bu_H = j_add(j_add(j_scale((double)s01, j_mul(w01, h01_H)), j_scale((double)sgn12, j_mul(w12, h12_H))),
                             j_scale((double)s02, j_mul(w02, h02_H)));
            IV buM = iv_add(iv_add(iv_mul(iv_add(FM[0][1], FM[1][0]), iv_abs(iv_sub(hM[0], hM[1]))),
                                   iv_mul(iv_add(FM[1][2], FM[2][1]), iv_abs(iv_sub(hM[1], hM[2])))),
                            iv_mul(iv_add(FM[2][0], FM[0][2]), iv_abs(iv_sub(hM[0], hM[2]))));
            double gs1[6], gs2[6];
            Jet AC1 = j_add(bu_C, j_scale(10.0, L_C[hi_i])), AH1 = j_add(bu_H, j_scale(10.0, L_H[hi_i]));
            Jet AC2 = j_add(bu_C, j_scale(-10.0, L_C[lo_i])), AH2 = j_add(bu_H, j_scale(-10.0, L_H[lo_i]));
            Jet bA1_j = j_scale(c_e7, combine_CH_expv(AC1, AH1, jv, jd, C, H, Hp, ev, jJ.v));
            Jet bA2_j = j_scale(c_e7, combine_CH_expv(AC2, AH2, jv, jd, C, H, Hp, ev, jJ.v));
            IV bA1 = mvt_enclose(bA1_j, iv_scale(c_e7, iv_add(buM, iv_scale(10.0, LhM[hi_i]))), rad, gs1);
            IV bA2 = mvt_enclose(bA2_j, iv_scale(c_e7, iv_add(buM, iv_scale(-10.0, LhM[lo_i]))), rad, gs2);
            double bA_mvt = dmax(bA1.hi, bA2.hi);
            if (bA_mvt < best_ub) best_ub = bA_mvt;
            if (bA_mvt < 1.0) { *out_ub = bA_mvt; return 2; }
            for (int k=0;k<6;k++) gs_tot[k] = (bA1.hi >= bA2.hi) ? gs1[k] : gs2[k];
        }
        int bd = 0; double bg = -1.0;
        for (int i = 0; i < 6; i++) { if (gs_tot[i] > bg) { bg = gs_tot[i]; bd = i; } }
        *out_dim = bd; *out_ub = best_ub; return 0;
    } else if (use_eig) {
        int small_side = (b->hi[4] <= 0.5) ? 0 : 1;
        Jet jF01 = j_mul(jJ, jFt01), jF10 = j_mul(jJ, jFt10), jF12 = j_mul(jJ, jFt12), jF21 = j_mul(jJ, jFt21);
        Jet jF20 = j_mul(jJ, jFt20), jF02 = j_mul(jJ, jFt02);
        Jet jF0 = j_add(jF01, jF02), jF1 = j_add(jF10, jF12), jF2 = j_add(jF20, jF21);
        Jet jmw = j_sub(j1, j_scale(2.0, jp3));
        Jet jw0[3] = {j_scale(2.0, jp3), j_scale(2.0, jp3), j_scale(-2.0, jom_p3)};
        Jet vt, K_ab, dt, sdt, lhi_ps, llo, em, ep, pAw0[3], Aw0_other[3];
        Aw0_other[0] = Aw0_other[1] = Aw0_other[2] = j_const(0.0);
        if (small_side == 0) {
            /* Cancel 1/p1 completely! */
            vt = j_scale(0.5, j_add(jF0, j_mul(jp1, j_add(j_div_pos(jF1, jp2), j_div_pos(jF2, jp3)))));
            K_ab = j_div_pos(jK, j_mul(jp2, jp3));
            dt = j_sub(j_sq(vt), j_mul(jp1, K_ab));
            if (dt.v.lo <= 1.0e-12) {
                static const double fsc[6] = {5.25, 5.25, 5.25, 0.50, 0.50, 0.55};
                int bd = 0; double bw = -1.0;
                for (int i = 0; i < 6; i++) { double w = (b->hi[i]-b->lo[i])/fsc[i]; if (w > bw) { bw = w; bd = i; } }
                *out_dim = bd; *out_ub = 999.0; return 0;
            }
            sdt = j_sqrt(dt); lhi_ps = j_add(vt, sdt);
            llo = j_div_pos(K_ab, lhi_ps);
            em = j_exp(j_neg(llo));
            ep = j_exp(j_neg(j_div_pos(lhi_ps, jp1)));
            pAw0[0] = j_scale(2.0, jF02);
            Aw0_other[1] = j_div_pos(j_scale(2.0, jF12), jp2);
            Aw0_other[2] = j_neg(j_div_pos(j_scale(2.0, jF2), jp3));
            pAw0[1] = j_mul(jp1, Aw0_other[1]);
            pAw0[2] = j_mul(jp1, Aw0_other[2]);
        } else {
            /* Cancel 1/p2 completely! */
            vt = j_scale(0.5, j_add(jF1, j_mul(jp2, j_add(j_div_pos(jF0, jp1), j_div_pos(jF2, jp3)))));
            K_ab = j_div_pos(jK, j_mul(jp1, jp3));
            dt = j_sub(j_sq(vt), j_mul(jp2, K_ab));
            if (dt.v.lo <= 1.0e-12) {
                static const double fsc[6] = {5.25, 5.25, 5.25, 0.50, 0.50, 0.55};
                int bd = 0; double bw = -1.0;
                for (int i = 0; i < 6; i++) { double w = (b->hi[i]-b->lo[i])/fsc[i]; if (w > bw) { bw = w; bd = i; } }
                *out_dim = bd; *out_ub = 999.0; return 0;
            }
            sdt = j_sqrt(dt); lhi_ps = j_add(vt, sdt);
            llo = j_div_pos(K_ab, lhi_ps);
            em = j_exp(j_neg(llo));
            ep = j_exp(j_neg(j_div_pos(lhi_ps, jp2)));
            Aw0_other[0] = j_div_pos(j_scale(2.0, jF02), jp1);
            pAw0[0] = j_mul(jp2, Aw0_other[0]);
            pAw0[1] = j_scale(2.0, jF12);
            Aw0_other[2] = j_neg(j_div_pos(j_scale(2.0, jF2), jp3));
            pAw0[2] = j_mul(jp2, Aw0_other[2]);
        }
        Jet two_sdt = j_scale(2.0, sdt), ps_small = (small_side == 0) ? jp1 : jp2;
        Jet pis[3] = {jp1, jp2, jp3}, hB[3], LhB[3];
        Jet llo_em = j_mul(llo, em);
        IV h_iv[3], Lh_iv[3];
        for (int i = 0; i < 3; i++) {
            Jet clo = j_div_pos(j_sub(j_mul(lhi_ps, jw0[i]), pAw0[i]), two_sdt);
            Jet chi = j_div_pos(j_sub(pAw0[i], j_mul(ps_small, j_mul(llo, jw0[i]))), two_sdt);
            hB[i] = j_add(jmw, j_add(j_mul(em, clo), j_mul(ep, chi)));
            if (i == small_side) {
                LhB[i] = j_add(j_mul(ps_small, j_mul(llo_em, clo)), j_mul(lhi_ps, j_mul(ep, chi)));
            } else {
                Jet lhi_chi = j_div_pos(j_mul(lhi_ps, j_sub(Aw0_other[i], j_mul(llo, jw0[i]))), two_sdt);
                LhB[i] = j_mul(pis[i], j_add(j_mul(llo_em, clo), j_mul(ep, lhi_chi)));
            }
            h_iv[i] = mvt_enclose(hB[i], hM[i], rad, tmp_gs);
            for (int k=0;k<6;k++) gs_tot[k] += tmp_gs[k];
            Lh_iv[i] = mvt_enclose(LhB[i], LhM[i], rad, tmp_gs);
            for (int k=0;k<6;k++) gs_tot[k] += 10.0 * tmp_gs[k];
        }
        if (h_iv[2].lo > dmin(h_iv[0].hi, h_iv[1].hi) && h_iv[2].hi < dmax(h_iv[0].lo, h_iv[1].lo)) { *out_ub = 0.0; return 1; }
        int md0_imp = (h_iv[0].lo > dmax(h_iv[1].hi, h_iv[2].hi)) || (h_iv[0].hi < dmin(h_iv[1].lo, h_iv[2].lo));
        int md1_imp = (h_iv[1].lo > dmax(h_iv[0].hi, h_iv[2].hi)) || (h_iv[1].hi < dmin(h_iv[0].lo, h_iv[2].lo));
        if (md0_imp && md1_imp) { *out_ub = 0.0; return 1; }
        if (md0_imp && ub_spec_1 < 1.0) { *out_ub = ub_spec_1; return 2; }
        if (md1_imp && ub_spec_0 < 1.0) { *out_ub = ub_spec_0; return 2; }

        IV base_u = iv_add(iv_add(iv_mul(iv_add(jF01.v, jF10.v), iv_abs(iv_sub(h_iv[1], h_iv[0]))),
                                  iv_mul(iv_add(jF12.v, jF21.v), iv_abs(iv_sub(h_iv[2], h_iv[1])))),
                           iv_mul(iv_add(jF20.v, jF02.v), iv_abs(iv_sub(h_iv[0], h_iv[2]))));
        double max_u = dmax(dmax(iv_abs(Lh_iv[0]).hi, iv_abs(Lh_iv[1]).hi), iv_abs(Lh_iv[2]).hi);
        double best_ub = c_e7 * whi(base_u.hi + whi(10.0 * max_u));
        if (best_ub < 1.0) { *out_ub = best_ub; return 2; }

        Jet FB[3][3]; FB[0][1]=jF01; FB[1][0]=jF10; FB[1][2]=jF12; FB[2][1]=jF21; FB[2][0]=jF20; FB[0][2]=jF02;
        static const int ords[4][3] = {{1,0,2}, {2,0,1}, {0,1,2}, {2,1,0}};
        for (int p = 0; p < 4; p++) {
            int hi_i = ords[p][0], md_i = ords[p][1], lo_i = ords[p][2];
            if (!(h_iv[hi_i].lo >= h_iv[md_i].hi && h_iv[md_i].lo >= h_iv[lo_i].hi)) continue;
            Jet d1B = j_sub(hB[hi_i], hB[md_i]), d2B = j_sub(hB[md_i], hB[lo_i]), dtB = j_add(d1B, d2B);
            IV  d1M = iv_sub(hM[hi_i], hM[md_i]), d2M = iv_sub(hM[md_i], hM[lo_i]), dtM = iv_add(d1M, d2M);
            Jet buB = j_add(j_add(j_mul(j_add(FB[hi_i][md_i], FB[md_i][hi_i]), d1B),
                                  j_mul(j_add(FB[lo_i][md_i], FB[md_i][lo_i]), d2B)),
                            j_mul(j_add(FB[hi_i][lo_i], FB[lo_i][hi_i]), dtB));
            IV  buM = iv_add(iv_add(iv_mul(iv_add(FM[hi_i][md_i], FM[md_i][hi_i]), d1M),
                                    iv_mul(iv_add(FM[lo_i][md_i], FM[md_i][lo_i]), d2M)),
                             iv_mul(iv_add(FM[hi_i][lo_i], FM[lo_i][hi_i]), dtM));
            double gsA1[6], gsA2[6];
            IV bA1 = mvt_enclose(j_scale(c_e7, j_add(buB, j_scale(10.0, LhB[hi_i]))),
                                 iv_scale(c_e7, iv_add(buM, iv_scale(10.0, LhM[hi_i]))), rad, gsA1);
            IV bA2 = mvt_enclose(j_scale(c_e7, j_add(buB, j_scale(10.0, j_neg(LhB[lo_i])))),
                                 iv_scale(c_e7, iv_add(buM, iv_scale(10.0, iv_neg(LhM[lo_i])))), rad, gsA2);
            double bA_mvt = dmax(bA1.hi, bA2.hi);
            if (bA_mvt < best_ub) best_ub = bA_mvt;
            if (bA_mvt < 1.0) { *out_ub = bA_mvt; return 2; }
            for (int k = 0; k < 6; k++) gs_tot[k] = (bA1.hi >= bA2.hi) ? gsA1[k] : gsA2[k];
        }
        int bd = 0; double bg = -1.0;
        for (int i = 0; i < 6; i++) { if (gs_tot[i] > bg) { bg = gs_tot[i]; bd = i; } }
        *out_dim = bd; *out_ub = best_ub; return 0;
    }

    static const double fsc[6] = {5.25, 5.25, 5.25, 0.50, 0.50, 0.55};
    int bd = 0; double bw = -1.0;
    for (int i = 0; i < 6; i++) { double w = (b->hi[i]-b->lo[i])/fsc[i]; if (w > bw) { bw = w; bd = i; } }
    *out_dim = bd; *out_ub = 999.0; return 0;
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
    uint64_t evals, pr, cert;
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
                fprintf(stderr, "  [SLOW task %d] sp=%zu box: s=[%.4f,%.4f] [%.4f,%.4f] [%.4f,%.4f] J=[%.4f,%.4f] t1=[%.5f,%.5f] p3=[%.4f,%.4f]\n",
                        idx, sp, b.lo[0],b.hi[0], b.lo[1],b.hi[1], b.lo[2],b.hi[2],
                        b.lo[3],b.hi[3], b.lo[4],b.hi[4], b.lo[5],b.hi[5]);
                fflush(stderr);
            }
            double ub = 0.0; int dim = 0;
            int st = eval_box6_partC(&b, &ub, &dim);
            if (st == 1) { ta->pr++; continue; }
            if (st == 2) {
                ta->cert++;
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
        if ((idx + 1) % 5000 == 0) {
            printf("  completed task %d / %d (thread evals=%llu, cert=%llu, pr=%llu)\n",
                   idx + 1, ta->pool->n_tasks, (unsigned long long)ta->evals,
                   (unsigned long long)ta->cert, (unsigned long long)ta->pr);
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
    printf("=== STEP 0: Certifying 8-Tier u_* Norms & 6x9 (u_*, v) Table (Strict IEEE-754) ===\n");
    for (int i = 0; i < NU_TIERS; i++)
        NRM_U[i] = certify_2x2_box(U_TIERS[i], U_TARGETS[i], 0.0, 24.0, 0);
    certify_2x2_box(0.250, 1.1360, 0.0, 0.80, 0);
    certify_2x2_box(0.250, 1.1360, 3.20, 24.0, 0);
    NRM_LAM30 = certify_2x2_lam(0.250, 3.00, 0.990);
    NRM_LAM27 = certify_2x2_lam(0.250, 2.70, 1.070);
    NRM_LAM24 = certify_2x2_lam(0.250, 2.40, 1.145);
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
            NRM_TABLE[iu][iv] = certify_2x2_box(U_EDGES[iu], raw_targets[iu][iv], V_EDGES[iv], V_EDGES[iv+1], 1);
    printf("  [6x9 (u_*, v) Certified Norm Table] ALL 54 cells certified in %.2fs!\n", wall_time() - t0);

    double p3_cut = sqrt(4.0 * 0.223 * 0.777) * NRM_U[NU_TIERS - 1];
    if (!(p3_cut < 1.0 && 25.0 * M_E_HI * 0.014 < 1.0)) {
        fprintf(stderr, "Analytical cuts failed!\n"); return 1;
    }
    printf("  Analytical cuts: p3 outside [0.223,0.777] -> %.6f < 1; J<=0.014 -> %.6f < 1; J>=1.00 -> ||F||<=%.6f < 1 [PROVED]\n\n",
           p3_cut, 25.0 * M_E_HI * 0.014, NRM_LAM30);

    static const double S_GRID[8]  = {0.0, 0.075, 0.15, 0.45, 1.0, 2.0, 3.5, 5.25};
    static const double J_GRID[11] = {0.014, 0.04, 0.10, 0.17, 0.24, 0.31, 0.40, 0.52, 0.66, 0.82, 1.00};
    static const double T_GRID[13] = {0.0, 0.0002, 0.01, 0.05, 0.20, 0.35, 0.50, 0.65, 0.80, 0.95, 0.99, 0.9998, 1.0};
    static const double P_GRID[7]  = {0.223, 0.32, 0.42, 0.50, 0.58, 0.68, 0.777};

    printf("=== STEP 1: Certifying ENTIRE Case 3 Core (md != C, u_* in [0.040, 0.250]) on 12 Cores ===\n");
    int max_tasks = 7 * 7 * 7 * 10 * 12 * 6;
    Box6 *tasks = (Box6*)malloc(max_tasks * sizeof(Box6));
    int nt_cnt = 0;
    for (int a = 0; a < 7; a++)
    for (int b = 0; b < 7; b++)
    for (int c = 0; c < 7; c++) {
        double s0 = S_GRID[a], s1 = S_GRID[b], s2 = S_GRID[c];
        if (s0 + s1 + s2 + s0*s1 + s1*s2 + s2*s0 > SMAX_C) continue;
        for (int iJ = 0; iJ < 10; iJ++)
        for (int it = 0; it < 12; it++)
        for (int ip = 0; ip < 6; ip++) {
            Box6 bx = {
                {S_GRID[a], S_GRID[b], S_GRID[c], J_GRID[iJ],   T_GRID[it],   P_GRID[ip]},
                {S_GRID[a+1], S_GRID[b+1], S_GRID[c+1], J_GRID[iJ+1], T_GRID[it+1], P_GRID[ip+1]}
            };
            tasks[nt_cnt++] = bx;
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
    uint64_t tot_evals = 0, tot_pr = 0, tot_cert = 0;
    double grand_max = 0.0; Box6 worst_b; int any_fail = 0;
    for (int i = 0; i < n_threads; i++) {
        pthread_join(ths[i], NULL);
        tot_evals += args[i].evals; tot_pr += args[i].pr; tot_cert += args[i].cert;
        if (args[i].max_cert > grand_max) { grand_max = args[i].max_cert; worst_b = args[i].worst_box; }
        any_fail |= args[i].failed;
    }
    free(tasks);
    if (any_fail) { printf("CERTIFICATION FAILED!\n"); return 1; }
    printf("\n==============================================================================\n");
    printf("  THEOREM B2 (CASE 3: md != C, ALL 6-EDGE 3-VISIBLE + 5-HIDDEN M=8 GRAPHS)\n");
    printf("  100%% CERTIFIED in %.2fs (Step 1: %.2fs, %.2fM boxes/sec)!\n",
           wall_time() - t_all, wall_time() - t1, tot_evals / ((wall_time() - t1) * 1.0e6));
    printf("  Total evals: %llu | PRUNE: %llu | CERT: %llu\n",
           (unsigned long long)tot_evals, (unsigned long long)tot_pr, (unsigned long long)tot_cert);
    printf("  Global certified upper bound: %.15f < 1.0!\n", grand_max);
    printf("  Tightest leaf box: s=[%.6f,%.6f]x[%.6f,%.6f]x[%.6f,%.6f], J=[%.6f,%.6f], t1=[%.6f,%.6f], p3=[%.6f,%.6f]\n",
           worst_b.lo[0], worst_b.hi[0], worst_b.lo[1], worst_b.hi[1], worst_b.lo[2], worst_b.hi[2],
           worst_b.lo[3], worst_b.hi[3], worst_b.lo[4], worst_b.hi[4], worst_b.lo[5], worst_b.hi[5]);
    printf("==============================================================================\n");
    return 0;
}

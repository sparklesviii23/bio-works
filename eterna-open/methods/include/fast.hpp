// Fast exact folding in the Full Turner 2004 model (-d2, interior loops <= 30), same energies as full_turner.hpp.
//   Two<..>: lowest and second-lowest energy, counted with multiplicity (gap 0 = tie), random traceback among optima.
//   partition:    partition function; every site carries a factor exp(shift / (n rt)), so that the result is Z exp(shift / rt).  With shift = lowest
//                 energy nothing overflows, also far below -100 kcal/mol and at low temperature; lnPartition returns the true ln Z.
// Motifs: a connected set of loops of a target is folded alone.  The inside of every inner boundary pair is removed (its two
// sites become neighbours, marked `leaf`), the pair itself is kept with inner energy 0.  With `root` = false the pair
// (0,n-1) is forced.  With -d2 every loop energy depends only on letters of the loop, so a better motif is a better structure.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include "full_turner.hpp"
#if defined(__ARM_NEON)
#include <arm_neon.h>
#endif
#include <random>
namespace fast {
using ft::INF; using ft::Word; using ft::TYPE; using ft::REV;

struct Shape {           // what may be folded
  int n = 0; bool root = true; std::vector<char> leaf;   // leaf[k] = 1: sites k, k+1 form an inner boundary pair; 2 for its right end
  std::vector<int> nm;                                    // nm[i]: first marked site >= i
  explicit Shape(int n_ = 0, bool r = true) : n(n_), root(r), leaf(n_ + 1, 0) { fix(); }
  void fix() { nm.assign(n + 2, n + 1); for (int i = n - 1; i >= 0; i--) nm[i] = leaf[i] ? i : nm[i + 1]; }
  bool freeRun(int a, int b) const { return a > b || nm[a] > b; }  // sites a..b may all be unpaired
};

struct Tables { int gen[31][64]; double xgen[31][64]; int bul[64], one[64]; double xbul[64], xone[64]; };  // bul, one: bulges and 1xn loops, by 30-b  // generic interior loops by a and 30-b
struct Two { int a = INF, b = INF; void add(int x, int y) { if (x < a) { b = std::min(a, y); a = x; } else b = std::min(b, x); } };

struct Folder {
  const ft::Model &m; Tables g; int n = 0, W = 0; const Shape *s = nullptr; const Word *w = nullptr;
  std::vector<int> Ba, Bb, Ga, Gb, Ha, Hb, Ea, Eb, Ma, Mb, Na, Nb, Ua, Ub, Qa, Qb;   // B, B + inner mismatch, Qm (row i), Qm1 (row j), exterior suffix
  std::vector<double> xB, xG, xH, xE, xM, xN, xU, xQ;
  Tables t; double sc = -1; std::vector<double> pw, pl;   // tables with the factor of the sites of the loop
  explicit Folder(const ft::Model &m_, double rt = ft::RT) : m(m_) {
    for (int c = 0; c < 64; c++) { int b = 30 - c; g.bul[c] = b >= 2 && b <= 30 ? m.P.bu[b] : INF; g.one[c] = b >= 3 && b <= 29 ? m.P.il[b + 1] + std::min(m.P.maxNinio, (b - 1) * m.P.ninio) : INF;
      g.xbul[c] = g.bul[c] < INF ? std::exp(-g.bul[c] / rt) : 0; g.xone[c] = g.one[c] < INF ? std::exp(-g.one[c] / rt) : 0; }
    for (int a = 0; a <= 30; a++) for (int c = 0; c < 64; c++) { int b = 30 - c; g.gen[a][c] = INF; g.xgen[a][c] = 0;
      if (b < 0 || a + b > 30 || a < 2 || b < 2 || (a == 2 && b <= 3) || (b == 2 && a == 3)) continue;
      g.gen[a][c] = m.P.il[a + b] + std::min(m.P.maxNinio, std::abs(a - b) * m.P.ninio); g.xgen[a][c] = std::exp(-g.gen[a][c] / rt); }
  }
  size_t ix(int i, int j) const { return (size_t)i * W + j; }
  static void scan(const int *xa, const int *xb, const int *ya, const int *yb, int len, int add, Two &r) {  // min over xa+ya, with seconds
    int k = 0;
#if defined(__ARM_NEON)
    int32x4_t A = vdupq_n_s32(INF), B = vdupq_n_s32(INF);
    for (; k + 4 <= len; k += 4) { int32x4_t p = vld1q_s32(xa + k), q = vld1q_s32(ya + k), v = vaddq_s32(p, q);
      int32x4_t u = vminq_s32(vaddq_s32(p, vld1q_s32(yb + k)), xb ? vaddq_s32(vld1q_s32(xb + k), q) : vdupq_n_s32(INF));
      B = vminq_s32(vminq_s32(B, u), vmaxq_s32(A, v)); A = vminq_s32(A, v); }
    int ta[4], tb[4]; vst1q_s32(ta, A); vst1q_s32(tb, B);
    for (int c = 0; c < 4; c++) if (ta[c] < INF) r.add(ta[c] + add, std::min(INF, tb[c] + add));
#endif
    for (; k < len; k++) { int v = xa[k] + ya[k]; if (v < INF) r.add(v + add, std::min(xa[k] + yb[k], xb ? xb[k] + ya[k] : INF) + add); }
  }
  // interior loops with an energy of their own: stack, bulge of one site, 1x1, 1x2, 2x1, 2x2, 2x3, 3x2
  template <class F> void specials(int i, int j, F f) const {
    static const int A[9] = {0, 0, 1, 1, 1, 2, 2, 2, 3}, B[9] = {0, 1, 0, 1, 2, 1, 2, 3, 2};
    for (int c = 0; c < 9; c++) { int k = i + 1 + A[c], l = j - 1 - B[c]; if (l > k && s->freeRun(i + 1, k - 1) && s->freeRun(l + 1, j - 1)) f(k, l); } }
  bool pairOK(int i, int j) const { if (s->leaf[i] || s->leaf[j]) return s->leaf[i] == 1 && j == i + 1; return TYPE[(*w)[i]][(*w)[j]] >= 0; }
  int inner(int i, int j) const { int t = REV[TYPE[(*w)[i]][(*w)[j]]]; return i > 0 && j + 1 < n ? m.P.mmI[t][(*w)[j + 1]][(*w)[i - 1]] : 0; }
  int innerOne(int i, int j) const { int t = REV[TYPE[(*w)[i]][(*w)[j]]]; return i > 0 && j + 1 < n ? m.P.mm1n[t][(*w)[j + 1]][(*w)[i - 1]] : 0; }
  int innerAU(int i, int j) const { return m.au(TYPE[(*w)[i]][(*w)[j]]); }
  bool hairpinOK(int i, int j) const { return j - i > 3 && s->freeRun(i + 1, j - 1); }

  Two fold(const Word &w_, const Shape &s_) {
    w = &w_; s = &s_; n = (int)w_.size(); W = n + 8; size_t N = (size_t)(n + 2) * W;
    for (auto *v : {&Ba, &Bb, &Ga, &Gb, &Ha, &Hb, &Ea, &Eb, &Ma, &Mb, &Na, &Nb, &Ua, &Ub}) v->assign(N, INF);
    const Word &x = w_;
    for (int i = n - 1; i >= 0; i--) for (int j = i + 1; j < n; j++) {
      if (pairOK(i, j)) { Two r;
        if (s->leaf[i]) r.add(0, INF);
        else { if (hairpinOK(i, j)) r.add(m.hairpin(x, i, j), INF);
          specials(i, j, [&](int k, int l) { int b = Ba[ix(k, l)]; if (b < INF) { int e = m.interior(x, i, j, k, l); r.add(b + e, std::min(INF, Bb[ix(k, l)] + e)); } });
          int t = TYPE[x[i]][x[j]], mm = m.P.mmI[t][x[i + 1]][x[j - 1]], m1 = m.P.mm1n[t][x[i + 1]][x[j - 1]], au = m.au(t);
          for (int a = 0; a < 2; a++) { int k = i + 1 + a; if (a && s->leaf[i + 1]) break;   // a = 0: bulge on the right, b >= 2;  a = 1: 1xb, b >= 3
            int lo = std::max(k + 1, j - 1 - (30 - a)), hi = j - 3 - a; while (lo <= hi && !s->freeRun(lo + 1, j - 1)) lo++; if (lo > hi) continue;
            int c = 30 - (j - 1 - lo); if (a == 0) scan(&g.bul[c], nullptr, &Ea[ix(k, lo)], &Eb[ix(k, lo)], hi - lo + 1, au, r); else scan(&g.one[c], nullptr, &Ha[ix(k, lo)], &Hb[ix(k, lo)], hi - lo + 1, m1, r); }
          for (int a = 2; a <= 30; a++) { int k = i + 1 + a; if (k >= j - 1 || s->leaf[k - 1] || (a == 2 && s->leaf[i + 1])) break;   // bulge on the left; ax1
            size_t q = ix(k, j - 1); if (Ea[q] < INF) r.add(Ea[q] + g.bul[30 - a] + au, std::min(INF, Eb[q] + g.bul[30 - a] + au));
            if (a >= 3 && a < 30 && k < j - 2 && !s->leaf[j - 1]) { q = ix(k, j - 2); if (Ha[q] < INF) r.add(Ha[q] + g.one[30 - a] + m1, std::min(INF, Hb[q] + g.one[30 - a] + m1)); } }
          for (int a = 2; a <= 28; a++) { int k = i + 1 + a; if (k + 1 >= j - 2) break; if (s->leaf[k - 1] || (a == 2 && s->leaf[i + 1])) break;
            int lo = std::max(k + 1, j - 1 - (30 - a)), hi = j - 3; if (lo > hi) break;             // b = j-1-l >= 2
            if (!s->freeRun(lo + 1, j - 1)) { while (lo <= hi && !s->freeRun(lo + 1, j - 1)) lo++; if (lo > hi) continue; }
            scan(&g.gen[a][30 - (j - 1 - lo)], nullptr, &Ga[ix(k, lo)], &Gb[ix(k, lo)], hi - lo + 1, mm, r); }
          if (j - i > 4 && i + 1 < n) { int c = m.mlClose(x, i, j); scan(&Ma[ix(i + 1, i + 1)], &Mb[ix(i + 1, i + 1)], &Na[ix(j - 1, i + 2)], &Nb[ix(j - 1, i + 2)], j - i - 2, c, r); } }
        Ba[ix(i, j)] = r.a; Bb[ix(i, j)] = std::min(INF, r.b);
        if (r.a < INF) { int e = inner(i, j); Ga[ix(i, j)] = r.a + e; Gb[ix(i, j)] = std::min(INF, r.b + e); e = innerOne(i, j); Ha[ix(i, j)] = r.a + e; Hb[ix(i, j)] = std::min(INF, r.b + e); e = innerAU(i, j); Ea[ix(i, j)] = r.a + e; Eb[ix(i, j)] = std::min(INF, r.b + e); } }
      if (i > 0 && j + 1 < n) { Two r;                                    // Qm1: branch starts at i, ends at j or before
        if (j > i + 1 && !s->leaf[j]) r.add(Na[ix(j - 1, i)], Nb[ix(j - 1, i)]);
        if (Ba[ix(i, j)] < INF) { int e = m.mlBranch(x, i, j); r.add(Ba[ix(i, j)] + e, std::min(INF, Bb[ix(i, j)] + e)); }
        Na[ix(j, i)] = r.a; Nb[ix(j, i)] = std::min(INF, r.b);
        Two q; if (r.a < INF) q.add(r.a, r.b); if (!s->leaf[i] && i + 1 < j) q.add(Ua[ix(i + 1, j)], Ub[ix(i + 1, j)]);  // one branch
        Ua[ix(i, j)] = q.a; Ub[ix(i, j)] = std::min(INF, q.b);
        scan(&Ma[ix(i, i)], &Mb[ix(i, i)], &Na[ix(j, i + 1)], &Nb[ix(j, i + 1)], j - i - 1, 0, q);
        Ma[ix(i, j)] = q.a; Mb[ix(i, j)] = std::min(INF, q.b); }
    }
    auto norm = [](int v) { return v > INF / 2 ? INF : v; };   // sums with INF
    if (!s->root) return {norm(Ba[ix(0, n - 1)]), norm(Bb[ix(0, n - 1)])};
    Qa.assign(n + 1, INF); Qb.assign(n + 1, INF); Qa[n] = 0;
    for (int i = n - 1; i >= 0; i--) { Two r; if (!s->leaf[i]) r.add(Qa[i + 1], Qb[i + 1]);
      for (int j = i + 1; j < n; j++) if (Ba[ix(i, j)] < INF) { int e = m.ext(x, i, j); r.add(Ba[ix(i, j)] + e + Qa[j + 1], std::min(INF, std::min(Bb[ix(i, j)] + Qa[j + 1], Ba[ix(i, j)] + Qb[j + 1]) + e)); }
      Qa[i] = r.a; Qb[i] = std::min(INF, r.b); }
    return {norm(Qa[0]), norm(Qb[0])};
  }
  // random optimal structure (leaf pairs included as pairs)
  template <class R> std::vector<int> trace(R &rng) const {
    const Word &x = *w; std::vector<int> p(n, -1); struct Job { char k; int i, j; }; std::vector<Job> st;
    if (s->root) st.push_back({'Q', 0, 0}); else st.push_back({'B', 0, n - 1});
    while (!st.empty()) { Job c = st.back(); st.pop_back(); int cnt = 0; std::vector<Job> pick;
      auto opt = [&](bool ok, std::initializer_list<Job> l) { if (ok && rng() % (unsigned)(++cnt) == 0) pick = l; };
      if (c.k == 'Q') { if (c.i >= n) continue; int v = Qa[c.i]; opt(!s->leaf[c.i] && Qa[c.i + 1] == v, {{'Q', c.i + 1, 0}});
        for (int j = c.i + 1; j < n; j++) if (Ba[ix(c.i, j)] < INF) opt(Ba[ix(c.i, j)] + m.ext(x, c.i, j) + Qa[j + 1] == v, {{'B', c.i, j}, {'Q', j + 1, 0}}); }
      else if (c.k == 'B') { int i = c.i, j = c.j, v = Ba[ix(i, j)]; p[i] = j; p[j] = i; if (s->leaf[i]) continue;
        opt(hairpinOK(i, j) && m.hairpin(x, i, j) == v, {});
        for (int k = i + 1; k < j - 1 && k - i - 1 <= 30; k++) { if (k > i + 1 && s->leaf[k - 1]) break;
          for (int l = j - 1; l > k && k - i - 1 + j - l - 1 <= 30; l--) { if (l < j - 1 && s->leaf[l + 1]) break; if (Ba[ix(k, l)] < INF) opt(Ba[ix(k, l)] + m.interior(x, i, j, k, l) == v, {{'B', k, l}}); } }
        int cl = m.mlClose(x, i, j);
        for (int k = i + 2; k < j; k++) if (Ma[ix(i + 1, k - 1)] < INF && Na[ix(j - 1, k)] < INF) opt(Ma[ix(i + 1, k - 1)] + Na[ix(j - 1, k)] + cl == v, {{'M', i + 1, k - 1}, {'1', k, j - 1}}); }
      else if (c.k == 'M') { int v = Ma[ix(c.i, c.j)]; bool run = true;
        for (int k = c.i; k < c.j; k++) { if (k > c.i && s->leaf[k - 1]) run = false; int q = Na[ix(c.j, k)]; if (q >= INF) continue;
          opt(run && q == v, {{'1', k, c.j}}); if (k > c.i && Ma[ix(c.i, k - 1)] < INF) opt(Ma[ix(c.i, k - 1)] + q == v, {{'M', c.i, k - 1}, {'1', k, c.j}}); } }
      else { int v = Na[ix(c.j, c.i)]; if (c.j > c.i + 1 && !s->leaf[c.j]) opt(Na[ix(c.j - 1, c.i)] == v, {{'1', c.i, c.j - 1}});
        if (Ba[ix(c.i, c.j)] < INF) opt(Ba[ix(c.i, c.j)] + m.mlBranch(x, c.i, c.j) == v, {{'B', c.i, c.j}}); }
      if (!cnt) { std::fprintf(stderr, "traceback failed (%c %d %d)\n", c.k, c.i, c.j); std::exit(4); }
      for (auto &q : pick) st.push_back(q); }
    return p;
  }
  double lnPartition(const Word &w_, const Shape &s_, const ft::ExpTable &e, double rt, int shift) { setScale(std::exp(shift / (rt * (double)w_.size()))); return std::log(partition(w_, s_, e)) - shift / rt; }
  void setScale(double z) { if (z == sc) return; sc = z; pw.assign(64, 1.); for (int k = 1; k < 64; k++) pw[k] = pw[k - 1] * z; pl.clear();
    for (int c = 0; c < 64; c++) { int b = 30 - c; double q = b >= 0 ? pw[b] : 0; t.xbul[c] = g.xbul[c] * q; t.xone[c] = b >= 0 ? g.xone[c] * q * z : 0; for (int a = 0; a <= 30; a++) t.xgen[a][c] = g.xgen[a][c] * q * pw[a]; } }
  double power(int k) { while ((int)pl.size() <= k) pl.push_back(pl.empty() ? 1. : pl.back() * sc); return pl[k]; }
  double partition(const Word &w_, const Shape &s_, const ft::ExpTable &e) {
    if (sc < 0) setScale(1); const double s1 = sc, s2 = sc * sc; w = &w_; s = &s_; n = (int)w_.size(); W = n + 8; size_t N = (size_t)(n + 2) * W; const Word &x = w_;
    for (auto *v : {&xB, &xG, &xH, &xE, &xM, &xN, &xU}) v->assign(N, 0.);
    auto dot = [](const double *a, const double *b, int len) {
      int k = 0; double t = 0;
#if defined(__ARM_NEON)
      float64x2_t r = vdupq_n_f64(0), q = r; for (; k + 4 <= len; k += 4) { r = vfmaq_f64(r, vld1q_f64(a + k), vld1q_f64(b + k)); q = vfmaq_f64(q, vld1q_f64(a + k + 2), vld1q_f64(b + k + 2)); } t = vaddvq_f64(vaddq_f64(r, q));
#endif
      for (; k < len; k++) t += a[k] * b[k];
      return t; };
    for (int i = n - 1; i >= 0; i--) for (int j = i + 1; j < n; j++) {
      if (pairOK(i, j)) { double r = 0;
        if (s->leaf[i]) r = s2;
        else { if (hairpinOK(i, j)) r += e(m.hairpin(x, i, j)) * power(j - i - 1);
          specials(i, j, [&](int k, int l) { double b = xB[ix(k, l)]; if (b > 0) r += b * e(m.interior(x, i, j, k, l)) * pw[k - i - 1 + j - l - 1]; });
          double u = 0; { int ty = TYPE[x[i]][x[j]]; double m1 = e(m.P.mm1n[ty][x[i + 1]][x[j - 1]]), au = e(m.au(ty));
          for (int a = 0; a < 2; a++) { int k = i + 1 + a; if (a && s->leaf[i + 1]) break; int lo = std::max(k + 1, j - 1 - (30 - a)), hi = j - 3 - a; while (lo <= hi && !s->freeRun(lo + 1, j - 1)) lo++; if (lo > hi) continue;
            int c = 30 - (j - 1 - lo); r += a == 0 ? au * dot(&t.xbul[c], &xE[ix(k, lo)], hi - lo + 1) : m1 * dot(&t.xone[c], &xH[ix(k, lo)], hi - lo + 1); }
          for (int a = 2; a <= 30; a++) { int k = i + 1 + a; if (k >= j - 1 || s->leaf[k - 1] || (a == 2 && s->leaf[i + 1])) break; r += au * t.xbul[30 - a] * xE[ix(k, j - 1)];
            if (a >= 3 && a < 30 && k < j - 2 && !s->leaf[j - 1]) r += m1 * t.xone[30 - a] * xH[ix(k, j - 2)]; } }
          for (int a = 2; a <= 28; a++) { int k = i + 1 + a; if (k + 1 >= j - 2) break; if (s->leaf[k - 1] || (a == 2 && s->leaf[i + 1])) break;
            int lo = std::max(k + 1, j - 1 - (30 - a)), hi = j - 3; if (lo > hi) break;
            while (lo <= hi && !s->freeRun(lo + 1, j - 1)) lo++; if (lo > hi) continue;
            u += dot(&t.xgen[a][30 - (j - 1 - lo)], &xG[ix(k, lo)], hi - lo + 1); }
          if (u > 0) r += u * e(m.P.mmI[TYPE[x[i]][x[j]]][x[i + 1]][x[j - 1]]);
          if (j - i > 4) r += e(m.mlClose(x, i, j)) * dot(&xM[ix(i + 1, i + 1)], &xN[ix(j - 1, i + 2)], j - i - 2); r *= s2; }
        xB[ix(i, j)] = r; if (r > 0) { xG[ix(i, j)] = r * e(inner(i, j)); xH[ix(i, j)] = r * e(innerOne(i, j)); xE[ix(i, j)] = r * e(innerAU(i, j)); } }
      if (i > 0 && j + 1 < n) { double r = j > i + 1 && !s->leaf[j] ? s1 * xN[ix(j - 1, i)] : 0; if (xB[ix(i, j)] > 0) r += xB[ix(i, j)] * e(m.mlBranch(x, i, j)); xN[ix(j, i)] = r;
        double q = r + (!s->leaf[i] && i + 1 < j ? s1 * xU[ix(i + 1, j)] : 0); xU[ix(i, j)] = q;
        xM[ix(i, j)] = q + dot(&xM[ix(i, i)], &xN[ix(j, i + 1)], j - i - 1); }
    }
    if (!s->root) return xB[ix(0, n - 1)];
    xQ.assign(n + 1, 0); xQ[n] = 1;
    for (int i = n - 1; i >= 0; i--) { double r = s->leaf[i] ? 0 : s1 * xQ[i + 1]; for (int j = i + 1; j < n; j++) if (xB[ix(i, j)] > 0) r += xB[ix(i, j)] * e(m.ext(x, i, j)) * xQ[j + 1]; xQ[i] = r; }
    return xQ[0];
  }
};
}  // namespace fast

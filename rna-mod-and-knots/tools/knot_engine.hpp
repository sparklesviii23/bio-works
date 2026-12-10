// Complex pseudoknots (subsystem B): exact integer energies (dcal/mol, 37 C) over the class
//
//   S  -> e | . S | ( S ) S | H S | K S              (S: exterior loop or multiloop forest; arcs contain S)
//   H  =  A g1 B g2 A' g3 B'                         H-type: perfect stems A (a pairs), B (b pairs)
//   K  =  A g1 B g2 A' g3 C g4 B' g5 C'              kissing hairpins: A and C are hairpins, B joins their loops
//   g  -> noncrossing secondary structure            (gap contents: unpaired sites and helices)
//
// Pseudoknots occur in the exterior loop (nested in nothing) and in any multiloop (nested H-type / K-type inside an outer
// stem); a loop closed by a pair that contains a pseudoknot is a multiloop.  Energies (PARAMETERS.md, section B):
//   noncrossing loops         Full Turner 2004, -d2 (tl::Turner)
//   core of an H-type         2 beta2 + stems + gaps,   core of a K-type   3 beta2 + stems + gaps
//   stem of m pairs           its m-1 stacks + terminal AU/GU penalties at both ends
//   gap                       beta3 per unpaired site; per helix beta2 + terminal penalty + its Turner 2004 energy
//   pseudoknot in the exterior loop: beta1 + core;  in a multiloop: beta1m + 2 * (multiloop branch penalty) + core
// Dirks & Pierce (2003): beta1 = 960, beta1m = 1500, beta2 = 10, beta3 = 10 dcal/mol.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include "turner_lean.hpp"
#include "loops_dp.hpp"
#include <set>

namespace kn {

static const int BETA1 = 960, BETA1M = 1500, BETA2 = 10, BETA3 = 10;
static const int INF = 1000000000;

// Shapes.  H: A = (i+t, e-t) t<a;  B = (s+t, j-t) t<b.   K: A = (i+t, e-t) t<a;  B = (s+t, t2-t) t<b;  C = (u+t, j-t) t<c.
struct HShape { int i, e, a, s, j, b; };
struct KShape { int i, e, a, s, t, b, u, j, c; };

struct Model {
  tl::Turner T; int n;
  Model(const ft::Params &p, const std::vector<uint8_t> &w) : T(p, w), n((int)w.size()) {}
  bool pair(int i, int j) const { return T.pair(i, j); }
  int term(int i, int j) const { return T.terminal(tl::ptype(T.site(i), T.site(j))); }
  bool stemOK(int i, int e, int a) const { for (int t = 0; t < a; t++) if (!pair(i + t, e - t)) return false; return true; }
  int stemE(int i, int e, int a) const {
    int x = term(i, e) + term(i + a - 1, e - a + 1);
    for (int t = 0; t + 1 < a; t++) x += T.interior(i + t, e - t, i + t + 1, e - t - 1);
    return x;
  }
  int mlKnot() const { return BETA1M + 2 * T.P.mlIntern; }
  // enumerate shapes spanning exactly [i, j]
  template <class F> void hShapes(int i, int j, F f) const {
    for (int e = i + 4; e < j; e++) if (pair(i, e))
      for (int s = i + 1; s < e; s++) if (pair(s, j))
        for (int a = 1; i + a <= s && pair(i + a - 1, e - a + 1); a++)
          for (int b = 1; s + b <= e - a + 1 && j - b + 1 > e && pair(s + b - 1, j - b + 1); b++) f(HShape{i, e, a, s, j, b});
  }
  template <class F> void kShapes(int i, int j, F f) const {
    for (int e = i + 4; e < j; e++) if (pair(i, e))
      for (int u = e + 1; u < j; u++) if (pair(u, j))
        for (int s = i + 1; s < e; s++) for (int t = u + 1; t < j; t++) if (pair(s, t))
          for (int a = 1; i + a <= s && pair(i + a - 1, e - a + 1); a++)
            for (int b = 1; s + b <= e - a + 1 && pair(s + b - 1, t - b + 1); b++)
              for (int c = 1; u + c <= t - b + 1 && t + 1 <= j - c + 1 && pair(u + c - 1, j - c + 1); c++) f(KShape{i, e, a, s, t, b, u, j, c});
  }
};

// ---------- dynamic programs: MFE (min), two lowest energies, partition function ----------
struct Tables {
  int n;
  std::vector<int> Vss, Rss[3], G, Kn, V, R[3], W;  // Rss: noncrossing multiloop forests (for Vss)
  int ix(int i, int j) const { return i * (n + 1) + j; }
};

inline Tables mfeTables(const Model &m, int BIG = 1000000) {
  Tables t; int n = m.n; t.n = n; int N = (n + 1) * (n + 1);
  t.Vss.assign(N, BIG); t.G.assign(N, BIG); t.Kn.assign(N, BIG); t.V.assign(N, BIG); t.W.assign(n + 1, 0);
  for (int a = 0; a < 3; a++) { t.Rss[a].assign(N, BIG); t.R[a].assign(N, BIG); }
  auto ix = [&](int i, int j) { return t.ix(i, j); };
  for (int e = 0; e <= n; e++) { t.Rss[0][ix(e, e)] = 0; t.R[0][ix(e, e)] = 0; t.G[ix(e, e)] = 0; }
  for (int d = 1; d <= n; d++) for (int i = 0; i + d <= n; i++) {
    int j = i + d, q = j - 1;
    // noncrossing arc (i, q)
    if (q > i && m.pair(i, q)) {
      long long s = m.T.hairpin(i, q);
      for (int k = i + 1; k < q; k++) for (int l = k + 1; l < q; l++) if (m.pair(k, l)) s = std::min<long long>(s, m.T.interior(i, q, k, l) + t.Vss[ix(k, l)]);
      s = std::min<long long>(s, (long long)m.T.mlClose(i, q) + t.Rss[2][ix(i + 1, q)]);
      t.Vss[ix(i, q)] = (int)s;
    }
    // gap forests and knot cores on [i, q] need only shorter intervals
    { long long g = (long long)BETA3 + t.G[ix(i + 1, j)];
      for (int k = i + 1; k < j; k++) if (m.pair(i, k)) g = std::min<long long>(g, (long long)BETA2 + m.term(i, k) + t.Vss[ix(i, k)] + t.G[ix(k + 1, j)]);
      t.G[ix(i, j)] = (int)g; }
    if (q > i) {
      long long kv = BIG;
      m.hShapes(i, q, [&](const HShape &h) {
        kv = std::min<long long>(kv, 2 * BETA2 + m.stemE(h.i, h.e, h.a) + m.stemE(h.s, h.j, h.b) + t.G[ix(h.i + h.a, h.s)] + t.G[ix(h.s + h.b, h.e - h.a + 1)] + t.G[ix(h.e + 1, h.j - h.b + 1)]); });
      m.kShapes(i, q, [&](const KShape &k) {
        kv = std::min<long long>(kv, 3 * BETA2 + m.stemE(k.i, k.e, k.a) + m.stemE(k.s, k.t, k.b) + m.stemE(k.u, k.j, k.c) + t.G[ix(k.i + k.a, k.s)] + t.G[ix(k.s + k.b, k.e - k.a + 1)] +
                                              t.G[ix(k.e + 1, k.u)] + t.G[ix(k.u + k.c, k.t - k.b + 1)] + t.G[ix(k.t + 1, k.j - k.c + 1)]); });
      t.Kn[ix(i, q)] = (int)kv;
    }
    // arcs with arbitrary content
    if (q > i && m.pair(i, q)) {
      long long s = m.T.hairpin(i, q);
      for (int k = i + 1; k < q; k++) for (int l = k + 1; l < q; l++) if (m.pair(k, l)) s = std::min<long long>(s, m.T.interior(i, q, k, l) + t.V[ix(k, l)]);
      s = std::min<long long>(s, (long long)m.T.mlClose(i, q) + t.R[2][ix(i + 1, q)]);
      t.V[ix(i, q)] = (int)s;
    }
    for (int a = 0; a < 3; a++) {
      long long s = std::min<long long>(BIG, (long long)m.T.mlUnp() + t.Rss[a][ix(i + 1, j)]), r = std::min<long long>(BIG, (long long)m.T.mlUnp() + t.R[a][ix(i + 1, j)]);
      for (int k = i + 1; k < j; k++) if (m.pair(i, k)) {
        s = std::min<long long>(s, (long long)m.T.mlBranch(i, k) + t.Vss[ix(i, k)] + t.Rss[std::max(a - 1, 0)][ix(k + 1, j)]);
        r = std::min<long long>(r, (long long)m.T.mlBranch(i, k) + t.V[ix(i, k)] + t.R[std::max(a - 1, 0)][ix(k + 1, j)]);
      }
      for (int k = i + 1; k < j; k++) if (t.Kn[ix(i, k)] < BIG) r = std::min<long long>(r, (long long)m.mlKnot() + t.Kn[ix(i, k)] + t.R[std::max(a - 2, 0)][ix(k + 1, j)]);
      t.Rss[a][ix(i, j)] = (int)s; t.R[a][ix(i, j)] = (int)r;
    }
  }
  for (int i = n - 1; i >= 0; i--) {
    long long s = t.W[i + 1];
    for (int k = i + 1; k < n; k++) {
      if (m.pair(i, k)) s = std::min<long long>(s, (long long)m.T.ext(i, k) + t.V[ix(i, k)] + t.W[k + 1]);
      if (t.Kn[ix(i, k)] < BIG) s = std::min<long long>(s, (long long)BETA1 + t.Kn[ix(i, k)] + t.W[k + 1]);
    }
    t.W[i] = (int)s;
  }
  return t;
}

// Generic semiring version (two lowest energies; partition function).  Unambiguous: R0 = no element but unpaired sites,
// R1 = exactly one helix, R2 = at least two helices or a pseudoknot.
template <class S> struct Ring {
  using T = typename S::T; const S &sr; const Model &m; int n;
  std::vector<T> Vss, Rss[3], G, Kn, V, R[3], W;
  int ix(int i, int j) const { return i * (n + 1) + j; }
  // For a fixed middle stem the first and third stem lengths are independent.
  T kissingFactored(int i, int j) const {
    const int span = j - i + 1;
    auto slot = [&](int x, int y) { return (x - i) * span + y - i; };
    std::vector<std::vector<T>> left(span * span), right(span * span);
    for (int e = i + 4; e < j; ++e) if (m.pair(i, e)) {
      std::vector<T> stems;
      for (int a = 1; i + a < e && m.pair(i + a - 1, e - a + 1); ++a)
        stems.push_back(sr.e(m.stemE(i, e, a)));
      for (int s = i + 1; s < e; ++s) {
        auto &values = left[slot(e, s)];
        values.assign(e - s + 1, sr.zero());
        const int limit = std::min({s - i, e - s, (int)stems.size()});
        for (int a = 1; a <= limit; ++a) {
          T first = sr.mul(stems[a - 1], G[ix(i + a, s)]);
          for (int b = 1; s + b <= e - a + 1; ++b)
            values[b] = sr.add(values[b], sr.mul(first, G[ix(s + b, e - a + 1)]));
        }
      }
    }
    for (int u = i + 5; u < j; ++u) if (m.pair(u, j)) {
      std::vector<T> stems;
      for (int c = 1; u + c < j && m.pair(u + c - 1, j - c + 1); ++c)
        stems.push_back(sr.e(m.stemE(u, j, c)));
      for (int t = u + 1; t < j; ++t) {
        auto &values = right[slot(u, t)];
        values.assign(t - u + 1, sr.zero());
        const int limit = std::min({j - t, t - u, (int)stems.size()});
        for (int c = 1; c <= limit; ++c) {
          T last = sr.mul(stems[c - 1], G[ix(t + 1, j - c + 1)]);
          for (int b = 1; u + c <= t - b + 1; ++b)
            values[b] = sr.add(values[b], sr.mul(last, G[ix(u + c, t - b + 1)]));
        }
      }
    }
    T total = sr.zero();
    for (int e = i + 4; e < j; ++e) if (m.pair(i, e))
      for (int u = e + 1; u < j; ++u) if (m.pair(u, j)) {
        T joined = sr.zero();
        for (int s = i + 1; s < e; ++s) for (int t = u + 1; t < j; ++t) {
          const auto &a = left[slot(e, s)];
          const auto &c = right[slot(u, t)];
          const int limit = std::min(a.size(), c.size());
          int stack = 0;
          for (int b = 1; b < limit && m.pair(s + b - 1, t - b + 1); ++b) {
            if (b > 1) stack += m.T.interior(s + b - 2, t - b + 2, s + b - 1, t - b + 1);
            const int middle = stack + m.term(s, t) + m.term(s + b - 1, t - b + 1);
            joined = sr.add(joined, sr.mul(sr.e(middle), sr.mul(a[b], c[b])));
          }
        }
        total = sr.add(total, sr.mul(G[ix(e + 1, u)], joined));
      }
    return sr.mul(sr.e(3 * BETA2), total);
  }
  Ring(const S &s, const Model &mm, bool factored = false) : sr(s), m(mm), n(mm.n) {
    int N = (n + 1) * (n + 1);
    Vss.assign(N, sr.zero()); G.assign(N, sr.zero()); Kn.assign(N, sr.zero()); V.assign(N, sr.zero()); W.assign(n + 1, sr.zero());
    for (int a = 0; a < 3; a++) { Rss[a].assign(N, sr.zero()); R[a].assign(N, sr.zero()); }
    for (int e = 0; e <= n; e++) { Rss[0][ix(e, e)] = sr.one(); R[0][ix(e, e)] = sr.one(); G[ix(e, e)] = sr.one(); }
    for (int d = 1; d <= n; d++) for (int i = 0; i + d <= n; i++) {
      int j = i + d, q = j - 1;
      if (q > i && m.pair(i, q)) {
        T s = sr.e(m.T.hairpin(i, q));
        for (int k = i + 1; k < q; k++) for (int l = k + 1; l < q; l++) if (m.pair(k, l)) s = sr.add(s, sr.mul(sr.e(m.T.interior(i, q, k, l)), Vss[ix(k, l)]));
        s = sr.add(s, sr.mul(sr.e(m.T.mlClose(i, q)), Rss[2][ix(i + 1, q)]));
        Vss[ix(i, q)] = s;
      }
      { T g = sr.mul(sr.e(BETA3), G[ix(i + 1, j)]);
        for (int k = i + 1; k < j; k++) if (m.pair(i, k)) g = sr.add(g, sr.mul(sr.mul(sr.e(BETA2 + m.term(i, k)), Vss[ix(i, k)]), G[ix(k + 1, j)]));
        G[ix(i, j)] = g; }
      if (q > i) {
        T kv = sr.zero();
        m.hShapes(i, q, [&](const HShape &h) {
          T x = sr.e(2 * BETA2 + m.stemE(h.i, h.e, h.a) + m.stemE(h.s, h.j, h.b));
          x = sr.mul(x, sr.mul(G[ix(h.i + h.a, h.s)], sr.mul(G[ix(h.s + h.b, h.e - h.a + 1)], G[ix(h.e + 1, h.j - h.b + 1)])));
          kv = sr.add(kv, x); });
        if (factored) kv = sr.add(kv, kissingFactored(i, q));
        else m.kShapes(i, q, [&](const KShape &k) {
          T x = sr.e(3 * BETA2 + m.stemE(k.i, k.e, k.a) + m.stemE(k.s, k.t, k.b) + m.stemE(k.u, k.j, k.c));
          x = sr.mul(x, sr.mul(sr.mul(G[ix(k.i + k.a, k.s)], G[ix(k.s + k.b, k.e - k.a + 1)]), sr.mul(G[ix(k.e + 1, k.u)], sr.mul(G[ix(k.u + k.c, k.t - k.b + 1)], G[ix(k.t + 1, k.j - k.c + 1)]))));
          kv = sr.add(kv, x); });
        Kn[ix(i, q)] = kv;
      }
      if (q > i && m.pair(i, q)) {
        T s = sr.e(m.T.hairpin(i, q));
        for (int k = i + 1; k < q; k++) for (int l = k + 1; l < q; l++) if (m.pair(k, l)) s = sr.add(s, sr.mul(sr.e(m.T.interior(i, q, k, l)), V[ix(k, l)]));
        s = sr.add(s, sr.mul(sr.e(m.T.mlClose(i, q)), R[2][ix(i + 1, q)]));
        V[ix(i, q)] = s;
      }
      T u = sr.e(m.T.mlUnp());
      T s0 = sr.mul(u, Rss[0][ix(i + 1, j)]), s1 = sr.mul(u, Rss[1][ix(i + 1, j)]), s2 = sr.mul(u, Rss[2][ix(i + 1, j)]);
      T r0 = sr.mul(u, R[0][ix(i + 1, j)]), r1 = sr.mul(u, R[1][ix(i + 1, j)]), r2 = sr.mul(u, R[2][ix(i + 1, j)]);
      for (int k = i + 1; k < j; k++) {
        if (m.pair(i, k)) {
          T bs = sr.mul(sr.e(m.T.mlBranch(i, k)), Vss[ix(i, k)]), bk = sr.mul(sr.e(m.T.mlBranch(i, k)), V[ix(i, k)]);
          s1 = sr.add(s1, sr.mul(bs, Rss[0][ix(k + 1, j)])); s2 = sr.add(s2, sr.mul(bs, sr.add(Rss[1][ix(k + 1, j)], Rss[2][ix(k + 1, j)])));
          r1 = sr.add(r1, sr.mul(bk, R[0][ix(k + 1, j)])); r2 = sr.add(r2, sr.mul(bk, sr.add(R[1][ix(k + 1, j)], R[2][ix(k + 1, j)])));
        }
        T kk = sr.mul(sr.e(m.mlKnot()), Kn[ix(i, k)]);
        r2 = sr.add(r2, sr.mul(kk, sr.add(R[0][ix(k + 1, j)], sr.add(R[1][ix(k + 1, j)], R[2][ix(k + 1, j)]))));
      }
      Rss[0][ix(i, j)] = s0; Rss[1][ix(i, j)] = s1; Rss[2][ix(i, j)] = s2; R[0][ix(i, j)] = r0; R[1][ix(i, j)] = r1; R[2][ix(i, j)] = r2;
    }
    W[n] = sr.one();
    for (int i = n - 1; i >= 0; i--) {
      T s = W[i + 1];
      for (int k = i + 1; k < n; k++) {
        if (m.pair(i, k)) s = sr.add(s, sr.mul(sr.mul(sr.e(m.T.ext(i, k)), V[ix(i, k)]), W[k + 1]));
        s = sr.add(s, sr.mul(sr.mul(sr.e(BETA1), Kn[ix(i, k)]), W[k + 1]));
      }
      W[i] = s;
    }
  }
};
struct MinPlus2 {  // two lowest energies with multiplicity
  using T = ldp::Top2;
  T zero() const { return T(); }
  T one() const { return T::one(0); }
  T e(int x) const { return T::one(x); }
  static T add(T a, const T &b) { a.add(b); return a; }
  static T mul(const T &a, const T &b) { return T::prod(a, b); }
};
struct Boltz {
  using T = long double;
  T zero() const { return 0; }
  T one() const { return 1; }
  T e(int x) const { return std::exp(-(long double)x / ldp::RT); }
  static T add(T a, T b) { return a + b; }
  static T mul(T a, T b) { return a * b; }
};

// ---------- structures: pair tables, classification, energy by direct decomposition ----------
// Strings: '(' ')' and '[' ']' (and '{' '}' '<' '>') for pairs.
inline std::vector<int> parse(const std::string &s) {
  std::vector<int> p(s.size(), -1); std::vector<int> st[4]; const std::string op = "([{<", cl = ")]}>";
  for (int i = 0; i < (int)s.size(); i++) {
    auto o = op.find(s[i]), c = cl.find(s[i]);
    if (o != std::string::npos) st[o].push_back(i);
    else if (c != std::string::npos) { if (st[c].empty()) return {}; int k = st[c].back(); st[c].pop_back(); p[k] = i; p[i] = k; }
  }
  for (auto &x : st) if (!x.empty()) return {};
  return p;
}

struct Eval {
  const Model &m; const std::vector<int> &p; bool ok = true;
  Eval(const Model &mm, const std::vector<int> &pp) : m(mm), p(pp) {}
  bool crossesIn(int a, int b) const {  // some pair inside [a, b] crosses another one inside
    for (int k = a; k <= b; k++) if (p[k] > k) for (int l = k + 1; l < p[k]; l++) if (p[l] > p[k] || (p[l] >= 0 && p[l] < k)) return true;
    return false;
  }
  int closure(int i) const { int r = p[i]; bool grown = true; while (grown) { grown = false; for (int k = i; k <= r; k++) if (p[k] > r) { r = p[k]; grown = true; } } return r; }
  // noncrossing secondary-structure energy of the arc (i, j) and everything inside (Turner)
  long long arcSS(int i, int j) {
    if (!m.pair(i, j)) { ok = false; return 0; }
    std::vector<std::pair<int, int>> kids; int un = 0;
    for (int k = i + 1; k < j;) { if (p[k] > k) { kids.push_back({k, p[k]}); k = p[k] + 1; } else { if (p[k] >= 0) ok = false; un++; k++; } }
    long long e = 0;
    if (kids.empty()) e = m.T.hairpin(i, j);
    else if (kids.size() == 1) e = m.T.interior(i, j, kids[0].first, kids[0].second);
    else { e = m.T.mlClose(i, j) + (long long)m.T.mlUnp() * un; for (auto &q : kids) e += m.T.mlBranch(q.first, q.second); }
    for (auto &q : kids) e += arcSS(q.first, q.second);
    return e;
  }
  long long gap(int x, int y) {  // [x, y): unpaired sites and noncrossing helices
    long long e = 0;
    for (int k = x; k < y;) { if (p[k] < 0) { e += BETA3; k++; } else if (p[k] > k && p[k] < y) { e += BETA2 + m.term(k, p[k]) + arcSS(k, p[k]); k = p[k] + 1; } else { ok = false; return 0; } }
    return e;
  }
  // a pseudoknot on [i, r]; returns its core energy, ok = false if it is not an H-type or K-type of the class
  long long knot(int i, int r) {
    int e = p[i]; int a = 1; while (p[i + a] == e - a && i + a < e - a) a++;
    // the first stem crossing A: the pair whose left end is inside A's span with right end beyond e
    int s = -1; for (int k = i + a; k <= e - a; k++) if (p[k] > e) { s = k; break; }
    if (s < 0) { ok = false; return 0; }
    int t2 = p[s]; int b = 1; while (s + b <= e - a && p[s + b] == t2 - b) b++;
    if (t2 == r) {  // H-type: B ends at r
      if (!(s + b <= e - a + 1 && r - b + 1 > e)) { ok = false; return 0; }
      long long g = gap(i + a, s) + gap(s + b, e - a + 1) + gap(e + 1, r - b + 1);
      int cnt = 0; for (int x = i; x <= r; x++) cnt += p[x] >= 0;
      long long res = 2 * BETA2 + m.stemE(i, e, a) + m.stemE(s, r, b) + g;
      if (!m.stemOK(i, e, a) || !m.stemOK(s, r, b)) ok = false;
      (void)cnt;
      return res;
    }
    // K-type: C = (u, r)
    int u = p[r]; if (u <= e || u > t2) { ok = false; return 0; }
    int c = 1; while (u + c < r - c && p[u + c] == r - c) c++;
    if (!(u + c <= t2 - b + 1 && t2 + 1 <= r - c + 1)) { ok = false; return 0; }
    long long g = gap(i + a, s) + gap(s + b, e - a + 1) + gap(e + 1, u) + gap(u + c, t2 - b + 1) + gap(t2 + 1, r - c + 1);
    if (!m.stemOK(i, e, a) || !m.stemOK(s, t2, b) || !m.stemOK(u, r, c)) ok = false;
    return 3 * BETA2 + m.stemE(i, e, a) + m.stemE(s, t2, b) + m.stemE(u, r, c) + g;
  }
  // forest on [x, y) in the exterior loop (ml = false) or a multiloop; counts its branches (a pseudoknot counts 2)
  long long forest(int x, int y, bool ml, int &branches, int &unp, std::vector<std::pair<int, int>> &arcs) {
    long long e = 0;
    for (int k = x; k < y;) {
      if (p[k] < 0) { unp++; k++; continue; }
      if (p[k] < k) { ok = false; return 0; }
      int r = closure(k); if (r >= y) { ok = false; return 0; }
      if (r == p[k] && !crossesIn(k + 1, r - 1)) {  // a helix (its content may contain pseudoknots)
        arcs.push_back({k, r}); branches++; k = r + 1; continue;
      }
      if (r == p[k]) { arcs.push_back({k, r}); branches++; k = r + 1; continue; }  // a helix around pseudoknots
      long long ke = knot(k, r); if (!ok) return 0;
      e += (ml ? m.mlKnot() : BETA1) + ke; branches += 2; k = r + 1;
    }
    return e;
  }
  long long arcK(int i, int j) {  // arc whose content may contain pseudoknots
    if (!m.pair(i, j)) { ok = false; return 0; }
    int br = 0, un = 0; std::vector<std::pair<int, int>> arcs;
    long long e = forest(i + 1, j, true, br, un, arcs); if (!ok) return 0;
    bool knots = br > (int)arcs.size();
    if (!knots && arcs.empty()) e += m.T.hairpin(i, j);
    else if (!knots && arcs.size() == 1) e += m.T.interior(i, j, arcs[0].first, arcs[0].second);
    else { e += m.T.mlClose(i, j) + (long long)m.T.mlUnp() * un; for (auto &q : arcs) e += m.T.mlBranch(q.first, q.second); }
    for (auto &q : arcs) e += arcK(q.first, q.second);
    return e;
  }
  long long total() {
    int br = 0, un = 0; std::vector<std::pair<int, int>> arcs;
    long long e = forest(0, m.n, false, br, un, arcs); if (!ok) return INF;
    for (auto &q : arcs) e += m.T.ext(q.first, q.second) + arcK(q.first, q.second);
    return ok ? e : INF;
  }
};
inline long long energy(const Model &m, const std::string &s) { auto p = parse(s); if ((int)p.size() != m.n) return INF; Eval ev(m, p); return ev.total(); }

// ---------- brute force: every structure of the class, generated from the grammar ----------
struct Enum {
  const Model &m; int n; std::vector<int> p;
  std::function<void(long long)> sink;
  explicit Enum(const Model &mm) : m(mm), n(mm.n), p(mm.n, -1) {}
  // continuation-passing generators: each calls k(energy) for every way to fill the interval
  void gapAll(int x, int y, const std::function<void(long long)> &k) {
    if (x == y) { k(0); return; }
    gapAll(x + 1, y, [&](long long e) { k(e + BETA3); });
    for (int q = x + 4; q < y; q++) if (m.pair(x, q)) {
      p[x] = q; p[q] = x;
      arcSSAll(x, q, [&](long long ea) { gapAll(q + 1, y, [&](long long eb) { k(BETA2 + m.term(x, q) + ea + eb); }); });
      p[x] = p[q] = -1;
    }
  }
  // noncrossing content of the arc (i, j) (pair set by the caller): energy of the arc's loop and everything inside
  void arcSSAll(int i, int j, const std::function<void(long long)> &k) {
    loopAll(i, j, false, k);
  }
  // all contents of the arc (i, j); knots allowed if `kn`
  void loopAll(int i, int j, bool kn, const std::function<void(long long)> &k) {
    // forest on (i+1, j) in a multiloop context; at the end classify the loop
    struct St { int branches = 0, unp = 0; long long inner = 0; std::vector<std::pair<int, int>> arcs; bool knot = false; };
    St st;
    std::function<void(int)> go = [&](int x) {
      if (x == j) {
        long long e = st.inner;
        if (!st.knot && st.arcs.empty()) e += m.T.hairpin(i, j);
        else if (!st.knot && st.arcs.size() == 1) e += m.T.interior(i, j, st.arcs[0].first, st.arcs[0].second);
        else { e += m.T.mlClose(i, j) + (long long)m.T.mlUnp() * st.unp; for (auto &q : st.arcs) e += m.T.mlBranch(q.first, q.second); }
        k(e); return;
      }
      st.unp++; go(x + 1); st.unp--;
      for (int q = x + 4; q < j; q++) if (m.pair(x, q)) {
        p[x] = q; p[q] = x; st.arcs.push_back({x, q});
        loopAll(x, q, kn, [&](long long ea) { long long save = st.inner; st.inner += ea; go(q + 1); st.inner = save; });
        st.arcs.pop_back(); p[x] = p[q] = -1;
      }
      if (kn) for (int r = x + 1; r < j; r++) knotsAll(x, r, [&](long long ek) { long long save = st.inner; bool sk = st.knot; st.inner += m.mlKnot() + ek; st.knot = true; go(r + 1); st.inner = save; st.knot = sk; });
    };
    go(i + 1);
  }
  void setStem(int i, int e, int a, int v) { for (int t = 0; t < a; t++) { p[i + t] = v ? e - t : -1; p[e - t] = v ? i + t : -1; } }
  void knotsAll(int i, int r, const std::function<void(long long)> &k) {
    m.hShapes(i, r, [&](const HShape &h) {
      setStem(h.i, h.e, h.a, 1); setStem(h.s, h.j, h.b, 1);
      long long base = 2 * BETA2 + m.stemE(h.i, h.e, h.a) + m.stemE(h.s, h.j, h.b);
      gapAll(h.i + h.a, h.s, [&](long long g1) { gapAll(h.s + h.b, h.e - h.a + 1, [&](long long g2) { gapAll(h.e + 1, h.j - h.b + 1, [&](long long g3) { k(base + g1 + g2 + g3); }); }); });
      setStem(h.i, h.e, h.a, 0); setStem(h.s, h.j, h.b, 0);
    });
    m.kShapes(i, r, [&](const KShape &q) {
      setStem(q.i, q.e, q.a, 1); setStem(q.s, q.t, q.b, 1); setStem(q.u, q.j, q.c, 1);
      long long base = 3 * BETA2 + m.stemE(q.i, q.e, q.a) + m.stemE(q.s, q.t, q.b) + m.stemE(q.u, q.j, q.c);
      gapAll(q.i + q.a, q.s, [&](long long g1) { gapAll(q.s + q.b, q.e - q.a + 1, [&](long long g2) { gapAll(q.e + 1, q.u, [&](long long g3) {
        gapAll(q.u + q.c, q.t - q.b + 1, [&](long long g4) { gapAll(q.t + 1, q.j - q.c + 1, [&](long long g5) { k(base + g1 + g2 + g3 + g4 + g5); }); }); }); }); });
      setStem(q.i, q.e, q.a, 0); setStem(q.s, q.t, q.b, 0); setStem(q.u, q.j, q.c, 0);
    });
  }
  void extAll(int x, const std::function<void(long long)> &k) {
    if (x == n) { k(0); return; }
    extAll(x + 1, k);
    for (int q = x + 4; q < n; q++) if (m.pair(x, q)) {
      p[x] = q; p[q] = x;
      loopAll(x, q, true, [&](long long ea) { extAll(q + 1, [&](long long eb) { k(m.T.ext(x, q) + ea + eb); }); });
      p[x] = p[q] = -1;
    }
    for (int r = x + 1; r < n; r++) knotsAll(x, r, [&](long long ek) { extAll(r + 1, [&](long long eb) { k(BETA1 + ek + eb); }); });
  }
  std::string str() const {  // dot-bracket with () for pairs crossing nothing to their left, [] otherwise (good for H and K types)
    std::string s(n, '.');
    for (int i = 0; i < n; i++) if (p[i] > i) {
      bool cross = false; for (int k = 0; k < n; k++) if (p[k] > k && k < i && p[k] > i && p[k] < p[i]) cross = true;
      s[i] = cross ? '[' : '('; s[p[i]] = cross ? ']' : ')';
    }
    return s;
  }
};

}  // namespace kn

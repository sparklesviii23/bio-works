// Generic exact-integer nearest-neighbour dynamic programs over an abstract loop model, with the same decomposition as
// the Lean record `FullTurner.Loops` (formal/FullTurner/Model.lean of ../turner-designability):
//
//   M::n                       number of sites
//   M::pair(i, j)              sites i < j may pair
//   M::hairpin(i, j)           hairpin loop closed by (i, j)
//   M::interior(i, j, k, l)    stack, bulge or internal loop, outer pair (i, j), inner pair (k, l)
//   M::mlClose(i, j)           closing pair of a multiloop
//   M::mlBranch(i, j)          inner helix of a multiloop
//   M::mlUnp()                 unpaired site in a multiloop
//   M::ext(i, j)               helix in the exterior loop
//
// Programs: Zuker tables in the form checked by `FullTurner.uniqueCheck` (V, R[m] for "at least m branches", W),
// the two lowest energies with the multiplicity of the lowest (unambiguous decomposition), the partition function,
// and an independent brute-force enumeration of all secondary structures for the cross-checks.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include <algorithm>
#include <climits>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <functional>
#include <string>
#include <vector>

namespace ldp {

static const double RT = 61.63207755;  // dcal/mol at 37 C
static const int BIG = 15000;          // "no structure" in the Zuker tables (as in the Lean certificates)
static const int INF = 1000000000;

// ---------- two lowest energies with the multiplicity of the lowest ----------
struct Top2 {
  int e1 = INF; long long c1 = 0; int e2 = INF;
  static Top2 one(int e) { Top2 t; t.e1 = e; t.c1 = 1; return t; }
  void add(const Top2 &o) {  // union of two disjoint sets of structures
    if (o.e1 < e1) { e2 = std::min(e1, o.e2); e1 = o.e1; c1 = o.c1; }
    else if (o.e1 == e1) { c1 += o.c1; e2 = std::min(e2, o.e2); }
    else e2 = std::min(e2, o.e1);
    if (c1 > 1 && e2 > e1) {}  // multiplicity >1 keeps e2 as the next distinct value
  }
  Top2 shift(int d) const { Top2 t = *this; if (t.e1 < INF) t.e1 += d; if (t.e2 < INF) t.e2 += d; return t; }
  static Top2 prod(const Top2 &a, const Top2 &b) {  // concatenation (independent choices)
    Top2 t;
    if (a.e1 >= INF || b.e1 >= INF) return t;
    t.e1 = a.e1 + b.e1; t.c1 = a.c1 * b.c1;
    long long x = (a.e2 < INF) ? (long long)a.e2 + b.e1 : INF, y = (b.e2 < INF) ? (long long)a.e1 + b.e2 : INF;
    t.e2 = (int)std::min<long long>(INF, std::min(x, y));
    return t;
  }
};

// ---------- secondary structures ----------
inline std::vector<int> pairTable(const std::string &s) {
  std::vector<int> p(s.size(), -1), st;
  for (size_t i = 0; i < s.size(); i++) {
    if (s[i] == '(') st.push_back((int)i);
    else if (s[i] == ')') { int k = st.back(); st.pop_back(); p[k] = (int)i; p[i] = k; }
  }
  return p;
}

// Energy by direct loop decomposition (independent of the dynamic programs).  Returns INF for an illegal pair.
template <class M> long long evalPT(const M &m, const std::vector<int> &p) {
  int n = m.n; long long e = 0;
  auto kids = [&](int a, int b) { std::vector<std::pair<int, int>> r; for (int k = a; k < b;) { if (p[k] > k) { r.push_back({k, p[k]}); k = p[k] + 1; } else k++; } return r; };
  for (auto &q : kids(0, n)) e += m.ext(q.first, q.second);
  for (int i = 0; i < n; i++) if (p[i] > i) {
    int j = p[i];
    if (!m.pair(i, j)) return INF;
    auto c = kids(i + 1, j);
    if (c.empty()) e += m.hairpin(i, j);
    else if (c.size() == 1) e += m.interior(i, j, c[0].first, c[0].second);
    else {
      e += m.mlClose(i, j); int un = j - i - 1;
      for (auto &q : c) { e += m.mlBranch(q.first, q.second); un -= q.second - q.first + 1; }
      e += (long long)m.mlUnp() * un;
    }
  }
  return e;
}
template <class M> long long evalSS(const M &m, const std::string &s) { return evalPT(m, pairTable(s)); }

// All secondary structures (legal pairs, at least three sites in a hairpin) of the model, as dot-bracket strings.
template <class M> void enumerate(const M &m, const std::function<void(const std::string &)> &f) {
  int n = m.n; std::string s(n, '.');
  std::function<void(int, std::vector<int> &)> go = [&](int i, std::vector<int> &open) {
    if (i == n) { if (open.empty()) f(s); return; }
    s[i] = '.'; go(i + 1, open);
    if (!open.empty() && m.pair(open.back(), i)) {
      int k = open.back(); open.pop_back(); s[i] = ')'; go(i + 1, open); open.push_back(k); s[i] = '.';
    }
    // open a pair at i if some partner could follow (pruning only: legality is checked when closing)
    if ((int)open.size() < n - i - 1) { open.push_back(i); s[i] = '('; go(i + 1, open); open.pop_back(); s[i] = '.'; }
  };
  std::vector<int> open; go(0, open);
}

// ---------- dynamic programs ----------
template <class M> struct DP {
  const M &m; int n;
  std::vector<int> V; std::vector<int> R[3]; std::vector<int> W;       // Zuker tables (Lean certificate form)
  std::vector<Top2> tV, tR[3], tW;                                       // two-best
  std::vector<long double> zV, zR[3], zW;                                // partition function
  explicit DP(const M &mm) : m(mm), n(mm.n) {}
  int ix(int i, int j) const { return i * (n + 1) + j; }

  // V(i, j) for pairs (i, j); R[a](i, e) for forests on [i, e) in a multiloop with at least a branches; W(i) exterior.
  void zuker() {
    int N = (n + 1) * (n + 1);
    V.assign(N, BIG); for (auto &r : R) r.assign(N, BIG); W.assign(n + 1, 0);
    for (int e = 0; e <= n; e++) { R[0][ix(e, e)] = 0; R[1][ix(e, e)] = R[2][ix(e, e)] = BIG; }
    for (int d = 1; d <= n; d++) for (int i = 0; i + d <= n; i++) {
      int j = i + d, q = j - 1;
      if (q > i && m.pair(i, q)) {
        long long s = m.hairpin(i, q);
        for (int k = i + 1; k < q; k++) for (int l = k + 1; l < q; l++) if (m.pair(k, l)) s = std::min<long long>(s, m.interior(i, q, k, l) + V[ix(k, l)]);
        s = std::min<long long>(s, (long long)m.mlClose(i, q) + R[2][ix(i + 1, q)]);
        V[ix(i, q)] = (int)s;
      }
      for (int a = 0; a < 3; a++) {
        long long s = std::min<long long>(BIG, (long long)m.mlUnp() + R[a][ix(i + 1, j)]);
        for (int k = i + 1; k < j; k++) if (m.pair(i, k)) s = std::min<long long>(s, (long long)m.mlBranch(i, k) + V[ix(i, k)] + R[std::max(a - 1, 0)][ix(k + 1, j)]);
        R[a][ix(i, j)] = (int)s;
      }
    }
    for (int i = n - 1; i >= 0; i--) {
      long long s = W[i + 1];
      for (int k = i + 1; k < n; k++) if (m.pair(i, k)) s = std::min<long long>(s, (long long)m.ext(i, k) + V[ix(i, k)] + W[k + 1]);
      W[i] = (int)s;
    }
  }

  // Two lowest energies over all structures; R uses "exactly" counts 0, 1, >=2 for an unambiguous decomposition.
  Top2 top2() {
    int N = (n + 1) * (n + 1);
    tV.assign(N, Top2()); for (auto &r : tR) r.assign(N, Top2()); tW.assign(n + 1, Top2());
    // tR[0] = only unpaired, tR[1] = exactly one branch, tR[2] = at least two branches
    for (int e = 0; e <= n; e++) tR[0][ix(e, e)] = Top2::one(0);
    for (int d = 1; d <= n; d++) for (int i = 0; i + d <= n; i++) {
      int j = i + d, q = j - 1;
      if (q > i && m.pair(i, q)) {
        Top2 s = Top2::one(m.hairpin(i, q));
        for (int k = i + 1; k < q; k++) for (int l = k + 1; l < q; l++) if (m.pair(k, l)) s.add(tV[ix(k, l)].shift(m.interior(i, q, k, l)));
        s.add(tR[2][ix(i + 1, q)].shift(m.mlClose(i, q)));
        tV[ix(i, q)] = s;
      }
      // forest on [i, j): first element unpaired i, or a branch (i, k) followed by a forest on [k+1, j)
      Top2 r0 = tR[0][ix(i + 1, j)].shift(m.mlUnp());
      Top2 r1 = tR[1][ix(i + 1, j)].shift(m.mlUnp()), r2 = tR[2][ix(i + 1, j)].shift(m.mlUnp());
      for (int k = i + 1; k < j; k++) if (m.pair(i, k)) {
        Top2 b = tV[ix(i, k)].shift(m.mlBranch(i, k));
        r1.add(Top2::prod(b, tR[0][ix(k + 1, j)]));
        Top2 more = tR[1][ix(k + 1, j)]; more.add(tR[2][ix(k + 1, j)]);
        r2.add(Top2::prod(b, more));
      }
      tR[0][ix(i, j)] = r0; tR[1][ix(i, j)] = r1; tR[2][ix(i, j)] = r2;
    }
    tW[n] = Top2::one(0);
    for (int i = n - 1; i >= 0; i--) {
      Top2 s = tW[i + 1];
      for (int k = i + 1; k < n; k++) if (m.pair(i, k)) s.add(Top2::prod(tV[ix(i, k)].shift(m.ext(i, k)), tW[k + 1]));
      tW[i] = s;
    }
    return tW[0];
  }

  long double partition() {
    int N = (n + 1) * (n + 1);
    auto B = [](long long e) { return std::exp(-(long double)e / RT); };
    zV.assign(N, 0); for (auto &r : zR) r.assign(N, 0); zW.assign(n + 1, 0);
    for (int e = 0; e <= n; e++) zR[0][ix(e, e)] = 1;
    long double bu = B(m.mlUnp());
    for (int d = 1; d <= n; d++) for (int i = 0; i + d <= n; i++) {
      int j = i + d, q = j - 1;
      if (q > i && m.pair(i, q)) {
        long double s = B(m.hairpin(i, q));
        for (int k = i + 1; k < q; k++) for (int l = k + 1; l < q; l++) if (m.pair(k, l)) s += B(m.interior(i, q, k, l)) * zV[ix(k, l)];
        s += B(m.mlClose(i, q)) * zR[2][ix(i + 1, q)];
        zV[ix(i, q)] = s;
      }
      long double r0 = bu * zR[0][ix(i + 1, j)], r1 = bu * zR[1][ix(i + 1, j)], r2 = bu * zR[2][ix(i + 1, j)];
      for (int k = i + 1; k < j; k++) if (m.pair(i, k)) {
        long double b = zV[ix(i, k)] * B(m.mlBranch(i, k));
        r1 += b * zR[0][ix(k + 1, j)];
        r2 += b * (zR[1][ix(k + 1, j)] + zR[2][ix(k + 1, j)]);
      }
      zR[0][ix(i, j)] = r0; zR[1][ix(i, j)] = r1; zR[2][ix(i, j)] = r2;
    }
    zW[n] = 1;
    for (int i = n - 1; i >= 0; i--) {
      long double s = zW[i + 1];
      for (int k = i + 1; k < n; k++) if (m.pair(i, k)) s += zV[ix(i, k)] * B(m.ext(i, k)) * zW[k + 1];
      zW[i] = s;
    }
    return zW[0];
  }

  // A minimum-free-energy structure from the Zuker tables.
  std::string mfeStructure() {
    std::string s(n, '.');
    std::function<void(int, int)> bt;           // pair (i, j)
    std::function<void(int, int, int)> btR;     // forest R[a] on [i, e)
    bt = [&](int i, int j) {
      s[i] = '('; s[j] = ')'; int v = V[ix(i, j)];
      if (v == m.hairpin(i, j)) return;
      for (int k = i + 1; k < j; k++) for (int l = k + 1; l < j; l++) if (m.pair(k, l) && v == m.interior(i, j, k, l) + V[ix(k, l)]) { bt(k, l); return; }
      btR(2, i + 1, j);
    };
    btR = [&](int a, int i, int e) {
      if (i == e) return;
      int r = R[a][ix(i, e)];
      if (r == m.mlUnp() + R[a][ix(i + 1, e)]) { btR(a, i + 1, e); return; }
      for (int k = i + 1; k < e; k++) if (m.pair(i, k) && r == m.mlBranch(i, k) + V[ix(i, k)] + R[std::max(a - 1, 0)][ix(k + 1, e)]) { bt(i, k); btR(std::max(a - 1, 0), k + 1, e); return; }
    };
    for (int i = 0; i < n;) {
      if (W[i] == W[i + 1]) { i++; continue; }
      int k = i + 1;
      for (; k < n; k++) if (m.pair(i, k) && W[i] == m.ext(i, k) + V[ix(i, k)] + W[k + 1]) break;
      bt(i, k); i = k + 1;
    }
    return s;
  }
};

// Brute force: MFE, multiplicity, second-lowest energy, partition function, energy of every structure.
template <class M> struct Brute {
  Top2 t; long double Z = 0; long long count = 0; std::vector<std::pair<std::string, long long>> all;
  explicit Brute(const M &m, bool keep = false) {
    enumerate(m, [&](const std::string &s) {
      long long e = evalSS(m, s); count++;
      t.add(Top2::one((int)e)); Z += std::exp(-(long double)e / RT);
      if (keep) all.push_back({s, e});
    });
  }
};

}  // namespace ldp

namespace ldp {
// Structures different from the target: the lowest energy and a structure that attains it.
//   S lacks a pair p of T   -> optimum with p forbidden;
//   S contains all of T and a pair q outside T -> optimum with a bonus on T and q.
template <class M> struct Constrained {
  const M &m; int n; std::vector<char> forbid; std::vector<int> bonusPair; long long B;
  Constrained(const M &mm) : m(mm), n(mm.n), forbid((size_t)(mm.n + 1) * (mm.n + 1), 0), bonusPair((size_t)(mm.n + 1) * (mm.n + 1), 0), B(0) {}
  int ix(int i, int j) const { return i * (n + 1) + j; }
  bool pair(int i, int j) const { return m.pair(i, j) && !forbid[ix(i, j)]; }
  int bon(int i, int j) const { return bonusPair[ix(i, j)] ? (int)-B : 0; }
  int hairpin(int i, int j) const { return m.hairpin(i, j) + bon(i, j); }
  int interior(int i, int j, int k, int l) const { return m.interior(i, j, k, l) + bon(i, j); }
  int mlClose(int i, int j) const { return m.mlClose(i, j) + bon(i, j); }
  int mlBranch(int i, int j) const { return m.mlBranch(i, j); }
  int mlUnp() const { return m.mlUnp(); }
  int ext(int i, int j) const { return m.ext(i, j); }
};
template <class M> std::pair<long long, std::string> secondBest(const M &m, const std::string &T) {
  auto pt = pairTable(T); int n = m.n; long long best = INF; std::string bs;
  auto consider = [&](Constrained<M> &c) {
    DP<Constrained<M>> dp(c); dp.zuker(); std::string s = dp.mfeStructure();
    if (s == T) return;
    long long e = evalSS(m, s);
    if (e < best) { best = e; bs = s; }
  };
  for (int i = 0; i < n; i++) if (pt[i] > i) { Constrained<M> c(m); c.forbid[c.ix(i, pt[i])] = 1; consider(c); }
  for (int i = 0; i < n; i++) for (int j = i + 1; j < n; j++) if (m.pair(i, j) && pt[i] != j) {
    Constrained<M> c(m); c.B = 100000;
    for (int a = 0; a < n; a++) if (pt[a] > a) c.bonusPair[c.ix(a, pt[a])] = 1;
    c.bonusPair[c.ix(i, j)] = 1; consider(c);
  }
  return {best, bs};
}
}  // namespace ldp

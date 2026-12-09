// Integer H-type pseudoknot model: Full Turner 2004 (-d2) for all noncrossing parts, Dirks-Pierce (2003) for H-type pseudoknots in the exterior loop.
// Specification: ../PK_MODEL.md.   Author: Pomirleanu Vlad-Andrei
//
// A structure is a sequence of exterior elements: unpaired sites, noncrossing helices with arbitrary content, and H-type pseudoknots
//     S1 (a pairs)  L1  S2 (b pairs)  L2  S1'  L3  S2'
// with perfect stems and unpaired loops L1, L2, L3 (any length >= 0); all pairs join sites at distance >= 4.
#pragma once
#include "../../turner-designability/tools/full_turner.hpp"
#include <functional>
namespace pk {
using namespace ft;
static const int BETA1 = 960, BETA2 = 10, BETA3 = 10;  // dcal/mol; an H-type pseudoknot has two pairs that border its interior
static const std::string par(const char *argv0) { std::string s = argv0; auto k = s.rfind('/'); return (k == std::string::npos ? "." : s.substr(0, k)) + "/../../turner-designability/data/vienna/rna_turner2004.par"; }

// S1 = (i+t, e-t), t < a;  S2 = (s+t, j-t), t < b;  i+a <= s, s+b <= e-a+1, e < j-b+1
struct Knot { int i, s, e, j, a, b; bool operator==(const Knot &o) const { return i == o.i && s == o.s && e == o.e && j == o.j && a == o.a && b == o.b; } };
inline int stem(const Model &m, const Word &w, int i, int j, int a) {  // perfect stem with a pairs, terminal penalties at both ends
  int x = m.au(Model::type(w, i, j)) + m.au(Model::type(w, i + a - 1, j - a + 1));
  for (int t = 0; t + 1 < a; t++) x += m.interior(w, i + t, j - t, i + t + 1, j - t - 1);
  return x;
}
inline int knotE(const Model &m, const Word &w, const Knot &k) {
  int loops = (k.s - k.i - k.a) + (k.e - k.a + 1 - k.s - k.b) + (k.j - k.b - k.e);
  return BETA1 + 2 * BETA2 + BETA3 * loops + stem(m, w, k.i, k.e, k.a) + stem(m, w, k.s, k.j, k.b);
}
// all H-type pseudoknots of the word that start at i
template <class F> void knotsAt(const Word &w, int i, F f) {
  int n = (int)w.size();
  for (int e = i + 4; e < n; e++) if (TYPE[w[i]][w[e]] >= 0)
    for (int s = i + 1; s < e; s++) for (int j = std::max(e + 1, s + 4); j < n; j++) if (TYPE[w[s]][w[j]] >= 0)
      for (int a = 1; i + a <= s && Model::can(w, i + a - 1, e - a + 1) && s < e - a + 1; a++)
        for (int b = 1; s + b <= e - a + 1 && j - b + 1 > e && Model::can(w, s + b - 1, j - b + 1); b++) f(Knot{i, s, e, j, a, b});
}
// pair table of a structure string with brackets () and []
inline std::vector<int> parsePK(const std::string &s) {
  std::vector<int> p(s.size(), -1), st, sq;
  for (int i = 0; i < (int)s.size(); i++) { auto &t = s[i] == '(' || s[i] == ')' ? st : sq; if (s[i] == '(' || s[i] == '[') t.push_back(i); else if (s[i] != '.') { if (t.empty()) { std::fprintf(stderr, "unbalanced\n"); std::exit(2); } p[i] = t.back(); p[t.back()] = i; t.pop_back(); } }
  if (!st.empty() || !sq.empty()) { std::fprintf(stderr, "unbalanced\n"); std::exit(2); }
  return p;
}
// Decomposition of a pair table into exterior elements; false if it is not in the class.  Energy loop by loop, without dynamic programming.
inline bool energy(const Model &m, const Word &w, const std::vector<int> &p, int &E) {
  int n = (int)p.size(); std::vector<int> q(n, -1); E = 0;
  for (int i = 0; i < n;) {
    if (p[i] < 0) { i++; continue; }
    int r = p[i]; bool grown = true; while (grown) { grown = false; for (int k = i; k <= r; k++) if (p[k] > r) { r = p[k]; grown = true; } }  // smallest closed interval
    bool cross = false; for (int k = i; k <= r && !cross; k++) if (p[k] > k) for (int l = k + 1; l < p[k]; l++) if (p[l] > p[k]) { cross = true; break; }
    if (!cross) { for (int k = i; k <= r; k++) q[k] = p[k]; }
    else {
      Knot k; k.i = i; k.e = p[i]; k.j = r; k.s = p[r]; if (k.s < 0 || k.s > k.e || k.s <= k.i) return false;
      k.a = 1; while (p[i + k.a] >= 0 && p[i + k.a] == k.e - k.a && i + k.a < k.s) k.a++;
      k.b = 1; while (k.s + k.b < k.e && p[k.s + k.b] >= 0 && p[k.s + k.b] == r - k.b) k.b++;
      int cnt = 0; for (int x = i; x <= r; x++) cnt += p[x] >= 0; if (cnt != 2 * (k.a + k.b)) return false;
      E += knotE(m, w, k);
    }
    i = r + 1;
  }
  E += evalSS(m, w, q); return true;
}
inline std::string show(const std::vector<int> &p) {  // crossing pairs of the second stem as []
  int n = (int)p.size(); std::string s(n, '.');
  for (int i = 0; i < n; i++) if (p[i] > i) { bool sq = false; for (int k = 0; k < i; k++) if (p[k] > i && p[k] < p[i]) sq = true; s[i] = sq ? '[' : '('; s[p[i]] = sq ? ']' : ')'; }
  return s;
}
template <class SR> struct PKFold {  // Q[i]: suffix i..n-1
  Fold<SR> f; int n; std::vector<typename SR::T> q; std::vector<std::vector<std::pair<int, typename SR::T>>> K;
  PKFold(const Model &m, const Word &w, const SR &s) : f(m, w, s), n((int)w.size()), q(n + 1, s.one()), K(n) {
    for (int i = n - 1; i >= 0; i--) {
      auto x = q[i + 1];
      for (int j = i + 4; j < n; j++) if (TYPE[w[i]][w[j]] >= 0) x = SR::add(x, SR::mul(SR::mul(f.B(i, j), s.loop(m.ext(w, i, j))), q[j + 1]));
      std::vector<typename SR::T> at(n, s.zero()); knotsAt(w, i, [&](const Knot &k) { at[k.j] = SR::add(at[k.j], s.loop(knotE(m, w, k))); });
      for (int j = i + 1; j < n; j++) { K[i].push_back({j, at[j]}); x = SR::add(x, SR::mul(at[j], q[j + 1])); }
      q[i] = x;
    }
  }
  typename SR::T total() const { return q[0]; }
};
// all structures within `delta` of the optimum
struct PKSubopt {
  const Model &m; const Word &w; PKFold<BestTwo> z; int n; std::vector<std::pair<int, std::vector<int>>> out;
  struct Part { char kind; int i, j; };
  PKSubopt(const Model &m_, const Word &w_) : m(m_), w(w_), z(m_, w_, BestTwo()), n((int)w_.size()) {}
  int best(const Part &p) { switch (p.kind) { case 'Q': return z.q[p.i].a; case 'B': return z.f.B(p.i, p.j).a; case 'M': return p.i > p.j ? INF : z.f.at(z.f.qm, p.i, p.j).a; default: return p.i > p.j ? INF : z.f.at(z.f.qm1, p.i, p.j).a; } }
  bool run(int delta, size_t limit) { std::vector<int> pt(n, -1); bool r = go({{'Q', 0, n - 1}}, 0, z.q[0].a, z.q[0].a + delta, pt, limit); std::sort(out.begin(), out.end()); return r; }
  bool go(std::vector<Part> st, int done, int lb, int cut, std::vector<int> &pt, size_t limit) {
    if (st.empty()) { if (out.size() >= limit) return false; out.push_back({done, pt}); return true; }
    Part p = st.back(); st.pop_back(); int rest = lb - best(p);
    auto next = [&](int e, std::initializer_list<Part> add) { int l = rest + e; for (const Part &a : add) { int b = best(a); if (b >= INF) return true; l += b; } if (l > cut) return true; auto s2 = st; for (const Part &a : add) s2.push_back(a); return go(s2, done + e, l, cut, pt, limit); };
    if (p.kind == 'Q') {
      if (p.i >= n) return next(0, {});
      if (!next(0, {{'Q', p.i + 1, p.j}})) return false;
      for (int j = p.i + 4; j < n; j++) if (TYPE[w[p.i]][w[j]] >= 0 && !next(m.ext(w, p.i, j), {{'Q', j + 1, p.j}, {'B', p.i, j}})) return false;
      bool r = true;
      knotsAt(w, p.i, [&](const Knot &k) { if (!r) return; for (int t = 0; t < k.a; t++) { pt[k.i + t] = k.e - t; pt[k.e - t] = k.i + t; } for (int t = 0; t < k.b; t++) { pt[k.s + t] = k.j - t; pt[k.j - t] = k.s + t; }
        r = next(knotE(m, w, k), {{'Q', k.j + 1, p.j}}); for (int x = k.i; x <= k.j; x++) pt[x] = -1; });
      return r;
    }
    if (p.kind == 'B') { int i = p.i, j = p.j; bool r = true; pt[i] = j; pt[j] = i; r = next(m.hairpin(w, i, j), {});
      for (int k = i + 1; r && k < j - 4; k++) for (int l = j - 1; r && l > k + 3; l--) if (TYPE[w[k]][w[l]] >= 0) r = next(m.interior(w, i, j, k, l), {{'B', k, l}});
      for (int k = i + 6; r && k < j - 4; k++) r = next(m.mlClose(w, i, j), {{'M', i + 1, k - 1}, {'1', k, j - 1}});
      pt[i] = pt[j] = -1; return r; }
    if (p.kind == 'M') { for (int k = p.i; k + 4 <= p.j; k++) { if (!next(0, {{'1', k, p.j}})) return false; if (k > p.i && !next(0, {{'M', p.i, k - 1}, {'1', k, p.j}})) return false; } return true; }
    for (int l = p.i + 4; l <= p.j; l++) if (TYPE[w[p.i]][w[l]] >= 0 && !next(m.mlBranch(w, p.i, l), {{'B', p.i, l}})) return false;
    return true;
  }
};
}  // namespace pk

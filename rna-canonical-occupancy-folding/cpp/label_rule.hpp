// The label rule for canonical targets: how a loop gives two letters to each of its inner helices.   Author: Pomirleanu Vlad-Andrei
// Unpaired sites carry A.  A short helix has exactly two pairs and is not a hairpin; it reads p q with q = C or G.  Every other helix is long; it reads
// p q r r ... r with p = C or G, and r = p if q is A or U, r = q otherwise.  Minimum span 0: a long helix has q != comp(p).
#pragma once
#include <array>
#include <vector>
namespace rule {
enum { A, C, G, U, NONE };
inline int comp(int x) { return 3 - x; }
struct Lab { int p, q; bool operator==(const Lab &o) const { return p == o.p && q == o.q; } };
// closing helix seen from the loop: letters a, b; e5, e3: letters that must not stand at the first and at the last site of the loop; a = NONE: exterior loop
struct State { int a, b, e5, e3; };
inline bool strong(int x) { return x == C || x == G; }
inline bool allowed(bool t0, const State &s) {
  if (!strong(s.a)) return false; if (!t0) return s.e5 == NONE && s.e3 == NONE;
  if (s.b != comp(s.a)) return s.e5 == NONE && s.e3 == NONE;
  return (s.e5 == U && s.e3 == U) || (s.e5 == U && s.e3 == comp(s.a)) || (s.e5 == s.a && s.e3 == U);
}
// site letters next to helix k
inline int lft(const State &s, const std::vector<bool> &g, const std::vector<Lab> &L, int k) { return g[k] ? A : k ? comp(L[k - 1].p) : comp(s.a); }
inline int rgt(const State &s, const std::vector<bool> &g, const std::vector<Lab> &L, int k) { return g[k + 1] ? A : k + 1 < (int)L.size() ? L[k + 1].p : s.a; }
// state of the inner loop of helix k; len = number of pairs
inline State inner(bool t0, const State &s, const std::vector<bool> &g, const std::vector<Lab> &L, int k, bool lng, int len) {
  Lab l = L[k]; if (!lng) { bool w = t0 && l.p == comp(l.q); return {comp(l.q), comp(l.p), w ? comp(lft(s, g, L, k)) : (int)NONE, w ? comp(rgt(s, g, L, k)) : (int)NONE}; }
  int r = strong(l.q) ? l.q : l.p; return {comp(r), len == 3 ? comp(l.q) : comp(r), NONE, NONE};
}
// K: long or not; g[k]: unpaired sites before helix k, g[d]: after the last one (exterior loop: g[0] = g[d] = true)
inline bool check(bool t0, const State &s, const std::vector<bool> &K, const std::vector<bool> &g, const std::vector<Lab> &L) {
  int d = (int)L.size(); bool cl = s.a != NONE;
  for (int j = 0; j < d; j++) { Lab y = L[j];
    if (K[j] ? !strong(y.p) || (t0 && y.q == comp(y.p)) : !strong(y.q) || !allowed(t0, inner(t0, s, g, L, j, false, 2))) return false;
    if (cl && (y == Lab{s.a, s.b} || (!strong(y.p) && y.q == s.a))) return false;
    if (rgt(s, g, L, j) == comp(lft(s, g, L, j))) return false;
    for (int i = 0; i < j; i++) { Lab x = L[i];
      if ((t0 || j != i + 1 || g[j]) && x == y) return false;
      if (y.p == A && (x.p == y.q || (x.p == U && x.q == y.q))) return false;
      if (x.p == U && y.p == x.q) return false;
      if (g[i + 1] && y.p == U && y.q == x.p) return false;
      if (g[j] && x.p == A && x.q == y.p) return false; } }
  if (cl) { if ((g[0] ? (int)A : L[0].p) == s.e5) return false; if ((g[d] ? (int)A : comp(L[d - 1].p)) == s.e3) return false; }
  return true;
}
}  // namespace rule

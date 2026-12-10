// Maximum-score folding with canonical structures only: every pair is stacked on a neighbouring pair.
// Pair rules: 0 = Watson-Crick, 1 = with GU of weight 1 (unit), 2 = WC 2, GU 1 (weighted).  Span: j - i > theta.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <functional>
#include <string>
#include <vector>
namespace can {
// letters A C G U = 0 1 2 3
inline int wt(int rule, int x, int y) {
  bool wc = x + y == 3, gu = (x == 2 && y == 3) || (x == 3 && y == 2);
  return wc ? (rule == 2 ? 2 : 1) : gu && rule ? 1 : 0;
}
struct Opt { int s; int c; };  // best score, multiplicity cut off at 2
inline Opt add(Opt a, Opt b) { if (a.c == 0) return b; if (b.c == 0) return a; return a.s > b.s ? a : b.s > a.s ? b : Opt{a.s, std::min(2, a.c + b.c)}; }
inline Opt mul(Opt a, Opt b) { return {a.s + b.s, std::min(2, a.c * b.c)}; }
struct Solver {
  int n, rule, th; std::vector<Opt> N, Ns, K;
  Opt &at(std::vector<Opt> &v, int i, int j) { return v[(size_t)i * (n + 2) + j]; }  // interval [i, j)
  // N: all canonical structures; Ns: without a pair (first, last); K: the pair (i, j-1) is supported from outside
  Opt solve(const std::vector<int> &w, int rule_, int th_) {
    n = (int)w.size(); rule = rule_; th = th_; size_t Z = (size_t)(n + 2) * (n + 2);
    N.assign(Z, {0, 1}); Ns.assign(Z, {0, 1}); K.assign(Z, {0, 0});
    for (int d = 1; d <= n; d++) for (int i = 0; i + d <= n; i++) {
      int j = i + d;
      // K(i, j): pair (i, j-1), already stacked on (i-1, j)
      if (d >= 2 && d - 1 > th) if (int s = wt(rule, w[i], w[j - 1])) {
        Opt in = at(Ns, i + 1, j - 1); in = add(in, at(K, i + 1, j - 1)); at(K, i, j) = mul({s, 1}, in);
      }
      Opt x = at(N, i + 1, j);
      for (int b = i + 4; b <= j; b++) {  // pair (i, b-1) starts a stack: (i+1, b-2) is paired as well
        if (b - 1 - i <= th) continue; int s = wt(rule, w[i], w[b - 1]); if (!s) continue;
        Opt k = at(K, i + 1, b - 1); if (!k.c) continue;
        Opt h = mul({s, 1}, k);
        if (b == j) at(Ns, i, j) = x;
        x = add(x, mul(h, at(N, b, j)));
      }
      if (!(d >= 4 && d - 1 > th && wt(rule, w[i], w[j - 1]) && at(K, i + 1, j - 1).c)) at(Ns, i, j) = x;
      at(N, i, j) = x;
    }
    return at(N, 0, n);
  }
};
inline std::vector<int> table(const std::string &t) { std::vector<int> p(t.size(), -1), s; for (int i = 0; i < (int)t.size(); i++) if (t[i] == '(') s.push_back(i); else if (t[i] == ')') { p[i] = s.back(); p[s.back()] = i; s.pop_back(); } return p; }
inline bool canonical(const std::vector<int> &p) { int n = (int)p.size(); for (int i = 0; i < n; i++) if (p[i] > i) { int j = p[i]; bool o = i > 0 && j + 1 < n && p[i - 1] == j + 1, in = i + 1 < j - 1 && p[i + 1] == j - 1; if (!o && !in) return false; } return true; }
}  // namespace can

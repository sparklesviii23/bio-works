// Test of the label rule: random canonical targets are labelled from the outside to the inside; the word must have the target as its unique optimum.
//   label_rule_test THETA TRIALS SEED MAXLEN        Author: Pomirleanu Vlad-Andrei
// theta = 0: loops with at most 4 helices; theta >= 1: at most 5, without loops of 5 in which all inner helices are short and separated.
#include "canonical.hpp"
#include "label_rule.hpp"
#include "label_rule_lists.hpp"
#include <cstdlib>
#include <cstring>
#include <map>
#include <random>
using namespace rule;
struct Gen {
  std::mt19937_64 r; int th, maxlen; std::string t; std::vector<int> w; bool t0; std::map<std::pair<int, int>, long> seen;
  int rnd(int k) { return (int)(r() % k); }
  struct H { int len; bool leaf; };
  void put(int x, char c) { t += c; w.push_back(x); }
  bool loop(const State &s, int budget) {
    int D = t0 ? 3 : 4; bool ext = s.a == NONE; int d = rnd(3) ? 1 + rnd(D + ext) : D + ext; std::vector<H> h; std::vector<bool> K, g; std::vector<int> n(d + 1);
    int mode = rnd(4);
    for (int i = 0; i < d; i++) { int l = mode == 0 ? 2 : rnd(2) ? 2 : 2 + rnd(4); bool leaf = budget <= 0 || rnd(3) == 0; h.push_back({l, leaf}); K.push_back(l > 2 || leaf); }
    int gm = rnd(3); for (auto &x : n) x = gm == 0 ? 0 : gm == 1 ? rnd(2) : rnd(3) ? 1 + rnd(2) : 0;
    if (!ext && d == 1 && !n[0] && !n[1]) n[rnd(2)] = 1 + rnd(2);
    for (int x : n) g.push_back(x > 0); if (ext) g[0] = g[d] = true;
    bool spread = !t0 && d == 4 + ext; for (int i = 0; i < d; i++) spread &= !K[i]; for (int i = 1; i < d; i++) spread &= g[i]; if (spread) { int i = 1 + rnd(d - 1); n[i] = 0; g[i] = false; }
    std::vector<Lab> L; if (!pick(t0, s, K, g, L)) { printf("NO LABELS\n"); return false; } seen[{ext, d}]++;
    for (int k = 0; k <= d; k++) { for (int i = 0; i < n[k]; i++) put(A, '.'); if (k == d) break;
      int l = h[k].len; std::vector<int> x{L[k].p, L[k].q}; while ((int)x.size() < l) x.push_back(strong(L[k].q) ? L[k].q : L[k].p);
      for (int y : x) put(y, '('); if (h[k].leaf) { int m = th + (rnd(2) ? 0 : rnd(4)); for (int i = 0; i < m; i++) put(A, '.'); } else if (!loop(inner(t0, s, g, L, k, K[k], l), budget - 1 - rnd(2))) return false;
      for (int i = l; i--;) put(comp(x[i]), ')'); if ((int)t.size() > maxlen) return false; }
    return true; }
};
int main(int c, char **v) {
  if (c < 5) return 2; Gen g; g.th = atoi(v[1]); g.t0 = !g.th; long N = atol(v[2]); g.r.seed(atoi(v[3])); g.maxlen = atoi(v[4]); long tot = 0, bad = 0, sites = 0; int big = 0; can::Solver so; long mut = 0, mutbad = 0;
  while (tot < N) { g.t.clear(); g.w.clear(); if (!g.loop({NONE, NONE, NONE, NONE}, g.rnd(4))) continue; auto p = can::table(g.t); if (!can::canonical(p)) { printf("not canonical %s\n", g.t.c_str()); return 1; } tot++; sites += (long)g.t.size(); big = std::max(big, (int)g.t.size()); int pairs = 0; for (int i = 0; i < (int)p.size(); i++) pairs += p[i] > i;
    for (int rl = 0; rl < 3; rl++) { auto o = so.solve(g.w, rl, g.th); if (o.c != 1 || o.s != pairs * (rl == 2 ? 2 : 1)) { if (!bad++) { printf("COUNTEREXAMPLE rule %d\n%s\n", rl, g.t.c_str()); for (int x : g.w) putchar("ACGU"[x]); puts(""); } } }
    // control: the same target with other letters at one pair is often not a design
    int i; do i = g.rnd((int)p.size()); while (p[i] <= i); auto w = g.w; int x = g.rnd(4); if (x != w[i]) { w[i] = x; w[p[i]] = 3 - x; mut++; auto o = so.solve(w, 0, g.th); mutbad += o.c != 1; } }
  printf("theta %d: %ld random targets, %.0f sites on average, %d at most, 3 pair rules: %ld failures;  control with one pair changed: %ld of %ld are no designs\n", g.th, tot, (double)sites / tot, big, bad, mutbad, mut);
  printf("  loops:"); for (auto &x : g.seen) printf(" %s%d: %ld", x.first.first ? "exterior " : "closed ", x.first.second, x.second); puts(""); return bad > 0;
}

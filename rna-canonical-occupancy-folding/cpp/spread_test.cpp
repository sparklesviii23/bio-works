// Targets that the label rule leaves out (minimum span at least 1): a loop with five helices whose inner helices all have two pairs, are no hairpins and are
// separated by unpaired sites.  Random letters on the helices, exact folding.    spread_test THETA TARGETS TRIES SEED      Author: Pomirleanu Vlad-Andrei
#include "canonical.hpp"
#include "label_rule.hpp"
#include <cstdlib>
#include <random>
using namespace rule;
struct Node { int len; bool leaf; std::vector<int> gap; std::vector<Node> ch; };
struct Gen {
  std::mt19937_64 r; int th; int rnd(int k) { return (int)(r() % k); }
  Node node(int depth, bool shortInner) { Node x; x.leaf = !shortInner && (depth <= 0 || rnd(3) == 0); x.len = shortInner ? 2 : 2 + rnd(2); if (x.leaf) { x.gap = {th + rnd(2)}; return x; } int d = 1 + rnd(2); for (int i = 0; i < d; i++) x.ch.push_back(node(depth - 1, false)); for (int i = 0; i <= d; i++) x.gap.push_back(rnd(2)); if (d == 1 && !x.gap[0] && !x.gap[1]) x.gap[rnd(2)] = 1; return x; }
  std::string t; std::vector<int> w;
  void put(const Node &x, bool lab) { std::vector<int> s(x.len); int p = rnd(10) < 7 ? 1 + rnd(2) : rnd(4), q = 1 + rnd(2); if (x.leaf || x.len > 2) { p = 1 + rnd(2); q = rnd(4); } s[0] = p; s[1] = q; for (int i = 2; i < x.len; i++) s[i] = q == A || q == U ? p : q; for (int y : s) { if (lab) t += '('; w.push_back(y); }
    inner(x, lab); for (int i = x.len; i--;) { if (lab) t += ')'; w.push_back(3 - s[i]); } }
  void inner(const Node &x, bool lab) { for (size_t i = 0; i < x.gap.size(); i++) { for (int k = 0; k < x.gap[i]; k++) { if (lab) t += '.'; w.push_back(0); } if (i < x.ch.size()) put(x.ch[i], lab); } }
};
int main(int c, char **v) {
  if (c < 5) return 2; Gen g; g.th = atoi(v[1]); int N = atoi(v[2]), tries = atoi(v[3]); g.r.seed(atoi(v[4])); can::Solver so; int found = 0, size = 0; std::string miss; long folds = 0;
  for (int k = 0; k < N; k++) { bool ext = k & 1; Node root; root.len = 0; root.leaf = false; int d = 4 + ext; for (int i = 0; i < d; i++) root.ch.push_back(g.node(1, true)); for (int i = 0; i <= d; i++) root.gap.push_back(i && i < d ? 1 : g.rnd(2)); if (!ext) { root.len = 2; }
    bool ok = false; for (int a = 0; a < tries && !ok; a++) { g.t.clear(); g.w.clear(); if (ext) g.inner(root, true); else g.put(root, true); auto o = so.solve(g.w, 0, g.th); folds++; int pairs = 0; for (char ch : g.t) pairs += ch == '('; ok = o.c == 1 && o.s == pairs; }
    size = std::max(size, (int)g.t.size()); found += ok; if (!ok && miss.empty()) miss = g.t; }
  printf("theta %d: %d random targets with a separated five-helix loop (up to %d sites): designs found for %d  (%ld words)%s%s\n", g.th, N, size, found, folds, miss.empty() ? "" : "\n  none found for ", miss.c_str());
}

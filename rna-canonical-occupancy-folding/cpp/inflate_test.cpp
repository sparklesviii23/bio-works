// Stacked bridges: every isolated pair of a hard target (../../rna-complexity) is replaced by k stacked pairs, and the canonical model is asked whether
// the result is designable.  The word comes from the labels of formal/Tier1/Labels.lean (functions extLab and cho); the exact program confirms that
// the target is the unique optimum among all canonical structures.
#include "../../rna-complexity/tools/reduction.hpp"
#include "canonical.hpp"
#include <chrono>
static std::vector<int> label(const std::vector<int> &p) {  // letters: unpaired A = 0, otherwise C = 1 (true) or G = 2 (false)
  int n = (int)p.size(); std::vector<int> w(n, 0);
  struct St { bool l, nx, pv; };
  // loop on [a, b) with closing state (or none): number the helices from left to right
  std::function<void(int, int, const St *)> loop = [&](int a, int b, const St *c) {
    std::vector<int> h; for (int i = a; i < b;) if (p[i] > i) { h.push_back(i); i = p[i] + 1; } else i++;
    int d = (int)h.size();
    for (int k = 0; k < d; k++) {
      bool t1, t2;
      if (!c) { t1 = k >= 2; t2 = k == 1 || k >= 3; }
      else { bool c1 = !c->l, c2 = !c->pv; if (d <= 1) t1 = !c1, t2 = false; else if (d == 2) t1 = !c1, t2 = k == 1; else if (k == 0) t1 = c1, t2 = !c2; else t1 = !c1, t2 = k == 2; }
      St s{t1, t2, t1}; int i = h[k], j = p[i];
      for (;;) { w[i] = s.l ? 1 : 2; w[j] = 3 - w[i]; if (i + 1 < j - 1 && p[i + 1] == j - 1) { s = St{s.nx, s.nx, s.l}; i++; j--; } else break; }
      loop(i + 1, j, &s);
    }
  };
  loop(0, n, nullptr); return w;
}
int main() {
  std::vector<std::pair<const char *, Formula>> fs = {{"(x,x,x), not-all-equal UNSATISFIABLE", {1, {{0, 0, 0}}}}};
  for (auto &f : fs) {
    Layout L(f.second); auto sp = L.spine(); Render R; R.p = Params(); R.orient = [](int) { return 0; }; R.flip = [](int) { return 0; }; R.build(sp); std::string t = R.t;
    auto p0 = can::table(t); int iso = 0; for (int i = 0; i < (int)t.size(); i++) if (p0[i] > i) iso++;
    std::printf("formula %s: target with %zu sites, %d isolated pairs\n", f.first, t.size(), iso);
    for (int k = 2; k <= 3; k++) {
      std::string s; for (char c : t) s += c == '.' ? std::string(1, c) : std::string(k, c);
      auto p = can::table(s); if (!can::canonical(p)) { std::puts("not canonical"); return 1; }
      auto w = label(p); int pairs = 0; for (size_t i = 0; i < p.size(); i++) pairs += p[i] > (int)i;
      for (int th : {0, 1, 3}) for (int rule = 0; rule < 3; rule++) {
        auto t0 = std::chrono::steady_clock::now(); can::Opt o = can::Solver().solve(w, rule, th); int best = pairs * (rule == 2 ? 2 : 1);
        std::printf("  %d-bp bridges and lines, %zu sites, theta = %d, rule %d: optimum %d, target %d, multiplicity %d: %s (%.0f s)\n", k, s.size(), th, rule, o.s, best, o.c,
          o.s == best && o.c == 1 ? "DESIGNABLE" : "not the unique optimum", std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count()); std::fflush(stdout);
      }
    }
  }
}

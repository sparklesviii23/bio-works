// Canonical model: loops with many helices.  Target: d hairpins ((loop)) in the exterior loop, separated by `gap` unpaired sites.
// Simulated search over the letters of the pairs (A C G U, unpaired sites A); a hit is confirmed by the exact program.
//   canonical_degree RULE THETA GAP MAXD TRIES SEED
#include "canonical.hpp"
#include <cmath>
#include <random>
using namespace can;
int main(int c, char **v) {
  if (c < 7) return 2;
  int rule = atoi(v[1]), th = atoi(v[2]), gap = atoi(v[3]), D = atoi(v[4]); long tries = atol(v[5]); std::mt19937_64 r(atoi(v[6]));
  for (int d = 4; d <= D; d++) {
    std::string t(gap, '.'); for (int k = 0; k < d; k++) t += "((" + std::string(std::max(th, 1), '.') + "))" + std::string(gap, '.');
    auto p = table(t); int n = (int)t.size(); std::vector<int> op; for (int i = 0; i < n; i++) if (p[i] > i) op.push_back(i);
    bool found = false; std::vector<int> best;
    // labels of the helices: random different 2-letter words (16 possibilities), AA and UU last
    for (long k = 0; k < tries && !found; k++) {
      std::vector<int> lab(16); for (int i = 0; i < 16; i++) lab[i] = i; std::shuffle(lab.begin(), lab.end(), r);
      std::vector<int> L; for (int x : lab) if (!(gap >= 2 && (x == 0 || x == 15))) L.push_back(x); for (int x : lab) if (gap >= 2 && (x == 0 || x == 15)) L.push_back(x);
      std::vector<int> w(n, 0); int tot = 0; for (int h = 0; h < d; h++) { int x = L[h % 16]; for (int q = 0; q < 2; q++) { int i = op[2 * h + q], a = q ? x & 3 : x >> 2; w[i] = a; w[p[i]] = 3 - a; tot += wt(rule, a, 3 - a); } }
      Opt o = Solver().solve(w, rule, th); found = o.s == tot && o.c == 1; if (found) best = w; }
    std::string s; for (int x : best) s += "ACGU"[x];
    std::printf("rule %d theta %d gap %d: %2d helices: %s %s\n", rule, th, gap, d, found ? "design" : "no design found", found ? s.c_str() : ""); std::fflush(stdout); if (!found) break;
  }
}

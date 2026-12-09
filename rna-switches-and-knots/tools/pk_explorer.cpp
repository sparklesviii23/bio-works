// Exact H-type pseudoknot folding: minimum free energy, second best structure, partition function, design search.
//
//   pk_explorer fold WORD [DELTA]               optimum, gap, probability, structures within DELTA
//   pk_explorer eval WORD STRUCTURE             energy and probability; brackets () and []
//   pk_explorer design STRUCTURE SECONDS SEED [gap]   word with the largest probability (or the largest gap)
//   pk_explorer selftest NMAX WORDS             dynamic programs against enumeration of all matchings in the class
// Build:  c++ -O3 -std=c++17 -o pk_explorer pk_explorer.cpp        Author: Pomirleanu Vlad-Andrei
#include "pk.hpp"
#include <chrono>
#include <random>
using namespace pk;
static double now() { using namespace std::chrono; return duration<double>(steady_clock::now().time_since_epoch()).count(); }
int main(int argc, char **argv) {
  Params P(par(argv[0])); Model m(P); ExpTable x; std::string cmd = argc > 1 ? argv[1] : "";
  auto Z = [&](const Word &w) { return PKFold<Boltz>(m, w, Boltz{x, false}).total(); };
  if (cmd == "fold" || cmd == "eval") {
    Word w = parseWord(argv[2]); double z = Z(w); std::printf("%s  n %zu  Z %.8g\n", str(w).c_str(), w.size(), z);
    if (cmd == "eval") { auto p = parsePK(argv[3]); int e; if (!compat(w, p) || !energy(m, w, p, e)) { std::printf("not compatible or not in the class\n"); return 1; } std::printf("%s E %d P %.6f\n", show(p).c_str(), e, x(e) / z); return 0; }
    PKSubopt s(m, w); s.run(argc > 3 ? std::atoi(argv[3]) : 300, 100000); for (size_t k = 0; k < s.out.size() && k < 25; k++) std::printf("%s E %d (+%d) P %.6f\n", show(s.out[k].second).c_str(), s.out[k].first, s.out[k].first - s.out[0].first, x(s.out[k].first) / z);
    return 0;
  }
  if (cmd == "design") {
    auto t = parsePK(argv[2]); double sec = std::atof(argv[3]); std::mt19937 g((unsigned)std::atoi(argv[4])); bool byGap = argc > 5 && std::string(argv[5]) == "gap"; int n = (int)t.size(); std::uniform_real_distribution<double> U(0, 1); double t0 = now(), best = -1e9; Word W;
    auto setv = [&](Word &w, int i) { if (t[i] < 0) w[i] = (uint8_t)(g() % 4); else { int c = (int)(g() % 6); w[i] = (uint8_t)TX[c]; w[t[i]] = (uint8_t)TY[c]; } };
    auto score = [&](const Word &w) { int e; energy(m, w, t, e); double p = x(e) / Z(w); if (!byGap) return std::log(p); auto two = PKFold<BestTwo>(m, w, BestTwo()).total(); int gp = two.a == e ? two.b - two.a : two.a - e; return gp / 60. + 0.5 * p; };
    while (now() - t0 < sec) { Word w(n); for (int i = 0; i < n; i++) setv(w, i); double v = score(w), start = now(), len = sec / 4;
      while (now() - start < len) { double T = std::pow(0.01, (now() - start) / len); Word o = w; int k = 1 + (int)(g() % 2); for (int a = 0; a < k; a++) setv(w, (int)(g() % (unsigned)n)); double v2 = score(w); if (v2 >= v || U(g) < std::exp((v2 - v) / T)) { v = v2; if (v > best) { best = v; W = w; } } else w = o; } }
    int e; energy(m, W, t, e); auto two = PKFold<BestTwo>(m, W, BestTwo()).total(); std::printf("%s\n%s  E %d  gap %d  P %.6f\n", argv[2], str(W).c_str(), e, two.a == e ? two.b - two.a : two.a - e, x(e) / Z(W)); return 0;
  }
  if (cmd == "selftest") {
    int nmax = std::atoi(argv[2]), words = std::atoi(argv[3]); std::mt19937 g(11); long cnt = 0, knots = 0, all = 0; int bad = 0; double worst = 0; int tot = 0;
    for (int n = 8; n <= nmax; n++) for (int rep = 0; rep < words; rep++) {
      Word w(n); int mode = rep % 3; for (auto &c : w) c = (uint8_t)(mode == 0 ? g() % 4 : mode == 1 ? 1 + g() % 2 : (g() % 5 ? 1 + g() % 2 : g() % 4)); tot++;
      int b1 = INF, b2 = INF; double z = 0; std::vector<int> p(n, -1), b;
      // all matchings with legal pairs, arbitrary crossings; the decomposition decides about membership
      std::function<void(int)> go = [&](int i) {
        while (i < n && p[i] >= 0) i++;
        if (i == n) { all++; std::vector<int> q(p); for (auto &v : q) if (v == n) v = -1; int e; if (energy(m, w, q, e)) { cnt++; bool cr = show(q).find('[') != std::string::npos; knots += cr; z += std::exp(-e / RT); if (e < b1) { b2 = b1; b1 = e; } else if (e < b2) b2 = e; } return; }
        p[i] = n; go(i + 1); p[i] = -1; for (int j = i + 4; j < n; j++) if (p[j] < 0 && TYPE[w[i]][w[j]] >= 0) { p[i] = j; p[j] = i; go(i + 1); p[i] = p[j] = -1; } };
      go(0); auto two = PKFold<BestTwo>(m, w, BestTwo()).total(); double z2 = Z(w); PKSubopt s(m, w); s.run(INF / 4, 10000000); double z3 = 0; for (auto &o : s.out) { int e; if (!energy(m, w, o.second, e) || e != o.first) bad++; z3 += std::exp(-o.first / RT); }
      if (two.a != b1 || (b2 < INF && two.b != b2) || (b2 >= INF && two.b < INF)) bad++; worst = std::max({worst, std::fabs(z2 / z - 1), std::fabs(z3 / z - 1)});
    }
    std::printf("selftest: n = 8..%d, %d words, %ld matchings enumerated, %ld structures in the class, %ld with pseudoknots; mismatches in optimum, second best or list: %d; largest relative error of Z %.2e\n", nmax, tot, all, cnt, knots, bad, worst);
    return bad != 0 || worst > 1e-9;
  }
  std::fprintf(stderr, "usage: see the head of the source file\n"); return 2;
}

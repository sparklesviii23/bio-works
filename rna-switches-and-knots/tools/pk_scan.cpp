// Which small H-type pseudoknots have a design?  Heuristic search for a word with a positive gap for every target with stems a, b and loops l1, l2, l3.
//   pk_scan AMIN AMAX LMAX SECONDS      (SECONDS per target)
// For targets without a design: the best margin E(best rival) - E(T) found, the lowest energy E(T) of a word, and the best margin against the structures that
// arise from T by deleting pairs at the ends of the stems or whole stems ("parts").
// Build:  c++ -O3 -std=c++17 -pthread -o pk_scan pk_scan.cpp        Author: Pomirleanu Vlad-Andrei
#include "pk.hpp"
#include <chrono>
#include <mutex>
#include <random>
#include <thread>
using namespace pk;
static double now() { using namespace std::chrono; return duration<double>(steady_clock::now().time_since_epoch()).count(); }
int main(int argc, char **argv) {
  Params P(par(argv[0])); Model m(P); int lo = std::atoi(argv[1]), hi = std::atoi(argv[2]), L = std::atoi(argv[3]); double sec = std::atof(argv[4]); struct Job { int a, b, x, y, z; std::string out; }; std::vector<Job> J;
  for (int a = lo; a <= hi; a++) for (int b = lo; b <= hi; b++) for (int x = 0; x <= L; x++) for (int y = 0; y <= L; y++) for (int z = 0; z <= L; z++) if (x + b + y >= 3 && y + a + z >= 3) J.push_back({a, b, x, y, z, ""});
  std::mutex mu; size_t nx = 0; std::vector<std::thread> T;
  for (int t = 0; t < 10; t++) T.emplace_back([&] { for (;;) { size_t k; { std::lock_guard<std::mutex> l(mu); if (nx >= J.size()) return; k = nx++; } Job &q = J[k];
      std::string s = std::string(q.a, '(') + std::string(q.x, '.') + std::string(q.b, '[') + std::string(q.y, '.') + std::string(q.a, ')') + std::string(q.z, '.') + std::string(q.b, ']'); auto tt = parsePK(s); int n = (int)s.size(); std::mt19937 g((unsigned)k * 7 + 1);
      auto setv = [&](Word &w, int i) { if (tt[i] < 0) w[i] = (uint8_t)(g() % 4); else { int c = (int)(g() % 6); w[i] = (uint8_t)TX[c]; w[tt[i]] = (uint8_t)TY[c]; } }; std::uniform_real_distribution<double> U(0, 1);
      auto margin = [&](const Word &w) { int e; energy(m, w, tt, e); auto two = PKFold<BestTwo>(m, w, BestTwo()).total(); return two.a == e ? two.b - two.a : two.a - e; };
      std::vector<std::vector<int>> parts; for (int c = 1; c < 16; c++) { auto p = tt; auto del = [&](int i) { if (p[i] >= 0) { p[p[i]] = -1; p[i] = -1; } }; if (c & 1) del(0); if (c & 2) del(q.a - 1); if (c & 4) del(q.a + q.x); if (c & 8) del(q.a + q.x + q.b - 1); parts.push_back(p); } for (int c = 0; c < 3; c++) { auto p = tt; for (int i = 0; i < n; i++) if (tt[i] > i) { bool one = i < q.a; if (c == 2 || (c == 0) == one) { p[tt[i]] = -1; p[i] = -1; } } parts.push_back(p); }
      auto pm = [&](const Word &w) { int e, f, b = INF; energy(m, w, tt, e); for (auto &p : parts) if (energy(m, w, p, f)) b = std::min(b, f - e); return b; };
      auto run = [&](auto f, double len, int stop, Word &bw) { int best = -INF; double t0 = now(); while (now() - t0 < len) { Word w(n); for (int i = 0; i < n; i++) setv(w, i); int v = f(w); double st = now(), sl = len / 6; while (now() - st < sl) { double Tm = 80 * std::pow(0.02, (now() - st) / sl); Word o = w; int c = 1 + (int)(g() % 2); for (int a = 0; a < c; a++) setv(w, (int)(g() % (unsigned)n)); int v2 = f(w); if (v2 >= v || U(g) < std::exp((v2 - v) / Tm)) { v = v2; if (v > best) { best = v; bw = w; } if (best >= stop) return best; } else w = o; } } return best; };
      Word w1, w2, w3; int g1 = run(margin, sec, 1, w1); char buf[400];
      if (g1 >= 1) std::snprintf(buf, 400, "%s n %d designable %s", s.c_str(), n, str(w1).c_str());
      else { int p1 = run(pm, sec / 4, INF, w2); int e1 = -run([&](const Word &w) { int e; energy(m, w, tt, e); return -e; }, sec / 8, INF, w3); std::snprintf(buf, 400, "%s n %d NO DESIGN margin %d  parts %d (%s)  lowest energy %d", s.c_str(), n, g1, p1, str(w2).c_str(), e1); }
      q.out = buf; } });
  for (auto &x : T) x.join(); int d = 0; for (auto &q : J) { d += q.out.find("NO") == std::string::npos; std::printf("%s\n", q.out.c_str()); } std::printf("# %zu targets, %d with a design\n", J.size(), d);
}

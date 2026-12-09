// Puzzle 68: choice of the 11 exterior hairpins from exact pairwise margins.
// For candidates a, b and every number k of branches between them, the word a A (leaf A)^k b is folded with the k branches contracted
// to leaf pairs (C-G); margin = best rival minus target.  Then the assignment of 11 candidates with the largest smallest margin is
// searched by annealing (soft minimum).       p68_pairs LIB MINGAP PERSTEM SECONDS SEED [KEEP]
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o p68_pairs p68_pairs.cpp
// Author: Pomirleanu Vlad-Andrei
#include "fast.hpp"
#include <atomic>
#include <chrono>
#include <mutex>
#include <set>
#include <thread>
using namespace ft;
int main(int argc, char **argv) {
  if (argc < 6) return 2;
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30);
  int ming = std::atoi(argv[2]); size_t per = (size_t)std::atoi(argv[3]); double secs = std::atof(argv[4]); unsigned seed = (unsigned)std::atoi(argv[5]);
  const std::string H = "((((....).)))"; auto T15 = parseSS("." + H + ".");
  std::map<std::string, std::vector<std::pair<int, std::string>>> by; { std::ifstream f(argv[1]); int g; std::string w; while (f >> g >> w) if (g >= ming && w[0] == 'A' && w[14] == 'A') by[w.substr(1, 3) + w.substr(11, 3)].push_back({evalSS(m, parseWord(w), T15), w.substr(1, 13)}); }
  std::vector<std::string> C; for (auto &x : by) { std::sort(x.second.begin(), x.second.end()); std::set<std::string> cl; for (auto &y : x.second) { std::string k = y.second.substr(3, 7); if (y.first <= -100 && cl.size() < per && cl.insert(k).second) C.push_back(y.second); } }
  int N = (int)C.size(), K = 11; std::printf("candidates %d\n", N); std::fflush(stdout);
  // margin[k][end][a][b]; end: bit 0 = a is the first hairpin, bit 1 = b is the last one
  std::vector<int16_t> M((size_t)K * 4 * N * N); auto at = [&](int k, int e, int a, int b) -> int16_t & { return M[(((size_t)k * 4 + e) * N + a) * N + b]; };
  std::atomic<int> nx{0}; std::vector<std::thread> th;
  for (int q = 0; q < 10; q++) th.emplace_back([&] { fast::Folder f(m); for (int a; (a = nx++) < N;) for (int b = 0; b < N; b++) for (int k = 0; k < K; k++) for (int e = 0; e < 4; e++) {
    std::string w = (e & 1 ? "" : "A") + C[a] + "A", t = (e & 1 ? "" : ".") + H + "."; std::vector<int> lf; for (int z = 0; z < k; z++) { lf.push_back((int)w.size()); w += "CGA"; t += "()."; } w += C[b]; t += H; if (!(e & 2)) w += "A", t += ".";
    fast::Shape s((int)w.size()); for (int z : lf) s.leaf[z] = 1, s.leaf[z + 1] = 2; s.fix(); Word x = parseWord(w); auto p = parseSS(t);
    int en = 0; for (int i = 0; i < (int)p.size(); i++) if (p[i] > i) { int j = p[i]; if (i == 0 || p[i - 1] != j + 1) {} }
    // target energy: exterior terms of all branches plus the two hairpins
    for (int i = 0; i < (int)p.size();) if (p[i] > i) { en += m.ext(x, i, p[i]); if (!s.leaf[i]) { en += m.interior(x, i, p[i], i + 1, p[i] - 1) + m.interior(x, i + 1, p[i] - 1, i + 2, p[i] - 2) + m.interior(x, i + 2, p[i] - 2, i + 3, p[i] - 4) + m.hairpin(x, i + 3, p[i] - 4); } i = p[i] + 1; } else i++;
    auto r = f.fold(x, s); at(k, e, a, b) = (int16_t)(r.a == en ? r.b - r.a : r.a - en); } });
  for (auto &h : th) h.join(); th.clear();
  { std::map<int, long> h; for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) h[at(10, 3, a, b) / 50]++; for (auto &x : h) std::printf("ends, 10 branches: margin %d..: %ld\n", x.first * 50, x.second); }
  std::mutex mu; std::atomic<int> best{-INF}; std::vector<std::vector<int>> sol; std::set<std::vector<int>> all; int keep = argc > 6 ? std::atoi(argv[6]) : 10; auto t0 = std::chrono::steady_clock::now(); auto el = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); };
  for (int q = 0; q < 10; q++) th.emplace_back([&, q] { std::mt19937 g(seed * 100 + q); auto U = [&] { return g() / 4294967296.; };
    auto val = [&](const std::vector<int> &v, int &mn) { mn = INF; double s = 0; for (int i = 0; i < 11; i++) for (int j = i + 1; j < 11; j++) { int k = j - i - 1 + (i < 6 && j >= 6), e = (i == 0) | (j == 10) << 1, x = at(k, e, v[i], v[j]); mn = std::min(mn, x); s += std::exp(-x / 15.); } return -15 * std::log(s); };
    while (el() < secs) { std::vector<int> v(11); for (int &x : v) x = (int)(g() % N); int mn; double c = val(v, mn); for (double T = 60; T > 1; T *= .99997) { auto o = v; if (g() % 4 == 0) std::swap(v[g() % 11], v[g() % 11]); else v[g() % 11] = (int)(g() % N); int m2; double d = val(v, m2);
        if (d >= c || U() < std::exp((d - c) / T)) { c = d; mn = m2; if (mn > best) best = mn; if (mn >= keep && g() % 8 == 0) { std::lock_guard<std::mutex> l(mu); if (all.size() < 400000) all.insert(v); } } else v = o; } } });
  for (auto &h : th) h.join();
  sol.assign(all.begin(), all.end()); std::shuffle(sol.begin(), sol.end(), std::mt19937(seed));
  std::printf("best pairwise margin %d, %zu assignments kept\n", best.load(), sol.size());
  std::ofstream f("../results/p68_assignments.txt"); for (auto &v : sol) { f << keep; for (int x : v) f << " " << C[x]; f << "\n"; } for (size_t k = 0; k < std::min<size_t>(3, sol.size()); k++) { for (int x : sol[k]) std::printf("%s ", C[x].c_str()); std::puts(""); }
}

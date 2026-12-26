// Neutral walks with complete divergence: every site is changed exactly once, and every word on the way has the target as
// its unique optimum.
//
//   neutral_walk TARGET SECONDS SEED GAPMIN         largest smallest gap along the walk (at least GAPMIN)
// Build:  c++ -O3 -std=c++17 -pthread -I../../turner-designability/tools -o neutral_walk neutral_walk.cpp       Author: Pomirleanu Vlad-Andrei
#include "frontier.hpp"
using namespace fr;
int main(int argc, char **argv) {
  if (argc < 5) return 2;
  std::string par = parFile(argv[0]); Params P(par); Mix g(P, P); PT t = parseSS(argv[1]); int n = (int)t.size(); double secs = std::atof(argv[2]); unsigned seed = (unsigned)std::atoi(argv[3]); int best = std::atoi(argv[4]) - 1; std::mutex mu; Clock el;
  auto gap = [&](const Word &w) { auto z = Fold2<Two, Mix>(g, w, Two()).total(); int e = eval(g, w, t); return z.a == e ? z.b - e : z.a - e; };
  auto search_trial = [&](unsigned id) {
    std::mt19937 r(seed * 1000 + id); auto U = [&] { return r() / 4294967296.; };
    while (el() < secs) {
      // start: random word, improved until the gap exceeds the current record
      Word w(n); auto set = [&](int i) { if (t[i] < 0) { w[i] = (uint8_t)(r() % 4); return; } int a = std::min(i, t[i]), b = std::max(i, t[i]), k = (int)(U() < .5 ? r() % 2 : 4 + r() % 2); w[a] = (uint8_t)TX[k]; w[b] = (uint8_t)TY[k]; };
      for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) set(i); int v = gap(w); for (int it = 0; it < 30 * n && v <= best + 20; it++) { Word o = w; set((int)(r() % n)); int v2 = gap(w); if (v2 >= v) v = v2; else w = o; } if (v <= best) continue;
      // greedy random walk with backtracking
      std::vector<Word> path{w}; std::vector<std::vector<int>> tried(1); std::vector<char> done(n, 0); std::vector<int> sites; std::vector<int> gaps{v}; int budget = 60 * n;
      while ((int)sites.size() < n && budget > 0 && el() < secs) {
        struct M { int i, c, g; }; std::vector<M> mv;
        for (int i = 0; i < n; i++) if (!done[i]) for (int c = 0; c < 4; c++) if (c != path.back()[i]) { if (t[i] >= 0 && TYPE[c][path.back()[t[i]]] < 0) continue; int key = 4 * i + c; if (std::find(tried.back().begin(), tried.back().end(), key) != tried.back().end()) continue; Word x = path.back(); x[i] = (uint8_t)c; int q = gap(x); budget--; if (q > best) mv.push_back({i, c, q}); }
        if (mv.empty()) { if (sites.empty()) break; int i = sites.back(), c = path.back()[i]; done[i] = 0; sites.pop_back(); path.pop_back(); gaps.pop_back(); tried.pop_back(); tried.back().push_back(4 * i + c); continue; }
        M b = mv[0]; double bs = -1e9; for (auto &x : mv) { double s = x.g + 60 * U(); if (s > bs) bs = s, b = x; }
        Word x = path.back(); x[b.i] = (uint8_t)b.c; path.push_back(x); done[b.i] = 1; sites.push_back(b.i); gaps.push_back(b.g); tried.push_back({});
        if (tried.size() == 1 + sites.size()) {} budget += 2 * n;
        if ((int)sites.size() > 4 * n) break;
      }
      if ((int)sites.size() == n) { int lo = *std::min_element(gaps.begin(), gaps.end()); std::lock_guard<std::mutex> l(mu); if (lo > best) { best = lo; std::printf("WALK smallest gap %d\n", lo); for (size_t k = 0; k < path.size(); k++) std::printf("%s %d\n", str(path[k]).c_str(), gaps[k]); std::fflush(stdout); } }
    }
  };
  std::vector<std::thread> th; for (unsigned k = 0; k < cores(); k++) th.emplace_back(search_trial, k); for (auto &h : th) h.join();
}

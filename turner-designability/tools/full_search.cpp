// Searches in the Full Turner 2004 model.
//
//   full_search [-d0|-d2] prob   TARGET SECONDS SEED [PATTERN]        word with the largest P(T|w)
//   full_search [-d0|-d2] gap    TARGET SECONDS SEED [PATTERN]        word with the largest unique-MFE gap (then P)
//   full_search [-d0|-d2] outvote TARGET SECONDS SEED PMAX            unique MFE with the largest gap among words with P < PMAX
//   full_search [-d0|-d2] coreonly TARGET SECONDS SEED                unique optimum in the model of phase 1 with the largest gap among
//                                                                     words for which the target is not optimal in the full model
//   PATTERN: fixed letters, '.' = free.
// Build:  c++ -O3 -std=c++17 -pthread -o full_search full_search.cpp        Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include "turner2004.hpp"
#include <atomic>
#include <chrono>
#include <mutex>
#include <random>
#include <thread>
using namespace ft;

struct Score { double p; int gap; int energy; };
static Score score(const Model &m, const ExpTable &x, const Word &w, const std::vector<int> &t, bool needGap) {
  Score s{0, 0, evalSS(m, w, t)};
  s.p = x(s.energy) / Fold<Boltz>(m, w, Boltz{x, false}).total();
  if (needGap) { auto two = Fold<BestTwo>(m, w, BestTwo()).total(); s.gap = two.a == s.energy ? two.b - two.a : two.a - s.energy; }
  return s;
}

int main(int argc, char **argv) {
  int d = 2; std::vector<std::string> A; std::string self = argv[0];
  std::string par = (self.rfind('/') == std::string::npos ? std::string(".") : self.substr(0, self.rfind('/'))) + "/../data/vienna/rna_turner2004.par";
  for (int i = 1; i < argc; i++) { std::string s = argv[i]; if (s == "-d0") d = 0; else if (s == "-d2") d = 2; else if (s == "-P") par = argv[++i]; else A.push_back(s); }
  if (A.size() < 4) { std::fprintf(stderr, "see the header of full_search.cpp\n"); return 2; }
  Params P(par); Model m(P, d); ExpTable x;
  std::string mode = A[0]; auto t = parseSS(A[1]); double secs = std::atof(A[2].c_str()); unsigned seed = (unsigned)std::atoi(A[3].c_str());
  double pmax = mode == "outvote" ? std::atof(A[4].c_str()) : 0;
  std::string pat = mode != "outvote" && A.size() > 4 ? A[4] : std::string(t.size(), '.');
  int n = (int)t.size();
  auto coreGap = [&](const Word &w) {  // gap of the target in the model of phase 1, negative if it is not optimal
    std::vector<int> v(w.begin(), w.end()); t04::Model cm; auto r = t04::Zuker(cm, n).fold(v); int e = t04::evalLoops(cm, v, t);
    return e == r.e1 ? t04::second(r) - e : r.e1 - e;
  };
  auto value = [&](const Word &w, Score &s) {
    s = score(m, x, w, t, mode != "prob");
    if (mode == "prob") return s.p;
    if (mode == "gap") return s.gap + s.p;
    if (mode == "coreonly") return coreGap(w) - (s.gap > 0 ? 100. + s.gap : 0.) - 20 * s.p;
    // outvote: reward the gap, punish probability above pmax
    return s.gap <= 0 ? (double)s.gap : s.gap - 400 * std::max(0., std::log(s.p / pmax));
  };
  std::mutex mu; double best = -1e9; Word bw; Score bs{0, 0, 0};
  auto t0 = std::chrono::steady_clock::now();
  auto elapsed = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); };
  auto run_part = [&](unsigned id) {
    std::mt19937 g(seed * 1000 + id);
    auto U = [&] { return g() / 4294967296.; };
    while (elapsed() < secs) {
      Word w(n);
      auto setSite = [&](int i) {
        if (t[i] < 0) { if (pat[i] == '.') w[i] = (uint8_t)(g() % 4); else w[i] = parseWord(std::string(1, pat[i]))[0]; return; }
        int a = std::min(i, t[i]), b = std::max(i, t[i]);
        for (;;) { int k = (int)(U() < .75 ? g() % 2 : g() % 6); w[a] = (uint8_t)TX[k]; w[b] = (uint8_t)TY[k];
          if ((pat[a] == '.' || LET[w[a]] == pat[a]) && (pat[b] == '.' || LET[w[b]] == pat[b])) break; }
      };
      for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) setSite(i);
      Score s; double v = value(w, s);
      double T = mode == "prob" ? .05 : 40; int stale = 0;
      while (stale < 60 * n && elapsed() < secs) {
        Word o = w; int k = 1 + (int)(g() % 2);
        while (k--) setSite((int)(g() % n));
        if (o == w) continue;
        Score s2; double v2 = value(w, s2);
        if (v2 >= v || U() < std::exp((v2 - v) / T)) { if (v2 > v + 1e-9) stale = 0; v = v2; s = s2; } else w = o;
        stale++; T = std::max(T * .999, 1e-4);
        bool ok = mode == "prob" || (mode == "coreonly" && s.gap <= 0) || (s.gap > 0 && mode != "coreonly" && (mode == "gap" || s.p < pmax));
        if (ok && v > best) { std::lock_guard<std::mutex> l(mu); if (v > best + 1e-9) { best = v; bw = w; bs = s; } }
      }
    }
  };
  std::vector<std::thread> th; unsigned c = std::max(1u, std::thread::hardware_concurrency() - 2);
  for (unsigned k = 0; k < c; k++) th.emplace_back(run_part, k);
  for (auto &h : th) h.join();
  if (bw.empty()) { std::printf("%s none\n", A[1].c_str()); return 1; }
  bs = score(m, x, bw, t, true);
  std::printf("%s\n%s  E %d  gap %d  P %.6f\n", A[1].c_str(), str(bw).c_str(), bs.energy, bs.gap, bs.p);
  if (mode == "coreonly") std::printf("  gap in the model of phase 1: %d\n", coreGap(bw));
}

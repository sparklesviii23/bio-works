// Which undesignable targets are frustrated?  For every structure of length N that is not in the list of designable
// structures (output of full_scan), search for a word on which the structure is strictly better than all structures
// obtained from it by deleting pairs.
//
//   full_parts [-d0|-d2] N FILE SECONDS_PER_TARGET      random search
//   full_parts [-d0|-d2] N FILE exact                   all words for every target (feasible up to N = 13)
// Build:  c++ -O3 -std=c++17 -pthread -o full_parts full_parts.cpp        Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include "turner2004.hpp"
#include <atomic>
#include <chrono>
#include <mutex>
#include <random>
#include <set>
#include <thread>
using namespace ft;
int main(int argc, char **argv) {
  int d = 2; std::vector<std::string> A; std::string self = argv[0];
  std::string dir = self.rfind('/') == std::string::npos ? "." : self.substr(0, self.rfind('/'));
  for (int i = 1; i < argc; i++) { std::string s = argv[i]; if (s == "-d0") d = 0; else if (s == "-d2") d = 2; else A.push_back(s); }
  int n = std::atoi(A[0].c_str()); bool exact = A[2] == "exact"; double secs = std::atof(A[2].c_str());
  Params P(dir + "/../data/vienna/rna_turner2004.par"); Model m(P, d);
  std::set<std::string> good; std::ifstream in(A[1]); for (std::string l; std::getline(in, l);) good.insert(l.substr(0, (size_t)n));
  std::vector<std::string> all, todo; t04::allStructures(n, 3, all); for (auto &s : all) if (!good.count(s)) todo.push_back(s);
  std::atomic<size_t> next{0}; std::mutex mu; std::vector<std::string> out; std::atomic<int> neg{0};
  auto work = [&](unsigned id) {
    std::mt19937 g(id + 1);
    for (size_t q; (q = next++) < todo.size();) {
      auto t = parseSS(todo[q]); std::vector<int> op; for (int i = 0; i < n; i++) if (t[i] > i) op.push_back(i);
      int k = (int)op.size(); if (k > 12) continue;
      std::vector<std::vector<int>> parts;
      for (int s = 0; s + 1 < 1 << k; s++) { auto p = t; for (int b = 0; b < k; b++) if (!(s >> b & 1)) { p[t[op[b]]] = -1; p[op[b]] = -1; } parts.push_back(p); }
      auto value = [&](const Word &w, int &e) { e = evalSS(m, w, t); int v = INF; for (auto &p : parts) v = std::min(v, evalSS(m, w, p) - e); return v; };
      auto t0 = std::chrono::steady_clock::now(); int best = -INF, be = INF; Word bw;
      if (exact) {  // counter over all letters of unpaired sites (base 4) and types of pairs (base 6)
        std::vector<int> v; for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) v.push_back(i);
        std::vector<int> c(v.size(), 0); Word w(n);
        auto set = [&](size_t x) { int i = v[x]; if (t[i] < 0) w[i] = (uint8_t)c[x]; else { w[i] = (uint8_t)TX[c[x]]; w[t[i]] = (uint8_t)TY[c[x]]; } };
        for (size_t x = 0; x < v.size(); x++) set(x);
        for (;;) {
          int e = evalSS(m, w, t); be = std::min(be, e);
          if (e < 0) { int mn = INF; for (auto &p : parts) { mn = std::min(mn, evalSS(m, w, p) - e); if (mn <= best) break; } if (mn > best) { best = mn; bw = w; } }
          size_t x = 0; while (x < v.size() && ++c[x] == (t[v[x]] < 0 ? 4 : 6)) { c[x] = 0; set(x); x++; }
          if (x == v.size()) break;
          set(x);
        }
      }
      // value of k = 0 parts (open chain only) is E(T) < 0
      while (!exact && best <= 0 && std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count() < secs) {
        Word w(n); auto set = [&](int i) { if (t[i] < 0) w[i] = (uint8_t)(g() % 4); else { int c = (int)(g() % 6), a = std::min(i, t[i]), b = std::max(i, t[i]); w[a] = (uint8_t)TX[c]; w[b] = (uint8_t)TY[c]; } };
        for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) set(i);
        int e, v = value(w, e); double T = 60;
        for (int it = 0; it < 40 * n && best <= 0; it++) {
          Word o = w; set((int)(g() % n)); int e2, v2 = value(w, e2);
          if (v2 >= v || g() / 4294967296. < std::exp((v2 - v) / T)) { v = v2; e = e2; } else w = o;
          T = std::max(1., T * .99); be = std::min(be, e);
          if (v > best) { best = v; bw = w; }
        }
      }
      if (be < 0) neg++;
      if (best > 0) { std::lock_guard<std::mutex> l(mu); out.push_back(todo[q] + " word=" + str(bw) + " margin=" + std::to_string(best) + " E=" + std::to_string(evalSS(m, bw, t))); }
    }
  };
  std::vector<std::thread> th; unsigned T = std::max(1u, std::thread::hardware_concurrency() - 2);
  for (unsigned i = 0; i < T; i++) th.emplace_back(work, i);
  for (auto &h : th) h.join();
  std::sort(out.begin(), out.end());
  std::printf("n=%d structures=%zu designable=%zu undesignable=%zu, of these with a word of negative energy: %d, frustrated: %zu (%s)\n", n, all.size(), good.size(), todo.size(), neg.load(), out.size(), exact ? "all words" : "random search");
  for (auto &s : out) std::printf("  %s\n", s.c_str());
}

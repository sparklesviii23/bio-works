// Local search over words in which every pair of every target is legal (pair-aware mutation with repair).
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include "loops_dp.hpp"
#include "turner_lean.hpp"
#include <random>

struct Designer {
  std::vector<std::vector<int>> pt; int n; std::mt19937 rng;
  std::vector<int> fixedA;  // sites that must stay A
  std::vector<std::pair<int, int>> fixedL;  // (site, letter) that must not change
  Designer(const std::vector<std::string> &T, unsigned seed) : n((int)T[0].size()), rng(seed) { for (auto &t : T) pt.push_back(ldp::pairTable(t)); }
  bool legal(const std::vector<uint8_t> &w) const {
    for (auto &p : pt) for (int i = 0; i < n; i++) if (p[i] > i && !tl::legal(w[i], w[p[i]])) return false;
    for (int k : fixedA) if (w[k] != 0) return false;
    for (auto &f : fixedL) if (w[f.first] != f.second) return false;
    return true;
  }
  int comp(int x) { static const int C[4][2] = {{3, 3}, {2, 2}, {1, 3}, {0, 2}}; return C[x][rng() % 2]; }
  bool repair(std::vector<uint8_t> &w, int s) {
    std::vector<int> q{s}; int steps = 0;
    while (!q.empty() && steps++ < 4 * n) {
      int i = q.back(); q.pop_back();
      for (auto &p : pt) if (p[i] >= 0 && !tl::legal(w[i], w[p[i]])) { w[p[i]] = (uint8_t)comp(w[i]); q.push_back(p[i]); }
    }
    return legal(w);
  }
  std::vector<uint8_t> random() {
    for (;;) {
      std::vector<uint8_t> w(n); for (auto &c : w) c = (uint8_t)(rng() % 4);
      for (int k : fixedA) w[k] = 0;
      for (auto &f : fixedL) w[f.first] = (uint8_t)f.second;
      bool ok = true; for (int i = 0; i < n && ok; i++) ok = repair(w, i);
      if (ok && legal(w)) return w;
    }
  }
  bool mutate(std::vector<uint8_t> &w) {
    auto old = w; int i = (int)(rng() % (unsigned)n); w[i] = (uint8_t)(rng() % 4);
    for (auto &f : fixedL) w[f.first] = (uint8_t)f.second;
    if (repair(w, i)) return true;
    w = old; return false;
  }
};


// Label vectors found by rule_search (written by gen_rule_lists.py); for a = G exchange C and G.   Author: Pomirleanu Vlad-Andrei
#pragma once
#include "label_rule.hpp"
#include <string>
namespace rule {
inline const std::vector<std::string> &list(bool t0, bool ext, int d) {
  static const std::vector<std::string> none, T[2][2][6] = {
   {
    {{}, {"GC"}, {"GGGC"}, {"GGGCCC", "GGGCCG"}, {"CGGGGCCC", "CCGGGCCA", "CGGGGCCA", "CAGGGCCC", "CAGGGCCG", "GGGCCACC", "GGGCCACG", "GGGAGCCC", "GGGAGCCG", "CCGCGCUG", "CGGCGCUG", "GGGGCCGC", "GGGGCGGC", "CCGGGCGC", "CGGGGCGC", "GGGCGCCC", "GGGCGCCG"}, {}},
    {{}, {"CC"}, {"CGCC"}, {"GCCGCC"}, {"GGGCCGCC"}, {"CGGGGCCCCA", "CGGGGCCACC", "CGGGGCCCCC", "GGGCCACGCC", "GGGCCGCGCC", "CAGGGCCGCC", "GGCACGGCCC", "GGCGCGGCCC", "GGGGGCCGCC"}},
   },
   {
    {{}, {"GG"}, {"GGCC", "GGGA", "GGUG", "GAGG", "UGCG", "CCAG", "AGGG"}, {"GGGACC", "CCGGGA", "GAGCGG", "CCAGUG", "CAGAGG", "AGUGCC", "CGCAGG", "CGGCGG", "CCGGUG", "GGUGCA", "GGGACA", "AGGGUG", "CCGAGG", "GAGGUG", "GCGGCA", "GGGCCG", "GAGGCA", "GGGCCC", "GGGACG", "CCAGGG", "CGGAGG"}, {}, {}},
    {{}, {"CC"}, {"GGCC"}, {"GGCCCA", "GGCCCG"}, {"GGGACCCA", "GGGACCCG", "GGGCGACC", "GGGCCGCC", "GGACCCCA", "GGACCCCG", "CCCGAGCA", "CCGGGCCG", "GGCCCUCA", "GGCCCACG"}, {}},
   },
  };
  return d < 6 ? T[t0][ext][d] : none;
}
inline bool pick(bool t0, const State &s, const std::vector<bool> &K, const std::vector<bool> &g, std::vector<Lab> &L) {
  for (auto &x : list(t0, s.a == NONE, (int)K.size())) {
    L.clear();
    for (size_t i = 0; i < x.size(); i += 2) {
      auto f = [&](char c) { int y = (int)std::string("ACGU").find(c); return s.a == G && strong(y) ? comp(y) : y; };
      L.push_back({f(x[i]), f(x[i + 1])});
    }
    if (check(t0, s, K, g, L)) return true;
  }
  return false;
}
}  // namespace rule

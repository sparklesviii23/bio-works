// Independent data for the comparison with the verified Lean programs.
//   enum_dump PAR brute SEED PER_N   words n = 8..16, density of states by enumeration of all structures
//   enum_dump PAR ref FILE           for every word in FILE: partition function (quartic reference program), no loop bound and bound 30
#include "../../turner-designability/tools/full_turner.hpp"
#include <functional>
#include <random>
using namespace ft;
int main(int argc, char **argv) {
  if (argc < 4) return 2;
  Params P(argv[1]); ExpTable X; std::string mode = argv[2];
  if (mode == "brute") {
    std::mt19937_64 r(std::atoi(argv[3])); int per = std::atoi(argv[4]); Model m(P);
    for (int n = 8; n <= 16; n++) for (int t = 0; t < per; t++) {
      Word w(n);
      for (auto &c : w) c = t % 2 ? (r() % 5 ? 1 + r() % 2 : 3 * (r() % 2)) : r() % 4;
      std::map<int, long> dos; std::vector<int> p(n, -1);
      std::function<void(std::vector<std::pair<int, int>>)> go = [&](std::vector<std::pair<int, int>> todo) {
        while (!todo.empty() && todo.back().first >= todo.back().second) todo.pop_back();
        if (todo.empty()) { dos[evalSS(m, w, p)]++; return; }
        auto [a, b] = todo.back(); todo.pop_back();
        auto u = todo; u.push_back({a + 1, b}); go(u);
        for (int c = a + 4; c < b; c++) if (TYPE[w[a]][w[c]] >= 0) { p[a] = c; p[c] = a; auto v = todo; v.push_back({c + 1, b}); v.push_back({a + 1, c}); go(v); p[a] = p[c] = -1; }
      };
      go({{0, n}});
      std::printf("%s", str(w).c_str());
      for (auto &x : dos) std::printf(" %d:%ld", x.first, x.second);
      std::puts("");
    }
  } else {
    std::ifstream in(argv[3]); std::string s;
    while (in >> s) { Word w = parseWord(s); std::printf("%s", s.c_str());
      for (int B : {INT_MAX, 30}) { Model m(P, 2, B); std::printf(" %.17g %d", Fold<Boltz>(m, w, Boltz{X}).total(), Fold<BestTwo>(m, w, BestTwo()).total().a); }
      std::puts(""); }
  }
}

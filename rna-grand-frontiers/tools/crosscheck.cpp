// Random structures with their energies for the comparison of the Lean definitions with this engine.
//
//   crosscheck enthalpy COUNT SEED      word, structure, dG37, dH
//   crosscheck dimer    COUNT SEED      word, structure on two copies of it, energy
// Build:  c++ -O3 -std=c++17 -pthread -I../../turner-designability/tools -o crosscheck crosscheck.cpp       Author: Pomirleanu Vlad-Andrei
#include "frontier.hpp"
using namespace fr;
int main(int argc, char **argv) {
  if (argc < 4) return 2;
  std::string par = parFile(argv[0]), mode = argv[1]; Params G(par), H = enthalpies(par, G); Mix g(G, H), h(G, H, 1, 0); Model m(G); int init = duplexInit(par), count = std::atoi(argv[2]); std::mt19937 r((unsigned)std::atoi(argv[3]));
  std::vector<std::string> sp; for (auto &x : G.special) sp.push_back(x.first);
  auto word = [&](int n) { Word w(n); bool gc = r() % 2; for (auto &c : w) c = (uint8_t)(gc && r() % 3 ? 1 + r() % 2 : r() % 4); if (n > 12 && r() % 2) { Word s = parseWord(sp[r() % sp.size()]); int p = (int)(r() % (n - s.size())); std::copy(s.begin(), s.end(), w.begin() + p); } return w; };
  std::map<std::string, int> kinds;
  for (int c = 0; c < count;) {
    bool two = mode == "dimer"; int n = two ? 5 + (int)(r() % 26) : 12 + (int)(r() % 70); Word w = word(n); Dimer d(m, w, init); int N = two ? 2 * n : n; PT p(N, -1); int dense = 1 + (int)(r() % 5);
    std::function<void(int, int)> go = [&](int a, int b) {
      while (a < b) {
        PT o; for (int j = a + 1; j < b; j++) if (two ? d.can(a, j) : Model::can(w, a, j)) o.push_back(j);
        if (o.empty() || (int)(r() % 10) < dense) { a++; continue; }
        int j = r() % 2 ? o.back() : o[r() % o.size()]; p[a] = j; p[j] = a; go(a + 1, j); a = j + 1;
      }
    };
    go(0, N); int pairs = 0; bool inter = false; for (int i = 0; i < N; i++) if (p[i] > i) pairs++, inter |= two && d.spans(i, p[i]); if (pairs < 2 || (two && !inter && r() % 8)) continue; c++;
    for (int i = 0; i < N; i++) if (p[i] > i) { int b = 0, u = 0; bool nick = two && d.spans(i, p[i]); for (int k = i + 1; k < p[i];) if (p[k] > k) { b++; if (two && d.spans(k, p[k])) nick = false; k = p[k] + 1; } else u++, k++; kinds[nick ? "nick loop" : b == 0 ? "hairpin" : b > 1 ? "multiloop" : u ? "bulge or internal loop" : "stack"]++; }
    if (two) std::printf("%s %s %d\n", str(w).c_str(), db(p).c_str(), d.energy(p)); else std::printf("%s %s %d %d\n", str(w).c_str(), db(p).c_str(), eval(g, w, p), eval(h, w, p));
  }
  for (auto &k : kinds) std::fprintf(stderr, "%s: %d\n", k.first.c_str(), k.second);
}

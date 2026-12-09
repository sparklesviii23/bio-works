// Gaps of the words  A^x G^p A^k C^q A^m C^p A^l G^q A^y  for the H-type target that pairs G^p with C^p and C^q with G^q.
//   pk_family P Q LMAX        table over k, m, l, x, y, sorted by gap
//   pk_family line Q k m l x y PMAX     one line for every p
// Build:  c++ -O3 -std=c++17 -o pk_family pk_family.cpp        Author: Pomirleanu Vlad-Andrei
#include "pk.hpp"
using namespace pk;
static std::string R(int n, char c) { return std::string((size_t)n, c); }
int main(int argc, char **argv) {
  Params P(par(argv[0])); Model m(P); ExpTable x;
  auto one = [&](int p, int q, int k, int M, int l, int a, int b, int &E, double &pr, std::string &second) { Word w = parseWord(R(a, 'A') + R(p, 'G') + R(k, 'A') + R(q, 'C') + R(M, 'A') + R(p, 'C') + R(l, 'A') + R(q, 'G') + R(b, 'A')); auto t = parsePK(R(a, '.') + R(p, '(') + R(k, '.') + R(q, '[') + R(M, '.') + R(p, ')') + R(l, '.') + R(q, ']') + R(b, '.'));
    if (!compat(w, t) || !energy(m, w, t, E)) return -INF; auto two = PKFold<BestTwo>(m, w, BestTwo()).total(); pr = x(E) / PKFold<Boltz>(m, w, Boltz{x, false}).total(); int g = two.a == E ? two.b - two.a : two.a - E; PKSubopt s(m, w); s.run(g > 0 ? g : 0, 50); for (auto &o : s.out) if (o.second != t) { second = show(o.second); break; } return g; };
  if (std::string(argv[1]) == "line") { int q = std::atoi(argv[2]); for (int p = 1; p <= std::atoi(argv[8]); p++) { int E; double pr; std::string s; int g = one(p, q, std::atoi(argv[3]), std::atoi(argv[4]), std::atoi(argv[5]), std::atoi(argv[6]), std::atoi(argv[7]), E, pr, s); std::printf("p %d q %d  E %d  gap %d  P %.4f  %s\n", p, q, E, g, pr, s.c_str()); } return 0; }
  int p = std::atoi(argv[1]), q = std::atoi(argv[2]), L = std::atoi(argv[3]); std::vector<std::tuple<int, std::string>> T;
  for (int a = 0; a < 2; a++) for (int b = 0; b < 2; b++) for (int k = 0; k <= L; k++) for (int M = 0; M <= L; M++) for (int l = 0; l <= L; l++) { int E; double pr; std::string s; int g = one(p, q, k, M, l, a, b, E, pr, s); char buf[300]; std::snprintf(buf, 300, "k %d m %d l %d x %d y %d  E %d P %.4f  %s", k, M, l, a, b, E, pr, s.c_str()); T.push_back({g, buf}); }
  std::sort(T.rbegin(), T.rend()); for (size_t i = 0; i < 12 && i < T.size(); i++) std::printf("gap %d  %s\n", std::get<0>(T[i]), std::get<1>(T[i]).c_str());
}

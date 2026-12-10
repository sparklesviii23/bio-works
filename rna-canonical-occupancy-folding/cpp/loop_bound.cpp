// Influence of the bound on interior loops: 1/P of helices with 60, 150, 300 pairs for the bounds 30, 60, 120.
//   loop_bound PAR STRANDFILE
#include "occupancy.hpp"
using namespace occ;
int main(int, char **v) {
  Params P(v[1]); Model m(P); ExpTable X; std::ifstream in(v[2]); std::string s; in >> s;
  for (int p : {60, 150, 300}) {
    std::string a = s.substr(0, p), r; for (int i = p - 1; i >= 0; i--) r += a[i] == 'G' ? 'C' : 'G';
    Word w = parseWord("A" + a + "GAAA" + r + "A"); auto t = parseSS("." + std::string(p, '(') + "...." + std::string(p, ')') + ".");
    std::printf("p = %d: 1/P with loop bound 30: %.12f, 60: %.12f, 120: %.12f\n", p, shifted(m, w, t, X, 30), shifted(m, w, t, X, 60), shifted(m, w, t, X, 120));
  }
}

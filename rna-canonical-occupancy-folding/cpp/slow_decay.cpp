// Search for helices whose occupancy decays most slowly with the number of pairs.
//   slow_decay PAR search SEED STEPS LEN     hill climbing on a strand of LEN letters (cost: ln(1/P) of the helix)
//   slow_decay PAR eval FILE p1 p2 ...       strand from FILE (first p letters), hairpin loop GAAA, tail A
#include "occupancy.hpp"
#include <random>
using namespace occ;
static std::string rc(const std::string &s) { std::string r; for (int i = (int)s.size() - 1; i >= 0; i--) r += s[i] == 'G' ? 'C' : s[i] == 'C' ? 'G' : s[i] == 'A' ? 'U' : 'A'; return r; }
int main(int c, char **v) {
  Params P(v[1]); Model m(P); ExpTable X; std::string mode = v[2];
  auto cost = [&](const std::string &s) { std::string w = "A" + s + "GAAA" + rc(s) + "A", t = "." + std::string(s.size(), '(') + "...." + std::string(s.size(), ')') + "."; return std::log(shifted(m, parseWord(w), parseSS(t), X)); };
  if (mode == "search") {
    std::mt19937_64 r(std::atoi(v[3])); int N = std::atoi(v[4]), L = std::atoi(v[5]);
    std::string s; for (int i = 0; i < L; i++) s += r() % 2 ? 'G' : 'C';
    double b = cost(s);
    for (int k = 0; k < N; k++) { std::string t = s; int q = 1 + r() % 3; while (q--) t[r() % L] = r() % 12 ? "GC"[r() % 2] : "ACGU"[r() % 4]; double e = cost(t); if (e <= b) b = e, s = t; }
    std::printf("%s %.6e\n", s.c_str(), b);
  } else {
    std::ifstream in(v[3]); std::string s; in >> s;
    for (int i = 4; i < c; i++) { int p = std::atoi(v[i]); if (p > (int)s.size()) break; double e = cost(s.substr(0, p)); std::printf("p = %5d  n = %5d  ln(1/P) = %.6e  P = %.6f\n", p, 2 * p + 6, e, std::exp(-e)); std::fflush(stdout); }
  }
}

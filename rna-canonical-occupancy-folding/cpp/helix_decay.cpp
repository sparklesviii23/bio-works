// Decay of P with the number of pairs for long helices.
#include "occupancy.hpp"
#include <random>
using namespace occ;
static std::string rc(const std::string &s) { std::string r; for (int i = (int)s.size() - 1; i >= 0; i--) r += s[i] == 'G' ? 'C' : s[i] == 'C' ? 'G' : s[i] == 'A' ? 'U' : 'A'; return r; }
int main(int, char **v) {
  Params P(v[1]); Model m(P); ExpTable X;
  auto run = [&](const char *name, const std::string &s, const std::string &loop, const std::string &tail) {
    std::string w = s + loop + rc(s) + tail, t = std::string(s.size(), '(') + std::string(loop.size(), '.') + std::string(s.size(), ')') + std::string(tail.size(), '.');
    double z = shifted(m, parseWord(w), parseSS(t), X); std::printf("%-12s p=%4zu n=%5zu  1/P-1 = %.6e  P = %.6f\n", name, s.size(), w.size(), z - 1, 1 / z); std::fflush(stdout); return std::log(z);
  };
  for (int p : {10, 20, 60, 125, 250, 500}) run("G^p A^8", std::string(p, 'G'), "AAAAAAAA", "A");
  std::mt19937_64 r(5);
  for (const char *u : {"GC", "GGC", "GGCC", "GCC", "GGGC", "GGCGCC"}) { double a = 0, b = 0; for (int p : {60, 120}) { std::string s; while ((int)s.size() < p) s += u; s.resize(p); (p == 60 ? a : b) = run(u, s, "GAAA", "A"); } std::printf("   rate per pair %.3e\n", (b - a) / 60); }
  for (int t = 0; t < 4; t++) { double a = 0, b = 0; std::string s; for (int i = 0; i < 240; i++) s += r() % 2 ? 'G' : 'C'; a = run("random GC", s.substr(0, 120), "GAAA", "A"); b = run("random GC", s, "GAAA", "A"); std::printf("   rate per pair %.3e\n", (b - a) / 120); }
}

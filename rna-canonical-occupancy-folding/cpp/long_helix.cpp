// Exact occupancy (double precision) of very long helices with little memory: only the table M1 is kept completely.
//   long_helix PAR STRANDFILE p     word A s GAAA s' A with the first p letters of the strand
// Same recurrence as occupancy.hpp, exterior loop on suffixes.  Interior loops with more than 30 unpaired sites are left out; this can only
// increase the printed probability, by a factor far below the printed digits (loop_bound.cpp: no change in 12 digits for up to 300 pairs).
#include "occupancy.hpp"
#include <chrono>
using namespace occ;
static std::string rc(const std::string &s) { std::string r; for (int i = (int)s.size() - 1; i >= 0; i--) r += s[i] == 'G' ? 'C' : s[i] == 'C' ? 'G' : s[i] == 'A' ? 'U' : 'A'; return r; }
int main(int, char **v) {
  Params P(v[1]); Model m(P); ExpTable X; std::ifstream in(v[2]); std::string s; in >> s; int p = std::atoi(v[3]); s = s.substr(0, p);
  std::string ws = "A" + s + "GAAA" + rc(s) + "A", ts = "." + std::string(p, '(') + "...." + std::string(p, ')') + ".";
  Word w = parseWord(ws); auto t = parseSS(ts); const int n = (int)w.size(), S = n + 2, B = 30, R = B + 3;
  const double f = std::exp(evalSS(m, w, t) / RT / n); std::vector<double> F(B + 40, 1); for (size_t i = 1; i < F.size(); i++) F[i] = F[i - 1] * f;
  std::vector<double> V((size_t)R * S, 0), M1((size_t)S * S, 0), M0(S, 0), Mp(S, 0), Mc(S, 0), Q(S, 0);
  auto row = [&](int i) { return &V[(size_t)(i % R) * S]; };
  // powers of f for hairpin loops
  std::vector<double> H(n + 2, 1); for (int i = 1; i <= n + 1; i++) H[i] = H[i - 1] * f;
  Q[n] = 1; auto t0 = std::chrono::steady_clock::now();
  for (int i = n - 1; i >= 0; i--) {
    double *vi = row(i); std::fill(vi, vi + S, 0.);
    for (int j = i + 4; j < n; j++) if (TYPE[w[i]][w[j]] >= 0) {
      double x = X(m.hairpin(w, i, j)) * H[j - i + 1];
      for (int a = 0; a <= B && i + 1 + a < j - 4; a++) { const double *vk = row(i + 1 + a); for (int b = 0; a + b <= B && i + 1 + a < j - 1 - b - 3; b++) { double q = vk[j - 1 - b]; if (q != 0) x += X(m.interior(w, i, j, i + 1 + a, j - 1 - b)) * F[a + b + 2] * q; } }
      double y = 0; const double *p1 = &M1[(size_t)j * S], *pm = Mp.data(); for (int k = i + 2; k < j; k++) y += pm[k] * p1[k];
      vi[j] = x + X(m.mlClose(w, i, j)) * F[2] * y;
    }
    for (int e = i + 2; e <= n; e++) M1[(size_t)e * S + i] = (i > 0 && e < n && vi[e - 1] != 0 ? X(m.mlBranch(w, i, e - 1)) * vi[e - 1] : 0) + F[1] * (e - 1 >= i ? M1[(size_t)(e - 1) * S + i] : 0);
    for (int e = n; e > i; e--) M0[e] = M1[(size_t)e * S + i] + F[1] * M0[e];
    std::fill(Mc.begin(), Mc.end(), 0.);
    for (int e = i + 1; e <= n; e++) { double y = M0[e]; const double *p1 = &M1[(size_t)e * S], *pm = Mc.data(); for (int k = i + 1; k < e; k++) y += pm[k] * p1[k]; Mc[e] = y; }
    std::swap(Mp, Mc);
    double x = F[1] * Q[i + 1]; for (int j = i + 4; j < n; j++) if (vi[j] != 0) x += X(m.ext(w, i, j)) * vi[j] * Q[j + 1]; Q[i] = x;
  }
  double sec = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
  std::printf("p = %d  n = %d  1/P = %.9f  P = %.6f  (%.0f s)\n", p, n, Q[0], 1 / Q[0], sec);
}

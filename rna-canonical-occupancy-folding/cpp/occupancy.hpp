// P(T | w) for long words: cubic recurrence (loop bound B) with a constant factor for every site, so that no number overflows.
// All weights are relative to the target: the result is Z / e^(-E(T)/RT) = 1 / P.
#pragma once
#include "../../turner-designability/tools/full_turner.hpp"
namespace occ {
using namespace ft;
inline double shifted(const Model &m, const Word &w, const std::vector<int> &t, const ExpTable &X, int B = 30) {
  const int n = (int)w.size(), S = n + 2; const Params &P = m.P;
  const double f = std::exp(evalSS(m, w, t) / RT / n);  // per site; f^n = e^(E(T)/RT)
  std::vector<double> F(n + 2, 1); for (int i = 1; i <= n + 1; i++) F[i] = F[i - 1] * f;
  std::vector<double> V((size_t)S * S, 0), M1((size_t)S * S, 0), M0((size_t)S, 0), M((size_t)S * S, 0);
  // M1 is stored by columns for the sum over k
  auto v = [&](int i, int j) -> double & { return V[(size_t)i * S + j]; };
  auto m1 = [&](int i, int e) -> double & { return M1[(size_t)e * S + i]; };
  auto mm = [&](int i, int e) -> double & { return M[(size_t)i * S + e]; };
  auto can = [&](int i, int j) { return j - i > 3 && TYPE[w[i]][w[j]] >= 0; };
  for (int i = n - 1; i >= 0; i--) {
    for (int j = i + 4; j < n; j++) if (can(i, j)) {
      double x = X(m.hairpin(w, i, j)) * F[j - i + 1];
      for (int a = 0; a <= B && i + 1 + a < j - 4; a++) for (int b = 0; a + b <= B && i + 1 + a < j - 1 - b - 3; b++) {
        int k = i + 1 + a, l = j - 1 - b; double q = v(k, l); if (q != 0) x += X(m.interior(w, i, j, k, l)) * F[a + b + 2] * q;
      }
      double y = 0; const double *pm = &mm(i + 1, 0), *p1 = &M1[(size_t)j * S];
      for (int k = i + 2; k < j; k++) y += pm[k] * p1[k];
      v(i, j) = x + X(m.mlClose(w, i, j)) * F[2] * y;
    }
    for (int e = i + 2; e <= n; e++) m1(i, e) = (i > 0 && e < n && v(i, e - 1) != 0 ? X(m.mlBranch(w, i, e - 1)) * v(i, e - 1) : 0) + F[1] * m1(i, e - 1);
    for (int e = n; e > i; e--) M0[e] = m1(i, e) + F[1] * M0[e];
    double *pm = &mm(i, 0);
    for (int e = i + 1; e <= n; e++) { double y = M0[e]; const double *p1 = &M1[(size_t)e * S]; for (int k = i + 1; k < e; k++) y += pm[k] * p1[k]; pm[e] = y; }
  }
  (void)P;
  std::vector<double> W(n + 1, 0); W[0] = 1;
  for (int e = 0; e < n; e++) { double x = W[e] * F[1]; for (int i = 0; i < e; i++) if (v(i, e) != 0) x += W[i] * X(m.ext(w, i, e)) * v(i, e); W[e + 1] = x; }
  return W[n];
}
}  // namespace occ

// fast.hpp against full_turner.hpp (cap 30): MFE, second energy, partition function, traceback energy; the energy shift of the partition function
// must not change ln Z, and at low temperature (-rt ln Z) must lie just below the MFE also where the sum without shift overflows.
// Author: Pomirleanu Vlad-Andrei
#include "fast.hpp"
#include <chrono>
int main() {
  ft::Params P("../data/vienna/rna_turner2004.par"); ft::Model m(P, 2, 30); ft::ExpTable x; fast::Folder f(m); std::mt19937 g(7); int bad = 0; long N = 0; double tf = 0, tp = 0, ts = 0; using C = std::chrono::steady_clock;
  if (P.mlBase) { std::puts("mlBase must be 0"); return 1; }
  auto sec = [](C::time_point a) { return std::chrono::duration<double>(C::now() - a).count(); };
  for (int n : {10, 15, 20, 30, 45, 60, 90, 140, 200, 300}) for (int r = 0; r < (n < 100 ? 300 : 12); r++, N++) {
    ft::Word w(n); int bias = r % 3; for (auto &c : w) c = bias == 0 ? g() % 4 : bias == 1 ? 1 + g() % 2 : (g() % 3 ? 0 : g() % 4);
    fast::Shape s(n); auto t0 = C::now(); auto a = f.fold(w, s); tf += n == 300 ? sec(t0) : 0; auto p = f.trace(g); t0 = C::now(); f.setScale(1); double z = f.partition(w, s, x); tp += n == 300 ? sec(t0) : 0;
    t0 = C::now(); auto b = ft::Fold<ft::BestTwo>(m, w, ft::BestTwo()).total(); ts += n == 300 ? sec(t0) : 0; double y = ft::Fold<ft::Boltz>(m, w, ft::Boltz{x, false}).total();
    if (a.a != b.a || a.b != b.b || std::abs(z / y - 1) > 1e-9 || std::abs(f.lnPartition(w, s, x, ft::RT, a.a) - std::log(y)) > 1e-8 || std::abs(f.lnPartition(w, s, x, ft::RT, a.a / 2) - std::log(y)) > 1e-8 || ft::evalSS(m, w, p) != a.a) { if (bad++ < 5) std::printf("MISMATCH n=%d %s %d %d | %d %d  z %g %g tr %d\n", n, ft::str(w).c_str(), a.a, a.b, b.a, b.b, z, y, ft::evalSS(m, w, p)); }
  }
  std::printf("%ld words, %d mismatches; n=300: fast fold %.2f ms, fast pf %.2f ms, reference fold %.1f ms\n", N, bad, tf / 12 * 1e3, tp / 12 * 1e3, ts / 12 * 1e3);
  int cold = 0, over = 0, K = 0; double low = 0;   // long hairpins rich in G and C, far below -100 kcal/mol, rt = 12 dcal/mol
  { const double rt = 12; ft::ExpTable y(rt); fast::Folder h(m, rt); for (int r = 0; r < 20; r++, K++) { int n = 400; ft::Word w(n); for (int i = 0; i < n / 2; i++) { int c = g() % 8 ? g() % 2 : g() % 6; w[i] = ft::TX[c]; w[n - 1 - i] = ft::TY[c]; } for (int i = 198; i < 202; i++) w[i] = 0;
      fast::Shape s(n); auto a = h.fold(w, s); double u = -rt * h.lnPartition(w, s, y, rt, a.a), v = -rt * h.lnPartition(w, s, y, rt, (int)(a.a * .95)); low = std::min(low, a.a / 100.); over += !std::isfinite(h.lnPartition(w, s, y, rt, 0)); cold += !(std::abs(u - v) < 1e-5 && u <= a.a + 1e-6 && u > a.a - 400); } }
  std::printf("cold partition function: %d words down to %.1f kcal/mol, %d mismatches; without shift %d overflow\n", K, low, cold, over);
  return bad + cold != 0;
}

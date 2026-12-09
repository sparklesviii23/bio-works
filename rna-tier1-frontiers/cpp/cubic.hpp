// Prototype of the recurrence that is verified in Lean (formal/Tier1/Core.lean): cubic time, interior loops of every size.
// Table names, index conventions and case distinctions are those of the Lean code.
// Energies: read-only reference engine ../../turner-designability/tools/full_turner.hpp.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include "../../turner-designability/tools/full_turner.hpp"

namespace cubic {
using namespace ft;

struct MinPlus {
  using T = int;
  T zero() const { return INF; }
  T one() const { return 0; }
  static T add(T a, T b) { return std::min(a, b); }
  static T mul(T a, T b) { return a >= INF || b >= INF ? INF : a + b; }
  T h(int e) const { return e; }
};
struct Count {  // number of structures
  using T = unsigned long long;
  T zero() const { return 0; }
  T one() const { return 1; }
  static T add(T a, T b) { return a + b; }
  static T mul(T a, T b) { return a * b; }
  T h(int) const { return 1; }
};
struct Real {
  using T = double;
  const ExpTable &x;
  T zero() const { return 0; }
  T one() const { return 1; }
  static T add(T a, T b) { return a + b; }
  static T mul(T a, T b) { return a * b; }
  T h(int e) const { return x(e); }
};

template <class S> typename S::T total(const Model &m, const Word &w, const S &s, int B) {
  using T = typename S::T;
  const int n = (int)w.size();
  const Params &P = m.P;
  auto tab = [&] { return std::vector<std::vector<T>>(n + 2, std::vector<T>(n + 2, s.zero())); };
  auto V = tab(), M1 = tab(), M0 = tab(), M = tab();
  std::vector<std::vector<T>> prev(n + 2, std::vector<T>(B + 1, s.zero())), g = prev;
  auto pair = [&](int k, int l) { return l < n && Model::can(w, k, l); };
  auto gen = [&](int d, int k, int l) -> T {
    if (!pair(k, l)) return s.zero();
    int u = REV[Model::type(w, k, l)];
    return S::mul(S::mul(s.h(std::min(P.maxNinio, d * P.ninio)), s.h(P.mmI[u][w[l + 1]][w[k - 1]])), V[k][l]);
  };
  auto small = [&](int i, int j, int a, int b) -> T {
    int k = i + 1 + a, l = j - 1 - b;
    return pair(k, l) ? S::mul(s.h(m.interior(w, i, j, k, l)), V[k][l]) : s.zero();
  };
  auto multi = [&](int i, int e) {
    T x = s.zero();
    for (int k = i + 1; k < e; k++) x = S::add(x, S::mul(M[i][k], M1[k][e]));
    return x;
  };
  for (int i = n; i >= 0; i--) {
    for (int j = 0; j <= n; j++) for (int z = 0; z <= B; z++) {
      T x = s.zero();
      if (j < n && 4 <= z && z + 2 < j - i) {
        x = S::add(prev[j - 1][z - 2], gen(z - 4, i + 3, j - 1 - (z - 2)));
        if (z != 4) x = S::add(x, gen(z - 4, i + 1 + (z - 2), j - 3));
      }
      g[j][z] = x;
    }
    for (int j = i + 1; j < n; j++) if (pair(i, j)) {
      T x = s.h(m.hairpin(w, i, j));
      for (int z = 0; z <= B && z + 2 < j - i; z++) {
        if (z < 6) { for (int a = 0; a <= z; a++) x = S::add(x, small(i, j, a, z - a)); }
        else {
          x = S::add(x, S::add(S::add(small(i, j, 0, z), small(i, j, 1, z - 1)), S::add(small(i, j, z - 1, 1), small(i, j, z, 0))));
          T o = S::mul(s.h(Model::init(P.il, z)), s.h(P.mmI[Model::type(w, i, j)][w[i + 1]][w[j - 1]]));
          x = S::add(x, S::mul(o, g[j][z]));
        }
      }
      V[i][j] = S::add(x, S::mul(s.h(m.mlClose(w, i, j)), multi(i + 1, j)));
    }
    T unp = s.h(P.mlBase);
    for (int e = i + 2; e <= n; e++) {
      // the branch weight reads a neighbour on both sides; it is never used at the ends of the word
      T br = i > 0 && e < n && pair(i, e - 1) ? S::mul(s.h(m.mlBranch(w, i, e - 1)), V[i][e - 1]) : s.zero();
      M1[i][e] = S::add(br, S::mul(unp, M1[i][e - 1]));
    }
    for (int e = i + 1; e <= n; e++) M0[i][e] = S::add(M1[i][e], S::mul(unp, M0[i + 1][e]));
    for (int e = i + 1; e <= n; e++) M[i][e] = S::add(M0[i][e], multi(i, e));
    std::swap(prev, g);
  }
  std::vector<T> W(n + 1, s.zero());
  W[0] = s.one();
  for (int e = 0; e < n; e++) {
    T x = W[e];
    for (int i = 0; i < e; i++) if (pair(i, e)) x = S::add(x, S::mul(W[i], S::mul(s.h(m.ext(w, i, e)), V[i][e])));
    W[e + 1] = x;
  }
  return W[n];
}
}  // namespace cubic

// Full Turner 2004 loop energies written to mirror the Lean definitions of FullTurner/Model.lean exactly, including
// their conventions outside the word (`site w i = A` for i >= n, natural subtraction `0 - 1 = 0`), so that integer
// certificates computed here satisfy the inequalities that the Lean kernel checks for every pair.
// Tables: ft::Params of ../../turner-designability/tools/full_turner.hpp (rna_turner2004.par, ViennaRNA 2.8.0).
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include "../../turner-designability/tools/full_turner.hpp"
#include <vector>

namespace tl {

using ft::Params;
static const int NOPAIR = 6;
inline int ptype(int x, int y) { return (x < 4 && y < 4 && ft::TYPE[x][y] >= 0) ? ft::TYPE[x][y] : NOPAIR; }
inline bool legal(int x, int y) { return ptype(x, y) != NOPAIR; }
inline int natsub(int a, int b) { return a > b ? a - b : 0; }

// A word over A C G U = 0..3 with the Lean conventions.
struct Turner {
  const Params &P;
  std::vector<uint8_t> f;
  int n;
  bool d2 = true;
  Turner(const Params &p, const std::vector<uint8_t> &w) : P(p), f(w), n((int)w.size()) {}
  int site(int i) const { return (i >= 0 && i < n) ? f[i] : 0; }
  int terminal(int t) const { return t >= 2 ? P.termAU : 0; }
  static int init(const int *t, int l) { return l <= 30 ? t[l] : t[30] + ft::logExt(l); }
  // mismatch tables: pair type 6 ("no pair") never occurs for a pair of the model
  int mm(const int (*m)[4][4], int t, int x, int y) const { return t < 6 ? m[t][x][y] : -2048; }

  bool pair(int i, int j) const { return i + 4 <= j && legal(site(i), site(j)); }
  int hairpin(int i, int j) const {
    int l = j - i - 1;
    if (j == i + 4 || j == i + 5 || j == i + 7) {
      std::string s;
      for (int k = i; k <= j; k++) s += ft::LET[site(k)];
      auto it = P.special.find(s);
      if (it != P.special.end()) return it->second;
    }
    int t = ptype(site(i), site(j));
    return init(P.hp, natsub(j, i + 1)) + (j == i + 4 ? terminal(t) : mm(P.mmH, t, site(i + 1), site(natsub(j, 1))));
    (void)l;
  }
  int mixed(const int (*m)[4][4], int a, int b, int t, int u, int x, int y, int x2, int y2) const {
    return init(P.il, a + b) + std::min(P.maxNinio, std::abs(a - b) * P.ninio) + mm(m, t, x, y) + mm(m, u, x2, y2);
  }
  int interiorT(int a, int b, int t, int u, int x, int y, int x2, int y2) const {
    auto st = [&](int p, int q) { return (p < 6 && q < 6) ? P.stack[p][q] : 0; };
    if (a == 0 && b == 0) return st(t, u);
    if ((a == 0 && b == 1) || (a == 1 && b == 0)) return init(P.bu, 1) + st(t, u);
    if (a == 0 || b == 0) return init(P.bu, a + b) + terminal(t) + terminal(u);
    if (a == 1 && b == 1) return P.i11[t][u][x][y];
    if (a == 1 && b == 2) return P.i21[t][u][x][x2][y];
    if (a == 2 && b == 1) return P.i21[u][t][x2][x][y2];
    if (a == 1 || b == 1) return mixed(P.mm1n, a, b, t, u, x, y, x2, y2);
    if (a == 2 && b == 2) return P.i22[t][u][x][y2][x2][y];
    if ((a == 2 && b == 3) || (a == 3 && b == 2)) return mixed(P.mm23, a, b, t, u, x, y, x2, y2);
    return mixed(P.mmI, a, b, t, u, x, y, x2, y2);
  }
  int interior(int i, int j, int k, int l) const {
    return interiorT(natsub(k, i + 1), natsub(j, l + 1), ptype(site(i), site(j)), ptype(site(l), site(k)),
                     site(i + 1), site(natsub(j, 1)), site(l + 1), site(natsub(k, 1)));
  }
  int stemE(int t, int x, int y) const { return P.mlIntern + terminal(t) + (d2 ? mm(P.mmM, t, x, y) : 0); }
  int mlClose(int i, int j) const { return P.mlClosing + stemE(ptype(site(j), site(i)), site(natsub(j, 1)), site(i + 1)); }
  int mlBranch(int i, int j) const { return stemE(ptype(site(i), site(j)), site(natsub(i, 1)), site(j + 1)); }
  int mlUnp() const { return P.mlBase; }
  int ext(int i, int j) const {
    int t = ptype(site(i), site(j)), e = terminal(t);
    if (!d2) return e;
    auto tab = [&](const int (*d)[4], int x) { return t < 6 ? d[t][x] : 0; };
    if (0 < i) return e + (j + 1 < n ? mm(P.mmE, t, site(i - 1), site(j + 1)) : tab(P.d5, site(i - 1)));
    return e + (j + 1 < n ? tab(P.d3, site(j + 1)) : 0);
  }
};

}  // namespace tl

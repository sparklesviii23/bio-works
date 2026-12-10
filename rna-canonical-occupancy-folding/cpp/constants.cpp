// Extreme values of the Full Turner 2004 loop energies over all letters, for the universal bound on P (Track 2A).
#include "../../turner-designability/tools/full_turner.hpp"
using namespace ft;
static int gen(const Params &P, int a, int b, int t, int u, int si, int sj, int sk, int sl) {
  int hi = std::max(a, b), lo = std::min(a, b);
  auto au = [&](int x) { return x > 1 ? P.termAU : 0; };
  if (!hi) return P.stack[t][u];
  if (!lo) return Model::init(P.bu, hi) + (hi == 1 ? P.stack[t][u] : au(t) + au(u));
  if (hi == 1) return P.i11[t][u][si][sj];
  if (lo == 1 && hi == 2) return a == 1 ? P.i21[t][u][si][sl][sj] : P.i21[u][t][sl][si][sk];
  if (lo == 2 && hi == 2) return P.i22[t][u][si][sk][sl][sj];
  int e = Model::init(P.il, a + b) + std::min(P.maxNinio, (hi - lo) * P.ninio);
  if (lo == 1) return e + P.mm1n[t][si][sj] + P.mm1n[u][sl][sk];
  if (lo == 2 && hi == 3) return e + P.mm23[t][si][sj] + P.mm23[u][sl][sk];
  return e + P.mmI[t][si][sj] + P.mmI[u][sl][sk];
}
static void range(const Params &P, int a, int b, int &mn, int &mx) {
  mn = INF; mx = -INF;
  for (int t = 0; t < 6; t++) for (int u = 0; u < 6; u++) for (int x = 0; x < 256; x++) {
    int si = x & 3, sj = x >> 2 & 3, sk = x >> 4 & 3, sl = x >> 6;
    if (a == 1) sk = si; if (b == 1) sl = sj;
    int e = gen(P, a, b, t, u, si, sj, sk, sl); mn = std::min(mn, e); mx = std::max(mx, e);
  }
}
int main(int, char **v) {
  Params P(v[1]);
  std::printf("interior loops: min .. max over all letters, rows a, columns b\n");
  static int mn[60][60], mx[60][60];
  for (int a = 0; a < 60; a++) for (int b = 0; b < 60; b++) range(P, a, b, mn[a][b], mx[a][b]);
  for (int a = 0; a < 9; a++) { for (int b = 0; b < 9; b++) std::printf("%5d..%-5d", mn[a][b], mx[a][b]); std::puts(""); }
  // hairpins
  int hmn[60], hmx[60];
  for (int l = 3; l < 60; l++) { hmn[l] = INF; hmx[l] = -INF;
    for (int t = 0; t < 6; t++) for (int x = 0; x < 16; x++) { int e = Model::init(P.hp, l) + (l == 3 ? (t > 1 ? P.termAU : 0) : P.mmH[t][x & 3][x >> 2]); hmn[l] = std::min(hmn[l], e); hmx[l] = std::max(hmx[l], e); }
    for (auto &s : P.special) if ((int)s.first.size() == l + 2) { hmn[l] = std::min(hmn[l], s.second); hmx[l] = std::max(hmx[l], s.second); } }
  std::printf("hairpins l: min..max: "); for (int l = 3; l < 13; l++) std::printf("%d:%d..%d ", l, hmn[l], hmx[l]); std::puts("");
  int h0 = INF; for (int l = 3; l < 60; l++) h0 = std::min(h0, hmn[l]);
  // helix ends
  int mlo = INF, mhi = -INF, elo = INF, ehi = -INF, bml = INF, bex = INF;
  for (int t = 0; t < 6; t++) {
    int ml = INF, ex = 0, au = t > 1 ? P.termAU : 0, exm = INF;
    for (int x = 0; x < 4; x++) for (int y = 0; y < 4; y++) { int e = P.mlIntern + au + P.mmM[t][x][y]; ml = std::min(ml, e); mhi = std::max(mhi, e); int f = au + P.mmE[t][x][y]; exm = std::min(exm, f); ehi = std::max(ehi, f); }
    for (int x = 0; x < 4; x++) exm = std::min(exm, au + std::min(P.d5[t][x], P.d3[t][x]));
    ex = exm; mlo = std::min(mlo, ml); elo = std::min(elo, ex);
    int h = INF;
    for (int l = 3; l < 31; l++) for (int x = 0; x < 16; x++) h = std::min(h, Model::init(P.hp, l) + (l == 3 ? au : P.mmH[t][x & 3][x >> 2]));
    for (auto &s : P.special) { const char *q = std::strchr(LET, s.first[0]), *r = std::strchr(LET, s.first.back()); if (TYPE[q - LET][r - LET] == t) h = std::min(h, s.second); }
    std::printf("pair %c%c: helix end in multiloop >= %d, in exterior loop >= %d, hairpin >= %d, sums %d %d\n", LET[TX[t]], LET[TY[t]], ml, ex, h, ml + h, ex + h);
    bml = std::min(bml, ml + h); bex = std::min(bex, ex + h);
  }
  std::printf("helix ends: multiloop %d..%d, exterior %d..%d; hairpin min %d; isolated hairpin: multiloop >= %d, exterior >= %d\n", mlo, mhi, elo, ehi, h0, bml, bex);
  for (int s0 = 0; s0 <= 6; s0++) {
    int e1 = INF; for (int a = 0; a < 60; a++) for (int b = 0; b < 60; b++) if (a + b > s0) e1 = std::min(e1, mn[a][b]);
    std::printf("interior loops with more than %d unpaired sites: min %d\n", s0, e1);
  }
  return 0;
}

// Bounds by pair types: lo[a][b][t][u] = min over the unpaired letters, hi = max.  Largest value of
// hi(merged; t, u) - lo(outer; t, q') - lo(inner; q, u) over all shapes and types.
#include "../../turner-designability/tools/full_turner.hpp"
using namespace ft;
static int lo[40][40][6][6], hi[40][40][6][6];
int main(int, char **v) {
  Params P(v[1]);
  auto au = [&](int x) { return x > 1 ? P.termAU : 0; };
  for (int a = 0; a < 40; a++) for (int b = 0; b < 40; b++) for (int t = 0; t < 6; t++) for (int u = 0; u < 6; u++) {
    int mn = INF, mx = -INF, H = std::max(a, b), L = std::min(a, b);
    for (int x = 0; x < 256; x++) {
      int si = x & 3, sj = x >> 2 & 3, sk = x >> 4 & 3, sl = x >> 6; if (a == 1) sk = si; if (b == 1) sl = sj; int e;
      if (!H) e = P.stack[t][u]; else if (!L) e = Model::init(P.bu, H) + (H == 1 ? P.stack[t][u] : au(t) + au(u));
      else if (H == 1) e = P.i11[t][u][si][sj]; else if (L == 1 && H == 2) e = a == 1 ? P.i21[t][u][si][sl][sj] : P.i21[u][t][sl][si][sk];
      else if (L == 2 && H == 2) e = P.i22[t][u][si][sk][sl][sj];
      else { e = Model::init(P.il, a + b) + std::min(P.maxNinio, (H - L) * P.ninio); e += L == 1 ? P.mm1n[t][si][sj] + P.mm1n[u][sl][sk] : L == 2 && H == 3 ? P.mm23[t][si][sj] + P.mm23[u][sl][sk] : P.mmI[t][si][sj] + P.mmI[u][sl][sk]; }
      mn = std::min(mn, e); mx = std::max(mx, e);
    }
    lo[a][b][t][u] = mn; hi[a][b][t][u] = mx;
  }
  int best = -INF;
  // types: outer pair t (read from inside the loop: 5' letter first), middle pair q read from outside = REV when it is the inner pair
  for (int pass = 0; pass < 2; pass++) for (int a = 0; a < 19; a++) for (int b = 0; b < 19; b++) for (int c = 0; c < 19; c++) for (int d = 0; d < 19; d++) {
    int mx = -INF;
    for (int t = 0; t < 6; t++) for (int q = 0; q < 6; q++) for (int u = 0; u < 6; u++) mx = std::max(mx, hi[a + c + 1][b + d + 1][t][u] - lo[a][b][t][REV[q]] - lo[c][d][q][u]);
    if (pass && mx > 690) std::printf("(%d,%d)+(%d,%d): %d\n", a, b, c, d, mx);
    best = std::max(best, mx);
  }
  std::printf("largest bound by types: %d\n", best);
  // hairpins: lo/hi by type and size
  static int hl[80][6], hh[80][6];
  for (int l = 3; l < 80; l++) for (int t = 0; t < 6; t++) { int mn = INF, mx = -INF; for (int x = 0; x < 16; x++) { int e = Model::init(P.hp, l) + (l == 3 ? au(t) : P.mmH[t][x & 3][x >> 2]); mn = std::min(mn, e); mx = std::max(mx, e); }
    for (auto &s : P.special) if ((int)s.first.size() == l + 2) { const char *q = std::strchr(LET, s.first[0]), *r = std::strchr(LET, s.first.back()); if (TYPE[q - LET][r - LET] == t) { mn = std::min(mn, s.second); mx = std::max(mx, s.second); } }
    hl[l][t] = mn; hh[l][t] = mx; }
  int hb = -INF;
  for (int pass = 0; pass < 2; pass++) for (int a = 0; a < 19; a++) for (int b = 0; b < 19; b++) for (int h = 3; h < 30; h++) { int mx = -INF;
    for (int t = 0; t < 6; t++) for (int q = 0; q < 6; q++) mx = std::max(mx, hh[a + b + h + 2][t] - lo[a][b][t][REV[q]] - hl[h][q]);
    if (pass && mx > hb - 30) std::printf("(%d,%d)+hairpin %d: %d\n", a, b, h, mx); hb = std::max(hb, mx); }
  std::printf("largest bound by types, hairpins: %d\n", hb);
}

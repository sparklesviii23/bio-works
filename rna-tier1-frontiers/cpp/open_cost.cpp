// Worst case over all letters of the cost of opening one pair:
//   interior (a,b) + interior (c,d) -> interior (a+c+1, b+d+1),   interior (a,b) + hairpin h -> hairpin (a+b+h+2)
// Exact maximum over letters for small loops; for larger loops the energies depend on sizes and mismatches only.
#include "../../turner-designability/tools/full_turner.hpp"
using namespace ft;
int main(int, char **v) {
  Params P(v[1]); Model m(P);
  // enumerate words: left strand i .. , right strand .. j;  sizes a,c (left), b,d (right)
  int N = 4; int best = -INF, hb = -INF;
  std::printf("interior + interior, all sizes <= %d: exact maximum\n", N);
  for (int a = 0; a <= N; a++) for (int b = 0; b <= N; b++) for (int c = 0; c <= N; c++) for (int d = 0; d <= N; d++) {
    // letters that matter: pairs, neighbours of pairs in each strand
    // left strand: X l1..la Y r1..rc Z ; right strand: Z' s1..sd Y' t1..tb X'
    // free letters: l1, la, r1, rc, s1, sd, t1, tb (coincide for size 1)
    int mx = -INF;
    int nl = std::min(a, 2) + std::min(c, 2) + std::min(d, 2) + std::min(b, 2);
    for (int p = 0; p < 6; p++) for (int q = 0; q < 6; q++) for (int r = 0; r < 6; r++) for (long x = 0; x < (1L << (2 * nl)); x++) {
      long y = x; auto take = [&](int s, int &f, int &l) { f = l = 0; if (s >= 1) { f = y & 3; y >>= 2; l = f; } if (s >= 2) { l = y & 3; y >>= 2; } };
      int l1, la, r1, rc, s1, sd, t1, tb; take(a, l1, la); take(c, r1, rc); take(d, s1, sd); take(b, t1, tb);
      // evaluate with explicit words for correctness
      Word w; w.push_back(TX[p]);
      auto strand = [&](int s, int f, int l) { for (int k = 0; k < s; k++) w.push_back(k == 0 ? f : k == s - 1 ? l : 0); };
      strand(a, l1, la); int k = (int)w.size(); w.push_back(TX[q]); strand(c, r1, rc); int kk = (int)w.size(); w.push_back(TX[r]);
      for (int z = 0; z < 3; z++) w.push_back(0);
      int ll = (int)w.size(); w.push_back(TY[r]); strand(d, s1, sd); int l = (int)w.size(); w.push_back(TY[q]); strand(b, t1, tb); int j = (int)w.size(); w.push_back(TY[p]);
      mx = std::max(mx, m.interior(w, 0, j, kk, ll) - m.interior(w, 0, j, k, l) - m.interior(w, k, l, kk, ll));
      if (a > 2 || b > 2 || c > 2 || d > 2) { if (nl > 6 && x > 4096 * 4) break; }
    }
    if (mx > best - 60) std::printf("  (%d,%d)+(%d,%d): %d\n", a, b, c, d, mx);
    best = std::max(best, mx);
  }
  std::printf("maximum %d\n", best);
  // sizes only, large loops: upper bound I(L) + asym + 2*max mm minus lower bounds
  // hairpin + stack/interior
  for (int a = 0; a <= 4; a++) for (int b = 0; b <= 4; b++) for (int h = 3; h <= 12; h++) {
    int mx = -INF;
    for (int p = 0; p < 6; p++) for (int q = 0; q < 6; q++) for (int x = 0; x < 4096; x++) {
      int l1 = x & 3, la = a >= 2 ? x >> 2 & 3 : l1, t1 = x >> 4 & 3, tb = b >= 2 ? x >> 6 & 3 : t1, h1 = x >> 8 & 3, h2 = x >> 10;
      Word w; w.push_back(TX[p]); auto strand = [&](int s, int f, int l) { for (int k = 0; k < s; k++) w.push_back(k == 0 ? f : k == s - 1 ? l : 0); };
      strand(a, l1, la); int k = (int)w.size(); w.push_back(TX[q]); strand(h, h1, h2); int l = (int)w.size(); w.push_back(TY[q]); strand(b, t1, tb); int j = (int)w.size(); w.push_back(TY[p]);
      mx = std::max(mx, m.hairpin(w, 0, j) - m.interior(w, 0, j, k, l) - m.hairpin(w, k, l));
    }
    if (mx > hb - 40) std::printf("  (%d,%d)+hairpin %d: %d\n", a, b, h, mx);
    hb = std::max(hb, mx);
  }
  std::printf("hairpin maximum (without special loops in the middle letters) %d\n", hb);
}

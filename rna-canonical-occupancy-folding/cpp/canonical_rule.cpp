// Random canonical targets with loop degree <= D and random labels; test of the rule
//   "around every loop the outward 2-letter labels of the helices are pairwise different  =>  the target is the unique optimum".
//   canonical_rule THETA TRIALS SEED HELIX GAP D     helix lengths 2..HELIX, number of unpaired sites 0..GAP at every place
// Helix of length L: label t (two letters) at the outer end, label s at the inner end; letters between them are `fill` (see below).
#include "canonical.hpp"
#include <random>
using namespace can;
struct Gen {
  std::mt19937_64 r; int th, H, G, D, budget; std::string t; std::vector<int> w;
  int rnd(int k) { return (int)(r() % k); }
  void gap() { int g = rnd(3) ? rnd(G + 1) : 0; for (int i = 0; i < g; i++) t += '.', w.push_back(0); }
  // 2-mers over C = 1, G = 2 as (a, b); reverse complement (3-b, 3-a)
  static int rev(int x) { int a = x >> 2, b = x & 3; return (3 - b) << 2 | (3 - a); }
  // content of a loop whose closing helix has the outward label c (or -1)
  void loop(int c, bool ext) {
    int T[4] = {1 << 2 | 1, 1 << 2 | 2, 2 << 2 | 1, 2 << 2 | 2}; std::shuffle(T, T + 4, r);
    std::vector<int> lab; for (int x : T) if (x != c) lab.push_back(x);
    int d = budget > 0 ? rnd(std::min<int>(lab.size(), ext ? D : D - 1) + 1) : 0; if (ext && !d) d = 1;
    if (!ext && d == 0) { int g = th + rnd(3); for (int i = 0; i < g; i++) t += '.', w.push_back(0); return; }
    if (d > budget && budget > 0) d = budget;
    size_t a = t.size();
    for (int k = 0; k < d; k++) { gap(); helix(lab[k]); }
    gap();
    if (!ext && d == 1 && t[a] == '(' && t.back() == ')') { t += '.'; w.push_back(0); }  // no stacking on the closing helix
  }
  int fillmode;
  void helix(int lab) {
    budget--; int L = 2 + rnd(H - 1); std::vector<int> s(L); s[0] = lab >> 2; s[1] = lab & 3;
    for (int i = 2; i < L; i++) s[i] = fillmode == 0 ? 1 + rnd(2) : s[1];  // 0: arbitrary letters, 1: repeat the second letter
    for (int x : s) t += '(', w.push_back(x);
    int inner = rev(s[L - 2] << 2 | s[L - 1]);  // outward label seen from inside
    loop(inner, false);
    for (int i = L - 1; i >= 0; i--) t += ')', w.push_back(3 - s[i]);
  }
};
int main(int c, char **v) {
  if (c < 7) return 2;
  int th = atoi(v[1]), N = atoi(v[2]), seed = atoi(v[3]), H = atoi(v[4]), G = atoi(v[5]), D = atoi(v[6]);
  for (int fm = 0; fm < 2; fm++) { long bad = 0, tot = 0, big = 0; std::string ex;
    for (int k = 0; k < N; k++) {
      Gen g{std::mt19937_64(seed * 1000003ull + k), th, H, G, D, 3 + (int)(k % 14), "", {}, fm}; g.loop(-1, true);
      if (g.t.size() > 110) continue; auto p = table(g.t); if (!canonical(p)) { std::printf("generator error\n"); return 1; }
      int pairs = 0; for (size_t i = 0; i < p.size(); i++) pairs += p[i] > (int)i;
      Opt o = Solver().solve(g.w, 1, th); tot++; big = std::max<long>(big, g.t.size());
      if (!(o.s == pairs && o.c == 1)) { bad++; if (ex.empty() || g.t.size() * 2 + 1 < ex.size()) { ex = g.t + "\n     "; for (int x : g.w) ex += "ACGU"[x]; } }
    }
    std::printf("theta=%d helices 2..%d gaps 0..%d degree<=%d fill=%s: %ld targets (largest %ld), %ld not unique\n", th, H, G, D, fm ? "repeat" : "arbitrary", tot, big, bad); if (bad) std::printf("     %s\n", ex.c_str()); }
}

// Motif folding against enumeration of all rival motifs (random shapes with leaf pairs).   Author: Pomirleanu Vlad-Andrei
#include "motif.hpp"
#include <functional>
using namespace ft;
int main() {
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30); fast::Folder f(m); std::mt19937 g(3); int bad = 0; long tot = 0, withRival = 0;
  for (int r = 0; r < 3000; r++) { int n = 6 + (int)(g() % 11); bool root = g() % 2; fast::Shape s(n, root); int nl = (int)(g() % 4);
    for (int k = 0; k < nl; k++) { int i = 1 + (int)(g() % (n - 3)); if (!s.leaf[i] && !s.leaf[i + 1]) s.leaf[i] = 1, s.leaf[i + 1] = 2; } s.fix();
    Word w(n); for (auto &c : w) c = r % 2 ? 1 + g() % 2 : g() % 4; auto fixp = [&](int i, int j) { int c = (int)(g() % 6); w[i] = TX[c]; w[j] = TY[c]; }; for (int i = 0; i < n; i++) if (s.leaf[i] == 1) fixp(i, i + 1); if (!root) fixp(0, n - 1);
    fast::Two best; std::vector<int> p(n, -1);
    std::function<void(int)> go = [&](int i) { if (i == n) { for (int a = 0; a < n; a++) if (p[a] > a && !s.leaf[a]) { int u = 0, br = 0, unp = 0; for (int k = a + 1; k < p[a];) if (p[k] > k) br++, k = p[k] + 1; else unp++, k++; (void)u; if (!br && unp < 3) return; if (br == 1 && unp > 30) return; }
        if (!root && p[0] != n - 1) return; int e = fast::evalMotif(m, w, p, s); best.add(e, INF); return; }
      if (p[i] >= 0) return go(i + 1); if (s.leaf[i] == 1) { p[i] = i + 1; p[i + 1] = i; go(i + 1); p[i] = p[i + 1] = -1; return; }
      go(i + 1); for (int j = i + 1; j < n; j++) { if (p[j] >= 0) break; if (s.leaf[j]) { if (s.leaf[j] == 1) { j++; continue; } break; } if (TYPE[w[i]][w[j]] < 0) continue; bool ok = true; for (int k = i + 1; k < j; k++) if (p[k] >= 0) ok = false; if (!ok) break; p[i] = j; p[j] = i; go(i + 1); p[i] = p[j] = -1; } };
    // enclosing pairs already placed limit j: handled by the check p[j] >= 0
    go(0); auto a = f.fold(w, s); tot++; withRival += best.b < INF; if (a.a != best.a || a.b != best.b) { if (bad++ < 4) { std::string t; for (int i = 0; i < n; i++) t += s.leaf[i] == 1 ? '[' : s.leaf[i] ? ']' : '.'; std::printf("MISMATCH %s root %d %s: %d %d, enumeration %d %d\n", t.c_str(), root, str(w).c_str(), a.a, a.b, best.a, best.b); } } }
  std::printf("%ld random motifs (%ld with at least two structures), %d mismatches\n", tot, withRival, bad);
}

// Short lists of label vectors that cover all configurations of a loop.    rule_search THETA0(0/1) MAXCHILDREN
// Configurations with 5 short helices that are separated by unpaired sites are left out (minimum span at least 1).
#include "label_rule.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <string>
using namespace rule;
int main(int c, char **v) {
  bool t0 = atoi(v[1]); int D = atoi(v[2]); const char *N = "ACGU";
  std::vector<State> st; for (int b = 0; b < 4; b++) for (int x = 0; x < 5; x++) for (int y = 0; y < 5; y++) if (allowed(t0, {C, b, x, y})) st.push_back({C, b, x, y});
  for (int ext = 0; ext < 2; ext++) for (int d = 1; d <= D + ext; d++) {
    struct Cfg { State s; std::vector<bool> K, g; }; std::vector<Cfg> cf;
    for (auto s : ext ? std::vector<State>{{NONE, NONE, NONE, NONE}} : st) for (int k = 0; k < 1 << d; k++) for (int m = 0; m < 2 << d; m++) { Cfg f{s, {}, {}}; for (int i = 0; i < d; i++) f.K.push_back(k >> i & 1); for (int i = 0; i <= d; i++) f.g.push_back(m >> i & 1);
      if (ext && !(f.g[0] && f.g[d])) continue; if (!ext && d == 1 && !m) continue; if (!t0 && d == 4 + ext && !k) { int n = 0; for (int i = 1; i < d; i++) n += f.g[i]; if (n == d - 1) continue; } cf.push_back(f); }
    long Z = 1; for (int i = 0; i < d; i++) Z *= 16; std::vector<std::pair<std::vector<Lab>, std::vector<char>>> cand;
    for (long z = 0; z < Z; z++) { std::vector<Lab> L; long y = z; bool ok = true; for (int i = 0; i < d; i++) { L.push_back({(int)(y >> 2 & 3), (int)(y & 3)}); y >>= 4; ok &= strong(L[i].p) || strong(L[i].q); if (!t0) ok &= L[i].p != A; } if (!ok) continue; std::vector<char> b(cf.size()); bool any = false; for (size_t i = 0; i < cf.size(); i++) if (check(t0, cf[i].s, cf[i].K, cf[i].g, L)) b[i] = 1, any = true; if (any) cand.push_back({L, b}); }
    std::vector<char> done(cf.size()); long left = (long)cf.size(); printf("%s, %d inner helices, %zu configurations, %zu label vectors:", ext ? "exterior" : "closed", d, cf.size(), cand.size());
    while (left) { long best = 0; size_t bi = 0; for (size_t i = 0; i < cand.size(); i++) { long n = 0; for (size_t j = 0; j < cf.size(); j++) n += cand[i].second[j] && !done[j]; if (n > best) best = n, bi = i; } if (!best) break; printf(" "); for (auto l : cand[bi].first) printf("%c%c", N[l.p], N[l.q]); for (size_t j = 0; j < cf.size(); j++) if (cand[bi].second[j] && !done[j]) done[j] = 1, left--; }
    printf("  | uncovered %ld", left); if (left) for (size_t j = 0; j < cf.size(); j++) if (!done[j]) { printf(" e.g. "); if (!ext) printf("%c%c e5 %d e3 %d ", N[cf[j].s.a], N[cf[j].s.b], cf[j].s.e5, cf[j].s.e3); for (int i = 0; i < d; i++) printf("%d%c", (int)cf[j].g[i], cf[j].K[i] ? 'L' : 'S'); printf("%d", (int)cf[j].g[d]); break; } puts(""); fflush(stdout); }
}

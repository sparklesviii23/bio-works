// All labellings (orientation and flip of every main bridge) of a small target:
// the exact interval program decides whether the word is a design, and the
// result is compared with the conflict rule "bridges that see each other have
// different orientations".
// usage: labellings theta l r pad fill instance count
#include "reduction.hpp"
#include <map>
static bool conflict(const Layout& L, const std::vector<int>& o, const std::vector<int>& s) {
  auto has = [&](int e, int level) { int d = level - L.lev[e]; int t = abs(d); if (t > L.len) return false;
    int side = d > 0 ? s[e] : !s[e]; return L.dot(e, side, t); };
  for (int a = 0; a < L.E; a++) for (int b = a + 1; b < L.E; b++) if (o[a] == o[b] && has(a, L.lev[b]) && has(b, L.lev[a])) return true;
  return false;
}
int main(int argc, char** argv) {
  int theta = atoi(argv[1]); Params P; P.l = atoi(argv[2]); P.r = atoi(argv[3]); P.pad = atoi(argv[4]); P.fill = atoi(argv[5]); int which = atoi(argv[6]); int maxn = atoi(argv[7]);
  std::vector<Formula> fs = { {1, {{0,0,0}}}, {2, {{0,0,1}}}, {1, {}} , {2,{}} };
  Formula f = fs[which]; Layout L(f); auto sp = L.spine(); Render R; R.p = P; std::mt19937 rng(7);
  std::vector<int> o(L.E), s(L.E); long ok = 0, bad = 0, des = 0; std::map<std::string,int> e;
  int tot = 1 << (2 * L.E); size_t len = 0; int gc = 0; int maxrun = 0;
  for (int q = 0; q < maxn; q++) { int z = maxn >= tot ? q : rng() % tot; if (q >= tot) break;
    for (int i = 0; i < L.E; i++) o[i] = z >> (2 * i) & 1, s[i] = z >> (2 * i + 1) & 1;
    R.orient = [&](int id) { return id < 0 ? (int)(rng() & 1) : o[id]; }; R.flip = [&](int id) { return id < 0 ? (int)(rng() & 1) : s[id]; };
    R.build(sp); len = R.t.size(); auto p = partners(R.t); auto w = enc(R.w); Solver S; Model m = make_model("wc", theta);
    bool d = S.run(m, w.data(), p), c = conflict(L, o, s); des += d; (d == !c ? ok : bad)++;
    gc = 0; int run = 0; char last = 0; for (char ch : R.w) { gc += ch == 'C' || ch == 'G'; run = ch == last ? run + 1 : 1; last = ch; maxrun = std::max(maxrun, run); }
  }
  printf("theta=%d l=%d r=%d pad=%d fill=%d vars=%d clauses=%zu n=%zu gc=%.3f run=%d: labellings agree=%ld disagree=%ld designs=%ld\n", theta, P.l, P.r, P.pad, P.fill, f.n, f.cl.size(), len, gc / (double)len, maxrun, ok, bad, des);
}

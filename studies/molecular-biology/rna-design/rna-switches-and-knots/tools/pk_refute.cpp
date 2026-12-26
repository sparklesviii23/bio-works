// Impossible H-type pseudoknots.
//
//   pk_refute tree TARGET [SEED [LIMIT]]     decision tree: no word has TARGET as its unique optimum in the model of PK_MODEL.md
//   pk_refute exhaust TARGET                 all words compatible with TARGET: largest margin E(best rival) - E(TARGET), lowest energy of TARGET,
//                                            largest margin against the structures obtained by deleting pairs
// The tree splits on the letters of target pairs and of unpaired sites.  Every leaf names a rival (noncrossing or pseudoknotted) that is compatible with all
// words reaching the leaf and costs at most as much as the target on all of them.  Output as in full_refute: TREE, nodes in preorder (P i j, B i, L k), RIVALS.
// Build:  c++ -O3 -std=c++17 -pthread -o pk_refute pk_refute.cpp        Author: Pomirleanu Vlad-Andrei
#include "pk.hpp"
#include <atomic>
#include <mutex>
#include <random>
#include <set>
#include <thread>
using namespace pk;
struct Item { char k; int i, j, p, q; bool operator<(const Item &o) const { return std::tie(k, i, j, p, q) < std::tie(o.k, o.i, o.j, o.p, o.q); } bool operator==(const Item &o) const { return !(*this < o) && !(o < *this); } };
static std::vector<Item> itemsNC(const std::vector<int> &p) {
  std::vector<Item> r; int n = (int)p.size();
  for (int i = 0; i < n;) if (p[i] > i) { r.push_back({'e', i, p[i], 0, 0}); i = p[i] + 1; } else i++;
  for (int i = 0; i < n; i++) if (p[i] > i) { std::vector<int> br; for (int k = i + 1; k < p[i];) if (p[k] > k) br.push_back(k), k = p[k] + 1; else k++;
    if (br.empty()) r.push_back({'h', i, p[i], 0, 0}); else if (br.size() == 1) r.push_back({'i', i, p[i], br[0], p[br[0]]}); else { r.push_back({'c', i, p[i], 0, 0}); for (int k : br) r.push_back({'b', k, p[k], 0, 0}); } }
  return r;
}
// terms of a structure of the class; `c` is the constant part
static std::vector<Item> items(const std::vector<int> &p, int &c) {
  int n = (int)p.size(); std::vector<int> q(n, -1); std::vector<Item> r; c = 0;
  for (int i = 0; i < n;) { if (p[i] < 0) { i++; continue; } int e = p[i]; for (int k = i; k <= e; k++) if (p[k] > e) e = p[k];
    if (e == p[i]) { for (int k = i; k <= e; k++) q[k] = p[k]; }
    else { int E = p[i], s = p[e], a = 1, b = 1; while (i + a < s && p[i + a] == E - a) a++; while (s + b < E && p[s + b] == e - b) b++; c += BETA1 + 2 * BETA2 + BETA3 * ((e - i + 1) - 2 * (a + b));
      auto st = [&](int x, int y, int m) { r.push_back({'t', x, y, 0, 0}); r.push_back({'t', x + m - 1, y - m + 1, 0, 0}); for (int t = 0; t + 1 < m; t++) r.push_back({'i', x + t, y - t, x + t + 1, y - t - 1}); }; st(i, E, a); st(s, e, b); }
    i = e + 1; }
  auto z = itemsNC(q); r.insert(r.end(), z.begin(), z.end()); return r;
}
static std::vector<int> sites(const Item &t, int n) {
  std::set<int> s{t.i, t.j}; auto add = [&](int x) { if (x >= 0 && x < n) s.insert(x); };
  if (t.k == 'e' || t.k == 'b') { add(t.i - 1); add(t.j + 1); } if (t.k == 'c') { add(t.i + 1); add(t.j - 1); }
  if (t.k == 'h') { int l = t.j - t.i - 1; if (l == 3 || l == 4 || l == 6) for (int x = t.i; x <= t.j; x++) add(x); else { add(t.i + 1); add(t.j - 1); } }
  if (t.k == 'i') { add(t.p); add(t.q); if (t.p - t.i > 1 && t.j - t.q > 1) { add(t.i + 1); add(t.j - 1); add(t.p - 1); add(t.q + 1); } }
  return {s.begin(), s.end()};
}
struct Rival { std::vector<int> p; std::vector<std::pair<int, int>> fresh; std::vector<Item> gain, loss; std::vector<std::vector<int>> gs, ls; std::set<int> vars; int c; int id = -1; };
struct Prover {
  Model m; std::vector<int> t, var; int n, tc; std::vector<Item> ti; std::mt19937 g; std::vector<Rival> pool; std::set<std::vector<int>> known; std::vector<std::string> out; int leaves = 0, used = 0; long limit, total = 0; size_t maxOpen = 4; Word design; std::vector<int> order;
  Prover(const Params &P, const std::vector<int> &t_, unsigned seed, long lim) : m(P), t(t_), n((int)t_.size()), g(seed), limit(lim) { ti = items(t, tc); while ((1L << (2 * maxOpen)) < lim) maxOpen++; for (int i = 0; i < n; i++) var.push_back(t[i] < 0 ? i : std::min(i, t[i])); }
  int eval(const Item &x, const Word &w) const { switch (x.k) { case 'e': return m.ext(w, x.i, x.j); case 'h': return m.hairpin(w, x.i, x.j); case 'i': return m.interior(w, x.i, x.j, x.p, x.q); case 'c': return m.mlClose(w, x.i, x.j); case 't': return m.au(Model::type(w, x.i, x.j)); default: return m.mlBranch(w, x.i, x.j); } }
  void addRival(const std::vector<int> &p) {
    if (p == t || !known.insert(p).second) return; Rival r; r.p = p; auto a = items(p, r.c); r.c -= tc; auto b = ti;
    for (auto &x : a) { auto it = std::find(b.begin(), b.end(), x); if (it == b.end()) r.gain.push_back(x); else b.erase(it); }
    r.loss = b; for (auto &x : r.gain) { r.gs.push_back(sites(x, n)); for (int s : r.gs.back()) r.vars.insert(s); } for (auto &x : r.loss) { r.ls.push_back(sites(x, n)); for (int s : r.ls.back()) r.vars.insert(s); }
    for (int i = 0; i < n; i++) if (p[i] > i && t[i] != p[i]) r.fresh.push_back({i, p[i]}); pool.push_back(r);
  }
  static bool legalTerm(const Item &x, const Word &w) { return TYPE[w[x.i]][w[x.j]] >= 0 && (x.k != 'i' || TYPE[w[x.p]][w[x.q]] >= 0); }
  int extreme(const Item &x, const std::vector<int> &s, Word &w, const std::vector<char> &dec, bool hi, long &cost) const {
    std::vector<int> open; for (int a : s) if (!dec[a]) open.push_back(a); if (x.k == 't' && !open.empty()) return hi ? 50 : 0;
    int best = hi ? -INF : INF; if (open.size() > maxOpen) { cost += limit + 1; return hi ? INF : -INF; } long c = 1L << (2 * open.size()); cost += c; Word sv; for (int a : open) sv.push_back(w[a]);
    for (long k = 0; k < c; k++) { for (size_t a = 0; a < open.size(); a++) w[open[a]] = (k >> (2 * a)) & 3; if (!legalTerm(x, w)) continue; int e = eval(x, w); best = hi ? std::max(best, e) : std::min(best, e); }
    for (size_t a = 0; a < open.size(); a++) w[open[a]] = sv[a];
    return best;
  }
  int bound(const Rival &r, Word &w, const std::vector<char> &dec, int &state, long &cost) const {
    state = 0; cost = 0; for (auto &f : r.fresh) { if (dec[f.first] && dec[f.second]) { if (TYPE[w[f.first]][w[f.second]] < 0) { state = -1; return INF; } } else state = 1; }
    long v = r.c; for (size_t k = 0; k < r.gain.size(); k++) { int e = extreme(r.gain[k], r.gs[k], w, dec, true, cost); if (std::abs(e) >= INF) return INF; v += e; }
    for (size_t k = 0; k < r.loss.size(); k++) { int e = extreme(r.loss[k], r.ls[k], w, dec, false, cost); if (std::abs(e) >= INF) return INF; v -= e; }
    return (int)v;
  }
  void setVar(Word &w, int i) { if (t[i] < 0) w[i] = (uint8_t)(g() % 4); else { int c = (int)(g() % 6); w[i] = (uint8_t)TX[c]; w[t[i]] = (uint8_t)TY[c]; } }
  int margin(const Word &w, bool add) {
    int e; energy(m, w, t, e); PKSubopt s(m, w); int lo = s.z.q[0].a; if (lo == e && s.z.q[0].b > e) return s.z.q[0].b - e;
    if (add) { s.run(0, 12); for (auto &x : s.out) if (x.second != t) addRival(x.second); } return lo - e;
  }
  std::vector<Word> hard(const Word &w0, const std::vector<char> &dec, int count) {
    std::vector<int> fr; for (int i = 0; i < n; i++) if (!dec[i] && var[i] == i) fr.push_back(i); std::vector<Word> r;
    for (int c = 0; c < count; c++) { Word w = w0; for (int i : fr) setVar(w, i); int v = margin(w, true); for (int it = 0; it < (fr.empty() ? 0 : 15 + 5 * (int)fr.size()); it++) { Word o = w; setVar(w, fr[g() % fr.size()]); int v2 = margin(w, true); if (v2 >= v) v = v2; else w = o; } if (v >= 1) { design = w; return r; } r.push_back(w); if (fr.empty()) break; }
    return r;
  }
  bool prove(Word w, std::vector<char> dec, int depth) {
    int bi = -1; long bc = LONG_MAX;
    auto scan = [&](size_t from) { for (size_t k = from; k < pool.size(); k++) { int st; long c; int b = bound(pool[k], w, dec, st, c); if (st == 0 && b < 1 && c <= limit) { long key = c * 4 - (pool[k].id >= 0 ? 2 : 0); if (key < bc) { bc = key; bi = (int)k; } } } };
    scan(0);
    if (bi < 0) { size_t old = pool.size(); auto H = hard(w, dec, depth < 4 ? 10 : 3); if (!design.empty()) return false; scan(old);
      if (bi < 0) { int bv = -1; double bq = -1e18;
        for (int v = 0; v < n; v++) if (!dec[v] && var[v] == v) { auto d2 = dec; d2[v] = 1; if (t[v] >= 0) d2[t[v]] = 1; int nb = t[v] >= 0 ? 6 : 4; double q = t[v] >= 0 ? -20 : 0;
          for (int c = 0; c < nb; c++) { Word x = w; if (t[v] >= 0) { x[v] = (uint8_t)TX[c]; x[t[v]] = (uint8_t)TY[c]; } else x[v] = (uint8_t)c; double sc = 600; for (auto &r : pool) { int st; long co; int b = bound(r, x, d2, st, co); if (st < 0 || b >= INF) continue; double z = std::max(b, 0); if (st == 1) z += 120; if (co > limit) z += 30; sc = std::min(sc, z); } q -= (sc + 25) * 4. / nb * (nb == 6 ? 1.2 : 1); }
          if (q > bq) { bq = q; bv = v; } }
        dec[bv] = 1; if (t[bv] >= 0) dec[t[bv]] = 1; out.push_back(t[bv] >= 0 ? "P " + std::to_string(bv) + " " + std::to_string(t[bv]) : "B " + std::to_string(bv)); static const int ord[6] = {4, 5, 0, 1, 2, 3};
        for (int c = 0; c < (t[bv] >= 0 ? 6 : 4); c++) { Word x = w; if (t[bv] >= 0) { x[bv] = (uint8_t)TX[ord[c]]; x[t[bv]] = (uint8_t)TY[ord[c]]; } else x[bv] = (uint8_t)c; if (!prove(x, dec, depth + 1)) return false; } return true; } }
    if (pool[(size_t)bi].id < 0) { pool[(size_t)bi].id = used++; order.push_back(bi); }
    out.push_back("L " + std::to_string(pool[(size_t)bi].id)); leaves++; { int st; long c; bound(pool[(size_t)bi], w, dec, st, c); total += c; } if (leaves % 5000 == 0) std::fprintf(stderr, "%d leaves, pool %zu\n", leaves, pool.size());
    return true;
  }
};
int main(int argc, char **argv) {
  Params P(par(argv[0])); auto t = parsePK(argv[2]); int n = (int)t.size(); std::vector<std::vector<int>> parts; { std::vector<int> op; for (int i = 0; i < n; i++) if (t[i] > i) op.push_back(i); int k = (int)op.size(), dummy; for (int s = 0; s + 1 < 1 << k; s++) { auto q = t; for (int b = 0; b < k; b++) if (!(s >> b & 1)) { q[t[op[b]]] = -1; q[op[b]] = -1; } if (k <= 10) { Model m(P); Word w(n, 0); for (int i = 0; i < n; i++) if (q[i] > i) { w[i] = 2; w[q[i]] = 1; } if (energy(m, w, q, dummy)) parts.push_back(q); } } }
  if (std::string(argv[1]) == "tree") { Prover p(P, t, argc > 3 ? (unsigned)std::atoi(argv[3]) : 1, argc > 4 ? std::atol(argv[4]) : 300); for (auto &q : parts) p.addRival(q);
    if (p.prove(Word(n, 0), std::vector<char>(n, 0), 0)) { std::fprintf(stderr, "evaluations %ld\n", p.total); std::printf("TREE %d\n", p.leaves); for (auto &x : p.out) std::printf("%s\n", x.c_str()); std::printf("RIVALS %d\n", p.used); for (int k : p.order) std::printf("%s\n", show(p.pool[(size_t)k].p).c_str()); } else std::printf("DESIGN %s\n", str(p.design).c_str());
    return 0; }
  Model m(P); std::vector<int> v; for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) v.push_back(i); long N = 1; for (int i : v) N *= t[i] < 0 ? 4 : 6; std::atomic<long> nx{0}; std::mutex mu; int gm = -INF, gp = -INF, ge = INF; std::string wm, wp, we; std::vector<std::thread> T;
  for (int th = 0; th < 10; th++) T.emplace_back([&] { int lm = -INF, lp = -INF, le = INF; Word w(n), a, b, c; for (;;) { long s = nx.fetch_add(20000); if (s >= N) break; for (long k = s; k < std::min(N, s + 20000); k++) { long x = k; for (int i : v) if (t[i] < 0) { w[i] = (uint8_t)(x % 4); x /= 4; } else { w[i] = (uint8_t)TX[x % 6]; w[t[i]] = (uint8_t)TY[x % 6]; x /= 6; }
        int e, f; energy(m, w, t, e); if (e < le) { le = e; c = w; } int q = INF; for (auto &p : parts) { energy(m, w, p, f); q = std::min(q, f - e); if (q < lm && q < lp) break; } if (q > lp) { lp = q; b = w; } if (q <= lm) continue;  // the margin is at most q
        auto two = PKFold<BestTwo>(m, w, BestTwo()).total(); int g = two.a == e ? two.b - two.a : two.a - e; if (g > lm) { lm = g; a = w; } } }
      std::lock_guard<std::mutex> l(mu); if (lm > gm) { gm = lm; wm = str(a); } if (lp > gp) { gp = lp; wp = str(b); } if (le < ge) { ge = le; we = str(c); } });
  for (auto &x : T) x.join(); std::printf("%s: %ld words; largest margin %d (%s); largest margin against deletions of pairs %d (%s); lowest energy %d (%s)\n", argv[2], N, gm, wm.c_str(), gp, wp.c_str(), ge, we.c_str());
}

// Decision trees that prove: no word has {T1, T2} as its strict two best structures (Full Turner 2004, -d2).
//
//   pair_refute T1 T2 [SEED [LIMIT]]        LIMIT: largest number of term evaluations at a leaf
//
// The tree splits on the letters of single sites.  A leaf either names a pair of T1 or T2 that is decided and illegal, or a rival S different from T1 and T2
// that is compatible with all words reaching the leaf and satisfies E(S) <= E(T1) for all of them, or E(S) <= E(T2) for all of them.  Open letters enter
// through the maximum (terms of the rival) or minimum (terms of the target) of each loop term; loops that occur in both structures cancel.
// Output: TREE leaves / one node per line in preorder (B i, X i j, L k) / RIVALS / target number and structure, one per line.
// Build:  c++ -O3 -std=c++17 -o pair_refute pair_refute.cpp        Author: Pomirleanu Vlad-Andrei
#include "../../turner-designability/tools/full_turner.hpp"
#include <random>
#include <set>
using namespace ft;
struct Item { char k; int i, j, p, q; bool operator<(const Item &o) const { return std::tie(k, i, j, p, q) < std::tie(o.k, o.i, o.j, o.p, o.q); } bool operator==(const Item &o) const { return !(*this < o) && !(o < *this); } };
static std::vector<Item> items(const std::vector<int> &p) {
  std::vector<Item> r; int n = (int)p.size();
  for (int i = 0; i < n;) if (p[i] > i) { r.push_back({'e', i, p[i], 0, 0}); i = p[i] + 1; } else i++;
  for (int i = 0; i < n; i++) if (p[i] > i) { std::vector<int> br; for (int k = i + 1; k < p[i];) if (p[k] > k) br.push_back(k), k = p[k] + 1; else k++;
    if (br.empty()) r.push_back({'h', i, p[i], 0, 0}); else if (br.size() == 1) r.push_back({'i', i, p[i], br[0], p[br[0]]}); else { r.push_back({'c', i, p[i], 0, 0}); for (int k : br) r.push_back({'b', k, p[k], 0, 0}); } }
  return r;
}
static std::vector<int> sites(const Item &t, int n) {
  std::set<int> s{t.i, t.j}; auto add = [&](int x) { if (x >= 0 && x < n) s.insert(x); };
  if (t.k == 'e' || t.k == 'b') { add(t.i - 1); add(t.j + 1); }
  if (t.k == 'c') { add(t.i + 1); add(t.j - 1); }
  if (t.k == 'h') { int l = t.j - t.i - 1; if (l == 3 || l == 4 || l == 6) for (int x = t.i; x <= t.j; x++) add(x); else { add(t.i + 1); add(t.j - 1); } }
  if (t.k == 'i') { add(t.p); add(t.q); if (t.p - t.i > 1 && t.j - t.q > 1) { add(t.i + 1); add(t.j - 1); add(t.p - 1); add(t.q + 1); } }
  return {s.begin(), s.end()};
}
struct Rival { std::vector<int> p; int which; std::vector<std::pair<int, int>> fresh; std::vector<Item> gain, loss; std::vector<std::vector<int>> gs, ls; std::set<int> vars; int id = -1; };
struct Prover {
  Model m; std::vector<int> t[2]; int n; std::mt19937 g; std::vector<Rival> pool; std::set<std::vector<int>> known; std::vector<std::string> out; int leaves = 0, used = 0; long limit, total = 0; size_t maxOpen = 4; Word design; std::vector<int> order;
  std::vector<std::vector<int>> adj;
  Prover(const Params &P, const std::vector<int> &a, const std::vector<int> &b, unsigned seed, long lim) : m(P), t{a, b}, n((int)a.size()), g(seed), limit(lim), adj(n) { for (auto &x : t) for (int i = 0; i < n; i++) if (x[i] >= 0) adj[i].push_back(x[i]); while ((1L << (2 * maxOpen)) < lim) maxOpen++; }
  int eval(const Item &x, const Word &w) const { switch (x.k) { case 'e': return m.ext(w, x.i, x.j); case 'h': return m.hairpin(w, x.i, x.j); case 'i': return m.interior(w, x.i, x.j, x.p, x.q); case 'c': return m.mlClose(w, x.i, x.j); default: return m.mlBranch(w, x.i, x.j); } }
  void addRival(const std::vector<int> &p) {
    if (p == t[0] || p == t[1] || !known.insert(p).second) return;
    for (int z = 0; z < 2; z++) { Rival r; r.p = p; r.which = z; auto a = items(p), b = items(t[z]);
      for (auto &x : a) { auto it = std::find(b.begin(), b.end(), x); if (it == b.end()) r.gain.push_back(x); else b.erase(it); }
      r.loss = b; for (auto &x : r.gain) { r.gs.push_back(sites(x, n)); for (int s : r.gs.back()) r.vars.insert(s); } for (auto &x : r.loss) { r.ls.push_back(sites(x, n)); for (int s : r.ls.back()) r.vars.insert(s); }
      for (int i = 0; i < n; i++) if (p[i] > i && t[0][i] != p[i] && t[1][i] != p[i]) r.fresh.push_back({i, p[i]}); pool.push_back(r); }
  }
  static bool legalTerm(const Item &x, const Word &w) { return TYPE[w[x.i]][w[x.j]] >= 0 && (x.k != 'i' || TYPE[w[x.p]][w[x.q]] >= 0); }
  int extreme(const Item &x, const std::vector<int> &s, Word &w, const std::vector<char> &dec, bool hi, long &cost) const {
    std::vector<int> open; for (int a : s) if (!dec[a]) open.push_back(a); int best = hi ? -INF : INF; if (open.size() > maxOpen) { cost += limit + 1; return hi ? INF : -INF; } long c = 1L << (2 * open.size()); cost += c; Word sv; for (int a : open) sv.push_back(w[a]);
    for (long k = 0; k < c; k++) { for (size_t a = 0; a < open.size(); a++) w[open[a]] = (k >> (2 * a)) & 3; if (!legalTerm(x, w)) continue; int e = eval(x, w); best = hi ? std::max(best, e) : std::min(best, e); }
    for (size_t a = 0; a < open.size(); a++) w[open[a]] = sv[a];
    return best;
  }
  int bound(const Rival &r, Word &w, const std::vector<char> &dec, int &state, long &cost) const {
    state = 0; cost = 0; for (auto &f : r.fresh) { if (dec[f.first] && dec[f.second]) { if (TYPE[w[f.first]][w[f.second]] < 0) { state = -1; return INF; } } else state = 1; }
    long v = 0; for (size_t k = 0; k < r.gain.size(); k++) { int e = extreme(r.gain[k], r.gs[k], w, dec, true, cost); if (std::abs(e) >= INF) return INF; v += e; }
    for (size_t k = 0; k < r.loss.size(); k++) { int e = extreme(r.loss[k], r.ls[k], w, dec, false, cost); if (std::abs(e) >= INF) return INF; v -= e; }
    return (int)v;
  }
  bool ok(const Word &w) const { for (int i = 0; i < n; i++) for (int j : adj[i]) if (TYPE[w[i]][w[j]] < 0) return false; return true; }
  int margin(const Word &w) {  // best third structure minus the worse of the two targets
    int top = std::max(evalSS(m, w, t[0]), evalSS(m, w, t[1])); Subopt s(m, w); int lo = s.f.q[0].a; s.run(std::max(0, top - lo), 4000);
    for (auto &x : s.out) if (x.second != t[0] && x.second != t[1]) { addRival(x.second); return x.first - top; } return 1;
  }
  std::vector<Word> hard(const Word &w0, const std::vector<char> &dec, int count) {
    std::vector<int> fr; for (int i = 0; i < n; i++) if (!dec[i]) fr.push_back(i); std::vector<Word> r;
    auto complete = [&](Word &w) { for (int tr = 0; tr < 2000; tr++) { std::vector<char> d = dec; bool good = true; auto o = fr; std::shuffle(o.begin(), o.end(), g); w = w0; for (int i : o) { std::vector<int> c; for (int x = 0; x < 4; x++) { bool l = true; for (int y : adj[i]) if (d[y] && TYPE[x][w[y]] < 0) l = false; if (l) c.push_back(x); } if (c.empty()) { good = false; break; } w[i] = (uint8_t)c[g() % c.size()]; d[i] = 1; } if (good && ok(w)) return true; } return false; };
    for (int c = 0; c < count; c++) { Word w; if (!complete(w)) break; int v = margin(w);
      for (int it = 0; it < (fr.empty() ? 0 : 20 + 6 * (int)fr.size()); it++) { Word o = w; int k = 1 + (int)(g() % 3); for (int a = 0; a < k; a++) w[fr[g() % fr.size()]] = (uint8_t)(g() % 4); if (!ok(w)) { w = o; continue; } int v2 = margin(w); if (v2 >= v) v = v2; else w = o; }
      if (v >= 1) { design = w; return r; } r.push_back(w); if (fr.empty()) break; }
    return r;
  }
  bool prove(Word w, std::vector<char> dec, int depth) {
    for (int i = 0; i < n; i++) for (int j : adj[i]) if (i < j && dec[i] && dec[j] && TYPE[w[i]][w[j]] < 0) { out.push_back("X " + std::to_string(i) + " " + std::to_string(j)); leaves++; return true; }
    int bi = -1; long bc = LONG_MAX;
    auto scan = [&](size_t from) { for (size_t k = from; k < pool.size(); k++) { int st; long c; int b = bound(pool[k], w, dec, st, c); if (st == 0 && b < 1 && c <= limit) { long key = c * 4 - (pool[k].id >= 0 ? 2 : 0); if (key < bc) { bc = key; bi = (int)k; } } } };
    scan(0);
    if (bi < 0) {
      size_t old = pool.size(); auto H = hard(w, dec, depth < 4 ? 10 : 4); if (!design.empty()) return false; scan(old);
      if (bi < 0) {
        int bv = -1; double bq = -1e18;
        for (int v = 0; v < n; v++) if (!dec[v]) { auto d2 = dec; d2[v] = 1; double q = 0;
          for (int c = 0; c < 4; c++) { Word x = w; x[v] = (uint8_t)c; bool bad = false; for (int y : adj[v]) if (dec[y] && TYPE[c][x[y]] < 0) bad = true; if (bad) continue; double sc = 600; for (auto &r : pool) { int st; long co; int b = bound(r, x, d2, st, co); if (st < 0 || b >= INF) continue; double z = std::max(b, 0); if (st == 1) z += 120; if (co > limit) z += 30; sc = std::min(sc, z); } q -= sc + 25; }
          if (q > bq) { bq = q; bv = v; } }
        dec[bv] = 1; out.push_back("B " + std::to_string(bv)); for (int c = 0; c < 4; c++) { w[bv] = (uint8_t)c; if (!prove(w, dec, depth + 1)) return false; } return true;
      }
    }
    if (pool[(size_t)bi].id < 0) { pool[(size_t)bi].id = used++; order.push_back(bi); }
    out.push_back("L " + std::to_string(pool[(size_t)bi].id)); leaves++; { int st; long c; bound(pool[(size_t)bi], w, dec, st, c); total += c; }
    if (leaves % 2000 == 0) std::fprintf(stderr, "%d leaves, pool %zu\n", leaves, pool.size());
    return true;
  }
};
int main(int argc, char **argv) {
  std::string s = argv[0]; auto sl = s.rfind('/'); Params P((sl == std::string::npos ? "." : s.substr(0, sl)) + "/../../turner-designability/data/vienna/rna_turner2004.par"); auto a = parseSS(argv[1]), b = parseSS(argv[2]);
  Prover p(P, a, b, argc > 3 ? (unsigned)std::atoi(argv[3]) : 1, argc > 4 ? std::atol(argv[4]) : 300);
  p.addRival(std::vector<int>(a.size(), -1)); for (auto &t : {a, b}) for (int i = 0; i < (int)t.size(); i++) if (t[i] > i) { auto q = t; q[t[i]] = -1; q[i] = -1; p.addRival(q); }
  if (p.prove(Word(a.size(), 0), std::vector<char>(a.size(), 0), 0)) { std::fprintf(stderr, "evaluations %ld\n", p.total); std::printf("TREE %d\n", p.leaves); for (auto &x : p.out) std::printf("%s\n", x.c_str());
    std::printf("RIVALS %d\n", p.used); for (int k : p.order) std::printf("%d %s\n", p.pool[(size_t)k].which + 1, db(p.pool[(size_t)k].p).c_str()); }
  else std::printf("DESIGN %s\n", str(p.design).c_str());
}

// Per-target engine: find a design with a large energy gap, or refute designability with a decision tree.
//
//   turner_prover design MODEL TARGET [seconds] [seed]      best unique-optimum word found
//   turner_prover refute MODEL TARGET [seed [sites]]        decision tree (or a design, if one exists);
//                                                         with "sites": exchange moves on faces of at most that size only
//   turner_prover scan   MODEL N [minstem]                  classify all feasible targets of length N
//
// Tree format (one node per line, preorder):  P i j = split on the target pair (i,j) over the legal types,
// B i = split on the letter at i (A,C,G,U), L k = rival k.
// Build:  c++ -O3 -std=c++17 -pthread -o turner_prover turner_prover.cpp
// Author: Pomirleanu Vlad-Andrei
#include "turner2004.hpp"
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstring>
#include <functional>
#include <map>
#include <random>
#include <set>
#include <thread>
using namespace t04;

static Model parseModel(const char *s) {
  Model m;
  if (!std::strncmp(s, "turner", 6)) { m.kind = 0; if (s[6]) m.clip = std::atoi(s + 6); }  // turner<clip>
  else if (!std::strncmp(s, "wc", 2)) { m.kind = 1; m.theta = s[2] ? std::atoi(s + 2) : 3; }
  else { m.kind = 2; m.theta = s[2] ? std::atoi(s + 2) : 3; }
  return m;
}
static const int PX[6] = {0, 3, 1, 2, 2, 3}, PY[6] = {3, 0, 2, 1, 3, 2};  // letters of AU UA CG GC GU UG
static int types(const Model &m) { return m.kind == 1 ? 4 : 6; }

// Loop descriptors: type-tagged position lists; energies depend only on the letters listed.
using Loop = std::vector<int>;  // {i,j, k1,l1, k2,l2, ...}; exterior branch = {-1,-1,k,l}
static std::vector<Loop> loopsOf(const std::vector<int> &p) {
  std::vector<Loop> r;
  int n = (int)p.size();
  for (int i = 0; i < n;) { if (p[i] > i) { r.push_back({-1, -1, i, p[i]}); i = p[i] + 1; } else i++; }
  for (int i = 0; i < n; i++) if (p[i] > i) {
    Loop l{i, p[i]};
    for (int k = i + 1; k < p[i];) { if (p[k] > k) { l.push_back(k); l.push_back(p[k]); k = p[k] + 1; } else k++; }
    r.push_back(l);
  }
  std::sort(r.begin(), r.end());
  return r;
}
static int loopE(const Model &m, const std::vector<int> &w, const Loop &l) {
  auto t = [&](int a) { return m.type(w[l[a]], w[l[a + 1]]); };
  if (l[0] < 0) return m.ext(t(2));
  if (l.size() == 2) return m.hairpin(l[1] - l[0] - 1, t(0));
  if (l.size() == 4) return m.interior(l[2] - l[0] - 1, l[1] - l[3] - 1, t(0), t(2));
  int unp = l[1] - l[0] - 1, e = m.mlClose(t(0));
  for (size_t a = 2; a < l.size(); a += 2) { unp -= l[a + 1] - l[a] + 1; e += m.mlBranch(t((int)a)); }
  return e + m.mlUnp() * unp;
}

struct Rival {
  std::string s;
  std::vector<int> p;
  std::vector<std::pair<int, int>> extra;  // pairs of S that are not pairs of T
  std::vector<Loop> ds, dt;                // loops of S resp. T after cancelling common loops
  std::vector<int> need;                   // positions whose letters decide the comparison
};
static Rival makeRival(const Model &m, const std::vector<int> &p, const std::vector<int> &t, const std::vector<Loop> &lt) {
  Rival r;
  r.p = p;
  int n = (int)p.size();
  r.s.assign(n, '.');
  std::set<int> need;
  for (int i = 0; i < n; i++) if (p[i] > i) {
    r.s[i] = '('; r.s[p[i]] = ')';
    if (t[i] != p[i]) { r.extra.push_back({i, p[i]}); need.insert(i); need.insert(p[i]); }
  }
  auto ls = loopsOf(p);
  std::set_difference(ls.begin(), ls.end(), lt.begin(), lt.end(), std::back_inserter(r.ds));
  std::set_difference(lt.begin(), lt.end(), ls.begin(), ls.end(), std::back_inserter(r.dt));
  if (m.kind == 0)  // counting energies do not depend on letters
  for (auto *d : {&r.ds, &r.dt}) for (auto &l : *d) for (int x : l) if (x >= 0) need.insert(x);
  r.need.assign(need.begin(), need.end());
  return r;
}

struct Engine {
  Model m;
  std::string target;
  int n;
  std::vector<int> t;
  std::vector<Loop> lt;
  std::mt19937_64 rng;
  Zuker z;
  std::vector<Rival> pool;
  std::map<std::string, int> index;
  std::vector<std::string> tree;
  std::vector<int> design;
  int designGap = 0;
  bool localOnly = false;
  bool noU = std::getenv("NO_U") != nullptr;  // GC pairs only, A at unpaired sites
  long long nodes = 0, leaves = 0, limit = 2000000;
  std::vector<std::pair<int, int>> forcePairs;
  Engine(const Model &mm, const std::string &s, uint64_t seed) : m(mm), target(s), n((int)s.size()), t(pairTable(s)), lt(loopsOf(t)), rng(seed), z(mm, (int)s.size()) { tieState = seed * 0x9E3779B97F4A7C15ull | 1; }

  // Margin of T on w: (second best or best other) - E(T); positive iff w is a design.
  int margin(const std::vector<int> &w, Val *out = nullptr) {
    Val v = z.fold(w);
    if (out) *out = v;
    int e = evalLoops(m, w, t);
    if (e >= INF) return -INF;
    if (e > v.e1) return v.e1 - e;
    return second(v) >= INF ? INF : second(v) - e;
  }
  // Simulated annealing on the completions of a partial assignment (-1 = free).
  std::vector<int> search(const std::vector<int> &a, int steps, double temp0, int &best, int stopAt) {
    std::vector<int> w(n);
    std::vector<int> units;  // free units: pairs by left end, or single free positions
    for (int i = 0; i < n; i++) {
      if (t[i] >= 0 && t[i] < i) continue;
      if (t[i] > i) {
        if (a[i] >= 0 && a[t[i]] >= 0) { w[i] = a[i]; w[t[i]] = a[t[i]]; continue; }
        units.push_back(i);
      } else if (a[i] >= 0) w[i] = a[i]; else units.push_back(i);
    }
    auto draw = [&](int i) {
      if (t[i] > i) for (;;) {
        int q = noU ? 2 + rng() % 2 : rng() % types(m);
        if (m.kind == 0 && q >= 4 && rng() % 3) continue;
        if ((a[i] < 0 || a[i] == PX[q]) && (a[t[i]] < 0 || a[t[i]] == PY[q])) { w[i] = PX[q]; w[t[i]] = PY[q]; return; }
      }
      w[i] = noU || rng() % 2 ? 0 : rng() % 4;
    };
    for (int i : units) draw(i);
    int cur = margin(w); best = cur;
    auto bw = w;
    for (int s = 0; s < steps && !units.empty() && best < stopAt; s++) {
      auto old = w;
      draw(units[rng() % units.size()]);
      if (rng() % 4 == 0) draw(units[rng() % units.size()]);
      int mg = margin(w);
      double T = temp0 * (1.0 - (double)s / steps) + 0.5;
      if (mg >= cur || std::exp((mg - cur) / T) * 18446744073709551615.0 > (double)rng()) { cur = mg; if (cur > best) { best = cur; bw = w; } }
      else w = old;
    }
    return bw;
  }
  int status(const Rival &r, const std::vector<int> &a, int &miss) {  // 1 = kills all completions, 0 = open, -1 = useless
    miss = 0;
    for (int x : r.need) if (a[x] < 0) miss++;
    for (auto &e : r.extra) if (a[e.first] >= 0 && a[e.second] >= 0 && m.type(a[e.first], a[e.second]) < 0) return -1;
    if (miss) return 0;
    int d = 0;
    if (m.kind) { for (int i = 0; i < n; i++) d += (t[i] > i) - (r.p[i] > i); return d <= 0 ? 1 : -1; }
    for (auto &l : r.ds) d += loopE(m, a, l);
    for (auto &l : r.dt) d -= loopE(m, a, l);
    return d <= 0 ? 1 : -1;
  }
  int addRival(const std::vector<int> &p) {
    Rival r = makeRival(m, p, t, lt);
    auto it = index.find(r.s);
    if (it != index.end()) return it->second;
    pool.push_back(r);
    return index[r.s] = (int)pool.size() - 1;
  }
  bool works(const Rival &r, const std::vector<int> &w) { int miss; return status(r, w, miss) == 1; }
  // The rival itself, and the target modified only inside the span of one outermost difference.
  std::vector<std::vector<int>> hybrids(const std::vector<int> &p) {
    std::vector<std::vector<int>> out{p};
    for (int i = 0; i < n; i++) for (int j : {t[i], p[i]}) if (j > i) {
      // replace T by S on [i, j] when the interval is closed in both structures
      bool ok = true;
      for (int x = i; x <= j && ok; x++) for (int y : {t[x], p[x]}) if (y >= 0 && (y < i || y > j)) ok = false;
      if (!ok) continue;
      auto h = t; for (int x = i; x <= j; x++) h[x] = p[x];
      if (h != t && h != p) out.push_back(h);
      auto g = p; for (int x = i; x <= j; x++) g[x] = t[x];
      if (g != t && g != p) out.push_back(g);
    }
    std::sort(out.begin(), out.end()); out.erase(std::unique(out.begin(), out.end()), out.end());
    return out;
  }
  // Rivals that re-pair the sites of one face with the same number of pairs (exchange moves).
  void seedFaces(int maxSites) {
    std::vector<std::vector<int>> faces;
    std::vector<int> arcsIn;
    for (int i = -1; i < n; i++) if (i < 0 || t[i] > i) {
      std::vector<int> f; int a = i < 0 ? 0 : 1, e = i < 0 ? n : t[i];
      if (i >= 0) { f.push_back(i); f.push_back(t[i]); }
      for (int k = i + 1; k < e;) { f.push_back(k); if (t[k] > k) { f.push_back(t[k]); a++; k = t[k] + 1; } else k++; }
      std::sort(f.begin(), f.end());
      if (a >= 3 && (int)f.size() <= maxSites) { faces.push_back(f); arcsIn.push_back(a); }
    }
    for (size_t q = 0; q < faces.size(); q++) {
      auto &f = faces[q];
      auto base = t;
      for (int x : f) base[x] = -1;
      std::vector<std::pair<int, int>> st;
      // noncrossing matchings of f[lo..hi) with exactly c arcs, continued by the callback
      auto rec = [&](auto &self, int lo, int hi, int c, std::vector<int> &p, auto &&done) -> void {
        if (c == 0) { done(); return; }
        if (hi - lo < 2 * c) return;
        self(self, lo + 1, hi, c, p, done);
        for (int k = lo + 1; k < hi; k++) if (f[k] - f[lo] - 1 >= m.theta)
          for (int in = 0; in < c; in++) {
            p[f[lo]] = f[k]; p[f[k]] = f[lo];
            self(self, lo + 1, k, in, p, std::function<void()>([&] { self(self, k + 1, hi, c - 1 - in, p, std::function<void()>(done)); }));
            p[f[lo]] = p[f[k]] = -1;
          }
      };
      auto p = base;
      rec(rec, 0, (int)f.size(), arcsIn[q], p, std::function<void()>([&] { if (p != t) addRival(p); }));
    }
    std::sort(pool.begin(), pool.end(), [](const Rival &a, const Rival &b) { return a.need.size() < b.need.size(); });
    index.clear(); for (size_t k = 0; k < pool.size(); k++) index[pool[k].s] = (int)k;
  }
  bool splitPair(std::vector<int> &a, int x) {
    int i = std::min(x, t[x]), j = std::max(x, t[x]);
    tree.push_back("P " + std::to_string(i) + " " + std::to_string(j));
    for (int q = 0; q < types(m); q++) { a[i] = PX[q]; a[j] = PY[q]; bool ok = refute(a); a[i] = a[j] = -1; if (!ok) return false; }
    return true;
  }
  bool refute(std::vector<int> &a) {
    if (++nodes > limit) return false;
    int best = -1, bestMiss = 1 << 20;
    for (int k = 0; k < (int)pool.size(); k++) {
      int miss, s = status(pool[k], a, miss);
      if (s == 1) { tree.push_back("L " + std::to_string(k)); leaves++; return true; }
    }
    if (localOnly) {  // split on the face letters that decide the most rivals
      std::vector<long> score(n, 0);
      long any = 0;
      for (auto &r : pool) { int miss; if (status(r, a, miss) != 0) continue; any++; for (int y : r.need) if (a[y] < 0) score[y] += 1 << (2 * (8 - std::min(miss, 8))); }
      if (!any) { std::printf("NO LOCAL RIVAL for "); for (int i = 0; i < n; i++) std::putchar(a[i] < 0 ? '.' : baseChar(a[i])); std::puts(""); return false; }
      int x = (int)(std::max_element(score.begin(), score.end()) - score.begin());
      if (t[x] >= 0) return splitPair(a, x);
      tree.push_back("B " + std::to_string(x));
      for (int b = 0; b < 4; b++) { a[x] = b; bool ok = refute(a); a[x] = -1; if (!ok) return false; }
      return true;
    }
    bool pairsDone = true;
    for (int i = 0; i < n; i++) if (t[i] > i && a[i] < 0) pairsDone = false;
    if (!pairsDone) {  // split the target pair that brings some substructure rival closest to a decision
      int x = -1, bm = 1 << 20;
      for (auto &r : pool) {
        int miss;
        if (status(r, a, miss) != 0) continue;
        int bad = 0, first = -1;
        for (int y : r.need) if (a[y] < 0) { if (t[y] < 0) bad++; else if (first < 0) first = y; }
        if (first >= 0 && bad == 0 && miss < bm) { bm = miss; x = first; }
      }
      if (x < 0) for (int i = 0; i < n && x < 0; i++) if (a[i] < 0 && t[i] > i) x = i;
      return splitPair(a, x);
    }
    {  // rivals that use decided letters only
      std::vector<int> w(n);
      for (int i = 0; i < n; i++) w[i] = a[i] < 0 ? 4 : a[i];
      int e = evalLoops(m, w, t);
      for (int q = 0; q < 24; q++) {
        Val v = z.fold(w);
        if (v.e1 > e) break;
        auto p = pairTable(bracket(v.op, v.cl, n));
        if (p == t) { if (v.cnt == 1) break; continue; }
        int bk = -1, bn = 1 << 20;
        for (auto &h : hybrids(p)) { int k = addRival(h), miss; if (status(pool[k], a, miss) == 1 && (int)pool[k].need.size() < bn) { bk = k; bn = (int)pool[k].need.size(); } }
        if (bk >= 0) { tree.push_back("L " + std::to_string(bk)); leaves++; return true; }
      }
    }
    // Sample promising completions; each yields a rival with E(S) <= E(T).
    for (int r = 0; r < 6; r++) {
      int b;
      auto w = search(a, r < 4 ? 60 : 250, 40, b, 1);
      Val v;
      int mg = margin(w, &v);
      if (mg > 0) { design = w; designGap = mg; return false; }
      for (int q = 0; q < 8; q++) {  // several co-optimal rivals
        if (q) v = z.fold(w);
        auto p = pairTable(bracket(v.op, v.cl, n));
        if (p == t) continue;
        for (auto &h : hybrids(p)) {
          int k = addRival(h), miss, s = status(pool[k], a, miss);
          if (s == 1) { tree.push_back("L " + std::to_string(k)); leaves++; return true; }
          if (s == 0 && miss < bestMiss && works(pool[k], w)) { best = k; bestMiss = miss; }
        }
      }
    }
    for (int k = 0; k < (int)pool.size(); k++) {
      int miss, s = status(pool[k], a, miss);
      if (s == 0 && miss < bestMiss) { best = k; bestMiss = miss; }
    }
    int x = -1;
    if (best >= 0) for (int y : pool[best].need) if (a[y] < 0) { x = y; if (t[y] >= 0) break; }
    if (x < 0) for (int i = 0; i < n && x < 0; i++) if (a[i] < 0 && t[i] > i) x = i;
    if (x < 0) for (int i = 0; i < n && x < 0; i++) if (a[i] < 0) x = i;
    if (x < 0) { std::fprintf(stderr, "internal error: complete word without rival\n"); std::exit(3); }
    if (t[x] >= 0) return splitPair(a, x);
    else {
      tree.push_back("B " + std::to_string(x));
      for (int b = 0; b < 4; b++) { a[x] = b; bool ok = refute(a); a[x] = -1; if (!ok) return false; }
    }
    return true;
  }
  // Seed the pool with all proper substructures obtained by deleting a set of pairs of size <= k.
  void seedSub(int k) {
    std::vector<int> L;
    for (int i = 0; i < n; i++) if (t[i] > i) L.push_back(i);
    int P = (int)L.size();
    for (int mask = 1; mask < (1 << P); mask++) {
      if (k < P && __builtin_popcount(mask) > k && mask != (1 << P) - 1) continue;
      auto p = t;
      for (int b = 0; b < P; b++) if (mask >> b & 1) { p[t[L[b]]] = -1; p[L[b]] = -1; }
      addRival(p);
    }
  }
};

// Does some word make T strictly better than all its proper substructures?  (pairs only, so 6^P words)
static bool substructureOptimal(const Model &m, const std::string &s, std::string *wit = nullptr) {
  Engine E(m, s, 1);
  std::vector<int> L;
  for (int i = 0; i < E.n; i++) if (E.t[i] > i) L.push_back(i);
  if (L.size() > 12) return true;
  E.seedSub(99);
  std::sort(E.pool.begin(), E.pool.end(), [](const Rival &a, const Rival &b) { return a.need.size() < b.need.size(); });
  std::vector<int> a(E.n, -1);
  auto rec = [&](auto &self, size_t d) -> bool {
    for (auto &r : E.pool) { int miss; if (E.status(r, a, miss) == 1) return false; }
    if (d == L.size()) { if (wit) { auto w = a; for (int &x : w) if (x < 0) x = 0; *wit = str(w); } return true; }
    for (int q = 0; q < types(m); q++) {
      a[L[d]] = PX[q]; a[E.t[L[d]]] = PY[q];
      bool ok = self(self, d + 1);
      a[L[d]] = a[E.t[L[d]]] = -1;
      if (ok) return true;
    }
    return false;
  };
  return rec(rec, 0);
}

static int minStem(const std::string &s) {
  auto p = pairTable(s);
  int n = (int)s.size(), best = 1 << 20;
  for (int i = 0; i < n; i++) if (p[i] > i && !(i > 0 && p[i] + 1 < n && p[i - 1] == p[i] + 1)) {
    int l = 1; while (p[i + l] == p[i] - l && i + l < p[i] - l) l++;
    best = std::min(best, l);
  }
  return best;
}

static int minEnergy(const Model &m, const std::string &s) {  // over all words; pairs of one structure only
  auto t = pairTable(s);
  auto L = loopsOf(t);
  int n = (int)s.size();
  std::vector<std::vector<int>> best(n, std::vector<int>(6, 0));
  int e = 0;
  for (int i = n - 1; i >= 0; i--) if (t[i] > i) for (auto &l : L) if (l[0] == i) for (int q = 0; q < types(m); q++) {
    std::vector<int> w(n, 4);
    w[i] = PX[q]; w[t[i]] = PY[q];
    int v;
    if (l.size() == 2) v = loopE(m, w, l);
    else if (l.size() == 4) { v = INF; for (int u = 0; u < types(m); u++) { w[l[2]] = PX[u]; w[l[3]] = PY[u]; v = std::min(v, loopE(m, w, l) + best[l[2]][u]); } }
    else { v = m.mlClose(q); int unp = l[1] - l[0] - 1; for (size_t a = 2; a < l.size(); a += 2) { unp -= l[a + 1] - l[a] + 1; int b = INF; for (int u = 0; u < types(m); u++) b = std::min(b, m.mlBranch(u) + best[l[a]][u]); v += b; } v += m.mlUnp() * unp; }
    best[i][q] = v;
  }
  for (auto &l : L) if (l[0] < 0) { int b = INF; for (int u = 0; u < types(m); u++) b = std::min(b, m.ext(u) + best[l[2]][u]); e += b; }
  return e;
}
// 0 = some proper substructure always wins, 1 = designable, 2 = undesignable although no single substructure wins, 3 = open
static int classify(const Model &m, const std::string &s, std::string *wit = nullptr) {
  if (s.find('(') == std::string::npos) return 1;
  if (!substructureOptimal(m, s)) return 0;
  Engine E(m, s, 7);
  std::vector<int> a(E.n, -1);
  for (int r = 0; r < 400 && E.design.empty(); r++) { int b; auto w = E.search(a, 400, 60, b, 1); if (b > 0) E.design = w; }
  if (E.design.empty()) { E.seedSub(E.n <= 24 ? 99 : 2); if (E.refute(a)) return 2; }
  if (E.design.empty()) return 3;
  if (wit) *wit = str(E.design);
  return 1;
}

int main(int argc, char **argv) {
  if (argc >= 3 && !std::strcmp(argv[1], "literal")) {  // stems >= 2, negative energy reachable, not designable
    Model m; int n = std::atoi(argv[2]);
    std::vector<std::string> all; allStructures(n, 3, all);
    int cnt = 0;
    for (auto &s : all) if (s.find('(') != std::string::npos && minStem(s) >= 2 && minEnergy(m, s) < 0) { cnt++; int c = classify(m, s); if (c != 1) std::printf("%s minE=%d class=%d\n", s.c_str(), minEnergy(m, s), c); }
    std::printf("n=%d targets with stems>=2 and reachable negative energy: %d\n", n, cnt);
    return 0;
  }
  if (argc >= 3 && !std::strcmp(argv[1], "stackinsert")) {  // does inserting a stacked pair ever destroy designability?
    Model m; int N = std::atoi(argv[2]);
    long long tested = 0, bad = 0;
    for (int n = 9; n <= N; n++) {
      std::vector<std::string> all; allStructures(n, 3, all);
      std::atomic<size_t> next{0}; std::atomic<long long> t{0}, b{0};
      std::vector<std::thread> th;
      for (int k = 0; k < 10; k++) th.emplace_back([&] {
        for (size_t q; (q = next++) < all.size();) {
          auto &s = all[q];
          if (s.find('(') == std::string::npos || classify(m, s) != 1) continue;
          auto p = pairTable(s);
          for (int i = 0; i < n; i++) if (p[i] > i && !(i > 0 && p[i] + 1 < n && p[i - 1] == p[i] + 1)) {  // outermost pair of a helix
            std::string x = s.substr(0, i) + "(" + s.substr(i, p[i] - i + 1) + ")" + s.substr(p[i] + 1);
            t++;
            if (classify(m, x) != 1) { b++; std::printf("DESTROYED %s -> %s\n", s.c_str(), x.c_str()); }
          }
        }
      });
      for (auto &x : th) x.join();
      tested += t; bad += b;
    }
    std::printf("stack insertion, targets up to n=%d: %lld insertions, %lld lose designability\n", N, tested, bad);
    return 0;
  }
  std::string cmd = argc > 1 ? argv[1] : "";
  if (cmd == "design" && argc >= 4) {
    Model m = parseModel(argv[2]);
    double sec = argc > 4 ? std::atof(argv[4]) : 5;
    uint64_t seed = argc > 5 ? std::atoll(argv[5]) : 1;
    int T = 8;
    std::vector<std::pair<int, std::string>> res(T, {-INF, ""});
    std::vector<std::thread> th;
    for (int k = 0; k < T; k++) th.emplace_back([&, k] {
      Engine E(m, argv[3], seed * 1000 + k);
      auto t0 = std::chrono::steady_clock::now();
      std::vector<int> a(E.n, -1);
      while (std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count() < sec) {
        int b;
        auto w = E.search(a, 3000, 60, b, INF);
        if (b > res[k].first) res[k] = {b, str(w)};
      }
    });
    for (auto &x : th) x.join();
    auto r = *std::max_element(res.begin(), res.end());
    std::printf("%s\n%s margin=%d energy=%d\n", argv[3], r.second.c_str(), r.first, evalLoops(m, word(r.second), pairTable(argv[3])));
    return 0;
  }
  if (cmd == "refute" && argc >= 4) {
    Model m = parseModel(argv[2]);
    Engine E(m, argv[3], argc > 4 ? std::atoll(argv[4]) : 1);
    int P = 0; for (int i = 0; i < E.n; i++) P += E.t[i] > i;
    if (argc > 5) { E.localOnly = true; E.seedFaces(std::atoi(argv[5])); }
    else if (m.kind == 0) E.seedSub(P <= 9 ? 99 : 2);
    std::vector<int> a(E.n, -1);
    bool ok = E.refute(a);
    if (!ok) {
      if (!E.design.empty()) std::printf("DESIGN %s margin=%d\n", str(E.design).c_str(), E.designGap);
      else std::printf("LIMIT nodes=%lld\n", E.nodes);
      return 1;
    }
    // Keep only the rivals that occur.
    std::map<int, int> ren;
    for (auto &x : E.tree) if (x[0] == 'L') { int k = std::atoi(x.c_str() + 2); if (!ren.count(k)) { int v = (int)ren.size(); ren[k] = v; } }
    std::vector<int> inv(ren.size());
    for (auto &kv : ren) inv[kv.second] = kv.first;
    std::printf("TARGET %s\nRIVALS %zu\n", argv[3], inv.size());
    for (int k : inv) std::printf("%s\n", E.pool[k].s.c_str());
    std::printf("TREE %zu leaves=%lld types=%d\n", E.tree.size(), E.leaves, types(m));
    for (auto &x : E.tree) { if (x[0] == 'L') std::printf("L %d\n", ren[std::atoi(x.c_str() + 2)]); else std::printf("%s\n", x.c_str()); }
    return 0;
  }
  if (cmd == "subopt" && argc >= 4) { std::string w; bool ok = substructureOptimal(parseModel(argv[2]), argv[3], &w); std::printf("%d %s\n", ok, w.c_str()); return 0; }
  if (cmd == "scan" && argc >= 4) {
    // For every target of length N with stems >= minstem that beats its proper substructures on some word: design or refute.
    Model m = parseModel(argv[2]);
    int n = std::atoi(argv[3]), ms = argc > 4 ? std::atoi(argv[4]) : 2;
    std::vector<std::string> all, todo;
    allStructures(n, m.theta, all);
    for (auto &s : all) if (s.find('(') != std::string::npos && minStem(s) >= ms) todo.push_back(s);
    std::atomic<size_t> next{0};
    std::vector<std::string> out(todo.size());
    std::vector<std::thread> th;
    for (int k = 0; k < 10; k++) th.emplace_back([&] {
      for (size_t q; (q = next++) < todo.size();) {
        if (!substructureOptimal(m, todo[q])) { out[q] = "trivial"; continue; }
        Engine E(m, todo[q], 7);
        std::vector<int> a(E.n, -1);
        for (int r = 0; r < 400 && E.design.empty(); r++) { int b; auto w = E.search(a, 400, 60, b, 1); if (b > 0) { E.design = w; E.designGap = b; } }
        if (!E.design.empty()) { out[q] = "designable " + str(E.design); continue; }
        E.seedSub(E.n <= 24 ? 99 : 2);
        if (E.refute(a)) out[q] = "UNDESIGNABLE leaves=" + std::to_string(E.leaves);
        else if (!E.design.empty()) out[q] = "designable " + str(E.design);
        else out[q] = "OPEN";
      }
    });
    for (auto &x : th) x.join();
    std::map<std::string, int> cnt;
    for (size_t q = 0; q < todo.size(); q++) {
      cnt[out[q].substr(0, out[q].find(' '))]++;
      if (out[q][0] == 'U' || out[q][0] == 'O') std::printf("%s %s minE-feasible\n", todo[q].c_str(), out[q].c_str());
    }
    std::printf("n=%d minstem=%d targets=%zu", n, ms, todo.size());
    for (auto &kv : cnt) std::printf(" %s=%d", kv.first.c_str(), kv.second);
    std::printf("\n");
    return 0;
  }
  std::fprintf(stderr, "usage: turner_prover design|refute|subopt|scan MODEL ...\n");
  return 2;
}

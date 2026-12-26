// Decision trees that prove: no word has the target as its unique optimum (Full Turner 2004).
//
//   full_refute [-d0|-d2] TARGET [SEED [GAP [LIMIT]]]      LIMIT: largest number of term evaluations at a leaf
//
// The tree splits on the letters of target pairs and of unpaired target sites.  Every leaf names a rival structure that
// is compatible with all words reaching the leaf and satisfies E(rival) < E(target) + GAP for all of them (GAP = 1 by
// default).  Letters that are still open enter through the maximum (terms of the rival) or minimum (terms of the target) of
// each loop term.  Output: TREE leaves / one node per line in preorder (P i j, B i, L k) / RIVALS / one structure per line.
// If a design is found instead, it is printed.
// Build:  c++ -O3 -std=c++17 -pthread -o full_refute full_refute.cpp        Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include <functional>
#include <random>
#include <set>
#include <unordered_map>
using namespace ft;

struct Item { char k; int i, j, p, q; bool operator<(const Item &o) const { return std::tie(k, i, j, p, q) < std::tie(o.k, o.i, o.j, o.p, o.q); } bool operator==(const Item &o) const { return !(*this < o) && !(o < *this); } };
static std::vector<Item> items(const std::vector<int> &p) {
  std::vector<Item> r; int n = (int)p.size();
  for (int i = 0; i < n;) if (p[i] > i) { r.push_back({'e', i, p[i], 0, 0}); i = p[i] + 1; } else i++;
  for (int i = 0; i < n; i++) if (p[i] > i) {
    std::vector<int> br; for (int k = i + 1; k < p[i];) if (p[k] > k) br.push_back(k), k = p[k] + 1; else k++;
    if (br.empty()) r.push_back({'h', i, p[i], 0, 0});
    else if (br.size() == 1) r.push_back({'i', i, p[i], br[0], p[br[0]]});
    else { r.push_back({'c', i, p[i], 0, 0}); for (int k : br) r.push_back({'b', k, p[k], 0, 0}); }
  }
  return r;
}
static std::vector<int> sites(const Item &t, int n) {
  std::set<int> s{t.i, t.j};
  auto add = [&](int x) { if (x >= 0 && x < n) s.insert(x); };
  if (t.k == 'e' || t.k == 'b') { add(t.i - 1); add(t.j + 1); }
  if (t.k == 'c') { add(t.i + 1); add(t.j - 1); }
  if (t.k == 'h') { int l = t.j - t.i - 1; if (l == 3 || l == 4 || l == 6) for (int x = t.i; x <= t.j; x++) add(x); else { add(t.i + 1); add(t.j - 1); } }
  if (t.k == 'i') { add(t.p); add(t.q); if (t.p - t.i > 1 && t.j - t.q > 1) { add(t.i + 1); add(t.j - 1); add(t.p - 1); add(t.q + 1); } }
  return {s.begin(), s.end()};
}
struct Rival { std::vector<int> p; std::vector<std::pair<int, int>> fresh; std::vector<Item> gain, loss; std::vector<std::vector<int>> gs, ls; std::vector<int> vars; int id = -1; };

struct Prover {
  Model m; std::vector<int> t; int n, gap; std::mt19937 g; std::vector<Item> ti; std::vector<int> var;  // var: representative site of each site (left end of target pair)
  std::vector<Rival> pool; std::set<std::vector<int>> known; std::vector<std::string> out; int leaves = 0, used = 0; long limit = 96, total = 0, distinct = 0; size_t maxOpen = 4; std::set<std::pair<Item, std::string>> seen; Word design; std::vector<int> order;
  Prover(const Params &P, int d, const std::vector<int> &t_, unsigned seed, int gp) : m(P, d), t(t_), n((int)t_.size()), gap(gp), g(seed), ti(items(t_)) { for (int i = 0; i < n; i++) var.push_back(t[i] < 0 ? i : std::min(i, t[i])); }
  int eval(const Item &x, const Word &w) const {
    switch (x.k) { case 'e': return m.ext(w, x.i, x.j); case 'h': return m.hairpin(w, x.i, x.j); case 'i': return m.interior(w, x.i, x.j, x.p, x.q); case 'c': return m.mlClose(w, x.i, x.j); default: return m.mlBranch(w, x.i, x.j); }
  }
  void addRival(const std::vector<int> &p) {
    if (p == t || !known.insert(p).second) return;
    Rival r; r.p = p; auto a = items(p); auto b = ti;
    for (auto &x : a) { auto it = std::find(b.begin(), b.end(), x); if (it == b.end()) r.gain.push_back(x); else b.erase(it); }
    r.loss = b; std::set<int> v;
    for (auto &x : r.gain) { r.gs.push_back(sites(x, n)); for (int s : r.gs.back()) v.insert(s); }
    for (auto &x : r.loss) { r.ls.push_back(sites(x, n)); for (int s : r.ls.back()) v.insert(s); }
    for (int i = 0; i < n; i++) if (p[i] > i && t[i] != p[i]) r.fresh.push_back({i, p[i]});
    r.vars.assign(v.begin(), v.end()); pool.push_back(r);
  }
  // extreme value of a term; open sites of a target pair must stay legal for the term itself (types outside are skipped)
  static int legalTerm(const Item &x, const Word &w) { return TYPE[w[x.i]][w[x.j]] >= 0 && (x.k != 'i' || TYPE[w[x.p]][w[x.q]] >= 0); }
  int extreme(const Item &x, const std::vector<int> &s, Word &w, const std::vector<char> &dec, bool hi, long &cost) const {
    std::vector<int> open; for (int a : s) if (!dec[a]) open.push_back(a);
    int best = hi ? -INF : INF; long c = 1L << (2 * open.size()); cost += c;
    if (open.size() > maxOpen) return hi ? INF : -INF;
    Word sv; for (int a : open) sv.push_back(w[a]);
    for (long k = 0; k < c; k++) { for (size_t a = 0; a < open.size(); a++) w[open[a]] = (k >> (2 * a)) & 3; if (!legalTerm(x, w)) continue; int e = eval(x, w); best = hi ? std::max(best, e) : std::min(best, e); }
    for (size_t a = 0; a < open.size(); a++) w[open[a]] = sv[a];
    return best;
  }
  // upper bound of E(rival) - E(target); INF if a new pair is open or illegal (-1 in `state` if illegal)
  int bound(const Rival &r, Word &w, const std::vector<char> &dec, int &state, long &cost) const {
    state = 0; cost = 0;
    for (auto &f : r.fresh) { if (dec[f.first] && dec[f.second]) { if (TYPE[w[f.first]][w[f.second]] < 0) { state = -1; return INF; } } else state = 1; }
    long v = 0;
    for (size_t k = 0; k < r.gain.size(); k++) { int e = extreme(r.gain[k], r.gs[k], w, dec, true, cost); if (std::abs(e) >= INF) return INF; v += e; }
    for (size_t k = 0; k < r.loss.size(); k++) { int e = extreme(r.loss[k], r.ls[k], w, dec, false, cost); if (std::abs(e) >= INF) return INF; v -= e; }
    return (int)v;
  }
  // the kernel evaluates equal terms with equal decided letters only once
  void note(const Rival &r, const Word &w, const std::vector<char> &dec) {
    auto one = [&](const Item &x, const std::vector<int> &s, char tag) {
      std::string k(1, tag); long c = 1; for (int a : s) { k += dec[a] ? LET[w[a]] : '.'; if (!dec[a]) c *= 4; }
      if (seen.insert({x, k}).second) distinct += c;
    };
    for (size_t k = 0; k < r.gain.size(); k++) one(r.gain[k], r.gs[k], '+');
    for (size_t k = 0; k < r.loss.size(); k++) one(r.loss[k], r.ls[k], '-');
  }
  void setVar(Word &w, int i) { if (t[i] < 0) w[i] = (uint8_t)(g() % 4); else { int c = (int)(g() % 6); w[i] = (uint8_t)TX[c]; w[t[i]] = (uint8_t)TY[c]; } }
  // margin of the target on a complete word: min over all other structures of E(S) - E(T); the best rival is added to the pool
  int margin(const Word &w, std::vector<int> *rival) {
    Subopt s(m, w); int e = evalSS(m, w, t), lo = s.f.q[0].a;
    if (lo == e && s.f.q[0].b > e) return s.f.q[0].b - e;
    if (rival) { s.run(0, 20); for (auto &x : s.out) if (x.second != t) { *rival = x.second; addRival(x.second); break; } if (s.out.size() >= 20) {} }
    return lo - e;
  }
  std::vector<Word> hard(const Word &w0, const std::vector<char> &dec, int count) {  // completions that are good for the target
    std::vector<int> fr; for (int i = 0; i < n; i++) if (!dec[i] && var[i] == i) fr.push_back(i);
    std::vector<Word> r;
    for (int c = 0; c < count; c++) {
      Word w = w0; for (int i : fr) setVar(w, i);
      std::vector<int> rv; int v = margin(w, &rv);
      for (int it = 0; it < (fr.empty() ? 0 : 12 + 4 * (int)fr.size()); it++) { Word o = w; setVar(w, fr[g() % fr.size()]); int v2 = margin(w, &rv); if (v2 >= v) v = v2; else w = o; }
      if (v >= gap) { design = w; return r; }
      r.push_back(w); if (fr.empty()) break;
    }
    return r;
  }
  bool prove(Word w, std::vector<char> dec, int depth) {
    // closing rival: prefer cheap checks
    int bi = -1; long bc = LONG_MAX;
    auto scan = [&](size_t from) { for (size_t k = from; k < pool.size(); k++) { int st; long c; int b = bound(pool[k], w, dec, st, c); if (st == 0 && b < gap && c <= limit) { long key = c * 4 - (pool[k].id >= 0 ? 2 : 0); if (key < bc) { bc = key; bi = (int)k; } } } };
    scan(0);
    if (bi < 0) {
      size_t old = pool.size(); auto H = hard(w, dec, depth < 3 ? 12 : 5); if (!design.empty()) return false;
      scan(old);
      if (bi < 0) {
        // the rival that beats most of the hard completions, then the variable that matters most for it
        int br = -1; double bs = -1e18;
        for (size_t k = 0; k < pool.size(); k++) {
          const Rival &r = pool[k]; int kills = 0;
          for (auto &h : H) { if (!compat(h, r.p)) continue; int v = 0; for (auto &x : r.gain) v += eval(x, h); for (auto &x : r.loss) v -= eval(x, h); kills += v < gap; }
          if (!kills) continue;
          std::set<int> open; for (int s : r.vars) if (!dec[s]) open.insert(var[s]); for (auto &f : r.fresh) { if (!dec[f.first]) open.insert(var[f.first]); if (!dec[f.second]) open.insert(var[f.second]); }
          if (open.empty()) continue;
          double s = kills * 3. / (double)H.size() - 1.0 * (double)open.size(); if (s > bs) { bs = s; br = (int)k; }
        }
        if (br < 0) { std::fprintf(stderr, "no rival at depth %d\n", depth); std::exit(3); }
        const Rival r = pool[(size_t)br]; std::set<int> open;
        for (auto &f : r.fresh) { if (!dec[f.first]) open.insert(var[f.first]); if (!dec[f.second]) open.insert(var[f.second]); }
        if (open.empty()) for (int s : r.vars) if (!dec[s]) open.insert(var[s]);
        int bv = -1; double bq = -1e18;
        for (int v : open) {  // number of completions of this variable that close the node or kill the rival's bound most
          auto d2 = dec; d2[v] = 1; if (t[v] >= 0) d2[t[v]] = 1; double q = t[v] >= 0 ? -1 : 0; int nb = t[v] >= 0 ? 6 : 4;
          for (int c = 0; c < nb; c++) { Word x = w; if (t[v] >= 0) { x[v] = (uint8_t)TX[c]; x[t[v]] = (uint8_t)TY[c]; } else x[v] = (uint8_t)c;
            double sc = 400; for (size_t k = 0; k < pool.size(); k++) { int st; long co; int b = bound(pool[k], x, d2, st, co); if (st < 0) continue; if (st == 0) sc = std::min(sc, (double)std::max(b, gap - 1)); else if (b < INF) sc = std::min(sc, b + 100.); }
            q -= sc / nb; }
          if (q > bq) { bq = q; bv = v; }
        }
        int v = bv; dec[v] = 1; if (t[v] >= 0) dec[t[v]] = 1;
        out.push_back(t[v] >= 0 ? "P " + std::to_string(v) + " " + std::to_string(t[v]) : "B " + std::to_string(v));
        // order of the branches: AU UA CG GC GU UG and A C G U
        static const int ord[6] = {4, 5, 0, 1, 2, 3};
        for (int c = 0; c < (t[v] >= 0 ? 6 : 4); c++) { Word x = w; if (t[v] >= 0) { x[v] = (uint8_t)TX[ord[c]]; x[t[v]] = (uint8_t)TY[ord[c]]; } else x[v] = (uint8_t)c; if (!prove(x, dec, depth + 1)) return false; }
        return true;
      }
    }
    if (pool[(size_t)bi].id < 0) { pool[(size_t)bi].id = used++; order.push_back(bi); }
    out.push_back("L " + std::to_string(pool[(size_t)bi].id)); leaves++; { int st; long c; bound(pool[(size_t)bi], w, dec, st, c); total += c; note(pool[(size_t)bi], w, dec); }
    if (leaves % 2000 == 0) std::fprintf(stderr, "%d leaves, pool %zu\n", leaves, pool.size());
    return true;
  }
};
int main(int argc, char **argv) {
  int d = 2; std::vector<std::string> A; std::string self = argv[0];
  std::string dir = self.rfind('/') == std::string::npos ? "." : self.substr(0, self.rfind('/'));
  for (int i = 1; i < argc; i++) { std::string s = argv[i]; if (s == "-d0") d = 0; else if (s == "-d2") d = 2; else A.push_back(s); }
  Params P(dir + "/../data/vienna/rna_turner2004.par"); auto t = parseSS(A[0]);
  Prover p(P, d, t, A.size() > 1 ? (unsigned)std::atoi(A[1].c_str()) : 1, A.size() > 2 ? std::atoi(A[2].c_str()) : 1);
  if (A.size() > 3) { p.limit = std::atol(A[3].c_str()); while ((1L << (2 * p.maxOpen)) < p.limit) p.maxOpen++; }
  // structures obtained by deleting pairs are always in the pool
  { std::vector<int> op; for (int i = 0; i < (int)t.size(); i++) if (t[i] > i) op.push_back(i); int k = (int)op.size(); if (k <= 8) for (int s = 0; s + 1 < 1 << k; s++) { auto q = t; for (int b = 0; b < k; b++) if (!(s >> b & 1)) { q[t[op[b]]] = -1; q[op[b]] = -1; } p.addRival(q); } }
  if (p.prove(Word(t.size(), 0), std::vector<char>(t.size(), 0), 0)) {
    std::fprintf(stderr, "evaluations %ld, distinct %ld\n", p.total, p.distinct); std::printf("TREE %d\n", p.leaves); for (auto &s : p.out) std::printf("%s\n", s.c_str());
    std::printf("RIVALS %d\n", p.used); for (int k : p.order) std::printf("%s\n", db(p.pool[(size_t)k].p).c_str());
  } else std::printf("DESIGN %s margin %d\n", str(p.design).c_str(), p.margin(p.design, nullptr));
}

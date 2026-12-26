// Joint-bound decision-tree refuter for one motif (Full Turner 2004, -d2, interior loops <= 30, unique MFE).
//
// The tree splits on target variables (a pair: 6 values, order AU UA CG GC GU UG; an unpaired site: order A C G U).  A leaf names a rival motif that
// is compatible with every word reaching the leaf and satisfies E(rival) <= E(motif) + thr for all of them (thr = 0: no unique MFE; -1: no MFE at all).
// The energy difference is a sum of loop terms.  Terms that share open variables are maximized jointly as long as at most `joint` letter
// combinations are needed, otherwise separately; both give an upper bound.  Rivals come from exact folds of words that are good for the motif.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include "motif.hpp"
#include <atomic>
#include <chrono>
namespace prover {
using namespace ft;
struct Item { char k; int i, j, p, q; bool operator==(const Item &o) const { return k == o.k && i == o.i && j == o.j && p == o.p && q == o.q; } };
struct Group { std::vector<std::pair<int, Item>> t; std::vector<int> vars; };
struct Rival { std::vector<int> p; std::vector<std::pair<int, int>> fresh; std::vector<Group> g; std::set<int> vars; int id = -1; };
enum Status { REFUTED, DESIGNED, TIMEOUT };

struct Prover {
  const Model &m; fast::Motif mo; int n, thr; long joint; double limit; std::mt19937 g; fast::Folder f; std::vector<int> var; std::vector<Rival> pool; std::set<std::vector<int>> known;
  std::vector<std::string> out; long leaves = 0, nodes = 0; int used = 0; std::vector<int> order; std::string design; int designMargin = 0; std::chrono::steady_clock::time_point t0; const std::atomic<bool> *stop = nullptr;  // set by another thread: give up
  Prover(const Model &m_, const std::string &text, unsigned seed, double seconds, long joint_ = 20000, int thr_ = 0)
      : m(m_), mo(fast::parseMotif(text[0] == 'R' ? text.substr(1) : text, text[0] == 'R')), n((int)mo.p.size()), thr(thr_), joint(joint_), limit(seconds), g(seed), f(m_), t0(std::chrono::steady_clock::now()) { for (int i = 0; i < n; i++) var.push_back(mo.p[i] < 0 ? i : std::min(i, mo.p[i])); }
  double elapsed() const { if (stop && *stop) return 1e9; return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); }
  std::vector<Item> items(const std::vector<int> &p) const {
    std::vector<Item> r; if (mo.shape.root) for (int i = 0; i < n;) { if (p[i] > i) { r.push_back({'e', i, p[i], 0, 0}); i = p[i] + 1; } else i++; }
    for (int i = 0; i < n; i++) if (p[i] > i && !mo.shape.leaf[i]) { std::vector<int> br; for (int k = i + 1; k < p[i];) if (p[k] > k) br.push_back(k), k = p[k] + 1; else k++;
      if (br.empty()) r.push_back({'h', i, p[i], 0, 0}); else if (br.size() == 1) r.push_back({'i', i, p[i], br[0], p[br[0]]}); else { r.push_back({'c', i, p[i], 0, 0}); for (int k : br) r.push_back({'b', k, p[k], 0, 0}); } }
    return r; }
  std::vector<int> sites(const Item &t) const {
    std::set<int> s{t.i, t.j}; auto add = [&](int x) { if (x >= 0 && x < n) s.insert(x); };
    if (t.k == 'e' || t.k == 'b') { add(t.i - 1); add(t.j + 1); } if (t.k == 'c') { add(t.i + 1); add(t.j - 1); }
    if (t.k == 'h') { int l = t.j - t.i - 1; if (l == 3 || l == 4 || l == 6) for (int x = t.i; x <= t.j; x++) add(x); else { add(t.i + 1); add(t.j - 1); } }
    if (t.k == 'i') { add(t.p); add(t.q); if (t.p - t.i > 1 && t.j - t.q > 1) { add(t.i + 1); add(t.j - 1); add(t.p - 1); add(t.q + 1); } }
    return {s.begin(), s.end()}; }
  int eval(const Item &x, const Word &w) const { switch (x.k) { case 'e': return m.ext(w, x.i, x.j); case 'h': return m.hairpin(w, x.i, x.j); case 'i': return m.interior(w, x.i, x.j, x.p, x.q); case 'c': return m.mlClose(w, x.i, x.j); default: return m.mlBranch(w, x.i, x.j); } }
  void addRival(const std::vector<int> &p) {
    if (p == mo.p || !known.insert(p).second) return; Rival r; r.p = p; auto a = items(p), b = items(mo.p); std::vector<std::pair<int, Item>> t;
    for (auto &x : a) { auto it = std::find(b.begin(), b.end(), x); if (it == b.end()) t.push_back({1, x}); else b.erase(it); } for (auto &x : b) t.push_back({-1, x});
    std::map<std::vector<int>, Group> by; for (auto &x : t) { std::set<int> v; for (int s : sites(x.second)) v.insert(var[s]); std::vector<int> k(v.begin(), v.end()); by[k].vars = k; by[k].t.push_back(x); r.vars.insert(k.begin(), k.end()); }
    for (auto &x : by) r.g.push_back(x.second);
    for (int i = 0; i < n; i++) if (p[i] > i && mo.p[i] != p[i]) { r.fresh.push_back({i, p[i]}); r.vars.insert(var[i]); r.vars.insert(var[p[i]]); }
    pool.push_back(r); }
  int size(int v) const { return mo.p[v] < 0 ? 4 : 6; }
  void put(Word &w, int v, int c) const { static const int ord[6] = {4, 5, 0, 1, 2, 3}; if (mo.p[v] < 0) w[v] = (uint8_t)c; else { w[v] = (uint8_t)TX[ord[c]]; w[mo.p[v]] = (uint8_t)TY[ord[c]]; } }
  int maxGroup(const Group &q, Word &w, const std::vector<char> &dec) const {
    std::vector<int> o; for (int v : q.vars) if (!dec[v]) o.push_back(v); Word sv = w; int best = -INF; long N = 1; for (int v : o) N *= size(v);
    for (long c = 0; c < N; c++) { long x = c; for (int v : o) { put(w, v, (int)(x % size(v))); x /= size(v); } int e = 0; for (auto &t : q.t) e += t.first * eval(t.second, w); best = std::max(best, e); }
    w = sv; return best; }
  // upper bound of E(rival) - E(motif) over all words that agree with the decided variables; state 1: a new pair is open, -1: illegal
  int bound(const Rival &r, Word &w, const std::vector<char> &dec, int &state, long J) const {
    state = 0; for (auto &x : r.fresh) { if (dec[var[x.first]] && dec[var[x.second]]) { if (TYPE[w[x.first]][w[x.second]] < 0) { state = -1; return INF; } } else state = 1; }
    std::vector<Group> a = r.g; auto opts = [&](const std::vector<int> &v) { double s = 1; for (int x : v) if (!dec[x]) s *= size(x); return s; };
    for (bool ch = true; ch;) { ch = false; double bs = 1e18; size_t bi = 0, bj = 0; std::vector<int> bu;
      for (size_t i = 0; i < a.size(); i++) for (size_t j = i + 1; j < a.size(); j++) { bool sh = false; for (int v : a[i].vars) if (!dec[v] && std::binary_search(a[j].vars.begin(), a[j].vars.end(), v)) sh = true; if (!sh) continue;
        std::vector<int> u; std::set_union(a[i].vars.begin(), a[i].vars.end(), a[j].vars.begin(), a[j].vars.end(), std::back_inserter(u)); double s = opts(u); if (s <= J && s < bs) bs = s, bi = i, bj = j, bu = u; }
      if (!bu.empty()) { a[bi].vars = bu; a[bi].t.insert(a[bi].t.end(), a[bj].t.begin(), a[bj].t.end()); a.erase(a.begin() + (long)bj); ch = true; } }
    long v = 0; for (auto &q : a) { if (opts(q.vars) > 1e6) return INF; v += maxGroup(q, w, dec); } return (int)v; }
  int margin(const Word &w, bool learn) { int e = fast::evalMotif(m, w, mo.p, mo.shape); auto r = f.fold(w, mo.shape); int v = r.a == e ? (r.b >= INF ? 9999 : r.b - r.a) : r.a - e; if (learn && v <= thr) { std::vector<int> p = mo.p; for (int k = 0; k < 50 && p == mo.p; k++) p = f.trace(g); addRival(p); } return v; }
  // words that are good for the motif and agree with the decided variables; stops at a design
  std::vector<Word> hard(const Word &w0, const std::vector<char> &dec, int count) {
    std::vector<int> fr; for (int i = 0; i < n; i++) if (var[i] == i && !dec[i]) fr.push_back(i); std::vector<Word> r;
    for (int c = 0; c < count && elapsed() < limit; c++) { Word w = w0; for (int v : fr) put(w, v, mo.p[v] < 0 && g() % 2 ? 0 : (int)(g() % size(v))); int v = margin(w, false); double T = 60;
      for (int it = 0; it < (fr.empty() ? 0 : 60 + 25 * (int)fr.size()); it++) { if ((it & 31) == 0 && elapsed() > limit) break; Word o = w; int q = fr[g() % fr.size()]; put(w, q, (int)(g() % size(q))); int x = margin(w, false); if (x >= v || g() / 4294967296. < std::exp((x - v) / T)) v = x; else w = o; T = std::max(2., T * .97); if (v > thr) { design = str(w); designMargin = v; return r; } }
      margin(w, true); r.push_back(w); if (fr.empty()) break; }
    return r; }
  // quick search for a design by annealing; true if one is found
  bool search(int steps) {
    auto U = [&] { return g() / 4294967296.; }; auto setv = [&](Word &w, int i) { if (mo.p[i] < 0) w[i] = U() < .6 ? 0 : g() % 4; else { int b = std::min(i, mo.p[i]), c = (int)(U() < .5 ? g() % 2 : g() % 6); w[b] = TX[c]; w[mo.p[b]] = TY[c]; } };
    for (int done = 0; done < steps && elapsed() < limit;) { Word w(n); for (int i = 0; i < n; i++) if (mo.p[i] < 0 || mo.p[i] > i) setv(w, i); int v = margin(w, false); double T = 80; if (v > 0) { design = str(w); designMargin = v; return true; }
      for (int it = 0; it < 1000 && done < steps; it++, done++) { if ((it & 31) == 0 && elapsed() > limit) return false; Word o = w; for (int c = 1 + (int)(g() % 2); c--;) setv(w, (int)(g() % n)); int x = margin(w, false); if (x >= v || U() < std::exp((x - v) / T)) v = x; else w = o; T = std::max(3., T * .995); if (v > 0) { design = str(w); designMargin = v; return true; } } }
    return false; }
  Status prove(Word w, std::vector<char> dec, int depth) {
    nodes++; if (elapsed() > limit) return TIMEOUT;
    auto close = [&](size_t from) { for (long J : {std::min(400L, joint), joint}) for (size_t k = from; k < pool.size(); k++) { int st; if (bound(pool[k], w, dec, st, J) <= thr && st == 0) return (int)k; if ((k & 7) == 0 && elapsed() > limit) return -1; } return -1; };
    int b = close(0);
    if (b < 0) { size_t old = pool.size(); auto H = hard(w, dec, depth < 2 ? 12 : 4); if (!design.empty()) return DESIGNED; if (elapsed() > limit) return TIMEOUT; b = close(old);
      if (b < 0) { std::set<int> cand; std::vector<std::pair<int, int>> kills;
        for (size_t k = 0; k < pool.size(); k++) { int c = 0; for (auto &h : H) { bool ok = true; for (auto &x : pool[k].fresh) ok &= TYPE[h[x.first]][h[x.second]] >= 0; if (!ok) continue; int e = 0; for (auto &q : pool[k].g) for (auto &t : q.t) e += t.first * eval(t.second, h); c += e <= thr; } if (c) kills.push_back({-c, (int)k}); }
        std::sort(kills.begin(), kills.end()); if (kills.size() > 12) kills.resize(12); for (auto &k : kills) for (int v : pool[(size_t)k.second].vars) if (!dec[v]) cand.insert(v);
        if (cand.empty()) return TIMEOUT;
        int bv = -1; double best = 1e18; for (int v : cand) { if (elapsed() > limit) return TIMEOUT; auto d = dec; d[v] = 1; double s = 0; for (int c = 0; c < size(v); c++) { Word x = w; put(x, v, c); double lo = 500; for (auto &k : kills) { int st; int q = bound(pool[(size_t)k.second], x, d, st, std::min(400L, joint)); if (st < 0) continue; lo = std::min(lo, std::max(0., (double)q) + (st ? 60. : 0.)); } s += lo; } s /= size(v); if (s < best) best = s, bv = v; }
        out.push_back("V " + std::to_string(bv)); dec[bv] = 1; for (int c = 0; c < size(bv); c++) { Word x = w; put(x, bv, c); Status s = prove(x, dec, depth + 1); if (s != REFUTED) return s; } return REFUTED; } }
    if (pool[(size_t)b].id < 0) { pool[(size_t)b].id = used++; order.push_back(b); } out.push_back("L " + std::to_string(pool[(size_t)b].id)); leaves++; return REFUTED; }
  Status run(int steps) {  // quick search, then the tree
    if (search(steps)) return DESIGNED; if (elapsed() > limit) return TIMEOUT;
    std::vector<int> op; for (int i = 0; i < n; i++) if (mo.p[i] > i && !mo.shape.leaf[i] && (mo.shape.root || i)) op.push_back(i);
    for (int s = 0; op.size() <= 8 && s + 1 < 1 << op.size(); s++) { auto q = mo.p; for (size_t b = 0; b < op.size(); b++) if (!(s >> b & 1)) { q[mo.p[op[b]]] = -1; q[op[b]] = -1; } bool ok = true;  // motifs obtained by deleting pairs
      for (int i = 0; i < n; i++) if (q[i] > i && !mo.shape.leaf[i]) { int br = 0, u = 0; for (int k = i + 1; k < q[i];) if (q[k] > k) br++, k = q[k] + 1; else u++, k++; ok &= (br || u >= 3) && (br != 1 || u <= 30); } if (ok) addRival(q); }
    return prove(Word(n, 0), std::vector<char>(n, 0), 0); }
  std::string text(const std::vector<int> &q) const { std::string s; for (int i = 0; i < n; i++) s += mo.shape.leaf[i] == 1 ? '[' : mo.shape.leaf[i] ? ']' : q[i] < 0 ? '.' : q[i] > i ? '(' : ')'; return s; }
  std::string certificate() const { std::string s = std::string("MOTIF ") + (mo.shape.root ? "R" : "") + mo.text + "\nTREE " + std::to_string(out.size()) + "\n"; for (auto &x : out) s += x + "\n"; s += "RIVALS " + std::to_string(used) + "\n"; for (int k : order) s += text(pool[(size_t)k].p) + "\n"; return s; }
};
}  // namespace prover

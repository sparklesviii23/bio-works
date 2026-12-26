// Reduction from NAE-3-SAT (monotone, repeated variables allowed) to targets.
//
// A "line" is a stack of arcs.  The face inside the t-th arc of a line carries
// either a cluster of unpaired sites (entry DOT) or a bridge arc that starts
// two new lines (entry BR).  All lines are forced to be C/G, all bridges A/U
// and all unpaired sites A, up to symmetry.
#pragma once
#include "rna.hpp"
#include <array>
#include <functional>
#include <random>

struct Entry { bool br = false; std::vector<Entry> u, d; int id = -1; };  // id: main element or -1

struct Params { int l = 3, r = 0; int pad = 0; bool fill = false; };  // cluster sizes left/right, pad periods, filler hairpins

struct Formula { int n; std::vector<std::array<int,3>> cl; };

inline bool nae_ok(const Formula& f, unsigned a) {
  for (auto& c : f.cl) { int x = a >> c[0] & 1, y = a >> c[1] & 1, z = a >> c[2] & 1; if (x == y && y == z) return false; }
  return true;
}
inline int nae_solve(const Formula& f) { for (unsigned a = 0; a < (1u << f.n); a++) if (nae_ok(f, a)) return a; return -1; }

struct Layout {
  Formula f; int m, n, E, B, H, len;
  std::vector<int> lev;                       // level of each element: clauses, then V_0 N_0 V_1 N_1 ...
  int K(int c) const { return c; }
  int V(int v) const { return m + 2 * v; }
  int Ne(int v) const { return m + 2 * v + 1; }
  explicit Layout(const Formula& g) : f(g) {
    m = f.cl.size(); n = f.n; E = m + 2 * n; B = 4 * m + 6 * n + 2; H = B + 6 * n; len = H + 1;
    lev.resize(E);
    for (int c = 0; c < m; c++) lev[K(c)] = 2 * (c + 1);
    for (int v = 0; v < n; v++) lev[V(v)] = B + 6 * v, lev[Ne(v)] = B + 6 * v + 2;
  }
  // does side s (0 = first line, 1 = second line) of element e carry dots at offset t?
  bool dot(int e, int s, int t) const {
    if (t % 2) return true;
    if (e < m) {
      auto& c = f.cl[e];
      if (lev[e] + t == lev[Ne(c[0])]) return true;
      return lev[e] + t == lev[V(s == 0 ? c[1] : c[2])];
    }
    if (t == 2) return true;
    int v = (e - m) / 2; bool neg = (e - m) % 2;
    for (int c = 0; c < m; c++) if (lev[K(c)] + t == lev[e]) {
      auto& q = f.cl[c];
      if (neg ? q[0] == v : (q[1] == v || q[2] == v)) return true;
    }
    return false;
  }
  std::vector<Entry> line(int e, int s) const {
    std::vector<Entry> r(len);
    for (int t = 1; t <= len; t++) if (!dot(e, s, t)) { r[t-1].br = true; r[t-1].u.resize(1); r[t-1].d.resize(1); }
    return r;
  }
  std::vector<Entry> spine() const {
    std::vector<Entry> s(H + 1);
    for (int e = 0; e < E; e++) { Entry& x = s[lev[e] - 1]; x.br = true; x.id = e; x.u = line(e, 0); x.d = line(e, 1); }
    return s;
  }
};

// Rendering.  Labels: direction of each line (C or G), orientation of each bridge.
struct Render {
  Params p; std::string t, w;
  std::function<int(int)> orient, flip;       // main element -> 0/1 ; id=-1 for dummies
  static char comp(char c) { return c == 'C' ? 'G' : c == 'G' ? 'C' : c == 'A' ? 'U' : 'A'; }
  void dots(int k) { t.append(k, '.'); w.append(k, 'A'); }
  void hairpin(char x) { t += '('; w += x; dots(p.l); t += ')'; w += comp(x); }
  void line(const std::vector<Entry>& es, char x, size_t i = 0) {
    if (i == es.size()) return;
    t += '('; w += x;
    const Entry& e = es[i];
    if (!e.br) { dots(p.l); line(es, x, i + 1); if (i + 1 < es.size()) dots(p.r); }
    else {
      int o = orient(e.id), s = flip(e.id);
      char y = s ? comp(x) : x;
      if (p.fill) hairpin(comp(x));
      t += '('; w += o ? 'U' : 'A';
      if (p.fill) hairpin(y);
      line(e.u, y); line(e.d, comp(y));
      if (p.fill) hairpin(comp(y));
      t += ')'; w += o ? 'A' : 'U';
      if (p.fill) hairpin(x);
      line(es, x, i + 1);
    }
    t += ')'; w += comp(x);
  }
  void padding() {                             // dotless stack below the exterior face: G G A G G A ...
    std::string a; for (int i = 0; i < p.pad; i++) a += "GGA";
    t.append(a.size(), '('); w += a; t.append(a.size(), ')');
    for (int i = (int)a.size() - 1; i >= 0; i--) w += comp(a[i]);
  }
  void build(const std::vector<Entry>& spine) { t.clear(); w.clear(); padding(); dots(p.l); line(spine, 'C'); }
};
inline std::vector<int> enc(const std::string& w) { std::vector<int> r; for (char c : w) r.push_back(c == 'A' ? 0 : c == 'C' ? 1 : c == 'G' ? 2 : 3); return r; }

// labels of a satisfying assignment: orientation and flip of every main element
inline void labels(const Layout& L, unsigned a, std::vector<int>& o, std::vector<int>& s) {
  o.assign(L.E, 0); s.assign(L.E, 0);
  for (int v = 0; v < L.n; v++) { o[L.V(v)] = a >> v & 1; o[L.Ne(v)] = !o[L.V(v)]; }
  for (int c = 0; c < L.m; c++) { auto& q = L.f.cl[c]; int A = a >> q[0] & 1, Bb = a >> q[1] & 1, C = a >> q[2] & 1;
    if (A != Bb) { s[c] = 0; o[c] = !Bb; } else { s[c] = 1; o[c] = !C; } }
}

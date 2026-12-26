// Clauses from validated rivals, for the targets of the reduction.
//
// Every clause comes from an explicit second structure that is checked from
// scratch: it arises from the target by an exchange, has no crossing, respects
// the minimum span, has at least as many pairs as the target, and differs from
// it.  Every design of the target therefore satisfies all clauses.
#pragma once
#include "reduction.hpp"
#include <chrono>
#include <fstream>
#include <map>
#include <set>
#include <sstream>
#include <unistd.h>

struct Win { std::string T; std::vector<std::string> R; };
static std::map<std::string, Win> load(const char* f) {
  std::map<std::string, Win> w; std::ifstream in(f); std::string n, t; int k;
  while (in >> n >> t >> k) { Win x; x.T = t; x.R.resize(k); for (auto& r : x.R) in >> r; w[n] = x; } return w;
}

struct E;                                               // entry with sites
using Ln = std::vector<E>;
struct E { bool br = false; int L = 0, R = 0; std::vector<int> c; int f[4][8]; // fillers: L, samples..., R
  std::vector<std::vector<int>> fl; int p = 0, q = 0; Ln u, d; int id = -1; };

struct Build {
  int theta, K; Params P; std::string t; std::vector<int> ext;
  std::vector<int> cluster() { std::vector<int> s; for (int i = 0; i < P.l; i++) { if (i % (theta + 1) == theta && (int)s.size() < K) s.push_back(t.size()); t += '.'; } return s; }
  std::vector<int> filler() { std::vector<int> v; if (!P.fill) return v; v.push_back(t.size()); t += '('; auto c = cluster(); v.insert(v.end(), c.begin(), c.end()); v.push_back(t.size()); t += ')'; return v; }
  Ln line(const std::vector<Entry>& es, size_t i = 0) {
    Ln out; if (i == es.size()) return out;
    E e; e.br = es[i].br; e.id = es[i].id; e.L = t.size(); t += '('; Ln rest;
    if (!e.br) { e.c = cluster(); rest = line(es, i + 1); if (i + 1 < es.size()) t.append(P.r, '.'); }
    else { e.fl.push_back(filler()); e.p = t.size(); t += '('; e.fl.push_back(filler()); e.u = line(es[i].u); e.d = line(es[i].d); e.fl.push_back(filler()); e.q = t.size(); t += ')'; e.fl.push_back(filler()); rest = line(es, i + 1); }
    e.R = t.size(); t += ')'; out.push_back(e); for (auto& x : rest) out.push_back(std::move(x)); return out;
  }
};

struct Cnf {
  const Build& B; std::vector<int> p; int n, theta; bool wob; int nv; std::vector<std::vector<int>> cl; std::map<std::pair<int,int>, int> g; long rivals = 0, rejected = 0;
  std::set<std::vector<int>> seen;
  Cnf(const Build& b, bool w) : B(b), p(partners(b.t)), n(b.t.size()), theta(b.theta), wob(w), nv(2 * (int)b.t.size()) {
    for (int i = 0; i < n; i++) if (p[i] > i) for (int a = 0; a < 4; a++) for (int c = 0; c < 4; c++) if (!comp(a, c)) cl.push_back({L(i,a,0), L(i,a,1), L(p[i],c,0), L(p[i],c,1)});
  }
  bool comp(int a, int b) const { return a + b == 3 || (wob && ((a == 2 && b == 3) || (a == 3 && b == 2))); }
  int L(int i, int a, int b) const { int v = 2 * i + 1 + b; int bit = b ? (a & 1) : (a >> 1); return bit ? -v : v; }
  int gate(int i, int j) { auto it = g.find({i, j}); if (it != g.end()) return it->second; int v = ++nv; g[{i, j}] = v;
    for (int a = 0; a < 4; a++) for (int b = 0; b < 4; b++) if (comp(a, b)) cl.push_back({L(i,a,0), L(i,a,1), L(j,b,0), L(j,b,1), v}); return v; }
  // validated rival: remove target arcs, add arcs
  bool add(const std::vector<int>& rem, std::vector<std::pair<int,int>> ad) {
    std::vector<int> q = p; std::set<int> rs;
    for (int i : rem) { if (q[i] < 0) { rejected++; return false; } rs.insert(std::min(i, p[i])); q[p[i]] = -1; q[i] = -1; }
    std::vector<std::pair<int,int>> fresh; int removed = rs.size();
    for (auto& a : ad) { if (a.first > a.second) std::swap(a.first, a.second); if (q[a.first] >= 0 || q[a.second] >= 0 || a.second - a.first <= theta) { rejected++; return false; } q[a.first] = a.second; q[a.second] = a.first; if (p[a.first] != a.second) fresh.push_back(a); }
    if ((int)ad.size() < removed || fresh.empty()) { rejected++; return false; }
    std::vector<int> st; for (int i = 0; i < n; i++) { if (q[i] > i) st.push_back(i); else if (q[i] >= 0) { if (st.empty() || st.back() != q[i]) { rejected++; return false; } st.pop_back(); } }
    std::vector<int> c; for (auto& a : fresh) c.push_back(-gate(a.first, a.second)); std::sort(c.begin(), c.end());
    if (seen.insert(c).second) { cl.push_back(c); rivals++; } return true;
  }
  void window(const Win& w, const std::vector<int>& site) {
    if (site.size() != w.T.size()) { fprintf(stderr, "window size %zu %zu\n", site.size(), w.T.size()); exit(4); }
    auto pt = partners(w.T); std::vector<int> rem; for (size_t i = 0; i < site.size(); i++) if (pt[i] > (int)i) { rem.push_back(site[i]); if (p[site[i]] != site[pt[i]]) { fprintf(stderr, "window target mismatch\n"); exit(5); } }
    for (auto& r : w.R) { auto q = partners(r); std::vector<std::pair<int,int>> a; for (size_t i = 0; i < q.size(); i++) if (q[i] > (int)i) a.push_back({site[i], site[q[i]]}); add(rem, a); }
  }
  int solve(const std::vector<int>& assume, std::vector<int>& w) {
    const char* td = getenv("TMPDIR"); std::string f = std::string(td ? td : ".") + "/stress_" + std::to_string(getpid()) + ".cnf";
    { std::ofstream o(f); o << "p cnf " << nv << " " << cl.size() + assume.size() << "\n"; for (auto& c : cl) { for (int x : c) o << x << " "; o << "0\n"; } for (int x : assume) o << x << " 0\n"; }
    FILE* q = popen((std::string(getenv("CADICAL")) + " -q " + f).c_str(), "r"); std::vector<char> val(nv + 1, 0); int res = -1; static char line[1 << 16];
    while (fgets(line, sizeof line, q)) { if (line[0] == 's') res = strstr(line, "UNSAT") ? 0 : 1; else if (line[0] == 'v') { std::istringstream is(line + 1); int x; while (is >> x) if (x > 0) val[x] = 1; } }
    pclose(q); unlink(f.c_str()); w.assign(n, 0); if (res == 1) for (int i = 0; i < n; i++) w[i] = val[2*i+1] * 2 + val[2*i+2]; return res;
  }
};

static std::vector<int> prt(const E& e, int t) { return {e.L, -1, e.c[0], -1, e.c[1], -1, e.c[t], -1, -1, e.R}; }
static std::vector<int> prf(const std::vector<int>& f, int t) { return {f[0], -1, f[1], -1, f[2], -1, f[1 + t], -1, -1, f.back()}; }
static std::vector<int> cat(std::initializer_list<std::vector<int>> l) { std::vector<int> r; for (auto& x : l) r.insert(r.end(), x.begin(), x.end()); return r; }

struct Gen {
  Cnf& C; std::map<std::string, Win>& W; std::string tag; int K;
  void line(const Ln& l, const std::vector<int>* ext) {
    for (size_t i = 0; i < l.size(); i++) {
      const E& e = l[i];
      if (!e.br) for (int t = 2; t < K; t++) C.window(W["port" + tag], prt(e, t));
      if (i == 0 && ext) for (int a : *ext) for (int b : e.c) C.window(W["start" + tag], {-1, a, -1, e.L, -1, b, -1, -1, e.R});
      if (i == 0) { if (e.br) exit(6); continue; }
      const E& b = l[i - 1];                            // previous entry has a cluster when needed
      if (!b.br && !e.br) for (int x : b.c) for (int y : e.c) C.window(W["dot" + tag], {b.L, -1, x, -1, e.L, -1, y, -1, -1, e.R, -1, b.R});
      if (e.br) {
        std::vector<int> a7 = {-1, b.c[0], -1, b.c[1], -1, b.c[2], -1}; const E& nx = l[i + 1];
        if (tag == "0") {
          C.window(W["down0"], {b.L, -1, b.c[0], -1, e.L, -1, e.R, -1, b.R});
          C.window(W["up0"], cat({a7, {e.L, -1}, prt(nx, 2), {e.R}}));
          C.window(W["ebl0"], cat({a7, {e.L, e.p}, prt(e.u[0], 2), prt(e.d[0], 2), {e.q, -1}, prt(nx, 2), {e.R}}));
        } else {
          auto h1 = prf(e.fl[0], 2), h4 = prf(e.fl[1], 2), h5 = prf(e.fl[2], 2), h2 = prf(e.fl[3], 2), U = prt(e.u[0], 2), D = prt(e.d[0], 2), X = prt(nx, 2);
          for (auto& f : e.fl) for (int t = 2; t < K; t++) C.window(W["port1"], prf(f, t));
          C.window(W["down1"], cat({{b.L, -1, b.c[0], -1, e.L}, h1, {-1, e.R, -1, b.R}}));
          C.window(W["a1"], cat({a7, {e.L}, h1, {-1, e.R}}));
          C.window(W["b1"], cat({a7, {e.L}, h1, {-1}, h2, {-1, e.R}}));
          C.window(W["c1"], cat({a7, {e.L}, h1, {-1}, h2, X, {e.R}}));
          C.window(W["d1"], cat({a7, {e.L}, h1, {e.p}, h4, {-1, e.q}, h2, X, {e.R}}));
          C.window(W["d2"], cat({a7, {e.L}, h1, {e.p}, h4, U, {-1, e.q}, h2, X, {e.R}}));
          C.window(W["d3"], cat({a7, {e.L}, h1, {e.p}, h4, U, D, {-1, e.q}, h2, X, {e.R}}));
          C.window(W["d4"], cat({a7, {e.L}, h1, {e.p}, h4, U, D, h5, {-1, e.q}, h2, X, {e.R}}));
        }
        line(e.u, nullptr); line(e.d, nullptr);
      }
    }
  }
  // swap rivals for all pairs of bridges that see each other
  void swaps(const Ln& sp) {
    for (size_t a = 0; a < sp.size(); a++) if (sp[a].br) for (size_t b = a + 1; b < sp.size(); b++) if (sp[b].br) {
      int D = b - a; const E &x = sp[a], &y = sp[b];
      for (const Ln* lx : {&x.u, &x.d}) for (const Ln* ly : {&y.u, &y.d}) {
        if ((int)lx->size() < D || (int)ly->size() < D || (*lx)[D-1].br || (*ly)[D-1].br) continue;
        int z = (*lx)[D-1].c[0], z2 = (*ly)[D-1].c[0]; std::vector<int> rem = {x.p, y.p};
        for (int i = 0; i < D; i++) { rem.push_back((*lx)[i].L); rem.push_back((*ly)[i].L); rem.push_back(sp[a + 1 + i].L); }
        std::vector<std::pair<int,int>> R = {{x.q, z2}, {z, y.q}}, Lq = {{x.p, z2}, {z, y.p}};
        for (int i = 0; i < D; i++) {
          R.push_back({sp[a + D - i].L, (*ly)[i].L}); R.push_back({(*lx)[i].R, (*ly)[D-1-i].R}); R.push_back({(*lx)[i].L, sp[a + 1 + i].R});
          Lq.push_back({(*lx)[i].R, sp[a + 1 + i].L}); Lq.push_back({(*lx)[i].L, (*ly)[D-1-i].L}); Lq.push_back({(*ly)[i].R, sp[a + D - i].R});
        }
        if (!C.add(rem, R) || !C.add(rem, Lq)) { fprintf(stderr, "invalid swap rival\n"); exit(7); }
      }
    }
  }
};


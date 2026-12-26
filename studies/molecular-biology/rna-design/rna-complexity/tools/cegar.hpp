// Exact designability by counterexample-guided search: a SAT solver proposes
// letters, the exact interval program returns a rival, and the rival becomes a
// clause.  No structural theory is used.  'x' marks a site that never pairs.
#pragma once
#include "rna.hpp"
#include <map>
#include <set>
#include <fstream>
#include <sstream>
#include <unistd.h>

struct Cegar {
  Model m; std::string t, tt; std::vector<int> p; int n;
  int nv = 0; std::vector<std::string> cls; std::map<std::pair<int,int>, int> gate;
  std::vector<int> w; std::string cad, tmp; long iters = 0;
  int W5[5][5];
  std::vector<int> f; std::string rs;
  int hi(int i) const { return 2 * i + 1; } int lo(int i) const { return 2 * i + 2; }
  void add(const std::vector<int>& c) { std::string s; for (int x : c) s += std::to_string(x) + " "; cls.push_back(s + "0\n"); }
  Cegar(const Model& mm, const std::string& tg, const std::string& cadical) : m(mm), t(tg), cad(cadical) {
    n = t.size(); tt = t; for (char& c : tt) if (c == 'x') c = '.'; p = partners(tt); nv = 2 * n; w.assign(n, 4);
    memset(W5, 0, sizeof W5); for (int a = 0; a < 4; a++) for (int b = 0; b < 4; b++) W5[a][b] = m.w[a][b];
    char buf[64]; snprintf(buf, 64, "cegar_%d.cnf", getpid()); const char* td = getenv("TMPDIR"); tmp = std::string(td ? td : ".") + "/" + buf;
    for (int i = 0; i < n; i++) if (p[i] > i) for (int a = 0; a < 4; a++) for (int b = 0; b < 4; b++) if (!m.w[a][b] || p[i] - i <= m.theta) add({L(i, a, 0), L(i, a, 1), L(p[i], b, 0), L(p[i], b, 1)});
  }
  // literal that is false exactly when bit b of site i agrees with letter a
  int L(int i, int a, int b) const { int v = b ? lo(i) : hi(i); int bit = b ? (a & 1) : (a >> 1); return bit ? -v : v; }
  int g(int i, int j) { auto it = gate.find({i, j}); if (it != gate.end()) return it->second; int v = ++nv; gate[{i, j}] = v;
    for (int a = 0; a < 4; a++) for (int b = 0; b < 4; b++) if (m.w[a][b]) add({L(i, a, 0), L(i, a, 1), L(j, b, 0), L(j, b, 1), v}); return v; }
  bool solve() {
    { std::ofstream o(tmp); o << "p cnf " << nv << " " << cls.size() << "\n"; for (auto& c : cls) o << c; }
    std::string cmd = cad + " -q " + tmp; FILE* q = popen(cmd.c_str(), "r"); char line[65536]; bool sat = false;
    std::vector<char> val(nv + 1, 0);
    while (fgets(line, sizeof line, q)) { if (line[0] == 's') sat = strstr(line, "UNSAT") == nullptr; else if (line[0] == 'v') { std::istringstream is(line + 1); int x; while (is >> x) if (x > 0) val[x] = 1; } }
    pclose(q); if (!sat) return false;
    for (int i = 0; i < n; i++) w[i] = t[i] == 'x' ? 4 : val[hi(i)] * 2 + val[lo(i)]; return true;
  }
  int N, target;
  int arc(int i, int j) const { int s = W5[w[i]][w[j]]; return (!s || j - i <= m.theta) ? -1 : s * N + (p[i] == j ? 0 : 1); }
  bool design() {
    N = n + 1; target = 0; for (int i = 0; i < n; i++) if (p[i] > i) target += W5[w[i]][w[p[i]]] * N;
    f.assign((size_t)N * N, 0);
    for (int i = n - 1; i >= 0; i--) { int* fi = &f[(size_t)i * N]; const int* h = fi + N; for (int j = i + 1; j <= n; j++) fi[j] = h[j];
      for (int k = i + 1; k < n; k++) { int a = arc(i, k); if (a < 0) continue; int b = a + h[k]; const int* fk = &f[(size_t)(k + 1) * N]; for (int j = k + 1; j <= n; j++) { int v = b + fk[j]; if (v > fi[j]) fi[j] = v; } } }
    return f[n] == target;
  }
  void trace() { rs.assign(n, '.'); std::vector<std::pair<int,int>> st{{0, n}};
    while (!st.empty()) { auto [i, j] = st.back(); st.pop_back(); if (i >= j) continue; int v = f[(size_t)i * N + j]; if (!v) continue;
      // prefer keeping target arcs
      if (p[i] > i && p[i] < j) { int a = arc(i, p[i]); if (a + f[(size_t)(i + 1) * N + p[i]] + f[(size_t)(p[i] + 1) * N + j] == v) { rs[i] = '('; rs[p[i]] = ')'; st.push_back({i + 1, p[i]}); st.push_back({p[i] + 1, j}); continue; } }
      if (v == f[(size_t)(i + 1) * N + j]) { st.push_back({i + 1, j}); continue; }
      for (int k = i + 1; k < j; k++) { int a = arc(i, k); if (a >= 0 && a + f[(size_t)(i + 1) * N + k] + f[(size_t)(k + 1) * N + j] == v) { rs[i] = '('; rs[k] = ')'; st.push_back({i + 1, k}); st.push_back({k + 1, j}); break; } } } }
  // split the exchange into components linked by shared sites or crossings
  int learn() {
    auto q = partners(rs); std::vector<std::pair<int,int>> A, D;
    for (int i = 0; i < n; i++) { if (q[i] > i && p[i] != q[i]) A.push_back({i, q[i]}); if (p[i] > i && q[i] != p[i]) D.push_back({i, p[i]}); }
    int a = A.size(), d = D.size(); std::vector<int> u(a + d); for (int i = 0; i < a + d; i++) u[i] = i;
    auto find = [&](int x) { while (u[x] != x) x = u[x] = u[u[x]]; return x; };
    auto touch = [](std::pair<int,int> x, std::pair<int,int> y) { if (x.first == y.first || x.first == y.second || x.second == y.first || x.second == y.second) return true; return (x.first < y.first && y.first < x.second && x.second < y.second) || (y.first < x.first && x.first < y.second && y.second < x.second); };
    for (int i = 0; i < a; i++) for (int j = 0; j < d; j++) if (touch(A[i], D[j])) u[find(i)] = find(a + j);
    std::map<int, std::pair<int, std::vector<int>>> comp;
    for (int i = 0; i < a; i++) { auto& c = comp[find(i)]; c.first += W5[w[A[i].first]][w[A[i].second]]; c.second.push_back(i); }
    for (int j = 0; j < d; j++) comp[find(a + j)].first -= W5[w[D[j].first]][w[D[j].second]];
    int added = 0;
    for (auto& kv : comp) if (kv.second.first >= 0 && !kv.second.second.empty()) {
      std::vector<int> c;
      if (m.w[2][3] && m.w[0][3] != m.w[2][3]) { // weighted: forbid this score pattern only
        for (int i : kv.second.second) for (int s : {A[i].first, A[i].second}) { c.push_back(L(s, w[s], 0)); c.push_back(L(s, w[s], 1)); }
        for (int j = 0; j < d; j++) if (find(a + j) == kv.first) for (int s : {D[j].first, D[j].second}) { c.push_back(L(s, w[s], 0)); c.push_back(L(s, w[s], 1)); }
        std::sort(c.begin(), c.end()); c.erase(std::unique(c.begin(), c.end()), c.end());
      } else for (int i : kv.second.second) c.push_back(-g(A[i].first, A[i].second));
      add(c); added++; }
    return added;
  }
  // returns true with a design in w, or false when the target is undesignable
  bool run(bool verbose = false) {
    while (true) { if (!solve()) { unlink(tmp.c_str()); return false; } iters++;
      if (design()) { unlink(tmp.c_str()); return true; } trace(); if (!learn()) { fprintf(stderr, "no component\n"); exit(3); }
      if (verbose && iters % 200 == 0) { fprintf(stderr, "iter %ld clauses %zu\n", iters, cls.size()); } }
  }
};

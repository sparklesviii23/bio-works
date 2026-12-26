// Full Turner 2004 nearest-neighbour model (ViennaRNA parameter file rna_turner2004.par), exact integer
// energies in dcal/mol, with dangle convention -d2 (default) or -d0.
//
//   * loop energies, structure evaluation
//   * one dynamic program over an arbitrary semiring with the unambiguous McCaskill decomposition
//     (Q, Qb, Qm, Qm1); instances: two lowest energies (Zuker, with multiplicity), partition function,
//     partition function with the expected distance to a target (ensemble defect)
//
// Specification: ../FULL_MODEL.md.   Author: Pomirleanu Vlad-Andrei
#pragma once
#include <algorithm>
#include <array>
#include <climits>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <map>
#include <sstream>
#include <string>
#include <vector>

namespace ft {

using Word = std::vector<uint8_t>;  // letters A C G U = 0 1 2 3
static const char LET[5] = "ACGU";
static const double RT = 61.63207755;  // dcal/mol: 310.15 K * 1.98717 cal/(mol K) / 10
static const int INF = 100000000;

// pair types CG GC GU UG AU UA = 0..5, -1 = no pair
static const int TYPE[4][4] = {{-1, -1, -1, 4}, {-1, -1, 0, -1}, {-1, 1, -1, 2}, {5, -1, 3, -1}};
static const int REV[6] = {1, 0, 3, 2, 5, 4};
static const int TX[6] = {1, 2, 2, 3, 0, 3}, TY[6] = {2, 1, 3, 2, 3, 0};

struct Params {
  int stack[6][6];
  int mmH[6][4][4], mmI[6][4][4], mm1n[6][4][4], mm23[6][4][4], mmM[6][4][4], mmE[6][4][4];
  int d5[6][4], d3[6][4];
  int i11[6][6][4][4], i21[6][6][4][4][4], i22[6][6][4][4][4][4];
  int hp[31], bu[31], il[31];
  int mlBase, mlClosing, mlIntern, ninio, maxNinio, termAU;
  std::map<std::string, int> special;  // triloops, tetraloops, hexaloops with closing pair

  static std::string strip(const std::string &s) {
    std::string r;
    for (size_t k = 0; k < s.size();) {
      if (s.compare(k, 2, "/*") == 0) { size_t e = s.find("*/", k); k = e == std::string::npos ? s.size() : e + 2; }
      else r += s[k++];
    }
    return r;
  }
  explicit Params(const std::string &file) {
    std::ifstream in(file);
    if (!in) { std::fprintf(stderr, "cannot read %s\n", file.c_str()); std::exit(2); }
    std::map<std::string, std::vector<int>> sec;
    std::string line, cur;
    while (std::getline(in, line)) {
      if (line.compare(0, 2, "##") == 0) continue;
      if (line.compare(0, 1, "#") == 0) { std::istringstream h(line.substr(1)); h >> cur; continue; }
      std::istringstream t(strip(line));
      std::string a;
      if (cur == "Hexaloops" || cur == "Tetraloops" || cur == "Triloops") {
        int e; if (t >> a >> e) special[a] = e;
      } else while (t >> a) sec[cur].push_back(a == "INF" ? INF : std::atoi(a.c_str()));
    }
    auto need = [&](const char *k, size_t n) -> std::vector<int> & {
      if (sec[k].size() != n) { std::fprintf(stderr, "section %s: %zu entries, expected %zu\n", k, sec[k].size(), n); std::exit(2); }
      return sec[k];
    };
    auto &st = need("stack", 49);
    for (int a = 0; a < 6; a++) for (int b = 0; b < 6; b++) stack[a][b] = st[a * 7 + b];
    auto mm = [&](const char *k, int (*m)[4][4], bool clip) {
      auto &v = need(k, 175);
      for (int a = 0; a < 6; a++) for (int x = 0; x < 4; x++) for (int y = 0; y < 4; y++) {
        int e = v[a * 25 + (x + 1) * 5 + y + 1];
        m[a][x][y] = clip && e > 0 ? 0 : e;
      }
    };
    mm("mismatch_hairpin", mmH, false); mm("mismatch_internal", mmI, false); mm("mismatch_internal_1n", mm1n, false);
    mm("mismatch_internal_23", mm23, false); mm("mismatch_multi", mmM, true); mm("mismatch_exterior", mmE, true);
    auto &v5 = need("dangle5", 35), &v3 = need("dangle3", 35);
    for (int a = 0; a < 6; a++) for (int x = 0; x < 4; x++) {
      d5[a][x] = std::min(0, v5[a * 5 + x + 1]); d3[a][x] = std::min(0, v3[a * 5 + x + 1]);
    }
    auto &v11 = need("int11", 49 * 25), &v21 = need("int21", 49 * 125), &v22 = need("int22", 36 * 256);
    for (int a = 0; a < 6; a++) for (int b = 0; b < 6; b++)
      for (int x = 0; x < 4; x++) for (int y = 0; y < 4; y++) {
        i11[a][b][x][y] = v11[(a * 7 + b) * 25 + (x + 1) * 5 + y + 1];
        for (int z = 0; z < 4; z++) {
          i21[a][b][x][y][z] = v21[(a * 7 + b) * 125 + (x + 1) * 25 + (y + 1) * 5 + z + 1];
          for (int u = 0; u < 4; u++) i22[a][b][x][y][z][u] = v22[(a * 6 + b) * 256 + x * 64 + y * 16 + z * 4 + u];
        }
      }
    auto &h = need("hairpin", 31), &b = need("bulge", 31), &i = need("internal", 31);
    for (int k = 0; k < 31; k++) hp[k] = h[k], bu[k] = b[k], il[k] = i[k];
    auto &ml = need("ML_params", 6), &nn = need("NINIO", 3), &mi = need("Misc", 4);
    mlBase = ml[0]; mlClosing = ml[2]; mlIntern = ml[4]; ninio = nn[0]; maxNinio = nn[2]; termAU = mi[2];
  }
};

// Extension beyond 30 sites, as in ViennaRNA: (int)(107.856 ln(l/30)).  The Lean model uses the exact integer
// function floor(floor(1869 log2(l/30)) / 25), which is equal for 31 <= l <= 5198 (check_full_params.py).
inline int logExt(int l) { return (int)(107.856 * std::log(l / 30.)); }

struct Model {
  const Params &P;
  int dangles = 2;
  int maxloop = INT_MAX;  // ViennaRNA's folding routines use 30; the model has no limit
  explicit Model(const Params &p, int d = 2, int m = INT_MAX) : P(p), dangles(d), maxloop(m) {}

  static int type(const Word &w, int i, int j) { return TYPE[w[i]][w[j]]; }
  static bool can(const Word &w, int i, int j) { return j - i > 3 && TYPE[w[i]][w[j]] >= 0; }
  int au(int t) const { return t > 1 ? P.termAU : 0; }
  static int init(const int *t, int l) { return l <= 30 ? t[l] : t[30] + logExt(l); }

  int hairpin(const Word &w, int i, int j) const {
    int l = j - i - 1, t = type(w, i, j), e = init(P.hp, l);
    if (l == 3 || l == 4 || l == 6) {
      std::string s;
      for (int k = i; k <= j; k++) s += LET[w[k]];
      auto it = P.special.find(s);
      if (it != P.special.end()) return it->second;
    }
    if (l == 3) return e + au(t);
    return e + P.mmH[t][w[i + 1]][w[j - 1]];
  }
  int interior(const Word &w, int i, int j, int k, int l) const {
    int a = k - i - 1, b = j - l - 1, t = type(w, i, j), u = REV[type(w, k, l)];
    int hi = std::max(a, b), lo = std::min(a, b);
    if (hi == 0) return P.stack[t][u];
    if (lo == 0) return init(P.bu, hi) + (hi == 1 ? P.stack[t][u] : au(t) + au(u));
    int si = w[i + 1], sj = w[j - 1], sk = w[k - 1], sl = w[l + 1];
    if (hi == 1) return P.i11[t][u][si][sj];
    if (lo == 1 && hi == 2) return a == 1 ? P.i21[t][u][si][sl][sj] : P.i21[u][t][sl][si][sk];
    if (lo == 2 && hi == 2) return P.i22[t][u][si][sk][sl][sj];
    int e = init(P.il, a + b) + std::min(P.maxNinio, (hi - lo) * P.ninio);
    if (lo == 1) return e + P.mm1n[t][si][sj] + P.mm1n[u][sl][sk];
    if (lo == 2 && hi == 3) return e + P.mm23[t][si][sj] + P.mm23[u][sl][sk];
    return e + P.mmI[t][si][sj] + P.mmI[u][sl][sk];
  }
  int mlClose(const Word &w, int i, int j) const {
    int t = REV[type(w, i, j)];
    return P.mlClosing + P.mlIntern + au(t) + (dangles ? P.mmM[t][w[j - 1]][w[i + 1]] : 0);
  }
  int mlBranch(const Word &w, int i, int j) const {
    int t = type(w, i, j);
    return P.mlIntern + au(t) + (dangles ? P.mmM[t][w[i - 1]][w[j + 1]] : 0);
  }
  int ext(const Word &w, int i, int j) const {
    int t = type(w, i, j), n = (int)w.size(), e = au(t);
    if (!dangles) return e;
    if (i > 0 && j + 1 < n) return e + P.mmE[t][w[i - 1]][w[j + 1]];
    if (i > 0) return e + P.d5[t][w[i - 1]];
    if (j + 1 < n) return e + P.d3[t][w[j + 1]];
    return e;
  }
};

// ---------- structures ----------
inline Word parseWord(const std::string &s) {
  Word w;
  for (char c : s) { const char *p = std::strchr(LET, c == 'T' ? 'U' : c); if (!p || !*p) { std::fprintf(stderr, "bad letter %c\n", c); std::exit(2); } w.push_back((uint8_t)(p - LET)); }
  return w;
}
inline std::string str(const Word &w) { std::string s; for (int c : w) s += LET[c]; return s; }
inline std::vector<int> parseSS(const std::string &s) {
  std::vector<int> p(s.size(), -1), st;
  for (int i = 0; i < (int)s.size(); i++) {
    if (s[i] == '(') st.push_back(i);
    else if (s[i] == ')') { if (st.empty()) { std::fprintf(stderr, "unbalanced\n"); std::exit(2); } p[i] = st.back(); p[st.back()] = i; st.pop_back(); }
  }
  if (!st.empty()) { std::fprintf(stderr, "unbalanced\n"); std::exit(2); }
  return p;
}
inline std::string db(const std::vector<int> &p) { std::string s; for (int i = 0; i < (int)p.size(); i++) s += p[i] < 0 ? '.' : p[i] > i ? '(' : ')'; return s; }
inline bool compat(const Word &w, const std::vector<int> &p) {
  if (w.size() != p.size()) return false;
  for (int i = 0; i < (int)p.size(); i++) if (p[i] > i && !Model::can(w, i, p[i])) return false;
  return true;
}
// energy from the pair table, loop by loop (no dynamic programming)
inline int evalSS(const Model &m, const Word &w, const std::vector<int> &p) {
  int n = (int)p.size(), e = 0;
  for (int i = 0; i < n;) if (p[i] > i) { e += m.ext(w, i, p[i]); i = p[i] + 1; } else i++;
  for (int i = 0; i < n; i++) if (p[i] > i) {
    int j = p[i], unp = 0;
    std::vector<int> br;
    for (int k = i + 1; k < j;) if (p[k] > k) { br.push_back(k); k = p[k] + 1; } else { unp++; k++; }
    if (br.empty()) e += m.hairpin(w, i, j);
    else if (br.size() == 1) e += m.interior(w, i, j, br[0], p[br[0]]);
    else { e += m.mlClose(w, i, j) + unp * m.P.mlBase; for (int k : br) e += m.mlBranch(w, k, p[k]); }
  }
  return e;
}
inline int distance(const std::vector<int> &s, const std::vector<int> &t) { int d = 0; for (size_t i = 0; i < s.size(); i++) d += s[i] != t[i]; return d; }

// ---------- semirings ----------
struct BestTwo {  // two lowest energies, counted with multiplicity
  struct T { int a, b; };
  T zero() const { return {INF, INF}; }
  T one() const { return {0, INF}; }
  static T add(T x, T y) { if (y.a < x.a) std::swap(x, y); return {x.a, std::min(x.b, y.a)}; }
  static T mul(T x, T y) { if (x.a >= INF || y.a >= INF) return {INF, INF}; return {x.a + y.a, std::min(INF, std::min(x.a + y.b, x.b + y.a))}; }
  T loop(int e) const { return {e, INF}; }
  T hairpin(int e, int) const { return loop(e); }
  T ext(int e, bool) const { return loop(e); }
  T span(int, int) const { return one(); }
  T pair(int, int) const { return one(); }
};
struct ExpTable {
  std::vector<double> t; int off = 20000;
  explicit ExpTable(double rt = RT) : t(60001) { for (int k = 0; k <= 60000; k++) t[k] = std::exp(-(double)(k - off) / rt); }
  double operator()(int e) const { return t[(size_t)(e + off)]; }
};
struct Boltz {  // partition function
  using T = double;
  const ExpTable &x;
  T zero() const { return 0; }
  T one() const { return 1; }
  static T add(T a, T b) { return a + b; }
  static T mul(T a, T b) { return a * b; }
  T loop(int e) const { return x(e); }
  T span(int, int) const { return 1; }
  T pair(int, int) const { return 1; }
  // Two details of RNAfold -p that deviate from the Boltzmann weights of RNAfold's own integer energies; used only for
  // the comparison with RNAfold reference output (rnafold = true), never in the model:
  // hairpin loops beyond 30 sites use the untruncated logarithm, and a dangling end of energy 0 is smoothed to -1.7 dcal/mol.
  bool rnafold = false;
  T hairpin(int e, int l) const { return rnafold && l > 30 ? x(e) * std::exp((logExt(l) - 107.856 * std::log(l / 30.)) / RT) : x(e); }
  T ext(int e, bool zeroDangle) const { double c = std::sin(-0.34242663) + 1; return rnafold && zeroDangle ? x(e) * std::exp(10 * 0.38490018 * c * c / RT) : x(e); }
};
struct Expect {  // sum of weights, and sum of weight times distance to the target
  struct T { double z, d; };
  const ExpTable &x;
  const std::vector<int> &tp;
  std::vector<int> pre;  // paired target sites before i
  Expect(const ExpTable &x_, const std::vector<int> &t) : x(x_), tp(t), pre(t.size() + 1, 0) { for (size_t i = 0; i < t.size(); i++) pre[i + 1] = pre[i] + (t[i] >= 0); }
  T zero() const { return {0, 0}; }
  T one() const { return {1, 0}; }
  static T add(T a, T b) { return {a.z + b.z, a.d + b.d}; }
  static T mul(T a, T b) { return {a.z * b.z, a.z * b.d + a.d * b.z}; }
  T loop(int e) const { return {x(e), 0}; }
  T hairpin(int e, int) const { return loop(e); }
  T ext(int e, bool) const { return loop(e); }
  T span(int a, int b) const { return {1, (double)(b > a ? pre[b] - pre[a] : 0)}; }  // sites a..b-1 unpaired
  T pair(int i, int j) const { return {1, tp[i] == j ? 0. : 2.}; }
};

// ---------- McCaskill decomposition ----------
// Qb[i][j]: (i,j) paired;  Qm1[i][j]: exactly one multiloop branch, which starts at i;  Qm[i][j]: at least one branch
// in [i,j];  Q[i]: exterior loop on the suffix i..n-1.  Every structure is generated exactly once.
template <class SR> struct Fold {
  using T = typename SR::T;
  int n;
  std::vector<T> qb, qm, qm1, q;
  T &at(std::vector<T> &v, int i, int j) { return v[(size_t)(i * (n + 1) + j)]; }
  const T &B(int i, int j) const { return qb[(size_t)(i * (n + 1) + j)]; }
  Fold(const Model &m, const Word &w, const SR &s) : n((int)w.size()) {
    size_t N = (size_t)(n + 1) * (n + 1);
    qb.assign(N, s.zero()); qm.assign(N, s.zero()); qm1.assign(N, s.zero()); q.assign(n + 1, s.one());
    for (int d = 4; d < n; d++) for (int i = 0; i + d < n; i++) {
      int j = i + d;
      if (Model::can(w, i, j)) {
        T v = SR::mul(s.hairpin(m.hairpin(w, i, j), j - i - 1), s.span(i + 1, j));
        for (int k = i + 1; k < j - 4; k++) {
          if (k - i - 1 > m.maxloop) break;
          for (int l = j - 1; l > k + 3; l--) {
            if ((k - i - 1) + (j - l - 1) > m.maxloop) break;
            if (TYPE[w[k]][w[l]] < 0) continue;
            v = SR::add(v, SR::mul(SR::mul(s.loop(m.interior(w, i, j, k, l)), SR::mul(s.span(i + 1, k), s.span(l + 1, j))), B(k, l)));
          }
        }
        if (d >= 11) {
          T x = s.zero();
          for (int k = i + 6; k < j - 4; k++) x = SR::add(x, SR::mul(at(qm, i + 1, k - 1), at(qm1, k, j - 1)));
          v = SR::add(v, SR::mul(s.loop(m.mlClose(w, i, j)), x));
        }
        at(qb, i, j) = SR::mul(v, s.pair(i, j));
      }
      // Qm1
      if (i > 0 && j + 1 < n) {
        T x = s.zero();
        for (int l = i + 4; l <= j; l++) if (TYPE[w[i]][w[l]] >= 0)
          x = SR::add(x, SR::mul(SR::mul(B(i, l), s.loop(m.mlBranch(w, i, l) + (j - l) * m.P.mlBase)), s.span(l + 1, j + 1)));
        at(qm1, i, j) = x;
        T y = s.zero();
        for (int k = i; k + 4 <= j; k++) {
          T left = SR::mul(s.loop((k - i) * m.P.mlBase), s.span(i, k));
          if (k > i) left = SR::add(left, at(qm, i, k - 1));
          y = SR::add(y, SR::mul(left, at(qm1, k, j)));
        }
        at(qm, i, j) = y;
      }
    }
    for (int i = n - 1; i >= 0; i--) {
      T x = SR::mul(s.span(i, i + 1), q[i + 1]);
      for (int j = i + 4; j < n; j++) if (TYPE[w[i]][w[j]] >= 0) x = SR::add(x, SR::mul(SR::mul(B(i, j), s.ext(m.ext(w, i, j), m.dangles && j == n - 1 && i > 0 && m.P.d5[TYPE[w[i]][w[j]]][w[i - 1]] == 0)), q[j + 1]));
      q[i] = x;
    }
  }
  T total() const { return q[0]; }
};

// ---------- all structures within a given energy of the optimum ----------
// Backtracking through the decomposition; the tables give the exact optimum of every open part.
// Returns false if there are more than `limit` structures.
struct Subopt {
  const Model &m; const Word &w; Fold<BestTwo> f; int n;
  std::vector<std::pair<int, std::vector<int>>> out;
  struct Part { char kind; int i, j; };  // 'Q' suffix i; 'B' pair; 'M' Qm; '1' Qm1
  Subopt(const Model &m_, const Word &w_) : m(m_), w(w_), f(m_, w_, BestTwo()), n((int)w_.size()) {}
  int best(const Part &p) {
    switch (p.kind) {
      case 'Q': return f.q[p.i].a;
      case 'B': return f.B(p.i, p.j).a;
      case 'M': return p.i > p.j ? INF : f.at(f.qm, p.i, p.j).a;
      default: return p.i > p.j ? INF : f.at(f.qm1, p.i, p.j).a;
    }
  }
  bool run(int delta, size_t limit) {
    std::vector<int> pt(n, -1);
    bool r = go({{'Q', 0, n - 1}}, 0, f.q[0].a, f.q[0].a + delta, pt, limit);
    std::sort(out.begin(), out.end());
    return r;
  }
  // `done`: energy fixed so far; `lb`: done + optimum of all open parts
  bool go(std::vector<Part> st, int done, int lb, int cut, std::vector<int> &pt, size_t limit) {
    if (st.empty()) { if (out.size() >= limit) return false; out.push_back({done, pt}); return true; }
    Part p = st.back(); st.pop_back();
    int rest = lb - best(p);  // done + other open parts
    auto next = [&](int e, std::initializer_list<Part> add) {
      int l = rest + e;
      for (const Part &a : add) { int b = best(a); if (b >= INF) return true; l += b; }
      if (l > cut) return true;
      auto s2 = st; for (const Part &a : add) s2.push_back(a);
      return go(s2, done + e, l, cut, pt, limit);
    };
    if (p.kind == 'Q') {
      if (p.i >= n) return next(0, {});
      if (!next(0, {{'Q', p.i + 1, p.j}})) return false;
      for (int j = p.i + 4; j < n; j++) if (TYPE[w[p.i]][w[j]] >= 0 && !next(m.ext(w, p.i, j), {{'Q', j + 1, p.j}, {'B', p.i, j}})) return false;
      return true;
    }
    if (p.kind == 'B') {
      int i = p.i, j = p.j; bool r = true;
      pt[i] = j; pt[j] = i;
      r = next(m.hairpin(w, i, j), {});
      for (int k = i + 1; r && k < j - 4; k++) for (int l = j - 1; r && l > k + 3; l--)
        if (TYPE[w[k]][w[l]] >= 0 && k - i - 1 + j - l - 1 <= m.maxloop) r = next(m.interior(w, i, j, k, l), {{'B', k, l}});
      for (int k = i + 6; r && k < j - 4; k++) r = next(m.mlClose(w, i, j), {{'M', i + 1, k - 1}, {'1', k, j - 1}});
      pt[i] = pt[j] = -1;
      return r;
    }
    if (p.kind == 'M') {
      for (int k = p.i; k + 4 <= p.j; k++) {
        if (!next((k - p.i) * m.P.mlBase, {{'1', k, p.j}})) return false;
        if (k > p.i && !next(0, {{'M', p.i, k - 1}, {'1', k, p.j}})) return false;
      }
      return true;
    }
    for (int l = p.i + 4; l <= p.j; l++) if (TYPE[w[p.i]][w[l]] >= 0 && !next(m.mlBranch(w, p.i, l) + (p.j - l) * m.P.mlBase, {{'B', p.i, l}})) return false;
    return true;
  }
};

}  // namespace ft

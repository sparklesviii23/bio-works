// Extensions of the Full Turner 2004 engine (../../turner-designability/tools/full_turner.hpp, used read-only):
//
//   * enthalpies of the official parameter file, and the exact affine energy
//         E(T) = dH - (T / 310.15) (dH - dG37)
//     For T = t / 100 K the number 6203 E(T) = a dH + b dG37 is an integer combination with b = t / 5, a = 6203 - b.
//   * one dynamic program for every loop model and every semiring
//   * two strands: all structures on the chain w|w with at least one pair between the strands
//
// Conventions of the enthalpies: tables *_enthalpies, no clipping; the asymmetry term of internal loops is 320 k below the
// cap and the constant 300 from the cap on (|a - b| >= 5); the logarithmic extension beyond 30 sites has enthalpy 0.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include "full_turner.hpp"
#include <chrono>
#include <functional>
#include <mutex>
#include <random>
#include <set>
#include <thread>

namespace fr {
using namespace ft;
using PT = std::vector<int>;

inline Params enthalpies(const std::string &file, const Params &G) {
  Params H = G;
  std::ifstream in(file); std::map<std::string, std::vector<int>> sec; std::string line, cur;
  while (std::getline(in, line)) {
    if (line.compare(0, 2, "##") == 0) continue;
    if (line.compare(0, 1, "#") == 0) { std::istringstream h(line.substr(1)); h >> cur; continue; }
    std::istringstream t(Params::strip(line)); std::string a;
    if (cur == "Hexaloops" || cur == "Tetraloops" || cur == "Triloops") { int e, h; if (t >> a >> e >> h) H.special[a] = h; }
    else while (t >> a) sec[cur].push_back(a == "INF" ? INF : std::atoi(a.c_str()));
  }
  auto need = [&](std::string k, size_t n) -> std::vector<int> & { auto &v = sec[k]; if (v.size() != n) { std::fprintf(stderr, "section %s\n", k.c_str()); std::exit(2); } return v; };
  auto &st = need("stack_enthalpies", 49); for (int a = 0; a < 6; a++) for (int b = 0; b < 6; b++) H.stack[a][b] = st[a * 7 + b];
  auto mm = [&](const char *k, int (*m)[4][4]) { auto &v = need(std::string(k) + "_enthalpies", 175); for (int a = 0; a < 6; a++) for (int x = 0; x < 4; x++) for (int y = 0; y < 4; y++) m[a][x][y] = v[a * 25 + (x + 1) * 5 + y + 1]; };
  mm("mismatch_hairpin", H.mmH); mm("mismatch_internal", H.mmI); mm("mismatch_internal_1n", H.mm1n); mm("mismatch_internal_23", H.mm23); mm("mismatch_multi", H.mmM); mm("mismatch_exterior", H.mmE);
  auto &v5 = need("dangle5_enthalpies", 35), &v3 = need("dangle3_enthalpies", 35);
  for (int a = 0; a < 6; a++) for (int x = 0; x < 4; x++) H.d5[a][x] = v5[a * 5 + x + 1], H.d3[a][x] = v3[a * 5 + x + 1];
  auto &v11 = need("int11_enthalpies", 49 * 25), &v21 = need("int21_enthalpies", 49 * 125), &v22 = need("int22_enthalpies", 36 * 256);
  for (int a = 0; a < 6; a++) for (int b = 0; b < 6; b++) for (int x = 0; x < 4; x++) for (int y = 0; y < 4; y++) {
    H.i11[a][b][x][y] = v11[(a * 7 + b) * 25 + (x + 1) * 5 + y + 1];
    for (int z = 0; z < 4; z++) { H.i21[a][b][x][y][z] = v21[(a * 7 + b) * 125 + (x + 1) * 25 + (y + 1) * 5 + z + 1]; for (int u = 0; u < 4; u++) H.i22[a][b][x][y][z][u] = v22[(a * 6 + b) * 256 + x * 64 + y * 16 + z * 4 + u]; }
  }
  auto &h = need("hairpin_enthalpies", 31), &b = need("bulge_enthalpies", 31), &i = need("internal_enthalpies", 31);
  for (int k = 0; k < 31; k++) H.hp[k] = h[k], H.bu[k] = b[k], H.il[k] = i[k];
  auto &ml = need("ML_params", 6), &nn = need("NINIO", 3), &mi = need("Misc", 4);
  H.mlBase = ml[1]; H.mlClosing = ml[3]; H.mlIntern = ml[5]; H.ninio = nn[1]; H.maxNinio = nn[2]; H.termAU = mi[3];
  return H;
}
inline int duplexInit(const std::string &file) { std::ifstream in(file); std::string l; while (std::getline(in, l)) if (l == "# Misc") { int e; in >> e; return e; } return INF; }

// a dH + b dG37; a = 0, b = 1 is the model at 37 degrees
struct Mix {
  const Params &G, &H; Model g, h; int a, b;
  Mix(const Params &G_, const Params &H_, int a_ = 0, int b_ = 1) : G(G_), H(H_), g(G_), h(H_), a(a_), b(b_) {}
  int mix(int x, int y) const { return a * x + b * y; }
  int hairpin(const Word &w, int i, int j) const {
    int x = g.hairpin(w, i, j); if (!a) return b * x;
    int l = j - i - 1; return mix(h.hairpin(w, i, j) - (l > 30 ? logExt(l) : 0), x);
  }
  int interior(const Word &w, int i, int j, int k, int l) const {
    int x = g.interior(w, i, j, k, l); if (!a) return b * x;
    int p = k - i - 1, q = j - l - 1, y = h.interior(w, i, j, k, l) - (p + q > 30 ? logExt(p + q) : 0), d = std::abs(p - q);
    if (p && q && (p > 2 || q > 2)) y += (d >= 5 ? 300 : 320 * d) - std::min(H.maxNinio, d * H.ninio);
    return mix(y, x);
  }
  int mlClose(const Word &w, int i, int j) const { return mix(a ? h.mlClose(w, i, j) : 0, g.mlClose(w, i, j)); }
  int mlBranch(const Word &w, int i, int j) const { return mix(a ? h.mlBranch(w, i, j) : 0, g.mlBranch(w, i, j)); }
  int ext(const Word &w, int i, int j) const { return mix(a ? h.ext(w, i, j) : 0, g.ext(w, i, j)); }
};
// For T = t / 100 K (t divisible by 5)
inline Mix atTemp(const Params &G, const Params &H, int t) { return Mix(G, H, 6203 - t / 5, t / 5); }

template <class M> int eval(const M &m, const Word &w, const PT &p) {
  int n = (int)p.size(), e = 0;
  for (int i = 0; i < n;) if (p[i] > i) { e += m.ext(w, i, p[i]); i = p[i] + 1; } else i++;
  for (int i = 0; i < n; i++) if (p[i] > i) {
    int j = p[i]; PT br; for (int k = i + 1; k < j;) if (p[k] > k) { br.push_back(k); k = p[k] + 1; } else k++;
    if (br.empty()) e += m.hairpin(w, i, j); else if (br.size() == 1) e += m.interior(w, i, j, br[0], p[br[0]]);
    else { e += m.mlClose(w, i, j); for (int k : br) e += m.mlBranch(w, k, p[k]); }
  }
  return e;
}

// semirings: two lowest values, and real weights
struct Two { using T = BestTwo::T; static T zero() { return {INF, INF}; } static T one() { return {0, INF}; } static T add(T a, T b) { return BestTwo::add(a, b); } static T mul(T a, T b) { return BestTwo::mul(a, b); } T loop(int e) const { return {e, INF}; } };
struct Wt { using T = double; double c; static T zero() { return 0; } static T one() { return 1; } static T add(T a, T b) { return a + b; } static T mul(T a, T b) { return a * b; } T loop(int e) const { return std::exp(-e * c); } };

// The unambiguous decomposition of McCaskill for any loop model (unpaired sites in multiloops cost nothing, as in Turner 2004).
template <class SR, class M> struct Fold2 {
  using T = typename SR::T; int n; std::vector<T> qb, qm, qm1, q, pre;  // q[i]: suffix from i;  pre[j]: prefix of j sites
  T &at(std::vector<T> &v, int i, int j) { return v[(size_t)(i * (n + 1) + j)]; }
  Fold2(const M &m, const Word &w, const SR &s) : n((int)w.size()) {
    size_t N = (size_t)(n + 1) * (n + 1); qb.assign(N, SR::zero()); qm = qm1 = qb; q.assign(n + 1, SR::one()); pre = q;
    std::vector<PT> R(n); for (int i = 0; i < n; i++) for (int j = i + 4; j < n; j++) if (TYPE[w[i]][w[j]] >= 0) R[i].push_back(j);
    for (int d = 4; d < n; d++) for (int i = 0; i + d < n; i++) {
      int j = i + d;
      if (TYPE[w[i]][w[j]] >= 0) {
        T v = s.loop(m.hairpin(w, i, j));
        for (int k = i + 1; k < j - 4; k++) for (int l : R[k]) { if (l >= j) break; v = SR::add(v, SR::mul(s.loop(m.interior(w, i, j, k, l)), at(qb, k, l))); }
        if (d >= 11) { T x = SR::zero(); for (int k = i + 6; k < j - 4; k++) x = SR::add(x, SR::mul(at(qm, i + 1, k - 1), at(qm1, k, j - 1))); v = SR::add(v, SR::mul(s.loop(m.mlClose(w, i, j)), x)); }
        at(qb, i, j) = v;
      }
      if (i > 0 && j + 1 < n) {
        T x = at(qm1, i, j - 1); if (TYPE[w[i]][w[j]] >= 0) x = SR::add(x, SR::mul(at(qb, i, j), s.loop(m.mlBranch(w, i, j)))); at(qm1, i, j) = x;
        T y = SR::zero(); for (int k = i; k + 4 <= j; k++) { T l = SR::one(); if (k > i) l = SR::add(l, at(qm, i, k - 1)); y = SR::add(y, SR::mul(l, at(qm1, k, j))); } at(qm, i, j) = y;
      }
    }
    for (int i = n - 1; i >= 0; i--) { T x = q[i + 1]; for (int j : R[i]) x = SR::add(x, SR::mul(SR::mul(at(qb, i, j), s.loop(m.ext(w, i, j))), q[j + 1])); q[i] = x; }
    for (int j = 1; j <= n; j++) { T x = pre[j - 1]; for (int i = 0; i + 4 < j; i++) if (TYPE[w[i]][w[j - 1]] >= 0) x = SR::add(x, SR::mul(SR::mul(at(qb, i, j - 1), s.loop(m.ext(w, i, j - 1))), pre[i])); pre[j] = x; }
  }
  T total() const { return q[0]; }
};
template <class M> PT mfe(const M &m, const Word &w) {  // one optimal structure, by repeated exclusion-free traceback over the tables
  Fold2<Two, M> f(m, w, Two()); int n = (int)w.size(); PT p(n, -1);
  auto B = [&](int i, int j) { return f.at(f.qb, i, j).a; }; auto Mm = [&](int i, int j) { return i > j ? INF : f.at(f.qm, i, j).a; }; auto M1 = [&](int i, int j) { return i > j ? INF : f.at(f.qm1, i, j).a; };
  std::vector<std::array<int, 3>> st{{0, 0, 0}};
  while (!st.empty()) {
    auto [k, i, j] = st.back(); st.pop_back();
    if (k == 0) { while (i < n && f.q[i].a == f.q[i + 1].a) i++; if (i >= n) continue; for (int l = i + 4; l < n; l++) if (TYPE[w[i]][w[l]] >= 0 && B(i, l) + m.ext(w, i, l) + f.q[l + 1].a == f.q[i].a) { st.push_back({1, i, l}); st.push_back({0, l + 1, 0}); break; } }
    else if (k == 1) {
      p[i] = j; p[j] = i; if (m.hairpin(w, i, j) == B(i, j)) continue; bool ok = false;
      for (int a = i + 1; !ok && a < j - 4; a++) for (int l = a + 4; l < j; l++) if (TYPE[w[a]][w[l]] >= 0 && m.interior(w, i, j, a, l) + B(a, l) == B(i, j)) { st.push_back({1, a, l}); ok = true; break; }
      for (int a = i + 6; !ok && a < j - 4; a++) if (Mm(i + 1, a - 1) < INF && M1(a, j - 1) < INF && Mm(i + 1, a - 1) + M1(a, j - 1) + m.mlClose(w, i, j) == B(i, j)) { st.push_back({2, i + 1, a - 1}); st.push_back({3, a, j - 1}); ok = true; }
    } else if (k == 2) { for (int a = i; a + 4 <= j; a++) { if (M1(a, j) == Mm(i, j)) { st.push_back({3, a, j}); break; } if (a > i && Mm(i, a - 1) < INF && M1(a, j) < INF && Mm(i, a - 1) + M1(a, j) == Mm(i, j)) { st.push_back({2, i, a - 1}); st.push_back({3, a, j}); break; } } }
    else { while (M1(i, j - 1) == M1(i, j)) j--; st.push_back({1, i, j}); }
  }
  return p;
}
// E(T) in dcal/mol -> exponent: value / 6203 / (R T), R = 0.198717 dcal/(mol K)
inline double beta(int t) { return 1. / (6203. * 0.198717 * t / 100.); }
inline double probAt(const Params &G, const Params &H, const Word &w, const PT &p, int t) { Mix m = atTemp(G, H, t); double b = beta(t); Fold2<Wt, Mix> f(m, w, Wt{b}); return std::exp(-eval(m, w, p) * b) / f.total(); }

// ---------- two strands ----------
// Sites 0..n-1: first copy, n..2n-1: second copy; the nick is between n-1 and n.  The loop that contains the nick is an exterior
// loop: every helix end in it has the energy of an exterior helix, with neighbours on its own strand only.
struct Dimer {
  const Model &m; const Word &w; int n, init; Word ww;
  Dimer(const Model &m_, const Word &w_, int in) : m(m_), w(w_), n((int)w_.size()), init(in), ww(w_) { ww.insert(ww.end(), w.begin(), w.end()); }
  bool spans(int i, int j) const { return i < n && n <= j; }
  bool can(int i, int j) const { return TYPE[ww[i]][ww[j]] >= 0 && (j - i > 3 || spans(i, j)); }
  int stem(int t, int x5, int x3) const { int e = m.au(t); if (x5 >= 0 && x3 >= 0) return e + m.P.mmE[t][x5][x3]; if (x5 >= 0) return e + m.P.d5[t][x5]; if (x3 >= 0) return e + m.P.d3[t][x3]; return e; }
  int ext(int i, int j) const { return stem(TYPE[ww[i]][ww[j]], i == 0 || i == n ? -1 : ww[i - 1], j + 1 == n || j + 1 == 2 * n ? -1 : ww[j + 1]); }
  int inner(int i, int j) const { return stem(TYPE[ww[j]][ww[i]], j == n ? -1 : ww[j - 1], i + 1 == n ? -1 : ww[i + 1]); }
  int energy(const PT &p) const {
    int N = 2 * n, e = 0; bool inter = false;
    for (int i = 0; i < N;) if (p[i] > i) { e += ext(i, p[i]); i = p[i] + 1; } else i++;
    for (int i = 0; i < N; i++) if (p[i] > i) {
      int j = p[i]; PT br; bool nick = spans(i, j); inter |= nick;
      for (int k = i + 1; k < j;) if (p[k] > k) { if (spans(k, p[k])) nick = false; br.push_back(k); k = p[k] + 1; } else k++;
      if (nick) { e += inner(i, j); for (int k : br) e += ext(k, p[k]); }
      else if (br.empty()) e += m.hairpin(ww, i, j); else if (br.size() == 1) e += m.interior(ww, i, j, br[0], p[br[0]]);
      else { e += m.mlClose(ww, i, j); for (int k : br) e += m.mlBranch(ww, k, p[k]); }
    }
    return e + (inter ? init : 0);
  }
  // lowest energy of a structure with at least one pair between the strands; D[i][j]: pair (i, n + j) and everything inside it
  int best(PT *st = nullptr) const {
    Mix mm(m.P, m.P); Fold2<Two, Mix> f(mm, w, Two()); std::vector<int> D((size_t)n * n, INF); auto at = [&](int i, int j) -> int & { return D[(size_t)(i * n + j)]; };
    auto M = [&](int a, int b) { return b - a < 5 ? INF : f.at(f.qm, a, b - 1).a; };  // at least one branch on [a, b)
    std::vector<std::array<int, 3>> tr((size_t)n * n, {-1, -1, 0});
    for (int i = n - 1; i >= 0; i--) for (int j = 0; j < n; j++) if (TYPE[w[i]][w[j]] >= 0) {
      int v = inner(i, n + j) + f.q[i + 1].a + f.pre[j].a; auto &t = tr[(size_t)(i * n + j)];
      for (int k = i + 1; k < n; k++) for (int l = j - 1; l >= 0; l--) if (at(k, l) < INF) {
        int x = m.interior(ww, i, n + j, k, n + l) + at(k, l); if (x < v) v = x, t = {k, l, 0};
        int ml = m.mlClose(ww, i, n + j) + m.mlBranch(ww, k, n + l) + at(k, l), A = k > i + 1 && i + 1 > 0 ? M(i + 1, k) : INF, C = l + 1 < j ? M(l + 1, j) : INF;
        // [l+1, j) on the second strand: sites l+1 .. j-1, with neighbours l and j inside the strand
        if (A < INF && ml + A < v) v = ml + A, t = {k, l, 1}; if (C < INF && ml + C < v) v = ml + C, t = {k, l, 2}; if (A < INF && C < INF && ml + A + C < v) v = ml + A + C, t = {k, l, 3};
      }
      at(i, j) = v;
    }
    int b = INF, bi = -1, bj = -1; for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) if (at(i, j) < INF) { int x = init + ext(i, n + j) + at(i, j) + f.pre[i].a + f.q[j + 1].a; if (x < b) b = x, bi = i, bj = j; }
    if (st) { st->assign(2 * n, -1); int i = bi, j = bj; while (i >= 0) { (*st)[i] = n + j; (*st)[n + j] = i; auto t = tr[(size_t)(i * n + j)]; i = t[0]; j = t[1]; } }  // pairs between the strands only
    return b;
  }
};

struct Clock { std::chrono::steady_clock::time_point t0 = std::chrono::steady_clock::now(); double operator()() const { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); } };
inline std::string parFile(const char *argv0) { std::string self = argv0, dir = self.rfind('/') == std::string::npos ? "." : self.substr(0, self.rfind('/')); return dir + "/../../turner-designability/data/vienna/rna_turner2004.par"; }
inline unsigned cores() { return std::max(1u, std::thread::hardware_concurrency() - 2); }
}  // namespace fr

// Co-transcriptional folding and parameter robustness in the Full Turner 2004 model.
//
//   kinetics_robust prefix  WORD TARGET               all prefixes k = 1..n: MFE, P(T|k), native probability, strongest non-native structure
//   kinetics_robust robust  WORD TARGET               worst case over all loop energies within +-delta: radius for the unique MFE, P for several delta
//   kinetics_robust barrier WORD TRAP TARGET          cut bound for the energy barrier of all single-pair paths TRAP -> TARGET, and an explicit path
//   kinetics_robust safe    TARGET SECONDS SEED DELTA NMIN PMIN     maximise the worst-case P at radius DELTA, with P >= PMIN and native >= NMIN for all k
//   kinetics_robust radius  TARGET SECONDS SEED NMIN PMIN WMIN DELTA [PATTERN]   maximise the radius for the unique MFE, also with worst-case P >= WMIN at radius DELTA
//   kinetics_robust frontier TARGET SECONDS SEED NMIN DELTA PMIN [PATTERN]  P >= PMIN, native probability as large as possible; for DELTA > 0: native >= NMIN, worst-case P at radius DELTA as large as possible
//   kinetics_robust trap    TARGET SECONDS SEED PMIN KMAX [KMIN]       P >= PMIN at full length, and a non-native structure with the largest P at some k <= KMAX
//   kinetics_robust fragile TARGET SECONDS SEED PMIN                   P >= PMIN, and the smallest perturbation of the loop table that destroys the unique MFE
//   kinetics_robust scan    N FILE                    all 4^N words: prefix safety against equilibrium for every designable target
//   kinetics_robust selftest SEED                     prefix recursion, native recursion and worst case against the reference engine and enumeration
// Definitions: ../KINETICS_AND_ROBUST_RESULTS.md.
// Build:  c++ -O3 -std=c++17 -pthread -o kinetics_robust kinetics_robust.cpp        Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include <atomic>
#include <chrono>
#include <functional>
#include <mutex>
#include <random>
#include <set>
#include <thread>
using namespace ft;
using PT = std::vector<int>;

// ---------- the loops of a target, and the worst case of all loop energies within +-delta ----------
struct Marks {
  int n; PT p; std::vector<char> kind, branch, outer; PT inner;  // kind: H, I, M for the loop closed by i; inner: 5' site of the only inner pair
  int unp = 0;                                                   // unpaired sites in multiloops
  explicit Marks(const PT &t) : n((int)t.size()), p(t), kind(n, 0), branch(n, 0), outer(n, 0), inner(n, -1) {
    for (int i = 0; i < n;) if (p[i] > i) { outer[i] = 1; i = p[i] + 1; } else i++;
    for (int i = 0; i < n; i++) if (p[i] > i) {
      PT br; int u = 0;
      for (int k = i + 1; k < p[i];) if (p[k] > k) { br.push_back(k); k = p[k] + 1; } else u++, k++;
      kind[i] = br.empty() ? 'H' : br.size() == 1 ? 'I' : 'M';
      if (br.size() == 1) inner[i] = br[0];
      if (br.size() > 1) { unp += u; for (int k : br) branch[k] = 1; }
    }
  }
};
struct Worst {  // loops of the target cost +delta, all other loops -delta; unp = energy of an unpaired site in a multiloop
  const Model &m; const Word &w; const Marks *t; int delta, unp;
  Worst(const Model &m_, const Word &w_, const Marks *t_ = nullptr, int d = 0, int u = 0) : m(m_), w(w_), t(t_), delta(d), unp(u) {}
  int s(bool in) const { return in ? delta : -delta; }
  int hairpin(int i, int j) const { return m.hairpin(w, i, j) + (t ? s(t->p[i] == j && t->kind[i] == 'H') : 0); }
  int interior(int i, int j, int k, int l) const { return m.interior(w, i, j, k, l) + (t ? s(t->p[i] == j && t->inner[i] == k && t->p[k] == l) : 0); }
  int close(int i, int j) const { return m.mlClose(w, i, j) + (t ? s(t->p[i] == j && t->kind[i] == 'M') : 0); }
  int branch(int i, int j) const { return m.mlBranch(w, i, j) + (t ? s(t->p[i] == j && t->branch[i]) : 0); }
  // exterior loop of the prefix with N sites
  int ext(int i, int j, int N) const {
    int t0 = TYPE[w[i]][w[j]], e = m.au(t0);
    if (i > 0 && j + 1 < N) e += m.P.mmE[t0][w[i - 1]][w[j + 1]]; else if (i > 0) e += m.P.d5[t0][w[i - 1]]; else if (j + 1 < N) e += m.P.d3[t0][w[j + 1]];
    return e + (t ? s(t->p[i] == j && t->outer[i]) : 0);
  }
};

struct MinPlus { using T = int; static T zero() { return INF; } static T one() { return 0; } static T add(T a, T b) { return std::min(a, b); } static T mul(T a, T b) { return a >= INF || b >= INF ? INF : a + b; } T loop(int e) const { return e; } };
struct Sum { using T = double; const ExpTable &x; static T zero() { return 0; } static T one() { return 1; } static T add(T a, T b) { return a + b; } static T mul(T a, T b) { return a * b; } T loop(int e) const { return x(e); } };
struct Two { using T = BestTwo::T; static T zero() { return {INF, INF}; } static T one() { return {0, INF}; } static T add(T a, T b) { return BestTwo::add(a, b); } static T mul(T a, T b) { return BestTwo::mul(a, b); } T loop(int e) const { return {e, INF}; } };

// One table for all pairs; the exterior loops of all prefixes are read off from it.  `only`: pairs restricted to those of a structure.
template <class SR> struct Ladder {
  using T = typename SR::T; int n; std::vector<T> qb, qm, qm1, full, z;  // full[e]: prefix of e sites with a further site behind it;  z[k]: prefix of k sites
  T &at(std::vector<T> &v, int i, int j) { return v[(size_t)(i * n + j)]; }
  Ladder(const Worst &m, const SR &s, const PT *only = nullptr, bool ladder = true) : n((int)m.w.size()) {
    size_t N = (size_t)n * n; qb.assign(N, SR::zero()); qm.assign(N, SR::zero()); qm1.assign(N, SR::zero());
    const Word &w = m.w;
    auto ok = [&](int i, int j) { return only ? (*only)[i] == j : TYPE[w[i]][w[j]] >= 0; };
    std::vector<std::vector<int>> R(n); for (int i = 0; i < n; i++) for (int j = i + 4; j < n; j++) if (ok(i, j)) R[i].push_back(j);
    std::vector<T> pu(n + 1, SR::one()); T u = s.loop(m.unp); for (int k = 1; k <= n; k++) pu[k] = SR::mul(pu[k - 1], u);
    for (int d = 4; d < n; d++) for (int i = 0; i + d < n; i++) {
      int j = i + d;
      if (ok(i, j)) {
        T v = s.loop(m.hairpin(i, j));
        for (int k = i + 1; k < j - 4; k++) for (int l : R[k]) { if (l >= j) break; v = SR::add(v, SR::mul(s.loop(m.interior(i, j, k, l)), at(qb, k, l))); }
        if (d >= 11) { T x = SR::zero(); for (int k = i + 6; k < j - 4; k++) x = SR::add(x, SR::mul(at(qm, i + 1, k - 1), at(qm1, k, j - 1))); v = SR::add(v, SR::mul(s.loop(m.close(i, j)), x)); }
        at(qb, i, j) = v;
      }
      if (i > 0 && j + 1 < n) {
        T x = SR::mul(at(qm1, i, j - 1), u); if (ok(i, j)) x = SR::add(x, SR::mul(at(qb, i, j), s.loop(m.branch(i, j)))); at(qm1, i, j) = x;
        T y = SR::zero();
        for (int k = i; k + 4 <= j; k++) { T l = pu[k - i]; if (k > i) l = SR::add(l, at(qm, i, k - 1)); y = SR::add(y, SR::mul(l, at(qm1, k, j))); }
        at(qm, i, j) = y;
      }
    }
    full.assign(n + 1, SR::one()); z.assign(n + 1, SR::one());
    for (int k = 1; k <= n; k++) {
      T a = full[k - 1], b = full[k - 1];
      for (int i = 0; i + 4 < k; i++) if (ok(i, k - 1)) {
        T c = SR::mul(full[i], at(qb, i, k - 1));
        if (k < n) a = SR::add(a, SR::mul(c, s.loop(m.ext(i, k - 1, n))));
        if (ladder || k == n) b = SR::add(b, SR::mul(c, s.loop(m.ext(i, k - 1, k))));
      }
      full[k] = a; z[k] = b;
    }
  }
};

static int evalW(const Worst &m, const PT &p, int N = -1) {
  int n = (int)p.size(), e = 0; if (N < 0) N = n;
  for (int i = 0; i < n;) if (p[i] > i) { e += m.ext(i, p[i], N); i = p[i] + 1; } else i++;
  for (int i = 0; i < n; i++) if (p[i] > i) {
    int j = p[i], u = 0; PT br; for (int k = i + 1; k < j;) if (p[k] > k) br.push_back(k), k = p[k] + 1; else u++, k++;
    if (br.empty()) e += m.hairpin(i, j); else if (br.size() == 1) e += m.interior(i, j, br[0], p[br[0]]);
    else { e += m.close(i, j) + u * m.unp; for (int k : br) e += m.branch(k, p[k]); }
  }
  return e;
}
static PT cut(const PT &t, int k) { PT r(t.begin(), t.begin() + k); for (int &x : r) if (x >= k) x = -1; return r; }
static bool nativeIn(const PT &s, const PT &t) { for (size_t i = 0; i < s.size(); i++) if (s[i] >= 0 && s[i] != t[i]) return false; return true; }

// ---------- worst case ----------
static double worstP(const Model &m, const ExpTable &x, const Word &w, const Marks &t, int d) {
  double r = 1; for (int u : {-d, d}) { if (u > 0 && t.unp == 0) continue; Worst W(m, w, &t, d, u); r = std::min(r, x(evalW(W, t.p)) / Ladder<Sum>(W, Sum{x}, nullptr, false).z.back()); } return r;
}
static int worstGap(const Model &m, const Word &w, const Marks &t, int d) {  // gap of the target in the worst case; <= 0: not the unique optimum
  int r = INF; for (int u : {-d, d}) { if (u > 0 && t.unp == 0) continue; Worst W(m, w, &t, d, u); auto z = Ladder<Two>(W, Two(), nullptr, false).z.back(); int e = evalW(W, t.p); r = std::min(r, z.a == e ? z.b - e : z.a - e); } return r;
}
static int radius(const Model &m, const Word &w, const Marks &t) {  // largest delta with positive worst-case gap (monotone in delta); -1: not even for 0
  if (worstGap(m, w, t, 0) <= 0) return -1;
  int lo = 0, hi = 200; while (hi - lo > 1) { int c = (lo + hi) / 2; (worstGap(m, w, t, c) > 0 ? lo : hi) = c; } return lo;
}

// ---------- loops as functions of their letters ----------
static void contents(const Word &w, const PT &p, std::map<std::string, int> &c, int sign) {
  std::string s = str(w); int n = (int)p.size();
  auto add = [&](const std::string &k, int by) { c[k] += sign * by; };
  auto nb = [&](int i) { return i < 0 || i >= n ? std::string("-") : std::string(1, s[i]); };
  for (int i = 0; i < n;) if (p[i] > i) { add("E" + nb(i - 1) + s[i] + s[p[i]] + nb(p[i] + 1), 1); i = p[i] + 1; } else i++;
  for (int i = 0; i < n; i++) if (p[i] > i) {
    int j = p[i], u = 0; PT br; for (int k = i + 1; k < j;) if (p[k] > k) br.push_back(k), k = p[k] + 1; else u++, k++;
    if (br.empty()) add("H" + s.substr(i, j - i + 1), 1);
    else if (br.size() == 1) { int k = br[0], l = p[k]; std::string a = s.substr(i, k - i + 1), b = s.substr(l, j - l + 1); if (b < a) std::swap(a, b); add("I" + a + "|" + b, 1); }
    else { add(std::string("C") + s[i] + s[j] + s[i + 1] + s[j - 1], 1); add("U", u); for (int k : br) add(std::string("B") + s[k - 1] + s[k] + s[p[k]] + s[p[k] + 1], 1); }
  }
}
static int contentDistance(const Word &w, const PT &a, const PT &b) { std::map<std::string, int> c; contents(w, a, c, 1); contents(w, b, c, -1); int d = 0; for (auto &q : c) d += std::abs(q.second); return d; }
// smallest ratio (energy above the target) / (number of loop terms that differ), over all structures within `range`
struct Flip { double ratio; int dE, terms; PT s; };
static Flip flip(const Model &m, const Word &w, const PT &t, int range, size_t limit = 20000) {
  Flip f{1e9, 0, 0, {}}; Subopt s(m, w); if (!s.run(range, limit)) return f;
  int e = evalSS(m, w, t);
  for (auto &r : s.out) if (r.second != t) { int d = contentDistance(w, r.second, t); if (!d) d = 1; double q = (double)(r.first - e) / d; if (q < f.ratio) f = {q, r.first - e, d, r.second}; }
  return f;
}

// ---------- prefixes ----------
struct Prefix { std::vector<double> native; double p, minNative; int argmin; };
static Prefix prefix(const Model &m, const ExpTable &x, const Word &w, const PT &t) {
  Worst W(m, w); Ladder<Sum> a(W, Sum{x}), b(W, Sum{x}, &t); int n = (int)w.size(); Prefix r{{}, x(evalSS(m, w, t)) / a.z[n], 1, 0}; r.native.assign(n + 1, 1);
  for (int k = 1; k <= n; k++) { r.native[k] = b.z[k] / a.z[k]; if (r.native[k] < r.minNative) r.minNative = r.native[k], r.argmin = k; }
  return r;
}
struct Trap { double p = 0; int k = 0, e = 0; };
static Trap trap(const Model &m, const ExpTable &x, const Word &w, const PT &t, int kmin, int kmax) {  // best non-native MFE of a prefix
  Worst W(m, w); Ladder<Sum> z(W, Sum{x}); Ladder<MinPlus> a(W, MinPlus()), b(W, MinPlus(), &t); Trap r;
  for (int k = kmin; k <= kmax; k++) if (a.z[k] < b.z[k]) { double p = x(a.z[k]) / z.z[k]; if (p > r.p) r = {p, k, a.z[k]}; }
  return r;
}

// ---------- barrier: lowest energy of a structure with exactly q pairs of the trap that are not pairs of the goal ----------
struct Cut { int n, m; std::vector<int> f; };
static Cut cutBound(const Model &mo, const Word &w, const PT &trapS, const PT &goal) {
  int n = (int)w.size(), M = 0; auto mark = [&](int i, int j) { return trapS[i] == j && goal[i] != j; };
  for (int i = 0; i < n; i++) if (trapS[i] > i && goal[i] != trapS[i]) M++;
  Worst W(mo, w); int Q = M + 1; size_t N = (size_t)(n + 1) * (n + 1) * Q;
  std::vector<int> V(N, INF), R[3]; for (auto &r : R) r.assign(N, INF);
  auto ix = [&](int q, int i, int j) { return (size_t)((i * (n + 1) + j) * Q + q); };
  for (int e = 0; e <= n; e++) R[0][ix(0, e, e)] = 0;
  for (int d = 1; d <= n; d++) for (int i = 0; i + d <= n; i++) {
    int e = i + d, j = e - 1;
    if (j - i >= 4 && TYPE[w[i]][w[j]] >= 0) { int o = mark(i, j);
      for (int q = o; q < Q; q++) { int v = q == o ? W.hairpin(i, j) : INF;
        for (int k = i + 1; k < j - 4; k++) for (int l = k + 4; l < j; l++) if (TYPE[w[k]][w[l]] >= 0 && V[ix(q - o, k, l)] < INF) v = std::min(v, W.interior(i, j, k, l) + V[ix(q - o, k, l)]);
        if (R[2][ix(q - o, i + 1, j)] < INF) v = std::min(v, W.close(i, j) + R[2][ix(q - o, i + 1, j)]);
        V[ix(q, i, j)] = v; } }
    if (i > 0 && e < n) for (int a = 0; a < 3; a++) for (int q = 0; q < Q; q++) { int v = R[a][ix(q, i + 1, e)];
      for (int k = i + 4; k < e; k++) if (TYPE[w[i]][w[k]] >= 0) for (int q1 = 0; q1 <= q; q1++) { int x1 = V[ix(q1, i, k)], x2 = R[std::max(a - 1, 0)][ix(q - q1, k + 1, e)]; if (x1 < INF && x2 < INF) v = std::min(v, W.branch(i, k) + x1 + x2); }
      R[a][ix(q, i, e)] = v; }
  }
  std::vector<std::vector<int>> X(n + 1, std::vector<int>(Q, INF)); X[n][0] = 0;
  for (int i = n - 1; i >= 0; i--) for (int q = 0; q < Q; q++) { int v = X[i + 1][q]; for (int k = i + 4; k < n; k++) if (TYPE[w[i]][w[k]] >= 0) for (int q1 = 0; q1 <= q; q1++) if (V[ix(q1, i, k)] < INF && X[k + 1][q - q1] < INF) v = std::min(v, W.ext(i, k, n) + V[ix(q1, i, k)] + X[k + 1][q - q1]); X[i][q] = v; }
  return {n, M, X[0]};
}
// direct path (only pairs of the two ends) with the lowest saddle found by best-first search over sub-structures
static std::pair<int, std::vector<PT>> directPath(const Model &m, const Word &w, const PT &a, const PT &b) {
  std::map<PT, std::pair<int, PT>> seen; std::set<std::pair<int, PT>> q; int n = (int)a.size(); q.insert({evalSS(m, w, a), a}); seen[a] = {evalSS(m, w, a), a};
  while (!q.empty()) {
    auto [s, x] = *q.begin(); q.erase(q.begin());
    if (x == b) { std::vector<PT> path{x}; while (path.back() != a) path.push_back(seen[path.back()].second); std::reverse(path.begin(), path.end()); return {s, path}; }
    auto push = [&](const PT &y) { int t = std::max(s, evalSS(m, w, y)); auto it = seen.find(y); if (it == seen.end() || t < it->second.first) { if (it != seen.end()) q.erase({it->second.first, y}); seen[y] = {t, x}; q.insert({t, y}); } };
    for (int i = 0; i < n; i++) {
      if (x[i] > i) { PT y = x; y[x[i]] = -1; y[i] = -1; push(y); }
      for (const PT *g : {&a, &b}) if ((*g)[i] > i && x[i] < 0 && x[(*g)[i]] < 0) { int j = (*g)[i]; bool ok = true; for (int k = i + 1; k < j && ok; k++) if (x[k] >= 0 && (x[k] < i || x[k] > j)) ok = false; if (ok) { PT y = x; y[i] = j; y[j] = i; push(y); } }
    }
    if (seen.size() > 2000000) break;
  }
  return {INF, {}};
}

// ---------- search ----------
static std::string selfDir(const char *a) { std::string s(a); size_t k = s.rfind('/'); return k == std::string::npos ? "." : s.substr(0, k); }
static Word search(const PT &t, double secs, unsigned seed, const std::string &pat, double T0, const std::function<double(const Word &)> &value, double &best, double gc = .75) {
  int n = (int)t.size(); std::mutex mu; Word bw; best = -1e18; auto t0 = std::chrono::steady_clock::now();
  auto elapsed = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); };
  auto run_part = [&](unsigned id) {
    std::mt19937 g(seed * 1000 + id); auto U = [&] { return g() / 4294967296.; };
    while (elapsed() < secs) {
      Word w(n);
      auto setSite = [&](int i) {
        if (t[i] < 0) { w[i] = pat[i] == '.' ? (uint8_t)(g() % 4) : parseWord(std::string(1, pat[i]))[0]; return; }
        int a = std::min(i, t[i]), b = std::max(i, t[i]);
        for (;;) { int k = (int)(U() < gc ? g() % 2 : g() % 6); w[a] = (uint8_t)TX[k]; w[b] = (uint8_t)TY[k]; if ((pat[a] == '.' || LET[w[a]] == pat[a]) && (pat[b] == '.' || LET[w[b]] == pat[b])) break; }
      };
      for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) setSite(i);
      double v = value(w), T = T0; int stale = 0;
      double cool = std::exp(-6.9 / (500. * n));
      while (stale < 200 * n && elapsed() < secs) {
        Word o = w; int k = 1 + (int)(g() % 2); while (k--) setSite((int)(g() % n)); if (o == w) continue;
        double v2 = value(w);
        if (v2 >= v || U() < std::exp((v2 - v) / T)) { if (v2 > v + 1e-9) stale = 0; v = v2; } else w = o;
        stale++; T = std::max(T * cool, T0 * 1e-3);
        if (v > best) { std::lock_guard<std::mutex> l(mu); if (v > best + 1e-12) best = v, bw = w; }
      }
    }
  };
  std::vector<std::thread> th; unsigned c = std::max(1u, std::thread::hardware_concurrency() - 2); for (unsigned k = 0; k < c; k++) th.emplace_back(run_part, k); for (auto &h : th) h.join();
  return bw;
}

// ---------- reports ----------
static void printPrefix(const Model &m, const ExpTable &x, const Word &w, const PT &t) {
  int n = (int)w.size(); Prefix r = prefix(m, x, w, t);
  std::printf("%s\n%s   P(T|w) = %.6f   smallest native probability %.6f at k = %d\n", str(w).c_str(), db(t).c_str(), r.p, r.minNative, r.argmin);
  std::printf("  k   MFE_k  P(T|k)    native    strongest non-native structure (energy, probability)\n");
  for (int k = 5; k <= n; k++) {
    Word u(w.begin(), w.begin() + k); double z = Fold<Boltz>(m, u, Boltz{x, false}).total(); auto tk = cut(t, k); int mfe = Fold<BestTwo>(m, u, BestTwo()).total().a;
    PT bad; int be = 0; for (int d = 200; d <= 1600 && bad.empty(); d += 200) { Subopt s(m, u); if (!s.run(d, 200000)) break; for (auto &q : s.out) if (!nativeIn(q.second, t)) { bad = q.second; be = q.first; break; } }
    std::printf("%3d %6d  %.6f  %.6f  %s", k, mfe, x(evalSS(m, u, tk)) / z, r.native[k], db(tk).c_str());
    if (!bad.empty()) std::printf("   %s %d %.5f", db(bad).c_str(), be, x(be) / z); std::printf("\n");
  }
}
static void printRobust(const Model &m, const ExpTable &x, const Word &w, const PT &t) {
  Marks M(t); int r = radius(m, w, M); auto two = Fold<BestTwo>(m, w, BestTwo()).total();
  std::printf("%s\n%s  E %d  gap %d  radius for the unique MFE: %d dcal/mol\n", str(w).c_str(), db(t).c_str(), evalSS(m, w, t), two.b - two.a, r);
  std::printf("  worst-case P for delta ="); for (int d : {0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100}) std::printf("  %d: %.4f", d, worstP(m, x, w, M, d)); std::printf("\n");
  Flip f = flip(m, w, t, 500); if (!f.s.empty()) std::printf("  cheapest flip with one table for equal loops: %s  dE %d over %d terms = %.2f\n", db(f.s).c_str(), f.dE, f.terms, f.ratio);
}

// ---------- all words of length n ----------
struct Row { double bestNative = -1, pAtBestNative = 0, bestNativeHalf = -1, bestNative90 = -1, bestP = -1, nativeAtBestP = 0; long long words = 0; std::string wn, wp; };
static void scan(const Model &m, const ExpTable &x, int n, const std::string &file) {
  std::map<std::string, Row> all; std::mutex mu; std::atomic<uint64_t> next{0}; uint64_t total = 1ull << (2 * n), block = 1 << 12;
  auto run_part = [&] {
    std::map<std::string, Row> loc;
    for (;;) { uint64_t a = next.fetch_add(block); if (a >= total) break;
      for (uint64_t c = a; c < std::min(total, a + block); c++) {
        Word w(n); for (int i = 0; i < n; i++) w[i] = (uint8_t)(c >> (2 * i) & 3);
        Worst W(m, w); Ladder<Two> b(W, Two(), nullptr, false); auto two = b.z[n]; if (two.b <= two.a || two.a == 0) continue;
        Subopt s(m, w); s.run(0, 2); PT t = s.out[0].second; Prefix r = prefix(m, x, w, t); Row &o = loc[db(t)]; o.words++;
        if (r.minNative > o.bestNative) o.bestNative = r.minNative, o.pAtBestNative = r.p, o.wn = str(w);
        if (r.p >= .5) o.bestNativeHalf = std::max(o.bestNativeHalf, r.minNative); if (r.p >= .9) o.bestNative90 = std::max(o.bestNative90, r.minNative);
        if (r.p > o.bestP) o.bestP = r.p, o.nativeAtBestP = r.minNative, o.wp = str(w);
      } }
    std::lock_guard<std::mutex> l(mu);
    for (auto &q : loc) { Row &o = all[q.first], &r = q.second; o.words += r.words; if (r.bestNative > o.bestNative) o.bestNative = r.bestNative, o.pAtBestNative = r.pAtBestNative, o.wn = r.wn; o.bestNativeHalf = std::max(o.bestNativeHalf, r.bestNativeHalf); o.bestNative90 = std::max(o.bestNative90, r.bestNative90); if (r.bestP > o.bestP) o.bestP = r.bestP, o.nativeAtBestP = r.nativeAtBestP, o.wp = r.wp; }
  };
  std::vector<std::thread> th; unsigned c = std::max(1u, std::thread::hardware_concurrency() - 2); for (unsigned k = 0; k < c; k++) th.emplace_back(run_part); for (auto &h : th) h.join();
  FILE *o = std::fopen(file.c_str(), "w"); std::fprintf(o, "# target, words with the target as unique optimum | largest min-native probability over these words, word, its P | the same for words with P >= 0.5 and P >= 0.9 (-1: none) | largest P, word, its min-native probability\n");
  double worst = 2; std::string ws; int below = 0, half = 0, halfBad = 0;
  for (auto &q : all) { Row &r = q.second; std::fprintf(o, "%s %lld | %.4f %s %.4f | %.4f %.4f | %.4f %s %.4f\n", q.first.c_str(), r.words, r.bestNative, r.wn.c_str(), r.pAtBestNative, r.bestNativeHalf, r.bestNative90, r.bestP, r.wp.c_str(), r.nativeAtBestP);
    if (r.bestNative < worst) worst = r.bestNative, ws = q.first; below += r.bestNative < .5; if (r.bestNativeHalf >= 0) half++, halfBad += r.bestNativeHalf < .5; }
  std::fclose(o); std::printf("n = %d: %zu designable targets with pairs; smallest value of max_w min_k native: %.4f for %s; targets with value < 1/2: %d; targets with a word with P >= 1/2: %d, of these with value < 1/2: %d\n", n, all.size(), worst, ws.c_str(), below, half, halfBad);
}

// ---------- self test ----------
static void enumerate(const Word &w, const std::function<void(const PT &)> &f) {
  int n = (int)w.size(); PT p(n, -1);
  std::function<void(std::vector<std::pair<int, int>>)> go = [&](std::vector<std::pair<int, int>> st) {
    while (!st.empty() && st.back().first > st.back().second) st.pop_back(); if (st.empty()) { f(p); return; }
    auto [a, b] = st.back(); auto s2 = st; s2.back().first = a + 1; go(s2);
    for (int k = a + 4; k <= b; k++) if (TYPE[w[a]][w[k]] >= 0) { p[a] = k; p[k] = a; auto s3 = st; s3.back().first = k + 1; s3.push_back({a + 1, k - 1}); go(s3); p[a] = p[k] = -1; } };
  go({{0, n - 1}});
}
static int selftest(const Model &m, const ExpTable &x, unsigned seed) {
  std::mt19937 g(seed); double worst = 0; long long bad = 0, cases = 0;
  for (int c = 0; c < 600; c++) {
    int n = 8 + (int)(g() % 9); Word w(n); for (auto &a : w) a = (uint8_t)(c % 2 ? g() % 4 : 1 + g() % 2); if (c % 3 == 0) w[n / 2] = 0;
    std::vector<PT> S; enumerate(w, [&](const PT &p) { S.push_back(p); }); PT t = S[g() % S.size()]; Marks M(t); int d = (int)(g() % 60), u = g() % 2 ? d : -d; cases++;
    Worst W(m, w), B(m, w, &M, d, u); Ladder<Sum> a(W, Sum{x}), b(W, Sum{x}, &t), z(B, Sum{x}); double zz = 0, best = 1e18, second = 1e18;
    for (auto &s : S) { int e = evalW(B, s); zz += x(e); if (e < best) second = best, best = e; else if (e < second) second = e; }
    worst = std::max(worst, std::fabs(zz / z.z[n] - 1)); auto two = Ladder<Two>(B, Two(), nullptr, false).z[n]; bad += two.a != best || (S.size() > 1 && two.b != second);
    for (int k = 1; k <= n; k++) { Word v(w.begin(), w.begin() + k); double za = Fold<Boltz>(m, v, Boltz{x, false}).total(), zn = 0; enumerate(v, [&](const PT &p) { if (nativeIn(p, t)) zn += x(evalSS(m, v, p)); });
      worst = std::max({worst, std::fabs(za / a.z[k] - 1), std::fabs(zn / b.z[k] - 1)}); }
    // the worst case is a lower bound for random loop tables within +-delta (one independent value for each loop)
    PT s1 = S[g() % S.size()]; Cut cb = cutBound(m, w, s1, t); std::vector<int> f(cb.m + 1, INF);
    for (auto &s : S) { int q = 0; for (int i = 0; i < n; i++) q += s[i] > i && s1[i] == s[i] && t[i] != s[i]; f[q] = std::min(f[q], evalSS(m, w, s)); }
    bad += f != cb.f;
  }
  std::printf("self test: %lld words, largest relative deviation %.2e, mismatches %lld\n", cases, worst, bad); return bad != 0 || worst > 1e-11;
}

int main(int argc, char **argv) {
  std::vector<std::string> A(argv + 1, argv + argc); if (A.empty()) { std::fprintf(stderr, "see the header of kinetics_robust.cpp\n"); return 2; }
  Params P(selfDir(argv[0]) + "/../data/vienna/rna_turner2004.par"); Model m(P); ExpTable x; const std::string &c = A[0];
  auto num = [&](size_t k, double d) { return A.size() > k ? std::atof(A[k].c_str()) : d; };
  if (c == "prefix") printPrefix(m, x, parseWord(A[1]), parseSS(A[2]));
  else if (c == "robust") printRobust(m, x, parseWord(A[1]), parseSS(A[2]));
  else if (c == "barrier") {
    Word w = parseWord(A[1]); PT a = parseSS(A[2]), b = parseSS(A[3]); int ea = evalSS(m, w, a), eb = evalSS(m, w, b); Cut r = cutBound(m, w, a, b);
    std::printf("%s\n%s %d\n%s %d\npairs of the trap that are not in the goal: %d\n", str(w).c_str(), db(a).c_str(), ea, db(b).c_str(), eb, r.m); int best = -INF, bq = 0;
    for (int q = 0; q <= r.m; q++) { std::printf("  lowest energy with exactly %d of them: %d\n", q, r.f[q]); if (q < r.m && q > 0 && r.f[q] > best) best = r.f[q], bq = q; }
    std::printf("every path crosses %d (cut q = %d), barrier >= %d\n", best, bq, best - ea);
    auto d = directPath(m, w, a, b); std::printf("best direct path: saddle %d, barrier %d\n", d.first, d.first - ea); for (auto &s : d.second) std::printf("  %s %d\n", db(s).c_str(), evalSS(m, w, s));
  } else if (c == "safe" || c == "radius") {
    bool sf = c == "safe"; PT t = parseSS(A[1]); Marks M(t); int d = sf ? std::atoi(A[4].c_str()) : 0; size_t q = sf ? 5 : 4; double nm = num(q, .95), pmin = num(q + 1, .99), wm = num(q + 2, .9); int wd = (int)num(q + 3, 50);
    std::string pat = A.size() > q + 4 ? A[q + 4] : std::string(t.size(), '.'); double b;
    auto lo = [](double p) { return std::log(std::max(p, 1e-12) / std::max(1 - p, 1e-12)); };
    Word w = search(t, num(2, 10), (unsigned)num(3, 1), pat, .3, [&](const Word &w) { Prefix r = prefix(m, x, w, t); double s = std::max(0., lo(pmin) - lo(r.p)) + std::max(0., lo(nm) - lo(r.minNative));
      if (s > .3) return -10 * s; double W = worstP(m, x, w, M, sf ? d : wd); if (sf) return 4 * W - 10 * s; s += std::max(0., lo(wm) - lo(W)); return (s < .3 ? radius(m, w, M) / 15. + W : 0.) - 10 * s; }, b);
    std::printf("value %.6f\n", b); Prefix r = prefix(m, x, w, t); printRobust(m, x, w, t); std::printf("  P %.6f  smallest native probability %.6f (k = %d)\n", r.p, r.minNative, r.argmin);
  } else if (c == "frontier") {
    PT t = parseSS(A[1]); Marks M(t); double nm = num(4, .95), b, pmin = num(6, .9901); int d = (int)num(5, 0); std::atomic<long long> cnt{0}; std::string pat = A.size() > 7 ? A[7] : std::string(t.size(), '.');
    auto lo = [](double p) { return std::log(std::max(p, 1e-12) / std::max(1 - p, 1e-12)); };
    Word w = search(t, num(2, 10), (unsigned)num(3, 1), pat, .3, [&](const Word &w) { cnt++; Prefix r = prefix(m, x, w, t); double u = 300 * std::min(0., lo(r.p) - lo(pmin)) + (d ? std::min(lo(r.minNative), lo(nm)) : lo(r.minNative)); if (d && lo(r.p) > lo(pmin) - .05 && r.minNative > nm - .01) u += 2 * worstP(m, x, w, M, d); return u; }, b);
    Prefix r = prefix(m, x, w, t); std::printf("value %.5f, %lld words\n", b, cnt.load()); printRobust(m, x, w, t); std::printf("  P %.6f  smallest native probability %.6f (k = %d)\n", r.p, r.minNative, r.argmin);
  } else if (c == "trap") {
    PT t = parseSS(A[1]); double pm = num(4, .99); int kx = (int)num(5, (double)t.size() - 1), kn = (int)num(6, 5); double b;
    Word w = search(t, num(2, 10), (unsigned)num(3, 1), std::string(t.size(), '.'), .05, [&](const Word &w) { double p = x(evalSS(m, w, t)) / Ladder<Sum>(Worst(m, w), Sum{x}, nullptr, false).z.back(); Trap r = trap(m, x, w, t, kn, kx); return r.p + std::min(0., 2 * (p - pm)) + std::min(0., (double)(-r.e - 900)) / 3000; }, b);
    Trap r = trap(m, x, w, t, kn, kx); std::printf("value %.5f: prefix k = %d has a non-native optimum with energy %d and probability %.5f\n", b, r.k, r.e, r.p); printPrefix(m, x, w, t);
  } else if (c == "fragile") {
    PT t = parseSS(A[1]); double pm = num(4, .95), b;
    Word w = search(t, num(2, 10), (unsigned)num(3, 1), std::string(t.size(), '.'), 2, [&](const Word &w) { double p = x(evalSS(m, w, t)) / Ladder<Sum>(Worst(m, w), Sum{x}, nullptr, false).z.back(); if (p < .5) return -200 + 100 * p; Flip f = flip(m, w, t, 420, 3000); return -std::min(f.ratio, 140.) + 200 * std::min(0., p - pm); }, b);
    printRobust(m, x, w, t); std::printf("  P %.6f\n", prefix(m, x, w, t).p);
  } else if (c == "scan") scan(m, x, std::atoi(A[1].c_str()), A[2]);
  else if (c == "selftest") return selftest(m, x, (unsigned)num(1, 1));
  else return 2;
  return 0;
}

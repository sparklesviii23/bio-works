// Two-state and masked-region design in the Full Turner 2004 model (dangles -d2, 37 C).
//
//   switch_explorer eval WORD T1 T2                 energies, probabilities, third-best structure, barrier bounds
//   switch_explorer bistable T1 T2 SECONDS SEED     search for words with P(T1), P(T2) >= 45 %, then for high barriers
//   switch_explorer masked TA TB MASK SECONDS SEED  search for words that fold into TA, and into TB if the sites MASK (string of . and x) are unpaired
//   switch_explorer selftest                        dynamic programs against enumeration
//
// The engine is ../../turner-designability/tools/full_turner.hpp (read only).
// Build:  c++ -O3 -std=c++17 -o switch_explorer switch_explorer.cpp        Author: Pomirleanu Vlad-Andrei
#include "../../turner-designability/tools/full_turner.hpp"
#include <chrono>
#include <functional>
#include <random>
#include <set>
using namespace ft;
static std::string PAR(const char *argv0) { std::string s = argv0; auto k = s.rfind('/'); return (k == std::string::npos ? "." : s.substr(0, k)) + "/../../turner-designability/data/vienna/rna_turner2004.par"; }
static double now() { using namespace std::chrono; return duration<double>(steady_clock::now().time_since_epoch()).count(); }

// ---------- partition function with a mask and a forbidden pair ----------
struct View {  // sites that must stay unpaired, one pair that is not allowed
  std::vector<char> mask; int fi = -1, fj = -1;
  bool ok(const Word &w, int i, int j) const { return Model::can(w, i, j) && (mask.empty() || (!mask[i] && !mask[j])) && !(i == fi && j == fj); }
};
static double zView(const Model &m, const Word &w, const View &v, const ExpTable &x) {
  int n = (int)w.size(); size_t N = (size_t)(n + 1) * (n + 1);
  static thread_local std::vector<double> qb, qm, qm1, q; qb.assign(N, 0); qm.assign(N, 0); qm1.assign(N, 0); q.assign(n + 1, 1);
  auto at = [&](std::vector<double> &a, int i, int j) -> double & { return a[(size_t)(i * (n + 1) + j)]; };
  for (int d = 4; d < n; d++) for (int i = 0; i + d < n; i++) {
    int j = i + d;
    if (v.ok(w, i, j)) {
      double s = x(m.hairpin(w, i, j));
      for (int k = i + 1; k < j - 4; k++) for (int l = j - 1; l > k + 3; l--) { double b = at(qb, k, l); if (b > 0) s += x(m.interior(w, i, j, k, l)) * b; }
      double y = 0; for (int k = i + 6; k < j - 4; k++) y += at(qm, i + 1, k - 1) * at(qm1, k, j - 1);
      at(qb, i, j) = s + x(m.mlClose(w, i, j)) * y;
    }
    if (i > 0 && j + 1 < n) {
      double s = 0; for (int l = i + 4; l <= j; l++) { double b = at(qb, i, l); if (b > 0) s += b * x(m.mlBranch(w, i, l)); }
      at(qm1, i, j) = s; double y = 0;
      for (int k = i; k + 4 <= j; k++) y += (1 + (k > i ? at(qm, i, k - 1) : 0)) * at(qm1, k, j);
      at(qm, i, j) = y;
    }
  }
  for (int i = n - 1; i >= 0; i--) { double s = q[i + 1]; for (int j = i + 4; j < n; j++) { double b = at(qb, i, j); if (b > 0) s += b * x(m.ext(w, i, j)) * q[j + 1]; } q[i] = s; }
  return q[0];
}

// ---------- barrier: best energy of all structures with exactly q marked pairs, q = 0..Q ----------
static std::vector<int> levels(const Model &m, const Word &w, const std::set<std::pair<int, int>> &mark, int Q) {
  int n = (int)w.size(), C = Q + 1; size_t N = (size_t)(n + 1) * (n + 1) * C;
  std::vector<int> V(N, INF), R0(N, INF), R1(N, INF), R2(N, INF); std::vector<int> *R[3] = {&R0, &R1, &R2};
  auto id = [&](int i, int j, int q) { return (size_t)((i * (n + 1) + j) * C + q); };
  for (int e = 0; e <= n; e++) R0[id(e, e, 0)] = 0;
  for (int d = 1; d <= n; d++) for (int i = 0; i + d <= n; i++) {
    int j = i + d, b = j - 1;
    if (Model::can(w, i, b)) {
      int o = (int)mark.count({i, b});
      for (int q = o; q < C; q++) {
        int r = q - o, v = r == 0 ? m.hairpin(w, i, b) : INF;
        for (int k = i + 1; k < b - 4; k++) for (int l = k + 4; l < b; l++) { int y = V[id(k, l, r)]; if (y < INF) v = std::min(v, y + m.interior(w, i, b, k, l)); }
        int y = R2[id(i + 1, b, r)]; if (y < INF) v = std::min(v, y + m.mlClose(w, i, b));
        V[id(i, b, q)] = v;
      }
    }
    for (int q = 0; q < C; q++) for (int a = 0; a < 3; a++) {
      int s = (*R[a])[id(i + 1, j, q)];
      for (int k = i + 4; k < j; k++) if (Model::can(w, i, k) && i > 0 && k + 1 < n) for (int q1 = 0; q1 <= q; q1++) {
        int x = V[id(i, k, q1)], y = (*R[std::max(a - 1, 0)])[id(k + 1, j, q - q1)]; if (x < INF && y < INF) s = std::min(s, x + y + m.mlBranch(w, i, k)); }
      (*R[a])[id(i, j, q)] = s;
    }
  }
  std::vector<std::vector<int>> W(C, std::vector<int>(n + 1, INF)); W[0][n] = 0;
  for (int i = n - 1; i >= 0; i--) for (int q = 0; q < C; q++) {
    int s = W[q][i + 1];
    for (int k = i + 4; k < n; k++) if (Model::can(w, i, k)) for (int q1 = 0; q1 <= q; q1++) { int x = V[id(i, k, q1)], y = W[q - q1][k + 1]; if (x < INF && y < INF) s = std::min(s, x + y + m.ext(w, i, k)); }
    W[q][i] = s;
  }
  std::vector<int> r; for (int q = 0; q < C; q++) r.push_back(W[q][0]); return r;
}
static std::set<std::pair<int, int>> pairsOf(const std::vector<int> &p) { std::set<std::pair<int, int>> s; for (int i = 0; i < (int)p.size(); i++) if (p[i] > i) s.insert({i, p[i]}); return s; }
static std::set<std::pair<int, int>> minus(const std::set<std::pair<int, int>> &a, const std::set<std::pair<int, int>> &b) { std::set<std::pair<int, int>> r; for (auto &x : a) if (!b.count(x)) r.insert(x); return r; }
struct Bar { int b, q, side; };
static Bar barrier(const Model &m, const Word &w, const std::vector<int> &t1, const std::vector<int> &t2) {
  auto a = minus(pairsOf(t1), pairsOf(t2)), b = minus(pairsOf(t2), pairsOf(t1)); int top = std::max(evalSS(m, w, t1), evalSS(m, w, t2)); Bar r{-INF, 0, 0};
  for (int s = 0; s < 2; s++) { auto &mk = s ? b : a; auto L = levels(m, w, mk, (int)mk.size()); for (int q = 0; q < (int)L.size(); q++) if (L[q] - top > r.b) r = {L[q] - top, q, s}; }
  return r;
}

// ---------- compatible words: random letters on the components of T1 u T2 ----------
struct Space {
  int n; std::vector<std::vector<int>> adj; std::vector<std::vector<int>> comp; std::vector<int> cid; std::mt19937 g;
  Space(const std::vector<int> &a, const std::vector<int> &b, unsigned seed) : n((int)a.size()), adj(n), cid(n, -1), g(seed) {
    for (int i = 0; i < n; i++) { if (a[i] >= 0) adj[i].push_back(a[i]); if (b[i] >= 0 && b[i] != a[i]) adj[i].push_back(b[i]); }
    for (int i = 0; i < n; i++) if (cid[i] < 0) { std::vector<int> c{i}; cid[i] = (int)comp.size(); for (size_t k = 0; k < c.size(); k++) for (int y : adj[c[k]]) if (cid[y] < 0) { cid[y] = cid[i]; c.push_back(y); } comp.push_back(c); }
  }
  void fill(Word &w, int c) {  // uniform over letters with a legal neighbour, rejection on the component
    for (;;) {
      bool ok = true; static const int W[4][4] = {{3, 3, 3, 3}, {2, 2, 2, 2}, {1, 1, 3, 1}, {0, 0, 2, 0}};
      std::vector<char> set(n, 0);
      for (int i : comp[c]) { int p = -1; for (int y : adj[i]) if (set[y]) { p = y; break; } w[i] = (uint8_t)(p < 0 ? g() % 4 : W[w[p]][g() % 4]); set[i] = 1; }
      for (int i : comp[c]) for (int y : adj[i]) if (TYPE[w[i]][w[y]] < 0) ok = false;
      if (ok) return;
    }
  }
  void mutate(Word &w) {  // new letters on a connected part of a component, legal with respect to the rest
    int s = (int)(g() % (unsigned)n); const auto &co = comp[cid[s]];
    if (co.size() <= 2 || g() % 12 == 0) { fill(w, cid[s]); return; }
    Word o = w;
    for (int t = 0; t < 80; t++) {
      size_t k = 1 + g() % 7; std::vector<int> part{s}; std::vector<char> in(n, 0), done(n, 1); in[s] = 1;
      for (size_t a = 0; a < part.size() && part.size() < k; a++) for (int y : adj[part[a]]) if (!in[y] && part.size() < k) { in[y] = 1; part.push_back(y); }
      for (int i : part) done[i] = 0;
      w = o; bool ok = true;
      for (int i : part) { std::vector<int> c; for (int x = 0; x < 4; x++) { bool l = true; for (int y : adj[i]) if (done[y] && TYPE[x][w[y]] < 0) l = false; if (l) c.push_back(x); } if (c.empty()) { ok = false; break; } w[i] = (uint8_t)c[g() % c.size()]; done[i] = 1; }
      if (ok && w != o) return;
    }
    w = o;
  }
};

static void report(const Model &m, const ExpTable &x, const Word &w, const std::vector<int> &t1, const std::vector<int> &t2) {
  Subopt s(m, w); s.run(1200, 200000); int e1 = evalSS(m, w, t1), e2 = evalSS(m, w, t2); double Z = zView(m, w, View(), x); int third = INF; std::string ts;
  for (auto &o : s.out) if (o.second != t1 && o.second != t2) { third = o.first; ts = db(o.second); break; }
  Bar b = barrier(m, w, t1, t2);
  std::printf("%s\n%s E %d P %.4f\n%s E %d P %.4f\n%s E %d (gap %d)\nbarrier >= %d at level %d of T%d\n", str(w).c_str(), db(t1).c_str(), e1, x(e1) / Z, db(t2).c_str(), e2, x(e2) / Z, ts.c_str(), third, third - std::max(e1, e2), b.b, b.q, b.side + 1);
  std::fflush(stdout);
}

int main(int argc, char **argv) {
  Params P(PAR(argv[0])); Model m(P); ExpTable x; std::string cmd = argc > 1 ? argv[1] : "";
  if (argc > 3 && cmd != "selftest" && (std::strlen(argv[argc > 4 && cmd == "eval" ? 4 : 2]) != std::strlen(argv[3]) || (cmd == "masked" && std::strlen(argv[4]) != std::strlen(argv[3])))) { std::fprintf(stderr, "different lengths\n"); return 2; }
  if (cmd == "eval") { report(m, x, parseWord(argv[2]), parseSS(argv[3]), parseSS(argv[4])); return 0; }
  if (cmd == "bistable") {
    auto t1 = parseSS(argv[2]), t2 = parseSS(argv[3]); double sec = std::atof(argv[4]); unsigned seed = (unsigned)std::atoi(argv[5]); double want = argc > 6 ? std::atof(argv[6]) : 0.46;
    Space S(t1, t2, seed); std::uniform_real_distribution<double> U(0, 1); double t0 = now(); double best = -1e9;
    int n = (int)t1.size(); Word W(n);
    auto prob = [&](const Word &w, double &p1, double &p2) { double Z = zView(m, w, View(), x); p1 = x(evalSS(m, w, t1)) / Z; p2 = x(evalSS(m, w, t2)) / Z; return std::min(p1, p2); };
    // score: min probability below the goal; above it, the certified barrier
    auto score = [&](const Word &w) { double a, b; double v = prob(w, a, b); if (v < want) return std::log(std::max(v, 1e-30)) - std::log(want); return barrier(m, w, t1, t2).b / 100. + 5 * v; };
    while (now() - t0 < sec) {
      Word w(n); for (int c = 0; c < (int)S.comp.size(); c++) S.fill(w, c);
      double v = score(w), start = now(), len = std::min(sec / 4, std::max(25., sec / 8)), T0 = 2.0;
      while (now() - start < len && now() - t0 < sec) {
        double T = T0 * std::pow(0.02, (now() - start) / len); Word o = w; S.mutate(w); double v2 = score(w);
        if (v2 >= v || U(S.g) < std::exp((v2 - v) / T)) { v = v2; if (v > best && v > 0) { best = v; W = w; } } else w = o;
      }
      if (best > 0) { std::printf("# %.0f s, score %.3f\n", now() - t0, best); report(m, x, W, t1, t2); }
    }
    return 0;
  }
  if (cmd == "masked") {
    auto ta = parseSS(argv[2]), tb = parseSS(argv[3]); std::string mk = argv[4]; double sec = std::atof(argv[5]); unsigned seed = (unsigned)std::atoi(argv[6]);
    View v; for (char c : mk) v.mask.push_back(c == 'x'); Space S(ta, tb, seed); std::uniform_real_distribution<double> U(0, 1); double t0 = now(), best = 0; int n = (int)ta.size();
    while (now() - t0 < sec) {
      Word w(n); for (int c = 0; c < (int)S.comp.size(); c++) S.fill(w, c);
      auto pr = [&](const Word &w, double &a, double &b) { a = x(evalSS(m, w, ta)) / zView(m, w, View(), x); b = x(evalSS(m, w, tb)) / zView(m, w, v, x); };
      auto score = [&](const Word &w) { double a, b; pr(w, a, b); return -std::log(1.0001 / a - 1 + 1e-9) / 2 - std::log(1.0001 / b - 1 + 1e-9) / 2 - std::fabs(std::log(1.0001 / a - 1) - std::log(1.0001 / b - 1)) / 2; };
      double val = score(w), start = now(), len = std::min(sec / 3, 15.);
      while (now() - start < len) {
        double T = 1.0 * std::pow(0.02, (now() - start) / len); Word o = w; S.mutate(w); double v2 = score(w);
        if (v2 >= val || U(S.g) < std::exp((v2 - val) / T)) { val = v2; double a, b; pr(w, a, b); if (std::min(a, b) > best) { best = std::min(a, b); if (best > 0.9) std::printf("%s PA %.5f PB|mask %.5f EA %d EB %d\n", str(w).c_str(), a, b, evalSS(m, w, ta), evalSS(m, w, tb)); } } else w = o;
      }
      std::fflush(stdout);
    }
    return 0;
  }
  if (cmd == "selftest") {  // enumeration of all structures
    std::mt19937 g(5); long cnt = 0; double worst = 0; int bad = 0;
    for (int rep = 0; rep < 600; rep++) {
      int n = 8 + (int)(g() % 9); Word w(n); for (auto &c : w) c = (uint8_t)(g() % 4); View v; if (rep % 3) { v.mask.assign(n, 0); for (auto &c : v.mask) c = g() % 5 == 0; }
      std::set<std::pair<int, int>> mk; for (int i = 0; i < n; i++) for (int j = i + 4; j < n; j++) if (Model::can(w, i, j) && g() % 3 == 0) mk.insert({i, j});
      const int Q = 3; std::vector<int> lv(Q + 1, INF); double Z = 0; std::vector<int> p(n, -1);
      std::function<void(int)> go = [&](int i) {
        if (i == n) { int e = evalSS(m, w, p); cnt++; bool ok = true; int q = 0; for (int a = 0; a < n; a++) if (p[a] > a) { q += (int)mk.count({a, p[a]}); if (!v.mask.empty() && (v.mask[a] || v.mask[p[a]])) ok = false; } if (ok) Z += std::exp(-e / RT); if (q <= Q) lv[q] = std::min(lv[q], e); return; }
        if (p[i] >= 0) { go(i + 1); return; }
        go(i + 1); int lim = n; for (int a = 0; a < i; a++) if (p[a] > i) lim = std::min(lim, p[a]);
        for (int j = i + 4; j < lim; j++) if (p[j] < 0 && Model::can(w, i, j)) { p[i] = j; p[j] = i; go(i + 1); p[i] = p[j] = -1; }
      };
      go(0); double z = zView(m, w, v, x); worst = std::max(worst, std::fabs(z / Z - 1)); bad += levels(m, w, mk, Q) != lv;
    }
    std::printf("selftest: 600 words, %ld structures, largest relative error of Z with masks %.2e, %d mismatches of the level tables\n", cnt, worst, bad);
    return bad != 0 || worst > 1e-10;
  }
  std::fprintf(stderr, "usage: see the head of the source file\n"); return 2;
}

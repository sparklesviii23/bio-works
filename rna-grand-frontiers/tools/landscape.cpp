// Complete energy landscapes: all structures of a word, moves = one pair is added or removed.
//
//   landscape word   WORD TARGET                      number of structures and minima, the funnel constant, the deepest traps
//   landscape funnel TARGET SECONDS SEED PMIN [MAXN]  P >= PMIN, smallest funnel constant, then few structures (at most MAXN)
//   landscape glassy TARGET SECONDS SEED PMIN         P >= PMIN, largest barrier of a trap
//   landscape basin  WORD TARGET TRAP                 exact saddle height, the basin of the trap below it, an optimal path
//   landscape exits  WORD TARGET B                    for every structure without a lower neighbour a path to a lower one that climbs at most B
//   landscape selftest SEED                           the saddle heights against a search by relaxation
//
// Saddle height of S: smallest h such that a path from S to the target stays at or below h.  Barrier of S: saddle - E(S).
// Funnel constant of the word: largest barrier of all structures different from the target.
// Build:  c++ -O3 -std=c++17 -pthread -I../../turner-designability/tools -o landscape landscape.cpp
// Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include <atomic>
#include <chrono>
#include <mutex>
#include <queue>
#include <random>
#include <thread>
#include <unordered_map>
using namespace ft;
using PT = std::vector<int>;
typedef uint64_t Code;  // 2 bits per site

struct Land {
  const Model &m; const Word &w; int n; std::vector<Code> s; std::vector<int> e, sad, np; std::unordered_map<Code, int> ix; size_t limit; bool full = true; int target = -1;
  static Code code(const PT &p) { Code c = 0; for (size_t i = 0; i < p.size(); i++) if (p[i] >= 0) c |= (Code)(p[i] > (int)i ? 1 : 2) << (2 * i); return c; }
  PT table(Code c) const { PT p(n, -1), st; for (int i = 0; i < n; i++) { int x = (c >> (2 * i)) & 3; if (x == 1) st.push_back(i); else if (x == 2) { p[i] = st.back(); p[st.back()] = i; st.pop_back(); } } return p; }
  static Code arc(int i, int j) { return (Code)1 << (2 * i) | (Code)2 << (2 * j); }
  Land(const Model &m_, const Word &w_, const PT &t, size_t lim) : m(m_), w(w_), n((int)w_.size()), limit(lim) {
    PT p(n, -1); std::vector<std::pair<int, int>> open{{0, n}}; rec(p, open);
    if (!full) return;
    ix.reserve(2 * s.size()); for (size_t k = 0; k < s.size(); k++) ix[s[k]] = (int)k;
    auto it = ix.find(code(t)); if (it == ix.end()) { full = false; return; } target = it->second;
    flood();
  }
  void rec(PT &p, std::vector<std::pair<int, int>> &open) {  // open intervals, the last one is treated first
    if (!full) return;
    if (open.empty()) { if (s.size() >= limit) { full = false; return; } s.push_back(code(p)); e.push_back(evalSS(m, w, p)); return; }
    auto [a, b] = open.back(); open.pop_back();
    if (b - a < 5) rec(p, open);
    else {
      open.push_back({a + 1, b}); rec(p, open); open.pop_back();
      for (int j = a + 4; j < b; j++) if (TYPE[w[a]][w[j]] >= 0) { p[a] = j; p[j] = a; open.push_back({j + 1, b}); open.push_back({a + 1, j}); rec(p, open); open.pop_back(); open.pop_back(); p[a] = p[j] = -1; }
    }
    open.push_back({a, b});
  }
  std::vector<int> down(int k) const { std::vector<int> r; PT p = table(s[k]); for (int i = 0; i < n; i++) if (p[i] > i) r.push_back(ix.at(s[k] & ~arc(i, p[i]))); return r; }
  std::vector<std::vector<int>> nb;
  void flood() {
    size_t N = s.size(); nb.assign(N, {}); np.assign(N, 0);
    for (size_t k = 0; k < N; k++) { auto d = down((int)k); np[k] = (int)d.size(); for (int x : d) { nb[k].push_back(x); nb[x].push_back((int)k); } }
    std::vector<int> o(N); for (size_t k = 0; k < N; k++) o[k] = (int)k;
    std::sort(o.begin(), o.end(), [&](int a, int b) { return e[a] != e[b] ? e[a] < e[b] : a < b; });
    sad.assign(N, INF); std::vector<int> p(N, -1); std::vector<std::vector<int>> mem(N); int tc = -1;
    auto find = [&](int x) { while (p[x] != x) x = p[x] = p[p[x]]; return x; };
    for (int k : o) {
      p[k] = k; mem[k] = {k}; if (k == target) { tc = k; sad[k] = e[k]; mem[k].clear(); }
      for (int x : nb[k]) if (p[x] >= 0) {
        int a = find(k), b = find(x); if (a == b) continue;
        int t = tc >= 0 ? find(tc) : -1;
        if (a == t || b == t) { int c = a == t ? b : a; for (int y : mem[c]) sad[y] = e[k]; mem[c].clear(); mem[c].shrink_to_fit(); p[c] = t; }
        else { if (mem[a].size() < mem[b].size()) std::swap(a, b); mem[a].insert(mem[a].end(), mem[b].begin(), mem[b].end()); mem[b].clear(); p[b] = a; }
      }
    }
  }
  int barrier(int k) const { return sad[k] - e[k]; }
  bool isMin(int k) const { for (int x : nb[k]) if (e[x] < e[k]) return false; return true; }
  int worst() const { int b = -1; for (size_t k = 0; k < s.size(); k++) if ((int)k != target && (b < 0 || barrier((int)k) > barrier(b) || (barrier((int)k) == barrier(b) && e[k] < e[b]))) b = (int)k; return b; }
  std::string str(int k) const { return db(table(s[k])); }
  // path from a to the target below `cap` with the fewest steps
  std::vector<int> path(int a, int cap, int goalBelow = -INF) const {
    std::vector<int> pr(s.size(), -2); std::queue<int> q; q.push(a); pr[a] = -1;
    while (!q.empty()) { int x = q.front(); q.pop(); if (goalBelow > -INF ? e[x] < goalBelow : x == target) { std::vector<int> r; for (; x >= 0; x = pr[x]) r.push_back(x); std::reverse(r.begin(), r.end()); return r; } for (int y : nb[x]) if (pr[y] == -2 && e[y] <= cap) { pr[y] = x; q.push(y); } }
    return {};
  }
  // structures connected to a by paths strictly below cap
  std::vector<int> basin(int a, int cap) const { std::vector<char> in(s.size(), 0); std::vector<int> r{a}; in[a] = 1; for (size_t k = 0; k < r.size(); k++) for (int y : nb[r[k]]) if (!in[y] && e[y] < cap) { in[y] = 1; r.push_back(y); } return r; }
};
static double prob(const Model &m, const ExpTable &x, const Word &w, const PT &t) { return x(evalSS(m, w, t)) / Fold<Boltz>(m, w, Boltz{x, false}).total(); }

int main(int argc, char **argv) {
  if (argc < 3) { std::fprintf(stderr, "see the header of landscape.cpp\n"); return 2; }
  std::string self = argv[0], dir = self.rfind('/') == std::string::npos ? "." : self.substr(0, self.rfind('/')), mode = argv[1];
  Params P(dir + "/../../turner-designability/data/vienna/rna_turner2004.par"); Model m(P, 2); ExpTable x;
  if (mode == "word" || mode == "basin") {
    Word w = parseWord(argv[2]); PT t = parseSS(argv[3]); Land L(m, w, t, 5000000); if (!L.full) { std::printf("too many structures or wrong target\n"); return 1; }
    size_t mins = 0; std::vector<int> o; for (size_t k = 0; k < L.s.size(); k++) if (L.isMin((int)k)) { mins++; o.push_back((int)k); }
    auto two = Fold<BestTwo>(m, w, BestTwo()).total(); int et = evalSS(m, w, t), wr = L.worst();
    std::printf("%s\n%s\nE %d  gap %d  P %.6f  structures %zu  local minima %zu  funnel constant %d\n", argv[2], argv[3], et, two.a == et ? two.b - et : two.a - et, prob(m, x, w, t), L.s.size(), mins, L.barrier(wr));
    if (mode == "word") {
      std::sort(o.begin(), o.end(), [&](int a, int b) { return L.barrier(a) > L.barrier(b); });
      for (size_t k = 0; k < o.size() && k < 12; k++) if (o[k] != L.target) std::printf("%s  E %5d  saddle %5d  barrier %5d  basin %zu\n", L.str(o[k]).c_str(), L.e[o[k]], L.sad[o[k]], L.barrier(o[k]), L.basin(o[k], L.sad[o[k]]).size());
    } else {
      int a = L.ix.at(Land::code(parseSS(argv[4]))); auto b = L.basin(a, L.sad[a]); auto p = L.path(a, L.sad[a]);
      std::printf("TRAP %s E %d saddle %d barrier %d\nBASIN %zu\n", argv[4], L.e[a], L.sad[a], L.barrier(a), b.size()); for (int k : b) std::printf("%s %d\n", L.str(k).c_str(), L.e[k]);
      std::printf("PATH %zu\n", p.size()); for (int k : p) std::printf("%s %d\n", L.str(k).c_str(), L.e[k]);
    }
    return 0;
  }
  if (mode == "exits") {
    Word w = parseWord(argv[2]); PT t = parseSS(argv[3]); int B = std::atoi(argv[4]); Land L(m, w, t, 5000000); size_t c = 0;
    for (size_t k = 0; k < L.s.size(); k++) if ((int)k != L.target) { bool low = false; for (int y : L.nb[k]) low |= L.e[y] < L.e[k]; if (low) continue; auto p = L.path((int)k, L.e[k] + B, L.e[k]); if (p.empty()) { std::printf("NO EXIT %s\n", L.str((int)k).c_str()); return 1; } c++; for (int x : p) std::printf("%s ", L.str(x).c_str()); std::printf("\n"); }
    std::fprintf(stderr, "%zu structures, %zu exits\n", L.s.size(), c); return 0;
  }
  if (mode == "selftest") {
    std::mt19937 g((unsigned)std::atoi(argv[2])); int bad = 0, cnt = 0;
    while (cnt < 300) {
      int n = 12 + (int)(g() % 5); Word w(n); for (auto &c : w) c = (uint8_t)(g() % 4); Subopt s(m, w); s.run(0, 10); PT t = s.out[0].second; Land L(m, w, t, 100000); if (!L.full || L.s.size() < 10) continue; cnt++;
      std::vector<int> d(L.s.size(), INF); d[L.target] = L.e[L.target]; bool ch = true;
      while (ch) { ch = false; for (size_t k = 0; k < d.size(); k++) for (size_t y = 0; y < d.size(); y++) { PT a = L.table(L.s[k]), b = L.table(L.s[y]); int df = 0; for (int i = 0; i < n; i++) df += a[i] != b[i]; if (df != 2) continue; bool sub = true, sup = true; for (int i = 0; i < n; i++) { if (a[i] >= 0 && b[i] != a[i]) sub = false; if (b[i] >= 0 && a[i] != b[i]) sup = false; } if (!sub && !sup) continue; int v = std::max(L.e[k], d[y]); if (v < d[k]) d[k] = v, ch = true; } if (d.size() > 400) break; }
      if (d.size() > 400) { cnt--; continue; }
      for (size_t k = 0; k < d.size(); k++) bad += d[k] != L.sad[k];
    }
    std::printf("selftest: %d words, %d wrong saddle heights\n", cnt, bad); return bad != 0;
  }
  // searches
  PT t = parseSS(argv[2]); int n = (int)t.size(); double secs = std::atof(argv[3]); unsigned seed = (unsigned)std::atoi(argv[4]); double pmin = std::atof(argv[5]); size_t maxn = argc > 6 ? (size_t)std::atol(argv[6]) : 60000; bool glassy = mode == "glassy";
  std::mutex mu; double best = -1e18; auto t0 = std::chrono::steady_clock::now(); auto el = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); };
  auto search_trial = [&](unsigned id) {
    std::mt19937 g(seed * 1000 + id); auto U = [&] { return g() / 4294967296.; };
    while (el() < secs) {
      Word w(n); auto set = [&](int i) { if (t[i] < 0) { w[i] = (uint8_t)(g() % 4); return; } int a = std::min(i, t[i]), b = std::max(i, t[i]), k = (int)(U() < .7 ? g() % 2 : g() % 6); w[a] = (uint8_t)TX[k]; w[b] = (uint8_t)TY[k]; };
      for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) set(i);
      auto value = [&](double &p, int &B, size_t &N) {
        p = prob(m, x, w, t); B = -1; N = 0; if (p < pmin) return -2000 + 400 * std::log(p / pmin);
        Land L(m, w, t, maxn); N = L.s.size(); if (!L.full) return -1500.; B = L.barrier(L.worst()); return glassy ? (double)B : -(double)B - (double)N / 100.;
      };
      double p; int B; size_t N; double v = value(p, B, N), T = 60; int stale = 0;
      while (stale < 40 * n && el() < secs) {
        Word o = w; int k = 1 + (int)(g() % 3); while (k--) set((int)(g() % n)); if (o == w) continue;
        double p2; int B2; size_t N2; double v2 = value(p2, B2, N2);
        if (v2 >= v || U() < std::exp((v2 - v) / T)) { if (v2 > v + 1e-9) stale = 0; v = v2; p = p2; B = B2; N = N2; } else w = o;
        stale++; T = std::max(T * .998, 1.);
        if (p >= pmin && B >= 0 && v > best) { std::lock_guard<std::mutex> l(mu); if (v > best + 1e-9) { best = v; std::printf("%s P %.5f funnel constant %d structures %zu\n", str(w).c_str(), p, B, N); std::fflush(stdout); } }
      }
    }
  };
  std::vector<std::thread> th; unsigned c = std::max(1u, std::thread::hardware_concurrency() - 2); for (unsigned k = 0; k < c; k++) th.emplace_back(search_trial, k); for (auto &h : th) h.join();
}

// Exact explorer for the integer Turner 2004 model: folding, cross-checks, exhaustive design tables.
// Build:  c++ -O3 -std=c++17 -pthread -o turner_explorer turner_explorer.cpp
// Author: Pomirleanu Vlad-Andrei
#include "turner2004.hpp"
#include <atomic>
#include <cstring>
#include <map>
#include <mutex>
#include <random>
#include <thread>
#include <unordered_map>
using namespace t04;

static Model parseModel(const char *s) {
  Model m;
  if (!std::strncmp(s, "turner", 6)) { m.kind = 0; if (s[6]) m.clip = std::atoi(s + 6); }  // turner<clip>
  else if (!std::strncmp(s, "wc", 2)) { m.kind = 1; m.theta = s[2] ? std::atoi(s + 2) : 3; }
  else if (!std::strncmp(s, "gu", 2)) { m.kind = 2; m.theta = s[2] ? std::atoi(s + 2) : 3; }
  else { std::fprintf(stderr, "model: turner | wc<theta> | gu<theta>\n"); std::exit(2); }
  return m;
}

// Brute force: enumerate every structure, evaluate it by loop decomposition, compare with the DP.
static int crosscheck(int perLen, int seed) {
  std::mt19937 rng(seed);
  long long words = 0, structs = 0, bad = 0;
  for (const char *mn : {"turner", "wc3", "gu3", "wc0", "gu1"}) {
    Model m = parseModel(mn);
    for (int n = 8; n <= 16; n++) {
      if (m.theta < 3 && n > 12) continue;
      std::vector<std::string> all;
      allStructures(n, m.theta, all);
      std::vector<std::vector<int>> tabs;
      for (auto &s : all) tabs.push_back(pairTable(s));
      for (int r = 0; r < perLen; r++) {
        std::vector<int> w(n);
        int mode = r % 4;  // uniform, GC-rich, GU-rich, hairpin-like
        for (int i = 0; i < n; i++) w[i] = mode == 1 ? (rng() % 5 ? 1 + rng() % 2 : rng() % 4) : mode == 2 ? (rng() % 5 ? 2 + rng() % 2 : rng() % 4) : rng() % 4;
        if (mode == 3) for (int i = 0; i < n / 2 - 1; i++) w[n - 1 - i] = 3 - w[i];
        int e1 = INF, cnt = 0, e2 = INF; size_t best = 0;
        for (size_t k = 0; k < all.size(); k++) {
          int e = evalLoops(m, w, tabs[k]);
          if (e >= INF) continue;
          structs++;
          if (e < e1) { e2 = e1; e1 = e; cnt = 1; best = k; } else if (e == e1) cnt++; else if (e < e2) e2 = e;
        }
        Zuker z(m, n);
        Val v = z.fold(w);
        words++;
        bool ok = v.e1 == e1 && v.cnt == cnt && v.e2 == e2 && (cnt != 1 || bracket(v.op, v.cl, n) == all[best]);
        if (!ok) { bad++; std::printf("MISMATCH %s %s dp(%d,%d,%d) brute(%d,%d,%d)\n", mn, str(w).c_str(), v.e1, v.cnt, v.e2, e1, cnt, e2); }
      }
    }
    std::printf("%s: cumulative words=%lld compatible structures=%lld mismatches=%lld\n", mn, words, structs, bad);
  }
  return bad != 0;
}

// Least energy of a target over all words (tree DP over pair types).
static int minEnergy(const Model &m, const std::string &s) {
  auto p = pairTable(s);
  int n = (int)s.size();
  std::vector<std::vector<int>> best(n, std::vector<int>(6, INF));
  auto minOver = [&](int k, auto f) { int b = INF; for (int u = 0; u < (m.kind == 1 ? 4 : 6); u++) if (best[k][u] < INF) b = std::min(b, best[k][u] + f(u)); return b; };
  for (int i = n - 1; i >= 0; i--) if (p[i] > i) {
    int j = p[i];
    std::vector<int> br; int unp = 0;
    for (int k = i + 1; k < j;) { if (p[k] > k) { br.push_back(k); k = p[k] + 1; } else { unp++; k++; } }
    for (int t = 0; t < (m.kind == 1 ? 4 : 6); t++) {
      int e;
      if (br.empty()) e = unp < m.theta ? INF : m.hairpin(unp, t);
      else if (br.size() == 1) e = minOver(br[0], [&](int u) { return m.interior(br[0] - i - 1, j - p[br[0]] - 1, t, u); });
      else { e = m.mlClose(t) + m.mlUnp() * unp; for (int k : br) e += minOver(k, [&](int u) { return m.mlBranch(u); }); }
      best[i][t] = e;
    }
  }
  int e = 0;
  for (int i = 0; i < n;) { if (p[i] > i) { e += minOver(i, [&](int u) { return m.ext(u); }); i = p[i] + 1; } else i++; }
  return e;
}
static int minStem(const std::string &s) {
  auto p = pairTable(s);
  int n = (int)s.size(), best = 1 << 20;
  for (int i = 0; i < n; i++) if (p[i] > i && !(i > 0 && p[i] + 1 < n && p[i - 1] == p[i] + 1)) {
    int l = 1; while (p[i + l] == p[i] - l && i + l < p[i] - l) l++;
    best = std::min(best, l);
  }
  return best;
}

struct Rec { int gap = -1; uint64_t word = 0; long long count = 0; };
struct KeyHash { size_t operator()(const std::pair<uint64_t, uint64_t> &k) const { return k.first * 0x9E3779B97F4A7C15ull ^ (k.second * 0xC2B2AE3D27D4EB4Full >> 7); } };
using Table = std::unordered_map<std::pair<uint64_t, uint64_t>, Rec, KeyHash>;

// Fold all 4^n words; return, for each structure that is a unique optimum, the number of designs and the largest gap.
static Table exhaustive(const Model &m, int n, int threads) {
  int pre = std::min(n, 4), tasks = 1 << (2 * pre);
  std::atomic<int> next{0};
  std::vector<Table> tabs(threads);
  std::vector<std::thread> th;
  for (int t = 0; t < threads; t++) th.emplace_back([&, t] {
    Zuker z(m, n);
    Table &tab = tabs[t];
    for (int k; (k = next++) < tasks;) {
      uint64_t code = k;
      for (int i = 0; i < pre; i++) z.column(i, code >> (2 * i) & 3);
      std::vector<int> st(n + 1, 0);
      auto rec = [&](auto &self, int j, uint64_t c) -> void {
        if (j == n) {
          const Val &v = z.W[n];
          if (v.cnt == 1) {
            Rec &r = tab[{v.op, v.cl}];
            r.count++;
            int gap = v.e2 >= INF ? INF : v.e2 - v.e1;
            if (gap > r.gap) { r.gap = gap; r.word = c; }
          }
          return;
        }
        for (int b = 0; b < 4; b++) { z.column(j, b); self(self, j + 1, c | (uint64_t)b << (2 * j)); }
      };
      rec(rec, pre, code);
    }
  });
  for (auto &x : th) x.join();
  Table all;
  for (auto &tab : tabs) for (auto &kv : tab) {
    Rec &r = all[kv.first];
    r.count += kv.second.count;
    if (kv.second.gap > r.gap) { r.gap = kv.second.gap; r.word = kv.second.word; }
  }
  return all;
}
static std::string decode(uint64_t c, int n) { std::string s; for (int i = 0; i < n; i++) s += baseChar(c >> (2 * i) & 3); return s; }

// Interval-DP certificate tables for formal/Turner/ZukerSound.lean:
// V i j (pair), R m i e (content of [i,e) with at least m branches), W i (suffix from i).
// Entries are stored with 16 bits and offset 32768; unused entries are 0.
static void certificate(const Model &m, const std::vector<int> &w) {
  const int BIG = 15000;
  int n = (int)w.size(), c = n + 1;
  std::vector<int> V(c * c, INF), R[3], W(c + 1, 0);
  for (auto &r : R) r.assign(c * c, INF);
  auto can = [&](int i, int j) { return j - i - 1 >= m.theta && m.type(w[i], w[j]) >= 0; };
  for (int e = 0; e <= n; e++) { R[0][e * c + e] = 0; R[1][e * c + e] = R[2][e * c + e] = BIG; }
  for (int d = 1; d <= n; d++) for (int i = 0; i + d <= n; i++) {
    int e = i + d, j = e - 1;
    if (can(i, j)) {
      int t = m.type(w[i], w[j]);
      int v = std::min(m.hairpin(j - i - 1, t), m.mlClose(t) + R[2][(i + 1) * c + j]);
      for (int k = i + 1; k < j; k++) for (int l = k + 1; l < j; l++) if (can(k, l))
        v = std::min(v, m.interior(k - i - 1, j - l - 1, t, m.type(w[k], w[l])) + V[k * c + l]);
      V[i * c + j] = v;
    }
    for (int q = 0; q < 3; q++) {
      int r = m.mlUnp() + R[q][(i + 1) * c + e];
      for (int k = i + 1; k < e; k++) if (can(i, k)) r = std::min(r, m.mlBranch(m.type(w[i], w[k])) + V[i * c + k] + R[q ? q - 1 : 0][(k + 1) * c + e]);
      R[q][i * c + e] = r;
    }
  }
  for (int i = n - 1; i >= 0; i--) {
    W[i] = W[i + 1];
    for (int k = i + 1; k < n; k++) if (can(i, k)) W[i] = std::min(W[i], m.ext(m.type(w[i], w[k])) + V[i * c + k] + W[k + 1]);
  }
  auto hex = [&](const std::vector<int> &a, int len) {
    std::string s;
    for (int k = len - 1; k >= 0; k--) { char b[8]; std::snprintf(b, 8, "%04x", a[k] >= INF ? 0 : a[k] + 32768); s += b; }
    size_t p = s.find_first_not_of('0');
    return "0x" + (p == std::string::npos ? "0" : s.substr(p));
  };
  std::printf("%d\n%s\n%s\n%s\n%s\n%s\n", c, hex(V, c * c).c_str(), hex(R[0], c * c).c_str(), hex(R[1], c * c).c_str(), hex(R[2], c * c).c_str(), hex(W, n + 1).c_str());
}

int main(int argc, char **argv) {
  std::string cmd = argc > 1 ? argv[1] : "";
  if (cmd == "crosscheck") return crosscheck(argc > 2 ? std::atoi(argv[2]) : 200, argc > 3 ? std::atoi(argv[3]) : 1);
  if (cmd == "fold" && argc >= 4) {
    Model m = parseModel(argv[2]);
    auto w = word(argv[3]);
    Zuker z(m, (int)w.size());
    Val v = z.fold(w);
    std::printf("mfe=%d count=%d second=%d gap=%d %s\n", v.e1, v.cnt, second(v), second(v) >= INF ? -1 : second(v) - v.e1, w.size() <= 64 ? bracket(v.op, v.cl, (int)w.size()).c_str() : "");
    return 0;
  }
  if (cmd == "eval" && argc >= 5) { std::printf("%d\n", evalLoops(parseModel(argv[2]), word(argv[3]), pairTable(argv[4]))); return 0; }
  if (cmd == "cert" && argc >= 4) { certificate(parseModel(argv[2]), word(argv[3])); return 0; }
  if (cmd == "minenergy" && argc >= 4) { std::printf("%d\n", minEnergy(parseModel(argv[2]), argv[3])); return 0; }
  if (cmd == "exhaust" && argc >= 4) {  // exhaust <model> <n> [threads] : one line per structure
    Model m = parseModel(argv[2]);
    int n = std::atoi(argv[3]), th = argc > 4 ? std::atoi(argv[4]) : 10;
    Table t = exhaustive(m, n, th);
    std::vector<std::string> all;
    allStructures(n, m.theta, all);
    for (auto &s : all) {
      auto p = pairTable(s);
      uint64_t op = 0, cl = 0;
      for (int i = 0; i < n; i++) { if (p[i] > i) op |= 1ull << i; else if (p[i] >= 0) cl |= 1ull << i; }
      auto it = t.find({op, cl});
      int me = minEnergy(m, s), ms = s.find('(') == std::string::npos ? 0 : minStem(s);
      if (it == t.end()) std::printf("%s designs=0 gap=0 word=- minE=%d minstem=%d\n", s.c_str(), me, ms);
      else std::printf("%s designs=%lld gap=%d word=%s minE=%d minstem=%d\n", s.c_str(), it->second.count, it->second.gap, decode(it->second.word, n).c_str(), me, ms);
    }
    return 0;
  }
  std::fprintf(stderr, "usage: turner_explorer crosscheck [per-length] [seed]\n"
                       "       turner_explorer fold MODEL WORD\n       turner_explorer eval MODEL WORD STRUCTURE\n"
                       "       turner_explorer cert MODEL WORD\n       turner_explorer minenergy MODEL STRUCTURE\n       turner_explorer exhaust MODEL N [threads]\n");
  return 2;
}

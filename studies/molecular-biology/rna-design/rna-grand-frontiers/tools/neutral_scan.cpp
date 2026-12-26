// Neutral networks of all designable targets of one length, exhaustively.
//
//   neutral_scan scan N FILE             all 4^N words are folded.  For every target with at least one unique design:
//                                        number of words, of connected components under point mutations, of realised
//                                        orientation classes, of components if pair exchanges are allowed too, of isolated words
//   neutral_scan list TARGET             the complete neutral network of one target with its components
//
// Orientation class: for every pair of the target, is the 5' letter a purine?  A point mutation cannot change it.
// Pair exchange: both letters of one target pair are replaced at the same time.
// Build:  c++ -O3 -std=c++17 -pthread -I../../turner-designability/tools -o neutral_scan neutral_scan.cpp
// Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include <atomic>
#include <numeric>
#include <set>
#include <thread>
#include <unordered_map>
using namespace ft;
static const int BIG = 1000000;

struct Cell { int a, b; uint64_t s; };
static const Cell NONE{BIG, BIG, 0}, ZERO{0, BIG, 0};
static inline void put(Cell &c, const Cell &x) { if (x.a < c.a) { c.b = std::min(c.a, x.b); c.a = x.a; c.s = x.s; } else if (x.a < c.b) c.b = x.a; }
static inline Cell mul(const Cell &x, const Cell &y, int e) { return {x.a + y.a + e, std::min(x.a + y.b, x.b + y.a) + e, x.s | y.s}; }
static inline uint64_t arc(int i, int j) { return (1ull << (2 * i)) | (2ull << (2 * j)); }

// Folding with traceback in the value (2 bits per site), letter by letter; the tables of a prefix are reused.
struct Scan {
  static const int N = 20;
  const Model &m; int n; Word w; Cell qb[N][N], qm1[N][N], qm[N][N], f[N + 1]; std::vector<int> &out;
  std::unordered_map<uint64_t, int> &id; std::vector<uint64_t> &names; std::atomic_flag &mu;
  std::unordered_map<uint64_t, int> local;
  Scan(const Model &m_, int n_, std::vector<int> &o, std::unordered_map<uint64_t, int> &i, std::vector<uint64_t> &nm, std::atomic_flag &f_) : m(m_), n(n_), w(n_), out(o), id(i), names(nm), mu(f_) {
    for (auto &r : qb) for (auto &c : r) c = NONE; for (auto &r : qm) for (auto &c : r) c = NONE; for (auto &r : qm1) for (auto &c : r) c = NONE; f[0] = ZERO;
  }
  void exterior(int j) { Cell c = f[j]; for (int i = j - 4; i >= 0; i--) if (TYPE[w[i]][w[j]] >= 0) put(c, mul(f[i], qb[i][j], m.ext(w, i, j))); f[j + 1] = c; }
  void letter(int j) {
    if (j > 0) {
      int h = j - 1; exterior(h);
      if (n >= 12) for (int k = h - 4; k >= 1; k--) {
        Cell c = h - 1 >= k + 4 ? qm1[k][h - 1] : NONE;
        if (TYPE[w[k]][w[h]] >= 0) { Cell x = qb[k][h]; int b = m.mlBranch(w, k, h); x.a += b; x.b += b; put(c, x); }
        qm1[k][h] = c; Cell d = NONE;
        for (int r = k; r + 4 <= h; r++) { const Cell &x = qm1[r][h]; if (x.a >= BIG) continue; put(d, x); if (r - 1 >= k + 4 && qm[k][r - 1].a < BIG) put(d, mul(qm[k][r - 1], x, 0)); }
        qm[k][h] = d;
      }
    }
    for (int i = j - 4; i >= 0; i--) {
      if (TYPE[w[i]][w[j]] < 0) { qb[i][j] = NONE; continue; }
      Cell c{m.hairpin(w, i, j), BIG, 0};
      for (int k = i + 1; k < j - 4; k++) for (int l = k + 4; l < j; l++) if (TYPE[w[k]][w[l]] >= 0) { Cell y = qb[k][l]; int x = m.interior(w, i, j, k, l); y.a += x; y.b += x; put(c, y); }
      if (j - i >= 11) {
        Cell d = NONE;
        for (int r = i + 6; r + 4 <= j - 1; r++) if (qm1[r][j - 1].a < BIG && qm[i + 1][r - 1].a < BIG) put(d, mul(qm[i + 1][r - 1], qm1[r][j - 1], 0));
        if (d.a < BIG) { int x = m.mlClose(w, i, j); d.a += x; d.b += x; put(c, d); }
      }
      c.s |= arc(i, j); qb[i][j] = c;
    }
  }
  void finish(uint64_t code) {
    exterior(n - 1); const Cell &c = f[n];
    if (c.b - c.a <= 0) { out[code] = -1; return; }
    auto it = local.find(c.s); int k;
    if (it == local.end()) { while (mu.test_and_set()) {} auto jt = id.find(c.s); if (jt == id.end()) { k = (int)names.size(); names.push_back(c.s); id[c.s] = k; } else k = jt->second; mu.clear(); local[c.s] = k; } else k = it->second;
    out[code] = k;
  }
  void go(int j, uint64_t code) { if (j == n) { finish(code); return; } for (int x = 0; x < 4; x++) { w[j] = (uint8_t)x; letter(j); go(j + 1, code << 2 | (uint64_t)x); } }
  void prefix(uint64_t code, int len) { for (int j = 0; j < len; j++) { w[j] = (code >> (2 * (len - 1 - j))) & 3; letter(j); } go(len, code); }
};
static std::string name(uint64_t s, int n) { std::string r; for (int i = 0; i < n; i++) r += ".()"[(s >> (2 * i)) & 3]; return r; }
static int find(std::vector<int> &p, int x) { while (p[x] != x) x = p[x] = p[p[x]]; return x; }

struct Net { size_t words = 0, comp = 0, classes = 0, wide = 0, isolated = 0, big = 0; };
static Net analyse(const std::vector<uint64_t> &ws, const std::vector<int> &t, int n, std::vector<int> *lab = nullptr) {
  Net r; r.words = ws.size();
  std::unordered_map<uint64_t, int> ix; for (size_t k = 0; k < ws.size(); k++) ix[ws[k]] = (int)k;
  std::vector<int> p(ws.size()), q(ws.size()), deg(ws.size(), 0); std::iota(p.begin(), p.end(), 0); std::iota(q.begin(), q.end(), 0);
  std::set<uint32_t> cls;
  auto sh = [&](int i) { return 2 * (n - 1 - i); };
  for (size_t k = 0; k < ws.size(); k++) {
    uint32_t c = 0; int b = 0;
    for (int i = 0; i < n; i++) if (t[i] > i) { int x = (ws[k] >> sh(i)) & 3; c |= (uint32_t)(x == 0 || x == 2) << b++; }
    cls.insert(c);
    for (int i = 0; i < n; i++) for (uint64_t d = 1; d < 4; d++) { auto it = ix.find(ws[k] ^ (d << sh(i))); if (it != ix.end()) { deg[k]++; p[find(p, (int)k)] = find(p, it->second); q[find(q, (int)k)] = find(q, it->second); } }
    for (int i = 0; i < n; i++) if (t[i] > i) for (uint64_t a = 0; a < 4; a++) for (uint64_t d = 0; d < 4; d++) if (a | d) { auto it = ix.find(ws[k] ^ (a << sh(i)) ^ (d << sh(t[i]))); if (it != ix.end()) q[find(q, (int)k)] = find(q, it->second); }
  }
  std::map<int, size_t> sz; for (size_t k = 0; k < ws.size(); k++) { sz[find(p, (int)k)]++; r.wide += find(q, (int)k) == (int)k; r.isolated += deg[k] == 0; }
  r.comp = sz.size(); r.classes = cls.size(); for (auto &s : sz) r.big = std::max(r.big, s.second);
  if (lab) { *lab = {}; for (size_t k = 0; k < ws.size(); k++) lab->push_back(find(p, (int)k)); }
  return r;
}

int main(int argc, char **argv) {
  if (argc < 3) { std::fprintf(stderr, "see the header of neutral_scan.cpp\n"); return 2; }
  std::string self = argv[0], dir = self.rfind('/') == std::string::npos ? "." : self.substr(0, self.rfind('/'));
  Params P(dir + "/../../turner-designability/data/vienna/rna_turner2004.par"); Model m(P, 2);
  std::string mode = argv[1]; int n = mode == "scan" ? std::atoi(argv[2]) : (int)std::strlen(argv[2]);
  if (n < 6 || n > 14) return 2;
  std::vector<int> out(1ull << (2 * n)); std::unordered_map<uint64_t, int> id; std::vector<uint64_t> names; std::atomic_flag mu = ATOMIC_FLAG_INIT;
  std::atomic<uint64_t> next{0}; const int len = 4; std::vector<std::thread> th; unsigned T = std::max(1u, std::thread::hardware_concurrency() - 2);
  for (unsigned k = 0; k < T; k++) th.emplace_back([&] { auto s = std::make_unique<Scan>(m, n, out, id, names, mu); for (uint64_t c; (c = next++) < (1ull << (2 * len));) s->prefix(c, len); });
  for (auto &h : th) h.join();
  std::vector<std::vector<uint64_t>> by(names.size()); for (uint64_t c = 0; c < out.size(); c++) if (out[c] >= 0) by[out[c]].push_back(c);
  if (mode == "list") {
    for (size_t k = 0; k < names.size(); k++) if (name(names[k], n) == argv[2]) {
      std::vector<int> lab; Net r = analyse(by[k], parseSS(argv[2]), n, &lab);
      std::printf("%s words=%zu components=%zu classes=%zu wide=%zu isolated=%zu largest=%zu\n", argv[2], r.words, r.comp, r.classes, r.wide, r.isolated, r.big);
      for (size_t x = 0; x < by[k].size(); x++) { std::string s; for (int i = 0; i < n; i++) s += LET[(by[k][x] >> (2 * (n - 1 - i))) & 3]; std::printf("%s %d\n", s.c_str(), lab[x]); }
    }
    return 0;
  }
  std::map<std::string, Net> res; std::vector<std::pair<std::string, size_t>> ord; for (size_t k = 0; k < names.size(); k++) ord.push_back({name(names[k], n), k});
  std::sort(ord.begin(), ord.end()); FILE *f = std::fopen(argv[3], "w");
  size_t multi = 0, beyond = 0, wide = 0;
  for (auto &o : ord) {
    if (o.first.find('(') == std::string::npos) { std::fprintf(f, "%s words=%zu (open chain)\n", o.first.c_str(), by[o.second].size()); continue; }
    Net r = analyse(by[o.second], parseSS(o.first), n);
    std::fprintf(f, "%s words=%zu components=%zu classes=%zu components_with_pair_exchange=%zu isolated=%zu largest=%zu\n", o.first.c_str(), r.words, r.comp, r.classes, r.wide, r.isolated, r.big);
    multi += r.comp > 1; beyond += r.comp > r.classes; wide += r.wide > 1;
  }
  std::fclose(f);
  std::printf("n=%d targets with a pair: %zu, disconnected: %zu, more components than orientation classes: %zu, disconnected with pair exchanges: %zu\n", n, ord.size() - 1, multi, beyond, wide);
}

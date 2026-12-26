// Exhaustive scan: folds all 4^n words of length n and lists every structure that is a unique optimum, with the largest
// gap, one best word and the number of words.
//
//   full_scan full|full0|core N FILE        full: Full Turner 2004 -d2, full0: -d0, core: the model of phase 1
//
// Words are built letter by letter; the tables of a prefix are reused for all its extensions.
// Build:  c++ -O3 -std=c++17 -pthread -o full_scan full_scan.cpp        Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include "turner2004.hpp"
#include <atomic>
#include <memory>
#include <thread>
#include <unordered_map>

static const int N = 24, BIG = 1000000;

struct FullE {  // Full Turner 2004
  const ft::Params &P; int d; int h3[1024], h4[4096]; std::vector<int> h6;
  FullE(const ft::Params &p, int dangles) : P(p), d(dangles), h6(65536) {
    ft::Model m(p, dangles);
    auto fill = [&](int len, int *t) {
      for (int c = 0; c < 1 << (2 * len); c++) { ft::Word w(len); for (int k = 0; k < len; k++) w[k] = (c >> (2 * (len - 1 - k))) & 3; t[c] = ft::TYPE[w[0]][w[len - 1]] >= 0 ? m.hairpin(w, 0, len - 1) : 0; }
    };
    fill(5, h3); fill(6, h4); fill(8, h6.data());
  }
  static int type(int x, int y) { return ft::TYPE[x][y]; }
  int au(int t) const { return t > 1 ? P.termAU : 0; }
  int hairpin(const uint8_t *w, uint64_t code, int i, int j, int t) const {  // code: letters up to j, two bits each
    int l = j - i - 1;
    if (l == 3) return h3[code & 1023];
    if (l == 4) return h4[code & 4095];
    if (l == 6) return h6[code & 65535];
    return P.hp[l] + P.mmH[t][w[i + 1]][w[j - 1]];
  }
  int interior(const uint8_t *w, int i, int j, int k, int l, int t, int u0) const {
    int a = k - i - 1, b = j - l - 1, u = ft::REV[u0];
    if (a + b == 0) return P.stack[t][u];
    if (!a || !b) return P.bu[a + b] + (a + b == 1 ? P.stack[t][u] : au(t) + au(u));
    int si = w[i + 1], sj = w[j - 1], sk = w[k - 1], sl = w[l + 1];
    if (a + b == 2) return P.i11[t][u][si][sj];
    if (a + b == 3) return a == 1 ? P.i21[t][u][si][sl][sj] : P.i21[u][t][sl][si][sk];
    if (a == 2 && b == 2) return P.i22[t][u][si][sk][sl][sj];
    int e = P.il[a + b] + std::min(P.maxNinio, std::abs(a - b) * P.ninio);
    if (a == 1 || b == 1) return e + P.mm1n[t][si][sj] + P.mm1n[u][sl][sk];
    if (a + b == 5) return e + P.mm23[t][si][sj] + P.mm23[u][sl][sk];
    return e + P.mmI[t][si][sj] + P.mmI[u][sl][sk];
  }
  int mlClose(const uint8_t *w, int i, int j, int t0) const { int t = ft::REV[t0]; return P.mlClosing + P.mlIntern + au(t) + (d ? P.mmM[t][w[j - 1]][w[i + 1]] : 0); }
  int mlBranch(const uint8_t *w, int i, int j, int t) const { return P.mlIntern + au(t) + (d ? P.mmM[t][w[i - 1]][w[j + 1]] : 0); }
  int ext(const uint8_t *w, int n, int i, int j, int t) const {
    if (!d) return au(t);
    if (i > 0 && j + 1 < n) return au(t) + P.mmE[t][w[i - 1]][w[j + 1]];
    return au(t) + (i > 0 ? P.d5[t][w[i - 1]] : j + 1 < n ? P.d3[t][w[j + 1]] : 0);
  }
};
struct CoreE {  // phase 1
  t04::Model m;
  static int type(int x, int y) { return t04::PT[x][y]; }
  int hairpin(const uint8_t *, uint64_t, int i, int j, int t) const { return m.hairpin(j - i - 1, t); }
  int interior(const uint8_t *, int i, int j, int k, int l, int t, int u) const { return m.interior(k - i - 1, j - l - 1, t, u); }
  int mlClose(const uint8_t *, int, int, int t) const { return m.mlClose(t); }
  int mlBranch(const uint8_t *, int, int, int t) const { return m.mlBranch(t); }
  int ext(const uint8_t *, int, int, int, int t) const { return m.ext(t); }
};

struct Cell { int a, b; uint64_t s; };  // two lowest energies and the structure of the lowest (2 bits per site)
static const Cell NONE{BIG, BIG, 0}, ZERO{0, BIG, 0};
static inline void put(Cell &c, const Cell &x) { if (x.a < c.a) { c.b = std::min(c.a, x.b); c.a = x.a; c.s = x.s; } else if (x.a < c.b) c.b = x.a; }
static inline Cell mul(const Cell &x, const Cell &y, int e) { return {x.a + y.a + e, std::min(x.a + y.b, x.b + y.a) + e, x.s | y.s}; }
static inline uint64_t arc(int i, int j) { return (1ull << (2 * i)) | (2ull << (2 * j)); }

struct Rec { int gap = 0; uint64_t word = 0, count = 0; };
template <class E> struct Scan {
  const E &e; int n; uint8_t w[N + 1]; int ty[N][N];
  Cell qb[N][N], qm1[N][N], qm[N][N], f[N + 1];  // f[j]: exterior loop on the first j sites
  std::unordered_map<uint64_t, Rec> &out; uint64_t lastS = ~0ull; Rec *last = nullptr;
  std::vector<std::pair<int, int>> pr[N];  // pairs with right end l
  Scan(const E &e_, int n_, std::unordered_map<uint64_t, Rec> &o) : e(e_), n(n_), out(o) { f[0] = ZERO; for (auto &r : qb) for (auto &c : r) c = NONE; for (auto &r : qm) for (auto &c : r) c = NONE; for (auto &r : qm1) for (auto &c : r) c = NONE; }
  // exterior loop up to the site j, once its right neighbour is known (or j is the last site)
  void exterior(int j) {
    Cell c = f[j];
    for (auto &p : pr[j]) { int i = p.first; if (qb[i][j].a < BIG) put(c, mul(f[i], qb[i][j], e.ext(w, n, i, j, p.second))); }
    f[j + 1] = c;
  }
  void letter(int j, uint64_t code) {  // w[0..j] known
    if (j > 0) {
      int h = j - 1;
      exterior(h);
      if (n >= 12) for (int k = h - 4; k >= 1; k--) {
        Cell c = h - 1 >= k + 4 ? qm1[k][h - 1] : NONE;
        if (ty[k][h] >= 0) { Cell x = qb[k][h]; int b = e.mlBranch(w, k, h, ty[k][h]); x.a += b; x.b += b; put(c, x); }
        qm1[k][h] = c;
        // at least one branch in [k,h]: the last branch starts at r
        Cell d = NONE;
        for (int r = k; r + 4 <= h; r++) { const Cell &x = qm1[r][h]; if (x.a >= BIG) continue; put(d, x); if (r - 1 >= k + 4 && qm[k][r - 1].a < BIG) put(d, mul(qm[k][r - 1], x, 0)); }
        qm[k][h] = d;
      }
    }
    pr[j].clear();
    for (int i = j - 1; i >= 0; i--) ty[i][j] = E::type(w[i], w[j]);
    for (int i = j - 4; i >= 0; i--) {
      int t = ty[i][j];
      if (t < 0) { qb[i][j] = NONE; continue; }
      Cell c{e.hairpin(w, code, i, j, t), BIG, 0};
      for (int l = j - 1; l >= i + 5; l--) for (auto &p : pr[l]) {
        int k = p.first; if (k <= i) break;
        int x = e.interior(w, i, j, k, l, t, p.second);
        if (qb[k][l].a + x < c.b) { Cell y = qb[k][l]; y.a += x; y.b += x; put(c, y); }
      }
      if (j - i >= 11) {
        Cell d = NONE;
        for (int r = i + 6; r + 4 <= j - 1; r++) if (qm1[r][j - 1].a < BIG && qm[i + 1][r - 1].a < BIG) put(d, mul(qm[i + 1][r - 1], qm1[r][j - 1], 0));
        if (d.a < BIG) { int x = e.mlClose(w, i, j, t); d.a += x; d.b += x; put(c, d); }
      }
      c.s |= arc(i, j);
      qb[i][j] = c; pr[j].push_back({i, t});
    }
  }
  void finish(uint64_t code) {
    exterior(n - 1);
    const Cell &c = f[n]; int g = c.b - c.a;
    if (g <= 0) return;
    if (c.s != lastS) { last = &out[c.s]; lastS = c.s; }
    last->count++;
    if (g > last->gap) { last->gap = g; last->word = code; }
  }
  void go(int j, uint64_t code) {
    if (j == n) { finish(code); return; }
    for (int x = 0; x < 4; x++) { w[j] = (uint8_t)x; uint64_t c = code << 2 | (uint64_t)x; letter(j, c); go(j + 1, c); }
  }
  void prefix(uint64_t code, int len) { for (int j = 0; j < len; j++) { w[j] = (code >> (2 * (len - 1 - j))) & 3; letter(j, code >> (2 * (len - 1 - j))); } go(len, code); }
};

template <class E> static void run(const E &e, int n, const char *file) {
  unsigned T = std::max(1u, std::thread::hardware_concurrency() - 2); const int len = 5;
  std::vector<std::unordered_map<uint64_t, Rec>> part(T); std::atomic<uint64_t> next{0};
  std::vector<std::thread> th;
  for (unsigned t = 0; t < T; t++) th.emplace_back([&, t] { auto s = std::make_unique<Scan<E>>(e, n, part[t]); for (uint64_t c; (c = next++) < (1ull << (2 * len));) s->prefix(c, len); });
  for (auto &h : th) h.join();
  std::map<std::string, Rec> all;
  for (auto &p : part) for (auto &r : p) {
    std::string s; for (int i = 0; i < n; i++) s += ".()"[(r.first >> (2 * i)) & 3];
    Rec &a = all[s]; a.count += r.second.count; if (r.second.gap > a.gap || (r.second.gap == a.gap && r.second.word < a.word)) { a.gap = r.second.gap; a.word = r.second.word; }
  }
  FILE *f = std::fopen(file, "w");
  for (auto &r : all) { std::string w; for (int i = 0; i < n; i++) w += "ACGU"[(r.second.word >> (2 * (n - 1 - i))) & 3]; std::fprintf(f, "%s gap=%d word=%s words=%llu\n", r.first.c_str(), r.second.gap >= BIG / 2 ? -1 : r.second.gap, w.c_str(), (unsigned long long)r.second.count); }
  std::fclose(f);
  std::printf("n=%d designable=%zu\n", n, all.size());
}

int main(int argc, char **argv) {
  if (argc < 4) return 2;
  std::string self = argv[0], dir = self.rfind('/') == std::string::npos ? "." : self.substr(0, self.rfind('/'));
  int n = std::atoi(argv[2]); std::string m = argv[1];
  if (n < 6 || n > 20) return 2;
  ft::Params P(dir + "/../data/vienna/rna_turner2004.par");
  if (m == "core") run(CoreE{}, n, argv[3]); else run(FullE(P, m == "full0" ? 0 : 2), n, argv[3]);
}

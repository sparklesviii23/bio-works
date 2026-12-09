// Integer Turner 2004 nearest-neighbour model (dcal/mol = 0.01 kcal/mol).
// The same numbers are stated in ../MODEL.md and ../formal/Turner/Energy.lean.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <utility>
#include <vector>

namespace t04 {

constexpr int INF = 1000000000;
constexpr int MAXN = 192;

// Bases: A=0 C=1 G=2 U=3.  Pair types: AU=0 UA=1 CG=2 GC=3 GU=4 UG=5, none=-1.
inline int base(char c) { switch (c) { case 'A': return 0; case 'C': return 1; case 'G': return 2; case 'U': return 3; } std::fprintf(stderr, "bad base %c\n", c); std::exit(2); }
inline char baseChar(int b) { return "ACGU"[b]; }
// Letter 4 is an undecided site that cannot pair (used for partial words).
constexpr int PT[5][5] = {
    {-1, -1, -1, 0, -1}, {-1, -1, 2, -1, -1}, {-1, 3, -1, 4, -1}, {1, -1, 5, -1, -1}, {-1, -1, -1, -1, -1}};

// STACK[outer][inner]: 5'-X Y-3' / 3'-X' Y'-5', outer pair XX', inner pair YY'.
//                         AU    UA    CG    GC    GU    UG
constexpr int STACK[6][6] = {
    /* AU */ {-93, -110, -224, -208, -55, -136},
    /* UA */ {-133, -93, -235, -211, -100, -127},
    /* CG */ {-211, -208, -326, -236, -141, -211},
    /* GC */ {-235, -224, -342, -326, -153, -251},
    /* GU */ {-127, -136, -251, -211, -50, 129},
    /* UG */ {-100, -55, -153, -141, 30, -50}};

constexpr int HAIRPIN[31] = {INF, INF, INF, 540, 560, 570, 540, 600, 550, 640, 650, 660, 670, 680, 690, 690,
                             700, 710, 710, 720, 720, 730, 730, 740, 740, 750, 750, 750, 760, 760, 770};
constexpr int BULGE[31] = {INF, 381, 280, 320, 360, 400, 440, 460, 470, 480, 490, 500, 510, 520, 530, 540,
                           540, 550, 550, 560, 570, 570, 580, 580, 580, 590, 590, 600, 600, 600, 610};
constexpr int INTERNAL[31] = {INF, INF, 100, 100, 110, 200, 200, 210, 230, 240, 250, 260, 270, 280, 290, 290,
                              300, 310, 310, 320, 330, 330, 340, 340, 350, 350, 350, 360, 360, 370, 370};
constexpr int TERM_AU = 45;      // per AU/GU helix end (hairpin, bulge>=2, multiloop, exterior)
constexpr int INT_AU = 70;       // per AU/GU closure of an internal loop (replaces TERM_AU)
constexpr int INT_ASYM = 60;     // per unit of |n1-n2|
constexpr int ML_A = 925, ML_B = -63, ML_C = 0;  // closing, per branching helix, per unpaired base

// ext(l) = floor(75 * log2(l/30)) for l > 30, computed with exact big integers:
// the largest k with 2^k * 30^75 <= l^75.
struct Big {
  std::vector<uint32_t> d{1};
  void mul(uint32_t m) { uint64_t c = 0; for (auto &x : d) { c += (uint64_t)x * m; x = (uint32_t)c; c >>= 32; } if (c) d.push_back((uint32_t)c); }
  bool le(const Big &o) const {
    if (d.size() != o.d.size()) return d.size() < o.d.size();
    for (size_t i = d.size(); i-- > 0;) if (d[i] != o.d[i]) return d[i] < o.d[i];
    return true;
  }
};
inline int logExt(int l) {
  if (l <= 30) return 0;
  static std::vector<int> memo(4 * MAXN, -1);
  if (memo[l] >= 0) return memo[l];
  Big a, b;
  for (int i = 0; i < 75; i++) { a.mul(l); b.mul(30); }
  int k = -1;
  while (b.le(a)) { k++; b.mul(2); }
  return memo[l] = k;
}
struct ExtInit { ExtInit() { for (int l = 0; l < 4 * MAXN; l++) logExt(l); } };
inline ExtInit extInit;

inline int initH(int l) { return l <= 30 ? HAIRPIN[l] : HAIRPIN[30] + logExt(l); }
inline int initB(int l) { return l <= 30 ? BULGE[l] : BULGE[30] + logExt(l); }
inline int initI(int l) { return l <= 30 ? INTERNAL[l] : INTERNAL[30] + logExt(l); }
inline bool weak(int t) { return t != 2 && t != 3; }

// A model = legal pairs, minimum hairpin size, and loop energies.
// kind 0: Turner 2004.  kind 1: -1 per pair, strict Watson-Crick.  kind 2: -1 per pair, WC + wobble.
struct Model {
  int kind = 0, theta = 3;
  int clip = 1 << 20;  // asymmetry is computed from min(a, clip) and min(b, clip); no effect by default
  int type(int x, int y) const { int t = PT[x][y]; return (kind == 1 && t >= 4) ? -1 : t; }
  int term(int t) const { return kind == 0 && weak(t) ? TERM_AU : 0; }
  int hairpin(int l, int t) const { return kind ? -1 : initH(l) + term(t); }
  int interior(int a, int b, int t, int u) const {  // a, b unpaired on the 5' and 3' side; u = inner pair type (5'->3')
    if (kind) return -1;
    if (a == 0 && b == 0) return STACK[t][u];
    if (a == 0 || b == 0) {
      int l = a + b;
      return l == 1 ? BULGE[1] + STACK[t][u] : initB(l) + term(t) + term(u);
    }
    return initI(a + b) + INT_ASYM * std::abs(std::min(a, clip) - std::min(b, clip)) + (weak(t) ? INT_AU : 0) + (weak(u) ? INT_AU : 0);
  }
  int mlClose(int t) const { return kind ? -1 : ML_A + ML_B + term(t); }
  int mlBranch(int t) const { return kind ? 0 : ML_B + term(t); }
  int mlUnp() const { return kind ? 0 : ML_C; }
  int ext(int t) const { return term(t); }
};

// ---------------------------------------------------------------- direct evaluation by loop decomposition
inline std::vector<int> pairTable(const std::string &s) {
  std::vector<int> p(s.size(), -1), st;
  for (int i = 0; i < (int)s.size(); i++) {
    if (s[i] == '(') st.push_back(i);
    else if (s[i] == ')') { if (st.empty()) { std::fprintf(stderr, "unbalanced\n"); std::exit(2); } p[i] = st.back(); p[st.back()] = i; st.pop_back(); }
  }
  if (!st.empty()) { std::fprintf(stderr, "unbalanced\n"); std::exit(2); }
  return p;
}
// Returns INF when incompatible.
inline int evalLoops(const Model &m, const std::vector<int> &w, const std::vector<int> &p) {
  int n = (int)w.size(), e = 0;
  for (int i = 0; i < n;) {
    if (p[i] > i) { int t = m.type(w[i], w[p[i]]); if (t < 0) return INF; e += m.ext(t); i = p[i] + 1; } else i++;
  }
  for (int i = 0; i < n; i++) if (p[i] > i) {
    int j = p[i], t = m.type(w[i], w[j]);
    if (t < 0) return INF;
    std::vector<std::pair<int, int>> br;
    int unp = 0;
    for (int k = i + 1; k < j;) { if (p[k] > k) { br.push_back({k, p[k]}); k = p[k] + 1; } else { unp++; k++; } }
    if (br.empty()) { if (unp < m.theta) return INF; e += m.hairpin(unp, t); }
    else if (br.size() == 1) {
      int u = m.type(w[br[0].first], w[br[0].second]);
      if (u < 0) return INF;
      e += m.interior(br[0].first - i - 1, j - br[0].second - 1, t, u);
    } else {
      e += m.mlClose(t) + m.mlUnp() * unp;
      for (auto &b : br) { int u = m.type(w[b.first], w[b.second]); if (u < 0) return INF; e += m.mlBranch(u); }
    }
  }
  return e;
}

// ---------------------------------------------------------------- two-level Zuker semiring
// e1 = best energy, cnt = number of optimal structures (saturating at 1e6), e2 = next distinct energy level.
// When cnt == 1, (lo,hi) is the 2-bit dot-bracket code of the optimum for n <= 64.
struct Val {
  int e1 = INF, cnt = 0, e2 = INF;
  uint64_t op = 0, cl = 0;  // bit sets of opening / closing positions of one optimum
};
// Tie breaking: 0 keeps the first optimum; a nonzero state samples uniformly among tied optima.
inline thread_local uint64_t tieState = 0;
inline bool tieSwap(int a, int b) {
  if (!tieState) return false;
  tieState ^= tieState << 13; tieState ^= tieState >> 7; tieState ^= tieState << 17;
  return (tieState >> 11) % (uint64_t)(a + b) < (uint64_t)b;
}
inline Val one() { Val v; v.e1 = 0; v.cnt = 1; return v; }
inline void add(Val &a, const Val &b) {
  if (b.e1 >= INF) return;
  if (b.e1 < a.e1) { int e2 = std::min(a.e1, b.e2); a = b; a.e2 = e2; }
  else if (b.e1 == a.e1) { if (tieSwap(a.cnt, b.cnt)) { a.op = b.op; a.cl = b.cl; } a.cnt = std::min(a.cnt + b.cnt, 1000000); a.e2 = std::min(a.e2, b.e2); }
  else a.e2 = std::min(a.e2, b.e1);
}
inline Val mul(const Val &a, const Val &b) {
  Val r;
  if (a.e1 >= INF || b.e1 >= INF) return r;
  r.e1 = a.e1 + b.e1;
  r.cnt = (int)std::min<int64_t>((int64_t)a.cnt * b.cnt, 1000000);
  r.e2 = std::min(a.e2 >= INF ? INF : a.e2 + b.e1, b.e2 >= INF ? INF : b.e2 + a.e1);
  r.op = a.op | b.op; r.cl = a.cl | b.cl;
  return r;
}
inline Val shift(const Val &a, int e) { Val r = a; if (r.e1 < INF) r.e1 += e; if (r.e2 < INF) r.e2 += e; return r; }
// Energy of the second-best structure (ties count).
inline int second(const Val &v) { return v.cnt > 1 ? v.e1 : v.e2; }

// Column-incremental Zuker DP: append one base at a time.
struct Zuker {
  Model m;
  int n;
  std::vector<int> w;
  std::vector<Val> V, M[3], W;  // V[i][j], M[k][i][j] on closed intervals, W[j] for the prefix of length j
  Zuker(const Model &mm, int n_) : m(mm), n(n_), w(n_), V(n_ * n_), W(n_ + 1) { for (auto &x : M) x.resize(n_ * n_); W[0] = one(); }
  Val &v(int i, int j) { return V[i * n + j]; }
  Val mm(int k, int i, int j) { if (i > j) return k == 0 ? one() : Val(); return M[k][i * n + j]; }
  void column(int j, int b) {
    w[j] = b;
    for (int i = j; i >= 0; i--) {
      Val x;
      int t = j - i - 1 >= m.theta ? m.type(w[i], b) : -1;
      if (t >= 0) {
        { Val h; h.e1 = m.hairpin(j - i - 1, t); h.cnt = 1; add(x, h); }
        for (int k = i + 1; k < j; k++)
          for (int l = j - 1; l > k + m.theta; l--) {
            const Val &in = v(k, l);
            if (in.e1 >= INF) continue;
            add(x, shift(in, m.interior(k - i - 1, j - l - 1, t, m.type(w[k], w[l]))));
          }
        Val ml = mm(2, i + 1, j - 1);
        if (ml.e1 < INF) add(x, shift(ml, m.mlClose(t)));
        if (x.e1 < INF) { if (i < 64) x.op |= 1ull << i; if (j < 64) x.cl |= 1ull << j; }
      }
      v(i, j) = x;
      for (int k = 0; k < 3; k++) {
        Val y = shift(mm(k, i + 1, j), m.mlUnp());
        for (int q = i + m.theta + 1; q <= j; q++) {
          const Val &in = v(i, q);
          if (in.e1 >= INF) continue;
          add(y, shift(mul(in, mm(k ? k - 1 : 0, q + 1, j)), m.mlBranch(m.type(w[i], w[q]))));
        }
        M[k][i * n + j] = y;
      }
    }
    Val e = W[j];
    for (int i = 0; i + m.theta < j; i++) {
      const Val &in = v(i, j);
      if (in.e1 >= INF) continue;
      add(e, shift(mul(W[i], in), m.ext(m.type(w[i], b))));
    }
    W[j + 1] = e;
  }
  Val fold(const std::vector<int> &x) { for (int j = 0; j < (int)x.size(); j++) column(j, x[j]); return W[x.size()]; }
};

inline std::string bracket(uint64_t op, uint64_t cl, int n) {
  std::string s(n, '.');
  for (int i = 0; i < n; i++) { if (op >> i & 1) s[i] = '('; if (cl >> i & 1) s[i] = ')'; }
  return s;
}
inline std::vector<int> word(const std::string &s) { std::vector<int> w; for (char c : s) w.push_back(base(c)); return w; }
inline std::string str(const std::vector<int> &w) { std::string s; for (int b : w) s += baseChar(b); return s; }

// All dot-bracket structures of length n with hairpins >= theta (no sequence).
inline void allStructures(int n, int theta, std::vector<std::string> &out) {
  static std::vector<std::vector<std::string>> memo[8];
  auto &mem = memo[theta];
  while ((int)mem.size() <= n) {
    int k = (int)mem.size();
    std::vector<std::string> r;
    if (k == 0) r.push_back("");
    else {
      for (auto &x : mem[k - 1]) r.push_back("." + x);
      for (int in = theta; in + 2 <= k; in++)
        for (auto &x : mem[in]) for (auto &y : mem[k - 2 - in]) r.push_back("(" + x + ")" + y);
    }
    mem.push_back(r);
  }
  out = mem[n];
}
}  // namespace t04

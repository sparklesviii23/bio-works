// Modified-nucleotide nearest-neighbour model in exact integers (dcal/mol), letters
//   A C G U  and  P = pseudouridine, M = N1-methylpseudouridine, S = N6-methyladenosine, I = inosine   (0..7).
//
// Energy of a structure on a word w = Full Turner 2004 (-d2) on the fallback word (P, M -> U, S -> A, I -> G) plus, for
// every modification X present, the corrections of ViennaRNA's modified-base soft constraints (sc_cb_mod.c, v2.8.0):
// a published parameter replaces the Turner 2004 value of the same context; contexts without a published parameter
// keep the fallback value.  Contexts: stacks (key read in the orientation of the outer pair, else from the other strand;
// stacks across a bulge of one site included), terminal AU-like penalties,
// terminal mismatches (hairpins, internal loops, multiloops, exterior loop) and dangling ends at the ends of the word.
// Parameters: data/mod_params.txt (tools/mod_params.py).  Specification: PARAMETERS.md, section A.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include "turner_lean.hpp"
#include <fstream>
#include <map>
#include <sstream>
#include <string>

namespace mod {

static const char LET[9] = "ACGUPMSI";
inline int letterOf(char c) { const char *p = std::strchr(LET, c); return p && c ? (int)(p - LET) : -1; }
inline int fallbackOf(int x) { static const int F[8] = {0, 1, 2, 3, 3, 3, 0, 2}; return F[x]; }
static const int XMARK = 4;  // the modified base in a key (letters 0..3 are A C G U)
static const int NONE = INT_MIN;
inline int keyIndex(const std::string &k) { int r = 0; for (char c : k) r = 5 * r + (int)(std::strchr("ACGUX", c) - "ACGUX"); return r; }

struct ModParams {
  int fallback = 0; std::vector<int> partners;
  // tables indexed by the key read in base 5 (A C G U X = 0..4); NONE = no published parameter
  std::vector<int> stack = std::vector<int>(625, NONE), terminal = std::vector<int>(25, NONE), mismatch = std::vector<int>(625, NONE),
                   dangle5 = std::vector<int>(125, NONE), dangle3 = std::vector<int>(125, NONE);
  bool sStack = false, sTerm = false, sMM = false;
  bool hasStack() const { return sStack; }
  bool hasTerm() const { return sTerm; }
  bool hasMM() const { return sMM; }
};

struct AllParams {
  const ft::Params &T;
  ModParams mods[8];  // indexed by the letter 4..7
  bool present[8] = {false};
  AllParams(const ft::Params &t, const std::string &file) : T(t) {
    std::ifstream in(file);
    if (!in) { std::fprintf(stderr, "cannot read %s\n", file.c_str()); std::exit(2); }
    std::string line;
    while (std::getline(in, line)) {
      if (line.empty() || line[0] == '#') continue;
      std::istringstream s(line); std::string tag, L; s >> tag >> L; int x = letterOf(L[0]);
      if (tag == "mod") {
        std::string fb, pp; s >> fb >> pp; mods[x].fallback = letterOf(fb[0]); present[x] = true;
        for (char c : pp) mods[x].partners.push_back(letterOf(c));
      } else {
        std::string sec, key; int v; s >> sec >> key >> v;
        auto &M = mods[x];
        auto &tab = sec == "stacking" ? M.stack : sec == "terminal" ? M.terminal : sec == "mismatch" ? M.mismatch : sec == "dangle5" ? M.dangle5 : M.dangle3;
        tab[keyIndex(key)] = v;
        if (sec == "stacking") M.sStack = true; else if (sec == "terminal") M.sTerm = true; else if (sec == "mismatch") M.sMM = true;
      }
    }
  }
};

inline std::vector<uint8_t> fallbackWord(const std::vector<uint8_t> &w) { std::vector<uint8_t> f(w.size()); for (size_t i = 0; i < w.size(); i++) f[i] = (uint8_t)fallbackOf(w[i]); return f; }

struct Model {
  const AllParams &A;
  std::vector<uint8_t> w;  // letters 0..7
  tl::Turner base;
  int n;
  bool corr = true;  // false: plain Turner 2004 on the fallback word
  bool has[8] = {false};  // modifications that occur in the word
  Model(const AllParams &a, const std::vector<uint8_t> &word) : A(a), w(word), base(a.T, fallbackWord(word)), n((int)word.size()) {
    for (int c : w) has[c] = true;
  }

  int msite(int i) const { return (i >= 0 && i < n) ? w[i] : 0; }
  // the view of modification x: XMARK at its sites, the fallback letter elsewhere
  int g(int x, int i) const { int c = msite(i); return c == x ? XMARK : fallbackOf(c); }
  int fb(int i) const { return fallbackOf(msite(i)); }

  bool ptX(int x, int a, int b) const {
    const auto &pp = A.mods[x].partners; int ga = g(x, a), gb = g(x, b);
    auto has = [&](int c) { return std::find(pp.begin(), pp.end(), c) != pp.end(); };
    return (ga == XMARK && gb < 4 && has(gb)) || (gb == XMARK && ga < 4 && has(ga));
  }
  static int look(const std::vector<int> &t, int k, int &v) { v = t[k]; return v != NONE; }

  int termC(int x, int a, int b) const {
    if (!ptX(x, a, b)) return 0;
    int v, k = 5 * g(x, a) + g(x, b);
    return look(A.mods[x].terminal, k, v) ? v - base.terminal(tl::ptype(fb(a), fb(b))) : 0;
  }
  // ViennaRNA `mismatch(fc, a, b)`: pair (a, b) with the neighbours a - 1 and b + 1 (dangling ends at the word ends)
  int mmC(int x, int a, int b) const {
    int t = tl::ptype(fb(a), fb(b)); const auto &M = A.mods[x]; int v;
    if (a > 0 && b + 1 < n) {
      int k = ((5 * g(x, b) + g(x, b + 1)) * 5 + g(x, a)) * 5 + g(x, a - 1);
      return look(M.mismatch, k, v) ? v - base.mm(A.T.mmM, t, fb(a - 1), fb(b + 1)) : 0;
    }
    if (a > 0) {
      int k = (5 * g(x, b) + g(x, a)) * 5 + g(x, a - 1);
      return look(M.dangle5, k, v) ? v - (t < 6 ? A.T.d5[t][fb(a - 1)] : 0) : 0;
    }
    if (b + 1 < n) {
      int k = (5 * g(x, b) + g(x, a)) * 5 + g(x, b + 1);
      return look(M.dangle3, k, v) ? v - (t < 6 ? A.T.d3[t][fb(b + 1)] : 0) : 0;
    }
    return 0;
  }
  int stackC(int x, int i, int j, int k, int l) const {
    if (!ptX(x, i, j) && !ptX(x, l, k)) return 0;
    // published key in the orientation of the outer pair (5'-ik-3'/3'-jl-5'), else read from the other strand
    // (5'-lj-3'/3'-ki-5'): ViennaRNA 2.8.0 parse_stacks / sc_PAIR_IL_stack (PARAMETERS.md, section A)
    int v, key = ((5 * g(x, i) + g(x, k)) * 5 + g(x, j)) * 5 + g(x, l);
    int rkey = ((5 * g(x, l) + g(x, j)) * 5 + g(x, k)) * 5 + g(x, i);
    int t = tl::ptype(fb(i), fb(j)), u = tl::ptype(fb(l), fb(k));
    if (!look(A.mods[x].stack, key, v) && !look(A.mods[x].stack, rkey, v)) return 0;
    return v - ((t < 6 && u < 6) ? A.T.stack[t][u] : 0);
  }
  // corrections per loop type, gated by the parameter sections a modification provides (as in vrna_sc_mod)
  int hpC(int i, int j) const {
    int e = 0;
    for (int x = 4; x < 8; x++) if (has[x] && A.present[x]) { const auto &M = A.mods[x]; if (M.hasMM()) e += mmC(x, j, i); if (M.hasTerm()) e += termC(x, i, j); }
    return e;
  }
  int ilC(int i, int j, int k, int l) const {
    int e = 0, u = (k - i - 1) + (j - l - 1);
    for (int x = 4; x < 8; x++) if (has[x] && A.present[x]) {
      const auto &M = A.mods[x];
      if (M.hasStack() && u <= 1) e += stackC(x, i, j, k, l);
      if (M.hasMM() && k - i > 1 && j - l > 1) e += mmC(x, j, i) + mmC(x, k, l);
      if (M.hasTerm() && (i + 2 < k || l + 2 < j)) e += termC(x, i, j) + termC(x, l, k);
    }
    return e;
  }
  int stemC(int k, int l) const {
    int e = 0;
    for (int x = 4; x < 8; x++) if (has[x] && A.present[x]) { const auto &M = A.mods[x]; if (M.hasMM()) e += mmC(x, k, l); if (M.hasTerm()) e += termC(x, k, l); }
    return e;
  }
  int closeC(int i, int j) const {
    int e = 0;
    for (int x = 4; x < 8; x++) if (has[x] && A.present[x]) { const auto &M = A.mods[x]; if (M.hasMM()) e += mmC(x, j, i); if (M.hasTerm()) e += termC(x, i, j); }
    return e;
  }

  bool pair(int i, int j) const { return base.pair(i, j); }
  int hairpin(int i, int j) const { return base.hairpin(i, j) + (corr ? hpC(i, j) : 0); }
  int interior(int i, int j, int k, int l) const { return base.interior(i, j, k, l) + (corr ? ilC(i, j, k, l) : 0); }
  int mlClose(int i, int j) const { return base.mlClose(i, j) + (corr ? closeC(i, j) : 0); }
  int mlBranch(int i, int j) const { return base.mlBranch(i, j) + (corr ? stemC(i, j) : 0); }
  int mlUnp() const { return base.mlUnp(); }
  int ext(int i, int j) const { return base.ext(i, j) + (corr ? stemC(i, j) : 0); }
};

inline std::vector<uint8_t> parseWord(const std::string &s) {
  std::vector<uint8_t> w;
  for (char c : s) { int x = letterOf(c == 'T' ? 'U' : c); if (x < 0) { std::fprintf(stderr, "bad letter %c\n", c); std::exit(2); } w.push_back((uint8_t)x); }
  return w;
}
inline std::string wordStr(const std::vector<uint8_t> &w) { std::string s; for (int c : w) s += LET[c]; return s; }

}  // namespace mod

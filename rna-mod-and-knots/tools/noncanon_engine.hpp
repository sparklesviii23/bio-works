// Canonical-only versus non-canonical-aware loop models (subsystem C).  Exact integers, dcal/mol, 37 C.
//
//   Floppy (canonical-only, "C0"): the Full Turner 2004 model in which every hairpin loop and every internal loop is
//     sequence-blind: no special hairpin loops, the hairpin terminal mismatch of an unknown pair of letters
//     (rna_turner2004.par, mismatch_hairpin row N, column N), and every internal loop (also 1x1, 1x2, 2x2) by the generic
//     rule initiation + asymmetry + closure, the closure being the internal-loop mismatch of unknown letters (0 for CG/GC,
//     70 otherwise).  Stacks, bulges, multiloops and the exterior loop are those of Full Turner 2004.
//   Typed (non-canonical-aware, "NC"): Full Turner 2004 itself, whose sequence-dependent hairpin and internal-loop
//     parameters (int11, int21, int22, terminal mismatches with GA/UU/GG bonuses, special hairpins) are the measured
//     contributions of non-canonical pairs inside loops.
//
// Typed modules (classification of loops by their non-canonical first mismatches, Leontis-Westhof families):
//   sheared G.A / A.G (trans Hoogsteen/sugar edge), U.U, A.A, G.G (cis Watson-Crick/Watson-Crick), tandem sheared GA
//   (2x2 loop 5'GA/3'AG), kink-turn-like (asymmetric internal loop with a tandem sheared GA on its inner side).
// Specification: PARAMETERS.md, section C.   Author: Pomirleanu Vlad-Andrei
#pragma once
#include "turner_lean.hpp"

namespace nc {

// rna_turner2004.par, mismatch_hairpin, entry [N][N] for the pair types CG GC GU UG AU UA
static const int HP_NN[6] = {-80, -50, 20, 0, -10, 0};
// rna_turner2004.par, mismatch_internal (also _1n, _23), entry [N][N]: 0 for CG and GC, 70 for the others
static const int IL_NN[6] = {0, 0, 70, 70, 70, 70};

struct Floppy {
  tl::Turner T;
  int n;
  Floppy(const ft::Params &p, const std::vector<uint8_t> &w) : T(p, w), n((int)w.size()) {}
  bool pair(int i, int j) const { return T.pair(i, j); }
  int hairpin(int i, int j) const {
    int t = tl::ptype(T.site(i), T.site(j)), l = tl::natsub(j, i + 1);
    int e = tl::Turner::init(T.P.hp, l);
    if (j == i + 4) return e + T.terminal(t);
    return e + (t < 6 ? HP_NN[t] : 0);
  }
  int interior(int i, int j, int k, int l) const {
    int a = tl::natsub(k, i + 1), b = tl::natsub(j, l + 1);
    if (a == 0 || b == 0) return T.interior(i, j, k, l);  // stacks and bulges unchanged
    int t = tl::ptype(T.site(i), T.site(j)), u = tl::ptype(T.site(l), T.site(k));
    return tl::Turner::init(T.P.il, a + b) + std::min(T.P.maxNinio, std::abs(a - b) * T.P.ninio) + (t < 6 ? IL_NN[t] : 0) + (u < 6 ? IL_NN[u] : 0);
  }
  int mlClose(int i, int j) const { return T.mlClose(i, j); }
  int mlBranch(int i, int j) const { return T.mlBranch(i, j); }
  int mlUnp() const { return T.mlUnp(); }
  int ext(int i, int j) const { return T.ext(i, j); }
};

using Typed = tl::Turner;

// ---------- typed non-canonical modules ----------
enum Pair { NONE = 0, SHEARED_GA, UU, AA, GG };
inline Pair ncPair(int x, int y) {  // letters 0..3 = A C G U
  if ((x == 2 && y == 0) || (x == 0 && y == 2)) return SHEARED_GA;
  if (x == 3 && y == 3) return UU;
  if (x == 0 && y == 0) return AA;
  if (x == 2 && y == 2) return GG;
  return NONE;
}
inline const char *pairName(Pair p) { static const char *N[] = {"-", "sheared G.A", "U.U", "A.A", "G.G"}; return N[p]; }

// Internal loop (i, j, k, l), letters 0..3 = A C G U.
//   tandem sheared GA: 2x2 loop, both strands 5'-G A-3' (pairs G.A next to the outer pair, A.G next to the inner pair);
//   kink-turn-like: the inner pair is preceded on both strands by 5'-G A-3' (a tandem sheared G.A, A.G at the start of the
//   non-canonical stem), and one side has at least three more sites (the bulge); in canonical terms a (b+3) x b loop.
struct LoopType { bool tandemGA = false, kink = false; Pair outer = NONE, inner = NONE; };
inline LoopType classify(const std::vector<uint8_t> &w, int i, int j, int k, int l) {
  LoopType r; int a = k - i - 1, b = j - l - 1;
  if (a < 1 || b < 1) return r;
  r.outer = ncPair(w[i + 1], w[j - 1]); r.inner = ncPair(w[k - 1], w[l + 1]);
  const int A = 0, G = 2;
  if (a == 2 && b == 2) r.tandemGA = w[i + 1] == G && w[i + 2] == A && w[j - 2] == G && w[j - 1] == A;
  if (std::abs(a - b) >= 3 && std::min(a, b) >= 2) r.kink = w[k - 2] == G && w[k - 1] == A && w[l + 1] == G && w[l + 2] == A;
  return r;
}

}  // namespace nc

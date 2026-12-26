// Theorem M3 (computational): do modified nucleotides rescue the impossible Eterna100 targets?
//
// The 22 impossible Eterna100 targets (20 of V1, #72 and #87 of V2) are refuted in ../eterna-open by motifs: a set of
// loops whose boundary pairs are kept, together with a rival on the same sites that is at least as good for every word
// (results/eterna100/*/certs/ID.tree).  With -d2 every loop energy depends only on the letters of the loop, also in the
// modified-nucleotide model (the corrections use only the pair letters and their neighbours inside the loop), so a motif
// whose rival stays at least as good for every word of an extended alphabet excludes every target that contains it.
//
//   motif_mod MOTIF RIVAL ALPHABET     the exact maximum over all words of E(rival) - E(motif) (bucket elimination);
//                                       <= 0: the motif stays refuted by this rival
// Motif strings: 'R' first if the motif contains the exterior loop; "[]" a boundary pair whose inside is not part of
// the motif.  Author: Pomirleanu Vlad-Andrei
#include "mod_engine.hpp"
#include <map>
#include <functional>
#include <set>

using namespace mod;

struct Motif {
  bool root = false; std::string s; int n = 0; std::vector<int> p; std::vector<char> boundary;
  explicit Motif(std::string str) {
    if (!str.empty() && str[0] == 'R') { root = true; str = str.substr(1); }
    s = str; n = (int)s.size(); p.assign(n, -1); boundary.assign(n, 0);
    std::vector<int> st;
    for (int i = 0; i < n; i++) {
      if (s[i] == '(') st.push_back(i);
      else if (s[i] == ')') { int k = st.back(); st.pop_back(); p[k] = i; p[i] = k; }
      else if (s[i] == '[') { p[i] = i + 1; p[i + 1] = i; boundary[i] = boundary[i + 1] = 1; i++; }
    }
  }
};

// A loop term: a function of some sites.
struct Term { std::vector<int> sites; std::function<long long(const Model &)> f; int sign; };

static void loopsOf(const Motif &M, int sign, std::vector<Term> &out) {
  int n = M.n; const auto &p = M.p;
  auto kids = [&](int a, int b) { std::vector<std::pair<int, int>> r; for (int k = a; k < b;) { if (p[k] > k) { r.push_back({k, p[k]}); k = p[k] + 1; } else k++; } return r; };
  auto add = [&](std::set<int> st, std::function<long long(const Model &)> f) {
    Term t; for (int x : st) if (x >= 0 && x < n) t.sites.push_back(x);
    t.f = f; t.sign = sign; out.push_back(t);
  };
  if (M.root) for (auto q : kids(0, n)) {
    int i = q.first, j = q.second;
    add({i - 1, i, j, j + 1}, [i, j](const Model &m) { return (long long)m.ext(i, j); });
  }
  for (int i = 0; i < n; i++) if (p[i] > i && !M.boundary[i]) {
    int j = p[i]; auto c = kids(i + 1, j);
    if (c.empty()) {
      // Special hairpins (triloops, tetraloops, hexaloops) read the whole loop; a loop of more than six unpaired
      // bases depends only on the closing pair and its mismatch (Turner 2004 in ViennaRNA has no poly-C term).
      std::set<int> st;
      if (j - i - 1 > 6) st = {i, i + 1, j - 1, j}; else for (int k = i; k <= j; k++) st.insert(k);
      add(st, [i, j](const Model &m) { return (long long)m.hairpin(i, j); });
    } else if (c.size() == 1) {
      int k = c[0].first, l = c[0].second;
      add({i, j, i + 1, j - 1, k, l, k - 1, l + 1}, [i, j, k, l](const Model &m) { return (long long)m.interior(i, j, k, l); });
    } else {
      add({i, j, i + 1, j - 1}, [i, j](const Model &m) { return (long long)m.mlClose(i, j); });
      for (auto q : c) { int k = q.first, l = q.second; add({k - 1, k, l, l + 1}, [k, l](const Model &m) { return (long long)m.mlBranch(k, l); }); }
    }
  }
}

int main(int argc, char **argv) {
  if (argc != 4) { std::fprintf(stderr, "usage: motif_mod MOTIF RIVAL ALPHABET\n"); return 2; }
  std::string root = std::getenv("MODROOT") ? std::getenv("MODROOT") : "..";
  ft::Params T(root + "/data/vienna/rna_turner2004.par"); AllParams A(T, root + "/data/mod_params.txt");
  Motif M(argv[1]), R(argv[2]); R.root = M.root; std::string alpha = argv[3]; int n = M.n;
  if (R.n != n) { std::fprintf(stderr, "lengths differ\n"); return 2; }
  std::vector<int> dom; for (char c : alpha) dom.push_back(letterOf(c)); int D = (int)dom.size();
  std::vector<Term> terms; loopsOf(R, +1, terms); loopsOf(M, -1, terms);
  if (const char *dw = std::getenv("DEBUGWORD")) {
    Model m(A, parseWord(dw)); long long tot = 0;
    for (auto &tm : terms) { long long v = tm.sign * tm.f(m); tot += v; std::printf("term sign %d sites", tm.sign); for (int x : tm.sites) std::printf(" %d", x); std::printf(" = %lld\n", v); }
    std::printf("total %lld\n", tot); return 0;
  }
  // pairs of motif and rival must be legal
  std::set<std::pair<int, int>> prs;
  for (int i = 0; i < n; i++) { if (M.p[i] > i) prs.insert({i, M.p[i]}); if (R.p[i] > i) prs.insert({i, R.p[i]}); }
  // factors: dense tables over the sites
  struct Factor { std::vector<int> v; std::vector<double> t; };
  std::vector<Factor> F;
  std::vector<uint8_t> word(n, 0);
  for (auto &tm : terms) {
    Factor f; f.v = tm.sites; size_t sz = 1; for (size_t k = 0; k < f.v.size(); k++) sz *= D; f.t.assign(sz, 0);
    std::vector<std::pair<int, int>> localPairs;
    for (auto [i, j] : prs)
      if (std::binary_search(f.v.begin(), f.v.end(), i) && std::binary_search(f.v.begin(), f.v.end(), j))
        localPairs.emplace_back(i, j);
    for (size_t c = 0; c < sz; c++) {
      size_t x = c; for (int s : f.v) { word[s] = (uint8_t)dom[x % D]; x /= D; }
      // The pair factors below exclude these assignments; their loop energy is unused.
      bool legal = true;
      for (auto [i, j] : localPairs) legal &= tl::legal(fallbackOf(word[i]), fallbackOf(word[j]));
      if (!legal) continue;
      Model m(A, word); f.t[c] = (double)(tm.sign * tm.f(m));
    }
    F.push_back(f);
  }
  for (auto pr : prs) {
    Factor f; f.v = {pr.first, pr.second}; f.t.assign(D * D, 0);
    for (int a = 0; a < D; a++) for (int b = 0; b < D; b++) if (!tl::legal(fallbackOf(dom[a]), fallbackOf(dom[b]))) f.t[a + D * b] = -1e18;
    F.push_back(f);
  }
  // bucket elimination (max-sum), min-degree order
  std::set<int> vars; for (auto &f : F) for (int v : f.v) vars.insert(v);
  double constant = 0;
  while (!vars.empty()) {
    int best = -1; size_t bestSize = SIZE_MAX;
    for (int v : vars) { std::set<int> nb; for (auto &f : F) if (std::find(f.v.begin(), f.v.end(), v) != f.v.end()) for (int u : f.v) nb.insert(u);
      if (nb.size() < bestSize) { bestSize = nb.size(); best = v; } }
    std::vector<Factor> keep, use;
    for (auto &f : F) (std::find(f.v.begin(), f.v.end(), best) != f.v.end() ? use : keep).push_back(f);
    std::set<int> sc; for (auto &f : use) for (int u : f.v) if (u != best) sc.insert(u);
    Factor g; g.v.assign(sc.begin(), sc.end()); size_t sz = 1; for (size_t k = 0; k < g.v.size(); k++) sz *= D;
    if (sz > 200000000) { std::fprintf(stderr, "factor too large\n"); return 3; }
    g.t.assign(sz, -1e300);
    std::map<int, int> val;
    for (size_t c = 0; c < sz; c++) {
      size_t x = c; for (int u : g.v) { val[u] = (int)(x % D); x /= D; }
      for (int a = 0; a < D; a++) {
        val[best] = a; double s = 0;
        for (auto &f : use) { size_t idx = 0, mul = 1; for (int u : f.v) { idx += val[u] * mul; mul *= D; } s += f.t[idx]; }
        g.t[c] = std::max(g.t[c], s);
      }
    }
    vars.erase(best); keep.push_back(g); F = keep;
  }
  for (auto &f : F) constant += f.t[0];
  std::printf("%s | rival %s | alphabet %s | max E(rival) - E(motif) = %.0f %s\n", argv[1], argv[2], argv[3], constant, constant <= 0 ? "REFUTED" : "not refuted by this rival");
  return 0;
}

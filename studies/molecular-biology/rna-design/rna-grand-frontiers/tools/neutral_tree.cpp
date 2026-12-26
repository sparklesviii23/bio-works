// Classification trees: decision trees that prove that a list of words contains all designs of a target.
//
//   neutral_tree TARGET SEED        (short targets: all compatible words are folded first)
//   neutral_tree orient TARGET      for every orientation of the target pairs one design (largest gap found)
//
// Output: WORDS k / words / NODES / one node per line in preorder / RIVALS / structures.  Nodes: "CP i j", "CB i" splits that still contain
// designs, "CW k" the word k, "CR" followed by a refutation tree (nodes P i j, B i, L k of full_refute.cpp).
// Build:  c++ -O3 -std=c++17 -pthread -I../../turner-designability/tools -o neutral_tree neutral_tree.cpp       Author: Pomirleanu Vlad-Andrei
#define main full_refute_main
#include "full_refute.cpp"
#undef main
int main(int argc, char **argv) {
  if (argc < 3) return 2;
  std::string self = argv[0], dir = self.rfind('/') == std::string::npos ? "." : self.substr(0, self.rfind('/')); Params P(dir + "/../../turner-designability/data/vienna/rna_turner2004.par"); Model m(P, 2);
  std::string mode = argv[1]; auto t = parseSS(mode == "orient" ? argv[2] : argv[1]); int n = (int)t.size(); std::vector<int> var; for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) var.push_back(i);
  auto gap = [&](const Word &w) { auto z = Fold<BestTwo>(m, w, BestTwo()).total(); int e = evalSS(m, w, t); return z.a == e ? z.b - e : z.a - e; };
  if (mode == "orient") {
    std::vector<int> op; for (int i : var) if (t[i] >= 0) op.push_back(i); int k = (int)op.size(); std::mt19937 g(1);
    for (int c = 0; c < 1 << k; c++) {
      Word best; int bg = 0;
      for (int r = 0; r < 200 && bg < 60; r++) { Word w(n); auto set = [&](int i) { if (t[i] < 0) { w[i] = (uint8_t)(g() % 4); return; } int b = 0; while (op[b] != i) b++; bool pur = c >> b & 1; int a = (int)(g() % 3); static const int X[2][3] = {{1, 3, 3}, {2, 0, 2}}, Y[2][3] = {{2, 0, 2}, {1, 3, 3}}; w[i] = (uint8_t)X[pur][a]; w[t[i]] = (uint8_t)Y[pur][a]; };
        for (int i : var) set(i); int v = gap(w); for (int it = 0; it < 60 * n; it++) { Word o = w; set(var[g() % var.size()]); int v2 = gap(w); if (v2 >= v) v = v2; else w = o; } if (v > bg) bg = v, best = w; }
      std::printf("%s %d\n", best.empty() ? "-" : str(best).c_str(), bg);
    }
    return 0;
  }
  // all designs
  std::vector<Word> D; { Word w(n, 0); std::function<void(size_t)> go = [&](size_t k) { if (k == var.size()) { if (gap(w) > 0) D.push_back(w); return; } int i = var[k]; if (t[i] < 0) for (int c = 0; c < 4; c++) { w[i] = (uint8_t)c; go(k + 1); } else for (int c = 0; c < 6; c++) { w[i] = (uint8_t)TX[c]; w[t[i]] = (uint8_t)TY[c]; go(k + 1); } }; go(0); }
  std::sort(D.begin(), D.end());
  Prover p(P, 2, t, (unsigned)std::atoi(argv[2]), 1);
  { int k = 0; std::vector<int> op; for (int i : var) if (t[i] >= 0) op.push_back(i), k++; for (int s = 0; s + 1 < 1 << k; s++) { auto q = t; for (int b = 0; b < k; b++) if (!(s >> b & 1)) { q[t[op[b]]] = -1; q[op[b]] = -1; } p.addRival(q); } }
  std::function<void(Word, std::vector<char>)> build = [&](Word w, std::vector<char> dec) {
    std::vector<int> in; for (size_t k = 0; k < D.size(); k++) { bool ok = true; for (int i = 0; i < n; i++) ok &= !dec[i] || D[k][i] == w[i]; if (ok) in.push_back((int)k); }
    if (in.empty()) { p.out.push_back("CR"); if (!p.prove(w, dec, 3)) { std::fprintf(stderr, "design found\n"); std::exit(1); } return; }
    int bv = -1; size_t bc = 99; for (int v : var) if (!dec[v]) { std::set<std::pair<int, int>> s; for (int k : in) s.insert({D[k][v], t[v] < 0 ? 0 : D[k][t[v]]}); size_t c = 2 * s.size() + (t[v] < 0); if (c < bc) bc = c, bv = v; }
    if (bv < 0) { p.out.push_back("CW " + std::to_string(in[0])); return; }
    dec[bv] = 1; if (t[bv] >= 0) dec[t[bv]] = 1; p.out.push_back(t[bv] >= 0 ? "CP " + std::to_string(bv) + " " + std::to_string(t[bv]) : "CB " + std::to_string(bv));
    static const int ord[6] = {4, 5, 0, 1, 2, 3}; for (int c = 0; c < (t[bv] >= 0 ? 6 : 4); c++) { Word x = w; if (t[bv] >= 0) { x[bv] = (uint8_t)TX[ord[c]]; x[t[bv]] = (uint8_t)TY[ord[c]]; } else x[bv] = (uint8_t)c; build(x, dec); }
  };
  build(Word(n, 0), std::vector<char>(n, 0));
  std::printf("WORDS %zu\n", D.size()); for (auto &w : D) std::printf("%s\n", str(w).c_str()); std::printf("NODES %d\n", p.leaves); for (auto &s : p.out) std::printf("%s\n", s.c_str()); std::printf("RIVALS %d\n", p.used); for (int k : p.order) std::printf("%s\n", db(p.pool[(size_t)k].p).c_str());
}

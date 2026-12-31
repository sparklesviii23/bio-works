// Exact Turner 2004 (dangles -d2, 37 C) Zuker MFE + McCaskill native-cloverleaf
// ensemble occupancy evaluator for 72-nt yeast tRNA variants.
// Reuses the verified-folding Turner 2004 header inside bio-works (no external dependencies).
// Input (stdin):
//   Line 1: canonical WT dot-bracket structure (length L)
//   Lines 2+: one RNA sequence per line (length L)
// Output (stdout): TSV
//   dG_mfe_kcal  dG_clover_kcal  ddG_misfold_kcal  ln_P_clover  n_broken_pairs

#include <cmath>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>
#include "../../../rna-design/turner-designability/tools/full_turner.hpp"
#include "../../../rna-design/turner-designability/verified-folding/cpp/occupancy.hpp"

int main(int argc, char **argv) {
  if (argc < 2) {
    std::fprintf(stderr, "usage: %s <nndb_turner2004.par>\n", argv[0]);
    return 2;
  }
  ft::Params P(argv[1]);
  ft::Model M(P, 2, 30);
  ft::ExpTable X(ft::RT);

  std::string ss_line;
  if (!std::getline(std::cin, ss_line)) return 2;
  while (!ss_line.empty() && (ss_line.back() == '\r' || ss_line.back() == '\n' || ss_line.back() == ' ')) ss_line.pop_back();
  std::vector<int> wt_pt = ft::parseSS(ss_line);

  std::string seq_line;
  while (std::getline(std::cin, seq_line)) {
    while (!seq_line.empty() && (seq_line.back() == '\r' || seq_line.back() == '\n' || seq_line.back() == ' ')) seq_line.pop_back();
    if (seq_line.empty()) continue;
    ft::Word w = ft::parseWord(seq_line);
    if (w.size() != wt_pt.size()) {
      std::fprintf(stderr, "length mismatch: %zu vs %zu\n", w.size(), wt_pt.size());
      return 2;
    }

    // 1. Exact Zuker MFE (dcal/mol)
    ft::Fold<ft::BestTwo> z(M, w, ft::BestTwo());
    int e_mfe = z.total().a;

    // 2. Native cloverleaf pair table (dropping any pairs broken by mutation so energy & occupancy stay strictly valid)
    std::vector<int> t_valid = wt_pt;
    int broken = 0;
    for (int i = 0; i < (int)w.size(); i++) {
      int j = t_valid[i];
      if (j > i && !ft::Model::can(w, i, j)) {
        t_valid[i] = -1;
        t_valid[j] = -1;
        broken++;
      }
    }
    int e_clov = ft::evalSS(M, w, t_valid);
    double inv_p = occ::shifted(M, w, t_valid, X, 30);
    double ln_p = (inv_p > 0.0 && std::isfinite(inv_p)) ? -std::log(inv_p) : -100.0;
    double dG_mfe = e_mfe / 100.0;
    double dG_clov = e_clov / 100.0;
    double ddG = std::max(0.0, dG_clov - dG_mfe);
    std::printf("%.4f\t%.4f\t%.4f\t%.6f\t%d\n", dG_mfe, dG_clov, ddG, ln_p, broken);
  }
  return 0;
}

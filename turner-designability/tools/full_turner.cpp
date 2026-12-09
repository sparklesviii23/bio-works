// Reference engine for the Full Turner 2004 model: evaluation, minimum free energy with the gap to the second-best
// structure, partition function, equilibrium probability and ensemble defect at 37 C.
//
//   full_turner [-d0|-d2] [-P FILE] eval  WORD TARGET        energy, loop by loop
//   full_turner [-d0|-d2] fold  WORD [TARGET]                MFE, gap, Z, and P, ED of the target (default: the MFE)
//   full_turner [-d0|-d2] subopt WORD DELTA                  all structures within DELTA of the optimum
//   full_turner [-d0|-d2] crosscheck NMIN NMAX COUNT SEED    dynamic programs against enumeration of all structures
//   full_turner [-d0|-d2] gold FILE                          against RNAfold reference output (MFE or -p format)
// Build:  c++ -O3 -std=c++17 -pthread -o full_turner full_turner.cpp        Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include <functional>
#include <random>
using namespace ft;

struct Summary { int mfe, gap; double z, p, ed; };
static Summary summarize(const Model &m, const ExpTable &x, const Word &w, const std::vector<int> &t) {
  auto two = Fold<BestTwo>(m, w, BestTwo()).total();
  auto ex = Fold<Expect>(m, w, Expect(x, t)).total();
  return {two.a, two.b - two.a, ex.z, x(evalSS(m, w, t)) / ex.z, ex.d / ex.z};
}

// all structures compatible with w, by direct recursion on the leftmost undecided site
static void enumerate(const Word &w, const std::function<void(const std::vector<int> &)> &f) {
  int n = (int)w.size();
  std::vector<int> p(n, -1);
  // intervals still to be filled, processed as a stack
  std::function<void(std::vector<std::pair<int, int>>)> go = [&](std::vector<std::pair<int, int>> st) {
    while (!st.empty() && st.back().first > st.back().second) st.pop_back();
    if (st.empty()) { f(p); return; }
    auto [a, b] = st.back();
    auto s2 = st; s2.back().first = a + 1; go(s2);
    for (int k = a + 4; k <= b; k++) if (TYPE[w[a]][w[k]] >= 0) {
      p[a] = k; p[k] = a;
      auto s3 = st; s3.back().first = k + 1; s3.push_back({a + 1, k - 1}); go(s3);
      p[a] = p[k] = -1;
    }
  };
  go({{0, n - 1}});
}
static std::vector<int> mfeStructure(const Model &m, const Word &w) {  // traceback through constrained evaluation
  Fold<BestTwo> f(m, w, BestTwo());
  int n = (int)w.size();
  std::vector<int> p(n, -1);
  std::function<void(int, int)> pairT; std::function<void(int, int, int)> multi;
  auto B = [&](int i, int j) { return f.B(i, j).a; };
  multi = [&](int i, int j, int need) {  // content [i,j] with at least `need` branches
    auto qm = [&](int a, int b) { return a > b ? INF : f.at(f.qm, a, b).a; };
    auto qm1 = [&](int a, int b) { return a > b ? INF : f.at(f.qm1, a, b).a; };
    int best = INF, bk = -1; bool left = false;
    for (int k = i; k + 4 <= j; k++) {
      int r = qm1(k, j); if (r >= INF) continue;
      if (need <= 1 && r + (k - i) * m.P.mlBase < best) best = r + (k - i) * m.P.mlBase, bk = k, left = false;
      if (k > i && qm(i, k - 1) < INF && r + qm(i, k - 1) < best) best = r + qm(i, k - 1), bk = k, left = true;
    }
    for (int l = bk + 4; l <= j; l++) if (TYPE[w[bk]][w[l]] >= 0 && B(bk, l) < INF && B(bk, l) + m.mlBranch(w, bk, l) + (j - l) * m.P.mlBase == qm1(bk, j)) { pairT(bk, l); break; }
    if (left) multi(i, bk - 1, 1);
  };
  pairT = [&](int i, int j) {
    p[i] = j; p[j] = i;
    if (m.hairpin(w, i, j) == B(i, j)) return;
    for (int k = i + 1; k < j - 4; k++) for (int l = j - 1; l > k + 3; l--)
      if (k - i - 1 + j - l - 1 <= m.maxloop && TYPE[w[k]][w[l]] >= 0 && m.interior(w, i, j, k, l) + B(k, l) == B(i, j)) { pairT(k, l); return; }
    multi(i + 1, j - 1, 2);
  };
  for (int i = 0; i < n;) {
    if (f.q[i].a == f.q[i + 1].a) { i++; continue; }
    for (int j = i + 4; j < n; j++) if (TYPE[w[i]][w[j]] >= 0 && B(i, j) < INF && B(i, j) + m.ext(w, i, j) + f.q[j + 1].a == f.q[i].a) { pairT(i, j); i = j + 1; break; }
  }
  return p;
}

static int crosscheck(const Model &m, const ExpTable &x, int lo, int hi, int count, unsigned seed) {
  std::mt19937 g(seed);
  long long words = 0, structures = 0, bad = 0; double worst = 0;
  for (int n = lo; n <= hi; n++) for (int c = 0; c < count; c++) {
    Word w(n);
    int style = c % 4;  // uniform letters, GC-rich, GU-rich, planted hairpin
    for (auto &a : w) a = (uint8_t)(style == 1 ? (g() % 5 < 4 ? 1 + g() % 2 : g() % 4) : style == 2 ? (g() % 5 < 4 ? 2 + g() % 2 : g() % 4) : g() % 4);
    if (style == 3) for (int i = 0; i < (n - 3) / 2; i++) { int t = (int)(g() % 6); if (g() % 5) { w[i] = (uint8_t)TX[t]; w[n - 1 - i] = (uint8_t)TY[t]; } }
    std::vector<std::vector<int>> all; std::vector<int> en;
    enumerate(w, [&](const std::vector<int> &p) { all.push_back(p); en.push_back(evalSS(m, w, p)); });
    std::vector<int> s = en; std::sort(s.begin(), s.end());
    size_t best = (size_t)(std::min_element(en.begin(), en.end()) - en.begin());
    size_t ti = g() % 2 ? best : g() % all.size();
    const auto &t = all[ti];
    double z = 0, d = 0;
    for (size_t k = 0; k < all.size(); k++) { double b = std::exp(-en[k] / RT); z += b; d += b * distance(all[k], t); }
    Summary r = summarize(m, x, w, t);
    double p = std::exp(-en[ti] / RT) / z, ed = d / z;
    double e1 = std::fabs(r.z / z - 1), e2 = std::fabs(r.p - p), e3 = std::fabs(r.ed - ed);
    worst = std::max({worst, e1, e2, e3});
    int gap = s.size() > 1 ? s[1] - s[0] : INF;
    bool okk = r.mfe == s[0] && (s.size() == 1 ? r.gap >= INF / 2 : r.gap == gap) && e1 < 1e-12 && e2 < 1e-12 && e3 < 1e-12 &&
               evalSS(m, w, mfeStructure(m, w)) == s[0];
    Subopt so(m, w);  // the list of all structures within a random energy range
    int delta = (int)(g() % 600); size_t within = (size_t)(std::upper_bound(s.begin(), s.end(), s[0] + delta) - s.begin());
    okk = okk && so.run(delta, 10000000) && so.out.size() == within;
    for (size_t k = 0; okk && k < within; k++) okk = so.out[k].first == s[k] && evalSS(m, w, so.out[k].second) == s[k];
    if (!okk) { bad++; std::printf("MISMATCH %s %s  mfe %d %d gap %d %d z %g p %g ed %g\n", str(w).c_str(), db(t).c_str(), r.mfe, s[0], r.gap, gap, e1, e2, e3); }
    words++; structures += (long long)all.size();
  }
  std::printf("crosscheck -d%d, n = %d..%d: %lld words, %lld structures enumerated, %lld mismatches, largest deviation in Z (relative), P, ED: %.2e\n",
              m.dangles, lo, hi, words, structures, bad, worst);
  return bad != 0;
}

// RNAfold reference output.  MFE format: word / structure (energy).  -p format: four more lines per word.
static int gold(const Params &P, int dangles, const std::string &file) {
  std::ifstream in(file);
  std::string a, b, c; int words = 0, badE = 0, badEval = 0, badG = 0, badF = 0, pf = 0; double worstG = 0, worstF = 0;
  Model m(P, dangles, 30); ExpTable x;
  std::vector<std::string> L; while (std::getline(in, a)) L.push_back(a);
  for (size_t k = 0; k + 1 < L.size();) {
    Word w = parseWord(L[k]); std::string s = L[k + 1].substr(0, w.size());
    int e = (int)std::lround(100 * std::atof(L[k + 1].substr(L[k + 1].rfind('(') + 1).c_str()));
    auto two = Fold<BestTwo>(m, w, BestTwo()).total();
    words++; badE += two.a != e; badEval += evalSS(m, w, parseSS(s)) != e;
    k += 2;
    if (k < L.size() && L[k].find('[') != std::string::npos) {
      pf++;
      double G = std::atof(L[k].substr(L[k].rfind('[') + 1).c_str());
      double F = std::atof(L[k + 3].substr(L[k + 3].find("ensemble") + 8).c_str());
      double z = Fold<Boltz>(m, w, Boltz{x, true}).total(), g = -RT * std::log(z) / 100, f = x(e) / z;
      worstG = std::max(worstG, std::fabs(g - G)); worstF = std::max(worstF, std::fabs(f / F - 1));
      badG += std::fabs(g - G) > 0.0051; badF += std::fabs(f / F - 1) > 1e-5;
      if (std::fabs(f / F - 1) > 1e-5) std::printf("  %s: frequency %.7g, RNAfold %.7g\n", L[k - 2].c_str(), f, F);
      k += 4;
    }
  }
  std::printf("%s (-d%d): %d words, MFE mismatches %d, energies of the printed structures: mismatches %d", file.substr(file.rfind('/') + 1).c_str(), dangles, words, badE, badEval);
  if (pf) std::printf("; ensemble free energy: %d mismatches (largest deviation %.4f kcal/mol), MFE frequency: %d mismatches (largest relative deviation %.1e)", badG, worstG, badF, worstF);
  std::printf("\n");
  return badE + badEval + badG + badF != 0;
}

static std::string dir(const char *argv0) { std::string s(argv0); size_t k = s.rfind('/'); return k == std::string::npos ? "." : s.substr(0, k); }

int main(int argc, char **argv) {
  int d = 2; std::string par = dir(argv[0]) + "/../data/vienna/rna_turner2004.par";
  std::vector<std::string> A;
  for (int i = 1; i < argc; i++) {
    std::string s = argv[i];
    if (s == "-d0") d = 0; else if (s == "-d2") d = 2; else if (s == "-P") par = argv[++i]; else A.push_back(s);
  }
  if (A.empty()) { std::fprintf(stderr, "usage: full_turner [-d0|-d2] [-P FILE] eval|fold|crosscheck|gold ...\n"); return 2; }
  Params P(par); Model m(P, d); ExpTable x;
  if (A[0] == "eval") {
    Word w = parseWord(A[1]); auto p = parseSS(A[2]);
    if (!compat(w, p)) { std::printf("not compatible\n"); return 1; }
    for (int i = 0; i < (int)p.size(); i++) if (p[i] > i) {
      int j = p[i]; std::vector<int> br; for (int k = i + 1; k < j;) if (p[k] > k) br.push_back(k), k = p[k] + 1; else k++;
      if (br.empty()) std::printf("  hairpin  (%d,%d) %d\n", i, j, m.hairpin(w, i, j));
      else if (br.size() == 1) std::printf("  interior (%d,%d)(%d,%d) %d\n", i, j, br[0], p[br[0]], m.interior(w, i, j, br[0], p[br[0]]));
      else { std::printf("  multi    (%d,%d) %d", i, j, m.mlClose(w, i, j)); for (int k : br) std::printf(" %+d", m.mlBranch(w, k, p[k])); std::printf("\n"); }
    }
    std::printf("energy %d\n", evalSS(m, w, p));
  } else if (A[0] == "fold") {
    Word w = parseWord(A[1]); auto s = mfeStructure(m, w); auto t = A.size() > 2 ? parseSS(A[2]) : s;
    Summary r = summarize(m, x, w, t);
    std::printf("%s\n%s  MFE %d  gap %d%s\n", str(w).c_str(), db(s).c_str(), r.mfe, r.gap, s == t ? "" : "   (not the target)");
    if (!compat(w, t)) { std::printf("target not compatible\n"); return 1; }
    std::printf("%s  E %d  P %.6f  ED %.4f  ED/n %.5f  ensemble free energy %.4f dcal/mol\n", db(t).c_str(), evalSS(m, w, t), r.p, r.ed, r.ed / (double)w.size(), -RT * std::log(r.z));
  } else if (A[0] == "subopt") {
    Word w = parseWord(A[1]); Subopt s(m, w);
    bool all = s.run(std::atoi(A[2].c_str()), 1000000); double z = Fold<Boltz>(m, w, Boltz{x, false}).total(), c = 0;
    for (auto &r : s.out) { c += x(r.first) / z; std::printf("%s %6d  %.6f  %.6f\n", db(r.second).c_str(), r.first, x(r.first) / z, c); }
    std::printf("%zu structures%s\n", s.out.size(), all ? "" : " (limit reached)");
  } else if (A[0] == "crosscheck") return crosscheck(m, x, std::atoi(A[1].c_str()), std::atoi(A[2].c_str()), std::atoi(A[3].c_str()), (unsigned)std::atoi(A[4].c_str()));
  else if (A[0] == "gold") return gold(P, d, A[1]);
  else return 2;
  return 0;
}

// Complex pseudoknots (subsystem B): cross-checks, folding, and searches for the witnesses of K1-K4.
//
//   knot_explorer crosscheck COUNT SEED NMIN NMAX     dynamic programs against enumeration of all structures of the class
//   knot_explorer fold WORD [TARGET]                  MFE, multiplicity, gap, P(target)
//   knot_explorer eval WORD STRUCTURE                 energy (direct decomposition)
//   knot_explorer design TARGET ITERS SEED            local search for a design of TARGET
//   knot_explorer second WORD TARGET                  best structure different from TARGET (by enumeration of near structures)
// Author: Pomirleanu Vlad-Andrei
#include "knot_engine.hpp"
#include "design.hpp"
#include <unordered_set>

static const char *LETS = "ACGU";
static std::vector<uint8_t> parseW(const std::string &s) { std::vector<uint8_t> w; for (char c : s) w.push_back((uint8_t)(std::strchr(LETS, c) - LETS)); return w; }
static std::string strW(const std::vector<uint8_t> &w) { std::string s; for (int c : w) s += LETS[c]; return s; }
static std::string pairStr(const std::vector<int> &p) {  // greedy page colouring: () first, then [], then {}
  int n = (int)p.size(); std::string s(n, '.'); std::vector<int> col(n, -1);
  const char *OP = "([{<", *CL = ")]}>";
  for (int i = 0; i < n; i++) if (p[i] > i) {
    for (int c = 0; c < 4; c++) {
      bool clash = false;
      for (int k = 0; k < i && !clash; k++) if (p[k] > k && col[k] == c && p[k] > i && p[k] < p[i]) clash = true;
      if (!clash) { col[i] = c; break; }
    }
    s[i] = OP[col[i]]; s[p[i]] = CL[col[i]];
  }
  return s;
}

struct Fold { int mfe; long long count; int second; long double Z; };
static Fold foldK(const kn::Model &m, bool factored = false) {
  kn::MinPlus2 mp; kn::Ring<kn::MinPlus2> r(mp, m, factored); kn::Boltz bz; kn::Ring<kn::Boltz> z(bz, m, factored);
  Fold f; f.mfe = r.W[0].e1; f.count = r.W[0].c1; f.second = r.W[0].e2; f.Z = z.W[0];
  if (!factored && kn::mfeTables(m).W[0] != f.mfe) { std::fprintf(stderr, "min-plus tables disagree\n"); std::exit(3); }
  return f;
}

int main(int argc, char **argv) {
  if (argc < 2) { std::fprintf(stderr, "see the header of knot_explorer.cpp\n"); return 2; }
  std::string root = std::getenv("MODROOT") ? std::getenv("MODROOT") : "..";
  ft::Params P(root + "/data/vienna/rna_turner2004.par");
  std::string cmd = argv[1];
  if ((cmd == "crosscheck" || cmd == "crosscheck-fast") && argc == 6) {
    int count = std::atoi(argv[2]), nmin = std::atoi(argv[4]), nmax = std::atoi(argv[5]); std::mt19937 rng((unsigned)std::atoi(argv[3]));
    int bad = 0; long long total = 0, knotted = 0, kiss = 0, nested = 0, dup = 0; long double worst = 0;
    for (int it = 0; it < count; it++) {
      int n = nmin + (int)(rng() % (unsigned)(nmax - nmin + 1)); std::vector<uint8_t> w(n);
      for (auto &c : w) c = (uint8_t)((it % 2) ? (rng() % 2 ? 1 : 2) : rng() % 4);  // half the words over C, G only: many pairs
      if (it % 4 == 1) for (auto &c : w) c = (uint8_t)(rng() % 4);
      kn::Model m(P, w); Fold f = foldK(m, cmd == "crosscheck-fast");
      kn::Enum en(m); ldp::Top2 t; long double Z = 0; std::unordered_set<std::string> seen; bool ok = true;
      en.extAll(0, [&](long long e) {
        t.add(ldp::Top2::one((int)e)); Z += std::exp(-(long double)e / ldp::RT); total++;
        std::string s = pairStr(en.p);
        if (!seen.insert(s).second) dup++;
        long long e2 = kn::energy(m, s);
        if (e2 != e) { ok = false; if (bad < 5) std::printf("ENERGY %s %s enum %lld eval %lld\n", strW(w).c_str(), s.c_str(), e, e2); }
        bool cr = s.find('[') != std::string::npos; knotted += cr;
        if (cr) {  // kissing hairpins: a pair crossed from the left and from the right; nested: a pseudoknot inside a helix
          const auto &p = en.p; bool isK = false, isN = false;
          for (int q = 0; q < n && !isK; q++) if (p[q] > q) {
            bool L = false, R = false;
            for (int k = 0; k < n; k++) if (p[k] > k) { if (k < q && p[k] > q && p[k] < p[q]) L = true; if (k > q && k < p[q] && p[k] > p[q]) R = true; }
            isK = L && R;
          }
          for (int x = 0; x < n && !isN; x++) if (p[x] > x) {
            bool crossesX = false, inside = false;
            for (int k = 0; k < n; k++) if (p[k] > k) {
              if ((k < x && p[k] > x && p[k] < p[x]) || (k > x && k < p[x] && p[k] > p[x])) crossesX = true;
              if (k > x && p[k] < p[x]) for (int l = k + 1; l < p[k]; l++) if (p[l] > p[k] && p[l] < p[x]) inside = true;
            }
            isN = !crossesX && inside;
          }
          kiss += isK; nested += isN;
        }
      });
      long double rel = std::fabs(Z - f.Z) / Z; worst = std::max(worst, rel);
      if (!(t.e1 == f.mfe && t.c1 == f.count && (t.c1 > 1 || t.e2 == f.second) && rel < 1e-12) || !ok) {
        bad++; std::printf("MISMATCH %s brute %d/%lld/%d dp %d/%lld/%d Zrel %Lg\n", strW(w).c_str(), t.e1, t.c1, t.e2, f.mfe, f.count, f.second, rel);
      }
    }
    std::printf("crosscheck: %d words, n = %d..%d, %lld structures enumerated (%lld with pseudoknots, %lld with kissing hairpins, %lld with a pseudoknot inside a helix), %lld duplicate pair sets, %d mismatches, largest deviation of Z %.3Lg\n",
                count, nmin, nmax, total, knotted, kiss, nested, dup, bad, worst);
    return (bad || dup) ? 1 : 0;
  }
  if (cmd == "exhaust" && argc == 3) {  // all words in which every pair of the target is legal: how many have it as unique MFE
    std::string T = argv[2]; auto pt = kn::parse(T); int n = (int)T.size();
    std::vector<int> unp, pr; for (int i = 0; i < n; i++) { if (pt[i] < 0) unp.push_back(i); else if (pt[i] > i) pr.push_back(i); }
    static const int PX[6] = {0, 3, 1, 2, 2, 3}, PY[6] = {3, 0, 2, 1, 3, 2};
    long long combos = 1; for (size_t k = 0; k < pr.size(); k++) combos *= 6; for (size_t k = 0; k < unp.size(); k++) combos *= 4;
    std::vector<uint8_t> w(n); long long total = 0, uniq = 0; int bestGap = -1000000; std::string bestW;
    for (long long c = 0; c < combos; c++) {
      long long x = c;
      for (int i : pr) { int t = (int)(x % 6); x /= 6; w[i] = (uint8_t)PX[t]; w[pt[i]] = (uint8_t)PY[t]; }
      for (int i : unp) { w[i] = (uint8_t)(x % 4); x /= 4; }
      kn::Model m(P, w); long long e = kn::energy(m, T); if (e >= kn::INF) continue;
      if (e >= 0) { total++; if (-(int)e > bestGap) { bestGap = -(int)e; bestW = strW(w); } continue; }  // the open chain (energy 0) is at least as good
      kn::MinPlus2 mp; kn::Ring<kn::MinPlus2> r(mp, m); auto t = r.W[0]; total++;
      int gap = (e == t.e1 && t.c1 == 1) ? t.e2 - t.e1 : t.e1 - (int)e;
      if (gap > 0) uniq++;
      if (gap > bestGap) { bestGap = gap; bestW = strW(w); }
    }
    std::printf("exhaust %s: %lld words, %lld with the target as unique optimum, best gap %d at %s\n", T.c_str(), total, uniq, bestGap, bestW.c_str());
    return 0;
  }
  if (cmd == "tables" && argc == 3) {  // certificate tables with the cap 15000 (as in the Lean certificates)
    kn::Model m(P, parseW(argv[2])); kn::Tables t = kn::mfeTables(m, 15000); int n = m.n;
    auto dump = [&](const char *name, const std::vector<int> &v) { std::printf("%s", name); for (int i = 0; i <= n; i++) for (int j = 0; j <= n; j++) std::printf(" %d", v[t.ix(i, j)]); std::printf("\n"); };
    dump("G", t.G); dump("N", t.Kn); dump("V", t.V); dump("R0", t.R[0]); dump("R1", t.R[1]); dump("R2", t.R[2]);
    std::printf("W"); for (int i = 0; i <= n; i++) std::printf(" %d", t.W[i]); std::printf("\n");
    return 0;
  }
  if (cmd == "eval" && argc == 4) { kn::Model m(P, parseW(argv[2])); std::printf("%lld\n", kn::energy(m, argv[3])); return 0; }
  if ((cmd == "fold" || cmd == "fold-fast") && argc >= 3) {
    kn::Model m(P, parseW(argv[2])); Fold f = foldK(m, cmd == "fold-fast");
    std::printf("%s mfe %d count %lld second %d Z %.6Lg\n", argv[2], f.mfe, f.count, f.second, f.Z);
    if (argc >= 4) { long long e = kn::energy(m, argv[3]); std::printf("target %s E %lld P %.6Lf\n", argv[3], e, std::exp(-(long double)e / ldp::RT) / f.Z); }
    return 0;
  }
  if (cmd == "design" && argc == 5) {  // local search: maximize P(target)
    std::string T = argv[2]; int iters = std::atoi(argv[3]); auto pt = kn::parse(T);
    std::string a, b;  // split into two bracket layers for the pair-aware designer
    for (size_t i = 0; i < T.size(); i++) { a += (T[i] == '(' || T[i] == ')') ? T[i] : '.'; b += (T[i] == '[') ? '(' : (T[i] == ']') ? ')' : '.'; }
    std::string c; for (size_t i = 0; i < T.size(); i++) c += (T[i] == '{') ? '(' : (T[i] == '}') ? ')' : '.';
    Designer D({a, b, c}, (unsigned)std::atoi(argv[4]));
    auto score = [&](const std::vector<uint8_t> &w) {
      kn::Model m(P, w); long long e = kn::energy(m, T); if (e >= kn::INF) return (long double)-1;
      kn::Boltz bz; kn::Ring<kn::Boltz> z(bz, m); return std::exp(-(long double)e / ldp::RT) / z.W[0];
    };
    auto w = D.random(), bw = w; long double cur = score(w), best = cur;
    for (int it = 0; it < iters; it++) { auto u = w; if (!D.mutate(u)) continue; long double s = score(u); if (s >= cur || D.rng() % 50 == 0) { w = u; cur = s; } if (cur > best) { best = cur; bw = w; } }
    kn::Model m(P, bw); Fold f = foldK(m); long long e = kn::energy(m, T);
    std::printf("%s %s E %lld P %.4Lf mfe %d count %lld second %d gap %lld\n", strW(bw).c_str(), T.c_str(), e, best, f.mfe, f.count, f.second,
                (e == f.mfe && f.count == 1) ? (long long)f.second - e : (long long)f.mfe - e);
    return 0;
  }
  std::fprintf(stderr, "bad arguments\n"); return 2;
}

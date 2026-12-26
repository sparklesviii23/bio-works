// Subsystem C: canonical-only (floppy loops) versus non-canonical-aware (typed loops) models.
//
//   noncanon_explorer crosscheck COUNT SEED NMIN NMAX      both models: dynamic programs against enumeration
//   noncanon_explorer fold WORD [TARGET]                   both models: MFE, gap, P(target), typed loops of the target
//   noncanon_explorer sep a|b TARGET FIXED ITERS SEED      NC1: (a) floppy fails, typed certified; (b) the reverse
//   noncanon_explorer design TARGET FIXED ITERS SEED       NC2: typed design with fixed motif letters
//   noncanon_explorer exhaust TARGET FIXED                 NC3: all words with the fixed letters, best gap in the typed model
//   FIXED: a string of the target's length, '.' = free, a letter = fixed letter (motif).
// Author: Pomirleanu Vlad-Andrei
#include "loops_dp.hpp"
#include "noncanon_engine.hpp"
#include "design.hpp"

static const char *LETS = "ACGU";
static std::vector<uint8_t> parse(const std::string &s) { std::vector<uint8_t> w; for (char c : s) w.push_back((uint8_t)(std::strchr(LETS, c) - LETS)); return w; }
static std::string str(const std::vector<uint8_t> &w) { std::string s; for (int c : w) s += LETS[c]; return s; }

struct Res { long double p; int e, mfe, gap; std::string s; };
template <class M> Res evalM(const M &m, const std::string &T) {
  ldp::DP<M> dp(m); dp.zuker(); auto t = dp.top2(); long double Z = dp.partition();
  Res r; r.e = (int)ldp::evalSS(m, T); r.mfe = t.e1; r.p = std::exp(-(long double)r.e / ldp::RT) / Z; r.s = dp.mfeStructure();
  r.gap = (r.e == t.e1 && t.c1 == 1) ? t.e2 - t.e1 : t.e1 - r.e;
  return r;
}

template <class M> static bool check1(const M &m, std::mt19937 &rng, long double &worst, long long &structs) {
  ldp::DP<M> dp(m); dp.zuker(); auto t = dp.top2(); long double Z = dp.partition(); std::string s = dp.mfeStructure();
  ldp::Brute<M> b(m, true); structs += b.count;
  long double rel = std::fabs(b.Z - Z) / b.Z;
  std::string rs = b.all[rng() % b.all.size()].first;
  long double p = std::exp(-(long double)ldp::evalSS(m, rs) / ldp::RT);
  long double dpp = std::fabs(p / Z - p / b.Z);
  worst = std::max(worst, std::max(rel, dpp));
  return b.t.e1 == t.e1 && b.t.c1 == t.c1 && (b.t.c1 > 1 || b.t.e2 == t.e2) && ldp::evalSS(m, s) == t.e1 && dp.W[0] == t.e1 && rel < 1e-12 && dpp < 1e-12;
}

int main(int argc, char **argv) {
  if (argc < 2) { std::fprintf(stderr, "see the header of noncanon_explorer.cpp\n"); return 2; }
  std::string root = std::getenv("MODROOT") ? std::getenv("MODROOT") : "..";
  ft::Params P(root + "/data/vienna/rna_turner2004.par");
  std::string cmd = argv[1];
  if (cmd == "crosscheck" && argc == 6) {
    int count = std::atoi(argv[2]), nmin = std::atoi(argv[4]), nmax = std::atoi(argv[5]); std::mt19937 rng((unsigned)std::atoi(argv[3]));
    int bad = 0; long long structs = 0; long double worst = 0;
    for (int it = 0; it < count; it++) {
      int n = nmin + (int)(rng() % (unsigned)(nmax - nmin + 1)); std::vector<uint8_t> w(n);
      for (auto &c : w) c = (uint8_t)((it % 2 && rng() % 3 == 0) ? (rng() % 2 ? 0 : 2) : rng() % 4);  // half the words rich in G and A
      nc::Floppy f(P, w); nc::Typed t(P, w);
      if (!check1(f, rng, worst, structs)) { bad++; std::printf("MISMATCH floppy %s\n", str(w).c_str()); }
      if (!check1(t, rng, worst, structs)) { bad++; std::printf("MISMATCH typed %s\n", str(w).c_str()); }
    }
    std::printf("crosscheck: %d words x 2 models, n = %d..%d, %lld structures enumerated, %d mismatches, largest deviation of Z and P %.3Lg\n", count, nmin, nmax, structs, bad, worst);
    return bad ? 1 : 0;
  }
  if (cmd == "second" && argc == 5) {  // second floppy|typed WORD TARGET: the best other structure
    auto w = parse(argv[3]); std::string T = argv[4];
    auto run = [&](const auto &m) {
      auto r = ldp::secondBest(m, T); ldp::DP<std::decay_t<decltype(m)>> dp(m); dp.zuker(); long double Z = dp.partition();
      long long e = ldp::evalSS(m, T);
      std::printf("%s %s E %lld second %s %lld gap %lld P %.6Lf\n", argv[3], T.c_str(), e, r.second.c_str(), r.first, r.first - e, std::exp(-(long double)e / ldp::RT) / Z);
    };
    if (std::string(argv[2]) == "floppy") run(nc::Floppy(P, w)); else run(nc::Typed(P, w));
    return 0;
  }
  if (cmd == "fold" && argc >= 3) {
    auto w = parse(argv[2]); nc::Floppy f(P, w); nc::Typed t(P, w);
    std::string T = argc >= 4 ? argv[3] : std::string(w.size(), '.');
    auto a = evalM(f, T), b = evalM(t, T);
    std::printf("%s %s\nfloppy: E(T) %d P %.4Lf gap %d mfe %s %d\ntyped:  E(T) %d P %.4Lf gap %d mfe %s %d\n", argv[2], T.c_str(), a.e, a.p, a.gap, a.s.c_str(), a.mfe, b.e, b.p, b.gap, b.s.c_str(), b.mfe);
    auto pt = ldp::pairTable(T);
    for (int i = 0; i < (int)w.size(); i++) if (pt[i] > i) {
      int j = pt[i], k = i + 1; while (k < j && pt[k] < 0) k++;
      if (k == j) continue; int l = pt[k]; int q = l + 1; while (q < j && pt[q] < 0) q++;
      if (q != j) continue;
      auto lt = nc::classify(w, i, j, k, l);
      if (k - i - 1 > 0 && j - l - 1 > 0) std::printf("internal loop (%d,%d)-(%d,%d) %dx%d: outer %s inner %s%s%s\n", i, j, k, l, k - i - 1, j - l - 1,
                                                     nc::pairName(lt.outer), nc::pairName(lt.inner), lt.tandemGA ? " TANDEM-SHEARED-GA" : "", lt.kink ? " KINK-TURN" : "");
    }
    return 0;
  }
  auto fixedOf = [](const std::string &F, Designer &D) { for (int i = 0; i < (int)F.size(); i++) if (F[i] != '.') D.fixedL.push_back({i, (int)(std::strchr(LETS, F[i]) - LETS)}); };
  if (cmd == "sep" && argc == 7) {
    char mode = argv[2][0]; std::string T = argv[3], F = argv[4]; int iters = std::atoi(argv[5]);
    Designer D({T}, (unsigned)std::atoi(argv[6])); fixedOf(F, D);
    auto score = [&](const std::vector<uint8_t> &w) {
      nc::Floppy f(P, w); nc::Typed t(P, w); auto a = evalM(t, T), b = evalM(f, T);  // a: model that must succeed
      if (mode == 'b') std::swap(a, b);
      long double s = std::min(a.p, (long double)1 - b.p); if (b.gap > 0) s -= 1; return s;
    };
    auto w = D.random(), bw = w; long double cur = score(w), best = cur;
    for (int it = 0; it < iters; it++) { auto u = w; if (!D.mutate(u)) continue; long double s = score(u); if (s >= cur || D.rng() % 50 == 0) { w = u; cur = s; } if (cur > best) { best = cur; bw = w; } }
    nc::Floppy f(P, bw); nc::Typed t(P, bw); auto a = evalM(f, T), b = evalM(t, T);
    std::printf("%s %s mode %c floppy: P %.4Lf gap %d mfe %s | typed: P %.4Lf gap %d mfe %s\n", str(bw).c_str(), T.c_str(), mode, a.p, a.gap, a.s.c_str(), b.p, b.gap, b.s.c_str());
    return 0;
  }
  if (cmd == "design" && argc == 6) {
    std::string T = argv[2], F = argv[3]; int iters = std::atoi(argv[4]);
    Designer D({T}, (unsigned)std::atoi(argv[5])); fixedOf(F, D);
    auto score = [&](const std::vector<uint8_t> &w) { nc::Typed t(P, w); return evalM(t, T).p; };
    auto w = D.random(), bw = w; long double cur = score(w), best = cur;
    for (int it = 0; it < iters; it++) { auto u = w; if (!D.mutate(u)) continue; long double s = score(u); if (s >= cur || D.rng() % 50 == 0) { w = u; cur = s; } if (cur > best) { best = cur; bw = w; } }
    nc::Floppy f(P, bw); nc::Typed t(P, bw); auto a = evalM(f, T), b = evalM(t, T);
    std::printf("%s %s typed: P %.4Lf gap %d E %d | floppy: P %.4Lf gap %d mfe %s\n", str(bw).c_str(), T.c_str(), b.p, b.gap, b.e, a.p, a.gap, a.s.c_str());
    return 0;
  }
  if (cmd == "exhaust" && argc == 4) {  // all words with the fixed letters and legal pairs: the best gap of the target (typed model)
    std::string T = argv[2], F = argv[3]; auto pt = ldp::pairTable(T); int n = (int)T.size();
    std::vector<int> freeU, pairs; for (int i = 0; i < n; i++) { if (F[i] != '.') continue; if (pt[i] < 0) freeU.push_back(i); else if (pt[i] > i) pairs.push_back(i); }
    static const int PX[6] = {0, 3, 1, 2, 2, 3}, PY[6] = {3, 0, 2, 1, 3, 2};
    long long total = 0, uniq = 0; int bestGap = -100000; std::string bestW;
    std::vector<uint8_t> w(n); for (int i = 0; i < n; i++) if (F[i] != '.') w[i] = (uint8_t)(std::strchr(LETS, F[i]) - LETS);
    long long combos = 1; for (size_t k = 0; k < pairs.size(); k++) combos *= 6; for (size_t k = 0; k < freeU.size(); k++) combos *= 4;
    for (long long c = 0; c < combos; c++) {
      long long x = c; bool ok = true;
      for (int i : pairs) { int t = (int)(x % 6); x /= 6; w[i] = (uint8_t)PX[t]; w[pt[i]] = (uint8_t)PY[t]; }
      for (int i : freeU) { w[i] = (uint8_t)(x % 4); x /= 4; }
      for (int i = 0; i < n && ok; i++) if (pt[i] > i && !tl::legal(w[i], w[pt[i]])) ok = false;  // fixed letters in pairs
      if (!ok) continue;
      nc::Typed t(P, w); ldp::DP<nc::Typed> dp(t); auto r = dp.top2(); int e = (int)ldp::evalSS(t, T); total++;
      int gap = (e == r.e1 && r.c1 == 1) ? r.e2 - r.e1 : r.e1 - e;
      if (gap > 0) uniq++;
      if (gap > bestGap) { bestGap = gap; bestW = str(w); }
    }
    std::printf("exhaust %s fixed %s: %lld words, %lld with the target as unique MFE, best gap %d at %s\n", T.c_str(), F.c_str(), total, uniq, bestGap, bestW.c_str());
    return 0;
  }
  std::fprintf(stderr, "bad arguments\n"); return 2;
}

// Modified-nucleotide model: cross-checks, folding, and the searches for the witnesses of theorems M1-M5.
//
//   mod_explorer crosscheck COUNT SEED NMIN NMAX     dynamic programs against enumeration of all structures
//   mod_explorer turnercheck COUNT SEED               base model against the engine of ../turner-designability
//   mod_explorer fold WORD [TARGET]                   MFE, gap, P(target)
//   mod_explorer eval WORD STRUCTURE                  energy
//   mod_explorer search ...                           see usage()
//
// Author: Pomirleanu Vlad-Andrei
#include "loops_dp.hpp"
#include "mod_engine.hpp"
#include "design.hpp"

using namespace mod;

struct Env {
  ft::Params T; AllParams A;
  Env(const std::string &root) : T(root + "/data/vienna/rna_turner2004.par"), A(T, root + "/data/mod_params.txt") {}
};

struct Fold {
  int mfe, gap; long long count; long double Z; std::string s;
};
template <class M> Fold foldM(const M &m) {
  ldp::DP<M> dp(m); dp.zuker(); auto t = dp.top2(); Fold f; f.mfe = t.e1; f.count = t.c1; f.gap = t.c1 == 1 ? t.e2 - t.e1 : 0;
  f.Z = dp.partition(); f.s = dp.mfeStructure(); if (dp.W[0] != t.e1) { std::fprintf(stderr, "zuker/top2 disagree\n"); std::exit(3); }
  return f;
}
template <class M> long double probOf(const M &m, const std::string &T, long double Z) { return std::exp(-(long double)ldp::evalSS(m, T) / ldp::RT) / Z; }

static int crosscheck(Env &E, int count, unsigned seed, int nmin, int nmax) {
  std::mt19937 rng(seed); int bad = 0; long long structs = 0; long double worst = 0;
  for (int it = 0; it < count; it++) {
    int n = nmin + (int)(rng() % (unsigned)(nmax - nmin + 1));
    std::vector<uint8_t> w(n);
    // 0: all eight letters, 1: global m1Psi, 2: global Psi, 3: A C G U m6A, 4: A C G U I, 5: one site m6A or I
    int mode = it % 6;
    for (int i = 0; i < n; i++) {
      int c = (int)(rng() % 4);
      if (mode == 0) c = (int)(rng() % 8);
      else if (mode == 1 && c == 3) c = 5;
      else if (mode == 2 && c == 3) c = 4;
      else if (mode == 3 && c == 0 && rng() % 2) c = 6;
      else if (mode == 4 && c == 2 && rng() % 2) c = 7;
      w[i] = (uint8_t)c;
    }
    if (mode == 5) { int k = (int)(rng() % (unsigned)n); w[k] = (uint8_t)(w[k] == 0 ? 6 : w[k] == 2 ? 7 : (rng() % 2 ? 6 : 7)); }
    Model m(E.A, w);
    Fold f = foldM(m);
    ldp::Brute<Model> b(m, true); structs += b.count;
    long double rel = std::fabs(b.Z - f.Z) / b.Z;
    // probability of the MFE structure and of a random structure
    std::string rs = b.all[rng() % b.all.size()].first;
    long double p1 = probOf(m, f.s, f.Z), p1b = std::exp(-(long double)ldp::evalSS(m, f.s) / ldp::RT) / b.Z;
    long double p2 = probOf(m, rs, f.Z), p2b = std::exp(-(long double)ldp::evalSS(m, rs) / ldp::RT) / b.Z;
    long double dp = std::max(std::fabs(p1 - p1b), std::fabs(p2 - p2b));
    worst = std::max(worst, std::max(rel, dp));
    bool ok = b.t.e1 == f.mfe && b.t.c1 == f.count && (b.t.c1 > 1 || b.t.e2 == f.mfe + f.gap) && ldp::evalSS(m, f.s) == f.mfe && rel < 1e-12 && dp < 1e-12;
    if (!ok) { bad++; std::printf("MISMATCH %s brute %d/%lld/%d dp %d/%lld/%d Zrel %Lg\n", wordStr(w).c_str(), b.t.e1, b.t.c1, b.t.e2, f.mfe, f.count, f.mfe + f.gap, rel); }
  }
  std::printf("crosscheck: %d words, n = %d..%d, %lld structures enumerated, %d mismatches, largest deviation of Z and P %.3Lg\n", count, nmin, nmax, structs, bad, worst);
  return bad ? 1 : 0;
}

// The base model (no modification) against ft::Model of ../turner-designability on random structures.
static int turnercheck(Env &E, int count, unsigned seed) {
  std::mt19937 rng(seed); int bad = 0; long long checked = 0;
  ft::Model fm(E.T);
  for (int it = 0; it < count; it++) {
    int n = 8 + (int)(rng() % 40); std::vector<uint8_t> w(n); for (auto &c : w) c = (uint8_t)(rng() % 4);
    Model m(E.A, w); ldp::DP<Model> dp(m); dp.zuker(); std::string s = dp.mfeStructure();
    ft::Word fw(w.begin(), w.end()); auto p = ldp::pairTable(s);
    int a = (int)ldp::evalSS(m, s), b2 = ft::evalSS(fm, fw, p); checked++;
    if (a != b2) { bad++; std::printf("DIFF %s %s %d %d\n", wordStr(w).c_str(), s.c_str(), a, b2); }
  }
  std::printf("turnercheck: %lld MFE structures of random words, %d differences from ft::Model\n", checked, bad);
  return bad ? 1 : 0;
}

// ---------- searches ----------
static std::vector<uint8_t> subst(std::vector<uint8_t> w, int from, int to) { for (auto &c : w) if (c == from) c = (uint8_t)to; return w; }

struct Eval2 { long double pT, pMfe; int eT, mfe, gapT; long long c1; std::string s; };  // P(T), P(MFE), E(T), MFE, gap of T (<= 0: T not unique MFE), number of MFE structures
static Eval2 ev(const Env &E, const std::vector<uint8_t> &w, const std::string &T) {
  Model m(E.A, w); ldp::DP<Model> dp(m); dp.zuker(); auto t = dp.top2(); long double Z = dp.partition();
  Eval2 r; r.eT = (int)ldp::evalSS(m, T); r.mfe = t.e1; r.pT = std::exp(-(long double)r.eT / ldp::RT) / Z; r.s = dp.mfeStructure();
  r.gapT = (r.eT == t.e1 && t.c1 == 1) ? t.e2 - t.e1 : t.e1 - r.eT;  // negative or zero if T is not the unique MFE
  r.c1 = t.c1; r.pMfe = std::exp(-(long double)r.mfe / ldp::RT) / Z;
  return r;
}

// M1: global U -> X (X = M or P).  mode a: unique MFE with U that breaks under X; mode b: the reverse.
static int searchGlobal(Env &E, const std::string &T, char mode, int X, int iters, unsigned seed) {
  Designer D({T}, seed); auto w = D.random(); long double best = -1;
  auto score = [&](const std::vector<uint8_t> &u) {
    Eval2 a = ev(E, u, T), b = ev(E, subst(u, 3, X), T);
    if (mode == 'b' || mode == 'd') std::swap(a, b);
    long double s = std::min(a.pT, (long double)1 - b.pT);
    // modes c, d: the second model must have a unique MFE structure other than T, with high probability
    if (mode == 'c' || mode == 'd') s = (b.s != T && b.c1 == 1) ? std::min(a.pT, b.pMfe) : std::min(a.pT, b.pMfe) - 1;
    if (b.gapT > 0) s -= 1;  // T must not be the unique MFE in the second model
    return s;
  };
  long double cur = score(w); auto bw = w;
  for (int it = 0; it < iters; it++) {
    auto u = w; if (!D.mutate(u)) continue;
    long double s = score(u);
    if (s >= cur || D.rng() % 50 == 0) { w = u; cur = s; }
    if (cur > best) { best = cur; bw = w; }
  }
  Eval2 a = ev(E, bw, T), b = ev(E, subst(bw, 3, X), T);
  std::printf("%s %s mode %c  U: P %.4Lf E %d gap %d mfe %s %d P(mfe) %.4Lf  X: P %.4Lf E %d gap %d mfe %s %d P(mfe) %.4Lf\n", wordStr(bw).c_str(), T.c_str(), mode,
              a.pT, a.eT, a.gapT, a.s.c_str(), a.mfe, a.pMfe, b.pT, b.eT, b.gapT, b.s.c_str(), b.mfe, b.pMfe);
  return 0;
}

// M2: one site K (A in the word) becomes X; T1 is the target before, T2 after.
static int searchSwitch(Env &E, const std::string &T1, const std::string &T2, int K, int X, int iters, unsigned seed) {
  Designer D({T1, T2}, seed);
  auto pt1 = ldp::pairTable(T1), pt2 = ldp::pairTable(T2);
  // pairs of T2 at K are made with the modified base: K may pair with any partner of X in T2, so T2's constraint at K is dropped
  if (pt2[K] >= 0) { D.pt[1][pt2[K]] = -1; D.pt[1][K] = -1; }
  D.fixedA = {K};
  auto w = D.random(); long double best = -1; auto bw = w;
  auto score = [&](const std::vector<uint8_t> &u) {
    if (pt2[K] >= 0) {  // the modified base must be able to pair with its partner in T2
      auto v = u; v[K] = (uint8_t)X; Model m(E.A, v); if (!m.pair(std::min(K, pt2[K]), std::max(K, pt2[K]))) return (long double)-2;
    }
    auto v = u; v[K] = (uint8_t)X;
    Eval2 a = ev(E, u, T1), b = ev(E, v, T2);
    return std::min(a.pT, b.pT);
  };
  long double cur = score(w);
  for (int it = 0; it < iters; it++) {
    auto u = w; if (!D.mutate(u)) continue;
    if (pt2[K] >= 0 && D.rng() % 3 == 0) u[pt2[K]] = (uint8_t)(D.rng() % 4);
    if (!D.legal(u)) continue;
    long double s = score(u);
    if (s >= cur || D.rng() % 50 == 0) { w = u; cur = s; }
    if (cur > best) { best = cur; bw = w; }
  }
  auto v = bw; v[K] = (uint8_t)X;
  Eval2 a = ev(E, bw, T1), b = ev(E, v, T2);
  std::printf("%s -> %s  T1 %s P %.4Lf gap %d | T2 %s P %.4Lf gap %d (mfe %s)\n", wordStr(bw).c_str(), wordStr(v).c_str(), T1.c_str(), a.pT, a.gapT, T2.c_str(), b.pT, b.gapT, b.s.c_str());
  return 0;
}

// M3: try to design an impossible Eterna100 target over an extended alphabet.  Letters are drawn from ALPHA; a pair is
// legal when the fallback letters pair.  Score: 1 + P(T) when T is the unique MFE, else (E(MFE) - E(T)) / 100.
static int searchRescue(Env &E, const std::string &T, const std::string &alpha, int iters, unsigned seed) {
  std::mt19937 rng(seed); int n = (int)T.size(); auto pt = ldp::pairTable(T);
  std::vector<int> dom; for (char c : alpha) dom.push_back(letterOf(c));
  auto partnerFor = [&](int x) {  // a random letter of the alphabet that pairs with x
    std::vector<int> ok; for (int y : dom) if (tl::legal(fallbackOf(x), fallbackOf(y))) ok.push_back(y);
    return ok[rng() % ok.size()];
  };
  std::vector<uint8_t> w(n);
  for (int i = 0; i < n; i++) w[i] = (uint8_t)dom[rng() % dom.size()];
  for (int i = 0; i < n; i++) if (pt[i] > i) w[pt[i]] = (uint8_t)partnerFor(w[i]);
  auto score = [&](const std::vector<uint8_t> &u) { Eval2 a = ev(E, u, T); return a.gapT > 0 ? 1 + (double)a.pT : a.gapT / 100.0; };
  double cur = score(w), best = cur; auto bw = w;
  for (int it = 0; it < iters && best < 1.95; it++) {
    auto u = w; int i = (int)(rng() % (unsigned)n); u[i] = (uint8_t)dom[rng() % dom.size()];
    if (pt[i] >= 0 && !tl::legal(fallbackOf(u[i]), fallbackOf(u[pt[i]]))) u[pt[i]] = (uint8_t)partnerFor(u[i]);
    double s = score(u);
    if (s >= cur || rng() % 100 == 0) { w = u; cur = s; }
    if (cur > best) { best = cur; bw = w; }
  }
  Eval2 a = ev(E, bw, T);
  std::printf("%s %s alphabet %s  P %.4Lf E %d gap %d mfe %d %s\n", wordStr(bw).c_str(), T.c_str(), alpha.c_str(), a.pT, a.eT, a.gapT, a.mfe, a.s.c_str());
  return 0;
}

static void usage() {
  std::fprintf(stderr, "usage: mod_explorer crosscheck COUNT SEED NMIN NMAX | turnercheck COUNT SEED | fold WORD [TARGET] | eval WORD SS\n");
  std::exit(2);
}

int main(int argc, char **argv) {
  if (argc < 2) usage();
  std::string root = std::getenv("MODROOT") ? std::getenv("MODROOT") : "..";
  Env E(root);
  std::string cmd = argv[1];
  if (cmd == "crosscheck" && argc == 6) return crosscheck(E, std::atoi(argv[2]), (unsigned)std::atoi(argv[3]), std::atoi(argv[4]), std::atoi(argv[5]));
  if (cmd == "turnercheck" && argc == 4) return turnercheck(E, std::atoi(argv[2]), (unsigned)std::atoi(argv[3]));
  if (cmd == "fold" && argc >= 3) {
    Model m(E.A, parseWord(argv[2])); Fold f = foldM(m);
    std::printf("%s\n%s %d count %lld gap %d\n", argv[2], f.s.c_str(), f.mfe, f.count, f.gap);
    if (argc >= 4) std::printf("target %s E %lld P %.6Lf\n", argv[3], ldp::evalSS(m, argv[3]), probOf(m, argv[3], f.Z));
    return 0;
  }
  if (cmd == "global" && argc == 7) return searchGlobal(E, argv[2], argv[3][0], letterOf(argv[4][0]), std::atoi(argv[5]), (unsigned)std::atoi(argv[6]));
  if (cmd == "rescue" && argc == 6) return searchRescue(E, argv[2], argv[3], std::atoi(argv[4]), (unsigned)std::atoi(argv[5]));
  if (cmd == "switch" && argc == 8) return searchSwitch(E, argv[2], argv[3], std::atoi(argv[4]), letterOf(argv[5][0]), std::atoi(argv[6]), (unsigned)std::atoi(argv[7]));
  if (cmd == "evalbatch") {  // lines "WORD STRUCTURE" on stdin
    char a[4096], b[4096];
    while (std::scanf("%4095s %4095s", a, b) == 2) { Model m(E.A, parseWord(a)); std::printf("%lld\n", ldp::evalSS(m, b)); }
    return 0;
  }
  if (cmd == "mfebatch") {  // words on stdin: MFE structure and energy
    char a[4096];
    while (std::scanf("%4095s", a) == 1) { Model m(E.A, parseWord(a)); ldp::DP<Model> dp(m); dp.zuker(); std::printf("%s %s %d\n", a, dp.mfeStructure().c_str(), dp.W[0]); }
    return 0;
  }
  if (cmd == "second" && argc == 4) {  // the best structure different from the target
    Model m(E.A, parseWord(argv[2])); auto r = ldp::secondBest(m, argv[3]);
    ldp::DP<Model> dp(m); dp.zuker(); long double Z = dp.partition();
    std::printf("%s %s E %lld second %s %lld gap %lld P %.6Lf\n", argv[2], argv[3], ldp::evalSS(m, argv[3]), r.second.c_str(), r.first, r.first - ldp::evalSS(m, argv[3]), probOf(m, argv[3], Z));
    return 0;
  }
  if (cmd == "eval" && argc == 4) { Model m(E.A, parseWord(argv[2])); std::printf("%lld\n", ldp::evalSS(m, argv[3])); return 0; }
  usage();
}

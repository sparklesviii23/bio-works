// Homodimers: two copies of a word against two separate molecules.
//
//   dimer word  WORD TARGET                       2 E(T), lowest energy with pairs between the strands, dimer gap, P of the monomer
//   dimer mono  TARGET SECONDS SEED PMIN [PATTERN] P >= PMIN and the largest dimer gap
//   dimer trap  TARGET SECONDS SEED PMIN          P >= PMIN and the smallest dimer gap (negative: the dimer wins)
//   dimer loops                                   domain swap: for every hairpin loop size, the largest value of
//                                                 init + (loop x loop) - 2 hairpin over all letters (no pairs inside the swapped loop)
//   dimer selftest SEED                           dynamic program against enumeration of all structures on both strands
// Dimer gap: min over all structures with a pair between the strands of E, minus 2 E(T).
// Build:  c++ -O3 -std=c++17 -pthread -I../../turner-designability/tools -o dimer dimer.cpp       Author: Pomirleanu Vlad-Andrei
#include "frontier.hpp"
using namespace fr;

static void enumerate(const Dimer &d, PT &p, std::vector<std::pair<int, int>> open, int &best, PT &arg, bool inter) {
  if (open.empty()) { if (inter) { int e = d.energy(p); if (e < best) best = e, arg = p; } return; }
  auto [a, b] = open.back(); open.pop_back(); if (a >= b) { enumerate(d, p, open, best, arg, inter); return; }
  auto o = open; o.push_back({a + 1, b}); enumerate(d, p, o, best, arg, inter);
  for (int j = a + 1; j < b; j++) if (d.can(a, j)) { p[a] = j; p[j] = a; auto q = open; q.push_back({j + 1, b}); q.push_back({a + 1, j}); enumerate(d, p, q, best, arg, inter || d.spans(a, j)); p[a] = p[j] = -1; }
}

int main(int argc, char **argv) {
  if (argc < 2) { std::fprintf(stderr, "see the header of dimer.cpp\n"); return 2; }
  std::string par = parFile(argv[0]), mode = argv[1]; Params P(par); Model m(P, 2); ExpTable x; int init = duplexInit(par);
  if (mode == "selftest") {
    std::mt19937 g((unsigned)std::atoi(argv[2])); int bad = 0, cnt = 0, ml = 0;
    for (int n = 4; n <= 11; n++) for (int r = 0; r < (n < 10 ? 60 : 12); r++) {
      Word w(n); for (auto &c : w) c = (uint8_t)(n >= 10 ? "CCGGGAU"[g() % 7] == 'A' ? 0 : 1 + g() % 2 : g() % 4); Dimer d(m, w, init); int b = INF; PT p(2 * n, -1), a; enumerate(d, p, {{0, 2 * n}}, b, a, false); int c = d.best(); cnt++; bad += b != c;
      if (b != c) std::printf("%s enumeration %d (%s) dynamic program %d\n", str(w).c_str(), b, db(a).c_str(), c);
    }
    // multiloops between the strands need longer words: compare on a word with a forced intramolecular hairpin
    std::printf("selftest: init %d, %d words, %d mismatches\n", init, cnt, bad); (void)ml; return bad != 0;
  }
  if (mode == "loops") {
    // region between the fixed pairs (i, j') and (j, i'): v = first copy of c x1..xl c', then second copy
    for (int l = 3; l <= 60; l++) {
      int best = -INF, plain = -INF; std::string arg, argp; Word w(l + 2); int f = std::min(l, 6); long N = 1L << (2 * f);
      for (int t = 0; t < 6; t++) for (long c = 0; c < N; c++) {
        w[0] = (uint8_t)TX[t]; w[l + 1] = (uint8_t)TY[t]; for (int k = 0; k < l; k++) w[k + 1] = 0;
        for (int k = 0; k < f; k++) w[l <= 6 || k < 3 ? k + 1 : l + 1 - f + k] = (uint8_t)((c >> (2 * k)) & 3);
        Word v = w; v.insert(v.end(), w.begin(), w.end()); int z = 2 * l + 3, hp = m.hairpin(w, 0, l + 1), e = m.interior(v, 0, z, l + 1, l + 2), r = e;
        if (init + e - 2 * hp > plain) plain = init + e - 2 * hp, argp = str(w);
        if (init + e - 2 * hp >= -200) {  // inner pairs between the copies: shortest-path over (k, q), k in the first copy, q in the second
          std::vector<int> D((size_t)(l + 2) * (l + 2), INF); auto at = [&](int k, int q) -> int & { return D[(size_t)(k * (l + 2) + q)]; }; at(l + 1, 0) = 0;
          for (int k = l + 1; k >= 0; k--) for (int q = 0; q <= l + 1; q++) if (TYPE[v[k]][v[l + 2 + q]] >= 0 && !(k == l + 1)) for (int k2 = k + 1; k2 <= l + 1; k2++) for (int q2 = q - 1; q2 >= 0; q2--) if (at(k2, q2) < INF) at(k, q) = std::min(at(k, q), m.interior(v, k, l + 2 + q, k2, l + 2 + q2) + at(k2, q2));
          r = at(0, l + 1);
        }
        int y = init + r - 2 * hp; if (y > best) best = y, arg = str(w);
      }
      std::printf("loop of %2d sites: largest swap energy %5d (%s)   without inner pairs %5d (%s)\n", l, best, arg.c_str(), plain, argp.c_str());
    }
    return 0;
  }
  PT t = parseSS(argv[mode == "word" ? 3 : 2]); int n = (int)t.size();
  auto info = [&](const Word &w) {
    Dimer d(m, w, init); PT s; int b = d.best(&s), e = evalSS(m, w, t); auto two = Fold<BestTwo>(m, w, BestTwo()).total();
    std::printf("%s E %d gap %d P %.5f dimer %d against %d: dimer gap %d  %s&%s\n", str(w).c_str(), e, two.a == e ? two.b - e : two.a - e, x(e) / Fold<Boltz>(m, w, Boltz{x, false}).total(), b, 2 * e, b - 2 * e, db(s).substr(0, n).c_str(), db(s).substr(n).c_str()); std::fflush(stdout);
  };
  if (mode == "word") { info(parseWord(argv[2])); return 0; }
  double secs = std::atof(argv[3]); unsigned seed = (unsigned)std::atoi(argv[4]); double pmin = std::atof(argv[5]); std::string pat = argc > 6 ? argv[6] : std::string(n, '.'); bool trap = mode == "trap";
  std::mutex mu; double best = -1e18; Clock el;
  auto search_trial = [&](unsigned id) {
    std::mt19937 g(seed * 1000 + id); auto U = [&] { return g() / 4294967296.; };
    while (el() < secs) {
      Word w(n); auto set = [&](int i) { if (t[i] < 0) { w[i] = (uint8_t)(pat[i] == '.' ? g() % 4 : parseWord(std::string(1, pat[i]))[0]); return; } int a = std::min(i, t[i]), b = std::max(i, t[i]); for (;;) { int k = (int)(U() < .7 ? g() % 2 : g() % 6); w[a] = (uint8_t)TX[k]; w[b] = (uint8_t)TY[k]; if ((pat[a] == '.' || LET[w[a]] == pat[a]) && (pat[b] == '.' || LET[w[b]] == pat[b])) break; } };
      for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) set(i);
      auto value = [&](double &p, int &D) { int e = evalSS(m, w, t); p = x(e) / Fold<Boltz>(m, w, Boltz{x, false}).total(); if (p < .05) { D = -INF; return -3000 + 100 * std::log(p); } D = Dimer(m, w, init).best() - 2 * e; return (trap ? -(double)D : (double)D) + 3000 * std::min(0., std::log((1 - pmin) / (1 - p + 1e-12)) * .3) ; };
      double p; int D; double v = value(p, D), T = 60; int stale = 0;
      while (stale < 60 * n && el() < secs) {
        Word o = w; int k = 1 + (int)(g() % 3); while (k--) set((int)(g() % n)); if (o == w) continue; double p2; int D2; double v2 = value(p2, D2);
        if (v2 >= v || U() < std::exp((v2 - v) / T)) { if (v2 > v + 1e-9) stale = 0; v = v2; p = p2; D = D2; } else w = o;
        stale++; T = std::max(T * .999, 1.);
        double q = trap ? -D : D; if (p >= pmin && D > -INF && q > best) { std::lock_guard<std::mutex> l(mu); if (q > best) { best = q; info(w); } }
      }
    }
  };
  std::vector<std::thread> th; for (unsigned k = 0; k < cores(); k++) th.emplace_back(search_trial, k); for (auto &h : th) h.join();
}

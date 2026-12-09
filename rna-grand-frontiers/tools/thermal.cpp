// Temperature: exact affine energies E(T) = dH - (T / 310.15)(dH - dG37).
//
//   thermal word   WORD TARGET                    dG37, dH, gap and P at 20, 37 and 42 degrees, the same with the clipping rules of ViennaRNA
//   thermal flip   N SECONDS SEED                 words of length N with three different unique optima at 20, 37 and 42 degrees (largest smallest gap)
//   thermal stable TARGET SECONDS SEED [PATTERN]  largest min(P at 20, P at 42) with a unique optimum at both
//   thermal phases WORD                           all optimal structures between 20 and 42 degrees with exact transition temperatures
//   thermal selftest SEED                         dynamic programs against enumeration at 20, 42 and random temperatures; affine law
// Energies at 20 and 42 degrees are integers in units of 1/6203 dcal/mol.
// Build:  c++ -O3 -std=c++17 -pthread -I../../turner-designability/tools -o thermal thermal.cpp       Author: Pomirleanu Vlad-Andrei
#include "frontier.hpp"
using namespace fr;
static const int LO = 29315, HI = 31515, MID = 31015;

static void all(const Word &w, PT &p, std::vector<std::pair<int, int>> open, std::vector<PT> &out) {
  if (open.empty()) { out.push_back(p); return; }
  auto [a, b] = open.back(); open.pop_back(); if (b - a < 5) { all(w, p, open, out); return; }
  auto o = open; o.push_back({a + 1, b}); all(w, p, o, out);
  for (int j = a + 4; j < b; j++) if (TYPE[w[a]][w[j]] >= 0) { p[a] = j; p[j] = a; auto q = open; q.push_back({j + 1, b}); q.push_back({a + 1, j}); all(w, p, q, out); p[a] = p[j] = -1; }
}
// energy with the rules of ViennaRNA at the temperature t / 100 K, before rounding: dangles and mismatches of exterior and multiloops at most 0,
// asymmetry at most 300
static double clipped(const Params &G, const Params &H, const Word &w, const PT &p, int t) {
  double f = t / 31015., e = 0; int n = (int)w.size(); Model g(G), h(H); auto at = [&](double x, double y) { return y - (y - x) * f; };
  Mix id(G, H, 0, 1), eh(G, H, 1, 0); auto au = [&](int ty) { return ty > 1 ? at(G.termAU, H.termAU) : 0.; };
  auto ext = [&](int i, int j) { int ty = TYPE[w[i]][w[j]]; double d = 0; if (i > 0 && j + 1 < n) d = at(G.mmE[ty][w[i - 1]][w[j + 1]], H.mmE[ty][w[i - 1]][w[j + 1]]); else if (i > 0) d = at(G.d5[ty][w[i - 1]], H.d5[ty][w[i - 1]]); else if (j + 1 < n) d = at(G.d3[ty][w[j + 1]], H.d3[ty][w[j + 1]]); return au(ty) + std::min(0., d); };
  auto stem = [&](int ty, int x, int y) { return at(G.mlIntern, H.mlIntern) + au(ty) + std::min(0., at(G.mmM[ty][x][y], H.mmM[ty][x][y])); };
  for (int i = 0; i < n;) if (p[i] > i) { e += ext(i, p[i]); i = p[i] + 1; } else i++;
  for (int i = 0; i < n; i++) if (p[i] > i) {
    int j = p[i]; PT br; for (int k = i + 1; k < j;) if (p[k] > k) br.push_back(k), k = p[k] + 1; else k++;
    if (br.empty()) e += at(id.hairpin(w, i, j), eh.hairpin(w, i, j));
    else if (br.size() == 1) { int k = br[0], l = p[k], a = k - i - 1, b = j - l - 1, d = std::abs(a - b); double v = at(id.interior(w, i, j, k, l), eh.interior(w, i, j, k, l)); if (a && b && (a > 2 || b > 2)) v += std::min(300., d * at(60, 320)) - at(std::min(300, 60 * d), d >= 5 ? 300 : 320 * d); e += v; }
    else { e += at(G.mlClosing, H.mlClosing) + stem(TYPE[w[j]][w[i]], w[j - 1], w[i + 1]); for (int k : br) e += stem(TYPE[w[k]][w[p[k]]], w[k - 1], w[p[k] + 1]); }
  }
  return e;
}
// the rules of ViennaRNA as an integer loop model in units of 1/6203 (before the rounding of ViennaRNA)
struct Clip {
  const Params &G, &H; Mix m; int a, b; Clip(const Params &G_, const Params &H_, int t) : G(G_), H(H_), m(atTemp(G_, H_, t)), a(6203 - t / 5), b(t / 5) {}
  int at(int g, int h) const { return a * h + b * g; }
  int hairpin(const Word &w, int i, int j) const { return m.hairpin(w, i, j); }
  int interior(const Word &w, int i, int j, int k, int l) const { int p = k - i - 1, q = j - l - 1, d = std::abs(p - q), v = m.interior(w, i, j, k, l); if (p && q && (p > 2 || q > 2)) v += std::min(300 * 6203, d * at(60, 320)) - at(std::min(300, 60 * d), d >= 5 ? 300 : 320 * d); return v; }
  int stem(int t, int x, int y) const { return at(G.mlIntern, H.mlIntern) + (t > 1 ? at(G.termAU, H.termAU) : 0) + std::min(0, at(G.mmM[t][x][y], H.mmM[t][x][y])); }
  int mlClose(const Word &w, int i, int j) const { return at(G.mlClosing, H.mlClosing) + stem(TYPE[w[j]][w[i]], w[j - 1], w[i + 1]); }
  int mlBranch(const Word &w, int i, int j) const { return stem(TYPE[w[i]][w[j]], w[i - 1], w[j + 1]); }
  int ext(const Word &w, int i, int j) const { int t = TYPE[w[i]][w[j]], n = (int)w.size(), d = 0; if (i > 0 && j + 1 < n) d = at(G.mmE[t][w[i - 1]][w[j + 1]], H.mmE[t][w[i - 1]][w[j + 1]]); else if (i > 0) d = at(G.d5[t][w[i - 1]], H.d5[t][w[i - 1]]); else if (j + 1 < n) d = at(G.d3[t][w[j + 1]], H.d3[t][w[j + 1]]); return (t > 1 ? at(G.termAU, H.termAU) : 0) + std::min(0, d); }
};
static int gapAt(const Params &G, const Params &H, const Word &w, const PT &t, int temp) { Mix m = atTemp(G, H, temp); auto z = Fold2<Two, Mix>(m, w, Two()).total(); int e = eval(m, w, t); return z.a == e ? z.b - e : z.a - e; }

int main(int argc, char **argv) {
  if (argc < 3) { std::fprintf(stderr, "see the header of thermal.cpp\n"); return 2; }
  std::string par = parFile(argv[0]), mode = argv[1]; Params G(par), H = enthalpies(par, G); Mix g37(G, H), hh(G, H, 1, 0);
  if (mode == "selftest") {
    std::mt19937 g((unsigned)std::atoi(argv[2])); int bad = 0, cnt = 0; long structs = 0; double worst = 0; int clipDiff = 0;
    for (int n = 8; n <= 18; n++) for (int r = 0; r < 150; r++) {
      Word w(n); for (auto &c : w) c = (uint8_t)(g() % 4); PT p(n, -1); std::vector<PT> S; all(w, p, {{0, n}}, S); structs += (long)S.size(); cnt++;
      for (int t : {LO, HI, MID, 5 * (int)(5863 + g() % 441)}) {
        Mix m = atTemp(G, H, t); int a = INF, b = INF; double z = 0, be = beta(t);
        for (auto &s : S) { int e = eval(m, w, s); long aff = (long)(6203 - t / 5) * eval(hh, w, s) + (long)(t / 5) * eval(g37, w, s); bad += aff != e; if (e < a) b = a, a = e; else if (e < b) b = e; z += std::exp(-e * be); double c = clipped(G, H, w, s, t); bad += std::fabs(c - eval(Clip(G, H, t), w, s) / 6203.) > 1e-6; clipDiff += std::fabs(c - e / 6203.) > 1e-6; bad += c > e / 6203. + 1e-6; }
        auto two = Fold2<Two, Mix>(m, w, Two()).total(); bad += two.a != a || (S.size() > 1 && two.b != b); double zz = Fold2<Wt, Mix>(m, w, Wt{be}).total(); worst = std::max(worst, std::fabs(zz / z - 1)); bad += eval(m, w, mfe(m, w)) != a;
      }
      // the engine of 37 degrees is unchanged
      Model m0(G); auto z = Fold<BestTwo>(m0, w, BestTwo()).total(); auto y = Fold2<Two, Mix>(g37, w, Two()).total(); bad += z.a != y.a || z.b != y.b;
    }
    std::printf("selftest: %d words, %ld structures, 4 temperatures each, %d mismatches, largest relative error of Z %.1e; structures with clipped terms: %d evaluations\n", cnt, structs, bad, worst, clipDiff); return bad != 0;
  }
  auto line = [&](const Word &w, const PT &t) {
    std::printf("%s %s dG37 %d dH %d", str(w).c_str(), db(t).c_str(), eval(g37, w, t), eval(hh, w, t));
    for (int c : {LO, MID, HI}) std::printf(" | %.2f K: gap %.2f P %.5f", c / 100., gapAt(G, H, w, t, c) / 6203., probAt(G, H, w, t, c)); std::printf("\n"); std::fflush(stdout);
  };
  if (mode == "word") { Word w = parseWord(argv[2]); PT t = parseSS(argv[3]); line(w, t); for (int c : {LO, MID, HI}) { Clip k(G, H, c); auto z = Fold2<Two, Clip>(k, w, Two()).total(); int e = eval(k, w, t); double be = beta(c); std::printf("  clipping rules of ViennaRNA at %.2f K: energy %.4f (affine %.4f), gap %.2f, P %.5f\n", c / 100., e / 6203., eval(atTemp(G, H, c), w, t) / 6203., (z.a == e ? z.b - e : z.a - e) / 6203., std::exp(-e * be) / Fold2<Wt, Clip>(k, w, Wt{be}).total()); } return 0; }
  if (mode == "phases") {
    Word w = parseWord(argv[2]); PT cur = mfe(atTemp(G, H, LO), w), end = mfe(atTemp(G, H, HI), w);
    // recursion between two optimal structures: the crossing point either is a vertex or shows a better structure
    struct V { long g, h; }; auto val = [&](const PT &s) { return V{eval(g37, w, s), eval(hh, w, s)}; };
    std::function<void(PT, PT)> go = [&](PT a, PT b) {
      if (a == b) return; V x = val(a), y = val(b); long dh = x.h - y.h, dg = x.g - y.g;  // dh - (T/T37)(dh - dg) = 0
      if (dh == dg) return; int q = dh < 0 ? -1 : 1; Mix m(G, H, (int)(-dg * q), (int)(dh * q));  // T/T37 = dh/(dh-dg);  (dh-dg) E = -dg H + dh G (positive multiple)
      PT c = mfe(m, w); if (eval(m, w, c) < eval(m, w, a)) { go(a, c); go(c, b); } else std::printf("%s -> %s at T = 310.15 * %ld / %ld = %.4f C\n", db(a).c_str(), db(b).c_str(), dh, dh - dg, 310.15 * dh / (dh - dg) - 273.15);
    };
    go(cur, end); line(w, cur); line(w, mfe(g37, w)); line(w, end); return 0;
  }
  Clock el; std::mutex mu; double best = -1e18; double secs = std::atof(argv[3]); unsigned seed = (unsigned)std::atoi(argv[4]);
  if (mode == "flip") {
    int n = std::atoi(argv[2]);
    auto search_trial = [&](unsigned id) {
      std::mt19937 g(seed * 1000 + id); auto U = [&] { return g() / 4294967296.; };
      while (el() < secs) {
        Word w(n); for (auto &c : w) c = (uint8_t)(g() % 4); PT s[3];
        auto value = [&] { double v = 1e9; int ts[3] = {LO, MID, HI}; for (int k = 0; k < 3; k++) { Mix m = atTemp(G, H, ts[k]); s[k] = mfe(m, w); auto z = Fold2<Two, Mix>(m, w, Two()).total(); v = std::min(v, (z.b - z.a) / 6203.); }
          if (s[0] == s[1]) v = std::min(0., v) - 60; if (s[1] == s[2]) v = std::min(0., v) - 60; bool o = true; for (int x : s[2]) o &= x < 0; if (o) v -= 20; bool o1 = true; for (int x : s[1]) o1 &= x < 0; if (o1) v -= 200;
          if (v < 0) for (int k = 0; k < 2; k++) if (s[k] == s[k + 1]) { int d = gapAt(G, H, w, s[k], k ? HI : LO); v -= d / 6203. / 10; } return v; };
        double v = value(), T = 20; int stale = 0;
        while (stale < 80 * n && el() < secs) { Word o = w; int k = 1 + (int)(g() % 2); while (k--) w[g() % n] = (uint8_t)(g() % 4); if (o == w) continue; double v2 = value(); if (v2 >= v || U() < std::exp((v2 - v) / T)) { if (v2 > v + 1e-9) stale = 0; v = v2; } else w = o; stale++; T = std::max(.5, T * .999);
          if (v > 0 && v > best) { std::lock_guard<std::mutex> l(mu); if (v > best) { best = v; value(); std::printf("%s smallest gap %.2f\n  20: %s\n  37: %s\n  42: %s\n", str(w).c_str(), v, db(s[0]).c_str(), db(s[1]).c_str(), db(s[2]).c_str()); std::fflush(stdout); } } }
      }
    };
    std::vector<std::thread> th; for (unsigned k = 0; k < cores(); k++) th.emplace_back(search_trial, k); for (auto &h : th) h.join(); return 0;
  }
  PT t = parseSS(argv[2]); int n = (int)t.size(); std::string pat = argc > 5 ? argv[5] : std::string(n, '.');
  auto search_trial = [&](unsigned id) {
    std::mt19937 g(seed * 1000 + id); auto U = [&] { return g() / 4294967296.; };
    while (el() < secs) {
      Word w(n); auto set = [&](int i) { if (t[i] < 0) { w[i] = (uint8_t)(pat[i] == '.' ? g() % 4 : parseWord(std::string(1, pat[i]))[0]); return; } int a = std::min(i, t[i]), b = std::max(i, t[i]); for (;;) { int k = (int)(U() < .7 ? g() % 2 : g() % 6); w[a] = (uint8_t)TX[k]; w[b] = (uint8_t)TY[k]; if ((pat[a] == '.' || LET[w[a]] == pat[a]) && (pat[b] == '.' || LET[w[b]] == pat[b])) break; } };
      for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) set(i);
      auto value = [&] { return std::min(probAt(G, H, w, t, LO), probAt(G, H, w, t, HI)); }; double v = value(), T = .05; int stale = 0;
      while (stale < 50 * n && el() < secs) { Word o = w; int k = 1 + (int)(g() % 2); while (k--) set((int)(g() % n)); if (o == w) continue; double v2 = value(); if (v2 >= v || U() < std::exp((v2 - v) / T)) { if (v2 > v + 1e-9) stale = 0; v = v2; } else w = o; stale++; T = std::max(1e-4, T * .999);
        if (v > best) { std::lock_guard<std::mutex> l(mu); if (v > best) { best = v; line(w, t); } } }
    }
  };
  std::vector<std::thread> th; for (unsigned k = 0; k < cores(); k++) th.emplace_back(search_trial, k); for (auto &h : th) h.join();
}

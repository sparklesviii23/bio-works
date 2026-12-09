// Design by rival repair: words whose unique MFE structure is the target (Full Turner 2004, -d2, interior loops <= 30).
//
//   design TARGET SECONDS SEED [-start WORD] [-stop GAP] [-T TEMP] [-w WEIGHT] [-cool F] [-stale N] [-rt X] [-fix PATTERN] [-threads N] [-lib FILE -block SS -mingap G -fresh PROB]
//   -lib: lines 'GAP WORD' (output of hairpin_enum, one neighbour on each side); blocks of the target equal to SS are
//   initialized from and, in half of the moves, replaced as a whole by library words with gap >= G.
//
// Margin of a word = min over all other structures S of E(S) - E(T), exact; a design has margin > 0.
// Moves change letters where the best rival differs from the target (or next to such a site).  Annealing on
// margin*WEIGHT + rt ln P(T), P at the temperature given by -rt (dcal/mol, default 37 C; smaller = sharper).  Stops when the margin reaches GAP (default 10).
// -fix: letters that stay fixed, '.' = free (both ends of a pair or none).
// Build:  c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o design design.cpp
// Author: Pomirleanu Vlad-Andrei
#include "fast.hpp"
#include <atomic>
#include <chrono>
#include <mutex>
#include <random>
#include <thread>
using namespace ft;

struct Eval { int margin, e; double lnp; std::vector<int> rival; double v; };
struct Ctx { const Model &m; const ExpTable &x; const std::vector<int> &t; double weight, rt; };

static Eval evaluate(const Ctx &c, fast::Folder &f, const fast::Shape &sh, std::mt19937 &g, const Word &w) {
  Eval r; r.e = evalSS(c.m, w, c.t);
  auto q = f.fold(w, sh); r.margin = q.a == r.e ? q.b - q.a : q.a - r.e; r.rival = c.t;
  if (r.margin <= 0) for (int k = 0; k < 20 && r.rival == c.t; k++) r.rival = f.trace(g);     // a best rival, random among optima
  r.lnp = -r.e / c.rt - f.lnPartition(w, sh, c.x, c.rt, q.a);   // shifted by the lowest energy: no overflow on long stable targets
  r.v = c.weight * r.margin + c.rt * r.lnp;
  return r;
}

int main(int argc, char **argv) {
  if (argc < 4) return 2;
  auto t = parseSS(argv[1]); double secs = std::atof(argv[2]); unsigned seed = (unsigned)std::atoi(argv[3]);
  std::string start, lib, block, fix; int ming = 60; double fresh = .5; int stop = 10; double T0 = 60, weight = 1, cool = .9985, rt = RT; int stale0 = 4000; unsigned nt = 10;
  for (int i = 4; i + 1 < argc; i += 2) { std::string s = argv[i]; if (s == "-start") start = argv[i + 1]; if (s == "-lib") lib = argv[i + 1]; if (s == "-fresh") fresh = std::atof(argv[i + 1]); if (s == "-block") block = argv[i + 1]; if (s == "-mingap") ming = std::atoi(argv[i + 1]); if (s == "-fix") fix = argv[i + 1]; if (s == "-rt") rt = std::atof(argv[i + 1]); if (s == "-cool") cool = std::atof(argv[i + 1]); if (s == "-stale") stale0 = std::atoi(argv[i + 1]); if (s == "-stop") stop = std::atoi(argv[i + 1]); if (s == "-T") T0 = std::atof(argv[i + 1]); if (s == "-w") weight = std::atof(argv[i + 1]); if (s == "-threads") nt = (unsigned)std::atoi(argv[i + 1]); }
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30); ExpTable x(rt); Ctx c{m, x, t, weight, rt};
  std::vector<Word> L; std::vector<int> at; std::vector<int> blk(t.size(), -1);
  if (!lib.empty()) { std::ifstream f(lib); int gp; std::string w; while (f >> gp >> w) if (gp >= ming) L.push_back(parseWord(w));
    std::string ts = argv[1]; for (size_t p = ts.find(block); p != std::string::npos; p = ts.find(block, p + block.size())) { for (size_t q = 0; q < block.size(); q++) blk[p + q] = (int)at.size(); at.push_back((int)p); }
    std::printf("library %zu words, %zu blocks\n", L.size(), at.size()); }
  int n = (int)t.size(); std::mutex mu; Eval best; best.v = -1e18; best.margin = -INF; Word bw; std::atomic<bool> done{false}; std::atomic<long> evals{0};
  auto t0 = std::chrono::steady_clock::now();
  auto elapsed = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); };
  auto search = [&](unsigned id) {
    std::mt19937 g(seed * 1000 + id); fast::Folder F(m, rt); fast::Shape sh(n); auto U = [&] { return g() / 4294967296.; };
    auto setVar = [&](Word &w, int i) {
      if (!fix.empty() && fix[i] != '.') { w[i] = parseWord(std::string(1, fix[i]))[0]; if (t[i] >= 0) w[t[i]] = parseWord(std::string(1, fix[t[i]]))[0]; return; }
      if (t[i] < 0) { w[i] = U() < .6 ? 0 : (uint8_t)(g() % 4); return; }
      int a = std::min(i, t[i]), b = std::max(i, t[i]); int k = (int)(U() < .8 ? g() % 2 : g() % 6); w[a] = (uint8_t)TX[k]; w[b] = (uint8_t)TY[k]; };
    auto putBlock = [&](Word &w, int b) { const Word &l = L[g() % L.size()]; for (int q = 0; q < (int)l.size(); q++) { int p = at[b] - 1 + q; if (p >= 0 && p < n) w[p] = l[q]; } };
    while (elapsed() < secs && !done) {
      Word w(n); if (!start.empty()) w = parseWord(start); else for (int i = 0; i < n; i++) if (t[i] < 0 || t[i] > i) setVar(w, i);
      if (start.empty() || U() < fresh) for (size_t b = 0; b < at.size(); b++) putBlock(w, (int)b);
      Eval s = evaluate(c, F, sh, g, w); double T = T0; int stale = 0;
      while (stale < stale0 && elapsed() < secs && !done) {
        std::vector<int> d; for (int i = 0; i < n; i++) if (s.rival[i] != t[i]) d.push_back(i);
        Word o = w; int k = 1 + (int)(g() % 3); double mv = at.size() > 1 ? U() : 1;
        if (mv < .2) { int a = (int)(g() % at.size()), b = (int)(g() % at.size()); for (size_t q = 0; q < block.size(); q++) std::swap(w[at[a] + q], w[at[b] + q]); k = 0; }  // swap two blocks
        else if (mv < .35) { std::vector<int> bl; for (int i : d) if (blk[i] >= 0 && (bl.empty() || bl.back() != blk[i])) bl.push_back(blk[i]); for (int q = 0; q < 2 && !bl.empty(); q++) putBlock(w, bl[g() % bl.size()]); k = 0; }
        while (k--) { int i = d.empty() || U() < .15 ? (int)(g() % n) : d[g() % d.size()] + (int)(g() % 3) - 1; i = std::min(n - 1, std::max(0, i)); if (blk[i] >= 0 && U() < .5) putBlock(w, blk[i]); else setVar(w, i); }
        if (o == w) continue;
        Eval s2 = evaluate(c, F, sh, g, w); evals++;
        if (s2.v >= s.v || U() < std::exp((s2.v - s.v) / T)) { if (s2.v > s.v + 1e-9) stale = 0; s = s2; } else w = o;
        stale++; T = std::max(T * cool, 2.);
        std::lock_guard<std::mutex> l(mu);
        if (s.margin > best.margin || (s.margin == best.margin && s.v > best.v + 1)) { bool show = s.margin > best.margin; best = s; bw = w; if (show) { std::printf("%.0fs margin %d  E %d  P %.4g  %s\n", elapsed(), s.margin, s.e, std::exp(s.lnp), str(w).c_str()); std::fflush(stdout); } }
        if (best.margin >= stop) done = true;
      }
    }
  };
  std::vector<std::thread> th; for (unsigned k = 0; k < nt; k++) th.emplace_back(search, k);
  for (auto &h : th) h.join();
  std::printf("BEST margin %d  E %d  P %.4g  evaluations %ld  %.0fs\n%s\n%s\n", best.margin, best.e, std::exp(best.lnp), evals.load(), elapsed(), str(bw).c_str(), db(best.rival).c_str());
}

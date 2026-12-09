// Annealing of a motif or of the complete target, with blocks that always carry words of given lists (strict_words, or an earlier run with -all).
//
//   lib_anneal TARGET LOOPS SECONDS SEED [-lib LOOPS:FILE]... [-start WORD] [-all GAP -out FILE] [-stop GAP] [-T TEMP] [-cool F] [-plib P] [-rt X]
//
// LOOPS names the motif (strict.hpp); "all" = the complete target.  Letters in blocks of -lib change only by exchange of list words: with probability P a
// word is replaced, usually by the nearest of 2000 random list words.  All other moves change one to three letters where the best rival differs from the target
// or next to such a site.  Score: margin + rt ln P(target), P at the temperature rt (dcal/mol), from the energy-shifted partition function (fast.hpp).
// -start: word of the target (full length); blocks are set to list words near it.   -all, -out: every distinct word with margin >= GAP.
// Build:  c++ -O3 -march=native -std=c++17 -pthread -w -I../methods/include -o lib_anneal lib_anneal.cpp        Author: Pomirleanu Vlad-Andrei
#include "strict.hpp"
#include <chrono>
using namespace strict;
struct Block { std::vector<int> at; std::vector<std::string> w; };   // sites in the motif, list

int main(int argc, char **argv) {
  if (argc < 5) return 2;
  auto t = parseSS(argv[1]); std::string part = argv[2], start, out; double secs = std::atof(argv[3]), rt = 20, T0 = 40, cool = .999, plib = .1; unsigned seed = (unsigned)std::atoi(argv[4]), nt = 10; int stop = 10, all = INF; std::vector<std::string> libs;
  for (int i = 5; i + 1 < argc; i += 2) { std::string s = argv[i], a = argv[i + 1]; double v = std::atof(a.c_str());
    if (s == "-lib") libs.push_back(a); else if (s == "-start") start = a; else if (s == "-out") out = a; else if (s == "-all") all = (int)v, stop = INF; else if (s == "-stop") stop = (int)v;
    else if (s == "-T") T0 = v; else if (s == "-cool") cool = v; else if (s == "-plib") plib = v; else if (s == "-rt") rt = v; else return 2; }
  Params P("../methods/include/rna_turner2004.par"); Model m(P, 2, 30); ExpTable x(rt);
  auto mo = fast::cut(t, part == "all" ? loops("-1-" + std::to_string(t.size()), t) : loops(part, t)); int n = (int)mo.p.size(); const auto &p = mo.p;
  std::map<int, int> at; for (int i = 0; i < n; i++) at[mo.site[i]] = i; std::vector<char> fixed(n, 0); std::vector<Block> B;
  for (auto &q : libs) { size_t d = q.find(':'); Block b; for (int s : fast::cut(t, loops(q.substr(0, d), t)).site) { if (!at.count(s)) { std::printf("block outside the motif\n"); return 2; } b.at.push_back(at[s]); fixed[at[s]] = 1; }
    b.w = read(q.substr(d + 1), b.at.size()); std::printf("block %s: %zu words, %zu sites\n", q.substr(0, d).c_str(), b.w.size(), b.at.size()); if (b.w.empty()) return 3; B.push_back(b); }
  if (!start.empty() && start.size() != t.size()) { std::printf("the start word has %zu letters, the target %zu\n", start.size(), t.size()); return 2; }
  std::vector<int> open; for (int i = 0; i < n; i++) if (!fixed[i] && (p[i] < 0 || p[i] > i)) open.push_back(i);
  if (open.empty()) return 2;

  std::mutex mu; int best = -INF; double bestV = -1e18; Word bestW(n, 0); std::set<std::string> seen; std::atomic<bool> done{false}; std::atomic<long> evals{0};
  auto t0 = std::chrono::steady_clock::now(); auto now = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); };
  auto search = [&](unsigned id) {
    std::mt19937 g(seed * 1000 + id); fast::Folder f(m, rt); auto U = [&] { return g() / 4294967296.; };
    struct State { int margin; double v; std::vector<int> rival; };
    auto eval = [&](const Word &w) { State s; evals++; int e = fast::evalMotif(m, w, p, mo.shape); auto q = f.fold(w, mo.shape); s.margin = q.a == e ? (q.b >= INF ? 9999 : q.b - q.a) : q.a - e;
      s.rival = p; if (s.margin <= 0) for (int k = 0; k < 20 && s.rival == p; k++) s.rival = f.trace(g);
      s.v = s.margin - e - rt * f.lnPartition(w, mo.shape, x, rt, q.a); return s; };
    auto setLetter = [&](Word &w, int i) { int a = p[i] < 0 ? i : std::min(i, p[i]); if (fixed[a]) return; if (p[a] < 0) w[a] = (uint8_t)(U() < .4 ? 0 : g() % 4); else { int c = (int)(U() < .6 ? g() % 2 : g() % 6); w[a] = (uint8_t)TX[c]; w[p[a]] = (uint8_t)TY[c]; } };
    auto put = [&](Word &w, const Block &b, const std::string &q) { Word l = parseWord(q); for (size_t i = 0; i < l.size(); i++) w[b.at[i]] = l[i]; };
    auto nearest = [&](Word &w, const Block &b, int tries, bool change) { const std::string *q = nullptr; int bd = INF;    // nearest of some random list words
      for (int k = 0; k < tries; k++) { const std::string &c = b.w[g() % b.w.size()]; int h = 0; for (size_t i = 0; i < c.size(); i++) h += c[i] != LET[w[b.at[i]]]; h = 4 * h + (change ? 0 : (int)(g() % 4)); if ((h || !change) && h < bd) bd = h, q = &c; } if (q) put(w, b, *q); };
    while (now() < secs && !done) {
      Word w(n, 0);
      if (!start.empty()) { Word s = parseWord(start); for (int i = 0; i < n; i++) w[i] = s[mo.site[i]]; for (auto &b : B) nearest(w, b, 4000, false); }
      else { for (int i : open) setLetter(w, i); for (auto &b : B) put(w, b, b.w[g() % b.w.size()]); }
      State s = eval(w); double T = T0;
      for (int stale = 0; stale < 100 + 30 * (int)open.size() && now() < secs && !done; stale++) {
        std::vector<int> d; for (int i = 0; i < n; i++) if (s.rival[i] != p[i]) d.push_back(i);
        Word o = w; T = std::max(2., T * cool);
        if (!B.empty() && U() < plib) nearest(w, B[g() % B.size()], U() < .1 ? 1 : 2000, true);
        else for (int k = 1 + (int)(g() % 3); k--;) setLetter(w, d.empty() || U() < .2 ? open[g() % open.size()] : std::min(n - 1, std::max(0, d[g() % d.size()] + (int)(g() % 3) - 1)));
        if (w == o) continue;
        State c = eval(w); if (c.v >= s.v || U() < std::exp((c.v - s.v) / T)) { if (c.v > s.v + 1e-9) stale = std::max(-1, stale - 50); s = c; } else w = o;
        if (s.margin < all && s.margin < best) continue;
        std::lock_guard<std::mutex> l(mu); if (s.margin >= all) seen.insert(str(w));
        if (s.margin > best || (s.margin == best && s.v > bestV)) { if (s.margin > best) std::printf("%.0f s: margin %d\n", now(), s.margin), std::fflush(stdout); best = s.margin; bestV = s.v; bestW = w; }
        if (best >= stop) done = true; } } };
  std::vector<std::thread> th; for (unsigned k = 0; k < nt; k++) th.emplace_back(search, k); for (auto &h : th) h.join();
  std::printf("RESULT seed %u margin %d seconds %.0f evaluations %ld words %zu\n%s\n", seed, best, now(), evals.load(), seen.size(), str(bestW).c_str());
  if (!out.empty()) { std::ofstream o(out); for (auto &w : seen) o << w << "\n"; }
}

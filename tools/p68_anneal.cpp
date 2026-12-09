// Puzzle 68 with the central domain contracted to one leaf pair: all 11 hairpins and spacers, exact margin.
//   p68_anneal LIB ENDS SECONDS SEED STOP MINGAP OUT      LIB: hairpin_enum output; ENDS: p68_ends output
// Objective: margin + rt ln P with rt = 20 dcal/mol.  All words with margin >= 10 are written to OUT.
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o p68_anneal p68_anneal.cpp    Author: Pomirleanu Vlad-Andrei
#include "motif.hpp"
#include <atomic>
#include <chrono>
#include <mutex>
#include <thread>
using namespace ft;
int main(int argc, char **argv) {
  if (argc < 8) return 2;
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30); double secs = std::atof(argv[3]), rt = 20; unsigned seed = (unsigned)std::atoi(argv[4]); int stop = std::atoi(argv[5]), ming = std::atoi(argv[6]); ExpTable x(rt);
  const std::string H = "((((....).)))"; std::string t; std::vector<int> at; for (int b = 0; b < 11; b++) { if (b) t += "."; if (b == 6) t += "[]."; at.push_back((int)t.size()); t += H; }
  auto mo = fast::parseMotif(t, true); int n = (int)t.size(), leaf = (int)t.find('['); std::vector<int> blk(n, -1); for (int b = 0; b < 11; b++) for (int q = 0; q < 13; q++) blk[at[b] + q] = b;
  std::vector<Word> L; { std::ifstream f(argv[1]); int g; std::string w; while (f >> g >> w) if (g >= ming) L.push_back(parseWord(w)); }
  std::vector<std::pair<Word, Word>> E; { std::ifstream f(argv[2]); int g; std::string a, b; while (f >> g >> a >> b) E.push_back({parseWord(a), parseWord(b)}); }
  std::printf("library %zu, end pairs %zu, length %d\n", L.size(), E.size(), n); std::fflush(stdout);
  std::mutex mu; int best = -INF; std::string bw; std::set<std::string> good; std::atomic<bool> done{false}; std::atomic<long> ev{0}; auto t0 = std::chrono::steady_clock::now(); auto el = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); };
  std::vector<std::thread> th; for (int q = 0; q < 10; q++) th.emplace_back([&, q] { fast::Folder f(m, rt); std::mt19937 g(seed * 1000 + q); auto U = [&] { return g() / 4294967296.; };
    auto setVar = [&](Word &w, int i) { if (i == leaf || i == leaf + 1) { int c = (int)(g() % 2); w[leaf] = TX[c]; w[leaf + 1] = TY[c]; return; } if (mo.p[i] < 0) { w[i] = U() < .5 ? 0 : g() % 4; return; } int a = std::min(i, mo.p[i]), c = (int)(U() < .7 ? g() % 2 : g() % 6); w[a] = TX[c]; w[mo.p[a]] = TY[c]; };
    auto put = [&](Word &w, int b) { const Word &l = L[g() % L.size()]; for (int k = U() < .3 ? 0 : 1, e = k ? 14 : 15; k < e; k++) { int p = at[b] - 1 + k; if (p >= 0 && p < n && (blk[p] == b || mo.p[p] < 0)) w[p] = l[k]; } };
    auto ends = [&](Word &w) { if (E.empty()) return; auto &e = E[g() % E.size()]; for (int k = 0; k < 14; k++) w[k] = e.first[k], w[n - 14 + k] = e.second[k]; };
    struct S { int mar; double v; std::vector<int> r; }; auto eval = [&](const Word &w) { S s; int e = fast::evalMotif(m, w, mo.p, mo.shape); auto r = f.fold(w, mo.shape); s.mar = r.a == e ? r.b - r.a : r.a - e; s.r = mo.p; if (s.mar <= 0) for (int k = 0; k < 20 && s.r == mo.p; k++) s.r = f.trace(g); s.v = s.mar + rt * (-e / rt - std::log(f.partition(w, mo.shape, x))); ev++; return s; };
    while (el() < secs && !done) { Word w(n); for (int i = 0; i < n; i++) if (mo.p[i] < 0 || mo.p[i] > i) setVar(w, i); for (int i = 0; i < n; i++) if (mo.p[i] < 0 && blk[i] < 0) w[i] = 0; for (int b = 0; b < 11; b++) put(w, b); ends(w); S s = eval(w);
      for (double T = 150; T > 2 && el() < secs && !done; T *= .9997) { Word o = w; double u = U(); std::vector<int> d; for (int i = 0; i < n; i++) if (s.r[i] != mo.p[i]) d.push_back(i); int hot = d.empty() ? (int)(g() % n) : d[g() % d.size()];
        if (u < .15) { int a = (int)(g() % 11), b = (int)(g() % 11); for (int k = 0; k < 13; k++) std::swap(w[at[a] + k], w[at[b] + k]); } else if (u < .25) ends(w); else if (u < .6) put(w, blk[hot] >= 0 ? blk[hot] : (int)(g() % 11)); else for (int k = 1 + (int)(g() % 2); k--;) setVar(w, u < .9 ? d.empty() ? (int)(g() % n) : d[g() % d.size()] : (int)(g() % n));
        if (o == w) continue; S c = eval(w); if (c.v >= s.v || U() < std::exp((c.v - s.v) / T)) s = c; else { w = o; continue; }
        if (s.mar >= 10 || s.mar > best) { std::lock_guard<std::mutex> l(mu); if (s.mar >= 10 && good.size() < 200000) good.insert(str(w)); if (s.mar > best) { best = s.mar; bw = str(w); std::printf("%.0fs margin %d %s\n", el(), best, bw.c_str()); std::fflush(stdout); } if (best >= stop) done = true; } } } });
  for (auto &h : th) h.join(); std::ofstream o(argv[7]); for (auto &s : good) o << s << "\n"; std::printf("best %d, %zu words with margin >= 10, %ld evaluations, %.0fs\n%s\n%s\n", best, good.size(), ev.load(), el(), bw.c_str(), t.c_str());
}

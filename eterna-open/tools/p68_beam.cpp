// Puzzle 68, hairpins placed from the outside to the inside (1, 11, 2, 10, 3, ...); branches not yet placed are leaf pairs.
// Every step tests library words exactly and keeps the BEAM best partial words with margin >= MIN, ranked by margin + rt ln P.
//   p68_beam LIB ENDS BEAM SAMPLES MIN SEED OUT
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o p68_beam p68_beam.cpp    Author: Pomirleanu Vlad-Andrei
#include "motif.hpp"
#include <atomic>
#include <chrono>
#include <mutex>
#include <thread>
using namespace ft;
struct Item { std::vector<std::string> h; std::string sp; double v; int mar; int par; };   // h[b]: word of block b or "" (block 6 = central domain, always leaf); sp: 11 spacers
int main(int argc, char **argv) {
  if (argc < 8) return 2;
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30); size_t B = (size_t)std::atoi(argv[3]); int M = std::atoi(argv[4]), mn = std::atoi(argv[5]); unsigned seed = (unsigned)std::atoi(argv[6]); double rt = 20; ExpTable x(rt);
  const std::string H = "((((....).)))"; std::vector<std::string> L; { std::ifstream f(argv[1]); int g; std::string w; while (f >> g >> w) if (g >= 20 && w[0] == 'A' && w[14] == 'A') L.push_back(w.substr(1, 13)); }
  std::vector<Item> beam; { std::ifstream f(argv[2]); int g; std::string a, b; while (f >> g >> a >> b) { Item i; i.h.assign(12, ""); i.sp = std::string(11, 'A'); i.h[0] = a.substr(0, 13); i.sp[0] = a[13]; i.h[11] = b.substr(1); i.sp[10] = b[0]; beam.push_back(i); } }
  std::printf("library %zu, end pairs %zu\n", L.size(), beam.size()); std::fflush(stdout); auto t0 = std::chrono::steady_clock::now();
  auto build = [&](const Item &i, std::string &w, std::string &t) { w = t = ""; for (int b = 0; b < 12; b++) { if (b) w += i.sp[b - 1], t += "."; if (i.h[b].empty()) w += "CG", t += "[]"; else w += i.h[b], t += H; } };
  int order[9] = {1, 10, 2, 9, 3, 8, 4, 7, 5};
  for (int st = 0; st < 9; st++) { int b = order[st]; std::vector<Item> nxt; std::mutex mu; std::atomic<size_t> job{0}; std::vector<std::thread> th; size_t per = 64, jobs = beam.size() * per; std::atomic<long> ok{0}, all{0}; int each = std::max(1, M / (int)per);
    for (int q = 0; q < 10; q++) th.emplace_back([&] { fast::Folder f(m, rt); for (size_t z; (z = job++) < jobs;) { std::mt19937 g(seed * 7919 + (unsigned)(z * 31 + st * 1000003)); for (int k = 0; k < each; k++) { Item i = beam[z / per]; i.par = (int)(z / per); i.h[b] = L[g() % L.size()]; std::string w, t; build(i, w, t); auto mo = fast::parseMotif(t, true); Word y = parseWord(w);
        int e = fast::evalMotif(m, y, mo.p, mo.shape); auto r = f.fold(y, mo.shape); i.mar = r.a == e ? r.b - r.a : r.a - e; all++; if (i.mar < mn) continue; ok++; i.v = i.mar - e - rt * std::log(f.partition(y, mo.shape, x)); std::lock_guard<std::mutex> l(mu); nxt.push_back(i); } } });
    for (auto &h : th) h.join(); std::sort(nxt.begin(), nxt.end(), [](const Item &a, const Item &c) { return a.v > c.v; }); std::map<int, int> cnt; std::set<std::string> dup; std::vector<Item> keep; size_t lim = std::max<size_t>(3, B / 12);
    for (auto &i : nxt) { std::string w, t; build(i, w, t); if (keep.size() < B && cnt[i.par] < (int)lim && dup.insert(w).second) keep.push_back(i), cnt[i.par]++; } beam = keep;
    std::printf("block %d: %ld of %ld words feasible, beam %zu, best margin %d value %.0f, worst kept %.0f, %.0fs\n", b + 1, ok.load(), all.load(), beam.size(), beam.empty() ? 0 : beam[0].mar, beam.empty() ? 0. : beam[0].v, beam.empty() ? 0. : beam.back().v, std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count()); std::fflush(stdout); if (beam.empty()) return 1; }
  std::ofstream o(argv[7]); for (auto &i : beam) { std::string w, t; build(i, w, t); o << i.mar << " "; for (auto &h : i.h) o << (h.empty() ? "-" : h) << " "; o << i.sp << "\n"; } std::printf("%zu complete assignments\n", beam.size());
}

// Words of a motif with large margin:  motif_max MOTIF SECONDS SEED [OUT MIN]     annealing on margin + rt ln P (rt = 20 dcal/mol)
// OUT collects distinct words with margin >= MIN.
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o motif_max motif_max.cpp    Author: Pomirleanu Vlad-Andrei
#include "motif.hpp"
#include <atomic>
#include <chrono>
#include <mutex>
#include <thread>
using namespace ft;
int main(int argc, char **argv) {
  if (argc < 4) return 2; std::string a = argv[1]; bool root = a[0] == 'R'; auto mo = fast::parseMotif(root ? a.substr(1) : a, root); int n = (int)mo.p.size(), mn = argc > 5 ? std::atoi(argv[5]) : INF; double secs = std::atof(argv[2]), rt = 20; unsigned seed = (unsigned)std::atoi(argv[3]);
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30); ExpTable x(rt); std::mutex mu; int best = -INF; std::string bw, br; std::map<std::string, int> good; std::vector<std::thread> th; auto t0 = std::chrono::steady_clock::now(); auto el = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); }; std::atomic<long> ev{0};
  for (int q = 0; q < 10; q++) th.emplace_back([&, q] { fast::Folder f(m, rt); std::mt19937 g(seed * 1000 + q); auto U = [&] { return g() / 4294967296.; }; auto setv = [&](Word &w, int i) { if (mo.p[i] < 0) w[i] = U() < .4 ? 0 : g() % 4; else { int b = std::min(i, mo.p[i]), c = (int)(U() < .6 ? g() % 2 : g() % 6); w[b] = TX[c]; w[mo.p[b]] = TY[c]; } };
    int mar = 0; auto val = [&](const Word &w) { int e = fast::evalMotif(m, w, mo.p, mo.shape); auto r = f.fold(w, mo.shape); mar = r.a == e ? r.b - r.a : r.a - e; ev++; return mar + (-e - rt * std::log(f.partition(w, mo.shape, x))); };
    while (el() < secs) { Word w(n); for (int i = 0; i < n; i++) if (mo.p[i] < 0 || mo.p[i] > i) setv(w, i); double v = val(w); for (double T = 100; T > 1 && el() < secs; T *= .9995) { Word o = w; for (int c = 1 + (int)(g() % 2); c--;) setv(w, (int)(g() % n)); if (o == w) continue; double y = val(w); if (y >= v || U() < std::exp((y - v) / T)) v = y; else { w = o; continue; }
        if (mar > best || mar >= mn) { std::string rv; if (mar > best && mar <= 0) { auto p = f.trace(g); rv = db(p); } std::lock_guard<std::mutex> l(mu); if (mar > best) best = mar, bw = str(w), br = rv; if (mar >= mn && good.size() < 100000) good[str(w)] = mar; } } } });
  for (auto &h : th) h.join(); std::printf("best margin %d  %s  (%ld evaluations)\n                 %s\n", best, bw.c_str(), ev.load(), a.c_str()); if (argc > 5) { std::ofstream o(argv[4]); for (auto &z : good) o << z.second << " " << z.first << "\n"; std::printf("%zu words with margin >= %d\n", good.size(), mn); }
}

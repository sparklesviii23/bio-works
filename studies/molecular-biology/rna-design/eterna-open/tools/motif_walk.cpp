// Random walk among the words of a motif with margin >= MIN, from a given word:  motif_walk MOTIF WORD MIN SECONDS SEED OUT
// Prints the letters seen at every site (pairs: pair letters) and the largest margin; OUT: distinct words with their margin.
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o motif_walk motif_walk.cpp    Author: Pomirleanu Vlad-Andrei
#include "motif.hpp"
#include <chrono>
#include <mutex>
#include <thread>
using namespace ft;
int main(int argc, char **argv) {
  if (argc < 7) return 2; std::string a = argv[1]; bool root = a[0] == 'R'; auto mo = fast::parseMotif(root ? a.substr(1) : a, root); int n = (int)mo.p.size(), mn = std::atoi(argv[3]); double secs = std::atof(argv[4]); unsigned seed = (unsigned)std::atoi(argv[5]); Word w0 = parseWord(argv[2]);
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30); std::mutex mu; std::map<std::string, int> all; std::vector<std::thread> th; auto t0 = std::chrono::steady_clock::now(); auto el = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); };
  for (int q = 0; q < 10; q++) th.emplace_back([&, q] { fast::Folder f(m); std::mt19937 g(seed * 1000 + q); auto mar = [&](const Word &w) { int e = fast::evalMotif(m, w, mo.p, mo.shape); auto r = f.fold(w, mo.shape); return r.a == e ? r.b - r.a : r.a - e; }; Word w = w0; std::map<std::string, int> loc; int cnt = 0; loc[str(w)] = mar(w);
    while (el() < secs) { Word o = w; int c = 1 + (int)(g() % 3); while (c--) { int i = (int)(g() % n); if (mo.p[i] < 0) w[i] = g() % 4; else { int b = std::min(i, mo.p[i]), k = (int)(g() % 6); w[b] = TX[k]; w[mo.p[b]] = TY[k]; } } if (o == w) continue; int v = mar(w); if (v < mn) { w = o; continue; } if (loc.size() < 60000) loc[str(w)] = v; if (++cnt % 4000 == 0) { std::lock_guard<std::mutex> l(mu); auto it = all.begin(); if (!all.empty()) { std::advance(it, (long)(g() % all.size())); w = parseWord(it->first); } } if (cnt % 500 == 0) { std::lock_guard<std::mutex> l(mu); all.insert(loc.begin(), loc.end()); loc.clear(); } }
    std::lock_guard<std::mutex> l(mu); all.insert(loc.begin(), loc.end()); });
  for (auto &h : th) h.join(); int best = -INF; std::string bw; std::vector<std::map<std::string, long>> L(n); std::ofstream o(argv[6]); for (auto &x : all) { if (x.second > best) best = x.second, bw = x.first; o << x.second << " " << x.first << "\n"; for (int i = 0; i < n; i++) if (mo.p[i] < 0) L[i][x.first.substr(i, 1)]++; else if (mo.p[i] > i) L[i][x.first.substr(i, 1) + x.first.substr(mo.p[i], 1)]++; }
  std::printf("%zu words, best margin %d  %s\n", all.size(), best, bw.c_str()); for (int i = 0; i < n; i++) if (!L[i].empty()) { std::printf("%2d %c ", i, a[(size_t)i + root]); for (auto &x : L[i]) std::printf(" %s:%.2f", x.first.c_str(), (double)x.second / (double)all.size()); std::puts(""); }
}

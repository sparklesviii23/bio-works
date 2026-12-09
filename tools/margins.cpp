// Exact margins (best rival minus target, interior loops <= 30) of many words:  margins TARGET < WORDS     prints MARGIN WORD, best first
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o margins margins.cpp       Author: Pomirleanu Vlad-Andrei
#include "fast.hpp"
#include <atomic>
#include <iostream>
#include <thread>
using namespace ft;
int main(int, char **argv) {
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30); auto t = parseSS(argv[1]); std::vector<std::string> W; std::string s; while (std::cin >> s) W.push_back(s);
  std::vector<std::pair<int, std::string>> R(W.size()); std::atomic<size_t> nx{0}; std::vector<std::thread> th;
  for (int q = 0; q < 10; q++) th.emplace_back([&] { fast::Folder f(m); fast::Shape sh((int)t.size()); for (size_t k; (k = nx++) < W.size();) { Word w = parseWord(W[k]); int v = -INF; if (compat(w, t)) { int e = evalSS(m, w, t); auto r = f.fold(w, sh); v = r.a == e ? r.b - r.a : r.a - e; } R[k] = {v, W[k]}; } });
  for (auto &h : th) h.join(); std::stable_sort(R.begin(), R.end(), [](auto &a, auto &b) { return a.first > b.first; }); for (auto &r : R) std::printf("%d %s\n", r.first, r.second.c_str());
}

// All words for a small exterior hairpin with one unpaired neighbour on each side (puzzle 68: .((((....).))). ), exhaustive.
//   hairpin_enum TARGET MINGAP OUT       prints every word whose unique MFE is TARGET with gap >= MINGAP
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o hairpin_enum hairpin_enum.cpp
// Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include <atomic>
#include <mutex>
#include <thread>
using namespace ft;
int main(int argc, char **argv) {
  auto t = parseSS(argv[1]); int ming = std::atoi(argv[2]); int n = (int)t.size();
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30);
  std::vector<int> v; long N = 1; for (int i = 0; i < n; i++) if (t[i] < 0) v.push_back(i), N *= 4; else if (t[i] > i) v.push_back(i), N *= 6;
  std::atomic<long> next{0}; std::mutex mu; std::vector<std::pair<int, std::string>> out; std::map<int, long> hist;
  auto job = [&] { std::vector<std::pair<int, std::string>> o; std::map<int, long> h; const long B = 4096;
    for (long s; (s = next.fetch_add(B)) < N;) for (long c = s; c < std::min(N, s + B); c++) {
      Word w(n); long q = c; for (int i : v) if (t[i] < 0) w[i] = q % 4, q /= 4; else { w[i] = TX[q % 6]; w[t[i]] = TY[q % 6]; q /= 6; }
      int e = evalSS(m, w, t); if (e >= 0) continue;      // the open word has energy 0
      auto r = Fold<BestTwo>(m, w, BestTwo()).total(); if (r.a != e || r.b == e) continue;
      h[r.b - r.a]++; if (r.b - r.a >= ming) o.push_back({r.b - r.a, str(w)}); }
    std::lock_guard<std::mutex> l(mu); out.insert(out.end(), o.begin(), o.end()); for (auto &x : h) hist[x.first] += x.second; };
  std::vector<std::thread> th; for (int k = 0; k < 10; k++) th.emplace_back(job); for (auto &h : th) h.join();
  std::sort(out.rbegin(), out.rend()); std::ofstream f(argv[3]); for (auto &x : out) f << x.first << " " << x.second << "\n";
  std::printf("words %ld\n", N); for (auto &x : hist) std::printf("gap %d: %ld\n", x.first, x.second);
}

// Are joint bounds needed?  The same prover on the same motifs with different limits for the number of letter combinations that are maximized jointly.
//   joint_ablation SECONDS < MOTIFS        limits: 1 (every loop term alone, apart from terms that read the same letters), 400, 20000 (default of the method)
// Prints, for each limit, how many motifs are refuted within the time limit, and leaves, rivals and times on the motifs that all limits refute.
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o joint_ablation joint_ablation.cpp      Author: Pomirleanu Vlad-Andrei
#include "../methods/include/prover.hpp"
#include <atomic>
#include <iostream>
#include <thread>
using namespace ft;
int main(int, char **argv) {
  double lim = std::atof(argv[1]); std::vector<std::string> M; std::string s; while (std::cin >> s) M.push_back(s); Params P("../methods/include/rna_turner2004.par"); Model m(P, 2, 30); const long J[3] = {1, 400, 20000}; struct R { prover::Status st; long leaves; int rivals; double sec; }; std::vector<std::array<R, 3>> r(M.size());
  std::atomic<size_t> nx{0}; std::vector<std::thread> th; for (int q = 0; q < 10; q++) th.emplace_back([&] { for (size_t z; (z = nx++) < 3 * M.size();) { prover::Prover p(m, M[z / 3], (unsigned)std::hash<std::string>()(M[z / 3]), lim, J[z % 3]); auto st = p.run(0); r[z / 3][z % 3] = {st, p.leaves, p.used, p.elapsed()}; } }); for (auto &h : th) h.join();
  std::printf("motif\t%s\n", "status_leaves_rivals_seconds for limits 1, 400, 20000"); for (size_t z = 0; z < M.size(); z++) { std::printf("%s", M[z].c_str()); for (int k = 0; k < 3; k++) std::printf("\t%d\t%ld\t%d\t%.3f", (int)r[z][k].st, r[z][k].leaves, r[z][k].rivals, r[z][k].sec); std::puts(""); }
  auto med = [](std::vector<double> v) { std::sort(v.begin(), v.end()); return v.empty() ? 0. : v[v.size() / 2]; };
  for (int k = 0; k < 3; k++) { size_t ok = 0, one = 0; std::vector<double> l, t; double sum = 0, mx = 0, tot = 0; for (auto &x : r) { ok += x[k].st == prover::REFUTED; one += x[k].st == prover::REFUTED && x[k].leaves == 1; tot += x[k].sec; if (x[0].st == prover::REFUTED && x[1].st == prover::REFUTED && x[2].st == prover::REFUTED) l.push_back((double)x[k].leaves), t.push_back(x[k].sec), sum += (double)x[k].leaves, mx = std::max(mx, (double)x[k].leaves); }
    std::fprintf(stderr, "joint limit %5ld: %zu of %zu refuted within %.0f s (%zu with one leaf); on the %zu motifs refuted with every limit: leaves median %.0f, max %.0f, sum %.0f; CPU time for all motifs %.0f s\n", J[k], ok, M.size(), lim, one, l.size(), med(l), mx, sum, tot); }
}

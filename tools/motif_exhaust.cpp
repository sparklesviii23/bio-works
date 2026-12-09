// Complete proof that a small motif has no design: every word of the motif gets a rival motif with energy <= the motif.
//   motif_exhaust MOTIF OUT          MOTIF as printed by motif_scan ('R' in front: contains the exterior loop)
// OUT: motif, number of words, and the rivals ('[' ']' = leaf pair).  The rivals obey the limit of 30 sites in interior loops.
// Prints DESIGN and a word if some word has no rival.
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o motif_exhaust motif_exhaust.cpp   Author: Pomirleanu Vlad-Andrei
#include "motif.hpp"
#include <atomic>
#include <mutex>
#include <thread>
using namespace ft;
static std::string txt(const std::vector<int> &p, const fast::Shape &s) { std::string t; for (int i = 0; i < (int)p.size(); i++) t += s.leaf[i] == 1 ? '[' : s.leaf[i] ? ']' : p[i] < 0 ? '.' : p[i] > i ? '(' : ')'; return t; }
int main(int argc, char **argv) {
  if (argc < 3) return 2; std::string a = argv[1]; bool root = a[0] == 'R'; auto mo = fast::parseMotif(root ? a.substr(1) : a, root); int N = (int)mo.p.size();
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30);
  std::vector<int> var; long W = 1; for (int i = 0; i < N; i++) if (mo.p[i] < 0) var.push_back(i), W *= 4; else if (mo.p[i] > i) var.push_back(i), W *= 6;
  std::mutex mu; std::vector<std::vector<int>> R; std::vector<std::atomic<long>> hit(4096); std::atomic<long> nx{0}; std::atomic<bool> found{false}; std::string design; std::atomic<int> worst{-INF}; std::vector<std::thread> th;
  auto compatM = [&](const Word &w, const std::vector<int> &r) { for (int i = 0; i < N; i++) if (r[i] > i && TYPE[w[i]][w[r[i]]] < 0) return false; return true; };
  for (int q = 0; q < 10; q++) th.emplace_back([&, q] { fast::Folder f(m); std::mt19937 g(q + 1); std::vector<std::vector<int>> L; const long B = 2048;
    for (long s; (s = nx.fetch_add(B)) < W && !found;) { { std::lock_guard<std::mutex> l(mu); L = R; } for (long c = s; c < std::min(W, s + B) && !found; c++) { Word w(N); long x = c; for (int i : var) if (mo.p[i] < 0) w[i] = x % 4, x /= 4; else { w[i] = TX[x % 6]; w[mo.p[i]] = TY[x % 6]; x /= 6; }
      int e = fast::evalMotif(m, w, mo.p, mo.shape); bool ok = false; for (size_t k = 0; k < L.size() && !ok; k++) if (compatM(w, L[k]) && fast::evalMotif(m, w, L[k], mo.shape) <= e) ok = true, hit[k]++;
      if (ok) continue; auto r = f.fold(w, mo.shape); if (r.a == e && r.b > e) { std::lock_guard<std::mutex> l(mu); found = true; design = str(w) + " margin " + std::to_string(r.b - e); break; }
      std::vector<int> p = mo.p; for (int k = 0; k < 200 && p == mo.p; k++) p = f.trace(g); if (p == mo.p) { std::fprintf(stderr, "no rival traced\n"); std::exit(3); }
      std::lock_guard<std::mutex> l(mu); if (std::find(R.begin(), R.end(), p) == R.end()) R.push_back(p); L = R; } } });
  for (auto &h : th) h.join();
  if (found) { std::printf("DESIGN %s\n", design.c_str()); return 1; }
  std::ofstream o(argv[2]); o << "MOTIF " << a << "\nWORDS " << W << "\nRIVALS " << R.size() << "\n"; for (auto &r : R) o << txt(r, mo.shape) << "\n"; std::printf("no design: %ld words, %zu rivals\n", W, R.size()); (void)worst;
}

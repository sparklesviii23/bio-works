// Puzzle 68: exact margins of all pairs (first hairpin + spacer, spacer + last hairpin) around 10 branches contracted to leaf pairs.
//   p68_ends H1 H11 EMAX KEEP    uses words with energy <= EMAX; writes the pairs with margin >= KEEP
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o p68_ends p68_ends.cpp    Author: Pomirleanu Vlad-Andrei
#include "fast.hpp"
#include <atomic>
#include <mutex>
#include <thread>
using namespace ft;
int main(int, char **v) {
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30); int emax = std::atoi(v[3]), keep = std::atoi(v[4]);
  auto rd = [&](const char *f, const char *t) { std::vector<std::pair<int, std::string>> r; std::ifstream in(f); int g; std::string w; auto p = parseSS(t); while (in >> g >> w) { int e = evalSS(m, parseWord(w), p); if (e <= emax) r.push_back({e, w}); } std::sort(r.begin(), r.end()); return r; };
  auto A = rd(v[1], "((((....).)))."), B = rd(v[2], ".((((....).)))"); std::printf("first %zu, last %zu\n", A.size(), B.size()); std::fflush(stdout);
  std::string mid; std::vector<int> lf; for (int k = 0; k < 10; k++) { lf.push_back(14 + (int)mid.size()); mid += k < 9 ? "CGA" : "CG"; }
  std::atomic<size_t> nx{0}; std::mutex mu; std::map<int, long> h; std::vector<std::tuple<int, std::string, std::string>> out; std::vector<std::thread> th;
  for (int q = 0; q < 10; q++) th.emplace_back([&] { fast::Folder f(m); std::map<int, long> hh; std::vector<std::tuple<int, std::string, std::string>> o; int n = 28 + (int)mid.size(); fast::Shape s(n); for (int z : lf) s.leaf[z] = 1, s.leaf[z + 1] = 2; s.fix();
    for (size_t a; (a = nx++) < A.size();) for (auto &b : B) { Word w = parseWord(A[a].second + mid + b.second); int e = A[a].first + b.first; for (int z : lf) e += m.ext(w, z, z + 1);
      auto r = f.fold(w, s); int g = r.a == e ? r.b - r.a : r.a - e; hh[g >= 0 ? g / 10 : -1]++; if (g >= keep) o.push_back({g, A[a].second, b.second}); }
    std::lock_guard<std::mutex> l(mu); for (auto &x : hh) h[x.first] += x.second; out.insert(out.end(), o.begin(), o.end()); });
  for (auto &t : th) t.join(); for (auto &x : h) std::printf("margin %d: %ld\n", x.first * 10, x.second); std::sort(out.rbegin(), out.rend()); std::ofstream f("../results/p68_ends.txt"); for (auto &o : out) f << std::get<0>(o) << " " << std::get<1>(o) << " " << std::get<2>(o) << "\n";
}

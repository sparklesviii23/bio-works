// All words of length N: which pairs {T1, T2} are the strict two best structures of some word? (Full Turner 2004, -d2)
//   pair_scan N [SHOW]
// Prints the numbers of designable targets, of incompatible pairs of designable targets, and of pairs that no word realises, and the pairs whose
// members have the largest individual gaps.  "split" marks pairs T1 = A B, T2 = A' B' with A != A', B != B' on the same intervals (exchange argument).
// Build:  c++ -O3 -std=c++17 -pthread -o pair_scan pair_scan.cpp        Author: Pomirleanu Vlad-Andrei
#include "../../turner-designability/tools/full_turner.hpp"
#include <mutex>
#include <thread>
#include <unordered_map>
using namespace ft;
int main(int argc, char **argv) {
  std::string s = argv[0]; auto sl = s.rfind('/'); Params P((sl == std::string::npos ? "." : s.substr(0, sl)) + "/../../turner-designability/data/vienna/rna_turner2004.par"); Model m(P);
  int n = std::atoi(argv[1]), show = argc > 2 ? std::atoi(argv[2]) : 15; std::vector<std::vector<int>> T; std::vector<int> p(n, -1);
  auto rec = [&](auto &&self, int i) -> void { while (i < n && p[i] >= 0) i++; if (i >= n) { T.push_back(p); return; } p[i] = i; self(self, i + 1); p[i] = -1; int lim = n; for (int a = 0; a < i; a++) if (p[a] > i) lim = std::min(lim, p[a]);
    for (int j = i + 4; j < lim; j++) if (p[j] < 0) { p[i] = j; p[j] = i; self(self, i + 1); p[i] = p[j] = -1; } };
  rec(rec, 0); for (auto &t : T) for (int i = 0; i < n; i++) if (t[i] == i) t[i] = -1;
  int K = (int)T.size(); std::vector<std::vector<std::pair<int, int>>> A(K); for (int k = 0; k < K; k++) for (int i = 0; i < n; i++) if (T[k][i] > i) A[k].push_back({i, T[k][i]});
  std::vector<int> gap(K, 0); std::vector<uint64_t> word(K, 0); std::unordered_map<long, int> hit; std::mutex mu; int NT = 10; std::vector<std::thread> th; uint64_t W = 1ull << (2 * n);
  for (int t = 0; t < NT; t++) th.emplace_back([&, t] {
    std::vector<int> g(K, 0); std::vector<uint64_t> gw(K, 0); std::unordered_map<long, int> h; Word w(n);
    for (uint64_t c = (uint64_t)t; c < W; c += (uint64_t)NT) { for (int i = 0; i < n; i++) w[i] = (c >> (2 * i)) & 3; int e[3] = {INF, INF, INF}, id[3] = {-1, -1, -1};
      for (int k = 0; k < K; k++) { bool ok = true; for (auto &a : A[k]) if (TYPE[w[a.first]][w[a.second]] < 0) { ok = false; break; } if (!ok) continue; int x = evalSS(m, w, T[k]), y = k; for (int q = 0; q < 3; q++) if (x < e[q]) { std::swap(x, e[q]); std::swap(y, id[q]); } }
      if (id[1] < 0) { g[id[0]] = INF; continue; } if (e[1] - e[0] > g[id[0]]) { g[id[0]] = e[1] - e[0]; gw[id[0]] = c; }
      if (e[2] > e[1]) { long a = std::min(id[0], id[1]), b = std::max(id[0], id[1]); int &v = h[a * K + b]; v = std::max(v, e[2] >= INF ? INF : e[2] - e[1]); } }
    std::lock_guard<std::mutex> l(mu); for (int k = 0; k < K; k++) if (g[k] > gap[k] || (g[k] == gap[k] && gw[k] < word[k])) { gap[k] = g[k]; word[k] = gw[k]; } for (auto &x : h) { int &v = hit[x.first]; v = std::max(v, x.second); } });
  for (auto &x : th) x.join();
  auto conf = [&](int a, int b) { for (auto &p : A[a]) for (auto &q : A[b]) if (p != q && (p.first == q.first || p.first == q.second || p.second == q.first || p.second == q.second || (p.first < q.first && q.first < p.second && p.second < q.second) || (q.first < p.first && p.first < q.second && q.second < p.second))) return true; return false; };
  auto split = [&](int a, int b) { for (int c = 1; c < n; c++) { bool ok = true; for (int x : {a, b}) for (auto &p : A[x]) if (p.first < c && p.second >= c) ok = false; if (!ok) continue; bool l = false, r = false; for (int i = 0; i < n; i++) if (T[a][i] != T[b][i]) (i < c ? l : r) = true; if (l && r) return true; } return false; };
  int des = 0; for (int k = 0; k < K; k++) des += gap[k] > 0; long inc = 0, no = 0, sp = 0; std::vector<std::tuple<int, int, int, bool>> L;
  for (int a = 0; a < K; a++) if (gap[a] > 0) for (int b = a + 1; b < K; b++) if (gap[b] > 0 && conf(a, b)) { inc++; if (!hit.count((long)a * K + b)) { no++; bool q = split(a, b); sp += q; L.push_back({std::min(gap[a], gap[b]), a, b, q}); } }
  std::printf("n %d: %d structures, %d designable; %ld incompatible pairs of designable targets, %ld realised by no word, %ld of these split\n", n, K, des, inc, no, sp);
  std::sort(L.rbegin(), L.rend()); int c = 0; for (auto &x : L) { if (c++ >= show) break; int a = std::get<1>(x), b = std::get<2>(x); auto wd = [&](int k) { std::string s; for (int i = 0; i < n; i++) s += LET[(word[k] >> (2 * i)) & 3]; return s; };
    std::printf("  %s %s  gaps %d %d  words %s %s%s\n", db(T[a]).c_str(), db(T[b]).c_str(), gap[a], gap[b], wd(a).c_str(), wd(b).c_str(), std::get<3>(x) ? "  split" : ""); }
}

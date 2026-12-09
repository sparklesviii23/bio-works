// Exhaustive classification for strict Watson-Crick maximum-pair designability with crossing arcs.
//
//   crossing_scan N THETA CLASS      CLASS: all (unrestricted matchings), page2 (two-page matchings), htype (noncrossing or H-type), nc (noncrossing)
//
// For every word of length N the maximum number of pairs of a legal matching in the class is computed; the matching is recorded if it is the only
// one of maximum size.  Output: all designable matchings as strings (letters a, b, ... for pairs, '.' for unpaired sites) with one word each.
// Build:  c++ -O3 -std=c++17 -o crossing_scan crossing_scan.cpp        Author: Pomirleanu Vlad-Andrei
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <map>
#include <string>
#include <vector>
using Arcs = std::vector<std::pair<int, int>>;
static bool cross(const std::pair<int, int> &p, const std::pair<int, int> &q) { return (p.first < q.first && q.first < p.second && p.second < q.second) || (q.first < p.first && p.first < q.second && q.second < p.second); }
static bool bip(const Arcs &a) {  // crossing graph is bipartite
  int k = (int)a.size(); std::vector<int> c(k, -1);
  for (int s = 0; s < k; s++) if (c[s] < 0) { std::vector<int> st{s}; c[s] = 0; while (!st.empty()) { int x = st.back(); st.pop_back(); for (int y = 0; y < k; y++) if (cross(a[x], a[y])) { if (c[y] < 0) { c[y] = 1 - c[x]; st.push_back(y); } else if (c[y] == c[x]) return false; } } }
  return true;
}
static int crossings(const Arcs &a) { int r = 0; for (size_t i = 0; i < a.size(); i++) for (size_t j = 0; j < i; j++) r += cross(a[i], a[j]); return r; }
static bool htype(const Arcs &a) {  // two nonempty families of nested arcs, every arc of one crosses every arc of the other
  int k = (int)a.size(); if (k < 2) return false; Arcs A, B; for (auto &p : a) (p == a[0] || !cross(p, a[0]) ? A : B).push_back(p);
  if (B.empty()) return false; for (auto &p : A) for (auto &q : B) if (!cross(p, q)) return false;
  auto nested = [](const Arcs &x) { for (size_t i = 0; i < x.size(); i++) for (size_t j = 0; j < i; j++) { auto p = x[i], q = x[j]; if (p.first > q.first) std::swap(p, q); if (!(q.second < p.second)) return false; } return true; };
  return nested(A) && nested(B);
}
int main(int argc, char **argv) {
  int n = std::atoi(argv[1]), th = std::atoi(argv[2]); std::string cls = argv[3]; std::vector<Arcs> M; Arcs cur; std::vector<char> used(n, 0);
  auto rec = [&](auto &&self, int i) -> void { while (i < n && used[i]) i++; if (i == n) { int x = crossings(cur); bool ok = cls == "all" || x == 0 || (cls == "page2" && bip(cur)) || (cls == "htype" && htype(cur)); if (ok) M.push_back(cur); return; }
    used[i] = 1; self(self, i + 1); for (int j = i + th + 1; j < n; j++) if (!used[j]) { used[j] = 1; cur.push_back({i, j}); self(self, i + 1); cur.pop_back(); used[j] = 0; } used[i] = 0; };
  rec(rec, 0); std::stable_sort(M.begin(), M.end(), [](const Arcs &a, const Arcs &b) { return a.size() > b.size(); });
  std::vector<std::string> best(M.size()); std::vector<long> cnt(M.size(), 0); uint64_t W = 1ull << (2 * n);
  // letters A C G U = 0 1 2 3; complementary letters add to 3; by symmetry the first letter is A
  for (uint64_t w = 0; w < W; w += 4) { int size = -1, who = -1; bool tie = false;
    for (size_t k = 0; k < M.size(); k++) { if (size >= 0 && (int)M[k].size() < size) break; bool ok = true; for (auto &p : M[k]) if ((((w >> (2 * p.first)) ^ (w >> (2 * p.second))) & 3) != 3) { ok = false; break; } if (!ok) continue; if (size < 0) { size = (int)M[k].size(); who = (int)k; } else { tie = true; break; } }
    if (!tie) { cnt[who]++; if (best[who].empty()) for (int i = 0; i < n; i++) best[who] += "ACGU"[(w >> (2 * i)) & 3]; } }
  int tot = 0; std::map<std::vector<int>, int> sum;
  for (size_t k = 0; k < M.size(); k++) if (cnt[k]) { tot++; std::string s(n, '.'); char c = 'a'; for (auto &p : M[k]) { s[p.first] = c; s[p.second] = (char)(c - 32); c++; } int kind = crossings(M[k]) == 0 ? 0 : htype(M[k]) ? 1 : 2; sum[{kind, (int)M[k].size(), n - 2 * (int)M[k].size()}]++;
      std::printf("%s %s words %ld %s\n", s.c_str(), best[k].c_str(), 4 * cnt[k], kind == 0 ? "noncrossing" : kind == 1 ? "H-type" : "other"); }
  int all[3] = {0, 0, 0}; for (auto &m : M) all[crossings(m) == 0 ? 0 : htype(m) ? 1 : 2]++;
  std::printf("# n %d theta %d class %s: %zu matchings (%d noncrossing, %d H-type, %d other), %d designable\n", n, th, cls.c_str(), M.size(), all[0], all[1], all[2], tot);
  for (auto &x : sum) std::printf("#   %s, %d pairs, %d unpaired: %d\n", x.first[0] == 0 ? "noncrossing" : x.first[0] == 1 ? "H-type" : "other", x.first[1], x.first[2], x.second);
}

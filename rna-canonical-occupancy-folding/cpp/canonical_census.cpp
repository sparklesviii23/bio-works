// Census of canonical targets: which are designable with unpaired letters A and pairs C-G / G-C only?
//   canonical_census selftest              dynamic program against enumeration
//   canonical_census census THETA MAXN MAXDEG   all canonical targets with loop degrees <= MAXDEG (the closing pair included)
#include "canonical.hpp"
#include <map>
#include <random>
using namespace can;
static void structures(int n, int th, const std::function<void(const std::string &)> &f) {  // all canonical targets
  // grammar of strings with stacks >= 2
  std::map<std::pair<int, int>, std::vector<std::string>> memo;  // (length, kind) kind 0: N, 1: Ns, 2: K (content of pair incl.)
  std::function<const std::vector<std::string> &(int, int)> g = [&](int d, int k) -> const std::vector<std::string> & {
    auto it = memo.find({d, k}); if (it != memo.end()) return it->second;
    std::vector<std::string> r;
    if (k == 2) { if (d >= 2 && d - 1 > th) { for (auto &s : g(d - 2, 1)) r.push_back("(" + s + ")"); if (d >= 4) for (auto &s : g(d - 2, 2)) r.push_back("(" + s + ")"); } }
    else if (d == 0) r.push_back("");
    else {
      for (auto &s : g(d - 1, 0)) r.push_back("." + s);
      for (int b = 4; b <= d; b++) { if (b == d && k == 1) continue; if (b - 1 <= th) continue;
        for (auto &s : g(b - 2, 2)) for (auto &t : g(d - b, 0)) r.push_back("(" + s + ")" + t); }
    }
    return memo[{d, k}] = r;
  };
  for (auto &s : g(n, 0)) f(s);
}
static int degree(const std::string &t) { std::vector<int> k{0}; int m = 0; for (char c : t) if (c == '(') { k.back()++; k.push_back(1); } else if (c == ')') { m = std::max(m, k.back()); k.pop_back(); } return std::max(m, k[0]); }
int main(int argc, char **argv) {
  std::string mode = argc > 1 ? argv[1] : "";
  if (mode == "selftest") {
    std::mt19937 r(3); long bad = 0, words = 0;
    for (int th = 0; th <= 3; th++) for (int n = 6; n <= 14; n++) {
      std::vector<std::string> all; structures(n, th, [&](const std::string &s) { all.push_back(s); });
      for (auto &s : all) if (!canonical(table(s))) { bad++; }
      for (int t = 0; t < 60; t++) for (int rule = 0; rule < 3; rule++) { std::vector<int> w(n); for (auto &c : w) c = r() % 4; words++;
        int best = -1, cnt = 0; for (auto &s : all) { auto p = table(s); int e = 0; bool ok = true; for (int i = 0; i < n && ok; i++) if (p[i] > i) { int q = wt(rule, w[i], w[p[i]]); if (!q) ok = false; e += q; } if (!ok) continue; if (e > best) best = e, cnt = 1; else if (e == best) cnt++; }
        Opt o = Solver().solve(w, rule, th); if (o.s != best || o.c != std::min(2, cnt)) bad++; }
    }
    std::printf("canonical folding: %ld words (n = 6..14, theta = 0..3, three pair rules), %ld mismatches with enumeration\n", words, bad); return bad != 0;
  }
  if (argc < 5) return 2;
  int th = std::atoi(argv[2]), N = std::atoi(argv[3]), D = std::atoi(argv[4]);
  for (int n = 4 + th; n <= N; n++) {
    long tot = 0, ok = 0; std::map<int, std::pair<long, long>> by; std::vector<std::string> fail;
    structures(n, th, [&](const std::string &t) {
      auto p = table(t); int d = degree(t); if (d > D) return; std::vector<int> op; for (int i = 0; i < n; i++) if (p[i] > i) op.push_back(i);
      if (op.empty()) return; tot++; by[d].first++;
      std::vector<int> w(n, 0); bool f = false; Solver S;
      for (long m = 0; m < (1L << (op.size() - 1)) && !f; m++) { for (size_t k = 0; k < op.size(); k++) { int c = m >> k & 1 ? 2 : 1; w[op[k]] = c; w[p[op[k]]] = 3 - c; } Opt o = S.solve(w, 0, th); f = o.s == (int)op.size() && o.c == 1; }
      if (f) ok++, by[d].second++; else fail.push_back(t);
    });
    std::printf("theta=%d n=%d: %ld canonical targets with loop degree <= %d, %ld designed with letters A, C, G;", th, n, tot, D, ok);
    for (auto &x : by) std::printf(" deg %d: %ld/%ld", x.first, x.second.second, x.second.first);
    std::puts(""); for (size_t k = 0; k < fail.size() && k < 6; k++) std::printf("   not found: %s\n", fail[k].c_str()); std::fflush(stdout);
  }
}

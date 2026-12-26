// Exhaustive enumeration of all designs of a small target in a given model.
// Blocks of unpaired sites are constant when theta=0 (proved), and are
// enumerated letter by letter otherwise unless --const is given.
#include "rna.hpp"
#include <map>
#include <set>
static const char L[] = "ACGU";
int main(int argc, char** argv) {
  if (argc < 4) { printf("window kind theta target [const] [maxprint]\n"); return 1; }
  Model m = make_model(argv[1], atoi(argv[2]));
  std::string t = argv[3];
  bool cst = argc > 4 && atoi(argv[4]);
  int maxp = argc > 5 ? atoi(argv[5]) : 60;
  int n = t.size();
  auto p = partners(t);
  // variables
  std::vector<std::vector<int>> dots; std::vector<std::pair<int,int>> arcs;
  for (int i = 0; i < n; i++) {
    if (p[i] > i) arcs.push_back({i, p[i]});
    if (p[i] < 0) { if (cst && i && p[i-1] < 0) dots.back().push_back(i); else dots.push_back({i}); }
  }
  std::vector<std::pair<int,int>> lp;
  for (int a = 0; a < 4; a++) for (int b = 0; b < 4; b++) if (m.w[a][b]) lp.push_back({a, b});
  std::vector<int> w(n, 0);
  Solver s;
  long cnt = 0, tot = 0; std::vector<std::string> out;
  // depth first with pruning on learned rivals
  std::vector<std::vector<std::pair<int,int>>> rivals; // new arcs
  std::vector<int> rscore;
  std::map<std::string, int> seen;
  int A = arcs.size(), D = dots.size();
  std::vector<int> set(n, 0);
  auto killed = [&]() {
    int ts = 0; for (auto& a : arcs) if (set[a.first]) ts += m.w[w[a.first]][w[a.second]];
    for (size_t r = rivals.size(); r-- > 0;) {
      bool ok = true; int sc = 0;
      for (auto& a : rivals[r]) {
        if (!set[a.first] || !set[a.second]) { ok = false; break; }
        int q = m.w[w[a.first]][w[a.second]]; if (!q) { ok = false; break; } sc += q;
      }
      if (!ok) continue;
      // compare on full assignment only for weighted; conservative here
      int base = 0; bool full = true;
      for (auto& a : arcs) { if (!set[a.first]) { full = false; } else base += m.w[w[a.first]][w[a.second]]; }
      if (full ? sc >= base : (m.w[0][3] == 1 && (int)rivals[r].size() >= A)) return true;
    }
    return false;
  };
  auto rec = [&](auto&& self, int k) -> void {
    if (k == A + D) {
      tot++;
      if (killed()) return;
      if (s.run(m, w.data(), p)) {
        cnt++; std::string x; for (int c : w) x += L[c]; out.push_back(x);
      } else {
        std::string r = s.trace();
        if (seen.emplace(r, 1).second) {
          auto q = partners(r); std::vector<std::pair<int,int>> a;
          for (int i = 0; i < n; i++) if (q[i] > i) a.push_back({i, q[i]});
          rivals.push_back(a);
        }
      }
      return;
    }
    if (k < A) {
      for (auto& x : lp) {
        w[arcs[k].first] = x.first; w[arcs[k].second] = x.second; set[arcs[k].first] = set[arcs[k].second] = 1;
        if (!killed()) self(self, k + 1);
        set[arcs[k].first] = set[arcs[k].second] = 0;
      }
    } else {
      for (int c = 0; c < 4; c++) {
        for (int i : dots[k - A]) w[i] = c, set[i] = 1;
        if (!killed()) self(self, k + 1);
        for (int i : dots[k - A]) set[i] = 0;
      }
    }
  };
  rec(rec, 0);
  printf("%s  target %s  n=%d  designs=%ld  rivals learned=%zu\n", m.name.c_str(), t.c_str(), n, cnt, rivals.size());
  for (int i = 0; i < (int)out.size() && i < maxp; i++) printf("  %s\n", out[i].c_str());
}

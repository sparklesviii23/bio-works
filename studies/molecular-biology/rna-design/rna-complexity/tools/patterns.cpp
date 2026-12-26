// All letter patterns of selected arcs over all designs of a target (CEGAR enumeration).
#include "cegar.hpp"
int main(int argc, char** argv) {
  Model m = make_model(argv[1], atoi(argv[2])); std::string cad = getenv("CADICAL"); Cegar C(m, argv[3], cad);
  std::vector<std::pair<int,int>> arcs; for (int i = 0; i < C.n; i++) if (C.p[i] > i) arcs.push_back({i, C.p[i]});
  std::vector<int> sel; for (int i = 4; i < argc; i++) sel.push_back(atoi(argv[i])); if (sel.empty()) for (int i = 0; i < (int)arcs.size(); i++) sel.push_back(i);
  // clusters of consecutive unpaired sites carry one letter
  for (int i = 0; i + 1 < C.n; i++) if (C.t[i] == '.' && C.t[i+1] == '.') { C.add({C.hi(i), -C.hi(i+1)}); C.add({-C.hi(i), C.hi(i+1)}); C.add({C.lo(i), -C.lo(i+1)}); C.add({-C.lo(i), C.lo(i+1)}); }
  // symmetry: first selected arc opens with A or C
  std::vector<std::string> out; const char* Lt = "ACGUx";
  while (C.run()) { std::string s; std::vector<int> c; for (int k : sel) { int i = arcs[k].first; s += Lt[C.w[i]]; c.push_back(C.L(i, C.w[i], 0)); c.push_back(C.L(i, C.w[i], 1)); int j = arcs[k].second; c.push_back(C.L(j, C.w[j], 0)); c.push_back(C.L(j, C.w[j], 1)); }
    std::string full; for (int x : C.w) full += Lt[x]; out.push_back(s + "  " + full); C.add(c); if (out.size() > 400) break; }
  std::sort(out.begin(), out.end());
  printf("%s %s n=%d: %zu patterns of left letters, %ld iterations\n", m.name.c_str(), argv[3], C.n, out.size(), C.iters);
  for (auto& s : out) printf("  %s\n", s.c_str());
}

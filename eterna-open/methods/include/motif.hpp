// Motifs of a target: a connected set of loops, folded alone (see fast.hpp).  Written form: '[' ']' = inner boundary pair (leaf).
// If every word of a motif has a rival motif with energy <= the motif, the target is not the unique MFE of any word.
// Author: Pomirleanu Vlad-Andrei
#pragma once
#include "fast.hpp"
#include <set>
namespace fast {
struct Motif { std::string text; std::vector<int> p, site; Shape shape; int loops = 0; };   // site: position in the target
inline Motif parseMotif(const std::string &t, bool root) {
  Motif m; m.text = t; int n = (int)t.size(); m.shape = Shape(n, root); m.p.assign(n, -1); std::vector<int> st;
  for (int i = 0; i < n; i++) { char c = t[i]; if (c == '(') st.push_back(i); else if (c == ')') { m.p[i] = st.back(); m.p[st.back()] = i; st.pop_back(); } else if (c == '[') { m.p[i] = i + 1; m.p[i + 1] = i; m.shape.leaf[i] = 1; m.shape.leaf[i + 1] = 2; } }
  m.shape.fix(); m.loops = (int)std::count(t.begin(), t.end(), '(') + (root ? 1 : 0); return m;
}
// loops are named by their closing left site, -1 = exterior loop
inline Motif cut(const std::vector<int> &p, const std::set<int> &loops) {
  int top = *loops.begin(), n = (int)p.size(); std::string t; std::vector<int> site;
  int a = top < 0 ? 0 : top, b = top < 0 ? n - 1 : p[top];
  for (int i = a; i <= b; i++) { if (p[i] > i && !loops.count(i)) { t += "[]"; site.push_back(i); site.push_back(p[i]); i = p[i]; } else { t += p[i] < 0 ? '.' : p[i] > i ? '(' : ')'; site.push_back(i); } }
  Motif m = parseMotif(t, top < 0); m.site = site; return m;
}
inline int evalMotif(const ft::Model &m, const Word &w, const std::vector<int> &p, const Shape &s) {
  int n = (int)p.size(), e = 0;
  if (s.root) for (int i = 0; i < n;) if (p[i] > i) { e += m.ext(w, i, p[i]); i = p[i] + 1; } else i++;
  for (int i = 0; i < n; i++) if (p[i] > i && !s.leaf[i]) { std::vector<int> br; for (int k = i + 1; k < p[i];) if (p[k] > k) br.push_back(k), k = p[k] + 1; else k++;
    if (br.empty()) e += m.hairpin(w, i, p[i]); else if (br.size() == 1) e += m.interior(w, i, p[i], br[0], p[br[0]]); else { e += m.mlClose(w, i, p[i]); for (int k : br) e += m.mlBranch(w, k, p[k]); } }
  return e;
}
}  // namespace fast

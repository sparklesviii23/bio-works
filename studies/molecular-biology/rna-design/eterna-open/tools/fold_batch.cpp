// Batch folding with the Full Turner 2004 engine (../methods/include/full_turner.hpp).
//
//   fold_batch [-cap N] < INPUT          each input line: NAME WORD [TARGET]
//
// Output per line: NAME  MFE  GAP  ETARGET  STATUS  MFE-STRUCTURE
//   GAP     second-lowest energy minus MFE, counted with multiplicity (0 = tie)
//   STATUS  unique (target is the only optimum) | tie (target is one of several optima) | no | -
// -cap N : largest number of unpaired sites in an interior loop (default 30, as RNAfold; -cap 0 = no limit).
// Build:  c++ -O3 -std=c++17 -pthread -I../methods/include -o fold_batch fold_batch.cpp
// Author: Pomirleanu Vlad-Andrei
#include "full_turner.hpp"
#include <iostream>
using namespace ft;

int main(int argc, char **argv) {
  int cap = 30; std::string par = "../data/vienna/rna_turner2004.par";
  for (int i = 1; i < argc; i++) { std::string s = argv[i]; if (s == "-cap") cap = std::atoi(argv[++i]); else if (s == "-P") par = argv[++i]; }
  Params P(par); Model m(P, 2, cap > 0 ? cap : INT_MAX);
  std::string line;
  while (std::getline(std::cin, line)) {
    std::istringstream in(line); std::string name, ws, ts; in >> name >> ws >> ts; if (ws.empty()) continue;
    Word w = parseWord(ws); Subopt s(m, w); int a = s.f.q[0].a, b = s.f.q[0].b;
    s.run(0, 1);
    std::string st = "-"; int et = INF;
    if (!ts.empty()) {
      auto t = parseSS(ts);
      if (!compat(w, t)) st = "incompatible";
      else { et = evalSS(m, w, t); st = et != a ? "no" : b > a ? "unique" : "tie"; }
    }
    std::printf("%s\t%d\t%d\t%d\t%s\t%s\n", name.c_str(), a, b - a, et, st.c_str(), s.out.empty() ? "-" : db(s.out[0].second).c_str());
  }
}

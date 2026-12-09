// Ensemble energy (kcal/mol) of each word on standard input: MFE, -rt ln Z with the energy shift of fast.hpp.  Used by check_partition.py.      Author: Pomirleanu Vlad-Andrei
#include "fast.hpp"
#include <iostream>
int main() {
  ft::Params P("../methods/include/rna_turner2004.par"); ft::Model m(P, 2, 30); ft::ExpTable x; fast::Folder f(m); std::string s;
  while (std::cin >> s) { auto w = ft::parseWord(s); fast::Shape sh((int)w.size()); auto r = f.fold(w, sh); std::printf("%d %.6f\n", r.a, -f.lnPartition(w, sh, x, ft::RT, r.a) * ft::RT / 100); }
}

// Decision trees for a partial word: no completion has the target as its unique optimum (Full Turner 2004).
//
//   forced_word TARGET PATTERN [SEED]      PATTERN: the decided letters, '.' = open; both sites of a target pair are decided or open
//
// Same output as full_refute.  Used for targets that can be designed only by words with a fixed pattern.
// Build:  c++ -O3 -std=c++17 -pthread -o forced_word forced_word.cpp        Author: Pomirleanu Vlad-Andrei
#define main refute_main
#include "full_refute.cpp"
#undef main
int main(int argc, char **argv) {
  if (argc < 3) return 2;
  std::string self = argv[0], dir = self.rfind('/') == std::string::npos ? "." : self.substr(0, self.rfind('/')), pat = argv[2];
  Params P(dir + "/../data/vienna/rna_turner2004.par"); auto t = parseSS(argv[1]); int n = (int)t.size();
  Prover p(P, 2, t, argc > 3 ? (unsigned)std::atoi(argv[3]) : 1, 1);
  std::vector<int> op; for (int i = 0; i < n; i++) if (t[i] > i) op.push_back(i);
  for (int s = 0; s + 1 < 1 << op.size(); s++) { auto q = t; for (size_t b = 0; b < op.size(); b++) if (!(s >> b & 1)) { q[t[op[b]]] = -1; q[op[b]] = -1; } p.addRival(q); }
  Word w(n, 0); std::vector<char> dec(n, 0); for (int i = 0; i < n; i++) if (pat[i] != '.') { dec[i] = 1; w[i] = parseWord(std::string(1, pat[i]))[0]; }
  if (!p.prove(w, dec, 0)) { std::printf("DESIGN %s\n", str(p.design).c_str()); return 1; }
  std::printf("TREE %d\n", p.leaves); for (auto &s : p.out) std::printf("%s\n", s.c_str());
  std::printf("RIVALS %d\n", p.used); for (int k : p.order) std::printf("%s\n", db(p.pool[(size_t)k].p).c_str());
}

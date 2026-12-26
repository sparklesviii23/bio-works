// Synonymous design: words that encode a fixed peptide (standard genetic code).
//
//   codon peptide PEPTIDE [PMIN]           folds all synonymous words; for every structure that is a unique optimum of an admissible word
//                                          (GC 40-60 %, runs <= 3, no G-quadruplex pattern) with P >= PMIN: number of words, best word
//   codon pair    PEPTIDE TARGET           synonymous words, words compatible with the target, words that design it, best word
//   codon cross   TARGET PEPTIDE...        the same numbers for one target and many peptides
//   codon blocked PEPTIDE                  hairpin targets (4 or more pairs, loops of 3 to 9 sites) that no synonymous word designs, by number of compatible words
//   codon rivals  PEPTIDE TARGET           for every synonymous word compatible with the target a structure that is at least as good
// Build:  c++ -O3 -std=c++17 -pthread -I../../turner-designability/tools -o codon codon.cpp       Author: Pomirleanu Vlad-Andrei
#include "frontier.hpp"
#include <atomic>
#include <regex>
using namespace fr;
// codons in the order of the letters U C A G (as in the standard table)
static const char *AA = "FFLLSSSSYY**CC*WLLLLPPPPHHQQRRRRIIIMTTTTNNKKSSRRVVVVAAAADDEEGGGG";
static std::vector<Word> codons(char a) { static const int L[4] = {3, 1, 0, 2}; std::vector<Word> r; for (int k = 0; k < 64; k++) if (AA[k] == a) r.push_back({(uint8_t)L[k / 16], (uint8_t)L[k / 4 % 4], (uint8_t)L[k % 4]}); return r; }
struct Syn { std::vector<std::vector<Word>> c; size_t size = 1; explicit Syn(const std::string &p) { for (char a : p) { c.push_back(codons(a)); size *= c.back().size(); } } Word word(size_t k) const { Word w; for (auto &x : c) { auto &y = x[k % x.size()]; k /= x.size(); w.insert(w.end(), y.begin(), y.end()); } return w; } };
static bool admissible(const Word &w) {
  int n = (int)w.size(), gc = 0, run = 1; for (int c : w) gc += c == 1 || c == 2; if (gc * 5 < 2 * n || gc * 5 > 3 * n) return false;
  for (int i = 1; i < n; i++) { run = w[i] == w[i - 1] ? run + 1 : 1; if (run > 3) return false; }
  static const std::regex q("G{3,}[ACGU]{1,7}G{3,}[ACGU]{1,7}G{3,}[ACGU]{1,7}G{3,}"); return !std::regex_search(str(w), q);
}
template <class F> static void parallel(size_t N, F f) { std::atomic<size_t> next{0}; std::vector<std::thread> th; for (unsigned k = 0; k < cores(); k++) th.emplace_back([&] { for (size_t i; (i = next++) < N;) f(i); }); for (auto &h : th) h.join(); }
int main(int argc, char **argv) {
  if (argc < 3) { std::fprintf(stderr, "see the header of codon.cpp\n"); return 2; }
  std::string par = parFile(argv[0]), mode = argv[1]; Params P(par); Model m(P, 2); ExpTable x; Mix g(P, P); std::mutex mu;
  auto prob = [&](const Word &w, const PT &t) { return x(evalSS(m, w, t)) / Fold<Boltz>(m, w, Boltz{x, false}).total(); };
  if (mode == "peptide") {
    Syn s(argv[2]); double pmin = argc > 3 ? std::atof(argv[3]) : .5; struct R { size_t n = 0; double p = 0; Word w; }; std::map<std::string, R> res; std::atomic<size_t> adm{0};
    parallel(s.size, [&](size_t k) { Word w = s.word(k); if (!admissible(w)) return; adm++; auto z = Fold<BestTwo>(m, w, BestTwo()).total(); if (z.b <= z.a || z.a >= 0) return; PT t = mfe(g, w); double p = prob(w, t); if (p < pmin) return; std::lock_guard<std::mutex> l(mu); R &r = res[db(t)]; r.n++; if (p > r.p) r.p = p, r.w = w; });
    std::vector<std::pair<double, std::string>> o; for (auto &r : res) o.push_back({-r.second.p, r.first}); std::sort(o.begin(), o.end());
    std::printf("%s: %zu synonymous words, %zu admissible\n", argv[2], s.size, adm.load()); for (size_t k = 0; k < o.size() && k < 12; k++) { R &r = res[o[k].second]; std::printf("%s %s P %.5f E %d words %zu\n", o[k].second.c_str(), str(r.w).c_str(), r.p, evalSS(m, r.w, parseSS(o[k].second)), r.n); }
    return 0;
  }
  auto numbers = [&](const std::string &pep, const PT &t) {
    Syn s(pep); std::atomic<size_t> co{0}, de{0}; double bp = -1; Word bw; int bd = INF;
    parallel(s.size, [&](size_t k) { Word w = s.word(k); if (!compat(w, t)) return; co++; int e = evalSS(m, w, t); auto z = Fold<BestTwo>(m, w, BestTwo()).total(); bool d = z.a == e && z.b > e; de += d; double p = prob(w, t); std::lock_guard<std::mutex> l(mu); bd = std::min(bd, z.a == e ? 0 : e - z.a); if (p > bp) bp = p, bw = w; });
    std::printf("%s %s: synonymous %zu, compatible %zu, designs %zu, best P %.5f %s, smallest deficit %d\n", pep.c_str(), db(t).c_str(), s.size, co.load(), de.load(), bp, bw.empty() ? "-" : str(bw).c_str(), bd);
  };
  if (mode == "blocked") {
    Syn s(argv[2]); int n = 3 * (int)s.c.size(); struct R { std::atomic<size_t> co{0}, de{0}; }; std::vector<PT> T; for (int p = 4; p <= 8; p++) for (int l = 3; l <= 9; l++) for (int o = 0; o + 2 * p + l <= n; o++) { PT t(n, -1); for (int k = 0; k < p; k++) t[o + k] = o + 2 * p + l - 1 - k, t[o + 2 * p + l - 1 - k] = o + k; T.push_back(t); }
    std::vector<R> r(T.size()); parallel(s.size, [&](size_t k) { Word w = s.word(k); bool f = false; BestTwo::T z{0, 0}; for (size_t i = 0; i < T.size(); i++) if (compat(w, T[i])) { r[i].co++; if (!f) z = Fold<BestTwo>(m, w, BestTwo()).total(), f = true; if (z.b > z.a && evalSS(m, w, T[i]) == z.a) r[i].de++; } });
    std::vector<std::pair<long, size_t>> o; for (size_t i = 0; i < T.size(); i++) if (r[i].co && !r[i].de) o.push_back({-(long)r[i].co, i}); std::sort(o.begin(), o.end()); std::printf("%s: %zu synonymous words\n", argv[2], s.size); for (size_t k = 0; k < o.size() && k < 4; k++) std::printf("  %s compatible %ld designs 0\n", db(T[o[k].second]).c_str(), -o[k].first); return 0;
  }
  if (mode == "pair") { numbers(argv[2], parseSS(argv[3])); return 0; }
  if (mode == "cross") { for (int k = 3; k < argc; k++) if (3 * std::strlen(argv[k]) == std::strlen(argv[2])) numbers(argv[k], parseSS(argv[2])); return 0; }
  if (mode == "rivals") {
    Syn s(argv[2]); PT t = parseSS(argv[3]); std::map<std::string, int> cnt; std::vector<std::pair<Word, std::vector<PT>>> L;
    for (size_t k = 0; k < s.size; k++) { Word w = s.word(k); if (!compat(w, t)) continue; Subopt q(m, w); int e = evalSS(m, w, t); q.run(std::max(0, e - q.f.q[0].a), 100000); std::vector<PT> r; for (auto &o : q.out) if (o.second != t) { r.push_back(o.second); cnt[db(o.second)]++; } if (r.empty()) { std::printf("DESIGN %s\n", str(w).c_str()); return 1; } L.push_back({w, r}); }
    // greedy cover by few rivals
    std::vector<char> done(L.size(), 0); size_t left = L.size(); std::vector<std::string> used;
    while (left) { std::map<std::string, size_t> c; for (size_t i = 0; i < L.size(); i++) if (!done[i]) for (auto &r : L[i].second) c[db(r)]++; auto b = std::max_element(c.begin(), c.end(), [](auto &a, auto &b) { return a.second < b.second; }); used.push_back(b->first); for (size_t i = 0; i < L.size(); i++) if (!done[i]) for (auto &r : L[i].second) if (db(r) == b->first) { done[i] = 1; left--; break; } }
    std::printf("COMPATIBLE %zu of %zu\nRIVALS %zu\n", L.size(), s.size, used.size()); for (auto &u : used) std::printf("%s\n", u.c_str()); return 0;
  }
}

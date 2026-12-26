// All strict words of a motif, i.e. words with margin >= GAP, built from smaller motifs.
//
//   strict_words enum TARGET GAP CAP OUT [-init LOOPS FILE] LOOPS ADD ADD ...     start with all words of the motif LOOPS (or with a list), add loops step by step
//   strict_words join TARGET GAP CAP OUT LOOPS_A FILE_A LOOPS_B FILE_B            union of two motifs that share loops or a boundary pair
//
// A word that is strict for a motif is strict for every connected part of it, because a rival of the part is a rival of the motif (motif.hpp).  Therefore the
// lists are complete as long as no list was longer than CAP; a longer list is replaced by a random sample, and the program says so.
// An empty complete list would prove that the target has no design.  Every margin is an exact fold.
// Build:  c++ -O3 -march=native -std=c++17 -pthread -w -I../methods/include -o strict_words strict_words.cpp        Author: Pomirleanu Vlad-Andrei
#include "strict.hpp"
#include <unordered_map>
using namespace strict;
static const unsigned NT = 10;

struct List { std::vector<std::string> w; std::map<int, long> hist; };
// body(z, emit) calls emit(word) for every candidate of item z; the strict ones are collected
template <class Body> static List collect(const Model &m, const fast::Motif &mo, int gap, size_t items, Body body) {
  std::atomic<size_t> next{0}; std::mutex mu; List r; std::vector<std::thread> th;
  auto work = [&] { fast::Folder f(m); List l; auto emit = [&](const Word &w) { int g = margin(m, f, mo, w); if (g >= gap) l.w.push_back(str(w)), l.hist[g]++; };
    for (size_t z; (z = next++) < items;) body(z, emit);
    std::lock_guard<std::mutex> k(mu); r.w.insert(r.w.end(), l.w.begin(), l.w.end()); for (auto &x : l.hist) r.hist[x.first] += x.second; };
  for (unsigned k = 0; k < NT; k++) th.emplace_back(work); for (auto &h : th) h.join(); std::sort(r.w.begin(), r.w.end()); return r; }
static bool trim(List &l, size_t cap) { if (l.w.size() <= cap) return false; std::mt19937 g(1); std::shuffle(l.w.begin(), l.w.end(), g); l.w.resize(cap); return true; }
static void report(const fast::Motif &mo, const List &l, double tried, size_t total, bool complete) {
  std::printf("%s%s\n   %zu loops, %.0f words tried, %zu strict (margin:words", mo.shape.root ? "R" : "", mo.text.c_str(), (size_t)mo.loops, tried, total);
  int c = 0; for (auto it = l.hist.rbegin(); it != l.hist.rend() && c < 6; ++it, c++) std::printf(" %d:%ld", it->first, it->second);
  std::printf(")%s\n", complete ? ", complete list" : ", sample"); std::fflush(stdout); }

int main(int argc, char **argv) {
  if (argc < 7) return 2;
  std::string mode = argv[1], out = argv[5]; auto t = parseSS(argv[2]); int gap = std::atoi(argv[3]); size_t cap = (size_t)std::atol(argv[4]);
  Params P("../methods/include/rna_turner2004.par"); Model m(P, 2, 30); std::vector<std::string> res;
  if (mode == "join") {
    if (argc < 10) return 2;
    auto A = loops(argv[6], t), B = loops(argv[8], t), N = A; N.insert(B.begin(), B.end()); auto ma = fast::cut(t, A), mb = fast::cut(t, B), mo = fast::cut(t, N); auto wa = read(argv[7], ma.site.size()), wb = read(argv[9], mb.site.size());
    std::map<int, size_t> ia, ib; for (size_t i = 0; i < ma.site.size(); i++) ia[ma.site[i]] = i; for (size_t i = 0; i < mb.site.size(); i++) ib[mb.site[i]] = i;
    std::vector<std::pair<size_t, size_t>> sh; for (auto &x : ia) if (ib.count(x.first)) sh.push_back({x.second, ib[x.first]});
    std::unordered_map<std::string, std::vector<size_t>> by; for (size_t i = 0; i < wb.size(); i++) { std::string k; for (auto &s : sh) k += wb[i][s.second]; by[k].push_back(i); }
    std::atomic<long> tried{0};
    List l = collect(m, mo, gap, wa.size(), [&](size_t z, auto &emit) { std::string k; for (auto &s : sh) k += wa[z][s.first]; auto it = by.find(k); if (it == by.end()) return;
      for (size_t b : it->second) { std::string s; for (int x : mo.site) { auto q = ia.find(x); s += q != ia.end() ? wa[z][q->second] : wb[b][ib.at(x)]; } tried++; emit(parseWord(s)); } });
    size_t total = l.w.size(); bool cut = trim(l, cap); std::printf("join of %zu and %zu words on %zu sites\n", wa.size(), wb.size(), sh.size()); report(mo, l, (double)tried, total, !cut); res = l.w;
  } else {
    int a = 6; std::set<int> L; fast::Motif mo; std::vector<std::string> cur{""}; bool complete = true;
    if (std::string(argv[a]) == "-init") { if (argc < 10) return 2; L = loops(argv[a + 1], t); mo = fast::cut(t, L); cur = read(argv[a + 2], mo.site.size()); a += 3; complete = false; }
    for (; a < argc && !cur.empty(); a++) {
      auto N = L, add = loops(argv[a], t); N.insert(add.begin(), add.end()); auto nm = fast::cut(t, N); int n = (int)nm.site.size(); std::map<int, size_t> old; for (size_t i = 0; i < mo.site.size(); i++) old[mo.site[i]] = i;
      std::vector<int> open; long c = 1; for (int i = 0; i < n; i++) if ((nm.p[i] < 0 || nm.p[i] > i) && !old.count(nm.site[i])) open.push_back(i), c *= nm.p[i] < 0 ? 4 : 6;   // new letters
      List l = collect(m, nm, gap, cur.size() * 64, [&](size_t z, auto &emit) { const std::string &q = cur[z / 64]; Word w(n, 0); for (int i = 0; i < n; i++) { auto it = old.find(nm.site[i]); if (it != old.end()) w[i] = (uint8_t)std::string("ACGU").find(q[it->second]); }
        for (long x = (long)(z % 64); x < c; x += 64) { long y = x; for (int i : open) if (nm.p[i] < 0) w[i] = (uint8_t)(y % 4), y /= 4; else { w[i] = (uint8_t)TX[y % 6]; w[nm.p[i]] = (uint8_t)TY[y % 6]; y /= 6; } emit(w); } });
      size_t total = l.w.size(); double tried = (double)c * (double)cur.size(); complete &= !trim(l, cap); report(nm, l, tried, total, complete); cur = l.w; L = N; mo = nm; }
    res = cur; }
  std::ofstream o(out); for (auto &w : res) o << w << "\n";
}

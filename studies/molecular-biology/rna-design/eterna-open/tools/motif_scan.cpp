// Small motifs of a target that resist design:  motif_scan TARGET MAXLOOPS STEPS SEED [MAXLEN]
// For each distinct motif with at most MAXLOOPS loops a local search looks for a word with margin > 0 (unique optimum); the motifs
// without one are printed with the best margin found.  A failed search proves nothing: candidates go to motif_refute.
// Motifs that contain a smaller resistant motif are skipped.
// Build: c++ -O3 -march=native -std=c++17 -pthread -I../methods/include -o motif_scan motif_scan.cpp   Author: Pomirleanu Vlad-Andrei
#include "motif.hpp"
#include <atomic>
#include <mutex>
#include <thread>
using namespace ft;
int main(int argc, char **argv) {
  if (argc < 5) return 2;
  auto t = parseSS(argv[1]); int K = std::atoi(argv[2]), steps = std::atoi(argv[3]); unsigned seed = (unsigned)std::atoi(argv[4]); size_t maxlen = argc > 5 ? (size_t)std::atoi(argv[5]) : 120;
  Params P("../data/vienna/rna_turner2004.par"); Model m(P, 2, 30); int n = (int)t.size();
  std::map<int, std::vector<int>> nb; std::vector<int> st{-1}; for (int i = 0; i < n; i++) { if (t[i] > i) { nb[st.back()].push_back(i); nb[i].push_back(st.back()); st.push_back(i); } else if (t[i] >= 0) st.pop_back(); }
  std::set<std::set<int>> cur; for (auto &x : nb) cur.insert({x.first}); std::vector<std::set<int>> bad; std::map<std::string, int> seen;
  for (int k = 1; k <= K; k++) {
    std::vector<std::set<int>> L; for (auto &s : cur) { bool sup = false; for (auto &b : bad) sup |= std::includes(s.begin(), s.end(), b.begin(), b.end()); if (!sup) L.push_back(s); }
    std::vector<std::string> txt; std::map<std::string, std::vector<std::set<int>>> G; for (auto &s : L) { auto mo = fast::cut(t, s); if (mo.text.size() > maxlen) continue; std::string key = (mo.shape.root ? "R" : "") + mo.text; if (!G.count(key)) txt.push_back(key); G[key].push_back(s); }
    std::vector<int> res(txt.size()); std::vector<std::string> rw(txt.size()); std::atomic<size_t> nx{0}; std::vector<std::thread> th;
    for (int q = 0; q < 10; q++) th.emplace_back([&] { fast::Folder f(m); for (size_t z; (z = nx++) < txt.size();) { bool root = txt[z][0] == 'R'; auto mo = fast::parseMotif(root ? txt[z].substr(1) : txt[z], root); int N = (int)mo.p.size(); std::mt19937 g(seed + (unsigned)z); auto U = [&] { return g() / 4294967296.; };
      int best = -INF; Word bw; auto setv = [&](Word &w, int i) { if (mo.p[i] < 0) w[i] = U() < .4 ? 0 : g() % 4; else { int a = std::min(i, mo.p[i]), c = (int)(g() % 6); w[a] = TX[c]; w[mo.p[a]] = TY[c]; } };
      auto mar = [&](const Word &w) { int e = fast::evalMotif(m, w, mo.p, mo.shape); auto r = f.fold(w, mo.shape); return r.a == e ? (r.b >= INF ? 9999 : r.b - r.a) : r.a - e; };
      for (int done = 0; done < steps && best <= 0;) { Word w(N); for (int i = 0; i < N; i++) if (mo.p[i] < 0 || mo.p[i] > i) setv(w, i); int v = mar(w); double T = 80; for (int it = 0; it < 1500 && done < steps && best <= 0; it++, done++) { Word o = w; for (int c = 1 + (int)(g() % 2); c--;) setv(w, (int)(g() % N)); int x = mar(w); if (x >= v || U() < std::exp((x - v) / T)) v = x; else w = o; T = std::max(3., T * .996); if (v > best) best = v, bw = w; } }
      res[z] = best; rw[z] = str(bw); } });
    for (auto &h : th) h.join(); int nb0 = 0;
    for (size_t z = 0; z < txt.size(); z++) if (res[z] <= 0) { nb0++; std::printf("loops %d  best margin %d  occurrences %zu  %s  %s  at", k, res[z], G[txt[z]].size(), txt[z].c_str(), rw[z].c_str()); for (auto &s : G[txt[z]]) std::printf(" %d", *s.begin()); std::puts(""); for (auto &s : G[txt[z]]) bad.push_back(s); }
    std::printf("# loops %d: %zu distinct motifs, %d without a design\n", k, txt.size(), nb0); std::fflush(stdout);
    std::set<std::set<int>> nxt; for (auto &s : L) { bool sup = false; for (auto &b : bad) sup |= std::includes(s.begin(), s.end(), b.begin(), b.end()); if (sup) continue; for (int a : s) for (int b : nb[a]) if (!s.count(b)) { auto u = s; u.insert(b); nxt.insert(u); } } cur = nxt;
  }
}

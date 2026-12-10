// Search for gadgets in the Full Turner 2004 model: do the designs of a target couple distant base pairs?
//   gadget_search PAR small N THREADS          all words of length N: designs of every structure, and all couplings between two base pairs
//   gadget_search PAR chain THREADS TRIES      1 to 6 helices with 2 or 3 pairs, joined by equal interior loops: the types of the outermost and the innermost pair
//   gadget_search PAR wire THREADS TRIES       helices with 2 to 8 pairs between two motifs: which types of the two end pairs occur together in designs?
// A design is a word whose unique structure of minimum free energy is the target.  Two pairs are coupled if the set of their types in designs is not
// a product set.  Author: Pomirleanu Vlad-Andrei
#include "../../turner-designability/tools/full_turner.hpp"
#include <atomic>
#include <array>
#include <cstring>
#include <functional>
#include <map>
#include <mutex>
#include <random>
#include <thread>
using namespace ft;
typedef unsigned long long u64;
struct Info { u64 designs = 0; std::vector<u64> F; std::vector<unsigned char> let; std::string ex; };  // F[p * np + q]: bit 6 * a + b: types a, b of pairs p, q
static bool product(u64 f, u64 &miss) { u64 x = 0, y = 0; for (int a = 0; a < 6; a++) for (int b = 0; b < 6; b++) if (f >> (6 * a + b) & 1) x |= 1 << a, y |= 1 << b; miss = 0; for (int a = 0; a < 6; a++) for (int b = 0; b < 6; b++) if ((x >> a & 1) && (y >> b & 1) && !(f >> (6 * a + b) & 1)) miss |= 1ull << (6 * a + b); return miss == 0; }
static BestTwo::T best(const Model &m, const Word &w) { BestTwo s; Fold<BestTwo> f(m, w, s); return f.total(); }
static std::vector<std::pair<int, int>> pairsOf(const std::vector<int> &p) { std::vector<std::pair<int, int>> r; for (int i = 0; i < (int)p.size(); i++) if (p[i] > i) r.push_back({i, p[i]}); return r; }
static const char *TN[6] = {"CG", "GC", "GU", "UG", "AU", "UA"};
static void small(const Model &m, int n, int T) {
  // all structures with at least one stack, hairpin loops of at least 3 sites
  std::vector<std::vector<int>> st; { std::string s(n, '.'); std::vector<int> stack; std::function<void(int)> rec = [&](int i) { if (i == n) { if (stack.empty()) { auto p = parseSS(s); bool any = false; for (int a = 0; a < n; a++) any |= p[a] > a; if (any) st.push_back(p); } return; } if ((int)stack.size() > n - i) return; s[i] = '.'; rec(i + 1); s[i] = '('; stack.push_back(i); rec(i + 1); stack.pop_back(); if (!stack.empty() && i - stack.back() > 3) { int j = stack.back(); stack.pop_back(); s[i] = ')'; rec(i + 1); stack.push_back(j); } s[i] = '.'; }; rec(0); }
  std::map<std::vector<int>, int> id; for (auto &p : st) { int k = (int)id.size(); id[p] = k; }
  std::vector<Info> all(st.size()); std::mutex mu; std::atomic<u64> next(0); u64 N = 1ull << (2 * n), B = 1ull << 16; std::atomic<u64> uniq(0);
  auto work = [&] { std::vector<Info> my(st.size()); Word w(n); u64 u = 0; for (u64 b; (b = next.fetch_add(B)) < N;) for (u64 x = b; x < b + B; x++) { for (int i = 0; i < n; i++) w[i] = x >> (2 * (n - 1 - i)) & 3; auto t = best(m, w); if (t.a >= 0 || t.a == t.b) continue; u++;
        Subopt so(m, w); so.run(0, 2); if (so.out.size() != 1) { fprintf(stderr, "backtrack\n"); exit(1); } auto &p = so.out[0].second; auto it = id.find(p); if (it == id.end()) { fprintf(stderr, "unknown structure %s\n", db(p).c_str()); exit(1); }
        Info &I = my[it->second]; auto q = pairsOf(p); size_t k = q.size(); if (!I.designs++) { I.F.assign(k * k, 0); I.let.assign(n, 0); I.ex = str(w); } for (int i = 0; i < n; i++) I.let[i] |= 1 << w[i]; for (size_t a = 0; a < k; a++) for (size_t c = a + 1; c < k; c++) I.F[a * k + c] |= 1ull << (6 * TYPE[w[q[a].first]][w[q[a].second]] + TYPE[w[q[c].first]][w[q[c].second]]); }
    std::lock_guard<std::mutex> g(mu); uniq += u; for (size_t i = 0; i < st.size(); i++) if (my[i].designs) { Info &I = all[i], &J = my[i]; if (!I.designs) I = J; else { I.designs += J.designs; for (size_t a = 0; a < I.F.size(); a++) I.F[a] |= J.F[a]; for (int a = 0; a < n; a++) I.let[a] |= J.let[a]; } } };
  std::vector<std::thread> th; for (int i = 0; i < T; i++) th.emplace_back(work); for (auto &t : th) t.join();
  u64 des = 0, few = 0; size_t fi = 0; u64 mn = ~0ull; std::map<std::pair<int, int>, std::array<u64, 2>> tab; std::map<std::pair<int, int>, std::string> ex;
  for (size_t i = 0; i < st.size(); i++) if (all[i].designs) { des++; if (all[i].designs < mn) mn = all[i].designs, fi = i; few += all[i].designs <= 100; auto q = pairsOf(st[i]); size_t k = q.size();
      for (size_t a = 0; a < k; a++) for (size_t c = a + 1; c < k; c++) { if (!(q[a].first < q[c].first && q[c].second < q[a].second)) continue; int between = 0, stack = 1; for (size_t e = a + 1; e < c; e++) between += q[a].first < q[e].first && q[e].second < q[a].second && q[e].first < q[c].first && q[c].second < q[e].second; for (int s = 0; s <= between; s++) stack &= st[i][q[a].first + s + 1] == q[a].second - s - 1; u64 miss; bool pr = product(all[i].F[a * k + c], miss); auto &z = tab[{stack, between}]; z[0]++; if (!pr) { z[1]++; if (!ex.count({stack, between})) { int b = __builtin_ctzll(miss); ex[{stack, between}] = db(st[i]) + " pairs " + std::to_string(a + 1) + "," + std::to_string(c + 1) + " never " + TN[b / 6] + "+" + TN[b % 6] + " (" + std::to_string(all[i].designs) + " designs)"; } } } }
  printf("length %d: %llu words, %llu with a unique structure of negative energy; %zu structures with pairs, %llu of them designable\n", n, N, (u64)uniq, st.size(), des);
  if (des) printf("  fewest designs: %s with %llu, e.g. %s;  designable structures with at most 100 designs: %llu\n", db(st[fi]).c_str(), mn, all[fi].ex.c_str(), few);
  for (auto &z : tab) printf("  nested pairs %s, %d pairs between them: %llu cases, %llu coupled%s%s\n", z.first.first ? "in one helix" : "across a loop", z.first.second, z.second[0], z.second[1], z.second[1] ? ", e.g. " : "", z.second[1] ? ex[z.first].c_str() : ""); fflush(stdout);
}
// ---------- wires ----------
struct Mot { const char *name, *l, *r; };
static const Mot OUT[] = {{"end of the word", "", ""}, {"exterior loop", ".", "."}, {"bulge 1", "(((.", ")))"}, {"interior 1x1", "(((.", ".)))"}, {"interior 2x2", "(((..", "..)))"}, {"interior 1x2", "(((.", "..)))"}, {"multiloop", "(((.(((....))).", ".)))"}, {"multiloop without gaps", "((((((....)))", ")))"}};
static const Mot IN[] = {{"hairpin 3", "...", ""}, {"hairpin 4", "....", ""}, {"hairpin 6", "......", ""}, {"bulge 1", ".(((....)))", ""}, {"interior 1x1", ".(((....))).", ""}, {"interior 2x2", "..(((....)))..", ""}, {"multiloop", ".(((....))).(((....))).", ""}, {"multiloop without gaps", "(((....)))(((....)))", ""}};
static bool design(const Model &m, const std::vector<int> &p, int fx, int tx, int fy, int ty, int tries, std::mt19937_64 &r, Word &out, long &folds) {
  int n = (int)p.size(); auto setp = [&](Word &w, int i, int t) { w[i] = TX[t]; w[p[i]] = TY[t]; }; auto rnd = [&](int k) { return (int)(r() % k); };
  for (int a = 0; a < tries; a++) { Word w(n); for (int i = 0; i < n; i++) if (p[i] < 0) w[i] = rnd(10) < 8 ? 0 : rnd(4); else if (p[i] > i) setp(w, i, rnd(10) < 8 ? rnd(2) : rnd(6)); setp(w, fx, tx); setp(w, fy, ty);
    auto cost = [&](const Word &x) { auto t = best(m, x); folds++; int e = evalSS(m, x, p); return e > t.a ? e - t.a + 1 : t.b == t.a ? 1 : 0; }; int c = cost(w); double T = 60;
    for (int s = 0; s < 150 && c; s++, T *= 0.97) { Word v = w; int i = rnd(n); if (p[i] < 0) v[i] = rnd(4); else { int k = std::min(i, p[i]); if (k == fx || k == fy) continue; setp(v, k, rnd(6)); } int d = cost(v); if (d <= c || (double)(r() % 1000000) / 1e6 < std::exp((c - d) / T)) w = v, c = d; }
    if (!c) { out = w; return true; } }
  return false;
}
struct Job { std::string s, name; int group, fx, fy; u64 F = 0; std::string words; long folds = 0; };
static void run(const Model &m, int T, int tries, std::vector<Job> &jobs) {
  std::atomic<size_t> next(0); auto work = [&] { for (size_t j; (j = next++) < jobs.size();) { Job &J = jobs[j]; auto p = parseSS(J.s); std::mt19937_64 r(1000 + j); Word w;
      auto add = [&](int b) { auto t = best(m, w); if (t.a != evalSS(m, w, p) || t.b <= t.a) { fprintf(stderr, "bad design\n"); exit(1); } J.F |= 1ull << b; J.words += std::string(TN[b / 6]) + TN[b % 6] + " " + str(w) + "\n"; };
      for (int b = 0; b < 36; b++) if (design(m, p, J.fx, b / 6, J.fy, b % 6, tries, r, w, J.folds)) add(b);
      // second effort for the missing members of the product set
      u64 miss; if (!product(J.F, miss)) for (int b = 0; b < 36; b++) if (miss >> b & 1) if (design(m, p, J.fx, b / 6, J.fy, b % 6, 40 * tries, r, w, J.folds)) add(b); } };
  std::vector<std::thread> th; for (int i = 0; i < T; i++) th.emplace_back(work); for (auto &t : th) t.join();
}
static void report(const std::vector<Job> &jobs, const char *file, const char *head, bool two) {
  FILE *f = fopen(file, "w"); long folds = 0; printf("%s  targets  with designs  all 36 type pairs  product sets  not a product\n", head); std::string ex; std::map<int, std::array<int, 5>> tab;
  for (auto &J : jobs) { auto &t = tab[J.group]; u64 miss; bool pr = product(J.F, miss); t[0]++; t[1] += J.F != 0; t[2] += J.F == (1ull << 36) - 1; t[3] += pr && J.F; t[4] += !pr; folds += J.folds; if (!pr) { ex += J.s + " (" + J.name + "): no design found for"; for (int b = 0; b < 36; b++) if (miss >> b & 1) ex += std::string(" ") + TN[b / 6] + "+" + TN[b % 6]; ex += "\n"; } fprintf(f, "> %s %d %d\n%s", J.s.c_str(), J.fx, J.fy, J.words.c_str()); }
  for (auto &t : tab) printf("%*s  %7d  %12d  %17d  %12d  %13d\n", (int)strlen(head), (two ? std::to_string(t.first / 10) + " x " + std::to_string(t.first % 10) : std::to_string(t.first)).c_str(), t.second[0], t.second[1], t.second[2], t.second[3], t.second[4]); fclose(f); printf("%ld words folded\n%s", folds, ex.c_str());
}
static void wire(const Model &m, int T, int tries) {
  std::vector<Job> jobs; for (int h = 2; h <= 8; h++) for (int o = 0; o < 8; o++) for (int i = 0; i < 8; i++) { int fx = (int)strlen(OUT[o].l); jobs.push_back({std::string(OUT[o].l) + std::string(h, '(') + IN[i].l + std::string(h, ')') + OUT[o].r, std::string(OUT[o].name) + " / " + IN[i].name + ", " + std::to_string(h) + " pairs", h, fx, fx + h - 1}); }
  run(m, T, tries, jobs); report(jobs, "../data/gadget_wire_words.txt", "pairs", false);
}
static void chain(const Model &m, int T, int tries) {
  struct L { const char *n, *l, *r; } lo[] = {{"bulge 1", ".", ""}, {"interior 1x1", ".", "."}, {"interior 1x2", ".", ".."}, {"interior 2x2", "..", ".."}, {"interior 3x3", "...", "..."}}; std::vector<Job> jobs;
  for (int k = 1; k <= 6; k++) for (int h = 2; h <= 3; h++) for (auto &x : lo) { if (k == 1 && &x != lo) continue; std::string a = "."; for (int i = 0; i < k; i++) { a += std::string(h, '(') + (i + 1 < k ? x.l : ""); }
      std::string right; for (int i = k - 1; i >= 0; i--) { right += std::string(h, ')'); if (i) right += x.r; } std::string s = a + "...." + right + "."; jobs.push_back({s, (k == 1 ? std::string() : std::string(x.n) + ", ") + std::to_string(k) + " helices with " + std::to_string(h) + " pairs", 10 * h + k, 1, (int)a.size() - 1}); }
  run(m, T, tries, jobs); report(jobs, "../data/gadget_chain_words.txt", "pairs x helices", true);
}
int main(int c, char **v) {
  if (c < 5) return 2; Params P(v[1]); Model m(P); if (!strcmp(v[2], "small")) small(m, atoi(v[3]), atoi(v[4])); else if (!strcmp(v[2], "chain")) chain(m, atoi(v[3]), atoi(v[4])); else wire(m, atoi(v[3]), atoi(v[4]));
}

// Joint-bound decision-tree motif refuter.
//
//   joint_motif_refuter [options] TARGET             one dot-bracket target
//   joint_motif_refuter [options] -i FILE            many targets; lines "ID STRUCTURE"
//
//   -o DIR     output folder (default refuter_out): motifs.tsv, structures.tsv, certs/ID.tree
//   -k N       stage 1: all connected sets of at most N loops (default 3)
//   -K N       stage 2, only for targets that stage 1 leaves undecided: sets of at most N loops (default 5; 0 = no stage 2)
//   -J 0|1     stage 2 also tests junction motifs (default 1): a multiloop with (a) the first loop of every branch, (b) these and the loop outside the
//              closing pair, (c) one complete arm up to its hairpin or to the loop before the next junction
//   -t SEC     time limit for each motif (default 8)      -s N  steps of the design search (default 3000)      -j N  threads (default 10)
//   -slice SEC leave with exit code 75 after about SEC seconds; a repeated call with the same options continues from DIR/cache.tsv (default 0: no limit)
//   -L N       longest motif in sites, boundary pairs closed (default 150)      -P FILE  parameter file
//
// Criterion: unique minimum free energy, ViennaRNA 2 defaults (Turner 2004, -d2, 37 C, interior loops <= 30).  If a motif is refuted, every target that
// contains it has no design.  "designable" for a motif says nothing about the target.  Motifs that contain a refuted smaller motif are skipped, so the
// refuted motifs of a stage are minimal among the tested ones.  Certificates are checked with check_certificates.py (independent of this program).
// Build: make            Author: Pomirleanu Vlad-Andrei
#include "../include/prover.hpp"
#include <atomic>
#include <mutex>
#include <sys/stat.h>
#include <thread>
using namespace ft;
using Loops = std::vector<int>;  // sorted closing sites, -1 = exterior loop
struct Target { std::string id; std::vector<int> p; std::map<int, std::vector<int>> nb, kids; std::map<int, int> parent; std::vector<Loops> cur, bad; std::vector<int> motif; int stage = 0; bool bigskip = false; };
struct Result { std::string text; int id = 0, loops = 0; prover::Status st = prover::TIMEOUT; long leaves = 0; int rivals = 0; double sec = 0; std::string design, cert; int margin = 0; bool junction = false; };
static bool contains(const Loops &a, const Loops &b) { return std::includes(a.begin(), a.end(), b.begin(), b.end()); }

int main(int argc, char **argv) {
  std::string in, dir = "refuter_out", par = std::string(argv[0]).substr(0, std::string(argv[0]).rfind('/') + 1) + "../include/rna_turner2004.par", one; int k1 = 3, K2 = 5, steps = 3000, nt = 10, J = 1; size_t maxlen = 150; double lim = 8, slice = 0;
  for (int i = 1; i < argc; i++) { std::string a = argv[i]; auto v = [&] { if (i + 1 >= argc) std::exit(2); return std::string(argv[++i]); };
    if (a == "-i") in = v(); else if (a == "-o") dir = v(); else if (a == "-k") k1 = std::stoi(v()); else if (a == "-K") K2 = std::stoi(v()); else if (a == "-J") J = std::stoi(v()); else if (a == "-t") lim = std::stod(v()); else if (a == "-s") steps = std::stoi(v()); else if (a == "-j") nt = std::stoi(v()); else if (a == "-L") maxlen = (size_t)std::stoi(v()); else if (a == "-P") par = v(); else if (a == "-slice") slice = std::stod(v()); else one = a; }
  if (in.empty() && one.empty()) { std::fprintf(stderr, "see the header of joint_motif_refuter.cpp\n"); return 2; }
  Params P(par); Model m(P, 2, 30); std::vector<Target> T; if (!one.empty()) { Target t; t.id = "target"; t.p = parseSS(one); T.push_back(t); } else { std::ifstream f(in); std::string a, b; while (f >> a >> b) { Target t; t.id = a; t.p = parseSS(b); T.push_back(t); } }
  mkdir(dir.c_str(), 0755); mkdir((dir + "/certs").c_str(), 0755); auto t0 = std::chrono::steady_clock::now(); auto el = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); };
  for (auto &t : T) { std::vector<int> st{-1}; for (int i = 0; i < (int)t.p.size(); i++) { if (t.p[i] > i) { t.nb[st.back()].push_back(i); t.nb[i].push_back(st.back()); t.kids[st.back()].push_back(i); t.parent[i] = st.back(); st.push_back(i); } else if (t.p[i] >= 0) st.pop_back(); } for (auto &x : t.nb) t.cur.push_back({x.first}); }
  // results of earlier slices; times are added up over all slices
  std::map<std::string, size_t> idx; std::vector<Result> R; std::map<std::string, Result> cache; double before = 0, known1 = -1; { std::ifstream f(dir + "/cache.tsv"); std::string line; while (std::getline(f, line)) { std::istringstream q(line); std::string a; q >> a; if (a == "TIME") { double x; q >> x; before += x; continue; } if (a == "STAGE1") { q >> known1; continue; } Result r; int st; q >> st >> r.leaves >> r.rivals >> r.sec >> r.margin >> r.design; r.text = a; r.st = (prover::Status)st; if (r.design == "-") r.design = ""; if (r.st == prover::REFUTED) { std::string n; q >> n; std::ifstream c(dir + "/certs/" + n); std::stringstream b; b << c.rdbuf(); r.cert = b.str(); } cache[a] = r; } }
  std::ofstream save(dir + "/cache.tsv", std::ios::app); std::mutex sm; size_t serial = cache.size(); auto el0 = el; auto total = [&] { return before + el0(); }; auto mark1 = [&] { if (known1 < 0) { known1 = total(); save << "STAGE1 " << known1 << "\n"; save.flush(); } return known1; };
  // tests all new motifs of a list of (target, loops); afterwards every entry has a result
  auto test = [&](std::vector<std::pair<size_t, Loops>> &L, bool junction, const char *name) {
    size_t first = R.size(); std::vector<size_t> ids(L.size(), (size_t)-1);
    for (size_t z = 0; z < L.size(); z++) { auto mo = fast::cut(T[L[z].first].p, std::set<int>(L[z].second.begin(), L[z].second.end())); std::string key = (mo.shape.root ? "R" : "") + mo.text; if (mo.text.size() > maxlen) { T[L[z].first].bigskip = true; continue; } auto it = idx.find(key); if (it == idx.end()) { Result r; r.text = key; r.id = (int)R.size() + 1; r.loops = (int)L[z].second.size(); r.junction = junction; it = idx.emplace(key, R.size()).first; R.push_back(r); } ids[z] = it->second; }
    std::atomic<size_t> nx{first}; std::atomic<bool> stop{false}; std::vector<std::thread> th; for (int q = 0; q < nt; q++) th.emplace_back([&] { for (size_t z; !stop && (z = nx++) < R.size();) { Result &r = R[z]; { auto it = cache.find(r.text); if (it != cache.end()) { int id = r.id, lo = r.loops; bool ju = r.junction; r = it->second; r.id = id; r.loops = lo; r.junction = ju; continue; } } if (slice > 0 && el0() > slice) { stop = true; break; } prover::Prover p(m, r.text, (unsigned)std::hash<std::string>()(r.text), lim); r.st = p.run(steps); r.sec = p.elapsed(); if (r.st == prover::REFUTED) { r.leaves = p.leaves; r.rivals = p.used; r.cert = p.certificate(); } else if (r.st == prover::DESIGNED) { r.design = p.design; r.margin = p.designMargin; }
      std::lock_guard<std::mutex> l(sm); std::string n = "-"; if (r.st == prover::REFUTED) { n = "c" + std::to_string(++serial) + ".part"; std::ofstream c(dir + "/certs/" + n); c << r.cert; } save << r.text << " " << (int)r.st << " " << r.leaves << " " << r.rivals << " " << r.sec << " " << r.margin << " " << (r.design.empty() ? "-" : r.design) << " " << n << "\n"; } });
    for (auto &h : th) h.join(); if (stop) { save << "TIME " << el0() << "\n"; save.close(); std::exit(75); } long c[3] = {0, 0, 0}; for (size_t z = first; z < R.size(); z++) c[R[z].st]++;
    for (size_t z = first; z < R.size(); z++) if (R[z].st == prover::REFUTED) { std::ofstream f(dir + "/certs/" + std::to_string(R[z].id) + ".tree"); f << R[z].cert; }
    for (size_t z = 0; z < L.size(); z++) if (ids[z] != (size_t)-1 && R[ids[z]].st == prover::REFUTED) { Target &t = T[L[z].first]; t.bad.push_back(L[z].second); t.motif.push_back(R[ids[z]].id); }
    std::printf("%s: %zu new motifs: %ld refuted, %ld designable, %ld undecided; %.0f s\n", name, R.size() - first, c[prover::REFUTED], c[prover::DESIGNED], c[prover::TIMEOUT], total()); std::fflush(stdout); };
  auto clean = [&](const Target &t, const Loops &s) { for (auto &b : t.bad) if (contains(s, b)) return false; return true; };
  double s1 = 0;
  for (int k = 1; k <= std::max(k1, K2); k++) { int stage = k <= k1 ? 1 : 2; std::vector<std::pair<size_t, Loops>> L;
    if (k == k1 + 1) { s1 = mark1(); size_t n1 = 0; for (auto &t : T) n1 += t.stage > 0; std::printf("stage 1: %zu of %zu targets refuted\n", n1, T.size()); if (!K2) break; }
    for (size_t z = 0; z < T.size(); z++) { Target &t = T[z]; if (stage == 2 && t.stage) { t.cur.clear(); continue; } for (auto &s : t.cur) if (clean(t, s)) L.push_back({z, s}); }
    test(L, false, (std::string("loops ") + std::to_string(k)).c_str());
    for (auto &t : T) { if (!t.stage && !t.bad.empty()) t.stage = stage; std::set<Loops> nx; for (auto &s : t.cur) if (clean(t, s)) for (int a : s) for (int b : t.nb[a]) if (!std::binary_search(s.begin(), s.end(), b)) { Loops u = s; u.insert(std::lower_bound(u.begin(), u.end(), b), b); nx.insert(u); } t.cur.assign(nx.begin(), nx.end()); } }
  if (K2 <= k1) { s1 = mark1(); size_t n1 = 0; for (auto &t : T) n1 += t.stage > 0; std::printf("stage 1: %zu of %zu targets refuted\n", n1, T.size()); }
  if (K2 && J) { std::vector<std::pair<size_t, Loops>> L;
    for (size_t z = 0; z < T.size(); z++) { Target &t = T[z]; if (t.stage) continue; std::set<Loops> S; for (auto &x : t.kids) { int c = x.first; if (c < 0 || x.second.size() < 2) continue; Loops a = x.second; a.push_back(c); std::sort(a.begin(), a.end()); if (a.size() <= 9) { S.insert(a); Loops b = a; b.push_back(t.parent[c]); std::sort(b.begin(), b.end()); S.insert(b); }
        for (int b : x.second) { Loops r{c}; for (int q = b;;) { r.push_back(q); auto it = t.kids.find(q); if (it == t.kids.end() || it->second.size() != 1) break; q = it->second[0]; auto i2 = t.kids.find(q); if (i2 != t.kids.end() && i2->second.size() > 1) break; } if (r.size() <= 14) { std::sort(r.begin(), r.end()); S.insert(r); } } }
      for (auto &s : S) if ((int)s.size() > K2 && clean(t, s)) L.push_back({z, s}); }
    test(L, true, "junction motifs"); for (auto &t : T) if (!t.stage && !t.bad.empty()) t.stage = 3; }
  std::ofstream f(dir + "/motifs.tsv"); f << "id\tloops\tjunction\tsites\tstatus\tleaves\trivals\tseconds\tmargin\tmotif\tdesign\n"; const char *nm[3] = {"refuted", "designable", "undecided"}; for (auto &r : R) f << r.id << "\t" << r.loops << "\t" << r.junction << "\t" << r.text.size() - (r.text[0] == 'R') << "\t" << nm[r.st] << "\t" << r.leaves << "\t" << r.rivals << "\t" << r.sec << "\t" << r.margin << "\t" << r.text << "\t" << r.design << "\n";
  std::ofstream h(dir + "/structures.tsv"); h << "id\tlength\tstage\tmotifs\tskipped_long_motifs\n"; size_t c[4] = {0, 0, 0, 0}; for (auto &t : T) { c[t.stage]++; h << t.id << "\t" << t.p.size() << "\t" << t.stage << "\t"; for (size_t i = 0; i < t.motif.size(); i++) h << (i ? "," : "") << t.motif[i]; h << "\t" << t.bigskip << "\n"; }
  std::printf("targets %zu: refuted with at most %d loops %zu, with 4 to %d loops %zu, with junction motifs %zu; not refuted %zu; stage 1 %.0f s, total %.0f s\n", T.size(), k1, c[1], std::max(k1, K2), c[2], c[3], c[0], s1, total());
  save.close(); std::remove((dir + "/cache.tsv").c_str()); for (size_t k = 1; k <= serial; k++) std::remove((dir + "/certs/c" + std::to_string(k) + ".part").c_str());
}

// Structural diagnostics for the four models.
//
// Part 1 (census): for every structure with at most nmax sites and at least
// three pairs, the set of all designs is computed exactly.  The letter families
// (AU against CG) of the pairs form a Boolean relation.  A relation that is
// neither closed under majority (2-SAT) nor under x+y+z (affine) is a genuine
// three-way constraint.
//
// Part 2 (clause gadget): the truth table that the target of the single clause
// (x, y, z) imposes on the orientations of the three variable bridges.  Rows
// without a design are refuted by validated rivals and a SAT solver, the others
// are confirmed by the exact interval program.
#include "certify.hpp"

static void gen(int n, std::string& s, int open, std::vector<std::string>& out, int theta, int minpairs = 3) {
  if ((int)s.size() == n) { if (!open) { auto p = partners(s); int c = 0; bool ok = true; for (int i = 0; i < n; i++) if (p[i] > i) { c++; if (p[i] - i <= theta) ok = false; } if (ok && c >= minpairs) out.push_back(s); } return; }
  int left = n - s.size(); if (open > left) return;
  s += '.'; gen(n, s, open, out, theta, minpairs); s.back() = '('; gen(n, s, open + 1, out, theta, minpairs); s.pop_back();
  if (open) { s += ')'; gen(n, s, open - 1, out, theta, minpairs); s.pop_back(); }
}

// All family vectors of designs.  In the Watson-Crick models the first letter is
// A or C by symmetry.  The wobble models have the single symmetry A<->C, U<->G,
// so there the first letter is A or U, and target pairs may also be GU; only
// designs with Watson-Crick target pairs contribute a family vector.
static std::set<int> families(const Model& m, const std::string& t, long& designs, bool balanced, bool first_only = false) {
  auto p = partners(t); int n = t.size(); std::vector<std::pair<int,int>> arcs; std::vector<int> dots; for (int i = 0; i < n; i++) { if (p[i] > i) arcs.push_back({i, p[i]}); if (p[i] < 0) dots.push_back(i); }
  std::vector<int> w(n, 4), set(n, 0); std::set<int> out; designs = 0; Solver S; bool wob = m.w[2][3] > 0;
  auto first = [&](int a) { return wob ? (a == 0 || a == 3) : a < 2; };
  std::vector<std::vector<std::pair<int,int>>> riv; std::vector<std::vector<std::pair<int,int>>> del;
  auto killed = [&]() { for (size_t r = riv.size(); r-- > 0;) { int s = 0; bool ok = true; for (auto& a : riv[r]) { if (!set[a.first] || !set[a.second]) { ok = false; break; } int q = m.w[w[a.first]][w[a.second]]; if (!q) { ok = false; break; } s += q; } if (!ok) continue; for (auto& a : del[r]) { if (!set[a.first]) { ok = false; break; } s -= m.w[w[a.first]][w[a.second]]; } if (ok && s >= 0) return true; } return false; };
  struct Vr { bool arc; int id, key; }; std::vector<Vr> vs; for (int i = 0; i < (int)arcs.size(); i++) vs.push_back({true, i, arcs[i].first}); for (int i = 0; i < (int)dots.size(); i++) vs.push_back({false, i, dots[i]});
  std::sort(vs.begin(), vs.end(), [](const Vr& a, const Vr& b) { return a.key < b.key; });
  auto rec = [&](auto&& self, size_t k) -> void {
    if (first_only && designs) return;
    if (k == vs.size()) {
      if (S.run(m, w.data(), p)) {
        if (balanced) { int gc = 0, run = 0, mx = 0, last = -1; for (int c : w) { gc += c == 1 || c == 2; run = c == last ? run + 1 : 1; last = c; mx = std::max(mx, run); } if (2 * n > 5 * gc || 5 * gc > 3 * n || mx > 3) return; }
        designs++; int f = 0; bool gu = false; for (int i = 0; i < (int)arcs.size(); i++) { int a = w[arcs[i].first]; if (a + w[arcs[i].second] != 3) gu = true; if (a == 1 || a == 2) f |= 1 << i; } if (gu) return; out.insert(f); out.insert(((1 << arcs.size()) - 1) ^ f);
      } else { auto q = partners(S.trace()); std::vector<std::pair<int,int>> A, D; for (int i = 0; i < n; i++) { if (q[i] > i && p[i] != q[i]) A.push_back({i, q[i]}); if (p[i] > i && q[i] != p[i]) D.push_back({i, p[i]}); } riv.push_back(A); del.push_back(D); }
      return; }
    auto v = vs[k];
    if (v.arc) { for (int a = 0; a < 4; a++) for (int b = 0; b < 4; b++) { if (!m.w[a][b] || (k == 0 && !first(a))) continue; w[arcs[v.id].first] = a; w[arcs[v.id].second] = b; set[arcs[v.id].first] = set[arcs[v.id].second] = 1; if (!killed()) self(self, k + 1); set[arcs[v.id].first] = set[arcs[v.id].second] = 0; } }
    else for (int c = 0; c < 4; c++) { if (k == 0 && !first(c)) continue;
      // consecutive unpaired sites of a design carry one letter (Watson-Crick, theta = 0)
      if (!wob && m.theta == 0 && dots[v.id] > 0 && p[dots[v.id] - 1] < 0 && w[dots[v.id] - 1] != c) continue;
      w[dots[v.id]] = c; set[dots[v.id]] = 1; if (!killed()) self(self, k + 1); set[dots[v.id]] = 0; } };
  rec(rec, 0); return out;
}
static bool maj(const std::set<int>& R) { for (int a : R) for (int b : R) for (int c : R) if (!R.count((a & b) | (a & c) | (b & c))) return false; return true; }
static bool aff(const std::set<int>& R) { for (int a : R) for (int b : R) for (int c : R) if (!R.count(a ^ b ^ c)) return false; return true; }

static void census(const char* name, const Model& m, int nmax, bool balanced) {
  long tot = 0, des = 0, gu = 0, n2 = 0, na = 0, nn = 0; std::vector<std::string> ex;
  for (int n = 6; n <= nmax; n++) { std::vector<std::string> ts; std::string s; gen(n, s, 0, ts, m.theta);
    for (auto& t : ts) { long d; tot++; auto R = families(m, t, d, balanced); if (!d) continue; des++; if (R.empty()) { gu++; continue; } bool a = maj(R), b = aff(R); n2 += !a; na += !b; if (!a && !b) { nn++; if (ex.size() < 3) { std::string q; int k = std::count(t.begin(), t.end(), '('); for (int f : R) { std::string x; for (int i = 0; i < k; i++) x += '0' + (f >> i & 1); q += " " + x; } ex.push_back(t + "  families{" + q + " }"); } } } }
  printf("census %-22s n<=%d: structures=%ld designable=%ld not-2SAT=%ld not-affine=%ld neither=%ld only-with-GU-target-pairs=%ld\n", name, nmax, tot, des, n2, na, nn, gu); for (auto& e : ex) printf("    %s\n", e.c_str()); fflush(stdout);
}

static void truth(const char* name, const std::string& kind, int theta, Params P, bool wob) {
  auto W = load("windows.txt"); Formula f{3, {{0, 1, 2}}}; Layout L(f); Build B; B.theta = theta; B.K = theta ? theta + 3 : 3; B.P = P; B.ext = B.cluster(); auto sp0 = L.spine(); Ln sp = B.line(sp0);
  Cnf C(B, wob); Gen G{C, W, theta ? "1" : "0", B.K}; G.line(sp, &B.ext); G.swaps(sp); auto part = partners(B.t); Model M = make_model(kind, theta);
  int pos[3]; for (auto& e : sp) if (e.br) for (int v = 0; v < 3; v++) if (e.id == L.V(v)) pos[v] = e.p;
  printf("clause gadget %-12s sites=%zu rivals=%ld  (x y z)=allowed:", name, B.t.size(), C.rivals); std::string tab; bool ok = true;
  for (int a = 0; a < 8; a++) { std::vector<int> as = {-(2 * B.ext[0] + 1), -(2 * B.ext[0] + 2)}; for (int v = 0; v < 3; v++) { int b = a >> v & 1; as.push_back(b ? 2 * pos[v] + 1 : -(2 * pos[v] + 1)); as.push_back(b ? 2 * pos[v] + 2 : -(2 * pos[v] + 2)); }
    std::vector<int> w; int r = C.solve(as, w); bool d = false; if (r == 1) { for (int i = 0; i < C.n; i++) if (part[i] < 0) w[i] = 0; Solver S; d = S.run(M, w.data(), part); if (!d) ok = false; }
    tab += d ? '1' : '0'; printf(" %d%d%d=%d", a & 1, a >> 1 & 1, a >> 2 & 1, d); fflush(stdout); }
  std::set<int> R; for (int a = 0; a < 8; a++) if (tab[a] == '1') R.insert(a);
  printf("  table=%s 2SAT=%d affine=%d exact=%d\n", tab.c_str(), maj(R), aff(R), ok); fflush(stdout);
}

// Control: the published census of structures with at least one isolated pair, n <= 14
// (178258 structures, 76327 designable, 101931 not).
static void control() {
  Model m = make_model("wc", 0); long tot = 0, des = 0;
  for (int n = 1; n <= 14; n++) { std::vector<std::string> ts; std::string s; gen(n, s, 0, ts, 0, 1);
    for (auto& t : ts) { auto p = partners(t); bool iso = false; for (int i = 0; i < n; i++) if (p[i] > i) { bool in = i + 1 < n && p[i] - 1 > i + 1 && p[i + 1] == p[i] - 1, out = i > 0 && p[i] + 1 < n && p[i - 1] == p[i] + 1; if (!in && !out) iso = true; } if (!iso) continue; long d; tot++; families(m, t, d, false, true); des += d > 0; } }
  printf("control: structures with an isolated pair, n<=14: %ld, designable %ld, undesignable %ld\n", tot, des, tot - des);
}

int main(int argc, char** argv) {
  if (argc > 1 && std::string(argv[1]) == "control") { control(); return 0; }
  int nmax = argc > 1 ? atoi(argv[1]) : 12;
  census("WC theta=0", make_model("wc", 0), nmax, false);
  census("WC theta=1", make_model("wc", 1), nmax, false);
  census("WC theta=2", make_model("wc", 2), nmax, false);
  census("WC theta=3", make_model("wc", 3), nmax, false);
  census("wobble unit", make_model("unit", 0), nmax, false);
  census("wobble weighted", make_model("weighted", 0), nmax, false);
  census("balanced", make_model("wc", 0), nmax, true);
  if (argc > 2) return 0;
  Params P; truth("WC theta=0", "wc", 0, P, false); truth("unit", "unit", 0, P, true); truth("weighted", "weighted", 0, P, false);
  Params Q; Q.r = 1; truth("r=1", "wc", 0, Q, false);
}

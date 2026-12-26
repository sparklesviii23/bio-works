// Stress test of the reduction: NAE-3-SAT formula -> target, exact decision of
// designability, comparison with satisfiability.
//
// Undesignable side: a list of rival structures, each validated from scratch
// (legal exchange, noncrossing, span, at least as many pairs as the target,
// different from the target), is turned into clauses over the letters of all
// sites.  Every design satisfies these clauses, so UNSAT proves that the target
// has no design.  Designable side: the model of the SAT solver is decoded to a
// word and the exact interval program checks that it is a design.
#include "certify.hpp"

int main(int argc, char** argv) {
  // mode: wc0 | unit | weighted | balanced | theta1 | theta2 | theta3
  std::string mode = argv[1]; int count = atoi(argv[2]); int maxsites = atoi(argv[3]); unsigned seed = atoi(argv[4]);
  auto W = load("windows.txt"); std::mt19937 rng(seed);
  Params P; int theta = 0; std::string kind = "wc"; bool wob = false;
  if (mode == "balanced") P.r = 1; else if (mode == "unit") { kind = "unit"; wob = true; } else if (mode == "weighted") kind = "weighted";
  else if (mode.substr(0, 5) == "theta") { theta = atoi(mode.c_str() + 5); P.l = (theta + 3) * (theta + 1) + theta; P.r = theta; P.fill = true; }
  int K = theta + 3; if (!theta) K = 3;
  int sat = 0, uns = 0, bad = 0, done = 0; long rv = 0; size_t big = 0; auto t0 = std::chrono::steady_clock::now(); std::set<std::vector<int>> used; std::map<std::pair<int,int>, size_t> known;
  for (int tries = 0; done < count && tries < 100000; tries++) {
    Formula f; f.n = 1 + rng() % 3; int m = 1 + rng() % 4; for (int i = 0; i < m; i++) f.cl.push_back({(int)(rng() % f.n), (int)(rng() % f.n), (int)(rng() % f.n)});
    auto kn = known.find({f.n, m}); if (kn != known.end() && kn->second > maxsites * 1.02) continue;  // size depends almost only on (vars, clauses)
    int a = nae_solve(f); if (a >= 0 && sat > count / 2 + 2) continue; if (a < 0 && uns > count / 2 + 2) continue;
    std::vector<int> key = {f.n}; for (auto& c : f.cl) key.insert(key.end(), c.begin(), c.end()); if (!used.insert(key).second) continue;
    Layout L(f); Build B; B.theta = theta; B.K = K; B.P = P; B.ext = B.cluster(); auto sp0 = L.spine(); Ln sp = B.line(sp0);
    if (mode == "balanced") { int pad = B.t.size() / 24 + 2; std::string s; // shift by the padding: rebuild with prefix
      Build B2; B2.theta = 0; B2.K = 3; B2.P = P; B2.t = std::string(3 * pad, '(') + std::string(3 * pad, ')'); P.pad = pad; B2.ext = B2.cluster(); sp = B2.line(sp0); B = B2; }
    known[{f.n, m}] = B.t.size();
    if ((int)B.t.size() > maxsites) { P.pad = 0; continue; }
    // the target string equals the one of the generator that writes the words
    Render R; R.p = P; std::vector<int> o, s; if (a >= 0) labels(L, a, o, s); else { o.assign(L.E, 0); s.assign(L.E, 0); }
    R.orient = [&](int id) { return id < 0 ? (int)(rng() & 1) : o[id]; }; R.flip = [&](int id) { return id < 0 ? (int)(rng() & 1) : s[id]; }; R.build(sp0);
    if (R.t != B.t) { fprintf(stderr, "generator mismatch\n"); return 8; }
    Cnf C(B, wob); Gen G{C, W, theta ? "1" : "0", K}; G.line(sp, &B.ext); G.swaps(sp);
    std::vector<int> w; int res = C.solve({}, w); bool ok = res == (a >= 0); std::string note;
    auto part = partners(B.t); Solver S; Model M = make_model(kind, theta);
    if (a >= 0 && ok) {
      auto v = enc(R.w); bool d1 = S.run(M, v.data(), part); ok = ok && d1; note += d1 ? " assignment-word:design" : " assignment-word:RIVAL";
      if (mode == "balanced") { int gc = 0, run = 0, mx = 0, last = -1; for (int c : v) { gc += c == 1 || c == 2; run = c == last ? run + 1 : 1; last = c; mx = std::max(mx, run); } bool b = 2 * (int)v.size() <= 5 * gc && 5 * gc <= 3 * (int)v.size() && mx <= 3; ok = ok && b; note += b ? " balanced" : " UNBALANCED"; }
      // the word found by the SAT solver, normalized so that the exterior sites carry A (automorphism of Watson-Crick pairing)
      if (mode != "balanced") { int q = w[B.ext[0]]; static const int perm[4][4] = {{0,1,2,3},{1,0,3,2},{2,3,0,1},{3,1,2,0}}; for (int& c : w) c = perm[q][c];
        for (int i = 0; i < C.n; i++) if (part[i] < 0) w[i] = 0; bool d2 = S.run(M, w.data(), part); ok = ok && d2; note += d2 ? " solver-word:design" : " solver-word:RIVAL"; }
    }
    if (a < 0 && ok) { // random labellings must have rivals
      auto v = enc(R.w); bool d = S.run(M, v.data(), part); ok = ok && !d; note += d ? " labelled-word:DESIGN" : " labelled-word:rival"; }
    (a >= 0 ? sat : uns)++; done++; bad += !ok; rv += C.rivals; big = std::max(big, B.t.size());
    printf("%s vars=%d clauses=%d sites=%zu NAE=%s solver=%s rivals=%ld%s %s\n", mode.c_str(), f.n, m, B.t.size(), a >= 0 ? "sat" : "unsat", res == 1 ? "sat" : res == 0 ? "unsat" : "error", C.rivals, note.c_str(), ok ? "ok" : "DISAGREE"); fflush(stdout);
    P.pad = 0;
  }
  printf("SUMMARY %s instances=%d satisfiable=%d unsatisfiable=%d disagreements=%d rivals=%ld largest=%zu time=%.0fs\n", mode.c_str(), done, sat, uns, bad, rv, big, std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count());
  return bad != 0;
}

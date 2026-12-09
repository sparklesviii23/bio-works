// Exact models for combinatorial RNA designability.
// Letters: 0=A 1=C 2=G 3=U.
#pragma once
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

struct Model {
  std::string name;
  int w[4][4];
  int theta;
};

inline Model make_model(const std::string& kind, int theta) {
  Model m;
  m.name = kind + " theta=" + std::to_string(theta);
  std::memset(m.w, 0, sizeof m.w);
  int wc = 1, gu = 0;
  if (kind == "wc") { wc = 1; gu = 0; }
  else if (kind == "unit") { wc = 1; gu = 1; }
  else if (kind == "weighted") { wc = 2; gu = 1; }
  else { std::fprintf(stderr, "unknown model %s\n", kind.c_str()); std::exit(2); }
  m.w[0][3] = m.w[3][0] = wc;
  m.w[1][2] = m.w[2][1] = wc;
  m.w[2][3] = m.w[3][2] = gu;
  m.theta = theta;
  return m;
}

inline std::vector<int> partners(const std::string& t) {
  std::vector<int> p(t.size(), -1), st;
  for (int i = 0; i < (int)t.size(); i++) {
    if (t[i] == '(') st.push_back(i);
    else if (t[i] == ')') { int j = st.back(); st.pop_back(); p[i] = j; p[j] = i; }
  }
  return p;
}

// Interval dynamic program.  Each legal arc scores weight*N, plus 1 when it is
// not a target arc, with N > n.  The target is the unique optimum if and only
// if the maximum equals N*score(T).
struct Solver {
  int n = 0;
  std::vector<int> f;  // f[i*(n+1)+j]: best on [i,j)
  std::vector<int> part;
  const Model* m = nullptr;
  const int* w = nullptr;
  int N = 0;
  int target = 0;
  int arc(int i, int j) const {
    int s = m->w[w[i]][w[j]];
    if (!s || j - i <= m->theta) return -1;
    return s * N + (part[i] == j ? 0 : 1);
  }
  // returns true iff the word designs the target
  bool run(const Model& mod, const int* word, const std::vector<int>& p) {
    m = &mod; w = word; part = p; n = (int)p.size(); N = n + 1;
    target = 0;
    for (int i = 0; i < n; i++) if (p[i] > i) {
      int s = mod.w[word[i]][word[p[i]]];
      if (!s || p[i] - i <= mod.theta) return false;
      target += s * N;
    }
    int W = n + 1;
    f.assign((size_t)W * W, 0);
    for (int i = n - 1; i >= 0; i--) {
      int* fi = &f[(size_t)i * W];
      const int* fi1 = &f[(size_t)(i + 1) * W];
      for (int j = i + 1; j <= n; j++) fi[j] = fi1[j];
      for (int k = i + 1; k < n; k++) {
        int a = arc(i, k);
        if (a < 0) continue;
        int base = a + fi1[k];
        const int* fk = &f[(size_t)(k + 1) * W];
        for (int j = k + 1; j <= n; j++) { int v = base + fk[j]; if (v > fi[j]) fi[j] = v; }
      }
    }
    return f[n] == target;
  }
  // one optimal structure of the perturbed score (a rival when run() is false)
  std::string trace() const {
    std::string s(n, '.');
    std::vector<std::pair<int,int>> st{{0, n}};
    int W = n + 1;
    while (!st.empty()) {
      auto [i, j] = st.back(); st.pop_back();
      if (i >= j) continue;
      int v = f[(size_t)i * W + j];
      if (v == 0) continue;
      if (v == f[(size_t)(i + 1) * W + j]) { st.push_back({i + 1, j}); continue; }
      for (int k = i + 1; k < j; k++) {
        int a = arc(i, k);
        if (a >= 0 && a + f[(size_t)(i + 1) * W + k] + f[(size_t)(k + 1) * W + j] == v) {
          s[i] = '('; s[k] = ')';
          st.push_back({i + 1, k}); st.push_back({k + 1, j});
          break;
        }
      }
    }
    return s;
  }
};

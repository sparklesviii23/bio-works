// Exact searches for Section 6 (strict Watson-Crick pairs, theta = 0).
//
//   balanced_census census N L
//       All motif-free targets with at most N sites, no isolated pair, no block
//       of more than three unpaired sites, and hairpin loops of at least L sites.
//       Prints each target that has a design but no balanced design (NOBAL), or
//       balanced designs only with run above three (NORUN).
//   balanced_census siblings K P
//       All arrays of K adjacent hairpins with stems of 2..P pairs and loops of
//       1..3 sites, one order for each multiset. Prints a balanced design with
//       run at most three for each array, or FAIL if the sampler finds none.
//
// In a design all unpaired sites of a face carry one letter (same_face_dots_equal),
// so the census over one letter per face is exhaustive. Uniqueness is decided by
// an interval program that counts optimal structures, with the count capped at 2.
//
// Build: c++ -O2 -std=c++17 balanced_census.cpp -o balanced_census
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <functional>
#include <random>
#include <string>
#include <vector>
using namespace std;

static const char *LETTERS = "ACGU";  // the complement of x is 3 - x

static bool designs(const vector<int> &w, int pairs) {
  int n = w.size();
  vector<vector<int>> best(n + 2, vector<int>(n + 2, 0)), count(n + 2, vector<int>(n + 2, 1));
  for (int len = 1; len <= n; len++)
    for (int i = 0; i + len <= n; i++) {
      int j = i + len, m = best[i + 1][j], c = count[i + 1][j];
      for (int k = i + 1; k < j; k++)
        if (w[i] + w[k] == 3) {
          int v = 1 + best[i + 1][k] + best[k + 1][j];
          if (v > m) m = v, c = 0;
          if (v == m) c = min(2, c + count[i + 1][k] * count[k + 1][j]);
        }
      best[i][j] = m, count[i][j] = c;
    }
  return best[0][n] == pairs && count[0][n] == 1;
}

struct Target {
  vector<int> mate, face, left;
  int faces = 1;
  explicit Target(const string &s) : mate(s.size(), -1), face(s.size(), 0) {
    vector<int> open, inside{0};
    for (int i = 0; i < (int)s.size(); i++) {
      if (s[i] == '(') {
        open.push_back(i), inside.push_back(faces++), left.push_back(i);
      } else if (s[i] == ')') {
        mate[i] = open.back(), mate[open.back()] = i;
        open.pop_back(), inside.pop_back();
      } else {
        face[i] = inside.back();
      }
    }
  }
};

static bool eligible(const string &s, int loop) {
  Target t(s);
  int n = s.size();
  if (t.left.empty() || s.find("....") != string::npos) return false;
  for (int i : t.left) {
    int j = t.mate[i];
    bool outer = i > 0 && j + 1 < n && t.mate[i - 1] == j + 1;
    bool inner = i + 1 < j - 1 && t.mate[i + 1] == j - 1;
    if (!outer && !inner) return false;
    if (j - i - 1 < loop) return false;
  }
  for (int f = -1; f < n; f++) {  // f = -1 is the exterior face
    if (f >= 0 && t.mate[f] <= f) continue;
    int degree = f >= 0, dots = 0, end = f < 0 ? n : t.mate[f];
    for (int i = f + 1; i < end;)
      if (t.mate[i] > i) degree++, i = t.mate[i] + 1;
      else dots++, i++;
    if (degree > 4 || (degree > 2 && dots)) return false;
  }
  return true;
}

static void measure(const vector<int> &w, bool &balanced, int &run) {
  int n = w.size(), gc = 0, r = 0;
  run = 0;
  for (int i = 0; i < n; i++) {
    gc += w[i] == 1 || w[i] == 2;
    r = i && w[i] == w[i - 1] ? r + 1 : 1;
    run = max(run, r);
  }
  balanced = 2 * n <= 5 * gc && 5 * gc <= 3 * n;
}

static void census(int N, int loop) {
  for (int n = 2; n <= N; n++) {
    int total = 0, designable = 0, nobal = 0, norun = 0;
    string s;
    function<void(int)> grow = [&](int depth) {
      if (depth > n - (int)s.size()) return;
      if ((int)s.size() < n) {
        s += '.', grow(depth);
        s.back() = '(', grow(depth + 1);
        if (depth) s.back() = ')', grow(depth - 1);
        s.pop_back();
        return;
      }
      if (!eligible(s, loop)) return;
      total++;
      Target t(s);
      vector<int> dotted;
      for (int i = 0; i < n; i++)
        if (t.mate[i] < 0) dotted.push_back(t.face[i]);
      sort(dotted.begin(), dotted.end());
      dotted.erase(unique(dotted.begin(), dotted.end()), dotted.end());
      int p = t.left.size();
      bool any = false, bal = false, both = false;
      for (long long z = 0; z < 1LL << 2 * (p + dotted.size()) && !both; z++) {
        vector<int> w(n), letter(t.faces);
        for (int i = 0; i < p; i++) {
          w[t.left[i]] = z >> 2 * i & 3;
          w[t.mate[t.left[i]]] = 3 - w[t.left[i]];
        }
        for (int i = 0; i < (int)dotted.size(); i++) letter[dotted[i]] = z >> 2 * (p + i) & 3;
        for (int i = 0; i < n; i++)
          if (t.mate[i] < 0) w[i] = letter[t.face[i]];
        bool b;
        int run;
        measure(w, b, run);
        if (any && (!b || (bal && run > 3))) continue;  // gives no new information
        if (!designs(w, p)) continue;
        any = true;
        bal = bal || b;
        both = b && run <= 3;
      }
      designable += any;
      if (any && !bal) nobal++, printf("NOBAL %d %s\n", n, s.c_str());
      if (bal && !both) norun++, printf("NORUN %d %s\n", n, s.c_str());
    };
    grow(0);
    printf("n=%d eligible=%d designable=%d nobal=%d norun=%d\n", n, total, designable, nobal, norun);
    fflush(stdout);
  }
}

static void siblings(int K, int P) {
  vector<pair<int, int>> hairpin;
  for (int p = 2; p <= P; p++)
    for (int m = 1; m <= 3; m++) hairpin.push_back({p, m});
  mt19937 rng(1);
  vector<int> pick(K, 0);
  int total = 0, fail = 0;
  while (true) {
    string s;
    for (int k : pick)
      s += string(hairpin[k].first, '(') + string(hairpin[k].second, '.') + string(hairpin[k].first, ')');
    Target t(s);
    int n = s.size();
    bool found = false;
    for (int trial = 0; trial < 400000 && !found; trial++) {
      vector<int> w(n), outer{0, 1, 2, 3};
      shuffle(outer.begin(), outer.end(), rng);
      int next = 0;
      for (int i = 0; i < n; i++) {
        if (t.mate[i] > i) {
          if (i && t.mate[i - 1] == t.mate[i] + 1) do w[i] = rng() & 3; while (w[i] == 3 - w[i - 1]);
          else w[i] = outer[next++];
          w[t.mate[i]] = 3 - w[i];
        } else if (t.mate[i] < 0) {
          if (t.mate[i - 1] < 0) w[i] = w[i - 1];
          else do w[i] = rng() & 3; while (w[i] == w[i - 1] || w[i] == 3 - w[i - 1]);
        }
      }
      bool b;
      int run;
      measure(w, b, run);
      if (b && run <= 3 && designs(w, t.left.size())) {
        found = true;
        string word;
        for (int x : w) word += LETTERS[x];
        printf("%s %s\n", s.c_str(), word.c_str());
      }
    }
    total++;
    if (!found) fail++, printf("FAIL %s\n", s.c_str());
    int k = K - 1;
    while (k >= 0 && ++pick[k] == (int)hairpin.size()) k--;
    if (k < 0) break;
    for (int j = k + 1; j < K; j++) pick[j] = pick[k];
  }
  printf("K=%d P=%d arrays=%d failures=%d\n", K, P, total, fail);
}

int main(int argc, char **argv) {
  if (argc == 4 && string(argv[1]) == "census") census(atoi(argv[2]), atoi(argv[3]));
  else if (argc == 4 && string(argv[1]) == "siblings") siblings(atoi(argv[2]), atoi(argv[3]));
  else return fprintf(stderr, "usage: balanced_census census N L | siblings K P\n"), 2;
}

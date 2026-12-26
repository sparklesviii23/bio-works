// Cross-check of the cubic recurrence.
//   cubic_test PAR brute SEED PER_N      all structures by enumeration, n = 8..16, bounds B = 0, 2, 5, 6, 7, n
//   cubic_test PAR ref SEED COUNT N      against the quartic reference program, long words, B = 30 and B = n
//   cubic_test PAR gold FILE             RNAfold reference output: word, structure, energy; B = 30
// Author: Pomirleanu Vlad-Andrei
#include "cubic.hpp"
#include <functional>
#include <random>
using namespace cubic;

static int biggest(const std::vector<int> &p) {  // unpaired sites in the largest interior loop
  int r = 0, n = (int)p.size();
  for (int i = 0; i < n; i++) if (p[i] > i) {
    int br = 0, u = 0;
    for (int k = i + 1; k < p[i];) if (p[k] > k) { br++; k = p[k] + 1; } else { u++; k++; }
    if (br == 1) r = std::max(r, u);
  }
  return r;
}
static void all(const Word &w, const std::function<void(const std::vector<int> &)> &f) {
  // every structure once: choose the state of the first open site; `todo` holds the open intervals
  int n = (int)w.size();
  std::vector<int> p(n, -1);
  std::function<void(std::vector<std::pair<int, int>>)> go = [&](std::vector<std::pair<int, int>> todo) {
    while (!todo.empty() && todo.back().first >= todo.back().second) todo.pop_back();
    if (todo.empty()) { f(p); return; }
    auto [a, b] = todo.back(); todo.pop_back();
    auto t = todo; t.push_back({a + 1, b}); go(t);
    for (int c = a + 4; c < b; c++) if (TYPE[w[a]][w[c]] >= 0) {
      p[a] = c; p[c] = a;
      auto u = todo; u.push_back({c + 1, b}); u.push_back({a + 1, c}); go(u);
      p[a] = p[c] = -1;
    }
  };
  go({{0, n}});
}

int main(int argc, char **argv) {
  if (argc < 4) return 2;
  Params P(argv[1]); ExpTable X; std::string mode = argv[2];
  long bad = 0, words = 0, structs = 0; double worst = 0;
  if (mode == "brute") {
    std::mt19937_64 r(std::atoi(argv[3])); int per = std::atoi(argv[4]);
    for (int n = 8; n <= 16; n++) for (int t = 0; t < per; t++) {
      Word w(n); bool gc = t % 2;
      for (auto &c : w) c = gc ? (r() % 5 ? 1 + r() % 2 : 3 * (r() % 2)) : r() % 4;
      Model m(P); words++;
      std::vector<int> bs = {0, 2, 5, 6, 7, n};
      std::vector<int> mfe(bs.size(), INF); std::vector<unsigned long long> cnt(bs.size(), 0); std::vector<double> z(bs.size(), 0);
      all(w, [&](const std::vector<int> &p) {
        int e = evalSS(m, w, p), l = biggest(p); structs++;
        for (size_t k = 0; k < bs.size(); k++) if (l <= bs[k]) { mfe[k] = std::min(mfe[k], e); cnt[k]++; z[k] += X(e); }
      });
      for (size_t k = 0; k < bs.size(); k++) {
        double zz = total(m, w, Real{X}, bs[k]); worst = std::max(worst, std::fabs(zz / z[k] - 1));
        if (total(m, w, MinPlus(), bs[k]) != mfe[k] || total(m, w, Count(), bs[k]) != cnt[k] || std::fabs(zz / z[k] - 1) > 1e-11) { bad++; std::printf("MISMATCH n=%d %s B=%d\n", n, str(w).c_str(), bs[k]); }
      }
    }
    std::printf("brute force n=8..16: %ld words, %ld structures, 6 loop bounds each (min, count, Z): %ld mismatches, largest relative error of Z %.1e\n", words, structs, bad, worst);
  } else if (mode == "ref") {
    std::mt19937_64 r(std::atoi(argv[3])); int c = std::atoi(argv[4]), n = std::atoi(argv[5]); long differ = 0;
    for (int t = 0; t < c; t++) {
      Word w(n);
      // long A-rich stretches make large interior loops relevant
      for (int i = 0; i < n; i++) w[i] = t % 2 && i % (n / 2) > 12 ? (r() % 12 ? 0 : r() % 4) : r() % 4;
      words++;
      int e[2];
      for (int q = 0; q < 2; q++) {
        int B = q ? n : 30; Model m(P, 2, B);
        int x = total(m, w, MinPlus(), B), y = Fold<BestTwo>(m, w, BestTwo()).total().a;
        double a = total(m, w, Real{X}, B), b = Fold<Boltz>(m, w, Boltz{X}).total();
        worst = std::max(worst, std::fabs(a / b - 1)); e[q] = x;
        if (x != y || std::fabs(a / b - 1) > 1e-10) { bad++; std::printf("MISMATCH %s B=%d %d %d\n", str(w).c_str(), B, x, y); }
      }
      differ += e[0] != e[1];
    }
    std::printf("reference program n=%d: %ld words, B=30 and B=n: %ld mismatches, largest relative error of Z %.1e; B=30 misses the optimum for %ld words\n", n, words, bad, worst, differ);
  } else {
    std::ifstream in(argv[3]); std::string line, w;
    while (std::getline(in, line)) {
      if (line.empty() || line[0] == '>') continue;
      if (std::isalpha((unsigned char)line[0])) { w = line; continue; }
      size_t q = line.find(" ("); if (q == std::string::npos || w.empty()) continue;
      int e = (int)std::lround(100 * std::atof(line.c_str() + q + 2)); Model m(P, 2, 30); words++;
      int x = total(m, parseWord(w), MinPlus(), 30);
      if (x != e) { bad++; std::printf("MISMATCH %s: %d, RNAfold %d\n", w.c_str(), x, e); }
      w.clear();
    }
    std::printf("RNAfold reference output: %ld words, %ld mismatches\n", words, bad);
  }
  return bad != 0;
}

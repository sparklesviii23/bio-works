// Lists of strict words of motifs, shared by strict_words.cpp and lib_anneal.cpp.        Author: Pomirleanu Vlad-Andrei
// Loops of a target are named by their closing left site, -1 = exterior loop.  A list of loops is written "204-214,220": every loop closed in a range.
// A word of a motif is written in the order of the sites of fast::cut.
#pragma once
#include "motif.hpp"
#include <atomic>
#include <mutex>
#include <sstream>
#include <thread>
namespace strict {
using namespace ft;
inline std::set<int> loops(const std::string &s, const std::vector<int> &t) {
  std::set<int> r; std::stringstream ss(s); std::string q;
  while (std::getline(ss, q, ',')) {
    size_t d = q.find('-', 1); int a = std::atoi(q.c_str()), b = d == std::string::npos ? a : std::atoi(q.c_str() + d + 1);
    for (int i = a; i <= b; i++) if (i < 0 || (i < (int)t.size() && t[i] > i)) r.insert(i); }
  return r; }
inline std::vector<std::string> read(const std::string &file, size_t len) {
  std::vector<std::string> r; std::ifstream f(file); std::string w; while (f >> w) if (w.size() == len && w.find_first_not_of("ACGU") == std::string::npos) r.push_back(w); return r; }
// energy of the best other structure minus energy of the motif
inline int margin(const Model &m, fast::Folder &f, const fast::Motif &mo, const Word &w) {
  int e = fast::evalMotif(m, w, mo.p, mo.shape); auto r = f.fold(w, mo.shape); return r.a == e ? (r.b >= INF ? 9999 : r.b - r.a) : r.a - e; }
}  // namespace strict

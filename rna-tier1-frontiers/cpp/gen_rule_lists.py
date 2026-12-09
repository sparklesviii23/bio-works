#!/usr/bin/env python3
"""Label vectors of the rule, from the output of rule_search.  Prints label_rule_lists.hpp, or with the argument `lean` the lists of formal/Tier1/Rule.lean.
Writes to the standard output only, so it never overwrites a file that a proof uses.   Author: Pomirleanu Vlad-Andrei"""
import os, re, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
L = {}
for t, d in ((0, 4), (1, 3)):
    for x in subprocess.run([os.path.join(HERE, "rule_search"), str(t), str(d)], capture_output=True, text=True, check=True).stdout.splitlines():
        m = re.match(r"(closed|exterior), (\d) inner helices.*vectors: (.*?)\s+\| uncovered 0$", x)
        if not m: sys.exit("not covered: " + x)
        L[t, m[1] == "exterior", int(m[2])] = m[3].split()
if sys.argv[1:] == ["lean"]:
    for n, t, e in (("ext1", 0, True), ("ext0", 1, True), ("in1", 0, False), ("in0", 1, False)):
        for k in range(1, 6):
            if (t, e, k) in L: print(n, k, "[" + ", ".join("[" + ", ".join(f"(.{v[i]}, .{v[i+1]})" for i in range(0, len(v), 2)) + "]" for v in L[t, e, k]) + "]")
    sys.exit()
h = '// Label vectors found by rule_search (written by gen_rule_lists.py); for a = G exchange C and G.   Author: Pomirleanu Vlad-Andrei\n#pragma once\n#include "label_rule.hpp"\n#include <string>\nnamespace rule {\ninline const std::vector<std::string> &list(bool t0, bool ext, int d) {\n  static const std::vector<std::string> none, T[2][2][6] = {\n'
for t in (0, 1):
    h += "   {\n" + "".join("    {" + ", ".join("{" + ", ".join(f'"{x}"' for x in L.get((t, e, d), [])) + "}" for d in range(6)) + "},\n" for e in (False, True)) + "   },\n"
h += "  };\n  return d < 6 ? T[t0][ext][d] : none;\n}\n"
h += """inline bool pick(bool t0, const State &s, const std::vector<bool> &K, const std::vector<bool> &g, std::vector<Lab> &L) {
  for (auto &x : list(t0, s.a == NONE, (int)K.size())) {
    L.clear();
    for (size_t i = 0; i < x.size(); i += 2) {
      auto f = [&](char c) { int y = (int)std::string("ACGU").find(c); return s.a == G && strong(y) ? comp(y) : y; };
      L.push_back({f(x[i]), f(x[i + 1])});
    }
    if (check(t0, s, K, g, L)) return true;
  }
  return false;
}
}  // namespace rule
"""
print(h, end="")

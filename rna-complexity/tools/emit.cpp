// Prints targets of the reduction, for comparison with the Lean function `reduce`.
// usage: emit
#include "reduction.hpp"
int main() {
  std::vector<Formula> fs = {{1, {{0,0,0}}}, {2, {{0,0,1}}}, {3, {{0,1,2}}}, {3, {{0,0,1},{1,1,2},{2,2,0}}}, {2, {{1,0,0},{0,1,1}}}};
  for (auto& f : fs) { Layout L(f); auto sp = L.spine();
    auto out = [&](Params P) { Render R; R.p = P; R.orient = [](int) { return 0; }; R.flip = [](int) { return 0; }; R.build(sp); return R.t; };
    Params P0, P4; P4.r = 1; printf("%s\n", out(P0).c_str()); P4.pad = out(P4).size() / 24 + 2; printf("%s\n", out(P4).c_str());
    for (int th = 1; th <= 3; th++) { Params Q; Q.l = (th + 3) * (th + 1) + th; Q.r = th; Q.fill = true; printf("%s\n", out(Q).c_str()); } }
}

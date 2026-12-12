# The Shannon Capacity of Living Matter

**Pomirleanu Vlad-Andrei · December 2026**

[Read the paper (PDF)](shannon-living-matter/paper/main.pdf) · [LaTeX source](shannon-living-matter/paper/main.tex) · [Bibliography](shannon-living-matter/paper/refs.bib) · [Citation](shannon-living-matter/CITATION.cff)

The paper studies information storage under DNA folding constraints, dual coding in messenger RNA, thermal folding channels and the genetic code.

## Single-stem DNA capacity

**[EXACT BOUND]** At threshold zero, **1.76264646 < C(0) < 1.94774395 bits per nucleotide**. For every length $n \ge 10{,}000$, at least $3.39320^n/2$ words meet all the constraints. The exact capacity remains open.

The [Round 5 proof](shannon-living-matter/capacity_tightening_r5/CERTIFIED_BOUNDS_R5.md) gives the lower and finite-length bounds. The [Round 4 proof](shannon-living-matter/capacity_tightening_r4/CERTIFIED_BOUNDS_R4.md) gives the upper bound. These independent integer certificates extend the results in the [Lean theorem index](shannon-living-matter/THEOREM_INDEX.md).

## Verify the interval

From this folder, run these two commands sequentially with Python 3.9+ and a C++17 compiler named `c++` supporting unsigned 128-bit integers.

```sh
python3 -I -B shannon-living-matter/capacity_tightening_r5/verify_all_certificates_r5.py
python3 -I -B shannon-living-matter/capacity_tightening_r4/verify_all_certificates_r4.py
```

## Rebuild the paper

```sh
cd shannon-living-matter/paper
tectonic main.tex
```

The [research overview](shannon-living-matter/README.md) lists all five refinements. The [Phase 6 reports](shannon-living-matter-v6/) record the earlier results and corrections. This publication includes the manuscript and integer checks. The full historical Lean workspaces and raw data are separate.

[License](shannon-living-matter/LICENSE)

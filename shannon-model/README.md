# The Shannon Capacity of Living Matter

**Pomirleanu Vlad-Andrei · December 2026**

[Read the paper (PDF)](shannon-living-matter/paper/main.pdf) · [LaTeX source](shannon-living-matter/paper/main.tex) · [Bibliography](shannon-living-matter/paper/refs.bib) · [Citation](shannon-living-matter/CITATION.cff)

The paper studies information storage under DNA folding constraints, dual coding in messenger RNA, thermal folding channels and the genetic code.

## Single-stem DNA capacity

**[EXACT BOUND]** At threshold zero, **1.76277386 < C(0) < 1.94764223 bits per nucleotide**. For every length $n \ge 6{,}655$, at least $3.39349964^n/2$ words meet all the constraints. The exact capacity remains open.

The [Round 9 proof](shannon-living-matter/capacity_tightening_r9/CERTIFIED_BOUNDS_R9.md) gives the lower and finite-length bounds. The [Round 6 proof](shannon-living-matter/capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md) gives the upper bound. These independent integer certificates extend the results in the [Lean theorem index](shannon-living-matter/THEOREM_INDEX.md).

[Issue #1](https://github.com/sparklesviii23/bio-works/issues/1) tracks whether whole-word GC filtering changes the infinite-span capacity. The current bounds include results obtained after the manuscript.

## Verify the interval

From this folder, run these two commands sequentially with Python 3.9+ and a C++17 compiler named `c++` supporting unsigned 128-bit integers.

```sh
python3 -B shannon-living-matter/capacity_tightening_r9/verify_all_certificates_r9.py
python3 -B shannon-living-matter/capacity_tightening_r6/verify_all_certificates_r6.py
```

## Rebuild the paper

```sh
cd shannon-living-matter/paper
tectonic main.tex
```

The [research overview](shannon-living-matter/README.md) lists all nine refinements. The [Phase 6 reports](shannon-living-matter-v6/) record the earlier results and corrections. This publication includes the manuscript and integer checks. The full historical Lean workspaces and raw data are separate.

[License](shannon-living-matter/LICENSE)

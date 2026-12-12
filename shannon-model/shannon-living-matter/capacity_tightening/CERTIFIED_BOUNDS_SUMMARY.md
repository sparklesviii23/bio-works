# Tighter bounds on single-stem DNA capacity

**[EXACT BOUND]** At the manuscript's threshold zero, in bits per nucleotide,

\[
  1.68606390 < \log_2(3.21777602) \le C(0)
  \le \log_2(3.86587) < 1.95079313 .
\]

Both growth factors are exact terminating rationals. The certified interval has width below 0.264730 bits/nt. The proof uses integer arithmetic outside Lean. It leaves the Phase 6 and Phase 3 kernel results intact. No bound on a different channel is changed.

## [EXACT BOUND] Before and after

Each factor in the table is inside a base-two logarithm. The decimal rates are rounded outwards. The lock records how the brief's Phase 5 figures map to the later paper.

| Endpoint | Manuscript factor | New factor | Safe rate before | Safe rate after |
|---|---:|---:|---:|---:|
| Lean lower | 3127943232870404859 / 10¹⁸ | unchanged | 1.645214 | 1.645214 |
| Lean upper | 38973 / 10000 | unchanged | 1.962475 | 1.962475 |
| Best certified lower | 64033713646312613 / 20000000000000000 | 160888801 / 50000000 | 1.678831 | 1.68606390 |
| Best certified upper | 38973 / 10000 | 386587 / 100000 | 1.962475 | 1.95079313 |

The old paper prints the integer lower rate as 1.678832. Its exact logarithm is slightly smaller. The comparison here uses its full fraction.

## What changes in the proof

**Lower.** Use the Phase 6 graph unchanged. The earlier argument charged the worst starting state separately at each defect length. Instead, form the series of good endpoint counts discounted by the proposed growth factor. If this series converged, a single weighted extension inequality would force its value to exceed itself by the positive starting weight. This avoids requiring a single worst state to model different lengths. The result is a limsup statement. It does not assert a uniform count at every length.

A second saving comes from deleting any template that already forces a shorter negative sub-arm. This preserves the avoidance language exactly. Of 2081 templates contributing to the weighted count, only 1476 remain. The verifier checks the nonmonotone loop table explicitly, proves the infinite tail safe for the permitted arm lengths, and verifies both GC exceptions. The stronger run and GGG exclusions are properties of a subset used for the lower proof only.

**Upper.** Check runs and stems through span 17. A dense window construction would index 4¹⁶ contexts. The [Aho–Corasick suffix-link construction](https://cp-algorithms.com/string/aho_corasick.html) retains only prefixes of possible violations. It yields 137,897,345 trie nodes and 118,852,716 reachable rows. Omitting longer stems, the GC test and the quadruplex test is safe in this direction because every admissible word still labels a path. Forty integer iterations define a positive vector. Its quality as an approximation is irrelevant to the proof once every row satisfies the rational inequality.

## [EXACT BOUND] A counterexample to the reported ceiling

For the specific 1757 windows in Phase 6, the verifier proves both

* the restricted admissible language has rate greater than 1.68606390, and
* the proposed ceiling \(h-\mu/\ln 2\) is below 1.68574.

Here \(\mu\) counts all original defect occurrences with multiplicity under the Parry measure, exactly as in `shannon-living-matter-v6/tools/w1_ps.cpp` lines 11–12 and 83–86. A single word can incur several charges for nested defects. The sum of occurrence probabilities does not give the asserted entropy penalty. The contradiction uses a rigorous enclosure of the original expression, independent of the two rounded Phase 6 parameters. The formula as a universal upper bound fails even on the graph used to motivate it.

The valid, narrower obstruction is \(h<1.693959\) for **this fixed graph**. Thus even perfect accounting of its defects cannot yield 1.72. No claim follows about other window sets or the full model. The gap between this graph's entropy and the new lower bound is less than 0.007896 bits/nt.

**[EMPIRICAL ESTIMATE]** Phase 6's reported 1.685721 is a first-moment estimate. The manuscript's extrapolation near 1.91 is also heuristic. Neither value enters the certificates.

## Replay and audit

From this directory, run the following command with Python 3.9 or later and a C++17 compiler named `c++` on PATH.

```sh
python3 -I -B verify_all_certificates.py
```

The Python standard library is sufficient. The script compiles its own embedded integer loop in a temporary directory, with no external library, repository, prebuilt executable, network or solver. The JSON files are data only. Any failed comparison, unexpected recipe, failed compilation or subprocess error gives a nonzero exit. The proof and notation are in [the LaTeX insert](LATEX_THEOREMS_DROPIN.tex).

* `certificates/lower.json` holds the sorted window list and columns in lexicographic order of incident five-letter states. The two tilt columns are restrictions of Phase 6's qL and qH. The new column r witnesses the combined inequality. The digest pins the input, and all mathematical conditions are recomputed. The audit evaluates the full matrix power using nonoverlapping 80-bit integer lanes. No entry exceeds 4³⁶. The logarithm checks use 60 odd powers of the atanh series and bound the whole remainder.
* `certificates/upper.json` gives a deterministic recipe for the witness. The native code rebuilds all transitions and the vector, then checks every row without division. Each weight is in [1, 2³¹], each row sum is at most 2³³, and the final cross products are below 2⁵⁰. All word shifts use unsigned integers of adequate width. The 160 million node guard limits the main arrays to 3.84 GB on the replay platform, including reserved space. Construction and iteration scratch arrays have disjoint lifetimes.
* The isolated replay exited 0 in 37 seconds on Apple silicon. The largest child RSS was 3,234,332,672 bytes. Replacing the lower column with zeros or changing the upper numerator in separate copies gave exit 1 under Python optimization. The insert compiled with cached Tectonic resources and the manuscript's theorem declarations. Only the insert was compiled.

## Manuscript integration

1. Insert the supplied LaTeX after `x:p6` in `paper/main.tex`, replacing the old Barriers paragraph. Keep the six historical phase entries and figure as historical results.
2. Update the abstract, headline table and open question at line 716. Keep separate evidence labels for the Lean interval and the new integer interval. The old assertion about needing all loop lengths to improve the upper bound is unnecessary.
3. Correct the ceiling language in the Phase 6 results and V6-D2 discussion. Treat the quoted estimate as heuristic and retain the graph-specific entropy ceiling. For the loop extension use the integer expression at every missing table entry. The printed natural-log coefficient is rounded.

The original manuscript and prior proof files are unchanged.

# Single-stem DNA capacity at threshold zero | Round 4

**The numerical gap remains open.** Both endpoints improved. The new uniform estimate on long stems also gives an explicit sufficient test for equality in the limit. Two hypotheses in that test remain unproved.

## [EXACT BOUND] Certified interval

\[
 1.76134910 < \log_2(3.39015) \le C(0)
 \le \log_2(3.857708) < 1.94774395 \quad\text{bits/nt}.
\]

| Round | Strict lower | Strict upper | Width of displayed interval |
|---|---:|---:|---:|
| 2 | 1.75475925 | 1.94997636 | 0.19521711 |
| 3 | 1.76109800 | 1.94884041 | 0.18774241 |
| 4 | 1.76134910 | 1.94774395 | 0.18639485 |

The lower endpoint rose by 0.00025110 and the upper fell by 0.00109646 bits/nt relative to Round 3. The displayed width shrank by 0.00134756. The Round 2 value near 1.913 was an **[EMPIRICAL ESTIMATE]**. No part of the proof assumes its accuracy.

The target is the limsup of the base-two log count per letter in the [baseline lock](../capacity_tightening/BASELINE_LOCK.md). The reference source `formal/DNA/SantaLucia.lean` still has SHA-256 `1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789`. This uses the integer extension at every gap, at least three loop letters, a penalty of five only for an outer left A or T, and strict exclusion below zero. The full word must satisfy `RunOK`, `NoGQ`, `HF 0` and inclusive 40–60% GC. There is no symmetry quotient. The proof uses subsets for lower bounds and supersets for upper bounds. The manuscript and prior rounds are unchanged.

## Why the two improvements work

**Lower.** The Round 3 graph has 1,341,463 eleven-letter windows in 14,978 live continuation classes. Its runs, absence of GGG and exclusion of opposite eleven-letter windows imply the run and quadruplex tests and eliminate stems with eleven or more pairs. The integer check retains 2,736,488 templates on 37,367 arms through loop length 390. The new charge counts a shortest terminal violation at the first failed extension. Certain blocks inside its loop would force a smaller violation against the same right arm. Excluding them from the charge is valid because such a witness could never be the selected one.

The checker sweeps the last twenty loop positions from right to left, choosing disjoint tests of lengths three to five. At a selected position distinct forbidden blocks are mutually exclusive. Earlier tests remain in the untouched suffix. This gives an exact subtraction and requires enclosures on both sides of each intermediate column. Longer loops use the earlier span-13 internal test for the rest. The new charge vector passes every row inequality. Separate tilted growth tests at 0.73 on 53,786,079 contexts and 1.55 on the base graph remove the two global GC tails. The lower proof uses a divergent generating series, which suffices for the stated limsup.

**Upper.** Round 3 included only part of span 19. The new relaxation includes every negative stem through span 19 and every four-run. It leaves out GC and quadruplex constraints. The verifier regenerates 297,031,500 distinct minimal forbidden words. The normalized first-failure equations from [Round 3](../capacity_tightening_r3/LATEX_THEOREMS_DROPIN_R3.tex) enclose the growth factor after 14 passes. Short overlaps use suffix sums through length twelve. Longer overlaps use 544,279,123 intervals of destinations in lexicographic order. The program infers twelve initial letters from the bucket and encodes each such interval with a two-byte offset and length field. It checks that no escape encoding was needed. This avoids the 19,666,073,392 bytes required for four 32-bit transitions at each proper-prefix trie node.

**[EXACT BOUND] Limits of these two languages.** The full span-19 relaxation has growth factor in \([3.857450,3.857708]\), so its entropy exceeds 1.94764745. More accurate arithmetic on this relaxation can recover less than 0.00009650 bits/nt. The independent [Round 3 check](../capacity_tightening_r3/verify_all_certificates_r3.py) bounds every admissible sublanguage of the fixed lower graph by \(\log_2(3.4195)<1.77378539\) using only the necessary span-15 test. Even counting both fixed languages perfectly leaves a separation greater than **0.17386206 bits/nt**. This is a limitation of that pair of methods. It says nothing about which endpoint is closer to the true capacity. A universal improvement per memory decade cannot be inferred from these representations.

## [EXACT BOUND] A tail estimate uniform in the past

For any run-safe, stem-safe history \(y\), count distinct words of length \(k\) that would be the whole right arm of a newly ending negative stem. Call the count \(D_k(y)\). The new estimate is
\[
  D_k(y)\le28+2(3.127)^k\qquad(k\ge12).
\]
Each loop length fixes one earlier arm, hence at most one continuation. The 28 short loop lengths contribute at most 28. For distinct remaining continuations the chosen loop lengths must be distinct. Their **sum of squares** is at least the cube of their number divided by three. The energy rule bounds the sum above by a weighted sum over distinct left arms. An integer potential on 14,470,730 twelve-letter histories bounds that sum, including runs and all internal negative stems through span 13. This is why the estimate holds uniformly over histories, without a random-word assumption.

Put \(\rho=3.127\). The discounted count of omitted continuations with more than \(K\) pairs is bounded above by
\[
 T_K(\beta)=\beta\left[
 28\frac{\beta^{-K-1}}{1-1/\beta}
 +2\frac{(\rho/\beta)^{K+1}}{1-\rho/\beta}\right].
\]

| \(\beta\) | \(K\) | Strict upper bound on \(T_K(\beta)\) |
|---:|---:|---:|
| 3.39 | 200 | \(7.8\cdot10^{-6}\) |
| 3.8 | 100 | \(1.21\cdot10^{-7}\) |
| 3.8 | 200 | \(4.14\cdot10^{-16}\) |

These entries bound a discounted count. **They cannot be subtracted from a rate in bits/nt.**

## What would prove equality

Take a deterministic graph obeying the run and quadruplex tests and forbidding all negative stems through **arm length** \(K\), including every relevant loop. Let \(Ar\ge\lambda r\), \(r>0\), and \(R=\max r/\min r\). Delete the whole right arm on a first failure. Relative to the weight of the surviving prefix, each removed endpoint costs at most \(R\). Induction then certifies \(C(0)\ge\log_2\beta\) whenever
\[
  \lambda-\beta\ge R T_K(\beta)
\]
and GC exceptions have exponential growth strictly below \(\beta\). The [proof insert](LATEX_THEOREMS_DROPIN_R4.tex) gives details.

For a **span** cutoff \(S\) one may take the largest \(K\ge11\) satisfying
\(S_K=2K+\lceil30(1.00668)^{224(K-1)-630}\rceil\le S\), when it exists. Then \(T_K(\beta)<121(33/S)^{1/19}\) for \(\beta\ge3.39\), and \(T_K(\beta)<74(33/S)^{1/8}\) for \(\beta\ge3.8\). This conservative conversion gives \(S_{11}=1{,}356{,}274\) and \(10^{63}<S_{100}<10^{64}\). These are sufficient cutoffs only. In particular, the small tail at arm length 100 does not describe the span-19 calculation.

Let \(\lambda_S\) denote growth for all local constraints including quadruplexes through a full stem span cutoff \(S\), deferring global GC. These growth factors decrease to an upper factor \(\lambda_*\). The lower certificate gives \(\lambda_*\ge3.39015\). Equality \(C(0)=\log_2\lambda_*\) follows if one can choose maximizing irreducible components with both of the following properties.

1. Their positive right Perron columns have \(R_S=o(S^{1/19})\).
2. The limsup over \(S\) of the exponential growth factors of global GC exceptions on those components is strictly below \(\lambda_*\).

Neither condition is established. The first is a sufficient bound on uneven path weights. The second matters because a factor of a globally GC-balanced word can be very unbalanced. The Round 4 GC checks apply only to the lower construction.

**Why a small continuation count alone fails.** Consider an abstract periodic graph with \(k^2\) stages allowing four labels each, followed by \(k\) stages forcing a single fixed label, then repeat. Its growth factor is \(4^{k^2/(k^2+k)}\), tending to four. Forbidding just one word, the length-\(k\) repetition of that fixed label, destroys all sufficiently long paths. Its discounted charge alone tends to zero at any fixed \(\beta>1\), while along the forced stages the right Perron weight ratio is at least \(\lambda^k\). This example isolates a missing inference in an argument based only on rarity. It does not show that the DNA graphs have such forced stages.

## Reproduction and integrity

Run in this directory with Python 3.9+ and `c++` supporting C++17 and unsigned 128-bit arithmetic, such as Clang or GCC.

```sh
python3 -I -B verify_all_certificates_r4.py
python3 -I -B verify_span.py
```

The main verifier is standalone. It validates the four files in `certificates/`, then compiles temporary integer kernels for the tail estimate, lower proof and overlap enclosure, running them sequentially. The second script checks only the algebraic conversion to a span cutoff and displayed differences. Neither uses network access or packages. No empirical data are read. The bounds are independent exact integer calculations outside Lean.

* `graph.bin` gives one bit per eleven-letter window. ACGT are base-four digits 0 through 3 in reading order. Bit \(i\bmod 8\) in byte \(\lfloor i/8\rfloor\) marks index \(i\), least significant bit first.
* `charge.txt` and `envelope.txt` give the new \(r\) and the interior potential \(h\) in deterministic class order, starting with the sink zero. The verifier rebuilds the graph and continuation classes.
* `recipe.json` pins the upper calculation. The checker independently recomputes the forbidden set, overlap ranges and enclosures. No certificate supplies executable code.

The main arithmetic uses directed rounding. Products use widened integers, including 128-bit intermediates. In the tail kernel each row sums at most four products of a weight below 21,000,000 and a 32-bit integer. The upper kernel deliberately uses a modular difference array. Its exact loss bound in the insert prevents wraparound in the reconstructed counts. Short-overlap totals fit in 64 bits, since even 12 copies of all 297,031,500 contributions of at most \(65535\cdot512\) units plus the per-level rounding allowances are below \(2^{64}\). The logarithms are enclosed by rational series.

The final isolated replay exited 0 in 315 seconds. The largest child RSS was 5,228,052,480 bytes on macOS, below the 14 GB budget. The supplemental check also exited 0. Changing a single bit in each of the four certificate files separately gave exit 1 in every case under optimized Python. These tests check data integrity against the supplied verifier. They do not authenticate a replacement verifier.

The LaTeX insert follows the Round 3 insert and relies on its notation and equations. The combined document compiled with the manuscript's theorem declarations. The numerical checker itself needs no prior-round files.

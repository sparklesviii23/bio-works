# Round 2 | Single-stem DNA capacity at threshold zero

**[EXACT BOUND]**

\[
1.75475925 < \log_2(33747/10000) \le C(0)
\le \log_2(1931841/500000)<1.94997636
\quad\text{bits/nt}.
\]

The new interval crosses both 1.75 and 1.95. Its outward-rounded width is 0.19521711 bits/nt, a reduction of about 26.3% from Round 1. Both proofs are independent integer computations outside Lean. The model and earlier kernel results are unchanged.

## [EXACT BOUND] Comparison

| Quantity | Round 1 | Round 2 |
|---|---:|---:|
| Exact lower growth factor | 3.21777602 | 3.3747 |
| Exact upper growth factor | 3.86587 | 3.863682 |
| Lower bits/nt, rounded down | 1.68606390 | 1.75475925 |
| Upper bits/nt, rounded up | 1.95079313 | 1.94997636 |
| Width of displayed interval | 0.26472923 | 0.19521711 |

The model is locked in the sibling file `capacity_tightening/BASELINE_LOCK.md`. The SHA-256 of `formal/DNA/SantaLucia.lean` was rechecked as `1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789`. The checker implements the integer extension even in table gaps, charges the outer left base, and rejects strictly negative stems. The 40–60% GC test includes both endpoints. No additional biological model enters the calculation.

## [EMPIRICAL ESTIMATE] Where the remaining gap may lie

A working estimate is **about 1.913 bits/nt**. Power-law fits to the final two doubling slopes give roughly 1.909–1.915 under the exponents considered below. This is a sensitivity range, with no claimed confidence coverage. At 1.913, roughly 0.158 bits/nt of the new gap lie on the lower side and 0.037 on the upper side. For the Round 1 interval the corresponding distances were 0.227 and 0.038. The central estimate assigns about 81% of the remaining gap to the lower side.

| Length n | Mean log count / n | Mean slope from n/2 to n | Across-run SD of slope | Mean GC fraction before final filter |
|---|---:|---:|---:|---:|
| 64 | 1.942924 | 1.935708 | 0.000963 | 0.4703 |
| 128 | 1.934845 | 1.926767 | 0.000520 | 0.4643 |
| 256 | 1.928511 | 1.922177 | 0.000548 | 0.4590 |
| 512 | 1.923852 | 1.919193 | 0.000319 | 0.4552 |
| 1024 | 1.920629 | 1.917407 | 0.000249 | 0.4525 |
| 2048 | 1.918369 | 1.916109 | 0.000193 | 0.4494 |

Each of eight seeds uses 4096 particles. A step proposes one uniform symbol per particle, kills extensions failing a run, a quadruplex motif or any newly completed negative stem, and fills vacated positions uniformly from survivors. A linked index of matching triples locates possible stems, and all longer compatible arm lengths are tested. The GC condition is applied at the reported length only. Requiring it at every prefix would change the count.

With survival fractions \(f_i\) and terminal GC pass fraction \(g_n\), the estimated log count is \(L_n=2n+\sum_{i\le n}\log_2 f_i+\log_2 g_n\). The slope is \(s_n=2(L_n-L_{n/2})/n\). Under \(s_n=c+d n^{-p}\), the fitted intercept is \(s_{2048}-(s_{1024}-s_{2048})/(2^p-1)\). For \(p=0.25,0.5,0.75,1\) it is respectively 1.90925, 1.91298, 1.91421 and 1.91481. The central value uses the square-root correction. Long-range correlations, particle ancestry, bias from taking logarithms and the extrapolation model can all matter more than the displayed sampling SD. No sample or fitted parameter enters a proof.

## [EXACT BOUND] How the lower proof clears 1.75

1. **Change the graph.** The certificate uses 376808 ten-letter windows. The old graph's entire entropy was below 1.693959. Here each reverse-complement pair contributes at most one ten-letter window. No four-run or GGG occurs. Every retained path of length at least ten meets the run and quadruplex requirements, and has no stem with ten or more pairs. These stronger filters define a subset only.
2. **Compress equivalent histories.** Deterministic partition refinement reduces the nine-letter context graph to 8221 live classes plus a sink. Transitions retain letter multiplicity. A path from one fixed class is determined by its emitted word.
3. **Prove the graph's tail cutoff.** For every possible complementary pair of arms of lengths 3 through 9, loop 316 is safe. Monotonicity above 30 makes every larger loop safe. Defects that already contain a shorter negative sub-arm can be dropped. The resulting 18915 left arms index 1002085 arm and loop templates. This counts templates before testing reachability of each intervening segment.
4. **Bound the charges.** The checker discounts each free transition with a dyadic upper approximation to the reciprocal of 3.3747, rounding every charge up. The final per-state inequality proves divergence of the discounted path series. No approximation to an eigenvalue is assumed. The conclusion concerns the limsup.
5. **Keep the low-GC test sharp.** This was essential. The high-GC tilt uses the base graph. The low-GC tilt counts only paths already avoiding negative stems through span 14. This is still an upper estimate of the discarded low-GC words. It uses 15104939 contexts. Both tilted rates lie strictly below the certified lower rate.

**[EMPIRICAL ESTIMATE] Search and failed variants.** A seven-letter trial gave about 1.718 and an eight-letter trial about 1.732. On the final graph, using the base graph alone at tilt 0.70 gave a low-tail exponent around 1.7610. That test could not certify the desired subtraction. Removing eight-letter A/T stretches cost entropy and one trial stalled near 1.7492. Charging the GC exceptions on the span-14 graph instead gave a candidate exponent near 1.75382 at tilt 0.73. The checker uses the exact rational inequality from the insert.

For provenance, the final search assigned the four symbols scores 1, 8, −8 and −1 in ACGT order. At length k the positional multiplier at i, indexed from one, was \(\sin(\pi i/(k+1))^{0.55}\). The search retained inherited legal words and oriented complementary pairs when either arm exceeded the loop cutoff. The cutoffs for lengths 3 through 9 were 50, 50, 58, 125, 175, 220 and 315. At length ten it oriented every pair. Higher score won, with near-ties going to the smaller index and self-complementary conflicts removed. These choices explain discovery only. The bit set fixes the exact graph without trigonometry, seed or optimizer dependencies.

## [EXACT BOUND] Upper proof and the symmetry obstruction

The upper automaton includes span 17 and below, plus span 18 for all arms of length at least five and the four-letter arms with base-four index below 80. The index cutoff is a deterministic memory tradeoff. It has no claimed optimality. Removing candidates with shorter internal violations greatly reduces redundant prefixes. The checker constructs 217501951 live rows, regenerates the positive column in 46 iterations, and checks the final rational inequality on every row. The count ignores longer stems, GC and quadruplexes only in this upper relaxation.

Symbolwise complement is **not a symmetry**. At loop three the arms GCT and CGA have energies −2 and +3. Using the loop ATA and its complement respectively gives length nine with four GC sites, no four-run and no quadruplex in either word. Only a three-pair stem can be negative there. The asymmetry already occurs in the stacks. The uppercase G motif restriction also distinguishes G from C. No such quotient is used.

## Exact limits and the tail

The [proof insert](LATEX_THEOREMS_DROPIN_R2.tex) gives a positive-root limit of finite counting polynomials. It computes the exact radius of convergence while applying the global GC filter at each length. This is a direct asymptotic characterization. I found no closed form or certified convergence speed for these roots.

For unconstrained GC pressure, finite-span pressures decrease to the full pressure by submultiplicativity and exchange of infima. Exponential tilting yields a variational upper bound with the GC interval. Equality follows, for example, under a differentiability and interior-slope condition stated in the insert. That condition remains unproved here. Taking the limit of finite-span entropies after the global GC filter cannot be justified by the same submultiplicativity argument, since the GC test need not pass on factors.

**[EXACT BOUND]** For loops at least \(30\cdot2^J\), the checker verifies a summable dyadic bound on the missed fraction of all length-n words. With \(t=403/400\) the bound is
\[
 n\frac{30\cdot13}{4(1-0.93)} t^{-630}(12/13)^J .
\]
For a span cutoff at least \(30\cdot2^J+2K\), add \(n(30\cdot2^J)4^{-K}/3\) for shorter loops with long arms. The normalization is \(4^n\). The surviving constrained words may be exponentially rarer, so these estimates alone do not control the error in capacity. The restricted lower graph separately has an exact zero tail from loop 316.

## Replay

Run from this directory with Python 3.9+ and a C++17 compiler named `c++` supporting unsigned 128-bit arithmetic, such as Clang or GCC. No packages, network access or Round 1 files are required.

```sh
python3 -I -B verify_all_certificates_r2.py
python3 -I -B estimate.py > replay.csv
```

The first command is the proof. The second reproduces only [the empirical runs](empirical.csv). The isolated proof exited 0 in 99 seconds on Apple silicon. The largest child RSS was 5,221,580,800 bytes, within 14 GB. A repeated empirical run matched the CSV byte for byte. Flipping one bit in each of the three certificate files separately gave exit 1 under optimized Python. The LaTeX insert compiled using the manuscript's theorem declarations. The full manuscript was left unchanged.

* `certificates/edges.bin` contains 2²⁰ bits. Window index i uses bit i mod 8 of byte floor(i/8), least significant bit first. Encode ACGT as 0,1,2,3 in reading order, most significant digit first.
* `certificates/weights.txt` contains the sink zero followed by 8221 positive integers. The class order is the order of first occurrence among the sink and lexicographically enumerated nine-letter histories at stable refinement.
* `certificates/upper.json` pins the regeneration recipe. The checker checks file integrity and independently rebuilds every arithmetic condition with its own code. No executable content comes from the certificates.
* The verifier runs the lower and upper kernels sequentially. In the lower kernel additions use checked narrowing and the discount uses a 128-bit intermediate. In the upper kernel the vector entries stay at most 2³¹, row sums at most 2³³, and the final cross products below 2⁵². The maximum node allocation is guarded. Checks do not depend on Python assertions.

For manuscript integration, retain the historical Lean results and identify this interval as an exact-integer refinement. Keep the Round 1 correction to the first-moment ceiling. The next open issue is an entropy bound on the tail under the constrained measure, or a stronger lower language that pays fewer overlapping defect charges.

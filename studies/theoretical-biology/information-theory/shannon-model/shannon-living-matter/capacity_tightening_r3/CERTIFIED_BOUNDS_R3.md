# Round 3 | Single-stem DNA capacity at threshold zero

**[EXACT BOUND]**

\[
 1.76109800 < \log_2(3.38956) \le C(0)
 \le \log_2(3.860641) < 1.94884041
 \quad\text{bits/nt}.
\]

Both endpoints improve. The outward-rounded interval is 0.18774241 bits/nt wide, down about 3.83% from Round 2. The target of 1.82 remains open. The most informative negative result is that every admissible subset of the new graph has rate below 1.77378539. Improving only the accounting on this graph cannot get to 1.82.

## [EXACT BOUND] Diagnose the previous lower endpoint first

The starting graph is the exact Round 2 bit set, identical to the copy in `certificates/round2.bin`. Its entropy before defect removal and the final GC filter satisfies

\[
 1.7770600249<h(G_{\rm R2})<1.7770600250.
\]

The verifier forms the adjacency matrix implicitly on all nine-letter histories. With \(x=A^{65}\mathbf1\) it tests \(3.427270411449x\le Ax\le3.427270411478x\) in integers. Since \(x\ne0\), iterating and taking maximum row sums bounds the spectral radius even when some entries vanish.

Subtracting the full Round 2 rate \(\log_2(3.3747)\) gives **0.0223007679 to 0.0223007682 bits/nt**. This difference covers both genuine restrictions and looseness in their proof. Calling it entirely avoidable slack would overstate what any counting improvement could recover.

**[EMPIRICAL ESTIMATE]** If the Round 2 working estimate 1.913 is close, about 0.13594 of the former 0.15824 lower-side deficit, or 86%, was already lost by restricting the graph. The estimate comes from the earlier particle-filter experiment. No empirical input enters a theorem.

## [EXACT BOUND] Before and after

| Quantity | Round 2 | Round 3 |
|---|---:|---:|
| Exact lower growth factor | 3.3747 | 3.38956 |
| Exact upper growth factor | 3.863682 | 3.860641 |
| Lower bits/nt, rounded down | 1.75475925 | 1.76109800 |
| Upper bits/nt, rounded up | 1.94997636 | 1.94884041 |
| Width of displayed interval | 0.19521711 | 0.18774241 |
| Allowed windows | 376,808 | 1,341,463 |
| Live lower classes | 8,221 | 14,978 |

The manuscript model is unchanged. The SHA-256 of `formal/DNA/SantaLucia.lean` was rechecked as `1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789`. The Round 1 lock applies, including the integer extension at missing entries below 30, the single outer-left terminal penalty, strict negativity, inclusive global GC, run and quadruplex tests. No symmetry assumption enters either endpoint. The original paper and the two earlier folders are unchanged. These are computer-assisted integer proofs outside Lean.

## How the lower proof works

1. **Increase the window length.** Eleven-symbol windows prohibit four-runs, GGG and complementary window pairs. These stronger conditions define a lower subset. They settle the quadruplex test and exclude all arms of length eleven or greater. Refinement of the labelled ten-symbol context graph preserves every surviving continuation.
2. **Enumerate the remaining risks.** For every possible complementary arm pair of lengths 3 to 10 the checker verifies safety at loop 391. Monotonicity from 30 proves the infinite tail safe on this graph. Shorter loops are tested individually. Removing redundant templates with an already negative matched sub-arm leaves 2,736,488 templates indexed by 37,367 left arms.
3. **Use information already available inside a loop.** When a first violation is completed, the earlier portion of its loop must itself have survived. The old charge let that whole portion range freely. The new charge checks internal negative stems through span 13 on 4,578,698 contexts. A positive comparison vector carries this saving back to the small graph. For a 350-symbol interior the verified multiplier is at most 0.13520 relative to the free comparison bound. This is a weighted count bound. It is not a rejection probability.
4. **Control GC separately.** The high-GC tilt uses the base graph. The low-GC tilt uses a necessary span-15 filter with 53,786,079 contexts. The exceptional weighted sums converge at the proposed growth factor. The surviving series diverges by the discounted extension inequality, proving the required limsup. The proof does not claim uniform growth at every length.

**[EMPIRICAL ESTIMATE] Discovery and rejected variants.** A direct extension with fixed loop thresholds gave unfiltered entropies near 1.78056 at eleven letters and 1.78138 at twelve. The gain was small and the extra long-loop charges were substantial. An eleven-letter candidate with free interiors gave a lower trial near 1.7600, while the span-14 low-GC exponent was about 1.7616. That subtraction failed. A higher-entropy trial near 1.78886 returned only about 1.75885 in a trial at 1.763. These failures motivated the internal-loop estimate and the span-15 GC check.

For discovery, the selected graph used a signed score with letter values 1, 8, −8, −1 in ACGT order. At position i of k the multiplier was \(\sin(\pi i/(k+1))^{0.55}\). With total score S and sum of positional weights W, the cutoff was
\[
 \max(12,98+58(k-5)-3(k-7)^2-25k|S|/(8W)+50\mathbf1_{w=\mathrm{rc}(w)}).
\]
Starting with shorter allowed factors, orient a still-present complementary pair towards the larger score when either radius exceeds this cutoff, and always orient it at length eleven. Near-ties favor the smaller index, and a conflicting self-pair is removed. The graph bit set is authoritative. Reproducing the optimization or its real-valued scores is unnecessary for verification.

## How the upper proof works

The forbidden set includes four-runs and all negative stems through span 18. At span 19 it adds negative stems with six or more pairs and those with five pairs and left-arm index below 512. The selection limits storage. Removing supersets and duplicates leaves 124,415,856 minimal exclusions. Ignoring the remaining conditions here is safe because every admissible word avoids these exclusions.

The proof tracks the probability mass of endings immediately before a forbidden completion under a normalized left Perron vector. Reading a forbidden prefix either survives or fails first on an overlapping word. This partitions the mass exactly. Alternating upper and lower bounds on the overlap equations encloses the spectral radius without computing that Perron vector. The [LaTeX insert](LATEX_THEOREMS_DROPIN_R3.tex) derives the equations and the derivative test.

The implementation sorts the exclusions as padded base-four integers with their lengths attached. For overlaps of length at most eleven it aggregates contributions by suffix, discards one leading digit per discounted step, then accumulates matching prefixes. For a longer overlap, all destination words with the required prefix form a contiguous interval. A binary search fixes its endpoints once. Each of the 278,181,012 nonempty long intervals then needs two updates to a difference array per pass. The program rounds losses up when producing lower columns and down when producing upper columns.

**[EXACT BOUND]** After 18 passes, the selected relaxed growth factor lies in [3.860627, 3.860641]. Its entropy lies strictly between 1.94883517 and 1.94884041. Solving this fixed relaxation perfectly could therefore save less than 0.00000524 bits/nt. Reaching 1.93 requires additional restrictions or another argument.

## [EXACT BOUND] Scaling audit

**Lower graph.** Before the final constraints the new graph has entropy strictly between 1.78377428 and 1.78377513. A second span-15 test with tilt one gives the stronger ceiling \(\log_2(3.4195)<1.77378539\) for any admissible subset. At most 0.01268739 bits/nt remain recoverable on this graph. Even choosing another graph on the same state count could invalidate that ceiling.

The exact two-point gain per decimal order of live base states is

\[
 0.024330 <
 \frac{\log_2(3.38956/3.3747)}{\log_{10}(14978/8221)}
 < 0.024331\quad\text{bits/nt}.
\]

The checker verifies this interval using rational logarithm enclosures. It describes only the two certificates. Both the restriction and the proof changed. Auxiliary GC states dominate some computations, so the ratio cannot predict rates from a RAM budget.

**Full-span upper tries.** Count every proper prefix of a minimal forbidden word, including the empty prefix. With the words sorted lexicographically, each new word of length m adds exactly m−1 minus its common-prefix length with the previous word. This is an exact storage formula. The checker enumerates in sixteen disjoint leading-digit groups, preserving the previous word across groups.

| Full cutoff | Minimal forbidden words | Proper-prefix nodes | Bytes for four 32-bit arcs per node |
|---:|---:|---:|---:|
| 17 | 24,353,960 | 98,975,272 | 1,583,604,352 |
| 18 | 84,225,460 | 344,853,759 | 5,517,660,144 |
| 19 | 297,031,500 | 1,229,129,587 | 19,666,073,392 |

The full span-19 dense representation exceeds 14 GB even before weights and failure links. These counts apply to full cutoffs, whereas the upper certificate uses a selected subset at span 19. The overlap representation removes the need to allocate the trie. Neither the storage calculation nor the two-point slope rules out another compression, another graph family or a different proof.

## Reproduce the checks

From the Round 3 folder, with Python 3.9+ and a 64-bit C++17 compiler named `c++` supporting unsigned 128-bit arithmetic and packed structs, run

```sh
python3 -I -B verify_all_certificates_r3.py
```

The Python standard library suffices. The verifier builds three embedded kernels in a temporary directory, sequentially. It requires no network, solver, external data, or previous round. The isolated run exited 0 in 172 seconds on Apple silicon. The largest child RSS was 4,372,774,912 bytes. The parent stores only the small certificate files and input text during the native checks. Individual single-bit changes in all five files gave exit 1 in separate copies, including under optimized Python. The insert compiled with the manuscript's theorem declarations and cached Tectonic resources. Only the insert was compiled.

| File in `certificates/` | Meaning |
|---|---|
| `round2.bin` | Original ten-window graph for the baseline audit |
| `graph.bin` | Round 3 eleven-window bit set |
| `charge.txt` | Integer column r for the extension inequality |
| `envelope.txt` | Integer column h for the internal-loop comparison |
| `recipe.json` | Upper selection, pass counts, target interval and scaling checks |

Graph indices encode A, C, G, T by digits 0, 1, 2, 3, most significant first. Bit i uses byte floor(i/8), least significant bit first. For the columns the first entry is zero for the sink, followed by stable classes in order of first occurrence among lexicographically enumerated ten-letter contexts. Exact file digests pin the claim. The computations rederive the inequalities from the data.

**Arithmetic audit.** The lower kernel checks narrowing to 64 bits, with 128-bit products for upward rounding. The upper kernel caps the code list at 162 million entries and the long-overlap list at 390 million. A loss entry is at most 2³⁰ per overlap before accumulation, and each word has fewer than 19 overlaps per source word. Even 19 × 162 million × 2³⁰ fits in signed 64 bits. The interval difference updates use at most 390 million contributions of either sign. Denominator products and derivative tests use 128-bit intermediates. Each interval length is checked before narrowing, and the final brackets are compared with fixed targets. The base-two log enclosures use an odd-power series with a rational geometric remainder.

**Scope of the result.** The gap is still substantial. The strongest demonstrated obstacle on the lower side is the restricted language itself. On the upper side the selected relaxation has been solved closely enough that adding new information matters much more than running more passes. The study establishes neither an optimal language nor a universal resource lower bound.

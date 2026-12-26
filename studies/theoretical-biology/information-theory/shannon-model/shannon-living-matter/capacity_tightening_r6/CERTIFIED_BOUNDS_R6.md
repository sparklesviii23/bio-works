# Single-stem capacity at threshold zero, Round 6

sparklesviii

## [EXACT BOUND] Certified interval

\[
1.76264646 < \log_2(3.39320)
\le \liminf_n n^{-1}\log_2 N_n
\le C(0)\le\log_2(3.857436)<1.94764223.
\]

| [EXACT BOUND] Round | Strict lower (bits/nt) | Strict upper | Displayed width |
|---|---:|---:|---:|
| 1 | 1.68606390 | 1.95079313 | 0.26472923 |
| 2 | 1.75475925 | 1.94997636 | 0.19521711 |
| 3 | 1.76109800 | 1.94884041 | 0.18774241 |
| 4 | 1.76134910 | 1.94774395 | 0.18639485 |
| 5 | 1.76264646 | 1.94774395 | 0.18509749 |
| 6 | 1.76264646 | 1.94764223 | 0.18499577 |

**[EXACT BOUND]** The new upper endpoint improves by 0.00010172 bits/nt. The lower endpoint invokes the [Round 5 theorem](../capacity_tightening_r5/CERTIFIED_BOUNDS_R5.md). This replay checks its logarithm and takes the earlier counting theorem as given. Neither a lower rate above 1.7867 nor equality with the limiting finite relaxation has been established.

**[EXACT BOUND]** The target is [the baseline lock](../capacity_tightening/BASELINE_LOCK.md). Digits A,C,G,T are 0,1,2,3 in that order. A match complements digits to three in reverse order. A violation requires loop length at least three and stack magnitude strictly greater than the integer loop cost plus five for outer-left A or T. One or two pairs cannot violate the threshold. The loop cost at length l uses the last table entry x at or below l and adds the integer part of the base-two logarithm of \(\lfloor l^{2606}/x^{2606}\rfloor\) divided by 25, rounded down. The GC interval includes both endpoints. Lower sources must also respect runs and NoGQ.

## [EXACT BOUND] D. Selective span 20

**[EXACT BOUND]** The upper relaxation drops GC and NoGQ, keeps the four-run test and all negative stems through span 19, and adds every span-20 negative stem with at least six pairs. The 19,809,820 additional minimal words bring the total to 316,841,320. The new upper growth factor is below the Round 4 lower enclosure 3.857450 for the old relaxation. This separates the languages in entropy even allowing for numerical enclosure error.

**[EXACT BOUND]** The [insert](LATEX_THEOREMS_DROPIN_R6.tex) derives the first-failure equations and root brackets. In upper.cpp each candidate is determined by the arm and free loop digits. Rejection by a negative inner arm with the same loop, a four-run or any proper negative factor preserves the avoidance language. Sorting within each two-digit prefix removes duplicates. The test for shorter factors never needs a loop beyond 14. There are 616,441,945 nonempty long-overlap intervals. A source suffix longer than 12 fixes a contiguous interval of destinations in lexicographic order. A destination shorter than the matching prefix would contradict minimality by being contained in the source. Shorter overlaps use sums by suffix followed by prefix accumulation. These are the failure contributions of the prefix automaton without explicit trie nodes.

**[EXACT BOUND]** Start with all coefficient upper bounds one. At a lower-coefficient step use the lower growth bracket and round every loss up. At an upper step use the upper bracket and round losses down. Coefficients use units of 1/65535 with 512 subdivisions for the loss. For the root sign test round the series down for lower coefficients and up for upper coefficients. Binary search retains the previous bound if the starting sign cannot certify improvement. All divisions are integer quotients with directed remainders. Equivalently a ceiling q of a positive ratio A/B satisfies \((q-1)B<A\le qB\). The implementation uses integer division for rounding, not a division-free row certificate.

**[EXACT BOUND]** Put \(S=512\cdot65535\). The long-overlap difference array is unsigned modulo \(2^{32}\). For shift d there are at most \(8-d\) possible overlap lengths and \(4^d\) sources per length at one destination. Successive reciprocal rounding has error below two units at scale \(2^{32}\) by geometric summation. The replay verifies
\[
\sum_{d=1}^7 (8-d)4^d(S/3.7^d+3)<2^{32}.
\]
Thus every reconstructed sum is exact. The short sums fit in 64 bits even allowing 12 levels of 420 million contributions of size S and rounding per occupied node. Scaled products in the root comparisons use unsigned 128 bits. The largest loop enumeration for this selection uses at most 14 base-four digits. The 40 word bits and five length bits lie below the long-overlap flags.

**[EXACT BOUND]** For lengths 20 through 40 of the loop, filtering run-safe left arms by negativity and all proper aligned inner witnesses leaves 5,072 arm/loop pairs at five pairs and 30,676 at six. The replay checks a concrete minimal forbidden word of each size at loop 20 by deleting each endpoint separately. Both add genuine constraints. They are excluded from the numerical certificate. Even a single fixed arm with a free 20-letter loop has \(4^{20}\) raw instantiations before filtering. The test does not rank their probabilities or prove a further entropy decrease.

## [EXACT BOUND] A. Cubed weights on twelve-letter histories

**[EXACT BOUND]** The key change is to partition witnesses by their weights before taking cube roots. The insert proves the mononucleotide version. For the dinucleotide experiment also multiply by 0.9 per adjacent pair of GC letters, including equal letters. This statistic is invariant under reverse complementation. Group by both counts, with at most \((k+1)^2\) groups. If H is the transfer upper quotient and r the tabulated base, the same sum-of-squares argument gives
\[
 D_k^w\le 28+100(k+1)^d H^{(k-12)/3}r^{12},\quad k\ge12,
\]
where d is one or two. Indeed each group separately is bounded by the cube root of the total weighted square sum. Weighting the initial twelve letters by one is conservative. For a constant prefactor take \(q=(2+H/r^3)/3<1\). By arithmetic-geometric means \(H^{1/3}\le qr\), so one may use
\[
 c_0=28,\qquad c_1=100 q^{-12}\begin{cases}(1-q)^{-2}&d=1,\\(1+q)(1-q)^{-3}&d=2.\end{cases}
\]
This follows by summing the polynomial times the geometric series over all nonnegative indices.

| [EXACT BOUND] GC weight | H | Smallest thousandth r with \(r^3\ge H\) |
|---:|---:|---:|
| 0.60 | 11.850904 | 2.280 |
| 0.70 | 15.167624 | 2.476 |
| 0.75 | 17.151377 | 2.579 |
| 0.80 | 19.362770 | 2.686 |
| 0.85 | 21.810360 | 2.794 |
| 0.90 | 24.503532 | 2.905 |
| 0.95 | 27.452117 | 3.017 |
| 0.98 | 29.348073 | 3.085 |
| 0.70 plus adjacency factor | 13.846120 | 2.402 |

**[EXACT BOUND]** Each row of rows.txt records mode, percentage weight, minimum and maximum scaled transfer quotients, minimum and maximum column entries. Modes 0 and 3 use cubed weights and squared stack factors. Modes 1 and 2 use ordinary weights with and without the GGG ban respectively. The matrix entries round up to millionths. For each of 35 updates the program computes the integer row products v, sets \(d'=1+\lfloor\max v/10^{11}\rfloor\), then replaces each live entry by \(1+\lfloor(1+\lfloor v/10^5\rfloor)/d'\rfloor\). The next multiplication verifies both row quotients directly. Entries remain below 1,000,003 by normalization, so even four products with a coefficient below 21 million fit in 64 bits. Every locally legal context is initialized positive, and every allowed append has a legal successor by factor closure.

**[EXACT BOUND]** Under independent letter weights the GC mean is \(p=\alpha/(1+\alpha)\). The requested 41–49 percent therefore restricts \(\alpha\) to \([41/59,49/51]\). The minimum eligible tabulated single-letter base is 2.476. Monotonicity of the weighted sum places the minimum over continuous eligible weights at the left endpoint, but its optimal exponential rate is unknown. The adjacency experiment has no certified GC mean. For each boundary \(a=2/5,3/5\), exponential Markov applied with odds multiplier \(a(1-p)/(p(1-a))\) bounds the respective independent tail by
\[
 [(p/a)^a((1-p)/(1-a))^{1-a}]^n.
\]
The negative base-two logarithm of the bracket is the concentration exponent. Its positivity is checked by fifth powers for every integer percentage from 70 to 96. This calculation alone gives no concentration theorem after conditioning on stem avoidance.

**[EXACT BOUND]** With \(x=r/\beta<1\), the tighter polynomial form for d=1 gives a discounted tail bounded by
\[
 \beta\left[\frac{28\beta^{-K-1}}{1-1/\beta}
 +100x^{K+1}\frac{K+2-(K+1)x}{(1-x)^2}\right].
\]
At 0.70, \(K=100,\beta=3.30\) this is below \(10^{-6}\). To use it for probabilities one needs a conditional bound proportional to the weight of the specified arm. Removing the weight by the worst-case factor \(0.70^{-k}\) gives a base \(2.476/0.70>3.127\), losing the gain.

## [EXACT BOUND] B. Branching and the intermediate subtraction

**[EXACT BOUND]** Take all twelve-letter contexts passing runs, the GGG ban and stems through span 13. Keep every transition respecting those tests. No complementary window is globally selected. For the unweighted adjacency A, the positive column h has
\[
 3.853244h\le Ah\le3.853295h,\qquad
 213961\le h_i\le987930 .
\]
Consequently every state has at least \(3.853244^{24}213961/987930>3.60^{24}\) length-24 paths. The 24-step pruning process deletes nothing. Assign transition probabilities \(A_{ij}h_j/(Ah)_i\) on labelled edges. Telescoping gives the same reciprocal upper bound on the probability of every specified 24-letter continuation, also at histories inside a block. This statement starts at a fixed legal context. It certifies the local graph only.

**[EXACT BOUND]** For an explicit failed subtraction, choose a shortest first negative witness. Any strictly shorter aligned negative stem inside it eliminates that template. For an arm u of length k and loop l, the segment with zero-based half-open indices \([i,j)\) has aligned gap \(l+2(k-j)\). The replay excludes any such proper negative witness. It drops arms containing GGG or CCC since one side would violate the graph. For loops of at least eight letters, check the first four loop letters together with u and the last four together with its reverse complement for all runs and negative stems. Omitting further tests gives a conservative count \(L(u)R(u)4^{l-8}\). At lengths at least 30 the loop penalty is nondecreasing. Once it reaches \(224(k-1)\) no arm of length k can violate the threshold.

| [EXACT BOUND] k | First tested stopping length ≥30 | Surviving templates, l≥8 and span>13 | Sum of L times R |
|---:|---:|---:|---:|
| 4 | 40 | 636 | 38,656,980 |
| 5 | 176 | 11,996 | 716,768,930 |
| 6 | 781 | 133,053 | 7,758,442,218 |

**[EXACT BOUND]** Already at \(u=\texttt{GCGCG},\ell=150\), the stack magnitude is 882 and the loop penalty is 872. Both boundary counts equal 245. The scalar recurrence deleting a whole witness of length 160 would charge
\[
 245^2 4^{142}\beta^{-159}>4\qquad(0<\beta\le3.60).
\]
This exceeds even the free alphabet budget before other lengths are charged. Discarding shorter loops and all larger arms for this impossibility test only weakens the obstruction. The conclusion concerns this free-middle scalar subtraction. It does not rule out carrying the local graph transfer through the middle, longer boundary tests, or other core constructions. The full Round 5 two-sided recurrence through a tail cutoff was not certified here.

## [EXACT BOUND] C. Universal escape and GC exceptions

**[EXACT BOUND]** The history `ATGCCCTCCCACCCAAATAAGGG` has 13 GC letters, a single GGG occurrence and no negative stem. The replay scans all prefixes. The four failures are as follows.

| [EXACT BOUND] Append | Zero-based left start | Pairs | Loop | Energy with outer penalty |
|---|---:|---:|---:|---:|
| A | 6 | 4 | 10 | −33 |
| C | 2 | 4 | 14 | −82 |
| G | — | — | — | four-run |
| T | 10 | 4 | 6 | −107 |

**[EXACT BOUND]** All four proposed two-letter alphabets fail at the first step. This single history disproves universal escape for all span cutoffs at least 22 and arm cutoffs at least four. A recurrent source may avoid the history, so it leaves the Round 5 conditional criterion open.

**[EXACT BOUND]** The GC exception test works even without banning GGG in the upper comparison. On the full span-13 run-safe graph the positive-column upper quotients for GC multipliers 3/4 and 3/2 are 3.413313 and 4.797503. A word with fewer than 40 percent GC has weight at least \((3/4)^{2n/5}\) in the first sum. A word with more than 60 percent has weight at least \((3/2)^{3n/5}\) in the second. Hence the exceptional growth factor is at most
\[
 E=\max\{3.413313/(3/4)^{2/5},\ 4.797503/(3/2)^{3/5}\}<3.853244 .
\]
Initial contexts and the finite column ratios affect only constants. The GGG-free graph supplies the lower comparison for the actual NoGQ graph. Thus even within each maximizing component at span 13, GC exceptions have strictly smaller exponential growth. The same E applies to all stricter cutoffs, but the lower comparison need not persist. In particular this proves neither a uniform strict gap at every cutoff nor that a maximum-entropy source emits exclusively GC-compliant outputs at selected lengths.

### [EXACT BOUND] Conditional equality with a growth threshold

**[EXACT BOUND]** As proved in the insert, if the Round 5 block argument guarantees survival probability at least \(z^n\) and the largest word probability on unbounded lengths is at most \(B\lambda^{-n}\), then \(\lambda z>E\) suffices in place of exact GC compliance on the support. The mass lost to GC is at most \(O((E/\lambda)^n)=o(z^n)\).

**[EXACT BOUND]** More precisely let \(\lambda_*\) be the decreasing limit of the growth factors with runs, NoGQ and stem restrictions through increasing span, before the whole-word GC test. Suppose \(\lambda_*>E\) and for growing arm cutoffs K there are sources as in the insert with \(\lambda_K\to\lambda_*\), fixed \(\gamma>3.127\) and \(m_K=o(K)\). For each fixed z sufficiently close to one, \(\lambda_K z>E\) eventually and the discounted tail is at most a constant times \(\gamma^{m_K}(3.127/(\gamma z))^K\), tending to zero. First send K to infinity, then z to one. The lower bound meets the automatic finite-relaxation upper bound. Both the strict growth threshold and the required source sequence remain unproved.

## [EXACT BOUND] Reproduction

Run from this directory with Python 3.9+ and a C++17 compiler supporting unsigned 128-bit arithmetic.

```sh
/usr/bin/time -l python3 -B verify_all_certificates_r6.py
```

**[EXACT BOUND]** The verifier hashes both C++ sources, both support modules, rows.txt and the locked Lean file. The upper dictionary and intervals are regenerated in temporary storage. The locked digest is `1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789`. The paper and previous rounds are outside the write set. The integrity checks protect against changed inputs relative to the supplied verifier. They do not authenticate the verifier itself. Logarithms use \(z=(x-1)/(x+1)\), summing \(2z^j/j\) for odd j through 119 with remainder at most \(2z^{121}/(121(1-z^2))\) for the positive z used here.

**[EMPIRICAL ESTIMATE]** The full replay exited 0 in 360.60 seconds with peak reported RSS 4,648,697,856 bytes on macOS. All six one-bit changes and the separate numerator change in temporary copies returned status 1. The insert was compiled in an article wrapper with amsmath using Tectonic. TeX is unnecessary for certificate replay.

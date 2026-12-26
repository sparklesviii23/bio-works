# Round 10. Capacity with sparse long-range exclusions

Pomirleanu Vlad-Andrei

## [EXACT BOUND] Main result

For every integer threshold \(\tau\ge400\) in the [locked single-stem model](../capacity_tightening/BASELINE_LOCK.md), write \(P_\tau(s)\) for the base-two limiting pressure before whole-word GC filtering, using weight \(2^{s g}\) for GC count g. Then

\[
\boxed{C(\tau)=P_\tau(0)
=\min_{s\in\mathbb R}\big[P_\tau(s)-\min(0.4s,0.6s)\big]
=\lim_{S\to\infty}h^{\rm span}_{\tau,S}.}
\]

**[EXACT BOUND]** Here the count defining capacity has a limit, the minimizing tilt is uniquely zero and **every maximizing GC mean lies strictly between 0.407 and 0.593**. The result uses the actual infinite exclusion family, including NoGQ, the loop table, the integer extension, the terminal penalty and the strict energy comparison. The threshold is expressed in dcal/mol. Increasing it relaxes the exclusion. No experimental interpretation is required.

**[EXACT BOUND]** At the manuscript's threshold 400 this gives

\[
 1.968724578776<C(400)<1.982350052692,
 \qquad N_n(400)\ge3.914^n/2\quad(n\ge1000).
\]

**[EXACT BOUND]** This is an analytical result with integer checks, separate from the previous Lean lower bound of 1.618416. The upper endpoint uses the actual run and quadruplex language. Combining this theorem with the [Round 6 upper certificate](../capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md) gives \(C(400)-C(0)>0.021082348776\) bits/nt. In particular at least one strict increase occurs at an integer from 1 through 400.

**[EXACT BOUND]** The threshold-zero case remains open. Its certified interval is still \(1.76277386<C(0)<1.94764223\). Nothing in the result at 400 implies GC preservation at zero. The [full proof](LATEX_THEOREMS_DROPIN_R10.tex) includes the general comparison, the application and a separate proof of nonregularity for all finite nonnegative thresholds.

## [EXACT BOUND] A. A general comparison theorem

**[EXACT BOUND]** For a family of exclusions on independent letters, give each forbidden event a charge satisfying the asymmetric Lovász local lemma. Two events are neighbors if their inspected positions intersect. Suppose omitted exclusions have charge at most d in total at each leftmost position, uniformly in word length, with \(0\le d<1\). Then their addition preserves at least a fraction \((1-d)^n\) of the words passing the retained constraints. For factorial languages this bounds the entropy loss by \(-\log_2(1-d)\). Any global filter whose exceptional growth is strictly smaller than the guaranteed growth preserves the limit. The insert proves the conditional estimate and this comparison directly.

**[EXACT BOUND]** In this application each stem event inspects two arms. The intervening loop determines an energy cost but none of its letters is inspected. A length-m interval meets at most \(2k+2(m-1)\) translations of a fixed two-arm shape of arm length k. This makes the dependency estimate depend on the arm lengths even for very distant matches. Treating the whole span as the support would lose this property.

**[EXACT BOUND]** Before counting charges, discard left arms with a four-run and stems whose removal of the outer pair leaves a violation. If a candidate is discarded for this second reason, a smaller violation exists at the same loop. For every run-safe parent there are at least three different outer extensions, with disjoint images for distinct parents. This gives a uniform subtraction from both charge moments. Monotonicity is applied to the positive coefficients of the resulting upper bounds. The individual retained events do not need to be monotone in the threshold.

**[EXACT BOUND]** The verified upper bounds on the sum of charges and the sum weighted by the two arm lengths are 0.009230 and 0.164958. The proof budgets are 0.0094 and 0.172. For the zero-threshold obstruction, the 52 negative arm/loop combinations at arm length three and loops 3 through 10 alone require more than 0.172 in the second moment with these same charges. This rules out simply substituting zero into the certificate. It does not rule out different charges, different event decompositions or equality itself.

## [EXACT BOUND] B. Effective approximation

**[EXACT BOUND]** Let \(h_{\tau,K}\) impose all loops for arms of length at most K. For \(\tau\ge400\) the certified approximation is

\[
 0\le h_{\tau,K}-C(\tau)\le
 -\log_2\left(1-\min\{0.0094,1.28(1.00668)^{-\tau}(0.756)^K\}\right).
\]

| [EXACT BOUND] Arm cutoff K | Maximum loss in bits/nt for every threshold at least 400 |
|---:|---:|
| 10 | 0.007874281644 |
| 20 | 0.000478978846 |
| 40 | 0.000001781068 |
| 80 | 0.000000000025 |

**[EXACT BOUND]** Each cutoff is a finite problem. For example take the first loop length of at least 30 whose penalty is at least \(224(K-1)-\tau\). At and beyond this length no excluded arm of length at most K is possible, since the loop cost is nondecreasing there. Enumerating all remaining exclusions gives a finite prefix automaton. Its growth factor is the largest spectral radius among reachable components, which can in principle be enclosed by rational polynomial root isolation. The table bounds truncation error alone. No numerical evaluation of these potentially enormous automata is claimed.

**[EXACT BOUND]** For a span cutoff \(S\ge60\), the same logarithmic error bound applies with charge

\[
 \min\left\{0.0094,
 1.28(1.00668)^{-\tau}(0.756)^{\lfloor S/4\rfloor}
 +8.741(1.0081)^{-\tau}(2/S)^{1/5}\right\}.
\]
This tends to zero at each covered threshold. The span and arm cutoffs must not be interchanged.

## [EXACT BOUND] C. The threshold curve

**[EXACT BOUND]** Let \(\lambda\) be the growth factor with only runs and quadruplexes enforced. The verifier constructs the 275-state graph and gives
\[
 1.982350052691<\log_2\lambda<1.982350052692 .
\]
For every finite nonnegative integer threshold the capacity is strictly below this limit. For \(\tau\ge400\) the deficit is at most
\[
 -\log_2\left(1-\min\{0.0094,1.28(1.00668)^{-\tau},8.741(1.0081)^{-\tau}\}\right).
\]
The proof also gives a positive lower bound on the deficit at every finite threshold. Thus the convergence is exponentially fast, and the curve has infinitely many strict jumps. With the integer energy convention the real extension is constant on each interval \([j,j+1)\). The argument does not locate every jump.

| [EXACT BOUND] Threshold | Certified strict lower rate, bits/nt |
|---:|---:|
| 400 | 1.9687245787 |
| 600 | 1.9687245787 |
| 800 | 1.9733977927 |
| 1000 | 1.9799914608 |
| 1500 | 1.9822800166 |
| 2000 | 1.9823488124 |

**[EXACT BOUND]** The repeated table entry reflects a bound, not a proved plateau. The verifier uses the unrounded geometric constants for this table.

## [EXACT BOUND] A correction to the finite-state argument

**[EXACT BOUND]** For every finite nonnegative threshold both the pre-GC and filtered finite-word languages are nonregular. The proof uses eventual periodicity of powers of the transformation of a fixed two-letter block in a hypothetical finite automaton. Every test word in that family is GC-compliant. This separates nonregularity due to stems from nonregularity that might arise from the composition filter alone. It does not exclude accidental equality of the numerical capacity with the logarithm of a finite matrix spectral radius. The stronger numerical inference in the manuscript should be removed when revising it.

## [EXACT BOUND] Replay and scope

Run from this directory with Python 3.9 or later.

```sh
python3 -I -B verify_r10.py
```

**[EXACT BOUND]** The verifier checks the reference Lean SHA-256, computes the two charge moments by integer dynamic programming and geometric bounds, checks all local lemma inequalities, constructs the run and quadruplex graph, and verifies the tilted exceptions and error estimates. It uses standard-library integers and rational arithmetic. Logarithms first enclose their arguments on a grid of denominator \(10^{20}\), then use the odd series through degree 139 with remainder bounded by \(2z^{141}/[141(1-z^2)]\) at \(z=(x-1)/(x+1)\). The analytic deductions are in the proof insert. They have not been formalized in Lean.

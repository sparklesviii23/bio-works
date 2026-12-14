# Infinite-span capacity and finite-length error

Pomirleanu Vlad-Andrei

**[EXACT BOUND]** In the [locked model](../capacity_tightening/BASELINE_LOCK.md), the threshold range with proved GC preservation extends from the [previous result](../capacity_tightening_r10/CERTIFIED_BOUNDS_R10.md) at 400 and above to **every integer threshold at least 297**. The threshold is in dcal/mol. A violation has energy strictly below the negative threshold. The real extension uses the floor of the threshold.

## A. Pressure and composition

**[EXACT BOUND]** Let \(A_n\) count admissible words before the whole-word GC interval, and \(N_n\) after it. Use base-two pressure \(P_\tau(s)\) with multiplier \(2^s\) per GC letter. For \(\tau\ge297\),

\[
\lim_{n\to\infty} n^{-1}\log_2 N_n
=C(\tau)=P_\tau(0)=\lim_{S\to\infty}h^{\rm span}_{\tau,S}
=\min_{s\in\mathbb R}\big[P_\tau(s)-\min(0.4s,0.6s)\big].
\]

**[EXACT BOUND]** Zero is the unique minimizing tilt. The entire subgradient interval at zero lies inside \((0.403,0.597)\). Differentiability is unnecessary. For \(n\ge2000\), \(N_n\ge A_n/2\ge3.868^n/2\).

The [proof](LATEX_THEOREMS_DROPIN_R11.tex) counts assignments on arbitrary finite subsets of the integer line. Deleting a site exposes endpoints where fewer exclusions fit. Deleting a whole arm from such an endpoint is cheaper than applying the interior estimate at each step. A separate reduction discards witnesses whenever either end pair can already be removed while preserving a violation. This reduction works because the two deletions preserve or reduce the span. The comparison works for arbitrary subfamilies of the retained events.

## B. Effective approximation

**[EXACT BOUND]** For an arm cutoff K retaining every loop, the pre-GC entropy exceeds capacity by at most the following amounts, uniformly for \(\tau\ge297\). These are truncation errors in bits/nt. They do not evaluate the entropy of the truncated system.

| [EXACT BOUND] K | Upper error |
|---:|---:|
| 10 | 0.017593773964 |
| 20 | 0.001109937138 |
| 40 | 0.000004466502 |
| 80 | 0.000000000073 |

**[EXACT BOUND]** For a span cutoff \(S\ge60\), define

\[
 w_S=\min\{0.0208,\ 1.38(1.00668)^{-\tau}(0.759)^{\lfloor S/4\rfloor}
 +10.391(1.0081)^{-\tau}(2/S)^{1/5}\}.
\]

**[EXACT BOUND]** Set \(w_j=0.0208\) for smaller positive indices. Then
\[
 0\le h^{\rm span}_{\tau,S}-C(\tau)\le -\log_2(1-w_S).
\]
A direct finite-word estimate also holds for every \(n\ge1\),
\[
 0\le n^{-1}\log_2 A_n-C(\tau)
 \le E_n=\frac{8\log_2(1/a)-\sum_{j=1}^n\log_2(1-w_j)}{n}
 =O(n^{-1/5}).
\]
For \(n\ge2000\) the filtered rate lies between \(C(\tau)-1/n\) and \(C(\tau)+E_n\). One can always use \(a=0.689\) in this error formula. The proof separates blocks by absent sites, restores crossing stems grouped by their starting position, then fills the gaps. It requires no finite-memory assumption.

## C. Threshold curve

**[EXACT BOUND]** The table gives strict lower rates in bits/nt. The deletion parameters apply from each listed threshold to just before the next. The verifier checks each integer separately through 600 because minimal witness sets can change with the threshold. For 601 and above a single geometric comparison uses \(a=0.8,b=0.965\).

| [EXACT BOUND] Threshold | a | b | Strict lower rate |
|---:|---:|---:|---:|
| 297 | .6890 | .9551 | 1.9520309199 |
| 298 | .6990 | .9562 | 1.9535979771 |
| 299 | .7080 | .9572 | 1.9549971824 |
| 300 | .7140 | .9579 | 1.9559708849 |
| 325 | .7900 | .9670 | 1.9671905915 |
| 350 | .8300 | .9720 | 1.9720834637 |
| 375 | .8500 | .9750 | 1.9747617208 |
| 400 | .8700 | .9770 | 1.9767008181 |
| 450 | .8900 | .9790 | 1.9789433788 |
| 500 | .9100 | .9810 | 1.9803313964 |
| 550 | .9100 | .9820 | 1.9810649237 |
| 600 | .9200 | .9820 | 1.9815341542 |

**[EXACT BOUND]** Combining the [zero-threshold interval](../capacity_tightening_r9/CERTIFIED_BOUNDS_R9.md) with these estimates gives
\[
 C(297)-C(0)>0.0043886899,\qquad C(400)-C(0)>0.0290585881.
\]
There is a strict jump somewhere from 1 through 297. Increasing lower bounds alone do not prove adjacent strict jumps. The earlier limiting upper bound still gives \(C(400)<1.982350052692\).

**[EXACT BOUND]** The smallest threshold certified here is 297. Its optimality is unknown. The interval \(1.76277386<C(0)<1.94764223\) remains unchanged. This argument does not prove GC preservation at zero.

## Reproduction

Run `python3 -I -B verify_r11.py` here. The [verifier](verify_r11.py) uses the Python standard library and compiles the [counting kernel](count.cpp) in a temporary directory. The proof insert compiles in an article with amsmath and amssymb. The arithmetic checks complement the written proof. They do not constitute a Lean formalization.

**[EXACT BOUND]** The verifier pins the SHA-256 digests of the reference Lean file and the C++17 kernel, tests separate single-bit changes in both temporary copies and a changed coefficient, and regenerates the count table. For arm lengths 3 through 6 it also compares selected entries with direct enumeration, requiring equality when long loops are excluded by score and an upper enclosure otherwise. The short-loop difference array uses unsigned modular arithmetic. Its recovered counts are bounded by \(27\cdot4^{27}<2^{64}\). Scaled radii are checked against \(2^{72}\), so the total per long-loop entry including rounding is bounded by \((2^{72}+10^4)4^{27}<2^{127}\). Logarithms use rational series with an explicit positive remainder bound. No fitted values enter the inequalities.

**[EMPIRICAL ESTIMATE]** A local replay took 10.62 seconds with peak resident memory of 102,531,072 bytes.

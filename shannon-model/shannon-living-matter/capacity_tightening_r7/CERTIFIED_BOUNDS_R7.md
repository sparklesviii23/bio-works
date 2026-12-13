# Single-stem capacity at threshold zero, Round 7

Pomirleanu Vlad-Andrei

## [EXACT BOUND] Result

\[
 1.76269748 < \log_2(3.39332)
 \le \liminf_{n\to\infty} n^{-1}\log_2 N_n
 \le C(0)\le\log_2(3.857436)<1.94764223 .
\]

**[EXACT BOUND]** For every integer \(n\ge8280\), \(N_n\ge 3.39332^n/2\). The lower endpoint rises by 0.00005102 bits/nt on the displayed grid. The upper endpoint is the [Round 6 theorem](../capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md), taken as given. The improvement comes from adjusting endpoint weights on the existing eleven-letter graph. The width-12 graph exceeds 1.82 before the remaining stem and GC tests. A full-model lower rate above 1.7867 remains open.

| [EXACT BOUND] Round | Strict lower | Strict upper | Displayed width in bits/nt |
|---|---:|---:|---:|
| 1 | 1.68606390 | 1.95079313 | 0.26472923 |
| 2 | 1.75475925 | 1.94997636 | 0.19521711 |
| 3 | 1.76109800 | 1.94884041 | 0.18774241 |
| 4 | 1.76134910 | 1.94774395 | 0.18639485 |
| 5 | 1.76264646 | 1.94774395 | 0.18509749 |
| 6 | 1.76264646 | 1.94764223 | 0.18499577 |
| 7 | 1.76269748 | 1.94764223 | 0.18494475 |

**[EXACT BOUND]** The [locked model](../capacity_tightening/BASELINE_LOCK.md) uses A,C,G,T as digits 0 through 3. Reverse complementation reverses the order and subtracts each digit from three. Stack magnitudes are compared strictly against the integer loop penalty plus five for outer-left A or T. The minimum loop is three. For the last table index x at or below l the extension adds \(\lfloor\lfloor\log_2\lfloor l^{2606}/x^{2606}\rfloor\rfloor/25\rfloor\). The GC endpoints are included. Banning GGG implies NoGQ. One or two pairs cannot violate the energy test.

## [EXACT BOUND] Endpoint adjustment and finite counts

**[EXACT BOUND]** The three original data files are copied locally from Round 5. The verifier reconstructs 1,385,609 allowed eleven-letter edges, checks runs and GGG and excludes both members occurring together in any reverse-complement pair. Any longer stem would contain opposing eleven-letter arms. Merging ten-letter histories with the same four successor classes leaves 14,828 live classes. A nonzero edge ending in a class without outgoing live paths cannot occur because the checked positive column h satisfies \(3.450245h\le Ah\le3.450247h\) on the live classes, with sink value zero.

**[EXACT BOUND]** Write \(F_j\) for graph paths counted by starting and ending class that can survive the necessary tests for a shortest first failure of span j, with least arm length breaking ties. For \(b=3.39332\) recompute a rounded upper column \(d\ge\sum_j b^{1-j}F_jr\) using the original charge column r. The following details specify the computation in the [Round 5 loop proof](../capacity_tightening_r5/LATEX_THEOREMS_DROPIN_R5.tex) at the new discount.

1. **[EXACT BOUND]** Enumerate opposing arms of lengths 3 through 10 supported in the graph. The penalty at 391 rules out every larger loop by monotonicity beyond 30. Reject a template if any proper aligned subarm of length a with i trailing letters is negative at loop \(l+2i\). This leaves 38,371 arms, 2,828,877 templates and largest loop 344.
2. **[EXACT BOUND]** Process loop letters backwards. For loops below 12 process the entire loop on the right. Otherwise reserve nine letters at the left and up to fourteen on the right. At backward step j a segment of length a from 3 to 5 with i trailing arm letters can forbid a match at gap \(j-a+i\) on the right or its reverse complement at gap \(9-j+i\) on the left. Retain only negative matches at gaps at least three, and require overlapping retained matches to disagree in their intersection. The events newly excluded at a given step are disjoint. Earlier intersecting events are impossible under the new match. Thus subtract the forced match applied to the column a steps earlier. Round positive terms up and subtracted terms down for the upper estimate, reversing directions for the lower estimate. Each single-letter discount encloses \(1/b\) on a binary grid of denominator \(2^{32}\). Apply the left operator to the summed upper input using positivity.
3. **[EXACT BOUND]** For d unprocessed middle letters use only tests internal to the middle. Bound the right column by h times its largest row ratio. Set \(L=3.450247\). The middle map on h is bounded by \(L^d\eta_d h\). To compute this, start from 56,013,887 legal fourteen-letter contexts, remembering a fifteenth or sixteenth letter only where the initial letters can still complete a violation through span 17. The missing letters of each candidate are forced. Deleting forbidden completions and retaining all pending ones gives 63,719,919 live contexts with transfer T. Start with h on the final ten letters and iterate T divided by L with ceilings from length 14 through 75. At multiples of five sum the four-letter completions of the first ten emitted digits, normalize by \(L^4\), and prepend ten normalized graph steps. This allows every valid start and ignores any extra restrictions across the boundary. Divide by h, maximize, and round up to units of \(10^{-5}\). Carry the minimum forward starting from one because an additional terminal step costs at most L on h. At 75 use the fresh bound alone. The verified \(Tx_{75}\le3.4242x_{75}\) propagates the estimate thereafter with factor \(3.4242/L\) and upward rounding. The calculation gives \(\eta_{350}=0.07641\).
4. **[EXACT BOUND]** Keep the charges fixed. Starting at \(f_0=r\), iterate \(f_{i+1}=\min(r,\lfloor(Af_i-d)/b\rfloor)\) componentwise. The fixed point is reached at index 36. Every live row passes \(0<f\le r\) and \(100000(Af-d)\ge339332f\). Since the true failure matrices are nonnegative, the original upper charges also cover f. This separates the column used to estimate losses from the one used to prove growth.

**[EXACT BOUND]** The [insert](LATEX_THEOREMS_DROPIN_R7.tex) proves divergence from the last inequality and converts it into an all-length count by submultiplicativity. For GC exceptions the tilted matrix U multiplies GC edges by t. Starting from \(2^{42}\mathbf1\), form \(q_{i+1}=\lceil100Uq_i/a\rceil\). The verified \(Uq_j\le\lambda q_j\) implies \(U^N\mathbf1\le2^{-42}(a/100)^j\lambda^{N-j}q_j\) for \(N\ge j\). Use \((t,a,j,\lambda)=(1.55,431,60,4.3700)\) on the base graph and \((0.73,299,55,2.9913)\) on T. Summing over the base starts costs at most \(14828\cdot2^{22}(431/437)^{60}<2^{36}\). For initial fourteen-letter words i of GC count g check
\[
 \sum_i 73^g100^{14-g}\lceil(q_{55})_i/2^{39}\rceil\le24\cdot299^{14}.
\]
This gives a low-tail prefactor at most \(3(2.99/2.9913)^{69}\le3\). Divide by the minimum tilted weight on each exceptional side. The two fifth-power ratios in the insert are below one, and their powers at index 1656 give total loss below half of \(b^{8280}\).

## [EXACT BOUND] Weighted branching and tail subtraction

**[EXACT BOUND]** Let \(w(x)=\alpha^{g(x)}\delta^{h(x)}\), where g counts GC letters and h counts adjacent GC letters in pairs, including equal pairs. Use factors in \((0,1]\). Conditional weights \(w_y(u)=w(yu)/w(y)\) telescope across block boundaries. If every m-step conditional probability is at most \(w_y(u)\gamma^{-m}\), the same estimate at arbitrary lengths holds with prefactor \(R=\max(1,\gamma/(\alpha\delta))^{m-1}\), by bounding the leftover probability by one. Omitting that leftover weight without compensation would be invalid.

**[EXACT BOUND]** A stronger construction uses a positive column q on a deterministic graph with weighted adjacency M and \(Mq\ge\lambda q\). Give each edge probability equal to its conditional weight times its successor q divided by the row product. A path has probability at most \((\max q/\min q)w_y(u)\lambda^{-|u|}\). The last letter of the history is part of the state. Starting with a fixed context can only decrease the first factor relative to the standalone weight. On the GGG-free span-13 graph at \((0.70,0.90)\) the verifier obtains \(\lambda=3.247590\) and ratio \(976583/256877<(3.247590/3.1)^{29}\). Thus the weighted block condition holds with m=29 and \(\gamma=3.1\). For arbitrary lengths the direct ratio suffices. The seven checked single-letter factors are 0.70, 0.75, 0.80, 0.85, 0.90, 0.95 and 0.98 at fixed adjacency factor 0.90. The largest local lower quotient divided by \(\alpha^{2/5}\) occurs at 0.98 by fifth powers. This optimizes only the tested local comparison before any losses.

**[EXACT BOUND]** Both transfer tests in core.cpp use twelve-letter contexts, starting at one million on every legal context. At each of 35 updates take integer row products v with coefficients scaled by one million. Replace each live entry by
\[
 1+\left\lfloor\frac{1+\lfloor v_i/10^5\rfloor}
 {1+\lfloor\max v/10^{11}\rfloor}\right\rfloor .
\]
The next product checks row ratios by integer floors and ceilings. Positivity on legal states and closure under allowed shifts suffice. Normalization bounds entries by 1,000,003, so four products with coefficients below 21 million fit in 64 bits.

**[EXACT BOUND]** For the arm estimate omit the GGG ban and use the cubed transition weights times \(t^{2s}\), where s is the stack magnitude and \(t=1.00668\), rounding up to millionths. For each distinct right arm choose a witnessing loop. The first 28 possible loop lengths contribute at most 28. For larger loops strict negativity and \(t^{2606}\ge2^{25}\) give \(l<30t^{S-630}\), with S the sum of stack magnitudes. Group by g and h, both preserved by reverse complementation. Within each group the D chosen lengths are distinct, so \(D^3/3\le\sum l^2\). Multiply by the common cubed weight. The sum of \(w(u)^3t^{2S(u)}\) over legal left arms is bounded by \(20V(13.846120)^{k-12}\), using the positive column ratio below 20 and maximum row quotient 13.846120. Here V is the unrestricted sum of \(t^{2S}\) at length twelve. The replay verifies \(2700\cdot20V<100^3 t^{1260}(2.402)^{36}\) and \(13.846120<2.402^3\). Summing at most \((k+1)^2\) group bounds gives
\[
 D_k^w\le28+100(k+1)^2(2.402)^k\quad(k\ge12).
\]

**[EXACT BOUND]** For \(\beta=\gamma z>2.402\), \(K\ge11\), \(x=2.402/\beta\), the weighted discounted tail satisfies
\[
 T_K^w=\beta\sum_{k>K}D_k^w\beta^{-k}
 \le\beta\left[\frac{28\beta^{-K-1}}{1-1/\beta}
 +100(K+2)^2x^{K+1}\frac{1+x}{(1-x)^3}\right].
\]
Use \(K+2+j\le(K+2)(1+j)\). At \(K=300,\beta=3\) the replay verifies \(3.1^{28}T_K^w<0.1\), covering even a prefactor much larger than the direct column ratio. The insert shows that \(R T_K^w\) plus the corresponding intermediate charges must fit within \(\gamma-\beta\). The tail alone does not establish survival.

**[EXACT BOUND]** For a tilted weighted sum bounded by \(B_t\lambda_t^n\), multiplying by \(t^g\) with t below one for the low side and above one for the high side bounds exceptional weight by \(B_t(\lambda_t/t^a)^n\) at the respective boundary \(a=2/5,3/5\). If both rates are strictly below the surviving weighted base, eventually both tails together cost at most half the guaranteed mass. The insert converts the rest by \(w\le\alpha^{2n/5}\). The two verified GC tests for the final count are the unweighted ones above. There is no certified weighted survival rate on the selectively pruned graph.

## [EXACT BOUND] Selective pruning audit

**[EXACT BOUND]** rank.py groups legal opposing arms of lengths 4, 5 and 6 into 2,425 unordered pairs, including self-complements once. Each orientation contributes separately unless identical. The ranking is exact for a scalar upper estimate. It is not the full matrix charge. For span above 13, reject proper aligned negative witnesses as before. The first stopping lengths at or above 30 are 40, 176 and 781 since the loop cost then reaches \(224(k-1)\). Use \(a=\min(4,\lfloor l/2\rfloor)\), \(c=\min(4,l-a)\). Let L and R sum the standalone weights of the a initial and c final loop letters that pass all internal tests together with their respective adjacent arm, including GGG exclusion. Dropping cross-boundary adjacency penalties and all middle restrictions bounds the charge for orientation u by the sum over retained loops of
\[
 3^{1-2k-l}w(u)w(\mathrm{rc}(u))LR(3.4)^{l-a-c}.
\]
All terms share denominator \(300^{800}\). Of the pairs, 2,365 have positive initial charge. Sort by decreasing charge, breaking ties lexicographically on the smaller member. Ban that member, skipping eliminated pairs and removing all pairs containing a banned factor in either arm. Hold the other scores fixed. This is a conservative two-sided test with four-letter boundaries. It does not recompute the full Round 5 matrix after each ban.

**[EXACT BOUND]** The free weighted alphabet has total at most 3.4, so a scalar target of 3 leaves at most 0.4. The first crossing takes 1,048 bans and leaves a score in \([0.399436,0.399437)\). On five-letter histories enforce the bans, runs and GGG while dropping span tests for an upper comparison. Sixty normalized integer steps yield a positive column whose final upper quotients are as follows.

| [EXACT BOUND] Bans | Weighted upper | Unweighted upper |
|---:|---:|---:|
| 500 | 3.158414 | 3.635644 |
| 1,048 | 2.933673 | 3.281420 |

**[EXACT BOUND]** Before the crossing this particular subtraction exceeds or exhausts the free budget. At and after it even the relaxed weighted graph cannot sustain 3, and its unweighted growth is below 3.39332. No further pruning to a nonempty uniformly branching core of the target rate is possible since repeated blocks would contradict the upper quotient. This stops this ranking experiment before charging arms 7 through 300. The result does not exclude other rankings, different orientations, or a middle transfer retaining more constraints.

## [EXACT BOUND] Width-12 fallback

**[EXACT BOUND]** For each run-safe, GGG-free twelve-letter word discard self-complements. Prefer the word if its opposite contains GGG. Otherwise compare the number of eleven-letter ends in the original graph, then the excess of C over G, then prefer the smaller base-four index. Opposing words cannot both win. The resulting graph prevents all stems of twelve or more pairs. On eleven-letter states start at \(10^{12}\mathbf1\) and apply \(x\leftarrow\lfloor10Ax/35\rfloor\) seventy times. No positive product truncates to zero. Zero states therefore have no path of length 70. The final row inequalities give
\[
 3.540550\le\lambda_{12}\le3.540551,\qquad
 \log_2\lambda_{12}>1.82397349.
\]
The upper comparison applies to all recurrent states, and a positive entry suffices for the lower comparison.

**[EXACT BOUND]** Opposing eleven-letter indices 23142 and 1676991 both have an incoming edge and positive continuation column. For the former the stack magnitude after terminal adjustment is 1806. At loop 50,000 the penalty is 1745, while every proper aligned subarm scores at most 1706 and has no smaller penalty. Thus a scalar estimate replacing the whole loop by \(3.540550^{50000}\) already gives a term above four at discount 3.39332, since \((3.540550/3.39332)^{50000}>4^{21}\) and \((4/3.39332)^{21}>4\). This diagnoses the cost of using a uniform whole-loop growth estimate. It gives no lower bound on the number of actual failures. A full two-sided span transfer on this graph remains unresolved.

## [EXACT BOUND] Replay

Run from this directory with Python 3.9+ and C++17 supporting unsigned 128-bit arithmetic.

```sh
python3 -B verify_all_certificates_r7.py
```

**[EXACT BOUND]** The verifier checks the eight certificate files and the locked Lean digest `1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789`. It regenerates the comparisons with integer or rational arithmetic. For log ratios the odd series through 119 at \(z=(x-1)/(x+1)\) has remainder at most \(2z^{121}/(121(1-z^2))\) for the positive arguments used here. No earlier verifier or external package is needed. The integrity check assumes a trusted verifier.

**[EMPIRICAL ESTIMATE]** On macOS, `/usr/bin/time -l python3 -B verify_all_certificates_r7.py` exited 0 in 113.89 seconds with reported peak RSS 3,186,163,712 bytes. Nine separate one-bit mutations and a numerator change in temporary copies each returned status 1. The insert compiled without warnings in a Tectonic article wrapper with amsmath.

# Round 9. GC frequency and capacity at threshold zero

Pomirleanu Vlad-Andrei

## [EXACT BOUND] Result and remaining question

\[
 1.76277386 < \log_2(3.39349964)
 \le \liminf_n n^{-1}\log_2N_n
 \le C(0)\le\log_2(3.857436)<1.94764223 .
\]

**[EXACT BOUND]** For every integer \(n\ge6655\), \(N_n\ge3.39349964^n/2\). The upper endpoint uses [Round 6](../capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md). The displayed width is 0.18486837 bits/nt, down from 0.18488969 in Round 8. The [insert](LATEX_THEOREMS_DROPIN_R9.tex) proves the count and frequency comparisons.

**[EXACT BOUND]** For the infinite model with GC deferred, every stationary entropy maximizer has GC mean strictly between 0.247 and 0.695. This concerns the full locked run, quadruplex and single-stem restrictions. It does not imply that either extremal mean is in [0.4,0.6]. Equality with the pre-GC limit remains unresolved.

## [EXACT BOUND] Decision on the proposed secant certificate

**[EXACT BOUND]** The certificate fails even with every stem through span 20 and NoGQ. The low-GC test alone requires more than \(\log_2(3.65)>1.86789646\) bits/nt at every such cutoff. Even perfect counting on the proposed width-12 graph cannot exceed \(\log_2(3.540551)<1.82397390\). This obstruction does not depend on the tilt grid, the tightness of a row upper bound, or losses from the two-sided subtraction. It rules out that pairing of finite-span upper and lower methods. It does not show that GC changes the infinite capacity.

**[EXACT BOUND]** The highest certified pre-GC lower rate here is \(L_0=\log_2(3.39349964)\). The factor one half in the final count is a finite-length penalty. Removing the GC subtractions leaves the same exponential rate. Using the best certified piecewise-linear pressure upper functions from this sweep gives

\[
\begin{aligned}
U_{\rm lo}&=\log_2(3.233115)-\tfrac25\log_2(0.665),\\
U_{\rm hi}&=\log_2(5.770487)-\tfrac35\log_2(2.100),\\
1.9283543259&<L_{\rm req}=U_{\rm lo}<1.9283543260,\\
1.8864594834&<U_{\rm hi}<1.8864594835,\\
0.1655804658&<L_{\rm req}-L_0<0.1655804659 .
\end{aligned}
\]
**[EXACT BOUND]** The exact margin is \(\log_2(3.233115/3.39349964)-(2/5)\log_2(0.665)\). This is a margin for the chosen upper certificates. The infima of the underlying exact spectral pressures are enclosed separately below. Neither quantity measures a proved loss due to GC.

**[EXACT BOUND]** Even if one could optimize the true full span-20 pressure without row rounding or discretization, the required margin over the current lower certificate exceeds \(\log_2(3.65/3.39349964)>0.105122603\) bits/nt. Over the raw width-12 graph the shortfall exceeds \(\log_2(3.65/3.540551)>0.043922566\) bits/nt.

### [EXACT BOUND] Logical direction

**[EXACT BOUND]** With a negative tilt t, the strict low-side inequality implies \((P(t)-P(0))/t>0.4\), hence \(P'_-(0)>0.4\). With positive t the high-side inequality gives \(P'_+(0)<0.6\). Together they put the entire subgradient interval strictly inside the band. Mere intersection would not suffice. For instance slopes zero and one bracket the entire band without either endpoint belonging to it. The [Round 8 counterexample](../capacity_tightening_r8/CERTIFIED_BOUNDS_R8.md) shows why the distinction matters.

### [EXACT BOUND] Tilt sweep and continuous comparisons

**[EXACT BOUND]** Let a be the GC multiplier, so the tilt is \(\log_2 a\). Each cell below gives the minimizing pair (a, upper growth factor) before division by \(a^{2/5}\) or \(a^{3/5}\). The graph for these upper bounds omits NoGQ. It keeps all run exclusions. The last two graphs include all stems through 17, then at least six pairs at spans 18 and 19 and at least seven pairs at span 20 if present. The independent all-tilt obstruction uses the full set through 20, including NoGQ.

| [EXACT BOUND] Maximum span | Low pair | High pair |
|---|---|---|
| 13 | (0.660, 3.238028) | (1.990, 5.647667) |
| 15 | (0.660, 3.230129) | (2.050, 5.716567) |
| 17 | (0.665, 3.233537) | (2.050, 5.689678) |
| 19 selective | (0.665, 3.233136) | (2.050, 5.689649) |
| 20 selective | (0.665, 3.233115) | (2.100, 5.770487) |

**[EXACT BOUND]** The Aho–Corasick construction inserts minimal forbidden words in a trie, stores the rejecting transition rather than a terminal state, then fills missing transitions in breadth-first order using failure links. An inserted proper prefix cannot already end in a forbidden factor because the enumerator checks all shorter exclusions. Transitions into rejection have weight zero. For each tilt and state i the integer kernel computes \(v_i=1000(x_A+x_T)+1000a(x_C+x_G)\) with successor entries and starts from \(10^8\) on all live states. Updates replace a positive product by \(1+\lfloor v_i/(2000+2000a)\rfloor\), keeping zero products zero. Thus a zero entry after j steps has no live path of length j. The final minimum and maximum of \(v_i/(1000x_i)\) on positive entries, rounded outward to millionths, enclose the growth factor. Omitted states cannot support a cycle. The column entries never exceed their initial value plus the number of updates. Products and row comparisons fit unsigned 64-bit arithmetic.

**[EXACT BOUND]** Each graph gives a function bounding its pressure for all real tilts. Join the verified upper points in log coordinates, including the trivial upper point (0,2). Continue the left ray horizontally and the right ray with slope one. Convexity, monotonicity and the slope bound one prove validity. The infimum after subtracting the specified linear term occurs at a knot. The minimum over graphs commutes with the infimum over tilts. The replay compares fifth powers exactly. It range-reduces positive log arguments to [1,2], sums the odd series through degree 119 and bounds the remainder by \(2z^{121}/(121(1-z^2))\) with \(z=(x-1)/(x+1)\).

**[EXACT BOUND]** For the actual selective span-20 automaton, without interpolating its true pressure, the low-side infimum is strictly above \(\log_2(3.805)\) and at most \(U_{\rm lo}\). The high-side infimum is strictly above \(\log_2(3.689)\) and at most \(U_{\rm hi}\). Use multiplier triples (0.655,0.665,0.685) and (1.950,2.100,2.300). For the normalized growth, both outer lower bounds exceed the middle upper bound. Convexity in log coordinates traps a minimizer between the outer points. Each log-distance from the middle is at most twice the other. On each half extrapolate from the opposite outer point through the middle. If the middle lower bound is l and that opposite upper bound is h, the growth is at least \(l^3/h^2\). The verifier checks these inequalities in fifth powers. In particular the actual required margin for this automaton is greater than \(\log_2(3.805/3.39349964)\), even with an arbitrarily fine sweep.

### [EXACT BOUND] All tilts through full span 20

**[EXACT BOUND]** The [insert](LATEX_THEOREMS_DROPIN_R9.tex) proves the stronger cutoff-independent obstruction. The histogram kernel enumerates by arm and loop, discarding a candidate when its inner arm already violates the test, when it contains a four-run or when any shorter negative factor occurs. A shortest first failure is retained, and any duplicate at equal span only increases the loss estimate. Add the four run words separately and cover all quadruplex failures by summing the three gap weights. The replay verifies the induction at rational growth factors, with a second extrapolation outside the grid. In particular this covers all possible multipliers below one, including arbitrarily small ones. Adding exclusions only lowers pressure, so the lower comparison for full span 20 applies also to every requested weaker relaxation.

### [EXACT BOUND] Two-sided width-12 obstruction before GC

**[EXACT BOUND]** The width-12 graph is regenerated from the original eleven-letter table using the [Round 7 rule](../capacity_tightening_r7/CERTIFIED_BOUNDS_R7.md). Its raw growth lies in [3.540550,3.540551]. For a more direct test the replay evaluates a single retained two-sided charge using a span-13 middle. It stops on a budget violation. The obstruction below applies to this subtraction, with no GC filter. It does not rule out a stronger middle transfer or removal of states.

**[EXACT BOUND]** In base-four digits A,C,G,T = 0,1,2,3 take the two strings
`11220212100011001333` and `01213211010201033212131122`.
The first consists of an eleven-letter arm followed by nine loop letters. The second consists of fifteen loop letters followed by the opposite arm. Both pass the graph checks and all internal stem tests. Thus all nine left and fourteen right boundary tests pass even if overlapping matches are all tested. At loop 50,000 the terminal-adjusted stack magnitude is 1753 against penalty 1745. Every proper aligned subarm scores at most 1653 with no smaller loop penalty. Thus shortest aligned witness elimination retains the template.

**[EXACT BOUND]** The middle matrix M uses legal twelve-letter contexts of the width-12 graph, enforcing all stems through span 13 on the contexts and transitions. Start at the last twelve digits of the first string, index 4214911, and target the first twelve of the second, index 1697042. There are 49,988 transitions between these states because the target ends three loop letters before the right arm. Its first twelve digits already fix twelve of the last fifteen loop letters. The remaining three and the arm are forced. A twelve-step path from the final arm state to the first arm state verifies that the starting side has an incoming path and these witnesses lie on a closed walk of the width-12 graph.

**[EXACT BOUND]** From the target indicator apply M for 85 steps, optionally dividing by four with downward rounding. The resulting nonnegative x satisfies \(x\le M^{85}e\), \(Mx\ge3.5072x\), and the starting entry is 158352218858. Therefore the number of distinct labelled continuations through the middle is at least \(158352218858(3.5072)^{49903}\). Even at base 3.49 this single span-50022 charge exceeds \(10^{50}\) after division by \(3.49^{50021}\). With unit terminal weights the free budget is at most four. The same row fails for positive weights with maximum-to-minimum ratio at most \(10^{49}\), on the unpruned graph. The estimate concerns paths surviving these necessary tests, not actual first failures. It does not apply to a middle enforcing all spans through 17. Such a larger computation cannot close the proposed secants even with zero subtraction loss because the width-12 graph itself falls below the all-tilt threshold. No new width-12 capacity lower bound is claimed.

## [EXACT BOUND] Why span 13 cannot complete the pressure proof

**[EXACT BOUND]** Write P for the limiting pressure in [Round 8](../capacity_tightening_r8/LATEX_THEOREMS_DROPIN_R8.tex), and let F denote the span-13 growth factor with a multiplier a on C and G. For upper comparisons drop NoGQ, which enlarges the language. For lower comparisons impose GGG avoidance, which implies NoGQ. These two uses of F must be distinguished. The upper comparison at 0.37 and 4 bounds the two slopes of P at zero using the already proved lower bound on P(0).

**[EXACT BOUND]** For the lower comparisons, two narrow GC bands are (0.372,0.377) and (0.601,0.630). Each has unweighted growth above 3.5 in the GGG-free span-13 graph. For every multiplier below one, dividing the weighted growth by the multiplier raised to 0.4 retains at least the growth of the low band. For every multiplier above one, dividing by the multiplier raised to 0.6 retains at least the growth of the high band. Thus no choice of either multiplier on the full span-13 relaxation can certify the two Round 8 secant inequalities using a lower growth factor at most 3.5. This includes the new lower bound. The obstruction is specific to the comparison. The long-stem rules can reduce either band.

**[EXACT BOUND]** The transfer checks use twelve-letter contexts. Each valid append receives weight one or a. The matrix entries scaled by one million are exact. After 35 integer updates the verifier computes minimum downward-rounded and maximum upward-rounded row quotients against a positive column. These bound growth by iterating the row inequalities, independently of convergence. The comparison of each pair of tilted rates uses thousandth powers. Initial twelve-letter weights only affect finite multiplicative constants. The supplied checker reuses the hashed local kernel from Round 7.

## [EXACT BOUND] Numerical improvement and replay

**[EXACT BOUND]** The [Round 8 split estimates](../capacity_tightening_r8/CERTIFIED_BOUNDS_R8.md) are recomputed at its certified growth factor. This reduces the discounted losses. The search accepts a growth factor only after all 14,828 live row inequalities hold. The GC bounds come from the separate two tilted counts on this lower construction. They are not conclusions about the maximizing frequency of the larger infinite language.

Run both commands from this directory using Python 3.9+ and C++17 with unsigned 128-bit arithmetic.

```sh
python3 -B verify_all_certificates_r9.py
python3 -B verify_gc_r9.py
```

**[EXACT BOUND]** The first command is the standalone replay for the secant, lower count, all-tilt and width-12 results. It checks eleven certificate digests plus the locked Lean digest, and repeats the checks on temporary copies with one bit changed in each input and with one numerator changed separately. It requires status 1 from each corrupted copy. The second command independently reproduces the older supplementary span-13 frequency comparisons. The locked digest is `1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789`. The integrity checks assume a trusted verifier. Neither command needs TeX, network access or earlier verification scripts.

**[EMPIRICAL ESTIMATE]** The standalone verifier exited 0 in 352.62 seconds with largest reported process RSS 3,588,145,152 bytes on macOS. This is the process peak, not a simultaneous sum across workers. All thirteen tamper trials returned 1. The supplementary check took 15.88 seconds with reported peak RSS 152,518,656 bytes. The insert compiled without warnings in a Tectonic article wrapper with amsmath.

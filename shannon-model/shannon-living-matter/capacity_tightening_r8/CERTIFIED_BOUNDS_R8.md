# Single-stem capacity at threshold zero, Round 8

Pomirleanu Vlad-Andrei

## [EXACT BOUND] Certified result

\[
 1.76275254<\log_2(3.39344950)
 \le\liminf_n n^{-1}\log_2 N_n
 \le C(0)\le\log_2(3.857436)<1.94764223 .
\]

**[EXACT BOUND]** For every integer \(n\ge8280\), \(N_n\ge3.39344950^n/2\). The upper endpoint uses the [Round 6 theorem](../capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md). Exact equality is unresolved. The [proof insert](LATEX_THEOREMS_DROPIN_R8.tex) gives a sufficient condition for equality that does not require the local branching hypothesis.

| [EXACT BOUND] Round | Strict lower | Strict upper | Displayed width, bits/nt |
|---|---:|---:|---:|
| 1 | 1.68606390 | 1.95079313 | 0.26472923 |
| 2 | 1.75475925 | 1.94997636 | 0.19521711 |
| 3 | 1.76109800 | 1.94884041 | 0.18774241 |
| 4 | 1.76134910 | 1.94774395 | 0.18639485 |
| 5 | 1.76264646 | 1.94774395 | 0.18509749 |
| 6 | 1.76264646 | 1.94764223 | 0.18499577 |
| 7 | 1.76269748 | 1.94764223 | 0.18494475 |
| 8 | 1.76275254 | 1.94764223 | 0.18488969 |

## [EXACT BOUND] What remains to prove

**[EXACT BOUND]** Let \(L_n\) apply all tests in the [baseline](../capacity_tightening/BASELINE_LOCK.md) other than whole-word GC. Put \(g(u)=\#\{i:u_i\in\{G,C\}\}\). The base-two pressure is
\[
 P(t)=\inf_n n^{-1}\log_2\sum_{u\in L_n}2^{tg(u)} .
\]
For each t this equals the decreasing limit of the finite-span pressures. The two infima commute because the pre-GC tests are inherited by factors, and at any fixed length n all span cutoffs at least n give exactly the same words. Thus every long stem is already accounted for in this limit.

**[EXACT BOUND]** If either one-sided slope at zero lies in the closed interval [0.4,0.6], the answer is exactly \(P(0)=\log_2\lambda_*\). This includes an endpoint slope without a strict exponential GC gap. If both slopes are below 0.4, or both above 0.6, the answer is strictly smaller than \(P(0)\). In general the sharper upper bound is
\[
 U=\min_t\left[P(t)-\min(0.4t,0.6t)\right].
\]
Differentiability at one minimizing tilt suffices for \(C(0)=U\). More generally the insert proves this whenever a minimizing tilt has an extremal maximizing frequency at the required boundary, or in the band at zero. A corner whose two maximizing frequencies strictly straddle the required range can defeat this argument. No slope or differentiability assertion for the infinite locked model is assumed.

**[EXACT BOUND]** The proof constructs a stationary maximizing law by taking limits of averaged finite-word distributions. Its two extremal GC frequencies are the one-sided slopes. At an extremal frequency, conditioning on an invariant event preserves that frequency. For either boundary the supremum of the cumulative surplus is either infinite or, on the event where finite, gives a bounded-increment difference of identically distributed variables. This prevents eventual strict deficit even at zero drift. Almost every realization therefore has arbitrarily long compliant prefixes. Parsing by these prefixes bounds the entropy rate by the growth exponent of compliant words. This last step avoids any need for GC compliance at every length.

**[EXACT BOUND]** One sufficient finite certificate for the unweighted equality would be a lower bound H on \(P(0)\), a finite span S and positive a,b with
\[
 P_S(-a)+0.4a\le H,\qquad P_S(b)-0.6b\le H .
\]
Indeed convexity sandwiches both slopes between the two corresponding secants of P. With powers of two of the tilts rational, these comparisons reduce to tilted row bounds and integer powers. The present lower certificate is too small to use the Round 6 span-13 comparisons this way. A mean from one finite span does not certify either limiting slope.

**[EXACT BOUND]** A general counterexample explains the missing step. Take the factorial union of all binary words on A,T, all binary words on C,G, and all factors of the periodic word ACAC repeated indefinitely. Its pressure is \(1+\max(0,t)\), and its compliant capacity is zero although U is one. Mixing the first two maximizing laws gives mean one half but no compliant sample words. This example concerns a different language and disproves only a general inference from a mixed mean.

## [EXACT BOUND] Numerical certificate

**[EXACT BOUND]** The local data and all tests of the [Round 7 proof](../capacity_tightening_r7/CERTIFIED_BOUNDS_R7.md) are retained. The change is in how the two-sided loop estimates are combined. For a shortest terminal failure, all right-side tests of lengths 10 through 18 that fit after reserving nine letters on the left are necessary. The estimates need not describe the same enlarged set of paths. They each bound the same true path count. For loops through 23 use the previous direct transfer. For longer loops take the least upper bound among the available splits separately for each length and arm, then sum and apply the positive left transfer. The insert gives the formula. The old split at 14 remains available. The tested graph still bans opposing eleven-letter windows, so its entropy ceiling remains in force.

**[EXACT BOUND]** At discount \(b_0=3.39332\) let D bound all first-failure charges with terminal column r. For each trial \(b\ge b_0\) start at r and apply \(f\mapsto\min(r,\lfloor(Af-D)/b\rfloor)\) at most 250 times. The final direct checks require positivity, \(f\le r\) and
\[
 10^8 Af\ge339344950 f+10^8 D .
\]
Only passing rows count. Failure to find a column within the iteration limit would not prove impossibility. All true span-j charges scale as \(b^{1-j}\) and have nonnegative path matrices. Thus the original D covers the new terminal column and the larger base. The divergence proof and factorial count in Round 7 give at least \(b^n\) words before whole-word GC. The two tilted exceptional counts total less than \(b_0^n/2\) for \(n\ge8280\), which proves the stated finite guarantee.

## [EXACT BOUND] Replay

Run in this directory with Python 3.9+ and C++17 supporting unsigned 128-bit arithmetic.

```sh
python3 -B verify_all_certificates_r8.py
```

**[EXACT BOUND]** The new outputs are `RESULT 339344950` and `Lower rate in units of 1e-8: 176275254`. Divide both integers by 100,000,000. The last two printed lines repeat the weaker Round 7 baseline checked in the same run. The log enclosure sums the odd series through degree 119 with remainder at most \(2z^{121}/(121(1-z^2))\) for \(z=(x-1)/(x+1)\). The verifier hashes eight certificate files and the locked Lean input with digest `1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789`. The numerical checks use local inputs only. The conditional pressure theorem is a mathematical proof, not a numerical verification of its hypothesis.

**[EMPIRICAL ESTIMATE]** The verifier exited 0 in 155.66 seconds with reported peak RSS 3,189,866,496 bytes on macOS. All nine single-bit mutations and the numerator mutation in temporary copies returned status 1. The insert compiled without warnings in a Tectonic article wrapper using amsmath.

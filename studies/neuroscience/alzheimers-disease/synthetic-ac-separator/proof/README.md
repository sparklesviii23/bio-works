# Why a loop can reveal a hidden delay

Observe how quickly a score changes when exposure rises and falls. At the same exposure, **C** always gives the same benefit rate. **A** still carries some of the previous exposure, so the rate can take a different route on the way back. **B** keeps the benefit after exposure falls, provided protection has already reached its ceiling.

**Takeaway.** Match the input on the outward and return legs, compare local rates, then inspect a low plateau. Entire cycles can have identical total benefit under A and C even when the path between the endpoints separates them perfectly in the absence of noise.

These are mathematical results for synthetic experiments. They do not determine the mechanism in any person. A signal in a biomarker only transfers to these conclusions if its relationship to the modeled state is established.

## 1. Definitions and scope

Take time in any one consistent unit. The horizontal axis is the effective biological input u. Its value lies in [0,1] in the normalized examples. A nominal dose, a serum assay and an exposure estimate may have different timing and nonlinear scales. The vertical axis is the instantaneous **rate of benefit** x after removing the untreated trajectory. For a decline score that rises as disease worsens, use the rate of untreated worsening minus the rate of treated worsening. Integrating x gives cumulative benefit. Reversing the sign on the vertical axis reverses every signed area.

The normalized models used in the proofs are

| Model | Response rule | Starting at full benefit, then setting u to r < 1 |
|---|---|---|
| A, reversible state | x′ = k(u−x), k = log(2)/h > 0 | Decays continuously toward r |
| B, stored benefit rate | x′ = k max(u−x,0) | Stays at 1 |
| C, direct response | x = u | Immediately takes the value r |

Here h denotes a response half-time. A time-independent transformation of exposure can be absorbed into u. Sections 2 and 3 explain when the raw exposure itself also works. A fixed positive gain scales area. A constant offset in the rate cancels on an input loop. The permanent model in this table stores a **rate**. A permanent difference in cumulative score with no ongoing rate advantage is a different hypothesis.

The simulation's observation model, measurement channels and the probability of correct classification require separate evaluation. The proofs concern the latent equations. There is no distribution-free accuracy guarantee for noisy data.

## 2. Continuous hysteresis and an exact tie in coarse scores

Let u be continuous on [a,b], let u(a)=u(b)=u₀, and plot (u,x). The two endpoints may have different x values. Close the curve at u₀ by a vertical segment. Use the signed area

    L = ∫ₐᵇ (u−u₀) x′ dt = −∫ₐᵇ x du.

The first integral only needs a continuously differentiable x. The second agrees by integration by parts on smooth pieces. The closing edge contributes zero in either convention. For multiple loops the formula counts oriented area with multiplicity.

**A.** Substitute u=x+x′/k and integrate exactly.

    L = (1/k) ∫ₐᵇ (x′)² dt + [(x(b)−u₀)² − (x(a)−u₀)²]/2.

The endpoint term is zero on a periodic orbit. For an equilibrium start it is nonnegative, even if recovery is incomplete. Whenever u moves away from its starting value, x′ cannot vanish everywhere. Continuity then gives a strictly positive integral. This result covers any nonconstant continuous excursion, including ramps with flat portions. A mismatched initial state can make the endpoint correction negative. With unequal endpoint inputs the formula still evaluates the indicated integral, but a vertical closing edge alone no longer closes the curve.

**C.** More generally let x=f(u), with f time-independent and continuous and F a primitive of f. On a smooth leg, ∫f(u)du=F(u_end)−F(u_start). The increments telescope over any finite number of legs, including traversals in opposite directions and pauses. A return to the same input gives exactly zero area. This does not require the direct response to be linear.

**B.** If the state is already 1 and the excursion never exceeds 1, the constant solution satisfies the stored-state equation. The right side is Lipschitz in the state, so this is the unique continuation. Its area is also zero. Distinguish it from C by comparing the retained rate to the fully exposed rate. A prior state below the ceiling can grow during the experiment, so this zero-area conclusion for B needs the stated initialization.

**How a coarse chart can miss everything.** With the same target and gain in A and C, integrating A gives

    ∫ₐᵇ (u−x) dt = [x(b)−x(a)]/k.

Thus if x returns to its starting value at every observation boundary, A and C can have identical cumulative observations at *every one* of these boundaries, while L is positive on each input cycle. Steady full exposure from a matched full state also gives identical rates in all three mechanisms. Matching an arbitrary sequence of published means to all three may require a shared reference trajectory, observation calibration or gain matching. The identity itself does not fit arbitrary observations.

[Hysteresis.lean](Hysteresis.lean) verifies the interval-integral balance, integration-by-parts conversion, strict positivity, the primitive argument and the simultaneous equality of totals with strictly positive area. The area formula uses the continuous derivative of x throughout the interval. For a ramp with corners the derivative of u need only be used separately on the smooth pieces. The Lean derivative hypotheses at endpoints are ordinary two-sided derivatives, satisfied by a local continuation of a smooth leg.

## 3. Transformations, mixtures and false loops

**Nonlinear exposure.** Let e be raw exposure, u=f(e) the target of A. If f is continuous and strictly increasing on the attained range and the state stays in that range of targets, write g for its inverse. Extend g strictly increasingly and continuously off a compact interval if needed. Let Ψ′(v)=g(v)−g(u₀). Then

    ∫ (e−e₀) dx = ∫ [g(u)−g(x)] k(u−x) dt + Ψ(x(b))−Ψ(x(a)).

The integrand is nonnegative and strictly positive when the target differs from the state. The storage function Ψ is minimized at u₀. The same equilibrium-start or periodic conclusion holds. This covers strictly increasing smooth Hill mixtures on finite nonnegative exposure intervals. A flat response can hide changes in raw exposure. For a nondecreasing response with flat portions the original identity still holds in the transformed coordinates whenever u is continuous and genuinely varies.

**Multiple speeds.** For finitely many filters driven by the same input on the same clock, the integral of a positive weighted sum of their rates is the weighted sum of the signed areas. No cancellation is possible if each contributing path has positive area. The same conclusion holds on a common raw axis under the inverse conditions above. Averaging patients with different unobserved inputs first does not in general produce such a path.

**Observation lag.** A direct biological response x=u followed by a measurement filter y′=k(x−y) gives exactly the same observation as a directly measured lagged state with matched initialization. Multiplying their difference by exp(kt) gives a constant, identically zero. No choice of input separates this pair from that observed channel alone.

**Calendar time.** A rule such as x=(1−exp(−kt))u depends on absolute time. In a unit excursion jumping up at s and down at t>s, integrate the direct graph at each switch. The signed area is [exp(−ks)−exp(−kt)]/2>0. A calendar-dependent direct effect can therefore imitate a lag. The zero-area result specifically assumes an invariant direct response.

**Sampling.** For memoryless x=u², sampling u=0, 1/2, 1, 0 and drawing straight chords yields apparent area 1/8. The continuous loop has zero area. Use comparable exposure grids on both legs or explicitly model the interpolation. If exposure increments are exact and the quadrature slopes have absolute errors at most δ, their contribution to area error is bounded by δ times total input variation. This bound does not cover interpolation bias, timing offsets or errors in the horizontal axis.

The inverse, mixture and filter results are in [Hysteresis.lean](Hysteresis.lean). The time-dependent, sampling and error examples are in [Steps.lean](Steps.lean).

## 4. Ideal steps and repeated square waves

For a downward switch from high to low, A is continuous at the switch and then moves at fixed input. From the fully matched state its post-switch solution is

    x(t) = r + (1−r) exp(−kt),      r < x(t) < 1  for t>0.

The derivative is strictly negative. An immediate restoration of the high target at any finite t>0 makes the right derivative strictly positive. C changes algebraically at the switch. B remains flat. An abrupt change in **dose** need not produce an abrupt change in effective input.

In the step plot for A, connect the switches horizontally at fixed state and follow vertical segments during constant-input evolution. With horizontal excursion width Δu>0, target change Δx>0 and low duration d, a single pause from high equilibrium encloses

    L = Δu Δx (1−z),         z=exp(−kd).

For the periodic orbit with low duration d and high duration e let w=exp(−ke). If the target levels are H and J, the state just before the two switches is

    p = J + (H−J)(1−w)/(1−zw),       q = J + z(p−J).

The high return maps q back to p. The exact area is

    L = Δu (H−J)(1−w)(1−z)/(1−zw) > 0.

For C the instantaneous jump is interpreted by traversing the same direct graph in reverse. For B already at the high state, both horizontal traversals coincide. These conventions matter. A continuous relaxation after a perfect step can traverse a finite vertical segment in vanishing time. Taking k to infinity at fixed ideal-step edges therefore has a different limit from taking k to infinity at fixed smooth input, or observing the step only with late samples.

## 5. A five-score separator insensitive to affine drift in slope

Suppose a true constant low plateau follows a high steady plateau. Let S₀ be the mean benefit rate in one equal-length window just before the switch. Use three consecutive windows S₁, S₂, S₃ of length d after it. Five cumulative score readings suffice to form these four adjacent slopes. Allow an unknown positive gain g and an arbitrary affine nuisance trend in the **rate**, including one that differs between candidate models. Equal-length windows turn the nuisance into an arithmetic progression.

Define Δ=g(1−r)>0, z=exp(−kd) and φ=(1−z)/(kd), so 0<φ<1. The three post-switch means for A before adding the nuisance are gr+Δφ, gr+Δφz, gr+Δφz². They lie strictly between the high and low levels and decrease. Use

    P = S₁ − 2 S₂ + S₃,       Q = S₀ − 2 S₁ + S₂.

| Model | P | Q when P=0 |
|---|---:|---:|
| A | Δφ(1−z)² > 0 | — |
| B | 0 | 0 |
| C | 0 | Δ > 0 |

Both contrasts eliminate the affine rate trend. With a fourth post window, the ratio of successive nonzero post curvatures equals z. This last result assumes a single speed.

If each cumulative reading has error bounded by δ in absolute value, each contrast is a third difference divided by d, so its error is at most τ=8δ/d. Use A when measured P>τ. Otherwise use C when measured Q>τ and B in the remaining case. This rule is guaranteed correct for the specified candidates if the A and C signals in the table each exceed 2τ. This is a sufficient bounded-error condition. It can fail badly for half-point score quantization and a small effect. It does not imply a Gaussian classification probability.

**Timing.** With fixed contrast noise independent of d, the normalized A signal is (1−exp(−v))³/v with v=kd. Its derivative has the sign of 1+3v−exp(v). Strict convexity of exp gives one positive root, v≈1.903814, or d≈2.7466 half-times. Fixed cumulative-score error has different scaling. Multiplication by d cancels the 1/d factor, leaving a signal that increases toward a finite ceiling. An assessment budget, correlated noise and incomplete washout can all shift the optimum. These are mathematical observations about the synthetic model.

[Steps.lean](Steps.lean) verifies the lag solution and its integrated window mean, plateau signs, square-wave identities, finite contrasts, error bounds and decoder. The timing optimum follows by the calculus here, with a numerical check in [check.py](check.py).

## 6. Frequency response

For a steady periodic input u=m+R cos(ωt), define c=cos(ωt), s=sin(ωt), α=k²/(k²+ω²) and β=kω/(k²+ω²). The lagged solution is

    x = m + R(αc + βs),       α²+β² = α.

Substitute c′=−ωs, s′=ωc into the ODE. The amplitude relative to input is √α and the phase delay is arctan(ω/k). A full period has area L=πR²β. The exact antiderivative of −x u′ is

    −mR c + R² α s²/2 + R² β (ωt−sc)/2.

Only the time term survives over an integer number of cycles. For the direct linear response β=0. The lagged coefficient satisfies 0<β≤1/2 by (k−ω)²≥0. Equality occurs only at ω=k. For fixed amplitude the largest **area per cycle** is at period 2π/k≈9.0647 half-times. This is a criterion for a sinusoid in effective exposure. Classification performance, information per unit time and a finite sequence of dosing blocks are separate design criteria.

A single area at ω cannot distinguish k from ω²/k. With a common gain, dividing each area by its squared amplitude and comparing two distinct frequencies resolves this ambiguity for a single linear filter. At 0<a<b the ratio β(k,a)/β(k,b)=(a/b)(k²+b²)/(k²+a²) strictly decreases in k. A mixture need not have this single-speed fingerprint. Transients matter unless a periodic orbit has been reached or modeled.

[Frequency.lean](Frequency.lean) checks the ODE and integral for any rotating unit pair satisfying the two derivative identities, the unit-circle identity and closing conditions. It also checks the maximum, the single-frequency ambiguity and the strict two-frequency order. The sine/cosine specialization and decimal conversions are given here.

## 7. A reference channel that cancels a hidden sensor lag

**Measure the input and the response through the same filter.** If the measuring device delays both channels equally, the delay between them survives while the common delay cancels. A different delay in only one channel can still exactly imitate a biological effect.

### What the control must measure

Suppose the input and response are periodic in steady operation. Use the same frequency ω and time origin to estimate the cosine and sine coefficients of each channel after accounting for its intercept. Use gain units calibrated to the same full-to-low excursion. Represent coefficients p cos(ωt)+q sin(ωt) by the complex number P=p+iq. Under this convention a positive sine coefficient corresponds to a lag from cosine.

The control measures the **actual effective target** that drives the two candidate equations. It might be unavailable in practice. A dose log, an uncalibrated proxy or a correlated signal is insufficient. A common time-invariant linear filter acts by multiplication by the same complex number F on each coefficient pair at ω. This assumption includes the relevant acquisition, smoothing and slope estimation steps. It allows arbitrary attenuation and phase, provided F is nonzero and the target has a nonzero component U at the tested frequency. A filter that changes over time, different biological delays upstream of the sensors, or unresolved transients can invalidate it.

If the response component is Y=X+iYₛ, the ideal observations are P=FU and Y=FHU. Use the ratio

    Z = Y/P = [(pX+qYₛ) + i(pYₛ−qX)] / (p²+q²) = H.

The formula compares **rates**. A cumulative score must first be mapped to a rate with its timing and frequency response accounted for. The area formula below applies to the reconstructed single harmonic. Other harmonics or slow trends need separate estimation.

| Mechanism | Re Z | Im Z | Signed area per cycle of the fitted harmonic |
|---|---:|---:|---:|
| A | k²/(k²+ω²) | kω/(k²+ω²) | π · (p²+q²) · Im Z > 0 |
| B, already saturated | 0 | 0 | 0 |
| C | 1 | 0 | 0 |

For centered fitted curves, the oriented area density is half the determinant of their coordinates and derivatives, ω(pYₛ−qX)/2. Over a period this gives π(pYₛ−qX). Dividing by π times the squared reference amplitude removes the common filter's attenuation. With an unknown **positive real** gain ratio, the A direction still satisfies Im Z / Re Z = ω/k. A tiny gain can make finite-noise discrimination from B impossible. Calibrated amplitudes matter for the distance guarantees below.

### A frequency for known or uncertain speed

A lies on the upper semicircle centered at 1/2 with radius 1/2. Its distances to the two endpoints B and C are

    |H| = k / √(k²+ω²),       |H−1| = ω / √(k²+ω²).

At known k their minimum is largest at ω=k, where H=(1+i)/2. Euclidean errors less than 1/(2√2)≈.35355 in Z guarantee that the true center is the nearest of the three. Midpoints show why the strict inequality matters.

With unknown k in [a,b] and 0<a≤b, compare the observation to the entire allowed A arc and to the two endpoints. The worst squared distance between classes is

    min{a²/(a²+ω²), ω²/(b²+ω²)}.

The two terms vary oppositely with frequency. Their intersection ω=√(ab) attains the largest minimum, a/(a+b). For half-times from 3.5 to 90 days this corresponds to a synthetic period of 160.8828 days and a guaranteed relative-vector error radius below .096738. This optimizes geometric separation at a single frequency. It ignores attenuation, measurement cost, the number of cycles observable, and speed mixtures. For instance, different speeds mixed at one frequency give a weighted average inside the semicircle and can reduce the margin.

### Two error checks

1. **Observable compatibility.** Given measured coefficients P̂ and Ŷ and absolute Euclidean error limits εₚ and εᵧ, a proposed H fits some true reference x within both limits exactly when

       |Ŷ−H P̂| ≤ εᵧ + |H| εₚ.

   For H≠0 the allowed reference disks centered at P̂ and Ŷ/H intersect precisely under this condition. For H=0 the test reduces to |Ŷ|≤εᵧ. It avoids dividing by a weak reference. The equivalence permits x=0. Require |P̂|>εₚ to certify a nonzero reference for ratio interpretation. Multiple compatible mechanisms mean unresolved classification. If none are compatible, inspect the assumed model and error limits. These are deterministic coefficient bounds, with no claim that a particular noise distribution supplies them.
2. **Design margin.** If errors in the control and response coefficients are at most α|P| and β|P|, where P is the true reference and α<1, then

       |Ŷ/P̂−H| ≤ (β+α|H|)/(1−α).

   Expand the numerator as response error minus H times reference error. The measured denominator is at least (1−α)|P|. The bound is attained for H=1 by opposite signed real errors. For equal relative error limits η and minimum interclass distance d, the sufficient rule η<d/(4+d) gives nearest-class recovery. This is about .1502 per channel when tuned, or .0461 across the 3.5–90 day band. These fractions apply to fitted Fourier vectors relative to the **true reference amplitude**, not to individual samples. A shared low-pass filter can still attenuate the reference so severely that these error assumptions fail.

### Unequal filters, a sharp ambiguity and two controls

Write F for the reference transfer and G for the signal transfer. If they differ, the observed ratio becomes (G/F)H. A direct C chain with an extra filter equal to H of A gives exactly the same pair of observations as A through the matched chain. Even a perfectly measured reference alone cannot resolve this.

There is a sharp limit when the residual multiplicative mismatch m=G/F is known only to obey |m−1|≤δ. At one frequency and without additional noise, A occupies a disk centered at H with radius δ|H|. Direct C occupies the disk centered at 1 with radius δ. Allowing a different nuisance value under each hypothesis, these disks first touch at

    δ* = |H−1|/(1+|H|) = ω/(√(k²+ω²)+k).

At ω=k the boundary is √2−1≈.41421. At equality the common observation n=1+(H−1)/(1+|H|) admits C with multiplier n and A with multiplier n/H. Both satisfy the bound exactly. B stays at zero with pure multiplicative mismatch. This boundary is sharp for the stated complex disks, not a probability or a limit for every physical filter family.

A **stable** mismatch permits two ideal checks.

* Pass the same known nonzero calibration component through both complete chains at ω. Its ratio is G/F, so dividing the trial ratio by the calibration ratio recovers H.
* If the complete chains can be interchanged across repeat trials, the two ratios multiply to H². The product is 0 for saturated B, 1 for C, and has strictly positive imaginary part for A at finite positive k and ω. Each repeat needs a nonzero reference and identical biological transfer. The two input phases and amplitudes need not match.

Neither operation cancels an unobserved, channel-specific biological process upstream of the point where calibration or exchange occurs. Noisy calibration or exchange requires its own uncertainty analysis. The formulas assume the corresponding operations are actually possible.

[Control.lean](Control.lean) checks the complex cancellation, signed area density, single-speed geometry, optimum over a whole speed interval, error bounds, compatibility equivalence, mismatch threshold with an explicit coincident observation, and calibration and exchange identities. The assumptions that the measurement chains are linear and stable and that their fitted coefficients represent the relevant biological quantities remain external.


## 8. Two readings can have opposite signs after a restart

Compare a calibrated rapid **benefit rate** shortly after the input rises again with the same person's rate early in the preceding low interval. Subtract the early reading from the return reading. A constant offset cancels. In the ideal experiment A can still be lower, C is higher and saturated B is unchanged.

**Sharp timing condition.** Set time zero at the restart. In A let E denote the earlier true state and X an upper bound on the state at restart. Suppose X<E<U, the post-restart target never exceeds U, and x′=k(u−x) with k>0. The derivative of exp(kt)(U−x(t)) is k exp(kt)(U−u(t))≥0. Therefore

    x(t) ≤ U−(U−X) exp(−kt),
    x(t)−E < 0  whenever  0 ≤ t < log((U−X)/(U−E))/k.

This is the largest interval guaranteed by these bounds alone. Starting at X and holding the input at U attains equality at the cutoff. The true input may rise gradually. C gives a positive difference only if its effective input at the second reading exceeds that at the first and its response is strictly increasing there. B must already be saturated. The common sign convention is positive for faster benefit.

**Averaging.** For a return window starting at s≥0 with width d>0, replace U−X inside the logarithm by (U−X)φ, where φ=(1−exp(−kd))/(kd), and apply the cutoff to s. Integrating the upper envelope gives this sharp bound. If the cutoff is nonpositive it guarantees no such return window. E can itself be an early-window mean. For C the mean of the mapped return inputs must exceed the early mean. A higher raw mean alone may be insufficient with a nonlinear map.

For example, with X=.25, E=.75 and U=1, the point cutoff is 1.585 half-times. A window one half-time wide must start before 1.114 half-times for the uniform guarantee. Use the exact expressions near a boundary.

**Measurement limits.** With absolute error at most δ on the paired difference, including both readings and drift, use a central band [−δ,δ] for B. A true A difference below −2δ and C difference above 2δ guarantee the correct outer signs. All margins must be in calibrated measurement units. The hypotheses do not follow from a scheduled dose change. They require bounds on state, input and timing, a real input increase for C, and a sensor that resolves the rate without an unmodeled lag.

[Restart.lean](Restart.lean) checks the continuous-input comparison, attaining path, point and window criteria, three signs and perturbation bound.

## 9. A shared delay can differ between people

There is a way to relax the single common gain and common filter assumptions. Use **two repeated records within each person**. Each record estimates a complex cosine plus sine coefficient for both the actual effective target P and the response Y. Assume the two records share the same periodic coefficients. A person can have an arbitrary phase and their own linear measurement filter as long as it acts identically on both quantities within that person. Let gᵢ be an unknown positive response gain with a known lower bound m > 0. Write

    Yᵢ = gᵢ Hᵢ Pᵢ     with Hᵢ = αᵢ+iβᵢ for A, 0 for B and 1 for C
    R = mean |Pᵢ|²      D+iQ = mean conj(Pᵢ) Yᵢ.

This cancels personal phase before averaging. A quotient of population means can be unstable when phases vary. Here the cross-product weights each individual's transfer by a nonnegative reference strength. There is no division by a noisy coefficient.

For the period in section 7 set x = ω/k. Throughout the 3.5–90 day band x lies between a = √(3.5/90) and 1/a. The quadrature β = x/(1+x²) is at least β₀ = a/(1+a²) ≈ 0.189821, by the nonnegative product (x−a)(1−ax). Let λ = β₀/2. With R > 0 define the three margins

    V = Q − λD
    W = Q − λmR
    J = 2λ (D − mR/2).

If neither W nor J is positive, call B. Otherwise a positive V indicates A and a negative V indicates C. Ties need their own convention in a forced decision. The exact model gives strict margins.

- For A, every αᵢ ≤ 1 and βᵢ ≥ 2λ. Consequently Q ≥ 2λmR and Q−λD ≥ λmR. Both W and V are at least λmR. This still holds for arbitrary mixtures of speeds in the band.
- For C, Q = 0 and D ≥ mR. Then V ≤ −λmR and J ≥ λmR.
- For B, both W and J equal −λmR.

Errors strictly below λmR in the relevant margins preserve these decisions. The [checked statements](Matched.lean) include the personal phase identity, an algebraic expansion for repeat errors, the bound over the speed band, the finite sum inequalities and the three deterministic decisions. The Monte Carlo error distribution and independence assumptions are separate.

### An estimator with two noisy repeats

Use the real part of conj(P₁) P₂ for the reference power and the average of conj(P₁) Y₂ and conj(P₂) Y₁ for the cross-product. Expand one such term. The errors have zero mean, the signal is the same in both records, and cross-repeat errors are independent conditional on the person. The expected product is the noiseless one. Within a repeat the channel errors may be correlated. Correlated errors **between** repeats, evolving phase or mismatched filters can invalidate the result.

The [simulation](../lab/matched.py) uses 24 paired visits per period over two independent records of the same steady cycle. The nominal period is 160.8828 days. A separate intercept and linear trend are removed from each channel and record. The simulation draws fitted coefficients directly from the exact covariance induced by Gaussian visit noise with SD 0.8, a 40% exponential covariance component of scale 3.8 days and within-repeat cross-channel correlation 0.4. The common filter half-time varies uniformly from 0.25 to 14 days. The gain varies uniformly from 0.75 to 1.35. Only the lower bound 0.75 enters the decision rule. The input amplitude is 0.4 times one minus an individual residual drawn uniformly from 5% to 35%.

There are five fixed speeds and two mixtures. One splits the population equally in probability between the endpoints and one is uniform in log half-time across the band. The matched condition starts everyone at the same input phase. The staggered condition randomizes phase per person and holds it fixed between repeats. Cohort indices 110000–110063 yield 2,097,152 synthetic profiles shared across conditions. At each size they are partitioned into disjoint groups.

| People per decision | Matched, lowest three-way accuracy | Staggered, lowest three-way accuracy |
|---:|---:|---:|
| 128 | 77.0% | 77.6% |
| 256 | 84.7% | 85.9% |
| 512 | 92.5% | 93.1% |
| 1,024 | 97.7% | 98.1% |
| 2,048 | 99.5% | 99.7% |

Each minimum is over the seven distributions. At 2,048 people, 1,024 groups per class, the lowest class recall was 98.54% and the simultaneous one-sided exact binomial lower limit was 97.00% for the 42 matched and staggered class comparisons at this fixed size. This limit describes simulation error for that family. The [results](../results/matched_repeats.csv) also report a diagnostic guard that withholds an answer when estimated reference power is at most three estimated standard errors above zero. The guard has no formal coverage claim.

The modeled stress tests add a shared 45-day filter, a response-only 3.5-day lag, a C-only delay that copies A, an exposure-only reporter, zero modulation, a fivefold gain loss, or a cross-repeat error with a phase shift. At 1,024 people the extra shared filter reduced the worst average accuracy to 61.9%. An extra 3.5-day filter only on the response reduced the lowest A/C accuracy to 50.2%. Exact copies of A and C give 50% A/C. Shared delay can cancel in the geometry while still attenuating the signal below the noise. This experiment requires the actual effective target, appropriately matched readouts and repeatable cycles. It does not show that an available human assay meets those requirements.

### A randomized control for errors that persist between records

Suppose a recording artifact creates a lagged relation between repeat errors. Write its additive contribution as e and f in a cross-product between two different records. In each steady record independently assign the input phase to its original value or that value plus half a cycle. Multiply each recorded coefficient by its assigned sign afterward. At the fundamental frequency the true coefficients are aligned, and the errors have random signs. For fixed e and f, averaging over both independent signs gives

    mean over a,b = ±1 of conj(P + a e) (Y + b f) = conj(P) Y.

The same identity applies to reference power. [Matched.lean](Matched.lean) checks the exact four-term sum. The argument permits additive errors that correlate with each other, even across records, provided their distribution does not follow the phase assignment. It assumes repeatable steady response to both shifted inputs and correct phase registration. Changing a transient input halfway through a recorded cycle would be a different experiment.

We added a deliberate cross-repeat artifact. In complex coefficient units the error in the response channel takes an additional 0.35 times the other record’s reference error rotated by a quarter-turn. In [a separate confirmation](../results/phase_confirmation.csv), 256 new cohorts of 32,768 profiles (indices 118000–118255) made 4,096 disjoint groups of 2,048. The same groups were reused for the seven speed distributions and three stress conditions.

| Condition | Lowest A/C accuracy | Lowest three-way accuracy |
|---|---:|---:|
| Correlated artifact, uncorrected | 50.00% | 33.33% |
| Same artifact, independent random phase signs | 99.43% | 98.62% |
| Extra 3.5-day lag in the response alone, random signs | 50.02% | 66.47% |

For the randomized artifact condition the lowest class recall was 97.00%. Its one-sided simultaneous lower bound was 96.16% for 21 class and speed-distribution combinations at this fixed group size, under the stated simulator. This is a separate confirmation from the discovery runs. The uncorrected rule fails here because of a bias. Its failure at chance does not establish equality of the underlying class distributions. The response-only lag is tied to the input, so it survives phase alignment. Randomization addresses additive artifacts with the required independence. It cannot certify that two instruments measure the same underlying process.

## 10. Can any fixed monotone curve give this sign?

[Restart.lean](Restart.lean) checks that the two endpoints of a first-order recording interval bound the corrected response above or below whenever its driving signal has the corresponding bound. The theorem `ordered_direct` then compares two intervals, allowing distinct speeds, durations and starting conditions. The lemmas `ordered_reports`, `piecewise_cap`, `carryover_ceiling` and `negative_count` cover exposure reports with bounded relative errors, a piecewise filter update, a calibration interval and inclusion of the definite negative signs in the negative error signs. The [ordered test](../docs/order.md) gives the full argument and the binomial tail used in the simulation.

[Bracket.lean](Bracket.lean) checks the correction of affine time trends in three windows, the sign for ordered inputs and the interpolation identities for all three coordinates. It also checks a finite-sample error bound. Given arbitrary nonnegative true contrasts and fixed error magnitudes, average over the two independent signs of every error. For evidence factors 2/(1 + exp(x/4)), the probability that the product reaches 200 is at most 1/200. The recursion in `rejectProb` enumerates exactly that conditional distribution. The theorem `inside_threshold` proves that a capital threshold passed at both ends of a line is passed at every interior point, by convexity of the reciprocal. This permits successive comparison at the corners of a sensor calibration box when its coefficients are shared. Symmetry, conditional independence and sensor validity are premises supplied by the experiment.

## 11. Removing common calendar effects

[Calendar.lean](Calendar.lean) checks matched-day subtraction and arbitrary finite linear nuisance cancellation. If a column of weights sums to zero within every actual date, an additive offset shared by everyone on that date cancels exactly, regardless of magnitude or time course. The same calculation shows why the experiment needs staggered timing. If a signal is entirely a function of calendar date, removing calendar effects removes that signal too.

The file checks the minimum-distance property conditional on orthogonality of the adjustment to all feasible changes. It also checks a sharp bound on a linear score when the largest date error is bounded. An offset with the same sign as each aggregate weight attains the bound. Floating-point solutions of the matrix problem are tested numerically, separately from the exact identities.

## 12. Replay and proof boundaries

From the experiment directory run

```sh
python -B proof/check.py
```

The check uses the installed Lean 4.34.0-rc1 compiler and prebuilt Mathlib. It performs no dependency installation or project build. On another machine set `SEPARATOR_LEAN` to the compatible Lean executable and `SEPARATOR_PACKAGES` to the prebuilt packages directory with each package's `.lake/build/lib/lean` inside. The checker sends each source directly to Lean with warnings treated as errors, inspects the dependencies of all 113 theorems, and accepts only the standard foundational dependencies `propext`, `Classical.choice` and `Quot.sound`. Numerical checks independently evaluate timing constants, two-channel cancellation, the mismatch boundary, the speed-band margin and the return example. No claims about patient data, simulated accuracy, power, proxy validity or realized effective-input schedules are proved by these files.


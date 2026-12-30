# Distinguishing delayed recovery from residual binding

[Main paper](MANUSCRIPT.md) · [A test independent of the binding rates](PULSE_ORDER.md) · [Interactive experiments](../interactive/virtual_brain_slice.html) · [Interval calculations](../src/residual_bounds.py) · [Formal results](../formal/Return.lean)

**Tier 2 · Scope of the entire supplement.** Every response here comes from the same coupled simulator. An immediate response **C** can still show a lag relative to drug administration if active material clears slowly. Permanent loss **B** can keep a previously damaged contact weak. By **A** we mean a recoverable, history-dependent component at a fixed relevant acute input. We ask which observations require a departure from a specified C+B model. The answer changes with the input we can observe and with how much we assume about hidden binding.

| What is known | What an improving response could reject | What could still explain it |
|---|---|---|
| A floor on an unknown immediate multiplier | An arbitrarily varying multiplier above that floor, acting on a capacity that never increases | A lower floor or an incorrect product form |
| Independent immediate-effect reading | The same product model even as residual exposure changes | An uncalibrated or indirect measurement |
| More binding at the later time | A stable response suppressed by that binding with no capacity increase | A beneficial dose range or another changing input |
| Identical binding and free concentration | An arbitrary stable response to those variables alone with nonincreasing capacity | Other binding pools or changing physiology |
| A constant external history | A finite dependence on the external past shorter than a calculated limit | Longer residual binding or a slower internal process |
| Identical exposure segments with intervening gaps removed | Any number of ordered, suppressive residual pools with permanent loss | Harm accumulated during gaps, changing probes, replacement or a recoverable state |

These are nested questions only when their input and shape assumptions coincide. Each rejection needs the **same contact, stable denominator and a defined error bound**. Missing function after removal is never treated as evidence of biochemical recovery.

## The comparison can change the sign

After 28 days of simulated clearance and a 90-day pause we duplicated the entire state, including bath and clearance activity. We resumed clearance on one branch and let the other continue its pause. This is a counterfactual contrast within the model. The earlier baseline is the average of pause days 17.5 and 25.5. At nominal 5 nM, these are changes in percentage points at day 1.5 after restart.

| Readout | Compared with early pause | Compared with the moment before restart | Compared with continued pause |
|---|---:|---:|---:|
| Direct factor | +0.88 | +2.93 | +2.93 |
| Synaptic receptor fraction relative to healthy | -4.05 | +13.88 | +13.90 |
| Transmission gain relative to healthy | **-3.44** | +15.52 | **+15.54** |

A shortfall against a remote baseline can coexist with substantial improvement against continued pause. At every sampled day from 1.5 to 5.5, the selected contact had more synaptic receptors and greater gain with restart than without it. The opposite signs in the original comparison do not show restart-induced harm.

## Exact bounds with an unknown residual effect

Let $Y_i\ge0$ be each observed gain and $e$ a common absolute error. Let $Q_i\ge0$ be unobserved capacity, unrelated to the removal progress variable. Write $Y_i^{\rm true}=D_i Q_i$. We first allow **any** sequence $\rho\le D_i\le1$. This gives the admissible intervals

$$
L_i=\max(0,Y_i-e),\qquad U_i=(Y_i+e)/\rho .
$$

A nonincreasing $Q$ exists **if and only if** $L_j\le U_i$ for every $i\le j$. Necessity follows from the required order. For sufficiency, $Q_j=\min_{i\le j}U_i$ satisfies every interval. A constant $Q$ requires the same inequality for every pair in either order. The smallest admissible gain error is therefore

$$
e_*=\max_{i\le j}\frac{[\rho Y_j-Y_i]_+}{1+\rho}.
$$

With independently measured direct factors $d_i$ and a common absolute error $e<\min_i d_i$ for both signals, use instead

$$
L_i=\frac{\max(0,Y_i-e)}{d_i+e},\qquad U_i=\frac{Y_i+e}{d_i-e}.
$$

Here we allow any positive true multiplier in its observation interval. We impose no additional clipping. Cross-multiplication cancels the quadratic terms and gives

$$
e_*=\max_{i\le j}\frac{[Y_jd_i-Y_id_j]_+}{Y_i+Y_j+d_i+d_j}.
$$

The result applies while the computed radius keeps the denominators positive. At the radius the null fits. A stated error strictly below it excludes the null. See the [integer order proofs](../formal/Residual.lean) and [independent linear program and bisection](../audit/returns.py).

We sample at restart and after 1.5, 2.5, 3.5, 4.5, 5.5, 14, 28, 56 days. The floor $\rho=0.72$ follows from the model’s assumed direct rule. It has not been established in tissue. A direct-factor reading is available to the simulator. No clinical assay is assumed to measure it. The last column gives the largest floor still compatible with nonincreasing capacity at ±1 point per gain reading.

| Nominal nM | Minimum gain-only error (points) | Without the pre-restart reading | With a direct reading (points) | Largest compatible floor |
|---|---:|---:|---:|---:|
| 5 | 0.000 | 0.000 | 5.749 | 0.7729 |
| 6 | 0.746 | 0.000 | 6.979 | 0.7245 |
| 7 | 3.368 | 0.000 | 8.188 | 0.6781 |

**The pre-restart observation matters.** We drew 512 settings independently and uniformly over the intersection of each original search interval with the ±25% range around the selected vector. Three turnover scales varied independently by the same fraction. Each row below reuses those draws, so rows are dependent. Rejection means the minimum error exceeded 1 percentage point. Attrition is reported separately.

| Nominal nM | Retained through follow-up | Reject with gain alone | Reject without the initial reading | Reject with paired direct readings | Greater gain than continued pause at every early test |
|---|---:|---:|---:|---:|---:|
| 5 | 409 of 512 | 113 | 0 | 409 | 409 of 409 |
| 6 | 309 of 512 | 198 | 0 | 309 | 309 of 309 |
| 7 | 200 of 512 | 180 | 0 | 200 | 200 of 201 |

The last column counts contacts present at the switch. An absent contact contributes zero gain, while its molecular coordinates are unavailable. Positivity requires a difference above 0.0001 of baseline. Changing the maximum time step from 0.08 to 0.04 h left the recorded classification masks unchanged. The [full interval file](../results/residual_bounds.json) contains capacity witnesses and the tight pairs where the radius is positive.

The earlier unrestricted jitter analysis used a different draw set. 202 of 512 extended past the original 42 nM affinity ceiling. Among the 310 in-range settings, 22 passed all twelve checks and 179 passed the restart criterion. The C6 probe uses fixed electrical inputs independent of those jittered parameters. Its perfect pass count does not establish robustness to changes in those inputs.

## Returning to the same binding level

![Two repeated-input tests and a continued-pause control](../figures/Fig12_return.svg)

The single-factor bound still assumes a product form. Now consider **any** stable response $F(o,Q)$ nondecreasing in capacity $Q$. Its dependence on binding $o$ can have any shape. If the same binding recurs and capacity cannot increase, a larger gain is impossible. The practical difficulty is matching an unobserved, changing input.

We first read the same contact 10 min after restart. At day 14 we held the bath at 5 nM for 3 min. For bath $c$, equilibrium $\theta=c/(c+K_d)$, initial occupancy $o_b$, off-rate $k$ and target $o_a$,

$$
o(t)=\theta+(o_b-\theta)e^{-\lambda t},\qquad
\lambda=k(1+c/K_d),\qquad
t_*=\frac{1}{\lambda}\log\frac{\theta-o_b}{\theta-o_a}.
$$

With time in hours the rate is 27 per hour. The late path passed from 0.621% to 8.392%, bracketing the earlier 5.366%. It reached the target 1.3380 min after the pulse began. The numerical occupancy discrepancy was 6.94e-18. The direct factor changed by 0 while gain rose from **76.00% to 95.88%**. The increase was 19.88 points. Normalized AMPA charge and EPSP rose by 19.60 and 18.05 points. Refinement changed the selected occupancy, gain, direct, receptor or retention coordinates by at most 3.89e-06 across the four checkpoints.

### Why the sign does not depend on precise sampling at the crossing

For the selected model the entire late pulse admits a conservative lower bound. Let $R_b$ be its initial synaptic AMPA content relative to healthy. In every admissible step the two symmetric transfers affecting that pool have nonnegative capture and release rate at most 2.75 per hour. Their two half-steps therefore give $R(t)\ge R_b\exp(-2.75t)$. The occupancy never exceeds $\max(o_b,\theta)$. There is no optional shear, the fixed alignment cancels and the glial probe multiplier relative to baseline is at least 1.000. Progress cannot reach removal within the pulse because its increase is bounded by the pulse width divided by the engulfment time.

For pulse duration $T$ in hours, glial multiplier floor $g_*$ and initially unoccupied healthy reference,

$$
Y(t)\ge \big(1-0.28\max(o_b,\theta)\big)R_b e^{-2.75T}g_*,\quad 0\le t\le T .
$$

This gives **82.17%** throughout the pulse, above the old 76.00% gain. These inequalities apply to all prefixes of the frozen-step updates given the computed starting state. They do not enclose numerical errors in its preparation. They bound the projection only. Electrical probes were separately evaluated at the target.

Take half the minimum of the two occupancy margins and the difference between the lower gain bound and the old gain. Errors strictly below 1.513% of the corresponding scale preserve both strict brackets and gain separation, **if** the whole-pulse lower bound is itself known to that precision. Two high endpoints alone would still allow an arbitrary acute curve with a trough in the middle. An endpoint argument requires $F(y,Q)\ge\min(F(x,Q),F(z,Q))$ whenever $x\le y\le z$. The [formal counterexample](../formal/Return.lean) explains why.

Across 512 independent draws over the full search ranges, with geometry and turnover factors varied by ±25%, 219 pairs were retained. All 219 cleared twice the 1% error at the exact simulated return. 215 passed the bracket with the extra shape assumption and 207 passed the conservative whole-pulse bound. We requested electrical tests on the first 128 draws. Among those, 45 of 45 eligible AMPA probes and 45 of 45 eligible EPSPs cleared the margin. These are conditional counts. Any other fast input that changed between the two visits could explain an apparent return effect.

### A simpler comparison if binding is suppressive

Read 2 h after restart, then 14 days after restart plus 6 min in the high bath. Occupancy increased by 9.785% of all sites. Gain rose by 11.089% of baseline. Normalized AMPA charge rose by 10.92 points. No stable $F$ decreasing in occupancy and increasing in capacity can give both increases while capacity only declines.

A conditional kinetic argument can replace a direct occupancy measurement. Suppose free concentration is at most 0.4 nM in the final 1 h before the early reading, then at least 4.5 nM over the final 0.1 h before the late reading. The simulated clearance range gives an early upper bound of 0.3960 nM. Let $a=c_{\rm early}^{\max}/K_{\min}$ and $b=c_{\rm late}^{\min}/K_{\max}$. Using fully occupied sites for the first upper bound and empty sites for the second lower bound, comparison at the minimum off-rate $k_0$ gives

$$
o_{\rm early}\le\frac{a+\exp(-k_0(1+a)t_{\rm early})}{1+a},\qquad
o_{\rm late}\ge\frac{b}{1+b}\big(1-\exp(-k_0(1+b)t_{\rm late})\big).
$$

For $K_d$ from 8 to 42 nM and $k_0=12$ per hour, these are 4.762% and 7.114%. The order ceases to be guaranteed below 6.345 per hour. The [optical comparison](PULSE_ORDER.md#what-public-binding-measurements-constrain) directly challenges the fast-rate assumption if those measurements are used as occupancy.

| Independent draws | Paired positives among retained | AMPA charge | EPSP |
|---|---:|---:|---:|
| Restricted variation | 372 of 372 | 68 of 68 | 68 of 68 |
| Full parameter ranges | 207 of 207 | 37 of 37 | 37 of 37 |

Each group began with 512 draws. Counts require both the input and readout changes to exceed twice their respective bounds. The rate-free [spacing experiment](PULSE_ORDER.md) instead orders an arbitrary number of residual burdens using the design of the input.

## Holding both the free concentration and binding constant

The previous return test held binding equal for an instant. Different free inputs might still act directly. A more restrictive calculation holds them both constant during the observation period. At the end of the pause we prescribe the external bath, while the membrane equations continue unchanged.

Let $B$ be the final concentration and $\theta_B=B/(B+K_d)$. Starting with occupancy $o_0\ge\theta_B$, a zero-input interval $h_*=\log(o_0/\theta_B)/k$ lands exactly at the equilibrium of the new bath. Switch to $B$ at that instant. The occupancy derivative then vanishes. We never set occupancy by hand. This is exact in the one-pool real-valued binding equation.

At $B=0.25$ nM the required interval was 7.2047 min. The largest numerical error from the target was 6.07e-18. Compare 2 h and 14 days after the switch. Any stable response to this free concentration and this occupancy, with nonincreasing capacity, must be flat or declining. In the coupled model we found the following.

| Preceding bath | First gain | Later gain | Change in points | AMPA charge change | EPSP change |
|---|---:|---:|---:|---:|---:|
| Calibrated interval | 83.57% | 97.18% | +13.61 | +13.40 | +12.58 |
| Extended partial wash | 84.06% | 97.19% | +13.12 | +12.92 | +12.16 |
| No preliminary wash | 83.40% | 97.18% | +13.78 | +13.57 | +12.73 |

All changes are normalized to the corresponding healthy response. The final row is a control with free concentration fixed but occupancy still relaxing after the switch.

### A one-sided test for several unknown pools

For any pool with $K\le K_{\max}$ and off-rate at least $k_{\min}$, start from full saturation and hold the preliminary bath at or below $b<B$. Its maximum occupancy after time $h$ is $\theta_b+(1-\theta_b)e^{-k_{\min}(1+b/K)h}$. This is at most $\theta_B$ whenever

$$
h\ \ge\ \frac{\log((K+B)/(B-b))}{k_{\min}(1+b/K)} .
$$

Both factors in the numerator times the reciprocal denominator increase with $K$. The uniform duration is sharp at $K_{\max}$ with constant maximal wash concentration and minimal off-rate. The argument allows a changing concentration under the preliminary ceiling. Once $B$ is held exactly constant, every such occupancy stays flat or increases.

With $b=0.1$ nM, $K_{\max}=42$ nM and $k_{\min}=12$ per hour, the duration is 28.137 min. A perfectly clean wash would take 25.649 min. We used 30 min at the ceiling. With a suppressive response to each pool, even a nonlinear interaction cannot produce a positive gain difference unless another assumption fails.

A slope bound can replace the suppressive assumption. With $K\ge K_{\min}$ as well, at the first read the largest remaining occupancy change is at most $\theta(B,K_{\min})\exp(-k_{\min}t_1)$ in the maximum norm. If $F$ is uniformly $L$-Lipschitz in these occupancies, nonincreasing capacity allows an upward change of at most $L$ times that bound. The selected bound was 1.144e-12. Even allowing ±1% of baseline, an upward response of this size would require $L$ of at least 9.72e+10 per unit occupancy. This inference depends on the assumed fast kinetics.

In 512 new broad draws, 210 pairs were retained at the switch. Of these, 210 passed the calibrated test and 210 the extended test. Repeating the kinetic calibration for each draw assumes its kinetics are known. The longer interval uses a common setting. Both procedures rely on a stable pool definition.

### An explicit slow-binding counterexample

Add an unmeasured pool with $K=40$ nM and $k=0.005$ per hour. This is a mathematical alternative, with no claim that such sites exist. We integrated its occupancy from the preceding on and pause history. After the switch it decays towards its own equilibrium. Let $x_i$ be this hidden occupancy at a sample and let $Y_i$ be the already computed gain. Is there a single **instantaneous, nonincreasing** response to $x$ that matches all three protocols?

For observation error $e$ and slope cap $L$, take the smallest nonnegative envelope dominating the lower observation limits,

$$
f_L(x)=\max\left(0,\max_j\left[Y_j-e-L\max(x-x_j,0)\right]\right).
$$

It is nonincreasing and $L$-Lipschitz. Any admissible response dominates this envelope. Feasibility is equivalent to $f_L(x_i)\le Y_i+e$ at every input. An independent linear program uses only the ordered neighboring differences and the interval limits.

The answer was **yes**. Across 60 gain readings, the minimum uniform error was 0. An exact interpolant needs slope 397.63 or greater. Allowing ±1% reduces this to 107.53. Discarding the first 2 hours reduces the latter to 6.11. This is a flexible in-sample counterexample. It does not fit every electrical variable, the public optical measurements or a continuum of time points. It explains why leaving an unmeasured pool unrestricted can defeat a single-site clamp. [Removing gaps](PULSE_ORDER.md) instead places an order restriction on all such pools under common assumptions.

## How long must a fixed-input explanation remember?

![Changing the reference and bounding the memory horizon](../figures/Fig13_history.svg)

This final test has its own protocol. At the end of the pause we step the external bath to 0.25 nM and hold it for 56 days. All external drivers remain constant after that switch. The internal states can evolve. Gain is sampled every 0.25 day.

**Finite input history.** A stable model using only the preceding $h$ days of external input sees identical windows at all times $t_i\ge h$. With nonincreasing capacity it cannot show a true gain increase there. Thus if $Y_j-Y_i>2e$ at any $i<j$, the required history exceeds $t_i$. The latest such $t_i$ gives the strongest lower limit. For arbitrary functions of recent input this bound is sharp on the sampled grid when the switch distinguishes all earlier windows. A nonincreasing fit to the remaining suffix is the running minimum of $Y_i+e$. Earlier windows still contain the switch and can be assigned their own responses.

With error ±1 point, gain rose 2.0504% of baseline between days 12.25 and 56. This exceeds the combined error only narrowly. The suffix beginning on day 12.5 admits a nonincreasing fit. At that pair of times AMPA charge changed by 2.0146% and voltage by 1.9136% of baseline. Only the charge clears the same threshold. The late direct multiplier has no comparable rebound.

**Fading memory.** Suppose instead that the largest possible upward change is bounded by $M\exp(-t_i/\tau)$ under a constant input. This can follow from a time-homogeneous contracting state with bounded initial diameter and a Lipschitz observation, with any capacity loss only decreasing the readout. For an excess $d=Y_j-Y_i-2e$ between zero and $M$, we require $\tau\ge t_i/\log(M/d)$. The largest excess alone need not give the tightest constraint.

| Absolute error in units of baseline | Memory must exceed (days) | Minimum exponential scale for unit budget (days) |
|---|---:|---:|
| 0.1% | 28.50 | 3.836 |
| 0.5% | 17.25 | 2.739 |
| 1.0% | 12.25 | 2.077 |
| 2.5% | 5.75 | 0.981 |
| 5.0% | 0.50 | 0.094 |

At the principal error setting the strongest contraction pair was day 10 versus day 56, requiring at least 2.077 days with a unit budget. The finite window limit and the exponential time constant answer different questions. Neither identifies a biochemical relaxation time. The memory could be in the local concentration, binding, a neuronal state or the observation process.

Of 512 perturbations, 409 contacts remained available. 409 required more than a week of history at the stated error. The smallest lower bound among them was 8.00 days. No individual trajectory is inferred for an eliminated contact. [Saved challenges](../results/history_limit.json) include alternative budgets, loads, both numerical resolutions and the separate electrical checks.

## Reproduction and limits

The [independent verifier](../audit/returns.py) rechecks interval feasibility, resolves target times by bisection and recomputes the timing grid and memory limits. [Additional checks](../audit/pulses.py) fit the ordered hidden-pool curve using linear programming. Exact proofs concern the specified inequalities. The mapping from a virtual site to a biological signal, the off-rate range and any therapeutic persistence in humans remain open.


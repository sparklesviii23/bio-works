# Can the same slice satisfy its energy and removal clocks?

[Main paper](MANUSCRIPT.md) · [Kinetic envelope](../src/kinetic_bound.py) · [Resolved energy replay](../src/periodic.py) · [Joint calibration](../src/joint_check.py)

**Tier 2 · Throughout this analysis.** Two failures have different causes. A fresh simulated synapse cannot disappear on the first day because several bounded processes have to accumulate. By contrast, the narrow-neck energy prediction changes when we resolve individual electrical events. That discrepancy can be reduced by changing a known transport coefficient. Neither failure shows that known biology violates a conservation law.

![Removal clock, pump and flippase tests, sensitivity to effective ATP transport](../figures/Fig14_energy.svg)

## A tighter time limit on removal

Let $z$ denote normalized progress towards removal, reflected at zero and absorbed at one. A positive signed drive pushes toward engulfment. The previous simple upper speed limit at a 48 h clock required $z_0\ge0.50$ for removal within 24 h. It ignored the time to expose lipid, recruit a tag and weaken the brake.

We now fix all rates of the original selected vector, turn off every optional operator and start with the supplied healthy lipid, tag, actin and surface-defense ranges. Only initial removal progress is left free. We permit arbitrary external histories within the coefficient and intervention bounds. A pre-existing abnormal tag, reduced defense or different clock can invalidate the result.

| Bound on the updates | Required initial progress for day-one loss, reference | Earliest possible time from zero (h) | Required progress, weakest neighbor | Earliest neighbor time (h) |
|---|---:|---:|---:|---:|
| No step cap | 0.688149892 | 76.960050458 | 0.659875124 | 70.562319047 |
| Steps at most 0.05 h | 0.854039790 | 92.690722335 | 0.800923304 | 85.425402139 |
| Uniform 0.025 h steps | 0.855211171 | 92.779394817 | 0.801802510 | 85.514362567 |
| Capped steps and ATP at least 0.5 mM | 0.902417591 | 120.502835136 | 0.853788212 | 105.541857838 |

All entries are **necessary lower bounds**. Nine places preserve the downward truncation of the comparison code. The digits express numerical bookkeeping, with no corresponding biological accuracy. The weakest bound is taken separately across 12 contacts. The conditional ATP floor must hold throughout the claimed duration. The numerical load examples checked this floor only through the first day.

### How the bound is obtained

The maximum scrambling coefficient with the selected parameters is $s=0.2097$ per hour. Inward lipid flux is nonnegative. Before removal, the external PS fraction $p$ and polymerized actin fraction $a$ satisfy the normalized comparison bounds

$$
p(t)\le \tfrac12-(\tfrac12-p_0)e^{-2st},
\qquad a(t)\ge a_0e^{-0.25t},
$$

where time is in hours. The integer calculation encloses each total pool within 1e-12 of unity. With a lower ATP level $A$ in mM, a lower inward rate $f$ and actin production rate $g$ give tighter ceilings and floors,

$$
f=0.27\left(\frac{A}{A+0.2}+\frac{A}{A+1.44}\right),
\quad g=0.125\frac{A}{A+0.25},\qquad
\dot p\le s-(2s+f)p,\quad \dot a\ge g-(g+0.25)a .
$$

The tag relaxes toward $p^2/(p^2+0.115^2)$ with a 16 h time scale. Its update samples **end-of-step** lipid. Progress also reads the new tag. We propagate an increasing upper lipid bound, an increasing upper tag bound and a decreasing lower actin bound. For mesh width $\delta$ and maximum update duration $d$, the comparison on bin $j$ must allow the original update to read ahead by $d$ for the tag. Computing the latest possible tag for progress requires a second such look-ahead. For aligned uniform steps the actual end of the bin suffices. The resulting signed drive is bounded above by

$$
v=(0.74c+0.26p/(p+0.18))p/(p+0.085)
      -0.27\,D(0.52+0.48a),
$$

with upper tag $c$ and lower defense factor $D$. Omitting the nonnegative immune brake maximizes the pro-removal contribution. Integer calculations at scale $1000000000000000$ round in the direction giving **less** protection, including a lower bound on each exponential using the odd fifth-order Taylor polynomial over the admitted interval.

For the resulting upper increments, let $S_i$ be the signed prefix sum from zero, $G=\max_i S_i$ and $R=\max_i(S_i-\min_{j\le i}S_j)$. Before absorption the largest possible progress is bounded by $\max(z_0+G,R)$. If $R<1$, loss requires $z_0\ge1-G$. The reported time from zero is the first crossing of the upper reflected walk, allowing interpolation within the crossing bin. This reasoning covers each admissible step partition with the stated cap. See [the abstract barrier proofs](../formal/Barrier.lean) and [the numerical certificate](../results/kinetic_bound.json).

For a fixed 50 nM exposure at 0.025 h steps the computed reference threshold was higher still, 0.975119. This case uses the actual drive. The general upper comparison allows much more aggressive histories. The bounds apply to real arithmetic for the discrete equations conditional on supplied starts. The warm-up and floating point implementation are checked numerically.

**Interpretation.** Registered disappearance in the [public dataset](PUBLIC_HOLDOUT.md) cannot be explained entirely by this fresh-start removal rule. This does not imply the measured spines were already almost engulfed. A different observation process, pre-existing impairment, background turnover or other removal pathways can all explain the failure. No mathematical conclusion about an unknown protein follows.


## Resolving individual spikes changes the energy result

At each of the four C7 radii, initialize a separate fast electrical replay from the end of the 72 h exposure with the same neck length of 0.85 µm. Copy local and bulk calcium, mitochondrial potential, oxidative stress and ATP. Hold the slow fields fixed. Use the predicted E rate and release rate to prescribe periodic stimuli in a 20 s recording. Average the two ATP-dependent availability factors on each integration step and then compare stressed to control within each radius. The late window is 10–20 s. This replay never feeds its results back into the preceding exposure.

The narrow neck is the key failure. Its pump and flippase ratios must each be at most 0.75. At the original effective mobility of 95 µm²/s the reduced model passes. The detailed replay gives 0.8958 and 0.8297. Only 2 of the four tests pass. Halving the time step from 0.005 to 0.0025 ms changes mean ATP by at most 9.17e-07 mM. Changing impulse timing by 0.5 spike periods moves it by up to 0.0114 mM. Neither intervention changes the pass count.

### Where did the energy go?

For fixed shaft concentration, mobility $D$ and neck exchange coefficient $k=D\pi r^2/(LV)$ in inverse seconds, sum free ATP and phosphocreatine. Creatine kinase exchanges cancel. Write $P$ for production, $U$ for hydrolysis and $S$ for the sum of ATP and phosphocreatine concentrations. Subtract the reduced, balanced ATP equation from the time average of the resolved one. We obtain

$$
\overline{A}_{\rm fast}-A_{\rm slow}=
\frac{\overline{P}_{\rm fast}-P_{\rm slow}}{k}+
\frac{U_{\rm slow}-\overline{U}_{\rm fast}}{k}
-\frac{\overline{\dot S}_{\rm fast}}{k}.
$$

Every entry below is in mM at the 19 nm neck. The storage term has its sign included. A finite observation window need not be at equilibrium.

| Input | Slow ATP | Resolved ATP | Difference | Production | Avoided usage | Storage |
|---|---:|---:|---:|---:|---:|---:|
| Control | 1.77833 | 1.23253 | -0.54581 | -0.13064 | -0.41135 | -0.00381 |
| 200 nM | 0.40799 | 0.68528 | +0.27729 | +0.06494 | +0.21166 | +0.00069 |

Resolving spikes raises demand in the control and lowers it under exposure. This compresses the predicted difference at both ends. The maximum absolute arithmetic residual over the [stress grid](../results/energy_limits.json) is 9.20e-16 mM. The accounting identifies the dominant flux discrepancy. It does not show which closure is closer to an actual spine.


## Can changing one transport coefficient restore compatibility?

**Exploratory analysis after the failed comparison.** Vary the same effective mobility everywhere. The tested values 55 through 63 µm²/s pass the original reduced suite and narrow-neck screen. An additional reserve of 0.02 below the pump cutoff initially suggests 60 µm²/s. To challenge that choice, independently scale the electrical and release rates by 75%, 100% or 125% of their nominal values. That choice now passes 8 of 9 schedules. Its worst pump ratio is 0.75155.

All tested integers from 55 to 59 µm²/s pass the full grid of resolved C7 checks. At the highest of these, 9 schedules still pass when the duration is extended to 40 s at 0.005 ms steps and shifted release phase. Recomputing the electrical impulse table separately at each neck gives 4 passes here and 2 at the original mobility.

Using 59 µm²/s across the [repeated suite](../results/coherence.json) gives 12 passes, a +19.98 percentage point matched-binding contrast and 167 successful late schedules out of 584 on the coarse screen. The immune-first sequence meets the strict six-response cutoff at day 28 and its reversal loses the contact. This is a second internally consistent example. A transport measurement is needed to choose between these mobilities.

## A joint challenge with the optical constraint

The [optical calibration](PULSE_ORDER.md) also changes the time course of exposure. Combine its single-site association and washout fit with the selected global changes to scrambling, tau and removal. Retest the mobility above without tuning individual protocols. Its result is 11 passes. The reduced C7 slope ratio of 1.8695 misses the threshold of 2.0.

We therefore tried the earlier narrow-pass grid in order of distance from that mobility, breaking ties downward. The first joint pass uses 61 µm²/s, $K_d=17.6862$ nM, $k_{\rm off}=0.56625$ per hour, scrambling multiplier 0.60, tau time 86 h and progress time 35 h. It passes 12 internal checks with a reduced slope ratio of 2.0455. At the finer step it passes 4 resolved checks with shared impulses and 4 with neck-specific impulses. The additional rate grid gives 9 passes in 9 trials. The compressed train still raises gain by 15.45 percentage points over the spaced train.

**A surviving contact can still fail the original deadline.** The joint example after the short exposure is outside the 5% six-response band on day 14 at the finer step. Its worst difference is 5.264% in extrasynaptic calcium. At the exploratory day 28 read it is 0.941%. With the late immune-first sequence, the analogous maximum falls from 20.66% to 3.62% over the same two dates. The reverse sequence again loses the contact.

The [complete joint record](../results/joint_check.json) preserves the initial miss and the fallback. The secondary analysis demonstrates compatibility of threshold decisions. It does not equate the two energy trajectories, validate the timing of recovery, or cure the independent first-day discrepancy. In particular, the removal-clock certificate at the top applies to the original rates. It cannot be transferred unchanged to the new progress time.


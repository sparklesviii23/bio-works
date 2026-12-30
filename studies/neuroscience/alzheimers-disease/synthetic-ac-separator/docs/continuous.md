# Can a speed between the five test points fool the chart?

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

The frozen [three comparisons](compact.md) now face a stricter task. For **one group** to pass, it must give the correct answer for **every** simulated mechanism, every response half-time from **3.5 through 90 days**, every noise SD from zero through **0.80** and every residual fraction from zero through **15%**. The identical random draws are reused across counterfactuals within that group. A missing comparison counts as a failure.

| Required simultaneously | Group size | Groups passing | One-sided simultaneous lower confidence limit |
|---|---:|---:|---:|
| Reference, tightly timed | 128 | 3,971 / 4,096 | 95.90% |
| Reference and combined, tightly timed | 256 | 2,018 / 2,048 | 97.38% |
| Both populations, both timing patterns | 256 | 1,831 / 2,048 | 86.86% |
| Both populations, both timing patterns | 512 | **997 / 1,024** | **95.16%** |
| Both populations, both timing patterns, wider noise and residual range | 1,024 | 504 / 512 | 95.54% |

The final row raises the SD limit to **1.00** and the residual limit to **25%** together. The combined challenge mixes response speeds, changes the two response curves, adds clinical drift, and links a missed index event and early exits to individual response. Clinical drift leaves the fast channel untouched. The wide timing condition independently jitters **each fast reading** by up to eight days. The comparison windows still use actual event times.

The [192 comparisons](../results/band_confirmation.csv) share 524,288 new profiles from 64 disjoint blocks of 8,192. Different group sizes reuse the same data. The lower limits are one-sided Clopper–Pearson limits at level $1-0.05/192$. These control the family of 192 reported limits at 95% without assuming independence between rows. The unit is a disjoint group in a fixed row. The count is stricter than accuracy at a random fixed speed.

## Covering the gaps between simulated points

Let $v=\log h$, $k=(\log 2)/(h f)$ with a fixed positive personal speed factor $f$. Treat the generator's piecewise-constant input history as fixed, with its first cycle repeated into the past. The lagged state convolves with $K_v(t)=k \exp(-kt)$ for $t\ge0$. With $z=kt$,

$$ \partial_v^2 K_v(t)=K_v(t)(z^2-3z+1). $$

The integral of this derivative is zero. Its negative mass is at most $5/4$ because the quadratic is bounded below by $-5/4$ and the kernel has unit mass. Positive mass equals negative mass. Thus for an input of range $R$, the absolute second derivative of an output observation is bounded by $5R/4$. The fixed nonnegative unit-mass sensor kernel preserves this bound.

For feature $f$ with $m_f$ usable pairs, coefficients $w_{ifj}$ at visit $j$ and personal gain $g_i$, the bound before multiplying by $1-r$ is

$$ H_f=\frac{5}{4m_f}\sum_i R_i g_i\sum_j |w_{ifj}|. $$

The classifier uses the nearest of five A centers or the single B and C centers. For proposed winning center $a$ and rival $b$, the difference in squared distances is affine in the group feature vector $x$,

$$ D(x)=\|x-b\|^2-\|x-a\|^2=2(a-b)\cdot x+\|b\|^2-\|a\|^2. $$

Over a log-speed interval of width $d$, linear interpolation of a twice differentiable function with second derivative bounded in magnitude by $M$ has worst error $Md^2/8$. Add and subtract the quadratic envelope $M(v-v_0)(v_1-v)/2$ around the chord. Here take $M=2(1-r)\sum_f |a_f-b_f|H_f$. At a fixed speed the score is affine in SD and residual, so the four corners bound their entire rectangle.

We use 28 nodes including the original five. For A, each rival must lose to at least one A center throughout each interval, using its smallest corner and endpoint margin less the interpolation allowance. Different intervals and rivals can use different witnesses. B and C must beat every rival at every corner and are independent of $h$. A margin of at most $10^{-6}$ fails the check. The implementation uses double precision for the cascade and decision arithmetic. The analytic bound is for real arithmetic applied to the fixed inputs. Floating-point error is tested separately and has no machine-checked interval guarantee.

## How to audit the result

The [group sums](../results/band_packets.npz) have axes for setting, 128-person block, statistic and feature. Statistics are eligible count, trend sum, unit noise sum, curvature allowance before division, direct sum and 28 delayed sums. The [code](../lab/band.py) aggregates consecutive blocks using each feature's own denominator. The [tests](../tests/test_band.py) cross-check the filter against the original implementation, probe extra interior points and recalculate pass counts.

For the 512-person, all-window check, 999 groups passed at all nodes and corners. Two of those could not be verified between nodes, giving the conservative count of 997. Failure to certify a group leaves open the possibility it was correct. An unknown biological delay in the readout can still erase the distinction between mechanisms. The bounds assume the stipulated sensor, response families, noise process and attendance model. They offer no guarantee about a real biological test.

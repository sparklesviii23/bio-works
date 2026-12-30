# From an input event to a synthetic chart

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

The simulation starts after regular input has already established a reference response. It asks which temporary changes would expose memory in the system. Every time pattern is a mathematical perturbation. No clinical use, individual treatment recommendation or claim of a validated human mechanism follows.

## Three different meanings of “benefit”

Let t count days and x(t) measure the **instantaneous reduction in the rate of decline**, in units of the ordinary cycle-average effect. A cumulative benefit score grows with x. On an impairment scale where high values are worse, a higher x means slower worsening. Reversing this sign convention reverses the signed loop.

| Model | Response law | During a true step from 1 down to r < 1 |
|---|---|---|
| A, temporary state | x′ = k(u−x), k = log(2)/h | x = r + (1−r) exp(−kt) |
| B, stored protection | x′ = k max(0, min(1,u)−x), initialized at x = 1 | x = 1 throughout |
| C, time-invariant direct effect | x = u after absorbing the static exposure map into u | x = r immediately |

B stores an ongoing protective **rate**. A fixed accumulated score advantage with no continuing protection, an unsaturated state that can grow and a mixture of disease processes all represent other hypotheses. Population simulations normalize to a cycle mean so u may exceed one near a peak. The cap in B is explicit. On the ideal [0,1] input in the proofs it has no effect.

On a low plateau A has a negative derivative until equilibrium. C has an immediate negative jump followed by zero derivative. B has no jump and retains its previous level. All three benefit rates can remain nonnegative. At a smooth turning point the changes depend on the input. Area alone does not distinguish B from C. A direct law with explicit time dependence or a delayed measurement need not have zero measured area.

The [proof notes](../proof/README.md) give the continuous area identity, step contrasts and harmonic transfer. The [anchor construction](../anchors/README.md) is a separate, deliberately forced match to published levels. The individual generator uses an ongoing ordinary decline and a fixed scale. It does not fit every published time point.

## Reference exposure

The [population model](https://ascpt.onlinelibrary.wiley.com/doi/full/10.1002/psp4.13224), [regulatory evaluation](https://www.pmda.go.jp/files/000267068.pdf#page=35) and [European assessment](https://www.ema.europa.eu/en/documents/assessment-report/leqembi-epar-public-assessment-report_en.pdf#page=49) motivate the two-compartment reference. The alternate scenario uses the [earlier exposure model](https://ascpt.onlinelibrary.wiley.com/doi/10.1002/psp4.12862). The values below are model inputs, with body size fixed at a reference value and covariate effects omitted. This is a reduced simulation.

| Input | Main setting | Alternative |
|---|---:|---:|
| Clearance CL in L/h | 0.0154 | 0.0181 |
| Central and peripheral volumes in L | 3.24, 2.00 | 3.22, 2.19 |
| Intercompartment clearance Q in L/h | 0.00718 | 0.0349 |
| Log-scale SDs of CL, V1 and V2 | 0.349, 0.122, 0.946 | 0.389, 0.140, 0.995 |
| Correlation of log CL and log V1 | 0.144 | 0 in this sensitivity exercise |
| Reference size in kg | 72 | 73.7 |

The simulator takes the published random-effect magnitudes as log-scale SDs. Individual clearance and volumes yield the two elimination rates. Terminal half-life and response half-time are different variables. In the 12,000 exported profiles median terminal half-life is about 15.3 days, with 5th and 95th percentiles 6.0 and 60.4. The slower component can have small weight. Neither a single terminal rate nor a nominal pulse date measures biological activity.

A unit simulation event has the reference-study mass scale encoded in [biology.py](../lab/biology.py). The mass balance uses the exact rectangular one-hour input solution for each exponential mode. Steady regular input precedes day −56. That first reference cycle defines each person’s usual target level μ. Subsequent synthetic events change the exposure, including pre-index perturbations. Every 14-day program shares that cycle. The every-28-day comparator is normalized to its own cycle. A partial step lowers event amplitudes to 25% until the specified boundary. In a gap of length L, nominal full events occur at days 0 and L, with none strictly between. A 90-day gap counts from the last reference event.

Exposures are evaluated at the midpoints of three pieces of each day, bounded by 0, one hour, half a day and one day. The nonlinearly transformed input is piecewise constant. Exact exponential updates advance the filters on those pieces. Observation day d refers to d + 0.5. The [convergence check](../results/convergence.csv) subdivides each piece two and four times while keeping measurement times fixed. The largest relative change in any of the three distances across speeds and two exposure maps was less than 0.13% against fourfold subdivision.

## Biological activity and its uncertainty

For serum concentration c the reference target is F(c) = c/(K+c). The simulated median K of 75 μg/mL borrows a scale from the earlier amyloid PET model. Its random log SD of 0.32 and the link to benefit are assumptions. PET plaque dynamics and instantaneous protection measure different processes. The personalized normalized input is

    u = r + (1−r) F(c)/μ.

Here r is a floor as c approaches zero, expressed as a fraction of the person's usual average effect. It is not a measured residual at the time of a visit. The starting value is 0.15. At nominal day 87, median realized u is about 0.187 and the 95th percentile is about 0.515 in the exported profiles. A larger r reduces the modulation. At r = 1 every centered response vanishes.

Internally the simulator propagates deviations F(c)/μ − 1 at unit modulation. A periodic starting state is obtained by solving its one-cycle recurrence. The response is x = 1 + (1−r) times the centered state. The integral under A follows from the input integral minus the change of state divided by k. B's centered trajectory is zero. There is no fitted jump in cumulative clinical score.

A competing response map uses four positive Hill terms per model, exponent three, with separate A and C knot and weight lists in [biology.py](../lab/biology.py). These copy the shapes of the earlier smooth counterexample, normalize the weights and divide by each individual’s own cycle mean. The source values are included in this folder. This tests that particular counterexample and does not exhaust all smooth functions.

## Synthetic individuals and observation process

The clinical scale uses the FAS+ 18-month placebo score change 1.663 and printed contrast 0.451 from [Study 301, FDA review Table 6](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144). Their daily rates are divided by 546. No original participant records enter the generator. See the [evidence table](../evidence/README.md) for what human data support.

| Component | Synthetic setting |
|---|---|
| Baseline severity | Normal 3.2 ± 1.24, clipped to 0.5–8 before measurement |
| Natural decline | Mean 1.663/546 points per day, random SD 0.00225, correlation 0.29 with the latent baseline draw |
| Treatment response | Mean-one positive lognormal gain with log SD 0.38, individual h multiplied by a lognormal factor with log SD 0.22 |
| Two-speed attack | Half the population centered near 0.24 h and half near 3.5 h, with the same scatter |
| Rapid signal | A separate lognormal multiplier with log SD 0.28 multiplies the response gain. A random intercept and random slope remain |
| Digital cognition | Negative impairment plus a personal offset and an exponential practice term with time scale 21 days and random amplitude 0.10 ± 0.06 |
| Visit error | A common participant noise multiplier with log SD 0.16 and unit second moment. Each channel combines white error and a continuous-time autoregressive component |
| Correlated variance share / decay time | Clinical 32% / 28 days, digital 47% / 16 days, rapid 40% / 3.8 days |
| Default error SD | Clinical 0.83 points before rounding, digital 0.35 point-equivalents, rapid 0.80 full-effect units |
| Attendance | About 4.5% nominal eligible skips scaled by personal risk, 12% eligible delays of 1–6 days, 4.5% isolated missed readings, 6.5% baseline dropout probability scaled by risk |
| Timing | Independent rounded triangular offsets up to 8 days for clinical visits and 1 day for dense visits. The wider dense-window stress shifts each person’s complete channel block by up to 8 days to preserve visit order |
| Informative pause | Higher response increases the probability of skipping the index event, which brings the last planned event one cycle earlier. These participants also have extra dropout. Selective nonrestart is a separate attack |

Within-channel error covariance at distinct times s and t is proportional to the correlated share times exp(−|s−t|/decay). Missingness is shared for dropout but separate for isolated visits. Dropout ends measurement. Simulated events can continue beyond observation unless an attack separately stops them. The first reading in each channel is required in the main analysis. The four-reading check uses ordinary missingness on all four readings. The clinical score clips to 0–18 in half-point steps. A stable latent score gives a simulated 90-day paired-change SD of about 1.16 after rounding. See [variability.csv](../results/variability.csv), [population.csv](../results/population.csv) and [realized.csv](../results/realized.csv).

## Measurement kernels and negative controls

The main rapid channel is a first-order filter of the modeled **rate**, with a 0.75-day half-time. A second linear filter acts after the state in A. The code integrates the cascade exactly per input piece, including the coincident-rate limit. The sensor’s own timing must be established separately from any response half-time.

| Illustrative paired measurement | Assumed measurement half-time | Gain | Visit SD |
|---|---:|---:|---:|
| Plasma p-tau217 | 60 days | 10 pp | 14 pp |
| Plasma GFAP | 90 days | 10 pp | 18 pp |
| CSF YWHAG:NPTX2 | 14 days | 10 pp | 18 pp |
| TMS-EEG P30 | 1 day | 10 pp | 25 pp |

These are signed, benefit-oriented percentage-point indices. A negative value can occur. The gain and timing of every named proxy and the short-term noise of the latter two are hypothetical. Plasma noise has a rough human scale. Prognostic associations and millisecond electrical latencies do not validate the required transfer. Named channels share a quarter of the rapid channel's standardized error variance. They are compared separately, each paired with digital readings. No independence gain from stacking them is assumed.

In the exposure-only attack all rapid channels follow the same input. Under the alias attack C's measurement is filtered to reproduce A exactly. These two attacks preserve any residual cognitive differences. In the rapid-only version the first makes all classes indistinguishable and the second makes A and C indistinguishable. In the combined severe attack the expert reader can inspect [the settings](../results/attacks.json), which include sensor half-time five days, 50% coupling and double noise.

Real trial-level batch effects, site-specific biases, new time-varying confounders or individual mixtures of mechanisms are not excluded by the simulations. Group size cannot average away a shared systematic error. The model tests a specified set of hypotheses and possible measurement failures.

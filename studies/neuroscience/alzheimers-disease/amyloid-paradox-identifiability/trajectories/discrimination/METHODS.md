# Testing clinical predictions across trials

[Findings and figure](README.md) · [Simulator equations and constants](../biophysics/METHODS.md) · [Clinical calculations](compare.py) · [Transfer assumptions](transfer.py)

## Reproduction

Run `./run.sh` from this folder. It uses the parent environment if present. Set `PYTHON` to override it. The analysis runs offline with the supplied CSVs. A new environment can use Python 3.12 and `python -m pip install -r requirements.txt`. Preserve the layout of the neighboring `biophysics` and `mechanisms` directories.

The script checks the chart readings, regenerates all numerical outputs, draws the figure and runs 15 tests. These include the independent PK sample at 3 mg/kg every four weeks, half-hour versus hourly convergence, common placebo covariance, the fast-event limit and dose transfer. To run the original 13 simulator tests, use `python -m unittest -q` inside [biophysics](../biophysics). Source audits are separate. [Study 201](STUDY201.md), [CELIA](CELIA.md), [INTERCEPT-AD](INTERCEPT.md) and the [original source audit](../biophysics/verify_sources.py) document their public inputs and optional downloads. The supplied tables suffice for rerunning all comparisons without the PDF cache.

## A common exposure input

[Clinical visits](../mechanisms/visits.csv) come from [FDA Table 6](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144). Benefits are placebo minus treatment change from baseline on the Clinical Dementia Rating Sum of Boxes (CDR-SB) and ADAS-Cog14. Larger positive scores on either raw scale indicate greater impairment. The [PMDA review, p. 71](https://www.pmda.go.jp/files/000267068.pdf#page=71) reports the overall ADAS-Cog14 contrast. We set the two week 79 calibration values to +0.451 and +1.442, respectively. No scales are converted into each other.

[kinetics.py](../biophysics/kinetics.py) propagates the reference 72 kg participant with two-compartment plasma pharmacokinetics and delayed entry into the cerebrospinal fluid (CSF) proxy. For each linear state, the every-14-day response equals the every-28-day response plus a copy delayed 14 days. The code uses this identity and dose scaling on the linear concentrations and the inputs to both integration stages. It then solves the nonlinear binding equations separately for all five schedules. Time steps are one hour. All arms assume complete adherence and nominal infusion times.

The common reduction in free soluble amyloid, x(t), is one minus the treated free concentration divided by the untreated concentration. The calculation assumes that the modeled particle drives injury and binding makes it inactive. The simulator does not measure free synaptic amyloid. The base case uses small protofibrils, local access equal to the CSF proxy and equal supply across arms. Neutralization at the molecular level need not imply protection at the clinical level.

The 12 sensitivity settings cross small and large protofibril assays, local access of 0.3, 1 or 3 times the reference and two supply assumptions. Common supply uses the placebo total trend for both arms. Replay uses the [reported high-dose total CSF trajectories](../biophysics/METHODS.md) at the reference dose. At lower doses we interpolate the difference between the two suppression curves by nominal relative dose intensity I = (mg/kg / 10) × (14 / interval in days). This is an assumed sensitivity, since comparable total measurements for each schedule were unavailable. The scenarios share evidence and have no probability weights.

## Competing models

Let H denote the same first-order response filter, initially zero, with time constant 4.224 days from a rat spine recovery experiment. This is a proxy for the effect on injury. Let g(t) be the current x(t) or x shifted by 28 days, with pre-treatment input zero. Time in these equations is in days. The [earlier methods](../biophysics/METHODS.md) give the sources of the rate constants and the mass-balance assumptions.

```text
stock difference S(t) = 1 − exp[−(0.14 / 365.25) ∫₀ᵗ g(u) du]
direct injury reduction                 q = H[x]
new tau events                          q = H[g + (1 − g) S]
soluble tau                             q = H[first-order filter(g, half-life 23 days)]
accumulated tau only                    q = H[S]
cumulative clinical driver              A(t) = ∫₀ᵗ q(u) du
predicted clinical contrast             B(t) = endpoint × A_arm(t) / A_reference(553)
```

The stock rate uses the human net replication estimate from [Meisl et al.](https://discovery.ucl.ac.uk/id/eprint/10137920/1/sciadv.abh1448.pdf#page=4) as the gross blockable rate under zero offsetting clearance. The soluble lifetime comes from [Sato et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC6137722/). Neither is a measurement of an instantaneously toxic human tau species. The event expression gives the fractional change in formation rate if formation is proportional to remaining susceptible drive times remaining burden. With negligible feedback on burden, S tends to zero, so the no-delay event expression becomes exactly H[x]. That limiting identity concerns fractional inhibition. It does not imply a positive absolute event rate when formation is zero.

The rapid-reversal comparison uses q directly instead of its integral. The dose benchmark uses A = t I. The main cumulative comparison assumes uniform untreated clinical injury over time and the same absolute gain in both lecanemab trials. A Clarity AD sensitivity integrates q against piecewise linear placebo worsening instead. Its result is in `placebo_weighted27` in [timing.csv](timing.csv). This comparison incorporates observed placebo measurements at early visits.

Under uniform untreated injury, the required share of placebo worsening attributable to the mechanism is f = 0.451 / [1.663 × A_reference(553) / 553]. Values above one contradict a strictly proportional prevention model. We retain them in shape comparisons to expose failed assumptions. The low-access small-particle replay has f above one for the direct and fast tau paths. The stock path exceeds one throughout. Clinical calibration cannot by itself establish biological capacity.

## Study 201 and statistical uncertainty

[Swanson et al.](https://doi.org/10.1186/s13195-021-00813-8) and the [registry results](https://clinicaltrials.gov/study/NCT01767311?tab=results) supply the [tabulated arm means](study201.csv). The [supplemental chart readings](early201.csv) supply the four additional CDR-SB visits and [error-bar positions](early201.py). The visit grid is weeks 13, 27, 39, 53, 65 and 79. Trial design, missingness, genetic imbalance and chart validation are detailed in [STUDY201.md](STUDY201.md). The calibration trial has separate participants. A forecast for its 10 mg/kg every-two-week regimen is identical in Study 201 at equal times by design.

Let y contain placebo-adjusted contrasts. At one visit the covariance is diagonal treated-arm SE squared plus placebo SE squared in every cell. Across visits, each arm has correlation ρ raised to the number of intervening visit steps, tested at ρ = 0, 0.5 and 0.9. Arms are treated as independent before placebo subtraction. Actual correlations of adjusted means are unavailable. All 30 estimates enter a single vector in visit order. The primary descriptive error is unweighted root mean square error. The reference sensitivity uses ρ = 0.5. We never count the 30 contrasts as independent replications.

For fixed prediction vectors a (direct) and b (comparison), d = a − b and covariance V, we compute the following.

```text
MSE(b) − MSE(a)        = dᵀ(2y − a − b) / n
SE of that difference = 2 sqrt(dᵀVd) / n
log likelihood ratio  = [(y − b)ᵀV⁻¹(y − b) − (y − a)ᵀV⁻¹(y − a)] / 2
distance D            = sqrt(dᵀV⁻¹d)
ideal accuracy        = Φ(D / 2)
```

Ideal accuracy assumes exactly two known Gaussian means, equal prior chances, equal losses and a known common covariance. It estimates how often a decision rule would choose the generating forecast in that idealized experiment. For the main direct–event pair the value is about 51%. It says nothing about the posterior probability of either biological story. Neither the likelihood ratio nor the MSE intervals include error in trial-to-trial transfer, estimated physiology or the shared calibration anchor. They assess separability under explicit assumptions. The raw MSE difference for fast events minus direct is +0.00036 points², with approximate 95% limits −0.00056 to +0.00128 at ρ = 0.5.

For the early Clarity AD check we separately propagate sampling error in **both** contrasts. For r = A(189)/A(553), the residual is G27 − r G79. Its variance is s27² + r² s79² − 2rρ s27 s79, using the reported 95% widths divided by 3.92. At ρ = 0.5, approximate residual intervals were −0.084 to +0.129 for direct injury, −0.080 to +0.133 for new tau events, −0.064 to +0.148 for soluble tau and −0.468 to −0.090 for rapid score reversal. These comparisons were chosen retrospectively. Intervals are nominal and unadjusted for multiplicity.

## Measured tau as a potential driver

[PMDA Tables 52, 55 and 56](https://www.pmda.go.jp/files/000267068.pdf#page=75) supply [Clarity AD biomarker differences](../mechanisms/markers.csv). The marker model substitutes the integrated observed group difference for A. This treats that marker as a contemporaneous linear indicator of injury-rate reduction. For plasma p-tau181, linear interpolation through 0, 0.448, 0.744 and 0.776 pg/mL gives a week 27 prediction of 0.066. For CSF p-tau181 the first follow-up in the table is month 12. Reaching that value by week 13 instead changes the clinical prediction at week 27 from 0.055 to 0.121. This illustrates how much an unmeasured early trajectory matters.

| CSF marker | Placebo baseline | Week 53 difference and 95% limits | Week 79 difference and 95% limits |
|---|---:|---:|---:|
| p-tau181, pg/mL | 92.081 | 22.135 (17.112–27.158) | 28.464 (22.451–34.477) |
| Total tau, pg/mL | 615.216 | 110.536 (71.323–149.749) | 124.929 (80.796–169.062) |

Study 201 uses unscaled changes in pg/mL. [Proxy uncertainty](proxy_noise.csv) uses 40,000 Gaussian perturbations around published arm means per setting, seed 815, the reported arm SEs and one shared placebo. The marker and clinical estimation errors within arm have assumed same-visit correlations −0.5, 0 or +0.5. Between-visit correlations are 0 or 0.7 with a separable structure. The output shows simulated percentiles of the 18-month MSE difference against the direct forecast. These are sensitivity distributions conditional on calibration, with no individual-level mediation interpretation. The positive noise contribution to squared forecast error can itself increase a proxy's average error. A [published summary-level mediation analysis](https://doi.org/10.1002/trc2.70183) also emphasizes the need for individual data.

## Interventions on tau

**TOGETHER.** [The trial report](https://pubmed.ncbi.nlm.nih.gov/43008775/) gives placebo worsening of 1.81 points and treatment-minus-placebo contrasts of +0.04 and +0.34 at 45 and 90 mg/kg. We reverse signs and interval limits. The [PET report](https://pmc.ncbi.nlm.nih.gov/articles/PMC12739807/) describes 33–58% slowing across two arms and two regions in a scan subset. We apply both endpoints of that range to each arm as scenarios. With f = 0.4361 from the Clarity event fit, the conditional prediction is 1.81 × f × assumed proportional reduction in harmful events. This requires comparable disease progression shares and the PET difference to reflect integrated harmful event inhibition. At 90 mg/kg the upper observed clinical limit (+0.09) is only 20–35% of the two predicted values. This calculation holds the PET proxy and f fixed and is not a bound on human mediation. [together.csv](together.csv) also gives an approximate interval on the forecast shortfall combining the two clinical contrast errors in quadrature. It conditions on placebo progression, PET assumptions and the simulated time course.

**TANGO.** [Shulman et al., results and Fig. 3](https://www.nature.com/articles/s43587-023-00523-w) give the high-dose week 78 adjusted CDR-SB difference of −0.01 versus placebo (p = 0.9778). The two rounded arm means are 1.85. We combine the arm CI widths 0.73 and 0.74 in quadrature after dividing by 3.92. For CSF p-tau181 and total tau, approximate week 48 placebo-minus-treatment changes read from Fig. 3b–c are 14.5 and 82 pg/mL. Reported week 76 contrasts are (−1.05) − (−26.52) = 25.47 and 37.21 − (−97.46) = 134.67. We interpolate from zero and hold the final values for two weeks. Applying a single gain per pg/mL assumes the assays and compartments are exchangeable.

**CELIA.** The [sponsor presentation](https://investors.biogen.com/static-files/e68b8af3-5678-4479-afa7-9f5113672e20#page=9) and [digitization notes](CELIA.md) distinguish chart readings from printed estimates. The CSF driver is the placebo minus treated geometric ratio to baseline, linearly interpolated from zero and held from week 72 through 76. We divide the Clarity AD total tau contrasts by 615.216 pg/mL to approximate fractional differences. This approximation mixes arithmetic contrasts and geometric ratios. A day-one onset of the Clarity month 12 gap would lower the linear week 76 forecasts to 0.91, 1.06 and 1.17. Extreme settings in [transfer.csv](transfer.csv) pair a low clinical anchor with high marker response and immediate onset, or a high clinical anchor with low response and linear onset. These extreme combinations have no assigned probability. Some extrapolations exceed the entire clinical decline and are infeasible for pure prevention.

A separate response uses z/(K + z) for fractional marker gap z before integrating and rescaling both trials. The half-response fractions K = 0.02 and 0.10 are illustrative and were chosen after seeing the results. At 0.02 the CELIA predictions almost coincide. This shows why overprediction by a fixed linear rule cannot exclude saturating or species-selective tau effects. Toxic tau may vary independently of the measured pool. Intervention-specific effects on inflammation, vessels, clearance, tolerability and discontinuation could also change clinical estimates. No human data here identify or subtract such effects.

## Numerical files

- [clinical201.csv](clinical201.csv) and [joint.csv](joint.csv) contain all six visits for CDR-SB and the paired comparisons under 36 sensitivity settings per model.
- [predictions.csv](predictions.csv), [paired.csv](paired.csv) and [sensitivity.csv](sensitivity.csv) use the two tabulated visits for both endpoints. These rows overlap the six-visit analysis.
- [timing.csv](timing.csv), [early_residuals.csv](early_residuals.csv) and [active.csv](active.csv) give Clarity trajectories, calibration-aware early discrepancies and contrasts between the two 10 mg/kg schedules.
- [INTERCEPT.md](INTERCEPT.md) documents the separate test of early synaptic responses with sabirnetug. It uses CSF outcomes in their own units and shares the simulator's response filters.

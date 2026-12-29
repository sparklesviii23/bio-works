# Recovery experiments and reproducibility

[Findings](README.md) · [Interactive lab](lab.html) · [Parent equations](../synaptic/METHODS.md)

## Run

In `amyloid-paradox-identifiability/trajectories/recovery` with the adjacent studies in place, run

```sh
uv run --no-project --python 3.12 --with numpy==2.5.5 --with scipy==1.18.1 sh run.sh
```

With those packages installed, `sh run.sh` works offline. The optional `sh run.sh --sources` checks two primary publications with curl and Poppler. `python smoke.py` tests all four tabs in offline Chrome with Playwright, on desktop and narrow displays. Source PDFs and screenshots stay in the ignored parent cache. [build.py](build.py) embeds the results and the shared style sheet into [lab.html](lab.html). The source code and local tables contain no patient identifiers.

## 1. Response to a transient difference

[recovery_paths.py](recovery_paths.py) calls [contrast.py](../synaptic/contrast.py) using the [previous 14 matched kinetic settings](../dual/results/examples.json). The earlier study fitted clinical weights to group differences in CLARITY AD and screened parameters against additional outcomes. We do not fit recovery rates to any participant, and we do not use the clinical observations in this folder to tune the simulations.

The common disturbance S(t) is a positive difference in dysfunction relative to a matched comparator. Free and bound soluble amyloid, plaque and all initial downstream states agree. We prescribe the realized S difference directly. That overrides normal feedback into S. It leaves downstream differences free to evolve. The initial trigger of impairment is unspecified.

Each episode uses S(t) = a sin²(π(t−start)/duration) on its interval and zero elsewhere. The three experiments are a=0.20 over months 0–12, a=0.40 over months 6–12, or a=0.20 over both months 0–6 and 12–18. Each has area 1.2 in arbitrary dysfunction units times months. The two shorter episodes together have the same area as either single scenario.

Let X be accumulated structural injury, N a slowly relaxing network state, R a mixed response, L and D changes in local and connected-region tau, and J accumulated tau injury. All variables describe differences from a common background. The damage equations are phenomenological and do not count synapses. In months the equations are

```text
X′ = S/18
N′ = S/18 − log(2) N/h
R′ = k_r [(1−w) S − R]
L′ = (R + g L)/18
D′ = k_d (L−D) + g D/18
J′ = (L+D)/36
```

Here w is the earlier plaque weight. Plaque itself cancels between paired trajectories. Growth g is negative for all 14 selected settings. The choice of 18 sets the time scale of the earlier integrals. We use the parent model’s fourth-order Runge–Kutta integrator at 1/16 month for the biological states and exponentially weighted Simpson integration for N. We check the trajectories at half the step. The earlier clinical weights applied to X and the combination of R and J provide a separate reference. In the 14 settings the earlier A has zero direct coefficient on J, and B has zero direct coefficient on immediate S. The present hidden tau curve isolates J. In the earlier B, R still contributes a median 29.8% of its clinical gap when the original episode ends, ranging from about 17% to 51%.

For shape comparisons, divide each curve by its own value six months after the last episode ends. This is month 18 for the first two scenarios and 24 for the separated episodes. We normalize before taking pointwise medians. The lab displays the period starting at the end of the last episode. A fully reversible model with no downstream effect would return to zero at recovery. Its normalized curve would be undefined. Clinical units apply only to the explicitly identified frozen-weight reference results. Time course normalization does not imply the clinical effects are equal.

### Why different mechanisms can give the same lasting deficit

Integrate the equations to infinity. The disturbance is of finite duration and the three states R, L and D start and end at zero for g < 0 and positive relaxation rates. Writing ∫ for the entire time integral gives

```text
∫R = (1−w) ∫S
∫L = −∫R/g
∫D = k_d ∫L / (k_d−g/18)
J(∞) / X(∞) = (1−w)/(−2g) × [1 + k_d/(k_d−g/18)]
```

Thus for each fixed setting and nonzero positive exposure, the final ratio depends on kinetic parameters alone. Under unknown readout gains either accumulator can match the other's terminal effect for all three schedules. We checked the ratio independently at 240 months. The largest absolute discrepancy was below 2 × 10⁻¹⁵. This mathematical result relies on the linear, stable model. Thresholds, saturation, positive net growth, additional drivers or changing rates could break it.

After recovery, the network state retains fraction 2^(−Δ/h) across a further interval Δ. To stay within relative error ε of a constant, any half-life h ≥ −Δ log(2)/log(1−ε) suffices. For Δ=24 months the limits are approximately 158 months at 10% and 325 months at 5%. An indefinitely persistent network state and a permanently missing connection can have exactly equal functional effects.

### Alternative kinetics

Delayed structural loss is X−U with U′=S/18−kU. U represents injury that has yet to produce a permanent loss. This is a one-stage delay. We evaluate 500 log-spaced half-lives from 0.25 to 48 months. At each biological setting we normalize to the common visit and choose the half-life minimizing squared error to that setting's normalized J at recovery and 12 months later. We assess predictions at 12, 18, 30, 42 and 54 months after the anchor. For the main episode, median fitted half-life was 5.81 months and median later RMSE was 0.098 of the reference deficit. The fit deliberately demonstrates a plausible mathematical ambiguity. It has no empirical estimate of the lag in synapse elimination.

The alternate tau model uses J′=(L+D)/36−log(2)J/24. It changes persistence of damage while keeping the regional dynamics intact. We integrate it independently with SciPy's adaptive solver (absolute tolerance 10⁻¹², relative tolerance 10⁻¹⁰, maximum step 0.25 month). Setting the recovery half-life to infinity recovers the original J and supplies an integration check.

## 2. Memory circuit simulation

[memory.py](memory.py) uses a deterministic update rule for a randomly initialized 128-unit binary associative memory. This abstraction allows direct deletion of connections and assessment of whether previous representations can be retrieved. It lacks cellular biophysics, a realistic connectome and human cognitive scaling.

Each network starts with 11 independent random binary patterns of values ±1. The symmetric matrix W is the sum of their outer products, with diagonal zero. For each stored pattern, four cues independently flip each bit with probability 0.20. The network updates all units synchronously five times by the sign of W times the current state, holding the previous bit in ties. A silent unit contributes zero and scores one-half correct on average by design. Accuracy is the mean of (1+retrieved × target)/2. The impairment measure is the uninjured accuracy minus injured accuracy for the same random patterns and cues.

The separate new-learning test adds four patterns and scores those items. Both the uninjured and impaired comparison include the four additions. The old-item task uses the initial 11 patterns. Cross-task comparisons use deficits relative to the appropriate control, since task loads differ.

- In the structural model a fixed random ordering selects symmetric pairs of units. Selected weights become zero, including any future updates on those contacts. We use the permanent X curve to specify the relative fraction affected.
- In the network model selected old weights are replaced by values sampled from a random permutation of the original upper triangle. Symmetry is preserved. The underlying contacts remain. The fraction affected follows the N curve with a 24-month recovery half-life. The normal new-learning condition adds new pattern weights at their correct locations. In the alternative those updates are scrambled at the same locations. Reduced interference from the old patterns can improve new-task performance in this particular associative memory.
- In the tau model a fixed random subset of units is held at zero. The affected fraction follows median normalized J. The chosen rule represents one way accumulated injury could impair computation. It is an assumption, and tau exposure might also act by reducing contacts or altering weights.
- A separate silence condition sets exactly the same contributions to zero as physical deletion. Functional outputs are identical by construction. The latent physical explanation is different. An anatomical measurement would be needed to distinguish them.

For each main mechanism, 11 bisection steps on 48 calibration networks (seeds 5000–5047) target an average 0.10 absolute drop in old-pattern accuracy at month 18. The illustrative calibrated fractions were about 74% of edges deleted, 46% of old weights targeted for scrambling, or 19% of units silenced. These very different fractions reflect redundancy, the artificial scoring rule and the imposed target. They must never be interpreted as human pathology estimates. Fractions at other months are the calibrated level times normalized damage, clipped to [0,1] and rounded to whole links or units.

Evaluation uses 192 distinct seeds 9000–9191. The same seeds and ordering within each network apply across mechanisms. We additionally vary one factor at a time using 96 networks starting at seed 19000, either 7 or 15 initial patterns, or 10% or 30% cue error. The previously matched impairments separate as load and cue quality change. For example, at 7 initial patterns the old-pattern drops are 2.4, 2.3 and 9.9 percentage points in the respective models. At 15 they are 14.7, 14.6 and 11.7. The negative drop in the intact new-learning case is model-specific. Numerical variation among simulated networks gives no human confidence interval.

The encoding-only control uses 192 more networks with seeds 25000–25191. Seven items precede the episode, four occur during it and four follow it. The middle four receive half-strength learning updates. The circuit has no residual loss, scrambling or tau-linked silencing. Compare against identical networks with full learning strength. We deliberately avoid combining this control's outputs with the initial experiment.

## 3. Distinguishing mechanism families

[discriminate.py](discriminate.py) tests a classifier of trajectory shapes, separate from the pattern-memory experiment. The true normalized deficit equals one at month 18. The classifier is given noisy scores with independent Gaussian errors, assumes an already subtracted baseline and estimates a nonnegative amplitude for every candidate curve by least squares. For template vector x and observations y the fitted amplitude is max(0, xᵀy / xᵀx). It chooses the family with the lowest squared residual. Ties are randomized. Unequal flexibility of the families can disadvantage a single flat template. The accuracy estimates belong to this particular classifier.

For the three original causes the data use a constant structural deficit, an exponential network recovery with half-life log-uniform from 6 to 240 months, or one of 14 normalized J trajectories. Candidate shapes are the constant, 20 log-spaced network half-lives in the same interval and the other 13 tau trajectories. We withhold each tau trajectory in turn. Each round generates 300 examples per class for 4,200 per class per scenario, using seed 9617. There are six schedules and six noise levels. Overall accuracy weights the three original families equally.

Three additional generators challenge an incomplete candidate set. They are the pointwise median of the deliberately fitted delayed-loss curves, a network half-life of 480 months and a 50/50 mixture of flat loss and the omitted normalized tau trajectory. Each row is a conditional distribution among forced choices. The extra rows are excluded from mean accuracy. No fitted model is allowed to reject an unknown cause. We do not infer clinical diagnosis from these results. The assumed signal-to-noise ratios, independent observations and pure mechanisms are convenient sensitivity tests.

## 4. Human data checks

[observations.csv](observations.csv) contains pooled arm change means, standard deviations and counts transcribed from [Tariot et al., Table 2, PDF p. 9](https://pmc-oa-opendata.s3.amazonaws.com/PMC11567862.1/PMC11567862.1.pdf#page=9). We computed raw differences and approximate 95% Welch intervals from summary data. For the recovery assessment each participant contributes one change between visits. That row's SD already accounts for within-person pairing. The interval compares two independent arms. The pooled active count in that row is 364. Its dose-specific counts sum to 365, also reported in the article text. We use 364. Using 365 leaves both rounded interval endpoints unchanged. The trial's own standardized analyses report 80% intervals, so the two uncertainty summaries differ in units and coverage.

The first two rows involve different participants. We do not divide their contrasts to infer the fraction of injury reversed. The median 3.5 months is the interval between assessments, with variable treatment durations. No conversion to Alzheimer progression or synaptic recovery rates is implied.

Regional percentages in the lab were visually transcribed from [Vanderlinden et al., Figure 1, PDF p. 6](https://pmc-oa-opendata.s3.amazonaws.com/PMC11848342.1/PMC11848342.1.pdf#page=6). The figure shows uncorrected p-values. The baseline group contains 30 participants, with 21 at follow-up. We use the authors’ longitudinal comparison. Their early-region correlations between baseline tau and subsequent SV2A change were −0.51 and −0.52 (both nominal p=0.02). The small sample and indirect nature of PET constrain interpretation.

[verify_sources.py](verify_sources.py) checks the source PDF hashes, arm-level changes, standard deviations, counts, washout interval, imaging follow-up and two reported correlations against the text. Figure annotations are checked visually. The animal findings in the report are published results and do not supply simulation parameters.

# Methods and reproducibility

[Results](README.md) · [Withdrawal and biomarker predictions](PREDICTIONS.md) · [Trial extraction](TRIAL.md) · [Cell and tissue evidence](PRUNING.md) · [Observational and gap studies](LIVING.md)

## Reproduction

Run in this directory with Python 3.12. The script prefers a local environment, then the existing parent environment, then `python3`. To specify a different interpreter set `PYTHON`. For an isolated installation with temporary and cache files kept here, use the following commands.

```sh
mkdir -p .work
export TMPDIR="$PWD/.work" XDG_CACHE_HOME="$PWD/.work/cache"
export PIP_CACHE_DIR="$PWD/.work/pip" PYTHONDONTWRITEBYTECODE=1
python3.12 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
./run.sh
```

The main run uses only local CSV inputs. [run.sh](run.sh) regenerates [results](results), then [figures](figures), then runs [pytest](test_study.py). The core uses NumPy. Matplotlib generates PNG and SVG files. No random draws, proprietary software, network calls or individual participant files are required for reproduction. The deterministic grid is a sensitivity experiment. It does not sample a probability distribution.

Optional primary-source rechecks require network access. The trial check requires Poppler's `pdftotext`. The pruning check uses the standard library. Both verify document hashes and process downloads in memory. They can read already downloaded sources via `--folder` (fda301.pdf, pmda.pdf) and `--archives` (tz.zip, casp.zip) respectively.

```sh
.venv/bin/python -B audit_trial.py
.venv/bin/python -B audit_pruning.py
```

[OBSERVED HUMAN TRIAL] [audit_trial.py](audit_trial.py) checks dated versions of the FDA and PMDA documents against the printed contrasts, counts and arm estimates on the relevant pages. It checks reconstructed digitizations against the cap positions in [TRIAL.md](TRIAL.md). Image selection, labels and cap positions require visual interpretation. The digitized contrasts use the difference of displayed rounded means. Printed contrasts use the regulator's own difference. The files retain discrepancies due to rounding.

[OBSERVED NEURON/PRECLINICAL] [audit_pruning.py](audit_pruning.py) recomputes 100 uptake and 26 complement summaries from two public archives. It checks donor pairing, repeated baseline rows, panel ranges and event status. See [PRUNING.md](PRUNING.md) for all denominators and source locators.

### Evidence conventions and scope

[INFERRED BOUND] This is a targeted secondary analysis of named studies and relevant counterexamples, not a systematic review. The previous biophysics, local tau, tau-site and mechanism-discovery reports motivated the timing, susceptibility, scaling and identifiability checks. No clinical conversion or effect size from an earlier simulation was treated as a measurement. We reviewed primary articles, public source datasets, regulator reviews, a registry and conference figures. We did not pool experimental animals, postmortem measurements and trial participants into one sample. Searches focused on CLARITY AD or Study 301, Study 201 interruption, synaptic markers, longitudinal SV2A, tau isoforms, complement, neuronal activity, glial uptake and resilience. Failure to locate a public contrast does not prove a specimen or result never existed.

| Label | Application here |
|---|---|
| [OBSERVED HUMAN TRIAL] | Published trial summaries, exploratory subgroups, selected follow-up cohorts and approximate readings of trial figures. The label alone gives no guarantee of randomization for a particular comparison. |
| [OBSERVED HUMAN TISSUE] | Autopsy tissue and, under the requested five labels, explicitly identified observational human brain imaging and linked CSF cohorts. |
| [OBSERVED NEURON/PRECLINICAL] | Cell culture including human-derived cells, ex vivo preparations and animals. |
| [INFERRED BOUND] | Arithmetic, conditional deductions, limitations and study design. |
| [IN-SILICO SIMULATION] | Model assumptions, generated trajectories, regression fits and scenario comparisons. |

Each label covers the associated paragraph, figure series or following table. Source tables and generated tables carry separate labels.

## One-hour data and translation

[OBSERVED NEURON/PRECLINICAL] [activity.csv](data/activity.csv) is a subset of the prior human factorial extraction from [Buchholz et al., pp. 15 and 17](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=15). Means and SEMs are approximate centers and half-spans of vector error bars. Path IDs are retained for audit. Figure 4E compares wild type with knockout. Figure 5B–C uses a different readout color and separate isoform restoration groups. The latter do not enter the numerical calibration. The exposure used Aβ40/42 oligomers. A specific equivalence to the free protofibril pool in people was not measured.

[INFERRED BOUND] Let W = 62.208650 − 46.250171 and K = 58.917583 − 57.875626 in percentage points. The descriptive interaction fraction is (W − K)/W. The target for a hypothetical loss of available activity is q = (W − K)/(62.208650 − K) = 0.243867. This removes the residual loss first. Only the second number sets the culture example. Neither fraction is a probability that tau is necessary for an individual synapse to fail.

[IN-SILICO SIMULATION] [experiments.py](experiments.py) starts with A = 1, R = L = 0, sets background toxicity to zero, holds the acute A → R rate constant for 60 minutes and solves 1 − A(60) = q by bisection. The exposure-related entry rate then goes to zero. A 20-minute post-exposure point illustrates the possible timing shift during staining. On the reference assumptions the required challenge rate is 0.401/hour, versus 0.00700/hour for the chronic example. The reference recovery half-time is assumed. The predicted unavailable fraction 20 minutes after removal is about 0.194. A continuous challenge through staining, a different staining effect or a different observation map would change this. [Minute-to-day trajectories](results/challenge.csv)

[INFERRED BOUND] A single exposure endpoint constrains only a combination of recruitment, recovery and readout. The simulator connects clocks through a shared transition law. It does **not** estimate the chronic human input from the acute response. The assumptions linking the oligomer preparation, 1N4R-related susceptibility, synaptic transmission and antibody-sensitive drive are separable and unverified.

## Three-state equations

[IN-SILICO SIMULATION] Write A = S_A, R = S_R, L = S_L and N = A + R. Contacts are mutually exclusive. L is absorbing, without compensatory formation. For common time units let a denote entry into a stalled state, b recovery, c permanent failure during a stall and h(t) an autonomous hazard affecting both remaining states.

```text
dA/dt = −(a+h)A + bR
dR/dt = aA − (b+c+h)R
dL/dt = cR + h(A+R)
A + R + L = 1
```

[IN-SILICO SIMULATION] The microglial and astrocytic routes are aggregated in c for bridges 1 and 2. None of the observed indices can split that rate. Complement recognition and completion are tested as a separate probability constraint below. There is no measured human serial C1q → C3 clock inside the generator.

[IN-SILICO SIMULATION] For clarity, the following rates use years. [model.py](model.py) uses 365.25 days per year and 1/12 year per model month. Let λ = −ln(0.94)/2 = 0.03094/year be the illustrative log loss from the [hippocampal tracer proxy](LIVING.md), f the susceptible share, j = fλ and g the growth constant. Define M(z) = (exp(z)−1)/z with M(0) = 1 and

```text
h(t) = (1−f)λ exp(gt) / M(2g)
x = R/N
c = j/r₀
a(t) = j[1−u(t)] + b r₀[1−u(t)] / {1−r₀[1−u(t)]}
```

[INFERRED BOUND] The denominator normalizes integrated autonomous hazard over two years. Since x′ = a(1−x) − bx − cx(1−x), the untreated fraction x = r₀ stays constant. Under constant relief u the reference fixed point is x = r₀(1−u). Starting from N₀ with x = r₀, untreated N(t) = N₀ exp[−jt − h(0)tM(gt)]. Thus N(2)/N₀ = 0.94 in the reference by construction. The two-year loss is a calibration and gives no independent validation of rate partitioning.

[IN-SILICO SIMULATION] In the treated arm u(t) represents fractional relief from the effective amyloid and local tau drive. For time in months, T at week 79, maximal relief U, onset half-time o, washout half-time w and residual fraction m,

```text
u(t) = U[1 − 2^(−min(t,T)/o)] × [m + (1−m)2^(−max(0,t−T)/w)].
```

[IN-SILICO SIMULATION] Setting U = 0 gives the control. Setting T = infinity gives continuation. A residual of 1 freezes relief at the stopping value. The model does not infer a dosing schedule, measured free antibody, a concentration at a contact or instantaneous clearance of all amyloid. Reducing the input decreases the formation of new stalls. An initially stalled contact returns via b. There is no assumed direct antibody acceleration of b.

| [IN-SILICO SIMULATION] Parameter | Reference | Variation |
|---|---:|---|
| Eligible log loss fraction f | 0.65 | 0.35, 0.65, 0.95 |
| Maximal relief U | 0.60 | 0.30, 0.60, 0.90 |
| Onset half-time o, months | 1.5 | 0.1, 0.25, 0.5, 1, 1.5, 2, 3, 4, 6, 9, 12 |
| Untreated stalled fraction r₀, bridges 1 and 3 | 0.01 | 0.0005, 0.002, 0.005, 0.01, 0.02, 0.04, 0.08 |
| Recovery half-time, bridges 1 and 3 | 1 hour | 0.25, 1, 24, 168 hours in chronic checks |
| Terminal removal mean, bridge 2 | 3 days | 0.25, 3, 30, 180 days |
| Intrinsic memory half-time, bridge 3 variant | Off | 0.5, 3, 12, 48 months |
| Tracer loss over two years | 6.0% | 5.6%, 6.0%, 7.2% |
| Autonomous growth g, per year | 0.14 | 0.08, 0.14, 0.22 |
| Post-stop half-time w and floor m | 0.5 months, 0 | (0.5, 0), (3, 0), (12, 0), (0.5, 0.5), (0.5, 1) |

[IN-SILICO SIMULATION] **Bridge 1** has b = ln(2)/recovery half-time and glial exit c. **Bridge 2** sets b = 0, c = 1/terminal mean and r₀ = j/c. In bridge 2 R is an irreversible, silent intermediate. The 3-day mean is a sensitivity choice, not a human estimate from the mouse 72-hour observation. Here a = j(1−u) and only preventing commitment changes A. Reducing c alone cannot change dA/dt. [Exit-only test](results/downstream_only.csv)

[IN-SILICO SIMULATION] **Bridge 3** reassigns c to intrinsic failure. The probability of surviving successive independent stalls falls geometrically. With matched c and identical inputs, every state and total loss rate is identical to bridge 1. A distinct history-dependent alternative multiplies c by F(t), initially 1, relaxing toward 1−u with the memory half-time shown above. F is a filtered exposure history, approximating prior stall burden, not another synapse compartment. With a 3-month memory the reference rate-marker score becomes 3.27 and day-90 gap retention 87.2%. [History sensitivity](results/fatigue.csv)

### Can tagging finish in time?

[INFERRED BOUND] For an isolated spell with independent exponential recovery and exit clocks and negligible background hazard during that spell, p = c/(b+c). In the reference c = 2.011/year, b = 0.693/hour and p = 0.000331. The approximately 2% annual log hazard from this route is consistent with roughly 61 eligible entries per surviving contact-year at equilibrium. The exposure frequency and risk can trade off.

[INFERRED BOUND] [First-spell survival](results/first_spell.csv) is bounded by exp[−(b+c)t] when the common background hazard is nonnegative. It distinguishes persistence of the original spell from re-entry. In the reference example the annual entry intensity per surviving contact is (1−r₀)a × hours/year, about 60.8. The exact identity in common units is p(1−r₀)a = j(1−r₀p). The correction appears because R/N stays constant while the number remaining at risk falls. It is about three parts per million in the reference example. The acute-to-chronic on-rate ratio of 57.3 is implied by matching two different targets on the assumed scale. It is not a measured exposure ratio.

[INFERRED BOUND] As a check on bridge 2, assigning all q = 24.39% unavailable activity to irreversible commitment in one hour requires −ln(1−q) = 0.280/hour, versus the 0.00000229/hour reference chronic commitment hazard. If that hit occurred once sufficiently early for all committed contacts to be removed, it could affect at most 0.06/q = 24.6% of the population exposed at full strength under a 6% two-year total loss budget. This generous bound assigns the whole budget to just that hit and assumes no replacement. Literal brain-wide permanent transfer of the dish endpoint is inconsistent with this calibration.

[INFERRED BOUND] Suppose recovery erases all pending recognition. A deterministic delay D before irreversible commitment succeeds with probability at most exp(−bD). Requiring that to reach p gives D ≤ −ln(p)/b. For independent exponential C1q selection, C3 progression and engulfment with means d₁, d₂, d₃, the probability of finishing before recovery is ∏ᵢ(1+bdᵢ)⁻¹. With equal means d this requires d ≤ (p^(−1/3)−1)/b. At d = 24 hours it gives 0.000182, below p. If only a fraction of stalls can enter the sequence, the product must be multiplied by that fraction. [tag_race.csv](results/tag_race.csv) varies r₀, recovery and d.

[INFERRED BOUND] The race compares per-entry probabilities. It does not reproduce the full waiting-time distribution of the coarse-grained exponential exit. Selection before silencing, persistent tags, selective vulnerability or correlated episodes break its assumptions. The two upper limits refer to different distributions and cannot be equated to an observed mean latency.

## Fitting human summary contrasts

[OBSERVED HUMAN TRIAL] [trial.csv](data/trial.csv) supplies FAS+ clinical weeks 13, 27, 39, 53, 65 and 79. The PMDA CSF contrasts use weeks 53 and 77. There are 14 fitted observations. Plasma p-tau181, plasma GFAP and CSF p-tau181 are separate checks. Observed outcomes are placebo minus treated changes, oriented positive for benefit or a lower biomarker. No intermediate CSF gaps are imputed.

[IN-SILICO SIMULATION] Let Δ denote treated minus control for active or retained stocks. Both clinical scales use separate nonnegative gains multiplying ΔA. Unmodeled deterioration is assumed common to both arms. We model contrasts rather than separate raw clinical trajectories. Let xₚ and xₜ denote each arm’s conditional stalled fraction.

```text
ΔA = (1−xₚ)ΔN + Nₜ(xₚ−xₜ)
injury rate = cR + hN
```

[INFERRED BOUND] The second term is the contribution of the different fractions stalled among survivors. It includes prevention of stalling as well as possible recovery. It is not a count of reactivated contacts. Even with b = 0, a difference in the number waiting for removal can produce a nonzero second term. Only the first term requires different numbers of retained contacts.

[IN-SILICO SIMULATION] Neurogranin uses either a nonnegative gain on the control-minus-treated instantaneous injury rate (`injury`) or on ΔN (`structural`). The latter represents a persistent marker component proportional to cumulative loss avoided. Neither is an established release or turnover model. No sample-specific marker clearance, assay drift, synaptic replacement, practice effects, differential attrition, ARIA effects or individual reserve is inferred.

[IN-SILICO SIMULATION] [fit.py](fit.py) obtains SE from the marginal 95% width divided by 3.92 or, for digitizations, the root sum of squared arm SEs. Set Vᵢⱼ = SEᵢ SEⱼ ρ^|i−j| within each endpoint, counting successive observations. Endpoints are weighted independently. Fit β = (XᵀV⁻¹y)/(XᵀV⁻¹X) separately through zero, clipped below at zero. For clinical scales the default upper limit is the placebo change at the last training visit divided by modeled placebo loss of A at that visit. This enforces a final-visit capacity check. The score is the sum of residual quadratic forms. Default ρ = 0. Alternatives use 0.5 or 0.85 and a separate run removes the cap. The covariance of adjusted trial means, repeated visits and overlapping endpoint populations is unavailable. The score is descriptive, without a formal likelihood ratio, information criterion or significance test.

[IN-SILICO SIMULATION] [grid.csv](results/grid.csv) evaluates 693 combinations each for bridges 1 and 3 and 99 for bridge 2 under each marker mapping. Comparisons are unpenalized and bridge 1 has more freedom. The first minimum is used for ties. [best.csv](results/best.csv) records the optimum per bridge and assumption. [reference.csv](results/reference.csv) keeps the common reference kinetics. [fitted.csv](results/fitted.csv) gives predicted contrasts and standardized residuals. [early.csv](results/early.csv) imposes o ≤ 2 months, ensuring at least 87.5% of asymptotic relief by six model months.

[IN-SILICO SIMULATION] Under the rate link and diagonal weights, the bridge 1 best fit scores 1.69 at **both upper grid edges** for onset (12 months) and r₀ (8%). That fit does not support a specifically fast wake-up. Restricting onset gives 2.99 versus 3.32 for bridge 2. Changing to the cumulative marker makes the best scores 1.81 and 1.93. At ρ = 0.85 that ordering reverses slightly, 8.75 versus 8.72. The preferred stalled composition share for bridge 1 changes from 77% to 3% when switching marker links at ρ = 0. These are fitted scenarios, not patient estimates.

[IN-SILICO SIMULATION] [Validation](results/validation.csv) holds out each nominal month across all three outcomes, searches the grid anew and re-estimates all scales without that visit. The cap uses the last training visit even when the last month is omitted. Each observation is predicted once per bridge and link. Errors use working marginal SEs. [Omitted predictions](results/held_out.csv) preserve the selected parameters. Temporal holdout reuses people and is weaker than an independent cohort. The trial curves informed the exploratory design.

[IN-SILICO SIMULATION] [sensitivity.csv](results/sensitivity.csv) varies recovery or terminal duration, the tracer proxy and growth while keeping other reference parameters. For bridge 1 the month-18 structural proxy spans 1.42–1.86 pp. For bridge 2 the silent intermediate can account for up to 34.7% of the activity gap in these checks despite zero recovery. [shape_controls.csv](results/shape_controls.csv) rescales each contribution separately to 0.451 to isolate its shape. [marker_checks.csv](results/marker_checks.csv) tests transferring the reference input, injury rate or retained-stock advantage to each fluid marker with only its final contrast as calibration. The input predicts a week-27 plasma p-tau181 gap of 0.732 versus 0.448 observed, and GFAP 79.3 versus approximately 56 pg/mL. Treating every marker as the same instantaneous input is questionable.

[INFERRED BOUND] [bend.csv](results/bend.csv) uses 13[(G₅₃−G₃₉)/14 − (G₇₉−G₅₃)/26] and the corresponding linear-contrast SE under the stated correlation structure. [tau_arrest.csv](results/tau_arrest.csv) integrates 1 − exp(−gt) against the piecewise-linear placebo CDR-SB change, starting at zero. This supposes all deterioration follows accumulated tau, complete immediate growth arrest, unchanged toxicity from prior aggregates and no turnover. The central 0.14/year input comes from [Meisl et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC8555892/). That calculation is separate from the common background h(t) in the bridges.

## Cross-cohort comparisons

[OBSERVED HUMAN TRIAL] [stage_trial.csv](data/stage_trial.csv) uses PMDA Table 51. [tau_strata.csv](data/tau_strata.csv) reuses the prior verified extraction from [Charil et al., PDF p. 15](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/ADPD-2024/Charil_ADPD2024_Presentation---3Mar2024_-final-secured.pdf?hash=f292ee1e-e4df-4038-94f4-8a0792453f0f#page=15). The printed point estimates have approximate half-widths 0.486 and 0.689 read from the plotted bars. The low and pooled higher groups contained 141 and 201 participants. They were exploratory subgroups of a symptomatic trial.

[INFERRED BOUND] [Stage contrasts](results/stage_contrasts.csv) combine independent working SEs for separate strata. For the PET comparisons the approximate SEs are the half-widths divided by 1.96. For the clinical subgroups the arm SEs are combined in quadrature. These are approximate interaction diagnostics. [Stage transfer](results/stage_transfer.csv) compares constant absolute versus constant fractional benefit transported from MCI to mild dementia.

[IN-SILICO SIMULATION] [stages.csv](results/stages.csv) changes initial N₀, the autonomous hazard multiplier and the susceptible multiplier on j and r₀. In that order the inputs are (1, 0.2, 0.35), (1, 1, 1), (1, 7, 1), (0.55, 7, 0.4) and (0.55, 1, 1). The reference CDR-SB gain remains fixed. No biomarker cutoff was converted to neuropathological stage. The fraction averted uses simulated active decline, not total clinical decline.

[INFERRED BOUND] For a starting dementia-to-resilient density ratio B and endpoint ratio Z = 3.4/5.6 from [Taddei et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC10562992/), the required difference in constant log loss is ln(B/Z)/years. If the resilient-to-dementia internalization index ratio v equals the ratio of relevant effective hazards, Z = B exp[−years × j(1−v)]. [resilience.csv](results/resilience.csv) varies B and duration, using microglial and astrocytic indices separately. This treats j as the long-term hazard of commitment to loss. Data do not equate instantaneous cargo with commitment or match visual cortex to hippocampal PET. Equal initial stocks, constant risks and no replacement are hypotheses. The analysis tests consequences of transporting rates across samples, not trajectories of the autopsied individuals.

[IN-SILICO SIMULATION] The separate [glial perturbation](results/glial_control.csv) reduces c by 80% in the glial bridges while holding stall initiation fixed and applying no amyloid relief. The week-79 active-stock gains are 2.33 pp for bridge 1 and numerically zero for bridges 2 and 3. Bridge 2 retains a slightly larger terminal queue. This distinguishes an intervention on removal from one that prevents commitment. The intervention is a model control.

## Forecasts and numerics

[IN-SILICO SIMULATION] [withdrawal.py](withdrawal.py) generates weekly outputs plus exact scheduled days through 730 days after stopping. [PREDICTIONS.md](PREDICTIONS.md) defines the marker indices, survival bound and sensitivity tests. `reference` and `grid_rate` denote fixed cases and grid optima under the rate link. Only the forecast displays use the final-contrast normalization. No endpoint normalization enters held-out fitting. `composition_gap_pp` equals 100 Nₜ(xₚ−xₜ). The sTREM2 proxy uses a first-order daily recurrence with midpoint averaging of successive daily inputs.

[IN-SILICO SIMULATION] For [ranges](results/ranges.csv), keep grid rows whose absolute standardized residuals are all ≤1.96 under the original fitted scales. This is a descriptive screen without simultaneous coverage. Under each marker link 466/693 bridge 1, 55/99 bridge 2 and 466/693 bridge 3 cases qualify. Report min and max retention, unscaled structural percentage points and neurogranin under the fitted gain. [persistence.csv](results/persistence.csv) uses the rate-link screen for the scatter plot. A fitted gain cancels out of retention. Counts are sensitive to the grid and carry no model probabilities.

[IN-SILICO SIMULATION] [gap_check.csv](results/gap_check.csv) transfers retention q to the independent [Study 201 figure contrasts](data/gap.csv) and uses a working variance V₁ + q²V₀ − 2ρq√(V₀V₁), where each V sums two squared arm SEs. The diagnostic z is observed minus transported value divided by that SE. It ignores model and selection uncertainty. The extension visit is only approximated by 730 days. [discriminator.csv](results/discriminator.csv) varies structural calibration by ±25% and adds assumed residual uncertainty, without inferring precision from a different PET protocol.

[IN-SILICO SIMULATION] Each numerical interval uses the exact two-state matrix exponential on (A,R) with midpoint rates and L by conservation. The eigenvalue difference is √[(a−c)²+b(b+2a+2c)]. The slower decay uses the determinant divided by the faster decay, with a continuous repeated-root limit. Visits and the stop are interval boundaries. The chronic maximum interval is three hours. The acute calculation uses constant-rate exact transitions at minute resolution. The automated comparison with one-hour steps checks reference and extreme fitted curves through day 1283 for changes below 0.0003 CDR-SB, 0.08 pg/mL in the rate-linked marker and 0.00001 pp in the structural proxy. Numerical agreement does not reduce biological uncertainty.

[Source generation](analysis.py) · [Plotting](figures.py) · [Vector evidence](figures/evidence.svg) · [Vector fits](figures/trial.svg) · [Vector forecasts](figures/withdrawal.svg)

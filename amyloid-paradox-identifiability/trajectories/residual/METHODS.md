# Reproducing the residual activity experiments

[Findings](README.md) · [Offline lab](lab.html) · [Previous equations and data sources](../dual/METHODS.md)

## Run

From `amyloid-paradox-identifiability/trajectories/residual`, with the neighboring studies in place, run

```sh
uv run --no-project --python 3.12 --with numpy==2.5.5 --with scipy==1.18.1 sh run.sh
```

With those packages installed, `sh run.sh` works offline. The script regenerates numerical outputs, builds the standalone page and runs eight regression tests. [bridge.py](bridge.py) loads the existing [kinetic equations](../dual/model.py), [clinical screen](../dual/screen.py), [shared design indices](../dual/results/examples.json) and prior input tables. [challenges.py](challenges.py) also uses the [prior design matrix](../dual/results/screen.csv). Rebuild those with the [earlier script](../dual/run.sh) if needed. No individual records, credentials or external data services are used.

Optional verification with Pillow, Poppler and curl checks source PDFs. The interface check uses Playwright and local Chrome. Source PDFs and screenshots stay in the ignored parent cache.

```sh
python verify_sources.py
python smoke.py
```

## Assay data and model assumptions

[assays.csv](assays.csv) contains the means from [PMDA, p. 16](https://www.pmda.go.jp/files/000267068.pdf#page=16) and approximate bar heights from [Singh et al., p. 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC11047064/). The latter compare vehicle, amyloid with fibrinogen, and the same challenge with lecanemab. Each control is normalized to 100. Panels J and K used four experiments, O and P three. [verify_sources.py](verify_sources.py) pins SHA-256 digests, checks the LTP numbers in the text, and checks image locations against the colored bars. Figure readings retain extra decimal places for reproducibility only. The digitization has finite resolution and cannot recover raw data or replicate-level variance. We never pool assays or equate measured protein amounts with functional LTP.

For control response c, challenge response y and antibody-exposed response a, calculate d = (c−a)/(c−y). The calculation in [residual.py](residual.py) assumes d = [1−b(1−ρ)]^h. For any b in [1−d^(1/h), 1] there is an exact solution ρ = 1−[1−d^(1/h)]/b. This construction identifies a continuum of explanations. The low and high readings share ρ and have separate b. Capture weights activity before binding, so a concentration measurement alone may fail to specify b. No direct antibody toxicity, released products, irreversible prior injury or changes in free activity are included. A separate association between antibody exposure and clearance would add unknowns.

An extra calculation uses the reported tenfold exposure difference and a hypothetical saturating occupancy curve under h=1. For fixed Hill exponent k, the high-to-low odds ratio of capture is z = 10^k. With r = (1−d_high)/(1−d_low), solve b_high = (z−r)/(z−1) and ρ = 1−(1−d_high)/b_high. Setting k to 0.5, 1 or 2 gives residual activities of 11.0%, 30.2% or 34.2%. With only two observations, choosing a slope supplies the missing information. This interpolation gives no validated estimate of affinity, occupancy or complex toxicity. The biological simulations never use this interpolation as a prior.

## Clinical screen at fixed activity

Notation follows the [prior methods](../dual/METHODS.md). F is free soluble material, C is antibody-bound material, U is the untreated reference and P is the removable plaque difference. S, R, L and D are reductions relative to the untreated comparator. I_S and I_T represent integrated S and average regional tau difference divided by 18 months. The simplified downstream equations with unit link strength are

```text
H = U − F − ρC                       T = (L+D)/2
S′ = k_s (H + feedback × T − S)
R′ = k_r [(1−w) S + w P − R]
L′ = (R + g L) / 18
D′ = k_d (L−D) + g D / 18
A = a S + b I_S + c I_T
B = a S + b R   + c I_T
```

A and B have separately estimated nonnegative coefficients. Here b in the clinical readouts is a regression coefficient unrelated to assay capture. The kinetic settings are paired. At any one setting, upstream measurements alone have identical predictions under A and B. The fitted clinical coefficients for I_T in A and S in B were zero for all 14 original shared settings. The weights can differ when the screen is rerun.

The first check reproduces the earlier search exactly at its 4,096 original ρ values, including the same 14 shared indices. We then take the same kinetic settings at fixed ρ from 0 to 1 in increments of 0.05, plus the 0.346067 sensitivity point. For fixed rates, ρ does not affect the amounts F, C or P. The equations for the remaining states are linear with an input affine in ρ. Interpolating the trajectories at ρ=0 and 1 is exact up to numerical precision. We check against direct integration at 0.3. We recalibrate the source multiplier using soluble totals and refit the clinical weights by nonnegative least squares for each independent design and activity level. The source multiplier is invariant to ρ.

The original screen requires soluble RMSE ≤0.05 baseline units, positive H at 12 and 18 months and positive S, R and T at month 18. Omitted clinical visit RMSE must be ≤0.05 CDR-SB points and delayed-start gap RMSE ≤0.10. The five biomarker timing errors use normalized contrasts relative to month 18 and pooled root mean squared error ≤0.20. Both-arm RMSE through month 36 must be ≤0.06 and subsequent early-start RMSE ≤0.25 using the original background with a slope change at 18. The relaxed screen changes only the omitted-visit, delayed-start and timing cutoffs to 0.07, 0.15 and 0.25. We never treat a failure to find an acceptable design as a confidence limit. The earlier quadratic background sensitivity is described in the [original results](../dual/README.md).

[screen.csv](results/screen.csv) reports counts, [passing.json](results/passing.json) stores the design IDs at each level, and [joint.py](joint.py) transfers every passing design at its tested activity into the phase 2 pause scenario with 90% plaque retention. At ρ=0, A has smaller shape error in 64 of 68 paired settings. At ρ=0.30 it does so in 10 of 11. On the original scale B has smaller error in 67 of 68 and 10 of 11, respectively. See [joint.json](results/joint.json).

## Isolated changes in activity

[dynamics.py](dynamics.py) integrates the original states with fourth-order Runge–Kutta, using months as the time unit. Exposure switches and changes in activity occur on step boundaries. Treatment is continuous for the residual-activity experiment. We use 1/16 month steps and compare to 1/32 in the tests. The clinical screen and pause simulation use 1/8 month steps, with pause predictions checked at 1/16.

For each of 14 previous shared settings, let X denote the protection in S, R, L or D. Define loss(t) = X(t,0) − X(t,ρ). We compute the first interpolated time to 10% or 50% of loss(18) under sustained activity. This is a relative time to a specified fraction of the endpoint. The curves can peak before month 18. A second experiment changes ρ only in [6,7) months, then tracks the peak until month 30. Report time relative to month 6. The ODE contains no explicit transport delay. We use medians of individual crossing or peak times, which can differ from the crossing or peak of the plotted median curves.

For the wider sensitivity, 891 settings pass the original soluble and protective-direction conditions before clinical and downstream marker screening. They still use the calibrated amyloid PET curve. At 1/8 month resolution, 124 local and 195 connected pulse responses reached their observed maximum at the window boundary. Their peaks may occur later. The wider timing summaries should be read with this truncation in mind. The 14 selected settings had no boundary peaks.

[coupling.py](coupling.py) repeats the 0 vs 10% contrast in the original model and after each separate change. Removing synaptic drive sets the S input in R′ to zero while preserving wP. Removing feedback sets the T term in S′ to zero. Altering the regional transfer rate changes k_d by a factor of two. Each percentage loss uses X(18,0) from that same scenario as denominator. Zero response has no defined half-response time. Clinical weights are frozen across perturbations. [amplitude.json](results/amplitude.json) records the zero and full activity clinical trajectories. Model weights are refit only in the separate fixed-activity screen.

## Clinical transfer and uncertainty

The external check uses the [Study 201 publication](https://doi.org/10.1186/s13195-022-01124-2). [phase2.csv](phase2.csv) contains readings from Figure 9A, p. 15. Coordinates in [verify_sources.py](verify_sources.py) are relative to the 500 dpi crop with origin (925,625). Read the center of the two error-bar caps with approximately 201 pixels per CDR-SB point and zero near y=935. Estimate the arm SE from half their separation. Verify the resulting rounded scores and caps against the plotted points. Group counts are from the labels. The figure concerns participants in the open-label extension excluding those who progressed beyond early disease. Its caption describes adjusted change while the axis says observed mean change. We use these only as figure-derived contrasts. Changing samples, selection, rounded values and correlated measurements limit the comparison.

We assume early treatment from month 0 to 18, a pause of G months, and treatment for both groups after month 18+G. The prior placebo group starts at restart. The 90-day follow-up is placed at month 21. The other visits are at restart and 6, 12 and 18 months later. Existing histories are preserved across the switches. No clinical coefficients are refit on phase 2 scores. G ranges over 9, 18, 24, 36 and 59 months. Applying the same observed group means to alternative durations is a sensitivity test. Individual visit histories are unavailable.

Off treatment, the plaque difference decays with half-time h, so the retained fraction is 2^(−G/h). We vary h over 6, 18, 36, 72, 158 and 923 months. The last two approximate 90% and 98.2% retention over 24 months. These are scenario encodings. Figure 7B shows mean changes of +7.1 and −82.5 Centiloids at core end, and +11.6 and −76.4 at restart. Thus 88.0/89.6 ≈ 98.2% of the *between-arm contrast* remains. Only 10 people per group are shown at restart. This ratio cannot establish a biological 923-month half-time. In Figure 7D the standardized p-tau181 contrasts were 0.03−(−0.52) at core end and 0.20−(−0.40) at restart. These contrasts concern partially different sets of people.

Let p be the six predicted CDR-SB advantages and y the six figure estimates. Each comparison scores a setting before taking the median across settings.

- Original scale uses p. Matched starting gap uses p × y₀/p₀. Both score only the five later visits.
- Change scores compare p−p₀ with y−y₀ at the five later visits. A constant forecast is y₀ throughout.
- An exploratory alternative fits one scale by least squares over all six visits. This metric uses future observations. A separate Figure 7E check uses approximate gaps 0.84, 0.83 and 0.66 for the first three visits and anchors at 0.84. We keep it separate because the figure populations differ.
- For each visit we approximate the SE of the difference by the square root of the sum of squared arm SEs. We generate 20,000 Gaussian perturbations per scenario with seed 2026611 and visit-index correlation r^|i−j|, using r = 0, 0.5 or 0.85. Each draw reuses its own perturbed starting gap. Compare the median paired-model RMSEs. This descriptive exercise omits model uncertainty, selection and unknown covariance. It estimates neither model probabilities nor significance.
- [challenges.json](results/challenges.json) includes a diagnostic for a hypothetical single observation with known means and Gaussian noise. With equal prior weights the nearest-mean classification accuracy is Φ(|A−B|/(2 SE)). This optimistic diagnostic ignores uncertainty in the means, starting gap and schedule. It is not a power calculation.

[phase2.json](results/phase2.json) stores the full comparisons and uncertainty sensitivity. [gap_tests.csv](results/gap_tests.csv) stores matched-gap predictions and errors for each setting and scenario. In all three-way summaries of designs, numbers are minimum, median and maximum unless a percentile label explicitly specifies otherwise.

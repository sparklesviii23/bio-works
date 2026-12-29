# Methods and audit trail

[Main findings](README.md) · [Interactive lab](lab.html) · [Parent biological model](../dual/METHODS.md) · [Earlier residual activity sweep](../residual/METHODS.md)

## Reproduction

Run in `amyloid-paradox-identifiability/trajectories/synaptic`. The offline build uses [human.json](results/human.json) and the existing neighboring directories. It runs the paired simulations, recovery refits, forward simulations, HTML build and nine numerical tests.

```sh
uv run --no-project --python 3.12 --with numpy==2.5.5 --with scipy==1.18.1 sh run.sh
```

To also reproduce the published-figure and workbook calculations, run the following command. This requires curl, PyMuPDF and openpyxl. The verified source documents are cached under the ignored parent directory `private`. With all packages installed, `sh run.sh --sources` works directly. The optional browser test uses Playwright and local Chrome.

```sh
uv run --no-project --python 3.12 --with numpy==2.5.5 --with scipy==1.18.1 --with pymupdf==2.3 --with openpyxl==3.1.5 sh run.sh --sources
uv run --no-project --python 3.12 --with numpy==2.5.5 --with playwright python smoke.py
```

## Published human results

[human.py](human.py) pins SHA-256 digests for the published [Oh et al. article PDF](https://pmc-oa-opendata.s3.amazonaws.com/PMC12092275.1/PMC12092275.1.pdf) and [supplementary workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC12092275.1/41591_2025_3565_MOESM3_ESM.xlsx). The [publication](https://doi.org/10.1038/s41591-025-03565-2) is by Oh and colleagues, Nature Medicine 31, 1592–1603 (2025), under [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/). The additional analyses and visualizations here present our own aggregate statistics. No source figure, subject identifiers or linked row-level data are distributed.

### Extraction checks

Figure 4 on PDF page 6 shows the same tau scale along different axes. In PDF points, with the origin at the top left, we read the centers of circular markers of diameter 3.4–3.6. Category comes from the fill color. Blue, gray and red correspond to the bottom quarter, middle half and top quarter in the source legend. These categories precede the amyloid-positive subset selection. Approximate tick transforms are

```text
Panel b   amyloid CL   = (x−211.042)/0.27999
          log10(tau)   = (115.088−y)/122.18
Panel c   log10(tau)   = (x−406.950)/79.772
          log10(ADAS)  = (118.626−y)/27.0575
```

We recovered 119 visible panel b symbols against a reported analysis size of 120. We made no attempt to fill in a missing point. In panel c, we recovered all 70 plotted observations in the amyloid-positive subset. Each panel c symbol had exactly one same-color panel b candidate within 0.00001 on the shared log10 tau coordinate, with 70 distinct matches. The largest discrepancy was 0.00000630. The nearest alternative was 0.0000298 away. The smallest matched amyloid value was 22.63 CL and the largest unmatched value was 21.04 CL. These are geometric consistency checks on the two panels. Only the original data holders can verify row correspondence. The main Figure 4 identifies ADNI. The Extended Data Figure 4a caption uses a different cohort label. We use only main Figure 4b–c for the reconstruction and avoid treating the extended caption as independent evidence.

### Matching, estimation and limitations

Pair the top ratio group with the other groups, or in a sensitivity analysis with the lowest group alone. Limit absolute differences in amyloid CL and tau SUVR simultaneously. Maximize the number of disjoint pairs, then minimize the sum of squared differences scaled by each limit using rectangular linear assignment. The invalid-edge cost exceeds any sum of valid distances. Cognitive score is excluded from selection. The primary comparison uses 10 CL and 0.05 SUVR. Halving and doubling both limits tests overlap. All thresholds are exploratory, without clinical or test–retest calibration.

We report high minus comparison ADAS-13 score. Conditional intervals use the paired t formula and exploratory sign tests exclude ties. They omit uncertainty from selection, digitization, multiple checks and possible hidden differences. The extremal matching sensitivity holds maximum cardinality fixed and separately minimizes and maximizes total score difference or number of positive pairs. These extrema give bounds within the eligible graph. They are never used to choose the reported pairing.

In 2,000 perturbations per setting we added independent uniform errors to each plotted amyloid, tau and cognitive value, rematching every time. Half widths in CL, SUVR and ADAS points were (0.05, 0.0001, 0.02), (2, 0.02, 0.10) and (5, 0.03, 0.10). The middle simulation gave a 5th–95th percentile range of about 7.9–13.3 points for the paired mean. These assumptions illustrate sensitivity. They do not measure clinical instrument performance.

The regression uses an intercept, amyloid CL and tau SUVR, then adds a high-group indicator. We compute HC3 standard errors and approximate two-sided t intervals. Alternatives include squared terms and interaction, log tau, log outcome, and restriction to the upper tau limit seen in the comparison group. Leave-one-out residuals equal the ordinary residual divided by one minus leverage. R² uses the sum of squared deviations from the overall mean. An independent explicit refit test checks this calculation. No tau bounds are estimated from cognition. The indicator, missing baseline covariates and plotted data differ from the authors’ continuous-marker analysis. This is a secondary conditional comparison. Using future imaging in a baseline prediction model would leak information.

For the longitudinal check we read ST6 and ST7, pooling log hazards using inverse sampling variance and normal 95% intervals. Each recomputed hazard ratio is verified against the workbook. Cohort heterogeneity is summarized by max(0, 1−(k−1)/Q) for k studies with Cochran's Q. ST6 models stage progression from mild cognitive impairment or mild dementia. ST7 models dementia onset among initially unimpaired people. They are separate outcomes. No individual survival curve is imputed. The BIOCARD and UCSD results in the report are published estimates only.

## Paired simulation

[contrast.py](contrast.py) loads the earlier [14 shared kinetic settings](../dual/results/examples.json) through [bridge.py](../residual/bridge.py). We reconstitute the original nonnegative clinical coefficients using only the six prior [CLARITY AD contrasts](../mechanisms/visits.csv). The settings were screened using additional longitudinal and biomarker outcomes. No weights are fitted to the human ADAS-13 data here. CDR-SB and ADAS-13 are different scales. We assume a linear model calibrated to between-arm differences can be used to explore an imposed synaptic difference. This transfer is speculative.

All states denote differences in the direction of extra impairment. Free and bound amyloid and plaque histories cancel. S is an imposed difference in realized dysfunction. This overrides its normal input equation, including feedback into S, so no unmodeled amyloid change is required. All other states start at zero. In months, with positive rate constants k = log(2)/half-time, the unconstrained differences follow

```text
R′  = k_r [(1−w)S − R]
L′  = (R + gL)/18
D′  = k_d(L−D) + gD/18
IS′ = S/18                    IT′ = (L+D)/36

A(t) = a [S(t)−S(0)] + b IS(t) + c IT(t)
B(t) = d [S(t)−S(0)] + e R(t)  + f IT(t)
```

R is an unobserved mixed response, L and D are local and connected-region tau differences and w is the plaque input weight. In the first controlled alternative we set L=D=0 at all times and retain R. In the stricter alternative R=L=D=0. These are interventions on equations. Statistical conditioning on measured tau is generally different. Both controls assume that compensating changes can be imposed even when the ordinary dynamics would move the downstream states.

The persistent case uses S=0.20 from time zero. We subtract the instantaneous baseline score difference when calculating worsening. A temporary episode uses S=0.20 sin²(π(t−start)/12) during 12 months and zero elsewhere, with start at 0 or 6. The integral divided by 18 is 0.0667 for either completed episode. At recovery, if R and the tau integral also agree, B is exactly zero and A is b times 0.0667. The largest tolerable hidden difference in IT before the ranges can touch is small. If the absolute R gap could be 0.01 at month 18, a sufficient limit for the absolute IT difference is about 0.00614 in model units. This bound uses min over B fits of (smallest A prediction − e × 0.01)/f for the original weights with c=0. It has no established PET equivalent.

The simulation uses fourth-order Runge–Kutta at 1/16 month with a 1/32 check. All curves are linear in imposed amplitude. The lab rescales the precomputed trajectories accordingly. Spread denotes minimum, median and maximum across the 14 settings. The wider sensitivity reuses all common settings at each residual activity value in the [previous screen](../residual/results/passing.json). Overlap across settings and activity values prevents treating frequencies as independent evidence.

### Endpoints and persistence

For each kinetic setting, use smooth three-month sin² pulses with signed amplitudes bounded by 0.20 over 18 or 36 months. Linearity gives a response matrix for the final R, L and D. A linear program maximizes total signed synaptic burden while constraining those three final differences to vanish. S is already zero at each pulse boundary. An independent direct integration of the resulting series verifies endpoint agreement. The construction permits relative recovery and sign changes between visits. It is an existence example, with no prevalence claim.

[persistence.py](persistence.py) replaces IS in A by an exponentially discounted integral with half-life h. We evaluate it by Simpson integration at the original visits and refit the three nonnegative clinical weights. We carry forward the earlier soluble and biomarker checks, leaving 44 of 4,096 settings. For each half-life we repeat the omitted-visit, delayed-start, two-arm and later-score screening from the [prior methods](../dual/METHODS.md). B is unchanged. With no discounting we recover the same 14 shared indices. The accepted pairs vary with h.

| Assumed half-life, months | A passing | Paired with B | Median A after recovery | Median B after recovery |
|---|---:|---:|---:|---:|
| 1 | 9 | 8 | 0.00020 | 0.00004 |
| 3 | 4 | 3 | 0.01026 | 0.000002 |
| 6, 12, 24 or 36 | 0 each | 0 | — | — |
| 60 | 3 | 2 | 0.04591 | 0.00121 |
| 120 | 17 | 13 | 0.03364 | 0.00004 |
| Permanent | 18 | 14 | 0.03403 | 0.000018 |

The last two columns use identical tau histories and the episode over months 0–12, scored at month 18. At one month, A assigns median 0.183 points of the original month-18 trial benefit to accumulated tau protection. Under permanent injury it assigns zero in these paired fits. That reallocation makes A and B harder to distinguish. Search tolerances and limited sampled rates can explain the gaps in accepted half-lives. No biological recovery rate follows from these counts.

## Forward prediction sensitivity

[forecast.py](forecast.py) simulates 500 training sets of 520 observations per scenario with shared draws across models. Independent standard normals H, U, V, E and ε represent measured baseline risk, hidden risk, residual variation, assay noise and outcome noise. In a stratum with comparable free amyloid and starting tau, define

```text
Z = 0.4H + 0.5U + √0.59 V
M = √r Z + √(1−r) E
Y = 0.30H + c Z + λ U + σ ε
```

Z is a standardized persistent synaptic difference, M is a hypothetical baseline marker and Y is future 18-month worsening. The coefficient c is the paired model prediction for a persistent 0.20-unit difference. The reference uses r=0.70, λ=0 and σ=1 CDR-SB point. We separately test r=0.25, r=1, λ=0.20 and σ=0.50. These choices were made for illustration. No human assay reliability or disease distribution is implied.

We compare ordinary least squares using H alone against H plus M with intercepts. For each training fit the expected squared error on new observations follows exactly by summing the squared coefficients of the independent factors in the prediction residual plus squared intercept. We also compute the population incremental R² from residual covariance √r (0.84c + 0.5λ), marker residual variance 1−0.16r and total outcome variance. This makes the common-cause ambiguity explicit. With c=0 and λ positive, the marker still predicts Y beyond H. No future measurements enter these forecasts. All simulations are illustrative and need empirical validation.

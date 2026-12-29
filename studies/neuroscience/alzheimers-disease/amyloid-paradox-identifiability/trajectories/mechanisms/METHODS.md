# How to reproduce the timing experiments

[Findings](README.md) · [Interactive comparison](compare.html) · [Model scores](results/scores.csv)

## Run locally

From the repository’s `amyloid-paradox-identifiability/trajectories/mechanisms` folder, run the following with [uv](https://docs.astral.sh/uv/). The core analysis requires Python 3.12 and NumPy. It reads only the local summaries, produces the files in [results](results), builds the single-file HTML and runs the numerical tests.

```sh
uv run --no-project --python 3.12 --with numpy==2.5.5 sh run.sh
```

With a prepared environment, `sh run.sh` suffices. The build reuses the parent study’s CSS. The completed HTML can be opened locally without Python, a server or a network connection. Its source and download links require the companion files or a connection. Two optional checks use additional packages.

```sh
# Needs curl, pdftotext and pdftoppm. Fetches published sources if absent.
uv run --no-project --python 3.12 --with numpy==2.5.5 --with pillow python source_check.py
# Needs installed Google Chrome and writes local screenshots to ../private.
uv run --no-project --python 3.12 --with playwright python smoke.py
```

The document verifier pins the source files by SHA-256. A changed public PDF, image, layout or rendering can require manual review. No patient records, account credentials or restricted data enter this analysis. The earlier Lean certificate in the parent folder concerns earlier rounded inputs. The simulations here are numerical experiments.

## Evidence and transformations

- [CLARITY AD publication](https://pubmed.ncbi.nlm.nih.gov/36449413/) and [FDA clinical review, Table 6, PDF pp. 144–145](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144). In [visits.csv](visits.csv), p and t are adjusted changes on placebo and treatment. Reverse the sign of treatment minus placebo, reverse the interval limits and retain the reported differences. The main FAS+ analysis has 875 and 859 participants at baseline. The alternate FDA FAS includes 833 per arm. n_p and n_t are FAS+ visit counts. The verifier parses the original rows for both populations. A week-13 marginal comparison with zero is a different question from the timing contrast.
- [PMDA review, PDF pp. 73–76](https://www.pmda.go.jp/files/000267068.pdf#page=73). [markers.csv](markers.csv) transcribes selected adjusted placebo minus lecanemab contrasts with the printed visit times, units and table IDs. The source verifier checks presence of each signed value and month on its table page. Regional order and marker assignments are manual. Table 54 labels the first tau PET follow-up month **13**. No earlier regional scans were inferred as observations.
- [Sponsor presentation hosted by FDA, CO-21–23](https://www.fda.gov/media/169338/download#page=21). Amyloid PET separation is 0, approximately 21.2, 36.214, 52.014 and 59.118 Centiloids at months 0, 3, 6, 12 and 18. Only month 3 comes from the figure. The other follow-ups use PMDA Table 52. Ignore the later PET point outside the core and interpolate linearly. ADAS-Cog14 gaps are approximately 0.396, 0.641, 1.126, 1.356, 1.597, 1.442. ADCS MCI-ADL gaps at months 6, 12, 18 are 0.81, 1.55, 2.016. Use magnitude in the direction favoring treatment, with the terminal clinical values from [FDA Tables 8–10 and surrounding results](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=149). Check colored versus black marker centers at 144 dpi using scales 637/70 and 637/6 pixels per unit. The displayed decimals preserve calculations. Digitization is approximate.
- [Published extension](https://pmc.ncbi.nlm.nih.gov/articles/PMC12682705/) and [AAN Figure 3](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/AAN-2025/van-Dyck-et-al_Clarity-AD-36M-OLE---AAN-Poster---02APRIL25.pdf?hash=460cecf5-bdf4-4058-9905-d1a6d574e379). At months 24, 30 and 36 use ≈1.85, 2.46, 3.09 for early start and ≈2.20, 2.85, 3.47 for delayed start. The verifier checks the two green traces at 117 pixels per unit in the defined crop. At month 36, 569 early and 549 delayed participants contributed. No extension interval is reconstructed from plotted arm error bars.
- [CTAD 2026 sponsor release, Figure 1](https://media-us.eisai.com/2026-11-16-New-Five-Year-Lecanemab-Data-from-Clarity-AD-Study-Long-Term-Extension-Presented-at-CTAD-2026). Check early-start changes ≈3.53, 4.14, 4.78 and 5.39 at months 42, 48, 54 and 60 using the cyan error-bar midpoints at 455/8 pixels per point. Participants observed at these visits number 528, 487, 414 and 351. This data cut differs from the earlier poster even at common visits. Do not treat the ADNI or BioFINDER comparison as a continuation of randomized placebo.

## Estimation

The normalized clock x is printed week divided by 79 in the randomized period, and nominal month divided by 18 thereafter. Alternative clocks use nominal months throughout or (week − 1)/78. The horizontal axis labels the nominal visits. Let P(x) be the piecewise-linear PET contrast normalized to its month-18 value, and I the integral from zero. Use a constant P after x=1 for scenarios with longer exposure. This is a modeling assumption. Initial arm differences in clinical change and in change from baseline on biomarkers are zero.

For every family in [models.py](models.py), normalize candidate f to f(1)=1 unless null. Minimize the six-visit equal-weight sum of squared residuals. For each fixed shape use the closed-form scale a = max(0, fᵀWy / fᵀWf), with zero for a zero denominator. Select the least-error grid row. W is identity except in generalized least-squares sensitivity runs. The lab’s anchored view rescales that shape to 0.451. Fitted scores and extension comparisons use the free scale. An anchored ceiling and a prediction from a fitted model need not agree.

| Key in output | Unnormalized response or assumption |
|---|---|
| null, level | Zero or a constant from the first post-baseline assessment |
| cascade, amplify | x² or exp(rx) − 1 − rx with r = 1.5λ and λ from 0.05 to 1 per year |
| pet0, pet1, pet2 | P, IP or I²P using exact piecewise-polynomial integration |
| pet_hill, pet_rate_hill | H(P) or I H(P) with H(u)=uⁿ/(uⁿ+cⁿ), n in {1,2,3,4,6,8}, c in {0.05,0.1,0.25,0.5,0.75,1,1.5,2}. Integrate by 40-node Gauss–Legendre quadrature per interval. H acts on a **group contrast**. It is an empirical transform with no estimated patient threshold. |
| rate, lag, stage | x, max(x−delay,0) or min(x,cutoff). Delays 1–6 months and cutoffs 3–15 months on the declared grids. No extension for the stage cutoff without a disease-stage transfer rule. |
| fast, pulse, turnover | x − R/k with R=1−exp(−kx). This is the integral of a rate advantage R. It follows from suppressing an injury driver, integrating a decaying input into a lasting tau difference or a downstream state relaxing toward a constant target. |
| reversible, waning, acute | R. A reversible level change or integral of a waning rate advantage. Acute restricts the half-time to at most 3 months. k=18 log(2)/h with h in months. |
| filter | Two first-order relaxing states in series, with equal-half-time limit 1−(1+kx)exp(−kx). |
| two, two_rate, memory | Weighted endpoint-normalized pairs of R and I²P, x−R/k and I²P, or R and x. Shares run from 5% to 95% by 5%. The best fit can hit an edge. |
| state_rate | Weighted sum of P and x, from 0% to 100% in 5% increments. |
| aria, missing, missing_t | Event-related offset or stylized missing-outcome shifts, as detailed below. |

The unrestricted half-time grid is 0.25, 0.5, 1, 2, 3, 4, 6, 9, 12, 18, 24 and 36 months. [A wider profile](results/half_time.json) gives similar fit errors at 24, 36, 48 and 120 months (0.0212, 0.0203, 0.0203 and 0.0213). The optimization does not establish a biological half-life. The virtual interruption extrapolates an immediate end to the driving input at month 18, followed by either constant retained benefit or exponential recovery at the onset rate. No pharmacokinetic washout or restart data were fitted.

### What each error measures

- [scores.csv](results/scores.csv) and [fits.json](results/fits.json) contain root mean squared errors. Each omitted-visit run refits both scale and shape using the remaining visits. The forward test trains at weeks 13–53 and checks weeks 65 and 79. The model inputs include the full independent variable series such as PET and absence counts even when a clinical outcome is withheld. These are conditional reconstructions using correlated visits. They are unsuitable as estimates of prospective accuracy in a new cohort.
- For paired fits, model the average of both arms as bx+cx² and add or subtract half the predicted contrast. Both scores at one visit are omitted together. The paired fit uses the printed arm means, so the implied contrast may differ from the separately rounded FDA contrast by 0.001. Secondary shape errors use each scale’s own terminal gap and exclude the terminal visit. They are dimensionless.
- After crossover, the assumed early-start advantage is a[f(x)−f(x−1)]. [Sensitivity analysis](results/portability.json) multiplies the second term by 0.8, 1 or 1.2 and also estimates the multiplier needed to match the observed extension. The latter is descriptive. No projection is made for designs lacking a defined late-start response.
- [extended.py](extended.py) and [beyond.py](beyond.py) freeze the core response and estimate the common background by least squares through month 36. Use either bx+cx² or bx+c max(x−1,0), optionally with a shared d[1−exp(−12 log(2)x)] term corresponding to a 1.5-month half-time. A slope change can capture trial conditions or selection as well as disease progression. The fitted background is unobserved after switching. The two three-term variants are shown in the lab. Only the background is refitted in the nine-visit cross-check. The four later treated levels enter the error calculation only. Implausible extrapolations are retained to expose model failure.
- Under a constant advantage ax, changing the assumed post-switch background by g(x) and adding g(x) to both treatment benefits leaves both observed curves unchanged. In particular g(x)=−a max(x−1,0) removes further benefit after the switch while preserving the original head start. This is an exact reason that an extension without an untreated group cannot tell whether a rate benefit continues.
- [markers.py](markers.py) sets the first measured marker gap at 100%, 50% or 10% of the time until first sampling, rising linearly from zero and holding to that visit. Subsequent knots are unchanged. Month 13 falls between weeks 53 and 65. Compare the resulting marker and its integral, each constrained to the clinical endpoint. No estimate here uses the missing early portion of a marker series as observed data.

### Additional competing models

[nonlinear.py](nonlinear.py) evolves a shared AM1 trajectory from a duration D before baseline under constant input, with immediate removal of fraction δ at the assigned start. Prior tau persists and amplifies at λ. Divide latent clinical change by placebo change at week 79 and map z through [(z+o)ᵖ−oᵖ]/[(1+o)ᵖ−oᵖ]. Fit one overall scale to both arms. Vary D from 0 to 8 years, δ from 0.05 to 1, λ from 0 to 0.8/year, p from 0.1 to 3 and o from 0.01 to 0.5. Omit both arm means together for validation. The unrestricted compressive solution selects D=0.25, λ=0.8, δ=0.75, p=0.4, o=0.01. Several parameters lie at grid limits. The power transformation is a sensitivity model of score compression. [Full fits](results/linked_readout.json).

[alternatives.py](alternatives.py) fits a slowing of disease time or a proportional reduction in subsequent untreated increments with a quadratic untreated trajectory. Grid fractions from 0 to 0.8 by 0.01. They select 0.30 and 0.28 with held-out gap errors of 0.025 and 0.027. Transferring the same untreated background into the extension gives two-arm errors of 0.63 and 0.67. Both describe the randomized phase well and fail at the absolute extension levels.

The repository’s bystander and protective-sink hypotheses under isolated plaque removal supply zero or negative benefit. A nonpositive plaque-only effect has its best fit at zero for these positive contrasts. An antibody can have more than one pathway. We therefore also fix the month-18 plaque-linked component at values from −0.20 to +0.20 points while refitting a separate rate advantage. A harmful −0.10 double-integrated plaque term with a compensating positive rate effect fits the randomized timing well but predicts a gap of only about 0.10 by month 36. Sign identification requires the intervention assumptions. [Signed and fractional scenarios](results/alternatives.json).

### Ascertainment, noise and scope

The event model uses excess ARIA-E incidence 0.126−0.017 and cumulative fractions 0.72, 0.92, 0.94, 0.96, 0.98, 1. The first two approximate [FDA dose timing, p. 233](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=233), and the rest interpolate an illustrative tail. Fixed offsets accounting for roughly 10%, 25% or 50% of the final clinical gap are also combined with a cascade or rate change. A 0.1125-point offset reduces the cascade's held-out error from 0.128 to 0.067. Its assumed size is unknown.

Absence equals one minus the visit count divided by that arm’s baseline analysis count. Multiply the excess absent fraction, or only the treated fraction, by a constant residual worsening beyond the assumed missing outcomes. This approximates a departure from the repeated-measures model. A missed visit need not indicate dropout. We do not recreate the original imputation or fit patient-level selection. [Checks and perturbations](results/checks.json) also vary the three intermediate PET contrasts independently by ±1 Centiloid. For the nonlinear PET model this yields held-out errors 0.018–0.028. The chosen exponent changes even with small changes to the PET inputs.

For each population use SE ≈ (upper−lower)/3.92 and V = diag(SE) R diag(SE). R is identity, AR(1) with lag-one correlations 0.30, 0.60, 0.85, equal correlation 0.50 or 0.80, or Rᵢⱼ=√[min(xᵢ,xⱼ)/max(xᵢ,xⱼ)]. None is claimed to be the original adjusted covariance. For each exponent k=1,2 compute the largest of the five standardized contrasts yᵢ−xᵢᵏ y₆. For 100,000 zero-mean Gaussian vectors with this V, simulate that maximum under the least-favorable equalities and use the plus-one tail correction. Base seed 3012026 plus scenario index. Repeat in the overlapping FDA FAS population. The simulation addresses only the within-bound visit search. The families, grids, extrapolations and additional analyses were selected after seeing the data.

For fixed pairs of candidate shapes, reuse 10,000 noise vectors per scenario with each proposed true mean normalized to the published endpoint, refit nonnegative amplitudes with generalized least squares and count wrong selections with half weight for ties. These are illustrative classification errors under the stated assumptions. They do not give probabilities that a biological hypothesis is correct. All experiments use group estimates. There are no synthetic individual treatment effects.

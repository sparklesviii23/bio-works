# Dual-pathway simulation methods

[Report](README.md) · [Interactive experiment](lab.html) · [Prior study and source extraction](../mechanisms/METHODS.md)

## Reproduction

Run in `amyloid-paradox-identifiability/trajectories/dual` with Python 3.12. All numerical inputs are local. The build reuses the parent study’s style sheet, then embeds the complete simulation in [lab.html](lab.html).

```sh
uv run --no-project --python 3.12 --with numpy==2.5.5 --with scipy==1.18.1 sh run.sh
```

With those packages installed, `sh run.sh` suffices. Optional source verification uses curl and Poppler. The browser test requires local Chrome and Playwright. Downloaded public documents and screenshots go in the parent folder’s ignored private directory.

```sh
python source_check_dual.py
python ../mechanisms/source_check.py   # also requires Pillow
python smoke.py                       # also requires Playwright
```

The Python and browser implementations use independent fourth-order Runge–Kutta code. The regression tests check mass balance, identical totals under different binding conditions, the untreated solution, switches, step halving, nonnegative least squares, omitted outcomes, extrapolation and agreement between the implementations. No simulated row represents a patient.

## Evidence ledger

- [soluble.csv](soluble.csv) contains adjusted within-arm changes in total CSF protofibrils from [Horie and colleagues, CTAD 2025, slide 8](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/CTAD-2025/Horie-et-al_Effects-of-LEC-on-PF_CTAD25-final.pdf?hash=304348d8-7554-4f86-97fb-c184adfe48ae#page=8). The verifier checks the PDF hash, percentage changes, months and p-values. Counts are transcribed from the plotted figure. The [conference abstract](https://pmc.ncbi.nlm.nih.gov/articles/PMC12725903/) reports 410 baseline samples and 253 with paired data. The [AAN analysis](https://www.neurology.org/doi/10.1212/WNL.0000000000216847) also reports no significant associations of treated-arm changes in total protofibrils with several downstream markers. Association of captured material with neurogranin in [a separate CSF study](https://pubmed.ncbi.nlm.nih.gov/39761671/) motivates the synaptic hypothesis. None of these reports identifies the toxicity of bound material.
- [visits.csv](../mechanisms/visits.csv) contains adjusted arm changes and contrasts from [FDA Table 6, pp. 144–145](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144). Use nominal month to align the biochemical and clinical schedules. A sensitivity fit samples at month 18 × printed week / 79. The overlapping FDA FAS population supplies an additional contrast check. All adjusted differences are oriented as placebo minus treated worsening.
- [markers.csv](../mechanisms/markers.csv) provides amyloid PET, neurogranin, p-tau and regional tau PET differences from [PMDA Tables 52–56, pp. 73–76](https://www.pmda.go.jp/files/000267068.pdf#page=73). The month-3 plaque difference comes from [sponsor slide CO-21](https://www.fda.gov/media/169338/download#page=21). Fit the four PET contrasts (21.2, 36.214, 52.014, 59.118 Centiloids at months 3, 6, 12, 18) by equal-weight least squares to cap × (1 − exp(−kₚt)). The estimated cap is 64.97 CL and kₚ is 0.13426/month. The fit error is 0.221 CL. The cap describes the removable *contrast*. There is no assumption of complete plaque elimination.
- [followup.csv](followup.csv) records approximate values from the [AAN 2025 poster, Figure 3](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/AAN-2025/van-Dyck-et-al_Clarity-AD-36M-OLE---AAN-Poster---02APRIL25.pdf?hash=460cecf5-bdf4-4058-9905-d1a6d574e379) and [CTAD 2026 sponsor release, Figure 1](https://media-us.eisai.com/2026-11-16-New-Five-Year-Lecanemab-Data-from-Clarity-AD-Study-Long-Term-Extension-Presented-at-CTAD-2026). These are separate data cuts. At month 36, 569 early and 549 delayed participants are represented in the poster, versus 351 early starters at month 60 in the later release. No external control is substituted for randomized placebo. The [prior methods](../mechanisms/METHODS.md) detail these extractions.

## Equations

[model.py](model.py) uses a representative soluble pool with a constant exposure indicator u under treatment and zero otherwise. Months are the time unit. The untreated trajectory U starts at 1 and grows linearly by 0.29 over 18 months, reaching 1.193 at month 12. It is held flat thereafter, with continuing drift examined as a sensitivity. Matching the two arms’ normalized baselines and translating percentage means into representative concentration trajectories are assumptions.

P is the fraction of the removable PET contrast. F and C are free and antibody-bound material relative to the untreated baseline. J is a phenomenological release term. It links plaque removal to the soluble pool without converting PET units into molecular mass. The trial does not identify this conversion. The experiment is a reduced model of relative exposure, with no dosing pharmacokinetics or explicit tissue-to-CSF transport compartment.

```text
v = kₚ u (1−P)                         P′ = v − (1−u) log(2) P / h_w
J = m v                                B = k_bind u F − k_off C
F′ = U′ + r_f (U−F) − B + (1−η) J
C′ = B − r_c C + η J
M = F+C                                H = U−F−ρ C
```

Initially F=1, C=P=0. η is the fraction of mobilized material arriving bound. ρ ranges from 0 to 1 and represents residual activity. H is the modeled reduction in harmful activity. All arms start in the same state. At a switch the entire preceding history is preserved.

For fixed kinetics the total M is affine in m. Run with m=0 and 1, form the difference vector w at months 12 and 18 and solve m=max(0,wᵀ[target−M₀]/wᵀw). Only these two treated totals calibrate m. For equal clearance r, M′=U′+r(U−M)+J, regardless of binding or partition. Under uninterrupted treatment the analytic excess is m kₚ [exp(−kₚt)−exp(−rt)]/(r−kₚ), with its continuous limit at equality. This checks integration and gives an explicit example of structural non-identification. With unequal clearance the binding dependence returns, but two aggregate measurements cannot determine all rates.

The downstream states are differences relative to untreated. S represents reduction in synaptic dysfunction, R a mixed early response, L local tau reduction, D a connected-region reduction and T their mean. The two regions are stylized. They are not a fitted brain connectome. Use kⱼ=log(2)/hⱼ for each relaxation rate.

```text
S′ = k_s (H + feedback × T − S)
R′ = k_r [(1−w) S + w P − R]
L′ = (R + g L) / 18
D′ = k_d (L−D) + g D / 18
T  = (L+D)/2
I_S′ = S/18                            I_T′ = T/18
```

All downstream states begin at zero. g describes net amplification of a *contrast* over 18 months. Negative g can represent dilution, relaxation or convergence of arms. It is not a measured tau clearance rate. The reference rates are illustrative. With feedback, a difference in tau can influence S even when the direct coefficient of I_T in the clinical readout is zero. No individual trajectory or spatial spread pattern is inferred.

The modeled advantage is either aS + bI_S + cI_T or aS + bR + cI_T. We also evaluate a constant reduction in decline rate, single-route models, other current-state readouts and forced tau contributions. All weights are nonnegative. They represent a scale conversion to CDR-SB points. Biomarker proxies are compared only by timing. They do not determine the weights or demonstrate mediation.

## Fitting and challenges

- [analysis_dual.py](analysis_dual.py) fits coefficients to the six randomized differences via nonnegative least squares. The whole-visit check omits each clinical estimate and refits the coefficients, conditional on kinetic assumptions and the full PET and soluble inputs. The forward test trains through month 12, then predicts months 15 and 18. Calendar and sensitivity population checks are in [sensitivity.json](results/sensitivity.json). Forced contributions scale each pathway by its own simulated month-18 value before fixing the share. All scores are root mean squared errors, with smaller values indicating closer agreement.
- For each start time, subtract its predicted benefit from a common background. The extension difference is benefit for early start minus benefit for initiation at month 18, using each group's own simulated history. We estimate the background separately from the clinical weights. For x=t/18 use Ax + B max(x−1,0) + C[1−exp(−12 log(2)x)] or replace max(x−1,0) with x². Fit to both groups through month 36 by least squares and extrapolate the early group to months 42–60. A simpler placebo-only linear extrapolation is also shown. No post-switch background is directly observed. A slope change can absorb trial-phase effects, selection and disease acceleration. The matched example was selected using the later errors.
- [diagnostics.py](diagnostics.py) disables individual terms in the equations with all other terms unchanged. Removing a direct plaque input preserves mobilization. Turning off binding removes both capture and the bound fraction of mobilization. The fixed-weight effects in [ablations.json](results/ablations.json) are distinct from scores obtained by allowing clinical weights to refit. [interventions.json](results/interventions.json) contains additional reference perturbations, including changing the entire mixing weight w. These scenarios test sensitivity within an assumed causal structure.
- Virtual interruption sets u=0 at month 18. Capture and plaque removal cease, complexes continue dissociating and clearing, and P decays with a stipulated half-time of 36 months. We vary this from 6 to 72 months. The hypothetical comparator is never treated. The [phase 2 gap paper](https://pubmed.ncbi.nlm.nih.gov/36544184/) concerns a different trial and selected returners, so it was not used as a quantitative target.

## Kinetic sensitivity screen

[screen.py](screen.py) draws 4,096 parameter settings with NumPy generator seed 480618. Settings are hypothetical combinations, not simulated people or posterior samples. Rates are per month except for g. Binding is a pseudo-first-order rate at assumed sustained exposure.

| Parameter | Reference | Design range |
|---|---:|---|
| Free clearance r_f | 0.5 | Log-uniform 0.15–1 |
| Complex clearance r_c | 0.5 | Equal to r_f for the first half, then log-uniform 0.1–1.2 |
| Binding, dissociation | 1.5, 0.1 | Log-uniform 0.05–4, 0.02–0.5 |
| η, ρ | 1, 0.1 | Independent uniform 0–1 |
| Half-times h_s, h_r, h_d | 0.75, 3, 9 | Log-uniform 0.25–6, 0.5–8, 2–24 months |
| Direct plaque weight w | 0.5 | Uniform 0–1 |
| Net tau growth g | 0 | Uniform −5 to 0.6 |
| Tau feedback to synapses | 0 | Uniform 0–0.35 |

The numerical integration step is 1/8 month. Each setting refits the soluble source and clinical coefficients. The batched regression enumerates active subsets of the candidate terms, including the zero solution. The two scored models include the estimated tau term even if it is zero. The tau-only comparison retains upstream synaptic interactions but only I_T affects the clinical score.

**Exploratory screening criteria**

1. Treated total soluble RMSE ≤0.05 baseline units at months 12 and 18. H must be positive at both visits, and S, R and T must be positive at month 18. This last criterion selects for the protective hypothesis. It cannot provide evidence for its prevalence. Of 4,096 designs, 2,462 match the soluble error tolerance alone. Their month-12 H ranges from −0.36 to +0.65 between the 5th and 95th design percentiles.
2. Omitted clinical visit RMSE ≤0.05 and extension gap RMSE ≤0.10 points. These correlated observations do not constitute independent folds or trials.
3. Biomarker ratio RMSE ≤0.20. Normalize each series by its own final value, exclude the endpoint, average squared errors within marker and weight five markers equally. Compare S to CSF neurogranin, R separately to plasma and CSF p-tau181, L to medial temporal tau PET and T to meta-temporal tau PET. Exclude the overlapping broad temporal series from the score and display it as another check. Plasma and CSF can have distinct kinetics, and tau PET regions overlap. The model omits assay-specific delays. This screen is descriptive and ignores covariance and measurement error in small marker contrasts.
4. Both-group error through month 36 ≤0.06 and subsequent early-group error ≤0.25 CDR-SB points. Test both background functions separately. The shared example is the first draw in the intersection of the two models’ passing sets under the slope-change background. There is no optimized choice within that intersection. It is a retrospective illustration.

For the clinical omission, extension and marker checks, the looser cutoffs 0.07, 0.15 and 0.25 admit 109 and 115 settings before the absolute-score screen. The tighter cutoffs 0.04, 0.08 and 0.15 admit zero for each. The tolerances are analyst choices rather than clinical margins. [All counts](results/screen.json) · [Matched paths and alternative plaque-return half-times](results/examples.json).

**Sampling uncertainty.** Separately perturb the six published group contrasts 20,000 times for each lag-one correlation 0, 0.5 and 0.85 using Gaussian errors, marginal SE ≈ 95% interval width / 3.92 and correlation r raised to the visit separation. Refitting weights in the shared mixed model gives zero direct tau contribution in approximately 10–17% of these perturbations. The analogous fraction is 74–87% for the synaptic model. These sensitivities condition on selected kinetics, leave biomarker and extension observations fixed, and omit model selection uncertainty. They are neither confidence limits nor probabilities that a pathway is real. [Diagnostics](results/diagnostics.json).

# Independent suppression of amyloid and tau

[Findings](README.md) · [Interactive experiment](lab.html) · [Model](model.py) · [Study script](experiment.py) · [Numerical tests](test_model.py)

## Reproduction

Run `./run.sh` here. It chooses the parent virtual environment if available. To specify another interpreter use `PYTHON=/path/to/python ./run.sh`. With Python 3.12 the packages in [the simulator requirements](../biophysics/requirements.txt) suffice. Keep this folder beside `biophysics` and `mechanisms`. Regeneration uses no network. The optional [interface check](smoke.py) uses Playwright with installed Chrome. The HTML lab runs by itself, including CSV export.

The study uses group-level assumptions. Four potential outcomes share one simulated starting state and the same untreated trajectories. In the precision analysis the four estimates have independent errors, since different human groups would generally supply those outcomes. No individual can exhibit all four histories simultaneously.

## Intervention model

1. Reuse [kinetics.py](../biophysics/kinetics.py) and [pathways.py](../biophysics/pathways.py) on an hourly grid through day 553. The [original equations and evidence](../biophysics/METHODS.md) describe antibody concentrations, assay kinetics, biological proxies and the PK calibration. The [previous comparison](../discrimination/METHODS.md) specifies the small-protofibril, common-supply reference case and uniform rate of untreated clinical injury. Drug exposure follows the lecanemab schedule in [Clarity AD](https://www.nejm.org/doi/full/10.1056/NEJMoa2212948). At each local access setting the code solves binding again, including free and bound material.
2. Let x be one minus the ratio of treated free to untreated soluble amyloid, or zero without amyloid treatment. Antibody-bound material is assumed inactive. The amyloid-driven reduction in new tau events e is x + (1 − x) × [1 − exp(−0.14 ∫x dt / 365.25)]. The rate is a proxy from [Meisl et al.](https://doi.org/10.1126/sciadv.abh1448). Alternative e values are x itself for exact matching, and x after a first-order filter with the [23-day human soluble tau half-life](https://pmc.ncbi.nlm.nih.gov/articles/PMC6137722/).
3. Let u be the independent suppression of remaining harmful tau activity. It rises from zero toward s with half-time h, then decays with the same half-time if released. The reference s = 0.8 and h = 7 days are assumptions. We vary s from 0 to 1 and h from 1 to 42 days. The intervention acts at the toxic event or activity step. It does not remove existing tangles, change amyloid pharmacokinetics or modify earlier tau accumulation. A slower response could occur in a different intervention.
4. Fractional suppression gives q = 1 − (1 − e)(1 − u). This makes the activity under joint treatment the residual product. The separate idealized clamp forces q = u in both tau-intervention arms, removing any additional amyloid effect on this mediator. A clamp could restore activity at some times. It is an ideal causal operation, with no claimed drug equivalent.

Let H denote the original first-order response with a 4.224-day time constant from rat spine recovery. Time t is in days. Baseline clinical worsening per day is b = 1.663 / 553. Fix fD and fE once per pathway at reference exposure by solving b fD ∫H[x] dt = b fE ∫H[e] dt = 0.451 with amyloid treatment alone. The clinical anchor comes from [FDA Table 6](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144). Reference fD = 0.4533 and fE = 0.4361 leave enough untreated injury for two independent contributions. Lower local exposure and combination arms reuse those gains.

```text
Independent reduction       D = fD x + fE u
Mediated reduction           M = fE q
Fraction of injury prevented P = H[min(c, (1 − w) D + w M)]
```

The direct story allows an independent tau main effect fE u on a separate injury component. The amyloid-driven tau change can be an accompanying signal. In the mediated story amyloid and tau treatments affect the same harmful activity. The equal tau-only benefit is a deliberate challenge to discrimination. The main effect of the tau intervention was never estimated from a human trial. A strictly direct account of amyloid benefit permits tau to have an independent effect.

The reference cap c = 1 is inactive. The mixed parameter w is the fraction of the calibrated amyloid effect at the reference endpoint routed through tau. It is not necessarily the fraction at an earlier time or lower exposure. The partial-interference scenario replaces fD x by fD x (1 − j u), where j describes an off-pathway effect of the second intervention. With e = x, fD = fE and j = 1, D = fE (x + u − xu) = M at every instant. This exact counterexample survives every observation model below. A mechanism-specific upstream measurement or evidence against downstream interference is essential.

## Readouts and contrasts

For each readout let B denote a beneficial difference against the untreated state. All four conditions are retained in [states.csv](results/states.csv). Free and bound amyloid are multiples of baseline. Tau activity is percent remaining relative to untreated. The tau block column isolates the independent intervention.

- **Ongoing injury** is 100 P in percentage points. It is a latent model state.
- **CSF neurogranin** is a scaled mean of P over the previous 14 days with zero benefit before baseline. Scale the direct model once to 89.660 pg/mL at week 79, giving 325.56 pg/mL per unit reduction. This uses [PMDA Table 55](https://www.pmda.go.jp/files/000267068.pdf#page=75) and [the saved marker table](../mechanisms/markers.csv). The 14-day window is a transparent smoothing choice. No early validation or invariant conversion from toxicity to neurogranin is established. The corresponding week 53 forecasts are 89.66 and 90.69 for direct and events versus the reported 63.266 (95% CI 37.118 to 89.414). The week 79 event forecast is 92.82. This discrepancy weakens confidence in absolute early predictions.
- **Clinical benefit** is b ∫P dt in CDR-SB points. Uniform untreated worsening reproduces the previous [cross-trial scale](../discrimination/README.md). Both treated and untreated disease courses can worsen.
- **SV2A proxy** is 100 exp(−k t) [exp(k ∫P dt) − 1] per 100 baseline tracer units. The rate k = −log(0.94) / 730.5 uses [longitudinal hippocampal tracer loss](https://pmc.ncbi.nlm.nih.gov/articles/PMC11848342/). The nonlinear transformation makes even an additive injury model mildly nonadditive on this scale.

Use X = B(amyloid) − B(neither) and Y = B(both) − B(tau). Lost benefit I = X − Y is the negative of the conventional factorial interaction on the benefit scale. Report retained fraction Y/X only where X is interpretable. Perform tests on linear differences to avoid dividing by a noisy effect near zero.

In the matched additive setting, the instantaneous loss before response filtering is w fE x u. With stable target engagement s, the retained fraction is approximately 1 − w s. At s = 0.8 this yields 1.0, 0.6 and 0.2 for w of 0, 0.5 and 1. The prediction is a consequence of the assumed overlap law. The empirical question is which, if any, law human measurements support. For example, 40% loss could represent full mediation with 40% engagement or half mediation with 80% engagement.

## Noise, serial measurements and sensitivity

One approximate effective SD is obtained from a published two-arm 95% confidence interval of width L as L / [2 × 1.96 × sqrt(1/n₀ + 1/n₁)]. These are variance equivalents from adjusted results. They include more than assay variation. Equal variance, no attrition and independent parallel arms are assumptions.

| Source | Input | Effective SD |
|---|---|---:|
| [PMDA Table 55, month 18 neurogranin](https://www.pmda.go.jp/files/000267068.pdf#page=75) | n = 97, 104 and limits 51.061–128.258 | 139.52 pg/mL |
| Same table, month 12 | n = 127, 130 and limits 37.118–89.414 | 106.93 pg/mL |
| [FDA visits](../mechanisms/visits.csv) | Visit-specific n and interval widths | 1.26 at week 27 and 2.13 at week 79 |
| [UCB-J PET test–retest](https://pmc.ncbi.nlm.nih.gov/articles/PMC8138337/) | Whole-brain volume-of-distribution variation at 28 days | 8.5 percentage points |

The SV2A noise proxy uses a different region, quantification method and interval from the decline proxy. Its purpose is to illustrate resolution. The reference marker calculation borrows the later, higher SD at early visits. [Marker sensitivities](results/marker_sensitivity.csv) include a halved signal, doubled noise, extra lags of 30 and 90 days, and visit averages with assumed correlations of 0, 0.5 or 0.9.

For an assumed retained fraction r, test Y − rX with SD σ sqrt[2(1 + r²)/n] for n per arm. Set r to the exact model ratio for the readout, timing and design under test. Power is the two-sided normal tail probability at nominal 5%. An approximate 80% sensitivity threshold is the ceiling of [(1.96 + 0.842) σ sqrt(2(1 + r²)) / |Y − rX|]² under the opposing model. A failed test of additivity does not establish a direct effect. Test both predictions and allow both to survive or fail.

[Replicates](results/replicates.csv) use 50,000 four-group Gaussian draws per setting, seed 27609. The standardized draws are reused for comparability. Tests are nominal and correlated. The analysis assumes known variance and exact target suppression. There is no adjustment for multiple outcomes, estimation of mediator activity, concurrent changes in disease, clinical harms or model uncertainty. These figures cannot determine a patient trial size.

For the temporary switch, the repeated-measure contrast is I(day 140) − [I(day 56) + I(day 189)] / 2. Its SD is 2 σ sqrt[1.5(1 − ρ)/n] under a common within-arm correlation ρ. With ρ = 0.5, 80% suppression and seven-day half-time, the full-mediation effect is 69.17 pg/mL. Adding 90 days of marker lag reduces it to 19.12. This is a hypothetical switch with prespecified kinetics. Persistent downstream changes would affect the recovery interpretation.

## Result files

- [Four-arm contrasts](results/contrasts.csv) and [states](results/states.csv) include 11 scenarios, three mechanism weights and 17 observation days. Mixed cases are illustrative.
- [Kinetic screen](results/screen.csv) varies target suppression, onset and mediator timing. [Confounds](results/confounds.csv) compares lower local exposure, saturation and matched downstream interference.
- [Measurement precision](results/measurements.csv), [synthetic trials](results/replicates.csv), [marker sensitivity](results/marker_sensitivity.csv) and [pulse timing](results/pulse.csv) give separate numerical checks.
- [Lab generation](experiment.py) stores daily trajectories at full tau intervention. Before any ceiling, the two main effects and their interaction are linear in the chosen weights and tau strength. The lab combines those components and applies the nonlinear SV2A transform last. The separate ceiling table uses directly simulated results. [Browser checks](smoke.py) compare the interpolated lab to four Python outputs in a partial, delayed-response case.

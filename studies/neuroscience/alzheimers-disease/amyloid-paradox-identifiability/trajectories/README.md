# Patient trajectories and the timing of clinical benefit

**Binding and washout** · [Why a higher CSF protofibril total can accompany less free material](washout/README.md) · [Explore a transient rise](washout/lab.html) · [Test for functional neutralization](washout/HUMAN.md)

**Restoring connections and old memories** · [Explore the network experiment](restoration/lab.html) · [Results and biological evidence](restoration/README.md)

**Tyr29 in 1N4R and 2N4R** · [Does the phosphorylation response explain the activity gap?](tyr29/README.md) · [Human measurements and simulations](tyr29/comparison.png)

**Two tau sites in the first hour** · [Does pre-existing pSer262 enable a pTyr29 trigger?](tau_pair/README.md) · [Predictions and human observations](tau_pair/comparison.png)

**First-hour tau modifications** · [Which sites could explain the early activity loss?](tau_sites/README.md) · [Human measurements and simulated interventions](tau_sites/comparison.png)

**Local tau in the first hour** · [Can amyloid change tau fast enough at synapses?](local_tau/README.md) · [Timing predictions](local_tau/comparison.png)

**Does amyloid have to change tau?** · [Selective tau changes and human data](tau_state/README.md) · [Simulator and evidence figure](tau_state/comparison.png)

**Four-group human evidence** · [What happens to the amyloid response without tau?](human_factorial/README.md) · [Neuron experiments and patient comparisons](human_factorial/comparison.png)

**Independent amyloid and tau suppression** · [Run four matched conditions](factorial/lab.html) · [Which measurements distinguish the pathways?](factorial/README.md)

**Human trial comparison** · [Can human data distinguish direct amyloid injury from fast tau injury?](discrimination/README.md) · [Clinical predictions and tests](discrimination/comparison.png)

**Six-month biophysical study** · [Test antibody exposure, binding and tau timing](biophysics/lab.html) · [Read the findings and limits](biophysics/README.md)

**After synaptic recovery** · [Compare three explanations for a lasting deficit](recovery/lab.html) · [Evidence and results](recovery/README.md)

**Synaptic function and prognosis** · [Explore matched human scans and simulated recovery](synaptic/lab.html) · [Read the evidence and model comparison](synaptic/README.md)

**Bound amyloid follow-up** · [Explore residual activity and tau timing](residual/lab.html) · [Read the evidence and pause–restart comparison](residual/README.md)

**Dual-pathway follow-up** · [Simulate free and antibody-bound amyloid, synaptic dysfunction and tau](dual/lab.html) · [Read the evidence and limitations](dual/README.md). Two models reproduce similar clinical curves but diverge when the simulation removes specific pathways.

[Open the offline simulator](lab.html) · [Data sources and case reports](SOURCES.md) · [Access requests and analysis protocol](PROTOCOL.md) · [Selected case observations](cases.csv)

**New timing analysis** · [Compare 26 scenarios](mechanisms/compare.html) · [Results and interpretation](mechanisms/README.md) · [Visit estimates from FDA Table 6](mechanisms/visits.csv). The follow-up replaces the rounded readings below with published adjusted contrasts, tests both groups through month 36 and checks early-start projections through month 60. The original calculations below retain their original inputs for reproducibility.

**Issue 1 remains partly open.** The [Harvard Aging Brain Study](https://pmc.ncbi.nlm.nih.gov/articles/PMC6547132/) demonstrated that serial amyloid PET, tau PET and cognitive testing can be obtained from the same people. Its 60-person analysis included 2–5 amyloid scans, 2–3 tau scans and 4–8 cognitive assessments per participant. The [research release](https://habs.mgh.harvard.edu/researchers/) requires an agreement. For randomized treatment effects the best lead is [TRAILBLAZER-ALZ 2](https://jamanetwork.com/journals/jama/fullarticle/2807533). No unrestricted release with all the requested longitudinal measures and randomized rapid plaque removal was verified.

This extension of [the original study](../README.md) at commit `26480b6` uses public data of three kinds. The empirical calculations use 93 participant-level PET summaries, nine individually described cases including a comparator, and published trial estimates. The simulation files are separate. No approved participant-level trial export, full ADNI download or private medical record was used. This is exploratory research requiring independent clinical evaluation.

## 1. The endpoint fits, but the early curve challenges the cascade

The original AM1 model describes an intervention that reduces new tau accumulation while existing tau continues to affect cognition. It implies a stronger timing restriction than the 18-month percentage alone. Let B(t) be the mean worsening on placebo minus mean worsening on treatment. A positive gap favors treatment. CDR-SB measures cognition **and** function.

**If the pure two-stage model produces a gap of 0.45 points at month 18, it permits at most 0.05 at month 6 and 0.20 at month 12.** The early point estimates are appreciably larger.

| Month | Approximate trial gap | Pure cascade maximum at fixed endpoint | Example cascade | Example with direct pathway |
|---:|---:|---:|---:|---:|
| 3 | 0.07 | 0.013 | 0.004 | 0.017 |
| 6 | 0.17 | 0.050 | 0.025 | 0.062 |
| 9 | 0.23 | 0.113 | 0.076 | 0.129 |
| 12 | 0.37 | 0.200 | 0.161 | 0.217 |
| 15 | 0.39 | 0.313 | 0.285 | 0.324 |
| 18 | 0.45 | 0.450 | 0.450 | 0.450 |

The first five gaps are approximate differences between marker centers on the [sponsor's CLARITY AD slide CO-20, hosted by FDA](https://www.fda.gov/media/169338/download#page=20). The endpoint comes from [van Dyck et al.](https://pubmed.ncbi.nlm.nih.gov/36449413/) and the repository's [trial file](../data/published_trials.json). Differences were rounded after subtraction. Moving each marker by two pixels in opposite directions changes a gap by about 0.013 points at 318.5 pixels per point. **Sampling error is a different question.** The graph has no joint covariance matrix. The observed points alone do not reject the population model statistically or show a particular alternative mechanism. This test was developed after inspecting published results.

### Why there is a bound

For each person, assume identical initial states under the two potential assignments, constant nonnegative coefficients, a linear clinical readout and a nonnegative, nondecreasing treatment-induced gap in effective amyloid input, q(t). Neither the existence of this input nor its equivalence to measured plaque burden is established by PET. In the model, with U the difference in tau and B the difference in cumulative clinical loss,

```text
U′ = α q(t) + λ U        B′ = β U        U(0) = B(0) = 0 .
```

U is nonnegative and nondecreasing by the integrating-factor solution. Thus B″ = β[α q(t) + λ U] is nondecreasing. Rescaling the integral of B″ gives

```text
B(t)/t² = ∫₀¹ (1−u) B″(tu) du .
B(s) ≤ (s/t)² B(t)      for 0 < s ≤ t .
```

The inequality is preserved by fixed nonnegative participant weights. Heterogeneous starting tau, accumulation rates and prior durations alone cannot eliminate it. The limit λ = 0 with immediate constant input reduction attains the quadratic boundary. Gradual monotone removal can make early separation smaller. A common additive background cancels. Adding a direct term d q(t) to B′ with d ≥ 0 permits earlier separation, but B′ still cannot decrease, so B(s) ≤ (s/t) B(t). Even that weaker ceiling at month 12 is 0.30. A direct pathway by itself does not reproduce the entire pattern under these assumptions.

**When the bound can fail.** Nonmonotone soluble exposure, a decaying difference in toxic input, a fast reversible change in function, nonlinear test scores, differential ascertainment or time-varying composition can all change the curve. An adjusted repeated-measures estimate need not behave like the same fixed mixture at every visit. The bound constrains this model family. It does not settle amyloid causality.

### How far are the rounded means from the boundary?

Allow the terminal estimate to move as well. If a candidate curve is within ε of each reported gap g, then for every earlier and later visit, with r = (s/t)²,

```text
g(s) − ε ≤ B(s) ≤ r B(t) ≤ r [g(t) + ε]
ε ≥ [g(s) − r g(t)] / (1 + r) .
```

For these six rounded estimates the strongest pair is months 12 and 18. The smallest possible maximum error on this grid is 153/1300 ≈ **0.118 CDR-SB points** for the quadratic boundary class. The curve (369/650)(t/18)² attains it. The analogous linear bound gives 21/500 = **0.042 points**. These are geometric discrepancies, not confidence limits. [Certificate.lean](Certificate.lean) checks the integer arithmetic of the lower bounds, six-point witnesses and pairing identity. The calculus argument above is analytic and has not been formalized in Lean. See [timing.json](results/timing.json) and [the covariance request](PROTOCOL.md).

## 2. What the 93 participant summaries add

I reanalyzed [Franzmeier's open worksheet](https://doi.org/10.6084/m9.figshare.23905410.v1) derived from ADNI. Each row links a baseline amyloid PET measurement in Centiloids, a CSF GAP-43 category and estimates of annual tau PET change. The [study](https://pubmed.ncbi.nlm.nih.gov/38172114/) used repeated flortaucipir scans over a mean of 3.21 years. These rates are fitted from visits. The worksheet lacks visit times, repeated amyloid values, memory scores and randomized assignment.

Each entry below is the difference in expected tau PET change rate associated with **50 more baseline Centiloids**. Units are SUVR per year. SUVR is a ratio of tracer uptake in a brain region to reference tissue.

| Region | Lower GAP-43 (47) | Higher GAP-43 (46) | Difference, higher minus lower | Exploratory 95% bootstrap interval |
|---|---:|---:|---:|---:|
| Temporal | 0.0083 | 0.0217 | 0.0133 | 0.0062 to 0.0207 |
| Global | 0.0027 | 0.0120 | 0.0093 | 0.0041 to 0.0140 |
| Most connected regions, Q1 | 0.0032 | 0.0157 | 0.0125 | 0.0056 to 0.0188 |
| Least connected regions, Q4 | 0.0004 | 0.0018 | 0.0014 | −0.0002 to 0.0031 |
| Within-person Q1 minus Q4 | 0.0028 | 0.0139 | 0.0111 | 0.0044 to 0.0172 |

The temporal slope difference remained positive after removing any one row (0.0122–0.0152), restricting to the overlapping amyloid range (91 people, 0.0128), or allowing shared quadratic curvature (0.0134). The leave-one-out root mean squared error for temporal rates was 0.0171 with amyloid alone and 0.0154 with GAP-43 group and interaction, about 10% lower. This checks only the second-stage regression using already estimated slopes. It is not independent clinical validation.

**Methods.** Ordinary least squares on (Centiloids − 50)/50, the reported GAP-43 bin, their interaction and an intercept. The interaction estimates the difference in the two slopes. Percentile intervals use 10,000 resamples within group, preserving each person's regions together. They condition on the published fitted rates and binning, omit first-stage uncertainty and make no correction for multiple comparisons. The workbook lacks continuous GAP-43, baseline severity and adjusted covariates. These unadjusted results revisit the original study in the same people. They do not independently replicate it. [Full results](results/observed.json).

**Mechanistic lead.** GAP-43 may mark a synaptic state associated with a stronger relationship between amyloid load and subsequent tau spread along connected pathways. Disease stage could drive both. A discriminating replication would use continuous GAP-43, baseline regional tau, disease stage and longitudinal change in unseen participants, comparing more and less connected areas within each person. Even if coupling α differs, in the pure model with T(−D) = 0 and fixed D, scaling α scales both arms equally. Faster tau accumulation alone does not predict greater *percentage* drug benefit.

### A measurement check in a treated individual

In [Wang et al., subject 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC12602913/), the authors reported increases of 18.4% for amyloid and 18.7% for tau after two months of lecanemab. Their PET measure was volume × mean tracer uptake (SUV). Using the reported volumes, the implied change in **mean uptake** is approximately −0.06% for amyloid and +0.08% for tau. Both are compatible with zero after allowing for rounding alone. The volumes grew from 129.9 to 153.9 cm³ and from 155.3 to 184.2 cm³, respectively.

The implied uptake ratio equals the reported product ratio divided by the volume ratio. This calculation assumes the quoted volumes belong to the same products and each printed input was rounded to the nearest tenth. The size of the measured region accounts for nearly all the numerical change. True spatial spread, changing region definitions and measurement variation remain possible. A repeat analysis with fixed anatomical regions and a stable reference would distinguish intensity from extent. This case does not establish drug failure or genuine pathology growth. [Arithmetic and rounding ranges](results/case_check.json) · [All case summaries](SOURCES.md)

## 3. Does lower tau mean more benefit?

[TRAILBLAZER-ALZ 2](https://jamanetwork.com/journals/jama/fullarticle/2807533) reported CDR-SB advantages of 0.67 points (95% CI 0.40–0.95) in the low/medium tau group and 0.69 (0.20–1.19) in the high tau group at 76 weeks. The high group was post hoc. These groups are disjoint, whereas the combined population in the base file includes the low/medium group. Under an approximate independent-normal comparison of the published intervals, the difference in advantages is −0.02 points (approximately −0.59 to 0.55). This is imprecise and does not establish equivalence. [trial.json](results/trial.json) uses the opposite sign, treatment minus placebo.

A [subsequent post hoc analysis](https://pubmed.ncbi.nlm.nih.gov/42273802/) found larger **percentage** slowing at lower baseline tau. A slower placebo decline alone can increase that percentage for a fixed point gain. The primary publication also reported a combined frontal tau PET difference of −0.0041 SUVR (P = .45). That result cautions against assuming a measurable frontal tau response explains the clinical difference. It does not rule out effects elsewhere.

### The 60% versus zero question

The [simulation](lab.html) constructs two distinct pairings with exactly the same control and treated distributions. In one, all 45 synthetic units gain 0.45. In the other, 17 gain 60% relative to their own untreated change and 28 gain zero. Both reproduce means of 1.66 and 1.21. The distributions are invented continuous outcomes, not actual score increments or frequencies. Even knowing both arm distributions leaves the pairing unknown. A trial can estimate average effects within baseline subgroups, with assumptions about follow-up. It cannot observe both potential courses of the same participant. See the [heterogeneity primer](https://pubmed.ncbi.nlm.nih.gov/24856593/).

## 4. In silico experiments and next tests

The offline tool deliberately separates the measured PET summaries, trial means and synthetic experiments. Example dynamics use A = 1 until intervention, exponential removal with a three-month half-life, λ = 0.15/year, α = 1, Y′ = T + dA + b and zero background b. I chose these parameters for illustration. Calibrating to the 18-month ratio gives D ≈ 0.884 years with d = 0, or d ≈ 0.857 in model units when D = 2 years. Both time courses use a common within-scenario scale factor fixed by the 18-month placebo mean. Neither D nor the direct effect was measured. The model omits toxicity, competing risks, spatial spread and measurement noise. No simulated trajectory is used to fill a missing patient observation.

1. **Test timing first.** Obtain the covariance of the randomized arm contrasts. Check whether the month-12 discrepancy persists under dropout and rater sensitivity analyses and in an independent trial.
2. **Distinguish pathway from readout.** Compare early clinical changes with soluble markers, region-specific tau PET, blinded ratings and memory tasks. Persistent differences across blinded outcomes before a tau PET shift would motivate a fast pathway hypothesis. PET sensitivity and endpoint noise remain competing explanations.
3. **Test baseline effect modification.** Estimate absolute and relative effects side by side using assignment × pretreatment tau × visit. Never identify responders by selecting participants after plaque clearance. See [the prepared protocol](PROTOCOL.md).

## Reproduce

From this directory, with Python 3.12 and uv, run the following. First run retrieves only the published Figshare workbook if absent. HTML opens locally without a server or network.

```sh
uv run --no-project --python 3.12 --with-requirements requirements.txt sh run.sh
(cd ../formal_verification && lean ../trajectories/Certificate.lean)
# Optional independent extraction of the sponsor plot. Requires pdftoppm on PATH.
uv run --no-project --python 3.12 --with-requirements requirements.txt --with pillow python reproduce_chart.py
# Optional layout and control tests using a local Google Chrome installation.
uv run --no-project --python 3.12 --with playwright python check_ui.py
```

The original study files and manuscript are unchanged apart from a link in its README. [run.sh](run.sh) rebuilds the results and offline page, then runs the extension tests. Files under `private/` are ignored, including public source caches. Do not copy approved individual records into this repository.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

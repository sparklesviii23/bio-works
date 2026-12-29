# Methods and audit trail

## Rebuild

[IN-SILICO SIMULATION] The default analysis is offline. From this directory in a Python 3.12 environment with [requirements.txt](requirements.txt) installed, run the following. All paths are relative to the project directory.

```sh
mkdir -p .tmp .cache/mpl .localhome
export TMPDIR="$PWD/.tmp" XDG_CACHE_HOME="$PWD/.cache" MPLCONFIGDIR="$PWD/.cache/mpl"
export HOME="$PWD/.localhome" PYTHONDONTWRITEBYTECODE=1 OPENBLAS_NUM_THREADS=1
python run.py
python -m pytest -q -p no:cacheprovider
```

[IN-SILICO SIMULATION] [run.py](run.py) executes the measurement audit, model fits, sensitivity tests, brain mixtures and rendering. The run uses NumPy generators with seeds 2903262, 50129 and 591. [test_model.py](test_model.py) checks raw inputs, finite binding, a separate ODE solver, direct nuisance-mean optimization, structural equivalence, selective restorations, held-out predictions, regional joins and preservation of repeat balance. Figures are generated with Matplotlib at 320 dpi and in SVG. All three PNGs were visually inspected.

[INFERRED BOUND] The optional `python inputs.py` command rebuilds derived inputs from read-only sibling CSVs and public APIs. It requires the original parent directory and network access. The included snapshots avoid that dependency. [Source hashes](data/upstream.sha256) refer to those original files. The four literature tables [alleles](data/alleles.csv), [reference mixture](data/reference.csv), [risk](data/risk.csv) and [binding](data/affinity.csv) were transcribed from the cited papers. No patient-level observations were generated.

## Primary measurements

[OBSERVED HUMAN NEURON] Source panels are [Buchholz et al. 2025, Fig. 3B](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=13) and [5B, C, G](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=17). [inputs.py](inputs.py) reads B5BC from human_factorial/neurons.csv, pS262 from tau_state/buchholz.csv, B3B from tau_pair/human.csv and the full tyr29/points.csv. Columns in [cultures.csv](data/cultures.csv) retain arm means, SEMs, WT-normalized pSer262 signal and axonal enrichment. Missing KO and WT entries remain missing in the input. [symbols.csv](data/symbols.csv) preserves the original plotted path identifiers.

[INFERRED BOUND] The analysis extends the normalized one-minute pulse and recovery model from the prior tyr29, tau_pair and tau_sites analyses. It uses the mechanism_discovery report's emphasis on counterexamples and held-out predictions. A separate local implementation adds binding, allelic mixtures, explicit baseline alternatives and selective perturbations. No neighboring source or results file needs updating.

[INFERRED BOUND] Each plotted group is a summary. For loss Dᵢ = Cᵢ − Aᵢ and contrast weights w, the reported variance is Σ wᵢ²(SE²Cᵢ + SE²Aᵢ). Each arm contributes vⱼ = wᵢ² SE²ⱼ. Approximate Welch degrees of freedom equal (Σvⱼ)² / Σ(vⱼ²/3), using caption N = 4 for each arm. The [intervals](results/contrasts.csv) are exploratory and unadjusted. No donor covariance or raw blocked design is available. The [audit](results/audit.csv) compares group means and SEMs from the symbols with the corresponding graph estimates. The maximum absolute discrepancies are 0.032 and 0.031 plotted units, respectively, rounded up.

[INFERRED BOUND] The one-from-each-arm deletion grid has 4 × 4 × 5 × 4 = 320 elements. It tests leverage of individual symbols. Several cells or image fields from a culture cannot be counted as independent preparations. Control groups were measured separately from exposed groups. A drop in the percentage active does not specify synapse number, memory performance or a within-cell change.

[IN-SILICO SIMULATION] Under an equal true loss across the six rescues, [analyze.py](analyze.py) samples 200,000 vectors of Gaussian mean errors. The test statistic is the maximum absolute difference in loss divided by its contrast SE across 15 pairs. Scenarios vary control/exposure correlation within a form from −0.5 to +0.5 and variance by 1× or 2×. The threshold is recomputed under each scenario. [challenges.py](challenges.py) repeats the null for 100,000 vectors with independent arms and simulated SEM² equal to the original SEM² times χ²₃/3. The latter is a normal sampling model with variance re-estimation. Neither calculation reconstructs the original selection procedure.

## From molecular binding to activity

[OBSERVED BIOCHEMISTRY] [Tira et al., Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC12232886/) supplies an apparent dissociation constant of 2.5 µM for the stronger binding class of a tau 151–372 fragment. The fragment has multiple sites. The supplied [affinity values](data/affinity.csv) refer to a fragment and the Fyn SH3 domain.

[IN-SILICO SIMULATION] The [reduced model](model.py) uses a single effective site in rapid equilibrium. It represents the amount of signaling-competent tau with a finite partner pool. The illustrative total concentrations T = F = 0.1 µM for tau and Fyn are unmeasured reference scales. The same binding term is a downstream availability factor for a TYK2 trigger. There is no assumption that TYK2 has the Fyn binding constant.

```text
S = T + F + Kd
B(T,F) = 2 T F / (S + sqrt(S² − 4 T F))
b(l) = B(l T,F) / B(T,F)
M(t) = t for 0 ≤ t ≤ 1 minute
M(t) = 2^(-(t−1)/h) thereafter
uᵢ(t) = k (Pᵢ / 9.70870) aᵢ dᵢ b(lᵢ) M(t)
dXᵢ/dt = uᵢ(t) (1 − Xᵢ) − ln(2) Xᵢ / hrec
Xᵢ(0) = 0
Aᵢ,true = (Cᵢ,true − g) (1 − Xᵢ(t))
```

[IN-SILICO SIMULATION] P is the basal pSer262 staining signal, used as an assumed linear susceptibility weight. WT uses P = 1 and no exon-specific multiplier. KO has zero incremental tau signal. The fitted gain k in min⁻¹ absorbs reference occupancy B(T,F)/T and signal calibration. Background g in pp may be negative. The reference h = 5 minutes, recovery half-life hrec = 120 minutes and t = 60 minutes are assumptions. Only the time of the first positive peak sample comes from the earlier [Williamson Fig. 5 analysis](https://www.jneurosci.org/content/jneuro/22/1/10.full.pdf#page=5). [Timing tests](results/timing.csv) include a later 80-minute readout, 1–15 minute decay half-lives and 30–240 minute recovery. The shortest pulse, fastest recovery and latest readout hit the gain ceiling.

[IN-SILICO SIMULATION] The solver holds the rate fixed at each 0.05-minute step midpoint and integrates that step analytically. A monotone cubic interpolator on log(1 + rate) caches 1,901 endpoints for fitting. The tests compare the reference curve against an independent adaptive solver. The kinase term describes a normalized induced response. It has no site occupancy calibration.

| [IN-SILICO SIMULATION] Mechanism | Change in the two 2N forms only | Quantities held equal |
|---|---|---|
| H1 | a = s, relative peak per local tau | d = 1, l = 1 |
| H2 | d = s, signaling per engaged complex | a = 1, l = 1 |
| H3 | Choose l to give b(l) = s | a = 1, d = 1 |
| H4 | No exon term or molecular suppression | Expected loss g + k(Ctrue − 58), or g alone |

[INFERRED BOUND] For any target s from zero to one, put B* = sB(T,F). Then l = B*[1 + Kd/(F − B*)]/T solves the binding equation. The three molecular models therefore have the same predicted trajectory under this explicitly separable law. This is a structural non-identifiability result within the model. The activity derivative in log parameters is proportional to (1, 1, ∂log B/∂log T). Adding local phospho per tau and local tau abundance raises the rank from one to three. Measuring coupling tests consistency. That rank calculation conditions on a fixed gate and gain and ignores unmodeled compartments. [Ranks](results/ranks.csv)

[IN-SILICO SIMULATION] [Binding tests](results/binding.csv) vary T and F independently over 0.01, 0.1, 1 and 10 µM, using apparent Kd scales 1.4, 2.5, 3.6, 11 and 37.6 µM. Different affinities can be offset by different gains. The [saturation check](results/saturation.csv) uses the relative occupancy a(1+z)/(1+az) for an unshielded substrate-to-half-saturation ratio z. It solves a = s/[1+z(1−s)]. Saturation increases how much access must fall for the same signal change. Neither check estimates native concentrations.

[IN-SILICO SIMULATION] To challenge a literal length effect, [geometry.csv](results/geometry.csv) uses a small-target intrachain contact probability proportional to L⁻³ν, because a chain dimension scales as L^ν. L is residue separation in 2N4R, with 29 fewer residues in 1N4R. The relative contact is [(L−29)/L]^(3ν). The Gaussian-chain case uses ν = 0.5 and the more expanded case uses 0.6. Fyn anchors 179, 216 and 247 represent SH3 regions opposite Y18. Repeat-region anchors 243, 320 and 400 bracket possible TYK2 recruitment opposite Y29. Each row is a separate refit. The unmeasured kinase pose, finite capture distance, interchain recruitment, sequence-dependent contacts and electrostatic interactions can invalidate this scaling. [Linker-model context](https://pubmed.ncbi.nlm.nih.gov/35061369/)

[IN-SILICO SIMULATION] [Pulse counterexample](results/duration.csv) keeps the rise through minute one. The fitted s = 0.032 target lies below the response from that rise alone. At illustrative s = 0.25, a shortened half-life of 1.04 minutes with an unchanged peak can match the smaller-amplitude endpoint. The clipping of this counterexample at low s depends on the assumed rise. [Time courses](results/traces.csv) · [Selective changes](results/clamps.csv)

## Fitting and uncertainty

[IN-SILICO SIMULATION] Write the exposed prediction as mCtrue + q. For H1–H3, m = 1 − X and q = −mg. For H4, m = 1 − k and q = 58k − g. Profiling each unknown control mean out of the bivariate Gaussian squared error gives the following score.

```text
Vᵢ = SE²Aᵢ + mᵢ² SE²Cᵢ − 2ρ mᵢ SEAᵢ SECᵢ
score = Σ (mᵢ Cᵢ + qᵢ − Aᵢ)² / (variance_multiplier Vᵢ)
```

[INFERRED BOUND] This is a profile over latent baselines. There is no marginal integration term. The dependence of observed loss on the noisy control measurement makes a naive regression of loss on control misleading. The profile handles errors in both arm means, conditional on the specified covariance. Primary ρ = 0. The score is a descriptive weighted residual sum. The optional cost column adds twice the number of global parameters as a rough complexity penalty. Neither quantity supplies a calibrated posterior model probability.

[IN-SILICO SIMULATION] Bounded least squares fits g in [−30,30], k in [0,1] and attenuation s in [0,1]. For H4, k is a dimensionless slope. The relaxed H4 sensitivity uses [−4,5]. The flat exposed-mean boundary k = 1 leaves no slope of exposed versus control activity. The [grid](results/baseline_grid.csv) independently profiles H4. The common-rule analysis includes six rescues, WT and KO. In the separate-KO sensitivity, KO receives a saturated mean of its own for each model, adding one parameter and zero residual. The remaining seven are fit together. A seven-form contrast and an eight-form contrast must be compared on the same holdout set.

[IN-SILICO SIMULATION] The [all-eight cross-validation](results/held_out.csv) holds out each exposed response in turn while retaining the control and biochemical predictors. The [seven-form check](results/background.csv) holds out each of the six rescues and WT for each background rule. RMSE is in pp. The cv6 column scores just the six rescue predictions from those same fits, retaining WT in training. The [paired holdout](results/double_holdout.csv) omits both focal exposed means. These are exploratory predictions from the same paper. The controls and gates for held-out forms are known, and model ideas were informed by the focal comparison. No held-out donor records were available.

[IN-SILICO SIMULATION] Alternatives include a common pSer262 gain without a shield (shared), no pSer262 dependence (no_gate), pSer262 times inverse axonal enrichment with and without a free attenuation (gate_sorting, sorting_only), a power law normalized to the largest pSer262 signal with exponent 1–32, a 1N4R-specific response with or without a free gain for other forms, and uniform susceptibility in all tau-positive forms. The held-out 1N4R prediction is omitted for the post hoc power and 1N4R-only family because the remaining points offer too little constraint on that extrapolation.

[IN-SILICO SIMULATION] The [profiles](results/profiles.csv) use 101 fixed attenuation values, optimizing nuisance terms at every point. A score increase of 3.84 is a reference distance, with no claimed confidence coverage near the boundary. [Uncertainty refits](results/uncertainty.csv) independently perturb control, exposure and basal pSer262 means by their SEMs in 2,000 draws centered on the measured estimates. Basal values have a 0.01 floor except KO, and WT stays normalized to one. Each draw refits the primary molecular and bounded baseline models. About 48% of molecular fits approach zero attenuation multiplier. The ranges omit shared staining normalization, between-study error, unknown batch effects and structural model uncertainty.

## Human brain exposure and disease association

[OBSERVED HUMAN BRAIN] The [GTEx v8 query](https://gtexportal.org/api/v2/expression/medianJunctionExpression?datasetId=gtex_v8&gencodeId=ENSG00000186868.15&itemsPerPage=10000) returns MAPT ENSG00000186868.15 median read counts. I retained seven junctions for each of 13 Brain_ labels from 1,296 records. [Ensembl GRCh38](https://rest.ensembl.org/lookup/symbol/homo_sapiens/MAPT?expand=1;content-type=application/json) supplies the transcript ENST00000351559 exon boundaries. [Junction coordinates and counts](data/junctions.csv) · [API](https://gtexportal.org/api/v2/redoc)

[INFERRED BOUND] With conventional MAPT exon numbers and intron coordinates, J14, J24 and J34 share the exon 4 acceptor. Divide each median by their sum for 0N, 1N and 2N proxies. For instance, cortex gives 95, 96, 9. The 2N signal conditional on an N insert is J34/(J24 + J34). Replace J34 by J23 for a sensitivity check. The exon 10 proxy is J9_10/(J9_10 + J9_11), checked using J10_11 as the alternative inclusion junction. The two 4R proxies in BA9 are 39.4% and 48.8%. Separate medians cannot supply a donor-level median splice fraction, phase exon 3 with exon 10, or support read-based binomial confidence intervals. Small counts are fragile. The cervical cord has median J34 of zero and median J23 of one.

[IN-SILICO SIMULATION] For GTEx anchors the six-form reference w is the outer product of the N and repeat margins. This assumes independence. The alternative [temporal cortex reference](data/reference.csv) uses the six approximate values in [Bowles et al., Fig. 4 text](https://pmc.ncbi.nlm.nih.gov/articles/PMC8809109/). They sum to 93.2 and are renormalized among these six only. Their joint composition supplies an alternative to marginal independence. The GTEx medians do not resolve haplotypes.

[IN-SILICO SIMULATION] [brain.py](brain.py) applies both [Caffrey allele profiles](https://pmc.ncbi.nlm.nih.gov/articles/PMC2801070/) to every anchor. For N class n with ratio rₙ and assumed H2 mixing weight q = 0.2 (also 0 and 0.5), compute unnormalized uₙᵣ = wₙᵣ/(1−q+qrₙ) and vₙᵣ = rₙuₙᵣ. Within each repeat stratum, normalize the 1N and 2N entries of u and v separately to their reference combined mass, retaining 0N. This preserves the observed 2N/1N allelic enrichment and both repeat margins. Rescaling imposes constant total abundance. It cannot reproduce every absolute allelic expression ratio simultaneously. BA46 and BA9 are neighboring-region assumptions from separate cohorts. The pallidal ratios are transfer sensitivities.

[IN-SILICO SIMULATION] Additional scenarios normalize all three N classes together, source the 2N increase from 0N, or place the whole exchange in 3R or 4R. In [compositions.csv](results/compositions.csv), Δw is H2 minus H1. The illustrative one-copy effect is Δw·v/2 assuming equal allele contribution. v is the six raw losses or the fitted molecular suppression vector scaled by (60−g) at 60% control activity. Both H4 models give zero composition effect at matched baseline. These models ignore within-neuron interactions, isoform competition and changes in total tau.

[IN-SILICO SIMULATION] Two thousand paired draws combine arm and gate uncertainty with positive allele ratios centered on the brain means using SD/√14 as the normal error scale. The simulation assumes independent errors between the N ratios because the original covariance is unavailable. GTEx medians stay fixed. [Intervals](results/brain_intervals.csv) use the 2.5th and 97.5th percentiles. Negative signs mean less predicted activity loss. The direction is partly imposed in the fitted molecular model, especially by the assumption of a smaller 2N gate. The direct mixture allows both signs.

[INFERRED BOUND] With the observed central loss contrasts, a one-percentage-point reallocation from 1N to 2N changes predicted loss by −0.01[−1.846 + 19.316f] pp, for 4R share f of the exchange. The central break-even f is 9.56%. The 3R contrast includes both signs, so this is not a biological threshold. [Exchange curve and uncertainty](results/exchange_curve.csv)

[IN-SILICO SIMULATION] The [risk check](results/risk_bridge.csv) computes the slope required by log(OR) = βΔloss separately for each [published disease estimate](https://pmc.ncbi.nlm.nih.gov/articles/PMC5546535/). A deliberately restrictive [shared slope](results/shared_link.csv) weights log odds by inverse squared SE approximated from reported interval widths. It yields a common OR of 0.842 for every negative modeled shift, since every such shift can be rescaled. Fitting Alzheimer’s disease alone predicts 0.94 for all three. No single common effect fits these intervals. The score ignores cross-cohort dependence and is not an inferential test.

[INFERRED BOUND] The brain ratios constrain exposure. A joint model with separate unconstrained disease effects has no pathway-specific information from the genetic block. H4 can coexist with a genetic association through other mechanisms. An assumption that the only route from the entire inversion to lifetime disease is this particular acute response would predetermine the answer. The analysis therefore reports the exposure and clinical checks separately from the activity score.

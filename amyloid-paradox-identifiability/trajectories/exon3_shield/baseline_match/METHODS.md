# Baseline matching analysis

## Sources and scope

[OBSERVED HUMAN NEURON] Primary data come from [Buchholz et al. 2025, PMID 40019008](https://pubmed.ncbi.nlm.nih.gov/40019008/), [Fig. 5, panels B–C and G](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=17). [Group estimates](data/cultures.csv) and [symbol centers](data/symbols.csv) are unchanged copies from the parent analysis. Activity bars and SEMs are primary. The symbol analysis uses the zero-based PDF path IDs for traceability. The basal pSer262 signal is used only by the molecular models. The focal activity symbols agree with the reported summary extraction within 0.04 pp for both means and SEMs.

[OBSERVED HUMAN NEURON] The [full text, §2.13 and Fig. 5 caption](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) describes a one-hour amyloid exposure and subsequent staining and recording. The vehicle and amyloid groups are separate measurements. The [supplement](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/ALZ-21-e14403-s002.pdf#page=4) includes density and clone controls and a spike-rate comparison for WT and KO. Those checks do not pair the activity of 1N4R and 2N4R cultures across exposure. [File checksums](data/sources.sha256)

[INFERRED BOUND] A targeted search of PubMed, PMC, publication supplements and indexed data repositories for 1N4R, 2N4R, human iPSC neurons, amyloid, calcium imaging and paired or baseline activity identified no suitable second linked dataset. This result is limited to the public observations located. No inferred pairing is treated as an experimental event. A donor, differentiation or well identifier linking arms would allow better covariance estimation. Directly adjusting for pretreatment activity requires that measurement in the exposed units.

## Estimand and summary-level uncertainty

[INFERRED BOUND] The target is the excess amyloid-associated decrease in active fraction with 1N4R versus 2N4R at a shared starting activity. Denote vehicle means by C₁,C₂ and amyloid means by A₁,A₂. Positive values indicate more loss with 1N4R. The observed loss contrast is (C₁ − A₁) − (C₂ − A₂). Control means stand in for untreated activity under an exchangeability assumption. They do not measure each exposed well at time zero.

[INFERRED BOUND] For a shared local linear slope β of exposed on untreated activity, transport the exposed means to t by Aᵢ(t) = Aᵢ + β(t − Cᵢ). At equal t the gap is A₂(t) − A₁(t) = Y + βX where X = C₁ − C₂ and Y = A₂ − A₁. The slope of a baseline-only loss on untreated activity would be 1 − β. The main range 0–1 allows complete convergence through a parallel response. A negative slope allows reversal. A slope of one recovers the raw loss contrast. The [sweep](results/slopes.csv) also includes −1.5 to 1.5. If the two response curves have different slopes, the common target can matter.

[INFERRED BOUND] Under independence and a fixed β, the arm variance contributions are the two exposed SEMs squared and the two vehicle SEMs squared times β². For contributions v, SE = √Σv and Welch degrees of freedom = 3(Σv)² / Σv² using caption N = 4 per arm. The intervals use two-sided 95% t quantiles. The fixed-slope lower endpoint crosses zero at β ≈ 0.242. That is a sensitivity threshold with no evidence that the actual slope exceeds it. The intervals omit uncertainty in selecting the pair and model. The exposed-only interval uses just the two exposed groups. A covariance stress test subtracts 2βρ SE(Cᵢ)SE(Aᵢ) within each form and also doubles variances. [SE scenarios](results/covariance.csv)

[INFERRED BOUND] The exact label test enumerates all 70 assignments of four of the eight exposed plotted values to 1N4R. It counts the absolute differences in means at least as large as observed. The assumptions are equal distributions and exchangeable independent experimental units under the null. The plotted symbols cannot verify randomization or absence of blocks. The point-level and bar-level Welch results differ slightly because of extraction. This test pertains to equality of exposed means under the flat-response scenario. It does not test a within-culture change.

## Conditional matching exercise

[IN-SILICO SIMULATION] For a given omission among the five displayed 2N4R controls, each group has four control proxies c and four exposed outcomes a. Treat each of the 24 permutations of a as a possible link, independently across groups. No pairing by PDF order, color or size is presumed. Exclude choices with target t outside either control hull. The proxy hulls with all controls span 56.61–69.13% and 45.15–64.50%, respectively. The sweep covers 57–64% at 0.25-point increments. The earlier simulator's 60% target is primary. Nearby targets diagnose lack of support.

[IN-SILICO SIMULATION] Minimize Σw² subject to Σw = 1, Σwc = t and w ≥ 0 for each group. On an active subset of size m the solution is wⱼ = 1/m + (cⱼ − mean(c))(t − mean(c))/Σ(c − mean(c))². Enumerate subsets and choose the feasible least concentrated solution. The concentration diagnostic is 1/Σw². It can approach one at the boundary. This matches the control mean only. It does not balance all baseline features.

[IN-SILICO SIMULATION] For each assignment the adjusted proxy difference is Σw₂a₂ − Σw₁a₁. To bound any nonnegative weighting scheme, take the extrema across the vertices of each feasible weight polytope. Two equality constraints imply at most two nonzero weights at a vertex. The unrestricted extrema are intentionally adversarial, potentially placing almost all weight on one value. They are not recommended estimators. There is no distribution on assignments. [Detailed bounds](results/proxy_details.csv) · [Extremal constructions](results/extreme_examples.csv)

## Simulator

[IN-SILICO SIMULATION] [tau_model.py](tau_model.py) is a byte-for-byte copy of the preceding exon 3 simulator. The molecular suppression Xᵢ solves dX/dt = k(Pᵢ/P₁) sᵢ M(t)(1−X) − ln(2)X/120, initially zero. P₁ is the measured 1N4R basal pSer262 signal. The normalized pulse reaches its peak at minute one then decays with an assumed five-minute half-life. The gain includes reference binding occupancy. For the effective attenuation model, sᵢ = s on 2N forms and one otherwise. Access, coupling, and finite-binding residence can realize the same multiplier. KO has zero tau drive. WT uses its normalized signal with no attenuation. The assumed rate law and basal gate constrain extrapolation.

[OBSERVED BIOCHEMISTRY] The [affinity inputs](data/affinity.csv) come from [Tira et al., Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC12232886/). They describe tau fragments interacting with Fyn SH3. They do not measure a neuronal baseline slope.

[IN-SILICO SIMULATION] Original replay uses Aᵢ = (Cᵢ − g)(1 − Xᵢ). The combined fit in [hybrid.py](hybrid.py) uses Aᵢ = (a + b(Cᵢ − 60))(1 − Xᵢ). It allows 20 ≤ a ≤ 90, 0 ≤ b ≤ 1, 0 ≤ k ≤ 1 and 0 ≤ s ≤ 1. At t = 60 the simulated gap is a(X₁ − X₂). Nested alternatives set k = 0 or allow a common gain with s = 1. The attenuation parameter is undefined when k = 0. A boundary value of s near zero is not a measurement of exon-specific phosphorylation.

[IN-SILICO SIMULATION] For a predicted exposed mean mᵢCᵢ + qᵢ, profile out each unknown control mean under independent Gaussian arm errors by minimizing Σ(mᵢCᵢ+qᵢ−Aᵢ)²/[SEM(Aᵢ)² + mᵢ² SEM(Cᵢ)²]. Here mᵢ = b(1−Xᵢ) for the combined fit. The solver uses three starts. Holding out both exposed means excludes both focal residuals from fitting. Their biochemistry remains available. The [original outputs](results/simulator.csv) distinguish the model's own equal-baseline prediction from a slope adjustment applied to the observed exposed means. The combination of zero predicted gap with positive residual data under H4 is expected.

[IN-SILICO SIMULATION] To estimate a common adjustment slope independently of the two focal activity responses, fit the same errors-in-variables baseline rule on the other four rescues, then with WT and then with WT and KO. The slope grid is 0 to 1 in steps of 0.005 with a separately profiled intercept. Apply each slope to Y + βX. The adjustment retains the actual focal outcomes. A simulator prediction instead replaces both outcomes with model outputs. These answer different questions.

[IN-SILICO SIMULATION] For each of 10,000 draws per error model, perturb each mean independently by its SEM times either a standard Gaussian or a Student t variate with three degrees of freedom. Refit the non-focal slope and recalculate the adjusted gap. Seed 20251214 is fixed. The t scale is the SEM, so the t law has larger variance and heavier tails. No clipping is applied. These are perturbation ranges conditional on assumed error laws, not calibrated posterior or confidence intervals. The small number of groups, unknown covariance, estimated SEMs, possible cell-composition changes and imperfect baseline proxy remain major uncertainties.

## Offline reproduction

[IN-SILICO SIMULATION] Use Python 3.12 with the versions in [requirements.txt](requirements.txt) and run in this directory.

```sh
mkdir -p .tmp .cache/mpl
export TMPDIR="$PWD/.tmp" MPLCONFIGDIR="$PWD/.cache/mpl" XDG_CACHE_HOME="$PWD/.cache"
export PYTHONDONTWRITEBYTECODE=1 OPENBLAS_NUM_THREADS=1
python run.py
python -m pytest -q -p no:cacheprovider
```

[IN-SILICO SIMULATION] The [tests](test_baseline.py) verify the contrasts, permutation count, all proxy constraints, independent quadratic and linear optimizations, withholding of outcomes, original solver and nested model predictions. The figure is supplied as 320 dpi PNG and SVG.

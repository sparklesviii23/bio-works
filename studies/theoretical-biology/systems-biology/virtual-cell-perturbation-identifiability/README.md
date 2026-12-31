# Exact Identifiability, Sample-Complexity Phase Transition & Optimal Combinatorial Design for Virtual-Cell Perturbation Prediction

**Author**  Pomirleanu Vlad-Andrei · December 2026

**Verification status**  Symbolic derivations and numerical checks apply under the assumptions stated in the paper. Empirical results come from public data and fitted models.

**Scope**  The original analysis includes 232,532 quality-filtered cells. Two additional human screens contribute 65,542 cells under separate inclusion rules.

[Paper](paper/virtual_cell_perturbation_identifiability.pdf) · [External validation](paper/external_validation.pdf) · [Threshold and prediction error supplement](paper/threshold_and_prediction_errors.pdf) · [Model diagnostics](paper/model_diagnostics.pdf) · [Pretraining trials](paper/pretraining_trials.pdf) · [Offline explorer](interactive/explorer.html) · [Revision notes](DESIGN_DECISIONS.md) · [Original protocol](PROTOCOL.md) · [Results](results)

## Summary

Measured single-gene responses can predict much of the response to a pair, even when they leave the underlying dynamics uncertain. The theory gives a crossover under specific assumptions. The counterexample rules out a **universal cell-count threshold** for improving on known single effects without additional assumptions. Changing how Geneformer represents a pair cut error in all five archived Norman splits. Across two additional human screens, the advantage of pretrained features depended on the dataset and how the output regression was fit.

## Independent screens (`[OBSERVED DATA]`)

The new analysis uses **178 held-out pairs** from [Wessels](https://doi.org/10.1038/s41592-022-01705-x) and [Replogle](https://doi.org/10.1038/s41587-020-0470-y). Each screen has its own five folds. A pair appears in one test fold and both component singles are available for training. The regressions were fit separately within each screen.

| Screen | Cells | Pairs | Measured singles | With scGPT | Frozen Geneformer | Frozen random |
|---|---:|---:|---:|---:|---:|---:|
| Wessels THP-1 | 29,561 | 142 | 5.2633 | 5.2699 | 7.746 | 7.958 |
| Replogle K562 | 35,981 | 36 | 2.4360 | 2.4401 | 4.862 | 4.711 |

Lower mean squared L2 error is better. Compare columns **within a screen and model family**. The first two fits predict the residual after calibrating a sum of measured single effects. The last two predict the full response from a frozen encoder using 15 control cells per screen. All four regressions use validation data for tuning. The static and frozen models use different penalty grids.

- **Static scGPT features.** Neither primary comparison improved. Across 20 alternative partitions of the same pairs, K562 improved in 16/20, averaging 2.4642 → 2.4514. None of 99 shuffled gene assignments matched that average. THP-1 improved in 3/20. The K562 result is exploratory and sensitive to the partition.
- **Measured pair features.** In a separate full-response regression on THP-1, products of measured single effects reduced loss from 5.1691 to 4.9295. The gain persisted in 20/20 additional partitions. Products of scGPT vectors gave 5.1691 on the primary split.
- **Frozen Geneformer pilot.** Pretrained weights beat random weights on both screens with the fixed regression penalty. After tuning, the advantage remained only on THP-1. Recombining single representations slightly increased error on both screens at the fixed penalty. The archived Norman improvement did not carry over to this setting.
- **Gene mapping.** The reconstructed Norman input mapping omitted 63 of 100 targets from background profiles. All 100 could still be inserted at prediction time. Excess error was largest for the seven pairs with both targets present. This association cannot identify the effect of restoring a gene.

### Which training effects repeated?

A compact network was trained from scratch on each panel. The same cells, starting weights and optimization settings were used for all four variants within a run. Each entry is test error averaged over held-out pairs and three seeds. The column labels describe how the network was trained.

| Panel | Pairs | Squared, visible | Squared, masked | Fourth power, visible | Fourth power, masked |
|---|---:|---:|---:|---:|---:|
| Dixit 0 h | 35 | 12.867 | 14.672 | 63.131 | 56.899 |
| Dixit 3 h | 18 | 11.209 | 12.791 | 38.752 | 33.524 |
| Adamson | 3 | 0.891 | 3.693 | 8.797 | 12.517 |

With squared loss, hiding gene labels increased error in all 56 pair-by-context comparisons after averaging seeds. Fourth-power training increased error at either visibility setting. Under fourth-power training, masking helped in both Dixit panels and hurt in Adamson. These 56 observations cover 40 distinct pairs. They describe the compact model and reuse panels from the original study.

**Full training was stopped.** Six runs completed 16 of 467,680 scheduled optimizer updates. None of the 30 planned fits completed. No full-budget performance estimate is available. The finished reduced experiments and frozen pilot remain separate.

[External results supplement](paper/external_validation.pdf) · [Methods and sources](SCALE_METHODS.md) · [Static features](results/module11_external_static.json) · [Frozen pilot](results/module11_frozen_pilot.json) · [Training effects](results/module11_external_factorial.json) · [Mapping audit](results/module11_alias.json) · [Input inventory](results/module11_inputs.json) · [Stopped runs](results/module11_training_snapshot.json)

## What did the matched Norman comparisons show?

**The way Geneformer represents a pair matters.** Hold the archived output regression fixed. Replace only the joint representation at query time with a scaled sum of its two single representations plus an offset. Estimate this mapping from training embeddings alone. Mean squared L2 falls from 14.035 to 7.263, improving all five splits. A calibrated sum of measured effects alone scores 6.807.

**The pretraining comparison depends on the readout.** Three matched starts on each split compare a historical 12-layer Geneformer checkpoint with fresh weights. These are new fits under a short condition-classification schedule. Lower test error is better.

| Full-response regression | Pretrained | Fresh initialization |
|---|---:|---:|
| Initial validation grid | 12.692 | 12.793 |
| Wider grid, including weaker penalties | 12.692 | 6.775 |

All 15 random-arm fits selected the weakest initial penalty. Extending both grids changed the ranking. The artificial zero control feature dominated the random model’s feature scale. Its share was under 1% in the archived Geneformer run, so this sensitivity does not explain the archived deficit. The short classifier training achieved low accuracy, and the five partitions share many observations. The analysis cannot predict how longer fine-tuning would change the comparison.

**Some learned features help, with little improvement beyond known single effects.** Adding a product of two pretrained scGPT gene vectors to a measured-feature regression changes loss from 5.8924 to 5.8846. Five of 99 shuffled assignments performed at least as well. A separate small neural network isolates the costs of masking gene labels and using a fourth-power objective. A frozen scBERT replay and reduced UCE-style predictor test additional mechanisms. Full checkpoint-specific effects for these other systems remain unresolved.

[Training methods](PRETRAINING_METHODS.md) · [Local comparison plan](PRETRAINING_PLAN.md) · [Matched results](results/module10_pretraining.json) · [Pair representations](results/module10_composition.json) · [Additional features](results/module10_incremental.json) · [Static scGPT](results/module10_static.json) · [Neural training](results/module10_factorial.json) · [scBERT](results/module10_scbert.json) · [Input trials](results/module10_adapters.json)

## Which conclusions held up?

- **Different stable systems can agree on every measured single perturbation.** The original construction produced 15 unstable second matrices. Shrinking those updates retained all 50 pairs. Both Jacobians now pass the stability check. The largest single-response discrepancy was 2.05e-15.
- **The crossover depends on the assumptions.** The simulated switch occurred at 44.42 replicates per coefficient against 44.44 predicted. In the Norman data, a bilinear correction lowered average prediction error at 7 of 7 sample sizes, including both sides of the old 36.5-cell estimate.
- **The additive baseline still led the published models on average.** It led in 14 of 14 matched model and metric comparisons. Individual wins depended on the metric. After Holm correction, 0 of 14 tests detected a difference in relative performance between higher- and lower-signal pairs at 5%.

## Follow-up · Can a cell count guarantee success?

**No universal count guarantees an advantage on a new pair.** Two systems can produce identical training observations, even with unlimited replicates. The hidden interaction can point in opposite directions in those systems. Any rule that changes the known additive prediction with positive probability incurs extra expected squared error in at least one of those systems. For the fixed transfer rule in the [derivation](paper/threshold_and_prediction_errors.pdf), identical training conditions permit a switch at any specified count of at least one, or no switch at all.

## Follow-up · Where do the published predictions lose accuracy?

The [archived expression vectors](https://zenodo.org/records/16092690) reproduce both published scores for all 2,480 validation and test entries for seven candidates and additive. The comparison below uses mean **squared** L2 error on 1,000 genes with 155 test rows per method (97 distinct pairs). The signal audit in section 3 requires extra matching and uses mean L2. Smaller values are better within each comparison.

| Model | Raw | Best offset and scale | Measured singles + model interaction | Calibrated additive + model |
|---|---:|---:|---:|---:|
| geneformer | 14.035 | 11.203 | 13.432 | 6.922 |
| gears | 18.716 | 15.020 | 11.752 | 7.001 |
| scbert | 21.682 | 19.312 | 8.951 | 6.931 |
| uce | 21.684 | 19.202 | 8.941 | 6.922 |
| scfoundation | 24.503 | 16.573 | 16.606 | 6.936 |
| scgpt | 25.187 | 18.363 | 9.425 | 6.918 |
| cpa | 159.129 | 19.305 | 29.479 | 6.917 |

- **Offset and scale alone leave a gap.** Even fitting a separate offset per gene and one global slope directly to test outcomes leaves each model above the raw additive mean of 8.951. This is an optimistic lower bound restricted to that adjustment. The ordering persists after excluding directly perturbed genes and on 5,000 genes.
- **The model matters.** Replacing scGPT's single responses with measured effects cuts squared loss by 62.6%. Adding its remaining interaction still increases error over addition. Geneformer has a different failure pattern. Changing the final ridge penalty under the documented linear readout reduces loss from 14.035 to 11.955 with validation-only selection. Archived scBERT and UCE outputs are almost constant and fail the numerical checks for this decoder calculation.
- **Use a calibrated control.** The final column adds one model slope to an additive slope and gene offsets, all fitted on validation pairs. Calibrated additive alone scores 6.912. Small differences depend on the gene panel. The analysis locates errors in the outputs. The causal roles of pretraining and architecture remain open.

[Follow-up methods](FOLLOWUP_METHODS.md) · [Simulation](results/module7_threshold.json) · [All comparisons](results/module8_prediction_errors.json) · [Per-pair losses](data/norman_output_interventions.csv) · [Figure](figures/F7_transfer_and_prediction_errors.pdf)

## Follow-up · What changes the result?

Geneformer predicted each of the 95 matched pairs more accurately when that pair was in training. Mean squared L2 was 1.138 for those training predictions and 13.742 when the same pairs were held out. The following controlled comparisons use all 155 test rows. A calibrated baseline fits a common scale and a separate offset per gene on the 62 training doubles in each split. The earlier table uses validation pairs for calibration.

| Readout or reference | Test loss |
|---|---:|
| Original Geneformer | 14.035 |
| Add measured single effects | 8.951 |
| Calibrate the sum on training doubles | 6.807 |
| Geneformer predicting deviations from the calibrated sum, original penalty | 7.818 |
| Same model, penalty chosen on validation pairs | 6.285 |
| Same residual task, binary gene identities | 6.031 |
| Same residual task, measured single effects | 5.892 |

Keeping the Geneformer representation fixed and changing the last prediction step reverses the deficit to raw addition. The tuned residual model improves on calibrated addition in all five overlapping splits. Both simple feature sets score better on average. These comparisons change the information used directly at prediction time and do not isolate pretraining.

scBERT and UCE give almost constant predictions even on training pairs. The reported ridge fits imply severe shrinkage under explicit numerical tolerances. The input audit also finds that scBERT averages 100 rows after filling three and that UCE’s reference conversion discards many positive target values. Tests of scGPT’s training masks and scFoundation’s fourth-power objective appear in the [diagnostic supplement](paper/model_diagnostics.pdf). The earlier output and input diagnostics used frozen outputs. The later matched comparisons above include new neural fits.

[Analysis methods and original code links](MODEL_DIAGNOSTICS.md) · [All results](results/module9_readout_interventions.json) · [Pair losses](data/norman_readout_losses.csv) · [Inputs](data/norman_input_checks.json) · [Objective](data/norman_objective_checks.json) · [Figure](figures/F8_model_diagnostics.pdf)

## 1. Identifiability and the conditional crossover

For a stable linear system with input matrix U of deficient row rank, a nonzero row orthogonal to U allows a small rank-one change to the inverse Jacobian without changing its action on U. Stability persists for sufficiently small changes. With dimensions 6–30, the largest real part of any final eigenvalue was -0.828 (required below −0.1). In a **separate** nonlinear example, a mixed term with coefficient 1.5 vanishes along every coordinate axis but changes a joint response. Linear superposition alone cannot distinguish the two linear systems using combinations of the same inputs.

For the orthogonal regression example, the small model has risk E² + d₁σ²/m and the large model has risk B² + d₂σ²/m. With d₂ > d₁, a positive crossing requires E² > B² and occurs at **m∗ = (d₂ − d₁)σ² / (E² − B²)**. Here d₁ = 5, d₂ = 25, σ² = 1.0, E² = 0.5 and B² = 0.05. Across 20,000 draws per size, the held-out loss difference changed sign between 44 and 45. These symbolic and numerical checks support a conditional example. No general spectral cutoff follows.

## 2. Can single-gene responses predict a new pair?

The original test used incompatible targets and overlapping samples. The revision compares two predictions for the **same held-out joint expression shift**. The additive prediction sums the two measured single responses. The second method learns a correction from other pairs using rank-10 single-response embeddings and a symmetric bilinear ridge regression (penalty 2).

The 5-fold split withholds whole pairs. Each of 10 repeats uses the same folds and nested samples across sizes. The fixed panel includes 83 pairs and 92 single perturbations with at least 200 cells per group. Disjoint controls select the 1,500 readouts, supply the training reference (4m controls) and supply the test reference. Both methods predict from known singles. The target uses all cells of each held-out double.

| Cells per training arm | Additive MSE | Bilinear MSE | Bilinear − additive | SD of difference | Repeats favoring bilinear |
|---:|---:|---:|---:|---:|---:|
| 10 | 0.063732 | 0.046353 | -0.017379 | 0.001758 | 10/10 |
| 25 | 0.029482 | 0.021951 | -0.007530 | 0.000637 | 10/10 |
| 36 | 0.022026 | 0.016620 | -0.005405 | 0.000545 | 10/10 |
| 37 | 0.021515 | 0.016302 | -0.005214 | 0.000548 | 10/10 |
| 50 | 0.017526 | 0.013331 | -0.004196 | 0.000375 | 10/10 |
| 100 | 0.011760 | 0.008809 | -0.002950 | 0.000357 | 10/10 |
| 200 | 0.008775 | 0.006552 | -0.002223 | 0.000273 | 10/10 |

Repeats describe variability within one dataset. The 36.5 estimate came from a different pooled panel of 126 pairs and 1,570 readouts. There is no observed reversal here. These data cannot locate a threshold outside the measured grid or isolate the source of the gain.

## 3. Published model results by interaction signal

The [Ahlmann-Eltze et al. workbooks](https://www.nature.com/articles/s41592-025-02772-6) supply held-out scores. Matching both metrics for all methods gives 148 pair–seed combinations across 93 pairs. Each pair gets equal weight after averaging its matched seeds. The split uses the median observed squared interaction divided by estimated sampling noise (2.758, 46 below and 47 at or above). The models were evaluated from published scores without retraining.

Positive gains favor the candidate. Pearson Δ is a correlation (model minus additive), while L2 measures error (additive minus model). Matched additive means were 0.8883 and 2.7102, respectively. Wins count higher-signal pairs. Each adjusted p tests **high minus low gain** using a two-sided Welch test and Holm correction across all 14 comparisons.

| Model | Pearson low | Pearson high | Wins | Adj. p | L2 low | L2 high | Wins | Adj. p |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Geneformer | -0.097 | -0.131 | 5/47 | 1.000 | -0.839 | -0.480 | 14/47 | 1.000 |
| scGPT | -0.338 | -0.385 | 0/47 | 1.000 | -2.202 | -1.522 | 9/47 | 0.220 |
| scFoundation | -0.334 | -0.375 | 0/47 | 1.000 | -2.183 | -1.879 | 2/47 | 1.000 |
| scBERT | -0.265 | -0.307 | 0/47 | 1.000 | -1.954 | -1.208 | 11/47 | 0.146 |
| UCE | -0.265 | -0.307 | 0/47 | 1.000 | -1.955 | -1.208 | 11/47 | 0.146 |
| GEARS | -0.243 | -0.279 | 0/47 | 1.000 | -1.542 | -0.966 | 11/47 | 0.207 |
| CPA | -0.742 | -0.740 | 0/47 | 1.000 | -9.893 | -8.902 | 0/47 | 0.146 |

The smallest adjusted p was 0.146. The signal split uses outcomes and pairs can share genes and controls. These exploratory comparisons cannot rule out subgroup differences or identify why any model trails additive. [Pair scores](data/norman_matched_benchmark.csv) · [Statistics and pointwise 95% intervals](results/module6_foundation_models_audit.json)

## 4. Cohorts, dispersion and time

| Cohort | Species | QC cells | Singles | Effective rank | Top 10 variance | Median dispersion | Dropout MAE |
|---|---|---:|---:|---:|---:|---:|---:|
| Norman 2019 (K562) | Human | 90,910 | 104 | 3.08 | 82.5% | 0.204 | 0.0048 |
| Adamson UPR (K562) | Human | 50,440 | 83 | 2.63 | 86.8% | 0.242 | — |
| Dixit K562 7d | Human | 28,034 | 10 | 3.75 | 100.0% | 0.277 | 0.0111 |
| Dixit K562 13d | Human | 15,849 | 10 | 4.65 | 100.0% | 0.342 | 0.0098 |
| Dixit DC 0h | Mouse | 16,338 | 24 | 6.85 | 82.7% | 0.936 | 0.0170 |
| Dixit DC 3h LPS | Mouse | 17,467 | 24 | 6.81 | 82.8% | 0.803 | 0.0192 |

The separate Adamson interaction panel adds 13,494 cells. A dash means no reported error. Under a thinned negative binomial model the relative variance is 1/(qμ) + α. Independent arms of equal variance with effectively known controls give 3× and 7× the single-arm variance for second- and third-order contrasts. The Adamson three-way squared contrast was 1.01× the estimated noise contribution.

For the pooled 126-pair Norman analysis, additive predictions accounted for 73.8% of joint-shift energy. An estimated 19.4% remained above sampling noise (6.7% of total energy). Median interaction-to-noise ratio was 2.77.

Transient responses separated 50 simulated pairs with matching steady-state responses. In Dixit, median response rotation was 79.9° for mouse dendritic cells and 81.9° for human K562. Differences across time alone cannot identify a unique dynamical system.

## 5. Selecting training pairs and testing biological priors

The log-determinant design check found 0 violations of diminishing returns in 500 numerical trials. The design criterion concerns information gain. Its prediction performance is a separate empirical question. The table shows reduction in interaction MSE relative to zero correction over 50 splits with 40 common test pairs each. Splits overlap, so paired p values are descriptive.

| Budget | D-optimal | Correlation | Top magnitude | Unit norm | Random | Difference | Win rate | Paired p |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 10 | +14.26% | +0.370 | +13.98% | +0.76% | +5.58% | +8.68 pp | 82% | 4.70e-06 |
| 15 | +15.71% | +0.389 | +15.70% | +2.20% | +6.46% | +9.25 pp | 78% | 7.39e-07 |
| 20 | +16.60% | +0.401 | +16.00% | +3.56% | +8.84% | +7.76 pp | 82% | 6.96e-07 |
| 25 | +16.90% | +0.407 | +16.51% | +5.74% | +11.76% | +5.14 pp | 74% | 9.23e-05 |
| 35 | +18.15% | +0.421 | +17.28% | +10.69% | +14.70% | +3.45 pp | 68% | 0.002 |
| 50 | +19.57% | +0.437 | +18.89% | +15.03% | +17.97% | +1.60 pp | 70% | 0.008 |
| 65 | +20.12% | +0.444 | +20.03% | +16.84% | +18.94% | +1.19 pp | 68% | 0.004 |

The fixed STRING v12 and Reactome snapshots contained 830 edges and 52 pathways. Interaction signal enrichment tests gave p = 0.859 and 0.932. In leave-one-pair-out comparisons, RNA alone reduced MSE by 23.48%, priors alone by 2.73% and the best combined setting by 20.42%. At a training budget of 25, D-optimal RNA reduced test MSE by 17.26% versus 13.33% with added priors.

## Key Artifacts

- [Manuscript](paper/virtual_cell_perturbation_identifiability.pdf) and [LaTeX source](paper/virtual_cell_perturbation_identifiability.tex)
- [External validation](paper/external_validation.pdf), [LaTeX source](paper/external_validation.tex) and [cross-screen figure](figures/F10_external_validation.pdf)
- [Threshold and prediction errors](paper/threshold_and_prediction_errors.pdf), [model diagnostics](paper/model_diagnostics.pdf) and [pretraining trials](paper/pretraining_trials.pdf)
- [Offline explorer](interactive/explorer.html), [analysis code](src), [results](results) and [tests](tests)

## Reproduction

Run from the study directory with Python 3.12, curl, Tectonic and network access. The default build uses versioned summaries, prediction moments and saved comparisons. It checks the published workbooks, rebuilds the analyses, paper, supplements and explorer, then runs the tests and [audit](audit/independent_verify.py). It leaves full training off. The [external methods](SCALE_METHODS.md) describe how to reproduce the additional screens separately.

```sh
python3.12 -m venv .cache/env
.cache/env/bin/python -m pip install -r requirements.txt
PYTHON=.cache/env/bin/python ./run.sh
```

To repeat the reduced Norman neural experiments, install `requirements-neural.txt` in the same environment and add `--refresh-neural`. This also regenerates the frozen scBERT and input trials and the static scGPT table. The default uses stored neural training results and validation paths.

For a rebuild from archived model predictions, add `--refresh-predictions`. This requires Rscript with base R, downloads the checksum-verified 1.64 GB prediction archive and a 614 MB cell archive on first use and regenerates the compact comparison files. Allow about 6 GB free for files and extraction. It can be combined with `--refresh-geo`. The prediction refresh alone requires no model checkpoints.

For the full cell-level analysis, use `PYTHON=.cache/env/bin/python ./run.sh --refresh-geo`. This also downloads several GB of GEO inputs and repeats the pair holdout. Sources include [Norman](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE133344), [Adamson interaction](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM2406677), [Adamson UPR](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM2406681) and [Dixit](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE90063).

[F1](figures/F1_identifiability_and_phase_transition_theory.pdf) · [F2](figures/F2_spectral_rank_and_bursting_floor.pdf) · [F3](figures/F3_subsampling_phase_transition_and_3way_epistasis.pdf) · [F4](figures/F4_d_optimal_combinatorial_design_benchmark.pdf) · [F5](figures/F5_cross_lineage_and_timeseries_theorem5.pdf) · [F6](figures/F6_multimodal_priors_and_foundation_models.pdf)

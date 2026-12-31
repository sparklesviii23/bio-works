# Revision notes

The original analysis is preserved at [216941c](https://github.com/sparklesviii23/bio-works/commit/216941c69a15c8b438a06fadaf89f6736d9ed28d). This correction is post hoc. The original protocol remains visible so readers can compare the hypotheses with the rerun.

## 1. Stability and non-uniqueness

The earlier equilibrium check tested only the first Jacobian. With the original seed, 15 of 50 second Jacobians were unstable. Both matrices now need a largest real part of their eigenvalues below −0.1. The original direction stays fixed while the update shrinks by a factor of two until this condition holds. Failure, degeneracy and mismatched responses halt the check. The transient experiment uses the same guard. The JSON files preserve the original and final stability statistics for each pair.

A separate quadratic example uses a stable negative identity Jacobian. The earlier calculation set the single error to zero and doubled the mixed Hessian entry. The revision evaluates the actual tensor on every axis and the combined input. A symmetric entry of 1.5 gives a mixed coefficient of 1.5 after the Taylor factor of one half. This example and the linear nullspace calculation answer different questions.

## 2. Crossover and prediction

The original synthetic regression evaluated in-sample fitted values. It omitted the large model's residual bias and used a per-row noise normalization inconsistent with the risk equation. It favored the larger fit at every tested size. The replacement is an explicit orthogonal-series experiment. Gaussian coefficient estimates have variance 1/m. The smaller and larger fits omit squared signal 0.50 and 0.05 respectively. Their predictions are evaluated against the same noiseless signal on a separate orthonormal grid. The simulation tests the stated assumptions only. It cannot certify a universal spectral gate or a cell count.

The original Norman subsampling compared two different losses. One used observed double outcomes to estimate their own interactions, and its reference included those sampled cells. The replacement uses five-fold cross-validation over whole pairs. Only singles supply the features. A ridge regression of training-pair residuals gives a bilinear correction to the same additive prediction. Held-out pair labels appear only in scoring. Both methods have access to the same training data, although the additive rule ignores training doubles. This is generalization to new pairs of known singles.

The seven sample sizes use the same 83 pairs with at least 200 cells per required group. Within each repeat, the folds and nested subsamples are shared across sizes. The ten repeats describe sampling variation on one dataset. The 1,500 readouts are selected from a dedicated control partition. Two other disjoint control partitions serve fitting and evaluation. The original 126-pair analysis uses its existing pooled panel. Its 36.5-cell plug-in value uses different assumptions, pair counts and readouts, so the new analysis tests for a reversal around that value without treating it as a matched forecast.

## 3. Published-model comparison

The audit downloads the original [Nature Methods workbooks](https://www.nature.com/articles/s41592-025-02772-6) and filters to test rows. The raw workbook column named r2_delta represents Pearson delta. It is a correlation. For L2, smaller errors win. The matched comparison requires both metrics for all seven candidates and the additive baseline on the same pair and seed. Seeds are averaged within each pair before scoring. The matched mean can differ from the mean across all test rows.

The median split uses squared observed interaction divided by estimated sampling noise, including control uncertainty. That ratio uses observed outcomes and therefore describes a retrospective subgroup. The high-minus-low contrast tests a different hypothesis from whether a model trails additive within the high group. Two-sided Welch tests use one gain per pair and Holm adjustment over seven models and two metrics. The retained 95% intervals are pointwise. Shared genes, controls and training splits can induce dependence across pairs. Interpret the tests as exploratory. The workbook audit uses the published scores directly. Later neural experiments have separate training budgets.

## 4. Reproducibility

A full raw rerun uses the original normalization and group filters on GEO data. Normalized summaries use log1p counts per 10,000, while dispersion uses raw counts. The STRING and Reactome snapshots stay fixed to isolate the effect of the analytical changes. Standard runs load the versioned summaries, recompute the reports and statistical checks and retrieve the source workbooks. A full GEO refresh also recomputes the raw-cell cross-validation. Input checks, individual differences and aggregate statistics remain available in data/ and results/.

The [follow-up analysis](FOLLOWUP_METHODS.md) adds an explicit counterexample and compares model outputs at the level of expression vectors. The historical protocol predates these checks. The published-score audit and the prediction-vector comparison have different denominators and loss functions.

## 5. Independent screens and training scope

The [external comparison](paper/external_validation.pdf) evaluates matched methods within two further screens. The Wessels and Replogle tests use disjoint test folds, with 142 and 36 eligible pairs respectively. Both singles remain available. Alternative partitions reuse the same data and are exploratory. Rounded results appear in the paper. The [methods](SCALE_METHODS.md) identify all primary, sensitivity and control analyses.

The frozen Geneformer pilot uses one initialization per arm and 15 control cells per screen. The compact model experiment uses 56 pair observations across 40 distinct pair labels. [The training snapshot](results/module11_training_snapshot.json) records the six incomplete full-budget starts. No stopped run contributes a prediction. Rebuilding the reports leaves the full training queue off.

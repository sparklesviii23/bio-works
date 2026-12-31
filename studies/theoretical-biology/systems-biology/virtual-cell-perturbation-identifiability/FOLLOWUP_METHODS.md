# Follow-up plan and interpretation

This extension is exploratory. The earlier score tables and the source paper were already known. The following comparisons were chosen before examining the full prediction-vector results. No claim of preregistration or priority is intended.

## Universal threshold

The target claim is a finite number of cells per training arm above which nonlinear prediction must have lower expected squared error than the additive rule on a new pair, uniformly over interaction systems. A single fixed learning rule and two compatible systems with opposite rankings suffice to test that claim. Keep the entire training distribution, measured singles, noise and magnitude of the hidden interaction fixed. Vary only the direction of that interaction. Check the calculation analytically and with independent simulated prediction errors. The test addresses generalization across pairs. It does not impose a common coefficient across pairs in the true system.

## Why published predictions lose

Use the [archived predictions](https://zenodo.org/records/16092690), [analysis notebook](https://github.com/const-ae/linear_perturbation_prediction-Paper/blob/main/notebooks/double_perturbation_analysis.Rmd) and [source workbook](https://www.nature.com/articles/s41592-025-02772-6). Match each method, seed and pair and reproduce both published L2 and Pearson change scores on the 1,000 most expressed control genes. Use all test rows for the main analysis, then check the earlier signal-matched subset with equal pair weights. No signal estimate is needed to measure prediction error. Each split uses only its own validation rows for fitted adjustments. Repeated pairs and training sets overlap across splits. Report fold consistency and descriptive effects, without treating rows as independent trials.

- Compare mean **squared L2** loss for exact error accounting. This places extra weight on large errors. Also check mean L2. Pearson change remains a separate criterion.
- Within each split, remove each gene's mean across test pairs. Separate error into the shared mean offset, the cost of a wrong global scale and the residual after the best common rescaling of the centered prediction. This last quantity evaluates how well predictions track which pair changed. It includes noise. The best fit uses test outcomes solely for a lower bound on loss in this limited adjustment class.
- For each model with single and control outputs, keep its joint interaction contrast and substitute measured single effects. Contrast this with raw predictions and a purely additive prediction. This diagnostic can separate errors in the single-response component from the usefulness of the interaction contrast. The components can cancel. Single responses may be in-sample, and these contrasts need not be internal model components.
- Estimate a global additive shrinkage factor on validation data. Check whether a model's joint prediction or its interaction contrast helps beyond rescaled additive when coefficients are fit on validation pairs. Compare with simple shrinkage of the raw model's departure from additive. Use the same frozen coefficients for the corresponding test split.
- A change in the prediction errors after these transformations identifies an output-level failure mode. Causal explanations involving architecture, training objectives, optimization, or pretraining require controlled retraining. The benchmark includes seven methods with different training procedures and only a subset are foundation models.

## Additional sensitivity analyses

The following checks were added after seeing the primary vector results.

1. Repeat the analysis on the first 1,000 control-ranked genes after removing all directly targeted genes (993 remain). Also repeat it on the first 5,000 control-ranked genes. Squared L2 sums squared gene errors, so losses should only be compared within a panel.
2. Check three adapters that use a linear ridge decoder in the original [Geneformer](https://github.com/const-ae/linear_perturbation_prediction-Paper/blob/main/benchmark/src/run_geneformer.py), [scBERT](https://github.com/const-ae/linear_perturbation_prediction-Paper/blob/main/benchmark/src/run_scbert.py) and [UCE](https://github.com/const-ae/linear_perturbation_prediction-Paper/blob/main/benchmark/src/run_uce.py) benchmark code. Inspecting the first split informed this sensitivity analysis. The algebra and validity checks appear in the [supplement](paper/threshold_and_prediction_errors.pdf). Only the Geneformer outputs support a stable reconstruction. This analysis changes the final ridge penalty algebraically, with the embedding fixed. The original implementation and preprocessing matter. Other implementations may give different results.
3. The dataset includes validation and test scores for 31 pairs in each partition per seed. The 163 training conditions include the control. Archive labels were checked against the first source workbook. All seven candidate methods and the additive score are required on the same pair and seed. The no-change reference is excluded from that count.
4. Earlier work examined output variation in [Extended Data Fig. 7](https://www.nature.com/articles/s41592-025-02772-6) and [pair-specific response compression](https://doi.org/10.64898/2026.08.21.746243). [Calibrated metrics can change rankings](https://www.nature.com/articles/s41587-026-03307-w). This reanalysis is limited to the specified archive and loss.

## Reproducible files

The versioned NPZ contains inner products of observed changes, additive changes, model changes and model second differences. It also contains cross-products of split means and directly centered profiles. These suffice for all linear interventions and squared errors. The model contrast uses its own control prediction. The remaining expressions use observed control as the reference. The decoder grid is recorded separately with its reconstruction diagnostics. Full input checksums are in [the source manifest](data/norman_prediction_sources.json).

On the archived data, run `PYTHON=.cache/env/bin/python ./run.sh --refresh-predictions`. The script uses Rscript for the original RDS files and Python for the calculations. Normal runs use the compact files. Decimal rounding in the per-pair export occurs after analysis.

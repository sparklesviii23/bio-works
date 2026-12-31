# Independent screens and the full training budget

[Study overview](README.md) · [Earlier pretraining tests](PRETRAINING_METHODS.md) · [Model diagnostics](MODEL_DIAGNOSTICS.md)

**Full Geneformer training stopped after 16 of 467,680 planned optimizer updates. Zero of 30 fits finished.** The completed comparisons cover static gene embeddings, a frozen encoder pilot, a small neural network and a mapping audit. None measures performance after full fine-tuning.

Module 11 asks which findings from Norman transfer to other screens. Each screen supplies its own training examples. The tests hold out combinations of genes whose individual effects are available. They do not measure prediction for unseen genes or transfer of a fitted model to a new cell type.

## Two human screens with measured single effects

[Wessels et al.](https://doi.org/10.1038/s41592-022-01705-x) reported CaRPool-seq in THP-1 cells. [Replogle et al.](https://doi.org/10.1038/s41587-020-0470-y) reported direct-capture Perturb-seq in K562 cells. The [static results](results/module11_external_static.json) include source URLs, file hashes, fold sizes, selected penalties and control draws.

| Public data | Retained cells | Control cells | Single genes | Eligible pairs | Pairs per test fold |
|---|---:|---:|---:|---:|---:|
| [Wessels THP-1](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE213957) | 29,561 | 424 | 25 | 142 | 28–29 |
| [Replogle K562](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM4367984) | 35,981 | 4,563 | 26 | 36 | 7–8 |

Use the published assignments. Pool alternate labels for the same Ensembl identifier before splitting Replogle pairs. Match the legacy Wessels symbol VPRBP to [DCAF1](https://www.ncbi.nlm.nih.gov/gene/9730). Require at least 20 cells for each pair and each constituent single. Retain the controls and participating singles. Normalize each cell to 10,000 counts across RNA features, apply log1p, then average within condition. Raw RNA totals in THP-1 matched the metadata or exceeded them by up to four counts per cell. The analysis uses the raw totals throughout.

Rank genes by mean expression across the control and single-condition means. The primary panel contains the top 1,000. Sensitivities remove assayed targets from that panel or include all RNA features. The static and frozen analyses share the primary panel and pair assignments.

Shuffle the sorted unordered pairs with seed 20261231. In each of five rotations, reserve one block for testing and the next for validation. Fit on the other three blocks plus every eligible single and control. Each pair enters the test set once. The score is mean squared L2 error, the sum of squared gene errors averaged across pairs. Lower is better. Unequal folds contribute in proportion to their pair counts. Compare scores within a screen and panel.

## What static scGPT features add

The [whole-human scGPT checkpoint](https://github.com/bowang-lab/scGPT#pretrained-scgpt-model-zoo) covers all eligible symbols. The [static extraction](https://github.com/const-ae/linear_perturbation_prediction-Paper/blob/bfa6eeea2bd145a1af2ec0127a2e808cc38456a9/benchmark/src/extract_gene_embedding_scgpt.py) applies the learned layer normalization to each 512-dimensional gene vector. The contextual transformer is outside this comparison.

Additive prediction sums the two measured changes from control. Calibration fits one slope and a separate offset per output gene on training pairs. Ridge regression can predict the full response or correct the calibrated residual. The comparison below starts with measured single effects as features. It then adds symmetric products of the two scGPT vectors, centered on training pairs and set to zero for singles and control. A product can contain a contribution from the common gene vector. The separate centered-tensor check removes that vector before forming products.

| Screen | Additive | Calibrated | Measured ridge on residuals | With scGPT products | Shuffles at least as good |
|---|---:|---:|---:|---:|---:|
| THP-1 | 18.9915 | 9.4657 | 5.2633 | 5.2699 | 85 of 99 |
| K562 | 4.5417 | 2.5478 | 2.4360 | 2.4401 | 44 of 99 |

[The static analysis](src/external_static.py) matches training kernel traces. Validation jointly selects one of 33 ridge penalties from 0.001 to 100,000 and a product weight from 0, 0.01, 0.03, 0.10, 0.25, 0.50, 0.75, 0.90 or 1. Zero retains measured features alone. Controls include binary identities, 99 shuffled assignments of trained vectors and 99 freshly initialized normalized tables. Each draw stays fixed across folds and receives the same tuning procedure.

Neither primary comparison improved. A **post hoc sensitivity** repeated the comparison over 20 further partitions, seeds 0 through 19. In K562 the mean fell from 2.4642 to 2.4514, with gains in 16 partitions. None of the 99 fixed shuffles matched that average. In THP-1 the mean rose from 5.2894 to 5.2924, with gains in three partitions. Repartitioning reuses the same pairs. The K562 signal is small and sensitive to the split.

A second sensitivity predicted full responses directly. Adding scGPT products left the primary THP-1 score at 5.1691 and increased K562 error from 2.2732 to 2.2930. In THP-1, products of measured effects reduced error to 4.9295 and improved all 20 additional partitions. This result concerns the choice of features. It cannot separate the effects of pretraining and the downstream architecture in the original benchmark.

## Frozen Geneformer pilot

The [15-control pilot](results/module11_frozen_pilot.json) compares the [historical 12-layer checkpoint](https://huggingface.co/ctheodoris/Geneformer/tree/01d3ea8993c2a49704375d7ee6175210cfa33f11/gf-12L-95M-i4096) with one fresh initialization, seed 42. For each screen, sample 150 controls, sort by descending token length and take the sixth control in each block of ten. Both arms use those same 15 cells.

[Inference](src/full_query.py) removes target tokens present in each ranked control sequence. Identical deletion queries within a cell share a forward pass. This requires 412 distinct passes per arm for THP-1 and 318 for K562. Average the final 512-dimensional classification-token vectors by condition and set the control vector to zero. The encoder stays frozen.

| Screen | Encoder | Fixed ridge | Tuned ridge | Calibrated residual | Measured residual | Prediction mixture |
|---|---|---:|---:|---:|---:|---:|
| THP-1 | Pretrained | 18.8312 | 7.7459 | 6.5319 | 5.2633 | 5.2628 |
| THP-1 | Random | 19.5837 | 7.9577 | 6.6304 | 5.2633 | 5.2631 |
| K562 | Pretrained | 5.2561 | 4.8621 | 2.5447 | 2.4364 | 2.4429 |
| K562 | Random | 5.4609 | 4.7111 | 2.5295 | 2.4364 | 2.4449 |

[Scoring](src/full_scores.py) uses penalty 1 on unscaled features for fixed ridge. Recomposition replaces the pair vector with a scaled sum of single vectors plus an offset fitted on training pairs. Tuned fits normalize the training trace and search 57 penalties from 1e-9 to 1e5. The last column blends separately tuned residual predictions with a validation-selected weight between zero and one. The static comparison instead mixes kernels before fitting. Different penalty ranges can change the measured reference slightly.

The pretrained encoder led at the fixed penalty, but tuning reversed the K562 ordering. The mixture changed the THP-1 measured score by less than 0.001. One initialization and one control panel give limited information about variability. The 150-control frozen comparison remains incomplete.

## Masking and loss functions in a small network

The [four-arm experiment](results/module11_external_factorial.json) trains from scratch in each cohort using the [Norman training recipe](src/neural_factorial.py). The sources are [Dixit mouse dendritic cells](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE90063) and [Adamson K562 cells](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM2406677). The published Dixit K562 dictionaries at days 7 and 13 supplied no eligible double assignments. The two dendritic-cell time points share pair labels. The 56 pair observations across cohorts cover 40 distinct labels.

Require positive RNA totals and at least 40 cells per eligible control, single or pair. Rank 1,000 output genes by control expression alone after log1p normalization to 10,000 counts. The [assignment and scoring code](src/external_factorial.py) uses disjoint five-fold pair tests for Dixit and leaves one pair out for Adamson. Fold seed 479 fixes the partitions. The training settings carry over without validation tuning.

| Cohort | Pairs | Squared, masked | Squared, retained | Fourth power, masked | Fourth power, retained | Additive |
|---|---:|---:|---:|---:|---:|---:|
| Dixit, 0 h | 35 | 14.672 | 12.867 | 56.899 | 63.131 | 16.034 |
| Dixit, 3 h | 18 | 12.791 | 11.209 | 33.524 | 38.752 | 12.533 |
| Adamson | 3 | 3.694 | 0.891 | 12.517 | 8.797 | 0.657 |

A 32-unit tanh network predicts expression changes from binary condition flags. Within each start, the four arms share initial weights, cell order and supervised outputs. Each mask samples 1,536 of 19,264 virtual gene positions without replacement. Masked inputs lose both flags in 84.86% of training pair exposures. Retained inputs always keep the flags. All arms receive full flags at test. Training uses 15 epochs of Adam with cosine decay from 0.003, eight groups of up to 64 cells per update and seeds 31, 47 and 83.

With squared loss, retaining flags reduced seed-averaged error in all 56 pair observations. With fourth-power loss, retaining flags increased mean error at both Dixit time points. Fourth-power training increased mean squared test error in all three cohorts at either visibility setting. The three Adamson pairs warrant particular caution. Additional runs withhold every pair, match roughly 2,000 updates with one seed or lower the Dixit pair threshold to 20 cells. These interventions isolate training choices in this reduced network. Their sizes need not transfer to a pretrained transformer.

## Norman alias audit

The [published runner](https://github.com/const-ae/linear_perturbation_prediction-Paper/blob/bfa6eeea2bd145a1af2ec0127a2e808cc38456a9/benchmark/src/run_geneformer.py) removes duplicate Ensembl identifiers from the mapping dictionary before joining expression symbols. In the reconstruction, 18,876 distinct vocabulary matches before filtering become 7,834 background tokens. Of 100 targets, 63 are absent from this background. All 100 remain available for explicit insertion in a query.

The [alias audit](results/module11_alias.json) uses the [archived Norman predictions](https://zenodo.org/records/16092690). Average the 155 test appearances within each of 97 distinct pairs. For pairs with zero, one or two absent background targets, mean excess error over calibrated additive is 20.004, 7.084 and 4.919, respectively. The corresponding groups contain 7, 46 and 44 pairs. The trend runs opposite to the prediction that more missing targets increase the deficit.

The [audit code](src/alias_check.py) checks 20,000 gene-level relabelings, covariate adjustment, shared partners, omission of individual genes and an output panel excluding assayed targets. A trend fitted on each validation fold reduces test mean squared error for forecasting the excess by 4.2% relative to the validation mean. The corresponding reduction for forecasting the benefit of recomposing pairs from single vectors is 7.0%. Both figures concern error forecasts. Gene identities and missingness are confounded. The effect of restoring a background token remains unmeasured.

## Full training inventory and stop point

The [input inventory](results/module11_inputs.json) covers ranked RNA sequences capped at 4,094 genes plus two boundary tokens. [Norman preparation](src/full_inputs.py) uses the [processed expression archive](https://ndownloader.figshare.com/files/44477939). [External preparation](src/full_external.py) checks raw cell barcodes against the expression analysis. Neither preparation trains a model.

| Dataset | Processed cells | Median tokens | Planned updates, both arms | Recorded updates, pretrained + random |
|---|---:|---:|---:|---:|
| Norman | 84,143 | 1,044 | 276,200 | 6 + 6 |
| Replogle | 35,981 | 3,139 | 80,280 | 1 + 1 |
| Wessels | 29,561 | 2,764 | 111,200 | 1 + 1 |
| Total | 149,685 | | 467,680 | 16 |

Only fold 1 started in each arm of each dataset. The [training snapshot](results/module11_training_snapshot.json) records six starts, each stopped before a complete epoch. The inventory records the planned schedule. The local checkpoint files remain outside the repository. No completed full-fit score exists.

The [planned classifier comparison](src/full_train.py) restricts cells to outer training conditions, caps each class at 300 and splits those cells approximately 80% for training, 10% for validation and 10% reserved. Some query controls also occur in the classifier training set. The inventory lists that overlap per fold. Outer validation and test pairs remain excluded.

Each of five folds per dataset pairs a pretrained start with a random start. Both freeze the first two encoder blocks. The schedule uses seed 42, ten epochs, effective batch size 12, AdamW, initial learning rate 0.00005 and linear decay. Each arm budgets ten times the ceiling of training cells divided by 12. Scoring requires the lowest-validation-loss encoder after all epochs and a complete 150-control query panel. The [summary checks](src/scale_summary.py) reject partial or mismatched fits.

## Reproduction

Run from the study directory with Python 3.12, curl and a POSIX environment. The [neural requirements](requirements-neural.txt) include the base dependencies. The following commands repeat the alias audit and check stored analyses. A tiny synthetic classifier tests checkpoint recovery. The full training queue stays stopped.

```sh
python3 -m pip install -r requirements-neural.txt
python3 -m src.alias_check
python3 -m pytest -q tests/test_external.py
```

The next commands rebuild the completed external comparisons and the input inventory. They download public data and model files, use local disk space under `.cache` and train the small four-arm network. The frozen pilot runs inference only. The final alias check also verifies the regenerated Norman mapping.

```sh
python3 -m src.external_static --fetch
python3 -m src.external_factorial
python3 -m src.full_inputs
python3 -m src.full_external
python3 -m src.scale_summary
python3 -m src.full_query --pilot
python3 -m src.alias_check
```

The static analysis accepts `--reuse-means` after the RNA aggregates exist and `--model-dir` for a local copy of the official checkpoint and vocabulary. The [inference code](src/full_query.py) reuses matching control-query caches. Device choice and floating-point libraries can affect numerical results.

The full queue is separate. `python3 -m src.full_queue status` reports the local worker and saved steps. `python3 -m src.full_queue pause` requests a stop. The optional `python3 -m src.full_queue start` clears the pause flag and launches the long-running worker. It first completes the 150-control frozen queries, then schedules the classifier fits and finally runs `python3 -m src.scale_summary --completed`. None of these full runs is required to reproduce the completed tables above.

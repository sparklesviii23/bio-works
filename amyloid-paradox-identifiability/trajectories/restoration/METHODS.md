# Study 07 methods

[Results and external evidence](README.md) · [Interactive panels](lab.html)

## Scope and reproduction

This is an exploratory associative memory experiment. The [preceding simulation](../recovery/README.md) treated persistent structural loss, disorganization and hidden injury as competing explanations of impaired recall. Its complete graph would force restoration of every original partner at full density. We therefore use a sparse graph, allow replacement at new pairs, clamp partial cues, and explicitly separate structural availability from learned strength. The graph parameters changed. Absolute scores, inferred degrees of loss and time scales are not transferable between studies.

From this directory, the following command reruns the numerical studies, rebuilds the lab and runs its tests. It uses Python 3.12 and NumPy 2.5.5. In an environment with these installed, `sh run.sh` suffices.

```sh
uv run --no-project --python 3.12 --with numpy==2.5.5 sh run.sh
```

The generated [lab](lab.html) contains its own data and scripts. No server or network is needed. The builder reads shared CSS from [the parent template](../template.html). The optional `python smoke.py` opens a local file in installed Chrome through Playwright with networking disabled. It exercises all four views at widths of 1280 and 375 pixels. Screenshots go to the project's ignored local directory. Small differences from floating point eigendecompositions are possible across numerical libraries.

| Source or output | Purpose |
|---|---|
| [circuit.py](circuit.py) | Graphs, cues, deletion, recovery and predictions |
| [restoration_study.py](restoration_study.py) | Main comparisons, sensitivity, the alternative topology model and uncertainty calculations |
| [local_check.py](local_check.py) | Additional rule and strength tests on fresh seeds |
| [item_check.py](item_check.py) | Item consistency, fourth cue and fixed hidden subset |
| [test_restoration.py](test_restoration.py) | Reproducibility, leakage checks and structural controls |
| [networks.csv](results/networks.csv) | One row per network, loss and main condition |
| [experiment.json](results/experiment.json) | Main summaries, paired contrasts, example states, sensitivity and topology experiments |
| [local.json](results/local.json) · [items.json](results/items.json) | Follow-up results |

All outcomes are synthetic. Reading the biological literature informed the questions only. No human or animal observations were fitted. A 12-seed pilot (100–111) compared loads of 7, 9 and 11. We chose 11 for continuity and to reduce ceiling effects. The main panel uses 192 different networks (41000–41191). Follow-ups were exploratory after inspecting results. No results estimate the probability of clinical recovery.

## Circuit and memory test

Each artificial memory is a column of an independent 128 × 11 matrix X with equiprobable signs. Four new patterns Y are generated independently. We sample exactly E = 3,840 of the 8,128 unordered pairs without replacement, independently of X. Let M denote the resulting symmetric mask. Its diagonal is zero. The learned score for any pair is the row dot product Sᵢⱼ = ∑ₖ Xᵢₖ Xⱼₖ. Initial weights are W = M ⊙ S. Contact count is measured from the mask, even when weight is zero. A signed undirected influence is a convenient abstraction of a circuit. It does not represent a literal single synapse with direction, excitatory or inhibitory cell type, release probability or dendritic location.

Each old pattern is tested with three independently sampled masks of exactly 64 visible entries. Set visible components to their true signs and initialize the hidden components at zero. At each of five synchronous updates, compute the sign of W times the current state at hidden positions. Preserve the previous state for an exact tie. Visible components stay fixed. All probes reset between tests. No learning occurs during recall. For hidden set H and final state z, the per-cue score is

```text
accuracy = 0.5 + 0.5 mean over i in H of (Xᵢ zᵢ)
```

An unanswered bit earns half credit. This gives chance expected accuracy for independent guesses and exactly 50% for total abstention. An abstaining network has no useful recall. “Perfect” requires all hidden signs correct. The separate 90% criterion needs 58 of 64 correct in the absence of blanks. The first illustrated network is seed 41000 and the opening example is its first cue crossing below the cutoff. The illustration was selected to show a transition. All trial summaries include every network.

A subsequent, separate branch adds the new patterns to every present contact, including silent ones, by W′ = W + M′ ⊙ (Y Yᵀ). Old and new patterns are then tested separately. The new patterns are explicitly supplied during encoding. This assumes that plasticity is intact, that all surviving cells are viable and that no ongoing disease process degrades the new weights. New learning scores depend on old interference and effective weight scale.

## Loss and placement

The primary deletion removes 25%, 50%, 60%, 75%, 90% or 100% of original contacts by a random order within each network. The survivor mask is K. Let L be the number removed. The sensitivity experiment also orders original contacts by decreasing absolute strength or by the lower of their two cell indices, with random tie breakers. The latter concentrates deletions around a common group of otherwise exchangeable units, without claiming anatomical realism.

Placement is paired across strength rules. The partial-restoration curves replace 0%, 25%, 50%, 75% or 100% of missing contacts. The old-pair and new-pair extremes require a record of the deleted contacts or original graph. The random rule samples from **all** currently unoccupied pairs. Only survivor identity is needed. Its expected fraction of replacements that happen to hit old pairs is L / (8,128 − E + L). For L = 1,920 this is 30.93%. Adding the 50% of original contacts that survived gives an expected total old-pair retention of 65.46%. We never sample self-connections or duplicate contacts.

In the uniform experiment, conditional on K, the choice of which other pairs were originally present is independent of X. Uniformly sampled lost and previously unused pairs have identical marginal distributions. Exchangeability predicts similar average accuracy under the same strength rule, even though particular items can change. This equality need not hold for conditioned failure sets, memory-dependent wiring or targeted deletion.

## Where the information comes from

| Rule | Replacement strength | Information required |
|---|---|---|
| Silent | Zero until subsequent learning | No memory information |
| Blind | Independent 2 Binomial(11, 0.5) − 11 | Matches the marginal score distribution alone |
| Inferred | Global completion described below | Survivor identities, exact signed surviving weights, load and assumed rank |
| Shuffled | Random permutation of those inferred values over exactly the same sites | Same information and same distribution as inferred |
| Template | The true Sᵢⱼ at every assigned pair, including previously unused pairs | Complete old information, supplied externally for comparison |
| Permuted | Template values randomly reassigned among the selected pairs | Same finite set of true values, wrong placement except chance matches |

The two-dimensional grid at 50% and 75% loss independently varies the fraction of replacements placed at former pairs and the fraction receiving true template values in quarters. Remaining values are blind draws. It is an information control. Template scores on new pairs are hypothetical associations derived from the full old patterns. They were never actual pre-loss synapses.

**Global estimator.** Initialize a symmetric matrix with observed surviving entries, known diagonal 11 and zeros elsewhere. Repeat 12 times. Keep the 11 largest eigenvalues, truncate negative values to zero, reconstruct the corresponding positive semidefinite matrix, then reset all observed entries and the diagonal to their original values. Read predictions from the unobserved sites. Isolated cells are assigned zero predictions, and absolute residues below 10⁻¹⁰ are set to zero. A fully empty graph returns zeros. The estimator receives no X, missing weights, initial mask or test cues. The factor model, diagonal and default rank are favorable assumptions derived from the known simulator. The operation has access to the entire surviving graph. It has no established biological implementation and need not be optimal or unique.

**Local estimator.** With O = K ⊙ S and P stored patterns, estimate a missing weight by (O²)ᵢⱼ / ((K²)ᵢⱼ + P − 1). Matrix products count or sum over common neighbors. For independently sampled patterns and random deletion, a common neighbor's product has conditional expectation Sᵢⱼ given the two endpoint codes. The expected conditional variance is P² − P, while Sᵢⱼ has variance P. The linear least-squares shrinkage of the average over n common neighbors is therefore n / (n + P − 1). The rule predicts zero with no common neighbors. Even useful weight predictions can amplify the same errors the surviving graph already makes on recall.

In the follow-up, 128 fresh networks (71000–71127) use random placement. Only the added strengths are multiplied by 0, ⅛, ¼, ½, 1 or 2. A zero multiplier leaves the damaged recall unchanged. The quality array in the output contains the nonzero fraction, root mean square strength and cosine similarity to the true scores at the replaced pairs. Global rescaling of every weight by a positive constant would leave sign dynamics unchanged. This manipulation changes the relative power of the estimates.

**Alternative storage rule.** On 192 fresh networks (61000–61191) make the original graph either independent of X or choose the E pairs with the largest signed Sᵢⱼ, breaking ties randomly. Discard all individual strengths. Supply the original graph or a newly sampled independent graph, and use unit strengths with a fixed all-pairs inhibitory background of E / 8,128 on off-diagonal entries. This centering is held constant. The same independent control graph is reused for the two wiring conditions within a seed. The learning-dependent graph is an intentionally strong alternative representation. Uniform weights plus that privileged graph can identify associations. Returning its exact wiring is an externally supplied source of information.

## Separate item and cue checks

The item analysis reuses the 192 main networks and independently generates another ordering of components per item (main seed plus 400000). The first 32, 64 or 96 entries form three nested reminders. For the reminder comparison, both the weak and strong prompts are scored only on the last 32 entries. For the fourth-cue test, all 64 hidden entries count. This fourth cue is independent of the three used to classify item transitions. No prompt changes later weights.

Among items that were initially accessible on at least two of three cues, we separately count those that failed after damage and passed after repair, and those that passed after damage and newly failed after repair. The initial classification excludes a few items that were difficult even in the intact model. Total passes count all items, so the change in total passes need not equal these two transition counts subtracted from each other.

## Summary and uncertainty

The raw file has 192 × 6 × 20 = 23,040 rows. For each network and condition we retain means across cues. The sampling unit for uncertainty is an independent network. Differences are computed within seed first. Reported 95% Monte Carlo intervals use the mean difference ± 1.96 sample standard errors. They describe finite simulation error under fixed assumptions, exclude biological and modeling uncertainty, and have no multiplicity correction. Item and cue transition totals are descriptive pooled counts. No independence of trials within a network is assumed.

The sensitivity panel uses 96 networks per setting (51000–51095). Each setting pairs before and after within network. Varying the number of patterns also changes subsequent random draws, so load comparisons are across simulations. The estimated rank is set to the true pattern count except when deliberately set to 6 or 18. Varying the number of fit steps changes the completion algorithm while recall stays at five updates. Changing cue fraction changes the number of held-out components in this panel. The separate nested reminder check fixes this issue by scoring only the shared hidden subset.

In the CSV, `density`, `overlap` and `active` divide physical contacts, old pairs present and nonzero weights by E. `realigned` is cosine similarity on added pairs, blank when undefined. `accuracy`, `success` and `exact` score old detail accuracy, 90% pass rate and perfect recall rate. `eligible`, `saved` and `harmed` track **cue** transitions among baseline successes. `new` and `after` are new and old detail accuracies after additional learning. Values are fractions except counts, seed and the percentage in `loss_pct`.

The model has no chronic pathology, multiple brain regions, neuronal death, consolidation, stochastic transmission, ongoing plasticity, time in years, semantic structure or cognitive reserve. There is no mapping from these graph deletions to synaptic PET signal, clinical stage or any treatment. The strongest conclusion is about information sufficiency and the specific counterexamples the simulations generate.

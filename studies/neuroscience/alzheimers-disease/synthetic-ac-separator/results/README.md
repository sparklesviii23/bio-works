# A guide to the result files

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

Start with the [20-condition scorecard](../docs/scorecard.md) or [the timing comparisons](../docs/compact.md). All probabilities in the CSV files are fractions from 0 to 1 unless the field explicitly says percent. The basic decision concerns **one group sharing a mechanism**. N counts people in a group. Hours and days of observation are synthetic coordinates. Measurements and results do not establish clinical effects.

## Key columns

| Column | Meaning |
|---|---|
| `design`, `waveform`, `h_days` | Readout design, input pattern and nominal response half-time in days |
| `sigma`, `residual` | Visit noise SD in the varied channel and effective-input floor in the zero-concentration limit |
| `ac_accuracy`, `three_accuracy` | Fraction correctly identified with two or three choices, equal class weights and uniform tie splitting |
| `ac_auc`, `hand_till_auc` | Pairwise AUROC for A versus C and mean AUROC over three pairwise score differences |
| `recall_A`, `recall_B`, `recall_C`, `worst_recall` | True-class success under forced decisions, and the smallest of the three |
| `ac_power`, `ac_size` | Chance of rejecting C in favor of A under A and under C respectively |
| `three_power`, `worst_false_declaration`, `mean_abstain` | Smallest correct declaration, largest wrong declaration and average fraction inconclusive across the three truths |
| `three_lower`, `simultaneous_min_lower` | Approximate Wilson lower endpoint and a separate, one-sided exact binomial lower limit with a multiplicity adjustment. Only interpret the latter for a fixed confirmation set |
| `fixed_`, `blind_` | A rule given the response speed or a rule that must work without the speed |
| `full`, `four` in compact tables | Three rapid comparisons or one rapid comparison from four dates. The full paired digital and rapid model has separate tables |
| `groups_per_class`, `resamples_per_class` | Independent groups within a condition or draws with replacement from a finite patient pool |

## Search and operating conditions

- [designs.json](designs.json) holds every locked calendar. [screen.csv](screen.csv) reports standardized distances and the objective. The three distances follow the order A/C, A/B and B/C.
- [optimality.csv](optimality.csv), [branches.csv](branches.csv), [discrete_search.csv](discrete_search.csv) and [discrete_checks.csv](discrete_checks.csv) record the search bounds and small enumeration checks. A blank witness with no improvement means the specified boundary eliminated that family. [selection_stability.csv](selection_stability.csv) reruns the two leading patterns on new populations. See [the search notes](../docs/search.md).
- [population.csv](population.csv), [realized.csv](realized.csv), [variability.csv](variability.csv) and [convergence.csv](convergence.csv) give population quantiles, actual participation, variability and time-grid convergence.
- [attacks.json](attacks.json) defines the altered models. [selection.csv](selection.csv) checks that early exit or skipped events really select people with higher response gain.

## Accuracy, power and operating limits

- [reference.csv](reference.csv) and [requirements.csv](requirements.csv) give conditional Gaussian probabilities and minimum integer group sizes. The binary files named `theory_D1.npz` through `theory_D4.npz` hold the fitted moments by response speed. [holdout.csv](holdout.csv) repeats the scoring on synthetic records.
- [noise_residual.csv](noise_residual.csv) and [tolerance.csv](tolerance.csv) contain the two-factor surface and one-factor limits for the fitted model. The [empirical sweep](frozen_accuracy.csv) and [frozen limits](frozen_limits.csv) use the original speed-hidden rules. A threshold of −1 means the goal was unattained. A flag at the cap means the scan ended while the goal still held. A final passing value can differ from the end of continuous success starting at zero.
- [adversarial.csv](adversarial.csv) scores every applicable attack. The refitted reference columns show a diagnostic Gaussian calculation under altered moments. [stress_scaling.csv](stress_scaling.csv) changes the group sizes. [recalibrated.csv](recalibrated.csv) uses independent training and test samples under altered instruments.
- [independent_groups.csv](independent_groups.csv), [between_speeds.csv](between_speeds.csv), [rank_cutoffs.csv](rank_cutoffs.csv) and [rank_tests.csv](rank_tests.csv) show forward performance and calibration. [confirmation.csv](confirmation.csv) and [confirmation_416.csv](confirmation_416.csv) are fresh checks at different fixed sizes. Read the [inference notes](../docs/inference.md) for precise definitions.

## What supplies the information?

- [channels.csv](channels.csv) compares paired, rapid-only, digital-only and four illustrative readouts. [proxy_scenarios.csv](proxy_scenarios.csv) changes their assumed gains. [measurement_grid.csv](measurement_grid.csv) varies lag and normalized error. None establishes a human marker's transfer function.
- [paired_signs.csv](paired_signs.csv) tests a sufficient condition for the direction of change. [timing_window.csv](timing_window.csv) moves the rapid reading relative to the actual return. [frequency.csv](frequency.csv) and [control_experiment.csv](control_experiment.csv) describe the separate harmonic test. [Matched repeats](matched_repeats.csv) allow different phases, gains and shared filters across people. The speed band can be fixed or a mixture. [Randomized phase confirmation](phase_confirmation.csv) tests the proposed correction for cross-repeat error on a separate population.
- [readable_rules.csv](readable_rules.csv) and [compact_stress.csv](compact_stress.csv) test simple differences. [compact_limits.csv](compact_limits.csv) records the thresholds fitted before the [size screen](compact_grid.csv) and [fresh confirmation](compact_confirmation.csv). [compact_sensitivity.csv](compact_sensitivity.csv) and [compact_boundaries.csv](compact_boundaries.csv) give the one-dimensional sweeps and their summary.
- [replay_full.csv](replay_full.csv) and [replay_four.csv](replay_four.csv) rerun the rules on [exported records](../charts/README.md). Each row is a block of records under one truth. The field `show` selects which hidden example the viewer shows in normal playback.
- [shared_errors.csv](shared_errors.csv) tests extra offsets shared by people at each nominal visit, independent ±8-day visit shifts and regrouping by actual time. The field `correct_all` counts unusable groups as failures.

## Ordered exposures

The [calendar search](order_search.csv) ranks 1,064 two-window choices. [Confirmation](order_confirmation.csv) and [failure tests](order_stress.csv) report exact sign counts as proportions of disjoint groups, individual sign probabilities, forced binary accuracy, ranking performance and the pattern under each mechanism. `A_negative` detects a drop, `B_middle` counts inconclusive outcomes, and `C_positive` detects a rise. `C_called_A` counts direct groups with a significant drop. `three_pattern_accuracy` is the mean of these first three matching rates. The [first group replay](order_replay.csv) gives individual sign counts at four symmetric calibration bands around 0.75 days. See [the decision rule](../docs/order.md).

The [three-window screen](bracket_search.csv), [confirmation](bracket_confirmation.csv), [stress tests](bracket_stress.csv) and [paired comparison](bracket_ablation.csv) add a third window and include unknown shared calibration. [Six-reading methods](../docs/bracket.md) define the outcomes. [Log evidence](bracket_replay.csv) and [drift slider reference](drift_replay.csv) use the first combined-challenge group. The shared10 and shared25 suffixes mean ±0.10 and ±0.25 days around 0.75. They are absolute half-time intervals.

## Daily digital-only follow-up

The [calendar screen](digital_search.csv), [fitted rule](digital_rule.json), [confirmation](digital_confirmation.csv) and [first-group replay](digital_replay.csv) cover a separate long experiment. [Conditional bounds](digital_conditional.csv) retain each of the 100 disjoint primary groups at each speed. In the [challenge table](digital_stress.csv), direction columns use a second rule allowing unknown amplitude. The [observer ceilings](digital_ceiling.csv) bound performance given the modeled personal parameters, attendance and covariance. See the [derivation](../docs/digital.md).

The [date-error suite](calendar_errors.csv) varies common error magnitude, correlation and enrollment span. [Worst-case perturbations](calendar_radius.csv) are measured in digital point-equivalents. [Pair timing](memory_pair_search.csv), [pair calibration](memory_pair_rule.json) and [pair results](memory_pair.csv) use one contemporaneous difference per pair per common observed day. [Calendar balance timing](balanced_search.csv), [fitted weights](balanced_rule.json) and [outcomes](balanced_confirmation.csv) use constrained observation weights. The [calendar notes](../docs/calendar.md) explain the scope and the conditions where both corrections lose signal.

## One memory rule for two simulated populations

The [six-group pilot](combined_clock.csv) compares 20,000 and 40,000 people. It fixed the group size for a separate [64-group confirmation](clock_confirm.csv). The [classifier](combined_clock_rule.json) takes the largest linear score within each class. It has ten templates for the delayed mechanism, two for the direct mechanism and one for the retained mechanism. Each decision is based on the observed features alone.

The [conditional bounds](clock_bounds.csv) record a lower bound for each class, group and speed. The B and C bounds repeat across speeds. A pass requires every bound in both populations to exceed 0.95 for that group. The [group summaries](clock_moments.npz) preserve the means, covariances, direct scores and probability bounds. Their first two axes identify the group and the population. Mean rows and lower bound columns are ordered as five A speeds, C, B. The last dimension of the direct scores is A, B, C. The six features follow the five A speeds and C. The [calendar notes](../docs/calendar.md) explain the model and the independent [verification tests](../tests/test_clock.py) recalculate the bounds using scalar normal tails.

## Continuous response interval

The [192 comparisons](band_confirmation.csv) share [group sums](band_packets.npz) at 28 speed nodes. Each pass requires all classes across an entire continuous rectangle and response interval. The field node_passes counts groups clearing the grid corners and unresolved counts those that did so without clearing the interpolation test. The [derivation](../docs/continuous.md) gives the curvature bound, data layout and simultaneous confidence correction.

## Verification

The [proof log](lean.txt), [scale checks](evidence.txt), [unit tests](tests.txt) and [browser checks](browser_verification.json) accompany the [numeric reference for the viewer](viewer_checks.csv). The [reproduction guide](../docs/reproduce.md) explains how to rerun them.

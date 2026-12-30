# Explain Like I'm a Dummy

Three stories can give the same memory score six months later. **A** takes time to react, **B** keeps working and **C** reacts immediately. We changed the input in a computer model and watched what happened just after it came back. A was still low, B barely moved and C had already jumped up.

**Takeaway — The winning synthetic chart paired memory tests with a hypothetical fast reading on days −28, −16, 0, 17, 25, 83, 87, 91, 94, 103, 143 and 146 around a simulated return on day 90. Three comparisons using 11 of its 12 fast readings reached 99.1–99.4% accuracy in fresh groups of 128.**

[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

[Open the offline explorer](explore.html) · [See the illustrated results](figures/atlas.pdf) · [Read all 20 comparisons](docs/scorecard.md) · [Inspect ten sample records](charts/example.csv)

**This solves a question about experimental design under explicit assumptions.** The simulation cannot establish which mechanism operates in humans, whether a particular synapse recovers or whether an available human test measures the necessary signal. The times are labels in a synthetic experiment. They provide no clinical dosing or treatment guidance.

## What changed when we removed assumptions?

| Question | Strongest result here | Main cost |
|---|---|---|
| Can memory scores alone work? | **[Yes in the long simulation](docs/digital.md)**. The fastest A/C accuracy was 98.49% and the three-way score was 99.00%. | 20,000 people, 575 planned daily scores, recorded input events and a calibrated model |
| Can a drop rule out a whole family of direct responses? | **[Yes, under exposure order](docs/bracket.md)**. With six rapid readings, the combined challenge gave 99.46% detection of the fastest lag at 2,048 people. | Three checks of exposure, calibrated sensor timing, longer follow-up and independent errors |
| Can a common error on a particular date be removed? | **[Yes for additive errors](docs/calendar.md)**. With staggered starts and calendar weights, three-way accuracy was 98.38% or better across reference speeds. | Unmodeled biological differences still reduced this to 89.31% in the combined challenge |

The [memory-only experiment](explore.html#dailyPanel) is the alternative if the fast sensor is unavailable. At the fastest speed, A/C accuracy was 56.08% at 128 and 93.38% at 10,000. Its 100 fresh groups of 20,000 yielded a minimum conditional class bound of 98.08% over the tested groups under the Gaussian visit-error assumptions. On the original short weekly chart, even an ideal observer with access to hidden personal parameters reached an estimated ceiling of only 53.84% at 128.

Two independent follow-ups used the original timing or the long memory chart.

- **[Every speed between 3.5 and 90 days](docs/continuous.md)**. The rapid comparison passed in 997 of 1,024 new groups of 512. Each passing group had to be correct for all three mechanisms, both simulated populations, tight and independent ±8-day timing, noise SD from 0 to 0.80 and residual activity from 0 to 15% together. The simultaneous lower confidence limit was 95.16%.
- **[Memory scores with no rapid readout](docs/calendar.md)**. After training on both simulated populations and canceling common calendar errors, one fixed rule reached 99.21–99.46% three-way accuracy. All 64 paired groups cleared the 95% conditional bound across the five speeds and both populations. Each required 40,000 people and 575 planned daily scores.

## The most useful finding

Compare a person's average rapid reading on days **91 and 94** with their average on days **17 and 25**. Only use return-side readings on day indices 0 through 5 after the actual recorded return. Compute the difference within each person, then average the usable differences over the whole group.

| Story | Why the difference changes | Average early-return minus early-gap signal at a 14-day response |
|---|---|---:|
| A · delayed | Still carries the preceding period of low input | −0.507 |
| B · retained | The stored protective rate has stayed high | −0.004 |
| C · direct | Already responding to the higher input | +0.305 |

These values are [observed averages in the synthetic cohort](results/paired_signs.csv) in units of full sensor modulation. A single measured difference is too noisy to classify an individual. The three-way rule uses distances to calibrated centers, so “near zero” has a quantitative meaning. The [four-reading approach](docs/compact.md) uses just this difference. The stronger rule adds comparisons across the late gap and the final two readings, using 11 of the 12 rapid observation dates. The full paired rule uses all 12 dates and both channels.

![The selected timing and the sign of the restart difference](figures/02_selected_chart.png)

## Three ways to read the chart

Each test below used disjoint, newly generated groups. The response speed was hidden. The same groups were reused across the five possible speeds and counterfactual mechanisms. Average accuracy counts a forced choice among A, B and C. A stricter test can withhold an answer. Its hardest-case percentage is the lowest fraction of correct declarations over all 15 class and speed combinations.

| Frozen rule | People per decision | Groups per class and speed | Three-way accuracy over speeds | Hardest correct declaration | Simultaneous lower bound |
|---|---:|---:|---:|---:|---:|
| Three event-aligned comparisons | 128 | 10,240 | **99.14–99.42%** | 98.35% | 97.95% |
| One comparison with four readings | 256 | 5,120 | **98.48–99.06%** | 97.46% | 96.75% |
| Full paired score | 352 | 5,120 | 98.39–99.88% | 95.55% | 94.64% |
| Full paired score | 416 | 5,120 | 99.01–99.90% | 97.32% | 96.59% |

Sources include [the two simpler rules](results/compact_confirmation.csv), [the 352-person check](results/confirmation.csv) and [the 416-person check](results/confirmation_416.csv). The intervals cover simulation error within each fixed confirmation. The 416-person check followed the weaker lower bound at 352. The simpler rules use actual event times and feature-specific inclusion. The full score removes an extra source of drift. Each can have advantages under different errors. [Statistical definitions and seeds](docs/inference.md)

## Can we challenge a whole family of direct responses?

Yes, under additional measurement assumptions. Obtain two exposure reports that establish a higher input throughout the second of two observation windows. Correct for the instrument’s delay. Now a **true fall** cannot come from any fixed direct response that increases or stays flat as input rises. Each person can have their own curve. A noisy observation can still fall by chance.

The [four-reading sign test](docs/order.md) uses days 13.5 and 17.5, then 0.5 and 2.5 days after the actual simulated return. In 4,096 fresh groups of 1,024, the test detected a lag at least 98.39% of the time across the five reference speeds. No direct group was called delayed. A near-zero result remains inconclusive. The combined challenge reduced the hardest detection rate to 20.90%. The [first group](charts/ordered_example.csv) can be replayed in the [explorer](explore.html).

A [third window](docs/bracket.md) removes any personal straight-line recording drift. On the same eligible people across calendars, earlier and shorter observations raised fastest A detection from 45.31% to 98.05% under the combined challenge. Adding the third window raised this to 99.22% and made it stable under either direction of straight drift. A separate [bounded-delay test](proof/Bracket.lean) controls the downward false-alarm probability at 0.5% under the stated assumptions. Try [drifting the sensor](explore.html#driftPanel) on exported records.

## Why the old results looked almost identical

- The earlier 14-day A/C summary comparison scored **51.4%**. The archived counts give 41,120 correct decisions out of 80,000. The separate known-pair Gaussian comparison of 32 points was 52.48%. These are [benchmark calculations](anchors/benchmark.csv).
- The [exact alignment](anchors/README.md) matches **18 Phase 3 contrasts**, including 12 on six-month visits. A separate set of **12 six-month CDR-SB arm means** is reproduced exactly with half-point scores. The two analyses share people. These targets overlap and do not provide independent trials. Identical constructed records contain no discriminating information, so chance is 50% for two choices and 33⅓% for three.
- The [unforced individual simulation](docs/model.md) is a different experiment. Ordinary six-month visits remain close to chance even when small exposure-related differences are allowed. A single person in the full paired chart gave only about 45–51% three-way accuracy. Groups can average independent measurement errors.

## Four designs under the same test

Each entry is the percent correct for three choices with response speed hidden. Each cell uses 5,000 resampled groups of 256 per mechanism, sampled from 12,000 held-out people. This comparison uses the full fitted rule for each design. The simpler timing rules above were checked separately.

| Design | 3.5 days | 7 days | 14 days | 30 days | 90 days |
|---|---:|---:|---:|---:|---:|
| D1 · Six-month CDR-SB | 33.2 | 33.0 | 33.6 | 33.8 | 33.6 |
| D2 · Weekly digital during a 90-day gap | 44.1 | 44.8 | 46.4 | 47.2 | 44.8 |
| D3 · Weekly digital during 42/14-day switches | 39.4 | 40.1 | 41.4 | 40.6 | 39.6 |
| D4 · Selected paired chart | **99.5** | **99.4** | **99.3** | **99.3** | **98.0** |

The separate [disjoint replication](results/independent_groups.csv) used 491,520 fresh profiles at size 256 and reached 96.68–99.76% for D4. No A/C errors occurred in that finite run. A 100% observed score is not a guarantee of perfect performance. When A slowed to a full year, the five-speed rule reached only [68.5% three-way accuracy](results/between_speeds.csv).

The [complete scorecard](docs/scorecard.md) gives A/C and three-way accuracy, pair and macro AUROC, class recall, minimum N at 80%, 90% and 95% power, noise and residual thresholds, and every adversarial scenario. Exact probabilities apply to a stated Gaussian model with fitted moments. Empirical results are finite simulation estimates. For D4 with known speed, the conditional 95% three-way power minima were **34, 25, 24, 41 and 255**. With the speed hidden the requirements depend on the decision rule. No finite sample can resolve an exact tie.

## What breaks the design?

The main assumption is a fast, calibrated measure of the **rate of protection**. The reference instrument has a 0.75-day response half-time and noise SD equal to 0.8 times the full change. None of the four named measures in the [evidence review](evidence/README.md) is validated here as such an instrument. The model includes illustrative plasma p-tau217, plasma GFAP, CSF YWHAG:NPTX2 and TMS-EEG P30 channels. Their assumed timings and gains are not measured test performance.

- **Remove the sensor.** At the same 12 dates, digital readings alone gave [43.2–45.2%](results/channels.csv) three-way accuracy. The sensor alone nearly matched the paired result.
- **Measure only exposure.** The rapid-only rules return exactly 50% for A/C and 33⅓% for all three. A hidden measurement delay that makes C copy A also gives 50% A/C.
- **Attack the data.** At 256 people, mixed speeds, different four-component Hill curves, background drift and selective early pauses together left the three-comparison rule at 99.3% or better across speeds. The four-reading version fell to 86.5% in its hardest speed. Adding weak coupling, a slower sensor, extra timing errors, misses and noise pushed both toward chance. [Direct comparisons](results/readable_rules.csv)
- **Change the calibration.** For the frozen three-comparison rule at N = 128, the hardest-speed 95% accuracy boundary on the tested grid was sensor SD 1.20 at the 15% residual floor, or 36% residual at SD 0.80. These are [separate one-factor limits](results/compact_boundaries.csv). They do not guarantee success together.
- **Share an error across people.** A visit-specific measurement shift with SD 0.20 shared by the whole group reduced the lowest three-way accuracy at 128 to 81.5%. Splitting those same people across 16 independently drifting batches gave 98.1%. [Batch and timing experiment](docs/compact.md)
- **Check the delay independently.** Under a three-day sensor delay, replacing the incorrect reference calibration with one learned from separate, correctly specified simulations raised the worst-speed paired result from 62.4% to 96.0% at 256. With indistinguishable rapid A and C, the paired A/C result still reached only about 53% in the hardest case. [Calibration experiment](results/recalibrated.csv)

## What do the model bounds show?

The [113 checked mathematical results](proof/README.md) include the signed area and the necessary initial conditions. With a nonconstant closed excursion, a time-invariant direct effect retraces its curve and has zero area. A linear lag from equilibrium or on a periodic orbit has strictly positive area. A retained, saturated rate has zero area too and stays high on a low plateau. The plateau supplies the missing distinction. These statements concern a true effective input and a true local benefit rate. A delayed or time-dependent measurement can generate its own loop.

A [two-channel harmonic experiment](results/control_experiment.csv) offers a way to control for measurement delay. A matched reference filters the input through the same linear measurement dynamics. Taking a relative response cancels that shared filter. The ideal single-frequency geometry favors a period of 160.88 days for the 3.5–90 day band. With 48 observations over two steady cycles, 256 people and matched three-day filters, a separate simulation reached 98.2–99.2%. The result requires a reference channel with known relative gain and comparable dynamics.

A [two-repeat variant](results/matched_repeats.csv) allows each person to have a different sensor delay and an unknown positive gain above a lower bound. Forming the comparison within each person handles different phases and mixtures of speeds. It reached at least 97.7% in groups of 1,024 under the matched-filter assumption. Adding 3.5 days of delay to the response channel alone reduced the hardest A/C result to 50.2%. [Why the two repeats help](proof/README.md)

A [randomized phase check](results/phase_confirmation.csv) addressed a separate sensor problem. In the simulated experiment, errors shared between repeats made the rule pick the wrong explanation systematically. Randomly reversing the input wave for each repeat and correcting for that sign restored **98.62% or better three-way accuracy** in fresh groups of 2,048. This works for additive errors independent of the randomization. A response-only delay survived the correction.

The [design certificate](docs/search.md) covers 107,147,876,632,729 possible combinations of input pattern and allowed dates for the fixed 12-visit problem. A numerical branch-and-bound search recovered the original dates without starting from that answer. Its claim is limited to 19 specified inputs, four fixed visits, at least three days between visits, the fitted discovery moments and a worst-pair information criterion. Eight fresh populations favored the 90-day pattern over 84 days, while selecting different individual dates. The recurring observation windows are more stable than the exact calendar.

## Use and reproduce

Open [explore.html](explore.html) directly in a modern browser. It works offline. Try **Coarse visits**, **12 readings**, then **Fool the sensor**. Set the response to 90 days and compare the 256, 352 and 416 buttons. The live estimates use the selected speed. The green comparison panel shows stored speed-hidden results when the settings match. Scroll to **Read a hidden group** for a blind example from 128 exported records. Select **Inspect the rule’s error** to see how a B group crossed the decision boundary into A. In **Can a direct response explain a drop?**, widen the sensor half-time range and watch how many signs still count.

From this directory, run `./run.sh` to rebuild the results, check the formal proofs, regenerate the PDF and PNGs, test the disconnected viewer and run the automated checks. The [replay guide](docs/reproduce.md) describes the local toolchain. The [result guide](results/README.md) defines the columns in every table. The [integrity list](SHA256SUMS) covers the release files.

| Need | File |
|---|---|
| Printable figures | [Atlas](figures/atlas.pdf) and [PNG directory](figures/) |
| All patient-level examples | [Compressed arrays](charts/charts.npz) and [field guide](charts/README.md) |
| Sample size and limits | [Scorecard](docs/scorecard.md), [power](results/requirements.csv), [thresholds](results/tolerance.csv) |
| Assumptions and stress settings | [Model](docs/model.md), [scenario definitions](results/attacks.json), [stress scores](results/adversarial.csv) |
| Checks | [Proof log](results/lean.txt), [tests](results/tests.txt), [offline browser](results/browser_verification.json) |

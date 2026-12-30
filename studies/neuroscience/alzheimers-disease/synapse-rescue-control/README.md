# Can a flagged connection carry a useful signal again?

**In plain English.** A connection can stay in view and still be broken. It may also fire at the wrong times. In this simulation, the useful connections answered a deliberate signal again and stayed quiet between tests. We checked them twice after removing the intervention.

**One-line takeaway.** With the model’s clearance and calming dials at 80% and 65%, sparing must be **below 219/380** (about 57.63%, zero allowed). At **55%**, starting at hour **5**, the smallest design that passed at all four simulation time steps used **176 spines in 22 cultures**, washed out at **32 h** and tested responses, background firing and surface lipid at **40 and 48 h**, with paired lipid-flow controls. Its worst whole-experiment lower confidence bound was **96.24%**.

**[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]** These are model dials, hours and simulated chances. The true biological window and the number needed in living tissue are unknown. Only **30.9–45.6%** of treated contacts received a label in the final checks. A 95% guarantee for an individual spine is unsupported.

[Open the offline lab](explore.html) · [Print the six-page atlas](figures/atlas.pdf) · [Experiment and decision rules](EXPERIMENT.md) · [Equations and limitations](METHODS.md) · [Formal results](proof/README.md) · [Evidence ledger](EVIDENCE.md)

## Which budget held up?

**[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]** Start with 22 independent donor cultures. Within each, randomly assign one well to intervention and one to vehicle. Follow four already impaired, tagged contacts in each well. At −4 h establish baseline, begin exposure at 0 h, verify loss and intervene at 5 h, wash out at 32 h, then recheck the original connection at 40 and 48 h. Pair evoked responses with sham windows and spontaneous counts, subtract a matched membrane reference from the PS probe, and measure two initial PS fluxes and an energy challenge in sister material.

The first hour-5 estimate of 168 sites used one-hour numerical steps. Its worst power fell to **93.58%** with 7½-minute steps in a [refinement check](results/refinement.csv). I kept the schedule fixed and [rechecked 320 budgets](results/robust_grid.csv) across four resolutions. With **176** sites, the lowest power was **97.05%** in [fresh confirmation](results/robust_confirmation.csv) and **97.13%** in [fresh replication](results/robust_replication.csv). Simultaneous 95% lower bounds across all 64 comparisons were **96.24% and 96.34%**. Counts of successfully identified experiments are out of 6,000 per condition per run. These figures apply to the model's eight predefined combinations of sensor and transport conditions.

[Final design plate](figures/06_refinement.pdf) · [Failure cases](results/robust_challenges.csv) · [Measurement comparisons](results/robust_omissions.csv)

## Two questions that give different answers

**[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]** The exact steady-control result asks which combinations allow some repair and keep a simplified circuit below its limit. The time-course simulation asks whether a damaged contact was already over that limit when intervention began. Both matter. At the example settings, the simplified activity level is 0.5831, below 0.60, and the repairable fraction under an assumed uniform distribution is 27.9625%. Those numbers do not estimate a frequency in animals or people.

The first search allowed enrollment at 8 or 12 h. By hour 8 the animated circuit had already crossed the limit. The next search used the same controls at hour 5, when the tag was present and transmission was already impaired. Among starts at 4, 5, 6, 8 and 12 h, only 5 h met both entry requirements and kept hourly circuit activity below 0.60 across all 540 modeled states and four integration step sizes. At 4 h the lipid check was sensitive to the time step. By 6 h the circuit limit could be exceeded. A noisy individual contact can persist even in a quiet circuit. [Timing audit](results/transient.csv)

| One-hour simulation steps only | Original search | Earlier follow-up |
|---|---:|---:|
| Independent donors × enrolled spines per donor | 24 × 8 | **14 × 12** |
| Split within each donor | 4 + 4 | 6 + 6 |
| Intervention to washout | 8–32 h | **5–32 h** |
| Both post-washout checks | 48 and 56 h | **40 and 48 h** |
| Worst confirmation success | 97.13% | **96.05%** |
| Worst simultaneous lower 95% bound | 96.20% | **95.31%** |
| Fresh replication success, worst case | 96.23% | **96.25%** |
| Fresh replication lower bound, worst case | 95.18% | **95.53%** |
| Circuit below 0.60 throughout hourly checks | No | Yes, on tested grid |

These are minima among enumerated candidates under the development rule. Simulation noise and untested protocols preclude a universal minimum. The earlier analysis was added after the initial transient was noticed. Its independent checks used new seeds. The exact binomial bounds allow for eight conditions per run. A [stricter simultaneous check across all 32 cells](results/joint_bounds.csv) gives a lowest bound just above 95% across both studies. All bounds measure simulation error under fixed assumptions.

[Original grid](results/grid.csv.gz) · [Original confirmation](results/confirmation.csv) · [Replication](results/replication.csv) · [Early grid](results/early_grid.csv) · [Early confirmation](results/early_confirmation.csv) · [Early replication](results/early_replication.csv)

## What counts as a win?

**[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]** A trial must find each of the three outcomes correctly in at least two treated donors, make no wrong treated-site calls, show more healthy recoveries by a paired donor test, and identify which of two lipid mechanisms was active. An inconclusive trial fails. Unresolved individual spines stay in the enrollment denominator. The design does not require every spine to be classifiable. In the weakest final confirmation condition, **5,823 of 6,000** trials succeeded, 175 abstained and two made erroneous claims.

The result breaks under additional challenges. When silent structures occurred in about 6% of contacts, the 176-spine design reached only **38.8–39.3%** in the two resolution checks. When the control membrane captured only 40% of probe lag it fell to **0%**. A systematic outward-rate offset of +0.010 per hour also gave **0%** in these runs. These failures rule out a blanket 95% claim. [Final stress tests](results/robust_challenges.csv) · [Early stress tests](results/early_challenges.csv) · [Readout omissions](results/early_ablations.csv) · [Original stress tests](results/misspecification.csv)

## Try it

1. Open [explore.html](explore.html) from disk. Switch among all three types at hour 24 with the same noise seed. Jump to the post-washout checks.
2. Compare the 8 h start with 5 h. Watch the peak circuit activity and the separate steady-control calculation. Raise sparing to 100% to cross the steady boundary.
3. Switch on the sticky probe. Compare apparent lipid with the reference-corrected curve. Turn on noisy measurements and inspect the gap between a raw pulse and underlying transmission.
4. Browse the 48 blinded examples and reveal each assigned response. The records use the original 8 h schedule. The full archive includes **12,000 discovery charts and two independent 100,800-chart replications**. [Individual confusion counts](results/individual.csv) · [Archive guide](METHODS.md#individual-records)

| Print plates | PNG | PDF |
|---|---|---|
| Matched snapshots and diverging trajectories | [Image](figures/01_spines.png) | [Vector](figures/01_spines.pdf) |
| Three controls and the activity limit | [Image](figures/02_control.png) | [Vector](figures/02_control.pdf) |
| Original power curves and omissions | [Image](figures/03_power.png) | [Vector](figures/03_power.pdf) |
| Replication and failure cases | [Image](figures/04_limits.png) | [Vector](figures/04_limits.pdf) |
| Earlier intervention and the initial 168-site design | [Image](figures/05_timing.png) | [Vector](figures/05_timing.pdf) |
| Final budget under numerical refinement | [Image](figures/06_refinement.png) | [Vector](figures/06_refinement.pdf) |

## Reproduce

Run `./run.sh` here. It rechecks Lean 4 and Mathlib, regenerates and checks the chart archives, solves the timing and budget searches, reruns the independent trials and challenges, rebuilds the lab and figures, compares the browser with Python and runs the tests. Setup details are in [Methods](METHODS.md#replay). The prior studies are read-only. No network is needed for replay.

[Lean log](results/lean.txt) · [Browser check](results/browser.json) · [Tests](results/tests.txt) · [Checksums](SHA256SUMS)

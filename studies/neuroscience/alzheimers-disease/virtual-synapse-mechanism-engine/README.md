# Virtual Synapse Mechanism Engine

[Open the offline living-slice explorer](interactive/virtual_brain_slice.html) · [Plain-English guide](paper/PLAIN_ENGLISH_GUIDE.md) · [Manuscript](paper/MANUSCRIPT.md) · [All equations](paper/MODEL_EQUATIONS.md) · [Public results](paper/PUBLIC_HOLDOUT.md)

**Can an early warning disappear, and can the same connection work again?** This project asks those questions separately. It links a charge-resolved synaptic event to a slower circuit, receptor trafficking, energy balance, tau redistribution, membrane asymmetry and removal. It is an exploratory research model. It does not simulate a patient or provide medical advice.

## Try the experiments

Open the HTML file directly in a modern browser. It contains the equations, a small event-response table, vector graphics and all controls. No server, network or installation is required.

1. Choose **Tag and release**, then **Jump to event**. Watch the surface warning fade after withdrawal. Compare transmission with the starting value.
2. Choose **Rescue order**. Switch between the two histories. Both start with the same injury. Compare being present, passing the gain test and recovering six responses.
3. Open **Drive the two cells**. Lower the inhibitory input to zero, then reset and restore only the PV sodium conductance. [See the matched-current experiment](figures/Fig10_spiking.svg).
4. Scroll to **Paired experiment**. The two fixed models agree on seven initial measurements. Try **One week** or **Equal nM × h**. A different input exposes a large difference. The [comparison figure](figures/Fig9_discrimination.svg) includes failures on other models.
5. Open **Same exposure, different spacing**. Look for a larger signal with more sites occupied. Select **Spaced twice** as a control. Return to the original timing, then choose **Optical fit · very tight sites**. The forecast reverses. [Timing test, optical data and proof](paper/PULSE_ORDER.md).
6. In **Find the same binding twice**, use **Match binding**, then **Try more binding**. In the main **A · Delayed return** experiment, compare **Gain vs continued pause** with the earlier baseline. [Return tests and residual bounds](paper/RETURN_TESTS.md).
7. Select **ATP test** to lower effective ATP mobility throughout the main simulation. The [energy audit](paper/ENERGY_AUDIT.md) resolves individual spikes separately and checks a combined binding and transport calibration.

## Main findings and limits

- **Tier 1 evidence** includes published physical mechanisms and measurements in the named preparations. [Physical evidence](paper/PHYSICAL_SOURCES.md), [biological evidence](paper/BIOLOGICAL_SOURCES.md) and [input bounds](paper/BOUNDS.md) distinguish measured scales from model assumptions.
- **Tier 2 public reanalysis** found that 224 of 413 spines with a doubled early lipid-probe signal were still visible at 24 hours in the amyloid-containing arm of the [Edinburgh study](https://doi.org/10.7488/ds/8077). Its activity records cover different slices. Later functional recovery of those individual spines remains unknown. In a separate [activity analysis](paper/ACTIVITY_LINKAGE.md), six of 43 large early departures returned to within 20% of baseline by label matching. A within-slice shuffle reached at least six matches 32.31% of the time.
- **Tier 2 simulation** demonstrated a same-contact recovery under a short exposure. In the late rescue screen, 168 of 584 schedules met the reduced criterion after two weeks. None met the stricter six-response test then. All 168 did after four weeks. Removal is absorbing by assumption.
- **Tier 2 identifiability** distinguishes an instantaneous response to occupied sites, delayed internal changes and structural loss. The same twelve model checks can be satisfied by mechanisms that respond oppositely to state replacement. More than one input is informative. The [matched examples](results/matched_readings.json) are deliberately selected counterexamples.
- **Tier 2 timing test** gave 8.74 percentage points more gain after a continuous exposure than after the same time split into pulses on the same simulated spine. A [formal ordering argument](formal/PulseOrder.lean) rules this out for a class of suppressive binding plus irreversible damage. Replacing the later AMPA receptor distribution with the earlier one reversed the sign. Human kinetics remain unresolved.
- **Tier 2 energy check** overturned two of four energy thresholds in a more detailed replay. A [second fit](results/joint_check.json) passed those checks and the original twelve, but its worst recovery error at two weeks was 5.26%, outside the 5% band. At four weeks it was 0.94%.
- **Tier 2 external failure** is substantial. The removal rule from a fresh start cannot explain first-day disappearance in the public data. A continuous leak can also hide the short-term cost of discrete openings. The circuit-rate prediction does not demonstrate pathological bursting. An independent two-cell voltage test produced extra evoked spikes at selected matched currents.
- **Tier 3** has no admissions. The [atlas](results/theoretical_atlas.json) lists six optional hypotheses with numerical falsification comparisons. No fit requires an unknown protein.

## How to reproduce

The saved project is ready for offline use. The rebuild needs an existing Python scientific environment, a C11 compiler, standalone Lean with Std, and Playwright with a local Chromium browser. The tested host used macOS on Apple silicon, Python 3.12.14, NumPy 2.5.5, SciPy 1.18.1, pytest 9.2.0, Playwright 1.66.1, Google Chrome, Apple Clang 21 and Lean 4.36.0. No Mathlib or Python installation is performed by these commands.

```sh
./run.sh hashes
./run.sh verify
./run.sh rebuild
```

- **hashes** checks every listed file and the disk limits. When the distribution archive is present beside the manifest, it also compares every entry byte for byte. The manifest excludes itself, the archive and temporary files.
- **verify** repeats the tests, scientific audits, proof checks, publication checks and headless browser checks on the saved results. The verifier can also be run directly with `python -B -m audit.independent_verify` from this directory.
- **rebuild** reruns the five phases and writes the compact results, figures, HTML, paper, manifest and ZIP. Keep both public aggregates, `results/public_holdout.json` and `results/public_activity.json`, along with the source ledgers as fixed inputs. The rebuild performs no network requests. Floating-point details and optimizer outcomes can differ across platforms. Run in a copy when comparing against the distributed hashes.
- **render** regenerates the interactive, graphics and manuscript from completed numerical outputs, verifies the package and reseals it.
- **public** is optional and uses the network. It rechecks the original Edinburgh tables in memory against their saved hashes, re-derives the counts and replays the mouse-level validation. The raw observations are not redistributed.

Set `PYTHON` to the desired interpreter if needed. On the original host the script can discover an existing environment in the adjacent research workspace. Set `LEAN`, `CC` or `CHROME` to override executable selection. `SLICE_JOBS` controls worker count and defaults to six. Use a smaller count on a low-memory host. The scripts use temporary local compiled libraries, stream intermediate calculations, print disk use by phase and never require a new virtual environment.

## Project map

| Question | Where to look |
|---|---|
| What exactly evolves? | [Units](src/units.py), [state vectors](src/schema.py), [fast](src/fast.inc), [slow](src/slow.inc) and [bath and circuit](src/step.inc) |
| What did the search fit? | [Criteria](src/empirical_constraints.py), [inverse search](src/neptune_discovery.py), [selected checks](results/candidate.json) and [counterexamples](results/obstructions.json) |
| What is the removal boundary? | [Reflected increments](formal/Barrier.lean), [landscape](src/landscape.py) and [order windows](results/order_window.json) |
| Which orders restore function? | [Full schedule results](results/selected_orders.json), [electrical tests](results/strict_orders.json) and [state replacement](src/memory.py) |
| How can mechanisms be distinguished? | [Rate stress](src/rate_challenge.py), [root matching](src/matched_readings.py), [delayed measurements](src/two_readings.py), [input redesign](src/redesign.py) and [uncertainty theorem](formal/Discrimination.lean) |
| Can one observation separate the binding models? | [Optical data mapping](src/binding_evidence.py), [mixtures](src/optical_bridge.py), [calibration search](src/optical_search.py) and [timing experiment](src/pulse_order.py) |
| How fast can a contact disappear? | [Upper comparison](src/kinetic_bound.py), [certificate](results/kinetic_bound.json), [energy replay](src/periodic.py) and [joint fit](src/joint_check.py) |
| What was verified? | [Proof dependencies](results/lean.json), [independent dynamics](audit/dynamics.py), [phenotype audit](audit/observations.py), [alternative audit](audit/alternatives.py), [input audit](audit/identification.py), [evoked spike audit](audit/evoked.py), [activity audit](audit/activity.py), [return and energy audits](audit/returns.py), [spacing audit](audit/pulses.py), [browser audit](audit/browser.py) and [claim checks](audit/publication.py) |

The primary reports use the single vector in `results/candidate.json`. Files beginning with `selected_` use that vector. The unprefixed landscape, contact, order and pause runs preserve the initial model as a comparator. The alternative coefficient screens, matched examples and optional mechanisms are identified separately. Model results are conditional on the operational thresholds and observation choices in the paper.

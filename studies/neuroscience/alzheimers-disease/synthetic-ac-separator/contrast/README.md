# [SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]

## Can a few differences explain the result?

**One comparison already separates the three simulated responses in 98.67–98.99% of held-out trials.** Compare the marker just after input returns with its level early in the gap. A delayed response still reflects the preceding low input. A direct response already follows the returning input. A permanently retained rate barely moves. Each decision uses an entire trial of 256 synthetic people.

This checks the classifier independently of the full covariance analysis. It shares the D4 schedule and simulator, including the strong assumption that a rapid, signed readout of the protective rate exists. No validated human marker is assumed. The simulated times below are identifiers for the existing stress test.

## Three observable differences

The fixed D4 schedule uses days −28, −16, 0, 17, 25, 83, 87, 91, 94, 103, 143 and 146. We only read the rapid channel. A positive marker movement indicates a larger protective rate. Each contrast subtracts two averages **within each participant** and then averages the paired results across participants. A person with no usable reading on either required side drops out of that contrast only. This cancels constant personal offsets. It leaves noise, trends, response variation and any selection effects.

| Feature | First average minus second average, by scheduled visit | Timing check | Mean usable per trial |
| --- | --- | --- | ---: |
| Depth | (−28, −16, 0) minus (83, 87) | Before the scheduled return at 90 | 246.2 |
| Rebound | (91, 94) minus (17, 25) | First side must fall on the recorded return day or the next five days | 223.6 |
| Pulse | 146 minus 143 | Relative to the recorded final pulse, first side days 0 to 1 and second side days −4 to −1 | 161.0 |

Integer day labels represent half-day observations in the simulator. The actual recorded day determines eligibility inside each nominal window. Skipped pulses yield no event pair. The day 103 visit is unused. These are differences of a simulated rate readout. Estimating a derivative from digital cognition would have different error.

| Training profile | Depth | Rebound | Pulse |
| --- | ---: | ---: | ---: |
| A, 3.5-day half-time | 0.655 | −0.248 | −0.062 |
| A, 14 days | 0.627 | −0.499 | −0.018 |
| A, 90 days | 0.246 | −0.252 | −0.007 |
| B | −0.015 | +0.004 | −0.008 |
| C | 0.657 | +0.310 | +0.121 |

Depth separates retained protection from washout. Rebound changes sign between A and C because it compares different exposure histories. The last pulse provides a second check on a quick rise. The signs in this table depend on the simulated waveform, orientation and response times. They are empirical averages, with no universal sign guarantee.

## Calculation and validation

- Estimate a three-number center for each mechanism and each of 3.5, 7, 14, 30 and 90 days from 12,288 fresh calibration participants (seeds 41031–41033). For a new trial choose the nearest center by ordinary squared Euclidean distance. Each class gets its nearest half-time. No true half-time, fitted covariance, personal latent state or clinical score enters the decision. For binary A/C scoring remove B before selecting the nearest class. The exploratory scalar version retains rebound alone. Its approximate class boundaries are −0.122 and +0.157.
- [Results and training centers](check.csv) use the reference simulation with sensor SD parameter 0.8, sensor half-time 0.75 day, full coupling and residual 0.15. After a separate pilot, the evaluation used 64 new blocks of 4,096 participants (seeds 99031–99094). These make 1,024 disjoint trials of 256 each. Each participant supplies paired potential outcomes for all classes and half-times. The 262,144 participants are reused across conditions. Equal class weighting gives balanced accuracy.
- Three features classified 3,071 of 3,072 trial outcomes correctly at **each** half-time. A and C were always distinguished in this run. B had one error, reused across all half-times because B's readout does not depend on half-time. For each of 15 nominal three-class recalls, we used a one-sided exact binomial lower bound with tail 0.05/15. The minimum was **99.23%**. The simultaneous guarantee is about Monte Carlo sampling conditional on the trained rule and the synthetic generator. It excludes model uncertainty and does not cover the exploratory scalar rule. Zero observed errors cannot certify perfect classification.
- With a sensor sensitive only to exposure, all three label distributions coincide. Equal-weight accuracy is exactly **50% A/C and 33⅓% A/B/C**. With an unobserved additional lag that makes the direct channel reproduce A, A/C accuracy also becomes **50%**. The code reuses the identical nominal channels for these controls. A unit test independently regenerates the corresponding simulator scenarios and checks equality. Neither result extends to complementary channels omitted here.

The simplified rule uses recorded pulse dates and feature-specific inclusion. Its performance need not match a method using all nominal visits and a different missing-data rule. This comparison checks interpretability under shared assumptions. It cannot establish biological validity.

From the project root, run `python -B -m contrast.check` and `python -B -m unittest contrast.test_check` using the project's NumPy/SciPy environment. Only `contrast/check.csv` is regenerated.

# Methods and reproduction

[Report](README.md) · [Analysis](pair.py) · [Figure](figure.py) · [Checks](test_pair.py)

## Run offline

Keep the bundled directory structure. From the tau_pair directory, run `sh run.sh` with an environment containing the dependencies. Python 3.12 was used.

```sh
python3.12 -m venv ../.venv
../.venv/bin/python -m pip install -r requirements.txt
sh run.sh
```

The script generates 15 tables and one figure, then runs 13 tests. An existing interpreter can be selected with PYTHON. The earlier simulator and calibration data are included. No raw patient records are used.

## Data

This is a targeted comparison of primary research on amyloid exposure, tau Ser262, Tyr29, neuronal activity, compartmental localization and site-specific interventions. For source links and interpretation see the [report](README.md). Two publications supply the new plot readings. Human cell experiments and human neuropathology answer different questions. A disease association cannot supply a minute-scale rate.

* [Buchholz et al. (2025)](https://doi.org/10.1002/alz.14403) contributed the [existing active percentages](../human_factorial/neurons.csv) and [basal signals](../tau_state/buchholz.csv). The new measurements in [human.csv](human.csv) come from the center marks of six violins in Figure 3B and the centers and half-spans of 16 error bars in Figures 4G–H and 5E–F. I used the printed tick coordinates to calibrate each axis. These are readings of a published graphic. Numerical precision in the files is for reproduction. Individual cells do not count as independent study replicates. The authors report approximately three to four experiments in the relevant activity panels.
* [Bell-Simons et al. (2025)](https://doi.org/10.1111/acel.70215) contributed a separate check on localization. Figure 4a identifies the one-site changes as Ser262. I read the bar heights in Figure 4e–f for the single-site variants relative to 0N3R. A pixel corresponds to about 0.013 axonal or 0.017 dendritic units. Small differences of a few pixels should not be overinterpreted. The paper displays SD in these panels. The file records normalized means only. The authors' group comparisons do not constitute a formal equivalence test of the two single-site variants.
* [Williamson et al. (2002), Figure 5](https://pmc.ncbi.nlm.nih.gov/articles/PMC6757621/) supplied a one-minute peak sample in [the prior inputs](../local_tau/evidence.csv). The authors report sampling at baseline, 1, 2, 5 and 10 minutes. I did not estimate a decay constant from those blots. The 10 µM Aβ25–35 fragment exposure is distinct from the 1 µM full-length oligomer mixture in the activity study.
* Site-specific protection against amyloid-associated spine loss at 24 hours was observed for Ser262 and Ser356 in [Mairet-Coello et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC3784324/). [Zempel et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC3831312/) reported an approximately one-hour lag for a combined Ser262/Ser356 signal relative to early changes. Both studies involved rodent neurons. [A study of prior Ser262 modification](https://pmc.ncbi.nlm.nih.gov/articles/PMC9569960/) examined amyloid-related tau accumulation in hamster cells over 72 hours. None of these experiments calibrated the first-hour human model.

The optional [source verification script](extract.py) downloads the two open source files only when requested, validates their SHA-256 digests and checks all 28 entries (including two normalization references). It needs PyMuPDF and Pillow in addition to the analysis dependencies.

```sh
../.venv/bin/python -m pip install PyMuPDF==2.3 Pillow==13.0.0
../.venv/bin/python extract.py --fetch
```

Source documents are excluded from the archive. Checks of the original activity and staining measurements are in [human_factorial](../human_factorial/extract.py) and [tau_state](../tau_state/audit.py).

## Mathematical model

The existing [local simulator](../local_tau/local.py) supplies the wild-type calibration and recovering state. I checked the implementation against the earlier [time-domain solver](../tau_sites/candidates.py). The time unit is a minute. M is either a signal that rises linearly to 1 at minute 1 then decays exponentially, or a constant input of 1 after exposure representing pre-existing permissive tau. X starts at zero.

```text
dX/dt = k M(t) (1 − X) − ln(2) X / h
```

The forward rate k absorbs unknown pulse magnitude and coupling. h is the recovery half-life. The pulse solution uses a midpoint drive on 0.025-minute intervals with the exact linear solution within each interval. For constant drive the solution is k(1 − exp(−rt))/r where r = k + ln(2)/h. Brent's method solves for k at a fixed endpoint. The tested decay half-lives are 2, 5, 10 and 20 minutes and recovery half-lives 30, 60, 120 and 240 minutes. The reference uses 5 and 120 respectively. The 80-minute sensitivity case allows ongoing input through staining. Each timing combination gets its own fitted rate, without a prior on plausible gain. Some extreme fits require very large rates. Neither the grid nor the fit yields a probability distribution.

## Two separate calibrations

**Figure 4E** supplies the population contrast. Subtract the tau-deficient loss of 1.041957 percentage points from the wild-type loss of 15.958479. This leaves 14.916522 points to explain out of 61.166693 points of available activity. Thus the target X is 0.243867. This is the scale of the virtual four-arm interventions. [Target table](results/target.csv)

**Figure 5B–C** supplies the isoform comparison. Let C be control activity, A exposed activity, g the GFP-only loss of −1.378199 points and H = C − g. The reference 1N4R excess is 15.530306 points out of H = 65.091442, giving X = 0.238592. Its own controls are essential because Figure 5 used a different indicator and experimental series.

For each form i, S is basal staining divided by the 1N4R staining. The primary hypothesis predicts L = g + H S X(T,k). This maps S to the susceptible fraction. The alternative rate model predicts L = g + H X(T,k S). Both share the same response dynamics across forms. Replacing S by one gives a trigger without Ser262 dependence. Replacing the pulse with a constant exposure gives a susceptibility model without a newly induced trigger. With both replacements the mechanism requires tau but neither site. The data lack group-specific Tyr29 trajectories. The test therefore covers the common-pulse case.

At fixed time in the first model, S and X enter only through their product. A common endpoint value for X can be obtained with either input by changing k. For leave-one-form-out testing, least squares fits a single X in [0,1) to five group losses with the observed background fixed, then each input profile's k is analyzed independently. The reference staining is an arbitrary common normalization. No held-out activity is used for fitting. The errors are reported as root mean squared and mean absolute errors in points. There is only one large positive excess, so omitting 1N4R makes the estimated response hit zero for every model. Six summaries cannot support a reliable model ranking.

For the localization sensitivity test S is multiplied by the 1N4R axonal enrichment center divided by that form's center. This assumes that lower axonal enrichment translates into proportionally greater vulnerability outside the axon. It could double count compartment information in the stain. I do not apply this adjustment to mixed endogenous WT. I also varied the power applied to S and tried three choices for g. [Threshold check](results/threshold.csv) · [Background check](results/contrasts.csv)

For an illustrative allowable excess b in 2N4R, the rate-model bound is X⁻¹(b/H₂) / (S₂ × k₁), where the inverse is with respect to k. The signal shape and downstream recovery remain common. The target b is measured relative to g, so a 2-point excess corresponds to a total drop of 0.622 points. Negative excesses have no nonnegative injurious solution. The displayed ceilings depend on the assumed model.

For approximate errors I propagated the plotted SEMs of control, amyloid and staining groups with a numerical gradient of the full predicted-minus-observed contrast. I varied control–amyloid correlation within each group over −0.5, 0 and 0.5 and assumed zero correlation across groups. The shared GFP mean enters once. Location centers and WT normalization are held fixed. Neither donor pairing nor full covariance is available. These sensitivity checks do not assign statistical significance.

## Virtual site interventions

A hypothetical reduction u in basal input leaves a fraction s = 1 − u of susceptible activity. A reduction v of the induced pulse changes k to k(1 − v). With both required, residual extra loss is H s X(T,k(1 − v)). The additional rate model uses H X(T,k s(1 − v)). In the parallel comparison I split the baseline loss equally between the two independent paths. The specified 50/50 split is illustrative. Any fixed additive split gives zero overlap in the absence of nonlinear coupling. The model preserves baseline activity and the tau-independent amyloid effect. It does not assert that a real intervention would have those properties.

For each model I ran all four combinations at reductions of 50%, 80% and 100%. The overlap contrast is the sum of each individual rescue minus their combined rescue. The resulting 2,304 arm outcomes comprise six mechanisms, 32 timing configurations, three reductions and four arms. The intervention could start at time zero or, in a separate timing analysis, remove the induced drive completely after m minutes while leaving the already disturbed fraction to decay. For the latter, remaining extra loss is H X(m) 2^(-(T−m)/h). An existing disturbance recovers gradually after the switch. The code only simulates the mathematical effect of a selective change.

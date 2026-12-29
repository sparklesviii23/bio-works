# Data, assumptions and checks

[Report](README.md) · [Calculations](compare.py) · [Figure](figure.py) · [13 analysis tests](test_state.py)

## Reproduction

Run from the tau_state directory. Keep the adjacent simulator and data directories in place. The run is offline once the numerical dependencies are installed. Python 3.12 was used.

```sh
python3.12 -m venv ../.venv
../.venv/bin/python -m pip install -r requirements.txt
sh run.sh
```

With a pre-existing environment, run `sh run.sh` directly or set the PYTHON environment variable to the desired interpreter. The script regenerates 13 CSV files in results, creates comparison.png and runs the tests. The original model and its prior analysis have separate test files in the factorial and human_factorial directories.

### Optional source audit

```sh
../.venv/bin/python -m pip install PyMuPDF==2.3 openpyxl==3.1.5
../.venv/bin/python audit.py --fetch
```

The [audit script](audit.py) uses curl to obtain missing public sources and saves them in the adjacent private directory. Omit the fetch flag to use cached sources. PDF and workbook versions are pinned by SHA-256. The registry can change, so the script verifies the 9 extracted rows against the checked-in snapshot. The optional write flag replaces the four input tables. Published PDFs and workbooks are excluded from the package.

I searched for amyloid challenge and selective tau changes in human-derived neurons, human tissue studies of tau toxicity and randomized human evidence for state-specific tau engagement. This targeted review was conducted on December 28, 2026 local time. It is exploratory. The studies, readouts, working models and sensitivity checks were selected with knowledge of the publications.

### Source map

- [Buchholz et al.](https://doi.org/10.1002/alz.14403) · [Figure 4B](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=15) and [Figure 5G](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=17). [buchholz.csv](buchholz.csv) gives means and standard errors from the vector error bars. Normalized controls are 1 by construction. The one-hour activity means are from the [prior extraction](../human_factorial/neurons.csv), panels 4E and 5B–C. Only the six reintroduced forms are included in the across-form correlation. The natural mixture in the wild-type line is shown separately. Basal fluorescence does not measure activity of a toxic species. The activity loss standard errors assume independent means for display.
- [Al Kabbani et al.](https://doi.org/10.3390/pharmaceutics18081038) · [Figures 2D and 3B](https://pmc-oa-opendata.s3.amazonaws.com/PMC13516559.1/PMC13516559.1.pdf#page=9). [al_kabbani.csv](al_kabbani.csv) records 45 manually identified symbol centers from the PDF's raster graphics. The script specifies page coordinates, magnification and axis calibration and checks for dark ink under all selected centers. It does not infer marker identities automatically. A two-pixel shift corresponds to roughly 0.9 percentage points in the cluster-size panel. Reference groups are normalized to 1. Each of three points per group represents a biological repeat. Neither cell counts nor individual clusters are treated as independent repeats.
- [Bassil et al.](https://doi.org/10.1038/s41467-021-25344-6) · [Figure 2 source workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC8410795.1/41467_2021_25344_MOESM7_ESM.xlsx). [bassil.csv](bassil.csv) preserves 204 rows of well-level values for five readouts, including flags and blanks from columns E–AB. Concentration labels follow the worksheet even where paper rounding differs. The main analysis omits starred values because they appear excluded from the plotted means. A sensitivity run includes them. Blank values remain missing. Baseline excess phosphorylation is set to zero by definition. The 24 cells in worksheet rows 29 and 30 match exactly. I count them once at day 3 or omit both rows. Other identical entries also occur, including the four highest-exposure synapsin values on days 7 and 10. Only the lower three exposure levels enter the prediction analysis. The well counts describe these cultures and do not quantify uncertainty across donors.
- [AuTonomy trial results](https://clinicaltrials.gov/study/NCT04619420?tab=results) · [registry data](https://clinicaltrials.gov/api/v2/studies/NCT04619420). [patients.csv](patients.csv) contains nine aggregate rows from outcomes 1, 7 and 11 in the posted order, each at week 104. The study first posted results on November 5, 2026. Registry mixed-model clinical estimates and intervals are retained, reversing signs and confidence limits for CDR-SB so positive values always favor treatment. For free CSF p217-positive fragments the registry reports unadjusted changes and standard deviations. I subtract the placebo change from each active change and use a Welch interval from SD²/n contributions. These are exploratory estimates on small subsets, with a shared placebo. They do not measure intracellular occupancy or individual mediation.

## Simulator and counterfactual assumptions

The [original Brain class](../factorial/model.py) supplies x(t), the fractional reduction in free soluble amyloid, the response filter, injury calibration and neurogranin scaling. With identical response timing I compared the prior direct pathway with complete dependence on ordinary tau and the fully tau-mediated pathway. They give identical trajectories across all four interventions for injury, neurogranin, CDR-SB and the synaptic density proxy. This is checked at every simulated time.

For selective intervention I model the remaining fraction of the amyloid-linked injury as

```text
(1 − x) × (1 − n) × [(1 − w) + w × (1 − s)]
```

Here n is the fractional suppression of ordinary tau function, s is selective suppression of the induced activity and w is the share of the tau-dependent response routed through the induced activity. The two suppressions can act together. The original seven-day engagement half-time applies in the brain simulation. The added amyloid treatment contrast at day 84 uses the previous 14 days of the filtered injury proxy. Background effects independent of amyloid cancel in the additive contrast and are omitted. I used the matched timing setting to isolate dependence on selectivity. No kinetic rate of molecular conversion was inferred.

The separate one-hour prediction is 1.042 + (15.958 − 1.042) × (1 − n) × (1 − ws), at assumed full target engagement for the stated percentages. It keeps the observed knockout residual fixed. The previous concentrations, clinical time scale and units do not transfer to the culture. The 80% example tests a specified hypothesis, without mapping any real intervention to 80%. Reducing ordinary tau by 30% alongside the selective intervention reduces the predicted 100% retention under susceptibility to about 70%. This illustrates why preserving ordinary tau function matters.

## Three-hour predictions

For each exposed enzyme group, let M be normalized cell-body tau. Approximate residual induced activity by (M − 1) divided by the same excess in the amyloid-only group, bounded between zero and one. Predicted normalized Homer1 size is 1 minus the amyloid-only deficit multiplied by this ratio. The pre-existing susceptibility benchmark uses ratio 1 for every group, assuming no independent enzyme effect. A specificity check substitutes polyglutamylated tubulin for tau. All three are restrictive benchmarks for a single endpoint. Additional calculations remove the upper bound or both bounds.

I use unweighted root mean squared error across the three perturbed arms and omit each arm in turn. The fitted reference and the treatment means come from the same paper. The relative error comparison carries no formal significance level. A direct enzyme effect equal to each remaining discrepancy would permit either explanation.

[Uncertainty checks](results/uncertainty.csv) vary all six possible alignments between three repeats in each treatment comparison. A separate deletion check removes one point in each exposed comparison group in all nine ways. The t intervals use independent group standard errors and a conservative two-degree-of-freedom multiplier. [Simulation checks](results/sensitivity.csv) perturb means independently using their SEMs times standard normal or t(2) draws, with 50,000 draws each and seed 907. I retain positive marker values with a positive reference excess for both candidate markers and a positive reference deficit for Homer1. Quantiles of error across these perturbed datasets are sensitivity results, with no causal probability interpretation.

## Prediction over time

For the three lowest nonzero exposures, I compare a constant drive to the positive part of measured pS396/404 minus the concurrent control. The higher two groups show marked loss of cell-body markers. The prediction target is 100 minus synapsin count in percent of control. Candidate inputs also include saturating functions p/(p + K), where K is 0.25, 1 or 4 in normalized excess units. These are scenarios. No molecular dissociation constant is implied.

Each drive passes through a first-order response with half-time 0, 1, 3, 7, 14 or 30 days. At zero the response is instantaneous. Otherwise it starts at zero and follows the exact solution for linear interpolation between visits. A missing day 7 phosphorylation value at the lowest exposure excludes that outcome from all models. The drive spans that gap linearly. The steady input is present immediately after baseline.

Within each exposure I fit one nonnegative scale by least squares to the remaining post-baseline visits, withholding the synapsin value to be predicted. The tau model has access to the measured tau trajectory, including the omitted outcome's visit. This tests whether the marker tracks the shape of the response. It is a retrospective reconstruction, with no independent validation cohort. Predictions are bounded to 0–100 points of loss. Scores pool all withheld predictions. Sensitivity codes 0, 1 and 2 indicate the main calculation, inclusion of starred observations and omission of both duplicated early rows, respectively. Selecting the best tested delay on these same scores is optimistic. The [full grid](results/timing.csv) shows the comparison for each delay and exposure.

The synaptic readouts, cells, control conditions and time points differ across studies. I did not combine them into a disease-wide mediation percentage or odds for either hypothesis.

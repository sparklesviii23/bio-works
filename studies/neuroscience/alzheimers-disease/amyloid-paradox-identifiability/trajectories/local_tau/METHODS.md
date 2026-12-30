# Testing the timing of a local tau response

[Report](README.md) · [Analysis](local.py) · [Figure](figure.py) · [Tests](test_local.py)

## Reproduction

From this directory, with the adjacent simulator directories in place, the following commands reproduce all 14 result tables and the figure, then run 14 tests. Python 3.12 was used.

```sh
python3.12 -m venv ../.venv
../.venv/bin/python -m pip install -r requirements.txt
sh run.sh
```

With the dependencies already installed, run `sh run.sh` directly. The script prefers the adjacent virtual environment. Set PYTHON to specify a different interpreter. The analysis runs offline and contains only published summaries, measurements of plots and model calculations.

### Source checks

I searched for time-resolved human amyloid responses, synaptic tau localization, phosphorylation, uptake, and functional measurements in human neurons and isolated terminals. The targeted search was conducted December 28, 2026 local time. No individual patient records or animal rate estimates are needed for the minute-scale calculations. Study selection and model scenarios are exploratory.

The optional script checks five hash-pinned primary source files, including the plotted bar positions in two human terminal studies. It uses curl and saves source files in the adjacent private directory. The source papers are excluded from the package.

```sh
../.venv/bin/python -m pip install PyMuPDF==2.3
../.venv/bin/python read_sources.py --fetch
```

Omit the fetch flag for the cached files. The write flag replaces human_synapses.csv. Figure identities and bar positions were identified by reading the plots. The script checks the reported coordinates against the original ink, then converts the vertical positions to axis units. This does not independently recover raw data. The [evidence table](evidence.csv) contains hand-transcribed timing and localization constraints. Neither a tau phosphorylation amplitude nor a human synaptic decay rate was inferred from a blot.

| Source | Use |
|---|---|
| [Buchholz et al. 2025, §2.13 and Fig. 4E](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/) | The [previously digitized activity means](../human_factorial/neurons.csv) and [16 observations](../human_factorial/symbols.csv) set the activity scale. The methods describe the staining interval. The result is a calcium activity contrast, with no human synapse-to-neuron calibration. |
| [Williamson et al. 2002, Fig. 5B–C and results](https://www.jneurosci.org/content/jneuro/22/1/10.full.pdf#page=5) | Human cortical cell lysates sampled at baseline and 1, 2, 5 and 10 minutes. The authors report a peak at the first positive time point using a phosphotyrosine-29 tau antibody. This sets only the example peak time. The human experiment used 10 µM Aβ25–35. Buchholz used 1 µM oligomeric amyloid and a different preparation. No molecular rate is transferred between them. |
| [Tai et al. 2014, Fig. 4](https://doi.org/10.1186/s40478-014-0146-2) | Total tau immunoreactivity in control paired synapses. Pre-only 0.337, post-only 0.375 and both 0.048 sum to 0.760. A detection fraction may reflect assay sensitivity. It is an illustrative availability parameter for the network sensitivity calculation only. |
| [Bilousova et al. 2016, Fig. 7](https://pmc.ncbi.nlm.nih.gov/articles/PMC4715217/) | PHF-1 reactivity in one example is 21.5/8.9 ≈ 2.42 times as frequent in amyloid-positive terminals as in the entire sample, which includes those terminals. The report uses the authors’ aggregate direction across regions separately. These values do not provide transition probabilities. |
| [Sato et al. 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC6137722/) | The approximate population turnover comparison is 1 − 2^(−1/(23 × 24)) in an hour. It plays no role in the local state kinetics. |
| [Kadamangudi et al. 2025, Fig. 4c](https://pmc-oa-opendata.s3.amazonaws.com/PMC11652575.1/PMC11652575.1.pdf#page=16) | After one hour with supplied tau oligomers, digitized relative internalized fluorescence was about 1.00, 1.19, 1.59 and 1.57 at plotted amyloid levels of 0, 2.5, 5 and 10 µM. The bottom scale of a broken axis was used. The article reports eight pooled control specimens and eight independent experiments. The 15-minute observation is a distinct tau-only time series in supplementary Fig. 8. |
| [Marcatti et al. 2022, Fig. 8](https://pmc-oa-opendata.s3.amazonaws.com/PMC8979934.2/PMC8979934.2.pdf#page=13) | I read the GluA1/Nrx1β potentiation marker, expressed as percent of basal. Control, amyloid, preformed tau and combined groups read approximately 282, 277, 134, 98 in frontal cortex and 242, 63, 99, 99 in hippocampus. Two pixels correspond to about 4.5 points. Small differences are unresolved. Supplied tau is distinct from a change in endogenous tau. |

The two terminal assays are reported for biological interpretation only. Relative fluorescence and receptor signals have no known conversion to the percentage of neurons with spontaneous calcium activity.

## Simulation

First I replayed the [four-arm brain](../factorial/model.py) and the [selective intervention](../tau_state/compare.py). The original drug and marker time base is in days. Week 12 retention of the extra simulated amyloid benefit was 20.1% for either hypothesis with ordinary tau suppression, and 100% versus 20.1% when the induced action alone was suppressed. [Replay result](results/earlier_brain.csv)

I extended the simulator with a local compartment resolved every 0.01 minute and used the [same first-order response function](../biophysics/pathways.py) with its time units set to minutes. Neither the clinical calibration nor antibody exposure is transferred into the culture. The local calculation starts at exposure with a normalized stimulus. It does not estimate the concentration of toxic tau in vivo. It tests necessary kinetics and response capacity, conditional on such a state existing.

Denote the amyloid-induced loss with ordinary tau by X, the loss with tau absent by Y, and baseline activity with tau present by C, all in percentage points. The target is D = X − Y. The maximum remaining activity available to lose is H = C − Y. This treats the knockout residual as an additive component. The model requires D/H = 0.24387. An alternative denominator C gives 0.23978. Knockout may change development or excitability, so this decomposition is a working assumption.

### Reversible models

The normalized induced signal M rises toward 1 with half-time h1 under sustained exposure. The response R follows M according to dR/dt = ln(2)(M − R)/h2. Both states start at zero. A zero half-time denotes an instantaneous step. Predicted additional loss is H × q × R, with q from 0 to 1 representing the susceptible fraction of remaining activity. With equal half-times h and z = ln(2)t/h, R = 1 − (1 + z)exp(−z). I analyzed for the largest equal half-time compatible with the target at each assumed capacity and onset delay. Rates need not actually be equal.

The short-pulse alternative rises linearly from zero to one in the first minute and then decays exponentially. I maximized R at the readout over nonnegative downstream half-times for each candidate decay rate. The implementation uses bounded numerical optimization over log half-time, checks the instantaneous case and independently tests a fine grid and direct numerical integration. Bounds are specific to a linear first-order response. Rapid saturation, lags, recurrent firing and other nonlinearities can alter them.

I also considered 20 further minutes of continuing input and, separately, removal of input at minute 60 followed by decay of the sustained state. These are sensitivity cases. The data do not establish which stimulus history prevailed during staining.

### Lasting downstream effects and connections

A persistent response follows dR/dt = k M(1 − R) − ln(2)R/b. Here k is a peak activation rate and b the downstream recovery half-time. I integrated the midpoint value of the drive exactly within each 0.025-minute interval, then analyzed for k given the target. An independent differential equation solver and the analytic no-recovery limit check accuracy. The fitted rates illustrate what would be required. They have no measured human prior.

The contact calculation assumes n independent effective contacts with equal probability a × R × e of being affected, where a is availability and e is an unknown efficacy from 0 to 1. I evaluated the probability that at least k contacts were affected using the binomial survival function, then inverted it to get the required e. This treats a continuous response as a per-contact probability for a separate sensitivity test. Anatomical connectivity, independence, threshold and efficacy were not measured. The exercise demonstrates which conclusions rely on the mapping from a local contact to a neuron.

### Matched predictions and virtual interruption

All three histories are calibrated to the same minute-60 target. The pre-existing susceptibility example uses an instantaneous input and 15-minute response. The sustained example uses two 15-minute steps. The persistent example uses a one-minute peak, five-minute decay, 60-minute recovery, 50% capacity and a fitted k near 0.248 per minute. At a virtual interruption the induced toxic input to the response is set to zero, existing effects recover at their assigned rate and normal tau is unchanged. The pre-existing pathway remains active. All times except the imposed endpoint are predictions. The early shape depends on the selected rates and cannot identify the cause by itself.

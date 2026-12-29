# PS recovery analysis and source audit

[Findings](README.md) · [Analysis](analyze_ps.py) · [Figures](figures_ps.py) · [Independent source checks](check_downloads.py) · [Tests](test_ps.py)

## What would identify recovery?

[INFERRED BOUND] The target population is a set of previously transmitting synapses that are structurally intact, PS positive and demonstrably impaired **before** allocation to blockade or control. At a defined follow-up, count a success only if the original contact and its partner persist and evoked transmission has recovered durably. The target comparison is the difference in success probabilities across arms among all eligible sites. A recovered site would need repeat functional confirmation. Missing identities are unresolved, and restricting the analysis to observed survivors after treatment could bias it.

[INFERRED BOUND] I searched PubMed, PMC, publisher supplements, Zenodo, Dryad and Edinburgh DataShare for combinations of phosphatidylserine, PSVue, annexin V, microglial phagocytosis, synapse survival, recovery, amyloid, calcium imaging, mEPSCs, MERTK, MFG-E8, GPR56 and TREM2. I sought same-contact linkage first, then experiments on structure and function under the same intervention. This was a targeted search of public sources through December 2026. A deposit that I could not verify is not evidence that no such data exist.

[INFERRED BOUND] The table distinguishes the kinds of evidence available. A dash means the required measurement was unavailable for this comparison.

| Source and material | PS and identity | Intervention | Structural readout | Functional readout |
|---|---|---|---|---|
| [Gobbo et al.](https://doi.org/10.7488/ds/8077) · individual sites | Same site, baseline to 2 h | Different extracts | Survival at 24 h | — |
| [Scott-Hewitt et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC7429741/) · workbooks | PS masked broadly | Before coculture, WT or Trem2-null microglia | Dendrite spine density | Whole-cell electrical event rates |
| [Rueda-Carrasco et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) · Fig. 2F, EV5 | PS with calcium in the same field | No documented blockade in that field | Visible at recording | One-minute spontaneous calcium |
| Same study · Figs. 2G–K | PS probe in fixed fields | Masking at amyloid onset | PS spots, no fate IDs | Activity distributions at three times |
| [Wu et al.](https://doi.org/10.7150/thno.116797) · digitized graph | — | Pre-existing Mertk deletion | Paired marker counts | Whole-cell electrical events |
| [Kurematsu et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC9195048/) · digitized graphs | Repeated imaging under PS concealment | D89E during maturation | Olfactory bulb spine turnover | Separate dentate recordings |
| [Shi et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC8626497/) · source workbook | — | MERTK deletion before stroke | Synaptic markers | Neurological scores |

[OBSERVED NEURON/PRECLINICAL] Another relevant study, [Sokolova, Puletti et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC13852721/), reports reduced engulfment and higher synapse density in one amyloid mouse model and memory effects in another. The authors did not test mediation by exposed PS. I could verify the manuscript and supplement inventory, but not retrieve the source tables through the public endpoints tested. No numbers from that study enter the calculations.

## Site retention without blockade

[INFERRED BOUND] From [Gobbo and Spires-Jones, Edinburgh DataShare](https://doi.org/10.7488/ds/8077), [Fig. 5 CSV](../data/Fig5Data_PsVue_changes.csv), use one row per animal, slice and ROI. Verify relative change as the two-hour PSVue mean divided by baseline minus one. Set a separate threshold in each homogenate batch using the 90th percentile of Aβ-depleted sites with linear interpolation. Score strictly greater values as high. Thresholds were +49.1% and +60.6% for the 2023 and 2024 batches. This rule is exploratory. The [earlier analysis](../README.md) used within-slice medians.

[INFERRED BOUND] Report pooled retention for all Aβ+ sites, plus high-minus-other retention within each slice with both classes, then average the contrasts within and across mice. One mouse has only high sites. The matched contrast and pooled proportion use different weights. [Fixed-label omission](results/ps_matched.csv) drops one contributing mouse at a time after classification. [Full omission](results/ps_reclassify.csv) removes each of the 13 animals including its control data, resets thresholds and reclassifies. A surviving but functionally unmeasured site could be active or inactive. Consequently visible survival bounds the fraction both visible and functional only in this observed, unblocked cohort.

## PS masking and electrical events

[OBSERVED NEURON/PRECLINICAL] In the [Scott-Hewitt source file](development/sources/EMBJ-39-e105380-s003.xlsx), two separate parsers reconstruct dendrite measurements from columns B, C, P, Q and per-cell rates from J, K, Y, Z. The [source audit](development/README.md) documents labels and missing experiment IDs. The main comparison is each condition’s masked minus unmasked arithmetic mean, with removal of one entry at a time as a sensitivity check. No assumption of independent dendrites is used for inference. The difference between the wild-type and knockout series is descriptive. A culture-level interaction test requires independent experiment identifiers.

[IN-SILICO SIMULATION] For a counterexample only, let d and f equal the two masked/unmasked ratios of density and frequency. Assume comparable dendritic length, no replacement of the initial complement of inputs and additive contributions to whole-cell events. If existing inputs contribute r times their original rate and extra structures contribute s times that original rate per contact, f = r + (d − 1)s. Solving with s = 0, r = s or r = 1 reproduces the observed means exactly. No contribution is assigned to an actual spine. These examples demonstrate why the aggregate data do not determine transmission in the retained subset.

## Calcium, tag burden and missing identities

[OBSERVED NEURON/PRECLINICAL] [Rueda-Carrasco et al., source archive](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s001.zip) · [Correction](https://pmc.ncbi.nlm.nih.gov/articles/PMC11377753/) · [Files and hashes](../microglia/manifest.csv). The [extracted cells](results/rueda_cells.csv) retain panel, block, worksheet, address, arm and hour. I checked Fig. 2F, 2G and 2J values against the earlier XML extraction and added Fig. 2K mean-intensity fields. There are 283 PS-classified spine measurements, 2,524 calcium measurements by culture and time, and 144 entries each for punctum density and intensity. A zero is an observed event count. A blank is excluded. No row order is treated as a longitudinal identifier. In block 2, both control and unmasked coculture counts at baseline and 48 hours are independently nondecreasing down the columns. [Row order audit](results/row_order.csv)

[INFERRED BOUND] Use within-block medians for the primary descriptions. To compare distributions with their own baseline, use the first Wasserstein distance for each experimental arm and block. For integer event counts it equals the sum over integer thresholds of absolute differences between cumulative fractions. It measures the magnitude of the population shift, in events per minute. It cannot track which spines resumed normal activity. A separate test checks the computation against this cumulative-sum formula. The masked-minus-unmasked 48-hour differences were +9.49, +9.39 and +19.47 events/min across blocks. With only three blocks the smallest possible two-sided exact sign-test p-value is .25.

[INFERRED BOUND] Following the caption for Fig. 2H, I defined high activity as exceeding the mean plus two sample standard deviations at time zero within each arm. The two percentage rows in the source workbook are both labeled “<2SD”. I compared the smaller row to the high fraction described by the figure. At 48 hours pooling individual measurements yields 80/230 (34.8%) masked vs 3/281 (1.1%) unmasked, compared with 32.4% and 1.1% in the workbook. The precise preprocessing difference is unresolved. Resetting thresholds within each experimental block and then giving blocks equal weight gives 41.3% vs 4.8%. This comparison is descriptive and sensitive to how initial activity is defined. The distribution-distance result avoids a high-activity cutoff.

[INFERRED BOUND] Annexin V may affect the same lipid probed by the fluorescent stain. PS puncta per area can change with recognition, labeling or turnover. They do not measure survival of an initially tagged population. See the [image alignment, time-course analysis and displacement controls](imaging/README.md). The live-field figure maps raw PS intensities and plots decoded display levels at the authors’ five locations, with no conversion to spike or release rates.

## Receptor intervention under amyloid challenge

[OBSERVED NEURON/PRECLINICAL] The [Wu et al. PDF](https://www.thno.org/v16p1238.pdf#page=7) embeds [Fig. 4](data/wu_fig4.jpg) at 2,151 × 3,627 pixels. No electrical or structural source spreadsheet was verified. The legend reports seven mice per arm for C and E and 10–12 cells per group from six mice for I and J. The latter panels show six distinguishable dots per arm. I treat them as plotted observations and avoid guessing whether or how cells were averaged within mice.

[INFERRED BOUND] The script reads panels C, E, I and J by identifying dark connected components, separating one touching pair in C and assigning points to the nearest bar center. Pixel coordinates and axis endpoints are fixed in the code and checked against the figure. The tests vary the intensity cutoff from 87 to 122. The output reports one-pixel vertical sensitivity with fixed axes, and changes after omitting one point. Neither is a confidence interval. Contrasts include the knockout-minus-wild-type difference within each challenge and the difference of these differences. No identity joins between panels are assumed. The knockout does not isolate a microglial PS-specific pathway.

## Reproduction

Run from this directory within the earlier verification project. Python 3.12.14 and the versions in [requirements.txt](requirements.txt) were used. The offline run re-reads included workbooks, image arrays and source extracts, regenerates the outputs and runs 25 tests. It also reads the earlier [Gobbo data](../data/manifest.csv), [calcium extraction](../microglia/observations.csv) and [workbook hashes](../microglia/manifest.csv).

```sh
./run.sh
```

The optional online recheck uses PyMuPDF and compares sources with the local files, including the original embedded Wu figure and the [Shi cell extraction](injury/observations.csv). For the larger microscopy archives, use the separate [image extraction procedure](imaging/README.md).

```sh
python check_downloads.py
```

The selected workbooks and image data from Rueda-Carrasco et al. (2023), Gobbo and Spires-Jones (2026) and Wu et al. (2026) are credited above under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Figures and derived numeric analyses were generated here. Source-specific notices and full details are in the [development](development/README.md), [imaging](imaging/README.md) and [injury](injury/README.md) reports.

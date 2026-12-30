# Does a microglial visit predict removal?

[INFERRED BOUND] **A visit can precede a spine’s disappearance, but it can also accompany growth and activity.** The strongest data here separate these phenomena across different preparations. None follows the same amyloid-exposed spine from silencing through complement deposition and ingestion to permanent loss. These estimates do not calibrate a human pruning rate.

## What was still there a day or two later?

[OBSERVED NEURON/PRECLINICAL] [Liu et al., Fig. 5D–E, PMID 34136592](https://pmc.ncbi.nlm.nih.gov/articles/PMC8182072/#fig5) followed mouse prefrontal spines for 24 hours. Apparent contact required overlapping fluorescence in at least two optical sections. The [published graph](sources/gr5.jpg) gives five mice per set of elimination percentages. The paired test is described in the text, but the plot omits animal identifiers. The [supplement](https://pmc-oa-opendata.s3.amazonaws.com/PMC8182072.1/mmc1.docx) has three additional figures and no spine table.

[INFERRED BOUND] Reading all ten dot centers gives approximately **32.3% eliminated after apparent contact vs 4.7% without**, a difference of **27.6 percentage points**. Contacted exceeds uncontacted for every mouse across all 120 possible pairings, including a one-pixel error in opposite directions. The mean gap is invariant to pairing. The ±0.52 point sensitivity covers point placement at fixed tick marks only. The actual covariance, spine counts and mouse identifiers cannot be recovered. The analysis uses no inferred pairing or reconstructed p-value. [Pixel coordinates](data/liu_5e.csv) · [Pairing check](results/liu_day1.csv)

[OBSERVED NEURON/PRECLINICAL] [Tremblay et al., Fig. 3G–H, PMID 21072242](https://pmc.ncbi.nlm.nih.gov/articles/PMC2970556/#pbio-1000527-g003) reported 48-hour elimination of 24 ± 6% among 30 contacted and 7 ± 3% among 56 uncontacted spines in four mice. Only small contacted spines disappeared (8/18 vs 0/12 large). The 24% summary differs from the pooled 8/30. The [example field](sources/pbio.1000527.g003.jpg) marks five individual spines at both visits. Their [arrow colors and locations](data/tremblay_3g.csv) show one disappearance among three contacted spines and none among two others. [Panel reconstruction](results/tremblay_examples.csv)

[INFERRED BOUND] These five selected examples cannot stand in for all 86 spines. Baseline size, vulnerability and missed visits could all affect the association. An absent protrusion provides no direct evidence of its contents entering microglia.

[OBSERVED NEURON/PRECLINICAL] [Nebeling et al., Fig. 4k–l, PMID 36749020](https://pmc.ncbi.nlm.nih.gov/articles/PMC9946443/#fig4) measured contact frequency over 45 minutes before a 48-hour fate check in mouse hippocampus. In awake mice, contact rates were 11.45 per hour for sites of subsequent loss, 10.55 for sites of gain and 7.33 for stable spines. Gain refers to the shaft where a new spine appeared.

[INFERRED BOUND] The linked [Dryad deposit](https://doi.org/10.5061/dryad.63xsj3v68) lists image stacks and documentation in its [37-file inventory](https://datadryad.org/api/v2/versions/433538/files?per_page=100). I found no population table linking individual contacts with later fate. The example stack download returned an access error. I used the paper for context only.

## Was a microglial process present at the moment of disappearance?

[OBSERVED NEURON/PRECLINICAL] [Weinhard et al., Fig. 6a–c, PMID 29581545](https://pmc.ncbi.nlm.nih.gov/articles/PMC5964317/#Fig6) plotted all 31 selected spines contacted at least once in four developing mouse hippocampal slice cultures. These are ex vivo timelines. The text reports three disappearing established spines and four transient spines. The authors report similar disappearance percentages for established spines in the contacted group and nearby uncontacted comparison (10% vs 11%).

[INFERRED BOUND] Reading the [published timelines, PDF p. 8](sources/PMC5964317.1.pdf#page=8) yields 174 red segments and seven disappearance marks. **Zero marks overlap contact.** The interval from the end of the last red segment to the disappearance mark was roughly 3–130 minutes, median 30. One of seven was within five minutes, two within 15 and six within 60. The other 24 rows terminate at 120 or 180 minutes without a disappearance mark. These are censored observations. This distribution conditions on observed disappearance and prior contact. It measures neither time from silencing nor a causal latency. [Segments](data/contacts.csv) · [Spines](data/spines.csv) · [Row calculations](results/timing.csv)

[INFERRED BOUND] I read the embedded bitmap’s red segments by row and assigned vector marks to the nearest row center. The black ticks fall on rows 4, 7, 10, 17, 19, 20 and 25. Gray appearance arrows fall on 10, 19, 20 and 27. Only three rows visibly carry both marks despite four reported transient spines. I kept all seven ticks without assigning subtypes. Omitting row 25, which has the longest gap, gives a 27-minute median. A ±1.5 minute perturbation of gaps shifts the count within 30 minutes from four to three or four. These sensitivity checks illustrate uncertainty in reading the plot. A red segment is a graphical unit, and adjacent segments can represent repeated visits. [Window and annotation sensitivity](results/timing_sensitivity.csv)

[OBSERVED NEURON/PRECLINICAL] In the same study, [Fig. 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC5964317/#Fig2) shows electron microscopy resolving three of five apparent light-microscopy encapsulations as appositions. [Fig. 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC5964317/#Fig4) reports 11 partial presynaptic uptake events in eight cells, often within three minutes. Even in the two events involving most of a bouton, presynaptic material remained.

[INFERRED BOUND] Uptake of fragments, cleanup of debris, contact-triggered delayed retraction and autonomous failure are different possibilities. Whole-synapse loss would require following both terminals and function. Establishing causal order would also require documenting the spine’s condition before uptake and comparing selective interruption of the process.

## Does disrupting microglia preferentially reduce loss?

[OBSERVED NEURON/PRECLINICAL] [Cangalaya et al., Figs. 2–3, PMID 32808923](https://pmc.ncbi.nlm.nih.gov/articles/PMC7470825/#fig2) imaged adult male mouse retrosplenial cortex after focal laser damage. The first three sheets of the [Fig. 2 workbook](sources/elife-58435-fig2-data1.xlsx) give 119 mouse-by-injury-by-fate means. A contact required over 20% area in contact in at least one optical slice at a sampled time. Transient includes disappearing or reappearing structures. The direct spine injury caption lists 16 mice for stable spines, while the workbook supplies 14. [Normalized rows](data/injury_contacts.csv)

[INFERRED BOUND] Among 14 mice matched by ID after direct spine damage, the mean contacted percentages were 20.9% of stable spines, 99.0% of transient spines and 100% of new spines. The latter two groups were also 6.35 and 5.61 µm nearer the lesion on average. The contrast is contact given fate over the same two hours. Reversing the conditioning would require linked counts. The workbook assigns 120 minutes to every stable group in the duration sheet, so those entries cannot recover individual exposure distributions. [Within-mouse comparisons](results/fate_pairs.csv)

[OBSERVED NEURON/PRECLINICAL] The [Fig. 3 workbook](sources/elife-58435-fig3-data3.xlsx), second and third sheets, supplies 72 records from 12 mice randomized equally to PLX3397 or control. Each mouse contributed three damage conditions before and after four weeks. Endpoints summarize each two-hour recording across 13 sampled times. Loss includes lengths under 0.4 µm or positional shifts of at least 0.5 µm. [Mouse records](data/depletion.csv)

[INFERRED BOUND] The table gives the mean post-minus-pre change in the depletion arm minus the corresponding control change in percentage points. The parentheses give two-sided exact randomization p-values. Each of the 924 balanced assignments permutes whole mice, preserving within-mouse changes. The test assumes a sharp null of zero assignment effect. All 12 comparisons, Holm adjustments, arm means and leave-one-mouse-out ranges appear in [the full results](results/depletion_effects.csv).

| Laser location | Loss | Gain | Loss minus gain | Workbook turnover |
|---|---:|---:|---:|---:|
| On spine | −6.56 (.0065) | −5.08 (.0022) | −1.47 (.292) | −11.64 (.0022) |
| Near spine | −0.32 (.771) | −4.24 (.0065) | +3.92 (.0043) | −4.55 (.037) |
| Near bouton | −2.36 (.307) | +0.37 (.894) | −2.74 (.429) | −1.99 (.595) |

[INFERRED BOUND] Direct damage shows reductions in both disappearance and formation. Holm-adjusted p-values are .058 for loss, .026 for gain and 1.0 for their difference. Near a spine, the loss-minus-gain contrast points the other way (adjusted p = .043). This balance of percentages is an exploratory summary with changing denominators. It cannot measure cumulative net survival. I retained turnover as reported in the workbook, where it equals gain plus loss to rounding despite the paper’s separate denominator formula. The intervention changes microglial abundance broadly. It cannot isolate ingestion of a previously silent spine.

## Does contact identify a silent spine?

[OBSERVED NEURON/PRECLINICAL] [Hristovska et al., Figs. 2 and 7, PMID 36271013](https://pmc.ncbi.nlm.nih.gov/articles/PMC9586953/#Fig2) measured calcium transients and microglial proximity in mouse somatosensory cortex. The [source archive](sources/41467_2022_34035_MOESM4_ESM.zip) has 68 paired observations from five mice in sheets 2b and 7b, and 58 with wake/sleep subdivision in 7c. No animal key is supplied in these sheets. The analysis keeps the sheets separate.

[INFERRED BOUND] Across 68 spines, duration correlated positively with calcium frequency (Pearson .303, Spearman .304, leave-one-spine-out Pearson .271–.349). Calcium frequency was higher during contact in 40/68 spines, averaging 0.01046 Hz during vs 0.00875 Hz outside contact. The mean paired difference was +0.00094 Hz while awake and +0.00347 Hz during sleep in the 58-spine subset. Animal clustering precludes independent-spine inference here. These data lack subsequent structural fate. [Duration results](results/duration_association.csv) · [Paired results](results/activity_pairs.csv)

[IN-SILICO SIMULATION] The authors’ [shuffled pairing](data/calcium_scrambled.csv) in sheet 2c preserves both marginal distributions and gives Pearson −.099. One rearrangement illustrates the importance of linkage. It supplies no null distribution.

## Reproduction

Run in this directory with Python 3.10+ and NumPy. The optional first step regenerates the data from six included source files using openpyxl and PyMuPDF. The analysis and tests run offline from the CSVs.

```bash
python -B extract_contact.py
python -B analyze_contact.py
python -B -m pytest -q -p no:cacheprovider
```

[INFERRED BOUND] [Extraction code](extract_contact.py) pins SHA-256 digests and PMC object versions. Existing files are verified locally. Only missing originals trigger a download. The 733 × 524 Liu graph uses y = 466 and 272 for 0% and 50%. The Weinhard native raster is 1898 × 720, with x = 5 and 1897 for 0 and 180 minutes. Decimal places preserve the transformation for audit. Imaging intervals limit the underlying temporal resolution. The Cangalaya misspelling “trasient” is normalized. [Analysis](analyze_contact.py) · [Tests](test_contact.py)

The [six original files](sources/) are attributed above to the respective articles under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The normalized tables, figure readings and calculations are separate derivatives.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../../README.md#study-index)

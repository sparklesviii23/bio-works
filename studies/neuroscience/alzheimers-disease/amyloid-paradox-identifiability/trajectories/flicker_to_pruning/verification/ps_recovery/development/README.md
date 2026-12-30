# Does a spared spine regain function?

[INFERRED BOUND] **We can verify better electrical activity after preventive masking in one mouse culture system. We cannot identify a single previously silent, PS-positive spine that resumed transmitting.** The raw records separate spine counts from whole-cell recordings. A second study tracked spine retention in one brain region and recorded electrical activity in another. Both studies concern developing connections without an amyloid challenge.

[Raw comparisons](comparisons.csv) · [Groups and workbook cells](groups.csv) · [Clustering sensitivity](clustering.csv) · [Separate graph estimates](figure_readings.csv) · [Analysis](ps_development.py) · [Tests](test_development.py)

## Per-cell electrical frequencies and spine measurements

[OBSERVED NEURON/PRECLINICAL] [Scott-Hewitt et al., EMBO J 2020, PMID 32657463, Fig. 2 and Methods](https://pmc.ncbi.nlm.nih.gov/articles/PMC7429741/#embj2020105380-fig-0002) exposed embryonic mouse hippocampal neurons to Annexin V for 15 minutes to mask exposed phosphatidylserine (PS). They washed the neurons and added wild-type (WT) or Trem2-null microglia for 24 hours. [Fig. EV1D](https://pmc.ncbi.nlm.nih.gov/articles/PMC7429741/#embj2020105380-fig-0001ev) compares untreated and masked neurons without added microglia.

[OBSERVED NEURON/PRECLINICAL] The table gives arithmetic means of source entries. Each pair of counts follows the order unmasked, masked. A miniature excitatory postsynaptic current (mEPSC) is a spontaneous electrical event recorded across the cell. The electrical source entries are per-cell event frequencies. The spine entries in Fig. 2A are dendrite measurements.

| Microglia and panel | Outcome | Unmasked | Masked | Difference | Entries |
|---|---|---:|---:|---:|---:|
| WT, 2A | Total spines/µm | 0.4523 | 0.5848 | +0.1325 | 35, 44 |
| WT, 2A | Mushroom spines/µm | 0.2789 | 0.4371 | +0.1582 | 35, 44 |
| WT, 2B | mEPSC Hz | 1.576 | 2.860 | **+1.284** | 18, 15 |
| Trem2-null, 2C | Total spines/µm | 0.6957 | 0.6274 | −0.0683 | 40, 17 |
| Trem2-null, 2C | Mushroom spines/µm | 0.5018 | 0.4710 | −0.0308 | 17, 17 |
| Trem2-null, 2D | mEPSC Hz | 2.042 | 2.049 | +0.007 | 12, 15 |
| None, EV1D | Total spines/µm | 0.5814 | 0.4951 | −0.0863 | 29, 18 |
| None, EV1D | mEPSC Hz | 1.560 | 1.827 | +0.267 | 19, 29 |

[INFERRED BOUND] The WT electrical contrast exceeds the Trem2-null contrast by 1.277 Hz and the neuron-only contrast by 1.018 Hz. These descriptive differences across panels do not establish an interaction. The largest contrast occurs in the WT coculture. Pre-masking may preserve existing inputs, change release at other contacts or influence new connections. The experiment has no measurement of impairment before intervention. We cannot assign the extra events to any spared spine.

### Three checks that affect interpretation

[OBSERVED NEURON/PRECLINICAL] **The neuron-only reference has conflicting labels.** The Fig. 2A bar and legend describe neurons plus Annexin V. The workbook header in A3 reads “NT ANXV”. Every entry in Fig2!A4:A50 equals, in order, EV1!X4:X21 (18 labeled Annexin V) followed by EV1!W4:W32 (29 labeled NT). That 47-entry sequence repeats in Fig2!O4:O50. The mushroom reference columns E and S match at 46 of 47 positions. [Original Fig. 2 workbook](sources/EMBJ-39-e105380-s003.xlsx) · [Original EV1 archive](sources/EMBJ-39-e105380-s009.zip)

[INFERRED BOUND] The workbooks cannot settle which experimental label applies to those records. The main WT contrasts use B versus C, F versus G and J versus K. No potentially mixed reference enters them. We give no rescue percentage relative to an assumed normal baseline and do not pool repeated records as independent controls.

[OBSERVED NEURON/PRECLINICAL] **Counts differ by endpoint.** The Fig. 2C caption gives 64, 40 and 17 dendrites in the reference, unmasked and masked conditions. Columns O, P and Q contain those counts. The mushroom columns S, T and U contain 47, 17 and 17 entries. The analysis retains these available measurements and leaves missing entries unfilled. EV1D labels its observations single-cell measurements. Source entries shared with Fig. 2A prevent secure reconstruction of the independent cell count in this control.

[OBSERVED NEURON/PRECLINICAL] **The nesting is missing.** The Fig. 2A legend reports 19 and 18 cells contributing 35 and 44 dendrites to the WT comparison. Fig. 2 reports at least three experiments per condition. The workbooks lack identifiers linking dendrites to cells, cells to experiments or electrical recordings to tagged contacts.

[INFERRED BOUND] With dendrite counts per cell differing by at most one within each arm, every allocation to the reported cells gives a positive equally cell-weighted WT contrast. The range is +0.064 to +0.188 total spines/µm. Allowing any positive counts broadens it to −0.176 to +0.451. If the recordings came from exactly three experiments per arm, allowing any positive counts gives −0.005 to +2.617 Hz after equal weighting of experiments. These are allocation bounds for specified assumptions. They describe sensitivity to missing identifiers and cannot quantify sampling uncertainty. We do not calculate new significance tests treating rows as independent cultures.

[INFERRED BOUND] To reproduce the extrema, give each of k groups weight 1/k and divide its share equally among its entries. For fixed sizes, pair the largest weights with the largest values to maximize the mean, then reverse to minimize. For n entries in arbitrary nonempty groups, k−1 singletons and one group of size n−k+1 give both extremes. No entry can have weight above 1/k or below 1/[k(n−k+1)]. This partition saturates the upper limit for the first k−1 weights and the lower limit for the rest. Consequently every leading sum of its descending weights is maximal. The [tests](test_development.py) also enumerate all small assignments.

## A separate test of structural retention in vivo

[OBSERVED NEURON/PRECLINICAL] [Kurematsu et al., J Exp Med 2022, PMID 35297954, Figs. 2, 6 and 8](https://pmc.ncbi.nlm.nih.gov/articles/PMC9195048/) used a PS-binding MFG-E8 variant (D89E) expressed by adult-born mouse neurons. Their EPT control lacks the PS-binding domain. The investigators reported no randomization and blinded quantification for the spine dynamics and uptake measurements. The [public figures](https://pmc-oa-opendata.s3.amazonaws.com/PMC9195048.1/PMC9195048.1.pdf) support a separate graph analysis. We did not locate the underlying mouse or event tables in the PMC attachments.

[OBSERVED NEURON/PRECLINICAL] At days 28 and 30 after induction, the authors imaged the same olfactory bulb dendrites in four mice per group. Fig. 6D and G plot lost and added spines divided by the union of stable, lost and added spines. Estimated lost fractions were 14.3% versus 10.4% in granule cells and 16.2% versus 11.7% in periglomerular cells, EPT followed by D89E.

[INFERRED BOUND] To estimate retention among initially present spines, divide the lost fraction by one minus the added fraction, then subtract from one. Applying this to the two plotted mean fractions gives **83.8% versus 87.7%** for granule cells and **81.4% versus 85.9%** for periglomerular cells. These ratios of means approximate retention for all visible spines. They give neither the mean of mouse-specific retention rates nor the survival probability of PS-positive contacts.

[OBSERVED NEURON/PRECLINICAL] In the **dentate gyrus**, the direction for mature spines and electrical activity differed from the increase in total protrusions. All values below are approximate graph readings. Days refer to time after induction.

| Fig. 8 panel | Outcome | EPT | D89E | EPT, D89E sample |
|---|---|---:|---:|---|
| D3, day 28 | PSD95 and tdTomato signals inside microglial lysosomes per mm of process, axis scale | 9.1 | 1.9 | 4, 3 mice |
| H, day 56 | Protrusions/µm | 0.413 | 0.551 | 3, 3 mice |
| H, day 56 | Mushroom spines/µm | 0.0278 | 0.0161 | 3, 3 mice |
| K inset, days 65–74 | Cumulative fraction of intervals up to approximately 0.5 s | 0.72 | 0.66 | 8 cells from 4 mice, 6 from 3 |

[OBSERVED NEURON/PRECLINICAL] Fig. 8D3 labels the vertical axis per mm while its caption describes percentages. We report the axis scale only. Fig. 8J–K and the accompanying Results describe fewer high-amplitude events and a shift toward longer intervals. The plotted distributions lack mouse-specific event histories.

[INFERRED BOUND] Sustained masking can coincide with more protrusions and fewer signs of mature electrical input at the group level. The olfactory survival results and dentate recordings cannot be joined into a recovery trajectory. Even the dentate measurements at successive ages lack matching contact identities. These data leave the proportion of previously impaired, PS-tagged contacts that recover under blockade unconstrained between zero and one.

## Reproduction and provenance

Run from this directory with Python 3.10+ and pytest. Analysis uses the standard library. The optional fetch checks SHA-256 digests, refreshes the unmodified workbook archives and verifies the PDF in memory. Graph points remain manual observations.

```sh
python3 -B ps_development.py
python3 -B -m pytest -q -p no:cacheprovider test_development.py
python3 -B ps_development.py --fetch
```

[OBSERVED NEURON/PRECLINICAL] [Scott-Hewitt et al.](https://doi.org/10.15252/embj.2020105380), © 2020 the authors, [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/). The [Fig. 2 XLSX](https://pmc-oa-opendata.s3.amazonaws.com/PMC7429741.1/EMBJ-39-e105380-s003.xlsx) and [expanded-view ZIP](https://pmc-oa-opendata.s3.amazonaws.com/PMC7429741.1/EMBJ-39-e105380-s009.zip) are included unchanged. The script reads numeric cells from sheets Fig2 and EV1. The source spreadsheet values are reduced measurements. No voltage traces or movies are reconstructed.

[OBSERVED NEURON/PRECLINICAL] [Kurematsu et al.](https://doi.org/10.1084/jem.20202304), © 2022 the authors, [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). The [transcribed graph points](sources/kurematsu_points.csv) and [graph estimates](figure_readings.csv) are supplied under the same license. Coordinates start at the upper-left pixel of each embedded JPEG on PDF pages 11 (1403 × 1403) and 13 (2031 × 2372). Bar tops exclude error bars. In Fig. 8K the inset spans approximately x = 1714–1976 for 0–2 s. We read white and gray marker centers around x = 1779. Values are linearly interpolated from the two listed axis ticks.

[INFERRED BOUND] The final graph column gives the maximum change in each contrast from moving each selected y-position up or down by three pixels with axes fixed. This is a digitization sensitivity check. It excludes sampling error and possible horizontal or bin ambiguity. Decimal places in the output support reproducible arithmetic only.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../../../README.md#study-index)

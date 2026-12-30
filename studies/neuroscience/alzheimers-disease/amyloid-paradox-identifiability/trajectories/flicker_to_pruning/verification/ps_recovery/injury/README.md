# Stroke injury and the fate of PS-exposing synapses

[INFERRED BOUND] **Individual synaptic rescue remains unresolved.** In two mouse stroke models, reduced engulfment after myeloid MERTK deletion coincided with more synaptic structures and better neurological outcomes. These data allow both replacement of damaged synapses and preservation of old ones. They give no lower bound above zero on the fraction of previously phosphatidylserine-exposing (PS+) synapses that survive and resume transmission.

## Independent analysis of mouse stroke data

[OBSERVED NEURON/PRECLINICAL] I extracted 1,385 numeric measurements from 18 sheets of the [source workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC8626497.1/41467_2021_27248_MOESM4_ESM.xlsx) for [Shi et al., Nature Communications (2021), Figs. 5, 7–9](https://pmc.ncbi.nlm.nih.gov/articles/PMC8626497/). The authors induced MERTK deletion **before** stroke in CX3CR1-expressing microglia/macrophages (C) or Aldh1l1-expressing astrocytes (A). WT denotes their floxed controls. MERTK participates in recognition of PS through bridging proteins. The study did not assay PS on these synapses or follow their electrical activity.

[OBSERVED NEURON/PRECLINICAL] The table gives day 14 results from [the recalculated means](means.csv). Percentage changes are relative to WT. Engulfment refers to puncta inside the specified cell population. Paired synaptic markers refer to SYP+/PSD95+ density. Mature spine counts are per 100 µm. Lower modified neurological severity score (mNSS) and longer rotarod time indicate better performance.

| Measure | Ischemia, C | Hemorrhage, C | Ischemia, A | Hemorrhage, A |
|---|---:|---:|---:|---:|
| Engulfed SYP | −71.4% | −56.1% | −77.5% | −11.1% |
| Engulfed Homer1 | −67.3% | −52.7% | −51.0% | −5.2% |
| Paired synaptic markers | +99.2% | +50.1% | +71.5% | +0.6% |
| Mature spines, WT → deletion | 14.84 → 37.33 | 30.27 → 41.64 | 14.84 → 30.14 | 30.27 → 34.83 |
| mNSS, WT → deletion | 5.84 → 4.83 | 5.45 → 4.45 | 5.84 → 4.45 | 5.45 → 5.31 |
| Rotarod seconds, WT → deletion | 137.95 → 193.46 | 114.00 → 165.93 | 137.95 → 193.18 | 114.00 → 135.00 |

[OBSERVED NEURON/PRECLINICAL] Figs. 5 and 7 report multiple slices from four mice per group. The workbook lacks a slice-to-mouse key. Tissue estimates are slice-weighted descriptive means. The independent animal sample size cannot be increased by treating slices as mice. The paired markers and morphological spine categories are separate measures with varying slice counts. Fig. 8 shows concurrent differences in overall injury. In the C group versus WT, mean ischemic atrophy was 5.55 versus 8.30 mm³ and the hemorrhagic ventricular ratio was 1.39 versus 2.04.

[INFERRED BOUND] These injury differences provide an alternative explanation for behavioral improvement. The deletion can influence initial protection, debris clearance, inflammation and formation of new synapses. There is no common identifier across tissue and behavior that would allow a within-mouse mediation analysis. Differences between cell populations and stroke types also argue against treating all engulfment as equivalent.

## Did performance improve after day 1?

[OBSERVED NEURON/PRECLINICAL] In the ischemic mNSS sheet (9b), WT and C retained the same 19 and 12 mouse columns across all visits. From day 1 to 14 their means improved from 7.16 to 5.84 and from 7.08 to 4.83, respectively. The extra improvement in C was **0.934 points**. Starting on day 3 gave 0.680 extra points.

[INFERRED BOUND] The [within-sheet comparison](longitudinal.csv) gives a 95% mouse bootstrap interval of 0.316 to 1.592 points for the extra improvement from day 1. It assumes stable mouse identities within each labeled column. The difference in mean gains is invariant to pairing for the same cohort. Counts of responders are sensitive to pairing. Using a descriptive two-point threshold, 10/12 C and 7/19 WT mice improved under the column alignment. Over all possible pairings of early and late scores within each group, 8–12 C and 5–15 WT mice could qualify. The corresponding rate difference spans −12.3 to +73.7 percentage points. The code maximizes the number of qualifying pairs and then the number failing the threshold by matching sorted scores, with exhaustive checks on small examples.

[INFERRED BOUND] [Endpoint sensitivity analysis](recovery.csv) uses positive numbers for better performance in C. The bootstrap column resamples available mice independently by arm. The last column assumes the day 0 count defines a fixed cohort and allows every unobserved endpoint to take any value on its scale. The mNSS range is 0–14. The rotarod range assumes a 300-second ceiling from the five-minute protocol and the observed maximum. Reasons for absent measurements are unknown. These ranges assess sensitivity to missing observations and do not include sampling error.

| Day 14 outcome | WT, C counts | Advantage | 95% bootstrap interval | Range allowing missing outcomes |
|---|---:|---:|---:|---:|
| Ischemic mNSS, points | 19, 12 | 1.01 | 0.46 to 1.60 | 1.01 to 1.01 |
| Ischemic rotarod, seconds | 19, 13 | 55.51 | 22.22 to 90.68 | 9.99 to 80.58 |
| Hemorrhagic mNSS, points | 11, 11 | 1.00 | 0.36 to 1.73 | −0.63 to 2.69 |
| Hemorrhagic rotarod, seconds | 11, 14 | 51.93 | 25.32 to 80.52 | 2.57 to 86.23 |

[INFERRED BOUND] The bootstrap uses 20,000 draws and percentile limits, seed 17 for endpoints and 19 for gain. These exploratory intervals assume independent mice and have no multiplicity correction. Neither the number of responding mice nor the size of their behavioral gains estimates the fraction of synapses rescued.

## Evidence specific to exposed PS

[OBSERVED NEURON/PRECLINICAL] [Neher et al., PNAS (2013), Tables 1–2](https://pmc.ncbi.nlm.nih.gov/articles/PMC3808587/) report neuronal populations under glutamate stress. With milder stress, annexin V positivity rose from 7% to 53% at half an hour and returned to 6% by 24 hours without detectable neuronal loss. With stronger stress, 77% and 73% were positive at those times. Adding activated microglia early produced 36% neuronal loss over six hours with wild-type MerTK and 5% with mutant MerTK. In the separate MFG-E8 comparison these values were 49% and 32%. Waiting 24 hours to add activated wild-type microglia yielded 8% loss. These are published group summaries of whole neurons. They support reversible PS exposure in one stress regime. They do not measure transmission at identified contacts.

[OBSERVED NEURON/PRECLINICAL] A counterexample is [Chang et al., JCI (2018)](https://doi.org/10.1172/JCI95612). Joint AXL and MERTK deficiency impaired clearance of PS-exposing red cells and worsened neurological recovery after experimental hemorrhage. The cell targeted for clearance matters.

## Reproduction and source audit

[OBSERVED NEURON/PRECLINICAL] [observations.csv](observations.csv) contains the original numeric values with worksheet, cell, group, units and visit. The data are selected and reshaped from Xiaojing Shi et al., [Stroke subtype-dependent synapse elimination by reactive gliosis in mice](https://doi.org/10.1038/s41467-021-27248-x), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The [author correction](https://doi.org/10.1038/s41467-022-28885-6) addresses image and blot labels in other panels. All affected panels are excluded. In sheets 5k and 5v the generic title in A1 is inconsistent with the explicit three arm labels. Extraction follows row 3 and the published figure. No missing cell was replaced by zero.

| Source sheets, ischemia / hemorrhage | Values |
|---|---|
| 5b,d / 5m,o | SYP and Homer1 in myeloid cells or astrocytes, D–E and H–I |
| 5k / 5v | SYP+/PSD95+ relative density, H–J |
| 7e,f,g / 7j,k,l | Total, mature and filopodial spines, E–G |
| 8d / 8h | Atrophy and ventricular ratio, B–D |
| 9b,d / 9i,k | mNSS and rotarod, all available observations on days 0, 1, 3, 7 and 14 |

Run from this directory. The default analysis works offline with Python and NumPy. Tests also use pytest.

```sh
python injury.py
python -m pytest -q -p no:cacheprovider test_injury.py
```

To audit extraction independently, download the source workbook. [injury.py](injury.py) checks its SHA-256 digest before reading any cells.

```sh
mkdir -p .work
curl -fsSL 'https://pmc-oa-opendata.s3.amazonaws.com/PMC8626497.1/41467_2021_27248_MOESM4_ESM.xlsx' -o .work/shi.xlsx
python injury.py --extract .work/shi.xlsx
```

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../../../README.md#study-index)

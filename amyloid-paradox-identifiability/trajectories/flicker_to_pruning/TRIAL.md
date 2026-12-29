# What CLARITY AD measured

[OBSERVED HUMAN TRIAL] [Van Dyck et al., PMID 36449413](https://pubmed.ncbi.nlm.nih.gov/36449413/) randomized 1,795 people with mild cognitive impairment or mild dementia due to Alzheimer’s disease. [FDA Table 3, PDF p. 139](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=139) identifies 875 placebo and 859 lecanemab participants in the full analysis set plus (FAS+). The [trial data](data/trial.csv) use that population for the clinical outcomes and the corresponding biomarker analysis sets for fluid measures. The smaller FDA FAS columns represent a different analysis. The tables report adjusted changes from baseline, with varying participant counts by endpoint and visit.

[OBSERVED HUMAN TRIAL] **The first scheduled follow-up spinal fluid sample was at week 53.** The [FDA schedule, Table 2, PDF p. 131](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=131) lists optional cerebrospinal fluid (CSF) at baseline, weeks 53 and 77, and early termination. The clinical visits were weeks 13, 27, 39, 53, 65 and 79. Blood sampling included weeks 27, 53, 77 and 79. The published 18-month biomarker comparisons below are from week 77. Nominal month labels therefore pair some outcomes recorded two weeks apart.

## Adjusted differences in change from baseline

[OBSERVED HUMAN TRIAL] The table shows placebo minus lecanemab. Positive values mean less increase or a larger decrease with lecanemab. A tilde marks an approximate reading from a graph. A dash denotes no verified contrast in these sources. Each row has its own measurement scale.

| Outcome | Month 3 | 6 | 9 | 12 | 15 | 18 |
|---|---:|---:|---:|---:|---:|---:|
| CDR-SB, points | 0.067 | 0.172 | 0.228 | 0.366 | 0.390 | 0.451 |
| ADAS-Cog14, points | ~0.38 | ~0.66 | ~1.11 | ~1.36 | ~1.63 | 1.442 |
| CSF neurogranin, pg/mL | — | — | — | 63.266 | — | 89.660 |
| CSF p-tau181, pg/mL | — | — | — | 22.135 | — | 28.464 |
| CSF SNAP-25 | — | — | — | — | — | — |
| CSF GFAP | — | — | — | — | — | — |
| Plasma p-tau181, pg/mL | — | 0.448 | — | 0.744 | — | 0.776 |
| Plasma GFAP, pg/mL | — | ~56 | — | ~71 | — | 84.0 |

[OBSERVED HUMAN TRIAL] At week 27, CDR-SB worsened by 0.626 on placebo and 0.454 on lecanemab. The difference was 0.172 (95% CI 0.049–0.294). At week 79 it was 0.451 (0.233–0.669). The ADAS-Cog14 difference reached its largest plotted value at week 65. Its week 79 interval was 0.613–2.270. [FDA Table 6, pp. 144–145](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=144) · [Table 8, p. 149](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=149) · [Figure 4 left, p. 150](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=150)

[OBSERVED HUMAN TRIAL] CSF neurogranin started at 519.060 and 500.094 pg/mL in placebo and treated groups. At month 12, adjusted changes were +1.744 and −61.522 (127 and 130 observations), with a difference of 63.266 (37.118–89.414). At month 18 they were +18.293 and −71.367 (97 and 104 observations), with a difference of 89.660 (51.061–128.258). The corresponding p-tau181 measures are separate by specimen in the CSV. [PMDA Table 55, PDF p. 75](https://www.pmda.go.jp/files/000267068.pdf#page=75) · [Table 56, p. 76](https://www.pmda.go.jp/files/000267068.pdf#page=76) · [FDA Tables 14–15, p. 158](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=158)

[OBSERVED HUMAN TRIAL] The verified GFAP time series is in plasma. The intermediate values come from [Irizarry, 2023 plenary, slide 12](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/AAIC-2023/AAIC-2023-Plenary-Irizarry-biomarker-14July2023-FINAL-v3.pdf?hash=63ce87af-4e61-4c66-bf27-a5aba458147b#page=12), and the last contrast comes from FDA Table 14. The two sources give the same baseline means and final visit counts but different baseline counts. [FDA clinical pharmacology §§3.1.2.6–7, pp. 424–425](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=424) flags insufficient stability evidence for the full storage duration for plasma GFAP and CSF neurogranin.

[INFERRED BOUND] The cited panels and targeted searches for CLARITY AD or Study 301 with SNAP-25, SNAP25, CSF GFAP and synaptic markers did not yield serial treatment contrasts for CSF SNAP-25 or CSF GFAP. Unavailable cells remain missing. There is no basis in these data to assign an early CSF neurogranin change, synchrony with cognition or a conversion from pg/mL to permanently lost contacts. Marginal estimates from overlapping samples cannot establish within-person mediation or a statistically verified change in slope.

## How early is early?

[OBSERVED HUMAN TRIAL] The [clinical stage comparison](data/stage_trial.csv) uses [PMDA Table 51, PDF p. 71](https://www.pmda.go.jp/files/000267068.pdf#page=71). In mild cognitive impairment due to Alzheimer’s disease, placebo and lecanemab CDR-SB changes at month 18 were 1.270 and 0.916. In mild dementia they were 2.280 and 1.659. [FDA Figure 3, PDF p. 148](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf#page=148) gives relative reductions of 28% and 27%.

[INFERRED BOUND] The absolute difference was larger in mild dementia (0.621 versus 0.354) while relative reductions were close. These descriptive comparisons do not establish an interaction. Clinical subgroups do not assign autopsy Braak stages. Neither preclinical benefit nor a late-stage cutoff can be estimated from this comparison.

## Extraction and numerical audit

[OBSERVED HUMAN TRIAL] In the CSV, `placebo` and `treated` are arm-level adjusted changes. The `se_` columns report arm standard errors, and `n_` columns give follow-up counts. For table rows, `gap` is the published contrast with the sign reversed, and `lo` and `hi` are the reversed and reordered 95% confidence limits. Rounding can move the difference of displayed means by 0.001 from the published gap. For figure rows, the gap uses the displayed rounded digitizations. The graphs supply arm standard errors only. Blank fields contain no imputed numbers. The stage CSV carries the same conventions for month 18 CDR-SB in points.

[INFERRED BOUND] A working contrast error from the square root of the sum of the two squared arm errors assumes zero covariance of the adjusted means. For the final ADAS-Cog14 visit that would give 0.441 points, compared with about 0.423 from the interval width divided by 3.92. Any such approximation for earlier visits is a modeling choice.

[OBSERVED HUMAN TRIAL] The digitization used the native raster panels in the source PDFs. The FDA Figure 4 left panel has 392 × 392 pixels, with zero at row 320 and six points at row 38. The plasma GFAP panel has 1,115 × 511 pixels, with zero at row 195 and +40 at row 61. Rows count down from zero. The following cap centers were read from the plotted error bars, using fractional rows for strokes that span two or more pixels. To inspect these panels locally, run `pdfimages -f 150 -l 150 -png fda.pdf adas` and `pdfimages -f 12 -l 12 -png gfap.pdf gfap` on the two linked PDFs in a scratch directory inside this project. The relevant images are `adas-000.png` and `gfap-001.png`.

```python
# [INFERRED BOUND] Last pair in each arm checks the digitization against a table.
def read_bars(zero, pixels_per_unit, pairs):
    for top, bottom in pairs:
        mean = (zero - (top + bottom) / 2) / pixels_per_unit
        se = (bottom - top) / (2 * pixels_per_unit)
        print(f"{mean:.3f} ± {se:.3f}")

read_bars(320, 47, [(268,286), (258,277), (187.5,208), (156.3,180),
                    (130.75,156), (42.7,72)])
read_bars(320, 47, [(286.2,304.4), (288.65,307.75), (239.7,260.15),
                    (220.1,243.9), (206.7,232.8), (110.2,139.5)])
read_bars(195, 3.35, [(50.5,85), (36.5,69.5), (48.5,93.5)])
read_bars(195, 3.35, [(238.5,273), (276,310), (331.5,375)])
```

[INFERRED BOUND] One vertical pixel is 0.021 ADAS-Cog14 points or 0.30 pg/mL GFAP. A one-pixel reading shift in each arm in opposite directions changes the unrounded contrast by 0.043 points or 0.60 pg/mL. This quantifies resolution alone. As a check, the plotted final ADAS-Cog14 arm means read 5.59 and 4.15 versus 5.581 and 4.140 tabulated. The final GFAP readings are 37.0 and −47.2 versus 36.9 and −47.1 tabulated.

[OBSERVED HUMAN TRIAL] SHA-256 fingerprints of the PDFs used for extraction

| Source | SHA-256 |
|---|---|
| FDA, 761269Orig1s001 | `e74fb0d9c8a01c058b03d654cd8b9d6a4f2a5d07b8e21149a6e46d5c4609b747` |
| PMDA, 000267068 | `2b108f9184b122a72dea06a5eec6d2c93764f96b7c3d1ade12f4291a02c953f7` |
| Irizarry slides | `78cb3622bcf08fd94c8de4d9c46e1bf6d5584b0a31c99a28cc89cf9e4b6bc866` |

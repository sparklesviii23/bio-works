# Do quiet spines return or disappear?

[OBSERVED NEURON/PRECLINICAL] **Of 111 mouse spine sites whose response to the learned tone went from positive to nonpositive, 47 showed a positive response two days later, 46 remained nonpositive and 18 were absent.** These counts come from a new analysis of [Li et al., Science Advances, 2026](https://pmc.ncbi.nlm.nih.gov/articles/PMC13378561/) using the [deposited single-spine calcium data](https://doi.org/10.5281/zenodo.20301802). The experiment studied normal learning in frontal association cortex. It did not involve amyloid or measure complement.

[INFERRED BOUND] **A change in sign alone gives weak evidence of a change in function.** Keeping the number of positive returns fixed per dendrite across eligible sites and randomly reallocating outcomes produced 43–55 positive returns among the 111 sites in the middle 95% of draws. The observed 47 falls inside this range. A noisy trace crossing zero, regression toward the mean and responses shared along a dendrite could all contribute. This experiment cannot supply a human pruning hazard or establish that a site was silent to other inputs.

## Site histories

[OBSERVED NEURON/PRECLINICAL] The [study, Figs. 1–2 and 4–6](https://pubmed.ncbi.nlm.nih.gov/42467781/), measured a 4 kHz tone response before training (D0), within one hour after training (D1), and two days later (D3). A separate 12 kHz tone served as a control. The paired group pools the two cohorts that were trained identically through D3. Their later experiences differed. The D1 sample contains 454 sites on 37 dendritic segments with 11 animal identifiers. The unpaired comparison has 157 sites on 12 segments with three identifiers. The raw values are time samples of calcium ΔF/F with structural annotations.

[OBSERVED NEURON/PRECLINICAL] In the paired group, the following counts use only sites with positive baseline 4 kHz contrast. Contrast is the mean during the tone minus the mean immediately before it. Every D1 site in this subset contributes one D3 outcome. Reoccupation means a matching site was present on D5 following absence on D3.

| Baseline → D1 | D1 sites | D3 positive | D3 nonpositive | D3 absent | Of those absent, reoccupied D5 |
|---|---:|---:|---:|---:|---:|
| Positive → nonpositive | 111 | 47 | 46 | 18 (16.2%) | 5 |
| Positive → positive | 130 | 64 | 48 | 18 (13.8%) | 8 |

[INFERRED BOUND] The D3 absence difference was **+2.4 percentage points** (animal bootstrap 2.5th–97.5th percentiles −9.1 to +13.1). Requiring absence at both D3 and D5 gave +4.0 points (−5.9 to +11.8). Dropping one animal at a time moved the D3 estimate between −0.5 and +5.4. No visit establishes permanent loss. A spine can form near a location previously occupied by another spine.

[OBSERVED NEURON/PRECLINICAL] Across all 454 paired sites, 105 were absent at D3. Of those 105, 22 positions in the no-extinction cohort and seven in the extinction cohort were occupied again at D5. Prior visibility was strongly associated with disappearance. Of 78 sites first detected at D1, 46 disappeared by D3 (59.0%). Among 376 also present at baseline, 59 disappeared (15.7%).

## Sensitivity to the definition of weak activity

[INFERRED BOUND] Each row contrasts D3 absence risk in the weaker group minus that in the comparison group. Counts are tabulated from the traces. Intervals are exploratory animal bootstrap percentiles in percentage points. All rows except the last refer to paired training. These are related contrasts from the same recordings.

| Indicator | Weaker | Comparison | Difference, pp | Bootstrap interval |
|---|---:|---:|---:|---:|
| Change of sign from positive, 4 kHz | 18/111 | 18/130 | +2.4 | −9.1 to +13.1 |
| Same contrast, first ten tone samples | 17/114 | 19/126 | −0.2 | −9.2 to +8.9 |
| Change of sign from positive, 12 kHz | 17/110 | 13/113 | +4.0 | −5.1 to +14.9 |
| D1 nonpositive, regardless of baseline, 4 kHz | 47/199 | 58/255 | +0.9 | −8.0 to +7.7 |
| Lowest quarter of D1 tone-period ΔF/F, 4 kHz | 37/114 | 68/340 | +12.5 | +2.3 to +21.0 |
| Same low quarter, baseline-present subset | 23/90 | 36/286 | +13.0 | −1.0 to +22.2 |
| Same low quarter, baseline-absent subset | 14/24 | 32/54 | −0.9 | −19.1 to +14.1 |
| Lowest quarter of D1 tone-period ΔF/F, 12 kHz | 26/114 | 79/340 | −0.4 | −10.6 to +9.4 |
| Lowest quarter for both tones | 14/57 | 91/397 | +1.6 | −17.4 to +16.8 |
| Change of sign from positive, 4 kHz, unpaired | 5/19 | 3/28 | +15.6 | −8.9 to +50.0 |

[INFERRED BOUND] Low tone-period calcium and a *drop* in tone response answer different questions. Low absolute calcium during the 4 kHz tone was associated with more disappearances in the pooled sample. The estimate changed with tone, threshold and prior visibility. The unpaired sample had only three animal identifiers and is sensitive to linkage decisions. No multiplicity adjustment or claim of a causal effect is intended. Age of the spine, detection quality, size, stimulus selectivity and common dendritic activity remain plausible explanations.

## Reconstruction and checks

[OBSERVED NEURON/PRECLINICAL] [Cora Sau Wan Lai, Zenodo record 20301802, version 1](https://zenodo.org/records/20301802) supplies [raw_data.zip](raw_data.zip), retained unmodified under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The [download](https://zenodo.org/api/records/20301802/files/raw_data.zip/content) matches the deposited MD5 `7f128bf3cd16c7324165e42c73be7545`. The [analysis](activity.py) verifies SHA-256 on read. The version matters because the [later deposit](https://zenodo.org/records/20953155) contains code. The investigators deposited tabulated calcium traces. This analysis does not re-segment microscopy frames. The CSV derivatives and analyses here were created from the original archive.

[INFERRED BOUND] To reconstruct site identity, use workbook, ordinal dendritic block starting at each nonempty column A, and the identifier in column F (Var6). Blocks retain the same order within each workbook. The column labels alone do not define the tracking key. We checked the inferred key against independent row counts and marks. Column E can be reordered between sessions. The eight sheets represent Base, FC, TR1 and TR2 for 4 kHz followed by the same four visits for 12 kHz. Structural presence uses the 4 kHz sheets and is independently checked against the second tone. D5 uses presence only. D0 is a baseline label because the paper gives differing descriptions of the exact interval to training.

[OBSERVED NEURON/PRECLINICAL] The reconstruction matches both tone lists at all four visits and reproduces published totals of 623 baseline sites, 454 paired D1, 430 paired D3, 349 retained, 105 absent, 81 new and 22 plus 7 reoccupied sites. Of the 105 absent, 102 had an explicit “3e” string on the D1 sheet in column G. None of the 349 retained had this string. The 4 kHz paired sheets agree in mouse and region codes. One paired D5 control-tone block changes mouse code. Five unpaired D1 blocks change the X125 suffix from LE to RE. The [source checks](source_checks.csv) expose these changes.

[INFERRED BOUND] The main unpaired analysis uses ordinal linkage across the X125 change. Excluding that identifier leaves two animal codes and gives 4/10 versus 0/13 absent. Excluding sites whose 3e marks disagree with D3 presence leaves the primary 18/111 versus 18/130 unchanged. Matching published totals supports linkage, although the identity of every spine cannot be independently verified.

[INFERRED BOUND] The [observation table](observations.csv) contains one row per D1 site with workbook, source row numbers, pretone, tone and net signals. Use columns I–M for five pretone samples and N–X for eleven subsequent samples, following the 5 + 11 indexing in the authors’ [Overall_glme.m](https://zenodo.org/records/20953155) and the 16-sample traces. The alternative uses N–W given the stated 10-second tone. A blank signal means no matching site at that visit. The analysis uses a sign rule without classifying single-trial responses as statistically significant.

[INFERRED BOUND] In [contrasts.csv](contrasts.csv), `switch` requires baseline above the threshold and compares D1 at or below versus above it. `large_switch` sets baseline >0.1 and compares D1 ≤0 versus >0.1. `all` ignores baseline. `absolute` and `pretone` compare the lowest quartile with the remainder. `existing` and `new` keep the tone-period cutoff from all D1 sites and stratify on D0 detection. `joint` requires both tones in their respective lowest quartile. D3 return uses the corresponding net threshold, zero for all quartile analyses. The pooled risks weight each site equally. Intervals resample animal codes with replacement 10,000 times, holding the observed cutoffs fixed and keeping sites together. Replicates with an empty comparison arm are omitted and the valid count is reported.

[INFERRED BOUND] [The permutation check](permutation.csv) holds the baseline-positive sites, D1 labels and three D3 outcome counts fixed in each dendrite. In each of 10,000 random reallocations a multivariate hypergeometric draw counts outcomes among D1 nonpositive sites. It tests exchangeability within dendrites. It supplies neither a noise model for the imaging system nor a probability of true functional rescue.

## Offline reproduction

Run from this directory using Python 3.12 with NumPy and pytest from the [main requirements](../../requirements.txt).

```sh
python3 activity.py
python3 -m pytest -q -p no:cacheprovider test_activity.py
```

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../../README.md#study-index)

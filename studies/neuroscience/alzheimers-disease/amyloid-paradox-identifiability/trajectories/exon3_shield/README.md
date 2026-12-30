# Does exon 3 protect neurons from rapid amyloid toxicity?

**[INFERRED BOUND] Takeaway — The extra 29 amino acids are a plausible part of the explanation. The strongest challenge is that starting activity predicts these small samples about as well as a molecular shield.**

[OBSERVED HUMAN NEURON] In one human neuron study, the share of cells showing spontaneous calcium activity fell by 14.15 percentage points with 1N4R tau. With 2N4R, the exposed group's mean was 3.32 points higher. Those are separate culture groups. The rise is too uncertain to call protection. [Buchholz et al., Fig. 5B–C](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/)

[INFERRED BOUND] Imagine that amyloid brings several cultures toward the same activity level. The group starting higher will appear to lose more. The key experiment is to compare equally active neurons and measure **how much tau is at the synapse, what fraction changes chemically, and whether synaptic currents fail**. A persistent difference would make the molecular question much sharper.

[Methods and reproduction](METHODS.md) · [Evidence by molecular partner](EVIDENCE.md) · [Falsification experiment](EXPERIMENT.md) · [Simulator](model.py) · [All results](results/)

## 1. The human comparison

[OBSERVED HUMAN NEURON] The table uses [Buchholz et al., Fig. 3B and 5B, C, G](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=17). Control and exposed columns are percentages of active cells. The loss is their difference in percentage points (pp). Basal pSer262 is relative fluorescence versus wild type (WT). The axonal metric is an enrichment ratio. [Frozen inputs](data/cultures.csv)

| Tau | Control | Exposed | Loss (pp) | pSer262 | Axonal ratio |
|---|---:|---:|---:|---:|---:|
| 0N3R | 51.82 | 54.60 | −2.79 | 1.02× | 6.77 |
| 1N3R | 52.69 | 56.04 | −3.35 | 1.37× | 6.75 |
| 2N3R | 55.64 | 57.14 | −1.50 | 1.55× | 4.96 |
| 0N4R | 56.61 | 55.54 | +1.06 | 2.71× | 5.81 |
| **1N4R** | **63.71** | **49.56** | **+14.15** | **9.71×** | **3.30** |
| **2N4R** | **55.98** | **59.30** | **−3.32** | **6.88×** | **5.25** |
| WT | 60.43 | 51.75 | +8.67 | 1.00× | — |
| Tau knockout + GFP | 64.46 | 65.84 | −1.38 | — | — |

[OBSERVED HUMAN NEURON] These human stem-cell-derived neurons had mouse astrocyte support. The assay classified cells by spontaneous calcium oscillations after an hour of exposure and a staining step. It does not time the first synaptic failure. The paper also reports no corresponding 1N4R effect on individual calcium peak counts or heights in the accompanying analysis. The 63.71% and 55.98% values are control group active fractions, so inferring a firing rate from them would be misleading. [Study methods and Fig. 5D–F](https://pmc.ncbi.nlm.nih.gov/articles/PMC12089071/)

[INFERRED BOUND] The 4R difference in losses is **17.47 pp**, including a 7.73 pp control gap and a 9.74 pp exposed gap in the opposite direction. Its approximate independent-group 95% Welch interval is 3.70 to 31.24 pp. For 3R the difference is −1.85 pp (−12.66 to 8.97). The 4R-minus-3R interaction is 19.32 pp (2.84 to 35.80). This points toward a dependence on repeat context. A universal 2N advantage has weak support. [Contrasts](results/contrasts.csv)

[INFERRED BOUND] All 91 [digitized symbols](data/symbols.csv) were rechecked. Deleting one symbol in each of the four focal groups gave 320 positive gaps, 7.55–25.70 pp. The 2N4R control panel has five apparent symbols versus four experiments in the caption. The 1N3R exposed panel has three apparent symbols. The bars and SEMs remain primary. The deletion results share most of their observations. [Audit](results/audit.csv) · [Omissions](results/omissions.csv)

[IN-SILICO SIMULATION] Under a common-loss null with four independent Gaussian experiments per arm and re-estimated SEMs, a standardized contrast at least this extreme occurred in 1.66% of simulations for this particular pair and **16.41%** when searching all 15 pairs. Holding SEMs fixed gave 0.51% and 5.29%. These are two sensitivity analyses of selection and small samples. The original selection history and covariance are unknown. [Variable SEMs](results/selection_small_n.csv) · [Fixed SEMs and covariance](results/selection.csv)

![Human activity contrasts, the baseline explanation and held-out predictions](figures/01_cultures.png)

## 2. Four mechanisms tested together

[IN-SILICO SIMULATION] Each molecular model uses the same basal pSer262 scaling and fits one 2N attenuation factor across both repeat backgrounds. H1 changes local phosphorylation per tau, H2 changes signal per engaged complex, and H3 changes the amount of local tau available for binding. H4 permits baseline dependence or noise. Lower scores mean smaller weighted errors. The last column holds out each exposed mean in turn among the six rescued forms and WT. It allows the tau-free group its own mean. [Fits](results/fits.csv) · [Control sensitivity](results/background.csv)

| Mechanism | Score, all eight groups with shared rule | Score, separate KO mean | Held-out error, separate KO (pp) |
|---|---:|---:|---:|
| H1 · Kinase access | 6.85 | 6.66 | 6.14 |
| H2 · Downstream coupling | 6.85 | 6.66 | 6.14 |
| H3 · Local residence | 6.85 | 6.66 | 6.14 |
| H4 · Baseline dependence | 13.95 | 6.75 | **4.09** |
| H4 · Common loss plus noise | 17.22 | 17.20 | 7.45 |

[INFERRED BOUND] **The treatment of the tau-free group changes the ranking.** Sharing a response rule with KO favors the molecular models in-sample. Allowing KO a distinct response makes the seven tau-positive groups compatible with a common exposed mean of 55.31%. This flat response is the boundary of the constrained baseline model. It explains 7.73 pp of the focal gap and leaves 9.74 pp unexplained at the central values. Allowing an inverted relationship gives 11.04 pp. With so few groups, the better baseline prediction cannot establish an artifact either.

[IN-SILICO SIMULATION] **The best molecular fit fails two important predictions.** With both focal exposed means hidden, the other forms, WT and KO predict a gap of only 5.01 pp. Holding out just WT predicts −2.23 pp versus the observed +8.67. Any mixture of the two predicted 0N responses at the WT baseline gives −2.19 to +1.11 pp. Endogenous expression, maturation, mixed isoforms and network effects remain serious alternatives. [Pair holdout](results/double_holdout.csv) · [Individual holdouts](results/held_out.csv) · [WT](results/wt.csv)

[IN-SILICO SIMULATION] A model with **no exon term** and an extremely steep dependence on pSer262 scores 6.82, essentially the same as 6.85. Its exponent runs to the imposed ceiling of 32. A model that singles out 1N4R also scores 6.82. These examples show how easily a single high-response group can produce a seemingly specific molecular explanation. [Alternative fits](results/fits.csv)

[IN-SILICO SIMULATION] The apparent prediction advantage of H4 depends heavily on WT. Scoring only the six rescued forms after the same held-out fits reduces the separate-KO comparison to 4.15 pp for H4 versus 4.81 for the molecular models. Under the common KO rule the ranking reverses to 5.58 versus 4.88 pp. [Per-form errors](results/background_holdouts.csv)

## 3. What molecular physics can narrow down

[OBSERVED BIOCHEMISTRY] Full-length 2N4R binds Fyn SH3 at multiple sites. TYK2 can phosphorylate Tyr29 on 2N4R, with the repeat region implicated in TYK2 association. Fyn has direct evidence at Tyr18. Neither comparison supplies a matched acute 1N4R versus 2N4R kinase rate. [Fyn binding](https://pmc.ncbi.nlm.nih.gov/articles/PMC12232886/) · [TYK2](https://pmc.ncbi.nlm.nih.gov/articles/PMC11614740/) · [Tyr18](https://pubmed.ncbi.nlm.nih.gov/14999081/)

[IN-SILICO SIMULATION] Adding 29 residues to a flexible chain reduced modeled contact probabilities to **70–89%** of their 1N4R values. After refitting, these distance-only scenarios predict 4.65–6.90 pp of separation. Extra chain length alone is a weak explanation for the central gap. Changes to molecular conformation, charge, membrane association or enzymatic efficiency remain possible. [Geometry](results/geometry.csv)

[IN-SILICO SIMULATION] The primary fit gives an effective 2N multiplier of 0.032. A conditional profile admits 0–0.76, and 2,000 uncertainty refits span approximately 0–0.80 at the central 95%. Adding an inverse axonal sorting proxy or doubling activity variances admits **1.0**, meaning no additional attenuation. These multipliers describe the modeled pathway. They cannot be read as measured phosphorylation or spine abundance. [Profiles](results/profiles.csv) · [Uncertainty](results/uncertainty.csv)

[INFERRED BOUND] Activity sees the product of kinase access, bound local tau and downstream sensitivity. The three factors can trade off exactly in this model. I would prioritize **local tau abundance and residence as the first measurement** because the human sorting evidence gives a directional clue and local abundance is the denominator of the kinase test. The evidence does not establish H3 as the cause. [Molecular evidence](EVIDENCE.md)

![Structural distance test, identical time courses and selective restoration predictions](figures/02_mechanisms.png)

## 4. Does human genetics point in the same direction?

[OBSERVED HUMAN BRAIN] In 14 heterozygous brains, the H2 chromosome produced **1.96×** the 2N transcript signal of H1 in frontal cortex and **1.99×** in globus pallidus. The corresponding 1N ratios were 1.03 and 1.17. These H1/H2 labels refer to inherited chromosomal backgrounds. [Caffrey et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC2801070/) · [Allelic measurements](data/alleles.csv)

[INFERRED BOUND] Across [GTEx v8](https://gtexportal.org/api/v2/expression/medianJunctionExpression?datasetId=gtex_v8&gencodeId=ENSG00000186868.15&itemsPerPage=10000), the 2N junction signal was 2.02% in hippocampus, 4.50% in cortex, 5.38% in frontal BA9 and 5.74% in cerebellum. These are ratios of bulk median junction counts. The data do not establish protein abundance within human spines or a causal gradient of vulnerability. [All 13 tissues](results/regions.csv) · [Independent temporal cortex results](EVIDENCE.md)

[INFERRED BOUND] A [published case–control meta-analysis](https://pmc.ncbi.nlm.nih.gov/articles/PMC5546535/) reported H2 odds ratios of **0.94** for Alzheimer’s disease (95% interval 0.91–0.97), **0.20** for progressive supranuclear palsy (0.18–0.23) and **0.30** for corticobasal degeneration (0.23–0.41). Higher 2N expression and lower odds coincide. The much stronger associations in the latter two disorders require separate explanation.

[IN-SILICO SIMULATION] Applying the frontal allele ratios to a BA9 mixture while preserving repeat balance shifts the modeled 2N share from 4.61% to 8.18% between haplotype profiles. The 1N4R share moves only 1.41 percentage points. For one H2 copy, a direct mixture of the measured activity drops predicts **0.10 pp less loss**, with a simulation range from 0.24 pp less to 0.03 pp more. The fitted H1–H3 models all predict 0.14 pp less. H4 predicts zero at matched starting activity. Using a temporal cortex long-read mixture reduces the direct estimate to 0.04 pp less. [Mixture assumptions](METHODS.md) · [Scenarios](results/brain_effects.csv) · [Ranges](results/brain_intervals.csv)

[INFERRED BOUND] There is no measured conversion from one hour of calcium activity to lifetime disease odds. A common conversion would have to be about 26 times steeper for progressive supranuclear palsy than for Alzheimer’s disease to match both central estimates. The inversion also affects other genes. The genetic data cannot identify which acute pathway is active, or whether exon 3 mediates the association. [Quantitative check](results/risk_bridge.csv) · [Inversion biology](https://pubmed.ncbi.nlm.nih.gov/22950410/)

![GTEx junction ratios, allelic expression, mixture uncertainty and human disease associations](figures/03_brain.png)

## 5. The decisive next comparison

[INFERRED BOUND] Compare isogenic 1N4R and 2N4R neurons under vehicle and amyloid with matched starting activity. Capture local total tau, pTyr18 and pTyr29 per local tau during the first five minutes. Pair these with tau–Fyn and PSD-95–GluN2B association, receptor phosphorylation and direct synaptic currents. Identify which change comes first, then selectively equalize that change and measure whether the functional gap narrows. [Exact contrasts, stopping rules and precision](EXPERIMENT.md)

[INFERRED BOUND] **Exon 3 inclusion is biologically adjustable. Its value as a protective intervention remains unestablished.** A useful test must show that 1N4R actually falls as 2N4R rises, that exon 10 and 3R/4R balance stay stable, and that basal transmission and axonal function remain intact. Bulk 2N increases alone are insufficient. [Splicing and safety evidence](EVIDENCE.md#splice-switching-and-safety)

## Reproduction

[IN-SILICO SIMULATION] Run `python run.py` and `python -m pytest -q -p no:cacheprovider` inside this directory with the [pinned packages](requirements.txt). The included data suffice offline. [Methods](METHODS.md) detail provenance, assumptions, validation and the optional public-data refresh. Vector figures are available for [cultures](figures/01_cultures.svg), [mechanisms](figures/02_mechanisms.svg) and [brain](figures/03_brain.svg).

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

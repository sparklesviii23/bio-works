# Do high ANO3 and ITPR1 levels mark the same vulnerable neurons?

[INFERRED PHYSICAL BOUND] **Takeaway — ANO3 alone tracks vulnerable excitatory subtypes in some analyses. High levels of both genes failed the regional test. The opposite C3 shifts in two glial populations remain uncertain.**

| [INFERRED PHYSICAL BOUND] Prediction | Finding | Measurement that would resolve it |
|---|---|---|
| Vulnerable neuron types start with more ANO3 and ITPR1 | No region passed the planned joint test. In an independent excitatory analysis, ITPR1 ran in the opposite direction. | Co-localized proteins, local calcium and exposed phosphatidylserine in a matched subtype, followed by functional survival. |
| Preserved cognition at high pathology involves more astrocytic EAAT2 and less astrocytic C3 | No clear SLC1A2 RNA increase. Lower astrocyte C3 is possible, with a wide interval. | Surface EAAT2 and uptake capacity together with complement fragments and glutamate transients in the same tissue. |
| Microglia selectively remain active | Micro-PVM C3 RNA was higher at nominal significance. Even the direct cell-type difference was uncertain. | Distinguish microglia from perivascular macrophages and count synaptic cargo per available synapse. |

## Fixed questions and data separation

[INFERRED PHYSICAL BOUND] A [local dated plan](PLAN.md) and its [digest](PLAN.sha256) preceded new association tests. Existing MTG, DFC and MEC exploratory findings and earlier complement results were already known. The separate [ROSMAP addendum](EXTENSION.md) and [digest](EXTENSION.sha256) followed inspection of the published methods and sheet headers, before target rows were read. These local commitments have no external registration. The second ROSMAP analysis, covariate variations, relaxed coverage, higher permutation precision, donor residual tests and controls are sensitivity analyses.

[OBSERVED HUMAN SINGLE-CELL/TISSUE] The [Allen multiregion release](https://github.com/AllenInstitute/SEA-AD_Multiregion_2026) covers 84 donors and 10 anatomical regions. The denominator includes 4,531,876 neuronal nuclei, of which 1,794,900 belong to L2/3 IT, Pvalb or Sst. Input counts span all available protocols. Clinical contrasts use subsets with comparable protocols and sufficient coverage. Each model uses a person at most once per contrast.

## 1. SEA-AD regional test

[INFERRED PHYSICAL BOUND] A positive coefficient means that subtypes expressing more RNA among lower-pathology donors became relatively scarcer as pathology increased in **different** donors. The joint predictor averages two log RNA signals. It does not measure RNA or protein co-localization within a cell. In each row the three entries per signal are rank association, two-sided permutation p and BH q. [All 30 primary tests and ANO6 controls](results/regions.csv)

| [INFERRED PHYSICAL BOUND] Region | Reference / test donors | Types | ANO3 | ITPR1 | Joint |
|---|---:|---:|---:|---:|---:|
| Angular gyrus (AnG) | 10 / 33 | 20 | +0.103 / 0.6801 / 0.887 | -0.036 / 0.8860 / 1.000 | +0.079 / 0.7498 / 0.937 |
| Prefrontal cortex, BA9 (DFC) | 20 / 60 | 38 | +0.301 / 0.0769 / 0.461 | -0.329 / 0.0508 / 0.381 | -0.182 / 0.2947 / 0.631 |
| Frontal insula (FI) | 10 / 31 | 21 | +0.256 / 0.2800 / 0.631 | -0.362 / 0.1255 / 0.553 | +0.126 / 0.6027 / 0.822 |
| Hippocampus (HIP) | 9 / 30 | 2 | — | — | — |
| Inferior temporal gyrus (ITG) | 10 / 33 | 29 | +0.610 / 0.0014 / 0.042 | -0.116 / 0.5604 / 0.822 | +0.190 / 0.3388 / 0.678 |
| Lateral entorhinal cortex (LEC) | 8 / 26 | 9 | -0.473 / 0.2427 / 0.631 | -0.055 / 0.9199 / 1.000 | -0.436 / 0.2806 / 0.631 |
| Medial entorhinal cortex (MEC) | 19 / 60 | 23 | +0.160 / 0.4844 / 0.785 | -0.120 / 0.5989 / 0.822 | -0.035 / 0.8771 / 1.000 |
| Middle temporal gyrus (MTG) | 20 / 62 | 34 | +0.446 / 0.0118 / 0.178 | -0.214 / 0.2331 / 0.631 | +0.129 / 0.4808 / 0.785 |
| Superior temporal gyrus (STG) | 10 / 33 | 30 | +0.433 / 0.0226 / 0.226 | -0.291 / 0.1291 / 0.553 | +0.133 / 0.4975 / 0.785 |
| Primary visual cortex (V1C) | 10 / 33 | 20 | +0.281 / 0.2527 / 0.631 | -0.274 / 0.2701 / 0.631 | +0.172 / 0.4849 / 0.785 |

[INFERRED PHYSICAL BOUND] In ITG the ANO3 rank association was 0.610, with a donor bootstrap interval of 0.096–0.679. Its label-permutation p was 0.0014 and q was 0.042. Repeating the ITG permutation with 199,999 draws gave p = 0.00105 and q = 0.0315. **This result depends on the null.** Permuting whole donor residual vectors gave p = 0.0823 and q = 0.886. The first test asks whether the expression ranks match an unusual set of subtype loss ranks. The second asks how unusual the match is when disease-related differences are removed while retaining correlation among subtypes within each donor. [Sensitivity table](results/region_checks.csv)

[INFERRED PHYSICAL BOUND] ITPR1 ran opposite to the proposed direction in nine of nine estimable regions. Donors overlap across regions, precluding a nine-independent-trials calculation. The hippocampus had only two subtypes with adequate baseline coverage. Retaining types present in half the reference set with at least four nuclei per reference donor on average yielded 13 types and a joint association of −0.047 (p = 0.882, q = 0.945). Sparse representation can reflect local taxonomy. [Expression trends](results/sea_trend.csv) cover all ten regions, including the hippocampus. Within ITG, ANO3 associations were positive for [all three classes](results/class_tests.csv), with none passing that larger family correction.

[INFERRED PHYSICAL BOUND] Per region select the protocol with most donor coverage, restrict to ≥500 neurons and split the bottom quarter by global continuous pseudo-progression score (CPS), minimum eight, from the rest. A [subtype](results/subtypes.csv) must appear in ≥75% of reference donors and average ≥17.5 recovered nuclei per reference donor. Use log₂(1 + pooled counts per million) in this set. In the [held-out set](results/split.csv) fit log₂[(subtype nuclei + 0.5)/(neurons + 0.5)] against global CPS in 0.5-unit increments, age and sex. Correlate the expression and negative slope ranks after ranking by percentile and centering within each parent class. Randomize outcome ranks within class 19,999 times with a plus-one correction. Missing tests contribute one to the 30-test Benjamini–Hochberg correction. The ANO6 family is separate. Donor bootstraps resample within each set 2,000 times and refit both sides keeping eligibility fixed. Singular fits are excluded. The donor sensitivity reassigns full residual rows from an age/sex-only fit 9,999 times, an approximation assuming exchangeable residuals. The same label permutations are used for each feature within a region. Independent correction families apply to each sensitivity method.

## 2. Independent cohorts

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Mathys et al., Nature 2024](https://www.nature.com/articles/s41586-024-07606-7) analyzed six regions in 48 ROSMAP donors. In [Supplementary Table 8](https://pmc-oa-opendata.s3.amazonaws.com/PMC11338834.1/41586_2024_7606_MOESM3_ESM.zip), the excitatory sheet regresses subtype log₂ odds ratios in late disease on baseline expression. Negative coefficients correspond to greater depletion. ANO3 was −0.311 (p = 6.34 × 10⁻¹⁶, published q = 4.86 × 10⁻¹⁵) and ITPR1 was +0.123 (p = 0.0133, published q = 0.0206). In the inhibitory PFC sheet, with positive coefficients for vulnerability markers RELN and DAB1, ITPR1 was −0.0923 (p = 0.000236, published q = 0.000340). ANO3 had no row in that sheet. [Source subset](data/mathys8.csv.gz)

[INFERRED PHYSICAL BOUND] The six-test [focused family](results/rosmap.csv) gives q = 3.80 × 10⁻¹⁵, 0.0265 and 0.000709 for those three individual associations. A conjunction requires both effects in the predicted direction and takes the larger two-sided p when they agree. Opposite signs give p = 1 for excitatory cells. The inhibitory conjunction is missing. Missing values count as one in the correction only. These are published regression tests, subject to repeated subtype observations, gene filtering and donor clustering. They cannot establish mediation by either protein.

[OBSERVED HUMAN SINGLE-CELL/TISSUE] A second extraction from the public [Mathys 2023 prefrontal atlas](https://compbio.mit.edu/ad_aging_brain/) and [UCSC count matrix](https://cells.ucsc.edu/?ds=rosmap-ad-aging-brain+ad-aging-brain) covers 2,327,742 nuclei from 427 donors. The [paper](https://pubmed.ncbi.nlm.nih.gov/37774677/) reported selected SST and LAMP5 populations associated with cognitive resilience. The deidentified participant file supplies pathological AD status, age bins and sex. It lacks individual cognitive outcomes and Braak stage. These ROSMAP analyses overlap with one another and are independent of SEA-AD.

[INFERRED PHYSICAL BOUND] In an exploratory [PFC donor split](results/pfc.csv), 405 donors with ≥500 neurons contributed 90 reference donors without pathological AD and 91 other donors without plus 224 with pathological AD for slope estimates. Use a binary pathology indicator, ordinal age bin and sex. Require presence in ≥50% of reference donors and an average of ≥4 nuclei. As in SEA-AD, compute within-class ranks and stratified permutation p values. Across 14 excitatory types, ANO3 tracked depletion (r = 0.591, p = 0.0303, q = 0.154). Across 24 inhibitory types it ran opposite (r = −0.437, p = 0.0339, q = 0.154). Combined r was −0.059. Correction covers six signals including ANO6, SLC17A7 and GAD1 in three groupings. In [200 repeated splits](results/pfc_stability.csv) with fixed eligibility, the median excitatory association was 0.378 for ANO3 and 0.321 for ANO6. This weakens claims of molecular specificity. Splits reuse people.

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Patel et al.](https://pubmed.ncbi.nlm.nih.gov/31063847/) provided [GSE118553](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE118553) with 401 postmortem arrays from 112 individuals. [GTEx v10](https://gtexportal.org/home/) [medians](results/gtex_tpm.csv) for hippocampus versus cerebellum were 3.44 vs 0.047 TPM for ANO3, 3.87 vs 53.82 for ITPR1 and 112.09 vs 27.02 for SLC1A2. These are bulk regional references without matched cognitive outcomes.

[INFERRED PHYSICAL BOUND] Average log₂ normalized intensities by gene over all [mapped probes](data/geo_probes.csv.gz), including TMEM16C, and over repeated donor–region arrays, collapsing 49 additional records. Exclude one donor without age in two regions. Fit AD versus control differences adjusted for sex and age. None of the 12 [primary bulk tests](results/bulk.csv) passed q < 0.05. Entorhinal joint difference was −0.215 (p = 0.219, q = 0.584). Adding a neuronal RNA proxy averaging SYP, SNAP25, MAP2 and NEFL reversed it to +0.317 (p = 0.00061, q = 0.00732 in the sensitivity family). Conditioning on potentially disease-affected genes can itself cause bias. There is no consistent joint depletion result.

## 3. The glial comparison

[INFERRED PHYSICAL BOUND] At high AD neuropathological change and Braak V, the point estimates below compare no dementia with dementia. Ten versus 15 donors were available for each glial pool. Four versus six carried APOE ε4. The adjusted analysis includes global amyloid and phospho-tau scores. Ratios compare geometric means of CPM + 1. The [32-test family](results/resilience.csv) covers eight genes in each of four cell populations.

| [INFERRED PHYSICAL BOUND] Measure | Ratio | 95% interval | p | q |
|---|---:|---:|---:|---:|
| Astrocyte SLC1A2 / EAAT2 | 1.043 | 0.729–1.491 | 0.809 | 0.964 |
| Astrocyte SLC1A3 | 0.902 | 0.683–1.191 | 0.449 | 0.900 |
| Astrocyte C3 | 0.701 | 0.328–1.497 | 0.341 | 0.900 |
| Micro-PVM C3 | 1.272 | 1.046–1.546 | 0.018 | 0.580 |
| Astrocyte APOE | 0.949 | 0.622–1.448 | 0.799 | 0.964 |
| Astrocyte CLU | 0.804 | 0.625–1.033 | 0.085 | 0.900 |
| Astrocyte GFAP | 0.848 | 0.462–1.557 | 0.578 | 0.900 |
| Astrocyte AQP4 | 0.941 | 0.771–1.149 | 0.534 | 0.900 |
| Astrocyte SERPINA3 | 0.477 | 0.159–1.435 | 0.177 | 0.900 |

[INFERRED PHYSICAL BOUND] The prior +29% and −31% C3 shifts reproduce **before** adjustment (1.287× and 0.690×). The [within-person difference](results/paired.csv) of log₂ Micro-PVM and astrocyte C3 gives an adjusted ratio of ratios of 1.815 (0.922–3.571, p = 0.0814). The interval spans no differential effect. With age, sex and ε4 added, the SLC1A2 ratio is 0.995. [Removing one person](results/leave_out.csv) keeps both C3 directions, yet SLC1A2 ranges from 0.972 to 1.168. In [5,000 donor resamples](results/joint_direction.csv) stratified by dementia status, both C3 directions occur in 88.2% and the combination with higher astrocytic SLC1A2 in 58.8%. These frequencies describe sampling stability under this model.

[INFERRED PHYSICAL BOUND] Each person contributes one average over DFC, MTG and MEC, requiring ≥20 nuclei of the specified population per region with 10Xv3.1. HC3 heteroscedasticity-robust intervals use residual-degree t quantiles, as do the bulk and expression trend tests. The [sensitivity fits](results/sensitivity.csv) include ε4 carrier status, RNA integrity, depth, age and sex. Other [controls](results/controls.csv) include ACTB, GAPDH, C1QA and TREM2. [Interneuron shares](results/interneurons.csv) among recovered neurons, 11 versus 13 people, were 0.995× (Pvalb) and 0.982× (Sst), both q = 0.969. Relative counts cannot measure circuit inhibition. Micro-PVM includes perivascular macrophages. Sparse RNA in unexpected cell classes may include ambient signal. Cross-sectional clinical labels cannot establish sustained resilience.

[OBSERVED HUMAN SINGLE-CELL/TISSUE] In [Mathys Table 9](results/rosmap_glia.csv), the all-region neuropathological AD contrast had lower astrocyte SLC1A2 and SLC1A3 (reported negative-binomial logFC −0.130 and −0.060) and higher GFAP (+0.363). This contrast is disease-associated expression. The available table supplies neither the exact SEA-AD comparison nor a complete matrix of nulls. Source infinities in the transformed significance column are preserved.

[INFERRED PHYSICAL BOUND] In GSE118553, 29 asymptomatic versus 35 symptomatic donors with entorhinal samples had a lower C3 bulk signal (−0.487 log₂ units, p = 0.000227, q = 0.00242 across 32 contrasts), while SLC1A2 was inconclusive (+0.128, p = 0.356, q = 0.518). The cohort lacks individual Braak V matching in the processed file and bulk RNA cannot assign the C3 shift to astrocytes.

## Reproduction and limits

[INFERRED PHYSICAL BOUND] Run `python tissue/run.py` from the project root for all tissue results and `python -m pytest -q -p no:cacheprovider tissue/test_tissue.py` for the checks. The offline run verifies the plan files and [frozen inputs](input.sha256). Fixed base seed 425021. All q values use within-family BH adjustment. Methods and populations differ across families, and exploratory choices are not covered by an experiment-wide error rate.

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Acquisition ledger](data/source_ledger.csv) includes hashes of the prior SEA-AD extracts and refreshed public files. [fetch.py](fetch.py) reads the [June 2026 pseudobulks](data/aws.csv.gz), checks whole-library counts and shared genes against the earlier extract, and processes GEO. The GPL10558 digest covers bytes 0–23000000 inclusive, containing the complete annotation table. Optional refresh needs the earlier workspace, h5py and network access. The three other independent download scripts are [fetch_rosmap.py](fetch_rosmap.py) for the [Nature supplement](data/rosmap_sources.csv), [fetch_pfc.py](fetch_pfc.py) for [indexed public expression blocks](data/pfc_sources.csv) and [fetch_gtex.py](fetch_gtex.py) for [GTEx medians](data/gtex_sources.csv). None are run during the offline pipeline.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

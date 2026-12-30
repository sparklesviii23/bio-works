# Which brain cells carry the RNA signals?

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] **The immune signals were strongest in two kinds of immune cells. The shuttle receptor signal was present in the lining of both small and larger vessels.** A separate human atlas detected the receptor transcript in both arteriolar and capillary endothelium.

[INFERRED PHYSICAL BOUND] **Takeaway. The molecules have a plausible location, but the RNA data cannot establish which process started swelling.** Dissociated nuclei no longer show which vessel a macrophage was next to. A transcript count cannot measure a surface receptor, an antibody crossing a vessel, complement activation or the movement of soluble amyloid.

![Human cerebrovascular gene panel with matched donor plots](figures/atlas.png)

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Vector figure](figures/atlas.pdf) · [All 14 genes](results/expression.csv) · [Independent vessel-zone table](data/walchli.csv) · [Donor-level data](results/by_donor.csv)

## 1. What the human data show

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] We read **all 25 human count matrices** from [Yang et al., Nature 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC9635042/), [GEO GSE163577](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE163577). The main comparison uses hippocampus from 17 donors, 9 with Alzheimer’s disease and 8 without cognitive impairment. Superior frontal cortex came from 8 of the same people. We analyze the regions separately and do not count them as 25 independent people.

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] The table uses **matched donors for each comparison**. Each percentage is the mean across donors of the fraction of qualifying nuclei with at least one measured count. EC denotes an endothelial cell. The PVM-like group has a brain border macrophage RNA profile consistent with perivascular macrophages. The arteriole-like group is a subset of arterial ECs. These names refer to the marker definitions below.

| [OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] Hippocampal RNA | First group | Second group | Matched donors | First higher |
|---|---:|---:|---:|---:|
| TFRC | Capillary EC 30.47% | Arterial EC 12.71% | 17 | 16 |
| TFRC | Capillary EC 37.64% | Arteriole-like EC 17.51% | 11 | 11 |
| Any FCGR1A, FCGR2A or FCGR3A | PVM-like 24.42% | Arterial EC 0.13% | 11 | 9, with 2 ties |
| Any C1QA, C1QB or C1QC | PVM-like 28.68% | Arterial EC 0.64% | 11 | 11 |
| Any of the three FCGR genes | PVM-like 24.42% | Microglia-like 25.05% | 11 | 5, with 1 tie |
| Any of the three C1Q genes | PVM-like 28.68% | Microglia-like 28.35% | 11 | 7 |
| CD163 or MRC1 | PVM-like 44.45% | Microglia-like 9.73% | 11 | 9, with 1 tie |
| SPP1 | PVM-like 15.64% | Microglia-like 35.35% | 11 | 2, with 1 tie |

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] Among 11 donors with at least five PVM-like nuclei each, 224 such nuclei contributed. A mean of 8.21% contained at least one of the three Fc receptor and at least one of the three C1q transcripts in the same nucleus. The corresponding microglia-like mean was 11.91%. In the broader hippocampal groups, CLDN5 was detected in 64.72% of arterial and 75.80% of capillary ECs. AQP4 was detected in 33.19% of astrocyte-like nuclei. None of the 14 requested genes was used as a cell identity marker.

[INFERRED PHYSICAL BOUND] **The data argue against two exclusivity claims.** Perivascular-like cells share Fc receptor and complement RNA with microglia. Even within the endothelial compartment, TFRC spans multiple vessel zones. The separation is much clearer between myeloid and endothelial RNA programs than between adjacent positions along the arterial-to-capillary axis. Lack of a count in an individual nucleus cannot exclude the corresponding protein. Low nonzero signals can include ambient RNA and mixed nuclei.

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] Averaging donor-specific counts per million molecules gave TFRC values of **491 versus 171** in capillary versus arterial ECs in hippocampus. In superior frontal cortex the same detection comparison was 31.55% versus 16.42%, higher in 7 of 8 people. The hippocampal comparison by diagnosis was 25.18% versus 10.57% for Alzheimer’s disease and 36.43% versus 15.10% for controls. [By diagnosis](results/by_diagnosis.csv)

[INFERRED PHYSICAL BOUND] These are descriptive strata. There are only five AD donors contributing to the main hippocampal PVM-like estimate. Disease group differences could reflect cell recovery, sequencing depth, donor differences, disease stage or classification. These samples do not establish an antibody-induced change, an APOE genotype effect, or a cell state before ARIA. The cortex comparison checks a second region in overlapping donors.

## 2. A separate study directly labeled arterioles

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] [Wälchli et al., Nature 2024](https://pmc.ncbi.nlm.nih.gov/articles/PMC11324530/) profiled whole cells across fetal, adult control and pathological human brain samples. [Supplementary Table 19, rows 357 and 686](https://pmc-oa-opendata.s3.amazonaws.com/PMC11324530.1/41586_2024_7493_MOESM6_ESM.zip) reports **TFRC detection of 63.96% in arteriolar and 55.75% in capillary ECs**. Reported average expression is 1.015 and 1.052 on that study’s scale. The table also includes CLDN5 detection of 98.22% and 92.29% respectively. [Extracted rows and source hash](data/walchli.csv)

[INFERRED PHYSICAL BOUND] Each reported contrast compares one group with all other groups combined. A direct pairwise vessel comparison would need its own analysis. Absence from the marker list cannot be read as zero. The order of the pooled TFRC detection percentages differs from the donor-balanced VINE-seq comparison. Tissue mix, nuclear versus whole-cell sampling, sequencing depth, classification and pooling differ. Do not combine these numbers into a single expression ratio. In particular **do not substitute an RNA ratio for an antibody transport coefficient**.

## 3. Reanalysis details

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] The 10x filtered matrices had **319,449 barcodes** and 405,049,026 counts before our additional filtering. The [compact snapshot](data/panel.npz) preserves one row per barcode, 162 genes with unambiguous symbols in the feature list, all-gene count totals, detected feature counts, mitochondrial counts, and a zero-based library index into [the manifest](data/libraries.csv). Barcode strings have been omitted. The count panel retains the 14 requested genes, markers and auxiliary genes. The paper reports 143,793 nuclei after its own multistep filtering and annotation.

[INFERRED PHYSICAL BOUND] Our assignment is independent of the authors’ final cell labels. It does not recreate their integrated clustering or full doublet removal. We restricted the downloaded matrices to at least 200 unique molecular identifiers (UMIs), 200–5,000 features and at most 5% mitochondrial counts. Of 314,176 barcodes passing these checks, **76,219** entered one of the six nonoverlapping marker groups before applying the donor coverage cutoff. This selected subset cannot estimate cell abundance in living brain.

[INFERRED PHYSICAL BOUND] The exact gene lists are in [markers.py](markers.py) and the rules in [analyze.py](analyze.py). A panel score counts distinct genes with at least one detected UMI. The 14 target genes are excluded from marker panels. Total counts used in quality checks and denominators include all genes. The definitions draw on [Yang et al., Figs. 1–2 and Extended Data 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC9635042/), [Wälchli et al., Fig. 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC11324530/) and [human border macrophage markers, Fig. 4](https://www.nature.com/articles/s41467-023-42825-y). The combinations and thresholds are exploratory analytic choices.

1. [INFERRED PHYSICAL BOUND] Exclude nuclei scoring two or more in either the mural or the other lineage panel. ECs require three EC markers and fewer than two each for astrocyte and myeloid markers. Among arterial, capillary and venous scores, retain the unique highest zone if it has at least two markers. The **arteriole-like subset** additionally requires AIF1L, CD320 or VSIR. These are imperfect markers, also present elsewhere. Neither vessel diameter nor distance to amyloid is available.
2. [INFERRED PHYSICAL BOUND] Myeloid nuclei require at least two myeloid markers and fewer than two markers each for EC and astrocyte. PVM-like nuclei require at least one of LYVE1, F13A1, CD209 or FOLR2 and none of TMEM119, P2RY12, P2RY13, SALL1 or GPR34. Microglia-like nuclei must express at least one of the latter five and none of the broader 12 border macrophage markers. The PVM-like group may include other border macrophages. Astrocyte-like nuclei require three astrocyte markers with both EC and myeloid scores below two.
3. [INFERRED PHYSICAL BOUND] Keep each group with at least five qualifying nuclei per donor in that region. A donor’s detection percentage is 100 × positive nuclei / qualifying nuclei. A donor’s pseudobulk count per million is 10⁶ × target UMIs / all UMIs across those nuclei. Both measures receive equal donor weight. The joint Fc and C1q detection indicator has no UMI value. [Per-library counts](results/quality.csv) and [donor-level estimates](results/by_donor.csv) make denominators explicit. The nested arteriole subset must never be added to the arterial group.

## 4. How sensitive is the result?

[INFERRED PHYSICAL BOUND] In [paired comparisons](results/paired.csv) we preserve the donor as the unit and use only donors contributing both groups. We resample matched differences with replacement 10,000 times (seed 2022), recording percentile ranges and a two-sided exact sign test excluding ties. These are exploratory checks without multiplicity adjustment. The ranges condition on the chosen cells and marker rules. The hippocampal capillary minus arterial TFRC detection difference was **17.77 percentage points**, with a 2.5th–97.5th percentile range of 12.40–23.57. The PVM-like minus microglia-like differences were −0.63 points for any FCGR (−6.11 to 4.88) and +0.33 points for any C1Q (−7.49 to 7.62). Small differences and wide intervals cannot establish equivalence.

[INFERRED PHYSICAL BOUND] [Gate sensitivity](results/sensitivity.csv) repeats the analysis with three variants. The anchor rule uses the first two genes per zone and a unique one-marker minimum, with LYVE1 or F13A1 for PVM-like cells. The broad rule lowers the EC and zone minima to two and one, respectively, and uses the full border marker panel. The strict rule requires at least 350 features, at most 2% mitochondrial counts and three myeloid markers. The hippocampal TFRC detection differences were +14.20, +15.67 and +19.94 points respectively. These rules select different cells and sometimes different donors.

[INFERRED PHYSICAL BOUND] The [depth analysis](results/depth.csv) fixes the assignments and calculates the exact expected probability of retaining a hit after sampling 200 molecules without replacement. For k target counts among T total, this probability is 1 − C(T−k,200)/C(T,200). Expected hippocampal TFRC detection remains higher in capillary versus arterial ECs in 16 of 17 donors (8.70% versus 3.37% on average). This check cannot undo depth-dependent selection of nuclei or differences in cell size and RNA capture.

## 5. Reproduction and provenance

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] The parent run uses [the bundled data](data/) offline. From this folder, use the parent Python environment with NumPy, SciPy, Matplotlib and pytest. The optional Wälchli extraction also uses openpyxl. The output includes [the figure](figures/atlas.png) and the [results tables](results/).

```sh
python analyze.py
python -m pytest -q -p no:cacheprovider test_atlas.py
```

[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] For a fresh online extraction, [fetch.py](fetch.py) reads [the GEO file index](https://ftp.ncbi.nlm.nih.gov/geo/series/GSE163nnn/GSE163577/suppl/filelist.txt) and requests the 25 matrix archives by byte range. [ingest.py](ingest.py) uses the [GEO sample titles](https://ftp.ncbi.nlm.nih.gov/geo/series/GSE163nnn/GSE163577/matrix/GSE163577_series_matrix.txt.gz) and verifies file identities, counts and source hashes against the bundled manifest. [walchli.py](walchli.py) reads the published supplementary spreadsheet directly. Both keep downloaded source archives under local tmp/ for reuse, requiring roughly 1.1 GiB. Re-extraction was checked against the compact snapshot and metadata. No extra network access is needed for routine calculations or tests.

```sh
python ingest.py
python walchli.py
python analyze.py
python -m pytest -q -p no:cacheprovider test_atlas.py
```

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

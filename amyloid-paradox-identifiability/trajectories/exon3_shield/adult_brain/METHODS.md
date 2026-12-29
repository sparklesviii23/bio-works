# Adult human atlas analysis

[INFERRED BOUND] This is an exploratory reanalysis of public postmortem data. The inferential unit is the person. No synthetic observations enter the tests. Evidence labels distinguish recorded human observations from estimates, statistical contrasts, assumptions and interpretations. The term “primary” in the files identifies the main reporting family. The analysis was not preregistered.

## Reproduce the analysis

[INFERRED BOUND] Run the following in the extracted folder with Python 3.12 and the packages pinned in [requirements.txt](requirements.txt). The analysis and tests run offline once the dependencies are present. The checksum command verifies the delivered files before regeneration.

```sh
shasum -a 256 -c SHA256SUMS
python -m pip install -r requirements.txt
python run.py
python -m pytest -q -p no:cacheprovider
```

[INFERRED BOUND] The optional commands below rebuild the extracts over the network. These require curl, several gigabytes of transfer and the additional dependencies in [refresh-requirements.txt](refresh-requirements.txt). Use a fresh copy for a network refresh. Files in .cache are reused, and upstream releases can change. Run the GTEx export before the Netherlands export for its gene identifiers.

```sh
python -m pip install -r refresh-requirements.txt
python fetch_gtex.py
python fetch_snap.py
python fetch_sea.py
python fetch_nbb.py
python fetch_asym.py
python run.py
python -m pytest -q -p no:cacheprovider
```

## Source ledger

| Evidence | Open source and version | Extract |
|---|---|---|
| [OBSERVED HUMAN BRAIN] | [GTEx Consortium](https://pubmed.ncbi.nlm.nih.gov/32913098/), [GTEx Portal API](https://gtexportal.org/api/v2/redoc), v8 GENCODE 26 and v10 GENCODE 39. [Example junction response](https://gtexportal.org/api/v2/expression/medianJunctionExpression?datasetId=gtex_v10&gencodeId=ENSG00000186868.17&itemsPerPage=10000) | [Portal exporter](fetch_gtex.py) retrieves gene, junction and transcript medians in 13 nervous system labels, with exon definitions. |
| [OBSERVED HUMAN BRAIN] | [recount3](https://pubmed.ncbi.nlm.nih.gov/34844637/), [Snaptron gtexv2](https://snaptron.cs.jhu.edu/data.html), [sample fields](https://snaptron.cs.jhu.edu/data/gtexv2/samples.fields.tsv), [junction query](https://snaptron.cs.jhu.edu/gtexv2/snaptron?regions=chr17:45978373-45978376) | [Donor exporter](fetch_snap.py) links sample numbers to tissue and donor. 2,931 brain runs give 2,824 donor–region rows from 396 people. No genotypes used. |
| [OBSERVED HUMAN BRAIN] | [Seattle Alzheimer’s Disease Brain Cell Atlas](https://brain-map.org/consortia/sea-ad/our-data), [2024 cohort publication](https://pubmed.ncbi.nlm.nih.gov/39402332/), [2026 multiregion preprint](https://www.biorxiv.org/content/10.64898/2026.07.01.734821v1), [AWS data guide](https://sea-ad-single-cell-profiling.s3.amazonaws.com/README.md), [public object list](https://sea-ad-single-cell-profiling.s3.amazonaws.com/?list-type=2&prefix=Multiregion_2026/pseudobulk_objects/), [progression scores](https://sea-ad-single-cell-profiling.s3.amazonaws.com/Multiregion_2026/model_outputs/continuous_pseudo-progression_score/Global_and_Local_CPS.20260105.csv) | [SEA-AD exporter](fetch_sea.py) reads June 22, 2026 pseudobulk matrices. [Object keys, byte lengths and ETags](data/source_objects.csv). The newer release supplies the regional data. |
| [OBSERVED HUMAN BRAIN] | [Patel et al. 2019](https://doi.org/10.1016/j.bbi.2019.05.009), [GSE118553 matrix](https://ftp.ncbi.nlm.nih.gov/geo/series/GSE118nnn/GSE118553/matrix/), [GPL10558](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GPL10558), [UCSC reference](https://api.genome.ucsc.edu/getData/sequence?genome=hg38;chrom=chr17;start=45890000;end=46040000) | [Array exporter](fetch_asym.py) retains 14 probe signals and supplied donor labels, with a local MAPT target check. |
| [OBSERVED HUMAN BRAIN] | [de Vries et al. 2024](https://pmc.ncbi.nlm.nih.gov/articles/PMC11046840/), [GSE261817](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE261817), [Table S1](https://pmc-oa-opendata.s3.amazonaws.com/PMC11046840.1/40478_2024_1760_MOESM1_ESM.xlsx) | [Netherlands exporter](fetch_nbb.py) uses sample descriptions to join the published matrix to sample metadata, retaining seven genes, library sizes and size factors. |

[OBSERVED HUMAN BRAIN] The SEA-AD and GTEx tables use study-local donor labels. They have no cross-study linkage. The [ENA manifest](https://www.ebi.ac.uk/ena/portal/api/filereport?accession=PRJNA1089147&result=read_run&fields=run_accession,study_accession,experiment_accession,fastq_ftp,fastq_bytes,read_count) lists 65 runs for 35 Netherlands experiments, approximately 279 GB of compressed paired reads. Only processed gene counts and published statistics enter this analysis.

## GTEx splicing and gene expression

[INFERRED BOUND] [paired.py](paired.py) sums run-level junction counts, gene coverage and overall coverage for each donor–region. It weights RNA integrity (RIN) by coverage. The Snaptron sample count and coverage total must match each parsed record. An absent sample entry for that junction is zero. Genomic coordinates are GRCh38 chr17, 1-based inclusive introns on the plus strand, using conventional tau coding exon labels.

| [INFERRED BOUND] Variable | Intron | Meaning within the selected canonical junctions |
|---|---|---|
| J14 | 45962471–45978374 | 0N |
| J24 | 45971946–45978374 | 1N |
| J34 | 45974472–45978374 | 2N |
| J23 | 45971946–45974384 | Other side of exon 3 |
| J9_10 | 45996665–46010309 | 4R |
| J9_11 | 45996665–46014242 | 3R |

[INFERRED BOUND] Let D = J14 + J24 + J34. The reported fractions are J14/D, J24/D and J34/D. The conditional share is J34/(J24 + J34) in samples passing the same D threshold. The alternate share replaces J34 with J23 in both numerator and denominator. The 4R fraction is J9_10/(J9_10 + J9_11). The default minimum is 20 reads per tissue in the applicable three-junction sum or repeat-region sum. Checks include one read, 50, 100, a single run in each tissue, and absolute paired RIN difference ≤0.5. Zero numerators are retained. The selected junctions omit rare splice paths. Alignment, degradation, unequal junction detection and cell mixture can bias these proxies for transcript shares.

[INFERRED BOUND] Differences are hippocampus minus reference in percentage points. Bootstrap intervals use percentiles 2.5 and 97.5 of 20,000 resampled means of paired differences (seed 63451). Two-sided Wilcoxon signed-rank p values and Benjamini–Hochberg (BH) q values cover six splice outcomes per reference and check. These tests describe paired shifts. The bootstrap represents donor uncertainty, without separate correction for read measurement error.

[INFERRED BOUND] For each donor and region with both local measurements, the fraction carrying both signatures lies between max(0, f1 + f4R − 1) and min(f1, f4R) if the local shares are exact marginals of the same population. The lower regional contrast uses the hippocampal minimum and cerebellar maximum. Reverse the endpoints for the upper contrast. The product f1 × f4R assumes independence. These are identification bounds conditional on a simplified splice model. There is no phasing or protein quantification.

[INFERRED BOUND] [atlas.py](atlas.py) independently examines ratios of GTEx Portal junction medians and exact internal transcript junction patterns from exon 1 through the terminal exon. The 1N4R-compatible sum of transcript medians is 5.41 vs 33.91 TPM in v8 and 0 vs 0.05 TPM in v10. Transcript definitions change, estimated abundances are model-dependent and medians are not additive. Zero median is compatible with positive individual values. These overlapping versions and the recount3 reprocessing are sensitivity checks on the same atlas.

[INFERRED BOUND] Paired bulk gene contrasts use log₂ of gene-covered bases per million all-read covered bases from recount3. A one-base minimum affects three auxiliary marker observations outside the main comparison. All seven core genes have positive counts. The portal instead reports tissue medians in TPM. Gene q values use 12 contrasts per reference. In [within_region.csv](results/within_region.csv), regress each log signal on splice percentage separately within hippocampus and cerebellum. Report crude slopes, adjustment for RIN and log₂ junction depth, then additional adjustment for AIF1, GFAP and RBFOX3. BH covers four outcomes per tissue, splice proxy and model. Cell markers may themselves respond to disease. Treat adjustment as a sensitivity check.

## SEA-AD regional comparisons

[OBSERVED HUMAN BRAIN] [Selected pools](results/cohort_totals.csv) contain 236,002 Micro-PVM nuclei, 511,124 astrocytes and 4,531,876 neuronal nuclei from 22 neuronal subclasses. These are subsets of the atlas. Coverage differs by donor, method and tissue. The multiregion extension sampled a selected subset of 43 donors for the seven additional regions. [Coverage table](results/coverage.csv).

[INFERRED BOUND] Pool integer counts over the included subclasses or supertypes within each donor–region–assay. Only immune labels beginning with Micro-PVM are retained. Sum all 36,601 genes for each library denominator. Require 20 nuclei per pool and compute log₂(1 + 10⁶ × gene count / library total). Average the three log scores for C1QA, C1QB and C1QC. The exploratory composite averages C1q and C3 scores with equal weight. Exponentiated differences are ratios of shifted geometric signals. Measured nuclear RNA does not directly describe extracellular protein, receptor activation or cell abundance.

[INFERRED BOUND] Hippocampus and lateral entorhinal cortex are paired directly to primary visual cortex (V1C) within 10xMulti. Medial entorhinal cortex (MEC) has no shared assay with V1C. For complete donors compute (MEC − DFC) in 10Xv3.1 plus (DFC − V1C) in 10xMulti, where DFC is dorsal frontal cortex. This requires a transferable additive protocol effect on the log scale. [Alternatives](results/region_checks.csv) use middle temporal gyrus (MTG), omit that correction, vary minimum nuclei and restrict to selected cell subclasses or ADNC levels.

[INFERRED BOUND] Mean paired log differences use two-sided paired t inference with 95% intervals, donor sign counts and signed-rank checks. Six focus outcomes are Micro-PVM C1q, C3 and TYK2, astrocyte C3 and neuronal FYN and TYK2. BH covers 18 regional contrasts, with additional genes in a separate family. Regional progression scores are donor-paired secondary checks using all available scores, including donors without expression pairs. No lateral entorhinal score was substituted.

## Cognition at comparable pathology

[INFERRED BOUND] [resilience.py](resilience.py) restricts the main SEA-AD comparison to high ADNC and Braak V, with 10Xv3.1 measurements in MEC, MTG and DFC. Each donor contributes one equal-region mean per outcome. This is common-stage restriction, without exact matching on other characteristics. Compare no dementia minus dementia by Welch’s two-sided test. Intervals use Welch–Satterthwaite degrees of freedom. Also report rank tests and leave-one-donor-out ratios. All intervals are pointwise.

[INFERRED BOUND] [checks.py](checks.py) repeats BH across all 21 outcomes and performs 99,999 label permutations per focus outcome with a two-sided studentized statistic, seed 63451. Permuting diagnoses requires exchangeability under the null and cannot remove confounding. Checks include single regions, alternative depth and coverage, cohort, RNA integrity, per-nucleus depth, housekeeping genes, severe cases, age, sex, Thal phase, postmortem interval, LATE stage ≥2, identified Lewy body disease and continuous pathology scores. Covariates are used in small separate sets because the cohort is small. One unclassifiable LATE record lies outside the stage V comparison. RIN is nucleus-weighted within region. Its difference in [quality.csv](results/quality.csv) uses RIN units.

[INFERRED BOUND] Adjusted comparisons use complete-case ordinary least squares with HC3 standard errors and residual-df t intervals. [Continuous cognition models](results/cognitive_score.csv) include Adult Changes in Thought participants with high ADNC, including Braak VI, who have scores and expression coverage. Adjust for months from the last examination, age at death and global phospho-tau score. BH covers six outcomes within each cognition model. Test timing, cohort, older donor selection, co-pathologies, survival and the conditioning on disease burden can all bias these contrasts.

## Independent cohorts and limits

[OBSERVED HUMAN BRAIN] GSE118553 contains 401 array records from 112 subjects, including 49 extra records beyond one per person–region. The authors report background correction, log₂ transformation and robust spline normalization. The four GPL10558 probes assigned to MAPT map locally downstream of exon 3. Three match the reference exactly and one differs at one base. The audit uses unique local 15-base seeds and counts full-probe mismatches. It does not certify genome-wide probe specificity.

[INFERRED BOUND] Average repeat records within donor and region, then average the normalized log intensities for each gene's annotated probes. The age- and sex-adjusted contrast is AsymAD minus AD. Independently compare entorhinal and cerebellar tissue within each person, then regress that difference on group, age and sex. BH covers 13 gene, score and individual probe outcomes within each subset, region or stratum and model. The series metadata lack donor-level Braak stages. AsymAD may represent earlier disease. No repeated array was counted as an independent donor. [Group sizes](results/array_coverage.csv).

[OBSERVED HUMAN BRAIN] The Netherlands study included 11 resilient donors (CDR 0–0.5 or Reisberg 1, Braak III–V), 12 with dementia (CDR 3 or GDS 7, Braak IV–VI) and 12 controls. Both pathology groups had Thal phase ≥4. This differs from identical staging.

[INFERRED BOUND] Use all 35 donors for median-of-ratios size factors, limiting the reference to genes with positive counts across all columns. Compare resilient versus AD using log₂(normalized counts + 1), with sex and batch adjustment. Also report unadjusted and counts-per-million checks. BH covers eight outcomes per specification. [Published differential expression](results/nbb_paper.csv) retains the paper's original adjusted p values. The workflow reports the cohorts separately because they differ in tissue, disease severity, cognition and assay.

[INFERRED BOUND] These analyses test anatomical and clinical predictions. They cannot establish an hour-scale amyloid response, quantify active Fyn or TYK2, assign a causal effect to an exon, or determine whether complement tagged viable synapses. There is no joint donor-level test of exon 3, cognition and pruning in the processed files used here.

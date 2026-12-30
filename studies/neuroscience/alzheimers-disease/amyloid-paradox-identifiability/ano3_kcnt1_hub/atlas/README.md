# Do vulnerable brain cells show both ANO3 and KCNT1?

[INFERRED PHYSICAL BOUND] **Takeaway — Many cells make RNA for both proteins. In the brain tissue we tested, knowing how much ANO3 a cell type makes did not reliably tell us how much KCNT1 it makes or which cell types become scarce.** An effect on protein location, channel opening or electrical current remains possible.

[INFERRED PHYSICAL BOUND] The [locally time-stamped plan](PLAN.md) and [digest](PLAN.sha256) preceded KCNT1 extraction. Earlier observations informed the choice of ANO3, disease staging and subtype filters. There was no external registration. Thirty-three planned contrasts span 11 regional datasets. None reached a Benjamini–Hochberg adjusted q below 0.05. Additional gene panels and sensitivity tests are exploratory.

## 1. Why the answer changes with the scale of measurement

[OBSERVED HUMAN SINGLE-CELL/TISSUE] In the [ROSMAP prefrontal cortex atlas](https://compbio.mit.edu/ad_aging_brain/), 501,403 of 1,027,282 retained excitatory nuclei from 405 donors contained at least one count for each gene. There were 640,384 ANO3-positive and 673,170 KCNT1-positive nuclei.

[INFERRED PHYSICAL BOUND] A deeply sequenced nucleus is more likely to reveal both genes. Assuming independent detection within each donor and subtype predicted 475,241 double positives. Matching total RNA counts within each such group raised the prediction to **501,775**. Average observed minus expected detection across people went from +2.398 percentage points to −0.0217 (95% interval −0.0527 to +0.0093, p = 0.169, q = 0.344). Varying depth bins or excluding both genes from the depth calculation kept the absolute mean excess below 0.03 points. [Detection tests](results/codetection.csv) · [Depth checks](results/depth_checks.csv)

| [INFERRED PHYSICAL BOUND] Depth-matched ANO3 partner | Population | Donors | Excess in percentage points | p | q |
|---|---|---:|---:|---:|---:|
| KCNT1 | All excitatory | 405 | −0.0217 | 0.169 | 0.344 |
| KCNT1 | Excitatory types in steepest third of estimated decline | 405 | −0.0570 | 0.00388 | 0.0136 |
| KCNT1 | Pvalb | 389 | −0.0039 | 0.854 | 0.944 |
| KCNT1 | Sst | 343 | −0.0213 | 0.472 | 0.676 |
| KCNT2 | All excitatory | 405 | +0.300 | 2.89 × 10⁻⁴⁶ | 9.09 × 10⁻⁴⁵ |
| ANO6 | All excitatory | 405 | −0.134 | 6.17 × 10⁻¹⁶ | 7.77 × 10⁻¹⁵ |
| SV2A | All excitatory | 405 | −0.0869 | 3.02 × 10⁻⁷ | 2.38 × 10⁻⁶ |

[INFERRED PHYSICAL BOUND] The tiny negative excess in the steepest third is sensitive to selection, RNA sampling and compositional constraints. Its interaction with pathological AD status was +0.0082 percentage points (p = 0.843, q = 0.935). With large samples, small departures can be detectable even for controls. Co-detection tests binary presence. They cannot exclude coordinated changes in amount among positive cells or physical interaction of proteins.

[INFERRED PHYSICAL BOUND] **The pooled signal is real in one setting.** After age, sex, pathology and depth adjustment, ANO3 and KCNT1 amounts averaged over excitatory cells correlated across ROSMAP donors (partial r = +0.476). Even after accounting for batch proportions, mean genes detected, and mitochondrial and ribosomal fractions, r = +0.370 (p = 6.52 × 10⁻¹⁴, q = 4.47 × 10⁻¹³). In SEA-AD medial entorhinal cortex a model including RNA integrity and ε4 gave r = −0.494 (q = 0.00027). Different regions, cell mixes and technologies can give different estimates. Neither implies a protein complex. [Donor correlations](results/donor_correlation.csv) · [ROSMAP technical controls](results/pfc_quality.csv)

## 2. Do the two genes identify the same vulnerable subtypes?

[INFERRED PHYSICAL BOUND] The table reports excitatory neurons only. Within each major excitatory subclass, rank the reference RNA signal against the other gene or the decline in subtype share in different donors. A positive association with decline means the types expressing more KCNT1 were relatively scarcer at higher pathology. Each table cell shows **estimate / raw p / q**. The first two estimates are centered rank correlations. The final estimate is a KCNT1 expression ratio per +0.5 global continuous pseudo-progression score (CPS) or, for ROSMAP, pathological AD relative to no pathological AD. [Primary results with intervals](results/primary.csv)

| [INFERRED PHYSICAL BOUND] Region | ANO3 with KCNT1 | KCNT1 with decline | KCNT1 with disease |
|---|---:|---:|---:|
| Angular gyrus (AnG) | -0.645 / 0.0047 / 0.157 | +0.150 / 0.5403 / 1.000 | 1.000× / 0.9984 / 1.000 |
| Prefrontal BA9 (DFC) | -0.175 / 0.3992 / 0.878 | -0.205 / 0.3226 / 0.819 | 0.961× / 0.2819 / 0.783 |
| Frontal insula (FI) | -0.234 / 0.2849 / 0.783 | +0.059 / 0.7843 / 1.000 | 0.886× / 0.0931 / 0.512 |
| Hippocampus (HIP) | — | — | 0.874× / 0.0395 / 0.354 |
| Inferior temporal (ITG) | -0.378 / 0.0795 / 0.512 | +0.132 / 0.5433 / 1.000 | 0.987× / 0.7872 / 1.000 |
| Lateral entorhinal (LEC) | -0.004 / 1.0000 / 1.000 | +0.004 / 1.0000 / 1.000 | 0.920× / 0.1517 / 0.715 |
| Medial entorhinal (MEC) | +0.035 / 0.8694 / 1.000 | -0.014 / 0.9443 / 1.000 | 0.948× / 0.2282 / 0.760 |
| Middle temporal (MTG) | -0.419 / 0.0430 / 0.354 | +0.255 / 0.2303 / 0.760 | 0.985× / 0.6857 / 1.000 |
| Superior temporal (STG) | -0.515 / 0.0142 / 0.234 | +0.083 / 0.7088 / 1.000 | 0.990× / 0.8380 / 1.000 |
| Primary visual (V1C) | -0.048 / 0.8058 / 1.000 | +0.186 / 0.3483 / 0.821 | 1.014× / 0.8045 / 1.000 |
| ROSMAP prefrontal (PFC) | -0.007 / 0.9877 / 1.000 | -0.354 / 0.2187 / 0.760 | 1.010× / 0.6872 / 1.000 |

[INFERRED PHYSICAL BOUND] Eight of nine SEA-AD regional correlations between genes were negative. The regions share donors and cell labels. A sign test treating them as independent is unjustified. Hippocampus had seven eligible excitatory subtypes and only four with rank variation within their parent subclasses. It failed the five-type guard. Relaxing the coverage rule gave a positive correlation there (r = 0.840, p = 0.0682, secondary q = 0.436). No region showed even nominal evidence for KCNT1 tracking excitatory subtype decline under the planned test. [Full rank and control results](results/rank_tests.csv)

[INFERRED PHYSICAL BOUND] **Rechecking the starting premise changed its scope.** In inferior temporal cortex, the earlier ANO3 decline correlation of +0.610 reproduces in the combined L2/3 IT, Pvalb and Sst panel. Within L2/3 IT alone it is +0.467 (p = 0.216) and across the expanded excitatory panel it is +0.063 (p = 0.772). Similarly the earlier uniformly negative ITPR1 ranking does not generalize to all excitatory groups. Under the expanded analysis ITG ITPR1 gives +0.249 (p = 0.249). In ROSMAP PFC, ANO3 gives +0.591 across 14 excitatory types (p = 0.0294, q = 0.666 across the secondary panel, donor residual p = 0.124). [Earlier scope](results/prior_scope.csv) · [Subtype inputs and slopes](results/subtypes.csv)

[INFERRED PHYSICAL BOUND] Within the steepest third of excitatory decline estimates, the ANO3–KCNT1 rank correlation was −0.318 in MTG, −0.212 in ITG, +0.309 in MEC and −0.300 in ROSMAP. None passed correction. Group means can shift even with weak rank association. For MTG lower-pathology donors, KCNT1 was 1.065× in the steeper third relative to other types (q = 0.0266). In ROSMAP PFC it was 0.965× (q = 0.00363). The rank-based partition is uncertain and can separate cortical layers. A slope in an autopsy series cannot date cell death. [Selected subtype correlations](results/declining_profiles.csv) · [Paired reference donors](results/baseline_contrast.csv)

### Exact cell types

[INFERRED PHYSICAL BOUND] Each row below uses RNA from the **same subtype across people**, controlling for disease, age, sex and depth. The last column gives the change in KCNT1 versus disease, controlling for age, sex and depth. The donor correlations and disease slopes are corrected in separate families. [All 1,227 comparisons](results/within_type.csv)

| [INFERRED PHYSICAL BOUND] Subtype | People | ANO3–KCNT1 r / p / q | KCNT1 log₂ change / p / q |
|---|---:|---:|---:|
| MTG L2/3 IT_10 | 68 | −0.096 / 0.448 / 0.694 | −0.098 / 0.175 / 0.804 |
| ITG L2/3 IT_10 | 31 | −0.054 / 0.790 / 0.904 | −0.083 / 0.558 / 0.938 |
| HIP CA1_1 | 37 | −0.526 / 0.00167 / 0.0190 | −0.150 / 0.101 / 0.738 |
| MTG Pvalb_14 | 51 | +0.036 / 0.808 / 0.915 | −0.030 / 0.650 / 0.959 |
| MTG Sst_2 | 43 | +0.159 / 0.335 / 0.607 | −0.143 / 0.202 / 0.830 |
| ROSMAP Exc L2-3 CBLN2 LINC02306 | 404 | +0.470 / 2.43 × 10⁻²³ / 4.96 × 10⁻²¹ | −0.010 / 0.807 / 0.985 |

[INFERRED PHYSICAL BOUND] The one corrected within-type KCNT1 decline was in FI L6 CT_1 (−0.295 log₂, p ≈ 0.000030, q = 0.0367). Its estimated relative share increased. The ROSMAP L2-3 CBLN2 group retained a positive correlation after batch and quality controls (+0.397). Within those cells, binary [co-detection excess](results/codetection_types.csv) was −0.059 percentage points (q = 0.291). Labels from the two projects do not imply one-to-one anatomical identity.

## 3. Does KCNT1 fall while ANO3 remains high?

[INFERRED PHYSICAL BOUND] Excitatory KCNT1 point estimates were below one in nine of ten regions, including an angular gyrus estimate of 0.99986. Hippocampus gave 0.874× (0.770–0.993, q = 0.354). **Repeated measures matter.** Across 527 donor–region records from 84 people, weighted regression with regional intercepts and donor-clustered errors gave the following ratios per +0.5 CPS. [All pooled tests](results/pooled.csv) · [Regional fits](results/trajectories.csv)

| [INFERRED PHYSICAL BOUND] Pool | ANO3 ratio / p / q | KCNT1 ratio / p / q | KCNT2 ratio / p / q |
|---|---:|---:|---:|
| Excitatory | 0.963 / 0.114 / 0.330 | 0.969 / 0.291 / 0.519 | 0.979 / 0.488 / 0.703 |
| Pvalb | 1.076 / 0.112 / 0.330 | 0.983 / 0.527 / 0.706 | 1.057 / 0.364 / 0.594 |
| Sst | 1.038 / 0.476 / 0.700 | 0.942 / 0.0223 / 0.129 | 0.941 / 0.272 / 0.510 |

[INFERRED PHYSICAL BOUND] The excitatory KCNT1-to-ANO3 ratio changed by a factor of **1.006 (0.925–1.095, p = 0.883, q = 0.946)**. With depth, RNA integrity and APOE ε4 adjustment it was 0.991. A large selective RNA decrease lacks support here. The data allow changes to membrane localization, channel activity and local synaptic regulation.

[INFERRED PHYSICAL BOUND] Excitatory ATP11A, ATP11C and SV2A estimates were 0.978×, 1.042× and 1.075× (q = 0.522, 0.501 and 0.083). Pvalb ATP11C was 1.142× (q = 0.0358) in the base model and lost significance with additional covariates. Pvalb ITPR1 remained higher at 1.154× under the quality model (q = 0.0350). The [interaction analysis](results/interaction.csv) found a negative ANO3-by-pathology coefficient for KCNT2 in DFC Sst (q = 0.0131) and no corrected KCNT1 finding. These are exploratory signals. No measurement here quantifies potassium current, vesicle density or phosphatidylserine movement.

[INFERRED PHYSICAL BOUND] In high AD neuropathological change and Braak V, 11 donors without and 13 with dementia had complete neuronal coverage across the core regions. Adjusting for global amyloid and phospho-tau scores, no-dementia/dementia KCNT1 was 0.951× for excitatory cells, 0.972× for Pvalb and 1.023× for Sst (q = 0.991 each). Excitatory ANO3 was 1.020× (0.920–1.130). This cross-sectional definition of resilience does not establish long-term cognition. [All resilience comparisons](results/resilience.csv)

## 4. Independent evidence and boundaries

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Mathys et al., Nature 2024](https://www.nature.com/articles/s41586-024-07606-7) studied vulnerable excitatory neurons across six regions in 48 ROSMAP donors. In [Supplementary Table 8](https://pmc-oa-opendata.s3.amazonaws.com/PMC11338834.1/41586_2024_7606_MOESM3_ESM.zip), negative excitatory coefficients tracked depletion. ANO3 gave −0.311 (published q = 4.86 × 10⁻¹⁵) and KCNT2 gave −0.277 (published q = 5.01 × 10⁻¹⁶). **There was no KCNT1 row on the excitatory sheet.** In the PFC inhibitory comparison, with positive coefficients for vulnerability markers, KCNT1 gave +0.0859 (published q = 7.52 × 10⁻⁸). [Table 8 lookup](results/rosmap_table8.csv) · [Table 9 pathological AD results](results/rosmap_table9.csv)

[INFERRED PHYSICAL BOUND] KCNT2 merits a comparator arm. Its modest excess co-detection and the published multiregion coefficient are biologically distinct. In the expanded ITG analysis its correlation with relative decline was −0.580 (p = 0.0047, q = 0.353), pointing the other way. The ROSMAP analyses share some participants with each other and are independent of SEA-AD. The [13 GTEx v10 bulk medians](results/gtex_tpm.csv) gave an ANO3–KCNT1 Spearman correlation of −0.027 (nominal p = 0.929, q = 0.957). Dropping one region gave −0.147 to +0.238. [Descriptive bulk correlations](results/gtex_context.csv) do not provide independent patient-level evidence because tissue groups overlap in donors.

[INFERRED PHYSICAL BOUND] The adult tests weaken a model that requires matching RNA levels or selectively falling KCNT1 transcription in vulnerable excitatory cells. They leave the biochemical question open. The distinguishing evidence would be paired ANO3 and surface KCNT1 protein, sodium-activated current and outward phosphatidylserine in a cell with known subtype, measured before and after the same perturbation.

## Reproduction and data sources

[INFERRED PHYSICAL BOUND] From the project root, run `python atlas/run.py` and `python -m pytest -q -p no:cacheprovider atlas/test_atlas.py`. The offline pipeline verifies [compact inputs](input.sha256) and the frozen plan before calculating tables. [Methods](METHODS.md) specify tests and correction families. The fetch scripts are optional acquisition records. They require internet access, curl, h5py and openpyxl in addition to the analysis packages. Run each as a separate script. Refreshing SEA-AD also uses the original full_mechanism_lab adult extracts in the earlier workspace. A refreshed release requires rechecking identities and checksums before it can replace these data.

| [OBSERVED HUMAN SINGLE-CELL/TISSUE] Resource | Input and provenance |
|---|---|
| [SEA-AD multiregion release](https://github.com/AllenInstitute/SEA-AD_Multiregion_2026) | [fetch.py](fetch.py) collects 15 public June 2026 pseudobulks. [Source digests](data/sea_sources.csv) cover downloaded files plus the earlier donor, CPS and all-neuron tables. [fetch_composition.py](fetch_composition.py) retrieves the [local pathology model](data/composition_sources.csv). |
| [ROSMAP 427-donor PFC](https://compbio.mit.edu/ad_aging_brain/) | [fetch_pfc.py](fetch_pfc.py) downloads public [UCSC count ranges](data/pfc_sources.csv) and [deidentified donor annotations](https://personal.broadinstitute.org/cboix/ad427_data/Data/Metadata/individual_metadata_deidentified.tsv). [fetch_depth.py](fetch_depth.py) and [fetch_batch.py](fetch_batch.py) generate [sampling controls](data/depth_sources.csv) and [batch summaries](data/batch_sources.csv). |
| [ROSMAP multiregion supplement](https://pmc.ncbi.nlm.nih.gov/articles/PMC11338834/) | [fetch_mathys.py](fetch_mathys.py) extracts the gene panel from the [published archive](data/rosmap_sources.csv). |
| [GTEx portal](https://gtexportal.org/home/) | [fetch_gtex.py](fetch_gtex.py) requests public v10 brain medians from the [versioned endpoints](data/gtex_sources.csv). |

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

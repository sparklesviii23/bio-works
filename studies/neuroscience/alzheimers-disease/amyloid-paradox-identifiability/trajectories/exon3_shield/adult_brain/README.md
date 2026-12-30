# Do tau splicing and complement predict which human brains are vulnerable?

**[INFERRED BOUND] Takeaway — The hippocampus has less exon 3 signal than the cerebellum, but the missing share goes toward 0N. The evidence does not establish extra 1N4R or uniformly quieter microglia in people who escaped dementia.**

[INFERRED BOUND] The strongest test of the proposed link is to look within one brain region. Among 195 GTEx hippocampi, the people with less exon 3 signal did not consistently have more C1q or C3 RNA. The strong contrast between brain regions alone can give a misleading impression of that link.

[Methods, sources and reproduction](METHODS.md) · [Regional figure](figures/regions.svg) · [Cognition figure](figures/cognition.svg) · [Results tables](results/) · [Offline analysis](run.py)

## 1. Is the tau splice pattern different?

[OBSERVED HUMAN BRAIN] The open [GTEx v8 recount3 data](https://snaptron.cs.jhu.edu/data.html) contained 160 donors with both hippocampus and cerebellum. Of these, 156 had at least 20 informative reads crossing the selected MAPT junctions in each region. In 127, the exon 3 share was lower in hippocampus. It was higher in 28, with one tie. These are bulk tissue RNA measurements.

[INFERRED BOUND] Each row below is a mean of within-donor junction fractions. Differences are percentage points with paired 95% bootstrap intervals. The first three categories add to 100%. The last calculation asks about exon 3 specifically among molecules with an N-terminal insert.

| [INFERRED BOUND] Splice signal | Hippocampus | Cerebellum | Paired difference |
|---|---:|---:|---:|
| 0N | 58.31% | 42.73% | +15.58 (+12.91 to +18.26) |
| 1N | 38.91% | 51.58% | −12.66 (−15.05 to −10.23) |
| 2N, includes exon 3 | 2.78% | 5.70% | −2.92 (−3.52 to −2.30) |
| 2N among 1N and 2N | 5.97% | 9.76% | −3.79 (−4.92 to −2.61) |

[INFERRED BOUND] **A relative tilt toward 1N among insert-bearing transcripts coexists with less 1N overall.** This is a compositional difference between tissues. It does not show that an individual cell changed its splicing. [Paired values](results/junction_pairs.csv) and [all comparisons](results/junction_tests.csv).

[INFERRED BOUND] The 2N result survives counting the other side of exon 3 (−2.87 points, 157 pairs), requiring 100 reads per tissue (−2.28, 63 pairs), and matching RNA integrity within 0.5 units (−2.49, 66 pairs). Hippocampus also had less 2N signal than frontal cortex, but **more than caudate** (+0.89 points, 161 pairs). Low inclusion is not unique to the hippocampus. [Regional rankings](results/junction_map.csv).

[OBSERVED HUMAN BRAIN] In independent human tissue, [Bowles et al., Figure 1D](https://pmc.ncbi.nlm.nih.gov/articles/PMC8809109/) also observed higher exon 3 inclusion in cerebellum than temporal cortex. Their temporal comparison differs anatomically from ours.

[INFERRED BOUND] **Can the 1N4R part still be true?** Yes. Most short reads show one splice decision at a time. Even if the measured 1N and 4R shares were exact, the same margins in 151 pairs permit a hippocampus–cerebellum 1N4R difference from −45.0 to +28.8 points. This is a mathematical range, not a confidence interval. A model assuming independent decisions gives −7.48 points. Neither independence nor either extreme is a measurement. GTEx transcript estimates changed substantially between annotations. [Bounds](results/phasing_bounds.csv) · [Transcript definitions](results/transcript_map.csv).

![Paired GTEx splice estimates and SEA-AD regional ratios](figures/regions.png)

## 2. Are FYN, TYK2 and complement higher where tau pathology is heavier?

[OBSERVED HUMAN BRAIN] In the [SEA-AD multiregion release](https://github.com/AllenInstitute/SEA-AD_Multiregion_2026), the local phospho-tau progression score exceeded that in primary visual cortex for 81 of 84 hippocampus comparisons and all 83 medial entorhinal comparisons with scores. These postmortem scores establish regional differences in burden. They do not measure where disease started in each person. [Score audit](results/local_pathology.csv).

[INFERRED BOUND] **The reference tissue and cell population change the answer.** Each entry is an RNA signal ratio to the indicated reference. A value of 1 means equal signal. C1q is a three-chain RNA score. In the SEA-AD rows, C1q and C3 are from microglia-enriched Micro-PVM nuclei, while FYN and TYK2 are neuronal. The other rows use whole tissue.

| [INFERRED BOUND] Comparison | Donor pairs | C1q | C3 | FYN | TYK2 |
|---|---:|---:|---:|---:|---:|
| GTEx hippocampus / cerebellum, bulk coverage | 160 | 6.30 | 6.33 | 1.23 | 0.40 |
| Patel entorhinal / cerebellum, bulk array | 60 | 1.73 | 2.96 | 1.18 | 0.81 |
| SEA-AD hippocampus / visual | 19–20 | 0.44 | 0.65 | 1.14 | 0.74 |
| SEA-AD lateral entorhinal / visual | 15–16 | 0.75 | 0.63 | 1.01 | 0.68 |
| SEA-AD medial entorhinal / visual, indirect | 18–19 | 0.61 | 0.73 | 1.13 | 0.80 |

[INFERRED BOUND] In hippocampus versus visual cortex, Micro-PVM C1q was lower in 18/19 donors and C3 in 17/19. **Astrocyte C3 went the other way**, 1.93× (95% CI 1.27–2.92, 20 donors). The medial entorhinal estimate uses dorsal frontal cortex to link two sequencing protocols. Without that adjustment its C3 ratio is 0.96, so the two direct comparisons carry more weight. Micro-PVM includes perivascular macrophages. [Estimates and intervals](results/paired_regions.csv) · [Subtype, protocol and pathology checks](results/region_checks.csv).

[INFERRED BOUND] Whole tissue contains different mixtures of cells. In GTEx the microglia-associated marker AIF1 increased 7.18× in hippocampus. Expressed relative to AIF1, both bulk complement ratios fell to about 0.88×. Marker expression can change within a cell too, so this check cannot establish a cell count or activation state. The entorhinal array C1q score also masks different chain directions (C1QA 0.75×, C1QB 2.63×, C1QC 2.63×). [Paired GTEx genes](results/gene_pairs.csv) · [Denominator checks](results/bulk_markers.csv) · [Paired entorhinal arrays](results/asym_regions.csv).

[INFERRED BOUND] **FYN is sensitive to normalization.** GTEx v10 ratios of median TPM were 0.76× for FYN, 0.24× for TYK2, 3.87× for C1q and 4.00× for C3. Recount3 paired coverage gave the FYN increase above. Both the denominator and donor selection changed. The SEA-AD hippocampal neuronal increase was modest and smaller within two inhibitory subclasses. RNA cannot establish kinase activity or phosphorylation of tau. [GTEx portal estimates](results/gtex_comparisons.csv).

### Does the proposed splice–complement link hold within hippocampus?

[INFERRED BOUND] Across 195 hippocampi, the rank correlations between 2N share and C1q or C3 were −0.041 and +0.046. After adjusting for RNA integrity and junction depth, a one-point increase in 2N corresponded to 0.957× C1q (95% CI 0.922–0.994, four-test q = 0.086) and 0.985× C3 (0.952–1.019, q = 0.52). Adding cell markers moved both estimates close to 1. The overall 1N share also showed a negative association with complement after quality adjustment that weakened with cell markers. Low junction coverage can blur associations. **There is no robust positive association of 1N with complement, or robust inverse association of 2N with both components.** [Models](results/within_region.csv).

## 3. Do people without dementia show less complement at comparable pathology?

[OBSERVED HUMAN BRAIN] SEA-AD has 42 donors with high Alzheimer’s disease neuropathologic change (ADNC). All 11 without dementia were Braak V. Of 31 with dementia, 18 were V and 13 were VI. We restricted the main comparison to V. Complete Micro-PVM coverage in medial entorhinal, middle temporal and dorsal frontal cortex left **10 without versus 15 with dementia**. A diagnosis of no dementia allows some impairment. [Cohort details](results/clinical_summary.csv).

[INFERRED BOUND] Ratios below 1 indicate lower expression in donors without dementia or classified as resilient. Intervals are pointwise 95% CIs. The three cohorts use different criteria and assays.

| [INFERRED BOUND] Group and compartment | Donors | C1q ratio | C3 ratio |
|---|---:|---:|---:|
| SEA-AD, Micro-PVM, high ADNC and Braak V | 10 vs 15 | 0.86 (0.66–1.10) | **1.29 (1.08–1.54)** |
| SEA-AD, astrocytes, same stage | 10 vs 15 | — | 0.69 (0.38–1.27) |
| Patel, asymptomatic vs symptomatic AD, bulk entorhinal | 29 vs 35 | 1.07 (0.93–1.25) | **0.71 (0.60–0.85)** |
| Netherlands Brain Bank, resilient vs AD, bulk frontal | 11 vs 12 | 0.75 (0.44–1.28) | 0.72 (0.42–1.24) |

[INFERRED BOUND] **The higher SEA-AD Micro-PVM C3 is a lead.** Its nominal p was 0.008, q = 0.048 across six outcomes, q = 0.099 across all 21, and permutation q = 0.074 across six. It remained positive after leaving out any one donor (1.25–1.34×), adjusting for RNA integrity and depth (1.25×), and restricting to Micro-PVM_2 (1.21×). In hippocampus alone the estimate was 1.08× (0.80–1.46, 8 vs 5). The composite of C1q and C3 was 1.05× (0.88–1.26). [Main tests](results/resilience.csv) · [Multiplicity](results/multiplicity.csv) · [Quality](results/quality.csv) · [Regional and clinical checks](results/resilience_checks.csv).

[INFERRED BOUND] **Cognitive scores did not confirm a clear relationship.** In 25 high-ADNC Adult Changes in Thought participants with Micro-PVM coverage, ten additional points on the Cognitive Abilities Screening Instrument corresponded to 1.07× C3 (0.95–1.20), adjusting for test interval, age and global phospho-tau. The last tests in the stage V groups were a median 16.7 vs 38.2 months before death. Within 24 months only five donors per group remained. [Score models](results/cognitive_score.csv).

[INFERRED BOUND] In [Patel et al.](https://doi.org/10.1016/j.bbi.2019.05.009), both entorhinal C3 probes were lower in asymptomatic donors. The result persisted after excluding repeated arrays (0.69×) and when comparing entorhinal relative to cerebellar signal within the same donors (ratio of ratios 0.71, 0.57–0.88, 23 vs 23). This cohort could include earlier disease. There was no individual Braak adjustment in that analysis. The [Netherlands study](https://pmc.ncbi.nlm.nih.gov/articles/PMC11046840/) also estimated lower bulk C3, with substantial uncertainty (published fold 0.65, adjusted p = 0.81). Neither whole-tissue study identifies which cells contributed the difference. [Patel models](results/asym_diagnosis.csv) · [Paired contrast](results/asym_interaction.csv) · [Netherlands replication](results/nbb_resilience.csv) · [Published statistics](results/nbb_paper.csv).

![Cognition comparisons for three human cohorts](figures/cognition.png)

## 4. Which parts of the theory remain open?

[INFERRED BOUND] **Exon 3 in resilient brains remains unmeasured here.** GTEx has no dedicated entorhinal or primary visual label or suitable clinical–pathology pairing. The SEA-AD matrices and processed Netherlands data contain gene totals. None of the four Patel MAPT probes targets exon 3. Total MAPT cannot resolve this question. The [Netherlands read archive](https://www.ebi.ac.uk/ena/browser/view/PRJNA1089147) is a possible source for a new alignment analysis. Its raw reads were not analyzed in this study. [Probe audit](data/asym_probes.csv).

[OBSERVED HUMAN BRAIN] [Taddei et al.](https://pubmed.ncbi.nlm.nih.gov/37812432/) reported that 11.6% of tau oligomer-containing postsynapses were inside microglia in dementia versus 6.8% in resilient brains. This imaging endpoint is closer to synapse elimination than complement RNA. [A separate 97-donor ROSMAP study](https://pubmed.ncbi.nlm.nih.gov/41445635/) examined synaptic tau and glial responses at comparable AD pathology.

[INFERRED BOUND] **The most informative next comparison** would measure, in the same pathology-matched donors and regions, neuronal full-length MAPT molecules linking exons 2, 3 and 10, synaptic tau isoforms, synapse-bound C1q and cleaved C3 fragments, and synaptic material inside microglial lysosomes relative to available synapses. That would separate a shift in tau isoforms, complement tagging and uptake of synaptic material. Cross-sectional tissue alone cannot establish their order or distinguish active pruning from clearance of already damaged synapses.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../README.md#study-index)

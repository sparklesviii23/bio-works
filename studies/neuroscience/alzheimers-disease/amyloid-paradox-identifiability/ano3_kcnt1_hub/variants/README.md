# ANO3 variants and functional cross-checks

**[INFERRED PHYSICAL BOUND] Takeaway — Two changes in ANO3 made the cell’s outside signal much stronger. The same study saw little evidence of a matching change in the proposed electrical brake. Injured cells and a different calcium-sensitive brake are serious alternatives.**

## The most informative experiment already published

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] [Ousingsawat et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC11707858/) tested **the same named ANO3 substitutions in separate assays** of transfected HEK cells. Figures 3 and 4 report no detectable alteration of SLO2 (Slack, KCNT1) activation by the tested combinations. Figure 5 shows increased basal Annexin-V labeling with V561L, S651N and A599D. Supplement 2 links V561L and S651N to increased uptake of propidium iodide (PI), a warning about cell injury. The [earlier clinical study](https://pubmed.ncbi.nlm.nih.gov/38079528/) links the substitutions to movement phenotypes. Neither study follows a viable, amyloid-exposed human synapse through this sequence.

| [OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] Approximate chart readings | Basal Annexin+ | Stimulated, control RNA | Stimulated, reduced ANO6 | Store-operated calcium entry, nM | PI, arbitrary units |
|---|---:|---:|---:|---:|---:|
| Mock | 2.3% | 10.1% | 4.0% | 431 | 2.74 |
| WT ANO3 | 4.3% | 29.5% | 14.8% | 373 | 3.53 |
| V561L | 21.5% | 64.1% | 59.5% | 186 | 4.30 |
| S651N | 21.5% | 58.0% | 57.8% | 124 | 5.25 |
| A599D | 11.2% | 46.1% | 29.9% | 202 | 4.15 |
| S116L | 3.2% | 26.7% | 13.2% | 280 | 3.40 |

[INFERRED PHYSICAL BOUND] The strongest basal signals were roughly five times WT. The direction is difficult to explain by a mechanism requiring a larger **bulk store-operated calcium rise** in every assay. A transient local calcium pulse, altered surface delivery, direct lipid movement, another transporter and membrane injury remain possible. The panel with reduced ANO6 still contains other endogenous proteins. The smaller ANO6 effect on V561L and S651N does not prove that purified ANO3 transports PS. [PS calculations](results/ps.csv) · [Cross-assay table](results/paired_assays.csv)

[INFERRED PHYSICAL BOUND] Across four variants only, basal Annexin signal ranked inversely with store-operated calcium entry (Spearman ρ = −0.949) and positively with injury dye uptake (+0.949). Two-sided exact label permutation p = 0.167 for both. The ORAI1 surface blot ranked inversely with stimulated PS after ANO6 reduction (ρ = −1, p = 0.083). This last ordering is fragile because of close bars and a label ambiguity. All 24 permutations are enumerated with average ranks for ties. These are exploratory rank checks of group means. There are no independent synapse pairs. None of the [eight comparisons](results/paired_ranks.csv) even passed an unadjusted 0.05 cutoff.

### Which electrical channel?

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] In [Figures 2–4](https://doi.org/10.1186/s12916-024-03839-5), the ATP-stimulated SK4 (KCa3.1, **KCNN4**) current density was approximately 300 pA/pF alone, 263 with WT ANO3 and 214 with S651N. The authors report reduced SK4 activation with S651N. They did not detect a corresponding effect on **KCNT1**. In the ATP panel basal KCNT1 current densities were about 50, 54 and 48 pA/pF for WT, S651N and V561L. In the separate direct-activation panel at +100 mV, whole-cell currents were approximately 3.65 nA for SLO2 alone, 3.12 with S651N and 3.62 with V561L. That panel lacks a WT ANO3 coexpression comparator. [All readings](results/currents.csv)

[INFERRED PHYSICAL BOUND] The test challenges an obligatory large KCNT1 effect across all contexts. It cannot exclude sodium-dependent changes at low internal sodium or effects in neurons. Small samples and a nonsignificant difference cannot establish equivalence. The combined calcium and SK4 findings motivate measuring ORAI1 and KCNN4 alongside KCNT1. Figure 6 measures **surface ORAI1**, which cannot be substituted for an ANO3 surface assay.

[INFERRED PHYSICAL BOUND] **A plotted number fails an internal check.** Figure 4C's S651N stimulated mean reads approximately 93 pA/pF. The four highest visible points alone imply a mean of at least 125 pA/pF if the group has nine measurements, all others are nonnegative, and each reading is shifted down by two pixels. The article does not resolve that difference. Exclude that summary from calibration. Figure 4B is separately readable in nA. [Arithmetic](results/summary_check.csv)

## Which constructs belong to which study?

* [OBSERVED HUMAN SINGLE-CELL/TISSUE] The [Shroff preprint](https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/) used ANO3 repression to measure synaptic PS and an endogenous N-terminal V5 tag to localize ANO3 in human cells. These are distinct interventions.
* [OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] The same preprint used a C-terminal FLAG–GFP11–FLAG–GFP11–FLAG tag in mice. [Huang et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC4034143/) used an intron-1 gene trap in rats and mouse TMEM16C with N-terminal HA and C-terminal GFP coexpressed with mouse Slack in HEK cells. These do not supply disease missense effects.
* [OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] [Kim et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC9611045/) supply the three human splice constructs NP_001300655.1, NP_113606.2 and NP_001300656.1. Their tag and surface-expression controls matter for interpretation of the Huang preparation. The [Bushell structural study](https://pubmed.ncbi.nlm.nih.gov/31477691/) concerns TMEM16K (ANO10), a distinct family member. [Construct ledger](data/constructs.csv)

## Human genetic evidence

[OBSERVED HUMAN GENETICS] The saved [ClinVar search](https://www.ncbi.nlm.nih.gov/clinvar/?term=ANO3%5Bgene%5D) returned **776 records**. A broad gene query includes 63 records titled for MUC15 and many large chromosomal changes. The [Q9BYT9 entry](https://www.uniprot.org/uniprotkb/Q9BYT9/entry) identifies NM_031418.4/NP_113606.2 with the canonical 981-residue protein. It lists five natural substitutions including four linked to DYT24.

[INFERRED PHYSICAL BOUND] The [full record audit](results/clinvar.csv) places 295 altered-protein records on that sequence. Other categories are 100 other-locus or regional records, 268 noncoding or unspecified consequences, 105 synonymous changes, six changes in the longer isoform's alternative N terminus and two stop losses beyond residue 981. No broad deletion or splice effect was converted into a fictitious side-chain position. All assigned reference residues must match Q9BYT9. Insertions and frameshifts use only the upstream anchor or first changed residue.

[OBSERVED HUMAN GENETICS] Thirteen mapped ClinVar records carry aggregate pathogenic, likely pathogenic or combined labels. Six have multiple submitters with criteria and no conflict, three have single submitters with criteria and four lack assertion criteria. Two different nucleotide records encode G567R. The 12 distinct protein changes are I308L, W490C, R494W, E510K, G567R, I607F, N648D, N648S, S651N, A657T, S685G and K862N. These are database assertions for heterogeneous conditions. I308L is reported under generic inborn genetic diseases. None establishes a role in Alzheimer's disease.

[INFERRED PHYSICAL BOUND] The [combined catalog](results/catalog.csv) has **330 protein changes**, including 306 missense, 17 stops, three frameshifts, two deletions and two insertion anchors. The `P_LP` flag is restricted to aggregate clinical assertions. The `reported` flag covers 64 publication-linked or DYT24 entries including control observations. Publication status does not assign pathogenicity. The three variants identified in controls in [the German screening study](https://pubmed.ncbi.nlm.nih.gov/24151159/) are marked separately. The [original families](https://pubmed.ncbi.nlm.nih.gov/23200863/), [2024 review, Figure 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC10928356/), [2026 cohort](https://pmc.ncbi.nlm.nih.gov/articles/PMC13299146/) and [V569L case](https://pmc.ncbi.nlm.nih.gov/articles/PMC13771562/) are included.

[OBSERVED HUMAN GENETICS] Additional full-text cases include [P714L in chorea](https://pmc.ncbi.nlm.nih.gov/articles/PMC13243629/) with a co-occurring HTT repeat finding. The [Chinese cohort, Table S5](https://pmc-oa-opendata.s3.amazonaws.com/PMC13299146.1/genes-17-00703-s001.zip) identifies P443L in a chorea comparator and lists A45T, W257C, K583E and V416I among excluded cases. Their coding changes match ClinVar. These records do not establish ANO3 causation.

[INFERRED PHYSICAL BOUND] The [Italian siblings](https://www.sciencedirect.com/science/article/abs/pii/S1353802023001360) carry NM_001313726.1 c.1690C>G, mapped provisionally to c.1507C>G, L503V, on the shared canonical sequence by subtracting 183 coding bases. The [long coding sequence](https://www.ncbi.nlm.nih.gov/nuccore/NM_001313726.1) and [canonical coding sequence](https://www.ncbi.nlm.nih.gov/nuccore/NM_031418.4) match exactly from the corresponding CTT codon through termination.

[INFERRED PHYSICAL BOUND] **Coverage limit.** The frozen [PubMed search](data/pmids.json) covered ANO3, TMEM16C or DYT24 in title or abstract, with 130 articles and one book record. [Candidate tokens](data/pmid_scan.csv) include other genes and are never treated as validated variants automatically. The [curated links](data/published.csv) span 24 reports. Some reports omit substitutions in abstracts, and the 2024 review's Appendix 2 workbook could not be retrieved. Its Figure 3 was inspected directly. This is a complete audit of the saved ClinVar search and UniProt annotations, with a bounded literature extension. It cannot guarantee every published variant. [Unplaced and ambiguous labels](data/unplaced.csv) are retained separately. The longer transcript's M324V maps to canonical M263V via the shared tail.

## Measurement audit and reproduction

[INFERRED PHYSICAL BOUND] From the project directory, `python variants/run.py` checks [input hashes](data/manifest.csv), rebuilds the tables offline and preserves source labels. [fetch.py](fetch.py) is optional for acquiring database snapshots in a fresh copy. The curation and graphical inputs are frozen readings, with [original figure links and hashes](data/figure_sources.csv). The [tests](test_variants.py) check mapping, exclusions, label permutations, controls and figure calibration.

[INFERRED PHYSICAL BOUND] On the source rasters use vertical coordinates increasing downwards. Figure 5C maps 611→389 to 0→30%, Figure 5E maps 953→731 to 0→80%, and Figure 1B maps 646→499 to 0→600 nM. A two-pixel shift at fixed axes changes these readings by 0.27 percentage points, 0.72 points and 8.16 nM. The PI supplementary PDF uses vector bar edges with 395.28→131.64 points mapping to 0→10 arbitrary units. Figure 6D maps 439→289 to the printed 0→0.5 axis. Leave its ratio-versus-percent interpretation open. Treat its final S166L label as tentative S116L from the methods. Follow the methods and Figure 5 axes for A599D and S116L despite caption inconsistencies. Do not infer sampling precision from graphical precision. [PS coordinates](data/ps_pixels.csv) · [Other assays](data/physiology_pixels.csv) · [Electrical axes](data/currents_pixels.csv)

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

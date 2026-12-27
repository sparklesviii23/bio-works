# Mathematical Identifiability Limits, Clonal Expansion Bounds, and Within-Person Branch Dynamics in Long-Latency Adult Acute Myeloid Leukemia

**Author:** Pomirleanu Vlad-Andrei  
**Status:** **Partially Solved** *(Mathematical limits proved · Restricted hypotheses disproved · Underlying biological switch still open)*  
**Paper:** [paper/main.pdf](paper/main.pdf) ([LaTeX source](paper/main.tex))  
**Formal Proofs:** [proofs/Proofs.lean](proofs/Proofs.lean) ([axiom log](proofs/lean.log) — 9 Lean 4 theorems, 0 `sorry`, 0 custom axioms)  
**Data Provenance:** [DATA_SOURCES.md](DATA_SOURCES.md)

> **Verdict at a glance — What is solved, disproved, and still open:**
> - **Proved:** Bulk blood VAF sequencing alone cannot mathematically separate a collapsing healthy stem-cell pool from a mutant fitness switch (`same_vaf_iff`), nor can observable count paths separate continuous evolution from an irreversible hidden switch. Breaking the deadlock requires serial absolute healthy stem-cell abundance (or an independent coalescent clock) paired with lineage-resolved mutant tracking inside the same individuals (`clock_identifies`).
> - **Disproved:** (1) The assumption that a 50-year silent period followed by late-life takeover *mathematically requires* an age-65 biological switch (`constant_example`: `0.831%` VAF at age 50 → `52.35%` mutant fraction at age 70 under constant fitness); (2) non-expanding two-hit waiting models (algebraically capped at `3.25×` between ages 60–64 and 20–24 vs. `7.18×` in SEER); and (3) childhood acquisition alone as a standalone AML discriminator (`32/47` cases vs. `26/46` controls, $p = 0.405$; multi-driver lineage stacking is the discriminator at $p = 5.96 \times 10^{-8}$). This bounds the *mechanistic interpretation* of the 50-year paradox rather than contradicting the underlying empirical sequencing of Watson et al. (*Nature*, 2026).
> - **Still open:** Which specific biological mechanism triggers late-life transformation *in vivo*—no tested model (`M0`–`M4`) passes all four lifespan regimes simultaneously on current public data, and model ranking flips (`M2` → `M0`) under exact branching observation.

---

## Summary of the Paper

This study started from the **50-year childhood mutation mystery** highlighted by [Watson et al. (*Nature*, 2026)](https://www.nature.com/articles/s41586-026-11269-x): retrospective blood sequencing indicates that early hematopoietic driver mutations in adult acute myeloid leukemia (AML) often arise before age 20—more than 50 years before clinical diagnosis—while population AML incidence remains low until age 55 and rises steeply between ages 65 and 80. Four biological explanations are commonly proposed to explain this decades-long latency and sudden late-life surge: steady compound clonal growth (`M0`), contraction of the healthy stem-cell pool (`M1`), age-dependent gene-specific fitness change (`M2`), and wild-type background decline or cooperative acceleration (`M3`, `M4`).

This study tests all of these mechanisms jointly across public human cohorts paired with **9 machine-checked Lean 4 proofs** ([paper/main.pdf](paper/main.pdf)), asking what current human data can strictly rule out, what remains mathematically indistinguishable, and what future measurement is required to break the deadlock.

### Main Findings

1. **Childhood mutation alone does not separate future AML from healthy aging:** In matched UKCTOCS case–control reconstructions, an inferred driver before age 20 appears in **32/47 (68.1%)** cases versus **26/46 (56.5%)** controls ($p = 0.405$). The dominant discriminator is **multiple inferred drivers accumulating on the same clonal lineage** (**29/47 [61.7%]** vs. **4/46 [8.7%]**, $p = 5.96 \times 10^{-8}$).
2. **Non-expanding two-hit models are formally falsified:** Without clonal expansion, a constant-initiation, single-waiting-step model caps the AML incidence ratio between ages 60–64 and 20–24 at **3.25×**. Real SEER data show **7.18×** (violating the bound across all three historical SEER periods).
3. **A sudden age-65 switch is not mathematically required:** A formally verified Lean 4 counterexample (`constant_example`) demonstrates that a constant-fitness clone founded at age 10 can remain below 1% VAF (**0.831%**) at age 50 and still reach **52.35%** mutant cell fraction by age 70. Across three SEER periods, a smooth incidence rise consistently outperforms a forced doubling step at age 65.
4. **No single model passes all four lifespan regimes, and model ranking reverses with the observation model:** Under random-threshold detection, `M2` leads `M0` by 1.77 BIC points (`5882.65` vs. `5884.42`) while worsening SEER transfer (`0.485` vs. `0.300`). Under exact Yule branching, **the winner flips to `M0` by 4.89 BIC points** (`5876.33` vs. `5881.23`).
5. **Within-person clonal takeover is real, but bulk counts cannot separate continuous evolution from irreversible switching:** Single-cell comparisons confirm an approximately **629-fold** shift between competing *IDH1*-positive and *ASXL1*-mutant branches in the Miles study (`42/787 → 2,349/70`) and a **4.66-fold** shift over 0.7 years between double-mutant *TP53* and homozygous *JAK2* branches in GR006 (`34/20 → 341/43`, CD117 dominance `46.3% → 76.7%`). However, an explicit stochastic equivalence construction proves that continuous evolution and irreversible state switching can generate identical observable count paths.
6. **Decisive future measurement:** Proving `same_vaf_iff` and `clock_identifies` in Lean 4 establishes that breaking the degeneracy requires **serial absolute healthy stem-cell abundance (or an independent coalescent clock) paired with lineage-resolved mutant clone and cell-state measurements inside the same individuals**.

---

## Prior Field Contributions Built Upon

This analysis synthesizes and cross-tests public datasets, phylogenies, and evolutionary frameworks produced by the hematology and cancer-evolution community:

| Research Group / Resource | Landmark Study / Archive | What This Study Built Upon |
| :--- | :--- | :--- |
| **Blundell Lab & Cambridge / Sanger Collaborators** (Watson et al.) | [*Nature* 2026](https://www.nature.com/articles/s41586-026-11269-x) · [GitHub](https://github.com/the-blundell-lab/preAML_evolutionary_dynamics) · [Zenodo](https://zenodo.org/records/23197961) | UKCTOCS longitudinal pre-AML case–control calls, evolutionary reconstructions, and the 50-year childhood-origin framing |
| **Wellcome Sanger Institute / Cambridge** (Mitchell, Spencer Chapman, Williams, Nangalia, Campbell et al.) | [*Nature* 2022](https://www.nature.com/articles/s41586-022-04786-y) · [GitHub](https://github.com/emily-mitchell/normal_haematopoiesis) | Single-HSC whole-genome phylogenetic trees across the human lifespan documenting late-life clonal diversity collapse |
| **Wellcome Sanger Institute / SardiNIA** (Fabre, Vassiliou et al.) | [*Nature* 2022](https://www.nature.com/articles/s41586-022-04785-z) · [Figshare](https://figshare.com) | Longitudinal clonal hematopoiesis VAF trajectories and technical replicate noise benchmarks |
| **Bick Lab / Vanderbilt BioVU** (Mack, Pershad, Bick et al.) | [*Haematologica* 2024](https://doi.org/10.3324/haematol.2023.284304) · [GitHub](https://github.com/bicklab/mtp) | 892 longitudinal clonal hematopoiesis trajectories for cross-cohort fitness calibration |
| **Lothian Birth Cohorts (Edinburgh)** (Robertson et al.) | [GEO GSE178936](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE178936) | Serial late-life blood variant calls for longitudinal growth validation |
| **Memorial Sloan Kettering (MSK-CH)** (Bolton, Levine et al.) | [*Nature Genetics* 2020](https://doi.org/10.1038/s41588-020-00710-0) & [*Blood Advances* 2023](https://pmc.ncbi.nlm.nih.gov/articles/PMC10875331/) · cBioPortal | Large-scale clonal hematopoiesis prevalence, therapy exposure records, and AML progression outcomes |
| **University Health Network / EPIC** (Abelson, Dick et al.) | [*Nature* 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC6485381/) | Pre-diagnostic EPIC AML case–control variant tables |
| **MSK Single-Cell Leukemia Consortium** (Miles, Bowman, Levine et al.) | [*Nature* 2020](https://pubmed.ncbi.nlm.nih.gov/33116311/) | Single-cell DNA genotyping of competing intrapatient myeloid branches (~629-fold shift) |
| **Oxford MRC WIMM** (Rodriguez-Meira, Mead et al.) | [*Nature Genetics* 2023](https://doi.org/10.1038/s41588-023-01480-1) | Single-cell multi-omic tracking of *TP53* double-hit vs. *JAK2* clones and CD117 state shifts (GR006) |
| **Medical University of Graz** (Schulz et al.) | [*Annals of Hematology* 2015](https://doi.org/10.1007/s00277-014-2240-x) | Archived tissue tracing of a 64-bp *TP53* duplication ~20 years prior to therapy-related AML |
| **OHSU BeatAML 2.0 & TCGA-LAML** | cBioPortal (`aml_ohsu_2022`, `laml_tcga`) | Diagnostic adult AML mutation spectra, structural variants, and age distributions |
| **NCI SEER & CDC NCHS** | [SEER CSR 1975–2017](https://seer.cancer.gov/archive/csr/1975_2017/browse_csr.php?pageSEL=sect_13_table.13&sectionSEL=13) · NCHS NVSR 74(2) | Population-level AML age-specific incidence across three historical eras and US competing-mortality life tables |

Full file-level URLs and SHA-256 digests for every public input are recorded in [DATA_SOURCES.md](DATA_SOURCES.md).

---

## Visual Overview

### 1. Four Empirical Observations Across the Human Lifespan
![Four observations across the human lifespan](figures/dark/f1_dark.png)

### 2. Five-Model Competition and Observation-Model Reversal (M0–M4)
![Model ranking changes with the observation model](figures/dark/f2_dark.png)

### 3. Gene-Specific Longitudinal Growth and Cross-Sectional Prevalence
![Longitudinal growth and age-specific carrier prevalence](figures/dark/f3_dark.png)

### 4. Out-of-Sample Transfer from Clonal Hematopoiesis to AML Registries
![Transfer from clonal hematopoiesis to AML](figures/dark/f4_dark.png)

### 5. Within-Person Clonal Dominance, Multi-Driver Stacking, and Retrospective Validation Limits
![Within-person clonal dominance, multi-driver stacking, and retrospective validation limits](figures/dark/f6_dark.png)

### 6. Competing Mortality and Conditional Growth-Reduction Scenarios
![AML diagnosis by age 100 under sustained growth reduction](figures/dark/f5_dark.png)

---

## Folder Contents

| Path | Contents |
| :--- | :--- |
| `paper/main.pdf`, `paper/main.tex` | Unified 12-page manuscript and LaTeX source |
| `proofs/Proofs.lean`, `proofs/lean.log`, `proofs/check-lean.sh` | 9 machine-checked Lean 4 theorems and verified standard-axiom output |
| `code/` | Complete Python cohort, fitting, transfer, branching, sensitivity, mortality, figure, and test scripts |
| `results/` | Frozen calibration tables, BIC scorecards, Yule branching outputs, profile likelihoods, and `v8_extensions/` within-person & equivalence analyses |
| `figures/light/`, `figures/dark/` | All six publication figure pairs (`f1`–`f6`) in light (paper) and dark (README) themes |
| `DATA_SOURCES.md` | Complete provenance and public retrieval details for every cohort |
| `SHA256SUMS.txt` | Cryptographic integrity manifest for all tracked files in the study |

---

## Verification and Reproduction

```bash
# 1. Verify cryptographic SHA-256 integrity of all tracked files:
shasum -a 256 -c SHA256SUMS.txt

# 2. Verify all 9 Lean 4 theorems (requires Lean 4 + Mathlib workspace):
(cd proofs && ./check-lean.sh)

# 3. Recompile the LaTeX manuscript PDF:
(cd paper && tectonic main.tex)
```

*Note: This study contains research calculations on mathematical identifiability and is not intended for individual clinical risk estimation or treatment decisions.*

---

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

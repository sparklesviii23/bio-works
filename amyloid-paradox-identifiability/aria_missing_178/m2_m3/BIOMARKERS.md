# Do human immune and clearance markers settle the question?

[INFERRED BOUND] **A useful marker must change at the right time, in a relevant compartment, and distinguish one process from the other.** ARIA-E denotes edema or effusion. ARIA-H denotes hemorrhagic imaging findings. The pathology tag below includes nonrandomized human biospecimens and imaging. These cohorts were not assigned to a mechanistic intervention.

## 1. The complement signal comes mostly from a different outcome

[OBSERVED HUMAN PATHOLOGY] [Byeon et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC13550506/) studied 62 people starting lecanemab. Seven developed ARIA. Six had ARIA-H alone and **one** had ARIA-E. The multivariable Firth model gave an odds ratio of 0.437 per standard deviation of baseline plasma C3 for any ARIA (95% interval 0.149–0.968, uncorrected P = 0.040). For C1q it gave 1.133 (0.484–2.064, P = 0.672). See [Tables S4–S5](https://pmc-oa-opendata.s3.amazonaws.com/PMC13550506.1/TRC2-12-e70313-s002.pdf).

[OBSERVED HUMAN PATHOLOGY] Higher baseline C1q was associated with less PET removal at 26 weeks in the 34-person paired cohort (parsimonious model β = −6.86 CL per SD, 95% interval −12.19 to −3.06). All three ARIA cases in that cohort had mild ARIA-H. The single edema case had not reached the efficacy endpoint by cutoff. Changes in circulating C1q and C3 did not yield a clear longitudinal signal. [Results and Fig. 4](https://pmc.ncbi.nlm.nih.gov/articles/PMC13550506/)

[INFERRED BOUND] **Zero edema cases had the paired PET endpoint in this analysis.** There is no within-cohort comparison of plaque change in cases with edema versus controls. Combining the C3 and C1q coefficients as a mediation analysis would mix outcomes, analytes and samples. Baseline total C3 could reflect susceptibility, synthesis or consumption. It cannot time a local complement burst after antibody exposure.

## 2. A donor-level check on the CD8 findings

[OBSERVED HUMAN PATHOLOGY] [Johnson et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12960807/) compared three matched pairs receiving lecanemab. The cases had edema alone, hemorrhagic findings alone and both. Blood was drawn before an infusion. The study also reported clonal and transcriptional changes in terminally differentiated effector memory CD8 cells re-expressing CD45RA (TEMRA). [INFERRED BOUND] A pre-infusion draw during treatment does not itself document a pre-lesion sample.

[OBSERVED HUMAN PATHOLOGY] In the [source workbook](https://pmc-oa-opendata.s3.amazonaws.com/PMC12960807.1/41467_2026_68921_MOESM4_ESM.xlsx), sheet “Fig1 i j”, columns G–J, we used patient, case status, subset and recovered cell count. Fig. 1i shows the three pair phenotypes and Fig. 1j the linking lines. [Six input rows](data/cd8.csv) contain recovered effector memory (TEM), TEMRA, four explicitly labeled CD8 subsets and the entire T-cell panel. The four labels are Naive CD8, TRM CD8, TEM CD8 and TEMRA CD8. The sum of donor T-cell panel sizes is 65,481.

| [INFERRED BOUND] Equal donor weights | Controls | Cases | Pairs higher in cases |
|---|---:|---:|---:|
| TEM cells recovered per donor | 646 | 1,010 | 3/3 |
| TEM divided by all T cells | 6.74% | 8.74% | 3/3 |
| TEM divided by four CD8 subsets | 39.03% | 25.13% | 0/3 |
| TEMRA divided by four CD8 subsets | 33.86% | 52.59% | 3/3 |

![Matched cell counts and proportions](figures/paired.png)

[INFERRED BOUND] The TEM comparison changes direction with the denominator. The TEMRA proportion rises in all three pairs, barely in the edema-only pair (60.69% to 60.70%, rounded). These comparisons measure composition and cell recovery. They cannot establish an increase or decrease in cells per milliliter of blood. Differences in isolation, sequencing recovery and the size of the CD8 compartment matter. The reanalysis covers Fig. 1 cell composition only. It does not retest clonality, gene expression or metabolites.

[INFERRED BOUND] A paired t test on TEM counts gives P = 0.02336, matching the published value to rounding. For an alternative exact test under independent exchangeable pair labels or symmetric differences, enumerate all 2ⁿ sign choices and count absolute means at least as large as observed. The smallest two-sided probability is 2/8 = 0.25, reached here. Restricting to the two edema pairs gives 2/4 = 0.50. These tests make different assumptions. A small parametric P with three pairs is sensitive to the assumed distribution. The unit of biological replication is the donor pair. See [all calculations](results/cd8_paired.csv).

[INFERRED BOUND] This is evidence for an immune phenotype worth investigating. It does not discriminate Fc-triggered initiation, a secondary response to trapped protein or leakage, and a pre-existing immune phenotype. Peripheral T cells and brain-resident perivascular effector cells are distinct measurements.

## 3. Other clinically collected blood, PET and CSF

[OBSERVED HUMAN PATHOLOGY] [Schwartz et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC13627248/) compared 15 people with any ARIA and 45 without. Excluding one sample drawn 78 days before detection, the preceding samples were on average 11.2 ± 8.7 days before diagnosis. Plasma neurofilament light and GFAP showed no significant preceding change. [INFERRED BOUND] Sparse measurements of neuronal or astroglial injury could miss either a short immune event or an outflow deficit. This result cannot falsify M2.

[OBSERVED HUMAN PATHOLOGY] [Agosta et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC13650514/) analyzed 31 courses in 30 people selected after at least four infusions. ARIA-E occurred in 4/13 courses with disproportionately high occipital amyloid versus 0/18 others (reported Fisher P = 0.055). All four events involved posterior regions. [INFERRED BOUND] A spatially vulnerable substrate could influence deposition, immune recognition and drainage. Selection, repeated participation and only four events limit specificity. Regional PET does not separate vascular from parenchymal material.

[OBSERVED HUMAN PATHOLOGY] In the [Naeshiro case](https://pmc.ncbi.nlm.nih.gov/articles/PMC13106718/), lumbar Aβ40 fell from 16,486 to 11,572 pg/mL during the episode while the Aβ42/40 ratio rose. See [the full time course](PATHOLOGY.md). [INFERRED BOUND] Suppose a downstream measurement were proportional to local load times an effective delivery factor. The observed ratio is 0.702. A local load ratio of 0.702 with unchanged delivery, or a doubling with delivery 0.351 of baseline, gives the same observation. This example only demonstrates ambiguity of a concentration. It estimates neither human transport nor the local load. Distinguish free and bound analyte, upstream retention and downstream outflow.

[INFERRED BOUND] Earlier scans and postmortem tissue add complementary information. The [pathology audit](PATHOLOGY.md) separates pretreatment susceptibility, observations at detection and later lesions. The [FDA audit](FDA.md) documents a four-hour peripheral lymphocyte response and the change to pre-infusion sampling that prevents estimating adaptation on subsequent exposures.

## 4. Within the same brain

[OBSERVED HUMAN PATHOLOGY] In a [five-person regional comparison](https://pubmed.ncbi.nlm.nih.gov/41260674/) after moderate or severe ARIA-E, four participants showed a significantly larger PET decrease in previously affected regions than elsewhere. A separate [same-day PET and MRI case](https://pmc.ncbi.nlm.nih.gov/articles/PMC12851600/) after sequential lecanemab and donanemab showed especially low uptake in the affected cortex and reduced nonspecific white matter uptake nearby.

[INFERRED BOUND] Within-brain comparisons remove much variation in systemic exposure and genotype. Even so, a local change observed at detection or after resolution could be a cause, a consequence of injury, altered perfusion or tracer access, or some combination. The five-person report describes within-person significance in four patients. It does not provide a five-observation test of a causal pathway. An archive analysis should define the future lesion and matched unaffected regions on MRI, register earlier PET blindly, and evaluate changes finalized before the last negative MRI. A repeat analysis excluding the edema interval can reveal how much apparent clearance depends on the lesion itself.

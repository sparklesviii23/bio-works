# RNA evidence and model boundaries

## How the GitHub work changed this analysis

I used the model distinctions in the user's repositories to decide which inferences are justified by each measurement. The review was of repository documentation and the reported scope of the results. I did not independently verify every Lean development, re-run the Eterna puzzles, or certify a general theorem.

| Source reviewed | Relevant distinction | Consequence for this study |
|---|---|---|
| [General-k work](https://github.com/sparklesviii23/solved-conjectures/tree/c09e766e09e7ff32a467ce7f78b98c81ce4a883c/research/rna-general-k) | The proposed inverse-folding result concerns maximum noncrossing Watson-Crick pair count, specified forbidden motifs and maximal-helix restrictions. | There is no logical transfer to abundance, actual folding occupancy or modified transcript kinetics. |
| [Certified Turner thermodynamics](https://github.com/sparklesviii23/bio-works/tree/8380bc3acfd8b7cf497b98d9348aff48bda45931/turner-designability) | Models lock a parameter set, temperature, dangle rule and integer energy convention. | A different engine or parameterization would need a new test. Neither intensity nor RNA counts supply nearest-neighbor free energies. |
| [Canonical designability and occupancy](https://github.com/sparklesviii23/bio-works/tree/8380bc3acfd8b7cf497b98d9348aff48bda45931/rna-canonical-occupancy-folding) | A minimum, a unique minimum and high ensemble occupancy are different statements. | Site-level deletion rates and mixed molecules require a separate observation model and joint-state bounds. |
| [Modified bases and knots](https://github.com/sparklesviii23/bio-works/tree/8380bc3acfd8b7cf497b98d9348aff48bda45931/rna-mod-and-knots) | Pseudouridine, other modifications, noncanonical interactions and crossing topologies change the supported model. | A base-specific term cannot be assumed from a gene symbol or the mapping of a candidate site. |
| [Eterna version comparisons](https://github.com/sparklesviii23/eterna-v1-hard-puzzles) | Vienna 1.8.5 witnesses and 2.6.4 Turner 2004 exclusions can refer to different optimization problems. | I recorded assay and transformation versions, retained ambiguous labels as aliases and treated software agreement as model-specific. |

The pinned bio-works revision is 8380bc3a. The general-k revision is c09e766e. The Eterna README blob inspected starts 49b69036. The separate `rna-tier1-frontiers` entry redirects to the canonical occupancy work. Its redirect is not an additional independent result.

## Human lung modification data

[GSE335339](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE335339) has 65,736 candidate rows and two channels for each of five PH and five control specimens. The workbook sheets align on chromosome, position, strand and type. The analysis checks agreement of sample-specific gap columns with the group summaries. The processed channel is labeled Treat in the assay. That name does not indicate clinical treatment.

Many reported fitted fractions lie outside [0,1] and some depth values are zero. We did not truncate fitted values into apparent occupancies. For each person i and site s with positive counts of opportunity in each channel, use

    dᵢₛ = processed gaps / processed depth − input gaps / input depth.

This can be negative. It is an assay contrast. The allele, transcript isoform, neighboring modifications, RNA abundance, chemistry and detection efficiency can all affect its interpretation. No claim follows that d equals the fraction of molecules modified.

### Site-specific and aggregate tests

All ten people have nonzero measurements in both channels at 11 TGFBI rows. Nine are labeled 3′ UTR and two 5′ UTR. Each exact statistic permutes five PH labels among ten people, with both assay channels and all sites kept together. There are 252 possible assignments. Under exchangeability, two-sided resolution for an untied extreme is 2/252. Label exchangeability may fail with different ascertainment or technical background.

- Four sites have nominal p<0.05. The smallest BH value over all eleven is 0.109 and the maximum-statistic result is 0.175. No individual TGFBI site reaches the corrected criterion.
- The exploratory equal-site mean is 0.07255 in PH and 0.00420 in controls. Difference +0.06836, p=0.00794. Its input-only contrast is −0.00884, p=0.0397. Ignoring the input would miss part of the contrast.
- Leaving out one site at a time gives a minimum difference of +0.05817 and a largest exact p of 0.02381. A per-person pooled gap/depth comparison gives +0.04465 and fixed harmonic depth weights give +0.06440. Restricting to the three sites with minimum depth five in both channels yields +0.04714, p=0.06349. No site has minimum depth ten. These comparisons reuse people and do not provide independent validation.
- Mean shrinkage toward each label-blind pooled site rate reduces the size of the contrast. With an illustrative weight of 50 pseudo-observations it is +0.0129. The difference remains rank-separated in this small sample. The magnitude relies on the estimator.
- The processed channel has 709 total read opportunities at these sites in cases and 426 in controls. Equal-depth conditional thinning retains a positive contrast in 98.55% of draws and nominal p<0.05 in 38.9%. Of 20,000 region- and depth-matched site sets, 1.435% reach the same signed contrast. A set of nearby sites in one transcript can have different dependence than random sites elsewhere.
- Conditioning on each site and channel's total gaps and individual depths, a hypergeometric reassignment gives p≈0.00343 under the stronger null of exchangeable read opportunities. Correlation among reads, people and sites makes this a sensitivity check. Resampling the ten people by group, keeping all channels together, gives a descriptive bootstrap interval +0.0443 to +0.0935. Both approaches ignore study selection and systematic error.
- The global calculation sees a contrast in the mean squared standardized differences with p=0.00794. On 41,469 complete candidate rows no individual BH hit was recovered. ATP5F1E row 49263 has a maximum-statistic p of 0.087 over the full comparison and 0.024 at minimum depth five or ten. HLA-DRA row 25921 reaches 0.040 at depth 20. These are exploratory workbook row labels. Searching several coverage thresholds is itself a selection operation. The candidate universe was already selected upstream.

A minimal group-calibration model is Δd=κ Δq+b with common positive sensitivity κ and differential error b. Knowing |b|≤e confines Δq to [(Δd−e)/κ,(Δd+e)/κ] intersected with [−1,1]. For the point estimate, sign is protected only when e<0.06836. Processing differences of unknown size could account for it. No calibrated κ or acceptable e is supplied by these files. The interval addresses calibration uncertainty conditional on the point estimate, not sampling or post-selection uncertainty.

Related expression evidence remains separate. [GSE335228](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE335228) comprises six PF-PH and control donor profiles after pseudobulking 61,509 cells. The PUS7 and TGFBI abundance contrasts were not decisive. Abundance in another population cannot establish enzymatic activity or occupancy in these specimens.

## Even exact marginals do not specify a folded ensemble

Suppose, more favorably, that three modification probabilities were measured exactly for the same transcript population. Let x run over all eight binary modification patterns and let πₓ denote their unknown frequencies. Constraints are πₓ≥0, Σπₓ=1 and Σxᵢπₓ=pᵢ for each i. The sharp range of any assumed per-pattern quantity f(x) follows by minimizing and maximizing Σ f(x)πₓ under these constraints. The dual asks for the best affine lower and upper envelopes of f on the cube.

If p₁=p₂=p₃=0.5, the probability of at least one modification ranges from 0.5 to 1, and all three from 0 to 0.5. Assuming independence would return 0.875 and 0.125. The artificial two-state example f=1/[1+exp(2−4x₁x₂+1.5x₃)] gives 0.0743 to 0.4551 at the same marginals. Its independent value is 0.2436. This is a dimensionless demonstration of nonadditivity, with no TGFBI sequence or energy assignment. The analytic any/all bounds also cross-check the numerical linear programs.

Thus there are two separate inverse problems. Calibrated marginal occupancy must first be recovered from assay observations. Molecular co-occurrence and state-specific structure would still be needed to infer an ensemble from those marginals. A minimum-energy solution, even if uniquely certified, does not supply either missing quantity. Running a folding engine or a generative model on a selected isoform would silently add information the experiment did not provide.

## Blood miRNA labels and whole-transcript results

[GSE325715](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE325715) provides 146 mRNA records. A suffix discrepancy leaves 145 literal matches for the primary test. [GSE325416](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE325416) gives 142 small-RNA profiles, with 141 literal cross-assay matches and agreement on group and recorded sex. This identifier match cannot establish identical aliquots or pressure measurements.

Of 240 expressed mature-miRNA labels, 43 pass BH without adjustment for sample covariates and three after inclusion of batch and sex. Two of those three, hsa-miR-550a-3p and hsa-miR-550b-2-5p, have exactly the same count in every record. That observation does not establish sequence identity or independent biological confirmation. Collapsing identical vectors leaves 233 distinct profiles. Two pass the adjusted comparison over all samples. Only one passes in 65 people from overlapping batches, with coefficient −0.748 and q≈0.0283. A conditional sensitivity keeps 64 people in five strata supporting both groups, permutes labels within batch and sex 25,000 times and gets a maximum-statistic p≈0.0186 and BH q≈0.0652 for the miR-550 profile. Different correction methods answer different questions.

No tested partial correlation with BMPR2 passes BH across the matched profiles. A separate [multicenter report](https://pmc.ncbi.nlm.nih.gov/articles/PMC13617594/) found lower blood BMPR2 across several PH groups. That study used distinct patient groups and a different assay. A null result in the valvular comparison does not contradict all reports of BMPR2 variation. No miRNA target, direct regulatory action or trafficking route is verified here.

## Files

The full workflow is in `src/pseudouridine.py`, `src/psi_stress.py`, `src/rna_sensitivity.py`, `src/valve.py`, `src/valve_stress.py` and `src/lung_ext.py`. Table families are `psi_*`, `rna_joints.csv`, `valve_*` and `sc335228_*`. The paired assay analysis exports aggregate results only. The numeric examples are calculations from recorded observations or explicitly hypothetical state probabilities.


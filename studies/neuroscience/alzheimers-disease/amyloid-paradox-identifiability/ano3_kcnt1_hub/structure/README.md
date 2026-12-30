# Part 1 · What the structures can distinguish

**[INFERRED PHYSICAL BOUND] Takeaway — Reaching the cell surface helps explain why one form of ANO3 gives a weak signal. Two forms reach the surface equally well and still differ twofold. No available structure puts KCNT1 at the switch.**

| Evidence | Claim under test | Decision |
|---|---|---|
| [INFERRED PHYSICAL BOUND] | Different groove sequences explain the three human forms | Ruled out for these constructs. Their last 835 amino acids are identical. |
| [INFERRED PHYSICAL BOUND] | Delivery to the membrane alone explains lipid exposure | Fails the equal-surface comparison and the fluorescent tag challenge. |
| [IN-SILICO SIMULATION] | Disease-associated sites cluster specifically at the gate | A strong unadjusted association weakens under matched sampling. |
| [INFERRED PHYSICAL BOUND] | One protein interface explains both functions | An interaction is supported in experimental systems. The contact residues and coupling to PS remain unidentified. |

## The informative contrasts come from keeping the groove fixed

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] [Kim et al., Figures 2–4](https://pmc.ncbi.nlm.nih.gov/articles/PMC9611045/) report ionophore-stimulated Annexin readouts and relative surface-to-total immunoblot ratios in 293T cells. The surface ratio is a normalized band-intensity measure and may exceed one. It is not a probability. The [transcribed measurements](data/isoform_ps.csv) preserve the discrepancy between 2.8% in the main comparison and 2.3% in a later sentence. The protein tagged with GFP and the untagged construct used different expression markers.

| [OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] Human ANO3 | RefSeq | Relative surface ratio | PS-positive cells | GFP surface ratio | GFP PS-positive cells |
|---|---|---:|---:|---:|---:|
| Long, form 1 | [NP_001300655.1](https://www.ncbi.nlm.nih.gov/protein/NP_001300655.1) | 0.46 | 23.5% | 1.63 | 2.2% |
| Intermediate, form 2 | [NP_113606.2](https://www.ncbi.nlm.nih.gov/protein/NP_113606.2) | 0.10 | 2.8% | 0.52 | 0.9% |
| Short, form 3 | [NP_001300656.1](https://www.ncbi.nlm.nih.gov/protein/NP_001300656.1) | 0.45 | 10.3% | 0.52 | Missing |

[INFERRED PHYSICAL BOUND] [Sequence comparison](results/isoforms.csv) identifies form 2 as canonical [Q9BYT9](https://www.uniprot.org/uniprotkb/Q9BYT9/entry). Form 1 replaces the first 15 canonical residues with 76 residues. Form 3 starts at canonical M147. Distances are available only for modeled canonical sites. We assign no coordinates to the extra residues. All three share the gate, both calcium-associated neighborhoods, the intracellular loop tested by Shroff and the C terminus. This rules out a difference in the primary sequence of those sites as the cause of the split.

[INFERRED PHYSICAL BOUND] Relative to form 2, the long and short forms reached approximately 4.6 and 4.5 times the surface signal. Under a proportional activity model, dividing PS percentage by that signal gives 51.1, 28.0 and 22.9. The 1-to-3 contrast remains **2.23-fold**. Those ratios mix separate assays and unknown expression distributions. They do not measure lipid turnover per molecule. Any deterministic nondecreasing function of the reported surface ratio alone fails when GFP is included. For both measured forms, higher surface signal accompanied lower PS.

[IN-SILICO SIMULATION] A common groove predicts a constant response. A competing delivery model uses PS percentage = b × surface ratio. A saturating alternative uses 100(1−exp(−b × surface ratio)). Fit a mean or a slope through zero, using −log(1−PS/100) for the saturating alternative. Withhold one untagged construct at a time, then fit all three and predict the two GFP constructs. [Root mean square errors](results/isoform_tests.csv) in percentage points are 12.84, 10.26 and 10.31 for untagged holdouts and 10.67, 43.18 and 35.53 for GFP. Changing 2.8 to 2.3 did not reverse the result. Three untagged points cannot validate a trafficking law. [Predictions](results/isoform_predictions.csv)

[INFERRED PHYSICAL BOUND] Candidate [arginine retention signals](https://journals.physiology.org/doi/full/10.1152/physrev.00041.2011) and [diacidic export signals](https://pubmed.ncbi.nlm.nih.gov/10336500/) provide another check. Across predicted cytoplasmic segments, exact RxR counts were 5/5/4, DxE counts 1/1/1. Neither terminal KKxx nor KxKxx occurred. The RSR motif at canonical 123 also appears in form 1 at 184. It cannot uniquely distinguish low surface delivery. R494W disrupts the candidate RRR at 492, without establishing an ER phenotype. [Sequence matches](results/motifs.csv) require tests of accessibility and trafficking.

[IN-SILICO SIMULATION] Among 2,000 composition-preserving shuffles of the 207- and 146-residue prefixes before the common 835 residues, the one-sided probabilities of at least one RxR were 0.203 and 0.131. No analogous prefix exists for form 3. The canonical R123 model confidence is only 27.48. A specific 3D packing explanation based on that coordinate is unsupported. [Motif controls](results/shuffled_motifs.csv)

## Variants with an actual lipid readout

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] A [separate HEK experiment](https://pmc.ncbi.nlm.nih.gov/articles/PMC11707858/) tested four disease-associated substitutions. Basal Annexin positivity increased for V561L, A599D and S651N. S116L lacked that increase. The [extracted Figure 5 measurements](../variants/results/ps.csv) use the A599D label despite an inconsistent A599N in a sentence. V561L and S651N also showed propidium iodide uptake. Membrane integrity can confound this assay. The [current measurements](../variants/results/currents.csv) in the same paper showed no clear difference in pharmacological activation of SLO2 with V561L or S651N. That comparison cannot exclude a change in sodium sensitivity.

| [IN-SILICO SIMULATION] Position in wild-type ANO3 | Local confidence | Region | Nearest gate atom | Gate side chains only | Acidic pocket |
|---|---:|---|---:|---:|---:|
| V561 | 93.06 | TM3 | 5.71 Å | 8.10 Å | 16.50 Å |
| A599 | 86.56 | TM4 | 4.95 Å | 9.73 Å | 20.02 Å |
| S651 | 91.94 | TM5 | 3.59 Å | 7.61 Å | 14.82 Å |
| S116 | 24.84 | N terminus | 41.70 Å | 43.30 Å | 28.91 Å |

[IN-SILICO SIMULATION] The three high-basal sites sit near the predicted inner gate. The one negative comparator lies in a poorly modeled tail. Excluding that site leaves **no negative comparator**. Its distance is shown for audit only. Several unrelated proximity measures make the same three-versus-one split. With all 24 assignments of four observed values, the most favorable one-sided binary p is 0.25. For the ordinal comparison, the best raw p across 14 metrics is 0.083, adjusted q = 0.194. This does not distinguish an altered gate from membrane location, calcium regulation or damage. [Positions](results/ps_positions.csv) · [Permutation tests](results/ps_tests.csv)

[INFERRED PHYSICAL BOUND] The disease-substitution and splice-form experiments answer different questions. S651N is on TM5, A599D on TM4. Sequence identity of the three splice forms’ grooves cannot be assumed for every point substitution. The assays also use different stimulation and expression conditions.

## The broader human variant map

[OBSERVED HUMAN GENETICS] The [curated catalog](../variants/results/catalog.csv) contains 330 distinct protein changes, including 306 missense changes and 24 stops, frameshifts, insertions or deletions. Twelve changes have a pathogenic or likely pathogenic label, spanning 11 missense sites. These labels concern reported clinical phenotypes. They do not indicate Alzheimer risk or the direction of PS change.

[IN-SILICO SIMULATION] All 330 supplied canonical positions passed reference-letter checks. The [full distance table](results/variants.csv) reports coordinates of the wild-type position, including the anchor for length changes. It does not model an altered or truncated chain. Of 330 rows, 102 were below local confidence 70, including 73 below 50. Every KCNT1 interface distance remains explicitly missing because no residue-resolved interface was verified.

[IN-SILICO SIMULATION] Across 260 distinct missense positions, median distance to the groove was 7.78 Å for the 11 labeled sites and 23.40 Å for others. Uniform position sampling gives one-sided p = 0.00220, BH q = 0.01980. Matching on transmembrane location and confidence changes that to **p = 0.13015, q = 0.71128**. For the gate, raw p changes from 0.0046 to 0.1960. ClinVar-only background gives matched groove p = 0.11780. Disease labels tend to occur in well-modeled membrane regions. The data cannot establish preferential localization specifically at the gate beyond those features. [Comparison table](results/proximity.csv)

[INFERRED PHYSICAL BOUND] The matched test asks a narrower question. Matching might remove part of a genuine membrane association and does not address clinical ascertainment or functional evidence used in variant classification. Other positions include uncertain variants and cannot serve as confirmed healthy controls.

## Which contacts have actually been observed?

[OBSERVED HUMAN SINGLE-CELL/TISSUE] The [Shroff et al. preprint](https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/) reports clustering of an ANO3 loop fusion with ITPR1. [Supplementary Table 14](https://pmc-oa-opendata.s3.amazonaws.com/PMC13344984.1/media-1.xlsx) distinguishes a 55-residue modeling segment from the experimental construct. Its tested peptide and independent translation of the listed DNA both give **62 residues**. The first seven are IWATVFL. The reported modeled chain confidence for the ITPR1 interaction was low (ipTM 0.20). The study also used human N-terminal V5 and mouse C-terminal FLAG/GFP11 tags for localization.

[INFERRED PHYSICAL BOUND] The 55-residue segment maps to 488–542 and the tested segment to 481–542. W490C, R494W and E510K all map within the narrower segment. In [Table 13](results/icl_fields.csv), the estimated fraction of ITPR1 complexed with its partner (column J), averaging within date and weighting the two dates equally, was 14.06% for the ANO3 fusion, 6.61% for the ANO1 fusion and 6.26% for GFP. ANO3 exceeded both controls on each date. There are 16 fields and only one well identifier per construct per date. Identifiers repeat between dates and do not establish independent biological replication. This tests proximity to **ITPR1**, not a KCNT1 contact. [Construct map](results/shroff_domains.csv) · [Block means](results/icl_blocks.csv)

[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL] [Huang et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC4034143/) found co-immunoprecipitation in rat tissue and in transfected cells. The latter used mouse ANO3 with N-terminal HA and C-terminal GFP plus mouse Slack. The rat knockout, the tagged constructs and human localization tags are distinct perturbations. None provides a human point-mutant contact map. [Bushell et al.](https://pubmed.ncbi.nlm.nih.gov/31477691/) studied TMEM16K, encoded by ANO10. Those structures cannot supply ANO3 substitutions.

[OBSERVED 3D STRUCTURE] Six human KCNT1 structures were retrieved from the [Zhang et al. series](https://pubmed.ncbi.nlm.nih.gov/37494189/), [8HIR](https://www.rcsb.org/structure/8HIR), [8HK6](https://www.rcsb.org/structure/8HK6), [8HKF](https://www.rcsb.org/structure/8HKF), [8HKK](https://www.rcsb.org/structure/8HKK), [8HKM](https://www.rcsb.org/structure/8HKM) and [8HKQ](https://www.rcsb.org/structure/8HKQ). All four chains’ deposited sequences match [Q5JUK3-3](https://www.uniprot.org/uniprotkb/Q5JUK3/entry), length 1,235. The local M354 segment maps to M335 in canonical Q5JUK3. Across the structures, the opposite M354 Cα distance spans 16.75–19.46 Å. Opposing side-chain minima span 9.26–16.30 Å. Neither quantity is a solvent-corrected open-pore diameter. Drug-bound and unbound structures are both included.

[OBSERVED 3D STRUCTURE] For [chicken Slo2.2](https://pmc.ncbi.nlm.nih.gov/articles/PMC5382815/), the equivalent M333 opposing Cα distance changes from 18.68 Å in closed [5U76](https://www.rcsb.org/structure/5U76) to 30.62 Å in open [5U70](https://www.rcsb.org/structure/5U70). Full tetramers were reconstructed with the four deposited biological assembly transforms. At each level the opposite subunit is the farthest Cα, verified reciprocally. The [KCNT1 table](results/kcnt1.csv) averages both opposite pairs. ANO3 is absent from all eight coordinate sets.

[OBSERVED 3D STRUCTURE] In mouse ANO6 the inner F518–I612 side-chain separation grows from 4.50 Å in calcium-bound closed [9O1M](https://www.rcsb.org/structure/9O1M) to 13.78 Å in active [9O1N](https://www.rcsb.org/structure/9O1N). A separate calcium ion, chain A 1003, sits by TM2 and TM10. Oxygen atoms of E395, S854, I857 and D859 are 2.37–2.39 Å from this ion in 9O1M. [Gate](results/ano_gates.csv) · [Atom contacts](results/ano_sites.csv)

[IN-SILICO SIMULATION] Human ANO6 and ANO3 predicted monomers give homologous gaps of 7.03 and 5.06 Å. ANO3 preserves the five principal acidic site identities and has F604/L649/I698 at the [triad positions](https://pubmed.ncbi.nlm.nih.gov/31015464/). The auxiliary pocket aligns to E488, A932, I935 and D937. The aligned alanine corresponds to a backbone oxygen contact in mouse ANO6. W490 and R494 are 3.34 and 6.32 Å from the nearest heavy atom of this auxiliary set. A hinge proxy F700 aligns to mouse G614. The glycine identity is lost, so an identical bending mechanism is uncertain. Distances are compatible with several hypotheses. They cannot establish transport, protein binding or allosteric energy.

## Reproduction and safeguards

[INFERRED PHYSICAL BOUND] After regenerating the variant catalog and measurements, run `python structure/run.py` from the project directory. [sources.csv](sources.csv) contains URLs, archive offsets, accessions, analyzed chains, byte counts and SHA-256 values for the 24 local inputs including 12 complete coordinate files. [structure_sources.py](structure_sources.py) optionally refreshes downloadable inputs and checks them against the frozen manifest. [AlphaFold DB](https://alphafold.ebi.ac.uk/) predictions, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), were extracted directly from the [human v6 proteome archive](https://ftp.ebi.ac.uk/pub/databases/alphafold/latest/UP000005640_9606_HUMAN_v6.tar) using byte offsets to compressed members. [atoms.py](atoms.py) adapts the previous channel parser and global BLOSUM62 alignment with gap cost 11 + length − 1. Browser traces show resolved Cα atoms of chain A and prediction confidence where available.

[IN-SILICO SIMULATION] Map mouse ANO6 windows 302–322, 377–397, 457–477, 511–531, 553–573, 603–622, 665–681, 687–706, 724–744, 838–858 by global alignment. Boundaries approximate helix cores. ANO3 lining selection uses a 5.5 Å side-chain cutoff around centroids of three-residue windows centered at 606+u, 649−u and 699+u for u from −8 to 9, following the prior detector. The three helices’ selection windows are 597–617, 639–659 and 689–718. [Target definitions](results/targets.csv) and [every residue](results/residues.csv) are supplied. Distances minimize over all modeled heavy atoms between residue and target set. Values near 1.33 Å can arise from an adjacent peptide bond. Sensitivity analyses use side chains only, with Cα for glycine. Zero indicates membership.

[IN-SILICO SIMULATION] A solvent exposure proxy uses a 1.4 Å probe and 128 equal-area spiral points per atom. C, S, N and O radii are 1.70, 1.80, 1.55 and 1.52 Å. The N- and C-terminal cytoplasmic and transmembrane surface sets require pLDDT ≥70 and exposed area ≥20 Å², repeated at ≥40 Å². They ignore lipids, oligomerization and partner occupancy. These sets define many possible surfaces. Arbitrarily placing the two unbound proteins together would manufacture an interface. No such placement was used.

[IN-SILICO SIMULATION] Collapse missense changes by position, keeping a positive label if any substitution was marked pathogenic or likely pathogenic. Compare mean distance ranks to 19,999 random sets without replacement, seed 55041. The matched null fixes counts in the four strata of helix versus other and pLDDT ≥70 versus lower. Use plus-one one-sided p-values for closer-than-random sites. BH-adjust separately for nine main distances and five sensitivity measures within each background and matching scheme, with combined correction also reported. The four-mutant analysis ranks basal PS versus negative distance across all 24 permutations with ties, and separately compares each high site against the single site below WT. Site selection, uncertain disease labels, membrane integrity and the lack of disease-matched human synapse assays limit extrapolation.

[INFERRED PHYSICAL BOUND] The most informative matched comparison would measure **untagged surface abundance, local calcium, sodium-dependent Slack current, viability and surface PS in the same human neuron preparations**. A residual form 1 versus form 3 PS difference at matched abundance, calcium and current would require a local determinant beyond delivery and electrical braking. A tag-only change in the measured PS signal would require an independent lipid readout.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

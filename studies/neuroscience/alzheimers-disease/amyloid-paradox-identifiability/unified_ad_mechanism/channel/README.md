# Module 1 · Calcium sensing, lipid movement and tau

**[INFERRED PHYSICAL BOUND] Takeaway — ANO3 has the parts expected for calcium sensing. Their presence cannot tell us whether the protein moves the lipid itself. Where the protein reaches the membrane and which shape it adopts matter.**

| Evidence | Decision | Discriminating measurement |
|---|---|---|
| [INFERRED PHYSICAL BOUND] | An acidic pocket alone predicts scrambling incorrectly in the ANO1 control. | Compare lipid movement in purified, matched-density ANO3 and ANO6 membranes and a channel-only control. |
| [INFERRED PHYSICAL BOUND] | Calcium-bound TMEM16F can have either a narrow or a widened gate. A single predicted model gives no open-state probability. | Measure both conformational occupancy and lipid flux under the same conditions. |
| [INFERRED PHYSICAL BOUND] | Tau sequence differences between species cannot by themselves explain a disagreement between experiments both using human tau. | Cross host species with human tau form and sample electrical and structural responses at both times. |

## A useful counterexample inside ANO3 itself

[OBSERVED HUMAN SINGLE-CELL/TISSUE] In the [Shroff et al. preprint](https://pmc.ncbi.nlm.nih.gov/articles/PMC13344984/), ANO3 reduction lowered synaptic phosphatidylserine (PS) exposure by roughly half. ANO6 reduction did not. The authors found postsynaptic ANO3 and ITPR1 clustering, and an ANO3-dependent response to ITPR1 activation. The separate amyloid comparison lasted 72 hours. Colocalization alone cannot show direct protein binding.

[OBSERVED BIOCHEMISTRY/PRECLINICAL] In the [human TMEM16C isoform study, Figs. 3–4](https://pmc.ncbi.nlm.nih.gov/articles/PMC9611045/), 23.5%, 2.8% and 10.3% of cells exposed PS after calcium stimulation of the respective untagged constructs in a 293T assay. Another passage gives 2.3% for the second construct. The second had approximately one fifth of the surface expression of the others. GFP tagging also reduced the first construct’s signal to 2.2%. These are cell readouts with endogenous proteins present.

[INFERRED PHYSICAL BOUND] A direct comparison of [the three RefSeq constructs](results/ano3_isoforms.csv) gives a shared 835-residue C-terminal sequence, including the entire tested groove and calcium site. The canonical human [Q9BYT9](https://www.uniprot.org/uniprotkb/Q9BYT9/entry) used in the structural prediction matches the paper’s **second** construct, NP_113606.2, exactly. The paper’s first is NP_001300655.1 and third NP_001300656.1. Any classifier that uses only groove sequence must give all three the same answer. Surface delivery, local partners or regulation can distinguish them. We lack the relative synaptic abundances of these constructs in the human neuron experiment.

[OBSERVED BIOCHEMISTRY/PRECLINICAL] [Rat sensory neurons](https://pubmed.ncbi.nlm.nih.gov/23872594/) supply a competing mechanism through facilitation of KCNT1/Slack potassium currents by TMEM16C. [Mouse TMEM16F gate experiments](https://pubmed.ncbi.nlm.nih.gov/31015464/) support examining three inner gate residues. These studies involve different proteins or cells.

[INFERRED PHYSICAL BOUND] A simple loss of potassium braking might increase activity upon ANO3 reduction. An indirect explanation for **lower** PS must also account for the direction of local calcium and voltage changes. Measure calcium, potassium current, surface ANO3 and PS in the same preparations under matched activity. A persistent PS effect at matched calcium would weaken a purely excitability-mediated account. Purified ANO3-dependent lipid transport would establish catalytic capacity. Neuronal mediation would still require an activity-matched cellular rescue that separates transport from trafficking and KCNT1 effects.

## What the actual coordinates show

[OBSERVED 3D STRUCTURE] The series includes cryo-EM mouse TMEM16F [6QP6](https://www.rcsb.org/structure/6QP6), [9O1I](https://www.rcsb.org/structure/9O1I), [9O1M](https://www.rcsb.org/structure/9O1M), [9O1N](https://www.rcsb.org/structure/9O1N), and the chloride-channel comparator [5OYB](https://www.rcsb.org/structure/5OYB). The [liposome study](https://pmc.ncbi.nlm.nih.gov/articles/PMC13095661/) assigns the latter two TMEM16F calcium-bound structures to closed and active states. The active conformation makes a new crossing of helices 4 and 6. A widened inner gate need not create a continuously exposed lipid trench.

| Evidence | Protein and state | Triad aligned to mouse F518/Y563/I612 | Nearest TM4 to TM6 triad side chains | Acid identities preserved |
|---|---|---|---:|---:|
| [OBSERVED 3D STRUCTURE] | 6QP6, calcium-bound in detergent | F518 Y563 I612 | 4.39 Å | 5/5 |
| [OBSERVED 3D STRUCTURE] | 9O1I, no calcium, contracted | F518 Y563 I612 | 4.52 Å | 5/5 |
| [OBSERVED 3D STRUCTURE] | 9O1M, calcium-bound closed | F518 Y563 I612 | 4.50 Å | 5/5 |
| [OBSERVED 3D STRUCTURE] | 9O1N, calcium-bound active | F518 Y563 I612 | 13.78 Å | 5/5 |
| [OBSERVED 3D STRUCTURE] | 5OYB, calcium-bound ANO1 | L547 S592 I641 | 3.97 Å | 5/5 |
| [IN-SILICO SIMULATION] | Human ANO6 prediction | F517 Y562 I611 | 7.03 Å | 5/5 |
| [IN-SILICO SIMULATION] | Human ANO3 prediction | F604 L649 I698 | 5.06 Å | 5/5 |

[OBSERVED 3D STRUCTURE] In [the two bound liposome models](results/calcium.csv), the nearest carboxyl oxygens of E624, E667, E670, E699 and D703 lie 2.25–2.48 Å from calcium, considering the nearest of the two orthosteric ions per residue. N621 is closer than N620 in the closed model. The order reverses in the active model. The [M522–L627 side-chain separation](results/gates.csv) falls from 12.35 Å to 5.85 Å as F518–I612 widens. Finite resolution limits the precision of distances calculated from deposited models.

[IN-SILICO SIMULATION] Human ANO3 retains E710/E754/E757/E786/D790 and ANO6 retains E623/E666/E669/E698/D702. The [ten carboxyl centroid pair distances](results/acid_geometry.csv) deviate from 9O1M by mean absolute 0.74 Å and 0.81 Å, respectively. The ANO1 comparator also differs by just 0.72 Å. The comparison uses no artificial placement of calcium into predicted models.

[IN-SILICO SIMULATION] For ANO3 the [TM4–6 Cα superposition](results/fit.csv) gives RMSD 1.11 Å to 9O1M versus 4.09 Å to 9O1N. ANO6 gives 1.54 and 3.31 Å. The TM6–8 values are 0.78 and 1.29 Å for ANO3, 0.34 and 0.85 Å for ANO6. The 109-residue fit of ANO3 to 9O1M is 1.05 Å versus 3.70 and 4.04 Å when deliberately shifted one position. Predicted monomers can favor closed-looking states even for a known scramblase. Neither ligand occupancy nor a transition rate is measured here.

[IN-SILICO SIMULATION] At a 5.5 Å geometric selection radius, [polar lining counts](results/lining.csv) were 9/19 in ANO3 and 11/18 in ANO6. The ANO3 proportion remained lower at both alternate radii. The aligned leucine in ANO3 lacks tyrosine’s hydroxyl group. This comparison argues against attributing ANO3’s synaptic dominance to a uniquely polar, constitutively wide groove. It cannot establish a steric barrier to membrane thinning or a lipid free-energy profile.

## ITPR1 and the ER calcium link

[OBSERVED 3D STRUCTURE] The [rat receptor at high calcium](https://www.rcsb.org/structure/8EAQ) and [rat receptor with calcium, IP3 and ATP](https://www.rcsb.org/structure/8EAR) resolve distinct local geometries. Nearest carboxyl oxygen separation for rat E1978 and E2042 is 3.67 versus 5.71 Å. The closest deposited calcium to E1978 is 4.81 and 6.55 Å away. See [ion identities and distances](results/itpr_cryo.csv). A database binding annotation alone would overstate direct coordination in these particular models.

[IN-SILICO SIMULATION] [Human Q14643](https://www.uniprot.org/uniprotkb/Q14643/entry) annotates E1986/E2050 by homology. These positions align to the rat pair. The [eight overlapping canonical fragments](results/itpr.csv) cover 2,758 residues. Four contain both residues. The nearest carboxyl oxygen separation ranges from 5.46 to 6.51 Å in those four models. The fragments share sequence and prediction machinery. They are neither independent replicates nor a tetrameric receptor. No calcium was inserted or presenilin complex inferred.

## Human and mouse tau

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Buchholz et al.](https://onlinelibrary.wiley.com/doi/full/10.1002/alz.14403) measured fewer spontaneously active human neurons following a one-hour amyloid challenge in the 1N4R condition. The comparison cannot give the calcium trajectory of a particular spine.

[OBSERVED BIOCHEMISTRY/PRECLINICAL] In the [preliminary mouse add-back experiment](https://pmc.ncbi.nlm.nih.gov/articles/PMC10960270/), primary mouse neurons lacking endogenous tau actually expressed **human Dendra2c-tagged tau**. Only human 2N4R showed the reported roughly 50% spine loss at three hours. The endpoint, host cells, constructs and assay timing differed from the human study.

[INFERRED PHYSICAL BOUND] The absent mouse motif cannot explain the difference by itself. A more discriminating test would use the same human constructs with matched baseline activity and synaptic abundance across both hosts. Measure individual activity and spine loss in both at one and three hours. Swapping the primate motif is a separate test of sequence effects.

[OBSERVED BIOCHEMISTRY/PRECLINICAL] The [primate tau motif study](https://pmc.ncbi.nlm.nih.gov/articles/PMC5846163/) designates human 18–28, YGLGDRKDQGG, as the insertion. [Soluble tau FRET](https://pubmed.ncbi.nlm.nih.gov/16475817/) supports transient long-range approaches. [Tau coacervation experiments](https://pmc.ncbi.nlm.nih.gov/articles/PMC8197434/) distinguish self-association from RNA-mediated condensation.

[INFERRED PHYSICAL BOUND] Human [P10636-8 and -7](https://www.uniprot.org/uniprotkb/P10636/entry) have 441 and 412 residues. Removing 74–102 from the first gives the second exactly. [P10637-2](https://www.uniprot.org/uniprotkb/P10637/entry) has 430 residues. We constructed its 401-residue 1N counterpart by deleting aligned 63–91. The large default peripheral tau sequences would give inappropriate lengths. The [alignment](results/tau_alignment.csv) exposes a register ambiguity. Tyr flanks both sides of the human deletion. An unconstrained alignment retains Tyr18 and skips 19–29. The literature convention retains Tyr29 and skips 18–28 at equal substitution and gap score. Neither identifies a unique functional equivalent in mouse.

[OBSERVED 3D STRUCTURE] In [8KDX](https://www.rcsb.org/structure/8KDX) only tau residues 212–221 have resolved standard amino-acid coordinates. In [9GHK](https://www.rcsb.org/structure/9GHK) peptide Q positions 4–10 match tau 214–220. P216 backbone oxygen is 2.89 Å from Fyn N136 ND2 in 8KDX and 2.93 Å in the B-chain contact in 9GHK. [All peptide contacts](results/fyn.csv) include both 9GHK Fyn chains. Exon 3 is physically outside these short constructs. They cannot image its long-range effects.

[INFERRED PHYSICAL BOUND] Human projection-domain side-chain charge through aligned residue 150 changes from −15.88 to −19.84 e with exon 3. The proline-rich and repeat segments remain +12.99 and +8.96 e. Mouse equivalents differ by less than 0.01 e. Opposite charges favor attraction in isolation. [Sliding charges](results/tau_charges.csv) retain local heterogeneity.

[IN-SILICO SIMULATION] At 1.2 nm Kuhn length the extra contour lowers the ideal-chain probability of a Tyr29–P216 approach within 2 nm from 1.72% to 1.35% and Tyr29–S262 from 1.19% to 0.98%. Simultaneous approaches of position 432 to both 29 and 291 within 5 nm fell from 2.55% to 2.24%. These are [geometric comparisons](results/paperclip.csv) that exclude binding or stiffness changes. The common mouse and human values arise from identical contour separations under the anchored alignment.

[IN-SILICO SIMULATION] Electrostatics pushes the other way in the ideal-chain average. At 0.15 M the modeled projection–repeat interaction goes from −0.233 to −0.265 kBT and projection–proline segment from −0.210 to −0.260 kBT. A hypothetical −1.8 e modification of Ser262 weakens the 2N projection–repeat attraction to −0.202 kBT. [Salt, neutral-insert and charge reversal controls](results/electrostatics.csv) separate contour and charge. These energies do not include solvent rearrangement, excluded volume or chain relaxation.

[IN-SILICO SIMULATION] [Sequence charge decoration](results/shuffles.csv) changes from −6.32 to −8.02 for human 1N4R to 2N4R. Both are more negative than the central 95% of 1,000 composition-preserving shuffles. This [charge pattern statistic](https://pmc.ncbi.nlm.nih.gov/articles/PMC7503639/) measures long-range charge segregation. The same patches could support intramolecular compaction or intermolecular association. A saturation concentration or even the direction of a phase-boundary shift cannot be inferred. Compare dilution-dependent interchain association and intrachain distance distributions at matched concentration and phosphorylation.

## Reproduction and geometric definitions

[INFERRED PHYSICAL BOUND] Run `python channel/run.py` from the project root for all tables and browser traces. [sources.csv](sources.csv) lists accession, selected chain, direct source, raw bytes and SHA-256, with a second hash for decompressed structures. [channel_sources.py](channel_sources.py) optionally retrieves the exact inputs with checksum enforcement. Human AlphaFold DB v6 models were extracted directly from the [EMBL-EBI human proteome tar](https://ftp.ebi.ac.uk/pub/databases/alphafold/latest/UP000005640_9606_HUMAN_v6.tar) via byte ranges. Offset is zero-based at the gzip member start. [AlphaFold DB](https://alphafold.ebi.ac.uk/) models are supplied under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Fragment k of ITPR1 adds 200(k−1) to the local numbering. Browser traces show original Cα positions with a simple positive K/R, negative D/E and zero other color code. The channel view omits loops.

[INFERRED PHYSICAL BOUND] Global BLOSUM62 alignment uses gap cost 11 + (length − 1). Gap opening 8 and 14 retain all 109 mapped positions. [Helix windows](results/helices.csv) in mouse TMEM16F numbering are 511–531, 553–573, 603–632, 665–681 and 687–706. These include the inner TM6 extension and orthosteric residues. Rigid fits use proper rotations with equal Cα weights. For PDB files, use chain A unless specified, blank or A alternate positions, heavy atoms, and standard amino acids. Gate distances omit backbone N, C, O and CA. Each acid centroid averages the two carboxyl oxygens. Orthosteric calcium IDs are 1001 and 1002, excluding the remote site. The lining proxy takes the centroid of three-residue windows around 520+u, 563−u and 613+u for u from −8 to 9. Count residues with a side chain near any centroid and classify STNQHYKRDE as polar. Confidence minima for the selected predicted residues are 80.56 in ANO3 and 71.50 in ANO6. Local prediction confidence does not establish a functional state.

[IN-SILICO SIMULATION] Use aligned blocks 1–150, 151–243, 244–368 and 369–441. Free side-chain pKa values D/E/C/Y/K/R/H are 3.9/4.2/8.3/10.1/10.5/12.5/6.0 with pH 7.4 and no terminal charges. The [polymer calculation](run.py) uses independent Gaussian increments of coordinate variance σ² = 0.38 × residue separation × Kuhn length / 3 in nm². Pair probabilities use the Maxwell CDF. Joint probabilities use 100,000 common random draws, seed 4137. For Debye screening κ = √I/0.304 per nm. Each inter-block pair contributes 0.71 qᵢqⱼ [√(2/π)/σ − κ erfcx(κσ/√2)] in kBT, the analytic Gaussian expectation before conformational reweighting. SCD sums qᵢqⱼ√(j−i) over i less than j and divides by length. No single folded tau structure is assumed.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

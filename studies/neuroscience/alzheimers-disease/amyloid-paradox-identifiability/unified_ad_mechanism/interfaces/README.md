# TREM2, amyloid and apoE from deposited atoms

**[INFERRED PHYSICAL BOUND] Takeaway — The same surface can give several binding outcomes. A lost charge has a measurable local effect in the calculation. It cannot determine whether a cell takes up more or less tau.**

| Evidence | Decision | Discriminating observation |
|---|---|---|
| [INFERRED PHYSICAL BOUND] | TREM2 His67 and Asn68 touch the short PS analogue. Arg47 is nearby and the mutant loop clashes with the old pose. A universal shared pocket remains unresolved. | Simultaneous membrane PS, lipidated apoE and defined oligomer occupancy with matched surface TREM2 and readout of signaling. |
| [INFERRED PHYSICAL BOUND] | The middle of Aβ adopts a different shape in the solanezumab complex and in either human filament. The N termini needed for comparison are unresolved. | Compare binding and suppression of excess activity on the same structurally typed soluble and filament fractions. |
| [INFERRED PHYSICAL BOUND] | The Christchurch substitution lowers modeled electrostatic attraction locally. Two heparin studies give **opposite affinity orderings**. | Compare defined glycan structures on the same lipidated apoE preparations and track tau entry, degradation and productive seeding separately in each cell type. |

## TREM2 and the putative shared pocket

[OBSERVED 3D STRUCTURE] The relevant [wild-type PS complex, 6B8O](https://www.rcsb.org/structure/6B8O), contains **three short-chain PS analogues** (PSF B204, C203, D205) spanning pairs of receptor molecules. [5UD7](https://www.rcsb.org/structure/5UD7) is apo wild type and [5UD8](https://www.rcsb.org/structure/5UD8) is R47H. [5ELI](https://www.rcsb.org/structure/5ELI) supplies another wild-type structure. [6Y6C](https://www.rcsb.org/structure/6Y6C) is a complex with a single-chain antibody fragment. None of these entries resolves either apoE or an Aβ oligomer bound to TREM2.

[OBSERVED 3D STRUCTURE] The table gives the closest distance across all six receptor chains and all three PSF molecules. [All 1,929 residue–ligand pairs](results/ps_contacts.csv) · [Threshold and patch checks](results/ps_patch.csv)

| [OBSERVED 3D STRUCTURE] Residue | Closest PSF atom, Å | Closest head atom, Å | Head contacts ≤4 Å across receptor–lipid pairs |
|---|---:|---:|---:|
| His67 | 2.85 | 2.85 | 3 |
| Asn68 | 2.84 | 2.84 | 3 |
| Arg77 | 3.30 | 3.30 | 2 |
| Arg47 | 5.50 | 5.50 | 0 |
| Lys48 | 8.67 | 8.67 | 0 |
| Arg62 | 10.61 | 10.61 | 0 |
| Leu69 | 3.88 | 4.38 | 0 |
| Phe74 | 3.57 | 8.03 | 0 |

[OBSERVED BIOCHEMISTRY/PRECLINICAL] [Kober et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC8026773/) found sensitivity of apoE4 binding to individual hydrophobic substitutions at M41, W44, L69, W70 and F74. [Competition experiments](https://pmc.ncbi.nlm.nih.gov/articles/PMC11721465/) support partial overlap between apoE4 and oligomeric Aβ42. These findings do not establish displacement of membrane PS.

[INFERRED PHYSICAL BOUND] All five positions reach some PSF atom at 4 Å somewhere in the crystal. Only M41, W44 and W70 reach the head group. The first two are on the second receptor in each pair, and W70 meets the cutoff in just one pair. This geometrical overlap could arise from crystal assembly or the artificial short lipid tails. The head group comprises P, O1–O4, N, CA, CB, C, OT1 and OT2. A 100 Å translation of the head eliminates the three reference-chain contacts. [Displacement control](results/ps_null.csv)

[IN-SILICO SIMULATION] Fit common TREM2 Cα atoms on residues 22–125 to 6B8O B with a proper rotation, excluding windows 39–48, 65–82 and 99–109 to avoid fitting the very loops under test. The windows are operational local neighborhoods. The CDR2 region (65–76) moves by 7.66–8.89 Å RMS for the two 5UD8 chains against ≤0.51 Å for wild-type structures. The mutant has only 9 or 11 of those 12 Cα atoms resolved. The CDR1 region (39–48) moves by 0.73–0.75 Å. Transferring the WT PSF B204 head without relaxation puts the nearest Asn68 atom **0.84–1.00 Å away**, a steric collision. The native distance in 6B8O B is 2.90 Å. A higher number of contacts in a clashing pose cannot imply stronger binding. [All alignments](results/trem2_fit.csv) · [Per-residue changes](results/trem2_residues.csv)

[IN-SILICO SIMULATION] The isolated charge at Arg47 contributes +3.24 mV at the reference phosphorus in the model below. Assuming free histidine pKa 6.0 and pH 7.4, fractional charge +0.038 gives +0.14–0.15 mV for the two aligned His47 ring centers. Full protonation gives +3.74–3.85 mV, reversing this difference. The pose already clashes and neither pKa nor local dielectric is established. [Charge alternatives](results/trem2_charge47.csv)

[INFERRED PHYSICAL BOUND] [Sudom et al.](https://pubmed.ncbi.nlm.nih.gov/29794134/) and the [accompanying commentary](https://pmc.ncbi.nlm.nih.gov/articles/PMC6093237/) describe a structural role for Arg47. Host, refolding, construct length and crystal contacts differ across deposits. These comparisons cannot isolate the mutation or yield an affinity change.

## Human Aβ42 filament and Fab tests

[OBSERVED 3D STRUCTURE] The 2.5 Å [Type I model](https://www.rcsb.org/structure/7Q4B) starts at Gly9. The 2.8 Å [Type II model](https://www.rcsb.org/structure/7Q4M) starts at Val12. Residues 1–8 and the modification state of Glu3 have no measured coordinates in either. The closest other-chain A42 carboxyl oxygen to K28 NZ is 10.21–10.24 Å for the middle Type I chains and 2.96–3.06 Å for Type II. [Distances](results/K28_A42.csv)

[OBSERVED HUMAN SINGLE-CELL/TISSUE] [Yang et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC7612234/) found both folds across diagnoses. Sporadic case 3 had 17% Type II and familial case 2 had 24% Type I. Fold alone cannot assign genotype.

[INFERRED PHYSICAL BOUND] For solvent exposure, expand C/N/O/S radii of 1.70/1.55/1.52/1.80 Å by a water probe of 1.40 Å. Use 384 equal-area Fibonacci directions per heavy atom and reject points inside other expanded spheres. Retain the ten deposited chains and score the middle layers B/C in 7Q4B and A/B in 7Q4M. The exposed area for K28 NZ averages 46.3 Å² in Type I and zero sampled points in Type II, consistent with the shorter distance. The corresponding E22 carboxyl oxygen areas average 53.7 and 57.6 Å². For residues 16–24, internal chains retain 22.1–22.5% of the same isolated conformer's surface. The four outermost chains of each stack retain 55–66%. This finite-stack control shows why ends should be analyzed separately. Water accessibility is an upper-level geometric description with no measured Fab binding rate. [Ion sites](results/fibril_ions.csv) · [Exposure](results/filament_surface.csv) · [Stack controls](results/filament_summary.csv)

[OBSERVED 3D STRUCTURE] Both [4XXD solanezumab](https://www.rcsb.org/structure/4XXD) peptide copies contact Fab within 4 Å across Aβ16–24. [3BAE WO2](https://www.rcsb.org/structure/3BAE) contacts residues 2–8. [5MYX c#24](https://www.rcsb.org/structure/5MYX) contacts pyroglutamate 3 and adjacent residues. Renumber its peptide chains E/F by adding 2, retaining the modified residue PCA. The latter two antibodies are independent comparators. [Closest atom pairs](results/fab_contacts.csv)

[IN-SILICO SIMULATION] Align the peptide Cα atoms to each internal filament strand by least squares and transfer the intact Fab rigidly. With every shared residue, the solanezumab peptide RMS mismatch is 3.78–5.33 Å and 212–794 Fab atoms approach a **different** filament chain within 2 Å. Native peptide controls and a 200 Å translation give zero such clashes. Restricting alignment to the nine contacting positions gives 3.78–4.21 Å RMS and 117–478 Fab atoms within even 1.5 Å of neighboring chains. A rigid transfer fails. An alternate pose, free ends or conformational changes remain possible. WO2 has zero shared resolved positions and c#24 lacks its defining epitope in both filaments. Partial c#24 alignments are geometric checks only. [Full transfer](results/fab_transfer.csv) · [Contact-only test](results/contact_only_transfer.csv)

[OBSERVED BIOCHEMISTRY/PRECLINICAL] The [lecanemab assessment, p. 27](https://www.ema.europa.eu/en/documents/assessment-report/leqembi-epar-public-assessment-report_en.pdf#page=27) reports a Fab complex with Aβ1–9 and a role for bivalency. The [donanemab assessment, p. 23](https://www.ema.europa.eu/en/documents/assessment-report/kisunla-epar-public-assessment-report_en.pdf#page=23) describes its pyroglutamate-3 requirement.

[INFERRED PHYSICAL BOUND] [Public deposit searches](data/pdb_terms.csv) by drug and development names did not return verifiable coordinates for those two therapeutic complexes. This does not exclude proprietary results or differently named entries. No direct pose for either drug was inferred from a surrogate antibody.

### Independent test with actual lecanemab

[OBSERVED BIOCHEMISTRY/PRECLINICAL] The [immunogold study](https://pmc.ncbi.nlm.nih.gov/articles/PMC12152531/) provides [public particle and fibril annotations](https://github.com/sim-som/filament_particle_co_localization/tree/f224c8056876076a491d5ec5ffc948e77e34c710). Each preparation came from **one mouse**. Fibrils had been selected for sufficient separation. The [12 input records](data/gold_manifest.csv) include the corrected Swe and ARTE10 coordinates used in the authors' notebook.

[INFERRED PHYSICAL BOUND] Reassign each of 9,678 gold particles at most once to its nearest finite segment in the same image. Use the authors' 2.475217 Å/pixel scale and distance limit (21 + 35) pixels plus 30 nm, totaling 43.86 nm. Divide counts by pooled length of 3,352 segments including zeros. Shift entire particle records cyclically by 1 through 31 positions over sorted annotated image IDs within preparation as a spatial sham. This preserves coordinates and breaks same-image pairing. Removing particles outside the nominal 4096-square field gives identical assignments. No inferential sample size is attached to particles or images. [Fields](results/gold_fields.csv) · [Segments](results/gold_segments.csv) · [Thresholds and shams](results/gold_summary.csv)

| [INFERRED PHYSICAL BOUND] Preparation | Fold in source preparation | Labels/µm | Mean shifted labels/µm |
|---|---|---:|---:|
| ArcSwe | I-like | 8.08 | 1.61 |
| APP23 | II | 11.72 | 1.85 |
| Swe | II | 14.63 | 2.57 |
| APPPS1 | III | 13.76 | 1.90 |
| ARTE10 | II and III | 23.06 | 3.83 |
| SwDI | DI mixture | 1.92 | 0.30 |

[INFERRED PHYSICAL BOUND] SwDI remained lowest at 30 and 55 nm but exceeded every image shift. A strict no-binding assertion fails this control. Each preparation differs in more than fold. Signal per length is not an affinity, toxicity measure or human response. The structured [DI1 control, 8OLN](https://www.rcsb.org/structure/8OLN), resolves residues 1–36 with substitutions at 22 and 23. Its two central N-terminal 1–9 surfaces expose 278–285 of 1,343–1,347 Å² in isolation. [Control geometry](results/gold_DI1_surface.csv)

## apoE and the electrostatic hypothesis

[OBSERVED 3D STRUCTURE] [1NFN](https://www.rcsb.org/structure/1NFN) contains the E3 receptor-binding domain, [1GS9](https://www.rcsb.org/structure/1GS9) the E4 domain, and [2L7B](https://www.rcsb.org/structure/2L7B) twenty solution models of engineered full-length E3. Mature numbering excludes the 18-residue signal peptide. The NMR construct includes F257A, W264R, V269A, L279Q and V287E. E4 has two alternate Arg136 conformations. C112R replaces cysteine with arginine. R136S changes an entire side chain and removes one formal positive charge.

[INFERRED PHYSICAL BOUND] The 15 helix Cα atoms across residues 136–150 fit between E3 and E4 crystals at 0.163 Å RMS. The E4 Cα112–Cα136 span is 15.46 Å. The helix has seven Arg/Lys residues, six after R136S. [Geometry](results/apo_fit.csv)

[IN-SILICO SIMULATION] Assign +1 to Arg CZ and Lys NZ and −1 to Asp CG and Glu CD. Histidine, termini and all other groups contribute zero by assumption. Discard expression tags. In water with dielectric 78.5 use a screened point-charge potential in mV of (14399.64548/78.5) Σ q exp(−r√I/3.04)/r at distance r in Å and monovalent ionic strength I in mol/L. Average over area-weighted exposed probe centers of the helix. This omits dielectric boundaries, partial charges and solvation rearrangement. To isolate charge, zero Arg136 on an unchanged surface. Separately truncate at Cβ and place Ser Oγ 1.41 Å along the old Cβ–Cγ direction, then recalculate exposure. This unrelaxed geometry leaves all other atoms unchanged, including the C-terminal lipid-binding region where present. It cannot demonstrate functional lipid binding. [Charge sites](results/apo_charges.csv) · [Residue fields](results/apo_patch.csv) · [Sensitivity](results/apo_potential.csv)

[IN-SILICO SIMULATION] At 0.15 M the E3 crystal gives +38.47 mV, E4 +39.27 or +39.45 mV depending on alternate atoms. Removing Arg136 charge from E3 lowers the mean by 5.35 mV and the local residue-136 value by 26.84 mV. Shortening the side chain moves the sampled surface and yields +36.73 mV, a 1.73 mV decrease. Neutralizing distant Arg25 produces only −0.12 mV, while a sham at Ser139 gives zero. Neutralizing Arg112 on unchanged E4 gives −0.65 to −0.69 mV. Across the 20 engineered full-length models, the charge-only shift ranges from −7.41 to −2.70 mV. The much smaller exposed area in the full-length ensemble cautions against generalizing isolated helices.

### A sign test that rejects universal affinity prediction

[OBSERVED BIOCHEMISTRY/PRECLINICAL] Published **heparin** binding measurements differ. [SPR Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC10430763/#T1) reports apparent dissociation constants of 25, 200 and 17 nM for E3, Christchurch and E4. [BLI Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC13756727/) reports **110 and 63 nM** for E3 and Christchurch. Its assay uses immobilized heparin, 50 mM NaCl and a single-step fit. [Transcribed rates](data/heparin.csv)

[INFERRED PHYSICAL BOUND] The Christchurch/E3 ratio reverses from 8.0 to 0.573. For BLI use k_off/k_on. For the SPR two-step sensitivity divide the initial ratio by k₂/k₋₂ when counting the final state alone, or by 1 + k₂/k₋₂ for both bound states. The first convention is closer to the published values. Keep published constants for all comparisons. [Rate checks](results/apo_kd_checks.csv)

[IN-SILICO SIMULATION] Assigning a single anion to the fixed surface gives a relative dissociation constant exp(−Δφ/26.72 mV) of 1.22 using the mean field or 2.73 at residue 136. At 0.05, 0.15 and 0.30 M no positive number of such anions reproduces the direction of the BLI measurement. The sign failure survives the salt sensitivity. [Assay challenge](results/apo_assay_challenges.csv)

[OBSERVED BIOCHEMISTRY/PRECLINICAL] [Lipidated Christchurch apoE](https://pmc.ncbi.nlm.nih.gov/articles/PMC11724755/) can form nanodiscs and showed reduced LDLR binding. [Human astrocyte experiments](https://doi.org/10.1002/alz.70589) found greater tau internalization in Christchurch cells. Heparin binding, cellular heparan sulfate specificity, LDLR/LRP1 transport and productive tau seeding are distinct measurements.

## Reproduction

[INFERRED PHYSICAL BOUND] Run `python interfaces/run.py` from the project directory. [The manifest](data/manifest.csv) identifies 14 exact gzip and decompressed PDB checksums, chains and UniProt mappings. The two peptide comparators lacking deposited UniProt cross-references have explicit sequence mappings. Coordinates use positive-occupancy heavy atoms, alternate A or blank, plus an alternate B sensitivity for 1GS9. Ligands other than PCA and PSF, glycans, waters, ions and crystal symmetry mates outside the deposit are excluded. [fetch.py](fetch.py) and [gold_input.py](gold_input.py) are optional online acquisition scripts for missing files in a fresh copy. The normal rebuild is offline. [Tests](test_interfaces.py) verify coordinate provenance, contacts, side-chain charges, field direction, quadrature, control poses, image shams and browser coordinates.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

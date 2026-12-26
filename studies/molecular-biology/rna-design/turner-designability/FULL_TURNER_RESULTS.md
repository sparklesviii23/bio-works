# Results: Full Turner 2004 and Boltzmann probabilities

**Pomirleanu Vlad-Andrei** · December 2026

Model: [`FULL_MODEL.md`](FULL_MODEL.md) (dangles `-d2`, 37 °C). Energies and gaps in dcal/mol. "Lean" = proved in Lean 4.34.0-rc1. "Computed" = C++ only.

## Verification status

`bash formal/verify_all.sh` passes from a clean build ([log](formal/verify_all.log)):

* build of 36 modules, one at a time with `LEAN_NUM_THREADS=1`: 11 of phase 1 and 25 of phase 2;
* `leanchecker` replay of the 36 modules, one at a time;
* axiom audit of 86 headline theorems (`formal/audit/Headline.lean`, `formal/audit/FullHeadline.lean`): only `propext`, `Classical.choice`, `Quot.sound`;
* source scan: no `sorry`, `admit`, `native_decide`, `axiom`, `implemented_by`, `extern`;
* parameter audit: the Lean tables of the full model are equal to `rna_turner2004.par`.

Phase 2 uses Mathlib (v4.34.0-rc1) for the real exponential function. A single `lean` process of phase 2 is limited to 10 GB (`lakefile.toml`).

## Foundations (Lean)

* `arcZ_eq`, `forestZ_succ`: McCaskill's recursion as an exact identity for the sum over all secondary structures.
* `partition_le_of_upper`, `partition_ge_of_lower`: tables that satisfy the recursion with ≥ or ≤ bound Z. `prob_ge_of_check`, `prob_le_of_check`: integer certificates for P.
* `boltz_le_UB`, `boltz_ge_LB`: rational bounds for Boltzmann weights from Taylor's formula. `prob_le_of_rivals`: upper bounds for P from explicit rivals.
* `defect_le`: ensemble defect ≤ n(1 − P). `unique_of_majority`: P > 1/2 implies a unique optimum.

## A. Core model against full model

| Phase 1 design | core gap | full gap | P (Lean) |
|---|---:|---:|---|
| hairpin 16 | 322 | 230 | ≥ 0.974 |
| bulge 21 | 322 | 230 | ≥ 0.967 |
| internal loop 24 | 322 | 230 | ≥ 0.971 |
| Y-junction 41 | 322 | 230 | ≥ 0.941 |
| five hairpins 55 (m5) | 326 | 100 | 0.610 (computed) |
| three hairpins, gaps 8, 8 | 342 | 210 (computed) | 0.907 (computed) |
| G^p AAA C^p, p = 4..20 | 326 | 20 (computed) | 0.546 to 0.543 (computed) |

All survive with `-d2`. With `-d0` the five-hairpin word is only tied for the optimum (computed; `data/full_audit_log.txt`).

* `word_separation13`: `GCGGCAACGCUGC` has core gap 342, the maximum over all words, for `(((((...)))))`; in the full model the target is not optimal (−350 against −390).
* `word_separation21`: `GGGGUGGGCAACGGCUCCUCC` has the optimal core gap 322 for the 21-nt bulge target; in the full model it fails and P ≤ 0.17.
* `target_separation`: `((....))` is designable only in the full model (`GCCUCGGC`, gap 90), `(((((...)))..))` only in the core model.

## B. Certified designs (Lean)

| Target | Word | ΔG | exact gap | P ≥ |
|---|---|---:|---:|---:|
| `.((((((....)))))).` UUCG | `AGGCGGCUUCGGCCGCCA` | −1360 | 380 | 0.9961 |
| `.((((((....)))))).` GNRA | `AGGCCCCGAAAGGGGCCA` | −1480 | 380 | 0.9970 |
| `((((((....))))))` | `GGCGGCCUCGGCCGCC` | −1330 | 230 | 0.9761 |
| `.((((.((((....)))))))).` bulge | `AGCGGACCGCCUCGGCGGCCGCA` | −1680 | 380 | 0.9969 |
| `.((((.((((....)))).)))).` int11 | `AGGGCGCCGCCUCGGCGGGGCCCA` | −2030 | 380 | 0.9969 |
| `.((((.((((....))))..)))).` int21 | `AGGGCACCGCUCCGGCGGCCGCCCA` | −1620 | 380 | 0.9953 |
| `.((((..((((....))))..)))).` int22 | `AGGCGGACCGCCUCGGCGGGACGCCA` | −1980 | 380 | 0.9974 |
| `.(((((.(((((....))))).(((((....))))).))))).` | `AGGGCCAGGCGCCUCGGCGCCAGGGGCCUCGGCCCCAGGCCCA` | −3350 | 380 | 0.9908 |

The certified ensemble defect is at most n(1 − P); computed values are between 0.005 and 0.05 sites.

**Limits for all words** (Lean). If the target has a stacked outermost pair, every word has gap ≤ 410 and P < 0.9988 (`gap_le_stacked`, `prob_le_stacked`). If the stem closes the whole word, every word has gap ≤ 240 (`gap_le_blunt`).
Both gap limits are attained (`gap_ceilings_attained`): `GUACCAAGGUGCA` folds into `((((....)))).` with gap 410, `GUACCAAGGUGC` into `((((....))))` with gap 240.

## C. A unique optimum can be outvoted (Lean)

* `crowd43_separation`: for the 43-nt junction the word `GGCUUGGGAGGCAUAUGUUUCGCCCGCGGGAGCGGGGCGAGCG` has a unique optimum with gap 250 and P < 1/2, proved with 308 explicit rivals (computed P = 0.480). The repaired word of table B has P ≥ 0.99.
* `crowd18_separation`: the same for the 18-nt hairpin (`GGGUCUCUCCUGGGGUCA`, gap 140, 19 rivals; repaired P ≥ 0.997).
* `crowd27_separation`: the open chain is the unique optimum of `UCACACAUUUAUUAAGGGGGGGGGGGA` with gap 310 and P < 1/2; at least 153 rivals are necessary.
* `gap_does_not_order`: gap 250 with P < 1/2, gap 230 with P > 0.97.

## D. Undesignable targets

* **Lean.** The phase 1 targets with 17, 21 and 22 sites stay undesignable (`bulged17_still`, `frustrated21_still`, `frustrated22_still`).
* **Lean.** `frustrated13_spec`: `((.(....)..))` and `.(.(......).)` are undesignable, although the words `GCACCUCGGGAGC` and `ACGACAGUGUUGG` make them better than everything obtained from them by deleting pairs. These words use the special tetraloop `C(CUCG)G` and the special hexaloop `A(CAGUGU)U`.
* **Computed.** 13 is the smallest length of such frustrated targets, and the two targets above are the only ones with 13 sites (all words of all undesignable targets, n = 6..13; `data/full_scan/frustrated_log.txt`). In the core model the smallest length is 21.
* **Lean.** `bulge_family_undesignable`: `((` + bulge of b sites + `(x)` + `))` is undesignable for every x and b ≥ 3; b ≥ 2 on the 3' side. With arbitrary surroundings b ≥ 7 (`bulge_undesignable`, `bulge_undesignable_mirror`).
* **Computed.** All 4ⁿ words were folded for n = 6..17 (`data/full_scan/`). Designable targets, the open chain included:

| n | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| core | 1 | 2 | 4 | 8 | 16 | 32 | 58 | 110 | 197 | 351 |
| full | 2 | 5 | 10 | 23 | 48 | 95 | 181 | 346 | 648 | 1,210 |
| core only | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 7 | not computed |

* The three targets with 15 sites that only the core model designs are `((.(((...)).)))`, `(((((...)))..))`, `(((.((...))).))`; their undesignability in the full model is proved in Lean (`bulge15_separation`, `coreOnly15_undesignable`).
* The core numbers are those of phase 1. The value for n = 17 comes from its target-by-target classification.

## E. All sizes (Lean)

Word `G^p A^8 C^p A`, target with p stacked pairs, a loop of eight sites and one 3' site.

* `hp_exact_gap`: for every p ≥ 3 the target is the unique optimum with gap exactly 370; ΔG = 600 − 330p.
* `hp_prob_ge`: P ≥ 0.97 / 1.0006^(p−1) for every p ≥ 3; `hp_prob_ranges`: P ≥ 0.95 for p ≤ 35, P ≥ 0.90 for p ≤ 125.
* `prob_le_openings`: for every word and every target with k pairs stacked on both sides, P ≤ 1 / (1 + k·e^(−720/RT)).
* `long_helix_limit`, `family_separation`: P tends to 0 for long helices, for every choice of the words. A bound P ≥ 1 − ε for all large p is therefore impossible, although the gap stays 370.

## Cross-check of the energy functions

`crosscheck` (Lean): the kernel recomputes 300 random structures of up to 171 sites, for `-d2` and `-d0`, and obtains the energies of the C++ evaluator. They contain all loop types, special hairpin loops and loops beyond 30 sites. `tables_symm` (Lean): stacks, 1×1 and 2×2 tables do not depend on the strand that is read first.

## Limits

* The results are about the model in `FULL_MODEL.md`. `RNAfold -p` uses two small deviations from its own energies, described there.
* The computed statements (exhaustive tables, minimality, probabilities without a Lean theorem) depend on the C++ programs.
* The bounds in E for the family are not sharp: the computed probability is 0.992 for p = 20 and 0.990 for p = 60.

## Files

| Path | Content |
|---|---|
| `formal/FullTurner/Model.lean`, `Params.lean` | model, tables (generated) |
| `ZukerSound.lean` | certificates for unique optima |
| `Boltzmann.lean` | weights, partition function, probability, ensemble defect |
| `McCaskillSound.lean`, `McCaskillCheck.lean`, `McCaskillLowerSound.lean` | exact recursion, integer certificates, explicit rivals |
| `Refute.lean`, `TreesSmall.lean`, `TreesLarge.lean`, `TreesHexaloop.lean` | decision trees (data generated) |
| `Local.lean`, `Ceiling.lean` | bulges, gap limits, opening of stacked pairs |
| `CoreVsFull.lean` | A |
| `BoltzmannDesigns.lean` | B |
| `EnsembleSeparation.lean` | C |
| `Impossibility.lean` | D |
| `InfiniteFamily.lean`, `FamilyBoltzmann.lean` | E |
| `Certs*.lean`, `Weights.lean`, `CrossCheck.lean` | generated data |
| `tools/full_turner.hpp`, `full_turner.cpp` | reference engine |
| `tools/full_search.cpp`, `full_scan.cpp`, `full_parts.cpp`, `full_refute.cpp` | design search, exhaustive scan, frustrated targets, decision trees |
| `tools/full_model.py`, `gen_full_*.py`, `gen_weights.py`, `check_full_params.py` | second implementation, generators, parameter audit |

## Reproduction

`sh tools/reproduce_full.sh` regenerates tables, certificates, scans and logs. `bash formal/verify_all.sh` verifies everything.

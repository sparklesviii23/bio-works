# Results: three problems on RNA design and folding

**Pomirleanu Vlad-Andrei** · December 2026

"Lean" means proved in Lean 4.34.0-rc1. "Computed" means C++ only. Energies are in dcal/mol (100 dcal/mol = 1 kcal/mol), model: Full Turner 2004 with `-d2` at 37 °C (`../turner-designability/FULL_MODEL.md`).

## 1. Summary

| Track | Goal | Outcome |
|---|---|---|
| 1A | Canonical designability: NP-complete, or the boundary | **The gadgets collapse** (Lean), for all three pair rules. Every canonical target is designable if its loops have at most four helices (`θ = 0`), or at most five (`θ ≥ 1`, one shape of five-helix loop excluded). The stacked versions of **all** targets of the NP-completeness proof are designable, for every formula. Targets with more than 504 inner helices in a loop are never designable. Between these bounds the question is open. |
| 1B | `full_turner_NPComplete` | **Not proved.** Membership in NP is proved. The known reduction has only undesignable targets in the Turner model, for every formula (Lean). A search for stacked gadgets, exhaustive for words of up to 15 letters, found no coupling that survives a helix with six or more pairs. Hardness is open. |
| 2A | Occupancy tends to 0 for broad families | **Proved for all structures** (Lean): `P` decays exponentially in the number of pairs, for every word and every topology. |
| 2B | Largest length `n*` with `P ≥ 0.9`, `P ≥ 0.5` | **There is no largest length** (Lean). The number of pairs is bounded (Lean). For stems the ceiling 12,486 pairs for `P ≥ 0.9` compares with a computed design of 8,600 pairs. The exact maximum is not determined. |
| 3A, 3B, 3C | Verified Zuker and McCaskill algorithms | **Complete** (Lean), cubic time, interior loops of every size, with traceback. |

Related work is in section 8. The searches behind it were limited, so no statement about priority is made.

## 2. Verification

`bash formal/verify_all.sh` passed with exit code 0 on 8 December 2026, log [`formal/verify_all.log`](formal/verify_all.log):

* clean build of 74 modules, one at a time with `LEAN_NUM_THREADS=1`: 32 of this project, 42 read from sibling projects;
* `leanchecker` replay of these modules and of the two modules of the RNA library that they use;
* axiom audit of the 97 headline declarations in `formal/audit/Headline.lean`: only `propext`, `Classical.choice`, `Quot.sound`;
* source scan of 76 files: no `sorry`, `axiom`, `admit`, `native_decide`, `unsafe`, `implemented_by`, `extern`;
* parameter audit: 12,849 entries equal to `rna_turner2004.par`;
* the compiled verified programs against enumeration and RNAfold reference output;
* checksums: the five sibling projects are unchanged, before and after.

Every `lean` process is limited to 20 GB. One module of `rna-complexity` needs about 11 GB (`Complexity.FiniteWobble`), all others less than 9 GB.

## 3. Track 3: verified dynamic programming

Details: [`VERIFIED_DP_SPEC.md`](VERIFIED_DP_SPEC.md).

| Statement | Declaration |
|---|---|
| Bijection between derivation trees and secondary structures | `derivW`, `derivV`, `derivM`, `derivM2`, `derivM1`, `derivation` |
| The costs along the tree add up to the free energy | `D.cost_W`, `energy_derivation` |
| `zukerMFE w = min E(w, S)` over all structures | `zuker_mfe_exact`, `zuker_mfe_min` |
| The same with at most `B` unpaired sites in interior loops (`B = 30`: ViennaRNA) | `zukerB_exact` |
| The traceback returns an optimal structure | `zuker_fold_exact`, `zukerFoldB_exact` |
| `mccaskillZ w = Σ e^(-E(w,S)/RT)` | `mccaskill_Z_exact`, `mccaskill_Z` |
| Exact number of structures for every energy | `density_exact`, `density_count`, `Z_density` |
| Rigorous bounds for `Z` with 64-bit intervals | `mccaskill_bounds` |
| Optimum with multiplicity; decision of uniqueness | `optimum_exact`, `uniqueMFE_iff` |
| At most `240 (n+1)³` steps, `1130 (n+1)³` with traceback | `total_steps`, `zukerFold_steps` |

Cross-checks: 0 mismatches for 540 words with n = 8..16 against enumeration, and for the 50 reference words of ViennaRNA (100 nt). Before the proofs, the C++ prototype of the recurrence was compared with enumeration for 1,800 words (n = 8..16, 173,464 structures, six loop bounds each) and with the quartic engine: 0 mismatches.

## 4. Track 2A: the universal ceiling

`δ = e^(-720/RT) = 8.44·10⁻⁶`.

* **One opening costs at most 720**, for all letters, all loop shapes and all loop sizes (`merge_interior`, `merge_hairpin`). An opening removes the pair between two neighbouring interior loops, or between an interior loop and a hairpin loop. The value is attained by two stacks.
* **Independent openings** (`prob_le_opens`): `P(T | w) ≤ (1 + δ)^(-m)`, `m` = number of openings in disjoint places, for `-d2` and `-d0`.
* **Few openings mean positive energy** (`energy_ge`): `E(w, T) ≥ 22 p - 816 m` for every word, `p` = number of pairs.
* **Universal ceiling** (`universal_ceiling`, `universal_exp`): for every word `w` and every structure `T` with `p` pairs

  `P(T | w)³⁸ ≤ (1 + δ)^(-p)`, in particular `P(T | w) ≤ exp(-p / 4,800,000)`.

* **`occupancy_vanishes`**: along every sequence of targets whose number of pairs tends to infinity, the supremum of `P` over all words tends to 0. No assumption on the topology is necessary.

Explicit families, for every word:

| Family | Bound | Declaration |
|---|---|---|
| Stem with `p` pairs and arbitrary stacks, bulges, internal loops | `(1+δ)^(-⌊p/2⌋)` | `stem_ceiling`, `stem_vanishes` |
| The same, sharp version | `(1+δ-δ²)^(-(p-1))` | `stem_sharp` |
| Binary tree of depth `d`, helices with at least 2 pairs | `(1+δ)^(-2^d)` | `tree_ceiling`, `tree_vanishes` |
| Comb of `d` junctions, teeth with at least 2 pairs, spine helices of any length | `(1+δ)^(-d)` | `comb_ceiling`, `comb_vanishes` |
| Multiloop with `k+2` hairpins of at least 2 pairs | `(1+δ)^(-(k+2))` | `star_ceiling` |
| Multiloop with `k+2` isolated pairs | `(1+δ)^(-k)` | `star1_ceiling` |

The constant 4,800,000 is not sharp. It comes from a worst case in which junctions with isolated hairpins are paid for by long GC helices.

## 5. Track 2B: high occupancy

**The question as stated has no finite answer** (Lean):

* `open_chain_one`: the open chain of `A^n` has probability 1 for every `n`.
* `no_maximal_length`: for every `n ≥ 18` some word of length `n` folds into a hairpin with six pairs with `P ≥ 0.997`. Reason: letters `A` at the 3' end of a word without `U` that ends with `A` change no probability (`tail_prob`).

High occupancy bounds the **number of pairs**:

| | `P ≥ 0.9` | `P ≥ 0.5` |
|---|---:|---:|
| Ceiling for all structures and words (Lean, `certified_range`) | 505,730 | 3,327,106 |
| Ceiling for stems (Lean, `stem_ninety`, `stem_half`) | **12,486** | **82,140** |
| Best design found (computed) | **8,600** (n = 17,206, `P` = 0.9010) | about 59,000 (extrapolated) |
| Certified design (Lean, `certified_range`) | 125 (n = 259) | 1,100 (n = 2,209) |

* The design with 8,600 pairs is `A s GAAA s' A`, where `s` consists of G-runs and C-runs of 20 to 26 letters (`data/occupancy/strand_runs20_26_long.txt`). The value is an evaluation of the complete recurrence in double precision. Interior loops with more than 30 unpaired sites are left out; they do not change 12 digits for up to 300 pairs (`loop_bound_log.txt`).
* The measured loss is 1.16·10⁻⁵ per pair, against the proved minimum of 8.44·10⁻⁶. The number 59,000 assumes this rate also beyond 8,600 pairs.
* The branch-and-bound search over all structures that the task suggests was not carried out: the thresholds are at thousands of pairs. Whether branched structures can exceed the ceiling for stems is open.

## 6. Track 1A: canonical structures

Definition (`IsCanonical`, `CanonicalDesigns`): every pair `(i, j)` is stacked on `(i+1, j-1)` or `(i-1, j+1)`. The target and all its rivals must be canonical, and the score is the number of pairs (or the sum of the weights). Models and scores are those of `../rna-complexity` (`RNAComplexity.Model`); the pair rules are Watson–Crick, unit wobble and weighted wobble pairs. The closing helix of a loop counts as one of its helices.

### 6.1 Theorems (Lean)

`T` is designable among canonical structures if and only if `T` is canonical and all its pairs have span larger than `θ`, under these conditions:

| Minimum span | Condition on every loop | Declaration |
|---|---|---|
| `θ = 0` | at most four helices | `canonical_zero` |
| `θ ≥ 1` | at most four helices | `canonical_collapse`, `canonical_decision` |
| `θ ≥ 1` | at most five helices, and `FiveOK` | `canonical_five` |

`FiveOK` excludes one shape: a loop with five helices whose inner helices all have exactly two pairs, are no hairpins, and are separated by unpaired sites. One longer helix, one hairpin, or two inner helices without unpaired sites between them are enough to satisfy it. For the exterior loop all five helices count as inner helices.

So the decision problem is trivial on these classes, and no NP-hard problem reduces to them unless P = NP.

**Stacked versions of the hard targets** (`stacked_zero`, `stacked_theta`). Let `φ` be any not-all-equal formula and replace every pair of its target in `rna-complexity` by `k ≥ 2` stacked pairs. The result is designable among canonical structures, for `θ = 0`, for every `θ ≥ 1`, and for all three pair rules. `stacked_contrast` states this next to the theorem for isolated pairs: the original target is designable if and only if `φ` is satisfiable. The targets for `θ ≥ 1` have loops with five helices, so they need `canonical_five`. The first hint was a computation: the stacked target of the unsatisfiable formula (x, x, x) has a design (`data/inflate_log.txt`).

**Large loops** (`canonical_degree`). In a designable canonical target at most 504 inner helices start on a loop (504 helices on the exterior loop), for every `θ` and all three rules. If three helices on a loop start with the same letters, the outer ends of two of them can be exchanged without changing the score, and there are 252 different outer ends. The bound is not sharp.

### 6.2 Proof idea

All unpaired sites get `A`. A stacked helix shows a two-letter label to each of its two loops.

1. At most four helices, `θ ≥ 1` (`unique_core`, `exists_labels`): all pairs are C–G or G–C. If the labels around every loop are different, and if the two neighbours of a helix that touches both of them start with different letters, the target is the only optimum. The proof looks at a pair of minimal span in which an optimal rival differs from the target.
2. `θ = 0`, or five helices: four labels are not enough, so A–U pairs are used at the outer end of helices with two pairs and as second pairs of longer helices. A rival can now leave such an `A` unpaired and use another one. `Good` lists the local conditions that exclude this, and `Good.unique` proves uniqueness from them.
3. `selectLab` chooses the labels of a loop from lists with at most 21 vectors. `selectLab_ok` checks all loop shapes by kernel computation: 8 states of the closing helix for `θ ≥ 1` and 12 for `θ = 0`, all patterns of long and short helices, all patterns of unpaired sites. `letters_good` proves that the word satisfies `Good`.
4. Wobble pairs do not help a rival: to reach the score of the target it must use all letters C, G and U, and then it has no wobble pair (`saturate`).

*Why the gadgets fail.* In `rna-complexity` the state of a wire is forced because an isolated pair between two clusters has no freedom. Two stacked pairs have four labels from C and G alone, and the target cannot prescribe them.

### 6.3 Computed

* The label rule was tested before the proof with an exact folding program: 80,000 random targets with up to 202 sites, `θ = 0, 1, 2, 3`, three pair rules, 0 failures. Changing one pair of the word destroys the design in 10 to 20 percent of the cases (`data/label_rule_log.txt`).
* The excluded shape: for 6,000 random targets with such a loop (`θ = 1, 2, 3`) a search with random letters found a design for each of them (same log). The restriction `FiveOK` therefore seems to belong to the rule, not to the problem. This is not proved.
* Census of all canonical targets with loop degree at most 4: `θ = 0` (n ≤ 19), `θ = 1` (n ≤ 23), `θ = 2` (n ≤ 24), `θ = 3` (n ≤ 27). Each of them has a design with the letters A, C, G (`canonical_census_log.txt`).
* Exterior loops with 5 to 9 separated hairpins of two pairs have designs with all four letters. For 10 hairpins a random search of 4,000 labelings found none; this proves nothing (`canonical_degree_log.txt`).

### 6.4 Not settled

* Loops with 6 to 504 helices, and the excluded shape with five. NP-completeness of the general canonical problem is neither proved nor refuted. A reduction would need targets with such loops.
* The membership of the canonical problem in NP is not formalized.

## 7. Track 1B: the Full Turner model

* **Membership in NP** (Lean, `turner_in_NP`). The instance is a dot-bracket string, without prescribed letters. It is designable if and only if some word of the same length passes the verifier `verifyT`, which makes at most `600 (n+1)³` steps. The verifier is the verified dynamic program with multiplicities.
* **The combinatorial reduction does not transfer** (Lean, `reduce_collapse`, `gadget_contrast`, `gadget_contrast_zero`). For every formula, the target of the reduction in `rna-complexity` has positive energy for every word (`loose_energy`), so it is undesignable in the Turner model. The theorems that describe the reduction are imported from `rna-complexity`, including the equivalence with satisfiability in the maximum-pair model.
* **Helices cannot be avoided** (Lean, `designable_openings`). A designable target with `p` pairs has more than `p / 38` places where a pair between two neighbouring interior or hairpin loops can be opened.

**Search for stacked gadgets** (computed, `cpp/gadget_search.cpp`). A reduction needs a wire: a part of the target that forces a relation between two distant places in all designs. Two base pairs are called *coupled* if the set of their types (CG, GC, GU, UG, AU, UA) in designs is not a product set.

| Search | Scope | Result |
|---|---|---|
| All words (`gadget_small_log.txt`) | lengths 10 to 15, 1.07·10⁹ words at length 15; every structure | 345 of 2,480 structures with pairs are designable at length 15, 19 of them with at most 100 designs, some with a single one. Couplings are frequent for neighbouring pairs. In one helix with three or more pairs between the two pairs, the only coupled case up to length 15 is `(((((...)))))`. |
| Helix between two motifs (`gadget_wire_log.txt`) | 8 outer × 8 inner motifs (hairpins, bulge, interior loops, multiloops), helices with 2 to 8 pairs | 2 pairs: 45 of 64 targets look coupled; 5 pairs: 1 (`(((((...)))))`). **6, 7 and 8 pairs: all 36 combinations of end types have an explicit design, for all 64 targets.** |
| Chains of short helices (`gadget_chain_log.txt`) | 1 to 6 helices with 2 or 3 pairs, 5 kinds of interior loops between them | From three helices on, the types of the outermost and the innermost pair always form a product set. |

All 16,549 designs of the second and third search are stored (`data/gadget_wire_words.txt`, `gadget_chain_words.txt`). The verified program `tier1dp` confirms for each of them that the target is the only structure of minimum free energy and that the end pairs have the stated types (`gadget_check_log.txt`).

A combination for which a design is listed is certain. "No design found" in the second and third search is the result of a heuristic search and proves nothing.

*What this means.* In these families a helix with six pairs erases the type of its end pair, and chains of short helices erase it after two loops. A reduction that sends a state along helices as the type of a pair cannot use them. The searches do not cover other motifs or states made of several letters, and they do not show that the problem is easy.

**`full_turner_NPComplete` is not proved.** Whether designability in the Full Turner model is NP-hard remains open.

## 8. Related work

Searched on 8 December 2026 with web search and OpenAlex. Bibliographic data were compared with OpenAlex. "Read" says how much of a text was read for this section.

| Work | Content | Relation |
|---|---|---|
| É. Bonnet, P. Rzążewski, F. Sikora, *Designing RNA Secondary Structures Is Hard*, J. Comput. Biol. 27 (2020), [doi:10.1089/cmb.2019.0420](https://doi.org/10.1089/cmb.2019.0420), [arXiv:1710.11513](https://arxiv.org/abs/1710.11513) | NP-hard in the Watson–Crick maximum-pair model if some letters are prescribed | leaves the problem without prescribed letters open |
| J. Foote, *RNA inverse folding without prescribed bases is NP-complete in the Watson–Crick maximum-pair model*, preprint, Zenodo, 30 November 2026, [doi:10.5281/zenodo.24676172](https://doi.org/10.5281/zenodo.24676172). Read: LaTeX source and README | NP-completeness for Watson–Crick pairs and minimum span 0, by a reduction from hypergraph colouring and a computer check of six instances; the record says that an end-to-end formal verification is outstanding | **The same statement as `isolated_NPComplete` in `../rna-complexity`**, with a different proof. No wobble pairs, no minimum span, no canonical or Turner model |
| J. Haleš, A. Héliou, J. Maňuch, Y. Ponty, L. Stacho, *Combinatorial RNA Design*, Algorithmica 79 (2017), [doi:10.1007/s00453-016-0196-x](https://doi.org/10.1007/s00453-016-0196-x) | characterizations and algorithms for classes of targets in the maximum-pair model | unrestricted rivals |
| T. Boury, S. Gardelle, L. Bulteau, Y. Ponty, Algorithms Mol. Biol. 20 (2025), [doi:10.1186/s13015-025-00278-6](https://doi.org/10.1186/s13015-025-00278-6) | linear time if all helices have at least three pairs: designable if and only if two motifs are absent (a loop with five or more helices; a loop with three or more helices and an unpaired site). Read: summary | unrestricted rivals. With canonical rivals, targets with both motifs are designable (section 6) |
| T. Boury, L. Bulteau, Y. Ponty, *RNA Inverse Folding Under Stacked Base Pair Maximization*, WABI 2026, [doi:10.4230/LIPIcs.WABI.2026.12](https://doi.org/10.4230/LIPIcs.WABI.2026.12). Read: model, main statements, conclusion | **closest model**: target and rivals without isolated pairs, but the score is the number of stacks. Linear-time designs if all helices are long enough, with a length that grows with the logarithm of the loop degree | there, long helices make loops of every degree designable; with the number of pairs as score, loops with more than 504 inner helices are undesignable for every helix length (`canonical_degree`). Their Lemma 1 (a loop with too many short helices is undesignable) uses the same exchange of two equal helices as `canonical_degree`. The authors leave the complexity open, suspect NP-hardness, and call the full Turner model elusive |
| H.-T. Yao, C. Chauve, M. Régnier, Y. Ponty, *Exponentially Few RNA Structures are Designable*, ACM-BCB 2019, [doi:10.1145/3307339.3342163](https://doi.org/10.1145/3307339.3342163). Read: abstract | the share of designable structures decays exponentially, from forbidden local motifs | about the number of targets; section 4 bounds the probability of every single target |
| M. Schnall-Levin, L. Chindelevitch, B. Berger, ICML 2008, [doi:10.1145/1390156.1390270](https://doi.org/10.1145/1390156.1390270). Not read | hardness of a general design problem; according to later papers for an unbounded alphabet | |
| [arXiv:2311.08339](https://arxiv.org/abs/2311.08339), [arXiv:2402.17206](https://arxiv.org/abs/2402.17206), [arXiv:2602.13610](https://arxiv.org/abs/2602.13610). Read: parts | proofs of undesignability in the Turner model by rival structures and motifs; bounds for the probability of single targets | bounds for given structures, no statement on decay with the number of pairs was found there |

Not found in these searches: a result on the complexity of design in the full Turner model without prescribed letters; a paper on maximum-pair design with canonical targets and canonical rivals; a machine-checked Zuker, McCaskill or Nussinov algorithm. A few searches without a hit are weak evidence of absence.

## 9. Files

| Path | Content |
|---|---|
| `formal/Tier1/Core.lean`, `Tree.lean`, `Trace.lean`, `Boltz.lean`, `Verifier.lean` | executable programs, no Mathlib |
| `Grammar.lean`, `Spec.lean`, `Sums.lean`, `Steps.lean`, `Zuker.lean`, `TraceSound.lean`, `McCaskill.lean`, `Unique.lean`, `Examples.lean` | Track 3 and membership in NP |
| `Merge.lean`, `Variants.lean`, `Ceiling.lean`, `Families.lean`, `SharpStem.lean`, `Length.lean` | Track 2 |
| `Labels.lean`, `Collapse.lean` | Track 1A, at most four helices, `θ ≥ 1` |
| `Rule.lean`, `Good.lean`, `Letters.lean`, `LettersGood.lean`, `Collapse5.lean` | Track 1A, `θ = 0` and five helices |
| `Trees.lean`, `Stacked.lean`, `LargeLoops.lean` | Track 1A, stacked hard targets and large loops |
| `TurnerGadget.lean` | Track 1B |
| `formal/exe/Main.lean` | command line program `tier1dp` |
| `cpp/cubic.hpp`, `cubic_test.cpp`, `enum_dump.cpp`, `compare_lean.py`, `gen_examples.py` | prototype and comparisons, Track 3 |
| `cpp/constants.cpp`, `open_cost.cpp`, `type_bounds.cpp`, `occupancy.hpp`, `helix_decay.cpp`, `slow_decay.cpp`, `long_helix.cpp`, `loop_bound.cpp` | Track 2 |
| `cpp/canonical.hpp`, `canonical_census.cpp`, `canonical_rule.cpp`, `canonical_degree.cpp`, `inflate_test.cpp`, `label_rule.hpp`, `label_rule_lists.hpp`, `rule_search.cpp`, `gen_rule_lists.py`, `label_rule_test.cpp`, `spread_test.cpp` | Track 1A |
| `cpp/gadget_search.cpp`, `check_gadget_words.py` | Track 1B |
| `data/` | logs, strands, checksums of the sibling projects |

## 10. Reproduction

```bash
bash formal/verify_all.sh
```

```bash
sh cpp/reproduce.sh
```

The second script writes only to `data/`. `cpp/gen_examples.py` writes to a file that is given on the command line, so it never overwrites `formal/Tier1/Examples.lean`. The Lean build needs the packages in `formal/.lake/packages` (Mathlib and the RNA library at the revisions in `lake-manifest.json`).

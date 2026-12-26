# Results: two-state structures, masked switches, and H-type pseudoknots

**Pomirleanu Vlad-Andrei** · December 2026

Energies, gaps and barriers in dcal/mol (100 dcal/mol = 1 kcal/mol), 37 °C. "Lean" = proved in Lean 4.34.0-rc1. "Computed" = C++ only.

* Part A uses the Full Turner 2004 model with dangles `-d2` ([`FULL_MODEL.md`](../turner-designability/FULL_MODEL.md)).
* Part B uses strict Watson–Crick pair counting, and the integer H-type pseudoknot model ([`PK_MODEL.md`](PK_MODEL.md)).

## Verification status

`formal/verify_all.sh` passed from a clean build (`formal/.lake/build` deleted before; log: [`formal/verify_all.log`](formal/verify_all.log)):

* 47 modules built, one at a time with `LEAN_NUM_THREADS=1`: 29 of this project and 18 of `turner-designability`, which are only read;
* 47 modules replayed by `leanchecker`, one at a time;
* 61 headline theorems (`formal/audit/Headline.lean`) use only `propext`, `Classical.choice`, `Quot.sound`;
* source scan of the 47 files: no `sorry`, `admit`, `native_decide`, `axiom`, `implemented_by`, `extern`;
* parameter audit: the 12,849 table entries in Lean are equal to `rna_turner2004.par`.

## Part A. Two-state and masked designs (`formal/Switches/`)

### Definitions (`Defs.lean`)

* `TwoStateMFE w T1 T2 bal gap`: both structures are compatible with `w`, their energies differ by at most `bal`, and every third structure costs at least `gap ≥ 1` more than both.
* `Bistable w T1 T2 p1 p2 B`: the structures exclude each other, `P(T1 | w) ≥ p1`, `P(T2 | w) ≥ p2`, and every path of single-pair steps between them, in both directions, of any length and through any secondary structures, reaches an energy at least `B` above both.
* `MaskedSwitch w Ta Tb mask pa pb`: `P(Ta | w) ≥ pa`, and `P(Tb | w, mask) ≥ pb` if all sites of `mask` are unpaired. The masked probability is the conditional probability in the same ensemble (`maskedP_eq`); binding energies are not part of the model.

### Soundness (`Sound.lean`, `PairRefute.lean`)

* `twoState_of_cut`: take a pair `p` of `T1` and a pair `q` of `T2` that exclude each other. If `T1` is the unique optimum without `q`, and `T2` the unique optimum without `p`, then `{T1, T2}` is a strict two-state pair. Two ordinary Zuker certificates are enough.
* `bistable_of_check`: one McCaskill certificate for both probabilities, one graded Zuker certificate for the barrier.
* `impossible_of_tree`: decision trees that exclude a pair `{T1, T2}` for all words.

### S1. Bistable pairs (Lean, `BistableDesigns.lean`)

Both states have exactly the same energy. The gap is exact: the third structure is named in the theorem.

| | `hairpin26_switch` | `rod35_switch` | `junction43_switch` |
|---|---|---|---|
| word | `AGCCAGCCACCGCUGGCAACAGCGGA` | `AGGCUCUUAGUGGAGCCAGCCCUCUACUGAGGGCC` | `GGCGGGGGGCGGACUUCCGCCGCGGGCUAAGGCCCGGCCCGCA` |
| `T1` | `.((((((....)))))).........` | `.((((((....)))))).((((((....)))))).` | `.(((((.(((((....))))).(((((....))))).))))).` |
| `T2` | `.........((((((....)))))).` | `.((((((((((((((......))))))))))))))` | `((((((((.....))))))))(((((((.......))))))).` |
| ΔG(T1) = ΔG(T2) | −1130 | −2210 | −2870 |
| gap to the third structure | 290 | 180 | 180 |
| `P(T1)` ≥ | 49.10 % | 47.35 % | 46.12 % |
| `P(T2)` ≥ | 49.10 % | 47.35 % | 46.12 % |
| all other structures ≤ | 1.80 % | 5.30 % | 7.76 % |
| barrier in both directions ≥ | **1250** (12.5 kcal/mol) | **1770** (17.7 kcal/mol) | **1210** (12.1 kcal/mol) |

`three_switches` states the common form: at least 45 % in both states, at most 10 % in the rest.

### S2. Masked switches (Lean, `MaskedDesigns.lean`)

| | `mask26_switch` | `mask43_switch` |
|---|---|---|
| word | `AGCCACCGCGAGGUGGCAACAUCUCA` | `AGCCCCAGGCGCCUCGGCGCCGGUCUCUGGUGAGACAGGGGCC` |
| free: `Ta` | `.((((((....)))))).........` | `.(((((.(((((....))))).(((((....))))).))))).` |
| masked: `Tb` | `.........((((((....)))))).` | `.......(((((....)))))((((((((......))))))))` |
| mask (sites from 0) | 1..6 | 1..5 |
| `P(Ta \| w)` ≥ | **99.43 %** | **97.83 %** |
| `P(Tb \| w, mask)` ≥ | **99.33 %** | **97.75 %** |
| ΔG(Ta), ΔG(Tb) (computed) | −1250, −790 | −2760, −2390 |
| `P(Tb \| w)` without mask (computed) | 0.06 % | 0.24 % |

### S3. Impossible pairs (Lean, `Impossibility.lean`)

`ImpossiblePair T1 T2`: the structures exclude each other; each of them is designable; some word is compatible with both, so the union of the pairings is bipartite; and **no word** has them as its strict two best structures, for any balance.

| Theorem | `T1` | `T2` | gaps of the single designs |
|---|---|---|---|
| `shift9_impossible` | `.((....))` | `((....)).` | 130, 260 |
| `shift13_impossible` | `.((.(....).))` | `((.(....).)).` | 260, 280 |
| `twice26_impossible` | `((((....)))).((((....)))).` | `.((((....)))).((((....))))` | 390, 270 |

* The first two pairs are the same motif in two registers. The proofs are decision trees with 34 and 181 leaves.
* **`exchange_impossible`, all sizes:** let `T1 = A B` and `T2 = A' B'` with `A ≠ A'` on one interval and `B ≠ B'` on the next. Then `{T1, T2}` is never a strict two-state pair: `E(A B') + E(A' B) = E(A B) + E(A' B')`, so one of the mixed structures is not worse than the worse target. The third pair of the table is an instance. A switch has to be one connected change.
* **Computed, all 4ⁿ words** (`data/pair_scan/`): pairs of designable targets that exclude each other, and how many of them no word realises.

| n | 8 | 9 | 10 | 11 | 12 | 13 |
|---|---:|---:|---:|---:|---:|---:|
| designable targets | 2 | 5 | 10 | 23 | 48 | 95 |
| pairs that exclude each other | 0 | 5 | 31 | 202 | 965 | 4,007 |
| realised by no word | 0 | 2 | 7 | 85 | 469 | 2,214 |

  So 9 is the smallest length of an impossible pair, and at 13 sites more than half of the pairs are impossible.

### S4. A two-state family of all sizes (Lean, `InfiniteSwitch.lean`)

Word `A Gᵖ A⁸ Cᵖ A⁸ Gᵖ A` with `3p + 18` sites. The C's pair with the left G's or with the right G's.

* `switch_family`: for **every `p ≥ 3`** the two hairpins have the same energy `620 − 330p`, and every third structure costs at least **290** more. The value 290 is exact for all sizes.
* `switch_family_barrier`: for every `p ≥ 3` all paths between the two hairpins climb at least **580** (5.8 kcal/mol), in both directions.
* Computed: `P` of each state is between 49.2 % and 49.5 % for p = 3..11. A fixed bound for all `p` is impossible, because every stacked pair can open (`prob_le_openings` in `turner-designability`).

## Part B1. Crossing arcs with strict Watson–Crick pair counting (`formal/Pseudoknots/Crossing.lean`, `Combinatorial.lean`, `Motifs.lean`, `CrossingFamilies.lean`)

A structure is a matching on `n` sites. Arcs join complementary letters at distance greater than `θ`. A matching is designable in a class if for some word it is the only legal matching of maximum size in the class. Classes: all matchings; two-page matchings (the arcs can be drawn on two pages without crossings); noncrossing structures and H-type pseudoknots; noncrossing structures.

**All crossings allowed (Lean)**

* `unrestricted_iff`, `θ = 0`, exact: designable are the matchings with at most one pair, and those with two pairs on four sites. Nothing else.
* `unrestricted_bound`, every `θ`: a designable matching has at most `2(2θ + 1)` pairs, for every length of the word. This is 2 for `θ = 0` (sharp) and 14 for `θ = 3`.

**Two pages, `θ = 0` (Lean)**

* `htype_iff`, exact: an H-type pseudoknot is designable among all two-page matchings **if and only if it has no unpaired site**. Both stems may have any length. The same words design it among noncrossing structures and H-type pseudoknots (`htype_separation`).
* `twoPage_unpaired`: a two-page matching with an unpaired site and at least two pairs has no design.
* `four_pairs_undesignable`: no secondary structure with four or more pairs has a design. Three pairs are possible: `((()))` is designed by `ACAUGU` (`three_pairs_designable`).

**The classical motifs (Lean).** A loop with five arcs (`m5`) and a loop with three arcs and an unpaired site (`m3•`) stay obstructions, on two pages (`m5_undesignable`, `m3dot_undesignable`) and with all crossings (`motifs_unrestricted`). They are no longer special. Already the plain helix with `m ≥ 4` pairs is designable among secondary structures and undesignable on two pages (`helix_separation`, all `m`).

**All `θ`, in particular `θ = 3` (Lean).** `perfect_htype`: the pseudoknot `(ᵃ[ᵇ)ᵃ]ᵇ` is designable on two pages for every `θ ≤ min(a, b)`; for `θ = 3` this means `a, b ≥ 3` (`perfect_htype_three`). Among all matchings it has no design if `a + b > 2(2θ + 1)`, for `θ = 3` from 15 pairs on.

**Not settled for `θ = 3`:** an exact characterization for all matchings and for H-type pseudoknots with unpaired sites, whether 14 is attained, and the fate of `m5` and `m3•` on two pages. With `θ = 3` unpaired sites no longer exclude a design: for n = 8, 9, 10 all matchings of all four classes are designable (computed).

**Computed, all 4ⁿ words** (`data/crossing/`), `θ = 0`, designable matchings / all matchings of the class:

| n | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---:|---:|---:|---:|---:|---:|---:|
| all matchings | 10 / 10 | 11 / 26 | 16 / 76 | 22 / 232 | 29 / 764 | 37 / 2,620 | |
| two pages | 10 / 10 | 11 / 26 | 22 / 75 | 22 / 225 | 43 / 715 | 37 / 2,347 | 116 / 7,988 |
| of these H-type | 1 | 0 | 2 | 0 | 3 | 0 | 4 |
| noncrossing and H-type | 10 / 10 | 11 / 26 | 23 / 68 | 54 / 176 | 101 / 452 | 225 / 1,156 | |
| noncrossing | 9 / 9 | 21 / 21 | 51 / 51 | 120 / 127 | 283 / 323 | 661 / 835 | |

## Part B2. The integer H-type pseudoknot model (`formal/Pseudoknots/PK*.lean`)

Model and constants: [`PK_MODEL.md`](PK_MODEL.md). "Unique optimum" always means: against **all** noncrossing structures and **all** structures with H-type pseudoknots of the class.

### Foundations (Lean)

* `mem_knotsAt`: the list of H-type pseudoknots that the certificates use is complete. `arcs_injective`: different structures have different pairs.
* `pkUnique_of_check` (`PKZukerSound.lean`): soundness of integer certificates for a unique optimum with a gap. `pk_energy_ge`: the same tables bound the energy of every structure from below.
* `pkProb_of_check` (`PKBoltzmann.lean`): soundness of integer certificates for `P(T | w)` in the ensemble with pseudoknots.
* `designable_of_pk`: a secondary structure that is designable against pseudoknots is designable in the Full Turner 2004 model.

### PK1. Designed pseudoknots (Lean, `PKDesigns.lean`)

| Theorem | Target | Word | ΔG | exact gap | `P ≥` |
|---|---|---|---:|---:|---:|
| `knot12` | `((([[[)))]]]` | `CCCGGGGGGCCC` | −340 | 180 | 84.69 % |
| `knot19`, compact, symmetric | `((((.[[[[.)))).]]]]` | `CCGGUGGGCCCCGGUGCCC` | −890 | **340** | **97.89 %** |
| `knot23`, symmetric | `(((((.[[[[[.))))).]]]]]` | `GCCCCAGCCGCAGGGGCCGCGGC` | −1570 | **350** | **98.67 %** |
| `knot35`, long, asymmetric | `.(((((((..[[[[[.)))))))......]]]]].` | `AGCACUGCCCGCGGCAGCAGUGCAGAUUAGCCGCC` | −1710 | **350** | **98.68 %** |

### PK2. Pseudoknots without a design (Lean, `PKShort.lean`, `PKImpossibility.lean`)

* **`short_stem_undesignable`, all sizes:** no design if one stem has at most two pairs. The other stem, the three loops and the structures on both sides are arbitrary. Opening the short stem gives a hairpin that is at least as good for every word: a stem with two pairs gains at most 340, the pseudoknot costs at least 980 plus 10 for each unpaired site, and no hairpin loop exceeds the difference (`hairpin_le`).
* `short23_spec`: `((((((((.[[.)))))))).]]` reaches −1630 and has no design.
* `tight15_undesignable`: `((([[[...)))]]]`, both stems with three pairs, reaches −330 and has no design (tree with 1,387 leaves).
* **`frustrated18_spec`**: `(((...[[[)))...]]]`, both stems with three pairs, reaches −300. The word `GGGCUGGGCCCCCGAGCC` makes it better by 20 than everything with a proper part of its pairs, so no deletion of pairs explains the failure. Still no word has it as its unique optimum (tree with 1,543 leaves and 25 rivals, 6 of them pseudoknots).
* `three_is_sharp`, `smallest_knot`: three pairs in both stems can be enough (`knot12`). The smallest designable H-type pseudoknot has 12 sites.
* Computed: direct enumeration of all 2,985,984 and 191,102,976 compatible words confirms the two trees; the best margins against all rivals are −20 and 0. With stems of 3 or 4 pairs and loops of at most 2 sites all 108 targets have designs (`data/pk_scan/`).

### PK3. A family of all sizes (Lean, `PKInfinite.lean`)

Word `Gᵖ A C^q A Cᵖ A G^q`, target `(ᵖ . [^q . )ᵖ . ]^q`: stems with `p` and `q` pairs, three loops with one site.

* `knot_family`: for **all `p, q ≥ 5`** the pseudoknot is the unique optimum, with ΔG = `1670 − 330(p + q)` and gap exactly **340** (3.4 kcal/mol), independent of both sizes. The symmetric case is `p = q`.
* Computed: `P` is between 97.0 % and 97.1 % for q = 5, 6, 7 and p = 5..12.

## Scope

* All statements are about the models. Barriers are energies of the highest structure on paths of single-pair steps through secondary structures; rates are not modelled.
* The pseudoknot class is smaller than that of Dirks and Pierce, and it has no steric rule for the loops ([`PK_MODEL.md`](PK_MODEL.md)). Long stems with loops of one site, as in PK3, are not realistic molecules. Uniqueness is not claimed against pseudoknots outside the class.
* The words were found by simulated annealing. Their properties are certified, their optimality is not.
* Computed statements (exhaustive scans, probabilities without a theorem) depend on the C++ programs.

## Files

| Path | Content |
|---|---|
| `formal/Switches/Defs.lean`, `Sound.lean` | definitions, certificates for two-state and masked designs |
| `formal/Switches/BistableDesigns.lean`, `MaskedDesigns.lean` | S1, S2 |
| `formal/Switches/PairRefute.lean`, `Impossibility.lean` | S3 |
| `formal/Switches/Strip.lean`, `InfiniteSwitch.lean` | S4 |
| `formal/Pseudoknots/Crossing.lean`, `Combinatorial.lean`, `Motifs.lean`, `CrossingFamilies.lean` | crossing matchings |
| `formal/Pseudoknots/PKTurner.lean`, `PKFaithful.lean`, `PKCrossCheck.lean` | energy model and its checks |
| `formal/Pseudoknots/PKZukerSound.lean`, `PKBoltzmann.lean`, `PKRefute.lean` | certificates for optima, probabilities, impossibility |
| `formal/Pseudoknots/PKDesigns.lean`, `PKShort.lean`, `PKImpossibility.lean`, `PKInfinite.lean` | PK1, PK2, PK3 |
| `formal/*/Certs*.lean`, `PairTrees.lean`, `PKCerts.lean`, `PKTrees.lean` | generated data, checked by the kernel |
| `tools/switch_explorer.cpp`, `pair_scan.cpp`, `pair_refute.cpp` | searches, exhaustive scan and trees for part A |
| `tools/pk.hpp`, `pk_explorer.cpp`, `pk_scan.cpp`, `pk_refute.cpp`, `pk_family.cpp`, `crossing_scan.cpp` | solvers for part B |
| `tools/gen_*.py` | generators of the Lean data |

## Reproduction

* `cd formal && rm -rf .lake/build && ./verify_all.sh`: everything in Lean, one module at a time with one thread.
* `tools/reproduce.sh`: all logs, scans, certificates and trees (about 4 minutes on 12 cores; not at the same time as a Lean build).
* The sources of `turner-designability` are only read. `formal/library.sha256` fixes the versions that are used.

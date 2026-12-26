# Results: five frontiers of certified RNA design

**Pomirleanu Vlad-Andrei** · December 2026

Model: Full Turner 2004 with dangles `-d2`, exact integers in dcal/mol (100 dcal/mol = 1 kcal/mol), from the official file `rna_turner2004.par` of ViennaRNA 2.8.0 (pinned by checksum in `../turner-designability/data/vienna`). The Lean library `FullTurner` and the C++ engine of `../turner-designability` are used read-only. "Lean" = proved in Lean 4.34.0-rc1. "Computed" = C++ only.

## Verification status

`bash formal/verify_all.sh` passed from a clean build (`formal/.lake/build` deleted before; log: [`formal/verify_all.log`](formal/verify_all.log), 22 minutes):

* 45 modules built one at a time with `LEAN_NUM_THREADS=1`: 28 of this project and 17 of the libraries `Turner` and `FullTurner`, which are read from `../turner-designability`;
* `leanchecker` replay of the 45 modules, one after the other;
* axiom audit of 88 headline theorems (`formal/audit/Headline.lean`): only `propext`, `Classical.choice`, `Quot.sound`;
* source scan of the 45 files: no `sorry`, `admit`, `native_decide`, `axiom`, `implemented_by`, `extern`;
* parameter audit: 12,849 free-energy entries and 12,878 enthalpy entries are equal to the official file.

A single `lean` process is limited to 5 GB (`lakefile.toml`). Long kernel computations are split into parts for this reason.

## Overview

| Frontier | Main Lean theorems | Result |
|---|---|---|
| 1 Neutral networks | `network11_components`, `valley11`, `orientation`, `neutral_walk23` | exactly 6 islands; a valley at distance 2; a walk that changes all 23 letters |
| 2 Landscapes | `trap_barrier`, `funnel_constant`, `landscape_separation` | exact barrier 11.7 kcal/mol against funnel constant 1.9 kcal/mol for the same target |
| 3 Temperature | `unique_on_interval`, `prob_on_interval`, `phase_diagram`, `*_stable` | four motifs stable on all of [20 °C, 42 °C]; one word with three folds |
| 4 Dimers | `always_dimer`, `no_antidimer`, `dimer_trap`, `*_antidimer` | a positive gap at 1 mol/l is **impossible**; certified designs up to 1 µmol/l |
| 5 Synonymous design | `protease_design`, `tag_design`, `code_impossibility` | two designs; 18,432 synonymous words that all miss a designable fold |

**The standard concentration.** A positive gap `E_duplex ≥ 2 E(T) + gap` at 1 mol/l does not exist for any word and any target with a pair (`positive_gap_impossible`). The statement with an explicit strand concentration is in Frontier 4.

## Frontier 1. Neutral networks

`NN T` is the graph of all words with `UniqueMFE w T 1`; edges join words with Hamming distance 1. `NNx T` also allows to replace both letters of one target pair at once.

**For all targets (Lean).** `orientation`: along every path in `NN T` each pair of `T` keeps its orientation (purine on the 5' side or on the 3' side). A point mutation cannot turn A-U, G-U, G-C into U-A, U-G, C-G. Therefore designs with opposite orientation of one pair are never connected, and `NN T` has at least as many components as realised orientations (`components_ge`).

**The complete network of `(((....).))` (Lean).**

* `network11_complete`: exactly 12 of the 4¹¹ words design this target.
* `network11_components`: `NN T` has exactly **6** connected components (sizes 3, 1, 1, 3, 1, 3).
* `network11x_components`: with pair exchanges still exactly **3** components. The disconnection is not only an effect of orientation.
* `valley11`: `GCCCUCGGAGC` and `GCCUCCGGAGC` have distance 2 and the same orientation of all pairs, and lie in different components. `GCCCUCGGAGC` has no neutral neighbour at all (`valleyLeft_isolated`).

**A hairpin (Lean).** `hairpin16_components`: for `((((((....))))))` all 2⁶ = 64 orientations are realised, each by a design with a gap of at least 180. The network has at least 64 components.

**Complete divergence (Lean).** `neutral_walk23`: for the bulged stem `.((((.((((....)))))))).` a walk of 23 point mutations leads from `UGUCGAGGGCCUGGGCCCCGACC` to `AACUACAAAUGACAAUUUUAGUA`. The two words differ in **all 23 letters**. Each of the 24 words has the target as its unique optimum with a gap of at least 160.

**Computed, all 4ⁿ words** (`data/neutral/scan_*.txt`; targets with at least one pair):

| n | 8 | 9 | 10 | 11 | 12 | 13 |
|---|---:|---:|---:|---:|---:|---:|
| designable targets | 1 | 4 | 9 | 22 | 47 | 94 |
| disconnected under point mutations | 1 | 4 | 9 | 19 | 44 | 87 |
| more components than orientations | 0 | 1 | 7 | 15 | 30 | 69 |
| disconnected also with pair exchanges | 0 | 1 | 2 | 5 | 13 | 30 |

A walk for the 43-nt junction that changes all 43 letters, with gaps of at least 70, was also found (computed, `data/neutral/walk_junction43.txt`).

## Frontier 2. Funnel against glass

The landscape of a word is the graph of all its secondary structures; a step adds or removes one pair. `BarrierIs w S T B`: some path from `S` to `T` climbs at most `B` above `E(S)`, and **every** path climbs at least `B`. `Funnel w T B`: from every structure there is a path to `T` that never climbs more than `B`.

Both words have the target `.((((.((((....)))))))).` (Lean, `landscape_separation`):

| | glassy word | funnel |
|---|---|---|
| word | `AGCCGCGGUGGCGGCACCCGGCA` | `ACUAGAUGCCGAAAGGCACUAGA` |
| `P(T \| w)` at 37 °C | ≥ 99 % (computed 99.03 %) | ≥ 97 % (computed 97.24 %) |
| E(T) | −1430 | −1050 (computed) |
| worst start | trap `.(((((....)))))........`, E = −1080, no pair of the target | `.((..........((...)))).`, E = 600 (computed) |
| barrier from there | **exactly 1170** (11.7 kcal/mol) | **exactly 190** (1.9 kcal/mol) |
| all other structures | | at most 190 |

* Lower bound for the trap: a set of 68 structures that contains the trap and cannot be left below the energy 90 (`escape_of_basin`). Upper bound: an explicit path of 13 steps.
* Funnel: the kernel goes through all 3774 structures of the word. Each one is the target, or has a lower neighbour, or is one of 12 local minima with an explicit path of two steps to a lower structure.
* `funnel_constant`: 190 is the exact funnel constant of the second word. `glassy_no_funnel`: no constant below 1170 works for the first one.

## Frontier 3. All temperatures from 20 °C to 42 °C

`energyAt t w S = ΔH − (t / 310.15) (ΔH − ΔG37)` with the enthalpy tables of the parameter file, for real `t` in Kelvin and without rounding.

**Endpoint theorems (Lean).**

* `unique_on_interval`: a unique optimum at two temperatures, with gaps g and g', is the unique optimum at **every real temperature between them**, with a gap of at least min(g, g').
* `prob_on_interval`: a probability of at least `p` at two temperatures holds at every temperature between them. Reason: `1 / P` is a convex function of `1 / t`.

**Stable motifs (Lean).** Unique optimum and probability at every temperature of [20 °C, 42 °C]:

| Motif | Word | ΔG37 | ΔH | gap ≥ | `P` ≥ |
|---|---|---:|---:|---:|---:|
| `.((((((....)))))).` | `CGGCGGCCUCGGCCGCCA` | −1480 | −8670 | 364 | 99.64 % |
| `.((((.((((....)))))))).` | `CGCGGACCGCCUCGGCGGCCGCA` | −1680 | −10160 | 364 | 99.54 % |
| `.((((..((((....))))..)))).` | `CGGCGGACCGCCUCGGCGGGACGCCA` | −1980 | −12240 | 364 | 99.61 % |
| `.(((((.(((((....))))).(((((....))))).))))).` | `CGGGCCAGGCGCCUCGGCGCCAGGGGCCUCGGCCCCAGGCCCA` | −3350 | −20130 | 359 | 98.60 % |

ΔG37 and ΔH are computed. At 20 °C the gap is at least 432 and `P` at least 99.93 %, 99.92 %, 99.93 %, 99.79 %; the values in the table are those at 42 °C.

**Thermal flip (Lean).** `GUUUGUGGCUACUCUGGGGUUUAGAUCG` has three different unique optima (`thermal_flip`), and `phase_diagram` is the complete picture between 20 °C and 42 °C:

| Temperature | unique optimum | gap |
|---|---|---|
| 20 °C up to T₁ | `(.((..((((.......))))..)).).` | ≥ 70 at 20 °C |
| T₁ = 310.15 · 214/219 K = 29.92 °C | both neighbours optimal | |
| T₁ to T₂ | `(((((.(.((......)).).)))))..` | 40 at 37 °C |
| T₂ = 310.15 · 135/134 K = 39.31 °C | both neighbours optimal | |
| T₂ to 42 °C | `............((((.....))))...` | ≥ 41 at 42 °C |

**Conventions of the temperature law.** The affine law holds exactly for the energy defined above. ViennaRNA differs in three details at temperatures other than 37 °C: it truncates each table entry to an integer, it sets positive dangles and mismatches of exterior loops and multiloops to 0, and it caps the asymmetry term after rescaling. Between 20 °C and 42 °C the second rule concerns only 4 of the 240 entries in question (5' dangles), and the third one only internal loops with an asymmetry of five or more sites. The asymmetry term has the enthalpy 320 per site below the cap and is constant from the cap on; the logarithmic term beyond 30 sites has no enthalpy. With both clipping rules the gaps and probabilities of the four motifs are the same to all printed digits (computed, `data/thermal/words.txt`). The truncation is not modelled.

## Frontier 4. Homodimers

Two copies of `w` form the chain `w|w` with a nick. Structures are all noncrossing structures on this chain. The loop with the nick is an exterior loop. A structure with a pair between the strands has in addition `DuplexInit` = +410 (section `Misc` of the parameter file). `DimerGap w T g`: every structure with a pair between the strands has `E_duplex ≥ 2 E(T) + g`.

**A perfect monomer that dimerises (Lean, `dimer_trap`).** `AGCUGGCGGGCCGGCCGGCA`, target `.((((((......)))))).`:

* as a single strand `P ≥ 99.10 %`, E(T) = −1210, gap 380;
* two copies: `.((((((.((((.((((((.` + `.)))))).)))).)))))).` has energy −3890 against −2420 for two hairpins, 14.7 kcal/mol lower;
* the dimer stays below two monomers at every strand concentration from 1 nmol/l on.

**Dimerisation is unavoidable at 1 mol/l (Lean, for all words and all targets).**

* `swap_energy`: replace the pairs on the way to a hairpin loop of `T` by the corresponding pairs between the two copies (domain swap). Every loop of `T` then occurs twice, and only the hairpin loop changes. The energy is exactly `2 E(T) + 410 + (energy between the two copies of the hairpin loop) − 2 (hairpin loop)`.
* `swap_gain`: for every hairpin loop, of any size and with any letters, the last three terms are together at most −60. The 22 special loops need pairs between the two copies of the loop.
* `always_dimer`: for every word and every structure `T` with a pair there is a dimer structure with energy at most `2 E(T) − 60`.
* `no_antidimer`, `positive_gap_impossible`: `DimerGap w T g` implies `g ≤ −60`. **A positive gap at 1 mol/l has no solution.**

**What is possible (Lean).** The standard state is 1 mol/l. At the strand concentration `c` a dimer structure is rarer than the monomer structure exactly if `E_duplex + RT ln(1/c) > 2 E(T)` (`ratio_lt_one`). The designs are certified for every `c ≤ 1 µmol/l`:

| Target | Word | `P` ≥ | gap at 1 mol/l | gap for all c ≤ 1 µmol/l |
|---|---|---:|---:|---:|
| `.((((((......)))))).` (target of the word above) | `AGUGGCACAGUACUGCCACA` | 99.10 % | −60 | ≥ 791 |
| `.((((.((((......)))))))).` | `CGGAGUGGCACAGUACUGCCCUCCU` | 99.15 % | −60 | ≥ 791 |
| `.((((.((((......)))).)))).` | `AGUGCGGGGACAGUACUCCCGGCACA` | 99.08 % | −60 | ≥ 791 |
| `.((((..((((......))))..)))).` | `CGCCCCGGGCACAGUACUGCCAAGGGCA` | 99.01 % | −60 | ≥ 791 |
| `.(((((.(((((....))))).(((((....))))).))))).` | `AGGGCCAGGCGCUCCGGCGCCAGGGGCUCCGGCCCCAGGCCCA` | 99.06 % | −520 | ≥ 331 |

* `optimal_gaps`: the first four words attain the universal bound −60, so no word for any target with a pair does better at the standard concentration.
* The four hairpin loops are the special loop `A(CAGUAC)U`. Which loops are possible was decided by the exhaustive table `data/dimer/loops.txt` (computed): the best swap energies are −60 (6 sites), −90 (8 sites), −180 (4 and 5 sites) and lower for all other sizes.
* Junction: −520 = 410 − 930 is the energy of two junctions fused into one multiloop (computed optimum).
* `dimer_separation`: for the same target and at every strand concentration between 1 nmol/l and 1 µmol/l the first word prefers the dimer, and the second one is at least 7.91 kcal/mol away from every dimer structure.
* NNDB adds a symmetry term of RT ln 2 ≈ 43 dcal/mol for two-fold symmetric dimers. It is not part of the definition above. It would not change the sign of any result: −60 + 43 < 0 and −1470 + 43 < 0.

## Frontier 5. Fixed translation and forbidden patterns

`Syn p` is the set of all words that the standard genetic code translates into the peptide `p`, without stop codons; `synList p` is its complete list (`mem_synList`).

**Designs (Lean).** Each word encodes the peptide, has the fold as its unique optimum, a GC content between 40 and 60 %, no run of four equal letters, and no pattern `G₃₊ N₁₋₇ G₃₊ N₁₋₇ G₃₊ N₁₋₇ G₃₊`:

| Peptide | Fold and word | gap | `P` ≥ | GC |
|---|---|---:|---:|---:|
| LEVLFQGP (HRV 3C protease site) | `(((((((....)))))))......` `CUGGAAGUACUCUUCCAGGGCCCU` | 290 | 97.41 % | 14/24 |
| YPYDVPDYA (HA tag) | `.....(((((((.......))))))).` `UACCCGUAUGAUGUACCUGAUUAUGCA` | 290 | 96.85 % | 11/27 |

**Impossibility (Lean, `code_impossibility`).** Peptide LEVLFQGP, fold `.......((((.....))))....`:

* without the demand on the translation the fold is easy: `AAAAAAAGGCCGAAAAGGCCAAAA` has gap 380 and `P ≥ 99.74 %`;
* the peptide has 18,432 synonymous words (`protease_space`), and 6,144 of them can form the fold (`compatible_words`);
* **none** of the 18,432 words has the fold as its unique optimum, with any gap. Four rival structures are enough for all of them.

## Cross-checks

* **Parameters.** `tools/check_enthalpies.py` decodes the Lean tables and compares 12,878 enthalpy entries and `DuplexInit` with the official file. The free energies are compared by `check_full_params.py` of `../turner-designability`.
* **Three implementations.** Lean, C++ (`tools/frontier.hpp`) and Python (`tools/thermo_model.py`, `tools/gen_dimer.py`) were written separately. The kernel recomputes 200 random structures (free energy and enthalpy, up to 81 sites) and 200 random structures of two strands, and obtains the C++ energies (`enthalpy_crosscheck`, `dimer_crosscheck`). This comparison found one error in the first version of the C++ engine (enthalpy of 1×3 internal loops); it was corrected before the numbers of this report were produced.
* **Dynamic programs against enumeration** (`data/selftest_log.txt`): 300 complete landscapes, 384 words with all structures of both strands, 1,650 words with 344,341 structures at four temperatures each. No mismatch.
* **Neutral networks.** The scans for n = 8..13 agree with the independent scans in `../turner-designability/data/full_scan` in every target and every number of words (`tools/check_scans.py`).

RNAfold and RNAcofold were not run. The engine for 37 °C was compared with reference outputs of ViennaRNA in the earlier project; the temperature and dimer extensions were not compared with ViennaRNA output.

## Scope

* All statements are about the nearest-neighbour model. Pseudoknots, kissing loops and tertiary contacts are not part of it, neither for one strand nor for two.
* Barriers are energies along paths of single-pair steps; rates are not modelled.
* The dimer results compare single structures, not the complete ensembles of monomer and dimer. Complexes of three or more strands are not considered.
* The searches for the words are heuristic. The certified values are exact or proved bounds; optimality over all words is claimed only where a theorem says so (`no_antidimer`, `network11_complete`).

## Files

| Path | Content |
|---|---|
| `formal/Frontiers/Neutral.lean`, `NeutralNetworks.lean` | Frontier 1 |
| `formal/Frontiers/Landscape.lean`, `FunnelLandscapes.lean` | Frontier 2 |
| `formal/Frontiers/Thermal.lean`, `ThermalMcCaskill.lean`, `ThermalStable.lean`, `ThermalJunction.lean`, `ThermalStability.lean` | Frontier 3 |
| `formal/Frontiers/Dimer.lean`, `DomainSwap.lean`, `AlwaysDimer.lean`, `DimerCheck.lean`, `Concentration.lean`, `AntiDimerJunction.lean`, `AntiDimer.lean` | Frontier 4 |
| `formal/Frontiers/Codons.lean`, `ConstrainedDesign.lean` | Frontier 5 |
| `formal/Frontiers/Parts.lean` | long checks in parts, packed words |
| `formal/Frontiers/All.lean` | imports everything |
| `formal/Frontiers/EnthalpyParams.lean`, `Certs*.lean`, `TreesNeutral.lean`, `CrossChecks.lean` | generated data |
| `tools/*.cpp`, `tools/frontier.hpp` | engines and searches |
| `tools/gen_*.py`, `tools/thermo_model.py`, `tools/certs.py`, `tools/swap_table.py` | second implementation, generators |

## Reproduction

* `bash formal/verify_all.sh`: everything in Lean, one module at a time with one thread.
* `sh tools/reproduce.sh`: self-tests, scans and all generated files; with the argument `search` also the searches for the words.

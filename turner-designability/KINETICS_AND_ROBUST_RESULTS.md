# Results: transcription traps and uncertain parameters

**Pomirleanu Vlad-Andrei** · December 2026

Model: [`FULL_MODEL.md`](FULL_MODEL.md) (Full Turner 2004, dangles `-d2`, 37 °C). Energies in dcal/mol (100 dcal/mol = 1 kcal/mol). "Lean" = proved in Lean 4.34.0-rc1. "Computed" = C++ only.

## Verification status

* `bash formal/verify_all.sh` passed from a clean build (`formal/.lake/build` deleted before; log: `formal/verify_all.log`, 29 minutes, one module at a time with one thread).
* 61 modules built, 61 modules replayed by `leanchecker`: the phases 1 and 2 and the 25 new modules of this report.
* 140 headline theorems use only `propext`, `Classical.choice`, `Quot.sound`; 54 of them belong to this report (`formal/audit/KineticsHeadline.lean`).
* No `sorry`, `admit`, `native_decide`, `axiom`, `implemented_by`, `extern`. The parameter audit (12,849 entries) passes.

## Part A. Folding during transcription

### Definitions (`Kinetics.lean`)

* After `k` letters the molecule is `w[0..k-1]`. The prefix target `T|_k` has the pairs `(i, j)` of `T` with `j < k` (`prefixSS`, `mem_arcs_prefix`).
* A structure is *native* if all its pairs are pairs of `T`. `nativeP T w k` is the equilibrium probability of all native structures of the prefix, `trapP` that of all others; the sum is 1 (`native_add_trap`).
* `PrefixSafe w T p q`: `P(T | w) ≥ p` at full length, and `nativeP T w k ≥ q` for **every** `k = 0..n`. Then no wrong structure ever has more than `1 - q` (`PrefixSafe.no_trap`).
* Folding paths add or remove one pair per step, through any structures and with any length (`FoldingPath`). Every wrong pair has to be broken (`must_break`).

### Why not `P(T|_k) ≥ q` for all `k`

* **Lean, `nucleation_lag`:** for every word and every target with a pair there is a `k` with `P(T|_k | w[0..k-1]) < 5 %`. When the first pair can close, it costs at least 190 dcal/mol.
* **Lean, `literal_safety_impossible`:** the literal demand therefore has no solution for any threshold ≥ 5 %. The open chain has to count as native.

### Certificates

* `prefixSafe_of_check`: the inside tables of the whole word are valid for all prefixes (`inside_take`), so one McCaskill certificate proves safety for all `k`.
* `escape_barrier`: a dynamic program that counts the trap pairs bounds the energy of every structure with exactly one of them. Every path out of the trap crosses this bound.

### 4A. Perfect at equilibrium, wrong during synthesis (Lean, `KineticSeparation.lean`)

| | bulged stem, 23 sites (`bulge_trap`) | three-way junction, 43 sites (`junction_trap`) |
|---|---|---|
| word | `AGCCGCGGUGGCGGCACCCGGCA` | `AGCGCCAGGGCCCUCGGGCCCAGCGGCGCAGGCCGCAGGCGCA` |
| target | `.((((.((((....)))))))).` | `.(((((.(((((....))))).(((((....))))).))))).` |
| ΔG(T) (computed) | −1430 | −3200 |
| `P(T \| w)` | ≥ 99.02 % | ≥ 99.01 % |
| prefix | `k = 16` | `k = 30` |
| trap | `.(((((....))))).`, ΔG = −1080 | `.(((((.(((((....)))))...))))).`, ΔG = −2250 |
| `P(trap \| w[0..k-1])` | ≥ 99.70 % | ≥ 99.44 % |
| all native structures together | ≤ 0.30 % | ≤ 0.56 % |
| escape barrier at this `k` | between 1120 and 1290 (11.2 to 12.9 kcal/mol) | between 990 and 1250 (9.9 to 12.5 kcal/mol) |

* The bulge trap has no pair of the target (`bulge_trap_disjoint`). With all 23 letters present, every path from the trap to the target still climbs at least 800 (`bulge_trap_full_length`).
* `bulge_separation`, `junction_separation`: the same targets have safe words (next table).
* Computed: the 43-nt word certified in phase 2 with `P ≥ 99.08 %` has a native probability of about 10⁻⁶ at `k = 29..33`.

### 4B. Safe words (Lean, `PrefixSafeDesigns.lean`, `PrefixSafeJunction.lean`)

| target | word | `P(T \| w)` ≥ | native probability for every `k` ≥ |
|---|---|---:|---:|
| hairpin, 18 | `AGCGGCCGAAAGGCCGCA` | 99.69 % | 96.6 % |
| bulged stem, 23 | `AGCUGAGUCCUAAUGGACCAGCA` | 99.48 % | 95.4 % |
| 1×1 internal loop, 24 | `AGCCGGGAUCAAUAGAUCGCGGCA` | 99.18 % | 96.4 % |
| 2×2 internal loop, 26 | `AGAUCUUGGCCUUAUGGCCUUGAUCA` | 99.43 % | 95.1 % |
| three-way junction, 43 | `ACACCCAGCCACGAAAGUGGCAGCACCGAAAGGUGCAGGGUGG` | **98.53 %** | 91.1 % |

**The junction misses 99 %.** No word with `P ≥ 99 %` and a native probability of 90 % was found; see the next section.

### 4C. Conflict between equilibrium and safety

* **Lean, `forced_trap` (`ForcedTrap.lean`): an unavoidable trap.** `(.(.(...).).).` is designable (`GGGGGAUUCGCGCA`, gap 30). Every word that designs it has the form `GGGGG...CGCGC.` (`forced_letters`), and after 12 letters the structures with a wrong pair have together at least 57 %. The exact best value is 34.6 % native (computed). `forced_never_safe`: no design of this target keeps a native majority.
* **Computed, all 4ⁿ words for n = 5..14** (`data/kinetics/scan_*.txt`). For each target `T` with a pair: the largest value of `min_k nativeP` over all words with `T` as unique optimum.

| n | 8 | 9 | 10 | 11 | 12 | 13 | 14 |
|---|---:|---:|---:|---:|---:|---:|---:|
| designable targets with a pair | 1 | 4 | 9 | 22 | 47 | 94 | 180 |
| smallest value over the targets | 0.9995 | 0.988 | 0.998 | 0.723 | 0.723 | 0.652 | **0.346** |
| targets with value < 1/2 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |

  For n = 5..7 no target with a pair is designable. The example above is therefore the smallest one. It is a weak design: no word gives it `P ≥ 1/2`. Among the targets with such a word, none is forced into a trap for n ≤ 14.

* **Computed, heuristic search for the 43-nt junction** (`data/kinetics/frontier_log.txt`): the best worst-prefix native probability found for a given equilibrium probability.

| `P(T \| w)` ≥ | 98 % | 98.5 % | 98.75 % | 99 % |
|---|---:|---:|---:|---:|
| best native probability found | 93.7 % | 91.4 % | 88.0 % | 24.6 % |

  These are lower bounds from simulated annealing (two runs of 60 s each), not proved optima.

## Part B. Uncertain loop energies

### Definitions (`Robust.lean`)

* `LoopKind` lists the loops with all their letters: stacks, bulges, internal loops, hairpins, helices in the exterior loop and in multiloops, the closing of a multiloop, an unpaired site of a multiloop. A `ParamVector` gives each of them an arbitrary integer energy. `Turner2004` is the table of the model (`perturbed_turner`).
* `TurnerBall δ`: all tables with `|θ(loop) - Turner2004(loop)| ≤ δ` for every loop. Equal loops have equal energies.
* `Near δ`: the same for the loops of one molecule with an independent error for each loop. This contains `TurnerBall δ`. `RadiusIs w T δ`: the exact largest `δ` in this sense for the unique optimum.

### Soundness (Lean)

* `robust_diff`: let the loops of `T` cost `+δ` and all others `−δ`. This single table minimises the energy difference to `T` for **all** rivals at the same time. Unpaired sites in multiloops share one parameter; it needs both ends `±δ`.
* `robust_zuker`: a Zuker certificate for this worst case proves that `T` is the unique optimum for every table in `TurnerBall δ`. `robust_unique_iff`: the criterion is exact for independent errors.
* `robust_mccaskill`: a McCaskill certificate for the worst case bounds `P_θ(T | w)` from below for every table in `TurnerBall δ`.
* `radius_le_stacked`: no word and no target with a stacked outermost pair has a radius above 136 (1.36 kcal/mol) for independent errors.

### 5A. Fragile against robust (Lean, `RobustSeparation.lean`)

| | bulged stem, 23 sites | three-way junction, 43 sites |
|---|---|---|
| fragile word | `CGUCGACUGCUGCGGUAGCGGCU` | `AGGUGGAGUUGCAUGUGCAACAGGCGCGUCGGCGCCGCCACCC` |
| Turner 2004 | ΔG = −1020, gap 200, `P ≥ 95.32 %` | ΔG = −2330, gap 240, `P ≥ 95.40 %` |
| destroyed by a table within | **14** (0.14 kcal/mol) | **8** (0.08 kcal/mol) |
| strictly better rival | `........(((((....))))).` | `.(((((.((((.((((((.....)))))))))).)))))....` |
| repaired word | `AGCUGAGUCCUAAUGGACCAGCA` | `ACACCCAGCCACGAAAGUGGCAGCACCGAAAGGUGCAGGGUGG` |
| unique optimum for all tables within | **112** (1.12 kcal/mol) | **50** (0.50 kcal/mol) |

The destroying tables lie in `TurnerBall`: equal loops have equal energies, and the change does not depend on the pair from which a loop is read (`RespectsRotation`). The repaired words are the safe words of table 4B.

### 5B. Triple-certified designs (Lean, `TripleCertified.lean`)

| target | ΔG | gap | `P(T \| w)` ≥ | native, every `k` ≥ | unique optimum for all tables within `δ*` | `P_θ(T \| w)` for all tables |
|---|---:|---:|---:|---:|---|---|
| hairpin, 18 | −1400 | 380 | 99.69 % | 96.6 % | 126 (1.26 kcal/mol) | ≥ 90.59 % within 70 |
| bulged stem, 23 | −1300 | 380 | 99.48 % | 95.4 % | 112 (1.12 kcal/mol) | ≥ 90.06 % within 60 |
| 1×1 internal loop, 24 | −1460 | 350 | 99.18 % | 96.4 % | 108 (1.08 kcal/mol) | ≥ 90.40 % within 50 |
| 2×2 internal loop, 26 | −1430 | 370 | 99.43 % | 95.1 % | 104 (1.04 kcal/mol) | ≥ 92.51 % within 50 |
| three-way junction, 43 | −2580 | 340 | **98.53 %** | 91.1 % | 50 (0.50 kcal/mol) | ≥ 94.49 % within 20 |

* The words are those of table 4B. ΔG and gap are exact (`hairpin18_nominal`, …).
* `δ*` is exact if every loop has its own error (`RadiusIs`): for `δ* + 1` an explicit rival reaches the target. If equal loops must have equal energies, `δ*` is a certified lower bound.
* The radius for the unique optimum is larger than the radius for a high probability. Both are stated because at `δ*` itself the target is still optimal, but its worst-case probability is low.

### 5C. All sizes (Lean, `RobustInfinite.lean`)

Word `G^p A^8 C^p A`, hairpin with `p` stacked pairs.

* `hp_robust`: for every `p ≥ 3`, every `δ ≤ 73` and every table in `TurnerBall δ` the hairpin is the unique optimum with gap at least `370 − 5δ`.
* `hp_fails_74`: for every `p ≥ 3` a table in `TurnerBall 74` gives a tie with another structure.
* `hp_radius`: the exact radius is **73 dcal/mol (0.73 kcal/mol) for all sizes at the same time**.

## Scope

* Part A describes equilibrium for each prefix and barriers between structures. Transcription speed and rates are not modelled. A trap matters in a cell if the polymerase is slow enough for the prefix to equilibrate and fast enough for the escape to be too slow.
* Barriers are energies of the highest structure on a path of single-pair steps. The lower bounds hold for all such paths.
* `δ` is an error per loop term. A loop energy of the parameter file is often a sum of several table entries (initiation, asymmetry, two mismatches), so errors per entry add up within a loop. The legal pairs, the temperature and RT are fixed.
* The search for words is heuristic. The stated values are certified, their optimality is not, except where a theorem says so.

## Reproduction

* `bash formal/verify_all.sh`: everything in Lean (one module at a time).
* `sh tools/reproduce_kinetics.sh`: all logs, scans and certificates (about 12 minutes on 12 cores; not at the same time as a Lean build). `tools/kinetics_robust.cpp`: prefixes, traps, barriers, worst cases, searches. `selftest` compares all dynamic programs with enumeration (600 words, no mismatch).

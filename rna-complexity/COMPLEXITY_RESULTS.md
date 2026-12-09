# Complexity of combinatorial RNA designability

**Pomirleanu Vlad-Andrei** · December 2026

## 1. Result

Designability is NP-complete in all four maximum-pair models of `rna-designability/`.

| Model | Pairs and weights | Span | Composition | Result | Lean declaration |
|---|---|---|---|---|---|
| 1. Isolated pairs | AU, CG: 1 | `j - i > 0` | none | NP-complete | `isolated_NPComplete` |
| 2. Minimum hairpin span | AU, CG: 1 | `j - i > θ` | none | NP-complete for **every** `θ ≥ 1` | `hairpin_NPComplete θ` |
| 3a. Unit wobble | AU, CG, GU: 1 | `j - i > 0` | none | NP-complete | `unit_NPComplete` |
| 3b. Weighted wobble | AU, CG: 2; GU: 1 | `j - i > 0` | none | NP-complete | `weighted_NPComplete` |
| 4. Balanced composition | AU, CG: 1 | `j - i > 0` | 40–60% GC, runs ≤ 3 | NP-complete | `balanced_NPComplete` |

All five declarations are in `formal/Complexity/Main.lean`, namespace `RNAComplexity`.
They depend only on `propext`, `Classical.choice` and `Quot.sound`.

Each declaration contains a verifier with a proved step bound, and a many-one reduction from 3-SAT with both directions of the equivalence, a proved size bound and a proved step bound.

**What is not formalized.** The NP-completeness of 3-SAT (Cook 1971, Levin 1973, Karp 1972) is used as a known theorem and is not proved in Lean.
The step counts refer to the cost model of section 5, not to Turing machines.

**Relation to earlier work.** Bonnet, Rzążewski and Sikora (*Designing RNA secondary structures is hard*, J. Comput. Biol. 27, 2020) proved NP-completeness in the Watson–Crick model when the letters at some positions are prescribed.
Here no position is prescribed; the target is the only input.
J. Foote (*RNA inverse folding without prescribed bases is NP-complete in the Watson–Crick maximum-pair model*, preprint, Zenodo, 30 November 2026, doi:10.5281/zenodo.24676172) announced the case of model 1 earlier and independently, by a reduction from gap hypergraph colouring; the record of that preprint states that an end-to-end formal verification is outstanding.
By the earlier theorem `ContourProof.all_targets`, targets *without* isolated pairs are decidable in linear time in model 1 (they are designable if and only if they avoid m5 and m3•).
Isolated pairs are therefore the source of hardness in model 1.

## 2. The decision problem

The instance is a string `t` over `(`, `)`, `.`.
`Yes v t` (in `Model.lean`) says that `t` is the dot-bracket string of a secondary structure `T`, and that some admissible word `w` satisfies `Designs v.model w T`: the structure `T` is legal for `w`, and every other legal structure has a strictly smaller score.
Structures are the `RNA.SecondaryStructure n` of the library that `rna-designability/` uses.
For `θ = 0` and Watson–Crick pairs, `designs_wc_iff` proves that `Designs` is `RNA.UniqueDesigns`, and `isolated_designable` restates the main theorem with `RNA.Designable`.

`Fold.lean` proves that structures and derivations on lists are the same objects (`designs_iff`, `yes_iff`).
All later proofs work on lists.

## 3. The reduction

### 3.1 Why a local argument is not enough

A structure is a tree, so constraints between neighbouring faces can be solved by dynamic programming on the tree.
Hardness needs constraints between faces at unbounded distance.
They come from *rival folds that re-pair a whole stretch of a stem*.

### 3.2 Lines, bridges and levels

The targets consist of **lines**.
A line is a stack of single arcs, and the face inside each arc contains either

* a **cluster** of unpaired sites, or
* a **bridge**: one isolated arc whose face starts two further lines.

Clusters of three unpaired sites are sufficient for the following rigidity statement (`labelled_of_design`).
In every design, after an automorphism of Watson–Crick pairing:

* all clusters carry `A`;
* every line is a stack of `C–G` pairs that all run in the same direction;
* the two lines of a bridge run in opposite directions;
* every bridge is an `A–U` pair.

The free choices are, for each bridge, its **orientation** (`A…U` or `U…A`) and its **flip** (which of its two lines runs upwards).

The **level** of a site is the number of `C` minus the number of `G` to its left.
In a saturated fold, two paired letters `A` and `U` have the same level.

### 3.3 The long-range constraint

Take two bridges on the same line, the **spine**, at levels `j < k`.
They **see each other** if

* the upward line of the lower bridge has a cluster at level `k`, and
* the downward line of the upper bridge has a cluster at level `j`.

**Theorem `no_swap`.** In a design, bridges that see each other have different orientations.

The rival pairs each letter `U` of the two bridges with a letter `A` of the other cluster and re-pairs all `3(k − j)` stacked pairs on the way.
It has the same number of pairs as the target.
The distance `k − j` is arbitrary, and bridges between the two do not matter.

To remove a cluster at one level, the line gets a **dummy bridge** there.
So for each pair of bridges, and for each flip, the target decides whether they see each other.

### 3.4 The clause gadget

The source problem is not-all-equal 3-SAT.
The spine carries

* for every variable `v`, two bridges `V v` and `N v` that always see each other, so their orientations are opposite;
* for every clause `(a, b, d)`, one bridge that always sees `N a`, sees `V b` when its first line runs upwards, and sees `V d` when its second line runs upwards.

The clause bridge needs an orientation different from the two bridges that it sees.
This is possible if and only if `value(b) ≠ value(a)` or `value(d) ≠ value(a)`, that is, if the clause is not all equal.

3-SAT reduces to this problem with `2n + 2m + 1` variables and `n + 3m` clauses (`SAT3.sat_iff_nae`).

### 3.5 Completeness

A labelling without conflicts must give a *unique* optimum.

1. Every legal pair uses a letter `G` or `U`, and all unpaired letters are `A`. So the target is optimal, and a tie is another saturated Watson–Crick fold. This holds in the Watson–Crick model and in both wobble models (`Fold.saturated`).
2. The paired letters `A` and `U` of a tie, tagged with their levels, form a word that is trivial in the free group on the levels.
3. **Core theorem** (`core`): if bridges of equal orientation have no forbidden visibility, every `U` is matched with its own `A`. The proof is an induction on balanced lists. It cuts the list at a wrong match; one of the two sides, or a rotation of it, is a shorter list of the same kind.
4. A saturated fold with the unpaired sites of the target equals the target, because the outward letters around every face are distinct (`unique_of_good`).

### 3.6 Variants

| | cluster size (left / right) | extra parts |
|---|---|---|
| Models 1, 3a, 3b | 3 / 0 | none |
| Model 2, span `θ ≥ 1` | `(θ+3)(θ+1)+θ` / `θ` | four filler hairpins at each bridge |
| Model 4 | 3 / 1 | a padding stack `GGA GGA …` in front |

* For `θ ≥ 1` two neighbouring arcs with touching ends may carry equal letters. The fillers remove this freedom by counting: at a face with four arcs next to clusters, only two letters are available and each can be used at most twice.
* In model 4 the single right unpaired site breaks the runs of closing letters. The number of `C` and `G` is the same for all labellings, and the padding moves the GC content into the window. The words have no run of four equal letters (`balanced_final`).
* The wobble models need no change. Each design has Watson–Crick target pairs, and ties use no GU pair.

## 4. Lean development

`formal/`, Lean `v4.34.0-rc1`, Mathlib at the same tag, 23 modules, 9,057 lines.

| Module | Content |
|---|---|
| `Model`, `Fold` | models, decision problem, structures versus folds on lists |
| `InNP` | counted verifier: interval dynamic program, correctness, step bound |
| `Full`, `Core`, `Immersion`, `Lines`, `Trace`, `Complete` | completeness: the labelled target is the unique optimum |
| `Window`, `Finite`, `FiniteWobble`, `Local`, `Rigid`, `RigidLine`, `Trim` | rigidity of all designs |
| `Swap` | the long-range rival |
| `Reduction`, `Hardness` | the target of a formula, soundness and completeness |
| `SAT`, `Composition`, `Compile`, `Main` | 3-SAT, GC content and runs, sizes, step counts, final statements |

Main statements:

| Statement | Declaration |
|---|---|
| NP membership: `Yes v t ↔ ∃ w, \|w\| = \|t\| ∧ verify accepts (w, t)` | `in_NP`, `verify_iff` |
| NAE formula satisfiable ⇔ target designable | `nae_wc`, `nae_hairpin`, `nae_unit`, `nae_weighted`, `nae_balanced` |
| 3-SAT satisfiable ⇒ target designable | `completeness_isolated`, `…_hairpin`, `…_unit`, `…_weighted`, `…_balanced` |
| target designable ⇒ 3-SAT satisfiable | `soundness_isolated`, `…_hairpin`, `…_unit`, `…_weighted`, `…_balanced` |

The rigidity proof uses finite checks of local windows.
A window is a word with letters, *gaps* (at least `θ` unpaired sites with unknown letters) and *blocks* (folded pieces).
Rival lists for the windows are generated by `tools/gen_finite.py` and checked by `decide +kernel`; the evaluator is proved sound in `Window.lean`.
Because a gap stands for any length `≥ θ`, one finite check covers every `θ ≥ 1`.

### Verification

```bash
cd formal
sh verify_all.sh
```

The script deletes the build directory, builds one module at a time with `LEAN_NUM_THREADS=1`, replays every module with `leanchecker`, prints the axioms of the 55 headline declarations, and scans the sources.
The log of the last run is `formal/verify_all.log`:

```
== 1. clean sequential build (LEAN_NUM_THREADS=1)
sequential build complete: 23 modules
== 2. leanchecker
leanchecker accepted 23 modules
== 3. axiom audit of the headline declarations
axiom audit: 55 headline declarations, standard axioms only
== 4. source scan
source scan: no sorry, admit, native_decide, bv_decide, axiom, implemented_by, extern or unsafe
== all checks passed
```

The complete run takes about 11 minutes with one thread.

## 5. Polynomial bounds

`n` is the length of the string, and `s` is the number of variables plus the number of clauses of the 3-CNF formula.

| Quantity | Bound | Declaration |
|---|---|---|
| Steps of the verifier | `100 (n+1)³` | `verify_steps` |
| Steps of the dynamic program alone | `24 (n+1)³` | `dpM_steps` |
| Length of the target, parameters `P` | `14400 · c(P) · (s+1)²` | `SAT3.red_len` |
| Steps of the reduction, parameters `P` | `16000000 · c(P) · (s+1)³` | `SAT3.redM_steps` |
| Length of the target, model 4 | `1100000 (s+1)²` | `SAT3.redBal_len` |
| Steps of the reduction, model 4 | `600000000 (s+1)³` | `SAT3.redBalM_steps` |

`c(P) = 6·l + r + 16` for cluster sizes `l`, `r`: `c = 34` for models 1 and 3, and `c = 6((θ+3)(θ+1)+θ) + θ + 16` for model 2.
The constants are generous; the formula with one variable and the clause `(x,x,x)` gives a target with 1,043 sites in model 1.

**Cost model.** Programs run in the monad `Tick`, which adds up explicit charges.
One step is one arithmetic operation, one comparison, or one indexed read, as on a random-access machine.
Tables are lists in Lean; an indexed read is charged one step, as for an array.
In the reduction, a concatenation is charged a multiple of the length of its result, and one evaluation of the visibility predicate is charged `m + 40` steps for a formula with `m` clauses.

## 6. C++ tests

All programs are in `tools/`; logs are in `tools/logs/`.

### 6.1 Stress test of the reduction (`stress.cpp`, `certify.hpp`)

For random not-all-equal formulas the program compiles the target and decides designability without trusting the theory:

* **Undesignable.** It builds explicit rival structures. Each rival is validated from scratch: it arises from the target by an exchange, it has no crossing, it respects the span, it has at least as many pairs as the target, and it differs from the target. Each rival becomes a clause over the letters of all sites. `cadical` reports UNSAT.
* **Designable.** `cadical` returns letters. The program applies an automorphism that maps the first unpaired letter to `A` and writes `A` at all unpaired sites, and the exact interval program confirms that the resulting word is a design. The word of the satisfying assignment is checked in the same way.

All formulas within one setting are different. Fewer instances are available for `θ = 2` and `θ = 3`, because the targets grow with `θ`: the smallest satisfiable instance for `θ = 3` has more than 30,000 sites.

| Setting | Instances | Satisfiable | Unsatisfiable | Disagreements | Validated rivals | Largest target |
|---|---|---|---|---|---|---|
| Model 1 (`θ = 0`) | 120 | 63 | 57 | **0** | 2,575,763 | 8,565 sites |
| Model 2, `θ = 1` | 104 | 55 | 49 | **0** | 3,933,221 | 20,838 sites |
| Model 2, `θ = 2` | 11 | 6 | 5 | **0** | 285,591 | 20,449 sites |
| Model 2, `θ = 3` | 6 | 3 | 3 | **0** | 157,803 | 30,910 sites |
| Model 3a, unit wobble | 110 | 58 | 52 | **0** | 2,269,630 | 8,565 sites |
| Model 3b, weighted wobble | 110 | 58 | 52 | **0** | 2,332,342 | 8,547 sites |
| Model 4, balanced | 110 | 58 | 52 | **0** | 2,078,244 | 9,362 sites |
| **Total** | 571 | 301 | 270 | **0** | 13,632,594 | |

In the setting `weighted` the solver part considers designs whose target pairs are Watson–Crick pairs.
That no design has a GU target pair is part of the Lean proof (`br0_weighted`, `port0`, `down0`).
For `balanced` the test also checks the GC window and the run condition of the assignment word.

Two further checks:

* `labellings.cpp` runs through all labellings (orientation and flip of every main bridge) of small targets. The exact interval program declares a labelled word a design exactly when no two bridges of equal orientation see each other (`logs/labellings.log`). This holds for all 64 labellings of the formula with one variable and one clause in model 1, in model 4, and for `θ = 1, 2`; for 16 sampled labellings with `θ = 3`; and for 60 sampled labellings of a formula with two variables in model 1, of which 4 are designs.
* `emit.cpp` and `formal/audit/Emit.lean` print the targets of five formulas in five settings. The settings are model 1, model 4 and `θ = 1, 2, 3`. The 25 strings, with up to 91,338 sites, are identical.

### 6.2 Truth tables (`gadget_search.cpp`, `logs/gadget_search.log`)

**Clause gadget.** For the formula with three variables and the clause `(x, y, z)`, the table lists which orientations of the three variable bridges occur in designs.
Rows without a design are refuted by validated rivals and the solver, and the other rows are confirmed by the interval program.

| Setting | Sites | 000 | 100 | 010 | 110 | 001 | 101 | 011 | 111 | Closed under majority | Affine |
|---|---|---|---|---|---|---|---|---|---|---|---|
| WC, `θ = 0` | 5,669 | 0 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | no | no |
| Unit wobble | 5,669 | 0 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | no | no |
| Weighted wobble | 5,669 | 0 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | no | no |
| WC with one right site (model 4) | 6,020 | 0 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | no | no |

The relation is exactly not-all-equal, which is neither a 2-SAT relation nor an affine relation.

**Census of small structures.** For every structure with at least three pairs and at most 12 sites, the program computes all designs.
The letter families (AU against CG) of the pairs form a Boolean relation.

| Setting | Structures | Designable | Relation not 2-SAT and not affine | Smallest example |
|---|---|---|---|---|
| WC, `θ = 0` | 21,998 | 11,691 | 3,252 | `()()()`: not all families equal |
| WC, `θ = 1` | 2,535 | 2,523 | 104 | `(.(.).(.))` |
| WC, `θ = 2` | 501 | 501 | 3 | `(.(..).(..))` |
| WC, `θ = 3` | 133 | 133 | 0 | none with at most 12 sites |
| Unit wobble | 21,998 | 11,440 | 3,036 | `()()()` |
| Weighted wobble | 21,998 | 11,691 | 3,252 | `()()()` |
| Balanced | 21,998 | 10,145 | 2,514 | `(((())))`: exactly two CG pairs |

In every setting the relations that are not 2-SAT are the same as those that are not affine.
So a three-way constraint appears already at a single branching face: three arcs at a face without unpaired sites cannot all belong to one family.
Such a face alone does not give hardness, because it is a local constraint on a tree.
In the reduction the hardness comes from the visibility of section 3.3.

**Control.** The same enumeration, applied to all structures with at least one isolated pair and at most 14 sites, gives 178,258 structures, 76,327 designable and 101,931 not (`logs/census_control.log`).
These are the published numbers of the census in `rna-designability/`.

### 6.3 Local windows (`window.cpp`, `patterns.cpp`, `gen_finite.py`)

The window `...(((...)(...))(...))` is a bridge with its four neighbouring clusters.

| Setting | Cluster size 1 | Cluster size 2 | Cluster size 3 |
|---|---|---|---|
| WC, `θ = 0` | 176 designs | 48 | **32** |
| Unit wobble | 36 | 16 | 16 |
| Weighted wobble | 152 | 40 | **32** |

The 32 designs are the two letter families for the lines, two cluster letters, two directions, two orientations and two flips.
With clusters of two sites, the Watson–Crick model and the weighted model have further designs, so three sites are needed for this argument.
For `θ = 1, 2, 3` the same window has 568 designs when clusters are constant and have at least four sites.
With fillers the number of letter patterns drops to the 16 patterns that `θ = 0` has, which is what the reduction needs.

## 7. Outcome for the four models

1. **Isolated pairs.** NP-complete. The wire is a line; the state is the orientation of a bridge, not the family bit of the chain `F(X)`. Equality and inequality are transmitted over arbitrary distance along the spine, so fan-out and crossings need no separate gadget.
2. **Minimum hairpin span.** NP-complete for every fixed `θ ≥ 1`, which includes the standard value `θ = 3`. A finite-state tree dynamic program over the face tree cannot decide designability in general unless P = NP.
3. **Wobble.** NP-complete in both weightings, with the same targets as model 1.
4. **Balanced composition.** NP-complete. The composition constraint is not the source of the hardness; the padding makes it harmless.

## 8. Open questions

None of the four models remains open. These restricted cases are not settled by the reduction, because its targets consist almost entirely of isolated pairs and have clusters next to branching faces:

* targets without isolated pairs, for `θ ≥ 1`, for the wobble models and for the balanced model (for model 1 with `θ = 0` this class is decidable in linear time);
* the class G1 in the wobble models, where no face with unpaired sites is branching or adjacent to a branching face. The targets of the reduction are not in G1;
* targets with a bounded number of isolated pairs, and the parameterized complexity with respect to this number;
* approximate versions, for example the smallest number of sites that must be changed to make a target designable.

## 9. Reproduction

```bash
cd formal && sh verify_all.sh          # Lean: clean sequential build, leanchecker, axioms, scan
```

```bash
cd tools && sh run_stress.sh           # C++: stress tests, truth tables and census
```

The Lean build needs the packages in `formal/.lake/packages` (Mathlib and the RNA library at the revisions in `lake-manifest.json`).
Do not run the two scripts at the same time.

| File | Purpose |
|---|---|
| `tools/rna.hpp` | models and the exact interval program |
| `tools/reduction.hpp` | formula → target and labelled words |
| `tools/certify.hpp`, `tools/stress.cpp` | validated rivals, stress test |
| `tools/gadget_search.cpp` | truth tables and census |
| `tools/labellings.cpp` | all labellings of small targets |
| `tools/window.cpp`, `tools/patterns.cpp`, `tools/cegar.hpp` | exhaustive designs of small windows |
| `tools/window_rivals.py`, `tools/gen_finite.py`, `tools/finite_tail.lean` | rival lists; they generate `formal/Complexity/Finite.lean` and `tools/windows.txt` |
| `tools/emit.cpp`, `formal/audit/Emit.lean` | comparison of the two implementations of the reduction |

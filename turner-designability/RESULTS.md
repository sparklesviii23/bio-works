# Results: RNA designability under integer Turner 2004 energies

**Pomirleanu Vlad-Andrei** · December 2026

The model is defined in [`MODEL.md`](MODEL.md). Energies and gaps are in dcal/mol (0.01 kcal/mol).
"Lean" means: proved in Lean 4.34.0-rc1 and checked by the kernel, with the axioms `propext`, `Classical.choice` and `Quot.sound` only.
"Computed" means: an exact integer computation with the C++ tools, not formalized.

## Verification status

`sh formal/verify_all.sh` passes ([log](formal/verify_all.log)):

* build of 11 modules, one at a time;
* `leanchecker` replay of the 11 modules, one at a time;
* axiom audit of 36 headline theorems (`formal/audit/Headline.lean`);
* source scan: no `sorry`, `admit`, `native_decide`, `axiom`, `implemented_by`, `extern`;
* parameter audit: NNDB transcription = Lean tables = C++ tables.

The modules `Turner.*` import only the Lean core library. Mathlib is not used in them.

The script now also verifies the modules `FullTurner.*` of phase 2, see [`FULL_TURNER_RESULTS.md`](FULL_TURNER_RESULTS.md); the log contains both parts.

The Lake version that belongs to Lean 4.34.0-rc1 has no `-j` option (`error: unknown short option '-j'`).
`verify_all.sh` gets the same effect by building the modules one after the other in dependency order with `LEAN_NUM_THREADS=1`.

## Result 1: designs with certified gaps

| Target | n | Word | Energy | Gap | Lean |
|---|---:|---|---:|---:|---|
| `((((((....))))))` | 16 | `GGUAGCUAAUGCUACC` | −673 | 322 | `hairpin16_design` |
| `((((.((((....))))))))` | 21 | `GGGCGCAGCAAAGGCUGGCCC` | −1140 | 322 | `bulge21_design` |
| `((((..((((....))))..))))` | 24 | `GCUGAACAGCAAUAGCUGGCCAGC` | −852 | 322 | `internal24_design` |
| `(((((.(((((....))))).(((((....))))).)))))` | 41 | `GGUGCCGGUGCACAAGCGCCACCCGCGAAAGCGGGAGCACC` | −1537 | 322 | `junction41_design` |
| `((((...))))` five times | 55 | `GGGGAAACCCCGGGGAAACCCCCCGCAAAGCGGGCGCAAAGCGCGGGCAAAGCCC` | −2074 | 326 | `five55_design` |

**The first four gaps are optimal.** No word has gap 323 for these targets (`hairpin16_gap_optimal`, `bulge21_gap_optimal`, `internal24_gap_optimal`, `junction41_gap_optimal`).
Reason: opening the innermost pair of a tetraloop stem loses one stack (at most 342) and replaces `H(4) = 560` by `H(6) = 540`.

**General ceiling** (`gap_ceiling`). If some outermost pair of a target of any size is stacked on an inner pair, then no word has a gap above 342.

## Result 2: undesignable targets

### The criterion "stems of length ≥ 2 and ΔG < 0 reachable"

* **Computed.** All 4ⁿ words were folded for n = 5, …, 16. Every target with n ≤ 16 whose stems all have length at least 2 and for which some word gives a negative energy **has** a unique-MFE design. So the search range n ≤ 16 contains no example.
* **The smallest examples have n = 17.** There are exactly two among 298 candidates (computed), and they are mirror images:

  `((....(((...)))))` and `(((((...)))....))`

  Neither has a design (**Lean**: `bulged17_undesignable`, `bulged17m_undesignable`). The energy −110 is reachable (`bulged17_negative`).
* Reason: a stem of two pairs behind a bulge of four sites returns at most 342 and costs at least 360.
* A stem of length 2 does not make a negative energy reachable: `((...))` has energy at least 540 − 342 = 198. The condition "ΔG < 0 reachable" must therefore be required separately.

### Frustrated targets

The obstruction above is local: deleting the outer stem always helps.
Call a target *frustrated* if some word makes it strictly better than every structure obtained from it by deleting pairs, and still no word is a design (Lean: `Frustrated`).

| Target | n | Stems | Lean | Counting models |
|---|---:|---|---|---|
| `((..((.((.....))..))))` | 22 | 2, 2, 2 | `frustrated22_spec` | designable |
| `((((..((.....)).))..))` | 22 | 2, 2, 2 | `frustrated22_spec` | designable |
| `(((.....(((...)).))))` | 21 | 3, 1, 2 | `frustrated21_spec` | designable |
| `((((.((...))).....)))` | 21 | 3, 1, 2 | `frustrated21_spec` | designable |

* The proofs are decision trees with 2,156 leaves (n = 22) and 3,261 leaves (n = 21). Each leaf names a rival structure. The kernel checks the trees.
* The last column is `frustrated_counting` (Lean): all four have designs in base-pair counting, with Watson–Crick pairs and with wobble pairs, for every minimum hairpin size θ ≤ 3.
* **Minimality (computed).** For n ≤ 20 no target is frustrated: a target with n ≤ 20 is designable if and only if some word makes it strictly better than all its parts. At n = 21 the two targets in the table are the only ones. With all stems of length at least 2, the two targets with n = 22 are the first ones.
* For `((..((.((.....))..))))` there is a short reason. The loops cost 570 + 160 + 280 = 1010, and the three stacks return at most 3 · 342 = 1026. If one stack is weaker than 342, the energy is at least 0 and the open chain is as good. So all three stacks are `5'-GC-3'/3'-CG-5'` and the energy is −16. Then every such word is compatible with `((..((........))..))..`, whose energy is 550 + 110 − 684 = −24.

### Exhaustive table (computed)

| n | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| structures | 32 | 65 | 133 | 274 | 568 | 1,184 | 2,481 | 5,223 |
| with reachable energy < 0 | 1 | 3 | 7 | 19 | 43 | 87 | 189 | 351 |
| designable (with the open chain) | 2 | 4 | 8 | 16 | 32 | 58 | 110 | 197 |
| reachable energy < 0, not designable | 0 | 0 | 0 | 4 | 12 | 30 | 80 | 155 |
| of these, all stems ≥ 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

For 5 ≤ n ≤ 8 only the open chain is designable.
Files: `data/exhaust/`, `data/exhaust_summary.txt`, `data/literal_log.txt`, `data/scan_log.txt`.

## Result 3: base-pair counting and Turner energies are incomparable

Both directions hold for infinitely many targets, at the same minimum hairpin size θ = 3.

### Turner designs a target that counting cannot design

**Theorem** (`three_family`, Lean). For all gap lengths m₁, m₂ ≥ 8 let

`T = ((((...)))) .^m₁ ((((...)))) .^m₂ ((((...))))`.

1. `T` contains the classical motif m3•: the exterior loop has three pairs and unpaired sites.
2. `T` has no design in base-pair counting, with Watson–Crick pairs and with wobble pairs, for every θ ≤ 3.
3. `GCGCAAAGCGC A^m₁ GCGGAAACCGC A^m₂ GCCCAAAGGGC` is a Turner design with energy −1198 and gap 342.
4. No word has a larger gap.

Part 2 holds for all m₁, m₂ ≥ 4 (`three_counting`).

**m5** (`five55_separation`, Lean). Five adjacent hairpins `((((...))))` contain m5. Classical counting (θ = 0) has no design, with Watson–Crick pairs and with wobble pairs. The Turner model has a design with gap 326.

**m3• in a multiloop** (`junction41_separation`, Lean). The three-way junction of Result 1 has no design in classical counting (θ = 0, Watson–Crick and wobble) and a Turner design with gap 322. With θ = 3 the counting models do design it (computed).

### Counting designs a target that Turner cannot design

**Theorem** (`bulged_family`, Lean). For every b ≥ 4 the target `((.^b(((...)))))` has designs in base-pair counting (Watson–Crick and wobble, every θ ≤ 3) and no Turner design.

The frustrated targets of Result 2 separate the models in the same direction, for a reason that is not local.

**Computed.** For n ≤ 12 and θ = 3 every structure is designable in both counting models; only 16 of the 274 structures with n = 12 are Turner-designable.

## Result 4: theorems for all sizes

All statements in this section are proved in Lean.

* **Hairpins of all stem and loop lengths** (`hairpin_unique`). For all p ≥ 1, L ≥ 3 and 1 ≤ g ≤ 276 with `H(L) + g ≤ 326 (p − 1)`, the word `G^p A^L C^p` folds uniquely into its hairpin with gap g. Its energy is `H(L) − 326 (p − 1)`.
* **Exact gap** (`hairpin_exact_gap`). For every p ≥ 4 the word `G^p AAA C^p` has gap exactly 326.
* **Exact threshold** (`triloop_designable_iff`). The hairpin with p pairs and three loop sites is Turner-designable if and only if p = 0 or p ≥ 3.
* **Short hairpins** (`short_hairpin_undesignable`). A target of any size with an outermost hairpin of one or two pairs is not Turner-designable, for every loop length.
* **Bulges** (`bulge_undesignable`, `bulge_undesignable_mirror`). A target of any size with an outermost stem of two pairs followed by a bulge of at least four sites is not Turner-designable, whatever stands inside and outside.
* **Gap ceiling** (`gap_ceiling`), see Result 1.
* **Separated hairpins** (`three_design`), see Result 3: two free parameters, gap 342.

**Stack insertion (computed).** For all designable targets with n ≤ 20, inserting one stacked pair into any helix gives a designable target again: 10,056 insertions, no exception. No proof is known. In the other direction, insertion can create designability: `((...))` is undesignable and `(((...)))` is designable.

## How the certificates work

* **Unique optima** (`unique_of_check`, `ZukerSound.lean`). The certificate is a set of integer tables for pairs, multiloop segments and exterior suffixes. If the tables satisfy the local inequalities of the Zuker recursion, they bound all energies from below. A second pass along the target bounds all structures different from the target. The theorem holds for every loop-based model, every word, every target and every gap.
* **Impossibility** (`no_gap_of_check`, `undesignable_of_check`, `Refute.lean`). The certificate is a decision tree over letters of target pairs and single sites. Each leaf names a rival. Loops common to the rival and the target cancel. With gap threshold 1 the conclusion is undesignability; with a larger threshold it is an upper bound for the gap.
* **One certificate for all lengths** (`avoid_inflate`, `Inflate.lean`). In a word without U the letter A never pairs. A lower bound for the rivals on `u A^r v` passes to `u A^m v` for all m ≥ r, if loop energies do not decrease when a loop side of at least r sites grows. The Turner energies satisfy this after the asymmetry of internal loops is computed from side lengths cut off at 8, which only lowers energies.
* **Counting passes downwards** (`counting_deflate`). In base-pair counting, deleting unpaired sites keeps a target designable. So one finite refutation gives all longer targets.

## Cross-checks

* C++ dynamic program against brute force over all structures, random words of length 8–16 (Turner, Watson–Crick θ = 3, wobble θ = 3) and 8–12 (Watson–Crick θ = 0, wobble θ = 1): 74,000 words, no mismatch in the optimum, the number of optima or the second energy level (`data/crosscheck_log.txt`).
* The exhaustive run and the target-by-target classification give the same number of designable targets for every n ≤ 16.
* C++ evaluator against Lean: 240 random structures of up to 162 sites, checked by the kernel (`crosscheck`).

## Limits

* The model omits terminal mismatches, dangling ends, coaxial stacks, special loops and the complete tables for small internal loops; see the section *Scope* in `MODEL.md`. The results are about this model.
* The initiation value 100 for internal loops with 2 or 3 sites is not an NNDB value. It is taken from the ViennaRNA parameter file.
* The minimality statements in Result 2 and the stack-insertion statement are computed, not formalized.

## Files

| Path | Content |
|---|---|
| `formal/Turner/Energy.lean` | words, structures, loop decomposition, tables, `energy`, `UniqueMFE` |
| `formal/Turner/ZukerSound.lean` | soundness of DP certificates |
| `formal/Turner/Refute.lean` | soundness of decision trees |
| `formal/Turner/InfiniteFamily.lean` | hairpins of all sizes |
| `formal/Turner/Inflate.lean` | insertion of unpaired sites |
| `formal/Turner/Obstruction.lean` | short hairpins, bulges, gap ceiling |
| `formal/Turner/Certs.lean` | certificate data (generated) |
| `formal/Turner/Designs.lean` | Result 1 |
| `formal/Turner/Impossibility.lean` | Result 2 |
| `formal/Turner/Separation.lean` | Result 3 |
| `formal/Turner/CrossCheck.lean` | energies against the C++ evaluator (generated) |
| `formal/verify_all.sh` | complete verification |
| `tools/turner_explorer.cpp` | folding, brute-force comparison, exhaustive tables, DP certificates |
| `tools/turner_prover.cpp` | design search, refutation trees, classification of targets |
| `tools/reproduce.sh` | regenerates all data and certificates |
| `data/` | NNDB transcription, exhaustive tables, logs |

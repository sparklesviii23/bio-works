# Verified cubic folding and the decay of equilibrium probabilities

**Pomirleanu Vlad-Andrei** · December 2026

Model: Full Turner 2004 with dangles `-d2`, exact integers in dcal/mol at 37 °C ([`../FULL_MODEL.md`](../FULL_MODEL.md), 12,849 table entries).
"Lean" means proved in Lean 4.34.0-rc1 and checked by the kernel, with the axioms `propext`, `Classical.choice` and `Quot.sound` only.
"Computed" means C++ only.

## Verification

`bash formal/verify_all.sh` (log: [`formal/verify_all.log`](formal/verify_all.log)):

* build of 39 modules, one at a time with `LEAN_NUM_THREADS=1`: the 20 modules `Tier1.*` of this folder and 19 modules of `../formal` that they import, compiled from their source folder;
* `leanchecker` replay of the 39 modules;
* axiom audit of the 66 headline declarations in `formal/audit/Headline.lean`;
* source scan: no `sorry`, `axiom`, `admit`, `native_decide`, `unsafe`, `implemented_by`, `extern`, `bv_decide`, `ofReduceBool` or `opaque`;
* parameter audit: 12,849 entries equal to `rna_turner2004.par`;
* the compiled verified programs against enumeration, the C++ engine and RNAfold reference output.

Mathlib is read from `../formal/.lake/packages` (`lake exe cache get` in `../formal` first).

## Verified dynamic programming

| Statement | Declaration |
|---|---|
| Bijection between derivation trees and secondary structures | `derivW`, `derivV`, `derivM`, `derivM2`, `derivM1`, `derivation` |
| The costs along the tree add up to the free energy | `D.cost_W`, `energy_derivation` |
| One program for every commutative semiring | `total_rel`, `turner_exact` |
| `zukerMFE w = min E(w, S)` over all structures | `zuker_mfe_exact`, `zuker_mfe_min` |
| The same with at most `B` unpaired sites in interior loops (`B = 30`: ViennaRNA) | `zukerB_exact` |
| The traceback returns an optimal structure | `zuker_fold_exact`, `zukerFoldB_exact` |
| `mccaskillZ w = Σ e^(-E(w,S)/RT)` | `mccaskill_Z_exact`, `mccaskill_Z` |
| Exact number of structures for every energy | `density_exact`, `density_count`, `Z_density` |
| Rigorous bounds for `Z` with 64-bit intervals | `mccaskill_bounds` |
| Optimum with multiplicity; decision of uniqueness | `optimum_exact`, `uniqueMFE_iff` |
| At most `240 (n+1)³` steps, `1130 (n+1)³` with traceback | `total_steps`, `zuker_steps`, `zukerFold_steps` |
| Designability is in NP: verifier with at most `600 (n+1)³` steps | `turner_in_NP`, `verifyT_iff`, `verifyT_steps` |

The interior loops of every size are treated in cubic time with the update of Lyngsø, Zuker and Pedersen (1999), proved for every commutative semiring (`genV_step`).
A step is one operation of the algebra, comparison, index operation, array access, or evaluation of a loop parameter. Integer sizes and the logarithm of loops beyond 30 sites are not charged.
Measured (computed): 40 (n+1)³ steps for n = 20, 40, 80, 160; 0.4 s for 100 nt.

Cross-checks (computed): 0 mismatches for 540 words with n = 8..16 (48,805 structures) against enumeration; 0 mismatches for the 50 reference words of ViennaRNA (100 nt, `RNAfold -d2`, loop bound 30; identical structure for 48 words, ties for 2). Before the proofs, the C++ prototype `cpp/cubic.hpp` was compared with enumeration for 1,800 words (173,464 structures, six loop bounds each): 0 mismatches.

## The universal ceiling

`δ = e^(-720/RT) = 8.44·10⁻⁶`.

* **One opening costs at most 720** (`merge_interior`, `merge_hairpin`): opening the pair between two neighbouring interior loops, or between an interior loop and a hairpin loop, for all letters, loop shapes and loop sizes. The value is attained by two stacks (computed, `data/open_cost_log.txt`).
* `prob_le_opens`: `P(T | w) ≤ (1 + δ)^(-m)` for `m` openings at disjoint places.
* `energy_ge`: `E(w, T) ≥ 22 p - 816 m` for `p` pairs and `m` openings.
* **`universal_ceiling`, `universal_exp`**: for every word and every structure with `p` pairs, `P(T | w)³⁸ ≤ (1 + δ)^(-p)`, in particular `P(T | w) ≤ exp(-p / 4,800,000)`.
* `occupancy_vanishes`: along every sequence of targets whose number of pairs tends to infinity, the largest probability over all words tends to 0.

| Family, for every word | Bound | Declaration |
|---|---|---|
| Stem with `p` pairs, arbitrary stacks, bulges, internal loops | `(1+δ)^(-⌊p/2⌋)`; sharp form `(1+δ-δ²)^(-(p-1))` | `stem_ceiling`, `stem_sharp` |
| Binary tree of depth `d`, helices with at least 2 pairs | `(1+δ)^(-2^d)` | `tree_ceiling` |
| Comb of `d` junctions | `(1+δ)^(-d)` | `comb_ceiling` |
| Multiloop with `k+2` hairpins of at least 2 pairs | `(1+δ)^(-(k+2))` | `star_ceiling` |
| Multiloop with `k+2` isolated pairs | `(1+δ)^(-k)` | `star1_ceiling` |

The constant 4,800,000 is not sharp.

## Length and number of pairs

* `open_chain_one`, `no_maximal_length`: there is no largest length with a high probability. For every `n ≥ 18` some word of length `n` folds into a hairpin with six pairs with `P ≥ 0.997` (`tail_prob`: letters `A` at the 3' end of a word without `U` change no probability).

| | `P ≥ 0.9` | `P ≥ 0.5` |
|---|---:|---:|
| Ceiling for all structures and words (Lean, `certified_range`) | 505,730 pairs | 3,327,106 pairs |
| Ceiling for stems (Lean, `stem_ninety`, `stem_half`) | 12,486 pairs | 82,140 pairs |
| Best design found (computed) | 8,600 pairs (n = 17,206, `P` = 0.9010) | |
| Certified design (Lean, `certified_range`, `helix_half`) | 125 pairs (n = 259) | 1,100 pairs (n = 2,209) |

The design with 8,600 pairs is `A s GAAA s' A`, where `s` consists of G-runs and C-runs of 20 to 26 letters (`data/occupancy/strand_runs20_26_long.txt`). The value is an evaluation of the complete recurrence in double precision; interior loops with more than 30 unpaired sites are left out, which does not change 12 digits for up to 300 pairs (`data/occupancy/loop_bound_log.txt`). The measured loss is 1.16·10⁻⁵ per pair against the proved minimum 8.44·10⁻⁶. Whether branched structures can exceed the ceiling for stems is open.

## Files

| Path | Content |
|---|---|
| `formal/Tier1/Core.lean`, `Tree.lean`, `Trace.lean`, `Boltz.lean`, `Verifier.lean` | executable programs, no Mathlib |
| `Grammar.lean`, `Spec.lean`, `Sums.lean`, `Steps.lean`, `Zuker.lean`, `TraceSound.lean`, `McCaskill.lean`, `Unique.lean`, `Examples.lean` | correctness, running time, NP membership |
| `Merge.lean`, `Variants.lean`, `Ceiling.lean`, `Families.lean`, `SharpStem.lean`, `Length.lean` | decay of the probability |
| `formal/exe/Main.lean` | command line program `tier1dp` (`mfe`, `dos`, `z`, `steps`) |
| `cpp/` | prototype of the recurrence, enumeration, constants, decay computations, comparison with Lean |
| `data/` | logs; `dos_junction43.txt` is the exact density of states of the two 43-nt words of the paper |

## Reproduction

```bash
bash formal/verify_all.sh
```

```bash
sh cpp/reproduce.sh
```

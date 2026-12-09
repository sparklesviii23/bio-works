# Specification of the verified dynamic programs

**Pomirleanu Vlad-Andrei** · December 2026

Model: Full Turner 2004 with dangles `-d2`, exact integers in dcal/mol at 37 °C (`../turner-designability/FULL_MODEL.md`, 12,849 table entries).
Code: `formal/Tier1/Core.lean`, `Trace.lean`, `Boltz.lean`, `Verifier.lean` (no Mathlib, compiled to `tier1dp`).
Proofs: `Tree`, `Grammar`, `Spec`, `Sums`, `Steps`, `Zuker`, `TraceSound`, `McCaskill`, `Unique`.

## 1. Structures

`SS` is the type of dot-bracket trees `S → ε | . S | ( S ) S`. `Compat w S` says: `S` has the length of `w`, all pairs are AU, UA, CG, GC, GU, UG, and every pair `(i, j)` has `j ≥ i + 4` (hairpin loops with at least 3 sites). Sites are numbered from 0.

## 2. Grammar and bijection

| Nonterminal | Meaning | Productions |
|---|---|---|
| `W` | exterior loop, prefix `[0, e)` | `ε`; last site unpaired; last site closes a branch `V` |
| `V` | inside of the pair `(i, j)` | hairpin loop; interior loop `(a, V, b)`; multiloop `M M1` |
| `M1` | stretch `[i, e)` with one branch that starts at `i` | `V`, then `u ≥ 0` unpaired sites |
| `M` | stretch `[i, e)` with at least one branch | `u ≥ 0` unpaired sites and `M1`; or `M M1` |

A multiloop is `M M1`, so it has at least two inner branches. This pair takes the place of a separate nonterminal for "at least two branches".

* `derivW : D .W ≃ SS` and `derivV : D .V ≃ SS` are bijections with explicit inverse functions (`parseW`, `parseV`). Injectivity (`D.toSS_inj`) means that nothing is counted twice, surjectivity (`D.toSS_parseW`) that nothing is missed.
* `derivM`, `derivM2`, `derivM1`: the other nonterminals correspond to structures with at least one, at least two, and exactly one (leading) outermost pair.
* `derivation L n`: on a fixed word, valid trees of size `n` correspond to the structures of the word; `energy_derivation`: the costs along the tree add up to the free energy.

## 3. `-d2` conventions

`f` is the word, `n` its length.

| Place | Term |
|---|---|
| Exterior branch `(i, j)` | terminal penalty + `mismatchExt(type; f(i-1), f(j+1))`; `dangle5` or `dangle3` at an end of the word; 0 if the pair closes the whole word |
| Inner branch of a multiloop | `-90` + terminal penalty + `mismatchM(type; f(i-1), f(j+1))` |
| Closing pair of a multiloop | `930 - 90` + terminal penalty + `mismatchM(type read from inside; f(j-1), f(i+1))` |
| Unpaired site in a multiloop | 0 |

The neighbours contribute whether they are paired or not. Therefore a branch costs the same in every context, and the recurrences need no further states.

## 4. Recurrences

`G i j s` collects the interior loops with `s` unpaired sites and at least two on each side. `I = init`, `O = outer mismatch`, `A = asymmetry`, `N = inner mismatch`.

```
V  i j   = H i j + Σ_{s ≤ min(B, j-i-3)} Σ_{a+b=s} I(i,j,a,b) · V (i+1+a) (j-1-b) + C i j · Σ_k M (i+1) k · M1 k j
G  i j s = G (i+1) (j-1) (s-2) + [a = 2] + [b = 2, s ≠ 4]
           each bracket is A |a-b| · N k l · V k l
for s ≥ 6: Σ_{a+b=s} = four direct terms (a = 0, 1, s-1, s) + I s · O i j · G i j s
M1 i e   = B i (e-1) · V i (e-1) + U · M1 i (e-1)
M0 i e   = M1 i e + U · M0 (i+1) e
M  i e   = M0 i e + Σ_k M i k · M1 k e
W (e+1)  = W e + Σ_i W i · (X i e · V i e),  W 0 = 1
```

The update of `G` along `(i, j) ↦ (i+1, j-1)` is the method of Lyngsø, Zuker and Pedersen (1999). It makes the exact treatment of interior loops of every size cubic. `genV_step` and `sum_size` prove it for every commutative semiring. The bound `B` on the number of unpaired sites in an interior loop is a parameter: `B = 30` is the rule of ViennaRNA, `B = n` is no restriction.

## 5. One program, several algebras

`total O A n B` uses only `zero`, `one`, `add`, `mul`. `total_rel`: if a relation between program values and elements of a commutative semiring respects the operations, the result is related to the sum over all structures. `turner_exact` is the version for the Turner model.

| Values | Semiring | Result | Theorem |
|---|---|---|---|
| `Option Int`, (min, +) | `MinPlus` | minimum free energy | `zuker_mfe_exact`, `zukerB_exact` |
| energy with count, cut off at 2 | `OptN` (exact counts) | optimum and multiplicity | `optimum_exact`, `uniqueMFE_iff` |
| real numbers | ℝ, weights `e^(-E/RT)` | partition function | `mccaskill_Z_exact` |
| lists (energy, number) | any, for all multiplicative weights | density of states | `density_exact`, `density_count`, `Z_density` |
| intervals, 64-bit mantissas, outward rounding | ℝ | rigorous bounds for `Z` | `mccaskill_bounds`, `mccaskillI_has` |

`mccaskillZ` is a real number and not executable. The executable versions are the density of states (exact integers) and the intervals (relative width below 2·10⁻¹⁵ for 100 nt).

## 6. Traceback

`traceV`, `traceM1`, `traceM0`, `traceM`, `traceW` search the tables for a production that attains the value. `foldM_spec` holds for every semiring in which a sum is one of its two terms. `zuker_fold_exact`: `zukerFold w` is a structure of `w` with energy `zukerMFE w`.

## 7. Running time

Programs run in the monad `Tick`. One step is one operation of the algebra, comparison, index operation, array access, or evaluation of a loop parameter.

| Program | Bound | Theorem |
|---|---|---|
| tables and value, every `B ≤ n` | `240 (n+1)³` | `total_steps` |
| with traceback | `1130 (n+1)³` | `zukerFold_steps` |
| verifier for designability | `600 (n+1)³` | `verifyT_steps` |

The charges are explicit numbers in the code, as on a random-access machine. Not modelled: the size of integers, the cost of the logarithm for loops beyond 30 sites, and the conversion of the derivation tree into `SS`, for which `8 (n+1)²` steps are charged. Density of states and exact multiplicities are the same program, but their values grow; the cubic bound then counts operations of the algebra.
Measured: 40 (n+1)³ steps for n = 20, 40, 80, 160; 0.4 s for 100 nt (two values of `B`, traceback and multiplicity).

## 8. Comparison with other programs

`cpp/compare_lean.py`, log `data/lean_crosscheck_log.txt`; a shorter run is part of `verify_all.sh`.

* 540 words, n = 8..16, 48,805 structures by enumeration: density of states, minimum, multiplicity and partition function agree, 0 mismatches.
* 50 words of 100 nt of the ViennaRNA test suite: all energies of `RNAfold -d2` agree (`B = 30`). The structure is identical for 48 words; for ties any optimal structure is correct.
* The same 50 words against the quartic C++ engine: energies and partition functions agree for `B = 30` and without a bound.
* `zuker_crosscheck`, `density_crosscheck`: the Lean kernel runs the programs on words whose structures were enumerated by C++.
* ViennaRNA is not installed on this machine. `RNAfold -p` uses two details that are not part of the model (`FULL_MODEL.md`), so its printed probabilities can differ in the third digit.

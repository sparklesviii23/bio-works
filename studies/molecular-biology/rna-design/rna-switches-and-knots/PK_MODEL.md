# The integer H-type pseudoknot model

**Pomirleanu Vlad-Andrei** · December 2026

Exact integers in dcal/mol (0.01 kcal/mol) at 37 °C. Lean: `formal/Pseudoknots/PKTurner.lean` (`pkFull`). C++: `tools/pk.hpp`.

## Structures

A structure is a sequence of elements of the exterior loop:

* unpaired sites;
* helices with an arbitrary noncrossing content;
* H-type pseudoknots `S1 (a pairs) L1 S2 (b pairs) L2 S1' L3 S2'` with `a, b ≥ 1`, perfect stems and unpaired loops `L1, L2, L3` of any length `≥ 0`.

Strings: round brackets for helices and for `S1`, square brackets for `S2`, for example `((((.[[[[.)))).]]]]`.

* Every secondary structure belongs to the class and keeps its energy (Lean: `energy_ofSS`, `pkCompat_ofSS`).
* Different structures have different sets of pairs (Lean: `arcs_injective`), so nothing is counted twice.
* Pairs: AU, UA, CG, GC, GU, UG, between sites at distance at least 4. The same rule holds for the pairs of a pseudoknot.

## Energies

**Noncrossing parts:** Full Turner 2004 with dangles `-d2`, unchanged from [`../turner-designability/FULL_MODEL.md`](../turner-designability/FULL_MODEL.md) (parameter file `rna_turner2004.par` of ViennaRNA 2.8.0).

**H-type pseudoknot in the exterior loop:**

    E = β1 + 2 β2 + β3 · (|L1| + |L2| + |L3|) + stacks(S1) + stacks(S2) + terminal penalties at the four ends of the stems

| Constant | Published value | Integer | Meaning |
|---|---:|---:|---|
| β1 | 9.6 kcal/mol | 960 | penalty for a pseudoknot in the exterior loop |
| β2 | 0.1 kcal/mol | 10 | each base pair that borders the interior of the pseudoknot |
| β3 | 0.1 kcal/mol | 10 | each unpaired base inside the pseudoknot |
| β1m, β1p | 15.0 kcal/mol | not used | pseudoknot inside a multiloop, inside another pseudoknot |
| terminal AU/GU | 0.5 kcal/mol | 50 | Turner 2004, `rna_turner2004.par`, section `Misc` |
| stacks | −3.4 to +1.3 kcal/mol | −340 to 130 | Turner 2004, section `stack` |

### Source

R. M. Dirks, N. A. Pierce, *A partition function algorithm for nucleic acid secondary structure including pseudoknots*, J. Comput. Chem. 24 (2003), 1664–1677, [doi:10.1002/jcc.10296](https://doi.org/10.1002/jcc.10296):

* Equation (16): `G_pseudo = β1 + β2 B + β3 U`, with `B` the number of base pairs that border the interior and `U` the number of unpaired bases inside.
* Page 1674: `β1 = 9.6, β1m = β1p = 15.0, β2 = 0.1, β3 = 0.1`.
* Figure 15: an H-type pseudoknot with empty interior regions has the recursion energy `2 β2`. Hence `B = 2`, and the constant part of every H-type pseudoknot is 980.
* Page 1673: penalties for helices not terminated by a G·C pair are also applied in the pseudoknot model.

The partition function with pseudoknots is continued in R. M. Dirks, N. A. Pierce, J. Comput. Chem. 25 (2004), 1295–1304, [doi:10.1002/jcc.20057](https://doi.org/10.1002/jcc.20057).

## Differences from the complete Dirks–Pierce model

* Pseudoknots occur only in the exterior loop, not inside helices, multiloops or other pseudoknots.
* The three loops are unpaired, and the stems have no bulges or internal loops. Dirks and Pierce allow both.
* The helices of a pseudoknot get no dangling ends. Noncrossing helices keep the `-d2` mismatches.
* The noncrossing parameters are Turner 2004. Dirks and Pierce used the parameters of mfold 3.1.

**There is no steric rule beyond the distance 4.** Loops may be empty, and a loop of one site may span a stem of any length. Real pseudoknots need longer loops for longer stems. Theorems about a unique optimum hold against all these competitors, so they are stronger than with a steric filter. Statements about the targets themselves (for example the family with loops of one site) are statements about the model.

## Solver and checks

`tools/pk_explorer.cpp`: lowest energy, second-lowest energy, partition function, list of all structures within a given energy, design search. The noncrossing tables come from the engine of `turner-designability`; the exterior loop has one more term for every pseudoknot of the word.

* **Enumeration** (`data/pk_crosscheck_log.txt`): 2,700 words with n = 8..16, 300 for each length. All 20,502,017 matchings with legal pairs were enumerated; 841,679 belong to the class, 498,379 of them have pseudoknots. No mismatch in the optimum, the second-best energy or the complete list of structures. Largest relative deviation of the partition function: 2.8·10⁻¹⁴.
* **Lean** (`pk_crosscheck`): the kernel recomputes the energies of 200 random structures with up to 59 sites, 186 of them with pseudoknots, and obtains the values of the C++ evaluator.
* `tools/gen_pk_certs.py` contains a second implementation in Python. Its energies enter the certificates, which the Lean kernel checks against the Lean definition.

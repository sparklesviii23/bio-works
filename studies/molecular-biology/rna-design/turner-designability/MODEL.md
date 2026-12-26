# The integer Turner 2004 model

**Pomirleanu Vlad-Andrei** · December 2026

This file fixes the energy model used by the Lean development (`formal/Turner/Energy.lean`) and by the C++ tools (`tools/turner2004.hpp`).
All energies are exact integers in dcal/mol (0.01 kcal/mol) at 37 °C.
There is no floating-point arithmetic in the model.

**Source.** Nearest Neighbor Database (NNDB), section *RNA (Turner 2004)*, <https://rna.urmc.rochester.edu/NNDB/>; D. H. Turner and D. H. Mathews, *NNDB: the nearest neighbor parameter database for predicting stability of nucleic acid secondary structure*, Nucleic Acids Research 38 (2010), D280–D282.
The values were transcribed on 2026-12-07 into `data/nndb_turner2004.json`.
`tools/check_params.py` compares this transcription with the Lean tables and the C++ tables.

## Words, structures, pairs

* Words are lists over A, C, G, U. Sites are numbered from 0.
* Structures are dot-bracket structures without pseudoknots: `S → ε | . S | ( S ) S`.
  Lean proves that this grammar and the balanced dot-bracket strings are in bijection (`parse_render`, `render_parse`).
* Legal pairs: AU, UA, CG, GC, GU, UG.
* Minimum hairpin size θ = 3: every pair encloses at least three sites. For nested structures this is the same as "every hairpin loop has at least three unpaired sites".

## Energy of a structure

The energy is the sum over all loops. A pair is *weak* if it is AU, UA, GU or UG.

| Loop | Energy |
|---|---|
| Exterior loop | 45 for each weak outermost pair; unpaired sites are free |
| Hairpin, `l ≥ 3` unpaired sites | `H(l)` + 45 if the closing pair is weak |
| Stack | `stack(outer, inner)` |
| Bulge, 1 site | 381 + `stack(outer, inner)`; no terminal penalty |
| Bulge, `l ≥ 2` sites | `B(l)` + 45 for each weak closing pair |
| Internal loop, `a × b` sites, `a, b ≥ 1` | `I(a+b)` + 60·\|a−b\| + 70 for each weak closing pair |
| Multiloop | 925 − 63·(number of helices, the closing one included) + 0·(unpaired sites) + 45 for each weak pair in the loop |

There is no upper limit on loop sizes.

### Stacks

Row: outer pair `5'-X…X'-3'`. Column: inner pair. The entry belongs to `5'-XY-3' / 3'-X'Y'-5'`.

| | AU | UA | CG | GC | GU | UG |
|---|---:|---:|---:|---:|---:|---:|
| **AU** | −93 | −110 | −224 | −208 | −55 | −136 |
| **UA** | −133 | −93 | −235 | −211 | −100 | −127 |
| **CG** | −211 | −208 | −326 | −236 | −141 | −211 |
| **GC** | −235 | −224 | −342 | −326 | −153 | −251 |
| **GU** | −127 | −136 | −251 | −211 | −50 | +129 |
| **UG** | −100 | −55 | −153 | −141 | +30 | −50 |

* These are the two-decimal values of the NNDB html tables. The NNDB text table rounds them to one decimal; `check_params.py` checks that the two agree up to rounding.
* `5'-GG/3'-UU` is −50. NNDB assigns this value for structure prediction; the measured value is +47.
* The table is symmetric under exchange of the strands (`stack_symm`).

### Loop initiation

| l | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `H(l)` | – | – | 540 | 560 | 570 | 540 | 600 | 550 | 640 | 650 |
| `B(l)` | 381 | 280 | 320 | 360 | 400 | 440 | 460 | 470 | 480 | 490 |
| `I(l)` | – | 100\* | 100\* | 110 | 200 | 200 | 210 | 230 | 240 | 250 |

| l | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `H(l)` | 660 | 670 | 680 | 690 | 690 | 700 | 710 | 710 | 720 | 720 |
| `B(l)` | 500 | 510 | 520 | 530 | 540 | 540 | 550 | 550 | 560 | 570 |
| `I(l)` | 260 | 270 | 280 | 290 | 290 | 300 | 310 | 310 | 320 | 330 |

| l | 21 | 22 | 23 | 24 | 25 | 26 | 27 | 28 | 29 | 30 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `H(l)` | 730 | 730 | 740 | 740 | 750 | 750 | 750 | 760 | 760 | 770 |
| `B(l)` | 570 | 580 | 580 | 580 | 590 | 590 | 600 | 600 | 600 | 610 |
| `I(l)` | 330 | 340 | 340 | 350 | 350 | 350 | 360 | 360 | 370 | 370 |

\* **Not an NNDB value.** NNDB has no initiation entry for internal loops of 2 or 3 sites, because it tabulates the 1×1 and 1×2 loops completely. The value 100 is the one in the file `rna_turner2004.par` of ViennaRNA.

**Beyond 30 sites.** NNDB extrapolates with `1.75·RT·ln(l/l₀)`. The model uses the exact integer function

```
ext(l) = ⌊75 · log₂(l / 30)⌋ = Nat.log2 (l^75 / 30^75)
```

and sets `H(l) = 770 + ext(l)`, `B(l) = 610 + ext(l)`, `I(l) = 370 + ext(l)` for `l > 30`.
For `l` from 31 to 1000 it differs from `1.75·RT·ln(l/30)` by at most 1.24 dcal/mol.

### Multiloops

NNDB gives `a = 9.25`, `b = 0.91` per unit of average asymmetry, `c = −0.63` per helix, and a strain term of 3.14 for three-way loops with fewer than two unpaired sites.
The model uses the linear form `a + b·#helices + c·#unpaired` with `a = 925`, `b = −63`, `c = 0`.
The asymmetry term and the strain term are not included.

## Scope

Included:

* all 36 stacks, all initiation values up to 30 sites, the extension beyond 30;
* the terminal AU/GU penalty, the AU/GU closure of internal loops, the asymmetry of internal loops;
* the stack across a bulge of one site;
* linear multiloop initiation.

Not included:

* terminal mismatches and dangling ends, in hairpins, internal loops, multiloops and the exterior loop;
* coaxial stacking;
* special triloops, tetraloops and hexaloops;
* the bonuses for UU, GA and GG first mismatches, the special GU closure and the penalties for all-C loops;
* the complete tables for 1×1, 1×2 and 2×2 internal loops (these loops use the general formula);
* the special C bulge and the term `−RT ln(number of states)` of single bulges;
* the context-dependent value for `5'-GGUC-3' / 3'-CUGG-5'`;
* the average-asymmetry and strain terms of multiloops.

With this scope the energy depends on the letters only through the paired sites.
All theorems are statements about this model.
A design that is certified here need not be a design in a program that also uses the terms listed above, and an undesignable target need not stay undesignable there.

## Unique minimum-free-energy designs

`UniqueMFE w T gap` (Lean: `turner2004.Unique w T gap`) means

* `gap ≥ 1`,
* `T` is compatible with `w`: same length, all pairs legal, θ = 3,
* every compatible structure `S ≠ T` satisfies `energy w S ≥ energy w T + gap`.

`TurnerDesignable T` means that some word `w` and some `gap` satisfy `UniqueMFE w T gap`.

The combinatorial models use the same definitions with energy −1 per pair: `wcModel θ` allows Watson–Crick pairs only, `wobbleModel θ` also allows GU and UG.

## Agreement of the implementations

* C++ dynamic program against brute force: `turner_explorer crosscheck` enumerates all structures for random words of length 8–16 and compares the optimum, the number of optimal structures and the second energy level.
* C++ against Lean: `formal/Turner/CrossCheck.lean` contains 240 random structures of up to 162 sites with the energies computed by the C++ evaluator. The Lean kernel recomputes all of them (`crosscheck`). The structures contain all loop types, including loops of more than 30 sites.

# Parameters

**Pomirleanu Vlad-Andrei** · December 2026

All free energies are exact integers in dcal/mol (100 dcal/mol = 1 kcal/mol) at 37 °C, 1 M NaCl.

## 1. DNA: SantaLucia 2004

Primary source: J. SantaLucia Jr., D. Hicks, *The thermodynamics of DNA structural motifs*, Annu. Rev. Biophys. Biomol. Struct. 33 (2004) 415–440, doi:10.1146/annurev.biophys.32.110601.141800.
Table 1 (Watson–Crick nearest neighbours, identical to SantaLucia, PNAS 95 (1998) 1460, doi:10.1073/pnas.95.4.1460, Table 2) and the loop table of the 2004 review (hairpin, bulge and internal loop initiation, sizes 3–30, with the extrapolation `ΔG(n) = ΔG(x) + 2.44 R T ln(n/x)`).

Machine-readable copy used for the audit: the files `stack.ds`, `stack.dh`, `loops.ds`, `loops.dh` of primer3 (`src/primer3_config`, branch `main`), which cite the same two papers. They are stored in `data/primary/` with checksums (`data/primary/SHA256SUMS`). The loop files give `ΔS` (with `ΔH = 0`), so `ΔG37 = −310.15 · ΔS`; the stack files give `ΔH` and `ΔS`.
`tools/skeptic_checker.py --params` recomputes every value below from these files.

### 1.1 Watson–Crick stacks `ΔG°37` (5'→3' / 3'→5')

| Stack | dcal/mol | Stack | dcal/mol |
|---|---:|---|---:|
| AA/TT | −100 | CA/GT | −145 |
| AT/TA | −88 | GT/CA | −144 |
| TA/AT | −58 | CT/GA | −128 |
| CG/GC | −217 | GA/CT | −130 |
| GC/CG | −224 | GG/CC | −184 |

In directional form `st(x, y)` (top strand 5'-xy-3'): `st(AC) = st(GT)`, `st(AG) = st(CT)`, `st(TC) = st(GA)`, `st(TG) = st(CA)`, `st(CC) = st(GG)`, `st(TT) = st(AA)`.
Audit: `ΔH − 310.15 ΔS` from primer3 differs from the table by at most 1.5 dcal/mol (the published `ΔG°37` were fitted separately; the table above is the published one).

### 1.2 Duplex terms

| Term | dcal/mol |
|---|---:|
| initiation | +196 |
| terminal A·T penalty (per A·T end) | +5 |
| symmetry correction (self-complementary duplex) | +43 |

### 1.3 Loop initiation (Table of loop free energies, 2004)

| n | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 12 | 14 | 16 | 18 | 20 | 25 | 30 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| hairpin | 350 | 350 | 330 | 400 | 420 | 430 | 450 | 460 | 500 | 510 | 530 | 550 | 570 | 610 | 630 |
| bulge | 310 | 320 | 330 | 350 | 370 | 390 | 410 | 430 | 450 | 480 | 500 | 520 | 530 | 560 | 590 |
| internal | 320 | 360 | 400 | 440 | 460 | 480 | 490 | 490 | 520 | 540 | 560 | 580 | 590 | 630 | 660 |

Bulge of 1: 400, of 2: 290.
**Other sizes.** For `n` not in the table, `x` is the largest tabulated size below `n` and
`ΔG(n) = ΔG(x) + ⌊⌊log₂(n²⁶⁰⁶ / x²⁶⁰⁶)⌋ / 25⌋`,
which equals `ΔG(x) + ⌊104.24 · log₂(n/x)⌋` exactly. This includes missing entries below 30. The natural-log coefficient `2606 / (25 ln 2)` rounds to 150.39 dcal/mol. The integer formula above determines every threshold. The 28 hairpin values for n = 3..30 agree with primer3 to ±1 dcal/mol.

### 1.4 The models of this project

`w` is a DNA word, `comp` the Watson–Crick complement, positions from 0.

* **Hairpin.** A stem `(i, j, k)` pairs `w[i+t]` with `w[j−t]` (Watson–Crick) for `t < k`; its loop has `l = j − i + 1 − 2k ≥ 3` sites.
  `E = Σ_{t<k−1} st(w[i+t], w[i+t+1]) + HP(l) + 5·[w[i] ∈ {A,T}]`.
  `E_hairpin(w)` is the minimum over all stems (`+∞` if there is none). **Hairpin-free(τ)**: `E_hairpin(w) ≥ −τ`.
* **Duplex.** `u[a..a+k−1]` pairs antiparallel with `v[b..b+k−1]` (`u[a+t]` with `v[b+k−1−t]`), `k ≥ 1`.
  `E = 196 + Σ_{t<k−1} st(u[a+t], u[a+t+1]) + 5·[u[a] ∈ {A,T}] + 5·[u[a+k−1] ∈ {A,T}] + 43·[u = v and a = b]`.
  `E_duplex(u, v)` is the minimum over all segments. The symmetry term applies to a homodimer whose paired segment is its own reverse complement.
* **Constraints.** `run ≤ 3`: no four equal consecutive letters. GC: `2n ≤ 5·#GC ≤ 3n`. **NoGQuadruplex**: no `GGG N₁₋₇ GGG N₁₋₇ GGG N₁₋₇ GGG` (positions `p₁ < p₂ < p₃ < p₄` with `w[p..p+2] = GGG` and `1 ≤ p_{i+1} − p_i − 3 ≤ 7`); under `run ≤ 3` this equals the regular expression `G₃₊N₁₋₇G₃₊N₁₋₇G₃₊N₁₋₇G₃₊` (checked by enumeration).
* **Scope.** These are single-stem hairpins and single-segment duplexes with the parameters above. Terminal mismatches, dangling ends, special tri-/tetraloop bonuses, and stems interrupted by bulges or internal loops are **not** part of the model; the bulge and internal tables are recorded for completeness and are not used. Every theorem is about this model.

## 2. RNA: Turner 2004

The Full Turner 2004 model with dangles `-d2` of `../../../../molecular-biology/rna-design/turner-designability/FULL_MODEL.md`: the official ViennaRNA 2.8.0 file `rna_turner2004.par` (checksum in `../../../../molecular-biology/rna-design/turner-designability/data/vienna/SHA256SUMS`), Lean tables `FullTurner/Params.lean`, C++ engine `tools/full_turner.hpp` of that project. Both are used read-only. `tools/skeptic_checker.py` contains a separate Python evaluator that parses the same `.par` file.

## 3. Genetic code and amino-acid scale

* Standard code: NCBI translation table 1 (64 codons, stops UAA, UAG, UGA).
* Polar requirement (Woese, Dugre, Saxinger, Dugre, *On the fundamental nature and evolution of the genetic code*, Cold Spring Harb. Symp. Quant. Biol. 31 (1966) 723–736, doi:10.1101/SQB.1966.031.01.093), as used by Haig & Hurst, J. Mol. Evol. 33 (1991) 412–417, doi:10.1007/BF02103132. In tenths:

| A | R | N | D | C | Q | E | G | H | I | L | K | M | F | P | S | T | W | Y | V |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 70 | 91 | 100 | 130 | 48 | 86 | 125 | 79 | 84 | 49 | 49 | 101 | 53 | 50 | 66 | 75 | 66 | 52 | 54 | 56 |

  Audit: the mean squared change over all single-base substitutions between sense codons of the standard code is 5.194 (Haig & Hurst report 5.19).

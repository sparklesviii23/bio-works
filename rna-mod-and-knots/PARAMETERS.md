# Parameters, provenance and scope

**Pomirleanu Vlad-Andrei** · December 2026

All energies are exact integers in **dcal/mol** at **37 °C**: 0.01 kcal/mol = 1 dcal/mol, so a published value of
−2.53 kcal/mol is the integer −253.  RT = 310.15 K · 1.98717 cal/(mol K) / 10 = 61.63207755 dcal/mol.
Every parameter below is read from a primary publication or an official ViennaRNA parameter file; nothing is fitted or
guessed.  Where a model has to decide something that the sources leave open, the decision is stated as a *convention*.

## 0. Base model: Full Turner 2004

* File: `data/vienna/rna_turner2004.par`, ViennaRNA 2.8.0 (tag v2.8.0, `misc/`), SHA-256
  `2a43345a495850cfd2e0a78c57c6e02085e6df3c53496fe3289dc294d21732ad`, byte-identical to the file of
  `../turner-designability`.
* Parameters: D. H. Mathews, M. D. Disney, J. L. Childs, S. J. Schroeder, M. Zuker, D. H. Turner, *PNAS* 101 (2004)
  7287–7292, doi:10.1073/pnas.0401799101; NNDB: D. H. Turner, D. H. Mathews, *Nucleic Acids Res.* 38 (2010) D280–D282,
  doi:10.1093/nar/gkp892; file format and loop rules: R. Lorenz et al., *Algorithms Mol. Biol.* 6 (2011) 26,
  doi:10.1186/1748-7188-6-26.
* The model and its Lean tables are those of `../turner-designability` (`FullTurner.full`, dangles `-d2`), used read-only:
  12,849 table entries audited there against the file; see `../turner-designability/FULL_MODEL.md` for every rule.

## A. Modified nucleotides (`formal/Modified`, `tools/mod_engine.hpp`, `tools/models.py`)

### Sources

| Letter | Nucleotide | ViennaRNA 2.8.0 file (SHA-256 prefix) | Primary source | Sections used (entries) |
|---|---|---|---|---|
| `P` | pseudouridine Ψ | `rna_mod_pseudouridine_parameters.json` (`be1d7366`) | G. A. Hudson, R. J. Bloomingdale, B. M. Znosko, *RNA* 19 (2013) 1474–1482, doi:10.1261/rna.039610.113 | stacks (8), terminal (2) |
| `M` | N1-methylpseudouridine m1Ψ | `rna_mod_n1methylpseudouridine_kierzek_parameters.json` (`ff2c61df`) | E. Kierzek et al., *bioRxiv* (2026), doi:10.64898/2026.04.09.717343 | stacks (34), mismatches (89), 5' dangles (16), 3' dangles (16) |
| `S` | N6-methyladenosine m6A | `rna_mod_m6A_parameters.json` (`d18bc33b`) | E. Kierzek, X. Zhang, R. M. Watson, S. D. Kennedy, M. Szabat, R. Kierzek, D. H. Mathews, *Nat. Commun.* 13 (2022) 1271, doi:10.1038/s41467-022-28817-4 | stacks (15), terminal (2), mismatches (7), 5' dangles (1), 3' dangles (3) |
| `I` | inosine | `rna_mod_inosine_parameters.json` (`f0a595f7`) | D. J. Wright, J. L. Rice, D. M. Yanker, B. M. Znosko, *Biochemistry* 46 (2007) 4625–4634, doi:10.1021/bi0616910; D. J. Wright, C. R. Force, B. M. Znosko, *Nucleic Acids Res.* 46 (2018) 12099–12108, doi:10.1093/nar/gky907 | stacks (19), terminal (4) |

216 parameters in total.  `tools/gen_mod_lean.py --check` decodes `formal/Modified/Params.lean` and compares every entry with
the four JSON files (part of `formal/verify_all.sh`).

**Choice of the m1Ψ set.**  ViennaRNA 2.8.0 ships two m1Ψ sets: Kierzek et al. (optical melting; the one used) and
N. Dutta, J. Sarzynska, I. Deb, A. Lahiri, *Phys. Chem. Chem. Phys.* 26 (2024) 992–999, doi:10.1039/D3CP02442C
(computed by linear interaction energy; three-decimal values; not used).  D. Mauger et al., *PNAS* 116 (2019) 24075–24083,
doi:10.1073/pnas.1908052116, motivates m1Ψ but publishes no nearest-neighbour table usable here; no number is taken from it.
The Kierzek m1Ψ set is a preprint; results that depend on it say so.  The alternative Ψ set (Shabangu et al.) is not used.

### Conversion

Every JSON value has at most two decimals; it is converted exactly with `decimal.Decimal` (`tools/mod_params.py`).
ViennaRNA itself converts with the C cast `(int)(x * 100.)`, which truncates the binary product and differs in 8 entries,
all of the m1Ψ set: stacks `1CAG` −2.53 (ViennaRNA −252), `C1GG` −2.01 (−200), `A11G` −1.16 (−115), `AU1G` −0.29 (−28);
mismatches `AUU1`, `A1U1`, `GUU1`, `G1U1` −1.13 (−112).  The model uses the exact values.

### Energy rule (the convention of ViennaRNA's modified-base soft constraints)

For a word `w` over `A C G U P M S I`, the energy of a secondary structure is the Full Turner 2004 energy on the **fallback
word** (`P, M ↦ U`, `S ↦ A`, `I ↦ G`, field `fallback` of the JSON files) plus, for every modification `x` present, the
corrections of `src/ViennaRNA/constraints/sc_cb_mod.c` (ViennaRNA 2.8.0): in every context for which the file of `x` lists a
parameter, the parameter **replaces** the Turner 2004 value of the fallback letters; every other context keeps the fallback
value (ViennaRNA's documented fallback convention).  The contexts and where they apply:

| Context | Correction | Applied in |
|---|---|---|
| stack `5'-ik-3'/3'-jl-5'`, pair `(i,j)` or `(k,l)` with `x`; key `ikjl`, else `ljki` (below) | published − Turner 2004 stack | stacks and bulges of one site |
| terminal penalty of a pair `(a,b)` with `x` | published − AU/GU penalty (0 or 50) | hairpins; internal loops and bulges with ≥ 2 unpaired sites on a side; multiloop pairs; exterior helices |
| mismatch `5'-b b+1-3'/3'-a a-1-5'` of a pair `(a,b)` | published − Turner 2004 multiloop mismatch | hairpins, internal loops with unpaired sites on both sides (both pairs), multiloops, exterior loop |
| dangling end at an end of the word | published − Turner 2004 dangle | exterior helices at the ends of the word |

**Stack orientation (reversed-key rule).**  A stack with outer pair `(i, j)` and inner pair `(k, l)` is the doublet
`5'-i k-3'/3'-j l-5'`; read from the other strand it is `5'-l j-3'/3'-k i-5'`.  The model takes the published value of
the key `ikjl` if the file lists it, and otherwise the value of the reversed key `ljki`.  The files list each doublet in one
orientation only: no table contains both a non-palindromic key and its reverse (checked for all four files; the
palindromic keys `UXXU`, `XUUX` of I and m6A and `AXXA`, `GXXG`, `XAAX`, `XGGX` of m1Ψ are their own reverses).  This is
the rule of ViennaRNA 2.8.0 for every stack whose modified base lies in one pair: `parse_stacks`
(`src/ViennaRNA/constraints/sc_cb_mod_parser.c`) stores a key `k0k1k2k3` once, under the pair `(k0, k2)` if it holds the
modified base and otherwise under `(k3, k1)`, and `sc_PAIR_IL_stack` (`sc_cb_mod.c`) reads the outer pair `(i, j)` if it
holds the modified base and otherwise the inner pair `(l, k)`.  Example: `CACCAGCGCMGG` with `..(((....)))` contains the
stack `5'-MG-3'/3'-AC-5'` (m1Ψ only in the inner pair), whose published key is `XGAC` = −2.58 kcal/mol; its energy is
−128 dcal/mol (−80 if the reversed key is not read, the error of the first version of this project).

Each group applies only if the file of `x` has parameters of that kind (ViennaRNA's `available` flags): Ψ and I have stacks
and terminal penalties, m1Ψ stacks, mismatches and dangles, m6A all four.

**Pairs.**  A modified nucleotide pairs only with its published partners (Ψ, m1Ψ: A, G; m6A: U; I: U, C).  These are
exactly the Watson–Crick and wobble partners of the fallback letters (Lean: `Modified.mlegal_eq`), so the pair set is that
of the fallback word.  Without modified letters the model *is* Full Turner 2004 (Lean: `Modified.modLoops_unmodified`).

**Three deliberate differences from the ViennaRNA 2.8.0 implementation.**  (1) Exact decimal conversion (above).  (2) For a
mismatch or dangle whose closing pair contains the modified base, `init_mismatches` and `init_dangles` take the Turner
reference value of the *reversed* pair type (`md->pair[pp][unmod]` for the orientation `(x, pp)`), whereas canonical closing
pairs use the pair type in the orientation of the call.  The model uses the pair type in the orientation of the call for
every pair, so that a published value always replaces the value of the same context.  (3) When *both* pairs of a stack
hold the same modification, ViennaRNA reads only the outer pair, so a doublet published in the other orientation is not
found: 8 stacks are affected, read in the orientation of the outer pair `UUXX` (I, m6A) and `AAXX`, `AGXX`, `GAXX`,
`GGXX`, `GXXA`, `XAGX` (m1Ψ).  The model applies the reversed-key rule to these stacks too, so that a doublet has the same
energy in both orientations.  On the 2160 random words of gate 2A, ViennaRNA's literal lookup would change the energy of
3754 of 193,626 structures (260 words, 160 of them with global m1Ψ) and the minimum energy or its multiplicity of 13 words
(`tools/gate2a_py.py`, diagnostic line).

The ViennaRNA 2.8.0 Python binding was also tested directly with `fold_compound.sc_mod_json` on the same 2160 words
(`tools/compare_vienna.py`, `data/vienna_comparison.txt`). Every compatible structure was forced with hard constraints,
and the forced fold was checked against the requested structure. The original model differs from ViennaRNA for 36,131
of 193,626 structures in 648 words. The disjoint counts are 2,838 decimal only, 27,654 reference only, 1,349 stack only,
1,885 decimal and reference, 224 decimal and stack, 1,655 reference and stack, and 526 all three. Applying all three
ViennaRNA conventions reconciles every forced-fold energy. Minimum energy or its multiplicity changes in 118 words.

The unmodified `eval_structure` entry point on the same soft-constrained fold compound disagrees with forced folding
for 75,601 structures. For example, `GUSGSGGUCGAGG` with `..(....).....` gives 400 dcal/mol in `eval_structure` and
350 in both the forced fold and the project model. Unconstrained ViennaRNA folding agrees with the minimum of the
forced-fold energies on all 2160 words.

**Scope.**  37 °C only (enthalpies unused).  No modified special hairpin loops, no coaxial stacking (as Turner 2004 in
ViennaRNA's default).  Interior loops of every size (no limit of 30, as `../turner-designability`).

## B. Complex pseudoknots (`formal/ComplexKnots`, `tools/knot_engine.hpp`)

### Constants (Dirks & Pierce 2003)

| Constant | Value | Integer | Use |
|---|---:|---:|---|
| β₁ | 9.6 kcal/mol | 960 | pseudoknot in the exterior loop |
| β₁ᵐ | 15.0 kcal/mol | 1500 | pseudoknot in a multiloop (nested pseudoknot inside an outer stem) |
| β₁ᵖ | 15.0 kcal/mol | — | pseudoknot inside a pseudoknot gap: outside the class, not used |
| β₂ | 0.1 kcal/mol | 10 | per stem of a pseudoknot; per helix inside a gap |
| β₃ | 0.1 kcal/mol | 10 | per unpaired site inside a pseudoknot |

Source: R. M. Dirks, N. A. Pierce, *J. Comput. Chem.* 24 (2003) 1664–1677, doi:10.1002/jcc.10296, equation (16)
`G_pseudo = β₁ + β₂ B + β₃ U`, values on p. 1674 (also `../rna-switches-and-knots/PK_MODEL.md`).  Independently: the dp03
column of Table 6 of M. Andronescu, C. Pop, A. Condon, *RNA* 16 (2010) 26–42, doi:10.1261/rna.1689910 (external
pseudoknot 9.60, pseudoknot in a multiloop 15.00, pseudoknot in a pseudoknot 15.00, unpaired base in a pseudoknot 0.10,
nested substructure in a pseudoknot 0.10).  Noncrossing parts and stacks: Turner 2004 (section 0); AU/GU terminal penalty
50 (`Misc` of `rna_turner2004.par`) at both ends of every stem, as Dirks and Pierce (p. 1673).

### Energy rule (conventions)

* **Core** of a pseudoknot = β₂ · (number of stems) + stems + gaps.  An H-type has 2 stems (β₂·2 = 20, the value of
  Dirks & Pierce's figure 15 for an H-type with empty interior, as in `../rna-switches-and-knots`); a kissing hairpin has
  3 stems (β₂·3 = 30).  *Convention:* β₂ is counted once per stem for both topologies.  (HotKnots/Andronescu count
  0.20 per band; with that count every core would be 20 or 30 higher.)
* **Stem** of m pairs: its m − 1 Turner 2004 stacks plus the AU/GU penalty at both ends.  Stems are perfect (no bulges).
* **Gap**: β₃ per unpaired site; per helix β₂ + AU/GU penalty + its full Turner 2004 energy ("nested substructure").
  Gap contents are noncrossing.
* **Context**: in the exterior loop β₁; in a multiloop β₁ᵐ + 2 · (−0.9 kcal/mol), the multiloop branch penalty of
  Turner 2004 for the two pairs of the pseudoknot that border the multiloop (Dirks & Pierce's multiloop rule
  α₁ + α₂ B + α₃ U, B counting the pairs that border the loop): 1500 − 180 = 1320.  A loop closed by a pair whose content
  contains a pseudoknot is a multiloop (closing penalty, branches, unpaired sites of Turner 2004).
* Pseudoknot helices get no dangling ends; noncrossing helices keep the `-d2` mismatches.
* **Kissing hairpins** are outside the algorithmic class of Dirks & Pierce; the same energy function is applied to them,
  as HotKnots does with the DP parameters (J. Ren, B. Rastegari, A. Condon, H. H. Hoos, *RNA* 11 (2005) 1494–1504,
  doi:10.1261/rna.7284905; Andronescu et al. 2010 evaluate DP parameters on kissing hairpins).  The multiplicative
  factors 0.83 of the HotKnots dp03 column are not part of Dirks & Pierce's model and are not used.
* No steric rule beyond the distance of 4 for every pair (as `../rna-switches-and-knots`); loops may be empty.

### Structure class

Noncrossing structures, H-type pseudoknots and kissing hairpins, in the exterior loop and in every multiloop (so
pseudoknots may be nested inside outer stems), with noncrossing gap contents (so a pseudoknot may contain hairpins in its
loops).  Different structures of the class have different sets of pairs (checked by enumeration: 0 duplicates among
890,182 structures, `data/knot_crosscheck_log.txt`).

## C. Non-canonical pairs and loop modules (`formal/NonCanonical`, `tools/noncanon_engine.hpp`)

* **Non-canonical-aware model** ("typed") = Full Turner 2004.  Its sequence-dependent loop parameters are measured
  contributions of non-canonical pairs: the complete tables for 1 × 1, 1 × 2, 2 × 2 internal loops (tandem G·A and other
  mismatches), the first-mismatch terms of internal loops (G·A, U·U, G·G bonuses folded into `mismatch_interior`,
  `_1n`, `_23`), terminal mismatches of hairpins and the special hairpin loops (GNRA, UUCG, …).  No further numbers.
* **Canonical-only model** ("floppy") = the same model with sequence-blind loops: hairpin loops use the terminal mismatch
  of an unknown pair of letters, `mismatch_hairpin` row N column N of `rna_turner2004.par` (CG −80, GC −50, GU 20, UG 0,
  AU −10, UA 0), and no special loops; every internal loop with unpaired sites on both sides (also 1 × 1, 1 × 2, 2 × 2)
  uses the generic rule initiation + asymmetry + closure, the closure being `mismatch_internal` row N column N (0 for CG and
  GC, 70 otherwise; identical in `_1n` and `_23`).  Stacks, bulges, multiloops, exterior loop unchanged.
* **Typed modules** (classification, no energy of their own): Leontis–Westhof families — a first mismatch G·A/A·G is a
  sheared pair (trans Hoogsteen/sugar edge), U·U, A·A, G·G are cis Watson–Crick pairs (N. B. Leontis, E. Westhof,
  *RNA* 7 (2001) 499–512, doi:10.1017/S1355838201002515).  *Tandem sheared G·A*: a 2 × 2 loop with both strands 5'-G A-3'.
  *Kink-turn*: three-site bulge followed by the tandem sheared G·A, A·G that opens the non-canonical stem (D. J. Klein,
  T. M. Schmeing, P. B. Moore, T. A. Steitz, *EMBO J.* 20 (2001) 4214–4221, doi:10.1093/emboj/20.15.4214; motif family of
  the RNA 3D Motif Atlas: A. I. Petrov, C. L. Zirbel, N. B. Leontis, *RNA* 19 (2013) 1327–1340,
  doi:10.1261/rna.039438.113).  In canonical secondary-structure terms a kink-turn is a (b + 2) × 2 internal loop.
* **Scope.**  No primary nearest-neighbour parameters exist for kink-turns, loop E or other 3D modules *as modules*; the
  model attaches none.  Their stability enters only through the Turner 2004 loop terms of their letters.

## Gate 1

Zero missing or guessed entries: every number is a table entry of the files above or a constant of the cited papers;
the conventions of sections A–C are stated where the sources leave a choice.

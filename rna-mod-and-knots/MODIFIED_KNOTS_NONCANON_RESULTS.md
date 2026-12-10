# Modified nucleotides, complex pseudoknots and non-canonical pairs in exact nearest-neighbour design

Author: Pomirleanu Vlad-Andrei

This project extends exact (certified) secondary-structure designability in the nearest-neighbour model in three
directions: modified nucleotides (Subsystem A, `formal/Modified`), complex pseudoknots (Subsystem B,
`formal/ComplexKnots`) and non-canonical base pairs (Subsystem C, `formal/NonCanonical`). The Lean theorems are stated
against the energy models and certificate checks in v4.34.0-rc1. Section 4 reports the clean
end-to-end verification run.
The energy model of Full Turner 2004 (`-d2`) and its soundness theorems are read, unchanged, from `../turner-designability`
and `../rna-switches-and-knots`.

Energies are in dcal/mol (100 dcal/mol = 1 kcal/mol), 37 °C.  "Gap" is the
energy of the best other structure minus that of the target; "P" is the Boltzmann probability of the target in the full
ensemble of the model (all secondary structures, and for Subsystem B all structures of the pseudoknot class).

## 1. Parameter provenance

Details in `PARAMETERS.md`; checksums in `data/vienna/SHA256SUMS`, external data in `data/PROVENANCE.md`.

* Full Turner 2004: `rna_turner2004.par` of ViennaRNA 2.8.0, byte-identical to the file of `../turner-designability`
  (Mathews et al., PNAS 101 (2004) 7287, doi:10.1073/pnas.0401799101; Turner & Mathews, NAR 38 (2010) D280,
  doi:10.1093/nar/gkp892).
* Modified nucleotides: the four modified-base parameter files of ViennaRNA 2.8.0 (`rna_mod_*_parameters.json`):
  pseudouridine Ψ and N1-methylpseudouridine m1Ψ, N6-methyladenosine m6A, inosine I, with the primary sources recorded in
  `PARAMETERS.md` (all DOIs checked).  216 entries, converted from kcal/mol to dcal/mol by exact decimal arithmetic
  (`tools/mod_params.py`); 8 entries (all m1Ψ) differ by 1 dcal/mol from ViennaRNA's own floating-point cast, recorded in
  `PARAMETERS.md`.  Semantics: ViennaRNA's fallback-plus-correction scheme (`sc_cb_mod.c`), with the multiloop mismatch of
  Turner 2004 as reference value of the mismatch corrections.
* Pseudoknots: the constants of Dirks & Pierce (J. Comput. Chem. 24 (2003) 1664, doi:10.1002/jcc.10296): β₁ = 9.6,
  β₁ₘ = 15.0, β₂ = β₃ = 0.1 kcal/mol, on top of Full Turner 2004 inside the stems and gaps.
* Non-canonical pairs: the Turner 2004 loop tables (int11, int21, int22, terminal mismatches with G·A, U·U, G·G bonuses,
  special hairpins), against a sequence-blind control model whose two tables (`hpNN`, `ilNN`) are the (N, N) entries of
  `mismatch_hairpin` and `mismatch_internal` (`tools/check_nc_params.py`).

## 2. Master table of theorems

### Subsystem A: modified nucleotides (`formal/Modified`)

| Theorem | Lean name | Statement | Numbers |
|---|---|---|---|
| M1 (a) | `m1_global_m1Psi`, `m1a_turner` | `CGUGUCAGUAGAUAUGGUGCUAAG`: the unique optimum changes from `((((((....))))))........` to `.((((((.......))))))....` under global U ↦ m1Ψ | U: E −480, gap 240, P ≥ 95.83 %; m1Ψ: E −705, gap 245, P ≥ 96.28 % |
| M1 (b) | `m1_global_m1Psi`, `m1b_turner` | `UGGUGUGUUUUUGUGUCU`: the unique optimum changes from the open chain to `.((((((....)))))).` under global U ↦ m1Ψ | U: E 0, gap 340, P ≥ 95.85 %; m1Ψ: E −451, gap 303, P ≥ 97.81 % |
| M2 (I) | `m2_inosine_switch` | `GAAUGCCGGGGGGCGCUCUGGC`: one A ↦ I at zero-based site 2 switches the unique optimum between `....(((((((....)))))))` and `(((((((....)))))))....` | before: E −1040, gap 230, P ≥ 96.53 %; after: E −1257, gap 217, P ≥ 96.29 % |
| M2 (m6A) | `m2_m6A_switch` | `CCUCGCAUUCGCGGGGGUGAGUGC`: one A ↦ m6A at zero-based site 6 switches the unique optimum from `....((((((((....))))))))` to `((((((....))))))........` | before: E −1090, gap 100, P ≥ 81.71 %; after: E −1025, gap 92, P ≥ 79.37 % |
| M3 | `m3_rescue_p67`, `p67_m1Psi`, `p67_m6A`, `p67_inosine`, `p67_all` | Eterna100 V1 #67, undesignable with A C G U, is designable over {A,C,G,m1Ψ}, {A,C,G,U,m6A}, {A,C,G,U,I} and over all eight letters | E −416, −407, −762, −880; gaps 5, 5, 176, 198; P ≥ 41.65 %, 49.06 %, 94.13 %, 95.37 % |
| M4 | `m4_undesignable`, `m4_example` | `(( ·ᵇ (x) ))`, bulge `b ≥ 4`, any inner `x`: never the unique optimum, over all eight letters at any sites | generated minimum of the seven-letter correction: −354; the kernel checks the sufficient lower bound −360, offset by bulge initiation ≥ 360 |
| M5 | `m5_U`, `m5_m1Psi`, `m5_ddG` | the hairpins `(ᵖ ⁸ )ᵖ .` of `Uᵖ C⁸ Aᵖ C` and `m1Ψᵖ C⁸ Aᵖ C`, for all sizes | U, p ≥ 8: E = 630 − 90 p, gap exactly 40; m1Ψ, p ≥ 6: E = 633 − 123 p, gap exactly 73; ΔG(m1Ψ) − ΔG(U) = 3 − 33 p for all p ≥ 1 |

The m6A follow-up used `tools/m6a_search.py` to run 20 jobs across five target-pair/site combinations, with four
seeds and 125,000 iterations per combination and seed (2.5 million iterations total). The highest observed minimum of
the two target probabilities was 0.7938, attained by the tabulated sequence (0.817188 before substitution and 0.793792
after). No searched design reached 95 % on both sides. This is a result for the searched targets and seeds, rather than
an exhaustive upper bound (`data/search/m6a_linux.txt`).

M3 in detail (`data/m3_motifs.tsv`, `tools/m3_eterna.py`, `tools/motif_mod.cpp`).  The 22 impossible Eterna100 targets (20
of V1, #72 and #87 of V2) are refuted in `../eterna-open` by a motif and a rival structure.  For the 13 targets refuted by a
single rival, the exact maximum of E(rival) − E(motif) over all words of an extended alphabet (bucket elimination) decides
whether that rival still refutes them (14 targets; #61 and #92 share one motif):

| alphabet | rival still refutes | rival no longer refutes |
|---|---|---|
| A C G U | 14 | 0 |
| A C G m1Ψ (global U ↦ m1Ψ) | 6 (#57, 78, 80, 86, 87, 90) | 8 (#52, 61, 67, 72 V1, 72 V2, 91, 92, 96) |
| A C G U m6A | 7 (#57, 78, 86, 87, 90, 91, 96) | 7 (#52, 61, 67, 72 V1, 72 V2, 80, 92) |
| A C G U I | 3 (#57, 87, 90) | 11 |
| all eight letters | 1 (#57) | 13 |

The 8 targets with tree certificates (several rivals combined) are not re-examined.  A
rival that no longer refutes does not by itself make a target designable.  #67 (61 nt) is designable: the design search
(`mod_explorer rescue`) found words whose unique optimum is the target, certified in `Modified/Rescue.lean`; for the first
three alphabets the gap found equals the exact maximum of E(rival) − E(motif), so these gaps are the largest possible.
Design searches for #61, #72 and #52 were run for the four-letter alphabet only (`data/search/m3_rescue.txt`); the other
targets are 284–400 nt.

### Subsystem B: complex pseudoknots (`formal/ComplexKnots`)

The class: noncrossing structures with H-type pseudoknots and kissing hairpins (K-type), also inside helices and with
noncrossing structures inside their gaps.  Its soundness (Zuker-type minimum certificates and McCaskill-type partition
function bounds over the whole class) is proven in `Sound`, `Check`, `Unique`, `Boltzmann`, `McCaskill`.

| Theorem | Lean name | Statement | Numbers |
|---|---|---|---|
| K1 | `k1_kissing` | `GGCAGCCAGCCCCGAGGCACGG`: the kissing hairpin `(((.[[[.)))(((.]]].)))` (three stems of three pairs) is the unique optimum of the class | E −880, gap 260, P ≥ 96.56 % |
| K2 (a) | `k2_enclosed` | `GGCCGCAGGGCGGACCCCGGACCGCCCACCGGGGAGCGGCC`: an H-type knot with stems of six pairs enclosed in an outer stem of six pairs, `((((((.((((((.[[[[[[.)))))).]]]]]].))))))` | E −2650, gap 230, P ≥ 95.85 % |
| K2 (b) | `k2_inner_hairpin` | `CCAGGGCUGCCCAAAGGGCUGCCGGUGCCCUGGCCCGGC`: an H-type knot whose first gap holds a hairpin, `(((((((.((((...)))).[[[[[.))))))).]]]]]` | E −2420, gap 260, P ≥ 96.81 % |
| K3 | `kiss_short_stems` | a kissing hairpin spanning the word, all stems ≤ 2 pairs, gaps with ≥ 3 elements: never the unique optimum, for every word | the three stems gain ≤ 10.2 kcal/mol, the knot pays β₁ + 3β₂ = 9.9 plus 0.1 per gap element |
| K3 instance | `kiss26_negative`, `kiss26_undesignable` | stems of two pairs and a hairpin of three pairs in the middle gap: undesignable although its energy is negative for some word | `GGAGGACCGGGGAAACCCGGACCACC`: E −300 |
| K4 | — | kissing family with `p` pairs in each of three stems | checked for `p = 3..24`: unique class MFE, E = 2090 − 990p, gap 260; **not formalized** for all sizes (see §5) |

The Linux extension (`data/search/k4_family_linux.txt`) uses `K4_FAST=1 python3 -B tools/k4_family.py 13 24`.
The factored folding recurrence sums over the first and third stem lengths separately for a fixed middle stem. It
matched brute force on the Gate 3A population and reproduced the benchmark TSV byte for byte. At `p = 24` the word
has 148 sites, the target has E = −21,670, and its model probability is 0.968312.

Benchmark of the class (`tools/knot_benchmark.py`, `data/benchmark/knot_benchmark.tsv`; target sets in
`data/PROVENANCE.md`):

| set | targets | in the class (H / K) | native sequences folded (n ≤ 100, canonical pairs) | target = unique MFE of the native sequence |
|---|---|---|---|---|
| OpenKnot57 | 57 (11 H, 46 K by stem crossings) | 18 (11 / 7) | 15 | 4 |
| PseudoBase++-339 | 339 (179 H, 160 K) | 183 (179 / 4) | 178 | 12 |

All H-type targets lie in the class; most targets with three or more mutually crossing stems do not (they need
structures beyond H and K).  Native sequences rarely fold to their target in this energy model (16 of 193): the model
with Dirks–Pierce constants is a weak predictor of natural pseudoknots, while the designs above show that it can be made
to fold exactly and with high probability.

### Subsystem C: non-canonical pairs (`formal/NonCanonical`)

Typed model = Full Turner 2004 (its loop tables are the measured contributions of non-canonical pairs in loops);
floppy model = the same with sequence-blind loops (no loop table encodes a non-canonical pair).

| Theorem | Lean name | Statement | Numbers |
|---|---|---|---|
| NC1 | `nc1_two_way` | `CGAUUGACUCCUCCGGGAGGAGAUCA` with a tandem sheared G·A loop: unique optimum in the typed model, not in the floppy one; `AGCGUACUCGGGUACGCGAGGUCGU`: the reverse (typed rival with a U·U / sheared G·A loop) | typed: gap 310, P ≥ 98.13 %; floppy: gap 250, P ≥ 95.24 % |
| NC2 | `nc2_tandemGA`, `nc2_kinkTurn`, `nc2_modules` | designs whose internal loop is a tandem sheared G·A (`AGGCGGACCGCCUCGGCGGGACGCCA`) and a kink-turn-like loop (`AGGGCGAAGACCGCUACGGCGGGAGCCCA`) | E −1980, gap 380, P ≥ 99.74 %; E −1590, gap 380, P ≥ 99.57 % |
| NC3 | `nc3_typed`, `nc3_floppy`, `nc3_sharp` | `(( ·ᵃ (x) ·· ))` with the kink-turn letters: undesignable for a ≥ 6 in the typed model (any x), a ≥ 5 in the floppy model (any word); a = 5 has a typed design that the floppy model excludes | `GCGAAGAGCCCGCCUCGGCGGGUGAGC`: E −1320, gap 80, P ≥ 72.30 % |

## 3. Gates

| Gate | Check | Result |
|---|---|---|
| 1 | parameters | 216 modified-base entries = JSON (`gen_mod_lean.py --check`); hpNN, ilNN = par; par = sibling copy |
| 2A | modified DP = brute force | C++: 2400 words, n = 8..16, 215 085 structures, 0 mismatches, max Z and P deviation 4.43e−15. Python: 2160 words, n = 8..16, 193 626 structures, 0 energy or MFE mismatches against C++; both give −128 for the stack-orientation regression |
| 3A | pseudoknot DP = brute force | 1500 words, n = 8..16, 890 182 structures (731 506 knotted, 167 371 kissing, 250 452 nested), 0 duplicate pair sets, 0 mismatches, max Z deviation 5.01e−14 |
| 4A | non-canonical DPs = brute force | 1000 words × 2 models, n = 8..15, 104 364 structures, 0 mismatches, max Z and P deviation 3.6e−15 |
| 5 | `formal/verify_all.sh`, `tools/reproduce.sh` | see §4 |

The three C++ crosscheck logs were regenerated on macOS (arm64, `-O3 -march=native`) and reproduced byte for byte
by the clean run below; a Linux x86-64 run gave the same structure and mismatch counts, differing only in the
floating-point rounding diagnostics. The Python gate log was unchanged. On its 193 626 structures,
ViennaRNA 2.8.0 forced folding differs in 36 131 energies from the project model; the three documented conventions
explain every difference (see `PARAMETERS.md` and `data/vienna_comparison.txt`). The M3 motif table reproduced byte for
byte after guarding energy evaluation on assignments already excluded by pair legality.

## 4. Verification (`formal/verify_all.log`)

`tools/reproduce.sh` (log `data/reproduce.log`) rebuilt the C++ tools from a clean state on macOS (arm64), reran
gates 2A–4A and the Python gate (including the −128 stack-orientation regression), reproduced the M3 motif table and the
benchmark TSV byte for byte, checked the four #67 rescue energies, and then invoked `formal/verify_all.sh`
(log `formal/verify_all.log`). The formal run uses Lean and Mathlib v4.34.0-rc1, cleans the project package while
retaining the downloaded Mathlib cache, and builds one module at a time (`BUILD=sequential`, `JOBS=1`) under the
resident-memory guard `CAP_KB=15000000`.

All 44 project and sibling modules were built and replayed by `leanchecker`; the 31 Lean files of this project hold
2781 theorems. The 29 headline theorems of `audit/Headline.lean` depend only on `propext`, `Classical.choice` and
`Quot.sound` (`formal/audit/axioms.txt`). The source scan found no `sorry`, `admit`, `axiom`, `native_decide`,
`unsafe`, `implemented_by`, `extern`, `bv_decide`, `ofReduceBool` or `opaque`, and the author line in
every Lean file. All eight ViennaRNA parameter files matched their checksums, the Turner file matched the sibling copy,
the 216 modified parameters matched the JSON files, and `hpNN` and `ilNN` matched the Turner table. The eight generated
Lean certificate files were reproduced byte for byte by their generators, and no file of the three sibling projects was
written during the run. The largest certificates, `ComplexKnots.CertGaphp39` and `ComplexKnots.CertNested41`, took
about 14–15 minutes each to build and 13 minutes each to replay. Peak resident memory of a single process was 8.41 GB;
the whole run took 70 minutes.

## 5. Honest limits

* **K4 (all-size kissing family) is not formalized.** The proposed statement is `KM.UniqueK` for `w(p)` and its kissing
  target, with gap at least 1 for every sufficiently large `p`. The M5 induction cannot be reused: its key `tops_le`
  lemma limits the compatible forest to a single top-level helix, and its interior bound is expressed using the two
  homogeneous pairing blocks. The K4 word has three interleaved stems, and `KS.arc` can enclose a knot while each
  `Knot.H` or `Knot.K` can have independent noncrossing gap forests. A global pairing-block and energy bound must rule
  out rivals that redistribute stacks among these components or save a knot or loop penalty. A count of G–C pairs does
  not determine the number of adjacent stacks or the loop penalties. For the target, the stack contribution is
  `−990(p−2) − 340 − 340 − 240`, and initiation, three stems and four unpaired gap sites add 1030. This accounts for
  `2090 − 990p` for `p ≥ 2`, but leaves the rival lower bound open. No K4 theorem is included in the formal audit.
* **M3 is a rescue of one target.**  For the other 12 targets whose single rival stops refuting them the modified alphabets only remove the old
  refutation; whether they become designable is open.  Targets with tree certificates were not re-examined.
* **Probabilities below 95 %.** The m6A switch's certified bounds are 81.71 % and 79.37 %. For two targets that are
  compatible on both sides, 95 % on both sides would require their relative energy to shift by at least
  $$2RT\ln 19$$, about 3.63 kcal/mol at 37 °C. This necessary condition follows by comparing each target's Boltzmann
  weight to the other's; it is not a bound on the maximum shift a single m6A can produce. M3 with m1Ψ or m6A has a
  gap of 0.05 kcal/mol, and the NC3 sharp example has a certified lower bound of 72.30 %.
* **Model scope.**  Modified nucleotides use ViennaRNA's correction scheme with its published tables; contexts without
  published values fall back to the unmodified letter.  The pseudoknot class has H- and K-types only, with the
  Dirks–Pierce constants; structures with three or more mutually crossing stems are outside it.  Non-canonical pairs are
  modelled only through the Turner 2004 loop tables (no explicit non-canonical stems).
* **Benchmark data source.**  The PseudoBase servers did not answer; both target sets were taken from a public mirror
  whose checksums match its manifest (`data/PROVENANCE.md`).
* **Build resources.**  One earlier monolithic build of the 41-nt certificate exceeded the 10 GB budget (16.1 GB resident;
  Lean's own `-M` limit did not stop it).  The certificate checks were then split into bounded parts and every build runs
  under `formal/rsscap.sh`. The clean run of §4 stayed below 8.5 GB per process with a 15 GB guard.

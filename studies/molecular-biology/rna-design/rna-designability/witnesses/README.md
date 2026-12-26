# Examples and certificates for RNA design

[Study](../README.md) · [Paper](../paper/main.pdf) · [Lean proofs](../formal/)

A *witness* is an example that establishes a claim. For a possible fold, the witness can be a sequence that gives that fold the highest score on its own. For an impossible fold, a certificate records the steps needed to rule out every sequence.

The folders follow the questions in the paper. [Isolated pairs](isolated-pairs/) stand alone, [hairpins](hairpin/) have a minimum loop length, [wobble](wobble/) allows G–U pairs and [balanced designs](balanced/) restrict the mix of letters.

## Replay one case

Start in the parent folder, `rna-designability/`. Complete the [Lean build](../formal/README.md#build-and-check) first. The replay script needs `xz`, `tar` and a C++17 compiler. All commands below start in `rna-designability/`.

```sh
sh witnesses/replay.sh y15
```

Use `all` in place of `y15` to check every runtime certificate. The script unpacks the files in temporary storage. The table below lists the evidence for each case.

Indices start at zero. Dot-bracket files end with a newline where the Lean checks expect one.

## Wobble models (paper Section 5)

| Folder | Content | Check |
|---|---|---|
| `wobble/y19-unit/` | the 1,684-site target `g1-y-compact-witness.db` (445 pairs, 794 unpaired sites, ten branching faces), its role chart, the unit-model CNF (8,160 variables, 180,460 clauses), the clause reasons and the LRAT refutation (498,188 steps) | `sh witnesses/replay.sh y19-unit` |
| `wobble/y19-weighted/` | the weighted-model compact CNF (91,901 clauses), threshold gates, reasons and LRAT refutation (1,956,430 steps) | `sh witnesses/replay.sh y19-weighted` |
| `wobble/y16/` | the 1,420-site arm-16 target `short.db`, its chart, the common CNF (10,958 variables, 102,991 clauses), gates, reasons and 57 residual LRAT blocks | `sh witnesses/replay.sh y16` |
| `wobble/y15/` | the arm-15 target and its designing word (unit optimum 357, weighted optimum 714), and the arm-1 control | `sh witnesses/replay.sh y15` |
| `wobble/seam12/` | the 1,418-site seam-12 source, its word (unit optimum 378, weighted optimum 756), and the full record | `sh witnesses/replay.sh seam12` |
| `wobble/common-gap/` | the 26-site target that needs mixed letters at unpaired sites, and its word | `python3 companion-app/cli/rna_cert.py` |

Large files are compressed with `xz`.
Files larger than 45 MB after compression are split into numbered parts (`*.xz.part00`, `*.xz.part01`, …); `replay.sh` joins them.
`tools/g1_word_bounds.cpp` computes an upper-bound table for a word; the table is untrusted input, and Lean rebuilds the word, the weights and every inequality.

The y16 check reuses the weighted Y19 formula and its refutation as the source of the residual cover, and also runs `SixPair.UniformY.upperCertificate`, which excludes every arm length 16 + k.

## Isolated pairs (Section 3)

`isolated-pairs/witnesses.txt` lists the small targets and words of the section.
Check any of them with the command-line certifier, for example:

```bash
python3 companion-app/cli/rna_cert.py "(..)(((.)))(..)(.)" --model iso --word ACCUGAACUUCCUUGUGA
python3 companion-app/cli/rna_cert.py "(..)((.))(..)(.)" --model iso
```

## Minimum hairpin length (Section 4)

`hairpin/host-eval.txt` is the Lean evaluation of the native host chain for k = 0, …, 6 (`x` marks a blocked site) and the statement of `bad_host`.

## Balanced design (Section 6)

`balanced/gap49-words.json` gives designing words of the 49-site target `((...))((...((...))))((...((...))))((...((...))))` for each GC count from 22 to 27.
`RNA.Balanced.Gap49.relaxation_gap` proves that no design exists at GC count 21 or 28.

`balanced/sibling-words.txt` gives a balanced design with run at most three for arrays of three hairpins (364 arrays, stems of 2 to 5 pairs) and four hairpins (495 arrays, stems of 2 to 4 pairs), with loops of 1 to 3 sites.
Each line has the target and the word.
`tools/balanced_census.cpp` produces these words and the census of targets without a balanced design:

```bash
c++ -O2 -std=c++17 witnesses/tools/balanced_census.cpp -o balanced_census
./balanced_census siblings 3 5
./balanced_census siblings 4 4
./balanced_census census 20 3
./balanced_census census 13 0
```

The last command checks targets of length 13. It should report 374 eligible targets and 10 without a balanced design.

`RNA.Balanced.Obstruction.thirteen_obstruction` proves that `...((...))...` has a design but no balanced design.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

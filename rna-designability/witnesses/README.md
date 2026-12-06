# Witnesses and certificate files

Indices start at zero. Dot-bracket files end with a newline where the Lean checks expect one.

## Wobble models (paper Section 5)

| Folder | Content | Check |
|---|---|---|
| `wobble/y19-unit/` | the 1,684-site target `g1-y-compact-witness.db` (445 pairs, 794 unpaired sites, ten branching faces), its role chart, the unit-model CNF (8,160 variables, 180,460 clauses), the clause reasons and the LRAT refutation (498,188 steps) | `sh replay.sh y19-unit` |
| `wobble/y19-weighted/` | the weighted-model compact CNF (91,901 clauses), threshold gates, reasons and LRAT refutation (1,956,430 steps) | `sh replay.sh y19-weighted` |
| `wobble/y16/` | the 1,420-site arm-16 target `short.db`, its chart, the common CNF (10,958 variables, 102,991 clauses), gates, reasons and 57 residual LRAT blocks | `sh replay.sh y16` |
| `wobble/y15/` | the arm-15 target and its designing word (unit optimum 357, weighted optimum 714), and the arm-1 control | `sh replay.sh y15` |
| `wobble/seam12/` | the 1,418-site seam-12 source, its word (unit optimum 378, weighted optimum 756), and the full record | `sh replay.sh seam12` |
| `wobble/common-gap/` | the 26-site target that needs mixed letters at unpaired sites, and its word | `python3 ../companion-app/cli/rna_cert.py` (see below) |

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

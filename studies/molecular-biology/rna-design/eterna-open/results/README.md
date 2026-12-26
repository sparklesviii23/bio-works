# Reading the Eterna100 and ArchiveII results

[Study](../README.md) · [Classification](classification.tsv) · [Totals](eterna100_summary.tsv) · [Methods](../methods/)

Each Eterna100 puzzle has a number and a version. Use both. Puzzle 100, for example, has no solution in version 1 and has a solution in version 2 under the study’s rules.

Open `classification.tsv` in a spreadsheet and choose a tab as the separator. The `status` column gives the decision. For a solution, `word` contains the sequence and `gap_dcal` measures how far the closest rival lies above it in energy. The first row has a gap of 61 units, or 0.61 kcal/mol. The `evidence` column identifies the source of the decision.

## Check the totals

From `eterna-open/results/`, run this command to count the saved decisions by version. It reads the table without rerunning the searches.

```sh
awk -F '\t' 'NR > 1 { print $3, $5 }' classification.tsv | sort | uniq -c
```

There should be 100 entries per version, with 80 designs in V1 and 98 in V2. The [replay instructions](../README.md#reproduce) explain how to check the underlying evidence.

## File guide

| File or folder | Content | Made by (`tools/`) |
|---|---|---|
| `classification.tsv` | all 200 targets: status, gap, word or certificate | `classify.py table` |
| `eterna100_summary.tsv` | counts by version | `export_tables.py` |
| `prior_words.tsv` | earlier public words for targets without a unique-MFE sample | `prior_words.py` |
| `eterna100/V1`, `eterna100/V2`, `eterna100/extra` | refuter output: motifs, structures, certificates (`certs/*.tree`); `*.check`: independent check | `methods/joint_motif_refuter` |
| `p*.tree`, `p*.cert`, `nat_*.tree`, `*check.txt` | certificates of the targets that are certified in Lean, and their independent checks | `motif_refute`, `motif_exhaust`, `check_tree.py`, `check_cert.py` |
| `cli/` | designs checked with RNAfold and RNAsubopt 2.6.4 and with eterna-validator | `validate_cli.sh` |
| `ablation.tsv`, `ablation_summary.tsv` | ablation of the design methods: all runs, and one labelled row for each method, including the first version of the seeding that failed | `ablation.py`, `ablation_long.py`, `export_tables.py` |
| `joint_ablation.*`, `refuted_motifs.txt` | value of the joint bounds in the refuter | `joint_ablation.cpp` |
| `archiveII/summary.tsv`, `summary.md` | ArchiveII: ten families and total | `archive_run.sh`, `archive_summary.py` |
| `archiveII/new_motifs.tsv` | minimal motifs with 4 or 5 loops | `archive_summary.py` |
| `archiveII/fastmotif_comparison.*` | comparison with the FastMotif table and motif libraries | `compare_fastmotif.py` |
| `archiveII/<family>/` | motifs, structures and certificates for each family | `methods/joint_motif_refuter` |
| `p100_V1_tie_walk.txt` | tied words for #100-V1 | `p100_tie_walk.py` |
| `p90_p99/` | logs of the searches for #90-V2 and #99-V2 | `p90_p99.sh` |
| `triage.*` | dataset samples in this model | `triage.py` |
| `search/`, `logs/`, `p68_*.txt` | intermediate files and logs of the searches | several |
| `replay.log` | output of the last complete run of `tools/replay.sh lean` | `replay.sh` |

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

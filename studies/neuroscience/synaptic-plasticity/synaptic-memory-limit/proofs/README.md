# Verification guide

The [companion volume](../supplement.pdf) contains the proofs. The [driver](replay.py) runs each finite check in a separate Python process and stops at the first error. From the directory containing the two papers, run

~~~sh
python3 proofs/replay.py --full
~~~

Use Python 3 with assertions enabled and NumPy and SymPy installed. The full run includes 27 entries. Omitting `--full` skips the five-stage tensor calculation and the symbolic generator demonstration. The [full transcript](replay.log) identifies the program responsible for each result.

## Reading the checks

| Files | Role | Companion sections |
| --- | --- | --- |
| [early](early/) | Enclose the short-time optima and locate crossings | 2–3 |
| [series.py](series.py) and [refine/finite](refine/finite/) | Test the series and finite equations on specific examples | 4–5 |
| [small/early_lg.py](small/early_lg.py) | Check the first branch of the proposed bound | 6 |
| [peaks](peaks/) | Bound scalar terms in the small-state estimates | 8, 17–18 |
| [ring.py](ring.py) | Bound the directed-cycle signal using a truncated Poisson sum and a tail estimate | 16 |
| [sector.py](sector.py) and [small](small/) | Check rational approximations and seven-state inequalities | 19–20 |
| [refine/late](refine/late/) | Test the fixed-state late coefficient calculation | 21 |
| [refine/eight](refine/eight/) | Bound admissible angles and test directed-cycle reductions | 22–26 |
| [refine/lower](refine/lower/) and [refine/scalar](refine/scalar/) | Enclose the limiting constant and verify the occupation inequality | 28, 35 |

The [clipping check](refine/clip/check.py) is an additional near-reversibility test. Sections 23–24 give the stronger small-angle result used in the paper. The JSON files supply rational approximations and certificate data. The driver passes the complete lists to the corresponding verifiers.

Some script comments retain the names of working notes. The corresponding derivations are now in Section 4 (`series.md`), Section 6 (`proof.md`), Section 18 (`tiny.md`), Sections 19 and 22 (`sector.md`), Section 24 (`gap2.md`) and Section 25 (`cycle.md`). No external notes are needed to run the checks.

## Interpretation

An interval certificate bounds the whole interval specified in its derivation. A test of a symbolic construction checks only the example supplied. In particular, the finite runs do not decide the eight-state question for arbitrary weight-monotone networks. The limiting arguments and the reductions to the finite inequalities are mathematical arguments in the companion volume.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

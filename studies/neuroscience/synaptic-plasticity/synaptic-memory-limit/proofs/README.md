# Checking the synaptic memory calculations

[Short report](../paper.pdf) · [Proofs](../supplement.pdf) · [Recorded run](replay.log)

A proof can depend on a finite calculation, such as checking an inequality throughout an interval. This folder keeps those calculations beside the arguments they support. The [driver](replay.py) starts each check in a separate process and stops at the first error.

## Run the checks

Start in `synaptic-memory-limit/proofs/` with Python 3, NumPy and SymPy. The [study guide](../README.md) includes environment setup. Keep assertions enabled.

```sh
python3 replay.py
python3 replay.py --full
```

The first command omits the five-stage tensor calculation and the symbolic generator demonstration. The second runs all 27 checks. If a check fails, compare its name and output with [replay.log](replay.log). The checks cover finite steps in the proofs. The mathematical arguments still need independent review.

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

[↑ Bio Works · Study index](../../../../../README.md#study-index)

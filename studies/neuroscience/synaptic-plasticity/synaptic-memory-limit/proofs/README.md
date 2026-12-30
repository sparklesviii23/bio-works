# Verification guide

The [companion volume](../supplement.pdf) contains the proofs (Sections 1–43). The [driver](replay.py) runs each finite check in a separate Python process and stops at the first error. From the directory containing the two papers, run:

~~~sh
python3 proofs/replay.py --all
~~~

Use Python 3 with assertions enabled and NumPy, SciPy, SymPy, and `mpmath` installed.
- `python3 proofs/replay.py` runs the 25 core pure-Python checks.
- `python3 proofs/replay.py --full` runs all 27 original checks (transcript in [replay.log](replay.log)).
- `python3 proofs/replay.py --extensions` runs the 9 Python extension certificates covering Sections 38–43 (transcript in [`../logs/extensions_replay.log`](../logs/extensions_replay.log)).
- `python3 proofs/replay.py --all` runs all 36 Python checks.

## Reading the checks

| Files | Role | Companion sections |
| --- | --- | --- |
| [early](early/) | Enclose the Eq. (47) short-time optima and locate crossings | 2–3 |
| [series.py](series.py) and [refine/finite](refine/finite/) | Test the series and finite equations on specific examples | 4–5 |
| [small/early_lg.py](small/early_lg.py) | Check the first branch of the proposed bound | 6 |
| [peaks](peaks/) | Bound scalar terms in the small-state estimates | 8, 17–18 |
| [ring.py](ring.py) | Bound the directed-cycle signal using a truncated Poisson sum and a tail estimate | 16 |
| [sector.py](sector.py) and [small](small/) | Check rational approximations and seven-state inequalities | 19–20 |
| [refine/late](refine/late/) | Test the fixed-state late coefficient calculation | 21 |
| [refine/eight](refine/eight/) | Bound admissible angles and test directed-cycle reductions | 22–26 |
| [refine/lower](refine/lower/) and [refine/scalar](refine/scalar/) | Enclose the limiting constant $C_*$ and verify the occupation inequality | 28, 35 |
| [extensions](extensions/) | Exact rational, 25–30-digit `mpmath.iv`, and strict IEEE-754 C certificates for Eq. (46), continuous/$L^2$ weights, mutual info, multi-timescale, sharp $C_{\mathrm{thermo}}$, all multi-exit 3-visible + 5-hidden $M=8$ limits, general $M=8$ endpoint closures, and structural obstructions | 38–43 |

See [`extensions/README.md`](extensions/README.md) for compilation and replay instructions for the two standalone strict IEEE-754 C certificates (`cert_3vis_m8.c` and `cert_3vis_m8_partC.c`).

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

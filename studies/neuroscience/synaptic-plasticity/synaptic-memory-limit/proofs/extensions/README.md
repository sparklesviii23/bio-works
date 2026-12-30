# Extension Certificates and Verification Scripts (Sections 38–43)

This directory contains the self-contained Python and C verification programs supporting Sections 38–43 of the [companion volume](../../supplement.pdf) and Sections 6–8 of the [technical report](../../paper.pdf).

## Quick Replay (All 9 Python Certificates)

From the `synaptic-memory-limit` directory, with Python 3, NumPy, SciPy, SymPy, and `mpmath` installed and assertions enabled:

```sh
python3 proofs/replay.py --extensions
```

To run both the original 27 checks and all 9 Python extension checks:

```sh
python3 proofs/replay.py --all
```

A freshly recorded transcript of all 9 Python extension checks is stored in [`logs/extensions_replay.log`](../../logs/extensions_replay.log).

## Multi-Billion-Box Strict IEEE-754 C Certificates (Section 41)

The two 6D branch-and-bound interval-AD certificates for Theorem II (all 6-edge multi-exit 3-visible + 5-hidden eight-state weight-monotone synapses) are written in portable C11/POSIX threads and must be compiled **without** `-ffast-math` (strict IEEE-754 rounding with explicit outward error margins `EPS_A = 4e-15`, `EPS_T = 1e-13`):

```sh
# Case 2b (md == C, 556,014,254 boxes, ~2.6 min on 12 cores, certified UB = 0.999999999987930 < 1)
clang -O3 -fno-fast-math -pthread proofs/extensions/cert_3vis_m8.c -lm -o /tmp/cert_3vis_m8
/tmp/cert_3vis_m8

# Case 3b (md != C, u_* in [0.040, 0.250], 5,232,999,180 boxes, ~22 min on 12 cores, certified UB = 0.999999999968763 < 1)
clang -O3 -fno-fast-math -pthread proofs/extensions/cert_3vis_m8_partC.c -lm -o /tmp/cert_3vis_m8_partC
/tmp/cert_3vis_m8_partC
```

## Certificate Inventory

| File | Companion Section | Scope & Arithmetic |
| --- | --- | --- |
| `cert_eq46_early.py` | 38 | Exact `fractions.Fraction`/integer Bernstein certificate for the Eq. (46) early crossings ($t_{\ge 4}^{(46)} \in (0.6320141215, 0.6320141217)$, 80 leaves). |
| `cert_eq46_late_and_L2.py` | 38 | 30-digit `mpmath.iv` certificate for Eq. (46) invariance of $C_*$ (302 boxes + local Hessian) and enclosures of $C_*$, $C_*^{L^2}$, and $C_{\mathrm{thermo}}$. |
| `audit_all_theorems.py` | 38–40 | Adversarial numerical stress tests across bounded/continuous/$L^2$ weights, mutual information, multi-timescale geometric serial chains, and thermodynamic/kinetic bounds. |
| `verify_target1_thermo.py` | 40 | Verification of the $\Sigma_{\mathrm{tot}}^{1/4}$ Littlewood–Paley bandpass, renewal-Plancherel, and martingale phase-variance TUR lemmas. |
| `cert_sharp_C_thermo.py` | 40 | 25-digit `mpmath.iv` certificate for the sharp universal constant $C_{\mathrm{thermo}} = 0.34022091655493979884\ldots$ and the $v$-free Heterogeneous Escape Scalar Lemma across all $q > 0, b \in (0, 1]$. |
| `verify_target2_m8.py` | 41, 43 | 20-digit `mpmath.iv` certificate for Case 2a (minority-half hidden vertex, 71,258 boxes, UB $0.992315 < 1$), reversible Case 1, and operator-SDP obstruction check. |
| `verify_m8_analytical_lemmas.py` | 41 | Exact SymPy identities and 25-digit `mpmath.iv` outer cuts for the 6-edge multi-exit 3-visible + 5-hidden family. |
| `cert_3vis_m8.c` | 41 | Strict IEEE-754 outward-rounded C 6D interval-AD certificate for Case 2b (`md == C`, 556,014,254 boxes, UB $0.999999999987930 < 1$). |
| `cert_3vis_m8_partC1.py` | 41 | 25-digit `mpmath.iv` certificate for Case 3a (`md != C`, $u_* \le 0.040$, 1,211 boxes, UB $0.9999997583 < 1$). |
| `cert_3vis_m8_partC.c` | 41 | Strict IEEE-754 outward-rounded C 6D interval-AD certificate for Case 3b (`md != C`, $u_* \in [0.040, 0.250]$, 5,232,999,180 boxes, UB $0.999999999968763 < 1$). |
| `verify_general_m8_theorems.py` | 42–43 | Exact `fractions.Fraction` verification of Theorems III–IV (225 rational CTMCs / 2,250 vertex pairs, exact endpoint closures $u \le 3/7$ and $u \le 3/14$) and 30-digit `mpmath` certification of the Theorem V structural obstructions. |

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

# Memory limits of complex synapses at early and late times

**Pomirleanu Vlad-Andrei** · December 2026 · draft

Paper: [`paper.pdf`](paper.pdf), source [`paper.tex`](paper.tex). The proofs are written out in full. They have not been refereed or formalised.

## Question

Lahiri and Ganguli (NeurIPS 2013) bounded the memory curve of every synapse model with `M` internal states. They left open whether the bound is tight at times below `O(M/r)`. Their derivation also does not cover every model at late times.

## Answer

For `M ≥ 3` it is too high at early times. For every `M ≥ 8` it is false at late times. That remains so for `M ≥ 9` if potentiation may never lower the weight and depression may never raise it. Below, `S` is the signal-to-noise ratio divided by `√N`, and `t` counts plasticity events.

| Range | Result |
|---|---|
| `t ≤ 0.63206…` | The exact limit is `exp(-t)` for every `M ≥ 2` (Theorem 3 by hand up to `ln(27/16)`, Theorem 4 with a computed grid). |
| `0.63206… ≤ t ≤ 0.69` | The exact limit is an explicit formula, larger than `exp(-t)`, for every `M ≥ 4` (Theorem 4). |
| every `t` | `S ≤ (exp(-2t) I₀(2t))^(1/2)`, about `(4πt)^(-1/4)`, for every `M` (Theorem 2). |
| every `t` | `S ≤ √(2 ln M / t)` (Theorem 5). |
| `8 ≤ t ≤ M^(2-ε)`, large `M` | An explicit synapse matches the smaller limit up to a constant factor (Theorem 7, Corollary 8). |
| curves that never increase | `S ≤ 1/√t` for every `M`; a serial chain reaches this order (Theorem 9). |
| every `t ≥ 1`, signal averaged over `[0,t]` | At most `min(1/√t, 2(M-1)/t)` for every model, which is the right order (Theorem 10). |
| late `t`, `M ≥ 8` | The 2013 envelope `(M-1)/(et)` is exceeded. A ring-shaped synapse reaches at least about `0.045 M^(3/2)/t` for large `M` (Theorem 13). |

## Open

- How fast `t × limit` grows with `M` at late times. It is at least of order `M^(3/2)` and finite.
- The factor `√(ln M)` near `t = M²` for the height of a peak. It is settled for averages and for curves that never increase.
- Whether the 2013 envelope holds for `3 ≤ M ≤ 7`.
- Exact limits for `M ≥ 4` after `t = 0.69`, and for `M = 3` after `0.63206…`.

## Replaying the numerical checks

```bash
cd code && PYTHON=python3 sh run_all.sh
```

This needs numpy, scipy, mpmath and matplotlib. The computations are floating-point checks and are not used in the proofs, apart from the elementary values in Corollary 6(i), Theorem 13(i) and Remark 14, and the grid in Theorem 4.

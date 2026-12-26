# Is the height exponent of frozen random RNA equal to 2/3?

**Pomirleanu Vlad-Andrei** · December 2026 · draft, not refereed

Paper: [`paper.pdf`](paper.pdf), source [`paper.tex`](paper.tex).

## Question

At low temperature random RNA freezes into a fold whose height grows as `L^ζ`. Simulations gave `ζ ≈ 0.67`, close to 2/3, with no explanation. Field theory gives about 0.63.

## Findings

- Exact ground states, mostly of chains with 4,000 and 8,000 sites, for five kinds of disorder.
- Three models with independent pair energies drift towards about 0.64. With one power-law correction the fits give 0.60 to 0.64 and reject 2/3.
- With two slow corrections the range is 0.50 to 0.69. **So 2/3 is disfavoured but not excluded.**
- Four-letter sequences with equal pair energies behave differently: their pair counts keep a local exponent of 0.67 to 0.68 at all sizes.
- Theorem: for independent energies with unbounded support and an exponential moment (such as Gaussian or exponential), the two ends of a chain pair with probability bounded below, for a positive fraction of all lengths.

The value of `ζ` is not derived.

## Replaying

```bash
clang -O3 -mcpu=native code/groundstate.c -o groundstate
python3 code/check_solver.py ./groundstate
python3 code/analyse.py
python3 code/analyse.py two
python3 code/joint.py
python3 code/figure.py
```

`data/samples.npz` holds per-chain averages for every block size. To make new samples: `./groundstate N samples mode seed smallest_block`, with mode 0 Gaussian, 1 exponential, 5 uniform, 6 sequence with spread energies, 2 sequence with equal energies. `code/pack.py` condenses the raw output, and `code/closing.py` computes the closing probabilities from it. The raw output is not included. Needs a C compiler, numpy, scipy and matplotlib.

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

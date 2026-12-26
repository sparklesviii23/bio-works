# How deeply does a random RNA chain fold?

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#check-the-solver)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei** · December 2026 · draft, not refereed

[Paper](paper.pdf) · [Figure](figure.pdf) · [Source](paper.tex) · [Stored measurements](data/samples.npz)

Draw the RNA chain as a horizontal line. Join each paired set of letters with an arc. The number of arcs above a position gives the height there. A fold with many pairs inside one another can be tall even when the chain lies flat on the page.

**What happens to the height when the chain gets longer?** If the proposed exponent of ⅔ is correct, making a long chain eight times as long should increase its typical height by a factor of four. The study computes lowest-energy folds, mostly for chains of 4,000 and 8,000 positions, under five different rules for assigning random energies.

Three models give estimates that drift towards 0.64. The estimate depends on how the calculation accounts for finite chain length. The measurements leave ⅔ possible. The exact exponent is still unknown.

## Check the solver

Start in `random-rna-freezing/` with Python 3 and the Clang C compiler installed. The [C program](code/groundstate.c) finds a lowest-energy fold. The [Python check](code/check_solver.py) compares its energy with slower methods on small examples.

```sh
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install numpy scipy matplotlib
clang -O3 code/groundstate.c -o groundstate -lm
python3 code/check_solver.py ./groundstate
```

The recorded test covers 224 cases and should report zero disagreements. It does not test the Gaussian lookup table.

## Analyse the saved measurements

The [analysis scripts](code/) use the stored summaries. The [logs](logs/) contain earlier output. Run these commands in the same environment. The last step rebuilds the figure.

```sh
python3 code/analyse.py
python3 code/analyse.py two
python3 code/joint.py
python3 code/figure.py
```

`data/samples.npz` holds per-chain averages for every block size. To make new samples: `./groundstate N samples mode seed smallest_block`, with mode 0 Gaussian, 1 exponential, 5 uniform, 6 sequence with spread energies, 2 sequence with equal energies. `code/pack.py` condenses the raw output, and `code/closing.py` computes the closing probabilities from it. The raw output is not included.

<details>
<summary><b>Numerical estimates and mathematical result</b></summary>

## Findings

- Exact ground states, mostly of chains with 4,000 and 8,000 sites, for five kinds of disorder.
- Three models with independent pair energies drift towards about 0.64. With one power-law correction the fits give 0.60 to 0.64 and reject 2/3.
- With two slow corrections the range is 0.50 to 0.69. **So 2/3 is disfavoured but not excluded.**
- Four-letter sequences with equal pair energies behave differently: their pair counts keep a local exponent of 0.67 to 0.68 at all sizes.
- Theorem: for independent energies with unbounded support and an exponential moment (such as Gaussian or exponential), the two ends of a chain pair with probability bounded below, for a positive fraction of all lengths.

The value of `ζ` is not derived.

</details>

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

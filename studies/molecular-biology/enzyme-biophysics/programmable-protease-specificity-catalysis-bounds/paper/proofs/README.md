# Proofs and verification

The [revised manuscript](../programmable_protease_specificity_catalysis_bounds.pdf) develops four questions. Its mathematical source is assembled by [analysis.tex](../analysis.tex). The main TeX file is generated from [build_reports.py](../../src/build_reports.py). Edit that template for changes to the first five pages.

## One-command verification

From the study root, run the following command using Python 3.10 or later. No third-party packages are needed for verification.

```sh
python3 paper/proofs/check.py
```

All seven programs must finish successfully with assertions enabled. Rational and integer checks certify the numerical parts of the proofs. The analytic arguments in the paper explain why the certificates establish the claims. They are not a formalization in a proof assistant.

## Questions and certificates

| Manuscript pages | Result | Files |
|---|---|---|
| 6–8 | Logical converses, two-moment bounds, and the exact law of a random batch probability | `implications.tex`, `mix.tex`, `verify.py` |
| 9–13 | Sharp mean and variance intervals, stability square, gradient and change of support | `verify.py`, `witnesses.json`, `contact.py` |
| 14–16 | All 20 independence orders for a fixed marginal and maximal order for an unknown marginal | `independence.py`, `finite.json`, `marginal.py`, `marginal.json` |
| 17–18 | Exact feasible region at order eight, all marginal endpoints and sharp tail extrema | `fullset.py` |
| 19–24 | Weighted projection, fixed margins, deletion of edges and exact two-square constants | `verify.py`, `tables.py`, `squares.py` |

For continuous problems, the JSON values are rational centers of certified boxes of radius 10^-36. The proof on page 10 explains the contraction and polynomial remainder bounds. For finite problems the first 21 primal coordinates are count probabilities, followed by slacks. Dual coordinates follow the constraint row order in each script. Positive coefficients after the substitutions on page 24 prove the shared-square matrix inequality for every finite ratio, with separate endpoint tests.

The population constraints on pages 9–13 take the two rates exactly as specified. The sampling intervals used on pages 15–18 assume 1,000 independent batches from one count distribution. Their construction does not use a population median. All numerical proofs refer to the values stated in the paper. A new experiment with different summaries would require its own certificates.

## Rebuilding

From the study root, `python3 -m src.build_reports` in the existing project environment regenerates the manuscript and reports using saved results, checks the certificates and invokes Tectonic. For a PDF-only rebuild using the checked-in source and vector figures, run the following from the study root.

```sh
python3 paper/proofs/check.py
(cd paper && tectonic programmable_protease_specificity_catalysis_bounds.tex)
```

The optional commands below run from the study root. The first two recreate the matching JSON witnesses. The third uses mpmath to rediscover the continuous centers and writes a separate candidates.json. The fourth uses ReportLab to regenerate the vector figure. The plotted samples are illustrations and play no role in the certificates.

```sh
python3 paper/proofs/independence.py --generate
python3 paper/proofs/marginal.py --generate
uv run --python 3.12 --with mpmath python paper/proofs/discover.py
uv run --python 3.12 --with reportlab python -B paper/proofs/plot.py
```

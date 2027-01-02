<p align="center"><img src="dusk.gif" width="960" alt="A rabbit blinks beside a lantern as stars appear above a lake"></p>

[Primary prevention](../)　·　G12　·　[Paper](paper.pdf)　·　[Results](markers.csv)

# Which automatic risk flags improve the observed classification score?

**At a 5% utility threshold, 47 of 63 lists necessarily worsened the score. Fifteen allowed either sign and one gave a small positive difference.**

In MESA, 506 people lost and 215 gained a score-based statin recommendation. For each nonempty subset of six risk markers, an additional flag meant any recorded positive on the list. The analysis tests every possible overlap consistent with the positive margins alone. Only low ankle–brachial index by itself gave a positive score, based on two events. Treatment effects remain unknown.

[Source study](https://pubmed.ncbi.nlm.nih.gov/43025043/)　·　[LaTeX source](paper.tex)

## Reproduction

Run the [calculation](markers.py) and [second implementation](check.R) in this directory. Both use standard libraries.

```sh
python3 markers.py
Rscript check.R
```

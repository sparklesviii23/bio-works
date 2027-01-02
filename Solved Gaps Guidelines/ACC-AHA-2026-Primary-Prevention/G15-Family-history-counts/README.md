<p align="center"><img src="dusk.gif" width="960" alt="A rabbit blinks beside a lantern as stars appear above a lake"></p>

[Primary prevention](../)　·　G15　·　[Paper](paper.pdf)　·　[Results](family.json)

# How much ranking information remains after the second affected relative?

**Grouping two or more affected relatives together retained 99.81% of a small ranking gain within positive histories.**

The calculation ranks events against follow-up time in the Danish registry. The three positive rows give a ranking probability of 0.53124, compared with 0.53118 after merging the final two. The paper documents a discrepancy in the overall time totals. Incremental performance beyond clinical predictors remains unresolved.

[Source study](https://pubmed.ncbi.nlm.nih.gov/26011129/)　·　[LaTeX source](paper.tex)

## Reproduction

Run the [calculation](family.py) and [second implementation](check.R) in this directory. Both use standard libraries.

```sh
python3 family.py
Rscript check.R
```

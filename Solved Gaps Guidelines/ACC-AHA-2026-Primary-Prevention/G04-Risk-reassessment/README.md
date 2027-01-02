<p align="center"><img src="dusk.gif" width="960" alt="A rabbit blinks beside a lantern as stars appear above a lake"></p>

[Primary prevention](../)　·　G04　·　[Paper](paper.pdf)　·　[Results](crossing.json)

# How many adults enter high risk before their first scheduled return?

**The reconstructed model gives 12.66% under three-year returns and 18.16% under risk-specific returns.**

The first return is after six, three or two years in the risk-specific schedule. The lowest-risk group waits longer and is the largest group. This comparison uses different observation windows. It does not rank policies by clinical events or time spent at high risk. The R check independently solves the three central scenarios.

[Source study](https://pubmed.ncbi.nlm.nih.gov/39081880/)　·　[LaTeX source](paper.tex)

## Reproduction

Run the [calculation](crossing.py) and [second implementation](check.R) in this directory. Both use standard libraries.

```sh
python3 crossing.py
Rscript check.R
```

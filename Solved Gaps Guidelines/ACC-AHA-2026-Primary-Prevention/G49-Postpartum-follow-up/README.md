<p align="center"><img src="dusk.gif" width="960" alt="A rabbit blinks beside a lantern as stars appear above a lake"></p>

[Primary prevention](../)　·　G49　·　[Paper](paper.pdf)　·　[Results](handoff.json)

# Which difference survives every completion of missing outcomes?

**Attendance remains higher in every completion. The blood pressure comparison can reverse.**

The [postpartum trial, Table 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC13451979/) assigned 70 participants to each group. Each missing binary outcome was allowed either value.

Outcome | Intervention | Usual care | Difference in points
---|---:|---:|---:
Primary care attendance | 49/69 | 27/69 | +30.00 to +32.86
Blood pressure below 130/80 at 12 months | 26/47 | 19/61 | −2.86 to +42.86

**Three additional controlled readings** among the 23 missing in the intervention group would guarantee a positive sample difference even if every missing control participant met the target. Two would permit a tie.

This is a statement about the original twelve-month measurements. It assigns no probabilities to missing outcomes and does not replace the trial’s longitudinal analysis.

## Reproduction

The calculation uses the Python standard library. The check uses base R.

```sh
python3 handoff.py
Rscript check.R
```

[Python calculation](handoff.py) · [R check](check.R) · [LaTeX source](paper.tex)

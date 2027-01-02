<p align="center"><img src="dusk.gif" width="960" alt="A rabbit blinks beside a lantern as stars appear above a lake"></p>

[Primary prevention](../)　·　G47　·　[Paper](paper.pdf)　·　[Results](components.json)

# Do the two component counts fix the direction of the combined difference?

**No. The same margins permit a difference from −0.60 to +2.92 percentage points.**

The [SAGA/SITE trial, Table 2](https://doi.org/10.1016/j.lanhl.2026.100884) recorded 11 myocardial infarctions and 14 nonfatal strokes among 521 people assigned to stop statins. The corresponding counts were 9 and 12 among 639 assigned to continue.

The number experiencing either outcome depends on how many experienced both. The two margins alone allow **14–25** distinct participants in the stopping arm and **12–21** in the continuation arm. Subtracting the two risks in opposite extreme configurations gives the range above.

The paper separately estimates uncertainty for each outcome. The overlap range describes the recorded sample. It cannot establish clinical safety or the effect of withdrawal for an individual.

## Reproduction

The calculation uses the Python standard library. The check uses base R.

```sh
python3 components.py
Rscript check.R
```

[Python calculation](components.py) · [R check](check.R) · [LaTeX source](paper.tex)

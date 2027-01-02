<p align="center"><img src="dusk.gif" width="960" alt="A rabbit blinks beside a lantern as stars appear above a lake"></p>

[Primary prevention](../)　·　G44　·　[Paper](paper.pdf)　·　[Results](mortality.json)

# How much does censoring competing deaths change ten-year risk?

**The estimate rose by 1.57 percentage points overall and 8.36 points at age 80 or older.**

Among 4,463 examined adults aged 65 or older without reported heart disease or stroke at entry, 524 died of heart or cerebrovascular disease within ten years. Counting competing deaths gave a weighted risk of **10.30%**. Treating those deaths as censoring gave **11.88%**. Differences use unrounded values.

Age at entry | Cumulative incidence | Other deaths censored | Difference in points
---|---:|---:|---:
65–69 | 4.60% | 4.90% | +0.30
70–74 | 5.26% | 5.88% | +0.63
75–79 | 11.64% | 14.35% | +2.71
80 and above | 23.85% | 32.21% | +8.36

The ordering persisted in 1999–2002 and 2003–2008 separately. In both periods the oldest group crossed an illustrative 30% boundary under censoring. This describes historical group estimates. Individual risk categories and treatment effects were outside the study.

[Public mortality linkage](https://www.cdc.gov/nchs/linked-data/mortality-files/index.html) · [Data dictionary](https://www.cdc.gov/nchs/data/datalinkage/public-use-linked-mortality-files-data-dictionary.pdf)

## Reproduction

Python requires pandas, NumPy and curl. The public CDC files download into an ignored local directory. R uses foreign and survival. Estimate arrays give cumulative incidence, the censored estimate, the paired difference and all-cause mortality, in percent or points. Periods are 1999–2002 and 2003–2008.

```sh
python3 mortality.py
Rscript check.R
```

[Python calculation](mortality.py) · [R check](check.R) · [LaTeX source](paper.tex)

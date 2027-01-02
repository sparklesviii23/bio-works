# Reproducing the analyses

[Study index](../) · [Survey manuscript](../paper/nhanes.pdf) · [Published summaries](../paper/main.pdf)

Run from this directory using Python 3. The first calculation uses the standard library. The second requires NumPy, pandas, curl and network access to CDC public-use files.

```sh
python3 compute.py
python3 survey.py
```

[results.json](results.json) contains calculations from published summaries. For G49 the four fields give the minimum and maximum differences, the count of nonpositive allocations and the total number of allocations. Allocations have no assigned probabilities.

[survey.json](survey.json) records source URLs, SHA-256 file digests and survey results. Files are cached under the system temporary directory. No individual records are distributed. Regression arrays list estimate, standard error and lower and upper pointwise 95% limits. B21 lists age adjustment first, then age and BMI. B24 and B79 share the same study. Counts give the two comparison groups, unresolved responses and response 4. Bounds are in percentage points. The case fraction is a proportion of unresolved case weight.

To compile the papers run `tectonic main.tex` and `tectonic nhanes.tex` inside [paper](../paper/). The tables are typeset by hand. Calculations and manuscript interpretations need independent review.

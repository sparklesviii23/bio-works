# Pulmonary hypertension and right ventricular failure

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#verification)　✦　[Credit and reuse](#credit-and-reuse)

**[Research paper · 187 pages](output/pdf/PH-Research.pdf)**　 /　 **[Methods · 17 pages](output/pdf/PH-Methods.pdf)**　 /　 [40 questions](results/topics.csv)　 /　 [481 claims](results/claims.csv)

**How much work does the right side of the heart do to move blood through the lungs?** Two pressure records can have the same average and very different pulses. The paper asks what can be learned from the average, what requires the full pressure trace and how well the models fit recorded measurements.

One pressure model matched 9 of 20 records from patients with heart failure within the study’s tolerance of 2 mmHg. The other 11 records show where the simple model needs closer examination. This is one of 40 questions. The others cover topics from gene activity to the interpretation of treatment studies.

## Follow one result

The [question list](results/topics.csv) gives each question a number. The [claim register](results/claims.csv) records the individual findings. The [evidence index](results/evidence.csv) links them to 640 tables. The [paper source](paper/) and [analysis programs](src/) use the same material.

Question 14 gives an example.

A score for seven genes had a positive mean difference in five discovery studies.
Three separate comparisons gave a smaller estimate with a wide confidence interval.
The validation data include one lung comparison and two pulmonary artery comparisons.
The combined estimate cannot establish a stable effect across tissues.

![The discovery interval is positive. The validation interval includes zero.](documentation/evidence.svg)

[Source estimates](results/tissue_meta.csv) · [Study groups and calculations](paper/sections/14.tex)

## Verification

Run the following commands from the `pulmonary-hypertension` directory with Python 3.12.

```sh
python3.12 -m venv .venv
.venv/bin/python -m pip install pypdf==7.4.0
.venv/bin/python run.py check
```

The [checks](src/verify.py) use local files after installation.
The expected totals are 40 questions, 481 claims and 640 linked tables.

For the [formal proofs](formal/PH.lean), use the [specified Lean version](formal/lean-toolchain).

```sh
(cd formal && lake build)
```

To rebuild both papers from the result tables, install the Python packages and the TeX distribution specified in the methods.

```sh
.venv/bin/python -m pip install -r requirements.lock
.venv/bin/python run.py report
```

The full analysis also requires the original research archive, external datasets, R and a C++17 compiler.
See the [methods](output/pdf/PH-Methods.pdf) for the calculation order and data sources.

## Evidence

| Class | Claims | Interpretation |
|:--|--:|:--|
| Proof | 154 | The result follows from the specified assumptions. |
| Counterexample | 62 | One valid case contradicts a general claim. |
| Reproduction | 56 | A calculation gives the specified result again. |
| Estimate | 163 | The result depends on the sample and the method. |
| Open question | 46 | The evidence does not determine the answer. |

The counts refer to claims. Several claims can use the same observations.
A proof about a model does not establish a treatment effect.

## Selected tests

| Question | Result | Limit |
|:--|:--|:--|
| Can a change of scale reconcile [77 affinity measurements](results/affinity_fit.csv)? | The smallest possible maximum error factor is between 4.47152820 and 4.47152821. | The bound applies to the specified scale model. |
| Do [blood and lung scores](results/gtex_primary.csv) agree across donors? | The rank correlation was 0.069 for 467 pairs. The bootstrap interval was −0.020 to 0.159. | This sample cannot establish agreement in pulmonary arterial hypertension. |
| Does the [RNA comparison](results/mirna_assignment.csv) depend on the input? | The exact test gave *p* = 0.366 for file segments and *p* = 0.000119 for supplied counts. | Both calculations used read totals. Each segment contained only the first 8 MiB. |
| Can rounding explain the [force discrepancy](results/artery_check.csv)? | The minimum error exceeds 0.05484 mN. The rounding allowance is 0.005 mN. | The discrepancy cannot identify a donor. |

<details>
<summary><b>Analysis order and assumptions</b></summary>

## Analysis sequence

1. **Define the test.** The [plans](notes/) specify comparisons and exclusions. The [input tables](input/) contain the model constants and question titles.
2. **Calculate the results.** The [analysis programs](src/) produce the [result tables](results/). The [RNA notes](notes/rna.md) identify prior methods and revisions.
3. **Check the bounds.** Separate calculations test the [affinity](src/affinity_check.py), [mixture](src/mixed_check.py) and [artery](src/artery_check.py) results.
4. **Build the papers.** The [section files](paper/sections/) use the [table map](paper/tables.tsv) and the [reference list](audit/references.csv).

### Conditions that must hold

The question numbers must cover 1 through 40. Each claim must have a unique identifier.
The receptor model conserves each specified total.
A counterexample must satisfy the assumptions of the claim under test.

The [replay records](audit/replay.csv) contain matching SHA-256 values for 685 pairs of CSV files.
This comparison includes intermediate results. The calculations used existing inputs and some stored summaries.
Matching files establish repeatability for those inputs. Independent biological validation requires separate observations.

</details>

## Complete RNA and formal proof updates

All 142 of 142 raw small-RNA files are processed in [mirna_whole_orientation.csv](results/mirna_whole_orientation.csv) and [mirna_whole_tests.csv](results/mirna_whole_tests.csv), with all 142/142 intermediate JSON records exposed in `derived/whole/` and `derived/first_check/` (summing identically to `2,111,389,468` reads, `68,509,749` prefix reads, `20,695` `miR-550a-3p`, and `0` `miR-550b-2-5p`).
The sequence `hsa-miR-550a-3p` matches 20,695 exact starts while `hsa-miR-550b-2-5p` matches zero (`p = 0.00012` per total reads; `p = 0.00008` per panel reads; `supplied_minus_whole` `p = 0.352`).
All 154 proof claims across the 38 proof-bearing topics are also formalized with zero `sorry` and zero custom axioms in [PH_AllProofs.lean](formal/PH_AllProofs.lean) (see [claim_theorem_map.csv](formal/claim_theorem_map.csv)).

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

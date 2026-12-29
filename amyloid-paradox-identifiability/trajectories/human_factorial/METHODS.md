# Reproducibility and interpretation

[Findings](README.md) · [Analysis code](compare_human.py) · [Figure code](figure.py) · [Tests](test_human.py)

## Run offline

From this directory with Python 3.12 and the packages in [requirements.txt](requirements.txt) installed, run the following command.

```sh
./run.sh
```

The script uses the adjacent virtual environment if available. Set `PYTHON` to choose another interpreter. In a clean checkout or unpacked copy the following commands install the numerical dependencies and reproduce the results.

```sh
python3.12 -m venv ../.venv
../.venv/bin/python -m pip install -r requirements.txt
./run.sh
```

The run regenerates all nine result tables and the figure, then runs 12 tests. It uses the original [matched-brain engine](../factorial/model.py) and [biophysical model](../biophysics/METHODS.md) in neighboring directories. The checked-in inputs are aggregate summaries. The run makes no network requests and contains no individual patient records.

## Search and eligibility

This is a targeted evidence search through December 28, 2026 in local time. It covers trial registries, journal articles and supplements, and public conference material. It is not a systematic review. I looked for independently varied amyloid treatment and tau treatment, then for experiments varying both in human-derived neurons, four-group patient studies with a synaptic outcome, and randomized amyloid treatment with separate baseline tau strata. Search terms included combinations of anti-amyloid and anti-tau drug names, tau depletion or MAPT knockout, human neurons, Aβ immunodepletion, synaptic density, GAP-43, neurogranin, amyloid PET, tau PET and CDR-SB. The selection and calculations were retrospective and informed by the reported results.

[registry.py](registry.py) contains the exact ClinicalTrials.gov intervention query. Running it with Python prints live matches. [registry.csv](registry.csv) preserves all eight hits, including tangential hits and master protocols. The screening field can miss synonyms or investigational interventions, and a registry lacking results does not exclude other publications. I checked the [ATP regimen](https://clinicaltrials.gov/study/NCT07167966), [DIAN-TU study](https://clinicaltrials.gov/study/NCT05269394) and [concurrent E2814 study](https://clinicaltrials.gov/study/NCT06602258) separately and searched for results by trial and drug names. The [published etalanetug study](https://pubmed.ncbi.nlm.nih.gov/41964075/) does not report the randomized four-treatment comparison.

## Sources and extraction

The [optional audit](extract.py) uses the source PDF versions identified by SHA-256 inside the script. It checks all 78 neuron group entries, 16 individual plotted symbols, the presence of the 13 patient means, SDs and group sizes in the article, and the lecanemab interval widths. Assigning plots to conditions and patient numbers to biomarker strata required visual reading. The program does not automatically infer labels or independently verify the donanemab transcription.

```sh
../.venv/bin/python -m pip install PyMuPDF==2.3
../.venv/bin/python extract.py --fetch
```

The audit requires curl and access to the five sources. It caches the PDFs outside this directory under `../private`. After caching, omit `--fetch` to rerun offline. The source documents are not distributed. The program stops if a source changes. The optional `--write` flag regenerates [neurons.csv](neurons.csv) and [symbols.csv](symbols.csv) in place. Exact PDF drawing order can depend on the PyMuPDF version. Numeric precision is retained for auditing. Figure measurements are approximate.

| Key | Published source | Interpretation of stored values |
|---|---|---|
| B4E | [Buchholz et al. 2025, p. 15](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=15) | Percentage of cells with spontaneous calcium activity. Error-bar centers and half-spans give means and SEMs. Each agrees with the four visible symbols to within 0.06 percentage points. |
| B5BC | [Buchholz et al., p. 17](https://pmc-oa-opendata.s3.amazonaws.com/PMC12089071.1/PMC12089071.1.pdf#page=17) | Independent reading of the vehicle panel B and exposure panel C. Control protein GFP in tau-deficient neurons is the comparator for restoration. The six forms share that control. |
| N3B | [Ng et al. 2024, p. 7](https://pmc-oa-opendata.s3.amazonaws.com/PMC11408257.1/PMC11408257.1.pdf#page=7) | Day 5 normalized firing, network bursting, amplitude and synchrony in the exon 4 series. Use whole minus Aβ-depleted extract. Symbol centers only. Obscured uncertainty is missing. |
| N5B | [Ng et al., p. 9](https://pmc-oa-opendata.s3.amazonaws.com/PMC11408257.1/PMC11408257.1.pdf#page=9) | Relative count of neurons positive for cleaved caspase-3. Use oligomer minus scrambled control. The controls read approximately 1.00. Values describe normalized counts, separate from absolute death rates. |
| N7C, N7D | [Ng et al., supplement p. 18](https://pmc-oa-opendata.s3.amazonaws.com/PMC11408257.1/41380_2024_2463_MOESM1_ESM.pdf#page=18) | Relative synaptic density. S7C compares whole extract after mock processing with Aβ-depleted extract, both relative to the same within-genotype reference. S7D compares isolated brain-derived Aβ with its genotype-specific normalized control of 1. Zero control SE in S7D reflects the normalization convention only. |
| Cohorts | [Roveta et al. 2026, Table 1 and §3.1](https://doi.org/10.1002/acn3.70558) | [patients.csv](patients.csv) stores means, SDs, sizes and binary biomarker status. In Geneva the classification prioritized available PET and otherwise used CSF. ADNI used amyloid PET and CSF p-tau181. |
| Randomized amyloid subgroups | [Charil et al. 2024, slide 14](https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/ADPD-2024/Charil_ADPD2024_Presentation---3Mar2024_-final-secured.pdf?hash=f292ee1e-e4df-4038-94f4-8a0792453f0f#page=15) and [Sims et al. 2023, Table 2 and high-only analysis](https://jamanetwork.com/journals/jama/fullarticle/2807533) | [trials.csv](trials.csv) stores positive CDR-SB benefit. Lecanemab point estimates are printed. Approximate 95% half-widths of 0.486 and 0.689 come from plotted intervals. Donanemab contrasts and confidence limits are printed. |

WT means ordinary tau expression. KO denotes the study’s knockout or strongly depleted lines. Het indicates loss of one allele. The two Ng donor panels differ by donor and targeted region, which prevents attributing their differences to either factor alone. The paper describes a residual noncanonical tau product in the exon 4 series. The two exon 1 lines share a reference. Cell counts within a repeat, endpoints, and multiple comparisons with a shared control are dependent. I did not pool them or assign combined statistical significance.

## Contrasts and uncertainty

In culture let X be the loss with tau present and Y the loss with tau depleted. Loss is control minus exposed for activity and density, and exposed minus control for excess firing and the cell-death marker. For N7 the normalized differences are multiplied by 100. In [effects.csv](results/effects.csv) the amyloid column labels the exposed material, which differs by experiment. [cell_contrasts.csv](results/cell_contrasts.csv) gives X, Y, X − Y and approximate intervals. The descriptive Y/X field is left blank when uncertainty is unknown or X is no larger than 1.96 times its working standard error. Negative estimates are preserved.

For a proposed retained fraction r, the discrepancy is Y − rX. Under independent means its variance is the sum of the two Y variances plus r² times the sum of the two X variances. It includes error in the original response used to scale the prediction. The sum of the four absolute, weighted SEMs is an upper bound on the discrepancy’s SE over arbitrary compatible correlations. Neither estimates assay-to-assay variation or model error. Standardized discrepancies in [predictions.csv](results/predictions.csv) are diagnostics. They are unsuitable as posterior probabilities or confirmatory tests.

- [Sensitivity](results/sensitivity.csv) varies within-genotype correlation from −0.5 to +0.5, keeping genotypes independent. It inverts the discrepancy test over r from 0 to 1 in increments of 0.0001. At zero correlation the compatible ranges run from 0 to 0.397 with 1.96, to 0.669 with a two-sided 95% t multiplier on three degrees of freedom, and to 1.000 on two. The degrees of freedom are stress tests, since grouping is unknown.
- [Symbols](results/symbols_check.csv) enumerates four possible omissions per condition. Separately, assuming four common batches, it fixes the first order and enumerates 24³ possible alignments of the other groups. The resulting SE range is 0.11 to 6.57 points. These are possibilities without probability weights. None provides actual batch identifiers.
- [Scales](results/scales.csv) repeats the main contrast for losses in percentage points, loss divided by that group’s control, and the drop in log odds of activity.
- For [patient groups](results/observed_groups.csv), each signed contrast of means has working variance equal to the sum of SD²/n across included groups. The approximate 95% interval uses Welch–Satterthwaite degrees of freedom, the squared summed variance divided by the sum of squared variance contributions divided individually by n − 1. These unadjusted estimates use disjoint groups. They differ from the study’s rank tests and continuous regression models.
- For [trial subgroups](results/clinical.csv), the SE of each benefit is the 95% interval width divided by 3.92. The difference uses the sum of variances minus twice the assumed covariance. The reference correlation is zero for disjoint strata, with checks at ±0.3. Shared model adjustments may create correlation. I used the high-only donanemab group to avoid overlap with low/medium tau. No trial estimates were combined across drugs.

## What was carried across from the model

[simulator.csv](results/simulator.csv) uses the original brain, week 12 and the neurogranin proxy. Each setting simulates neither treatment, amyloid alone, tau alone and both. In benefit units the ratio is (both − tau alone) / (amyloid alone − neither). In active-neuron units the corresponding contrast compares unexposed versus exposed within each tau state.

For the main comparison, the model holds tau activity equal in the two tau-treated arms and matches the timing of the single-treatment pathways. A clamp fixes a trajectory at a shared residual level. A genetic knockout is an experimental analogue of no further tau change in response to Aβ, with important developmental differences. In this linear setting, the ratio is exactly 1 − w, where w specifies the share routed through tau. That relationship is imposed. The question is whether independent data resemble either endpoint. Other runs restore fractional inhibition, change efficacy, cap the response or allow shared downstream interference. Only a dimensionless ratio transfers to cultures. No patient biomarker group is substituted for an intervention.

For the primary endpoint the same measured group means admit two simple models. Write A for exposure and T for presence of tau. The fitted loss is A × (1.04 + 14.92 × T) points, with separate control means by T. One interpretation assigns the product A × T to an induced toxic tau event. Another assigns a susceptibility of 1.04 + 14.92 × T to each neuron population before exposure. Both give exactly the same four predictions up to rounding. To identify a newly induced mediator, data must distinguish those histories.

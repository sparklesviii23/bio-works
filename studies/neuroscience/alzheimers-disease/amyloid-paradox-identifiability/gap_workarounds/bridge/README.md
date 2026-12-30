# Gap 3 · Could slower treatment preserve clinical benefit?

[OBSERVED HUMAN TRIAL] The two main groups finished with similar changes on brain scans and blood tests. The safety trial did **not** measure whether people remembered more or managed daily tasks better.

[INFERRED PHYSICAL BOUND] **Takeaway — Similar clinical benefit is plausible. The measurements alone cannot guarantee any percentage of it.**

[IN-SILICO SIMULATION] Four calculations give 97.5%–102.1% retention at their reference settings. Each assumes the clinical effect follows the chosen signal in the same way across regimens. The outer edges of their separate central 95% sensitivity ranges are **88.5% and 118.7%**. That is neither a clinical confidence interval nor a probability of success. All four ranges span 100%.

[INFERRED PHYSICAL BOUND] A counterexample using those very same scans gives **42.3%–224.3%** in the cascade model alone if each group can improve early or late between scans. Unmeasured direct effects could make even this interval fail. An actual clinical comparison is still essential.

## What was measured

[OBSERVED HUMAN TRIAL] [Wang et al., initial report, Fig 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC11963282/) scheduled amyloid PET at screening and weeks 24, 52 and 76. **No week 12 PET**. The [76-week report, Table 2 and Fig 1C–E](https://pmc.ncbi.nlm.nih.gov/articles/PMC12413699/) gives adjusted changes from baseline. Read each cell as PET Centiloids / plasma p-tau217 change in log₁₀(pg/mL). Week 12 values come from tracing the original vector lines. The [posted outcome list](https://clinicaltrials.gov/study/NCT05738486?tab=results) and the article's limitations confirm the missing clinical comparison.

| [OBSERVED HUMAN TRIAL] | Week 12 | Week 24 | Week 52 | Week 76 |
|---|---:|---:|---:|---:|
| Standard | — / −0.101 | −59.1 / −0.20 | −71.1 / −0.23 | −72.1 / −0.22 |
| Modified titration | — / −0.094 | −57.0 / −0.21 | −70.6 / −0.25 | −70.9 / −0.24 |
| Skipping | — / −0.079 | −59.1 / −0.19 | −68.7 / −0.23 | −69.0 / −0.20 |
| Cmax | — / −0.059 | −51.0 / −0.17 | −66.4 / −0.22 | −68.1 / −0.21 |

[OBSERVED HUMAN TRIAL] [Curves and standard errors](results/curves.csv) include blood at weeks 4, 8, 36 and 64 as well. The [initial supplement, Tables S11–S13 and Fig S5B, p 25](https://pmc-oa-opendata.s3.amazonaws.com/PMC11963282.1/ALZ-21-e70062-s002.pdf) gives different week 24 p-tau217 estimates of about −0.136 and −0.145 in the first two arms. The reason is unresolved. The primary calculation uses the later report throughout. Baselines in [arms.csv](data/arms.csv) come from initial Table 1, early eligibility counts from S12–13, final counts from Fig 1D and safety totals from final Table 2. Denominators vary. Meeting a scan criterion at a visit does not establish a participant's last treatment date.

[INFERRED PHYSICAL BOUND] Assuming independent arm estimates, the week 76 modified minus standard contrast is +1.2 CL (approximate 95% interval −2.72 to +5.12) and −0.020 log units for p-tau217 (−0.048 to +0.008). [Alternative correlations](results/contrasts.csv) vary the covariance of the adjusted means. These are differences between changes. Neither was a test of clinical noninferiority.

## Clinical anchor and the ecological trap

[OBSERVED HUMAN TRIAL] [Sims et al., 2023](https://pubmed.ncbi.nlm.nih.gov/37459141/) reported 76-week **combined** benefit of 0.70 CDR-SB points (95% CI 0.45–0.95) and 2.92 iADRS points (1.51–4.33) in ALZ 2. The corresponding low/medium tau estimates were 0.67 and 3.25. [FDA BLA 761248 statistical review](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000StatR.pdf#page=34) reports about 0.7, 2.9 and [86.4 CL](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000StatR.pdf#page=66) overall. The pharmacology overview p 10 lists 0.67 overall. We retain the published randomized estimate. ALZ 6 did not require confirmed tau pathology. Its within-arm changes cannot be divided directly by ALZ 2 placebo-adjusted changes.

[OBSERVED HUMAN TRIAL] [Lu et al., PMID 41082199, Table and Figs 2–3](https://pmc.ncbi.nlm.nih.gov/articles/PMC12687091/) grouped 1,582 ALZ 2 participants, including 766 assigned active treatment, by their *lowest* post-treatment amyloid level. The two lowest groups were 158/158 and 158/158 treated. The highest was 1/158. [Digitized medians and changes](results/deciles.csv) represent ten groups, not individual records.

[INFERRED PHYSICAL BOUND] Regressing the group outcomes on median residual CL recovers published R² to rounding (CDR-SB 0.866, iADRS 0.734, p-tau217 0.856). Treatment share alone also has R² 0.908 against CL. [Unweighted slopes](results/ecological.csv) are +0.00835 CDR-SB and −0.0373 iADRS points/CL. Adding treatment share and dropping one group at a time gives −0.00239 to +0.00626 and −0.0456 to +0.0134 respectively. This deliberately fragile adjustment illustrates confounding and collinearity. Neither regression can identify mediation. Individual minima differ from final visits and conditioning on post-treatment response loses randomization.

## Four projections

[IN-SILICO SIMULATION] Retention is the modified benefit divided by standard benefit at week 76, the actual endpoint used for the roughly 18-month question. Positive loss means less benefit. Each law is normalized by its own standard output. Point estimates then borrow the ALZ 2 combined effect. Parentheses are the 2.5th and 97.5th percentiles over simulations. [All four arms and secondary iADRS](results/retention.csv) are available.

| [IN-SILICO SIMULATION] | Retention | CDR-SB points preserved | Signed loss |
|---|---:|---:|---:|
| FDA-style concentration gate | 1.009 (0.968, 1.051) | 0.706 (0.454, 0.960) | −0.006 (−0.038, +0.023) |
| AM1 cascade | 0.975 (0.885, 1.074) | 0.683 (0.439, 0.940) | +0.017 (−0.053, +0.085) |
| AM9 soluble proxy | 1.021 (0.933, 1.187) | 0.714 (0.459, 0.991) | −0.014 (−0.135, +0.048) |
| Healthy, silenced, pruned | 1.016 (0.942, 1.116) | 0.711 (0.457, 0.973) | −0.011 (−0.084, +0.041) |

[IN-SILICO SIMULATION] **If all four mechanisms contribute**, express the standard benefit as a sum of nonnegative contributions. The modified/standard ratio is then a weighted average of component ratios with weights proportional to those standard contributions. Taking the smallest and largest ratio within every draw and then the 2.5th and 97.5th percentiles respectively gives a [simultaneous sensitivity envelope](results/mixtures.csv) of 88.33%–118.75%, or −0.135 to +0.086 points lost. This allows unknown shares without requiring a distribution for them. It excludes antagonism, interactions, and mechanisms outside the four laws.

[IN-SILICO SIMULATION] [FDA clinical pharmacology review pp 68–80, Tables 14–15](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000ClinPharmR.pdf#page=69) describes a sponsor threshold model. One regimen prevented identification of a continuous concentration–cognition response. Objective-function changes for treatment versus PET were −126 versus −108 for CDR-SB and −115 versus −74.7 for iADRS. The report's combined modeled reductions in progression rate were 31.7% and 29.3%. These differ from reference covariate effects and from effects on endpoint scores. [Input estimates, scales and uncertainty](data/anchors.csv) retain those distinctions.

[IN-SILICO SIMULATION] [Gueorguieva et al., Table 2 and §3.3](https://pmc.ncbi.nlm.nih.gov/articles/PMC13845715/) gives modeled geometric exposure ratios of 0.966 (95% CI 0.940–0.982) through week 12 and 1.002 (0.976–1.027) at steady state. The cognition model uses ALZ 2. [Uenaka et al., Figs 2 and 5](https://pmc.ncbi.nlm.nih.gov/articles/PMC13830904/) gives post hoc early medians 55,000/60,200 and predicts similar clinical curves in virtual participants. These reports share data and cannot validate the predictions independently.

[OBSERVED HUMAN TRIAL] Initial S11 reports early means of 49,300/58,700 µg·h/mL. [INFERRED PHYSICAL BOUND] The 0.840 ratio differs materially from the later model. Changing from arithmetic to geometric averaging alone cannot raise both positive means. [Stress tests](results/stress.csv) substitute S11 explicitly.

## Computation and falsification

[IN-SILICO SIMULATION] **FDA-style law.** We reconstruct a reference case using normalized relative timing from initial Fig 1 and linear two-compartment kinetics from [Table S1 and Fig S9](https://pmc-oa-opendata.s3.amazonaws.com/PMC13845715.1/ALZ-22-e72066-s002.docx). Initial profiles match geometric exposure through week 12, later inputs target mean steady concentration. The two arms lacking reported exposure use standard calibration factors. Weekly time above threshold, integrated at 1/16-week steps, gives active duration D. With baseline logit L, log rate k, rate reduction e, effect is proportional to expit(L + 76 exp(k)) − expit(L + (76 − eD) exp(k)). Table 14 thresholds 200 and 3540 are interpreted as ng/mL based on the assay limit and PK scale. The table omits units. The separate plaque threshold of 15.2 µg/mL is used only in a stress test.

[IN-SILICO SIMULATION] Scan eligibility fractions at weeks 24 and 52 approximate cumulative stopping, with four weeks of lag. Average effects over stopping patterns before normalization. Sensitivity checks alter lag, thresholds, missing scans and antibody titer. [Predicted troughs](results/pk.csv) near 17 µg/mL exceed the reported modeled 10.2–10.6. Time-varying antibodies, individual interruptions and heterogeneity are omitted. Treat the near-equality as saturation under this reconstruction. With no early stops the ratio is exactly 1 by construction. The FDA law uses PK and PET eligibility, with no invented direct plasma coefficient.

[IN-SILICO SIMULATION] **AM1.** With time in years and horizon T, integrate positive CL removal X(t) against (exp(g(T−t))−1)/g. This is the linear cascade response to a reduced upstream input. Growth g is 0.14/year centrally, varied over 0.02, 0.14 and 0.5. Early clearance matters more. No plasma term is required.

[IN-SILICO SIMULATION] **AM9.** We use the question's name for a new direct soluble proxy. Earlier project AM9–AM12 refers to anatomical relays. No soluble halo was measured. Mix X/85 and (1−10^Δp-tau217)/0.5 with equal weights, clip to [0,1.1], then average the full-period and last four weeks' means equally. Vary plasma weight in quarters from zero to one, proxy exponent over 0.5, 1, 2 and terminal weight over 0, 0.5, 1. The proxy could be wrong even if both biomarkers are accurate.

[IN-SILICO SIMULATION] **Three states.** Reuse [the earlier B1 model](../prior_fit.py). Healthy H and silenced S start at 1−r and r. Pruned mass is 1−H−S. With λ = −log(0.94)/2 per year, j = fλ, relief u proportional to the mixed proxy, x = r(1−u), the H→S, S→H and S→pruned rates are j(1−u)+bx/(1−x), b and j/r. A common autonomous hazard cancels in retention. Exact two-state exponentials over half-week blocks yield final H gained versus zero relief. Vary r over 0.0005, 0.002, 0.01, 0.04, 0.08, f over 0.35, 0.65, 0.95, relief multiplier over 0.3, 0.6, 0.9 and recovery half-time over 0.25, 1, 24, 168 hours. Defaults are 0.01, 0.65, 0.6 and one hour.

[IN-SILICO SIMULATION] **Uncertainty.** Draw 8,192 trials with seed 57638486. Use equiprobable discrete choices, normal errors from reported SEs, within-arm serial correlation 0.55 and independence across markers and arms. Fractional time between PET visits is raised to a power with log equal to shared uniform ±0.45 plus arm-specific uniform ±0.22. Plasma interpolation is linear. Model coefficients and transported anchors have independent normal errors with SD equal to 95% width / 3.92. FDA-style exposure log SD is assumed 0.04. Eligibility draws use independent Beta(count+½, remainder+½), constrained to nondecreasing cumulative fractions. These distributions quantify selected sensitivities only. [Shams](results/stress.csv) include equal signals, alternative data locks, serial correlations 0 and 0.9, exposure log SD 0.31, missingness extremes, alternate PET gates and smaller time steps.

[INFERRED PHYSICAL BOUND] **Sharp conditional bounds.** Hold visit means fixed. Under no overshoot, the earliest and latest possible changes give the adjacent extrema throughout each open interval. Positive kernels and the monotone mixed signal preserve order. In the three-state chain, higher relief only lowers the healthy-to-silent rate, so ordered chains can be coupled without crossing. Divide modified lower by standard upper and vice versa. The extremes are approached by continuous curves with arbitrarily steep transitions. [Fixed-law bounds](results/reference_bounds.csv) are 0.899–1.167 for AM9 and 0.834–1.246 for three states. For FDA-style fixed PK, assigning all missing scans opposite eligibility statuses bounds that one uncertainty at 0.968–1.051. [Additional cascade limits](results/bounds.csv) impose hypothetical speed caps. At 3 CL/week the AM1 range shrinks to 0.776–1.222. The cap is an assumption.

[INFERRED PHYSICAL BOUND] **What remains.** Even fixing standard benefit at 0.70 and a common placebo, the CDR-SB scale alone permits ratios from 1−18/0.70 to 18/0.70. Without that anchor the ratio can diverge as standard benefit approaches zero. An arm-specific clinical effect can erase all predicted benefit without changing a single recorded biomarker. A blinded randomized comparison with repeated CDR-SB and iADRS through week 76, retained follow-up after stopping, and a prespecified absolute clinical margin would test preservation. A relative retention estimate would also need a defensible placebo contrast.

## Reproduction

[IN-SILICO SIMULATION] From this directory use `python -B run.py` and `python -B -m pytest -p no:cacheprovider test_bridge.py` with NumPy, pandas, SciPy and pytest. The main run uses frozen inputs. Optional `fetch.py` requires network access, curl, Pillow and PyMuPDF. It checks [source hashes](data/sources.csv), reads XML, traces vector paths and error bars and recovers colored point centers from calibrated article images. Dynamic database responses can change and then require version review. The hand-entered data are [arm counts](data/arms.csv) and [anchor estimates](data/anchors.csv).

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

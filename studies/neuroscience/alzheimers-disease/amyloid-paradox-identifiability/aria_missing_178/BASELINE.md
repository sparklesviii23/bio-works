# The denominator, the clock and the baseline factors

[INFERRED BOUND] **A difference between an expectation and a count does not identify a group of patients.** The expected count changes with the assumed distribution of challenge through time. The number 178 therefore cannot be allocated across mechanisms by subtraction.

## Who was observed

[OBSERVED HUMAN TRIAL] [Zimmer et al., JAMA Neurology, pp. 462–467](https://doi.org/10.1001/jamaneurol.2025.0065) pooled 984 people given donanemab in the controlled portions of TRAILBLAZER-ALZ and ALZ 2 and 1,047 in the open-label addendum. The addendum enrolled previously untreated participants at a lower amyloid threshold without requiring tau pathology. The original observation periods lasted 76 weeks. The paper describes an analysis tail of 57 days past the double-blind or open-label period. The long-term extension entered the separate four-week MRI analysis. [PubMed 40063015](https://pubmed.ncbi.nlm.nih.gov/40063015/)

[OBSERVED HUMAN TRIAL] [Supplement 2, eMethods, eTables 3, 10, 13 and eFigure 4](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf) gives 237 + 207 = 444 participants with MRI ARIA-E, including one questionable case. **259/444** had a first episode by infusion three, about month three. **259/2,031** is the corresponding fraction among all treated participants. The main article's broader MRI or adverse-event cluster endpoint is 240 + 207 = 447. The rechallenge narrative counts 443 initial cases. One total in eTable 10 reads 444/2,013, while the column heading, its ten detailed treated rows, eTable 13 and enrollment totals agree on 2,031. All calculations here use 2,031.

[OBSERVED HUMAN TRIAL] The historical schedule was every four weeks from week 0 through week 72. The first three planned amounts were half the later amount after an amendment. In ALZ 2, 43 of 853 treated participants began under the earlier schedule. PET at weeks 24 and 52 could change or stop exposure. The reported MRI schedule included weeks 4, 12, 24, 52 and 76, with week 4 added by amendment in ALZ 2. ALZ also had weeks 16 and 36. Unscheduled and follow-up imaging varied. The first positive scan supplies an observation time. No common exact biological onset is observed. [Supplement 2, eMethods](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf#page=3)

## Reproduction and alternate stratifications

[IN-SILICO SIMULATION] Fit a constant hazard per unit challenge in each cell to its final MRI fraction $p_j=d_j/n_j$. For an early share $a$ of lifetime study challenge, this gives

$$
g_a(p)=1-(1-p)^a,\qquad N(a)=\sum_j n_j g_a(p_j).
$$

[IN-SILICO SIMULATION] The benchmark assumes 19 equal opportunities with the same observation horizon and complete ascertainment. [Detailed counts](data/baseline_mri.csv) reconstruct [the 13 prior cells](data/baseline_cells.csv) independently. Three known APOE ε4 copy counts cross four MRI groups, with 10 unknown genotypes and 2 episodes grouped separately. The four MRI groups are 0, 1 or 2–4 microbleeds without siderosis, plus any superficial siderosis. At $a=3/19$, **81.060660** cases are expected, leaving **177.939340**. Solving $N(a)=259$ requires $a=0.540746$.

[IN-SILICO SIMULATION] Reclassifying the same participants gives these [results](results/baseline_encodings.csv). The 13-cell grouping combines microbleed counts within the siderosis-positive group, so it is not a strict refinement of the 10-cell grouping.

| Grouping | Expected early | Difference from 259 |
|---|---:|---:|
| All treated | 77.59 | 181.41 |
| APOE only | 79.52 | 179.48 |
| APOE × 0, 1, 2–4 microbleeds | 80.92 | 178.08 |
| Original grouping including siderosis | 81.06 | 177.94 |
| APOE × three microbleed levels × siderosis | 82.60 | 176.40 |
| APOE × exact 0–4 microbleeds × siderosis | 84.12 | 174.88 |

[IN-SILICO SIMULATION] Explicitly crossing siderosis with the 10-cell scheme shifts the estimate by 1.69. Sparse-cell risk estimates are unstable. Three cells in the last row have 100% observed occurrence, which the formula treats as infinite hazard. Their contribution is an upper-limit artifact. With 20,000 draws and seed 178, resampling each original cell's final count from its fitted binomial gives a 2.5–97.5 percentile range of 74.2–91.1 for the prediction. Independently drawing the early count conditional on each observed final count, with probability $g_a(p_j)/p_j$, gives 65–97. Neither calculation incorporates actual exposure, competing risks, missing visits or systematic model error.

## What other baseline factors can add

[OBSERVED HUMAN TRIAL] [Zimmer Figure 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/#noi250003f3) reports an adjusted logistic model for having ARIA-E. Relative to the lowest categories, the point odds ratios are 1.39, 1.39 and 1.73 for higher mean arterial pressure (MAP), 1.01 and 1.31 for higher PET burden, and 0.58 for antihypertensive use. See [exact contrasts and intervals](data/baseline_factors.csv). [Supplement 2, eTable 14](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf) gives an unadjusted antithrombotic odds ratio of 0.77. This variable was absent from the final six-factor model. These summaries supply neither the joint covariate distribution within each MRI cell nor effects specific to infusion three.

[IN-SILICO SIMULATION] In the balanced scenario, factor levels have equal probabilities and are mutually independent within each cell. Apply additive log odds offsets to final risk, choosing a cell intercept to preserve $p_j$ exactly before converting sub-risks with $g_a$. All medication contrasts are descriptive. No odds ratio is used as a hazard ratio. The antithrombotic row deliberately tests what would happen if the marginal contrast were also conditional.

[INFERRED BOUND] In the ceiling scenario, allow arbitrary combination frequencies within each cell. Assume the highest and lowest **full-course odds** differ by at most $K$. Use the product of each factor's largest to smallest odds ratio including its reference level, equivalent to limiting spread under additive log odds with no interactions. These caps are assumptions. The published coefficients alone impose no such bound on actual joint risks.

| Additional factors | [IN-SILICO SIMULATION] Balanced expectation | [INFERRED BOUND] Point cap $K$ | [INFERRED BOUND] Early ceiling¹ |
|---|---:|---:|---:|
| MAP | 81.33 | 1.730 | 81.63 |
| PET | 81.18 | 1.310 | 81.20 |
| Antihypertensive use | 81.60 | 1.724 | 81.62 |
| Antithrombotic use, unadjusted sensitivity | 81.19 | 1.299 | 81.19 |
| MAP + PET + antihypertensive use | 81.99 | 3.907 | 84.69 |
| All four, unadjusted sensitivity | 82.12 | 5.075 | 86.32 |

[INFERRED BOUND] ¹ Count ceilings rounded upward. With the three adjusted factors the point-cap scenario closes at most 3.627 cases, 2.04% of the original discrepancy. Combining the widest marginal interval endpoints gives $K=2.48(1.71/0.76)/0.47=11.872$ and at most 94.124 cases. With the fourth unadjusted sensitivity, the wider ceiling is 98.649. Simultaneous endpoint combinations form a stress test, not a confidence interval. [All precision and assumptions](results/baseline_profiles.csv)

[OBSERVED HUMAN TRIAL] [Figure 2A](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/#noi250003f2) reports MRI ARIA-E in 174/883 with any antithrombotic use and 270/1,148 without. These any-use totals allow use after onset. The separate 30-day shading concerns event-associated use. The [FDA review, pp. 99–102](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=178) also discusses baseline MRI risk and antithrombotic exposure, including analyses of ARIA-H and intracerebral hemorrhage. Those outcomes cannot substitute for ARIA-E.

[IN-SILICO SIMULATION] The [any-use split by genotype](data/baseline_antithrombotic.csv) gives 79.73 versus 79.52 for genotype alone. Distributing use independently of MRI stratum conditional on genotype and final case status reproduces both sets of margins and gives 81.29 versus 81.06. This purely descriptive cross-tabulation uses later information and cannot validate a baseline predictor.

### Why the caps hold

[INFERRED BOUND] $g_a$ is convex for $0<a<1$. Under any split preserving a cell mean $p$, Jensen's inequality gives $E[g_a(q)]\ge g_a(p)$. If $\ell\le q\le u$, its graph lies below the chord, so

$$
E[g_a(q)]\le \frac{u-p}{u-\ell}g_a(\ell)+\frac{p-\ell}{u-\ell}g_a(u).
$$

[INFERRED BOUND] Endpoint mixtures attain the chord in a population with continuous mixing weights. Set $\ell=\operatorname{expit}(z)$, $u=\operatorname{expit}(z+\log K)$ and vary $z$ from $\operatorname{logit}(p)-\log K$ to $\operatorname{logit}(p)$. Every feasible range is covered. For each of 8,192 grid segments, using its leftmost lower and rightmost upper endpoint bounds the interval from above. Evaluating actual endpoint pairs at grid points supplies feasible lower witnesses. Sum the maxima over cells. The reported numerical width encloses optimization error at fixed inputs, ignoring floating-point rounding.

[INFERRED BOUND] With $K=3.9074$ the least compatible early share is between 0.52776 and 0.52777. With $K=11.8723$ it is between 0.49520 and 0.49522. Conversely, fixing $a=3/19$ requires a smallest sufficient common odds cap between **15,880 and 15,890**. On a 65,536-segment grid the former gives an upper limit of 258.995 and the latter a feasible value above 259.005. This statement concerns exact matching in expectation under the chosen clock and cell means. It is not a measured odds ratio. Without a cap, splitting into risks near zero and one can raise the expectation arbitrarily close to all 444 cases.

## FDA timing check across two exposure clocks

[OBSERVED HUMAN TRIAL] The [FDA clinical review, Table 108](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=317) reports **137, 70 and 29** first MRI episodes after 1–3, 4–6 and 7–19 doses in the controlled pool. Its 236 cases differ by one from the 237 in the publication. These cohorts overlap and no subtraction was used to infer open-label counts. [Tables 125–126](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=327) show 41/69 homozygote cases by dose three, compared with 96/167 among the remaining cases. [Table 36](https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000MedR.pdf#page=171) gives 116/201 by dose three for the ALZ 2 controlled period. [Dose-indexed counts](data/baseline_fda.csv)

[INFERRED BOUND] A descriptive two-sided Fisher comparison of the early shares among controlled cases gives $p=0.885$. A strong genotype contrast in overall incidence can coexist with similar timing among cases. This comparison provides no evidence of equivalence.

[INFERRED BOUND] Suppose every person faces the same cumulative challenge $1,c,v$ at doses 3, 6, 19, with survival $e^{-tZ}$ conditional on any fixed nonnegative susceptibility $Z$. Assume full observation, no competing losses and no change after selection except depletion of first cases. Write $X=e^{-Z}$ and $h_b(x)=(1-x^b)/(1-x)$ with $h_b(1)=b$. Weight the population by the first-window case probability $1-X$. For expected block counts $A,B,C$, this weighted expectation satisfies

$$
B/A=E_*[h_c(X)-1],\qquad C/A=E_*[h_v(X)-h_c(X)].
$$

[INFERRED BOUND] Solve $h_c(x_*)-1=B/A$. For $c=2$ or $3$ and $v\ge c+3$, Jensen implies $C\ge A[h_v(x_*)-h_c(x_*)]$. To verify convexity write the difference as $f(x)=x^c h_{v-c}(x)$. The factor $h_b(x)=b\int_0^1(1-t+tx)^{b-1}dt$ is nonnegative, increasing and convex for $b\ge3$. At $c=2$ the argument $h_c-1$ is $x$. At $c=3$ it is $x+x^2$, and the second derivative has sign $(1+2x)f''-2f'\ge0$ by the product rule.

[INFERRED BOUND] Plugging in $A=137$, $B=70$ gives at least **69.15** late cases at $c=2,v=19/3$. A historical scheduled-mass proxy gives normalized totals 1.5, 4.5, 17.5 before rescaling by 1.5. At $c=3,v=35/3$ the lower limit drops to **11.26**. The first limit exceeds the observed 29 and the second permits 29. Neither schedule captures individual drug kinetics, interruptions, switching, the early protocol amendment or scan detection. The first calculation is a point-estimate tension with the whole idealized observation model.

[IN-SILICO SIMULATION] A fixed three-point distribution with weights 0.07413, 0.16591, 0.75996 on hazards 1.53506, 0.38303, 0 per normalized mass unit reproduces cumulative 137, 207 and 236 of 984. These fitted atoms demonstrate feasibility, without identifying biological groups. A descriptive multinomial resample of the three blocks conditional on 236 observed cases gives 2.5–97.5 percentiles for lower limit minus late count of +3.0 to +115.5 for equal opportunities and −29.9 to −2.5 for scheduled mass (20,000 draws, seed 42). This resamples the observed distribution, without imposing the null. It is not a hypothesis test. [Full output](results/baseline.json)

# Did the vessels recover?

[INFERRED PHYSICAL BOUND] **A second episode requires a second opportunity.** Many people with severe first episodes never returned. Among those who did, the amount of time, treatment and scanning left varied. The records permit **zero structural repair**. They also permit real recovery.

[INFERRED PHYSICAL BOUND] **The old comparison fails its own timing check.** A model with 19 identical opportunities and permanent differences in susceptibility cannot reproduce the three first-event windows as exact population averages. That failure occurs before asking who had a second event.

![First and repeat detections](figures/recurrence.png)

## What the public evidence adds

[OBSERVED HUMAN TRIAL] [Zimmer et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/) recorded 444 first MRI episodes in 2,031 donanemab recipients. Of 315 people given at least one further dose after the first episode resolved, 99 had a second episode (31.43%). This definition includes people without an interruption. Neither the distribution of subsequent active exposure nor the number of subsequent scans among all 315 was reported there. See the [four-antibody evidence audit](EVIDENCE.md) and [cohort ledger](data/cohorts.csv).

[OBSERVED HUMAN TRIAL] [Supplement 2, eFigure 4, p. 34](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf#page=34) shows first detections by genotype. We recovered integer counts from the heights of the vector bar segments. [Source table](data/first_detection.csv) · [independent repeatable extraction](verify_figure.py)

| [OBSERVED HUMAN TRIAL] APOE ε4 copies | Doses 1–3 | Doses 4–6 | Doses 7–19 | First cases | Returned | Second cases |
|---|---:|---:|---:|---:|---:|---:|
| Zero | 56 | 20 | 10 | 86 | 55 | 19 |
| One | 131 | 79 | 29 | 239 | 178 | 52 |
| Two | 70 | 37 | 10 | 117 | 82 | 28 |
| Unknown | 2 | 0 | 0 | 2 | 0 | 0 |
| **Total** | **259** | **136** | **49** | **444** | **315** | **99** |

[INFERRED PHYSICAL BOUND] The last two columns come from eTable 13. Unknown-genotype first and return counts follow by subtraction. No participant-level overlap between return status and early detection was imputed. The public figure supplies scan detections. Exact onset inside each interval is unknown.

## 1. Test the timing assumption before testing repair

[INFERRED PHYSICAL BOUND] Assume a common course of 19 identical observed risk increments and a fixed nonnegative individual hazard Z per course. Conditional first-event survival to fraction t is exp(−tZ). Let x = exp(−3Z/19), m = 19/3 and gₘ(x) = (1−xᵐ)/(1−x), extended continuously at 1. Denote the expected counts in the first two blocks A and B, and expected total F. Weight the original distribution by each person's probability 1−x of a first-block event. Under these weights

    E[x] = B/A              E[gₘ(x)] = F/A

[INFERRED PHYSICAL BOUND] For m ≥ 2, gₘ(x) = m ∫₀¹ [x+(1−x)u]ᵐ⁻¹ du is increasing and convex. Jensen's inequality requires **F ≥ A gₘ(B/A)**. Substitution gives **536.15 required versus 444 reported**. Equivalently fixing A = 259 and F = 444, the second block can have at most 108.53 expected cases versus 136 recorded. These plug-in expectations are incompatible. Sampling can still produce such differences. [Numbers](results/timing_test.csv)

[INFERRED PHYSICAL BOUND] **Sampling check.** Treat the 444 cases as independent draws from one common three-window categorical distribution, conditional on their total. Write p and q for the first two probabilities. At fixed p in [1/m,1], Jensen gives q ≤ p·x with gₘ(x) = 1/p. Use the one-sided statistic B−Bmax(A), where Bmax is the same boundary in counts, extended to A below F/m by Bmax(A)=A. The observed excess is 27.47. Conditional on A, the tail increases with q, so take q at that ceiling. The first count is binomial (F,p), and given that count the second is binomial (F−A, 1/gₘ₋₁(x)). These are conditional sampling distributions.

[INFERRED PHYSICAL BOUND] To bound the tail supremum, divide x in [0,1] into 3,000 intervals. In each interval and for each possible first count, maximize its binomial mass by clipping A/F to the corresponding p interval. Bound the second tail at maximal conditional probability, the smaller x endpoint. Sum these termwise upper bounds, then take the maximum interval. Direct endpoint evaluation gives a lower bound. The numerical supremum lies between **0.01009 and 0.01023**. This is an exploratory stress test of equal increments and exchangeability. The scan windows were seen before this analysis. Unequal MRI schedules, dropouts, switches, study mixtures and post hoc choice of windows all limit interpretation. It is not a test of healing or a probability of a biological model.

### How much would the effective exposure have to change?

[INFERRED PHYSICAL BOUND] With equal challenge a in each of the first two three-infusion blocks, replace m by 1/a. For r = B/A, Jensen implies a ≥ log(r)/log[1−(F/A)(1−r)] = **0.38283**, or at least 76.57% of the entire effective challenge by dose six. If a > 1/2 two such blocks cannot fit in a course. Equality at the limit is attained by a susceptible group with a single x and an inert remainder.

[INFERRED PHYSICAL BOUND] More generally let the first block carry a, both together c, x = exp(−aZ), m = 1/a and k = c/a. Then (A+B)/A = E[gₖ(x)] and F/A = E[gₘ(x)] under the same weighting. For 1 < k < m the function gₖ is concave as a function of gₘ. Indeed, g′ₖ/g′ₘ is a positive constant times the ratio of ∫ₓ¹(1−v)vᵏ⁻²dv to ∫ₓ¹(1−v)vᵐ⁻²dv. This weighted average of vᵏ⁻ᵐ decreases as x increases. If gₘ(x*) = F/A, then gₖ(x*) ≥ (A+B)/A. This gives a lower bound on c. Log-convexity of S(t) = E[exp(−tZ)] gives the other endpoint. Put S₁ = 1−F/N, Sₐ = 1−A/N, S꜀ = 1−(A+B)/N.

    a log[1−(1−x*)(1+B/A)] / log(x*) ≤ c ≤ a + (1−a) log(S꜀/Sₐ) / log(S₁/Sₐ)

[INFERRED PHYSICAL BOUND] The lower endpoint uses a finite-risk group plus inert participants. The upper endpoint uses a finite-risk group plus a limiting immediate-event type. Both satisfy the pooled first-course margins for the two clocks below. The bounds apply to these three aggregates only.

| [INFERRED PHYSICAL BOUND] Assumed first share | Required second share | Ratio of second to first |
|---|---:|---:|
| 3/19 = 15.79% | 23.64–60.99% | 1.50–3.86 |
| 1.5/17.5 = 8.57% | 13.01–66.21% | 1.52–7.72 |

[INFERRED PHYSICAL BOUND] The scheduled-mass example gives the second block twice the first, which passes this pooled three-window test. More finely, H(t)=−log S(t) is concave. For positive prior increments its decreasing secant slopes require Δtⱼ/Δtⱼ₋₁ ≥ ΔHⱼ/ΔHⱼ₋₁. Matching each published count exactly forces the third effective increment to be at least **4.74 times** the second and the sixth at least **5.29 times** the fifth. Even the seventh-to-last portion includes empty intervals followed by an event. Constant or monotonically decreasing increments therefore fail as exact fits. Globally nondecreasing increments also fail the exact empty-then-positive intervals after previous detections. Sampling alone can produce zeros. [Clock limits](results/clock_limits.csv) · [individual increments](results/clock_spikes.csv)

[OBSERVED HUMAN TRIAL] There were routine scans at weeks 12 and 24, a week-4 amendment, additional scans in the earlier trial and discretionary scans. Dose escalation and PET-based cessation also varied. [Zimmer eMethods, p. 3](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf#page=3) [INFERRED PHYSICAL BOUND] Effective challenge here can absorb detection intensity. A large fitted increment does not establish a biological surge.

## 2. A sharper recurrence limit

[INFERRED PHYSICAL BOUND] Keep the first-three share a = 3/19 and the course total of one. Release the requirement of equal increments inside or after those windows. Within each genotype let N, F, E, R and Q be population size, first cases, early cases, returners and returners without a repeat. Assume unchanged Z, independent conditional repeat increments, equivalent observation and at least b units of effective challenge available to every returner in the absence of another event. Selection may depend arbitrarily on the first history and latent susceptibility. This is a minimum follow-up condition. It cannot be inferred from one additional infusion.

[INFERRED PHYSICAL BOUND] Write Y = exp(−Z). For a ≤ b ≤ 1, Q ≤ N E[(1−Y)Yᵇ]. Weight by Yᵃ, set T=Y^(1−a) and apply Jensen to T^((b−a)/(1−a))−T^((1+b−a)/(1−a)), a concave function. This reproduces the [earlier result](../../aria_missing_178/RECURRENCE.md) separately in each group.

    y = [(N−F)/(N−E)]^(1/(1−a))       K = (N−F)(1/y−1)
    Q ≤ K yᵇ                              recurrence ≥ max(0, 1−K yᵇ/R)

[INFERRED PHYSICAL BOUND] The limit is attained in the closure when K ≤ R by putting (N−F)/y people at survival y, the rest at survival zero, and including all K first cases from the finite-risk group among returners. This also accommodates the observed baseline MRI cells here because y exceeds every cell's no-event fraction within its genotype. The other cases can be distributed across those cells. Unknown genotype has zero returners.

| [INFERRED PHYSICAL BOUND] Minimum risk | b = 3/19 | b = 1 | [OBSERVED HUMAN TRIAL] Recorded |
|---|---:|---:|---:|
| Pooled as before | 30.96% | 38.17% | 31.43% |
| Zero ε4 copies | 35.52% | 38.61% | 34.55% |
| One ε4 copy | 28.76% | 37.07% | 29.21% |
| Two ε4 copies | 33.45% | 48.20% | 34.15% |
| **Sum of genotype floors, weighted by returners** | **31.16%** | **40.24%** | **31.43%** |

[INFERRED PHYSICAL BOUND] Weighting sharpens the pooled floor. Matching **each** recurrence margin is stricter still. At b = 3/19 the zero-copy group misses by **0.54 expected case**. At a full repeat the aggregate gap is 27.75 cases. The short comparison is fragile. Moving one zero-copy detection across the third-dose cutoff can change its sign. [Curves](results/frontier.csv)

### Exact boundary when the repeat can be shorter than the first three

[INFERRED PHYSICAL BOUND] When b < a the preceding Jensen proof fails. Use a distribution of latent types **among returning first cases**, with expected mass R. For each type with Y=y define v(y)=y/(1−y) and h(y)=(yᵃ−y)/(1−y). The total v-weight is at most N−F and the total h-weight at most F−E. Each inequality follows by enlarging to all first cases and cancelling the factor 1−y. Thus any nonnegative u,v,w satisfying the following pointwise inequality yields a valid bound.

    yᵇ ≤ u + v y/(1−y) + w (yᵃ−y)/(1−y)
    Q ≤ uR + v(N−F) + w(F−E)

[INFERRED PHYSICAL BOUND] For noncarriers, solve simultaneously for two interior contact points, tangency, the two binding resource constraints, total return mass 55 and repeat-free mass 36. The [numerical certificate](results/dual.csv) has b = **0.134906706**, hazards 0.05270233 and 12.929585, and masses 32.253027 and 22.746973. Multipliers are about 0.02543225, 0.000157156 and 1.150252. The remaining 31 nonreturning first cases can have limiting survival zero.

[INFERRED PHYSICAL BOUND] To check global validity, multiply the difference by 1−y. The result is u−yᵇ+w yᵃ+(v−u−w)y+y^(1+b). Its five distinct powers admit at most four positive roots counting multiplicity. Divide by the smallest power and apply Rolle's theorem inductively to its derivative. Two distinct double roots therefore exhaust all roots. The sign near zero is positive, so the expression cannot be negative. At larger b the left side decreases strictly at the contacts. This proves the continuous optimality criterion. The root coordinates are numerical with residual below 10⁻⁹, corroborated by [independent primal optimizations](results/primal_check.csv). This is not interval arithmetic.

[INFERRED PHYSICAL BOUND] For the one- and two-copy groups, solving K yᵇ=Q directly gives **0.20092 and 0.19347**. At the smaller noncarrier boundary one can adjust selection in both groups. The coarser pooled threshold is 0.20981. The **largest common minimum repeat challenge consistent with all three genotype margins is about 13.49%**, in the closure with the assumed first-three share and only the stated constraints. It is an effective risk scale. No such human exposure estimate was published. [Thresholds](results/thresholds.csv)

[IN-SILICO SIMULATION] The [boundary construction](results/boundary_types.csv) also checks the [baseline MRI cells](results/boundary_cells.csv) and [observed return and symptom margins](results/boundary_return_selection.csv). An allocation program distributes each latent type over genotype, first symptoms and first radiological grade, allowing the chance of symptoms given a repeat to depend on those groups. It matches return totals, no-repeat totals and symptomatic second events by first grade × first symptoms and genotype × first symptoms. Second grades within symptomatic and asymptomatic repeats can then be assigned proportionally within each first-grade row. Nonreturners can be assigned remaining initial labels. The one questionable episode is ungraded. This construction establishes feasibility of margins only.

### A finite example with no repair

[IN-SILICO SIMULATION] Set b = 0.07 and the high-risk cumulative hazard to 22.5 in the three known genotypes. Solve a lower hazard and mixture mass in each genotype from the early and final first-event counts. Set each cell mixture to reproduce its baseline MRI first-event frequency. Choose selection by risk to reproduce Q and R. Each type has enough first detections through dose 13 to select all its required returners from those earlier cases. The observed severity and symptom margins are feasible again. For each dose and genotype invert the fitted survival function to recover a nondecreasing cumulative challenge matching **every one of the 57 known-genotype timing cells**. The two missing-genotype cases had no returns and are excluded from this finite construction. Their published counts are retained in pooled calculations. The coarse boundary uses the limiting zero-survival and inert mixture for the unknown group.

[IN-SILICO SIMULATION] This is a deliberately flexible counterexample with extreme heterogeneity, genotype-specific observation clocks and a free repeat window. A fixed dosing calendar that required post-event risk to equal all remaining first-course increments would be a different model. It fits those data by construction. It neither predicts a new cohort nor establishes that anyone received exactly 7% of the original biological challenge. Detailed post-event scan dates, censoring, subsequent dose counts and availability of residual substrate were unavailable. [Types](results/finite_types.csv) · [MRI cells](results/finite_cells.csv) · [timing](results/finite_clock.csv) · [selection](results/finite_return_selection.csv)

## 3. Uncertainty and what healing would mean

[INFERRED PHYSICAL BOUND] A simple exact binomial interval for 99/315 is 26.34–36.87%. Treating the model boundary as fixed would miss important uncertainty. Within each genotype use the four first-case cells defined by early status and recurrence-free return plus one no-first-event cell. Unknown overlap x ranges from max(0,Q+E−F) to min(Q,E). The delta variance of the signed gap Q−K yᵇ is linear in x under multinomial sampling, so the two endpoints cover the range of plug-in variances. Even the narrowest nominal 95% delta interval for the noncarrier short gap is −4.63 to +5.70 cases. For the original pooled full gap the widest is −16.83 to +59.29. The uncertainty calculation treats people as independent and the clock as known. It does not correct for subgroup selection, figure extraction or unequal follow-up. [Uncertainty table](results/uncertainty.csv)

[INFERRED PHYSICAL BOUND] If one insisted on full renewed exposure with a common multiplicative change in effective hazard as the sole allowed difference, the conditional ceiling 0.13491 would imply at least 86.51% attenuation at those exact margins. For nominal 3/19 it would imply 14.56%. Neither is a measured healing fraction. In a model with repeat challenge B and fractional protection h, only B(1−h) enters the survival function. Varying B and h together preserves it. A changed immune response, antigen depletion, scan opportunity and repair are observationally confounded.

[INFERRED PHYSICAL BOUND] **No strictly positive amount of structural repair is required by these records.** Repeated MRI episodes establish residual risk in some people. They do not measure the degree of vessel remodeling. The most useful additional data would link first-event timing, resolution, scheduled and completed MRIs, effective time remaining without recurrence, actual subsequent exposure and censoring in the same participants.

[IN-SILICO SIMULATION] Run ./run.sh in this folder for the offline analysis and tests. VERIFY=1 ./run.sh additionally rechecks the public vector figure using PyMuPDF. The numeric inputs are in [data](data/). The [13 first-course cells](data/mri.csv) carry forward the [prior extraction](../../aria_missing_178/data/baseline_cells.csv) from [Zimmer eFigure 3](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf#page=31). The public source check covers the 19-by-4 first-detection table. Other numbers were transcribed from the cited papers and regulatory tables. The [PDF figure](figures/recurrence.pdf) and all computations are generated by [replay.py](replay.py).

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)

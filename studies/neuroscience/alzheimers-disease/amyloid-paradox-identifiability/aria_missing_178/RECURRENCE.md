# A repeat-exposure test that allows selection on hidden fragility

[INFERRED BOUND] **Ask how many people could have had a first episode and then stayed free of a second episode.** There were 216 such returners. If a proposed mechanism cannot produce that many even with the most favorable selection of returners, its assumptions are in tension with the observed margins. This is a population calculation using expected counts. An observed sample can fall on either side of an expectation bound.

## What was measured

[OBSERVED HUMAN TRIAL] [Zimmer et al., Results](https://pmc.ncbi.nlm.nih.gov/articles/PMC11894547/) and [Supplement 2, eTables 12–13](https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf) count people given at least one further infusion after radiographic resolution. The article reports 315 of 443. The supplement includes a questionable episode and totals 444. Here the denominator for recurrence is **315**. Of these, 99 had a second episode, 14 symptomatic. A treatment interruption was not required by that definition. Remaining follow-up, MRI opportunities and cumulative exposure are not standardized.

| [OBSERVED HUMAN TRIAL] Group | First MRI episode | Further exposure | Any second episode | Symptomatic second episode |
|---|---:|---:|---:|---:|
| No ε4 | 86/682 | 55/86 | 19/55 | 1/55 |
| One ε4 | 239/1,057 | 178/239 | 52/178 | 9/178 |
| Two ε4 | 117/282 | 82/117 | 28/82 | 4/82 |
| Missing genotype, by subtraction | 2/10 | 0/2 | — | — |
| Asymptomatic first | 366 | 273/366 | 80/273 | 6/273 |
| Symptomatic first | 78 | 42/78 | 19/42 | 8/42 |

[INFERRED BOUND] The last two rows regroup the same participants. [Exploratory contrasts](results/return_symptoms.csv) for initially symptomatic versus initially asymptomatic participants give risk ratios of 0.72 (95% log interval 0.58–0.89) for returning, 1.54 (1.06–2.26) for any recurrence among returners, and 8.67 (3.16–23.73) for symptomatic recurrence among returners. Sparse counts, selection, observation intensity, symptom recognition and time remaining could all matter. These are unadjusted comparisons without multiplicity correction.

## Bound for an arbitrary distribution of persistent susceptibility

[INFERRED BOUND] Consider a first-course horizon of one unit of effective challenge, with early share $a$. A participant has fixed nonnegative susceptibility $Z$ and conditional survival $e^{-tZ}$. Assume comparable detection, independent episode increments conditional on $Z$, no injury or adaptation after an event, and a common first-course clock that would be followed until first detection. Selection after an episode may depend arbitrarily on the person’s frailty and history. Each returner must have **at least** $b$ units of comparable follow-up challenge available after resolution in the absence of another event, with $a\le b\le 1$. This last quantity is unknown.

[INFERRED BOUND] Put $Y=e^{-Z}$, $N=2031$, $F=444$, $E=259$, $R=315$, $s_1=1-F/N$ and $s_a=1-E/N$. Match the observed margins as expectations, so $\mathbb E[Y]=s_1$ and $\mathbb E[Y^a]=s_a$. Even if everyone with a first event were eligible, the expected number having a first event and no repeat over $b$ is at most

$$
Q_b = N\mathbb E[(1-Y)Y^b].
$$

[INFERRED BOUND] Reweight the population by $Y^a/s_a$. Under these weights $T=Y^{1-a}$ has mean $s_1/s_a$. The integrand after reweighting is $f(T)=T^{(b-a)/(1-a)}-T^{(1+b-a)/(1-a)}$. Its first power lies in $[0,1]$ and its second is greater than one. Thus $f$ is concave, using $T^0=1$ at $b=a$. Jensen's inequality gives

$$
y_*=(s_1/s_a)^{1/(1-a)},\qquad
Q_b\le Q_b^{\max}=N s_1 y_*^{b-1}(1-y_*),\qquad
p_{\rm second\mid return}\ge \max(0,1-Q_b^{\max}/R).
$$

[INFERRED BOUND] Discarding any first cases cannot increase the count free of a repeat. The two-moment upper bound is sharp in the closure. Place probability $s_1/y_*$ at $Y=y_*$ and the rest at $Y=0$ (limiting infinite hazard). For the clocks below the limiting high-hazard group contains at least 129 expected first cases. Excluding 129 of them attains the stated selection bound. The construction only matches pooled margins. Additional cell restrictions could tighten it.

| [INFERRED BOUND] Clock | Early share | Minimum repeat challenge | Lower risk if all first cases return | Lower risk among 315 selected | Minimum minus 99, cases |
|---|---:|---:|---:|---:|---:|
| Equal opportunities | 3/19 | 3/19 | 51.02% | **30.96%** | −1.47 |
| Equal opportunities | 3/19 | 1/2 | 53.17% | 33.99% | +8.05 |
| Equal opportunities | 3/19 | 1 | 56.13% | **38.17%** | +21.23 |
| Scheduled mass | 1.5/17.5 | 1.5/17.5 | 54.66% | **36.09%** | +14.68 |
| Scheduled mass | 1.5/17.5 | 1 | 59.39% | **42.76%** | +35.70 |

[INFERRED BOUND] The 31.43% observed proportion is compatible with the equal-clock lower limit in the short-repeat example and below both full-repeat limits. One further infusion guarantees neither of these effective horizons. Unknown continuation, unequal drug exposure, differential imaging, changing substrate or a different observation process can invalidate the comparison. A lower observed rate alone cannot establish vessel healing. No extrapolation to a future course follows. [Code](repeat_bound.py) · [all bounds](results/repeat_bound.csv)

[IN-SILICO SIMULATION] Sampling sensitivity also depends on the unreported overlap of early cases with the 216 recurrence-free returners. Among 444 first cases this overlap can range from 31 to 216 given only those margins. For overlap $k$ use empirical counts $(k,259-k,216-k,444-259-216+k,1587)$ in a multinomial resample of 2,031. The first four cells classify first cases by early status and recurrence-free return. The last is everyone else. Recompute the signed count gap as the recurrence-free return count minus $Q_b^{\max}$ for each draw.

[IN-SILICO SIMULATION] With 20,000 draws per setting, seed 1789, the equal-clock full-repeat gap has central 95% replicate spans +10.7 to +32.8 at overlap 31, −7.0 to +49.7 at 126, and −16.8 to +59.4 at 216. These are hypothetical completions of incomplete data, without adjustment for other margins. They do not provide a test of the biological hypothesis. [Sensitivity table](results/repeat_bound_resampling.csv) · [Figure 5](figures/05_repeat_bound.pdf)

## A separate test using observed MRI groups

[IN-SILICO SIMULATION] In the [13-cell model](METHODS.md) write $S_j(t)=(1+Dt)^{-H_j/\log(1+D)}$ for $D>0$, with limit $e^{-H_j t}$ at zero. Among first cases in group $j$, the probability of a second episode at an **exact** common repeat challenge $b$ is

$$
r_j(b)=1-\frac{S_j(b)-S_j(1+b)}{1-S_j(1)}.
$$

[INFERRED BOUND] This follows by averaging $(1-e^{-Z})e^{-bZ}$ and conditioning on the first event. For this test only, assume selection random **within** each genotype × MRI cell. The smallest and largest expected rates under selection between cells come from sorting the first cases by $r_j$ within genotype and taking the required number from either end. Selection on unobserved risk within cells voids this second envelope.

[INFERRED BOUND] With unchanged homogeneous risk inside each cell and $b\le1$, even maximal MRI selection gives 15.04%, 23.36% and 50.04% at zero, one and two copies. The observed 34.55%, 29.21% and 34.15% have a much flatter pattern. For noncarriers the high-risk cells are too small to fill all 55 return slots. A model treating the measured cell as the entire persistent history misses this feature in expectation.

[IN-SILICO SIMULATION] Varying cell risks independently as $\mathrm{Beta}(d_j+0.5,n_j-d_j+0.5)$ while retaining first-case counts, then sorting anew, gives a 12.22–18.97% central interval for the noncarrier ceiling. Of 20,000 synthetic repetitions with this favorable selection and new binomial outcomes, 0.035% reach 19 second episodes (seed 413). This conditional sensitivity ignores uncertainty in return selection and challenge and reuses the first-case counts. [Output](results/return_sensitivity.csv)

[IN-SILICO SIMULATION] Alternatively assume returners representative of first cases within genotype. Solve for $b$ to reproduce 99 across the three groups. With $D=0$, $b=1.205$. With $D=0.5$, $b=0.556$. With the timing-calibrated M1 value $D=60.678$, $b=0.0368$. The scalar absorbs every change in effective challenge, including observation. It is not a measured exposure. The range shows how easily recurrence alone can be fitted.

[IN-SILICO SIMULATION] Fitting $b$ on the other two genotypes and predicting the omitted group yields 14.0%, 24.2%, 60.0% at $D=0$ versus 28.1%, 31.9%, 35.5% for timing-calibrated M1. This favors a persistent source of heterogeneity under the model. Selection or unmeasured differences in recurrence opportunity could also flatten the gradient. [Results by genotype](results/return.csv) · [Figure 3](figures/03_recurrence.pdf)

[INFERRED BOUND] The most valuable additional release would link first-event interval, first severity, baseline MRI and genotype to resolution time, eligibility, actual subsequent exposure, every scheduled and completed scan, recurrence interval and censoring reason. It would supply the missing overlap and test the repeat clock directly. Even then a changed effective hazard need not indicate structural repair.

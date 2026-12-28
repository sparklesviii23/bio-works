# Paper A · mathematical appendix

**Scope.** These are proofs about probability models. An empirical input can violate the model even when every equality checks. All case shares below refer to a specified endpoint and target frame. The timing, availability and ascertainment conditions are substantive assumptions.

**Formal map.** Names without a prefix are in `CardiacResearch.Clinical`. The source files are [Clinical.lean](../formal_verification/CardiacResearch/Clinical.lean), [ClinicalAnalysis.lean](../formal_verification/CardiacResearch/ClinicalAnalysis.lean) and [ClinicalSelection.lean](../formal_verification/CardiacResearch/ClinicalSelection.lean). The finite error-budget model is independently specified in [Frontier.lean](../formal_verification/CardiacResearch/Frontier.lean). The original A2/A3 grouping is split into A2 for PPV and A3 for ranking and calibration. A8 and A9 are additional analyses. Statistical intervals, model applicability and data provenance are separate from these declarations.

## A1 · burden, ties and changes of frame

**A1.1.** A binary joint law is a table with nonnegative masses $(a,b;c,d)$ summing to one, with rows $H,L$ and columns event by $t$, no such event by $t$. Death from another cause before $t$ belongs in the second column. A subject lost before $t$ has an unresolved endpoint unless an observation model supplies the missing information. In the intended use $H$ means pre-index LVEF $\le35\%$ and $L$ means $>35\%$. The symbols encode no assumption about which risk is higher.

Let $\pi=a+b$, $D=a+c$. If $D>0$, then $P(L\mid E)=c/D$ by conditional probability. If both rows have positive mass, division within each row yields $r_H=a/\pi$ and $r_L=c/(1-\pi)$. Multiplying back gives
$$
P(L\mid E)=\frac{(1-\pi)r_L}{\pi r_H+(1-\pi)r_L}.
$$
Thus the strict majority condition is $c>a$, with equality of masses giving a tie. For $0<\pi<1$ and $r_L>0$ this is equivalent to $r_H/r_L<(1-\pi)/\pi$. If only a single stratum has events its share is one, including when the other stratum is empty. The risk in an empty stratum is undefined. If $D=0$, nonnegativity forces $a=c=0$, and there is no event share. These conventions apply even though Lean defines total division.

**A1.2.** For finite strata replace $c$ by $\sum_{i\in S}p_i r_i$ and $a$ by the complementary sum. More generally, let $X$ have law $\mu$ and let $r(x)$ be a measurable conditional probability kernel for the specified cause by $t$. By the defining integral property of the kernel, event mass in a measurable set $S$ is $\int_S r\,d\mu$. Integrating over the disjoint pieces $S$ and $S^c$ proves the same comparison whenever total event mass is positive. The formal theorem begins with the integrated kernel. It does not construct a regular conditional distribution from arbitrary raw data.

**A1.3.** Reassigning noncases can alter the risk comparison without changing anything observed among cases. The tables $(.1,0;.1,.8)$ and $(.1,.8;.1,0)$ have the same event proportion and the same composition of events, yet opposite risk orderings. Without noncases, risk denominators are missing. Computing burden from the very counts used to compute risks is an identity. A contrast under hypothetical population reweighting requires an explicitly justified target and stable stratum risks over that change.

**Lean.** `Joint.row_mem`, `Joint.second_row`, `Joint.no_events`, `Joint.empty_first`, `Joint.empty_second`, `Joint.first_atom`, `Joint.second_atom`, `Joint.share_formula`, `Joint.majority`, `Joint.majority_ratio`, `finite_majority`, `integrated_majority`, `case_only`. The arithmetic witness `profid_certificate` uses recorded proportions only ([PROFID](https://pubmed.ncbi.nlm.nih.gov/39378245/)).

## A2 · the exact PPV domain

**A2.1.** Relabel the two rows disease present/absent and the columns test positive/negative. At prevalence $p$, sensitivity $s$ and specificity $c$ in $[0,1]$, the four masses are $sp,(1-s)p,(1-c)(1-p),c(1-p)$. These form a joint law even if a conditional parameter is arbitrary on an empty row. A positive test has mass $D=sp+(1-c)(1-p)$. This is positive exactly when either $s,p>0$ or $c,p<1$, since each summand is nonnegative. For $D>0$ the posterior is $sp/D$. There is no PPV for an impossible positive test.

**A2.2.** Fix $p,c$. Then $B=p+(1-c)(1-p)\ge D>0$, and
$$
pD-spB=(1-s)p(1-c)(1-p)\ge0.
$$
Hence $\mathrm{PPV}\le p/B$, with equality exactly when $s=1$, $p=0$, $c=1$ or $p=1$, subject to $D>0$. With $p=54/100000$ treated as a hypothetical one-year probability and $s=c=.9$, PPV equals $243/50216$, whereas the bound at that specificity is $270/50243$. The hypothetical probability takes its numerical scale from the [Oregon report](https://pubmed.ncbi.nlm.nih.gov/16545646/). An incidence rate generally needs a model before conversion to risk.

**Lean.** `law`, `law_margins`, `Joint.bayes`, `test_domain`, `ppv_bound`, `ppv_certificate`.

## A3 · discrimination with ties and a calibration counterexample

**A3.1.** Let $x_i$ and $y_j$ be finite case and noncase scores and $w_i,v_j$ their nonnegative respective weights, each vector summing to one. Define
$$
A=\sum_{i,j}w_i v_j\left(1_{y_j<x_i}+\tfrac12 1_{x_i=y_j}\right).
$$
For a strictly increasing scalar function $g$, strict inequalities and equalities hold after transformation exactly when they held before. Each summand is unchanged. This covers ties and arbitrary finite sampling weights. It also covers empirical AUROC with uniform weights. It does not in itself handle informative censoring.

**A3.2.** Give one case and one noncase equal mass in a single prediction bin. Forecasting $1/2$ is calibrated in that bin. Applying $g(x)=x/2$ changes the prediction to $1/4$ at unchanged observed frequency, yet retains every tie. A strictly increasing transformation need not harm calibration if it leaves all supported forecasts unchanged. No general claim of calibration loss is needed.

**Lean.** `concordance`, `auc`, `auc_mono`, `calibration_witness`, `calibratedBin`, `calibrated_then_not`. The weighted identity is proved even for general real weights. Their normalization gives the statistical interpretation.

## A4 · classical additive measurement error

**A4.1.** On a probability space let $X,Y,E$ have finite second moments, $W=X+E$, $V_X,V_E>0$, and $\operatorname{Cov}(X,E)=\operatorname{Cov}(E,Y)=0$. Independence of error from each variable suffices. Classical error is often also mean zero. Centering in a slope with intercept removes any constant mean. Define the population linear slope as $\beta_Z=\operatorname{Cov}(Z,Y)/V_Z$. Covariance additivity gives
$$
\beta_W=\frac{\operatorname{Cov}(X,Y)}{V_X+V_E}
=\frac{V_X}{V_X+V_E}\beta_X.
$$
The multiplier is strictly between zero and one. The sign is preserved and the magnitude decreases strictly exactly for a nonzero slope. This is a linear projection result. There is no deduction for thresholded exposures or proportional hazards.

**A4.2.** Take any nonconstant square-integrable $X$, $Y=X$, $E=-X/2$. Then $W=X/2$ and $\beta_W=2>1=\beta_X$. For example, take $X$ equally likely to be $-1$ and $1$, so error is even mean zero. The orthogonality assumptions fail.

**Lean.** `slope_error`, `slope_independent`, `slope_sign`, `differential_error` and `CardiacResearch.measurement_error_attenuation`. The slope is defined by the population covariance functional. No estimation algorithm or finite-sample unbiasedness is asserted.

## A5 · exact partial identification

**A5.1.** Conditional on eligibility and an event, take rows measured/unmeasured and first column true low LVEF. For this section measurements are accurate when available. Write $q$ for measured mass, $u$ for measured low fraction and $v$ for missing low fraction when the relevant rows exist. Then $t=qu+(1-q)v$ is the total low fraction. If $0\le l\le v\le h\le1$, the exact range is
$$
[qu+(1-q)l,\ qu+(1-q)h].
$$
For any candidate $t$ in it use masses $(qu,q(1-u);t-qu,1-q-(t-qu))$. They are nonnegative, sum to one and realize the observations and the restriction. Thus the endpoints and every intermediate value are attained. The restriction on an absent row means a zero contribution.

**A5.2.** Unrestricted missingness sets $(l,h)=(0,1)$, yielding $[qu,qu+1-q]$. The above-threshold share is consequently in $[q(1-u),1-qu]$. Assuming $v\le u$ gives the low interval $[qu,u]$. Assuming $v\ge u$ gives $[u,qu+1-q]$. If $q=0$, $u$ is undefined and unrestricted $t$ spans $[0,1]$. If $q=1$, $t=u$. In a fixed sample with $a$ measured above and $m$ unknown, total above is exactly $a+k$ for integer $0\le k\le m$ by assigning the remaining $m-k$ to the opposite category. Identification intervals are distinct from sampling confidence regions.

**Lean.** `missing_decomposition`, `selection_sharp`, `missing_sharp`, `missing_none`, `missing_complete`, `above_sharp`, `possible_counts`, `above_certificate`. The latter accepts the [Oregon](https://pubmed.ncbi.nlm.nih.gov/16545646/) and [Fingesture](https://pubmed.ncbi.nlm.nih.gov/41313719/) tabulations as inputs. Eligibility and a common measurement window require clinical review.

## A6 · competing exits at two horizons

**A6.1.** Define a first-exit density model for $a,b\ge0$, $a+b>0$, $t\ge0$ by
$$
S(t)=e^{-at}e^{-bt},\qquad f_1(t)=a S(t),\qquad f_2(t)=b S(t).
$$
This specifies the model directly. It does not rely on reconstructing latent independent failure times. The exponential addition formula yields $S(t)=e^{-(a+b)t}>0$ with $S(0)=1$. Its derivative is $-(a+b)S(t)$. Dividing each density by survival gives the respective constant cause-specific hazards. The primitive of $f_1$ is $-a e^{-(a+b)t}/(a+b)$, so
$$
F_1(t)=\int_0^t f_1(x)\,dx=\frac a{a+b}(1-e^{-(a+b)t}).
$$
Interchange $a,b$ for the other cause. Both masses are nonnegative and sum with survival to one. Exponential decay gives $F_1(\infty)=a/(a+b)$. The excluded zero-total-rate model would have no exits.

**A6.2.** In arbitrary time units compare $(2,8)$ with $(1,1)$. At $t=1/10$ the first cause in the first group exceeds $1/10$, since $e^1>2$. In the second group it is at most $1/10$, since $e^{-1/5}\ge1-1/5$. At $t=1$ the first group is below $1/5$ and the second is at least $1/3$ by $e^2\ge3$. At infinity the order is $1/5<1/2$. The ranking can reverse even though the first group's hazard for that cause stays larger. These are illustrative parameters.

**Lean.** `survival_eq`, `cause_hazards`, `cif_finite`, `cif_nonnegative`, `cif_total`, `cif_infinite`, `cif_reversal_finite`, `CardiacResearch.competing_risk_ranking_reversal`. The density law is the starting assumption. Construction of two independent random times on a product space is outside this claim.

## A7 · untreated risk and treatment benefit

**A7.1.** With rows $Y(0)=1,0$ and columns $Y(1)=1,0$, assign probabilities $(.18,.02;0,.80)$ and $(.05,.05;0,.90)$ in two hypothetical groups. Each table is nonnegative with mass one. No person is harmed in these examples. Row-one sums give untreated risks $.20>.10$. Subtracting column-one sums gives absolute benefits $.02<.05$. Replacing the first table with $(.20,0;0,.80)$ preserves its untreated risk while eliminating its benefit. Thus untreated predictions alone do not determine treatment effects.

**A7.2.** Identification from observed treatment comparisons would require a well-defined intervention, consistency, exchangeability within relevant strata, positivity, appropriate follow-up and handling of competing events. Randomized marginal risks alone need not reveal individual coupling. No actual device benefit is estimated.

**Lean.** `groupOne`, `groupTwo`, `potential_reversal`, `untreated_not_benefit`. The identification conditions are methodological cautions, separate from the constructive probability claim.

## A8 · finite count budget

See `CardiacResearch.Frontier.sharp`, `robust`, `cliff` and `midpointOptimal` in [Frontier.lean](../formal_verification/CardiacResearch/Frontier.lean). This is an integer reclassification budget. A9 instead bounds conditional error probabilities in a population. With a fixed number of patients the attainable probability fractions need not form a continuum.

## A9 · sharp joint sensitivity to measurement error and selection

**A9.1 · specification.** In the case frame let $0<q\le1$ be the measured fraction, $m\in[0,1]$ the fraction recorded low among measured cases and $u$ their true low fraction. Assume a bounded false-positive probability $0\le p\le f<1$ among truly above-threshold measured cases and false-negative probability $0\le n\le b<1$ among truly low measured cases. The restrictions on empty classes are vacuous. Assume missing low probability
$$
g(u,r)=\frac{ru}{1-u+ru},\qquad 0<L\le r\le U<\infty.
$$
For interior $u$, $r$ multiplies the low odds among measured cases to give those among missing cases. At $u=0,1$ use the stated continuous extension, an explicit support restriction. When $q=1$ the absent row contributes nothing. There is no claim that clinical testing satisfies a particular choice of $L,U,f,b$.

Define
$$
u_- = \max(0,(m-f)/(1-f)),\qquad
u_+ = \min(1,m/(1-b)),\qquad B(q,u,r)=qu+(1-q)g(u,r).
$$
Then the **sharp set** of total true low fractions is
$$
[B(q,u_-,L),B(q,u_+,U)].
$$
The above-threshold interval reverses and complements these endpoints.

**A9.2 · classification.** The measured law requires $m=(1-n)u+p(1-u)$, so $(1-b)u\le m\le u+f(1-u)$. These inequalities give $u_-\le u\le u_+$. Conversely, if $u<m$ choose $p=(m-u)/(1-u), n=0$. If $u>m$ choose $p=0,n=(u-m)/u$. Take both zero at equality. All denominators used are positive and the inequalities enforce the stated ceilings, without an extra requirement that $f+b<1$.

**A9.3 · selection and sharpness.** For $u\le v$ and $r\le s$ in the admissible rectangle, the numerator of $g(v,s)-g(u,r)$ over the positive common denominator is
$$
r(v-u)+(s-r)v(1-u)\ge0.
$$
Thus the minimum and maximum of $B$ occur at the stated corners. Interpolate both coordinates linearly between corners. The denominator remains positive. Continuity and the intermediate value theorem give every intermediate burden. To see the joint-law content, put mass $q$ on the measured row with conditional cells
$$
(u(1-n),un;(1-u)p,(1-u)(1-p))
$$
for true versus recorded low status. Put mass $1-q$ on the unmeasured row with true probabilities $g,1-g$. All cells are nonnegative, the measured positive fraction is $m$, and the total low fraction is $B$. The Lean witness constructs the two compatible nested tables.

**A9.4 · decision.** A strict above-threshold majority is guaranteed over all admissible laws exactly when $B(q,u_+,U)<1/2$, because the worst corner is attained. For $u>0$ and $1/2-q(1-u)>0$ this condition at a candidate $u,r$ becomes
$$
r < r_*(q,u)=\frac{(1/2-qu)(1-u)}{u[1/2-q(1-u)]}.
$$
This follows by cross multiplication and collecting the terms in $r$. Retain the undivided burden test at boundaries.

**A9.5 · illustrative exact inputs.** Using the supplied Oregon $(q,m)=(121/714,36/121)$ and Fingesture $(716/5869,110/716)$, suppose $f=b=1/20$, $L=1/2$, $U=2$. The above-threshold intervals computed under these assumptions are

| Input frame | Sharp lower | Sharp upper | $r_*$ without error | $r_*$ with the stated ceilings |
|---|---:|---:|---:|---:|
| Oregon | $3759599/6825959$ | $1326650/1595601$ | $535/192$ | $3191159/1248960$ |
| Fingesture | $324190061/440579961$ | $671260140/717127241$ | $1711647/256135$ | $305373461/48786650$ |

Both lower bounds exceed half under those restrictions. The unrestricted A5 intervals include both sides of half. A9 treats the supplied margins as fixed, without sampling uncertainty or correction for eligibility. Temporal drift would require the stated error assumptions relative to the same target time.

**Lean.** `error_sharp`, `tilt_pos`, `tilt_mem`, `burden_mono`, `blend_mem`, `burden_image`, `joint_sensitivity`, `sensitivity_laws`, `robust_above`, `critical_odds`, `sensitivity_certificate`, `tipping_certificate`.

**Precedent.** [Manski and Molinari](https://www.nber.org/papers/w27023) treat selective testing and imperfect classification jointly. [Stoye, §2, Proposition 2 and Remark 2.1](https://arxiv.org/pdf/2008.06178) gives closely related odds-selectivity bounds under perfect specificity and discusses relaxing it. In the interior, the odds factor here is the reciprocal of his testing odds ratio. Here we write out both error ceilings, boundary cases, witnesses and the strict majority decision. The contribution claimed is an application and formal derivation. No priority claim is made.

**A4 differential error correction.** The function named `differential_error` demonstrates systematic rescaling alone. For genuine outcome-dependent error at fixed predictor, take binary (X,Y) with ordered probabilities (3,1,1,3)/8 on 00,01,10,11. Write E=Y−1/4−X/2. At either X value E increases by one when Y changes from zero to one. Direct summation gives Cov(X,E)=0, Cov(E,Y)=3/16, Cov(X,Y)=1/8, Var(X)=1/4 and Var(X+E)=7/16. Thus the slope rises from 1/2 to 5/7. This full finite measure and all computations are in `CardiacResearch.Clinical.BinaryError.differential_inflation`. This counterexample does not describe clinical measurements.

# Paper B • proof appendix and scope audit

These statements concern specified observation experiments. A component means a term in the observation equation. Coexistence means both terms are nonzero in the same person. It implies neither a causal interaction nor histological disease. No human ECG variable is known here to be a calibrated repeat of a normalized component share.

All declaration names below are in `CardiacResearch.Mech` unless otherwise indicated. Source files are in [the Lean library](../formal_verification/CardiacResearch/). The four files follow the dependency chain [Mechanism](../formal_verification/CardiacResearch/Mechanism.lean) → [MechanismMoments](../formal_verification/CardiacResearch/MechanismMoments.lean) → [MechanismOverlap](../formal_verification/CardiacResearch/MechanismOverlap.lean) → [MechanismPanel](../formal_verification/CardiacResearch/MechanismPanel.lean). B9 has a separate argument in the relabeling module. All probability statements in this appendix are for finite-support distributions, with real weights. No independence of recordings from the same person is implicit.

## Experiment and definitions

A finite lottery is a point mass or a binary mixture of two such trees with left weight $w\in[0,1]$. Its expectation $E$ evaluates a function at a leaf and takes the corresponding convex combination at each node. Nonnegativity, normalization and linearity follow by induction on the tree (`e_const`, `e_mono`, `e_lin`, `e_add`, `e_sub`). The pushforward through $T$ is the functional $f\mapsto E[f(T)]$ on **all** real-valued statistics, including all event indicators. This represents the full law on the power-set sigma algebra. Equality of event probabilities also implies equality of the functionals by summing on the finite union of the supports. The representation tree need not be unique.

- **Noiseless equivalence** means equal observed vectors.
- **Law equivalence** means equal pushforwards, including nuisance and measurement errors. Equal laws need not arise from equal latent states.
- **Finite-sample indistinguishability** is relative to the specified sample size and a testing-error criterion. We give worst-case lower bounds, including one valid at every sample size. Failure of an individual test is weaker.
- **Interventional equivalence** requires equal laws under each intervention in the stated family. Observational equality alone does not ensure it.

### B1 • Separation by statistics

For fixed $T$ and states $a,b$, all scalar statistics agree at their images iff $Ta=Tb$. Equality suffices by substitution. Necessity follows by testing the indicator of the singleton $\{Ta\}$. This is exactly equality of the two pushed-forward point laws (`point_law_iff`, using `CardiacResearch.observational_equivalence_iff`). In applications the measured coordinate set, preprocessing and noise model must first be fixed.

### B2 • What a trace can lose

The unrestricted V1 scalar $aD+bR+cS$ with $ab y\ne0$ gives $y$ at $(y/a,0,0),(0,y/b,0),(y/(2a),y/(2b),0)$. Substitution gives equality. Their zero patterns distinguish them (`CardiacResearch.brugada_non_identifiability_counterexample`, `scalar_distinct`). They may be outside a physical domain.

For a **different**, bounded construction take $D,R\in[0,1]$, $S$ fixed, and let $i$ index any recorded lead, sample time and repeat. Suppose

$$Y_i=b_i+k_i(D+R)+e_i.$$

Here $b_i$ contains the identical fixed structural and nuisance contribution, $k_i$ is a known common response template, and $e$ has an arbitrary common joint finite law. The states $(1,0),(0,1),(w,1-w)$ are admissible and distinct for $0<w<1$. Substituting any gives $b_i+k_i+e_i$ at every index, even with temporally or spatially dependent noise (`unit_states`, `trace_equal`). This countermodel is valid in a normalized additive proxy domain. It asserts no ionic or torso-model realizability. Independent lead loadings can invalidate its defining equality. A measured lead response library or validated forward sensitivity matrix would be needed to evaluate that restriction.

### B3 • Closed-strip projection

For $l\le u$ and $(D,R)\in[0,1]^2$ satisfying $l\le D+R\le u$, the possible $R$ form

$$[\max(0,l-1),\min(1,u)].$$

Intersect $R\in[0,1]$ with $R\ge l-1$ and $R\le u$. Conversely choose $D=\max(0,l-R)$, in $[0,1]$ and no larger than $u-R$. This also handles incompatible measurements by an empty interval and exact data by taking $l=u$ (`strip_iff`). A defensible error interval on the scaled sum is necessary.

### B4 • Mixtures, whole laws and a discriminating measurement

One person draws a pure class once with probabilities $w,1-w$. The comparator always has $(w,1-w)$. Under B2 both class-specific conditional trace laws equal the comparator's for the common error law. Therefore their mixture also agrees on every statistic of the entire trace (`mixture_law`). Repeating that same loading cannot separate the models.

If the two pure readings are $a\ne b$ and the compound reading is their weighted mean, the means still agree but the excess second moment is $w(1-w)(a-b)^2>0$ for interior $w$ (`CardiacResearch.mixture_compatibility_theorem`, `unequal_second_moment`). This is a noiseless comparison. For uncalibrated errors the extra moment could arise from the sensor. B7–B10 specify what additional calibration buys. No mixture is inferred by comparing averages from different human series.

### B5 • Rank, nuisance, precision and nonlinear folding

For known linear maps $A:\mathbb R^p\to\mathbb R^k$, $B:\mathbb R^q\to\mathbb R^k$, and unrestricted coordinates, $Ax+Bs$ identifies $x$ for every nuisance $s$ iff $Av=Bw$ forces $v=0$. Subtract the outputs of two candidate pairs. Conversely any violation equates $(v,0)$ and $(0,w)$. This is the full-column-rank condition after quotienting by the nuisance image. The machine proof `rank_mod_nuisance` works directly with difference-preserving maps over arbitrary coordinate sets. For example $p=3$ if structural amplitude is jointly unknown, whereas $p=2$ if it is fixed or absorbed into the nuisance. Two samples need not come from different modalities.

For two target coordinates and two known rows $(a,b),(c,d)$ without nuisance, multiply the equal-output equations by the adjugate to obtain determinant times coordinate differences equal to zero. If $ad-bc=0$, both $(b,-a)$ and $(d,-c)$ lie in the kernel. When both vanish, the whole map is zero. This proves the iff (`rank_two_iff`). On a constrained domain only *feasible differences* matter.

For rows $(1,1),(1,1+\delta)$, $\delta\ne0$, subtract and divide by $\delta$. With errors $u,v$ the recovered $R$ error is $(v-u)/\delta$. Under $|u|,|v|\le\epsilon$ its absolute value is at most $2\epsilon/|\delta|$, attained at opposite error endpoints (`inverse_error`, `noise_bound`). Rank need not imply useful precision. For the square map on nonzero reals, the expansion $(x+h)^2=x^2+2xh+h^2$ has nonzero first-order coefficient. Factoring $x^2-y^2$ gives injectivity within either sign but both $\pm1$ map to one (`nonlinear_fold`). This is an exact algebraic witness, without a general inverse-function theorem claim.

### B6 • Intervention counterexample

Let $U$ be a fair bit and naturally $X=U$. Model I sets $Y=X$, model II sets $Y=U$. Both assign half mass to each diagonal pair of $(X,Y)$. Overwriting only the assignment of $X$ by one makes $P(Y=1)$ equal to one and one half, respectively. Thus their full observational laws agree and their intervention laws differ (`causal_laws`). This replaces the V1 arithmetic contrast. It illustrates the need for independently justified exclusion and confounding assumptions. It is not a physiological model of ablation.

### U1 • Target-specific resolution limit

An exact real-valued estimator $f(Tz)=g(z)$ exists iff $g$ is constant on every observation fibre. Necessity follows by substitution. For sufficiency choose a representative on each nonempty fibre and set any value off the range (`target_iff`). In B2 the sum can be recovered with a known offset, no error and a nonzero loading, even though its allocation cannot.

If $Ta=Tb$, the triangle inequality forces any estimate to have maximum absolute error at least $|g(a)-g(b)|/2$ on the pair. For equal data laws integrate the same inequality at a common data draw to bound the maximum **expected** absolute error (`half_gap`, `law_gap`). If the laws share a weight $w$ on a common distribution, a randomized test's two error probabilities sum to at least $w$, since the two decisions have complementary probabilities on this part. The larger error is at least $w/2$ (`test_overlap`). Here $w$ concerns the whole sample distribution.

In A, holding the measured counts fixed, opposite completions of all missing cases differ in prevalence by the missing fraction. The real-valued minimax radius is half that fraction. The finite count proof with classification uncertainty appears in `CardiacResearch.Frontier.midpointOptimal`. In B2 opposite allocations differ by one on the component scale, hence the radius is at least one half. B8 supplies an analogous bound for a population share under actual distributional ambiguity. These are decision limits, not claims that the biological substrates coincide.

## B7 • A sharp moment experiment

Only in this section and B8/B10 suppose each person has a fixed normalized proxy $D\in[0,1]$, $R=1-D$. Two real readings satisfy $X_j=D+e_j$, $E[e_j\mid D]=0$, $|E[e_1e_2\mid D]|\le\rho$. Errors need not be independent and their marginal variances have no imposed cap. The observations retained here are only

$$m=E[X_1],\qquad s=E[X_1(1-X_2)].$$

Write $g=E[D(1-D)]$, $c=P(0<D<1)$, $t=\min(m,1-m)$, $l=\max(0,s-\rho)$, $u=\min(m(1-m),s+\rho)$. Feasibility requires and suffices that $0\le m\le1$ and $l\le u$. For feasible observations the exact identified set is

$$L(t,l)\le c\le \mathbf{1}_{u>0},\qquad
L(t,g)=\begin{cases}4g&2g\le t,\\t^2/(t-g)&2g>t.\end{cases}$$

**Step 1.** At fixed $m,g$, nonnegativity and $E[(D-m)^2]\ge0$ give $0\le g\le m(1-m)$ (`valid_moments`). Flip $D$ to $1-D$ if needed so the working mean is $t$ (`swap_moments`). For $a\le1/2$ and $x\in[0,1]$,

$$(2a-1)x+x(1-x)\le a^2\mathbf{1}_{0<x<1}.$$

At interior points the slack is $(x-a)^2$, at zero it is zero, and at one it is $1-2a$. Average and use $a=1/2$ in the first branch. In the other branch $t>0$ and $t-g\ge t^2>0$. Taking $a=(t-g)/t<1/2$ yields the second branch by multiplication and cancellation. The argument still works if only a lower constraint on $g$ is known (`dual_quadratic`, `dual_moment`, `one_side_bound`, `lower_bound`).

**Step 2.** In the first branch put masses $1-t-2g,4g,t-2g$ at $0,1/2,1$. They are nonnegative and sum to one. In the second put mass $t^2/(t-g)$ at $(t-g)/t$ and the rest at zero. The mass is at most one by feasibility and the location is strictly interior. Direct substitution gives the requested mean, joint moment and lower endpoint in both cases. Reflect back if needed (`balanced_witness`, `tilted_witness`, `lower_attained`).

**Step 3.** If $g=0$, nonnegativity forces all positive mass onto the endpoints. Otherwise $0<m<1$. Set $a=g/[2(1-m)]$ and $b=(m-g-am)/(m-a)$. Feasibility implies $0<a<m\le b<1$, using $g\le m(1-m)$ for $b\ge m$ and $g>a(1-m)$ for $b<1$. Put probability $(b-m)/(b-a)$ at $a$ and the remainder at $b$. The mean is $m$, and $m(1-a-b)+ab=g$ by construction. Thus $c=1$ is attainable. Mix the two extremizers at identical moments to achieve intermediate values (`zero_joint`, `upper_bound`, `upper_attained`, `between_realized`, `sharp_moments`).

**Step 4.** Expanding the cross product gives $s=g-E[e_1e_2]$, so $l\le g\le u$. Conversely, for any such $g$, take an independent fair sign $U$ and errors $(U,(g-s)U)$. Both conditional means vanish and the covariance is $g-s$. This proves the exact projection over $g$ (`repeated_identity`, `shared_calibrated`, `sharp_repeats`). The lower endpoint follows from Step 1 at $l$ and its attaining law. If $l>0$, all the way up to one is attained at $l$. If $u=0$, only zero is possible. If $l=0<u$, mix the purely endpoint population at $g=0$ with an all-interior one at $u$ using weight $c$ on the latter, then apply the covariance construction at $g=cu$. This spans $[0,1]$ (`sharp_sensitivity`, `repeat_interval`, `interval_repeats`). The certificate `moment_certificate` uses hypothetical $m=1/4,s=3/16$. Zero covariance forces coexistence, while a covariance bound of $3/16$ admits none.

These are population moments. A plug-in estimate outside the feasible set need not refute the model without sampling uncertainty. The formulas give no guarantee under bounded readings, temporal drift in $D$, unknown gain, nonzero conditional bias, or unverified interpretation of $D$.

## B8 • Pairwise intersection of full observable-law sets

Let $P,Q$ be any two finite latent laws for $D$, and use the two real readings and error restrictions of B7. Write $m_P,g_P$ and $m_Q,g_Q$ for their latent moments. **Some** full joint distribution of $(X_1,X_2)$ is attainable under both models iff

$$m_P=m_Q,\qquad |g_P-g_Q|\le 2\rho.$$

The error laws may differ between competing models. This assertion concerns intersection of sets of possible distributions. It does not show that an arbitrary observed distribution with compatible moments belongs to the intersection.

**Necessity.** Apply equality of pushforwards to the first reading and the cross product from B7. The two candidate $g$ values lie within $\rho$ of the same $s$ (`overlap_necessary`).

**Sufficiency.** Let the common mean be $m$, let $v_P=m(1-m)-g_P$, $v_Q=m(1-m)-g_Q$ and put $k=(v_P+v_Q)/2$. Independently draw $D\sim P$, $D'\sim Q$ and a fair sign $U$. Use

$$X_1=D+D'-m+U,\qquad X_2=D+D'-m-kU.$$

Interpreting $D$ as the latent share, the two errors have mean zero conditional on $D$ and covariance $v_Q-k$. Interpreting $D'$ as the latent share instead gives $v_P-k$. Both magnitudes are $|g_P-g_Q|/2$. These are the *same* observations, not just equal first and second moments. The finite-expectation interchange in `e_swap` proves equality of all statistics in `matching_laws`. See also `product_eval`, `product_moments`, `full_overlap_iff`. Unbounded allowed reading ranges and unspecified error variances matter to this construction.

**Implications.** For the pure law putting mass $m$ at one and $1-m$ at zero, versus the point mass at $m$, the criterion reduces to $m(1-m)\le2\rho$ (`pure_coupled_iff`). Only for $0<m<1$ is the second model actually coupled. For one observed pair the maximum expected absolute error for estimating $c$ is at least half the difference in the two coexistence fractions for some admissible nuisance pair (`observable_gap`). Specifically, **when $2\rho\ge m(1-m)$**, that same choice of compatible models can make every randomized test have worst error at least one half for every number of independent people. Indeed a product of identical pair laws is identical by induction, so the two error probabilities sum to one (`product_law_equal`, `batch_const`, `batch_add`, `no_uniform_test`). This does not rule out separation when the error law is known.

## B10 • How many repeated readings could change the answer?

Consider $n\ge2$ readings **within a person**, still for the pure Bernoulli and point-mass laws of common mean $m$. Let $v=m(1-m)$. In each candidate model require $E[X_i\mid D]=D$, conditional variance of every error at most $V$, and absolute conditional covariance of each pair of distinct errors at most $\rho$. Both caps are in squared proxy units. The unknown joint error kernel can differ between models, and all readings are real-valued. Exact intersection of the full $n$-reading law sets occurs iff

$$v\le2\rho,\qquad V\ge v+(n-1)\max(0,v-\rho).$$

**Necessity.** Let $A$ be the average within-class covariance matrix for the pure model. In the constant-share model the common reading vector has covariance $A+v\mathbf{1}\mathbf{1}^T$ by conditioning (`cov_recenter`, `mixed_cov`). The upper diagonal cap implies $0\le A_{ii}\le V-v$. For $i\ne j$, $-\rho\le A_{ij}\le\rho-v$. This gives the first restriction and $V\ge v$. When $v>\rho$, nonnegativity of the variance of the sum of errors gives

$$0\le\sum_{i,j}A_{ij}\le n(V-v)+n(n-1)(\rho-v).$$

Dividing by positive $n$ gives the remaining restriction (`cov_sum_nonneg`, `covariance_cap`, `panel_necessary`). This does not require equicorrelated observations.

**Sufficiency.** Put $a=\max(0,v-\rho)$, so $0\le a\le\rho$. Draw $K$ uniformly from the $n$ coordinates, independently of the pure class, and take

$$Z_i=\sqrt a\,(n\mathbf{1}_{K=i}-1),\qquad X_i=D+Z_i.$$

Each $Z_i$ has mean zero and variance $(n-1)a$. For distinct indices the two indicators never equal one together, so the covariance is $-a$. The pure-class bounds hold. Use this *entire mixture* of readings for the model with fixed share $m$. It has mean $m$ per coordinate, variances $v+(n-1)a$ and off-diagonal covariances $v-a\in[0,\rho]$. Thus the full laws coincide (`finite_uniform`, `simplex_panel`, `panel_iff`). The definition `panelOverlap` uses the marginal distribution generated by the two pure strata directly as the constant model's reading law. Any alternative sampling tree with that same law has the same moments, so no additional restriction on the observable distribution is imposed.

**Worked certificate.** At $m=1/2,\rho=1/8,V=3/8$, overlap holds for two readings and fails for three (`panel_certificate`). Distinct admissible sets do not ensure high accuracy at fixed sample size. Use of this result in humans would require a separately validated latent scale and repeat-error caps, measurements stable within each person, and evidence that the two extreme latent laws merit testing. Measurements of different ECG features, neighboring leads, or a changing physiological state cannot be declared such repeats from their names.

## Precedents, scope and novelty

Targeted web checks on 2026-12-27 used the queries below. They were purposefully selected for theory, not a systematic priority search. Citations link to the articles or author-hosted texts.

| Search terms | Closest precedent and difference |
|---|---|
| identification parametric models local global rank Rothenberg | [Rothenberg, 1971](https://pages.stern.nyu.edu/~dbackus/Identification/Rothenberg_id_Econometrica_71.pdf) treats identification and regular local rank. B1–B5 rely on elementary separation, set projection and linear algebra. |
| electrocardiographic imaging inverse nonuniqueness reconstruction cardiac sources activation recovery | [Cluitmans et al., 2018](https://www.frontiersin.org/journals/physiology/articles/10.3389/fphys.2018.01305/full) describe source choices and validation issues. The equal-loading countermodel is deliberately narrower than a forward cardiac field calculation. |
| Pearl causal inference interventions observational equivalence | [Pearl, 2009](https://ftp.cs.ucla.edu/pub/stat_ser/r350.pdf) defines intervention semantics by structural replacement. B6 is an elementary illustration of nonidentification. |
| Le Cam two point lower bound decision testing minimax estimation | [Two-point testing notes](https://www.stat.berkeley.edu/~ryantibs/statlearn-s23/lectures/minimax.pdf) present the classical testing approach. U1 is a direct triangle-inequality and common-mass argument. |
| sharp bounds probability open interval mean variance Chebyshev Cantelli Pinelis | [Pinelis, Theorem 1](https://arxiv.org/abs/1011.6065) gives the sharp off-interval probability for standardized variables. Taking the complement for the open unit interval yields B7's lower bound, with support-compatible extremizers. [Bertsimas and Popescu, 2005](https://web.mit.edu/~dbertsim/www/papers/ioana/Optimal-inequalities-in-probability-theory-A-convex-optimization-approach-SIAM15.pdf) provide the broader polynomial moment framework. |
| repeated measurements correlated errors partial identification Kotlarski conditional covariance bounds | [Schennach's review](https://www.econstor.eu/bitstream/10419/79526/1/730752232.pdf) explains identification under stronger replication assumptions. [Delaigle, Hall and Meister, 2008](https://arxiv.org/abs/0804.0713) analyze deconvolution with independent errors. B7–B8 allow dependent, model-specific errors. This is why B8 can construct full-law ambiguity even under a zero covariance cap when the latent first two moments agree. |
| intraclass correlation lower bound negative exchangeable correlation matrix positive semidefinite covariance repeated measures | The nonnegativity of the variance of a sum and the regular-simplex covariance construction in B10 are classical. The design question here is whether the same entire observation law can satisfy two distinct sets of conditional moment restrictions. |

B7's error sensitivity construction and the exact law-set criteria B8 and B10 were derived for this analysis. The targeted checks did not establish priority. These results should be treated as model-specific derivations until compared with the larger literature on moment problems, partial identification, coupling and measurement error. No theorem in this appendix validates the proxy assumptions.

### V1 disposition

The V1 display of B1 was supported. B2 required explicit distinctness and an admissible trace construction. B3 lacked attainability. B4's mean statement was valid but its unqualified law interpretation failed. B5's sufficient determinant condition was valid, yet a requirement for distinct modalities did not follow. B6's contrast did not define a causal intervention. U1's logical restatement alone provided no estimation limit. The current proofs address these defects within the models stated above. No general exclusion of all surface measurements is retained.

## Extension B11–B14 • Removing B10's calibration barrier and locating the exact boundary

All declarations below reside in `CardiacResearch.Mech` inside [MechanismCalibrationFree](../formal_verification/CardiacResearch/MechanismCalibrationFree.lean), using finite-support pushforwards (`mapLottery`, `e_mapLottery`), explicit tree support (`inSupport`, `e_nonneg_of_support`, `e_eq_zero_iff_support`), and finite semidirect products (`prodLottery`, `e_prodLottery`).

### B11 • Scale-free (affine-invariant) panel boundary

Suppose an observable channel follows $Y_i=\alpha+\beta D+\varepsilon_i$ with unknown offset $\alpha\in\mathbb{R}$, unknown nonzero scale $\beta\ne0$, conditional error variance cap $V_Y>0$, and conditional absolute off-diagonal covariance cap $\rho_Y$. Define the dimensionless signal-to-variance ratio $\eta=\beta^2 v/V_Y$ (where $v=m(1-m)$) and error-correlation bound $r=\rho_Y/V_Y$. By the invertible affine pushforward $y_i\mapsto (y_i-\alpha)/\beta$ and its inverse $x_i\mapsto \alpha+\beta x_i$, covariances scale by $\beta^2$ (`covAt_mapAffine`), reducing `affinePanelOverlap` directly to `panelOverlap` at $(V_Y/\beta^2,\rho_Y/\beta^2)$. Applying `panel_iff` yields (`affine_panel_iff`):
$$\eta\le 2r\quad\text{and}\quad \eta+(n-1)\max(0,\eta-r)\le 1.$$
**Consequences.** (i) Any observed intraclass correlation $\mathrm{ICC}=\mathrm{Cov}(Y_i,Y_j)/\mathrm{Var}(Y_i)>r$ immediately violates the constant-$D$ error cap (`icc_excludes_constant`). (ii) Whenever $\eta\le r$ and $\eta\le 1$, overlap holds for *every* $n\ge2$ (`min_repeats_persistence`): adding more repeats alone cannot resolve the contrast if between-reading error correlation exceeds the signal ratio. (iii) The scale-free certificate `b11_certificate` exhibits overlap at $n=2$ and separation at $n=3$ for arbitrary $\alpha$ and $\beta\ne0$ at $(\eta,r)=(2/3,1/3)$.

### B12 • Calibration-free, variance-free 4-repeat discriminant ($\Delta_4$)

For any finite real lottery $Z$ with mean $\mu$ and central moments $m_k=E[(Z-\mu)^k]$, define the Hankel discriminant
$$\Delta_4(Z)=m_4 m_2 - m_3^2 - m_2^3.$$
Expanding the square yields the exact identity (`delta4_quad_identity`)
$$E\bigl[(m_2(Z-\mu)^2 - m_3(Z-\mu) - m_2^2)^2\bigr] = m_2\,\Delta_4(Z).$$
Hence $\Delta_4(Z)\ge 0$ (`delta4_nonneg`). If $m_2=0$, $Z$ is degenerate and $\Delta_4=0$. If $m_2>0$, then $\Delta_4(Z)=0$ iff every point in `inSupport Z` satisfies the quadratic $m_2(z-\mu)^2-m_3(z-\mu)-m_2^2=0$, i.e., iff $Z$ is supported on **at most two points** (`delta4_eq_zero_iff_two_point`). Under any affine rescaling $Z\mapsto \alpha+\beta Z$, $\Delta_4$ scales by $\beta^6$ (`delta4_affine_invariant`).

Given **four** conditionally independent unbiased readings $Y_k=Z+\varepsilon_k$ ($E[\varepsilon_k\mid Z]=0$, with *arbitrary* state-dependent heteroscedastic error variances and shapes, `panel4`), the cross-reading expectations $E[\prod_{k=0}^{j-1}(Y_k-\mu)]$ equal $m_j$ identically for $j=2,3,4$ (`panel4_mean`, `panel4_cm2`, `panel4_cm3`, `panel4_cm4`), recovering $\Delta_4(Z)$ without any error-variance bound (`delta4_four_repeats_recovery`). Consequently, for any pure binary-subgroup law ($D\in\{0,1\}$) and *any* deterministic forward map $f:\mathrm{Share}\to\mathbb{R}$, $\Delta_4(f(D))=0$ (`delta4_refutes_two_subgroups`). The certificate `b12_three_point_certificate` verifies $\Delta_4=1/432>0$ on equal-weight $\{0,1/2,1\}$ versus $\Delta_4=0$ on $\mathrm{Bernoulli}(1/2)$.

*Precedent note.* $\Delta_4\ge 0$ is the classical Pearson kurtosis–skewness inequality ($\kappa\ge \gamma_1^2+1$, equivalently the $3\times3$ Hankel moment-matrix determinant). The contribution here is combining its exact two-point equality characterization with heteroscedastic 4-repeat cross-moment recovery for testing pure binary subgroups without calibration.

### B13 • Bivariate cross-visit rank and coexistence-sign theorem

Suppose two channels $(A_t,R_t)$ are observed at two conditionally independent visits $t\in\{1,2\}$ with **arbitrary** within-visit error covariance (e.g., shared fiducial timing error on the same ECG, `bivarPanel2`), conditional error means zero, and linear mixing $L_A=\alpha_A+\beta_A u+\gamma_A v$, $L_R=\alpha_R+\gamma_R u+\beta_R v$. Cross-visit covariances cancel all same-visit error variances and same-visit fiducial covariance identically (`bivariate_cross_visit_cancellation`).

1. **Single-mechanism rank-1 test.** If $v=c\,u$ or $u\equiv 0$ on the latent support, then $\det(\Sigma_{\mathrm{lat}})=c_{AA}c_{RR}-c_{AR}^2=0$ for *every* affine cross-talk matrix (`single_mechanism_det_zero`). Thus $\det(\Sigma_{\mathrm{lat}})>0$ refutes any single scalar mechanism regardless of linear cross-talk.
2. **Pure-subgroup covariance sign.** If cross-talk vanishes ($\gamma_A=\gamma_R=0$, $\beta_A,\beta_R\ge0$) and individuals belong to disjoint pure subgroups ($u,v\ge0$, $uv=0$ on the support, with *arbitrary* person-level severity), then (`pure_subgroups_cov_nonpos`)
   $$c_{AR}=-\beta_A\beta_R E[u]E[v]\le 0.$$
   Hence $c_{AR}>0$ forces a point in the support with $u>0\land v>0$ (`cross_visit_coexistence_witness`).

### B14 • Exact observational impossibility boundaries

The assumptions in B12 and B13 are tight and cannot be dropped:

1. **B14a (Unbounded severity).** With unrestricted person-level severity $S$, a 50/50 pure binary subgroup mixture ($D\in\{0,1\}$, zero coexistence) produces the *exact same* full distribution as any finite-support law $q$ via $Y=S(2D-1)$, placing $(1,z)$ and $(0,-z)$ at weight $1/2$ each (`severity_mimics_any_law`).
2. **B14b (Unknown $2\times2$ cross-talk).** Given *any* strictly positive-definite $2\times2$ covariance matrix $\Sigma=\bigl[\begin{smallmatrix}s_{11}&s_{12}\\s_{12}&s_{22}\end{smallmatrix}\bigr]$ ($s_{11}>0$, $s_{11}s_{22}-s_{12}^2>0$), both a pure disjoint-subgroup law on $\{(0,0),(2,0),(0,2)\}$ with weights $(1/2,1/4,1/4)$ ($uv\equiv0$) and a 100%-coexistence uniform law on $\{1,2\}\times\{1,2\}$ ($u>0,v>0$) reproduce $\Sigma$ identically under suitable $2\times2$ linear mixing matrices (`unknown_crosstalk_cov_equivalence`). The certificate `b14_pos_cov_certificate` instantiates this at $(s_{11},s_{12},s_{22})=(1,1/2,1)$.

*Consequence for human Brugada ECGs.* Uncalibrated surface ECG panels can refute (a) a pure *constant-severity* 2-subgroup model (via B12) and (b) any *single scalar* mechanism (via B13 rank-2), without calibration or same-ECG timing assumptions. They *cannot* distinguish pure disjoint subgroups with continuous severity from within-person coexistence unless cross-talk and severity/calibration anchors are externally constrained (B14).

## Extension B15–B16 • Breaking B14 via 4th-order 2D geometry and recovering $M$

All declarations below reside in `CardiacResearch.Mech` inside [MechanismMixing](../formal_verification/CardiacResearch/MechanismMixing.lean).

### B15 • The $6\times6$ quadratic-cone moment matrix $H_6$

Define the degree-$\le2$ monomial basis $\phi(a,r)=(1,a,r,a^2,ar,r^2)$ (`quadBasis`) and the quadratic form $q^T H_6(p) q = E[(\sum_{i=0}^5 q_i \phi_i(z))^2]$ (`h6QuadForm`). Clearly $q^T H_6 q\ge 0$ (`h6QuadForm_nonneg`) and $q^T H_6 q=0$ iff $\sum_i q_i \phi_i(z)=0$ on the entire support of $p$ (`h6QuadForm_eq_zero_iff`).

1. **Singularity under pure disjoint subgroups.** Let $z=\alpha+M(u,v)^T$ with invertible $M=\bigl[\begin{smallmatrix}\beta_A&\gamma_A\\\gamma_R&\beta_R\end{smallmatrix}\bigr]$ ($\det M=d\ne0$) and $uv=0$ everywhere on the support. Inverting $M$ expresses $u=c_{10}+c_{11}a+c_{12}r$ and $v=c_{20}+c_{21}a+c_{22}r$, so their product $uv=\sum_{i=0}^5 q_i \phi_i(z)$ vanishes on the support of $z$. Moreover, $q_4^2-4q_3q_5=(c_{11}c_{22}-c_{12}c_{21})^2=1/d^2>0$, guaranteeing $q\ne0$ (`h6_singular_of_pure_subgroups`). This holds for *arbitrary* continuous severity $S$, *arbitrary* unknown baseline $\alpha$, and *arbitrary* unknown invertible cross-talk $M$.
2. **4-visit recovery despite same-visit fiducial cross-talk.** With four conditionally independent bivariate visits (`bivarPanel4`), every degree-4 cross-moment $E[\prod_{k=0}^3 \mathrm{pick}(s_k, Y_k)]$ equals the exact latent moment $E[\prod_{k=0}^3 \mathrm{pick}(s_k, Z)]$ regardless of arbitrary same-visit error variances or same-visit fiducial covariance (`h6_four_visits_recovery`).
3. **Strict separation certificate.** The 6-point strictly coexistent law on $\{(1,1),(2,1),(3,1),(1,2),(2,2),(1,3)\}$ satisfies $q^T H_6 q > 0$ for every $q\ne0$ (`b15_coexistence_certificate`), proving $H_6$ strictly breaks both B14a and B14b simultaneously.

### B16 • Directly identifying the biophysical mixing matrix $M$

1. **B16a (Selective perturbations).** If two perturbations shift latent states along separate axes by $(\Delta u_1,0)$ and $(0,\Delta v_2)$ ($\Delta u_1,\Delta v_2\ne0$), the observed mean shifts yield $k_R=\Delta R_1/\Delta A_1=\gamma_R/\beta_A$ and $k_A=\Delta A_2/\Delta R_2=\gamma_A/\beta_R$. Whenever $\det M\ne0$, $1-k_A k_R\ne0$, and inverting $\bigl[\begin{smallmatrix}1&k_A\\k_R&1\end{smallmatrix}\bigr]$ recovers $(\beta_A u,\beta_R v)$ identically (`perturbation_identifies_mixing_columns`), restoring B13b's coexistence sign test.
2. **B16b (Algebraic ray recovery from the $H_6$ nullvector).** Under pure disjoint subgroups with $\beta_A,\beta_R\ne0$ and $\det M\ne0$, the quadratic part $(q_3,q_4,q_5)$ of the $H_6$ nullvector satisfies $q_5(\gamma_R/\beta_A)^2+q_4(\gamma_R/\beta_A)+q_3=0$ and $q_3(\gamma_A/\beta_R)^2+q_4(\gamma_A/\beta_R)+q_5=0$ (`nullvector_recovers_mixing_slopes`), recovering both biophysical cross-talk ratios directly from 4-visit observational data without perturbations.
